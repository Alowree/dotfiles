# Nova — Local Voice Assistant for Hyprland

Nova is a fully local, offline voice assistant that lives inside your Hyprland
desktop. You press a key, speak, and Nova either **does something on your
desktop** (open an app, switch workspaces, find/move windows) or **talks back**
to you — all without any cloud service. Everything runs on your machine:
`whisper.cpp` for speech-to-text, `ollama` + `gemma3` for reasoning, and
`piper` TTS for speech output, with a live waveform panel rendered by
**Quickshell**.

- 100% local & offline — no API keys, no network, no privacy leaks.
- Conversational UI: a Quickshell panel shows a real-time waveform while you
  speak and a "listening" indicator while Nova processes.

---

## Overview

There are **two modes**, each triggered by a single key press:

| Mode             | Key                 | What it does                                                                            |
| ---------------- | ------------------- | --------------------------------------------------------------------------------------- |
| **Command mode** | `SUPER + A`         | Turn your speech into a desktop action (open app, switch/find workspace, move windows). |
| **Chat mode**    | `SUPER + SHIFT + A` | Treat your speech as a casual conversation; Nova replies out loud.                      |

Both modes use a **toggle**: press the key to start recording, press it again
to stop and process. (This deliberately avoids Hyprland's `release = true`
keybind path, which has known reliability quirks in the Lua config.)

### The pipeline

```
you press a key
   │
   ▼
arecord  ──(16 kHz mono WAV)──►  whisper.cpp  ──transcript──►  [decision]
                                                                │
                                     ┌──────────────────────────┴────────────┐
                                     ▼                                        ▼
                              Command mode                              Chat mode
                         gemma3:1b → action.json                     gemma3:4b → reply
                                     │                                        │
                                     ▼                                        │
                              take_action.py                         piper TTS ──► aplay
                              (hyprctl dispatch)                              │
                                     │                                        ▼
                                     └──────────►  piper TTS ──► aplay    speech out
```

1. **Record** — `arecord` captures your microphone to `/tmp/voice_note_input.wav`.
2. **Transcribe** — `whisper-cli` turns the audio into text
   (`~/.config/hypr/assistant/task.txt`).
3. **Decide** — a small LLM classifies the intent into a JSON action.
4. **Act / Talk** — `take_action.py` drives Hyprland, or `speak.py` streams a
   spoken reply to your speakers.

---

## Architecture / File Layout

```
~/.config/hypr/assistant/
├── start.sh / stop.sh          Command-mode recording wrappers
├── start_talking.sh / stop_talking.sh   Chat-mode recording wrappers
├── toggle.sh                   SUPER+A      → start.sh / stop.sh
├── toggle_talking.sh           SUPER+SHIFT+A → start_talking.sh / stop_talking.sh
├── transcription.py            Command mode: record → whisper → json → act
├── transcribe_talk.py          Chat mode:    record → whisper → talk
├── generate_json.py            gemma3:1b → structured action.json
├── take_action.py              Executes the JSON action via hyprctl
├── speak.py                    gemma3:4b → streamed piper speech
├── action.json                 Last parsed intent (llm output)
├── task.txt                    Last transcript (whisper output)
├── error.log                   Error diagnostics (used by speak.py to report)
├── apps.json                   Fuzzy app-name → launch-command mapping
├── prompts/                    LLM system / chat prompt templates
└── .venv/                      Python venv (contains the `ollama` package)

~/.config/quickshell/voice_assistant/   Live waveform UI
├── NovaPanel.qml               Panel container (imported into shell.qml)
├── NovaState.qml               Nova singleton state (setSpeaking, cava)
├── NovaWave.qml                Real-time audio waveform (cava data source)
└── cava-nova.conf              cava config driving the waveform
```

The keybinds live in `~/.config/hypr/modules/binds.lua`:

```lua
hl.bind("SUPER + A",        hl.dsp.exec_cmd("~/.config/hypr/assistant/toggle.sh"))
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd("~/.config/hypr/assistant/toggle_talking.sh"))
```

The Quickshell panel is mounted by adding this to `~/.config/quickshell/shell.qml`:

