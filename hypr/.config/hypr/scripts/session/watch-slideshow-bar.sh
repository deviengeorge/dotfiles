#!/bin/sh
# Hide the Noctalia bar while workspace 99 (slideshow) is focused.
# Workspace id comes from the event itself: querying `hyprctl activeworkspace` here races
# and returns the previous workspace.
# ponytail: assumes the bar's normal mode is smart auto-hide; bar-hide is global (all monitors); pass a monitor selector if per-screen is ever needed.
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" |
while IFS= read -r line; do
  case $line in
    workspacev2\>\>*) ws=${line#*>>}; ws=${ws%%,*} ;;   # workspacev2>>ID,NAME
    focusedmonv2\>\>*) ws=${line##*,} ;;                 # focusedmonv2>>MONITOR,WSID
    *) continue ;;
  esac
  if [ "$ws" = 99 ]; then want=hide; else want=show; fi
  [ "$want" = "$last" ] && continue
  last=$want
  # smart auto-hide (bar config) overrides bar-hide, so switch it off while on 99 and restore after.
  if [ $want = hide ]; then
    noctalia msg bar-auto-hide-set off >/dev/null; noctalia msg bar-hide >/dev/null
  else
    noctalia msg bar-show >/dev/null; noctalia msg bar-auto-hide-set smart >/dev/null
  fi
done
