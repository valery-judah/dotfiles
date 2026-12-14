# Dotfiles

[![CI](https://github.com/valery-judah/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/valery-judah/dotfiles/actions/workflows/ci.yml)

zsh config with a thin `zshrc` entrypoint, small modules, XDG-friendly history, and repo-local `.env` loading, plus a [yazi](https://yazi-rs.github.io/) file manager config. Works on macOS (Apple Silicon and Intel) and Linux.

For step-by-step instructions (setup, commands, yazi, Python with uv, changing the config, history cleanup, and troubleshooting), see the [runbook](docs/runbook.md); for yazi in depth, the [yazi runbook](docs/yazi.md). For a short list of the most used commands, type `h` in the terminal or read the [cheat sheet](docs/cheatsheet.md).

## Quick Start

1. Install git. macOS asks to install it (with the Command Line Tools) the first time you run `git`; on Linux, install zsh too, e.g. `sudo apt install zsh git`.
2. Clone the repo (any folder works) and run the installer:
   ```bash
   git clone https://github.com/valery-judah/dotfiles.git ~/projects/dotfiles
   cd ~/projects/dotfiles
   ./install.sh
   ```
   It installs [Homebrew](https://brew.sh/) if it's missing and the tools in the `Brewfile`, clones oh-my-zsh, powerlevel10k and the zsh plugins, links the config into your home folder, installs yazi's plugins, and ends with a check of the result. It asks before installing Homebrew or changing your login shell, and moves files it would replace to `~/.dotfiles_backup_<time>/`. Running it again is safe: each step only adds what's missing.
3. Open a new terminal, and set a Nerd Font as its font so the prompt and yazi icons show. The Brewfile installs MesloLGS Nerd Font on macOS.
4. Optional: `cp .env.example .env` for environment variables in every shell, `cp .zshrc.local.example ~/.zshrc.local` for personal aliases, and `uv sync` to run the repo's Python tasks and tests.

Later, `./install.sh --check` reports what's set up and what's missing, and `./install.sh --update` updates the tools, oh-my-zsh, the zsh plugins and yazi's plugins. `./install.sh --help` lists the steps; details are in the [runbook](docs/runbook.md#set-up-a-new-computer).

## Python Command Model

- Use `uv sync` to install/update the repo environment.
- Use `uv run poe <task>` for Python developer tasks.
- Use `make <target>` as a convenience wrapper, especially for shell-specific helpers.

Common Python tasks:

```bash
uv run poe fmt
uv run poe fmt-check
uv run poe lint
uv run poe test
uv run poe verify
uv run poe hist-dry-run
uv run poe workflow
```

## Layout

- `install.sh`: sets up a computer and checks it; each step is a file in `install/` (`brew.sh`, `zsh.sh`, `links.sh`, `yazi.sh`, `check.sh`).
- `zshrc`, `zprofile`: thin entrypoints that resolve the repo root and source modules.
- `zshenv`: read by every zsh, so it only sets `skip_global_compinit`, which stops Ubuntu's `/etc/zsh/zshrc` from running compinit before oh-my-zsh runs it again.
- `p10k.zsh`: powerlevel10k prompt config, linked to `~/.p10k.zsh`.
- `Brewfile`: tools the config uses, for `brew bundle` on macOS or Linux.
- `bin/`: small user commands installed into `~/.local/bin` by `install.sh`.
- `shell/shared/`: PATH, Homebrew, `.env`, and helper functions, written in plain sh syntax where possible.
- `shell/zsh/`: zsh-only bootstrap, oh-my-zsh, history, prompt, and shell options.
- `yazi/`: yazi config, plugins, and bookmarks; linked to `~/.config/yazi` by `install.sh`.
- `docs/`: the [runbook](docs/runbook.md), the [yazi runbook](docs/yazi.md), [ranger notes](docs/ranger.md), the [cheat sheet](docs/cheatsheet.md) that `h` searches, and [research on terminal help tools](docs/terminal-help-tools.md).
- `.zshrc.local.example`: template for personal aliases and other machine-specific overrides.
- `.github/workflows/ci.yml`: shell syntax checks, lint and tests on macOS and Ubuntu, and a run of `install.sh` on a fresh runner of each.

## Local Overrides

- Base tracked config is portable by default.
- Put personal paths, directory aliases, and lines that tool installers add in `~/.zshrc.local`.
- `zshrc` sources that file last, so they override tracked defaults cleanly.

## Environment Variables

- Repo `.env` is loaded automatically from `$DOTFILES_ROOT/.env`.
- The repo root is resolved dynamically from the sourced entrypoint, so the checkout path does not need to be hardcoded.
- Keep secrets in `.env`; do not commit them.

## Zsh Highlights

- oh-my-zsh plugins: `git docker fzf-tab zsh-history-substring-search zsh-autosuggestions zsh-syntax-highlighting`, plus the completions from zsh-completions, which go on `fpath` before oh-my-zsh runs `compinit`
- Up and Down search history for what you typed, anywhere in a command
- fzf keys: Ctrl+R searches history, Ctrl+T puts files on the prompt, Alt+C goes to a folder (`shell/zsh/fzf.zsh`; needs fzf 0.48 or newer)
- zoxide: `z <part>` and `zi` jump to folders you visited (`shell/zsh/zoxide.zsh`)
- The init scripts of fzf and zoxide are cached (`shell/zsh/cached-init.zsh`), so a new shell doesn't start them; a new shell takes about 80 ms
- PATH: your own folders (`~/.local/bin`) first, then Homebrew's, then the system's, also in a login shell started from another shell (`exec zsh -l`, tmux)
- Custom completion directory: `~/.zsh/completions` is added to `fpath`
- History path: `${XDG_STATE_HOME:-~/.local/state}/zsh/history`
- Powerlevel10k with instant prompt, configured by the tracked `p10k.zsh`
- Shared helpers include `mkcd`, `y`, `ug`, `c`, and `b`
- Repo commands installed into `~/.local/bin`: `copypath` and `zip-here`

## Commands

### `h`

Searches the [cheat sheet](docs/cheatsheet.md) with fzf. Enter puts the chosen command on the prompt so you can edit and run it; key presses are only shown. For other tools that do this and why `h` works this way, see [terminal-help-tools.md](docs/terminal-help-tools.md).

- `h`: search all rows
- Ctrl+G at the prompt: the same search, using the text you typed as the search text; the chosen command replaces it
- `h <text>`: start the search with `<text>`, e.g. `h uv`
- `h --edit`: open the cheat sheet in the editor
- `h --list`: print the rows without fzf

### `copypath`

- Installed into `~/.local/bin` by `./install.sh` or `make install`
- Copies an absolute file or directory path to the clipboard with `pbcopy` (macOS), `wl-copy` (Wayland), or `xclip`/`xsel` (X11)
- Accepts normal shell filename completion when you type an argument and press `Tab`

Examples:

```bash
copypath myfile.txt
copypath ./src/main.py
copypath ../some-folder
```

If `copypath` is not available in the current shell after install, start a new shell once:

```bash
exec zsh -l
```

### `y`

- Runs `yazi` and applies its selected directory back to the current shell
- `y` starts in the current directory, matching `y .`
- `y <path>` still opens a specific path when you want it

### `ug`

Jumps to yazi bookmarks from the shell. Full steps and troubleshooting: [runbook](docs/runbook.md#jump-to-yazi-bookmarks-from-the-shell-ug).

- `ug1`, `ugp`, ...: go to the bookmark with that key
- `ug <key>` or `ug <tag>`: same, with a space, e.g. `ug 1` or `ug phased`
- `ug`: pick a bookmark with fzf
- `ug --reload`: rebuild the aliases after bookmarks change outside `y`
- `uv run poe ug-list`: show each bookmark and its alias

## Scripts And Make Targets

- `make hist-dry-run`: preview zsh history cleanup through `uv run poe`
- `make hist-clean`: clean zsh history through `uv run poe`; backups go to `~/.backups/dotfiles/history/`
- `make backup-state`: copy zsh history and `.env` into `~/.backups/dotfiles/snapshots/` (the repo's `.backups` links there)
- `make fmt`: format Python files
- `make fmt-check`: check Python formatting
- `make lint`: run Python lint checks
- `make test`: run `pytest` through `uv run poe`
- `make verify`: run formatting, lint, and tests through `uv run poe`
- `make check-shell`: run syntax checks for tracked shell entrypoints and modules
- `make workflow`: run the history cleaner and test suite through `uv run poe`
- `make install`: run `./install.sh` (see [Quick Start](#quick-start))

## Notes

- `install.sh` keeps the tracked entrypoints as the source of truth by symlinking them into `$HOME`.
- `install.sh` also symlinks tracked commands from `bin/` into `~/.local/bin`.
- `zprofile` remains minimal and separate for login-shell setup.
- To change the prompt, run `p10k configure`. It writes `~/.p10k.zsh`, which is the tracked `p10k.zsh`, so commit the result.
