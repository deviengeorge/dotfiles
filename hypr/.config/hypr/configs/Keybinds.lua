-- Keybinds.conf
-- Translated from configs/Keybinds.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
local defaults = require("UserConfigs.01-UserDefaults") -- $term, $files, ...
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- Default Keybinds - https://wiki.hyprland.org/Configuring/Binds/

local mainMod = "SUPER"
local scriptsDir = HOME .. "/.config/hypr/scripts"
local UserConfigs = HOME .. "/.config/hypr/UserConfigs"
local UserScripts = HOME .. "/.config/hypr/UserScripts"
local ipc = "noctalia msg"

hl.bind("SUPER + comma", hl.dsp.exec_cmd(ipc .. " settings-toggle"), { description = "Noctalia settings" })
-- source = $UserConfigs/01-UserDefaults.conf -> required at the top of this file (as `defaults`)

-- ### COMMON ####
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("pkill fuzzel || fuzzel"), { description = "app launcher" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd('xdg-open "https://"'), { description = "open default browser" })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(ipc .. " panel-toggle clipboard"), { description = "clipboard manager" })
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(defaults.term), { description = "Open terminal" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(defaults.files), { description = "file manager" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "maximize window" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen(), { description = "fullscreen" })

-- ### FEATURES ####
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd(ipc .. " panel-toggle kenn/keybind-cheatsheet:cheatsheet"), { description = "keybind cheatsheet" })
hl.bind("CTRL + ALT + W", hl.dsp.exec_cmd(ipc .. [[ wallpaper-random && noctalia msg notification-show "Wallpaper Changed" ""]]), { description = "random wallpaper" })
hl.bind("CTRL + ALT + P", hl.dsp.exec_cmd([[if [ "$(noctalia msg config-get wallpaper.automation.enabled)" = true ]; then v=false; t=Disabled; else v=true; t=Enabled; fi; noctalia msg config-set wallpaper.automation.enabled $v && noctalia msg notification-show "Wallpaper Rotation $t" ""]]), { description = "toggle wallpaper rotation" })
hl.bind(mainMod .. " + CTRL + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }), { description = "toggle active window opacity" })
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(scriptsDir .. "/Animations.sh"), { description = "animations menu" })
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd(ipc .. " panel-toggle launcher"), { description = "calculator" })
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd(UserScripts .. "/ShellSwitch.sh"), { description = "switch shell noctalia/caelestia" })

-- ### SYSTEM ####
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"), { description = "exit Hyprland" })
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "close active window" })
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(ipc .. " panel-toggle session"), { description = "session menu (power/logout)" })
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(ipc .. " session lock"), { description = "lock screen" })
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd(ipc .. " panel-toggle launcher /emo"), { description = "emoji picker" })

-- ### LAYOUT ####
-- Master
-- Dwindle
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"), { description = "toggle split (dwindle)" })
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pseudo(), { description = "toggle pseudo (dwindle)" })
-- F8 projector key sends SUPER+P
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(ipc .. " panel-toggle micahg/nwg-displays:panel"), { description = "display profiles (nwg-displays)" })
-- Either layout
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(scriptsDir .. "/SplitRatio.sh"), { description = "focused window 30% / back to 50-50" })

-- Cycle windows
hl.bind("ALT + tab", hl.dsp.exec_cmd(ipc .. " window-switcher"), { description = "window switcher" })

