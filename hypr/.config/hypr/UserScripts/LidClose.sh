#!/usr/bin/env bash
# Lid closed.
#  - External monitor connected  -> turn OFF only the laptop panel and keep working
#    on the external. The monitor-manager plugin migrates the bar + workspaces.
#  - No external                 -> just blank the laptop backlight (system stays up;
#    logind is set to ignore the lid, so it won't suspend).
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)
int=$(hyprctl monitors -j | jq -r 'map(select(.name|test("^(eDP|LVDS|DSI)")))[0].name // "eDP-1"')
ext=$(hyprctl monitors -j | jq '[.[]|select(.name|test("^(eDP|LVDS|DSI)")|not)]|length')

if [ "${ext:-0}" -gt 0 ]; then
  hc_monitor "$int,disable"
else
  hc_dpms off "$int"
fi
