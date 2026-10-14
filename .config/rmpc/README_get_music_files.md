# Music Resources

## Download from YouTube

To extract high-quality, individual audio files from a YouTube playlist on your Arch Linux machine using `yt-dlp`, you will want a command that does a few key things:

1. **Grabs the best audio-only stream** (which on YouTube is typically Opus encoded in a `.webm` container, or AAC in `.m4a`).
2. **Extracts and converts** it to your preferred format (Opus is highly recommended as it is the native high-quality format on YouTube and avoids quality loss from re-encoding, but MP3 or FLAC are also options).
3. **Ensures proper dependencies** are installed on Arch Linux so the conversion works seamlessly.

Here is the recommended setup and the command to run.

### Prerequisite (Arch Linux)

Before running the command, make sure you have both `yt-dlp` and `ffmpeg` installed. `ffmpeg` is crucial because `yt-dlp` relies on it to post-process, merge, or convert the downloaded audio streams.

Open your terminal and run:

```bash
sudo pacman -S yt-dlp ffmpeg

```

### The Recommended Command (Lossless Extraction to Opus)

To get the absolute best audio quality without any "transcoding loss" (re-encoding the audio, which degrades quality), you should extract the native audio stream directly. Today, YouTube's highest quality audio stream is almost always **Opus (at ~160kbps)**.

Run this command in the directory where you want to save the music:

```bash
yt-dlp -f "ba" -x --audio-format opus -o "%(playlist_index)02d - %(title)s.%(ext)s" "https://www.youtube.com/playlist?list=PLhQa7kOMy5M4UiNH_nDpBbaMlBtFMFNKF"

```

### What this command does

- `-f "ba"` (or `--format "bestaudio"`): Tells `yt-dlp` to download the single best quality audio stream available and ignore the video entirely.
- `-x` (or `--extract-audio`): Directs it to convert/extract the video file into an audio-only file.
- `--audio-format opus`: Ensures the output is saved as an `.opus` file. Because YouTube natively streams high-quality audio in Opus, this step is incredibly fast and preserves 100% of the stream's original quality (no re-encoding!).
- `-o "%(playlist_index)02d - %(title)s.%(ext)s"`: Organizes your files beautifully. It prefixes each file with its track number in the playlist (padded with a zero, e.g., `01 - Song Title.opus`), keeping your album/playlist in the correct chronological order.

### Alternative: If you need MP3 format

If you are transferring these files to an older device or media player that doesn't support Opus, you can convert them to MP3. Keep in mind that converting an already-compressed format (like YouTube's Opus/AAC) to another compressed format (MP3) technically causes a tiny amount of quality loss, though it is usually imperceptible at high bitrates.

To convert the playlist to high-quality MP3s (VBR V0, which targets ~245 kbps):

```bash
yt-dlp -f "ba" -x --audio-format mp3 --audio-quality 0 -o "%(playlist_index)02d - %(title)s.%(ext)s" "https://www.youtube.com/playlist?list=PLhQa7kOMy5M4UiNH_nDpBbaMlBtFMFNKF"

```

- `--audio-quality 0`: Specifies the highest quality setting for VBR (Variable Bitrate) MP3 conversion.

## .opus or .mp3

You are in luck. Because you are running a modern setup on Arch Linux, **MPD (Music Player Daemon) has native support for the `.opus` file format** out of the box.

MPD added full Opus decoding support way back in version 0.18 (released in 2013). Since Arch Linux always ships with the latest stable version of MPD, your daemon will handle Opus files beautifully.

Here is what this means for your workflow and why you should **stick with `.opus` over `.mp3**`:

### 1. RMPC is Just the Controller (The Client)

It is helpful to remember how MPD works: **RMPC** is a TUI (Terminal User Interface) client. It doesn't actually process or play the audio files—it just tells the MPD server what to do. Since the MPD server itself has no problem decoding `.opus` files, RMPC will display, queue, and manage your Opus tracks just like any other format.

### 2. Opus Sounds Better at Lower File Sizes

Opus is a vastly superior, modern codec compared to MP3.

- A **160kbps Opus file** (which is what you get directly from YouTube) has audio fidelity that rivals or exceeds a **320kbps MP3**, but at roughly half the file size.
- Downmixing to MP3 introduces generation loss (re-compressing compressed audio) and balloons your file sizes for worse audio quality.

