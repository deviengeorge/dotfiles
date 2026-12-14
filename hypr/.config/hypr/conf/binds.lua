-- All keybinds. Descriptions feed the Noctalia keybind cheatsheet (Super + /).

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"
local bin = os.getenv("HOME") .. "/.local/bin"
local ipc = "noctalia msg"

local function bind(keys, action, description, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, action, opts)
end

local function run(keys, command, description, opts)
    bind(keys, hl.dsp.exec_cmd(command), description, opts)
end

local held = { repeating = true, locked = true }
local locked = { locked = true }

-- Apps
run("SUPER + Return", "kitty", "Open terminal")
run("SUPER + E", "thunar", "file manager")
run("SUPER + B", 'xdg-open "https://"', "open default browser")
run("SUPER + D", "pkill fuzzel || fuzzel", "app launcher")
run("SUPER + ALT + C", ipc .. " panel-toggle launcher", "calculator")
run("SUPER + V", ipc .. " panel-toggle clipboard", "clipboard manager (noctalia)")
run("SUPER + period", ipc .. " panel-toggle launcher /emo", "emoji picker")
run("SUPER + SHIFT + E", scripts .. "/input/pick-audio-preset.sh", "EasyEffects preset selector")
run("SUPER + W", [[hyprctl clients -j | grep -q '"class": "wlctl"' && hyprctl dispatch 'hl.dsp.window.close({ window = "class:wlctl" })' || kitty --class wlctl -e wlctl]], "wifi / network menu")

-- Shell and session
run("SUPER + comma", ipc .. " settings-toggle", "Noctalia settings")
run("SUPER + slash", ipc .. " panel-toggle kenn/keybind-cheatsheet:cheatsheet", "keybind cheatsheet")
run("SUPER + L", ipc .. " session lock", "lock screen")
run("SUPER + X", ipc .. " panel-toggle session", "session menu (power/logout)")
run("CTRL + ALT + Delete", "hyprctl dispatch 'hl.dsp.exit()'", "exit Hyprland")
run("SUPER + SHIFT + A", scripts .. "/appearance/pick-animation.sh", "animations menu")
run("SUPER + ALT + S", scripts .. "/appearance/switch-shell.sh", "switch shell noctalia/caelestia")
run("SUPER + SHIFT + T", scripts .. "/appearance/toggle-theme.sh", "toggle light/dark theme")

-- Wallpaper and emoji
run("ALT + W", bin .. "/wallpick", "wallpaper picker")
run("CTRL + ALT + W", ipc .. [[ wallpaper-random && noctalia msg notification-show "Wallpaper Changed" ""]], "random wallpaper")
run("CTRL + ALT + SHIFT + W", scripts .. "/appearance/reject-wallpaper.sh", "not my style wallpaper")
run("CTRL + ALT + P", [[if [ "$(noctalia msg config-get wallpaper.automation.enabled)" = true ]; then v=false; t=Disabled; else v=true; t=Enabled; fi; noctalia msg config-set wallpaper.automation.enabled $v && noctalia msg notification-show "Wallpaper Rotation $t" ""]], "toggle wallpaper rotation")
run("SUPER + ALT + L", scripts .. "/input/paste-emoji.sh 😂", "insert laugh emoji")
run("SUPER + ALT + O", scripts .. "/input/paste-emoji.sh 🤍", "insert white heart emoji")
run("SUPER + ALT + P", scripts .. "/input/paste-emoji.sh 🥺", "insert pleading emoji")

-- Windows
bind("SUPER + Q", hl.dsp.window.close(), "close active window")
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "maximized" }), "maximize window")
bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen(), "fullscreen")
bind("SUPER + ALT + SPACE", hl.dsp.window.float({ action = "toggle" }), "toggle float")
bind("SUPER + SHIFT + C", hl.dsp.window.center(), "center floating window")
bind("SUPER + CTRL + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }), "toggle active window opacity")
bind("SUPER + J", hl.dsp.layout("togglesplit"), "toggle split (dwindle)")
bind("SUPER + SHIFT + P", hl.dsp.window.pseudo(), "toggle pseudo (dwindle)")
run("SUPER + M", scripts .. "/window/toggle-split-ratio.sh", "focused window 30% / back to 50-50")
run("ALT + tab", ipc .. " window-switcher", "window switcher")
bind("SUPER + mouse:272", hl.dsp.window.drag(), "move window", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "resize window", { mouse = true })

-- Focus, move, swap, resize with the arrows
local arrows = {
    { key = "left", x = -50, y = 0, resize = "resize left (-50)" },
    { key = "right", x = 50, y = 0, resize = "resize right (+50)" },
    { key = "up", x = 0, y = -50, resize = "resize up (-50)" },
    { key = "down", x = 0, y = 50, resize = "resize down (+50)" },
}
for _, a in ipairs(arrows) do
    bind("SUPER + " .. a.key, hl.dsp.focus({ direction = a.key }), "focus " .. a.key)
    bind("SUPER + CTRL + " .. a.key, hl.dsp.window.move({ direction = a.key }), "move window " .. a.key)
    bind("SUPER + ALT + " .. a.key, hl.dsp.window.swap({ direction = a.key }), "swap window " .. a.key)
    bind("SUPER + SHIFT + " .. a.key, hl.dsp.window.resize({ x = a.x, y = a.y, relative = true }), a.resize, { repeating = true })
end

-- Workspaces 1-10 (code:10 = key 1)
for ws = 1, 10 do
    local key = "code:" .. (ws + 9)
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = ws }), "workspace " .. ws)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }), "move to workspace " .. ws)
    bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = ws, follow = false }), "move silently to workspace " .. ws)
