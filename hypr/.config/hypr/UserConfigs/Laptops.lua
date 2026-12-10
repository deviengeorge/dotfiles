-- Laptops.conf
-- Translated from UserConfigs/Laptops.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- See https://wiki.hyprland.org/Configuring/Keywords/ for more variable settings
-- These configs are mostly for laptops. This is addemdum to Keybinds.conf

local mainMod = "SUPER"
local scriptsDir = HOME .. "/.config/hypr/scripts"
local UserConfigs = HOME .. "/.config/hypr/UserConfigs"

-- Below are useful when you are connecting your laptop in external display
-- Suggest you edit below for your laptop display
-- From WIKI This is to disable laptop monitor when lid is closed.
-- consult https://wiki.hyprland.org/hyprland-wiki/pages/Configuring/Binds/#switches
-- bindl = , switch:off:Lid Switch,exec,hyprctl keyword monitor "eDP-1, preferred, auto, 1"
-- bindl = , switch:on:Lid Switch,exec,hyprctl keyword monitor "eDP-1, disable"

-- Lid close/open: keep the external monitor usable — turn off ONLY the laptop panel
-- (bar + workspaces migrate to the external via the monitor-manager plugin).
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd(HOME .. "/.config/hypr/UserScripts/LidClose.sh"), { locked = true, description = "lid closed" })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd(HOME .. "/.config/hypr/UserScripts/LidOpen.sh"), { locked = true, description = "lid opened" })

-- Wake display with Super key (works even when DPMS is off)

-- Toggle laptop display on/off (for external monitor use)
hl.bind(mainMod .. " + F7", hl.dsp.exec_cmd(scriptsDir .. "/ToggleLaptopDisplay.sh"), { description = "toggle laptop display" })

-- WARNING! Using this method has some caveats!! USE THIS PART WITH SOME CAUTION!
-- CONS of doing this, is that you need to set up your wallpaper (SUPER W) and choose wallpaper.
-- CAVEATS! Sometimes the Main Laptop Monitor DOES NOT have display that it needs to re-connect your external monitor
-- One work around is to ensure that before shutting down laptop, MAKE SURE your laptop lid is OPEN!!
-- Make sure to comment (put # on the both the bindl = , switch ......) above
-- NOTE: Display for laptop are being generated into LaptopDisplay.conf
-- This part is to be use if you do not want your main laptop monitor to wake up during say wallpaper change etc

-- bindl = , switch:off:Lid Switch,exec,echo "monitor = eDP-1, preferred, auto, 1" > $UserConfigs/LaptopDisplay.conf
-- bindl = , switch:on:Lid Switch,exec,echo "monitor = eDP-1, disable" > $UserConfigs/LaptopDisplay.conf

-- for laptop-lid action (to erase the last entry)
-- exec-once = echo "monitor = eDP-1, preferred, auto, 1" > $HOME/.config/hypr/UserConfigs/LaptopDisplay.conf
