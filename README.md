# dotfiles

Arch Linux + Hyprland + Noctalia Shell dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Stack

| Component | Tool |
|-----------|------|
| OS | Arch Linux |
| WM | [Hyprland](https://hyprland.org/) |
| Shell (Desktop) | [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell) (Quickshell) |
| Terminal | [Kitty](https://sw.kovidgoyal.net/kitty/) |
| Shell (CLI) | Zsh |
| Editor | [Neovim](https://neovim.io/) |
| Launcher | [Rofi](https://github.com/lbonn/rofi) (Wayland fork) |
| File Manager | [Yazi](https://yazi-rs.github.io/) |
| Fetch | [Fastfetch](https://github.com/fastfetch-cli/fastfetch) |

## Packages

| Package | Contents |
|---------|----------|
| `hypr` | Hyprland config, keybinds, window rules, scripts, animations |
| `kitty` | Kitty terminal config and themes |
| `rofi` | Rofi launcher themes and config |
| `noctalia` | Noctalia Shell settings, colorschemes, plugins |
| `nvim` | Neovim config |
| `fastfetch` | Fastfetch config and logo |
| `yazi` | Yazi file manager config |
| `zsh` | `.zshrc`, `.zprofile`, and `.zsh/` modules (aliases, hooks, etc.) |
| `git` | `.gitconfig` |

## Install

```bash
# Clone
git clone git@github.com:deviengeorge/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Stow everything
stow hypr kitty rofi noctalia nvim fastfetch yazi zsh git -t ~

# Or stow individually
stow hypr -t ~
```

## Unstow

```bash
# Remove symlinks for a package
stow -D hypr -t ~
```

## Adding a new package

```bash
# Example: adding btop
mkdir -p ~/dotfiles/btop/.config
mv ~/.config/btop ~/dotfiles/btop/.config/
cd ~/dotfiles && stow btop -t ~
```

## Key Bindings (Hyprland)

| Key | Action |
|-----|--------|
| `Super + Return` | Terminal (Kitty) |
| `Super + D` | App Launcher (Rofi) |
| `Super + B` | Browser |
| `Super + E` | File Manager |
| `Super + Q` | Close Window |
| `Super + V` | Clipboard |
| `Super + ,` | Noctalia Settings |
| `Super + .` | Emoji Picker |
| `Super + L` | Lock Screen |
| `Super + X` | Session Menu |
| `Super + T` | Theme Switcher (Wallust) |
| `Super + 1-0` | Switch Workspace |
| `Super + Shift + 1-0` | Move to Workspace |
| `Ctrl + Alt + W` | Random Wallpaper |

## Credits

Base config from [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots), cleaned up for Noctalia Shell.
