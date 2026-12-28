# Set up a Mac

Everything here is for a Mac. For everyday changes afterwards, see the [README](README.md).

## 1. Prepare

1. Update macOS, then restart:

   ```bash
   sudo softwareupdate -i -a --restart
   ```

2. Install Apple's command line tools:

   ```bash
   xcode-select --install
   ```

   This opens an installer. Wait for it to finish before you go on.

3. Install Dropbox, sign in, and wait for the `dotfiles-private` folder to sync. If you skip this, setup still works, but Git and SSH won't have your settings until Dropbox syncs and you run `~/.dotfiles/install/link.sh`.

## 2. Run the setup

1. Get the files:

   ```bash
   git clone https://github.com/xuru/dotfiles.git ~/.dotfiles
   ```

2. Decide whether to apply the [macOS preferences](#macos-preferences). They replace the current ones without saving them, and set the hostname to `xuru.mbp.local`. If you have another Mac with that name, change it in `install/macos-defaults.sh` first.

3. Run the setup. You may be asked for your password.

   ```bash
   ~/.dotfiles/bootstrap.sh --macos
   ```

   To keep the current macOS preferences, leave out `--macos`.

It installs:

| What | How |
| --- | --- |
| Packages and apps in `Brewfile` | Homebrew |
| Python | `pyenv` |
| Node | Volta |
| Terraform | `tfenv` |
| `virtualenvwrapper`, `poetry`, `pre-commit`, `ruff` | `pipx` |
| Oh My Zsh, Powerlevel10k, iTerm shell integration, vim plugins | Downloaded directly |

It then links the config files from `home/`, `home-mac/` and `~/Dropbox/dotfiles-private`. Files already in the way are moved to `~/.dotfiles_backup`.

## 3. Finish

1. Restart the Mac.
2. Install the apps that aren't in `Brewfile`: iTerm, Obsidian, PyCharm, Docker and 1Password.
3. In iTerm, choose a Nerd Font, such as Hack Nerd Font, or the prompt icons won't show.
4. Create `~/.zsh_local` for your [tokens and keys](README.md#tokens-and-keys).
5. Add your SSH key as `~/.ssh/github`. zsh loads it at startup.
6. Sign in to GitHub with `gh auth login`.
7. Set up [PyCharm](README.md#pycharm) and [Obsidian](README.md#obsidian).

## 4. Check it

Open a new terminal and run:

```bash
node --version && python --version && terraform version
git config user.email
ls -l ~/.zshrc
```

The versions should match the top of `bootstrap.sh`, your email should appear once the Dropbox files are linked, and `.zshrc` should point to `~/.dotfiles/home`.

## Packages

Install or remove packages with `brew` as usual, then update the list:

```bash
brew bundle dump --force --tap --formula --cask --file ~/.dotfiles/Brewfile
```

This rewrites the whole file, including the two comment lines at the top. It lists only what's installed on this Mac, so a package that failed to install disappears from the list. Before you commit, run `git -C ~/.dotfiles diff Brewfile`, put the comment lines back, and check that nothing is missing.

To update everything that's installed:

```bash
brew update && brew upgrade && brew cleanup
```

- **Terraform isn't in Homebrew.** It comes from `tfenv`. See [how to change its version](README.md#change-a-python-node-or-terraform-version).
- **`postgresql@16` is there for its command-line tools,** such as `psql` and `pg_dump`. Keep its version in step with the database you connect to.

## macOS preferences

`bootstrap.sh --macos` applies these, or run `install/macos-defaults.sh` on its own. They cover the Dock, Finder, keyboard, trackpad and sleep, and a few general settings.

- It needs your password, and it closes System Settings.
- It sets the hostname to `xuru.mbp.local`.
- It doesn't save the old values, so read the file before you run it.

## Dock layout

`install/macos-dock.sh` isn't part of the setup, and its app list is out of date. To use it:

1. Install its tool: `brew install dockutil`
2. Edit the app list in the script.
3. Run `~/.dotfiles/install/macos-dock.sh`. It clears the Dock first.
