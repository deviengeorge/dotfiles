-- LaptopDisplay.lua
-- Translated from UserConfigs/LaptopDisplay.conf (hyprlang) for the Hyprland 0.56+ Lua config.
--
-- NOTE, THIS FILE IS BEING USED by disabling Laptop display monitor behaviour when closing lid.
-- See notes on Laptops.conf
--
-- UserScripts/kbd-font-watch.sh comments out a stale `monitor = eDP-1, disable` line in
-- LaptopDisplay.conf with sed, so the .conf stays the source of truth and is read through the
-- hyprlang bridge. Today it contains:
--
--   monitor = eDP-1, 1920x1080, 0x0, 1
--
-- i.e. hl.monitor({ output = "eDP-1", mode = "1920x1080", position = "0x0", scale = 1 })

local HOME = os.getenv("HOME")

require("lib.hyprlang").monitors(HOME .. "/.config/hypr/UserConfigs/LaptopDisplay.conf")
