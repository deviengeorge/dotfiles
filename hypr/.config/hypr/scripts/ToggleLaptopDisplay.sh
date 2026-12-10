#!/bin/bash
# Toggle laptop display (eDP-1) on/off
# Only works when an external monitor is connected
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

LAPTOP="eDP-1"
MONITORS=$(hyprctl monitors -j)
MONITOR_COUNT=$(echo "$MONITORS" | jq 'length')
LAPTOP_ACTIVE=$(echo "$MONITORS" | jq -e '.[] | select(.name == "'"$LAPTOP"'")' 2>/dev/null)

if [ -n "$LAPTOP_ACTIVE" ]; then
    # Laptop is active — only disable if another monitor exists
    if [ "$MONITOR_COUNT" -le 1 ]; then
        notify-send "Display" "No external monitor connected — cannot disable laptop display"
        exit 0
    fi
    hc_monitor "$LAPTOP, disable"
    notify-send "Display" "Laptop display disabled"
else
    # Laptop is disabled — re-enable it
    hc_monitor "$LAPTOP, 1920x1080, 0x0, 1"
    notify-send "Display" "Laptop display enabled"
fi
