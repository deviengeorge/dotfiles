-- WindowRules.conf
-- Translated from UserConfigs/WindowRules.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- For window rules and layerrules
-- See https://wiki.hyprland.org/Configuring/Window-Rules/ for more

-- This file is used to add or overwrite window rules
-- This file will not be modified during dotfiles updates

-- clipse clipboard manager
hl.window_rule({ match = { class = "^(clipse)$" }, float = true })
hl.window_rule({ match = { class = "^(clipse)$" }, size = "900 652" })
hl.window_rule({ match = { class = "^(clipse)$" }, stay_focused = true })
hl.window_rule({ match = { class = "^(clipse)$" }, dim_around = true })
hl.window_rule({ match = { class = "^(clipse)$" }, suppress_event = "maximize fullscreen" })

-- wlctl wifi TUI
hl.window_rule({ match = { class = "^(wlctl)$" }, float = true })
hl.window_rule({ match = { class = "^(wlctl)$" }, size = "1400 900" })
hl.window_rule({ match = { class = "^(wlctl)$" }, stay_focused = true })
hl.window_rule({ match = { class = "^(wlctl)$" }, dim_around = true })
hl.window_rule({ match = { class = "^(wlctl)$" }, suppress_event = "maximize fullscreen" })

-- mpv tiles instead of floating over other windows
hl.window_rule({ match = { class = "^(mpv)$" }, float = false })

-- wallpick wallpaper picker (Quickshell): blur desktop behind, no popin so it opens instantly
hl.layer_rule({ match = { namespace = "wallpick" }, blur = true })
hl.layer_rule({ match = { namespace = "wallpick" }, no_anim = true })
