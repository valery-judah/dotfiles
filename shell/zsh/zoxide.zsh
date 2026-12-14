# zoxide: `z <part of a path>` jumps to a folder you visited before, and `zi` picks one with
# fzf. Each cd adds the folder to zoxide's list, which yazi's Z key uses too.
#
# `zoxide init zsh` is cached, so a new shell doesn't start a process for it (see the runbook,
# "Measure shell start time"). The cache is rebuilt when the zoxide binary changes: its path
# (a Homebrew upgrade moves it to a new Cellar folder) or its modification time.
if [[ -o interactive ]] && (( $+commands[zoxide] )); then
  zmodload -F zsh/stat b:zstat 2>/dev/null
  _zoxide_bin=${commands[zoxide]:A}
  _zoxide_mtime=()
  zstat -A _zoxide_mtime +mtime -- "$_zoxide_bin" 2>/dev/null
  _zoxide_stamp="# zoxide init zsh: $_zoxide_bin ${_zoxide_mtime[1]}"
  _zoxide_cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zoxide-init.zsh
  _zoxide_cached_stamp=
  [[ -r $_zoxide_cache ]] && read -r _zoxide_cached_stamp < "$_zoxide_cache"

  if [[ $_zoxide_cached_stamp != "$_zoxide_stamp" ]] && _zoxide_script=$(zoxide init zsh); then
    # Write a new file and move it into place: a shell that starts at the same moment
    # never sources a half-written cache.
    mkdir -p -- "${_zoxide_cache:h}"
    print -r -- "$_zoxide_stamp"$'\n'"$_zoxide_script" >| "$_zoxide_cache.$$" \
      && command mv -f -- "$_zoxide_cache.$$" "$_zoxide_cache"
  fi
  [[ -r $_zoxide_cache ]] && source "$_zoxide_cache"

  unset _zoxide_bin _zoxide_mtime _zoxide_stamp _zoxide_cache _zoxide_cached_stamp _zoxide_script
fi
