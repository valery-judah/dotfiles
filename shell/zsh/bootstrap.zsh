if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  if [[ -n "${VSCODE_SHELL_INTEGRATION:-}" && -f "${VSCODE_SHELL_INTEGRATION}" ]]; then
    . "${VSCODE_SHELL_INTEGRATION}"
  else
    if command -v code-insiders >/dev/null 2>&1; then
      _vscode_bin=code-insiders
    elif command -v code >/dev/null 2>&1; then
      _vscode_bin=code
    else
      _vscode_bin=""
    fi

    if [[ -n "$_vscode_bin" ]]; then
      _vs_integration_path="$($_vscode_bin --locate-shell-integration-path zsh 2>/dev/null)"
      [[ -n "$_vs_integration_path" && -f "$_vs_integration_path" ]] && . "$_vs_integration_path"
    fi

    unset _vscode_bin _vs_integration_path
  fi

  POWERLEVEL9K_DISABLE_INSTANT_PROMPT=true
fi

if [[ -z "$POWERLEVEL9K_DISABLE_INSTANT_PROMPT" ]] \
  && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
