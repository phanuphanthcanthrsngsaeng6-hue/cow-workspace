#!/bin/bash
# Capture the live remote screen to a PNG (for the agent to "see" the desktop)
OUT="${1:-$HOME/cow/tmp/screen-$(date +%H%M%S).png}"
DISPLAY=:99 ffmpeg -y -loglevel error -f x11grab -video_size 1440x900 -i :99 -frames:v 1 "$OUT"
echo "$OUT"
