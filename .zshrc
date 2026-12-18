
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

# Antigravity CLI - Dedicated AI Proxy & Isolated Profiles
export AGY_PROXY="${AGY_PROXY:-http://127.0.0.1:7898}"
export AGY_PROFILES_DIR="${AGY_PROFILES_DIR:-$HOME/.agy-profiles}"
export AGY_MATT_DIR="${AGY_MATT_DIR:-$AGY_PROFILES_DIR/matt}"
export AGY_PSTACK_DIR="${AGY_PSTACK_DIR:-$AGY_PROFILES_DIR/pstack}"
export AGY_PSTACK_ORIGIN_DIR="${AGY_PSTACK_ORIGIN_DIR:-$AGY_PROFILES_DIR/pstack-origin}"
export AGY_OVLF_DIR="${AGY_OVLF_DIR:-$AGY_PROFILES_DIR/ovlf}"

agy() {
    local -a extra_args=()
    if [[ -n "${AGY_PROFILE_DIR:-}" ]]; then
        if [[ ! -d "$AGY_PROFILE_DIR" ]]; then
            echo "agy: profile directory not found: $AGY_PROFILE_DIR" >&2
            return 1
        fi
        extra_args=(--add-dir "$AGY_PROFILE_DIR")
    fi

    AGY_PROFILE="${AGY_PROFILE:-}" \
    HTTP_PROXY="$AGY_PROXY" \
    HTTPS_PROXY="$AGY_PROXY" \
    ALL_PROXY="$AGY_PROXY" \
    http_proxy="$AGY_PROXY" \
    https_proxy="$AGY_PROXY" \
    all_proxy="$AGY_PROXY" \
    NO_PROXY="localhost,127.0.0.1,::1" \
    no_proxy="localhost,127.0.0.1,::1" \
    command agy "${extra_args[@]}" "$@"
}

agy-matt() {
    AGY_PROFILE="matt" AGY_PROFILE_DIR="$AGY_MATT_DIR" agy "$@"
}

agy-pstack() {
    AGY_PROFILE="pstack" AGY_PROFILE_DIR="$AGY_PSTACK_DIR" agy "$@"
}

agy-pstack-origin() {
    AGY_PROFILE="pstack-origin" AGY_PROFILE_DIR="$AGY_PSTACK_ORIGIN_DIR" agy "$@"
}

agy-ovlf() {
    AGY_PROFILE="ovlf" AGY_PROFILE_DIR="$AGY_OVLF_DIR" agy "$@"
}

agy-shim() {
    local -a extra_args=()
    if [[ -n "${AGY_PROFILE_DIR:-}" ]]; then
        if [[ ! -d "$AGY_PROFILE_DIR" ]]; then
            echo "agy-shim: profile directory not found: $AGY_PROFILE_DIR" >&2
            return 1
        fi
        extra_args=(--add-dir "$AGY_PROFILE_DIR")
    fi

    AGY_PROFILE="${AGY_PROFILE:-}" \
    HTTP_PROXY="$AGY_PROXY" \
    HTTPS_PROXY="$AGY_PROXY" \
    ALL_PROXY="$AGY_PROXY" \
    http_proxy="$AGY_PROXY" \
    https_proxy="$AGY_PROXY" \
    all_proxy="$AGY_PROXY" \
    NO_PROXY="localhost,127.0.0.1,::1" \
    no_proxy="localhost,127.0.0.1,::1" \
    command /home/kataz/tools/agy-reader/agy-shim "${extra_args[@]}" "$@"
}

agy-matt-shim() {
    AGY_PROFILE="matt" AGY_PROFILE_DIR="$AGY_MATT_DIR" agy-shim "$@"
}

agy-pstack-shim() {
    AGY_PROFILE="pstack" AGY_PROFILE_DIR="$AGY_PSTACK_DIR" agy-shim "$@"
}

agy-pstack-origin-shim() {
    AGY_PROFILE="pstack-origin" AGY_PROFILE_DIR="$AGY_PSTACK_ORIGIN_DIR" agy-shim "$@"
}

agy-ovlf-shim() {
    AGY_PROFILE="ovlf" AGY_PROFILE_DIR="$AGY_OVLF_DIR" agy-shim "$@"
}

# set the HTTP for the results
export HTTP_PROXY="http://127.0.0.1:7897"
export HTTPS_PROXY="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
export http_proxy="$HTTP_PROXY"


