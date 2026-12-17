#
# ~/.bashrc
#

# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# Omarchy default aliases and functions (if on an Omarchy machine);
# everything below overrides them
[[ -n $OMARCHY_PATH && -r $OMARCHY_PATH/default/bash/rc ]] && source "$OMARCHY_PATH/default/bash/rc"

# history
HISTCONTROL='ignoredups'
HISTSIZE=5000
HISTFILESIZE=5000

# environemnt variables
export EDITOR='vim'
export GREP_COLOR='1;36'
export LSCOLORS='ExGxbEaECxxEhEhBaDaCaD'
export MANPAGER='less'
export PAGER='less'
export TZ='Europe/London'
export VISUAL='vim'
export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--preview-window hidden'
export RIPGREP_CONFIG_PATH="${HOME}/.ripgreprc"

# less colors
export LESS_TERMCAP_mb=$'\e[1;31m'
export LESS_TERMCAP_md=$'\e[1;31m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[1;33;44m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[4;1;32m'
export LESS_TERMCAP_mr=$'\e[7m'
export LESS_TERMCAP_mh=$'\e[2m'
export LESS_TERMCAP_ZN=$'\e[74m'
export LESS_TERMCAP_ZV=$'\e[75m'
export LESS_TERMCAP_ZO=$'\e[73m'
export LESS_TERMCAP_ZW=$'\e[75m'

# path
export PATH="${HOME}/.local/bin:${PATH}"

# shell options
shopt -s cdspell
shopt -s checkwinsize
shopt -s extglob
shopt -s autocd
shopt -s dirspell

alias ls='ls -p --color=auto'
alias ll='ls -lap --color=auto'
alias grep='grep --color=auto'
alias x='exit'
alias cc='clear'
alias g='git'
alias gs='git st'
alias gd='git df'
alias gds='git dfs'
alias gl='git lg'
alias gap='git ap'
alias ll='ls -la'
alias vim='nvim'

alias mcp='mvn clean package'
alias mci='mvn clean install'
alias mcv='mvn clean verify'

# sys-agnostic copy
copy() {
    pbcopy 2>/dev/null ||
        wl-copy 2>/dev/null ||
        xsel 2>/dev/null
}

# truecolor test
rainbow() {
    local i r g b
    for ((i = 0; i < 77; i++)); do
        r=$((255 - (i * 255 / 76)))
        g=$((i * 510 / 76))
        b=$((i * 255 / 76))
        ((g > 255)) && g=$((510 - g))
        printf '\033[48;2;%d;%d;%dm ' "$r" "$g" "$b"
    done
    printf '\e[0m\n'
}

source "$HOME/.bash_completion"
