#!/usr/bin/env bash
# EasyEffects preset selector using fuzzel (cached)

CACHE="$HOME/.cache/easyeffects-presets"
CURRENT_CACHE="$HOME/.cache/easyeffects-current"

# Build caches if missing
[ ! -f "$CACHE" ] && easyeffects -p 2>/dev/null | sed -n '/^Output presets:/,/^$/{//d;s/^[0-9]*\t//p}' > "$CACHE"
[ ! -f "$CURRENT_CACHE" ] && easyeffects -a output 2>/dev/null > "$CURRENT_CACHE"

current=$(cat "$CURRENT_CACHE")
selected=$(fuzzel --dmenu --prompt="  " --placeholder="Current: $current" < "$CACHE")

if [ -n "$selected" ]; then
    easyeffects -l "$selected"
    echo "$selected" > "$CURRENT_CACHE"
fi

# Refresh presets cache in background
(easyeffects -p 2>/dev/null | sed -n '/^Output presets:/,/^$/{//d;s/^[0-9]*\t//p}' > "$CACHE") &
