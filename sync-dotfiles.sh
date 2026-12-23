#!/usr/bin/env bash
# Exit on unexpected command failures, unset variables, and failed pipeline stages.
set -euo pipefail
# Optional config directories may have no files matching their globs.
shopt -s nullglob

# Resolve destinations relative to the script, regardless of the working directory.
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
state_dir=${XDG_STATE_HOME:-$HOME/.local/state}
nixos_dir=/etc/nixos

copy_file() (
    local source=$1 destination=$repo_dir/$2 parent temporary
    # Optional sources may be missing on another machine.
    [[ -f "$source" && ! -L "$source" ]] || return 0

    parent=$(dirname -- "$destination")
    # Reject destination links, including parent links that redirect the copy.
    if [[ -L "$destination" || $(realpath -m -- "$parent") != "$parent" ]]; then
        printf 'Refusing to copy through a symbolic link: %s\n' "$2" >&2
        return 1
    fi
    if [[ -e "$destination" && ! -f "$destination" ]]; then
        printf 'Destination is not a regular file: %s\n' "$2" >&2
        return 1
    fi
    if [[ -f "$destination" ]] && cmp -s -- "$source" "$destination"; then
        return 0
    fi

    mkdir -p -- "$parent"
    # Stage the copy beside its destination so a failed copy leaves the old file intact.
    temporary=$(mktemp -- "$parent/.dotfiles-copy.XXXXXXXX")
    trap 'rm -f -- "$temporary"' EXIT
    cp --preserve=mode -- "$source" "$temporary"
    mv -fT -- "$temporary" "$destination"
    printf 'Copied %s\n' "$2"
)

home_files=(.gitconfig .zshrc .p10k.zsh .tmux.conf .vimrc .nanorc)
for file in "${home_files[@]}"; do
    copy_file "$HOME/$file" "home/$file"
done

# Copy selected settings without app caches, user data, or generated palettes.
config_files=(
    aichat/config.yaml
    alacritty/alacritty.toml
    fish/config.fish
    kitty/kitty.conf
    luciole/config.toml
    luciole/settings.toml
    nano/nanorc
    tmux/tmux.conf
    umbriel/config.toml
    vim/vimrc
)
for file in "${config_files[@]}"; do
    copy_file "$config_dir/$file" "home/.config/$file"
done

for source in "$config_dir"/fish/{completions,conf.d,functions}/*.fish "$config_dir"/noctalia/*.toml; do
    copy_file "$source" "home/.config/${source#"$config_dir/"}"
done

for file in init.el config.el packages.el; do
    copy_file "$config_dir/doom/$file" "home/.config/doom/$file"
    copy_file "$HOME/.doom.d/$file" "home/.doom.d/$file"
done

# Noctalia stores changes made through its settings UI under XDG state.
copy_file "$state_dir/noctalia/settings.toml" home/.local/state/noctalia/settings.toml

if [[ -d "$nixos_dir" ]]; then
    find "$nixos_dir" -type d -name '.*' -prune -o -type f -name '*.nix' -print0 |
        while IFS= read -r -d '' source; do
            copy_file "$source" "nixos/${source#"$nixos_dir/"}"
        done
    copy_file "$nixos_dir/flake.lock" nixos/flake.lock
    # Copy only the public Gateway CA referenced by configuration.nix.
    copy_file "$nixos_dir/certs/cloudflare-gateway-ca.pem" nixos/certs/cloudflare-gateway-ca.pem
fi
