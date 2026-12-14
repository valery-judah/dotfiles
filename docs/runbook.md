# Dotfiles runbook

Step-by-step instructions for setting up, using, and changing this repo. For an overview of the layout, see the [README](../README.md). For a short list of the most used commands, type `h` in the terminal or read the [cheat sheet](cheatsheet.md).

Contents:

1. [Set up a new computer](#set-up-a-new-computer)
2. [Check and update the setup](#check-and-update-the-setup)
3. [Shell commands and aliases](#shell-commands-and-aliases)
4. [yazi file manager](#yazi-file-manager)
5. [Jump to yazi bookmarks from the shell (`ug`)](#jump-to-yazi-bookmarks-from-the-shell-ug)
6. [Python with uv](#python-with-uv)
7. [Change the shell config](#change-the-shell-config)
8. [Clean and back up zsh history](#clean-and-back-up-zsh-history)
9. [Measure shell start time](#measure-shell-start-time)
10. [Troubleshooting](#troubleshooting)

## Set up a new computer

The config works on macOS (Apple Silicon and Intel) and Linux. CI runs the tests, and the installer on a fresh runner, on both.

1. Install git. On macOS, running `git` the first time offers to install it with the Command Line Tools. On Linux, install zsh too: `sudo apt install zsh git`, or your package manager's equivalent.
2. Clone this repo (any folder works) and run the installer from it: `./install.sh` (or `make install`).
3. Open a new terminal, or run `exec zsh -l`. If the installer changed your login shell, log out and back in.
4. Set a Nerd Font as the terminal font. The Brewfile installs MesloLGS Nerd Font on macOS; on Linux, install one from [Nerd Fonts](https://www.nerdfonts.com/).
5. Optional: copy the examples you need, `cp .env.example .env` and `cp .zshrc.local.example ~/.zshrc.local`, and run `uv sync` if you'll run the repo's Python tasks and tests.

`./install.sh` runs these steps in order, and ends with the check described in the [next section](#check-and-update-the-setup):

| Step | What it does |
| --- | --- |
| `brew` | Installs [Homebrew](https://brew.sh/) if it's missing, after asking; then the tools in the `Brewfile` with `brew bundle`. Homebrew works on Linux too, and gives the same tool versions everywhere: yazi in particular needs a newer version than most Linux distributions ship |
| `zsh` | Clones oh-my-zsh, powerlevel10k, zsh-completions, fzf-tab, zsh-autosuggestions, zsh-syntax-highlighting and zsh-history-substring-search, skipping any that are already there. If your login shell isn't zsh, it asks to change it (`chsh`) |
| `links` | Links `zshenv`, `zshrc`, `zprofile` and `p10k.zsh` into the home folder as dotfiles, `yazi/` to `~/.config/yazi`, the commands in `bin/` into `~/.local/bin`, and the repo's `.backups` to `~/.backups/dotfiles`. Whatever is already in a link's place is moved to `~/.dotfiles_backup_<time>/` |
| `yazi` | Installs the yazi plugins and flavor listed in `yazi/package.toml` (`ya pkg install`) |
| `check` | Reports what's set up and what's missing, changing nothing |

To run some steps only, name them: `./install.sh links yazi`. The installer asks its questions only in a terminal; run from a script, it answers no, so it never installs Homebrew or changes the login shell on its own. `DOTFILES_BREWFILE=<file>` makes it use another Brewfile, for installing and checking.

Without Homebrew (on Linux, say), answer no when it asks, and install the tools in the `Brewfile` with your package manager; `./install.sh --check` lists the ones it can't find. The shell's fzf keys need fzf 0.48 or newer, which many distributions don't ship yet.

What stays on each computer and is not in git: `.env`, `~/.zshrc.local`, the yazi bookmarks (`yazi/bookmark`, which hold absolute paths), and the installed yazi plugins and flavors.

To undo the install, delete the symlinks (`~/.zshenv`, `~/.zshrc`, `~/.zprofile`, `~/.p10k.zsh`, `~/.config/yazi`, and the `bin/` links in `~/.local/bin`) and move your old files back from `~/.dotfiles_backup_<time>/`.

## Check and update the setup

`./install.sh --check` checks the setup and changes nothing. It exits with 1 when something is missing, and each problem comes with the command that fixes it. It reports:

- zsh, git, your login shell, and Homebrew;
- the tools in the `Brewfile`: whether they're installed, and whether a new shell finds them, or another copy first (an old `uv` in `~/.local/bin`, say);
- oh-my-zsh, powerlevel10k and the zsh plugins, and the links;
- what a new shell loads: oh-my-zsh, the theme and plugins, zsh-completions' completions, the Up and Down keys, fzf's keys and zoxide;
- yazi's plugins and flavor.

For the shell checks it starts a new zsh in a pseudo-terminal, the way a terminal app does, so it sees what a new terminal would. Anything that shell prints while starting is reported too, since every new terminal shows it.

`./install.sh --update` installs what's missing and updates the rest:

- the Brewfile's tools: `brew update`, then `brew bundle` with upgrades;
- oh-my-zsh and the zsh plugins: `git pull` in each clone. A folder that isn't a clone of its own, like a link to Homebrew's powerlevel10k, is left to its owner;
- yazi's plugins and flavor: `ya pkg upgrade`, which writes the new versions into `yazi/package.toml`; commit it.

The installer is `install.sh` plus a file per step in `install/`: `brew.sh`, `zsh.sh`, `links.sh`, `yazi.sh` and `check.sh`, with shared helpers in `lib.sh` and the shell checks in `check-shell.zsh`. A new Mac runs it with macOS's bash 3.2, so it avoids newer bash features (see `install/lib.sh`). `scripts/test_install.py` runs it against a copy of the repo and an empty home folder, with fake `git` and `brew`.

## Shell commands and aliases

The config is for zsh only. Coding agents that run commands in bash get PATH from the zsh session that started them, so they don't need a bash config.

| Command | What it does |
| --- | --- |
| `h` / `h <text>` / Ctrl+G | Search the [cheat sheet](cheatsheet.md) with fzf; Enter puts the chosen command on the prompt. Ctrl+G uses the text on the prompt as the search text. `h --edit` opens the cheat sheet |
| `y` / `y <path>` | Open yazi in the current folder (or `<path>`); when you quit, the shell moves to the folder yazi was in |
| `ug1`, `ug <key>`, `ug` | Jump to a yazi bookmark (see [below](#jump-to-yazi-bookmarks-from-the-shell-ug)) |
| `z <part>` / `zi` | Go to the folder you use most whose path contains `<part>`; `zi` picks one with fzf. zoxide learns the folders from `cd` in zsh and from yazi, whose `Z` key offers the same list |
| `mkcd <dir>` | Create a folder and `cd` into it |
| `copypath <path>` | Copy the absolute path of a file or folder to the clipboard |
| `zip-here <archive> <file>...` | Add files and folders to `<archive>.zip` in the current folder, each under its own name without parent folders |
| `b` | Go back to the previous folder (`cd -`) |
| `c` | Open the current folder in VS Code (only if `code` is installed) |
| `python`, `pip` | Run `python3` and `python3 -m pip` |
| `gc` | Stage everything and commit with a message (`ga . && gcam`) |
| `zshconfig` | Open `~/.zshrc` in vim |

Keys at the prompt:

| Key | What it does |
| --- | --- |
| Up / Down | Go through past commands that contain what you typed, anywhere in the command (zsh-history-substring-search). With nothing typed, all of them |
| Ctrl+R | Search the history with fzf |
| Ctrl+T | Pick files and folders below this one with fzf, and put them on the prompt |
| Alt+C | Pick a folder below this one with fzf and go there (on macOS, see [Troubleshooting](#troubleshooting)) |
| Tab | Complete, with a fzf list when there are several choices (fzf-tab); after `**`, search for paths with fzf, e.g. `vim **<Tab>` |
| Ctrl+G | Search the cheat sheet (see `h` above) |

`copypath` and `zip-here` are scripts in `bin/` and work from any program. The rest are shell functions and aliases defined in `shell/shared/helpers.sh`, `shell/zsh/help.zsh`, `shell/zsh/aliases.zsh`, and `shell/zsh/python.zsh`.

To add a new command, put a script in `bin/` and run `./install.sh` to link it, or add a function to `shell/shared/helpers.sh` if it has to change the current shell (for example, to `cd`). Add a test to `scripts/test_shell_configs.py`, and a row to `docs/cheatsheet.md` if you'll use it often.

## yazi file manager

The config lives in `yazi/` and is linked to `~/.config/yazi`. For how to use yazi day to day (moving around, tabs, selection, search, compressing, shell commands, and changing the config), see the [yazi runbook](yazi.md). Coming from ranger: [ranger notes](ranger.md).

Keys added by this repo (`yazi/keymap.toml`):

| Key | What it does |
| --- | --- |
| `u a`, `u r`, `u d`, `u D` | Add, rename, delete by key, delete with fzf: bookmarks |
| `u g`, `u G` | Jump to a bookmark by key / with fzf |
| `T` | Cycle column layouts |
| `\ p` / `\ P` | Show or hide the preview / maximize or restore it |
| `\ h` | Show or hide the parent column |
| `\ c` | Maximize or restore the current column |
| `\ r` | Reset the column widths |
| `c r` / `c R` | Copy the relative path of the file / of the current folder |
| `C` | Compress the selected files with ouch |

Plugins are listed in `yazi/package.toml`. To install or update them, run `ya pkg install` or `ya pkg upgrade`. Installed copies are not tracked in git, except `cycle-layout.yazi` and `copy-relative.yazi`, which are this repo's own. After `ya pkg upgrade`, commit the new pins in `package.toml`.

What yazi needs on the system:

- yazi 26.8.15 or newer (toggle-pane requires it); `brew install yazi` gives a current version.
- `fzf` for the bookmark search (`u G`, `u D`), and `ouch` for `C`. Both are in the `Brewfile`.
- On Linux, a clipboard tool for `c r` / `c R`: `wl-clipboard` on Wayland, or `xclip` or `xsel` on X11.
- For previews of PDFs, videos and images: the preview tools in the `Brewfile`, and in macOS Terminal.app also `chafa` (it can't show real images). See [Previews](yazi.md#previews).

To see what yazi finds (config files, terminal, preview tools, clipboard), run `ya env`. `scripts/test_yazi_config.py` runs the real yazi with this config and checks the repo's keys and plugins; run `uv run poe test` after upgrading yazi or its plugins.

## Jump to yazi bookmarks from the shell (`ug`)

`ug` reads the bookmarks that the yamb.yazi plugin saves in `~/.config/yazi/bookmark` and moves the shell to the bookmarked folder. The name matches the `u g` key in yazi. Each bookmark has a tag (its name), a path, and a one-character key.

| Command | What it does |
| --- | --- |
| `ug1`, `ugp`, `ugn`, ... | Go to the bookmark with that key (`ug` plus the key, no space) |
| `ug 1` | Same as `ug1` |
| `ug phased` | Go to the bookmark with that tag; a key match wins over a tag match |
| `ug` | Pick a bookmark with fzf (prints the list if fzf isn't installed) |
| `ug --reload` | Reread the bookmark file and rebuild the `ug<key>` aliases in this shell |
| `uv run poe ug-list` | Show each bookmark and the alias it gets, without changing anything |

If a bookmark points to a file, `ug` goes to the folder that holds the file.

The `ug<key>` aliases are built when the shell starts (about 0.2 ms) and again each time you leave yazi through `y`. Only keys made of letters or digits get an alias; `ug <key>` works for any key. After changing bookmarks:

1. If you opened yazi with `y`, there's nothing to do.
2. If you opened `yazi` directly, edited the file, or changed bookmarks in another terminal, run `ug --reload`.

`uv run poe ug-list` can't apply the aliases: a poe task runs as a separate process and can't change your terminal's aliases.

## Python with uv

Python versions and environments are managed by uv. pyenv and conda aren't used.

| Task | Command |
| --- | --- |
| Install a Python version | `uv python install 3.12` |
| Set a project's Python version | `uv python pin 3.12` (writes `.python-version`) |
| Add a package to a project | `uv add <package>` |
| Run something in the project environment | `uv run <command>`, e.g. `uv run python script.py` |
| Run a tool once without installing it | `uvx <tool>`, or `uvx --from <package> <command>` |
| Install a command for every shell | `uv tool install <package>`; list with `uv tool list` |

Outside a project, `python` and `pip` run Homebrew's newest `python3`. Homebrew's Python refuses `pip install` outside a virtual environment, so use `uv add` or `uv tool install`. Inside an activated venv, `python` uses the venv's Python. uv venvs don't include pip, so install packages there with `uv add` or `uv pip install`.

Keep packages that only one project needs in that project (`uv add`), and use `uv tool install` only for commands you use in many places.

## Change the shell config

Where things live:

- `zshrc`, `zprofile`: entry files; they find the repo and load the modules in order.
- `zshenv`: read by every zsh, scripts included, so it only sets `skip_global_compinit`: on Ubuntu, that stops `/etc/zsh/zshrc` from running compinit before oh-my-zsh runs it again.
- `shell/shared/`: PATH (`path.sh`), Homebrew (`homebrew.sh`), `.env` loading (`env.sh`), and functions (`helpers.sh`).
- `shell/zsh/`: oh-my-zsh, its plugins and the Up/Down keys (`core.zsh`), history, prompt, fzf, zoxide, aliases, and editor integrations. `cached-init.zsh` caches the init scripts of fzf and zoxide.
- `install.sh` and `install/`: the installer and its check; see [Check and update the setup](#check-and-update-the-setup).
- `~/.zshrc.local`: machine-specific settings, loaded last. Use these for personal paths, aliases, and anything a tool installer wants to add.
- `.env` in the repo: environment variables and secrets, loaded into every shell. Never commit it; `.env.example` holds placeholder names.

After an edit:

1. Check the syntax: `make check-shell`.
2. Run the checks: `uv run poe verify` (formatting, lint, and tests).
3. Load the change in your terminal: `exec zsh`.

If the new config breaks your shell, open a terminal with a clean config to fix it: `zsh -f` (zsh with no config).

## Clean and back up zsh history

The history file is `~/.local/state/zsh/history`. The cleaner removes commands listed in `scripts/commands_to_remove.txt` (one pattern per line, `*` allowed), drops very short commands, normalizes whitespace, and keeps only the most recent copy of repeated commands.

Backups are kept outside the repo, in `~/.backups/dotfiles/` (set `DOTFILES_BACKUP_DIR` to use another folder). The repo's `.backups` is a symlink to that folder, created by `./install.sh`, so you can open the backups from the repo. The folder holds:

- `history/history_<timestamp>.bak`: a copy of the history file, written by `hist-clean` before each change.
- `snapshots/<timestamp-or-tag>/`: the history file and `.env`, written by `make backup-state`.

To clean the history:

1. Preview the changes: `uv run poe hist-dry-run`. It writes nothing, not even a backup.
2. Apply them: `uv run poe hist-clean`.
3. Load the cleaned history in open terminals: `exec zsh`, or open a new terminal. Terminals that stay open keep the old entries in memory until then.
4. To also run the tests afterwards: `uv run poe workflow`.

To undo a cleanup, copy a backup over the history file: `cp ~/.backups/dotfiles/history/history_<timestamp>.bak ~/.local/state/zsh/history`.

To take a snapshot of the history and `.env`: `make backup-state`, or `make backup-state TAG=before-cleanup` to name the folder.

## Measure shell start time

A new zsh starts in about 90 ms. To check it after a change:

```bash
for i in 1 2 3; do /usr/bin/time -p zsh -l -i -c exit 2>&1 | grep real; done
```

To see which functions take the time, use zsh's profiler. `ZDOTDIR` points at an empty folder so `~/.zshrc` loads only once, after the profiler starts:

```bash
ZDOTDIR=$(mktemp -d) zsh -i -c 'zmodload zsh/zprof; source ~/.zshrc; zprof' | head -20
```

Most of the remaining time is oh-my-zsh and its plugins (about 50 ms). Avoid adding `eval "$(<tool> init)"` lines that run on every start; they start a new process each time. Put tools in `~/.local/bin` or on PATH instead when you can. When a tool needs its init script, load it with `_dotfiles_cached_init` from `shell/zsh/cached-init.zsh`, as `shell/zsh/zoxide.zsh` and `shell/zsh/fzf.zsh` do: the script is saved once and rebuilt only when the tool's binary changes, so loading it costs well under a millisecond.

## Troubleshooting

- **Something doesn't work as described here:** run `./install.sh --check`; it lists what's missing and the command that fixes it.
- **A command is missing after `./install.sh`:** run `exec zsh -l` so the shell rereads PATH.
- **Alt+C types `ç` on macOS:** the terminal sends Option+C as a letter. In Terminal.app, turn on Settings > Profiles > Keyboard > "Use Option as Meta key"; in iTerm2, set Settings > Profiles > Keys > "Left Option key" to Esc+.
- **Ctrl+R, Ctrl+T or Alt+C doesn't open fzf:** `./install.sh --check` says why. `shell/zsh/fzf.zsh` loads fzf's keys with `fzf --zsh`, which needs fzf 0.48 or newer. `~/.fzf.zsh` is only loaded when no fzf is on PATH, for an fzf installed with its own install script.
- **The terminal in VS Code behaves differently:** VS Code adds its own shell integration when `terminal.integrated.shellIntegration.enabled` is on, and this config turns off p10k instant prompt there (`shell/zsh/bootstrap.zsh`). Check that VS Code's default terminal profile is zsh.
- **`gitstatus failed to initialize` when running `zsh -i -c ...` from a script:** powerlevel10k's git status helper needs a real terminal. It's harmless in scripts and doesn't appear in normal terminals.
- **`python: command not found` or a "no such file" error from `~/.pyenv/shims`:** the terminal was opened before pyenv was removed. Run `exec zsh`.
- **`ug: no bookmark file at ...`:** no bookmark has been saved yet, or `YAZI_CONFIG_HOME` points somewhere else. Add one with `u a` in yazi.
- **A yazi key from this repo does nothing, or `q` in yazi asks about unfinished tasks:** a plugin failed; see [yazi troubleshooting](yazi.md#troubleshooting).
- **`ug: no bookmark with key or tag "x"`:** run `uv run poe ug-list` to see the current keys and tags.
- **`ug1: command not found` right after adding a bookmark:** run `ug --reload`, or open a new shell.
