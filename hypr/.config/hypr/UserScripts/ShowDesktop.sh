#!/usr/bin/env bash
# Toggle "show desktop" — switches to an empty workspace to reveal wallpaper, then back.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

STATE_FILE="/tmp/hypr-show-desktop"
EMPTY_WS=99

if [[ -f "$STATE_FILE" ]]; then
    # Restore: switch back to the original workspace
    hc_workspace "$(cat "$STATE_FILE")"
    rm -f "$STATE_FILE"
else
    # Save current workspace and switch to an empty one
    hyprctl activeworkspace -j | jq -r '.id' > "$STATE_FILE"
    hc_workspace "$EMPTY_WS"
fi
