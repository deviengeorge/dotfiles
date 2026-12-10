-- UserSettings.conf
-- Translated from UserConfigs/UserSettings.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- User Settings
-- This is where you put your own settings as this will not be touched during update
-- if the upgrade.sh is used.

-- refer to Hyprland wiki for more info https://wiki.hyprland.org/Configuring/Variables/
-- NOTE: some settings are in ~/.config/hypr/UserConfigs/UserDecorAnimations.conf
--
-- Look on ~/.config/hypr/configs/SystemSettings.conf to know how to modify this

hl.config({
    misc = {
        key_press_enables_dpms = false,
    },
})
