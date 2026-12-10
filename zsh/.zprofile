#if [ -z "${DISPLAY}" ] && [ "${XDG_VTNR}" -eq 1 ]; then
#       Hyprland
#fi

# Start Niri on TTY2 (switch with Ctrl+Alt+F2)
if [ -z "${WAYLAND_DISPLAY}" ] && [ "${XDG_VTNR}" -eq 2 ]; then
    exec niri
fi


# Added by Antigravity CLI installer
export PATH="/home/devo/.local/bin:$PATH"
