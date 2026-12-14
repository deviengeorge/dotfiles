-- Environment variables. Changes apply after re-login.

local env = {
    EDITOR = "nvim",

    -- Wayland / XDG
    GDK_BACKEND = "wayland,x11,*",
    QT_QPA_PLATFORM = "wayland;xcb",
    CLUTTER_BACKEND = "wayland",
    XDG_CURRENT_DESKTOP = "Hyprland",
    XDG_SESSION_DESKTOP = "Hyprland",
    XDG_SESSION_TYPE = "wayland",
    MOZ_ENABLE_WAYLAND = "1",
    ELECTRON_OZONE_PLATFORM_HINT = "auto",

    -- Qt
    QT_AUTO_SCREEN_SCALE_FACTOR = "1",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
    QT_QPA_PLATFORMTHEME = "qt6ct",
    QT_QUICK_CONTROLS_STYLE = "org.hyprland.style",

    -- Scaling
    GDK_SCALE = "1",
    QT_SCALE_FACTOR = "1",
    XWAYLAND_NO_GLAMOR = "1",

    -- Cursor
    XCURSOR_THEME = "catppuccin-mocha-mauve-cursors",
    XCURSOR_SIZE = "24",

    -- NVIDIA
    LIBVA_DRIVER_NAME = "nvidia",
    __GLX_VENDOR_LIBRARY_NAME = "nvidia",
    NVD_BACKEND = "direct",
    GSK_RENDERER = "ngl",
    GBM_BACKEND = "nvidia-drm",
    AQ_DRM_DEVICES = "/dev/dri/card1:/dev/dri/card0", -- primary GPU first
}

for name, value in pairs(env) do
    hl.env(name, value)
end
