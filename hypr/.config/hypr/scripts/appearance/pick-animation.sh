#!/usr/bin/env bash
# Animation preset picker (fuzzel). Copies the chosen preset into
# conf/animations.lua
# and reloads Hyprland.

pkill -x fuzzel && exit 0

animations_dir="$HOME/.config/hypr/animations"
target="$HOME/.config/hypr/conf/animations.lua"

current=""
entries=""
while IFS= read -r f; do
  name=$(basename "$f" ".lua")
  # "ML4W - fast" -> "ML4W  ·  fast"; "03- Disable Animation" -> "Disable Animation"
  label=$(sed -E 's/^[0-9]+- ?//; s/ - /  ·  /' <<<"$name")
  # First sentence of the preset's leading "# ..." comment, if any
  desc=$(sed -nE "1s/^-- *([^.:]*).*/\\1/p" "$f")
  if cmp -s "$f" "$target"; then
    mark="●"; current="$label"
  else
    mark="○"
  fi
  entries+="$mark  $(printf '%-9s' "$label")${desc:+   $desc}"$'\t'"$f"$'\n'
done < <(find -L "$animations_dir" -maxdepth 1 -type f -name "*.lua" | sort -V)

chosen=$(printf '%s' "$entries" | fuzzel --dmenu \
  --prompt "󰄛  " \
  --placeholder "Search animations…" \
  --mesg "Current: ${current:-custom}" \
  --with-nth=1 --accept-nth=2 \
  --select "● " \
  --no-sort --counter --minimal-lines \
  --width 58 --lines 9 --selection-radius 6)

[[ -n "$chosen" && -f "$chosen" ]] || exit 0

cp -- "$chosen" "$target"
hyprctl reload >/dev/null
noctalia msg notification-show "Animations" "$(basename "$chosen" .lua)"
