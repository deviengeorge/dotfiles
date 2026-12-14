#!/bin/sh
# Flip between Noctalia and Caelestia.
if systemctl --user is-active -q noctalia-shell.service; then
  [ -d /etc/xdg/quickshell/caelestia ] || exit 0
  systemctl --user stop noctalia-shell.service
  systemctl --user reset-failed caelestia-shell.service 2>/dev/null
  systemctl --user start caelestia-shell.service
  sleep 3
  # Caelestia crashed: bring Noctalia back so the desktop is never empty.
  if ! systemctl --user is-active -q caelestia-shell.service; then
    systemctl --user stop caelestia-shell.service
    systemctl --user start noctalia-shell.service
    notify-send "Shell switch" "Caelestia failed to start; back on Noctalia"
  fi
else
  systemctl --user stop caelestia-shell.service
  systemctl --user start noctalia-shell.service
fi
