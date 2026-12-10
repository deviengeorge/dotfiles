#!/usr/bin/env bash
# Animation preset picker (fuzzel). Copies the chosen preset into
# UserAnimations.conf (hyprlang session) or UserAnimations.lua (Lua session)
# and reloads Hyprland.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hc_is_lua: which config format this session runs

pkill -x fuzzel && exit 0

animations_dir="$HOME/.config/hypr/animations"
if hc_is_lua; then ext=lua; cmt='--'; else ext=conf; cmt='#'; fi
target="$HOME/.config/hypr/UserConfigs/UserAnimations.$ext"
ipc="$HOME/.config/hypr/scripts/nipc.sh"

current=""
entries=""
while IFS= read -r f; do
  name=$(basename "$f" ".$ext")
  # "ML4W - fast" -> "ML4W  ·  fast"; "03- Disable Animation" -> "Disable Animation"
  label=$(sed -E 's/^[0-9]+- ?//; s/ - /  ·  /' <<<"$name")
  # First sentence of the preset's leading "# ..." comment, if any
  desc=$(sed -nE "1s/^$cmt *([^.:]*).*/\\1/p" "$f")
  if cmp -s "$f" "$target"; then
    mark="●"; current="$label"
  else
    mark="○"
  fi
  entries+="$mark  $(printf '%-9s' "$label")${desc:+   $desc}"$'\t'"$f"$'\n'
done < <(find -L "$animations_dir" -maxdepth 1 -type f -name "*.$ext" | sort -V)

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
"$ipc" toast send "{\"title\": \"Animations\", \"body\": \"$(basename "$chosen" ".$ext")\", \"icon\": \"sparkles\"}"
