# Load Homebrew's environment (PATH, MANPATH, HOMEBREW_PREFIX) from wherever it is installed:
# /opt/homebrew (Apple Silicon), /usr/local (Intel Mac), or Linuxbrew on Linux.
# Skip when a parent shell or ~/.zprofile already did it (saves ~10 ms).
if [ -z "${HOMEBREW_PREFIX:-}" ]; then
  for _dotfiles_brew in /opt/homebrew/bin/brew /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [ -x "$_dotfiles_brew" ]; then
      eval "$("$_dotfiles_brew" shellenv)"
      break
    fi
  done
  unset _dotfiles_brew
fi