```qml
import "voice_assistant"
// ...inside the shell layout:
NovaPanel {}
```

---

## Installation

### 0. Prerequisites

- **Arch Linux** with **Hyprland** (this setup was built/tested on
  Hyprland 0.56.x with the native Lua config).
- An **AMD GPU with the `amdgpu` driver and Mesa Vulkan** (needed for
  `ollama-vulkan` to run models on the GPU). A CPU-only fallback is possible
  but slow.

### 1. Install system packages

```bash
sudo pacman -S --needed \
  pyenv python python-pip python-virtualenv \
  git cmake base-devel \
  alsa-utils \
  libnotify \
  cava \
  ollama \
  piper-tts \
  quickshell
```

Notes on specific packages:

- **`ollama`** — the official Arch package is CPU-only. If you want GPU
  acceleration on an AMD card, install `ollama-vulkan` (e.g. from the AUR)
  instead, and make sure `vulkan-radeon` is present.
- **`piper-tts`** — voice synthesis. Install the large `en_US-amy-medium`
  model (see step 3).
- **`alsa-utils`** — provides `arecord` (record) and `aplay` (playback).
- **`quickshell`** — the widget framework that renders the waveform UI and
  the `qs` CLI used to control it.

### 2. Build `whisper.cpp`

```bash
git clone https://github.com/ggml-org/whisper.cpp ~/whisper.cpp
cd ~/whisper.cpp
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release -j
```

This produces `~/whisper.cpp/build/bin/whisper-cli`.

> If `huggingface.co` times out in your region when downloading the model,
> use the `hf-mirror.com` endpoint instead (see step 3).

### 3. Download the models

**Whisper model** (`ggml-base.en.bin`, English, ~150 MB):

```bash
cd ~/whisper.cpp/models
wget https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin
# Fallback mirror if the above times out:
# wget https://hf-mirror.com/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin
```

**Piper voice** (`en_US-amy-medium`, ~63 MB):

```bash
mkdir -p ~/piper-models
wget -O ~/piper-models/en_US-amy-medium.onnx \
  https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/amy/medium/en_US-amy-medium.onnx
wget -O ~/piper-models/en_US-amy-medium.onnx.json \
  https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/amy/medium/en_US-amy-medium.onnx.json
```

### 4. Set up `ollama` and pull models

Start and enable the ollama service, then pull the two Gemma models:

```bash
sudo systemctl enable --now ollama
ollama pull gemma3:1b   # small model → intent classification (fast)
ollama pull gemma3:4b   # larger model → chat replies (higher quality)
```

Verify it is reachable: `ollama list` should show both models.

### 5. Install Python dependencies

The assistant uses a Python virtual environment with the `ollama` client:

```bash
mkdir -p ~/.config/hypr/assistant
python -m venv ~/.config/hypr/assistant/.venv
~/.config/hypr/assistant/.venv/bin/pip install ollama
```

### 6. Copy the assistant files

Place the `assistant/` folder (this project) under `~/.config/hypr/assistant/`
so the layout matches `Architecture / File Layout` above. Make the wrapper
scripts executable:

```bash
chmod +x ~/.config/hypr/assistant/*.sh
```

### 7. Mount the Quickshell waveform panel

Copy the `voice_assistant/` folder into
`~/.config/quickshell/voice_assistant/`, then add to
`~/.config/quickshell/shell.qml`:

```qml
import "voice_assistant"
// ...inside the shell layout:
NovaPanel {}
```

### 8. Add the keybinds

In `~/.config/hypr/modules/binds.lua` (or your binds module):

```lua
hl.bind("SUPER + A",        hl.dsp.exec_cmd("~/.config/hypr/assistant/toggle.sh"))
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd("~/.config/hypr/assistant/toggle_talking.sh"))
```

Then reload:

```bash
hyprctl reload
```

---

## Critical Commands Behind the Scenes

