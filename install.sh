#!/usr/bin/env bash
set -euo pipefail

# Locate the dotfiles repository
DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# Configurations to manage
configs=(
    .zshrc
    .tmux.conf
    .bashrc
    .gitconfig
)

for name in "${configs[@]}"; do
    source_path="$DOTFILES_DIR/$name"
    link_path="$HOME/$name"

    # Skip missing configurations
    if [[ ! -e "$source_path" ]]; then
        printf 'SKIP (missing source): %s\n' "$source_path"
        continue
    fi

    # Skip already correct links
    if [[ -L "$link_path" && "$(readlink -- "$link_path")" == "$source_path" ]]; then
        printf 'OK (already linked): %s\n' "$link_path"
        continue
    fi

    # Avoid replacing real directories
    if [[ -d "$link_path" && ! -L "$link_path" ]]; then
        printf 'SKIP (existing directory): %s\n' "$link_path" >&2
        continue
    fi

    # Back up existing files or links
    if [[ -e "$link_path" || -L "$link_path" ]]; then
        backup_path="${link_path}.bak.$(date +%Y%m%d-%H%M%S).$$"
        mv -- "$link_path" "$backup_path"
        printf 'BACKUP: %s -> %s\n' "$link_path" "$backup_path"
    fi

    # Create symbolic link
    ln -s -- "$source_path" "$link_path"
    printf 'LINK: %s -> %s\n' "$link_path" "$source_path"
done
