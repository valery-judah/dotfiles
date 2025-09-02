# Dotfiles

Opinionated zsh-based setup with managed dotfiles, Homebrew env, and simple `.env` loading.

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

## What The Installer Does

- Symlinks: creates `~/.zshrc` and `~/.zprofile` symlinks to the tracked `zshrc` and `zprofile`.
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

## Troubleshooting

- Not seeing `GEMINI_API_KEY` in `env`:
  - Ensure `.env` exists and contains `GEMINI_API_KEY='...'`.
  - Ensure you ran `./install.sh` so `~/.zshrc` points to this repo's `zshrc`.
  - Reload your shell: `exec zsh -l` (or open a new terminal).
  - Confirm the `.env` path in `zshrc` matches your checkout location.
- Oh My Zsh not installed: install from https://ohmyz.sh/ and restart your shell.
- Homebrew not found: install from https://brew.sh/ and restart your shell.

## Scripts

- `install.sh`: creates backups and symlinks `zshrc` and `zprofile` into `$HOME`.
- `setup_zprofile_link.sh`: moves an existing `~/.zprofile` into the repo and links it back.

## Notes

- Secrets: `.env` is git-ignored. Keep API keys there. Do not commit secrets.
- Customization: add aliases, plugins, and paths in `zshrc`. `zprofile` runs early and sources `~/.zshrc`.
- Uninstall/Revert: remove the symlinks and restore from the latest `~/.dotfiles_backup_*` directory.