| Purpose                         | Command                                                                                                                     |
| ------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Start recording (command mode)  | `~/.config/hypr/assistant/start.sh`                                                                                         |
| Stop + process (command mode)   | `~/.config/hypr/assistant/stop.sh`                                                                                          |
| Toggle recording (command mode) | `~/.config/hypr/assistant/toggle.sh`                                                                                        |
| Start/stop (chat mode)          | `.../start_talking.sh`, `.../stop_talking.sh`                                                                               |
| Toggle (chat mode)              | `.../toggle_talking.sh`                                                                                                     |
| Record raw audio                | `arecord --quiet -r 16000 -c 1 -f S16_LE -t wav /tmp/voice_note_input.wav`                                                  |
| Transcribe                      | `~/whisper.cpp/build/bin/whisper-cli -m ~/whisper.cpp/models/ggml-base.en.bin -f /tmp/voice_note_input.wav -nt --no-prints` |
| Classify intent to JSON         | `.venv/bin/python generate_json.py`                                                                                         |
| Execute action                  | `.venv/bin/python take_action.py action.json`                                                                               |
| Issue a Hyprland command        | `hyprctl dispatch 'hl.dsp.focus({ workspace = "5" })'`                                                                      |
| Generate TTS wav                | `piper-tts --model ~/piper-models/en_US-amy-medium.onnx --output_file /tmp/out.wav`                                         |
| Play audio                      | `aplay -q /tmp/out.wav`                                                                                                     |
| Run chat LLM + speak            | `.venv/bin/python speak.py`                                                                                                 |
| Control the Nova waveform       | `qs ipc call nova setSpeaking true\|false`                                                                                  |
| Reload Hyprland config          | `hyprctl reload`                                                                                                            |
| Check bindings                  | `hyprctl binds -j`                                                                                                          |
| Check config errors             | `hyprctl configerrors`                                                                                                      |

> **Piper tip:** do not use `--output_file -` (it can emit empty stdout on some
> versions). Render to a temp `.wav` file and play it with `aplay`, exactly as
> the scripts do.

---

## Capabilities

### Command mode (`SUPER + A`) — "do this on my desktop"

After you speak, `gemma3:1b` turns your words into one of these JSON actions,
and `take_action.py` executes it against Hyprland:

- **`open_app`** — open an application (on a free workspace, optionally a
  specified one). E.g. _“open brave”_, _“open terminal in workspace 3”_.
- **`switch_workspace`** — focus a numbered workspace. E.g. _“go to workspace
  third”_.
- **`find_app`** — locate an already-running app and jump to its workspace.
  E.g. _“find brave”_, _“can you navigate to Discord”_.
- **`move_window`** — move all windows from one workspace to another.
  E.g. _“move windows from workspace first to third”_.

App names are resolved through `apps.json`, which maps casual/voice-mangled
names to real launch commands (e.g. _“killed in life”_ → `kdenlive`,
_“browser”_ → `chromium`, _“terminal”_ → `ghostty`, YouTube/Twitch/GitHub →
PWA app-ids). Nova confirms the result (or reports the error) out loud.

### Chat mode (`SUPER + SHIFT + A`) — "talk with me"

Your speech is treated as a casual conversation. `gemma3:4b` (prompted as
Nova, a playful voice assistant) generates a reply, which is streamed
sentence-by-sentence through `piper` and spoken out loud.

### Common to both modes

- **Live waveform** in the Quickshell panel while you record.
- **Voice status prompts** — Nova says _“I'm listening…”_ / _“Transcribing…”_
  and confirms or explains failures via the integrated speaker and desktop
  notifications.
- **Robust toggle control** — recording is started/stopped with a single key
  press, with an “already recording” guard so the panel can never be stuck in
  listening mode.

---

## Troubleshooting

- **Panel shows "listening" forever** — check no stale recording is running:
  `pgrep -a arecord`. If present, remove the pid file
  (`rm /tmp/voice_note.pid`) and kill it. The toggle design prevents this, but
  a leftover process from an older session can linger.
- **Nothing heard back** — confirm the microphone works:
  `arecord -d 5 /tmp/test.wav && aplay /tmp/test.wav`.
- **`ollama` unreachable** — `systemctl status ollama`; it must be running.
- **No speech output** — check `aplay -l` for a default device, and that
  `piper-tts` + the `amy-medium` model exist (`ls ~/piper-models/`).
- **Transcription errors** — run the whisper command from _Critical Commands_
  manually on a recorded file to isolate the issue.
