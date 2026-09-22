#!/usr/bin/env bash
# Homebrew
#   http://brew.sh/
# Homebrew Cask
#   http://caskroom.io/
#
export DOTFILES_DIR="${HOME}/.dotfiles"
source "${DOTFILES_DIR}/functions.sh"
export HOMEBREW_CASK_OPTS="--appdir=/Applications"

HOMEBREW_PREFIX="/opt/homebrew/"

if ! installed brew; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
export PATH="$HOMEBREW_PREFIX/bin:$PATH"

if brew list | grep -Fq brew-cask; then
  laptop_echo "Uninstalling old Homebrew-Cask ..."
  brew uninstall --force brew-cask
fi

brew update --force
brew upgrade
brew bundle --file "$DOTFILES_DIR/Brewfile"

# allow shell integration
curl -L https://iterm2.com/misc/install_shell_integration.sh | bash

brew cleanup
