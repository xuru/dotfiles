# Xuru's dotfiles

Sets up a new Mac, or a Linux machine that uses Homebrew, such as [Bazzite](https://bazzite.gg). Installs Homebrew packages, language versions, zsh and vim, and links the shared dotfiles in `home/` into the home folder.

This repo is public. Keep tokens in `~/.zsh_local`, which isn't synced.

## Before you start

**Mac**

1. Update macOS: `sudo softwareupdate -i -a --restart`
2. Install Apple's command line tools: `xcode-select --install`
3. Install Dropbox, sign in and let the `dotfiles-private` folder sync. It holds private files, such as `.gitconfig` and `.ssh/config`.

**Bazzite:** nothing. Homebrew and Git are already there.

## Run it

```bash
git clone https://github.com/xuru/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

On a Mac, add `--macos` to apply the macOS preferences too. The script is safe to run again.

## Finish on Linux

- Set your terminal app to run `/home/linuxbrew/.linuxbrew/bin/zsh -l`, and pick a Nerd Font such as Hack. Leave bash as the login shell, so a problem with zsh or Homebrew can't lock you out.
- Set your Git name and email. `.gitconfig` isn't in this repo.
- Add your SSH key as `~/.ssh/github`. zsh loads it at startup.

## Add a file

Move it to the same path under `home/`, or under `~/Dropbox/dotfiles-private` if it's private, then run `install/link.sh`. Keep each file in only one of them: the script stops if it finds the same file in both.

## Files

| File | What it does |
| --- | --- |
| `bootstrap.sh` | Runs everything. Tool versions are at the top. |
| `home/` | Dotfiles shared by Mac and Linux |
| `Brewfile` | Homebrew packages and apps for Mac |
| `Brewfile.linux` | Homebrew packages for Linux, edited by hand |
| `install/homebrew.sh` | Installs Homebrew and the right Brewfile |
| `install/link.sh` | Links `home/`, then `~/Dropbox/dotfiles-private` if it's there, into the home folder. Moves existing files to `~/.dotfiles_backup`. |
| `install/macos-defaults.sh` | macOS preferences |
| `install/macos-dock.sh` | Dock layout. `bootstrap.sh` doesn't run it, and it needs `dockutil`. |
| `functions.sh` | Colored output |

To update the Mac Brewfile after installing or removing something:

```bash
brew bundle dump --force --tap --formula --cask --file ~/.dotfiles/Brewfile
```
