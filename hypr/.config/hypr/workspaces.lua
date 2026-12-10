-- workspaces.conf
-- Translated from workspaces.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #

-- *********************************************************** #
--
-- NOTE: This will be overwritten by NWG-Displays
-- once you use and click apply.
--
-- *********************************************************** #

-- You can set workspace rules to achieve workspace-specific behaviors.
-- For instance, you can define a workspace where all windows are drawn without borders or gaps.

-- https://wiki.hyprland.org/Configuring/Workspace-Rules/

-- Laptop (eDP-1) gets 1, external monitor (HDMI-A-1) gets 2-9
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "5", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "6", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "8", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "9", monitor = "HDMI-A-1" })

-- example rules (from wiki)
-- workspace = 3, rounding:false, decorate:false
-- workspace = name:coding, rounding:false, decorate:false, gapsin:0, gapsout:0, border:false, decorate:false, monitor:DP-1
-- workspace = 8,bordersize:8
-- workspace = name:Hello, monitor:DP-1, default:true
-- workspace = name:gaming, monitor:desc:Chimei Innolux Corporation 0x150C, default:true
-- workspace = 5, on-created-empty:[float] firefox
-- workspace = special:scratchpad, on-created-empty:foot

hl.workspace_rule({ workspace = "special", gaps_in = 8, gaps_out = 16 })

-- Monitor focus switching (Super + Left/Right Shift)
hl.bind("SUPER + Shift_L", hl.dsp.focus({ monitor = "eDP-1" }), { description = "focus laptop screen" })
hl.bind("SUPER + Shift_R", hl.dsp.focus({ monitor = "HDMI-A-1" }), { description = "focus external screen" })

-- Move window to monitor (Super + Ctrl + Left/Right Shift)
hl.bind("SUPER + CTRL + Shift_L", hl.dsp.window.move({ monitor = "eDP-1" }), { description = "move window to laptop screen" })
hl.bind("SUPER + CTRL + Shift_R", hl.dsp.window.move({ monitor = "HDMI-A-1" }), { description = "move window to external screen" })

-- Swap workspaces between monitors
hl.bind("SUPER + S", hl.dsp.workspace.swap_monitors({ monitor1 = "eDP-1", monitor2 = "HDMI-A-1" }), { description = "swap workspaces between screens" })
