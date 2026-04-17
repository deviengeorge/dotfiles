#!/bin/bash
# Session Restore - launches apps on specific workspaces

sleep 1

# Workspace 1: 2 kitty terminals
hyprctl dispatch exec "[workspace 1 silent] kitty"
hyprctl dispatch exec "[workspace 1 silent] kitty"

# Workspace 2: kitty + chrome
hyprctl dispatch exec "[workspace 2 silent] kitty"
hyprctl dispatch exec "[workspace 2 silent] google-chrome-stable"

# Workspace 3: 2 kitty terminals
hyprctl dispatch exec "[workspace 3 silent] kitty"
hyprctl dispatch exec "[workspace 3 silent] kitty"

# Switch to workspace 1
sleep 2
hyprctl dispatch workspace 1
