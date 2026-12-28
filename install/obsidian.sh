#!/usr/bin/env bash
# Set up an Obsidian vault with the settings, theme and plugins in ~/.dotfiles/obsidian.
#
#   install/obsidian.sh ~/path/to/vault
#
# Close Obsidian first. This is a one-time copy: later changes in Obsidian stay
# in that vault. Settings it replaces are moved to ~/.dotfiles_backup.

set -euo pipefail

source "$HOME/.dotfiles/functions.sh"

SETTINGS="$HOME/.dotfiles/obsidian"
REGISTRY="https://raw.githubusercontent.com/obsidianmd/obsidian-releases/HEAD"
VAULT="${1:-}"

if [[ -z "$VAULT" || ! -d "$VAULT" ]]; then
    echo "Usage: $0 VAULT_FOLDER (the folder must exist)" >&2
    exit 1
fi
if pgrep -xi obsidian >/dev/null; then
    prt_warn "Close Obsidian first, or it can overwrite these settings."
    exit 1
fi

CONFIG="$VAULT/.obsidian"
BACKUP="$HOME/.dotfiles_backup/obsidian_$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$CONFIG"

prt "Copying settings..."
for file in "$SETTINGS"/*.json; do
    name="$(basename "$file")"
    if [[ -f "$CONFIG/$name" ]] && ! cmp -s "$file" "$CONFIG/$name"; then
        mkdir -p "$BACKUP"
        mv "$CONFIG/$name" "$BACKUP/$name"
        echo "  moved the old $name to $BACKUP"
    fi
    cp "$file" "$CONFIG/$name"
done

# download URL FOLDER FILE...: fetch every file, or leave nothing behind.
# styles.css is optional.
download() {
    local url="$1" folder="$2" temp file
    shift 2
    temp="$(mktemp -d)"
    for file in "$@"; do
        if ! curl -fsSL "$url/$file" -o "$temp/$file" 2>/dev/null && [[ "$file" != "styles.css" ]]; then
            rm -rf "$temp"
            return 1
        fi
    done
    mkdir -p "$folder"
    cp "$temp"/* "$folder/"
    rm -rf "$temp"
}

prt "Downloading the theme..."
theme="$(jq -r '.cssTheme // empty' "$SETTINGS/appearance.json")"
if [[ -n "$theme" && ! -d "$CONFIG/themes/$theme" ]]; then
    repo="$(curl -fsSL "$REGISTRY/community-css-themes.json" | jq -r --arg name "$theme" '.[] | select(.name == $name) | .repo')"
    if [[ -n "$repo" ]] && download "https://raw.githubusercontent.com/$repo/HEAD" "$CONFIG/themes/$theme" manifest.json theme.css; then
        echo "  $theme"
    else
        prt_warn "  Couldn't download $theme"
    fi
fi

prt "Downloading plugins..."
plugins="$(curl -fsSL "$REGISTRY/community-plugins.json")"
while IFS= read -r id; do
    [[ -d "$CONFIG/plugins/$id" ]] && continue
    repo="$(jq -r --arg id "$id" '.[] | select(.id == $id) | .repo' <<<"$plugins")"
    if [[ -n "$repo" ]] && download "https://github.com/$repo/releases/latest/download" "$CONFIG/plugins/$id" manifest.json main.js styles.css; then
        echo "  $id"
    else
        prt_warn "  Couldn't download $id"
    fi
done < <(jq -r '.[]' "$SETTINGS/community-plugins.json")

prt "Done. Open the vault in Obsidian, and trust it when asked so the plugins can run."
