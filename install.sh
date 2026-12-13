#!/usr/bin/env bash
# One-line install:
#   bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/dotfiles/main/install.sh)
# Options (env vars):
#   DOTFILES_DIR=~/dotfiles   where to clone
#   SKIP_PACKAGES=1           only link configs, install nothing
#   SKIP_EXTRAS=1             skip padnum, battery-buddy and wallpick
#   BUDDY_NAME="Sara"         name battery-buddy calls you
set -euo pipefail

REPO="https://github.com/deviengeorge/dotfiles.git"
DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
PKGS=(git hypr kitty noctalia nvim fastfetch yazi zsh noctalia-tools island hypremoji monitor-manager scripts)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }

[ -f /etc/arch-release ] || say "Not Arch Linux: package install will be skipped."

# 1. Packages
if [ -z "${SKIP_PACKAGES:-}" ] && command -v pacman >/dev/null; then
  say "Installing packages (pacman asks for your password)"
  sudo pacman -S --needed --noconfirm git stow hyprland kitty zsh neovim yazi fastfetch \
    noctalia quickshell fuzzel libvips starship fzf ripgrep fd zoxide ttf-jetbrains-mono-nerd \
    keyd pacman-contrib bat eza lsd git-delta lazygit lazydocker atuin direnv dust duf tldr
fi

# 2. oh-my-zsh + plugins used by .zshrc
if [ -z "${SKIP_PACKAGES:-}" ]; then
  [ -d "$HOME/.oh-my-zsh" ] || RUNZSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  ZC="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
  [ -d "$ZC/zsh-autosuggestions" ] || git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZC/zsh-autosuggestions"
  [ -d "$ZC/fzf-tab" ] || git clone --depth 1 https://github.com/Aloxaf/fzf-tab "$ZC/fzf-tab"
  [ -d "$ZC/zsh-syntax-highlighting" ] || git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZC/zsh-syntax-highlighting"
fi

# 3. Clone or update
if [ -d "$DIR/.git" ]; then
  say "Updating $DIR"; git -C "$DIR" pull --ff-only
else
  say "Cloning into $DIR"; git clone --depth 1 "$REPO" "$DIR"
fi
cd "$DIR"

# 4. Move existing files that would block stow into a backup folder
for p in "${PKGS[@]}"; do
  while IFS= read -r f; do
    t="$HOME/$f"
    if [ -e "$t" ] && [ ! -L "$t" ]; then
      mkdir -p "$BACKUP/$(dirname "$f")"; mv "$t" "$BACKUP/$f"
    fi
  done < <(cd "$p" && find . -mindepth 1 \( -type f -o -type l \) -printf '%P\n')
done
[ -d "$BACKUP" ] && say "Old files saved in $BACKUP"

# 5. Link
# Real dirs first, so stow links files inside them instead of whole folders
mkdir -p "$HOME/.config/systemd/user" "$HOME/.config/quickshell" "$HOME/.local/bin" "$HOME/bin"
say "Linking: ${PKGS[*]}"
stow --restow -t "$HOME" "${PKGS[@]}"
systemctl --user daemon-reload 2>/dev/null || true
command -v ya >/dev/null && (cd "$HOME/.config/yazi" && ya pkg install) || true   # restore locked yazi plugins

# 6. keyd (Caps = Fn layer) lives in /etc, so it is copied, not linked
if [ -z "${SKIP_PACKAGES:-}" ] && command -v keyd >/dev/null; then
  say "Installing keyd config (asks for your password)"
  sudo install -Dm644 system/keyd/default.conf /etc/keyd/default.conf
  sudo systemctl enable --now keyd
  sudo keyd reload
fi

# 7. Extras, each in its own repo
if [ -z "${SKIP_EXTRAS:-}" ]; then
  say "Installing padnum (touchpad numpad)"
  curl -fsSL https://raw.githubusercontent.com/deviengeorge/padnum/main/install.sh | sh
  say "Installing battery-buddy (low-battery popups)"
  BUDDY_NAME="${BUDDY_NAME:-}" bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/battery-buddy/main/install.sh)
  say "Installing wallpick (Alt+W wallpaper picker)"
  bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/wallpick/main/install.sh)
fi

say "Done. Log out and pick Hyprland, or run: exec zsh"
