# Resolve the repo root even when this file is sourced via ~/.zshrc.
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

_dotfiles_source_module() {
  local source_file="$1"
  [[ -r "$source_file" ]] && source "$source_file"
}

_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/homebrew.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/path.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/bootstrap.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/env.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/core.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/shared/helpers.sh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/python.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/history.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/cached-init.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/fzf.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/aliases.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/help.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/options.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/prompt.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/integrations.zsh"
_dotfiles_source_module "$DOTFILES_ROOT/shell/zsh/zoxide.zsh"
unset -f _dotfiles_source_module _dotfiles_cached_init

if [[ -f "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
