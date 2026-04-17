#!/usr/bin/env bash

# 1. Define the directory where EasyEffects stores your output presets
PRESET_DIR="$HOME/.local/share/easyeffects/output"

# 2. Get list of JSON files in that directory and strip the extension
PRESETS=$(ls "$PRESET_DIR" | grep .json | sed 's/.json//')

# 3. Use Rofi to let you pick one
CHOSEN=$(echo -e "$PRESETS" | rofi -dmenu -i -p "Audio Preset:")

# 4. If a choice was made, apply it
if [ -n "$CHOSEN" ]; then
  easyeffects -l "$CHOSEN"
  notify-send "Audio Profile" "Applied: $CHOSEN" --icon=audio-speakers
fi
