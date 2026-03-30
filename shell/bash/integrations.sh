if [ "${TERM_PROGRAM:-}" = "kiro" ] && command -v kiro >/dev/null 2>&1; then
  . "$(kiro --locate-shell-integration-path bash)"
fi
