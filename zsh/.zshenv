# AI agent shells (Claude Code, Codex): bash-style word splitting so
# `for x in $list` / `set -- $var` split like the agents expect.
# Non-interactive + agent only; your own terminal keeps zsh semantics.
if [[ ! -o interactive && -n "$CLAUDECODE$AI_AGENT$CODEX_THREAD_ID$CODEX_SANDBOX$CODEX_MANAGED_BY_NPM" ]]; then
  setopt SH_WORD_SPLIT
fi

# dotnet SDK (user install, no sudo)
export DOTNET_ROOT="$HOME/.dotnet"
case ":$PATH:" in *":$DOTNET_ROOT:"*) ;; *) export PATH="$DOTNET_ROOT:$PATH" ;; esac
