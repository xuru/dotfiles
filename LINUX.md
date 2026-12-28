# Set up Linux (Bazzite)

Everything here is for Bazzite. For everyday changes afterwards, see the [README](README.md).

The setup has been tested in a Fedora container, not on Bazzite itself, so watch the output on the first run.

## 1. Prepare

Nothing to install. Bazzite already has Homebrew and Git.

## 2. Run the setup

```bash
git clone https://github.com/xuru/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

It installs:

| What | How |
| --- | --- |
| Packages and fonts in `Brewfile.linux`, including Claude Code and 1Password CLI | Homebrew |
| Obsidian | Flatpak |
| Python | `uv` |
| Node | Volta |
| Oh My Zsh, Powerlevel10k, vim plugins | Downloaded directly |

It then links the config files from `home/`. Files already in the way are moved to `~/.dotfiles_backup`.

The setup doesn't use `rpm-ostree` or change the base system. A message that private files were skipped is normal, because those come from Dropbox.

## 3. Finish

1. Set your terminal app to run this command, so it opens zsh:

   ```text
   /home/linuxbrew/.linuxbrew/bin/zsh -l
   ```

   Leave bash as the login shell. If zsh or Homebrew breaks, you can still log in.

2. In the terminal app, choose a Nerd Font, such as Hack Nerd Font, or the prompt icons won't show.
3. Set your Git name and email. Private files don't sync here, so `.gitconfig` starts empty.

   ```bash
   git config --global user.name "NAME"
   git config --global user.email "EMAIL"
   ```

4. Add your SSH key as `~/.ssh/github`. zsh loads it at startup, and shows a message if `~/.ssh` doesn't exist.
5. Sign in to GitHub with `gh auth login`, so you can push changes.
6. Create `~/.zsh_local` for your [tokens and keys](README.md#tokens-and-keys).
7. Set up [PyCharm](README.md#pycharm) and [Obsidian](README.md#obsidian).

## 4. Check it

Open a new terminal and run:

```bash
echo $OS
node --version
uv python list --only-installed
ls -l ~/.zshrc
```

You should see `linux`, the versions from the top of `bootstrap.sh`, and `.zshrc` pointing to `~/.dotfiles/home`.

## Packages

`Brewfile.linux` is edited by hand:

1. Add a line, such as `brew "ripgrep"`. For a desktop app from Flathub, use `flatpak "APP_ID"`.
2. Install it:

   ```bash
   brew bundle --file ~/.dotfiles/Brewfile.linux
   ```

3. Commit and push.

To remove a package, delete its line, run `brew uninstall NAME` (or `flatpak uninstall APP_ID`), then commit and push.

To update everything from Homebrew:

```bash
brew update && brew upgrade && brew cleanup
```

Don't run `brew bundle dump` here. It would overwrite the hand-written file.

If something needs system access and isn't in Homebrew or Flathub, see [Bazzite's software guide](https://docs.bazzite.gg/Installing_and_Managing_Software/software-intro/).

## How it differs from the Mac

- **No work tools.** AWS, Terraform and PostgreSQL tools are left out. Add them to `Brewfile.linux` if you need them.
- **Python comes from `uv`, not `pyenv`.** `pyenv` compiles Python, and Bazzite has no compiler. Use `uv venv` for project environments.
- **Homebrew comes last in the PATH.** If Bazzite has its own copy of a tool, such as Git, that one runs. This keeps Homebrew from replacing tools the desktop needs.
- **The editor is `vim`,** not MacVim.
- **Copying from tmux uses `wl-copy`.** If `y` in copy mode doesn't reach the clipboard, check that `wl-copy` is installed.
