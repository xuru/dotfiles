# Handle dumb terms
[[ $TERM == "dumb" ]] && unsetopt zle && PS1='$ ' && return

# Used for reporting how load loading takes
zmodload zsh/datetime

export POWERLEVEL9K_INSTANT_PROMPT="verbose"

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

zstyle :omz:plugins:ssh-agent identities github

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  aws
  brew
  thefuck
  git
  direnv
  ssh-agent
  docker
  docker-compose
  yarn
)
# quiet direnv
export DIRENV_LOG_FORMAT=""

# zsh performance tweaks
# .. use a cache file
zstyle ':completion:*' use-cache on
# .. and then specify the cache file to use (not added to repo: separate file for each machine)
zstyle ':completion:*' cache-path $HOME/.zshcache
# Compilation flags

export NODE_USE_SYSTEM_CA=1

# Extra completions (sentry). Must come before oh-my-zsh, which runs compinit.
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)

source "$ZSH"/oh-my-zsh.sh

# Load .zshenv again: macOS reorders PATH in /etc/zprofile after the first load.
source $HOME/.zshenv

# aliases
source $HOME/.zshalias

# Load pyenv and virtualenvwrapper on first use. The pyenv shims are already on PATH.
function pyenv() {
  unfunction pyenv
  eval "$(command pyenv init - zsh)"
  pyenv "$@"
}
[[ -r "$HOME/.local/bin/virtualenvwrapper_lazy.sh" ]] && source "$HOME/.local/bin/virtualenvwrapper_lazy.sh"

# PROMPT COLORS
autoload -U colors
#
HISTFILE=~/.history
HISTSIZE=5000
SAVEHIST=5000
setopt APPEND_HISTORY # don't overwrite history; append instead
setopt INC_APPEND_HISTORY # append after each command
setopt SHARE_HISTORY # share history between shells
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_IGNORE_SPACE
setopt HIST_NO_STORE
setopt HIST_VERIFY
setopt EXTENDED_HISTORY
setopt HIST_SAVE_NO_DUPS
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt MENUCOMPLETE
setopt NOMATCH
unsetopt HIST_EXPIRE_DUPS_FIRST

# any local overrides
[[ ! -f ~/.zsh_local ]] || source ~/.zsh_local

# add local paths
export PATH=$HOME/bin:$HOME/.local/bin:$PATH

# Volta picks the node version, so it goes ahead of other copies of node
# (Hermes in ~/.local/bin, and Homebrew)
[[ -n "$VOLTA_HOME" ]] && export PATH="$VOLTA_HOME/bin:$PATH"

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# claude
export ENABLE_LSP_TOOL=1
