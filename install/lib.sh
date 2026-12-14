# Shared by install.sh and its steps: output, questions, backups and a few lookups.
#
# install.sh sources all files in install/ into one bash process with `set -euo pipefail`.
# A new Mac runs them with its /bin/bash 3.2, so they avoid bash 4 features: no associative
# arrays, mapfile or ${var,,}, and no "${array[@]}" on an array that can be empty (set -u
# fails on it). Write `if cond; then ...; fi` rather than `cond && ...` as a function's last
# command, or set -e stops the script when cond is false.

FAILURES=0
WARNINGS=0
# Clones, links and other changes a new shell has to load.
CHANGES=0
BACKUP_DIR=$HOME/.dotfiles_backup_$(date +%Y%m%d%H%M%S)

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD=$'\033[1m' GREEN=$'\033[32m' YELLOW=$'\033[33m' RED=$'\033[31m' DIM=$'\033[2m'
  RESET=$'\033[0m'
else
  BOLD='' GREEN='' YELLOW='' RED='' DIM='' RESET=''
fi

# section TITLE: start a step's output.
section() {
  printf '\n%s==> %s%s\n' "$BOLD" "$1" "$RESET"
}

# info TEXT: what a step does or did.
info() {
  printf '        %s\n' "$1"
}

ok() {
  printf '  %sok%s    %s\n' "$GREEN" "$RESET" "$1"
}

# warn TEXT: worth a look, but the setup works.
warn() {
  WARNINGS=$((WARNINGS + 1))
  printf '  %swarn%s  %s\n' "$YELLOW" "$RESET" "$1"
}

# fail TEXT: something is missing or broken. install.sh exits with 1 at the end.
fail() {
  FAILURES=$((FAILURES + 1))
  printf '  %sfail%s  %s\n' "$RED" "$RESET" "$1"
}

# hint TEXT: what to do about the line above.
hint() {
  printf '        %s%s%s\n' "$DIM" "$1" "$RESET"
}

# count N WORD: "1 problem", "2 problems".
count() {
  if [ "$1" = 1 ]; then
    printf '1 %s' "$2"
  else
    printf '%s %ss' "$1" "$2"
  fi
}

# tilde PATH: PATH with the home folder written as ~, for messages.
tilde() {
  case $1 in
    "$HOME") printf '~' ;;
    "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

have() {
  command -v "$1" >/dev/null 2>&1
}

# ask QUESTION: true if the answer is yes. With no terminal to ask in, the answer is no.
ask() {
  local answer
  if [ ! -t 0 ]; then
    return 1
  fi
  printf '%s [y/N] ' "$1"
  IFS= read -r answer || return 1
  case $answer in
    [yY] | [yY][eE][sS]) return 0 ;;
    *) return 1 ;;
  esac
}

# backup ITEM: move a file, folder or link out of the way, to the same place under BACKUP_DIR.
backup() {
  local item=$1 dest
  case $item in
    "$HOME"/*) dest=$BACKUP_DIR/${item#"$HOME"/} ;;
    *) dest=$BACKUP_DIR/${item##*/} ;;
  esac
  mkdir -p "$(dirname "$dest")"
  mv "$item" "$dest"
  info "moved the old $(tilde "$item") to $(tilde "$dest")"
}

# login_shell: the login shell set with chsh. $SHELL only changes after logging in again.
login_shell() {
  local user
  user=$(id -un)
  if [ "$(uname -s)" = Darwin ]; then
    dscl . -read "/Users/$user" UserShell 2>/dev/null | sed -n 's/^UserShell: //p' || true
  else
    getent passwd "$user" 2>/dev/null | cut -d: -f7 || true
  fi
}
