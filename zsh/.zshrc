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

# sshm completions (must be after oh-my-zsh compinit)
source /home/devo/Projects/sshm/completions/sshm.zsh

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

export GOPATH=$(go env GOPATH)
export PATH=$PATH:$GOPATH/bin

. "$HOME/.local/share/../bin/env"
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"

# opencode
export PATH=/home/devo/.opencode/bin:$PATH
alias opencode='TERM=xterm-256color opencode'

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


# Added by Antigravity CLI installer
export PATH="/home/devo/.local/bin:$PATH"

# Playwright: one shared browser cache + global venv for every project
export PLAYWRIGHT_BROWSERS_PATH="$HOME/.cache/ms-playwright"
export PLAYWRIGHT_PYTHON="$HOME/.venvs/playwright/bin/python"

# Cypress: one shared binary cache for every project and AI coding agent.
export CYPRESS_CACHE_FOLDER="$HOME/.cache/Cypress"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<

alias claude='claude --dangerously-skip-permissions'
alias codex='codex --dangerously-bypass-approvals-and-sandbox'

export PATH="$HOME/.cargo/bin:$PATH"

# dynamic island: report commands that ran 30s+ (~/.config/quickshell/island)
zmodload zsh/datetime
_island_preexec() { _island_cmd=$1; _island_t=$EPOCHSECONDS }
_island_precmd() {
  local rc=$?
  [[ -n $_island_t ]] || return 0
  local d=$(( EPOCHSECONDS - _island_t )); unset _island_t
  (( d >= 30 )) || return 0
  # interactive programs don't count as "finished jobs"
  [[ ${_island_cmd%% *} == (vim|nvim|less|man|ssh|top|htop|btop|claude|yazi|lazygit|tmux|herdr|watch) ]] && return 0
  local t="${d}s"; (( d >= 60 )) && t="$(( d / 60 ))m $(( d % 60 ))s"
  if (( rc == 0 )); then island-ipc notify done "Done · $t" "${_island_cmd[1,60]}" >/dev/null 2>&1 &!
  else island-ipc notify error "Failed ($rc) · $t" "${_island_cmd[1,60]}" >/dev/null 2>&1 &!; fi
  return 0
}
preexec_functions+=(_island_preexec)
precmd_functions=(_island_precmd $precmd_functions)   # first, so $? is the command's

# local secrets, not in repo
[ -f ~/.zsh_secrets ] && source ~/.zsh_secrets
