#!/usr/bin/env bash
# Link the dotfiles into the home folder:
#   ~/.dotfiles/home             shared by every machine, public
#   ~/Dropbox/dotfiles-private   private files, skipped if it isn't there
# Files already in the home folder are moved to ~/.dotfiles_backup, never deleted.

source "$HOME/.dotfiles/functions.sh"

SHARED="$HOME/.dotfiles/home"
PRIVATE="$HOME/Dropbox/dotfiles-private"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y-%m-%d_%H%M%S)"

list_files() {
    [[ -d "$1" ]] && (cd "$1" && find . -type f ! -name .DS_Store | sed 's|^\./||' | sort)
}

link_files() {
    local source="$1" file target
    while IFS= read -r file; do
        target="$HOME/$file"
        [[ "$(readlink "$target")" == "$source/$file" ]] && continue

        if [[ -e "$target" || -L "$target" ]]; then
            mkdir -p "$(dirname "$BACKUP/$file")"
            mv "$target" "$BACKUP/$file"
            echo "  moved the old $file to $BACKUP"
        fi
        mkdir -p "$(dirname "$target")"
        ln -s "$source/$file" "$target"
        echo "  linked $file"
    done < <(list_files "$source")
}

duplicates="$(comm -12 <(list_files "$SHARED") <(list_files "$PRIVATE"))"
if [[ -n "$duplicates" ]]; then
    prt_warn "These files are in both $SHARED and $PRIVATE. Delete one copy of each:"
    echo "$duplicates"
    exit 1
fi

link_files "$SHARED"
if [[ -d "$PRIVATE" ]]; then
    link_files "$PRIVATE"
else
    prt_warn "Skipped private files: $PRIVATE isn't there."
fi
