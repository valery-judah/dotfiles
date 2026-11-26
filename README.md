# Dotfiles

zsh config with a thin `zshrc` entrypoint, small modules, XDG-friendly history, and repo-local `.env` loading.

For step-by-step instructions (setup, commands, yazi, Python with uv, changing the config, history cleanup, and troubleshooting), see the [runbook](docs/runbook.md). For a short list of the most used commands, type `h` in the terminal or read the [cheat sheet](docs/cheatsheet.md).

## Quick Start

1. Clone this repo anywhere.
2. Install Python dependencies:
   ```bash
   uv sync
   ```
3. Create `.env` from the example:
   ```bash
   cp .env.example .env
   ```
4. Optionally copy the local override example into your home directory:
   ```bash
   cp .zshrc.local.example ~/.zshrc.local
   ```
5. Run the installer:
   ```bash
   ./install.sh
   ```
6. Use installed repo commands immediately if your shell already has `~/.local/bin` on `PATH`.
7. If this is the first time your shell is using these dotfiles, start a new login shell:
   ```bash
   exec zsh -l
   ```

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

- `zshrc`, `zprofile`: thin entrypoints that resolve the repo root and source modules.
- `bin/`: small user commands installed into `~/.local/bin` by `install.sh`.
- `shell/shared/`: PATH, Homebrew, `.env`, and helper functions, written in plain sh syntax where possible.
- `shell/zsh/`: zsh-only bootstrap, oh-my-zsh, history, prompt, and shell options.
- `yazi/`: yazi config, plugins, and bookmarks; linked to `~/.config/yazi` by `install.sh`.
- `docs/`: the [runbook](docs/runbook.md), the [cheat sheet](docs/cheatsheet.md) that `h` searches, and [research on terminal help tools](docs/terminal-help-tools.md).
- `.zshrc.local.example`: template for personal aliases and other machine-specific overrides.

## Local Overrides

- Base tracked config is portable by default.
- Put personal paths, directory aliases, and lines that tool installers add in `~/.zshrc.local`.
- `zshrc` sources that file last, so they override tracked defaults cleanly.

## Environment Variables

- Repo `.env` is loaded automatically from `$DOTFILES_ROOT/.env`.
- The repo root is resolved dynamically from the sourced entrypoint, so the checkout path does not need to be hardcoded.
- Keep secrets in `.env`; do not commit them.

## Zsh Highlights

- Plugins: `git docker zsh-completions fzf-tab zsh-history-substring-search zsh-autosuggestions zsh-syntax-highlighting`
- Custom completion directory: `~/.zsh/completions` is added to `fpath`
- History path: `${XDG_STATE_HOME:-~/.local/state}/zsh/history`
- Optional Powerlevel10k instant prompt and `~/.p10k.zsh`
- Optional `~/.fzf.zsh`
- Shared helpers include `mkcd`, `copypath`, `y`, `ug`, `c`, and `b`
- Repo commands installed into `~/.local/bin` include `copypath`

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
- Copies an absolute file or directory path to the macOS clipboard with `pbcopy`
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
- `make install`: symlink `zshrc`, `zprofile`, `yazi/`, and repo `bin/` commands into `$HOME`, and link `.backups` to `~/.backups/dotfiles`

## Notes

- `install.sh` keeps the tracked entrypoints as the source of truth by symlinking them into `$HOME`.
- `install.sh` also symlinks tracked commands from `bin/` into `~/.local/bin`.
- `zprofile` remains minimal and separate for login-shell setup.
- If you use Powerlevel10k, install it and configure your terminal font separately.
