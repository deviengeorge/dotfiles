#!/usr/bin/env bash
# Move the currently focused workspace back to the internal (laptop) monitor.
. "$(dirname "$0")/../lib/hypr.sh"
int=$(hyprctl monitors -j | jq -r 'map(select(.name | test("^(eDP|LVDS|DSI)")))[0].name // empty')
[ -n "$int" ] && hypr_move_workspace "$int"
