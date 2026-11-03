#!/bin/bash
# Toggle chat mode recording on/off. If already recording, stop and process;
# otherwise start recording. (Replaces hold-to-talk SUPER+SHIFT+A press/release binds.)

if [ -f /tmp/voice_note.pid ]; then
	~/.config/hypr/assistant/stop_talking.sh
else
	~/.config/hypr/assistant/start_talking.sh
fi