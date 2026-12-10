#!/bin/sh
# Paste emoji via Ctrl+V, then restore layout: send_shortcut's virtual keyboard resets it (shows "error").
idx=$(hyprctl devices -j | jq '.keyboards[] | select(.main) | .active_layout_index')
wl-copy --type text/plain "$1"
sleep 0.3
hyprctl dispatch 'hl.dsp.send_shortcut({ mods = "CTRL", key = "code:55" })'
sleep 0.1
hyprctl switchxkblayout all "${idx:-0}"
