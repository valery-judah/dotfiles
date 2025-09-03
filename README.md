# Dotfiles

Opinionated zsh-based setup with fast startup, clean completion, XDG-friendly history, and simple `.env` loading.

## Quick Start

1. Clone this repo to `~/projects/dotfiles` (or adjust paths accordingly).
2. Create your `.env` from the example:
   ```bash
   cp .env.example .env
   # Edit .env and add your values, e.g.:
   # GEMINI_API_KEY='your-key-here'
   ```
3. Run the installer to symlink files into `$HOME`:
   ```bash
   ./install.sh
   ```
4. Restart your terminal or reload zsh:
   ```bash
exec zsh -l
  ```

5. Optional: Theme and Font (recommended)
   ```bash
   brew install powerlevel10k
   brew install --cask font-iosevka-nerd-font
   # Set your terminal profile font to "Iosevka Nerd Font"
   # Open a new terminal and run: p10k configure
   ```

## What The Installer Does

- Symlinks: creates `~/.zshrc`, `~/.zprofile`, and `~/.bashrc` symlinks to the tracked files.
- Backup: moves any existing `~/.zshrc` or `~/.zprofile` to `~/.dotfiles_backup_<timestamp>/`.
- Dependencies: checks for Homebrew and Oh My Zsh (does not auto-install by default).

## Environment Variables

- File: put secrets and machine-specific settings in `.env` (not committed). See `.env.example` for keys.
- Auto-export: `zshrc` sources `.env` with `set -a` so variables are exported to the process environment.
- Location: `.env` is expected at `/Users/val/projects/dotfiles/.env` by default. If you clone elsewhere, update the path in `zshrc` or symlink accordingly.

### Verifying `GEMINI_API_KEY`

- Print it:
  ```bash
  printenv GEMINI_API_KEY
  ```
- Or search in the environment:
  ```bash
  env | rg GEMINI
  ```

If empty, see Troubleshooting below.

## Requirements

- Homebrew (for `brew shellenv`): https://brew.sh/
- Oh My Zsh: https://ohmyz.sh/
- macOS paths assume Apple Silicon Homebrew at `/opt/homebrew`. Adjust as needed.

## Zsh Configuration Highlights

- Plugins: `git docker zsh-completions fzf-tab zsh-history-substring-search zsh-autosuggestions zsh-syntax-highlighting` (keep syntax-highlighting last).
- Completions: Homebrew completions added to `fpath`; compfix disabled; cached compdump at `${XDG_CACHE_HOME:-~/.cache}/zsh/.zcompdump-$ZSH_VERSION`; improved matchers and menu selection.
- History: stored at `${XDG_STATE_HOME:-~/.local/state}/zsh/history` with `HISTSIZE`/`SAVEHIST` = 100000 and options to deduplicate and reduce blanks. `~/.zsh_history` should be a symlink to this file.
- FZF: `~/.fzf.zsh` is sourced; Ctrl-R uses fzf history search; no `source <(fzf --zsh)` needed.
- Paths/arrays: `typeset -gU path fpath cdpath`; `cdpath` includes `~/projects` and `~/ml`; `AUTO_CD` plus directory stack options enabled.
- Local overrides: if present, `~/.zshrc.local` is sourced last for machine-specific settings.

## Theme: Powerlevel10k

- Install via Homebrew:
  ```bash
  brew install powerlevel10k
  # Optionally symlink so OMZ loads it as a theme path:
  ln -s /opt/homebrew/share/powerlevel10k ~/.oh-my-zsh/custom/themes/powerlevel10k
  ```
- Activate: `zshrc` sets `ZSH_THEME="powerlevel10k/powerlevel10k"` and auto-sources `~/.p10k.zsh` if present.
- Configure: after opening a new terminal, run `p10k configure` and pick the Nerd Font + icons options.

### Fonts

- Icons require a Nerd Font. Suggested: Iosevka Nerd Font
  ```bash
  brew install --cask font-iosevka-nerd-font
  ```
- Set terminal font to “Iosevka Nerd Font” in your terminal profile.
- VS Code: set `"terminal.integrated.fontFamily": "Iosevka Nerd Font"` (this repo may update it automatically).

