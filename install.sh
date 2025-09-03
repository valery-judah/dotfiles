#!/bin/bash
# A script to set up the dotfiles environment.

set -e # Exit immediately if a command exits with a non-zero status.

# --- Configuration ---
DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d%H%M%S)"
declare -a DOTFILES_TO_LINK=("zshrc" "zprofile" "bashrc") # Note: leading dot is handled by the script

# --- Helper Functions ---
info() {
    echo "[INFO] $1"
}

warn() {
    echo "[WARN] $1"
}

error() {
    echo "[ERROR] $1" >&2
    exit 1
}

# --- Main Logic ---

# 1. Check for dependencies
info "Checking for dependencies..."
if ! command -v brew &> /dev/null; then
    info "Homebrew not found. Please install it first by visiting https://brew.sh/"
    # Uncomment the line below to automatically install Homebrew
    # /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "Oh My Zsh not found. Please install it first."
    # Uncomment the line below to automatically install Oh My Zsh
    # sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# 2. Create symlinks
info "Creating symbolic links for dotfiles..."
mkdir -p "$BACKUP_DIR"

for dotfile in "${DOTFILES_TO_LINK[@]}"; do
    source_file="$DOTFILES_DIR/$dotfile"
    target_file="$HOME/.$dotfile" # Add the dot prefix here

    if [ ! -f "$source_file" ]; then
        warn "Source file '$source_file' not found. Skipping."
        continue
    fi

    # If a file or symlink already exists at the target, back it up
    if [ -e "$target_file" ] || [ -L "$target_file" ]; then
        info "Backing up existing '$target_file' to '$BACKUP_DIR/'"
        mv "$target_file" "$BACKUP_DIR/"
    fi

    info "Creating symlink: $target_file -> $source_file"
    ln -s "$source_file" "$target_file"
done

# 3. Source the new configuration
info "Installation complete. Please restart your terminal or run 'source ~/.zshrc' or 'source ~/.bashrc' to apply the changes."
