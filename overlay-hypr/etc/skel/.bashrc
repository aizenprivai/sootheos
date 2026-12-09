# SootheOS 5.1 Ultimate Hyprland .bashrc (Starship + FZF + Zoxide + Eza + Bat + Neovim)
case $- in
    *i*) ;;
      *) return;;
esac

export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"

HISTCONTROL=ignoreboth
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend checkwinsize

# Modern CLI upgrades
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --color=auto --group-directories-first'
    alias ll='eza -la --color=auto --group-directories-first'
    alias la='eza -a --color=auto --group-directories-first'
    alias lt='eza --tree --level=2 --color=auto'
else
    alias ls='ls --color=auto'
    alias ll='ls -alF'
    alias la='ls -A'
fi

if command -v batcat >/dev/null 2>&1; then
    alias bat='batcat --paging=never'
    alias cat='batcat --paging=never --style=plain'
fi

command -v nvim >/dev/null 2>&1 && alias vim='nvim' && alias vi='nvim'
alias grep='grep --color=auto'
alias info='soothe-info'
alias ai='soothe-ai'
alias agy-full='/usr/local/bin/soothe-ai launch-agy-full'
alias claude-full='/usr/local/bin/soothe-ai launch-claude-full'
alias install-sootheos='sudo /usr/local/bin/soothe-install'

# Fuzzy history search (Ctrl+R) & file finder (Ctrl+T)
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
[ -f /usr/share/doc/fzf/examples/completion.bash ] && source /usr/share/doc/fzf/examples/completion.bash

# Smart directory jumper (z <dir>)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"

# Sleek Starship prompt
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    PS1='\[\e[38;5;111m\]\u@\h\[\e[0m\]:\[\e[38;5;152m\]\w\[\e[0m\]\$ '
fi
