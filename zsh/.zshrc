# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="agnosterzak"

# Load all config files from ~/.zsh/
for config_file (~/.zsh/*.zsh); do
    source $config_file
done

plugins=(
    git
    archlinux
    zsh-autosuggestions
    zsh-syntax-highlighting
    sudo
    docker

    python
    pip
    node
    npm
    yarn
    golang
    rust

    extract           # Universal archive extractor (works with .tar, .zip, .gz, etc.)
    z                 # Jump to frequently used directories
    history           # Enhanced history commands
    command-not-found # Suggests package to install for missing commands
    vscode            # VS Code aliases and shortcuts
)

source $ZSH/oh-my-zsh.sh

# if [[ -z "$TMUX" ]]; then
#   fastfetch -c $HOME/.config/fastfetch/config.jsonc
# fi

# Set-up icons for files/directories in terminal using lsd
alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

# Set-up FZF key bindings (CTRL R for fuzzy history finder)
source <(fzf --zsh)

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

eval "$(starship init zsh)"
export PATH="$HOME/bin:$PATH"

. "$HOME/.local/share/../bin/env"
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"

# opencode
export PATH=/home/devo/.opencode/bin:$PATH

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/devo/.lmstudio/bin"
# End of LM Studio CLI section


export PATH=$PATH:/home/devo/.spicetify

# bun completions
[ -s "/home/devo/.bun/_bun" ] && source "/home/devo/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# pnpm
export PNPM_HOME="/home/devo/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

export PATH="$HOME/.asdf/shims:$PATH"

# NPM global bin (added by Qwen Code installer)
export PATH="$HOME/.npm-global/bin:$PATH"