## Troubleshooting

- Not seeing `GEMINI_API_KEY` in `env`:
  - Ensure `.env` exists and contains `GEMINI_API_KEY='...'`.
  - Ensure you ran `./install.sh` so `~/.zshrc` points to this repo's `zshrc`.
  - Reload your shell: `exec zsh -l` (or open a new terminal).
  - Confirm the `.env` path in `zshrc` matches your checkout location.
- Oh My Zsh not installed: install from https://ohmyz.sh/ and restart your shell.
- Homebrew not found: install from https://brew.sh/ and restart your shell.
- Plugins not found: install `zsh-autosuggestions`, `zsh-syntax-highlighting`, `fzf-tab`, and `zsh-completions` under `$ZSH_CUSTOM/plugins/<name>` or via your preferred method.
- Theme not applied: ensure `~/.oh-my-zsh/custom/themes/powerlevel10k` points to `/opt/homebrew/share/powerlevel10k`, or source the theme directly per `brew` caveats.

## Scripts

- `install.sh`: creates backups and symlinks `zshrc` and `zprofile` into `$HOME`.
- `setup_zprofile_link.sh`: moves an existing `~/.zprofile` into the repo and links it back.
- `scripts/clean_history.py`: normalize whitespace, remove noise, and dedupe zsh history (keeps most recent occurrence). Uses `scripts/commands_to_remove.txt`.
- `scripts/check_vscode_shell_integration.py`: diagnose VS Code terminal shell integration (zsh). Run:
  ```bash
  python3 scripts/check_vscode_shell_integration.py
  python3 scripts/check_vscode_shell_integration.py --json  # machine-readable output
  ```

## Makefile Shortcuts

Common tasks are available via `make` from the repo root:

```bash
make hist-dry-run   # Preview history cleaning changes
make hist-clean     # Clean and reload zsh history
make test           # Run pytest
make workflow       # Run cleaner then tests
make install        # Symlink zsh files into $HOME
make backup-state   # Backup zsh history and .env (use TAG=label)
```

### History Management

- Canonical path: `${XDG_STATE_HOME:-~/.local/state}/zsh/history`. Link legacy file to it:
  ```bash
  ln -sf ${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history ~/.zsh_history
  ```
- Clean (dry-run):
  ```bash
  python3 scripts/clean_history.py --commands-file scripts/commands_to_remove.txt --dry-run
  ```
- Apply cleaning and reload zsh history:
  ```bash
  python3 scripts/clean_history.py --commands-file scripts/commands_to_remove.txt
  ```
- Ctrl+R: provided by `~/.fzf.zsh`; it searches the canonical history file.

### Backups

- Save zsh history and `.env` to a git-ignored folder:
  ```bash
  make backup-state          # creates .backups/<timestamp>/
  make backup-state TAG=pre-migration
  ```
- Files are copied to `.backups/<name>/` with a `manifest.txt` recording source paths.

## Contributing

See `AGENTS.md` for repository guidelines (structure, style, tests, and PR/commit conventions).

## Notes

- Secrets: `.env` is git-ignored. Keep API keys there. Do not commit secrets.
- Customization: add aliases, plugins, and paths in `zshrc`. `zprofile` runs early for login shells and does not source `~/.zshrc` (avoids double-loading).
- Uninstall/Revert: remove the symlinks and restore from the latest `~/.dotfiles_backup_*` directory.
## Bash Configuration Highlights

- PATH: prepends `~/.local/bin`, `~/bin`, and `/usr/local/bin`.
- Homebrew: evaluates `brew shellenv` for non‑login shells.
- VS Code: guarded shell integration for bash via `code --locate-shell-integration-path bash` with env var export for detection.
- Python: `PYENV_ROOT` + PATH; interactive `pyenv init` if available.
- Conda: sources `conda.sh` if present (no auto‑activation changes).
- History: stored at `${XDG_STATE_HOME:-~/.local/state}/bash/history`, `histappend`, and prompt‑time `history -a; history -n`.
