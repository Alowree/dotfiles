#!/bin/bash

ARTIST="Dub Tropic"
ALBUM="No Chains on Me"
DIR="$HOME/Music/mpd/Dub Tropic/No Chains on Me"

declare -a TRACKS=(
  "Left To Right"
  "Born in the Struggle"
  "Ghetto Sunshine"
  "No Chains on Me"
  "Riddim in My Soul"
  "Smoke & Survive"     
  "Vibes in the Air"    
)

cd "$DIR" || { echo "❌ Failed to navigate to $DIR"; exit 1; }

# Iterate over the tracks and apply metadata
for i in "${!TRACKS[@]}"; do
  track_num=$((i + 1))
  title="${TRACKS[$i]}"
  filename="$title.mp3"

  if [[ -f "$filename" ]]; then
    echo "✅ Tagging: $filename"
    eyeD3 -a "$ARTIST" -A "$ALBUM" -t "$title" -n "$track_num" "$filename"
  else
    echo "⚠️ File not found: $filename"
  fi
done
