# Dotfiles

Portable shell config with thin `zshrc`/`bashrc` entrypoints, shared modules, XDG-friendly history, and repo-local `.env` loading.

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
4. Optionally copy local override examples into your home directory:
   ```bash
   cp .zshrc.local.example ~/.zshrc.local
   cp .bashrc.local.example ~/.bashrc.local
   ```
5. Run the installer:
   ```bash
   ./install.sh
   ```
6. Restart your shell:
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

- `zshrc`, `bashrc`: thin entrypoints that resolve the repo root and source modules.
- `shell/shared/`: cross-shell PATH, Homebrew, `.env`, and helper functions.
- `shell/zsh/`: zsh-only bootstrap, oh-my-zsh, history, prompt, and shell options.
- `shell/bash/`: bash-only bootstrap, history, and shell integrations.
- `.zshrc.local.example`, `.bashrc.local.example`: templates for personal aliases, Conda setup, and other machine-specific overrides.

## Local Overrides

- Base tracked config is portable by default.
- Put personal paths, directory aliases, and tool-managed blocks such as Conda in `~/.zshrc.local` or `~/.bashrc.local`.
- The entrypoints source those local files last, so they override tracked defaults cleanly.

## Environment Variables

- Repo `.env` is loaded automatically from `$DOTFILES_ROOT/.env`.
- The repo root is resolved dynamically from the sourced entrypoint, so the checkout path does not need to be hardcoded.
- Keep secrets in `.env`; do not commit them.

## Zsh Highlights

- Plugins: `git docker zsh-completions fzf-tab zsh-history-substring-search zsh-autosuggestions zsh-syntax-highlighting`
- History path: `${XDG_STATE_HOME:-~/.local/state}/zsh/history`
- Optional Powerlevel10k instant prompt and `~/.p10k.zsh`
- Optional `~/.fzf.zsh`
- Shared helpers include `mkcd`, `y`, `c`, and `b`

## Bash Highlights

- History path: `${XDG_STATE_HOME:-~/.local/state}/bash/history`
- Optional `~/.fzf.bash`
- Shared helpers include `mkcd`, `y`, `c`, and `b`

## Scripts And Make Targets

- `make hist-dry-run`: preview zsh history cleanup through `uv run poe`
- `make hist-clean`: clean zsh history through `uv run poe`
- `make backup-state`: copy zsh history and `.env` into `.backups/`
- `make fmt`: format Python files
- `make fmt-check`: check Python formatting
- `make lint`: run Python lint checks
- `make test`: run `pytest` through `uv run poe`
- `make verify`: run formatting, lint, and tests through `uv run poe`
- `make check-shell`: run syntax checks for tracked shell entrypoints and modules
- `make workflow`: run the history cleaner and test suite through `uv run poe`
- `make install`: symlink `zshrc`, `zprofile`, and `bashrc` into `$HOME`

## Notes

- `install.sh` keeps the tracked entrypoints as the source of truth by symlinking them into `$HOME`.
- `zprofile` remains minimal and separate for login-shell setup.
- If you use Powerlevel10k, install it and configure your terminal font separately.
