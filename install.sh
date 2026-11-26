#!/bin/bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d%H%M%S)"
DOTFILES_TO_LINK=(zshrc zprofile)
BIN_DIR="$HOME/.local/bin"
BACKUP_ROOT="${DOTFILES_BACKUP_DIR:-$HOME/.backups/dotfiles}"

info() {
  echo "[INFO] $1"
}

warn() {
  echo "[WARN] $1"
}

backup_target() {
  local target_file=$1

  if [ ! -e "$target_file" ] && [ ! -L "$target_file" ]; then
    return 0
  fi

  mkdir -p "$BACKUP_DIR"
  info "Backing up existing '$target_file' to '$BACKUP_DIR/'"
  mv "$target_file" "$BACKUP_DIR/"
}

link_file() {
  local source_file=$1
  local target_file=$2

  if [ ! -e "$source_file" ] && [ ! -L "$source_file" ]; then
    warn "Source file '$source_file' not found. Skipping."
    return 0
  fi

  if [ -L "$target_file" ] && [ "$(readlink "$target_file")" = "$source_file" ]; then
    info "Link already up to date: $target_file"
    return 0
  fi

  backup_target "$target_file"
  info "Creating symlink: $target_file -> $source_file"
  ln -s "$source_file" "$target_file"
}

info "Checking for dependencies..."
if ! command -v brew >/dev/null 2>&1; then
  info "Homebrew not found. Please install it first by visiting https://brew.sh/"
fi

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Oh My Zsh not found. Please install it first."
fi

info "Creating symbolic links for dotfiles..."
for dotfile in "${DOTFILES_TO_LINK[@]}"; do
  link_file "$DOTFILES_DIR/$dotfile" "$HOME/.$dotfile"
done

info "Linking yazi config..."
mkdir -p "$HOME/.config"
link_file "$DOTFILES_DIR/yazi" "$HOME/.config/yazi"
if command -v ya >/dev/null 2>&1; then
  ya pkg install
fi

info "Linking .backups in the repo to $BACKUP_ROOT..."
mkdir -p "$BACKUP_ROOT"
link_file "$BACKUP_ROOT" "$DOTFILES_DIR/.backups"

info "Installing repo commands into $BIN_DIR..."
mkdir -p "$BIN_DIR"

if [ -d "$DOTFILES_DIR/bin" ]; then
  while IFS= read -r command_path; do
    chmod +x "$command_path"
    link_file "$command_path" "$BIN_DIR/$(basename "$command_path")"
  done < <(find "$DOTFILES_DIR/bin" -maxdepth 1 -type f | sort)
fi

info "Installation complete."
info "New commands in $BIN_DIR are available immediately in shells that already have it on PATH."
info "If this is a fresh shell setup, start a new shell with 'exec zsh -l'."
