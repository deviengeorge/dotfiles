#!/usr/bin/env bash
# Lid opened: bring the laptop panel back. Covers both cases from lid-close.sh —
# a disabled output (only in `monitors all`) and a dpms-off one.
. "$(dirname "$0")/../lib/hypr.sh"
int=$(hyprctl monitors all -j | jq -r 'map(select(.name|test("^(eDP|LVDS|DSI)")))[0].name // "eDP-1"')
hypr_monitor_on "$int" preferred 0x0
hypr_dpms on "$int"
