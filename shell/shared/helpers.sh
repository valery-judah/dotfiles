if command -v code >/dev/null 2>&1; then
  alias c='code .'
fi

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

copypath() {
  if [ "$#" -ne 1 ]; then
    printf '%s\n' "usage: copypath <file-or-folder>" >&2
    return 1
  fi

  if ! command -v pbcopy >/dev/null 2>&1; then
    printf '%s\n' "copypath requires pbcopy" >&2
    return 1
  fi

  local target_path="$1"
  if command -v realpath >/dev/null 2>&1; then
    target_path="$(realpath "$target_path")" || return 1
  elif [ "${target_path#/}" = "$target_path" ]; then
    target_path="$PWD/$target_path"
  fi

  printf '%s\n' "$target_path" | pbcopy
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
  # Bookmarks may have changed inside yazi, so refresh the ug<key> aliases.
  _ug_load_aliases
}

# Yazi bookmarks (yamb.yazi). Each line in the file is: tag<TAB>path<TAB>key.
# Set _YAZI_BOOKMARK_FILE without a subshell, so shell startup doesn't fork a process.
_yazi_bookmark_file() {
  _YAZI_BOOKMARK_FILE="${YAZI_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/yazi}/bookmark"
}

# ug <key|tag>: cd to a yazi bookmark. With no argument, pick one with fzf.
# ug --reload: reread the bookmark file and rebuild the ug<key> aliases.
ug() {
  local bookmark_file tag bm_path key target=""
  if [ "${1:-}" = "--reload" ]; then
    _ug_load_aliases
    printf 'ug: aliases:%s\n' "${_UG_ALIASES:- none}"
    return 0
  fi

  _yazi_bookmark_file
  bookmark_file="$_YAZI_BOOKMARK_FILE"
  if [ ! -r "$bookmark_file" ]; then
    printf 'ug: no bookmark file at %s\n' "$bookmark_file" >&2
    return 1
  fi

  if [ "$#" -eq 0 ]; then
    if ! command -v fzf >/dev/null 2>&1; then
      awk -F '\t' '{ printf "%-4s %-20s %s\n", $3, $1, $2 }' "$bookmark_file"
      return 0
    fi
    target="$(fzf --delimiter='\t' --with-nth=3,1,2 < "$bookmark_file" | cut -f 2)"
    [ -n "$target" ] || return 1
  else
    # Match the key first, then fall back to the tag.
    while IFS=$'\t' read -r tag bm_path key; do
      if [ "$key" = "$1" ]; then
        target="$bm_path"
        break
      fi
      [ -z "$target" ] && [ "$tag" = "$1" ] && target="$bm_path"
    done < "$bookmark_file"
  fi

  if [ -z "$target" ]; then
    printf 'ug: no bookmark with key or tag "%s"\n' "$1" >&2
    return 1
  fi

  # yamb can also bookmark files; for those, go to the parent folder.
  [ -d "$target" ] || target="$(dirname -- "$target")"
  builtin cd -- "$target"
}

# Define ug<key> aliases (e.g. ug1, ugp) for every bookmark key made of letters or digits.
_ug_load_aliases() {
  local bookmark_file tag bm_path key name
  for name in ${=_UG_ALIASES}; do
    unalias "$name" 2>/dev/null
  done
  _UG_ALIASES=""

  _yazi_bookmark_file
  bookmark_file="$_YAZI_BOOKMARK_FILE"
  [ -r "$bookmark_file" ] || return 0

  while IFS=$'\t' read -r tag bm_path key; do
    case "$key" in
      "" | *[!A-Za-z0-9]*) continue ;;
    esac
    alias "ug$key=ug $key"
    _UG_ALIASES="$_UG_ALIASES ug$key"
  done < "$bookmark_file"
}

_ug_load_aliases

alias b='cd -'