-- ### MEDIA / HARDWARE KEYS ####
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. " volume-up"), { repeating = true, locked = true, description = "volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. " volume-down"), { repeating = true, locked = true, description = "volume down" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. " volume-mute"), { locked = true, description = "mute speakers" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. " brightness-up"), { repeating = true, locked = true, description = "brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. " brightness-down"), { repeating = true, locked = true, description = "brightness down" })
hl.bind("code:73", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && " .. scriptsDir .. "/ToggleCamera.sh && " .. ipc .. [[ notification-show "Mic & Camera Toggled" ""]]), { description = "toggle mic + camera" })
hl.bind("xf86Sleep", hl.dsp.exec_cmd("systemctl suspend"), { locked = true, description = "sleep" })
hl.bind("xf86Rfkill", hl.dsp.exec_cmd(scriptsDir .. "/AirplaneMode.sh"), { locked = true, description = "airplane mode" })
-- DEAD BIND, not translated: "xf86AudioPlayPause" is not an xkb keysym, so this bind never fired under
-- hyprlang either (hyprlang registers it silently; Lua rejects it with a config error).
-- XF86AudioPlay below already covers play/pause; the real keysym for KEY_PLAYPAUSE is XF86MediaPlayPause.
-- hl.bind("xf86AudioPlayPause", hl.dsp.exec_cmd(ipc .. " media toggle"), { locked = true, description = "play/pause" })
hl.bind("xf86AudioPause", hl.dsp.exec_cmd(ipc .. " media toggle"), { locked = true, description = "pause" })
hl.bind("xf86AudioPlay", hl.dsp.exec_cmd(ipc .. " media toggle"), { locked = true, description = "play" })
hl.bind("xf86AudioNext", hl.dsp.exec_cmd(ipc .. " media next"), { locked = true, description = "next track" })
hl.bind("xf86AudioPrev", hl.dsp.exec_cmd(ipc .. " media previous"), { locked = true, description = "previous track" })

-- ### SCREENSHOTS ####
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(ipc .. " screenshot-fullscreen --save-to-file --copy-to-clipboard"), { description = "screenshot now" })
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd(ipc .. " screenshot-region --save-to-file --copy-to-clipboard"), { description = "screenshot (area)" })
hl.bind(mainMod .. " + CTRL + Print", hl.dsp.exec_cmd("sleep 5 && " .. ipc .. " screenshot-fullscreen --save-to-file --copy-to-clipboard"), { description = "screenshot in 5s" })
hl.bind(mainMod .. " + CTRL + SHIFT + Print", hl.dsp.exec_cmd("sleep 10 && " .. ipc .. " screenshot-fullscreen --save-to-file --copy-to-clipboard"), { description = "screenshot in 10s" })
hl.bind("ALT + Print", hl.dsp.exec_cmd(ipc .. " screenshot-window --save-to-file --copy-to-clipboard"), { description = "screenshot active window" })

-- ### WINDOW MANAGEMENT ####
-- Resize
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true, description = "resize left (-50)" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true, description = "resize right (+50)" })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true, description = "resize up (-50)" })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true, description = "resize down (+50)" })

-- Move windows
hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.move({ direction = "left" }), { description = "move window left" })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }), { description = "move window right" })
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.move({ direction = "up" }), { description = "move window up" })
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.move({ direction = "down" }), { description = "move window down" })

-- Swap windows
hl.bind(mainMod .. " + ALT + left", hl.dsp.window.swap({ direction = "left" }), { description = "swap window left" })
hl.bind(mainMod .. " + ALT + right", hl.dsp.window.swap({ direction = "right" }), { description = "swap window right" })
hl.bind(mainMod .. " + ALT + up", hl.dsp.window.swap({ direction = "up" }), { description = "swap window up" })
hl.bind(mainMod .. " + ALT + down", hl.dsp.window.swap({ direction = "down" }), { description = "swap window down" })

-- Focus
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }), { description = "focus left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "focus right" })
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }), { description = "focus up" })
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }), { description = "focus down" })

-- Groups

-- ### WORKSPACES ####
hl.bind(mainMod .. " + tab", hl.dsp.focus({ workspace = "m+1" }), { description = "next workspace" })
hl.bind(mainMod .. " + SHIFT + tab", hl.dsp.focus({ workspace = "m-1" }), { description = "previous workspace" })

-- Switch workspaces (code:10 = key 1, etc.)
hl.bind(mainMod .. " + code:10", hl.dsp.focus({ workspace = 1 }), { description = "workspace 1" })
hl.bind(mainMod .. " + code:11", hl.dsp.focus({ workspace = 2 }), { description = "workspace 2" })
hl.bind(mainMod .. " + code:12", hl.dsp.focus({ workspace = 3 }), { description = "workspace 3" })
hl.bind(mainMod .. " + code:13", hl.dsp.focus({ workspace = 4 }), { description = "workspace 4" })
hl.bind(mainMod .. " + code:14", hl.dsp.focus({ workspace = 5 }), { description = "workspace 5" })
hl.bind(mainMod .. " + code:15", hl.dsp.focus({ workspace = 6 }), { description = "workspace 6" })
hl.bind(mainMod .. " + code:16", hl.dsp.focus({ workspace = 7 }), { description = "workspace 7" })
hl.bind(mainMod .. " + code:17", hl.dsp.focus({ workspace = 8 }), { description = "workspace 8" })
hl.bind(mainMod .. " + code:18", hl.dsp.focus({ workspace = 9 }), { description = "workspace 9" })
hl.bind(mainMod .. " + code:19", hl.dsp.focus({ workspace = 10 }), { description = "workspace 10" })

