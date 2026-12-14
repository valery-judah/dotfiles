# Load Homebrew's environment (PATH, MANPATH, HOMEBREW_PREFIX) from wherever it is installed:
# /opt/homebrew (Apple Silicon), /usr/local (Intel Mac), or Linuxbrew on Linux.
# Loaded before path.sh, which puts your own folders ahead of Homebrew's.
if [ -z "${HOMEBREW_PREFIX:-}" ]; then
  for _dotfiles_brew in /opt/homebrew/bin/brew /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [ -x "$_dotfiles_brew" ]; then
      eval "$("$_dotfiles_brew" shellenv)"
      break
    fi
  done
  unset _dotfiles_brew
elif [ -d "$HOMEBREW_PREFIX/bin" ]; then
  # A parent shell ran `brew shellenv` already, so skip it (saves ~10 ms). But in a login
  # shell, macOS's /etc/zprofile (path_helper) has since moved the system folders, such as
  # /usr/bin, ahead of Homebrew's: put Homebrew's first again. path.sh drops the copies.
  PATH="$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin:$PATH"
fi
