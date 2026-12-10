#!/usr/bin/env bash
# Desk-mode switch driven by external input devices.
#
# External KEYBOARD (Fantech ATOM) plugged:
#   kitty font 18, snappy key-repeat, bigger cursor, notify
# Unplug reverses it.
#
# Internal keyboard and touchpad are never disabled — both stay on always.
#
# Started at login via exec-once. Pass "once" to apply current state and exit.
# ponytail: userspace `udevadm monitor` — no root udev rule, no polling loop.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

KB_MATCH="atom"                        # substring in /dev/input/by-id for the keyboard
CONF="$HOME/.config/kitty/kitty.conf"

SIZE_PLUGGED=18;  SIZE_UNPLUGGED=14
RATE_PLUGGED=65;  DELAY_PLUGGED=180
RATE_DEFAULT=50;  DELAY_DEFAULT=300    # your defaults from SystemSettings.conf
CURSOR_THEME=catppuccin-mocha-mauve-cursors; CURSOR_PLUGGED=32; CURSOR_DEFAULT=24

# single-instance guard: a second copy just exits (avoids duplicate watchers)
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/kbd-font-watch.lock"
flock -n 9 || { [ "$1" = once ] || exit 0; }

present()    { ls /dev/input/by-id/ 2>/dev/null | grep -qi -- "$1"; }
set_font()   { sed -i -E "s/^font_size .*/font_size ${1}.0/" "$CONF"
               pkill -SIGUSR1 -x kitty 2>/dev/null || true; }
set_repeat() { hc_option input:repeat_rate "$1" >/dev/null 2>&1 || true
               hc_option input:repeat_delay "$2" >/dev/null 2>&1 || true; }
set_cursor() { hyprctl setcursor "$CURSOR_THEME" "$1" >/dev/null 2>&1 || true; }
notify()     { notify-send -a input -i "$2" "$1" >/dev/null 2>&1 || true; }

# --- external keyboard -> font/repeat/cursor ---
kb_last=""
apply_kb() {
  local s; present "$KB_MATCH" && s=plugged || s=unplugged
  [ "$s" = "$kb_last" ] && return
  local prev=$kb_last; kb_last=$s
  if [ "$s" = plugged ]; then
    set_font "$SIZE_PLUGGED"; set_repeat "$RATE_PLUGGED" "$DELAY_PLUGGED"; set_cursor "$CURSOR_PLUGGED"
    [ -n "$prev" ] && notify "⌨ External keyboard connected" input-keyboard
  else
    set_font "$SIZE_UNPLUGGED"; set_repeat "$RATE_DEFAULT" "$DELAY_DEFAULT"; set_cursor "$CURSOR_DEFAULT"
    [ -n "$prev" ] && notify "⌨ External keyboard disconnected" input-keyboard
  fi
}

# --- never end up with zero screens ---
# A "monitor = eDP-1, disable" persisted by nwg-displays from a docked session still
# applies when you boot without the external monitor -> black screen, TTY-and-edit-config.
# Fix the FILE (survives every reload), not just runtime state: when the internal panel
# is the only connected output, comment out its disable line and reload.
# nwg-displays regenerates these files wholesale, so the comment is thrown away the next
# time you actually configure displays at the desk — which is what you want.
MON_CONFS=("$HOME/.config/hypr/monitors.conf" "$HOME/.config/hypr/UserConfigs/LaptopDisplay.conf")

ensure_screen() {
  local eDP; eDP=$(hyprctl monitors all -j | jq -r 'map(select(.name|test("^(eDP|LVDS|DSI)")))[0].name // "eDP-1"')

  # only intervene when there is no external screen to fall back on
  if [ "$(hyprctl monitors all -j | jq 'length')" = 1 ]; then
    local re="^[[:space:]]*monitor[[:space:]]*=[[:space:]]*$eDP[[:space:]]*,[[:space:]]*disable" f changed=
    for f in "${MON_CONFS[@]}"; do
      [ -f "$f" ] || continue
      grep -qE "$re" "$f" || continue
      sed -i -E "s|$re.*|# auto-commented, no external monitor connected: &|" "$f"
      changed=1
    done
    [ -n "$changed" ] && { hyprctl reload >/dev/null 2>&1; notify "🖥 Laptop display re-enabled (stale disable removed)" video-display; }
  fi

  # last-resort net: whatever disabled the panel, never sit at zero active outputs
  [ "$(hyprctl monitors -j 2>/dev/null | jq 'length' 2>/dev/null)" = 0 ] &&
    hc_monitor "$eDP,preferred,auto,1" >/dev/null 2>&1
  return 0
}

ensure_screen
apply_kb                               # sync at startup (no notifications first run)
[ "$1" = "once" ] && exit 0

trap 'exit 0' INT TERM HUP

# noctalia runs `hyprctl reload` on every wallpaper change, which resets all
# runtime hyprctl state (cursor/repeat) and re-reads monitors.conf
# (re-enabling any monitor you'd disabled). Re-push it all on each reload.
# (Font is file-based — already survives.)
reapply_hypr() {
  ensure_screen
  if present "$KB_MATCH"; then set_repeat "$RATE_PLUGGED" "$DELAY_PLUGGED"; set_cursor "$CURSOR_PLUGGED"
  else                        set_repeat "$RATE_DEFAULT" "$DELAY_DEFAULT"; set_cursor "$CURSOR_DEFAULT"; fi
}

# Monitors are handled elsewhere: the noctalia monitor-manager plugin writes your
# on/off + mirror/extend choices into monitor-overrides.conf (sourced last in
# hyprland.conf), so reloads keep them with no runtime toggling. This watcher no
# longer touches monitors — it only re-pushes cursor/repeat on reload.
SOCK2="${XDG_RUNTIME_DIR}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"
# 9>&- closes the lock fd for these long-lived children, so an orphaned socat/
# udevadm (if the main dies un-cleanly) can never keep holding the single-instance
# lock and block the next launch.
( socat -U - "UNIX-CONNECT:$SOCK2" 2>/dev/null 9>&- | while read -r ev; do
    case "$ev" in configreloaded*) reapply_hypr & ;; esac
  done ) 9>&- &

udevadm monitor --udev --subsystem-match=input 9>&- | while read -r _; do
  apply_kb
done
