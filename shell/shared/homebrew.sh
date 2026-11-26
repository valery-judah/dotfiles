# Skip when a parent shell or ~/.zprofile already ran `brew shellenv` (saves ~10 ms).
if [ -z "${HOMEBREW_PREFIX:-}" ] && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
