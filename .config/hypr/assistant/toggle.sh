#!/bin/bash
# Toggle command mode recording on/off. If already recording, stop and process;
# otherwise start recording. (Replaces hold-to-talk SUPER+A press/release binds.)

if [ -f /tmp/voice_note.pid ]; then
	~/.config/hypr/assistant/stop.sh
else
	~/.config/hypr/assistant/start.sh
fi