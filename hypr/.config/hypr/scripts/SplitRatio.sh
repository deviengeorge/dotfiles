#!/usr/bin/env bash
# Super+M: focused window takes 30% of a 2-window split; press again for 50/50.
# Hyprland 0.56 dwindle only accepts a relative `splitratio <delta>`, so the
# current ratio is worked out from the two window sizes.
# ponytail: 2-window workspaces only; nested dwindle trees would need the layout tree.
. "$HOME/.config/hypr/scripts/hypr-compat.sh" # hyprlang/Lua-session compat (hyprctl dispatch/keyword)

read -r n fx fy fw fh <<<"$(hyprctl activewindow -j | jq -r '"\(.workspace.id) \(.at[0]) \(.at[1]) \(.size[0]) \(.size[1])"')"
wins=$(hyprctl clients -j | jq --argjson ws "$n" '[.[] | select(.workspace.id == $ws and .floating == false)]')
[[ $(jq length <<<"$wins") -eq 2 ]] || exit 0

python3 - "$wins" "$fx" "$fy" <<'EOF' | { read -r msg && hc_layoutmsg $msg; } >/dev/null  # was: | xargs -r hyprctl dispatch layoutmsg
import json, sys
a, b = sorted(json.loads(sys.argv[1]), key=lambda w: (w["at"][0], w["at"][1]))
fx, fy = int(sys.argv[2]), int(sys.argv[3])
axis = 0 if a["at"][1] == b["at"][1] else 1          # side by side -> width, stacked -> height
first = a["size"][axis] / (a["size"][axis] + b["size"][axis])   # share of the first (left/top) window
focused_first = [fx, fy] == a["at"]
want_focused = 0.5 if abs((first if focused_first else 1 - first) - 0.3) < 0.03 else 0.3
want_first = want_focused if focused_first else 1 - want_focused
delta = 2 * (want_first - first)                      # dwindle ratio = 2 x first window's share
if abs(delta) > 0.01:
    print(f"splitratio {delta:.3f}")
EOF
