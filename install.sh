#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d%H%M%S)"
DOTFILES_TO_LINK=(zshrc zprofile p10k.zsh)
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

# Clone a git repo into $2 unless something is already there.
clone_if_missing() {
  local repo_url=$1
  local target_dir=$2

  if [ -e "$target_dir" ]; then
    return 0
  fi
  info "Cloning $repo_url into $target_dir"
  git clone --depth=1 --quiet "$repo_url" "$target_dir"
}

info "Checking for dependencies..."
for tool in zsh git; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    warn "'$tool' not found. Install it with your package manager first."
  fi
done

if ! command -v brew >/dev/null 2>&1; then
  warn "Homebrew not found. Install it from https://brew.sh/, then run 'brew bundle'."
fi

# oh-my-zsh, its custom theme and plugins. The repo's zshrc loads them, so only the
# repos are cloned here; the oh-my-zsh installer is not run (it would replace ~/.zshrc).
if command -v git >/dev/null 2>&1; then
  OMZ_DIR="${ZSH:-$HOME/.oh-my-zsh}"
  OMZ_CUSTOM="${ZSH_CUSTOM:-$OMZ_DIR/custom}"
  info "Installing oh-my-zsh, powerlevel10k and zsh plugins (skipping ones already there)..."
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$OMZ_DIR"
  clone_if_missing https://github.com/romkatv/powerlevel10k.git \
    "$OMZ_CUSTOM/themes/powerlevel10k"
  for plugin_repo in \
    zsh-users/zsh-completions \
    zsh-users/zsh-autosuggestions \
    zsh-users/zsh-syntax-highlighting \
    zsh-users/zsh-history-substring-search \
    Aloxaf/fzf-tab; do
    clone_if_missing "https://github.com/$plugin_repo.git" \
      "$OMZ_CUSTOM/plugins/${plugin_repo#*/}"
  done
fi

info "Creating symbolic links for dotfiles..."
for dotfile in "${DOTFILES_TO_LINK[@]}"; do
  link_file "$DOTFILES_DIR/$dotfile" "$HOME/.$dotfile"
done

# Same lookup order as yazi itself (and `ug` in the shell).
YAZI_CONFIG_DIR="${YAZI_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/yazi}"
info "Linking yazi config to $YAZI_CONFIG_DIR..."
mkdir -p "$(dirname "$YAZI_CONFIG_DIR")"
link_file "$DOTFILES_DIR/yazi" "$YAZI_CONFIG_DIR"
if command -v ya >/dev/null 2>&1; then
  info "Installing yazi plugins and flavors from yazi/package.toml..."
  ya pkg install
else
  warn "yazi not found; after installing it, run 'ya pkg install' for its plugins."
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
