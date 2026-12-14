# Step "links": link the config files into the home folder, so the repo stays the only copy.
# Something already where a link goes is moved to ~/.dotfiles_backup_<time>/ first.

BIN_DIR=$HOME/.local/bin
BACKUP_ROOT=${DOTFILES_BACKUP_DIR:-$HOME/.backups/dotfiles}
# Same lookup order as yazi itself (and `ug` in the shell).
YAZI_CONFIG_DIR=${YAZI_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/yazi}

# "<file in the repo>|<link>" for each link. The last one goes the other way: the repo's
# .backups links to the backup folder, so the backups are easy to find from the repo.
LINKS=(
  "$DOTFILES_DIR/zshenv|$HOME/.zshenv"
  "$DOTFILES_DIR/zshrc|$HOME/.zshrc"
  "$DOTFILES_DIR/zprofile|$HOME/.zprofile"
  "$DOTFILES_DIR/p10k.zsh|$HOME/.p10k.zsh"
  "$DOTFILES_DIR/yazi|$YAZI_CONFIG_DIR"
)
for _command in "$DOTFILES_DIR"/bin/*; do
  if [ -f "$_command" ]; then
    LINKS+=("$_command|$BIN_DIR/${_command##*/}")
  fi
done
unset _command
LINKS+=("$BACKUP_ROOT|$DOTFILES_DIR/.backups")

step_links() {
  local entry file link changed=0
  section "Links"
  mkdir -p "$BACKUP_ROOT"
  for entry in "${LINKS[@]}"; do
    file=${entry%%|*}
    link=${entry#*|}
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$file" ]; then
      continue
    fi
    if [ -e "$link" ] || [ -L "$link" ]; then
      backup "$link"
    fi
    mkdir -p "$(dirname "$link")"
    ln -s "$file" "$link"
    info "linked $(tilde "$link") -> $(tilde "$file")"
    changed=$((changed + 1))
  done
  CHANGES=$((CHANGES + changed))
  if [ "$changed" = 0 ]; then
    ok "all ${#LINKS[@]} links are in place"
  fi
}
