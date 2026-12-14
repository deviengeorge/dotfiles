-- Hyprland entry point. https://wiki.hypr.land/

local HOME = os.getenv("HOME")
local config = HOME .. "/.config/hypr"

-- Startup: runs once per session, not on reload.
-- (noctalia-shell runs from its own systemd user unit.)
hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd(config .. "/scripts/session/start-apps.sh")
    hl.exec_cmd(config .. "/scripts/session/watch-external-keyboard.sh")
    hl.exec_cmd(config .. "/scripts/session/watch-slideshow-bar.sh")
    hl.exec_cmd("systembus-notify")
    hl.exec_cmd(HOME .. "/.local/bin/wallpick --index && qs -p " .. HOME .. "/.config/quickshell/wallpick -d") -- Alt+W picker
end)

require("conf.env")
require("conf.settings")
require("conf.appearance")
require("conf.animations")
require("conf.binds")
require("conf.rules")

-- Monitors. LaptopDisplay.conf is edited by scripts/session/watch-external-keyboard.sh; monitors.lua by nwg-displays.
require("lib.hyprlang").monitors(config .. "/LaptopDisplay.conf")
require("monitors")
require("workspaces")

-- Noctalia theme colors, generated. Must stay last to override the wallust borders.
-- Keep the name noctalia-colors.lua here: Noctalia's template-apply.sh greps for it.
local colors = config .. "/noctalia/noctalia-colors.lua"
local file = io.open(colors, "r")
if file then
    file:close()
    require(colors)
end
