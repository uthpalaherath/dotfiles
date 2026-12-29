# .bashrc for dcc (dcc-login.oit.duke.edu)
# -Uthpala Herath

#------------------------------------------- INITIALIZATION -------------------------------------------

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
	for rc in ~/.bashrc.d/*; do
		if [ -f "$rc" ]; then
			. "$rc"
		fi
	done
fi
unset rc

# Memory
ulimit -s unlimited

# history setup
if [[ $- == *i* ]]; then
    HISTSIZE=100000
    HISTFILESIZE=100000
    HISTTIMEFORMAT='%F %T  '
    HISTCONTROL=ignoreboth
    HISTIGNORE='pwd:ls:cd'
    shopt -s histappend histverify
    PROMPT_COMMAND="history -a; history -n; $PROMPT_COMMAND"
    # Turn off mouse, focus, color-scheme and modifyOtherKeys reporting left on by a killed job or dropped ssh
    __reset_term_modes() { printf '\e[?9l\e[?1000l\e[?1001l\e[?1002l\e[?1003l\e[?1005l\e[?1006l\e[?1015l\e[?1016l\e[?1004l\e[?2031l\e[>4m'; }
    PROMPT_COMMAND="__reset_term_modes; $PROMPT_COMMAND"
fi

# Starship prompt
_starship=$(command -v starship 2>/dev/null || { [ -x ~/.local/bin/starship ] && echo ~/.local/bin/starship; })
if [[ $- == *i* ]] && [ -n "$_starship" ]; then
    [ -f ~/dotfiles/configs/starship.toml ] && export STARSHIP_CONFIG=~/dotfiles/configs/starship.toml
    eval "$("$_starship" init bash)"
fi
unset _starship

# Color folders
export LS_OPTIONS='--color=auto'
eval "$(dircolors -b)"
alias ls='ls $LS_OPTIONS'
alias grep='grep --color=auto'

# Bat theme
export BAT_THEME="TwoDark"

# OpenMP and MKL
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export MKL_DYNAMIC=FALSE

# PYTHON
export MAMBA_CHANGEPS1=false
# >>> mamba initialize >>>
# !! Contents within this block are managed by 'mamba shell init' !!
export MAMBA_EXE='/hpc/group/rescomp/ukh/miniforge3/bin/mamba';
export MAMBA_ROOT_PREFIX='/hpc/group/rescomp/ukh/miniforge3';
__mamba_setup="$("$MAMBA_EXE" shell hook --shell bash --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
else
    alias mamba="$MAMBA_EXE"  # Fallback on help from mamba activate
fi
unset __mamba_setup
# <<< mamba initialize <<<
mamba activate base
export UV_CACHE_DIR=/work/${USER}/tmp

# ripgrep defaults
[ -f ~/dotfiles/configs/ripgreprc ] && export RIPGREP_CONFIG_PATH=~/dotfiles/configs/ripgreprc

#FZF
if [[ $- == *i* ]]; then
    [ -f ~/.fzf.bash ] && source ~/.fzf.bash
    export FZF_DEFAULT_COMMAND='rg --files --follow --type-not sql'
    export FZF_DEFAULT_OPTS="--preview 'bat --color=always --style=numbers {} 2>/dev/null || cat {} 2>/dev/null || tree -C {}'"
    export FZF_CTRL_R_OPTS="
     --preview 'echo {}' --preview-window 'hidden'
     --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
     --color header:italic
     --header 'Press CTRL-Y to copy command into clipboard'"
    export FZF_ALT_C_OPTS="
     --walker-skip .git,node_modules,target
     --preview 'tree -C {}'"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    # navi: C-g inserts a filled-in cheat at the prompt
    command -v navi >/dev/null && eval "$(navi widget bash)"
fi
export EDITOR="vim"

# Modules
export MODULEPATH="/hpc/group/blumlab/modulefiles/:$MODULEPATH"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
node_bin=$(ls -d "$NVM_DIR"/versions/node/*/bin 2>/dev/null | sort -V | tail -1)
[ -n "$node_bin" ] && export PATH="$node_bin:$PATH"
unset node_bin
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# rust
. "$HOME/.cargo/env"

# HuggingFace
export HF_HOME="/work/${USER}/.huggingface"
export FLASHINFER_WORKSPACE_BASE="/work/${USER}"
export VLLM_CACHE_ROOT="/work/${USER}/.cache/vllm"

# Ollama
export OLLAMA_MODELS="/work/${USER}/.ollama/models"

# GNUTERM
export GNUTERM=x11
export COLORTERM=${COLORTERM:-truecolor}

# Apptainer
export APPTAINER_CACHEDIR=/cwork/${USER}/tmp
export APPTAINER_TMPDIR=/cwork/${USER}/tmp

# Flatpak
export FLATPAK_USER_DIR=/hpc/group/rescomp/${USER}/apps/flatpak

# Secrets
[ -f ~/.secrets ] && source ~/.secrets

# zioxide
eval "$(zoxide init bash)"

#------------------------------------------- ALIASES -------------------------------------------

alias q='squeue -u ukh --format="%.18i %.9P %35j %.8u %.2t %.10M %.6D %R"'
alias interact="srun -A rescomp -p interactive -t 02:00:00 --pty bash -i"
alias sac="sacct -X --format="JobID,JobName%-30,State,nodelist%-30,WorkDir%-150""
alias makejob="cp ~/dotfiles/locations/dcc/jobscript.sh ."
alias detach="tmux detach-client -a"
alias cpr="rsync -ah --info=progress2"
alias tkill="tmux kill-session"
alias cleandocker="docker image prune -a -f && docker volume prune -f"
alias cleandockerall="docker system prune -a -f"
alias f='vim "$(fzf)"'
alias work="cd /work/ukh"
alias globus="globusconnectpersonal -start -restrict-paths /hpc/home/ukh,/work/ukh &"
alias rc="cd /hpc/group/rescomp/ukh"
alias sched='ssh dcc-sched-01.rc.duke.edu'
alias bartesaghi='ssh hpc-bartesaghi-sched-01'

