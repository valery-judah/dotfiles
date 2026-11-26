# PATH setup, loaded by zshrc and zprofile.
_dotfiles_prepend_path() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

_dotfiles_sanitize_path() {
  local dir

  local -a _dotfiles_path_parts _dotfiles_new_path
  _dotfiles_path_parts=("${(@s/:/)PATH}")

  for dir in "${_dotfiles_path_parts[@]}"; do
    [ -n "$dir" ] || continue
    [ "$dir" = "." ] && continue
    [ -d "$dir" ] || continue

    case ":${(j/:/)_dotfiles_new_path}:" in
      *":$dir:"*) ;;
      *) _dotfiles_new_path+=("$dir") ;;
    esac
  done

  PATH="${(j/:/)_dotfiles_new_path}"
}

for d in "$HOME/.local/bin" "$HOME/.orbstack/bin" "$HOME/bin" "/usr/local/bin"; do
  _dotfiles_prepend_path "$d"
done

_dotfiles_sanitize_path

export PATH
unset -f _dotfiles_sanitize_path
unset -f _dotfiles_prepend_path
