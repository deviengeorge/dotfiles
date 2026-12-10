#!/usr/bin/env bash
# Move the currently focused workspace back to the internal (laptop) monitor.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)
int=$(hyprctl monitors -j | jq -r 'map(select(.name | test("^(eDP|LVDS|DSI)")))[0].name // empty')
[ -n "$int" ] && hc_movecurrentworkspacetomonitor "$int"
