#!/bin/bash
# A script to create symlinks from the dotfiles repo to the home directory.

set -e # Exit immediately if a command exits with a non-zero status.

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d%H%M%S)"

# Files and directories to symlink
# Using an array is more robust for handling filenames with spaces.
declare -a dotfiles=(".zshrc" ".vimrc" ".gitconfig") # Add other files here

echo "Backing up existing dotfiles to $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# Loop through the array of dotfiles
for dotfile in "${dotfiles[@]}"; do
    source_file="$SCRIPT_DIR/$dotfile"
    target_file="$HOME/$dotfile"

    # Check if the source file exists
    if [ ! -e "$source_file" ]; then
        echo "Source file $source_file does not exist. Skipping."
        continue
    fi

    # If the target file exists, back it up
    if [ -e "$target_file" ] || [ -L "$target_file" ]; then
        echo "Backing up $target_file to $BACKUP_DIR"
        mv "$target_file" "$BACKUP_DIR/"
    fi

    echo "Creating symlink for $dotfile in home directory."
    ln -s "$source_file" "$target_file"
done

echo "Dotfiles installation complete."