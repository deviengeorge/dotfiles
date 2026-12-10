#!/usr/bin/env bash
# set-monitor.sh "<name>,<rest>" ["<name2>,<rest2>" ...]
# Persist monitor rules into monitors.conf the way nwg-displays does: replace the
# existing "monitor = <name>,..." line (or append it). monitors.conf is the single
# source Hyprland reads, so a reload finds the state already correct — no flicker.
# Set MON_CONF to target a different file (used by the self-test).
CONF="${MON_CONF:-$HOME/.config/hypr/monitors.conf}"

set_one() {
  local spec="$1" name newline
  [ -z "$spec" ] && return
  name="${spec%%,*}"
  newline="monitor = $spec"
  if grep -qE "^[[:space:]]*monitor[[:space:]]*=[[:space:]]*${name}[[:space:]]*," "$CONF" 2>/dev/null; then
    sed -i -E "s|^[[:space:]]*monitor[[:space:]]*=[[:space:]]*${name}[[:space:]]*,.*|${newline}|" "$CONF"
  else
    printf '%s\n' "$newline" >> "$CONF"
  fi
}

for spec in "$@"; do set_one "$spec"; done
