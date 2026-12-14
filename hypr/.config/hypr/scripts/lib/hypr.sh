# shellcheck shell=bash
# Hyprland actions for scripts (Lua config manager). Source, don't run:
#   . "$(dirname "$0")/../lib/hypr.sh"

_hypr_dispatch() { hyprctl dispatch "$1"; }

# hypr_workspace <id>
hypr_workspace() { _hypr_dispatch "hl.dsp.focus({ workspace = $1 })"; }

# hypr_move_workspace <monitor>: move the current workspace there
hypr_move_workspace() { _hypr_dispatch "hl.dsp.workspace.move({ monitor = \"$1\" })"; }

# hypr_layout <message>
hypr_layout() { _hypr_dispatch "hl.dsp.layout(\"$*\")"; }

# hypr_dpms on|off <monitor>
hypr_dpms() { _hypr_dispatch "hl.dsp.dpms({ action = \"$1\", monitor = \"$2\" })"; }

# hypr_exec <workspace> <command> [fullscreen]: launch without switching to it
hypr_exec() {
    local rules="workspace = \"$1 silent\""
    [ "${3:-}" = fullscreen ] && rules+=", fullscreen = true"
    _hypr_dispatch "hl.dsp.exec_cmd(\"$2\", { $rules })"
}

# hypr_monitor_on <name> <mode> <position>
# disabled = false is required: hl.monitor merges, so an earlier disable would stick.
hypr_monitor_on() {
    hyprctl eval "hl.monitor({ output = \"$1\", disabled = false, mode = \"$2\", position = \"$3\", scale = 1 })"
}

# hypr_monitor_off <name>
hypr_monitor_off() { hyprctl eval "hl.monitor({ output = \"$1\", disabled = true })"; }

# hypr_key_repeat <rate> <delay>
hypr_key_repeat() { hyprctl eval "hl.config({ input = { repeat_rate = $1, repeat_delay = $2 } })"; }
