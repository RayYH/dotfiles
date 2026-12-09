#!/usr/bin/env bash

WORKING_DIR=$(dirname "${BASH_SOURCE[0]}")
WORKING_DIR=$(cd "$WORKING_DIR" && pwd)

DOTFILES="$WORKING_DIR"

if [[ "$SHELL" == *bash ]]; then
    echo "Your current shell is bash"
else
    BASH_BIN="$(command -v bash)"
    grep -qxF "$BASH_BIN" /etc/shells || echo "$BASH_BIN" | sudo tee -a /etc/shells
    chsh -s "$BASH_BIN"
fi

if [ -f "$HOME/.setuprc" ]; then
    echo "$HOME/.setuprc already exists"
else
    cp "$DOTFILES/.setuprc" "$HOME/.setuprc"
fi

mkdir -p "$HOME/.config"

BACKUP_FOLDER="$DOTFILES/backup/$(date +%Y%m%d%H%M%S)"
mkdir -p "$BACKUP_FOLDER"

# Already a symlink to the expected source: nothing to do
is_linked() {
    [ -L "$1" ] && [ "$(readlink "$1")" == "$2" ]
}

backup_and_remove() {
    local target="$1"
    if [ -L "$target" ]; then
        cp -rL "$target" "$BACKUP_FOLDER/$(basename "$target")"
        rm -rf "$target"
    elif [ -e "$target" ]; then
        mv "$target" "$BACKUP_FOLDER"
    fi
}

install_entry() {
    local src="$1"
    local dest="${2/#\~/$HOME}"
    local op="${3:-link}"
    mkdir -p "$(dirname "$dest")"
    if [[ "$op" != "copy" ]] && is_linked "$dest" "$src"; then
        return
    fi
    if [[ "$op" == "copy" ]] && { [ -e "$dest" ] || [ -L "$dest" ]; }; then
        read -r -p "$dest already exists. Override? [y/N] " answer </dev/tty
        [[ "$answer" =~ ^[Yy]$ ]] || { echo "Skipping $dest"; return; }
    fi
    backup_and_remove "$dest"
    if [[ "$op" == "copy" ]]; then
        cp "$src" "$dest"
    else
        ln -s "$src" "$dest"
    fi
}

while IFS= read -r line; do
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" =~ ^[[:space:]]*$ ]] && continue

    # "src -> dest [op]"
    read -r src _ dest op <<<"$line"

    if [[ "$src" == *\* ]]; then
        src_dir="$DOTFILES/${src%/*}"
        dest="${dest/#\~/$HOME}"
        mkdir -p "$dest"
        for item in "$src_dir"/*; do
            [ -e "$item" ] || continue
            is_linked "$dest/$(basename "$item")" "$item" && continue
            backup_and_remove "$dest/$(basename "$item")"
            ln -s "$item" "$dest/$(basename "$item")"
        done
    else
        install_entry "$DOTFILES/$src" "$dest" "$op"
    fi
done < "$DOTFILES/MANIFEST"

# Drop the backup folder if nothing needed backing up
rmdir "$BACKUP_FOLDER" 2>/dev/null

case $OSTYPE in
darwin*)
    BASH_PROFILE="$HOME/.bash_profile"
    ;;
*)
    BASH_PROFILE="$HOME/.bashrc"
    ;;
esac

if grep -qF "$DOTFILES/setup.bash" "$BASH_PROFILE" 2>/dev/null; then
    echo "You've already enabled setup"
else
    printf '\n' >>"$BASH_PROFILE"
    printf 'test -e "%s/setup.bash" && source "%s/setup.bash"\n' "$DOTFILES" "$DOTFILES" >>"$BASH_PROFILE"
    echo "setup done, restart your terminal!!"
fi
