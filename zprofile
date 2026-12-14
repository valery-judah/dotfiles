if [[ -z "${DOTFILES_ROOT:-}" ]]; then
  _dotfiles_source="${(%):-%N}"
  while [[ -L "$_dotfiles_source" ]]; do
    _dotfiles_dir="$(cd -P "$(dirname "$_dotfiles_source")" && pwd)"
    _dotfiles_source="$(readlink "$_dotfiles_source")"
    [[ "$_dotfiles_source" != /* ]] && _dotfiles_source="$_dotfiles_dir/$_dotfiles_source"
  done
  typeset -gx DOTFILES_ROOT="$(cd -P "$(dirname "$_dotfiles_source")" && pwd)"
  unset _dotfiles_source _dotfiles_dir
fi

[[ -r "$DOTFILES_ROOT/shell/shared/homebrew.sh" ]] && source "$DOTFILES_ROOT/shell/shared/homebrew.sh"
[[ -r "$DOTFILES_ROOT/shell/shared/path.sh" ]] && source "$DOTFILES_ROOT/shell/shared/path.sh"
