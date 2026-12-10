-- Laptops.conf
-- Translated from configs/Laptops.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- See https://wiki.hyprland.org/Configuring/Keywords/ for more variable settings
-- These configs are mostly for laptops. This is addemdum to Keybinds.conf

local mainMod = "SUPER"
local scriptsDir = HOME .. "/.config/hypr/scripts"
local UserConfigs = HOME .. "/.config/hypr/UserConfigs"

-- for disabling Touchpad. hyprctl devices to get device name.
local Touchpad_Device = "asue1209:00-04f3:319f-touchpad"

-- binde = , xf86KbdBrightnessDown, exec, $scriptsDir/BrightnessKbd.sh --dec # decrease keyboard brightness
-- binde = , xf86KbdBrightnessUp, exec, $scriptsDir/BrightnessKbd.sh --inc # increase keyboard brightness
-- bind = , xf86Launch1, exec, rog-control-center # ASUS Armory crate button
-- bind = , xf86Launch3, exec, asusctl led-mode -n # FN+F4 Switch keyboard RGB profile
-- bind = , xf86Launch4, exec, asusctl profile -n  # FN+F5 change of fan profiles (Quite, Balance, Performance)
-- binde = , xf86MonBrightnessDown, exec, $scriptsDir/Brightness.sh --dec # decrease monitor brightness
-- binde = , xf86MonBrightnessUp, exec, $scriptsDir/Brightness.sh --inc # increase monitor brightness

-- Screenshot keybindings using F6 (no PrinSrc button)
-- bind = $mainMod, F6, exec, $scriptsDir/ScreenShot.sh --now # screenshot
-- bind = $mainMod SHIFT, F6, exec, $scriptsDir/ScreenShot.sh --area # screenshot (area)
-- bind = $mainMod CTRL, F6, exec, $scriptsDir/ScreenShot.sh --in5 # # screenshot (5 secs delay)
-- bind = $mainMod ALT, F6, exec, $scriptsDir/ScreenShot.sh --in10 # screenshot (10 secs delay)
-- bind = ALT, F6, exec, $scriptsDir/ScreenShot.sh --active # screenshot (active window only)

local TOUCHPAD_ENABLED = true
hl.device({
    name = Touchpad_Device,
    enabled = TOUCHPAD_ENABLED,
})
