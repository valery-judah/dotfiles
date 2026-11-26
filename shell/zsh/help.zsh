# h: search the cheat sheet (docs/cheatsheet.md) with fzf.
# Enter puts the chosen command on the prompt, so you can edit it before running it.
# Ctrl+G does the same from the middle of typing: what you typed becomes the search text.

_H_SHEET="$DOTFILES_ROOT/docs/cheatsheet.md"

# Print one line per table row: command<TAB>section<TAB>aligned text for display.
_h_rows() {
  awk -F'|' '
    /^## / { section = substr($0, 4); next }
    /^\|/ {
      line = $0
      gsub(/\\\|/, "\001", line)  # keep escaped pipes inside cells
      $0 = line
      cmd = $2; desc = $3
      gsub(/^[ \t]+|[ \t]+$/, "", cmd); gsub(/^[ \t]+|[ \t]+$/, "", desc)
      if (cmd == "Command" || cmd == "Key" || cmd ~ /^-+$/) next
      gsub(/`/, "", cmd); gsub(/`/, "", desc)
      gsub(/\001/, "|", cmd); gsub(/\001/, "|", desc)
      printf "%s\t%s\t%-10s %-30s %s\n", cmd, section, section, cmd, desc
    }' "$_H_SHEET"
}

# Pick a row with fzf, starting with the search text $1. Sets _H_CMD, _H_SECTION, _H_TEXT.
_h_pick() {
  local choice
  choice="$(_h_rows | fzf --delimiter=$'\t' --with-nth=3 --query="$1" \
    --prompt='h> ' --height=60% --layout=reverse \
    --header='Enter: put the command on the prompt   Esc: close')" || return 1
  _H_CMD="${choice%%$'\t'*}"
  _H_SECTION="${${choice#*$'\t'}%%$'\t'*}"
  _H_TEXT="${choice##*$'\t'}"
}

h() {
  if [[ ! -r "$_H_SHEET" ]]; then
    print -u2 -r -- "h: no cheat sheet at $_H_SHEET"
    return 1
  fi
  case "${1:-}" in
    --edit)
      "${EDITOR:-vim}" "$_H_SHEET"
      return
      ;;
    --list)
      _h_rows | cut -f 3
      return
      ;;
  esac
  if ! command -v fzf >/dev/null 2>&1; then
    _h_rows | cut -f 3
    return
  fi

  _h_pick "$*" || return 0
  # Key presses (sections ending in "keys") can't run in the shell, so only show them.
  if [[ "$_H_SECTION" == *keys ]]; then
    print -r -- "$_H_TEXT"
  else
    print -z -r -- "$_H_CMD"
  fi
}

# Ctrl+G: the same search as h, using the text on the prompt as the search text.
# The chosen command replaces that text; Esc leaves it as it was.
_h_widget() {
  [[ -r "$_H_SHEET" ]] && command -v fzf >/dev/null 2>&1 || return 0
  if _h_pick "$BUFFER"; then
    if [[ "$_H_SECTION" == *keys ]]; then
      zle -M "$_H_TEXT"
    else
      BUFFER="$_H_CMD"
      CURSOR=${#BUFFER}
    fi
  fi
  zle reset-prompt
}

if [[ -o interactive ]]; then
  zle -N _h_widget
  bindkey -M emacs '^G' _h_widget
  bindkey -M viins '^G' _h_widget
fi
