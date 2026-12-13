<!--
  Arch Linux Hyprland dotfiles · Noctalia Shell · Hyprland Lua config · Kitty · Neovim (LazyVim) · Yazi · Zsh · GNU Stow · one-line installer
-->
<div align="center">

<img src="assets/og.png" alt="Arch Linux Hyprland dotfiles with Noctalia Shell, Kitty, Neovim, Yazi and Zsh" width="100%">

# Hyprland + Noctalia dotfiles

**Arch Linux rice: Hyprland (Lua config), Noctalia Shell, Kitty, Neovim, Yazi and Zsh. Installs with one command.**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logoColor=black)](https://hyprland.org)
[![Neovim](https://img.shields.io/badge/Neovim-57A143?style=for-the-badge&logo=neovim&logoColor=white)](https://neovim.io)
[![Zsh](https://img.shields.io/badge/Zsh-F15A24?style=for-the-badge&logo=zsh&logoColor=white)](https://www.zsh.org)
[![Stars](https://img.shields.io/github/stars/deviengeorge/dotfiles?style=for-the-badge&color=ffafd2&labelColor=1d1619)](https://github.com/deviengeorge/dotfiles/stargazers)
[![Last commit](https://img.shields.io/github/last-commit/deviengeorge/dotfiles?style=for-the-badge&color=8cd5b3&labelColor=1d1619)](https://github.com/deviengeorge/dotfiles/commits/main)

[Preview](#-preview) · [Install](#-install) · [Stack](#-stack) · [Keybinds](#%EF%B8%8F-keybinds) · [Structure](#-structure)

</div>

## 📸 Preview

![Hyprland desktop with Kitty running fastfetch and Neovim editing the Lua keybinds, Noctalia theme](assets/desktop.webp)

## ⚡ Install

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)
```

What it does:

1. Installs the packages with `pacman` (asks for your password).
2. Installs oh-my-zsh, zsh-autosuggestions and zsh-syntax-highlighting.
3. Clones this repo to `~/dotfiles`.
4. Moves any config it would overwrite to `~/.dotfiles-backup/<date>/`.
5. Links every config into `~` with GNU Stow.
6. Copies the keyd config to `/etc/keyd` (Caps Lock = Fn layer).
7. Installs the extras: [padnum](https://github.com/deviengeorge/padnum), [battery-buddy](https://github.com/deviengeorge/battery-buddy) and [wallpick](https://github.com/deviengeorge/wallpick).

Options:

```bash
# Only link the configs, install nothing
SKIP_PACKAGES=1 bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)

# Skip padnum, battery-buddy and wallpick
SKIP_EXTRAS=1 bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)

# Set the name battery-buddy calls you
BUDDY_NAME="Sara" bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)

# Clone somewhere else
DOTFILES_DIR=~/src/dotfiles bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)
```

<details>
<summary>Manual install</summary>

```bash
git clone https://github.com/deviengeorge/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow $(ls -d */ | grep -v system) -t ~   # all (system/ goes to /etc by hand)
stow hypr -t ~                                          # one
stow -D hypr -t ~                                       # remove links
```

</details>

## 🧩 Stack

| | Tool | Notes |
|---|---|---|
| 🪟 Compositor | [Hyprland](https://hyprland.org) | Lua config (0.56+), 9 animation presets, laptop and external monitor scripts |
| 🐚 Desktop shell | [Noctalia](https://github.com/noctalia-dev/noctalia-shell) | Bar, launcher, notifications, wallpaper and Material You colors |
| 💻 Terminal | [Kitty](https://sw.kovidgoyal.net/kitty) | Colors follow the Noctalia theme |
| ✍️ Editor | [Neovim](https://neovim.io) | LazyVim with Neogit and Snacks explorer |
| 📁 Files | [Yazi](https://yazi-rs.github.io) | Noctalia flavor |
| ⌨️ Shell | Zsh | oh-my-zsh, Starship, fzf |
| 📊 Fetch | [Fastfetch](https://github.com/fastfetch-cli/fastfetch) | Several layouts in `themes/` |
| 🖼️ Wallpapers | [wallpick](https://github.com/deviengeorge/wallpick) | `Alt + W`: Quickshell carousel over `~/Pictures/wallpapers`, light/dark tabs, sets via Noctalia |
| 🏝️ Dynamic island | Quickshell | Top-center popups: `focus 25` timer, `remind 20m "standup"`, Claude Code hook |
| 🔢 Touchpad numpad | [padnum](https://github.com/deviengeorge/padnum) | Hold a key, touchpad becomes a numpad with volume and brightness sliders |
| 🔋 Battery popups | [battery-buddy](https://github.com/deviengeorge/battery-buddy) | Funny low-battery popups that call you by name |
| 😀 Emoji | hypremoji | Emoji picker style |
| ⌨️ Keyboard | [keyd](https://github.com/rvaiya/keyd) | Tap Caps = Caps Lock, hold Caps = Fn layer |
| 🚀 Launcher | [Fuzzel](https://codeberg.org/dnkl/fuzzel) | `Super + D` |

## ⌨️ Keybinds

Press `Super + /` for the full cheatsheet.

| Key | Action |
|---|---|
| `Super + Return` | Terminal |
| `Super + D` | App launcher |
| `Super + B` | Browser |
| `Super + E` | File manager |
| `Super + Q` | Close window |
| `Super + Shift + F` | Fullscreen |
| `Super + V` | Clipboard |
| `Super + .` | Emoji picker |
| `Super + ,` | Noctalia settings |
| `Super + L` | Lock screen |
| `Super + X` | Session menu |
| `Super + Shift + T` | Light / dark theme |
| `Super + Shift + A` | Animations menu |
| `Super + P` | Display profiles |
| `Super + Ctrl + S` / `A` | Move workspace to external / laptop monitor |
| `Alt + W` | Wallpaper picker |
| `Ctrl + Alt + W` | Random wallpaper |
| `Print` | Screenshot and annotate |
| `Super + Shift + Print` | Screenshot an area |
| `Super + 1-0` | Switch workspace |
| `Super + Shift + 1-0` | Move window to workspace |

## 🗂️ Structure

Each folder is a Stow package that mirrors `~`:

```
dotfiles/
├── hypr/       ~/.config/hypr       Hyprland: Lua config, keybinds, rules, scripts, animations
├── noctalia/   ~/.config/noctalia   Noctalia Shell
├── kitty/      ~/.config/kitty      Terminal and themes
├── nvim/       ~/.config/nvim       LazyVim config
├── yazi/       ~/.config/yazi       File manager and flavor
├── fastfetch/  ~/.config/fastfetch  Fetch layouts
├── noctalia-tools/  ~/bin             Bar helpers: kitty font size, update count, restart/sync
├── island/     ~/.config/quickshell/island + ~/.local/bin   Dynamic island, focus, remind
├── hypremoji/  ~/.config/hypremoji  Emoji picker style
├── monitor-manager/  ~/.config/quickshell/monitor-manager   Monitor panel
├── scripts/    ~/.local/bin         notify (Telegram; keys in ~/.zsh_secrets)
├── system/     /etc (copied)        keyd config
├── zsh/        ~/.zshrc ~/.zshenv ~/.zprofile ~/.zsh/
└── install.sh  One-line installer
```

### Secrets

API keys go in `~/.zsh_secrets`, which `.zshrc` loads and git ignores:

```bash
echo "export EXA_API_KEY='...'"        >> ~/.zsh_secrets
echo "export TELEGRAM_BOT_TOKEN='...'" >> ~/.zsh_secrets   # for notify
echo "export TELEGRAM_CHAT_ID='...'"   >> ~/.zsh_secrets
chmod 600 ~/.zsh_secrets
```

### Adding a package

```bash
mkdir -p ~/dotfiles/btop/.config
mv ~/.config/btop ~/dotfiles/btop/.config/
cd ~/dotfiles && stow btop -t ~
```

## 🙏 Credits

Started from [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots), then rebuilt for Noctalia Shell and the Hyprland Lua config.

<div align="center"><sub>If this helped you, a ⭐ helps others find it.</sub></div>
