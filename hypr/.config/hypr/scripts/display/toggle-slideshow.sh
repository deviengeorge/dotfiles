#!/usr/bin/env bash
# Toggle slideshow mode: the external monitor shows only the wallpaper
# (empty workspace 99) while you keep working on the laptop screen.
# Toggle again to bring back the workspace it was showing before.
. "$(dirname "$0")/../lib/hypr.sh"

ext=HDMI-A-1
int=eDP-1
state="${XDG_RUNTIME_DIR:-/tmp}/slideshow-prev-ws"
toast() { noctalia msg notification-show "Slideshow" "$1" >/dev/null; }
# run Lua actions on the external monitor, then focus back (one round trip)
focus_external() {
  hyprctl eval "hl.dispatch(hl.dsp.focus({ monitor = '$ext' })); $1; hl.dispatch(hl.dsp.focus({ monitor = '$int' }))" >/dev/null
}

mon=$(hyprctl monitors -j | jq -r --arg m "$ext" '.[] | select(.name == $m) | .activeWorkspace.id')
if [[ -z "$mon" ]]; then
  toast "No external monitor ($ext) connected" "device-desktop-off"
  exit 1
fi

if [[ "$mon" == 99 ]]; then
  prev=$(cat "$state" 2>/dev/null || echo 2)
  focus_external "hl.dispatch(hl.dsp.focus({ workspace = $prev }))"
  rm -f "$state"
  toast "Off: $ext back to workspace $prev" "presentation-off"
else
  echo "$mon" > "$state"
  focus_external "hl.dispatch(hl.dsp.focus({ workspace = 99 })); hl.dispatch(hl.dsp.workspace.move({ workspace = 99, monitor = '$ext' }))"
  toast "On: $ext shows the wallpaper" "presentation"
fi
