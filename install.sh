#!/usr/bin/env bash
# Set up this computer for these dotfiles, or check it. ./install.sh --help lists the steps;
# each one is a file in install/.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STEPS="brew zsh links yazi check"
UPDATE=0

for module in lib brew zsh links yazi check; do
  # shellcheck source=/dev/null
  . "$DOTFILES_DIR/install/$module.sh"
done

usage() {
  cat <<'EOF'
Usage: ./install.sh [--update] [STEP...]
       ./install.sh --check

Sets up this computer for these dotfiles, then checks the result. Safe to run again: each step
only adds what's missing, and it asks before installing Homebrew or changing your login shell.

Steps, in the order they run (default: all of them):
  brew   Homebrew, then the tools in the Brewfile (brew bundle)
  zsh    oh-my-zsh, powerlevel10k and the zsh plugins, and zsh as your login shell
  links  link zshenv, zshrc, zprofile, p10k.zsh, yazi/ and the commands in bin/ into your
         home folder; a file already in the way is moved to ~/.dotfiles_backup_<time>/
  yazi   yazi's plugins and flavor (ya pkg install)
  check  report what's set up and what's missing, changing nothing

Options:
  --check     run only the check; exit with 1 if something is missing
  --update    also update: the Brewfile's tools (brew upgrade), oh-my-zsh and the plugins
              (git pull), and yazi's plugins (ya pkg upgrade; then commit yazi/package.toml)
  -h, --help  show this help

Environment:
  DOTFILES_BREWFILE    a Brewfile to use instead of the repo's
  DOTFILES_BACKUP_DIR  where the repo's .backups link points (default: ~/.backups/dotfiles)
EOF
}

# summary CHOSEN_STEPS: the last lines. False when something failed.
summary() {
  printf '\n'
  if [ "$FAILURES" -gt 0 ]; then
    printf '%s%s: see the lines marked fail.%s\n' "$RED" "$(count "$FAILURES" problem)" "$RESET"
  elif [ "$WARNINGS" -gt 0 ]; then
    printf 'Done, with %s: see the lines marked warn.\n' "$(count "$WARNINGS" warning)"
  else
    case " $1 " in
      *" check "*) printf 'Everything is set up.\n' ;;
      *) printf 'Done.\n' ;;
    esac
  fi
  if [ "$CHANGES" -gt 0 ]; then
    printf 'Open a new terminal, or run exec zsh -l, to load the changes.\n'
  fi
  [ "$FAILURES" = 0 ]
}

main() {
  local chosen="" step
  while [ $# -gt 0 ]; do
    case $1 in
      --check) chosen="$chosen check" ;;
      --update) UPDATE=1 ;;
      -h | --help)
        usage
        return 0
        ;;
      brew | zsh | links | yazi | check) chosen="$chosen $1" ;;
      *)
        printf 'install.sh: unknown option or step: %s\n\n' "$1" >&2
        usage >&2
        return 2
        ;;
    esac
    shift
  done
  if [ -z "$chosen" ]; then
    chosen=$STEPS
  fi

  # The chosen steps run in the usual order, whatever order they were given in.
  for step in $STEPS; do
    case " $chosen " in
      *" $step "*) "step_$step" ;;
    esac
  done
  summary "$chosen"
}

main "$@"
