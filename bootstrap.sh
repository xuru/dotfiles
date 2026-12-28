#!/usr/bin/env bash
#
# Set up a new Mac, or a Linux machine that uses Homebrew, such as Bazzite.
# Safe to run again: each step skips what's already there.
#
#   ./bootstrap.sh           install apps and tools, and link the dotfiles
#   ./bootstrap.sh --macos   on a Mac, also apply the macOS preferences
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
OS="$(uname)"

if [[ "$OS" != "Darwin" && "$OS" != "Linux" ]]; then
    echo "This script only supports macOS and Linux." >&2
    exit 1
fi

if [[ "$OS" == "Darwin" ]] && ! xcode-select -p >/dev/null 2>&1; then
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

prt "Installing language versions..."
volta install "node@$NODE_VERSION"
if [[ "$OS" == "Darwin" ]]; then
    pyenv install --skip-existing "$PYTHON_VERSION"
    pyenv global "$PYTHON_VERSION"
    tfenv install "$TERRAFORM_VERSION"
    tfenv use "$TERRAFORM_VERSION"
    for tool in "${PIPX_TOOLS[@]}"; do
        [[ -d "$HOME/.local/pipx/venvs/$tool" ]] || pipx install "$tool"
    done
else
    # pyenv compiles Python, and Bazzite has no compiler. uv downloads it ready-made.
    uv python install "$PYTHON_VERSION"
fi

prt "Setting up zsh..."
if [[ ! -d "$OMZ_DIR" ]]; then
    # Unattended, or the installer opens a new shell and this script stops here.
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
if [[ ! -d "$P10K_DIR" ]]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

if [[ "$OS" == "Darwin" ]]; then
    if [[ ! -f "$HOME/.iterm2_shell_integration.zsh" ]]; then
        curl -fsSL https://iterm2.com/shell_integration/zsh -o "$HOME/.iterm2_shell_integration.zsh"
    fi
fi

prt "Linking dotfiles..."
bash "$DOTFILES_DIR/install/link.sh"

if [[ ! -d "$HOME/.vim/plugged" ]]; then
    prt "Installing vim plugins..."
    if [[ ! -f "$HOME/.vim/autoload/plug.vim" ]]; then
        curl -fsSLo "$HOME/.vim/autoload/plug.vim" --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    fi
    # Load only the plugin list: .vimrc needs a color scheme that isn't there yet.
    vim -N -es -u "$HOME/.vim/plugins.vim" -i NONE -c "PlugInstall --sync" -c "qa" || prt_warn "Some vim plugins failed. Run :PlugInstall in vim."
fi

if [[ "$OS" == "Darwin" && "${1:-}" == "--macos" ]]; then
    prt "Setting macOS preferences..."
    bash "$DOTFILES_DIR/install/macos-defaults.sh"
fi

if [[ "$OS" == "Darwin" ]]; then
    prt "Done. Restart your Mac to finish."
else
    prt "Done. Set your terminal app to run: $(brew --prefix)/bin/zsh -l"
fi
if [[ ! -f "$HOME/.zsh_local" ]]; then
    prt_warn "Create ~/.zsh_local (mode 600) for tokens. It isn't synced."
fi
