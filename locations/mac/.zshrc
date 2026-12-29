# .zshrc for Uthpalas-Macbook-Pro
# -Uthpala Herath

#------------------------------------------- INITIALIZATION -------------------------------------------

# Deduplicate entries in PATH
typeset -U PATH path

# Completion
autoload -Uz compinit && compinit

# vi mode
bindkey -v
KEYTIMEOUT=1
bindkey '^?' backward-delete-char '^H' backward-delete-char
bindkey '^A' beginning-of-line '^E' end-of-line
bindkey '^[[A' history-beginning-search-backward '^[[B' history-beginning-search-forward
zle-keymap-select() { [[ $KEYMAP == vicmd ]] && printf '\e[2 q' || printf '\e[6 q' }
zle-line-init() { printf '\e[6 q' }
zle -N zle-keymap-select
zle -N zle-line-init

# Turn off mouse, focus, color-scheme and modifyOtherKeys reporting left on by a dropped ssh session
autoload -Uz add-zsh-hook
__reset_term_modes() { printf '\e[?9l\e[?1000l\e[?1001l\e[?1002l\e[?1003l\e[?1005l\e[?1006l\e[?1015l\e[?1016l\e[?1004l\e[?2031l\e[>4m' }
add-zsh-hook precmd __reset_term_modes

# Set up fzf key bindings and fuzzy completion
eval "$(fzf --zsh)"

# Colors for ls and grep
export CLICOLOR=1
alias grep='grep --color=auto'

# Memory
ulimit -s hard

# Load the shell dotfiles
for file in ~/.{path,exports,aliases,functions,extra}; do
  [[ -r "$file" ]] && source "$file"
done
unset file

# MPI variables
export CC="mpicc"
export CXX="mpicxx"
export FC="mpif90"

# PYTHON
export MAMBA_CHANGEPS1=false
# >>> mamba initialize >>>
# !! Contents within this block are managed by 'mamba shell init' !!
export MAMBA_EXE='/Users/ukh/miniforge3/bin/mamba';
export MAMBA_ROOT_PREFIX='/Users/ukh/miniforge3';
__mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
else
    alias mamba="$MAMBA_EXE"  # Fallback on help from mamba activate
fi
unset __mamba_setup
# <<< mamba initialize <<<
mamba activate base
export UV_CACHE_DIR="/Users/ukh/.cache"

# Remove .pyc files
export PYTHONDONTWRITEBYTECODE=1

# ripgrep defaults
[ -f ~/dotfiles/configs/ripgreprc ] && export RIPGREP_CONFIG_PATH=~/dotfiles/configs/ripgreprc

#FZF
export FZF_DEFAULT_COMMAND='rg --files --follow --type-not sql'
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers {} 2>/dev/null || cat {} 2>/dev/null || tree -C {}'"
export FZF_COMPLETION_OPTS="$FZF_CTRL_T_OPTS"
export FZF_CTRL_R_OPTS="
  --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard'"
export FZF_ALT_C_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'tree -C {}'"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
command -v navi >/dev/null && eval "$(navi widget zsh)"
export EDITOR="vim"

# rgf: fuzzy-search inside files, open the match in vim
rgf() {
  local sel
  sel=$(rg --line-number --no-heading --color=always "${1:-}" |
        fzf --ansi --delimiter : --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' --preview-window '+{2}/2') || return
  vim "+$(cut -d: -f2 <<< "$sel")" "${sel%%:*}"
}

# Perl warning fix
export LC_CTYPE=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# history setup
HISTFILE=$HOME/.zhistory
HISTORY_IGNORE='(pwd|ls|cd)'
HISTSIZE=200000
SAVEHIST=100000
setopt extended_history
setopt share_history
setopt hist_ignore_dups
setopt hist_reduce_blanks
setopt hist_ignore_space
setopt hist_expire_dups_first
setopt hist_verify

# HuggingFace
export HF_HOME="/Users/ukh/.cache/huggingface"

# Ollama
export OLLAMA_MODELS="/Users/ukh/.cache/ollama/models"

# XDG_CONFIG_HOME
export XDG_CONFIG_HOME="$HOME/.config"

# Secrets
[ -f ~/.secrets ] && source ~/.secrets

# zioxide
eval "$(zoxide init zsh)"

#------------------------------------------- FUNCTIONS -------------------------------------------

# extract, mkcdr and archive creattion were taken from
# https://gist.github.com/JakubTesarek/8840983
# Easy extract
extract () {
    if [[ -f $1 ]] ; then
        case $1 in
        *.tar.bz2)   tar xvjf $1    ;;
        *.tar.gz)    tar xvzf $1    ;;
        *.bz2)       bunzip2 $1     ;;
        *.rar)       rar x $1       ;;
        *.gz)        gunzip $1      ;;
        *.tar)       tar xvf $1     ;;
        *.tbz2)      tar xvjf $1    ;;
        *.tgz)       tar xvzf $1    ;;
        *.zip)       unzip $1       ;;
        *.Z)         uncompress $1  ;;
        *.7z)        7z x $1        ;;
        *)           echo "don't know how to extract '$1'..." ;;
        esac
    else
        echo "'$1' is not a valid file!"
    fi
}