#------------------------------------------- MODULES -------------------------------------------

if command -v module >/dev/null 2>&1; then

    # Compiler
    intel(){
        export MODULEPATH="/hpc/group/blumlab/intel/oneapi/modulefiles/:$MODULEPATH"
        module load cmake/3.28.3 > /dev/null
        module load compiler/latest > /dev/null
        module load mkl/latest > /dev/null
        module load mpi/latest > /dev/null
        export CC=mpiicx
        export CXX=mpiicpx
        export FC=mpiifx
    }

    gnu(){
        module load cmake/3.28.3 > /dev/null
        # module load OpenMPI/4.1.6 > /dev/null
        # module load MPICH/3.2.1 > /dev/null
        module load mpich/5.0.1 > /dev/null
        export CC=mpicc
        export CXX=mpicxx
        export FC=mpifort
    }
    # default
    # intel
fi

#------------------------------------------- FUNCTIONS -------------------------------------------

# extract, mkcdr and archive creattion were taken from
# https://gist.github.com/JakubTesarek/8840983
# Easy extract
extract () {
    if [ -f $1 ] ; then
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

# yazi cd to directory and return default cursor
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp" || true
    echo -e -n "\x1b[6 q"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# rgf: fuzzy-search inside files, open the match in vim
rgf() {
  local sel
  sel=$(rg --line-number --no-heading --color=always "${1:-}" |
        fzf --ansi --delimiter : --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' --preview-window '+{2}/2') || return
  vim "+$(cut -d: -f2 <<< "$sel")" "${sel%%:*}"
}

# fzf for squeue commands
sq() {
  local list="squeue -u '${1:-$USER}' -h -o '%i %P %j %T %M %R' | column -t"
  bash -c "$list" |
    fzf --header 'enter: follow log (ctrl-c to return) | ctrl-x: cancel | ctrl-r: refresh' \
        --preview 'scontrol show job {1}' --preview-window 'down,60%,wrap' \
        --bind 'enter:execute(f=$(scontrol show job {1} | sed -n "s/^ *StdOut=//p" | head -1); if [ -r "$f" ]; then tail -n 200 -F "$f"; else read -rp "No readable log: $f (enter to return) " _; fi)' \
        --bind "ctrl-x:execute(read -rp 'Cancel job '{1}'? [y/N] ' a; [ \"\$a\" = y ] && scancel {1})+reload($list)" \
        --bind "ctrl-r:reload($list)"
}

#------------------------------------------- PATHS -------------------------------------------

# dotfiles
export PATH="/hpc/home/ukh/dotfiles/:$PATH"
export PATH="/hpc/home/ukh/MatSciScripts/:$PATH"

# globus
export PATH="/hpc/group/rescomp/ukh/apps/globusconnectpersonal-3.2.6/:$PATH"

# gpu-burn
export PATH="/hpc/group/rescomp/ukh/apps/gpu-burn/:$PATH"

# netCDF-C
export NETCDFHOME=/hpc/group/rescomp/ukh/apps/netcdf-c-4.9.3/build
export PATH="$NETCDFHOME/bin:$PATH"
export LD_LIBRARY_PATH="$NETCDFHOME/lib:$LD_LIBRARY_PATH"

# netCDF-Fortran
export NETCDFFHOME=/hpc/group/rescomp/ukh/apps/netcdf-fortran-4.6.2/build
export PATH="$NETCDFFHOME/bin:$PATH"
export LD_LIBRARY_PATH="$NETCDFFHOME/lib:$LD_LIBRARY_PATH"

# siesta
export PATH="/hpc/group/rescomp/ukh/apps/siesta-5.4.2/build/bin/:$PATH"

# gengetopt
export PATH="/hpc/group/rescomp/ukh/apps/gengetopt-2.23/build/bin/:$PATH"

# >>> DMFTwDFT setup >>>
export PATH="/hpc/group/rescomp/ukh/apps/DMFTwDFT3/utilities/:$PATH"
export PATH="/hpc/group/rescomp/ukh/apps/DMFTwDFT3/bin/:$PATH"
export PYTHONPATH="/hpc/group/rescomp/ukh/apps/DMFTwDFT3/bin/:$PYTHONPATH"
# <<< DMFTwDFT setup <<<

# wannier90
export PATH="/hpc/group/rescomp/ukh/apps/wannier90/wannier90-3.1.0/:$PATH"

# opencode
export PATH=/hpc/home/ukh/.opencode/bin:$PATH

# vasp
export PATH="/hpc/group/rescomp/ukh/apps/VASP/vasp.5.4.4/bin/:$PATH"

# qe
export PATH="/hpc/group/rescomp/ukh/apps/qe-7.5/build/bin/:$PATH"
export PSEUDO_DIR="/hpc/group/rescomp/ukh/apps/qe-7.5/pslibrary/pbe/PSEUDOPOTENTIALS/"

#------------------------------------------- TMUX -------------------------------------------

export TMUX_DEVICE_NAME=dcc
if [[ $- == *i* && -t 0 && -z $TMUX && $(hostname -s) == dcc-login-01 ]]; then
    tmux new -A -s $TMUX_DEVICE_NAME
fi
