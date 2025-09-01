#!/bin/bash
# This script moves the .zprofile file to the dotfiles directory
# and creates a symbolic link to it in the home directory.

set -e

DOTFILES_DIR="/Users/val/projects/dotfiles"
ZPROFILE_HOME="$HOME/.zprofile"
ZPROFILE_DOTFILES="$DOTFILES_DIR/zprofile"

# Check if .zprofile exists in the home directory
if [ -f "$ZPROFILE_HOME" ]; then
    echo "Moving existing .zprofile to $ZPROFILE_DOTFILES"
    mv "$ZPROFILE_HOME" "$ZPROFILE_DOTFILES"
else
    echo ".zprofile not found in home directory. Creating a new one in dotfiles."
    touch "$ZPROFILE_DOTFILES"
fi

# Create the symbolic link
echo "Creating symbolic link from $ZPROFILE_HOME to $ZPROFILE_DOTFILES"
ln -sf "$ZPROFILE_DOTFILES" "$ZPROFILE_HOME"

echo "Done. Your zprofile is now managed in your dotfiles directory."
