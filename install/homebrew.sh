#!/usr/bin/env bash
# Install Homebrew, then everything in the Brewfile. Sourced by bootstrap.sh.

BREW=/opt/homebrew/bin/brew

if [[ ! -x "$BREW" ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$("$BREW" shellenv bash)"

brew update
brew bundle --file "$HOME/.dotfiles/Brewfile" || prt_warn "Some Homebrew packages failed. See the messages above."
brew cleanup
