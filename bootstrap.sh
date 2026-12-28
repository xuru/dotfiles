#!/usr/bin/env bash
#
# Set up a new Mac. Safe to run again: each step skips what's already there.
#
#   ./bootstrap.sh           install apps and tools, and link the dotfiles
#   ./bootstrap.sh --macos   also apply the macOS preferences
#
# Before you run it, see "Before you start" in README.md.

set -euo pipefail

PYTHON_VERSION="3.11.10"
NODE_VERSION="22.18.0"
TERRAFORM_VERSION="1.14.9"
PIPX_TOOLS=(virtualenvwrapper poetry pre-commit ruff)

DOTFILES_REPO_URL="https://github.com/xuru/dotfiles.git"
DOTFILES_DIR="$HOME/.dotfiles"
OMZ_DIR="$HOME/.oh-my-zsh"
P10K_DIR="$OMZ_DIR/custom/themes/powerlevel10k"
MACKUP_DIR="$HOME/Dropbox/Mackup"

if [[ "$(uname)" != "Darwin" ]]; then
    echo "This script only supports macOS." >&2
    exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
    xcode-select --install
    echo "Finish installing the command line tools, then run this script again."
    exit 1
fi

if [[ ! -d "$DOTFILES_DIR" ]]; then
    git clone "$DOTFILES_REPO_URL" "$DOTFILES_DIR"
fi

source "$DOTFILES_DIR/functions.sh"

prt "Installing Homebrew packages and apps..."
source "$DOTFILES_DIR/install/homebrew.sh"

prt "Installing Python, Node and Terraform..."
pyenv install --skip-existing "$PYTHON_VERSION"
pyenv global "$PYTHON_VERSION"
volta install "node@$NODE_VERSION"
tfenv install "$TERRAFORM_VERSION"
tfenv use "$TERRAFORM_VERSION"
for tool in "${PIPX_TOOLS[@]}"; do
    [[ -d "$HOME/.local/pipx/venvs/$tool" ]] || pipx install "$tool"
done

prt "Setting up zsh..."
if [[ ! -d "$OMZ_DIR" ]]; then
    # Unattended, or the installer opens a new shell and this script stops here.
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
if [[ ! -d "$P10K_DIR" ]]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi
if [[ ! -f "$HOME/.iterm2_shell_integration.zsh" ]]; then
    curl -fsSL https://iterm2.com/shell_integration/zsh -o "$HOME/.iterm2_shell_integration.zsh"
fi

if [[ -L "$HOME/.zshrc" ]]; then
    # Linking again would replace newer local files with old Dropbox copies.
    prt "Dotfiles are already linked."
elif [[ -d "$MACKUP_DIR" ]]; then
    prt "Linking dotfiles from Dropbox..."
    # "link", not "restore": restore makes copies, which stop syncing.
    mackup link

    prt "Installing vim plugins..."
    vim +PlugInstall +qall
else
    prt_warn "Skipped the dotfiles and vim plugins: $MACKUP_DIR isn't there."
    prt_warn "Sign in to Dropbox, let it sync, then run this script again."
fi

if [[ "${1:-}" == "--macos" ]]; then
    prt "Setting macOS preferences..."
    bash "$DOTFILES_DIR/install/macos-defaults.sh"
fi

prt "Done. Restart your Mac to finish."
if [[ ! -f "$HOME/.zsh_local" ]]; then
    prt_warn "Create ~/.zsh_local (mode 600) for tokens. It isn't synced."
fi
