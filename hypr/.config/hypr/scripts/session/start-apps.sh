#!/bin/bash
# Login: launch apps on their workspaces.
. "$(dirname "$0")/../lib/hypr.sh"

sleep 1

# Workspace 1: herdr in kitty
hypr_exec 1 "kitty herdr"

# alreserve dev runs in the alreserve workspace's "dev" tab, started by herdr's boot plugin
# (~/.config/herdr/plugins/local/boot/boot.sh). Don't start a second one here.
# Docker is socket-activated: first call starts it, and its unless-stopped containers (alreserve DB/redis/...) come up.
( sleep 20; docker info >/dev/null 2>&1 ) &

# Workspace 2: zen browser, fullscreen
hypr_exec 2 "zen-browser" fullscreen

# Second wave, 20s later: apps not needed in the first seconds of the session.
(
  sleep 20
  # Workspace 3: sublime merge
  hypr_exec 3 "smerge"

  # Workspace 4: zed
  hypr_exec 4 "zeditor"

  # Special workspace 'telegram' (super+I): Telegram as a Firefox PWA
  hypr_exec special:telegram "firefoxpwa site launch 01KTHW8HYG4Q5RC7D9XR40E8P6"

  # Special workspace 'whatsapp' (super+U): ZapFast
  hypr_exec special:whatsapp "zapfast"
) &

# Switch to workspace 1
sleep 2
hypr_workspace 1
