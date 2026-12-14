# PATH setup, loaded by zshrc and zprofile after homebrew.sh.

# _dotfiles_prepend_path DIR: put DIR first on PATH, if it exists. When PATH had it already,
# _dotfiles_sanitize_path drops the later copy.
_dotfiles_prepend_path() {
  if [ -d "$1" ]; then
    PATH="$1:$PATH"
  fi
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

# Your own commands come first, then Homebrew's, then the system's. The folders move to the
# front even when PATH has them: in a login shell, macOS's /etc/zprofile (path_helper) has moved
# the system folders, such as /usr/bin, ahead of everything a parent shell put first.
for d in "$HOME/.local/bin" "$HOME/.orbstack/bin" "$HOME/bin"; do
  _dotfiles_prepend_path "$d"
done
unset d
# /usr/local/bin is on PATH almost everywhere; if it's missing, add it last, so that it doesn't
# come before the folders above.
case ":$PATH:" in
  *":/usr/local/bin:"*) ;;
  *) [ -d /usr/local/bin ] && PATH="$PATH:/usr/local/bin" ;;
esac

_dotfiles_sanitize_path

export PATH
unset -f _dotfiles_sanitize_path
unset -f _dotfiles_prepend_path
