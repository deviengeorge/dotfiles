-- 01-UserDefaults.conf
-- Translated from UserConfigs/01-UserDefaults.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #

-- This is a file where you put your own default apps, default search Engine etc

-- Set your default editor here uncomment and reboot to take effect.
-- NOTE, this will be automatically uncommented if you select neovim or vim to your default editor
hl.env("EDITOR", "nvim") -- default editor

-- Define preferred text editor for the KooL Quick Settings Menu (SUPER SHIFT E)
-- script will take the default EDITOR and nano as fallback
local edit = "${EDITOR:-nano}"

-- These two are for UserKeybinds.conf & Waybar Modules
local term = "kitty" -- Terminal
local files = "thunar" -- File Manager

-- Default Search Engine for ROFI Search (SUPER S)
local Search_Engine = '"https://www.google.com/search?q={}"'

-- hyprlang $variables are file-global; in Lua they are exported to the modules that use them.
return { edit = edit, term = term, files = files, Search_Engine = Search_Engine }
