# VeloceOS 6.0 — Bash Fallback Configuration
[[ $- != *i* ]] && return
export PATH="$HOME/.local/bin:$HOME/.local/opt/antigravity:$HOME/.npm-global/bin:$HOME/.cargo/bin:$PATH"
export EDITOR="nvim"
export VISUAL="nvim"

command -v eza >/dev/null 2>&1 && alias ls='eza --icons --group-directories-first' && alias ll='eza -la --icons --group-directories-first'
alias q='quick'
alias qa='quick ask'
alias install-veloceos='/usr/local/bin/quick-install'
alias install-quickos='/usr/local/bin/quick-install'

[ -f /usr/share/bash-completion/completions/quick ] && source /usr/share/bash-completion/completions/quick
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
