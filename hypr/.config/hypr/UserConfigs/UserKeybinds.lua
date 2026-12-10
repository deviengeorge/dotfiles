-- UserKeybinds.conf
-- Translated from UserConfigs/UserKeybinds.conf (hyprlang) for the Hyprland 0.56+ Lua config.

local HOME = os.getenv("HOME")
-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
-- This is where you put your own keybinds. Be Mindful to check as well ~/.config/hypr/configs/Keybinds.conf to avoid conflict
-- if you think I should replace the Pre-defined Keybinds in ~/.config/hypr/configs/Keybinds.conf , submit an issue or let me know in DC and present me a valid reason as to why, such as conflicting with global shortcuts, etc etc

-- See https://wiki.hyprland.org/Configuring/Keywords/ for more settings and variables
-- See also Laptops.conf for laptops keybinds

-- /* ---- ✴️ Variables ✴️ ---- */  #
local mainMod = "SUPER"
local scriptsDir = HOME .. "/.config/hypr/scripts"
local UserScripts = HOME .. "/.config/hypr/UserScripts"
local UserConfigs = HOME .. "/.config/hypr/UserConfigs"

--  IMPORTANT: If you want to remap and existing keybind you MUST unbindd it first

-- The bindings are CASE SENSITIVE. We suggest you copy the exisitng binding here
--  Then change `bindd` to `unbind`

-- E.g.
-- unbind = $mainMod, Return, Open terminal, exec, $term
-- bindd = $mainMod, Return, Open terminal, exec, ghostty
--
-- unbind = $mainMod, E, file manager, exec, $files
-- bindd = $mainMod, T, file manager, exec, $files

-- If you are ADDING a bindd, make sure you include the description
-- Other the keybind search menu might not show it properly

-- E.g.
-- bindd = $mainMod, Z, My z app, exec APPNAME

-- Clipse clipboard manager (overrides default clipper)
hl.unbind(mainMod .. " + V")
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("noctalia msg panel-toggle clipboard"), { description = "clipboard manager (noctalia)" })
hl.bind("Print", hl.dsp.exec_cmd("noctalia msg screenshot-annotate"), { description = "screenshot + annotate (noctalia)" })

hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(UserScripts .. "/EasyEffectsPreset.sh"), { description = "EasyEffects preset selector" })

-- Toggle the 'whatsapp' special workspace
hl.bind(mainMod .. " + U", hl.dsp.workspace.toggle_special("whatsapp"), { description = "toggle whatsapp workspace" })
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "special:whatsapp" }), { description = "move to whatsapp workspace" })

-- Toggle the 'telegram' special workspace
hl.bind(mainMod .. " + I", hl.dsp.workspace.toggle_special("telegram"), { description = "toggle telegram workspace" })
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.window.move({ workspace = "special:telegram" }), { description = "move to telegram workspace" })

hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.center(), { description = "center floating window" })

-- Rebind blur toggle to B (was ALT+O)

-- File the focused monitor's current wallpaper outside Noctalia's source tree.
hl.bind("CTRL + ALT + SHIFT + W", hl.dsp.exec_cmd(UserScripts .. "/RejectWallpaper.sh"), { description = "not my style wallpaper" })

-- Paste emoji with Ctrl+V (physical V key); keep the current keyboard layout.
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd(UserScripts .. "/EmojiPaste.sh 😂"), { description = "insert laugh emoji" })
hl.bind(mainMod .. " + ALT + O", hl.dsp.exec_cmd(UserScripts .. "/EmojiPaste.sh 🤍"), { description = "insert white heart emoji" })
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd(UserScripts .. "/EmojiPaste.sh 🥺"), { description = "insert pleading emoji" })

-- Slideshow mode - external monitor becomes wallpaper display
hl.bind(mainMod .. " + SHIFT + F12", hl.dsp.exec_cmd(scriptsDir .. "/SlideshowMode.sh"), { description = "toggle slideshow mode" })

-- Move current workspace to the external / back to the laptop monitor
hl.bind(mainMod .. " + CTRL + S", hl.dsp.exec_cmd(UserScripts .. "/MoveWSToExternal.sh"), { description = "move workspace to external monitor" })
hl.bind(mainMod .. " + CTRL + A", hl.dsp.exec_cmd(UserScripts .. "/MoveWSToInternal.sh"), { description = "move workspace to laptop monitor" })

-- For passthrough keyboard into a VM
-- bind = $mainMod ALT, P, submap, passthru
-- submap = passthru
-- to unbind
-- bind = $mainMod ALT, P, submap, reset
-- submap = reset

-- Toggle focused window float/tile
hl.bind(mainMod .. " + ALT + SPACE", hl.dsp.window.float({ action = "toggle" }), { description = "toggle float" })

-- Network manager TUI popup (clipse-style floating kitty)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd([[hyprctl clients -j | grep -q '"class": "wlctl"' && hyprctl dispatch 'hl.dsp.window.close({ window = "class:wlctl" })' || kitty --class wlctl -e wlctl]]), { description = "wifi / network menu" })
hl.bind("ALT + W", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/wallpick"), { description = "wallpaper picker" })

-- Light/dark toggle for whole desktop
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(UserScripts .. "/ThemeToggle.sh"), { description = "toggle light/dark theme" })