# Creates an archive from given directory
mktar() { tar cvf  "${1%%/}.tar"     "${1%%/}/"; }
mktgz() { tar cvzf "${1%%/}.tar.gz"  "${1%%/}/"; }
mktbz() { tar cvjf "${1%%/}.tar.bz2" "${1%%/}/"; }

# dump db
# Usage: dump_db <database_name>
dump_db(){
   mysqldump -u uthpala -puthpala1234 $1 > "$1"-`date +%F`.sql
}

# update database
# Usage: update_db <db_name> <file.sql>
update_db(){
   #sed -i 's/utf8mb4_0900_ai_ci/utf8mb4_unicode_ci/g' $2
   mariadb -u uthpala -puthpala1234 -Bse "DROP DATABASE IF EXISTS $1;CREATE DATABASE $1;"
   mariadb -u uthpala -puthpala1234 $1 < $2
}

# yazi cd to directory and return default cursor
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp" || true
    echo -e -n "\x1b[6 q"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# vLLM-metal
function vllm-metal() {
    mamba deactivate 2>/dev/null
    source ~/.venv-vllm-metal/bin/activate
}

#------------------------------------------- PATHS -------------------------------------------

# local bin
export PATH="$HOME/.local/bin:$PATH"

# dotfiles
export PATH="/Users/ukh/dotfiles/:$PATH"
export PATH="/Users/ukh/git/MatSciScripts/:$PATH"

# Matplotlib
export PYTHONPATH="/Users/ukh/dotfiles/configs/matplotlib/:$PYTHONPATH"
export MPLCONFIGDIR="/Users/ukh/dotfiles/configs/matplotlib/"

