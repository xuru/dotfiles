# Xuru's dotfiles

Sets up a new Mac: Homebrew packages and apps, Python, Node, Terraform, zsh, vim and macOS preferences. The config files themselves (`.zshrc`, `.vimrc` and so on) live in Dropbox, and [Mackup](https://github.com/lra/mackup) links them into the home folder.

## Before you start

1. Update macOS: `sudo softwareupdate -i -a --restart`
2. Install Apple's command line tools: `xcode-select --install`
3. Install Dropbox, sign in and let the `Mackup` folder sync.

## Run it

```bash
git clone https://github.com/xuru/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

Add `--macos` to apply the macOS preferences too. The script is safe to run again.

## Files

| File | What it does |
| --- | --- |
| `bootstrap.sh` | Runs everything. Tool versions are at the top. |
| `Brewfile` | Homebrew packages and apps |
| `install/homebrew.sh` | Installs Homebrew and the Brewfile |
| `install/macos-defaults.sh` | macOS preferences |
| `install/macos-dock.sh` | Dock layout. `bootstrap.sh` doesn't run it, and it needs `dockutil`. |
| `functions.sh` | Colored output |

To update the Brewfile after installing or removing something:

```bash
brew bundle dump --force --tap --formula --cask --file ~/.dotfiles/Brewfile
```
