-- Gaps, borders, opacity, shadow, blur.

-- wallust writes hyprlang `$colorN = rgb(..)` lines
local wallust = require("lib.hyprlang").vars(os.getenv("HOME") .. "/.config/hypr/wallust/wallust-hyprland.conf")

hl.config({
    general = {
        border_size = 2,
        gaps_in = 8,
        gaps_out = 16,
        col = { active_border = wallust.color12, inactive_border = wallust.color10 },
    },

    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 0.9,
        fullscreen_opacity = 1.0,
        dim_inactive = true,
        dim_strength = 0.1,
        dim_special = 0.8,
        shadow = {
            enabled = true,
            range = 3,
            render_power = 1,
            color = wallust.color12,
            color_inactive = wallust.color10,
        },
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            new_optimizations = true,
            xray = true,
            ignore_opacity = true,
            special = true,
            popups = true,
        },
    },

    group = {
        col = { border_active = wallust.color15 },
        groupbar = { col = { active = wallust.color0 } },
    },
})
