#!/bin/bash
# Session Restore - launches apps on specific workspaces
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

sleep 1

# Workspace 1: herdr in kitty, fullscreen
hc_exec_rules "workspace 1 silent; fullscreen" "kitty herdr"

# alreserve dev runs in the alreserve workspace's "dev" tab, started by herdr's boot plugin
# (~/.config/herdr/plugins/local/boot/boot.sh). Don't start a second one here.
# Docker is socket-activated: first call starts it, and its unless-stopped containers (alreserve DB/redis/...) come up.
( sleep 20; docker info >/dev/null 2>&1 ) &

# Workspace 2: zen browser, fullscreen
hc_exec_rules "workspace 2 silent; fullscreen" "zen-browser"

# Second wave, 20s later: apps not needed in the first seconds of the session.
(
  sleep 20
  # Workspace 3: sublime merge
  hc_exec_rules "workspace 3 silent" "smerge"

  # Workspace 4: zed
  hc_exec_rules "workspace 4 silent" "zeditor"

  # Special workspace 'telegram' (super+I): Telegram as a Firefox PWA
  hc_exec_rules "workspace special:telegram silent" "firefoxpwa site launch 01KTHW8HYG4Q5RC7D9XR40E8P6"

  # Special workspace 'whatsapp' (super+U): ZapFast
  hc_exec_rules "workspace special:whatsapp silent" "zapfast"
) &

# Switch to workspace 1
sleep 2
hc_workspace 1
