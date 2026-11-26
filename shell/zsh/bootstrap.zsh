# VS Code adds its own shell integration, which doesn't work with p10k instant prompt.
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  POWERLEVEL9K_DISABLE_INSTANT_PROMPT=true
fi

if [[ -z "$POWERLEVEL9K_DISABLE_INSTANT_PROMPT" ]] \
  && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
