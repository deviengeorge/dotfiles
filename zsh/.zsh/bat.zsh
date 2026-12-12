# bat as cat (plain, no pager) and as the man pager
alias cat='bat -pp'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"
