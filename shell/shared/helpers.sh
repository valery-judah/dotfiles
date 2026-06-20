if command -v code >/dev/null 2>&1; then
  alias c='code .'
fi

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")" || return 1

  if [ "$#" -eq 0 ]; then
    set -- .
  fi
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

alias b='cd -'
