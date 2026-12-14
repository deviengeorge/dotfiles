-- Window and layer rules. Later rules win.

local function rule(match, props)
    props.match = match
    hl.window_rule(props)
end

local groups = {
    browser = "^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr|[Ff]irefox-bin|[Gg]oogle-chrome(-beta|-dev|-unstable)?|chrome-.+-Default|[Cc]hromium|[Mm]icrosoft-edge(-stable|-beta|-dev|-unstable)|Brave-browser(-beta|-dev|-unstable)?|[Tt]horium-browser|[Cc]achy-browser|zen-alpha|zen)$",
    editor = "^(codium|codium-url-handler|VSCodium|VSCode|code|code-url-handler|jetbrains-.+|dev.zed.Zed|antigravity)$",
    chat = "^([Dd]iscord|[Ww]ebCord|[Vv]esktop|[Ff]erdium|[Ww]hatsapp-for-linux|org.telegram.desktop|io.github.tdesktop_x64.TDesktop|teams-for-linux|im.riot.Riot|Element)$",
    media = "^([Aa]udacious|[Mm]pv|vlc)$",
    files = "^([Tt]hunar|org.gnome.Nautilus|[Pp]cmanfm-qt|app.drey.Warp)$",
    terminal = "^(Alacritty|kitty|kitty-dropterm)$",
    settings = "^(wihotspot(-gui)?|[Bb]aobab|org.gnome.[Bb]aobab|gnome-disks|file-roller|org.gnome.FileRoller|nm-applet|nm-connection-editor|blueman-manager|pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol|qt5ct|qt6ct|xdg-desktop-portal-gtk|org.kde.polkit-kde-authentication-agent-1|[Rr]ofi|btrfs-assistant|timeshift-gtk)$",
    viewer = "^(gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter|evince|eog|org.gnome.Loupe)$",
    wallpaper = "^([Ww]aytrogen)$",
}
local settings_titles = "^(ROG Control|Kvantum Manager)$"

-- Opacity: "focused unfocused"
rule({ class = groups.browser }, { opacity = "0.99 0.8" })
rule({ class = groups.editor }, { opacity = "0.95 0.9" })
rule({ class = groups.chat }, { opacity = "0.94 0.86" })
rule({ class = groups.media }, { opacity = "1.0 1.0", no_blur = true })
rule({ class = groups.files }, { opacity = "0.9 0.8" })
rule({ class = groups.terminal }, { opacity = "0.9 0.7" })
rule({ class = groups.settings }, { opacity = "0.8 0.7" })
rule({ title = settings_titles }, { opacity = "0.8 0.7" })
rule({ class = groups.viewer }, { opacity = "1.0 1.0" })
rule({ class = groups.wallpaper }, { opacity = "0.9 0.7" })
rule({ class = "^(gedit|org.gnome.TextEditor|mousepad)$" }, { opacity = "0.8 0.7" })
rule({ class = "^(deluge|seahorse)$" }, { opacity = "0.9 0.8" })
rule({ class = [[^(virt-manager|\.virt-manager-wrapped|virt-viewer|remote-viewer)$]] }, { opacity = "1.0 1.0" })

-- Floating windows
local medium = "(monitor_w*0.7) (monitor_h*0.7)"
rule({ class = groups.settings }, { float = true, center = true, size = medium })
rule({ title = settings_titles }, { float = true, center = true, size = medium })
rule({ class = groups.wallpaper }, { float = true, center = true, size = medium })
rule({ class = groups.viewer }, { float = true, center = true })
rule({ class = "^(nwg-displays|nwg-look)$" }, { float = true, center = true })
rule({ class = "^([Ff]erdium)$" }, { float = true, center = true, size = "(monitor_w*0.6) (monitor_h*0.7)" })
rule({ class = "([Zz]oom|onedriver|onedriver-launcher|org.gnome.Calculator|com.github.rafostar.Clapper|[Qq]alculate-gtk)" }, { float = true })
rule({ class = "^(mpv)$" }, { float = false }) -- tile instead of covering other windows
rule({ class = "^([Ww]hatsapp-for-linux|ZapZap|com.rtosta.zapzap)$" }, { center = true, size = "(monitor_w*0.6) (monitor_h*0.7)" })
rule({ title = "^(Keybindings)$" }, { center = true })
rule({ title = "^(Picture-in-Picture)$" }, {
    float = true,
    pin = true,
    keep_aspect_ratio = true,
    move = "72% 7%",
    size = "(monitor_w*0.3) (monitor_h*0.3)",
    opacity = "1.0 1.0",
})

-- Dialogs and popups
local dialog = "(monitor_w*0.7) (monitor_h*0.6)"
rule({ title = "^(Add Folder to Workspace|Save As)$" }, { float = true, center = true, size = dialog })
rule({ initial_title = "(Open Files)" }, { float = true, size = dialog })
rule({ title = "^(Authentication Required)$" }, { float = true, center = true })
rule({ class = "^(hyprland-donate-screen)$" }, { float = true, center = true })
rule({ class = "^(yad)$" }, { float = true, center = true, size = "(monitor_w*0.2) (monitor_h*0.2)" })
rule({ title = "^(SDDM Background)$" }, { float = true, center = true, size = "(monitor_w*0.16) (monitor_h*0.12)" })
rule({ class = "^(thunar)$", title = "^(File Operation Progress)$" }, { float = true, center = true, size = "(monitor_w*0.26) (monitor_h*0.18)" })
rule({ class = "(codium|codium-url-handler|VSCodium)", title = "negative:(.*codium.*|.*VSCodium.*)" }, { float = true })
rule({ class = "^(com.heroicgameslauncher.hgl)$", title = "negative:(Heroic Games Launcher)" }, { float = true })
rule({ class = "^([Ss]team)$", title = "negative:^([Ss]team)$" }, { float = true })

-- wlctl wifi popup
rule({ class = "^(wlctl)$" }, { float = true, size = "1400 900", stay_focused = true, dim_around = true, suppress_event = "maximize fullscreen" })

-- Misc
rule({ fullscreen = true }, { idle_inhibit = "fullscreen" })
rule({ class = "^(gamescope)$" }, { no_blur = true, fullscreen = false })
rule({ class = "^(jetbrains-*)" }, { no_initial_focus = true })
rule({ title = "^(wind.*)$" }, { no_initial_focus = true })

-- Layers
for _, namespace in ipairs({ "rofi", "launcher", "notifications", "quickshell:overview", "wallpick" }) do
    hl.layer_rule({ match = { namespace = namespace }, blur = true })
end
hl.layer_rule({ match = { namespace = "quickshell:overview" }, ignore_alpha = 0.5 })
hl.layer_rule({ match = { namespace = "wallpick" }, no_anim = true }) -- open instantly
