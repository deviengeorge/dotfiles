# shellcheck shell=bash
# hypr-compat.sh — run the same Hyprland action under a hyprlang session (0.56, hyprland.conf)
# or a Lua session (hyprland.lua; the only kind left in 0.57+). Source it:
#
#   . "$HOME/.config/hypr/scripts/hypr-compat.sh"
#
# Every function has two branches:
#   legacy: the EXACT hyprctl command the scripts ran before (hyprctl dispatch/keyword/--batch)
#   lua:    `hyprctl dispatch '<hl.dsp...>'` (hyprctl dispatch == hl.dispatch(<lua>) in a Lua session)
#           or `hyprctl eval '<lua>'` for config changes (hyprctl keyword is refused in Lua sessions)
#
# Mode detection (once per script run, exported so child scripts reuse it):
#   `hyprctl eval 'return nil'` is side-effect free.
#   - hyprlang session prints exactly "eval is only supported with the lua config manager"
#     (src/debug/HyprCtl.cpp evalRequest; checked live on 0.56.2)
#   - Lua session prints "ok" (evalRequest returns "ok" when the chunk ran)
#   - anything else (no running Hyprland, socket error) -> legacy, i.e. today's behaviour
# Checking for hyprland.lua on disk would be wrong: the config manager is picked once at login.
#
# Env:
#   HYPR_COMPAT_MODE=legacy|lua   force / cached mode
#   HYPR_COMPAT_DRYRUN=1          print the hyprctl command instead of running it
#   HYPR_COMPAT_DRYRUN_LOG=file   where dry-run lines go (default: stderr)

_hc_detect() {
    local probe
    probe=$(hyprctl eval 'return nil' 2>/dev/null)
    if [[ $probe == ok ]]; then HYPR_COMPAT_MODE=lua; else HYPR_COMPAT_MODE=legacy; fi
    export HYPR_COMPAT_MODE
}

# prints legacy|lua
hc_mode() {
    [[ -n ${HYPR_COMPAT_MODE:-} ]] || _hc_detect
    printf '%s\n' "$HYPR_COMPAT_MODE"
}

# no subshell, so the probe result is cached in the calling shell
hc_is_lua() {
    [[ -n ${HYPR_COMPAT_MODE:-} ]] || _hc_detect
    [[ $HYPR_COMPAT_MODE == lua ]]
}

# run (or, in dry-run, print) a hyprctl command line
_hc() {
    if [[ -n ${HYPR_COMPAT_DRYRUN:-} ]]; then
        local line="hyprctl"
        local a
        for a in "$@"; do line+=" $(printf '%q' "$a")"; done
        if [[ -n ${HYPR_COMPAT_DRYRUN_LOG:-} ]]; then
            printf '%s\n' "$line" >>"$HYPR_COMPAT_DRYRUN_LOG"
        else
            printf '%s\n' "$line" >&2
        fi
        return 0
    fi
    hyprctl "$@"
}

# Lua literals ------------------------------------------------------------------------------
_hc_str() { # Lua double-quoted string
    local s=${1//\\/\\\\}
    s=${s//\"/\\\"}
    printf '"%s"' "$s"
}
_hc_val() { # number / bool as-is, everything else a string
    if [[ $1 =~ ^-?[0-9]+(\.[0-9]+)?$ || $1 == true || $1 == false ]]; then printf '%s' "$1"; else _hc_str "$1"; fi
}
_hc_ws() { # workspace selector: integer id stays a number
    if [[ $1 =~ ^[0-9]+$ ]]; then printf '%s' "$1"; else _hc_str "$1"; fi
}
_hc_trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; printf '%s' "${s%"${s##*[![:space:]]}"}"; }

# lua dispatcher -> `hyprctl dispatch '<lua>'`
_hc_lua_dispatch() { _hc dispatch "$1"; }

# --- workspaces / monitors -------------------------------------------------------------------

# hc_workspace <ws>                     == hyprctl dispatch workspace <ws>
hc_workspace() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.focus({ workspace = $(_hc_ws "$1") })"
    else _hc dispatch workspace "$1"; fi
}

# hc_movecurrentworkspacetomonitor <mon> == hyprctl dispatch movecurrentworkspacetomonitor <mon>
hc_movecurrentworkspacetomonitor() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.workspace.move({ monitor = $(_hc_str "$1") })"
    else _hc dispatch movecurrentworkspacetomonitor "$1"; fi
}

# hc_dpms on|off <mon>                   == hyprctl dispatch dpms <on|off> <mon>
hc_dpms() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.dpms({ action = $(_hc_str "$1"), monitor = $(_hc_str "$2") })"
    else _hc dispatch dpms "$1" "$2"; fi
}

# hc_layoutmsg <msg...>                  == hyprctl dispatch layoutmsg <msg...>
hc_layoutmsg() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.layout($(_hc_str "$*"))"
    else _hc dispatch layoutmsg "$@"; fi
}

# hc_closewindow <selector>              == hyprctl dispatch closewindow <selector>
hc_closewindow() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.window.close({ window = $(_hc_str "$1") })"
    else _hc dispatch closewindow "$1"; fi
}