### 3. Gapless Playback Works Natively

MPD handles gapless playback perfectly with Opus. If you download a live album or a continuous mix from YouTube, the transition between tracks will be seamless. MP3 technically doesn't support true gapless playback natively and requires awkward workarounds.

### The Verdict

**Stick with `.opus**`. You don't need to degrade your audio to MP3. Your Arch + MPD + RMPC pipeline is perfectly optimized to play native Opus files directly.

Just run the first `yt-dlp` command from earlier, point your MPD `music_directory` to the download folder, run `mpc update` (or update the database directly inside RMPC), and you are good to go!

```
[download] Downloading item 6 of 26
[youtube] Extracting URL: https://www.youtube.com/watch?v=e0ikLStpXXQ
[youtube] e0ikLStpXXQ: Downloading webpage
[youtube] e0ikLStpXXQ: Downloading android vr player API JSON
[info] e0ikLStpXXQ: Downloading 1 format(s): 251
[info] There are no subtitles for the requested languages
ERROR: unable to download video data: HTTP Error 403: Forbidden
```

This is a known, widespread issue where YouTube frequently changes its API to block the background "android_sdkless" client that `yt-dlp` uses by default to fetch high-quality streams. This results in intermittent `HTTP Error 403: Forbidden` blocks on certain tracks while others download fine.

Fortunately, there are a few straightforward steps to resolve this on Arch Linux and get the remaining tracks.

### Step 1: Install a JS Runtime (`deno`)

Recent updates to `yt-dlp` require an external JavaScript runtime to solve YouTube’s signature challenges correctly. Arch has `deno` right in the official repositories.

Install it by running:

```bash
sudo pacman -S deno

```

### Step 2: Clear the yt-dlp Cache

Old, invalid stream URLs might be stored in your cache. Clear it:

```bash
yt-dlp --rm-cache-dir

```

### Step 3: Run the Command with the Client Workaround

By default, `yt-dlp` will automatically skip the tracks you already successfully downloaded (like `01`, `03`, `04`, `05`, etc.) if they are already in the folder, so you don't have to worry about wasting bandwidth.

To download the missing tracks, run the updated command below. It adds a parameter to disable the blocked `android_sdkless` player client:

```bash
yt-dlp -f "ba" -x --audio-format opus \
  --extractor-args "youtube:player_client=default,-android_sdkless" \
  -o "%(playlist_index)02d - %(title)s.%(ext)s" \
  "https://www.youtube.com/playlist?list=PLhQa7kOMy5M4UiNH_nDpBbaMlBtFMFNKF"

```

#### What changed?

The `--extractor-args "youtube:player_client=default,-android_sdkless"` flag tells `yt-dlp` to avoid using the player signature client that YouTube is actively blocking. Combined with `deno` running in the background, your requests will look like normal browser traffic and should complete successfully.

### Still ERROR

If track 6 (and likely 7, 12, 14, and 21) is still throwing a `403 Forbidden` even with `deno` and the modified player clients, it means YouTube is actively enforcing its **Proof of Origin (PO) Token** requirement on those specific video IDs.

YouTube rolls this restriction out dynamically. It will selectively require a PO Token to stream or download certain videos, which causes anonymous or generic scraper requests to fail with a 403 on those precise tracks while others succeed.

Since you are running Arch Linux, you can pass your active browser session's cookies to `yt-dlp`. This bypasses the PO token requirements by proving to YouTube's servers that the request is coming from a real, authenticated user.

### The Fix: Pass Your Browser's Cookies

If you use Firefox, Brave, or Chrome to watch YouTube, you can tell `yt-dlp` to temporarily read the cookies directly from your browser.

Close your browser first (so `yt-dlp` can read the database without lock errors), then run:

```bash
yt-dlp -f "ba" -x --audio-format opus \
  --cookies-from-browser firefox \
  -o "%(playlist_index)02d - %(title)s.%(ext)s" \
  "https://www.youtube.com/playlist?list=PLhQa7kOMy5M4UiNH_nDpBbaMlBtFMFNKF"

```

- **If you use a different browser**, swap `firefox` with: `chrome`, `chromium`, `brave`, or `opera`.
- `yt-dlp` will safely grab the cookie it needs to validate the "Forbidden" tracks, download the remaining 5 missing files, and automatically skip the 21 files you've already successfully downloaded.
