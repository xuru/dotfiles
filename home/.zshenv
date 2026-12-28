# Every zsh runs this file, scripts included, so keep it fast.
source "$HOME/.zshfunc"

# Drop duplicate PATH entries
typeset -U path PATH

# You may need to manually set your language environment
export LANG=en_US.UTF-8
export LC_ALL='en_US.UTF-8';

# EDITORS ----------------------------------------------------------------------
if [[ -n $SSH_CONNECTION || $OS != macosx ]]; then
  export EDITOR='vim'
  export GIT_EDITOR='vim'
else
  export EDITOR='mvim -f'
  export GIT_EDITOR='vim'
fi

# support colors in less
export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;31m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[01;44;33m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[01;32m'

# NODE ----------------------------------------------------------------------
# Enable persistent REPL history for `node`.
export NODE_REPL_HISTORY=~/.node_history;

# Allow 32³ entries; the default is 1000.
export NODE_REPL_HISTORY_SIZE='32768';

# Use sloppy mode by default, matching web browsers.
export NODE_REPL_MODE='sloppy';


# HOMEBREW ----------------------------------------------------------------------
if [[ $OS == macosx ]]; then
  export PATH=/usr/local/sbin:/usr/local/bin:$PATH
  export PATH=/opt/homebrew/bin:/opt/homebrew/sbin:$PATH
  export HOMEBREW_BUNDLE_FILE="$HOME/.dotfiles/Brewfile"
else
  # Last, so Homebrew's copies don't replace the system tools the desktop uses.
  export PATH=$PATH:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin
  export HOMEBREW_BUNDLE_FILE="$HOME/.dotfiles/Brewfile.linux"
fi

# PYTHON ----------------------------------------------------------------------
# Make Python use UTF-8 encoding for output to stdin, stdout, and stderr.
export PYTHONIOENCODING='UTF-8'
export VIRTUALENVWRAPPER_PYTHON="${HOME}/.local/pipx/venvs/virtualenvwrapper/bin/python"
export WORKON_HOME="${HOME}/.virtualenvs"
export VIRTUALENVWRAPPER_SCRIPT=$HOME/.local/bin/virtualenvwrapper.sh

# pyenv itself loads on first use, see .zshrc
export PATH="$HOME/.pyenv/shims:$PATH"

# VOLTA ----------------------------------------------------------------------
# After Homebrew, so Volta's node wins. .zshrc repeats this for ~/.local/bin.
if [[ -d "$HOME/.volta" ]]; then
    export VOLTA_HOME="$HOME/.volta"
    export PATH="$VOLTA_HOME/bin:$PATH"
fi

export ACKRC=".ackrc"

# 1password ssh integration
export OP_BIOMETRIC_UNLOCK_ENABLED=true
#export SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock

pathmunge "$HOME/bin"

export COLORTERM=truecolor
