
# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/kataz/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/kataz/miniconda3/etc/profile.d/conda.sh" ]; then
        . "/home/kataz/miniconda3/etc/profile.d/conda.sh"
    else
        export PATH="/home/kataz/miniconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


# ===== Zsh Interactive Configuration =====

# Linux user binaries
export PATH="$HOME/.local/bin:$PATH"

# Command history
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS

# Completion
autoload -Uz compinit
compinit

# NVM - Linux installation
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"

# Colorful prompt
PROMPT='%F{cyan}%n@%m%f:%F{blue}%~%f %# '

# Autosuggestions
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Syntax highlighting - must be loaded last
# source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


export EDITOR=vim

export VISUAL=vim

# Enable Vim keybindings
# bindkey -v

# Load Vim mode plugin
source ~/.local/share/zsh-vim-mode/zsh-vim-mode.plugin.zsh


# Enhanced Vim mode
# source ~/.zsh-vi-mode/zsh-vi-mode.plugin.zsh

# Add a reload subcommand without changing other Codex commands
codex() {
    if [[ "$1" == "reload" ]]; then
        shift
        command codex app-server daemon restart "$@"
    else
        command codex "$@"
    fi
}
alias perf='/usr/lib/linux-tools-6.8.0-147/perf'

# set the HTTP for the results
export HTTP_PROXY="http://127.0.0.1:7897"
export HTTPS_PROXY="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
export http_proxy="$HTTP_PROXY"