end
bind("SUPER + SHIFT + bracketleft", hl.dsp.window.move({ workspace = "-1" }), "move to previous workspace")
bind("SUPER + SHIFT + bracketright", hl.dsp.window.move({ workspace = "+1" }), "move to next workspace")
bind("SUPER + CTRL + bracketleft", hl.dsp.window.move({ workspace = "-1", follow = false }), "move silently to previous workspace")
bind("SUPER + CTRL + bracketright", hl.dsp.window.move({ workspace = "+1", follow = false }), "move silently to next workspace")
bind("SUPER + tab", hl.dsp.focus({ workspace = "m+1" }), "next workspace")
bind("SUPER + SHIFT + tab", hl.dsp.focus({ workspace = "m-1" }), "previous workspace")
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "next workspace")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "previous workspace")

-- Special workspaces
for key, name in pairs({ U = "whatsapp", I = "telegram" }) do
    bind("SUPER + " .. key, hl.dsp.workspace.toggle_special(name), "toggle " .. name .. " workspace")
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = "special:" .. name }), "move to " .. name .. " workspace")
end

-- Screens
run("SUPER + P", ipc .. " panel-toggle micahg/nwg-displays:panel", "display profiles (nwg-displays)") -- F8 projector key
run("SUPER + F7", scripts .. "/display/toggle-laptop-screen.sh", "toggle laptop display")
run("SUPER + SHIFT + F12", scripts .. "/display/toggle-slideshow.sh", "toggle slideshow mode")
run("SUPER + CTRL + S", scripts .. "/display/workspace-to-external.sh", "move workspace to external monitor")
run("SUPER + CTRL + A", scripts .. "/display/workspace-to-laptop.sh", "move workspace to laptop monitor")
bind("SUPER + S", hl.dsp.workspace.swap_monitors({ monitor1 = "eDP-1", monitor2 = "HDMI-A-1" }), "swap workspaces between screens")
bind("SUPER + Shift_L", hl.dsp.focus({ monitor = "eDP-1" }), "focus laptop screen")
bind("SUPER + Shift_R", hl.dsp.focus({ monitor = "HDMI-A-1" }), "focus external screen")
bind("SUPER + CTRL + Shift_L", hl.dsp.window.move({ monitor = "eDP-1" }), "move window to laptop screen")
bind("SUPER + CTRL + Shift_R", hl.dsp.window.move({ monitor = "HDMI-A-1" }), "move window to external screen")

-- Lid: only the laptop panel turns off, external stays usable
run("switch:on:Lid Switch", scripts .. "/display/lid-close.sh", "lid closed", locked)
run("switch:off:Lid Switch", scripts .. "/display/lid-open.sh", "lid opened", locked)

-- Screenshots
local shot = " --save-to-file --copy-to-clipboard"
local full = ipc .. " screenshot-fullscreen" .. shot
run("Print", ipc .. " screenshot-annotate", "screenshot + annotate (noctalia)")
run("SUPER + Print", full, "screenshot now")
run("SUPER + SHIFT + Print", ipc .. " screenshot-region" .. shot, "screenshot (area)")
run("SUPER + CTRL + Print", "sleep 5 && " .. full, "screenshot in 5s")
run("SUPER + CTRL + SHIFT + Print", "sleep 10 && " .. full, "screenshot in 10s")
run("ALT + Print", ipc .. " screenshot-window" .. shot, "screenshot active window")

-- Media and hardware keys
run("XF86AudioRaiseVolume", ipc .. " volume-up", "volume up", held)
run("XF86AudioLowerVolume", ipc .. " volume-down", "volume down", held)
run("XF86MonBrightnessUp", ipc .. " brightness-up", "brightness up", held)
run("XF86MonBrightnessDown", ipc .. " brightness-down", "brightness down", held)
run("XF86AudioMute", ipc .. " volume-mute", "mute speakers", locked)
run("xf86AudioPlay", ipc .. " media toggle", "play", locked)
run("xf86AudioPause", ipc .. " media toggle", "pause", locked)
run("xf86AudioNext", ipc .. " media next", "next track", locked)
run("xf86AudioPrev", ipc .. " media previous", "previous track", locked)
run("xf86Sleep", "systemctl suspend", "sleep", locked)
run("xf86Rfkill", scripts .. "/hardware/toggle-airplane-mode.sh", "airplane mode", locked)
run("code:73", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && " .. scripts .. "/hardware/toggle-camera.sh && " .. ipc .. [[ notification-show "Mic & Camera Toggled" ""]], "toggle mic + camera")
