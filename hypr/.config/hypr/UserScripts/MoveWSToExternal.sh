#!/usr/bin/env bash
# Move the currently focused workspace to the external monitor.
# ponytail: "internal" = eDP/LVDS/DSI connector; the first other output is the external.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)
ext=$(hyprctl monitors -j | jq -r 'map(select(.name | test("^(eDP|LVDS|DSI)") | not))[0].name // empty')
[ -n "$ext" ] && hc_movecurrentworkspacetomonitor "$ext"
