# Xuru's dotfiles

My setup for a Mac and for Linux on [Bazzite](https://bazzite.gg): Homebrew packages, language versions, zsh, vim and shared config files.

**Setting up a machine? Go straight to its guide:**

- **[Mac](MAC.md)**
- **[Linux (Bazzite)](LINUX.md)**

This page covers what's the same on both: where files live, everyday changes, and fixing problems.

> **This repo is public.** Put tokens and keys in `~/.zsh_local`, never in `home/`.

## Contents

- [Where config files live](#where-config-files-live)
- [Everyday changes](#everyday-changes)
- [Tokens and keys](#tokens-and-keys)
- [PyCharm](#pycharm)
- [Obsidian](#obsidian)
- [Local LLM with Claude Code](#local-llm-with-claude-code)
- [Undo a change or fix a problem](#undo-a-change-or-fix-a-problem)
- [What each file does](#what-each-file-does)

## Where config files live

Each config file has one real copy. The file in the home folder is a link to it, so you can edit either path.

| Place | What goes there | Which machines |
| --- | --- | --- |
| `~/.dotfiles/home` | Shared settings with nothing private: zsh, vim, tmux and so on | All, through GitHub |
| `~/.dotfiles/home-mac` and `home-linux` | Settings for one system only, such as `.ideavimrc.local` | That system, through GitHub |
| `~/Dropbox/dotfiles-private` | Private files: `.gitconfig`, `.ssh/config`, GPG settings, the rest of `~/bin` | Macs, through Dropbox |
| `~/.zsh_local` | Tokens and keys | Only the machine it's on |

These aren't managed here:

- **App settings:** use the app's own sync. See [PyCharm](#pycharm) and [Obsidian](#obsidian).
- **Logins:** sign in again on each machine.
- **SSH and GPG keys:** add them to each machine by hand. Only their settings sync.

## Everyday changes

### Change a shared setting

1. Edit the file as usual, for example `~/.zshrc`.
2. Commit and push from `~/.dotfiles`.
3. On the other machine, get the change and link any new files:

   ```bash
   cd ~/.dotfiles && git pull && install/link.sh
   ```

4. Run `exec zsh` in open terminals.

If a setting should differ between systems, check `$OS` in the zsh files. It's `macosx` on a Mac and `linux` on Linux.

### Add a config file

1. Move the file to the same path under `~/.dotfiles/home`. If it's private, use `~/Dropbox/dotfiles-private` instead. For example, `~/.config/foo/config` becomes `~/.dotfiles/home/.config/foo/config`.
2. Run `~/.dotfiles/install/link.sh`.

For a file that only one system needs, use `home-mac` or `home-linux` instead of `home`.

Keep a file in only one place. If a machine would get it from two, `link.sh` stops and names the file.

### Stop sharing a config file

1. Check that the file is a link: `ls -l ~/.example`. If it isn't, it may hold newer changes, so save a copy first.
2. Replace the link with the real file:

   ```bash
   rm ~/.example && mv ~/.dotfiles/home/.example ~/.example
   ```

3. If the other machine should keep the setting, turn its link into an ordinary file **before** you pull there:

   ```bash
   cp ~/.example ~/.example.keep && rm ~/.example && mv ~/.example.keep ~/.example
   ```

4. Commit and push, then pull on the other machine. If you skipped step 3, delete the broken link there.

### Add or remove a package

The two systems have separate lists. See [packages on a Mac](MAC.md#packages) or [packages on Linux](LINUX.md#packages).

### Change a Python, Node or Terraform version

1. Edit the versions at the top of `bootstrap.sh`.
2. Run `~/.dotfiles/bootstrap.sh`. It skips what's already installed, but it does update Homebrew packages.
3. Commit and push.
4. On the other machine, pull and run `bootstrap.sh` there too. `link.sh` alone doesn't install versions.

Terraform is only installed on a Mac.

## Tokens and keys

zsh loads `~/.zsh_local` when a terminal opens. It isn't synced or committed, so create it on each machine:

```bash
touch ~/.zsh_local && chmod 600 ~/.zsh_local
```

Add one line for each token:

```bash
export SENTRY_AUTH_TOKEN="..."
export LOCAL_LLM_API_KEY="..."
```

| Variable | Used by |
| --- | --- |
| `SENTRY_AUTH_TOKEN` | The `sentry` command |
| `LOCAL_LLM_API_KEY` | `claude-local` |

## PyCharm

PyCharm syncs its own settings through your JetBrains account, so they aren't in this repo. The exceptions are `.ideavimrc` in `home/`, and `.ideavimrc.local` in `home-mac/` and `home-linux/`.

1. Install PyCharm with [JetBrains Toolbox](https://www.jetbrains.com/toolbox-app/) and sign in.
2. Turn on **Backup and Sync** in the settings, and choose to get the settings from your account.
3. Set the memory limit to 4096 MB in **Help > Change Memory Settings**.
4. Install the plugins that are left out of the sync, such as Claude Code and AWS.
5. Choose a Python interpreter for each project.

## Obsidian

Obsidian keeps its settings inside each vault. A vault that syncs between machines brings its settings along, so it needs nothing from here.

To give another vault the same theme, plugins and basic settings:

1. Close Obsidian.
2. Run the script with the path to the vault. The folder must already exist.

   ```bash
   ~/.dotfiles/install/obsidian.sh ~/path/to/vault
   ```

3. Open the vault, and trust it when Obsidian asks. Plugins stay off until you do.

This is a one-time copy, so later changes stay in that vault. To change what new vaults get, edit the files in `obsidian/`. The script never touches notes, and moves any settings it replaces to `~/.dotfiles_backup`.

## Local LLM with Claude Code

`claude-local` runs Claude Code against the LLM server on the home network instead of Anthropic.

1. Check that the server answers. Any response, even an error page, means you can reach it:

   ```bash
   curl -i http://10.0.0.180:8888
   ```

2. Add `LOCAL_LLM_API_KEY` to `~/.zsh_local`, then run `exec zsh`.
3. Run `claude-local`. It uses the Claude Code that Homebrew installs on both systems.

The server address (`10.0.0.180:8888`) and model names are set in `home/bin/claude-local`. Change them there if the server moves or loads different models.

## Undo a change or fix a problem

**Restore a file that `link.sh` replaced.** Each run that moves files makes a dated folder in `~/.dotfiles_backup`. Check that `~/.example` is a link with `ls -l`, then delete it and move the old file back:

```bash
rm ~/.example && mv ~/.dotfiles_backup/DATE/.example ~/.example
```

The next `link.sh` run links it again. To prevent that, take the file out of `home/`, which also affects the other machine. See [Stop sharing a config file](#stop-sharing-a-config-file).

**A setting changed on this machine but Git shows nothing.** An app may have replaced the link with an ordinary file. Check with `ls -l ~/.example`. To keep the change, copy the file over the one in `home/`, then run `link.sh`.

**`link.sh` says a file is in more than one place.** Compare the copies, keep one, and run it again.

**Some Homebrew packages failed.** `bootstrap.sh` warns you and carries on. Fix the problem shown, then run it again.

**vim shows errors about missing plugins.** Open vim and run `:PlugInstall`.

**zsh doesn't start properly.** Get a working shell by running `bash`. If the terminal closes at once, set the terminal app to run `/bin/bash`. Then look at what changed, including in `~/.zsh_local`, which Git doesn't track:

```bash
git -C ~/.dotfiles diff
git -C ~/.dotfiles log -p -3 -- home
```

## What each file does

| File | What it does |
| --- | --- |
| `bootstrap.sh` | Sets up a machine. Detects the system. Safe to run again. |
| `home/` | Config files shared by both systems |
| `home-mac/`, `home-linux/` | Config files for one system only |
| `Brewfile` | Packages and apps for a Mac |
| `Brewfile.linux` | Packages for Linux |
| `obsidian/` | Settings that `obsidian.sh` copies into a vault |
| `install/homebrew.sh` | Installs Homebrew and the right package list. Run by `bootstrap.sh`. |
| `install/link.sh` | Links config files into the home folder. Run by `bootstrap.sh`, or on its own. |
| `install/obsidian.sh` | Sets up an Obsidian vault. Run it yourself. |
| `install/macos-defaults.sh` | macOS preferences. Run by `bootstrap.sh --macos`. |
| `install/macos-dock.sh` | Dock layout. Run it yourself. See [the Mac guide](MAC.md#dock-layout). |
| `functions.sh` | Colored messages for the scripts |
