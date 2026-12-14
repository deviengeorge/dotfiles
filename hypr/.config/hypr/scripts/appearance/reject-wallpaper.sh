#!/usr/bin/env bash
# Move the current wallpaper out of Noctalia's configured source tree, then
# refresh its list before choosing a replacement.

set -Eeuo pipefail

readonly REJECTED_DIRECTORY="$HOME/Pictures/wallpapers-not-my-style"

toast() {
  noctalia msg notification-show "$1" "$2" >/dev/null || true
}

fail() {
  toast "Wallpaper not moved" "$1" "mood-sad" "error"
  exit 1
}

focused_monitor="$(hyprctl monitors -j | jq -er '.[] | select(.focused) | .name')" \
  || fail "Could not identify the focused monitor."

wallpaper="$(noctalia msg wallpaper-get "$focused_monitor")" \
  || fail "Noctalia is not available."
[[ -n "$wallpaper" ]] || fail "No wallpaper is set on $focused_monitor."

[[ "$wallpaper" != solid://* ]] || fail "The current background is a solid colour, not an image."
[[ -f "$wallpaper" ]] || fail "The current wallpaper file is no longer available."

# ponytail: assumes per_monitor_directories = false (one wallpaper folder for all screens).
source_directory="$(noctalia msg config-get wallpaper.directory | tr -d "'")" \
  || fail "Could not identify Noctalia's wallpaper directory."
source_directory="${source_directory/#\~/$HOME}"

source_path="$(realpath -e -- "$wallpaper")" || fail "Could not resolve the wallpaper path."
source_root="$(realpath -e -- "$source_directory")" || fail "Could not resolve Noctalia's wallpaper directory."

case "$source_path" in
  "$source_root"/*) ;;
  *) fail "The current wallpaper is outside Noctalia's configured wallpaper directory." ;;
esac

relative_path="${source_path#"$source_root"/}"
target_directory="$REJECTED_DIRECTORY/$(dirname -- "$relative_path")"
filename="$(basename -- "$relative_path")"

if [[ "$filename" == *.* && "$filename" != .* ]]; then
  stem="${filename%.*}"
  extension=".${filename##*.}"
else
  stem="$filename"
  extension=""
fi

mkdir -p -- "$target_directory"
target_path="$target_directory/$filename"
suffix=1
while [[ -e "$target_path" ]]; do
  target_path="$target_directory/$stem-$suffix$extension"
  ((suffix += 1))
done

mv -- "$source_path" "$target_path" || fail "The wallpaper could not be moved."

if ! noctalia msg wallpaper-random "$focused_monitor" >/dev/null; then
  toast "Wallpaper moved" "Moved to wallpapers-not-my-style, but Noctalia could not choose a replacement." "mood-sad" "warning"
  exit 1
fi

toast "Not my style" "Moved ${relative_path} to wallpapers-not-my-style and chose another wallpaper." "mood-sad" "notice"
