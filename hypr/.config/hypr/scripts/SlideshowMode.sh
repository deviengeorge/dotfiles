#!/usr/bin/env bash
# Toggle slideshow mode: the external monitor shows only the wallpaper
# (empty workspace 99) while you keep working on the laptop screen.
# Toggle again to bring back the workspace it was showing before.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

ext=HDMI-A-1
int=eDP-1
state="${XDG_RUNTIME_DIR:-/tmp}/slideshow-prev-ws"
toast() { noctalia msg notification-show "Slideshow" "$1" >/dev/null; }

mon=$(hyprctl monitors -j | jq -r --arg m "$ext" '.[] | select(.name == $m) | .activeWorkspace.id')
if [[ -z "$mon" ]]; then
  toast "No external monitor ($ext) connected" "device-desktop-off"
  exit 1
fi

if [[ "$mon" == 99 ]]; then
  prev=$(cat "$state" 2>/dev/null || echo 2)
  hc_batch "focusmonitor $ext" "workspace $prev" "focusmonitor $int" >/dev/null
  rm -f "$state"
  toast "Off: $ext back to workspace $prev" "presentation-off"
else
  echo "$mon" > "$state"
  hc_batch "focusmonitor $ext" "workspace 99" "moveworkspacetomonitor 99 $ext" "focusmonitor $int" >/dev/null
  toast "On: $ext shows the wallpaper" "presentation"
fi
