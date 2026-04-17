#!/bin/bash

# Define your config files and their paths
# Format: "Display Name":"Path"
declare -A configs
configs=(
  ["Hyprland"]="$HOME/.config/hypr"
  ["Rofi"]="$HOME/.config/rofi"
  ["Kitty"]="$HOME/.config/kitty"
  ["Zsh"]="$HOME/.zsh"
  ["Nvim"]="$HOME/.config/nvim"
)

# Use Rofi to pick a choice
choice=$(printf "%s\n" "${!configs[@]}" | rofi -dmenu -p "Edit Config:")

# If a choice was made, open it in a terminal editor (e.g., kitty + nvim)
if [ -n "$choice" ]; then
  kitty -e nvim --cmd "cd ${configs[$choice]}" "${configs[$choice]}"
fi
