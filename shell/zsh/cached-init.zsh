# _dotfiles_cached_init <tool> <args...>: keep the shell init script that `<tool> <args...>`
# prints in ~/.cache/zsh/<tool>-init.zsh, and set REPLY to that file for the caller to source.
# A new shell then sources the file instead of starting the tool: well under a millisecond
# instead of a few (see the runbook, "Measure shell start time").
#
# The file is rebuilt when the tool's binary changes: its path (a Homebrew upgrade moves it to
# a new Cellar folder) or its modification time. Returns 1 when the tool isn't on PATH or has
# never printed a script. zshrc removes this function after loading the modules.
_dotfiles_cached_init() {
  emulate -L zsh
  local tool=$1 bin cache stamp cached_stamp="" script
  local -a mtime
  (( ${+commands[$tool]} )) || return 1
  bin=${commands[$tool]:A}
  zmodload -F zsh/stat b:zstat 2>/dev/null
  zstat -A mtime +mtime -- "$bin" 2>/dev/null
  stamp="# $*: $bin ${mtime[1]}"
  cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/$tool-init.zsh
  [[ -r $cache ]] && read -r cached_stamp < "$cache"

  if [[ $cached_stamp != "$stamp" ]] && script=$("$@" 2>/dev/null) && [[ -n $script ]]; then
    # Write a new file and move it into place: a shell that starts at the same moment never
    # sources a half-written file.
    mkdir -p -- "${cache:h}"
    print -r -- "$stamp"$'\n'"$script" >| "$cache.$$" \
      && command mv -f -- "$cache.$$" "$cache"
  fi
  REPLY=$cache
  [[ -r $cache ]]
}
