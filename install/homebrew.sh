#!/usr/bin/env bash
# Install Homebrew, then everything in the Brewfile. Sourced by bootstrap.sh.

if [[ "$(uname)" == "Darwin" ]]; then
    BREW=/opt/homebrew/bin/brew
    BREWFILE="$HOME/.dotfiles/Brewfile"
else
    BREW=/home/linuxbrew/.linuxbrew/bin/brew
    BREWFILE="$HOME/.dotfiles/Brewfile.linux"
fi

if [[ ! -x "$BREW" ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$("$BREW" shellenv bash)"

brew update
brew bundle --file "$BREWFILE" || prt_warn "Some Homebrew packages failed. See the messages above."
brew cleanup
