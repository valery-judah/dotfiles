# Resolve the repo root even when this file is sourced via ~/.bashrc.
if [ -z "${DOTFILES_ROOT:-}" ]; then
  _dotfiles_source="${BASH_SOURCE[0]}"
  while [ -L "$_dotfiles_source" ]; do
    _dotfiles_dir="$(cd -P "$(dirname "$_dotfiles_source")" && pwd)"
    _dotfiles_source="$(readlink "$_dotfiles_source")"
    case "$_dotfiles_source" in
      /*) ;;
      *) _dotfiles_source="$_dotfiles_dir/$_dotfiles_source" ;;
    esac
  done
  DOTFILES_ROOT="$(cd -P "$(dirname "$_dotfiles_source")" && pwd)"
  export DOTFILES_ROOT
  unset _dotfiles_source _dotfiles_dir
fi

_dotfiles_source_module() {
  local module_path=$1
  [ -r "$module_path" ] && . "$module_path"
}

_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/path.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/homebrew.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/bash/bootstrap.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/env.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/helpers.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/bash/python.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/bash/history.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/bash/fzf.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/bash/integrations.sh"
unset -f _dotfiles_source_module

[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
