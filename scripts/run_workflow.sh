#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "--- Running Zsh History Cleaner ---"
python3 "$ROOT_DIR/scripts/clean_history.py" \
  --commands-file "$ROOT_DIR/scripts/commands_to_remove.txt"

echo ""
echo "--- Running Test Suite ---"
pytest -q "$ROOT_DIR"
