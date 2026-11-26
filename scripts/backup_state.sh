#!/usr/bin/env bash
set -euo pipefail

# Back up zsh history and the project .env.
# Location: ${DOTFILES_BACKUP_DIR:-~/.backups/dotfiles}/snapshots/<timestamp-or-tag>/
# The repo's .backups symlink points to ${DOTFILES_BACKUP_DIR:-~/.backups/dotfiles}.

usage() {
  cat <<EOF
Usage: $(basename "$0") [--tag NAME]

Backs up:
  - zsh history from 
      ${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history (preferred),
      falling back to ~/.zsh_history if not found
  - project .env from repo root (if present)

Options:
  --tag NAME   Use NAME for backup folder instead of timestamp
EOF
}

TAG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      TAG=${2:-}
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

# Resolve repo root (script lives in scripts/ under root)
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUPS_DIR="${DOTFILES_BACKUP_DIR:-$HOME/.backups/dotfiles}/snapshots"
mkdir -p "$BACKUPS_DIR"

# Decide backup subfolder name
TS="$(date +%Y%m%d-%H%M%S)"
SUBDIR="${TAG:-$TS}"
DEST_DIR="$BACKUPS_DIR/$SUBDIR"
if [[ -e "$DEST_DIR" ]]; then
  echo "Backup directory already exists: $DEST_DIR" >&2
  exit 1
fi
mkdir -p "$DEST_DIR"

# Detect history file (prefer XDG path)
HOME_DIR="$HOME"
XDG_STATE_ROOT="${XDG_STATE_HOME:-$HOME_DIR/.local/state}"
XDG_HIST="$XDG_STATE_ROOT/zsh/history"
FALLBACK_HIST="$HOME_DIR/.zsh_history"

HIST_SRC=""
if [[ -f "$XDG_HIST" ]]; then
  HIST_SRC="$XDG_HIST"
elif [[ -f "$FALLBACK_HIST" ]]; then
  HIST_SRC="$FALLBACK_HIST"
fi

# Copy files if present
MANIFEST="$DEST_DIR/manifest.txt"
{
  echo "backup_created: $TS"
  echo "repo_root: $ROOT_DIR"
} > "$MANIFEST"

if [[ -n "$HIST_SRC" ]]; then
  cp -p "$HIST_SRC" "$DEST_DIR/history"
  echo "history_source: $HIST_SRC" >> "$MANIFEST"
  echo "history_target: $DEST_DIR/history" >> "$MANIFEST"
else
  echo "history_source: <not found>" >> "$MANIFEST"
fi

if [[ -f "$ROOT_DIR/.env" ]]; then
  cp -p "$ROOT_DIR/.env" "$DEST_DIR/.env"
  echo "env_source: $ROOT_DIR/.env" >> "$MANIFEST"
  echo "env_target: $DEST_DIR/.env" >> "$MANIFEST"
else
  echo "env_source: <not found>" >> "$MANIFEST"
fi

echo "Backup complete: $DEST_DIR"
echo "Manifest: $MANIFEST"

