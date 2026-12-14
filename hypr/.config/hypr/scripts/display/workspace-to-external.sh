#!/usr/bin/env bash
# Move the currently focused workspace to the external monitor.
# ponytail: "internal" = eDP/LVDS/DSI connector; the first other output is the external.
. "$(dirname "$0")/../lib/hypr.sh"
ext=$(hyprctl monitors -j | jq -r 'map(select(.name | test("^(eDP|LVDS|DSI)") | not))[0].name // empty')
[ -n "$ext" ] && hypr_move_workspace "$ext"
