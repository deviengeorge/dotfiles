#!/usr/bin/env bash
# Lid opened: bring the laptop panel back. Covers both cases from LidClose.sh —
# a disabled output (only in `monitors all`) and a dpms-off one.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)
int=$(hyprctl monitors all -j | jq -r 'map(select(.name|test("^(eDP|LVDS|DSI)")))[0].name // "eDP-1"')
hc_monitor "$int,preferred,0x0,1"
hc_dpms on "$int"
