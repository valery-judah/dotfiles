# Repository Guidelines

## Project Structure & Module Organization
- Root: shell config files (`zshrc`, `zprofile`), install helpers (`install.sh`, `setup_zprofile_link.sh`).
- `scripts/`: utility scripts and tests:
  - `clean_history.py` and `commands_to_remove.txt` for zsh history hygiene.
  - `run_workflow.sh` convenience runner; `test_clean_history.py` and `conftest.py` for tests.
- `README.md`: usage notes; `.env.example` for local overrides.

## Build, Test, and Development Commands
- Run cleaner (dry-run): `python3 scripts/clean_history.py --commands-file scripts/commands_to_remove.txt --dry-run`
- Apply cleaner: `python3 scripts/clean_history.py --commands-file scripts/commands_to_remove.txt`
- Full workflow + tests: `bash scripts/run_workflow.sh`
- Run tests only: `pytest -q` (from repo root)
- Install/link configs: `bash install.sh` (review before running on a new machine)

## Coding Style & Naming Conventions
- Python: 4‑space indent, prefer type hints; keep modules small and single‑purpose.
- Shell: POSIX where possible; `set -euo pipefail` for scripts; use long options.
- Files: scripts in `scripts/` with descriptive names; tests as `test_*.py`.
- Formatting: keep lines ≤ 100 chars; use meaningful variable names.

## Testing Guidelines
- Framework: `pytest` with fixtures in `scripts/conftest.py`.
- Tests live next to tools in `scripts/`; name tests `test_*.py`.
- Add tests for new script behavior (e.g., new filters/flags) and run `pytest` locally.

## Commit & Pull Request Guidelines
- Commits: use Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`). Example: `feat: add whitespace normalization to history cleaner`.
- PRs: include summary, screenshots or command output if relevant, and link issues. Describe risk (e.g., touches `zshrc`) and rollback steps.

## Security & Configuration Tips
- Secrets: never commit real `.env`; use `.env.example` for placeholders.
- History: canonical file is `${XDG_STATE_HOME:-~/.local/state}/zsh/history`; `~/.zsh_history` should symlink to it.
- Backups: cleaner automatically writes timestamped backups; verify before large refactors.
