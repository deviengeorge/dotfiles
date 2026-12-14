#!/usr/bin/env bash
# Flip whole desktop light/dark. Noctalia templates repaint gtk/qt/kitty/btop/zen/etc;
# gsettings tells browsers, Electron and libadwaita apps.
# Bar follows via theme.shell_mode = follow (set once in Noctalia).
noctalia msg theme-mode-toggle
mode=$(noctalia msg theme-mode-get)
if [ "$mode" = light ]; then
  gsettings set org.gnome.desktop.interface color-scheme prefer-light
  gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3
  gsettings set org.gnome.desktop.interface icon-theme Papirus
else
  gsettings set org.gnome.desktop.interface color-scheme prefer-dark
  gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
  gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark
fi
# settings.ini fallback (some GTK apps read it)
for f in ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini; do
  if [ "$mode" = light ]; then
    sed -i -e 's/prefer-dark-theme=1/prefer-dark-theme=0/' -e 's/^gtk-theme-name=.*/gtk-theme-name=adw-gtk3/' -e 's/^gtk-icon-theme-name=.*/gtk-icon-theme-name=Papirus/' "$f"
  else
    sed -i -e 's/prefer-dark-theme=0/prefer-dark-theme=1/' -e 's/^gtk-theme-name=.*/gtk-theme-name=adw-gtk3-dark/' -e 's/^gtk-icon-theme-name=.*/gtk-icon-theme-name=Papirus-Dark/' "$f"
  fi
done
herdr server reload-config >/dev/null 2>&1
notify-send -t 1500 "Theme: $mode"
