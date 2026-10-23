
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
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

