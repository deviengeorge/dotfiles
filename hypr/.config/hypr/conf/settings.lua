-- Behaviour: layout, input, gestures, misc.

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

hl.config({
    general = { layout = "dwindle", resize_on_border = true },
    dwindle = { preserve_split = true, special_scale_factor = 1.0 },
    master = { new_status = "master", new_on_top = true, mfact = 0.5 },

    input = {
        kb_layout = "us,ara",
        kb_options = "grp:win_space_toggle",
        repeat_rate = 50,
        repeat_delay = 300,
        numlock_by_default = true,
        follow_mouse = 1,
        float_switch_override_focus = false,
        touchpad = {
            disable_while_typing = true,
            natural_scroll = true,
            scroll_factor = 0.6,
            clickfinger_behavior = false,
            middle_button_emulation = false,
            tap_to_click = true,
            drag_lock = false,
        },
        touchdevice = { enabled = true },
        -- keys typed via wtype must not inherit the held Left Ctrl (touchpad numpad)
        virtualkeyboard = { share_states = 0 },
    },

    gestures = {
        workspace_swipe_distance = 500,
        workspace_swipe_invert = true,
        workspace_swipe_min_speed_to_force = 30,
        workspace_swipe_cancel_ratio = 0.5,
        workspace_swipe_create_new = true,
        workspace_swipe_forever = true,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        vrr = 2,
        mouse_move_enables_dpms = false,
        key_press_enables_dpms = false,
        enable_swallow = false,
        swallow_regex = "^(kitty)$",
        focus_on_activate = false,
        initial_workspace_tracking = 0,
        middle_click_paste = false,
        enable_anr_dialog = true,
        anr_missed_pings = 15,
        allow_session_lock_restore = true, -- survive lock screen crash on resume
        on_focus_under_fullscreen = 1,     -- new window takes over fullscreen
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles = true,
        pass_mouse_when_bound = false,
        hide_special_on_workspace_change = true,
    },

    xwayland = { enabled = true, force_zero_scaling = true },
    render = { direct_scanout = 0 },

    cursor = {
        sync_gsettings_theme = true,
        no_hardware_cursors = 1,
        enable_hyprcursor = false,
        warp_on_change_workspace = 2,
        no_warps = false,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down", action = function()
    hl.dispatch(hl.dsp.exec_cmd(scripts .. "/window/toggle-show-desktop.sh"))
end })
