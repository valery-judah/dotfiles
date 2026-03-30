if [ -n "${DOTFILES_ROOT:-}" ] && [ -f "$DOTFILES_ROOT/.env" ]; then
  set -a
  . "$DOTFILES_ROOT/.env"
  set +a
fi