# FHI-aims
export PATH="/Users/ukh/apps/FHIaims/bin/:$PATH"
export PATH="/Users/ukh/apps/FHIaims/utilities/:$PATH"
export SPECIES_DEFAULTS="/Users/ukh/apps/FHIaims/species_defaults/"
export AIMS_SPECIES_DEFAULTS="/Users/ukh/apps/FHIaims/species_defaults/"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
path=($NVM_DIR/versions/node/*/bin(nOn[1]) $path)
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# ruby
source /opt/homebrew/opt/chruby/share/chruby/chruby.sh
source /opt/homebrew/opt/chruby/share/chruby/auto.sh
chruby ruby-3.4.1

# siesta
export PATH="/Users/ukh/apps/siesta-5.4.2/build/bin/:$PATH"

# >>> DMFTwDFT setup >>>
export PATH="/Users/ukh/apps/DMFTwDFT3/utilities/:$PATH"
export PATH="/Users/ukh/apps/DMFTwDFT3/bin/:$PATH"
export PYTHONPATH="/Users/ukh/apps/DMFTwDFT3/bin/:$PYTHONPATH"
# <<< DMFTwDFT setup <<<

# wannier90
export PATH="/Users/ukh/apps/wannier90/wannier90-3.1.0/:$PATH"

# VASP
export PATH="/Users/ukh/apps/VASP/vasp.5.4.4/bin/:$PATH"

#------------------------------------------- ALIASES -------------------------------------------

alias sudo='sudo '

# asciinema
alias rec='asciinema rec'
alias play='asciinema play'
alias astream='asciinema stream -r'
alias asession='asciinema session -r'

# SSH Connections
alias thorny="ssh -tY ukh0001@ssh.wvu.edu 'ssh -Y ukh0001@trcis001.hpc.wvu.edu'"
alias whitehall="ssh -tY ukh0001@ssh.wvu.edu 'ssh -Y ukh0001@157.182.3.76'"
alias whitehall2="ssh -tY ukh0001@ssh.wvu.edu 'ssh -Y ukh0001@157.182.3.75'"
alias whitehall3="ssh -tY ukh0001@ssh.wvu.edu 'ssh -Y ukh0001@157.182.3.77'"
alias romeronas="ssh -tY ukh0001@ssh.wvu.edu 'ssh -Y ukh0001@romeronas.wvu-ad.wvu.edu'"
alias bridges2="ssh -Y uthpala@bridges2.psc.edu"
alias stampede3="ssh -Y uthpala@stampede3.tacc.utexas.edu"
alias timewarp='ssh -Y ukh@timewarp-02.egr.duke.edu'
alias perlmutter="ssh -Y uthpala@perlmutter-p1.nersc.gov"
alias frontera="ssh -Y uthpala@frontera.tacc.utexas.edu"
alias hybrid3="ssh -Y ukh@vwb3-web-06.egr.duke.edu" #alias: materials.hybrid3.duke.edu
alias muchasdb="ssh -Y ukh@vwb3-web-04.egr.duke.edu"
alias dcc="ssh -Y ukh@dcc-login-01.oit.duke.edu"
alias dccsched="ssh -Y dcc-sched-01.rc.duke.edu"
alias ncshare="ssh -Y uherathmudiyanselage1@login.ncshare.org"

# Mounting HPC
alias mount_thorny="umount ~/HPC/thorny/home; sshfs trcis001.hpc.wvu.edu: ~/HPC/thorny/home/ -o allow_other,defer_permissions,auto_cache,follow_symlinks,ssh_command='ssh -t ukh0001@ssh.wvu.edu ssh'"
alias mount_whitehall="umount ~/HPC/whitehall/home; sshfs ukh0001@157.182.3.76: ~/HPC/whitehall/home -o allow_other,defer_permissions,auto_cache,follow_symlinks,ssh_command='ssh -t ukh0001@ssh.wvu.edu ssh'"
alias mount_romeronas="umount ~/HPC/romeronas/home; sshfs ukh0001@romeronas.wvu-ad.wvu.edu: ~/HPC/romeronas/home -o allow_other,defer_permissions,auto_cache,follow_symlinks,ssh_command='ssh -t ukh0001@ssh.wvu.edu ssh'"
alias mount_bridges2="umount ~/HPC/bridges2; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks uthpala@data.bridges2.psc.edu: ~/HPC/bridges2"
alias mount_stampede3="umount ~/HPC/stampede3; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks uthpala@stampede3.tacc.utexas.edu: ~/HPC/stampede3"
alias mount_timewarp="umount ~/HPC/timewarp; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks ukh@timewarp-02.egr.duke.edu: ~/HPC/timewarp"
alias mount_perlmutter="umount ~/HPC/perlmutter; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks uthpala@perlmutter-p1.nersc.gov: ~/HPC/perlmutter"
alias mount_frontera="umount ~/HPC/frontera; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks uthpala@frontera.tacc.utexas.edu: ~/HPC/frontera"
alias mount_muchasdb="umount ~/HPC/muchasdb; sshfs -o allow_other,defer_permissions,auto_cache,follow_symlinks ukh@vwb3-web-03.egr.duke.edu: ~/HPC/muchasdb"
alias mount_dcc="umount ~/HPC/dcc; sshfs -o defer_permissions,auto_cache,follow_symlinks,noappledouble,volname=DCC ukh@dcc-login.oit.duke.edu: ~/HPC/dcc"
alias mount_ncshare="umount ~/HPC/ncshare; sshfs -o defer_permissions,auto_cache,follow_symlinks,noappledouble,volname=NCShare uherathmudiyanselage1@login.ncshare.org: ~/HPC/ncshare"

# Other system aliases
alias cleantmux='tmux kill-session -a'
alias brewup='brew update; brew upgrade; brew cleanup; brew doctor'
alias cpr="rsync -ah --info=progress2"
alias ctags="`brew --prefix`/bin/ctags"
alias createbib="ln /Users/ukh/Dropbox/references-zotero.bib"

# docker
alias cleandocker="docker image prune -a -f && docker volume prune -f"
alias cleandockerall="docker system prune -a -f"

# mariadb
alias db="mariadb -u uthpala -p'uthpala1234'"

# delete all .DS_Store files
alias cleands="find . -name ".DS_Store" -type f -delete"

# Folder shortcuts
alias box="cd /Users/ukh/Library/CloudStorage/Box-Box"
alias rc="cd /Users/ukh/Library/CloudStorage/Box-Box/ResearchComputing"
alias projects="cd /Users/ukh/Library/CloudStorage/Box-Box/Projects"
alias devops="cd /Users/ukh/Library/CloudStorage/Box-Box/ResearchComputing/DevOps"
alias vault="cd '/Users/ukh/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notebooks'"

#------------------------------------------- PROMPT -------------------------------------------

[ -f ~/dotfiles/configs/starship.toml ] && export STARSHIP_CONFIG=~/dotfiles/configs/starship.toml
command -v starship >/dev/null && eval "$(starship init zsh)"

# plugins
source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':fzf-tab:complete:(cd|z|__zoxide_z):*' fzf-preview 'tree -C -L 2 $realpath'
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

#------------------------------------------- TMUX -------------------------------------------

export TMUX_DEVICE_NAME=MBP
tm() {
    if [[ $- == *i* && -t 0 && -z $TMUX ]] && ! tmux list-clients -t $TMUX_DEVICE_NAME 2>/dev/null | grep -q .; then
        tmux new -A -s $TMUX_DEVICE_NAME
    fi
}
tm