-- Move to workspace
hl.bind(mainMod .. " + SHIFT + code:10", hl.dsp.window.move({ workspace = 1 }), { description = "move to workspace 1" })
hl.bind(mainMod .. " + SHIFT + code:11", hl.dsp.window.move({ workspace = 2 }), { description = "move to workspace 2" })
hl.bind(mainMod .. " + SHIFT + code:12", hl.dsp.window.move({ workspace = 3 }), { description = "move to workspace 3" })
hl.bind(mainMod .. " + SHIFT + code:13", hl.dsp.window.move({ workspace = 4 }), { description = "move to workspace 4" })
hl.bind(mainMod .. " + SHIFT + code:14", hl.dsp.window.move({ workspace = 5 }), { description = "move to workspace 5" })
hl.bind(mainMod .. " + SHIFT + code:15", hl.dsp.window.move({ workspace = 6 }), { description = "move to workspace 6" })
hl.bind(mainMod .. " + SHIFT + code:16", hl.dsp.window.move({ workspace = 7 }), { description = "move to workspace 7" })
hl.bind(mainMod .. " + SHIFT + code:17", hl.dsp.window.move({ workspace = 8 }), { description = "move to workspace 8" })
hl.bind(mainMod .. " + SHIFT + code:18", hl.dsp.window.move({ workspace = 9 }), { description = "move to workspace 9" })
hl.bind(mainMod .. " + SHIFT + code:19", hl.dsp.window.move({ workspace = 10 }), { description = "move to workspace 10" })
hl.bind(mainMod .. " + SHIFT + bracketleft", hl.dsp.window.move({ workspace = "-1" }), { description = "move to previous workspace" })
hl.bind(mainMod .. " + SHIFT + bracketright", hl.dsp.window.move({ workspace = "+1" }), { description = "move to next workspace" })

-- Move silently
hl.bind(mainMod .. " + CTRL + code:10", hl.dsp.window.move({ workspace = 1, follow = false }), { description = "move silently to workspace 1" })
hl.bind(mainMod .. " + CTRL + code:11", hl.dsp.window.move({ workspace = 2, follow = false }), { description = "move silently to workspace 2" })
hl.bind(mainMod .. " + CTRL + code:12", hl.dsp.window.move({ workspace = 3, follow = false }), { description = "move silently to workspace 3" })
hl.bind(mainMod .. " + CTRL + code:13", hl.dsp.window.move({ workspace = 4, follow = false }), { description = "move silently to workspace 4" })
hl.bind(mainMod .. " + CTRL + code:14", hl.dsp.window.move({ workspace = 5, follow = false }), { description = "move silently to workspace 5" })
hl.bind(mainMod .. " + CTRL + code:15", hl.dsp.window.move({ workspace = 6, follow = false }), { description = "move silently to workspace 6" })
hl.bind(mainMod .. " + CTRL + code:16", hl.dsp.window.move({ workspace = 7, follow = false }), { description = "move silently to workspace 7" })
hl.bind(mainMod .. " + CTRL + code:17", hl.dsp.window.move({ workspace = 8, follow = false }), { description = "move silently to workspace 8" })
hl.bind(mainMod .. " + CTRL + code:18", hl.dsp.window.move({ workspace = 9, follow = false }), { description = "move silently to workspace 9" })
hl.bind(mainMod .. " + CTRL + code:19", hl.dsp.window.move({ workspace = 10, follow = false }), { description = "move silently to workspace 10" })
hl.bind(mainMod .. " + CTRL + bracketleft", hl.dsp.window.move({ workspace = "-1", follow = false }), { description = "move silently to previous workspace" })
hl.bind(mainMod .. " + CTRL + bracketright", hl.dsp.window.move({ workspace = "+1", follow = false }), { description = "move silently to next workspace" })

-- Scroll workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "next workspace" })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "previous workspace" })

-- Mouse move/resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "move window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "resize window" })