# hyprlang monitor spec "name,mode,pos,scale[,key,val...]" / "name,disable" -> hl.monitor{...}
_hc_monitor_lua() {
    local -a f
    local IFS=,
    read -r -a f <<<"$1"
    local i out
    for i in "${!f[@]}"; do f[i]=$(_hc_trim "${f[i]}"); done
    out="output = $(_hc_str "${f[0]}")"
    if [[ ${f[1]:-} == disable || ${f[1]:-} == disabled ]]; then
        out+=", disabled = true"
    else
        # disabled = false: hl.monitor merges into an existing rule for the same output, so a
        # previous `disabled = true` would otherwise stick.
        out+=", disabled = false"
        [[ -n ${f[1]:-} ]] && out+=", mode = $(_hc_str "${f[1]}")"
        [[ -n ${f[2]:-} ]] && out+=", position = $(_hc_str "${f[2]}")"
        [[ -n ${f[3]:-} ]] && out+=", scale = $(_hc_val "${f[3]}")"
        for ((i = 4; i + 1 < ${#f[@]}; i += 2)); do out+=", ${f[i]} = $(_hc_val "${f[i + 1]}")"; done
    fi
    printf 'hl.monitor({ %s })' "$out"
}

# hc_monitor "<hyprlang monitor spec>"   == hyprctl keyword monitor "<spec>"
hc_monitor() {
    if hc_is_lua; then _hc eval "$(_hc_monitor_lua "$1")"
    else _hc keyword monitor "$1"; fi
}

# hc_option <section:key> <value>        == hyprctl keyword <section:key> <value>
hc_option() {
    if hc_is_lua; then
        local IFS=: path open close
        read -r -a path <<<"$1"
        open=""; close=""
        local p
        for p in "${path[@]:0:${#path[@]}-1}"; do open+="$p = { "; close=" }$close"; done
        _hc eval "hl.config({ ${open}${path[-1]} = $(_hc_val "$2")${close} })"
    else _hc keyword "$1" "$2"; fi
}

# --- batches (SlideshowMode) -------------------------------------------------------------------
# hc_batch "focusmonitor HDMI-A-1" "workspace 99" "moveworkspacetomonitor 99 HDMI-A-1" ...
#   legacy: hyprctl --batch "dispatch a; dispatch b; ..."   (exactly as before)
#   lua:    hyprctl eval 'hl.dispatch(...); hl.dispatch(...)'  (one round trip, same order)
_hc_dsp_lua() { # one legacy dispatch "name args" -> lua dispatcher expression
    local name=${1%% *} arg=
    [[ $1 == *" "* ]] && arg=${1#* }
    case $name in
        focusmonitor) printf 'hl.dsp.focus({ monitor = %s })' "$(_hc_str "$arg")" ;;
        workspace) printf 'hl.dsp.focus({ workspace = %s })' "$(_hc_ws "$arg")" ;;
        moveworkspacetomonitor)
            printf 'hl.dsp.workspace.move({ workspace = %s, monitor = %s })' "$(_hc_ws "${arg%% *}")" "$(_hc_str "${arg#* }")" ;;
        *) printf 'error("hypr-compat: unmapped dispatcher %s")' "$name"; return 1 ;;
    esac
}
hc_batch() {
    local cmd parts=()
    if hc_is_lua; then
        for cmd in "$@"; do parts+=("hl.dispatch($(_hc_dsp_lua "$cmd"))"); done
        local IFS=';'
        _hc eval "${parts[*]}"
    else
        for cmd in "$@"; do parts+=("dispatch $cmd"); done
        local joined
        joined=$(printf '%s; ' "${parts[@]}")
        _hc --batch "${joined%; }"
    fi
}

# --- windows (Dropterminal) ------------------------------------------------------------------

# hc_exec_rules "<rules>" <cmd>          == hyprctl dispatch exec "[<rules>] <cmd>"
#   rules handled: float | size W H | workspace <ws> [silent] | fullscreen
_hc_rules_lua() {
    local IFS=';' r out=""
    local -a rules
    read -r -a rules <<<"$1"
    for r in "${rules[@]}"; do
        r=$(_hc_trim "$r")
        case $r in
            float | fullscreen | pin | center) out+="$r = true, " ;;
            size\ *) out+="size = $(_hc_str "${r#size }"), " ;;
            workspace\ *) out+="workspace = $(_hc_str "${r#workspace }"), " ;;
            "") ;;
            *) printf 'error("hypr-compat: unmapped exec rule %s")' "$r"; return 1 ;;
        esac
    done
    printf '{ %s}' "$out"
}
hc_exec_rules() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.exec_cmd($(_hc_str "$2"), $(_hc_rules_lua "$1"))"
    else _hc dispatch exec "[$1] $2"; fi
}

# hc_movewindowpixel_exact X Y <window>  == hyprctl dispatch movewindowpixel "exact X Y,<window>"
hc_movewindowpixel_exact() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.window.move({ x = $1, y = $2, window = $(_hc_str "$3") })"
    else _hc dispatch movewindowpixel "exact $1 $2,$3"; fi
}

# hc_resizewindowpixel_exact W H <window> == hyprctl dispatch resizewindowpixel "exact W H,<window>"
hc_resizewindowpixel_exact() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.window.resize({ x = $1, y = $2, window = $(_hc_str "$3") })"
    else _hc dispatch resizewindowpixel "exact $1 $2,$3"; fi
}

# hc_movetoworkspacesilent <ws> <window>  == hyprctl dispatch movetoworkspacesilent "<ws>,<window>"
hc_movetoworkspacesilent() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.window.move({ workspace = $(_hc_ws "$1"), follow = false, window = $(_hc_str "$2") })"
    else _hc dispatch movetoworkspacesilent "$1,$2"; fi
}

# hc_pin <window>                         == hyprctl dispatch pin <window>   (toggle)
hc_pin() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.window.pin({ window = $(_hc_str "$1") })"
    else _hc dispatch pin "$1"; fi
}

# hc_focuswindow <window>                 == hyprctl dispatch focuswindow <window>
hc_focuswindow() {
    if hc_is_lua; then _hc_lua_dispatch "hl.dsp.focus({ window = $(_hc_str "$1") })"
    else _hc dispatch focuswindow "$1"; fi
}