# Added by Antigravity CLI installer
export PATH="/home/kataz/.local/bin:$PATH"

# ===== GNOME Keyring / Secret Service for WSL2 (persist agy OAuth tokens) =====
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    if [[ -S "/run/user/$(id -u)/bus" ]]; then
        export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
    elif [[ -x /usr/bin/dbus-launch ]]; then
        eval "$(/usr/bin/dbus-launch --sh-syntax)"
    fi
fi

if [[ -x /usr/bin/gnome-keyring-daemon ]]; then
    if ! /usr/bin/dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.NameHasOwner string:org.freedesktop.secrets 2>/dev/null | grep -q 'boolean true'; then
        eval "$(/usr/bin/gnome-keyring-daemon --start --components=secrets 2>/dev/null | sed -n 's/^\([A-Z_][A-Z0-9_]*=.*\)/export \1/p')"
    fi
fi


# AgentsView
export AGENTSVIEW_HOME="$HOME/tools/AgentsView"
export AGENTSVIEW_DATA_DIR="$AGENTSVIEW_HOME/data"
export PATH="$AGENTSVIEW_HOME:$PATH"
export PATH="$HOME/tools/AgentsView:$PATH"


# go
export PATH="$HOME/tools/go/bin:$PATH"

# agy-reader
export PATH="$HOME/tools/agy-reader:$PATH"

# ============================================================
# DeepSeek Harness - Dedicated AI Proxy
# ============================================================

export DSH_PROXY="${DSH_PROXY:-http://127.0.0.1:7898}"

# Local DSH TUI
dst() {
    HTTP_PROXY="$DSH_PROXY" \
    HTTPS_PROXY="$DSH_PROXY" \
    ALL_PROXY="$DSH_PROXY" \
    http_proxy="$DSH_PROXY" \
    https_proxy="$DSH_PROXY" \
    all_proxy="$DSH_PROXY" \
    NO_PROXY="localhost,127.0.0.1,::1" \
    no_proxy="localhost,127.0.0.1,::1" \
    NODE_USE_ENV_PROXY=1 \
    command dsh-tui "$@"
}

# Independent DSH Remote Runtime
dsh-remote() {
    local runtime="$HOME/tools/dsh-remote-runtime"

    DSH_HOME="$HOME/.dsh-remote" \
    PATH="$runtime/node_modules/.bin:$PATH" \
    HTTP_PROXY="$DSH_PROXY" \
    HTTPS_PROXY="$DSH_PROXY" \
    ALL_PROXY="$DSH_PROXY" \
    http_proxy="$DSH_PROXY" \
    https_proxy="$DSH_PROXY" \
    all_proxy="$DSH_PROXY" \
    NO_PROXY="localhost,127.0.0.1,::1" \
    no_proxy="localhost,127.0.0.1,::1" \
    NODE_USE_ENV_PROXY=1 \
    "$runtime/node_modules/.bin/dsh" "$@"
}

# Independent DSH Remote TUI
dst-remote() {
    dsh-remote --profile dsh-tui "$@"
}

# Independent DSH Remote Management CLI
ds-harness-remote() {
    local runtime="$HOME/tools/dsh-remote-cli"

    DSH_HOME="$HOME/.dsh-remote" \
    PATH="$runtime/node_modules/.bin:$PATH" \
    HTTP_PROXY="$DSH_PROXY" \
    HTTPS_PROXY="$DSH_PROXY" \
    ALL_PROXY="$DSH_PROXY" \
    http_proxy="$DSH_PROXY" \
    https_proxy="$DSH_PROXY" \
    all_proxy="$DSH_PROXY" \
    NO_PROXY="localhost,127.0.0.1,::1" \
    no_proxy="localhost,127.0.0.1,::1" \
    NODE_USE_ENV_PROXY=1 \
    "$runtime/node_modules/.bin/ds-harness-remote" "$@"
}

# >>> agy-gdrive >>>
export AGY_GDRIVE_DIR="${AGY_GDRIVE_DIR:-$AGY_PROFILES_DIR/gdrive}"

agy-gdrive() {
    AGY_PROFILE="gdrive" AGY_PROFILE_DIR="$AGY_GDRIVE_DIR" agy "$@"
}

agy-gdrive-shim() {
    AGY_PROFILE="gdrive" AGY_PROFILE_DIR="$AGY_GDRIVE_DIR" agy-shim "$@"
}
# <<< agy-gdrive <<<
