# Repository Guidelines

## Project Structure & Module Organization
- Root: shell config files (`zshenv`, `zshrc`, `zprofile`, `p10k.zsh`), the installer (`install.sh`), `Brewfile`.
- `install/`: one file per installer step (`brew.sh`, `zsh.sh`, `links.sh`, `yazi.sh`, `check.sh`), helpers in `lib.sh`, and the checks that run inside a new zsh in `check-shell.zsh`.
- `shell/`: zsh modules (`shell/zsh/`) and shared sh-syntax modules (`shell/shared/`).
- `bin/`: commands linked into `~/.local/bin`; `yazi/`: yazi config, linked to `~/.config/yazi`.
- Targets macOS and Linux: no hardcoded `/opt/homebrew` or `/Users/...` paths, and no macOS-only tools without a fallback. CI runs on both.
- `scripts/`: utility scripts and tests:
  - `clean_history.py` and `commands_to_remove.txt` for zsh history hygiene.
  - `run_workflow.sh` convenience runner; `test_clean_history.py` and `conftest.py` for tests.
- `README.md`: usage notes; `.env.example` for local overrides.

## Build, Test, and Development Commands
- Sync Python dependencies: `uv sync`
- Prefer Python repo workflows through `uv run poe <task>`
- Run cleaner (dry-run): `uv run poe hist-dry-run`
- Apply cleaner: `uv run poe hist-clean`
- Full workflow + tests: `uv run poe workflow`
- Run tests only: `uv run poe test`
- Set up or repair a computer: `./install.sh` (review before running on a new machine); check it without changes: `./install.sh --check`

## Coding Style & Naming Conventions
- Python: 4‑space indent, prefer type hints; keep modules small and single‑purpose.
- Shell: POSIX where possible; `set -euo pipefail` for scripts; use long options.
- `install.sh` and `install/*.sh` run under macOS's `/bin/bash` 3.2 on a new Mac: no associative arrays, `mapfile`, `${var,,}`, or `"${array[@]}"` on an array that can be empty.
- Files: scripts in `scripts/` with descriptive names; tests as `test_*.py`.
- Formatting: in code, keep lines ≤ 100 chars, comments and docstrings included; use meaningful variable names.
- Markdown: write each paragraph or list item as one line; don't hard-wrap.

## Testing Guidelines
- Framework: `pytest` with fixtures in `scripts/conftest.py`.
- Tests live next to tools in `scripts/`; name tests `test_*.py`.
- Add tests for new script behavior (e.g., new filters/flags) and run `uv run poe test` locally.
- `scripts/test_install.py` runs `install.sh` with `/bin/bash` against a copy of the repo and an empty home folder, with fake `git`, `brew` and other tools; extend it when changing a step or the check.
- `scripts/test_yazi_config.py` drives the real yazi in a pseudo-terminal (via `pyte`) with a copy of `yazi/`; extend it when changing yazi keys or plugins. It skips when yazi isn't installed.

## Commit & Pull Request Guidelines
- Commits: use Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`). Example: `feat: add whitespace normalization to history cleaner`.
- PRs: include summary, screenshots or command output if relevant, and link issues. Describe risk (e.g., touches `zshrc`) and rollback steps.

## Security & Configuration Tips
- Secrets: never commit real `.env`; use `.env.example` for placeholders.
- History: canonical file is `${XDG_STATE_HOME:-~/.local/state}/zsh/history`; `~/.zsh_history` should symlink to it.
- Backups: the cleaner writes timestamped backups to `~/.backups/dotfiles/history/` (`.backups` in the repo is a symlink to `~/.backups/dotfiles`); verify before large refactors.
