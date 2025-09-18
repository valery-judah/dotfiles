# Minimal, safe Bash config aligned with your zsh setup

# 1) PATH hygiene: put common user bins first
for d in "$HOME/.local/bin" "$HOME/bin" "/usr/local/bin"; do
  [ -d "$d" ] && PATH="$d:$PATH"
done
export PATH

# 2) Homebrew environment for non-login shells (e.g., VS Code)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$('/opt/homebrew/bin/brew' shellenv)"
fi

# 3) VS Code terminal shell integration (robust)
if [ "${TERM_PROGRAM:-}" = "vscode" ]; then
  if [ -n "${VSCODE_SHELL_INTEGRATION:-}" ] && [ -f "${VSCODE_SHELL_INTEGRATION}" ]; then
    . "${VSCODE_SHELL_INTEGRATION}"
  else
    if command -v code-insiders >/dev/null 2>&1; then
      _vscode_bin=code-insiders
    elif command -v code >/dev/null 2>&1; then
      _vscode_bin=code
    else
      _vscode_bin=""
    fi
    if [ -n "$_vscode_bin" ]; then
      _vs_integration_path="$($_vscode_bin --locate-shell-integration-path bash 2>/dev/null)"
      if [ -n "$_vs_integration_path" ] && [ -f "$_vs_integration_path" ]; then
        export VSCODE_SHELL_INTEGRATION="$_vs_integration_path"
        . "$_vs_integration_path"
      fi
    fi
    unset _vscode_bin _vs_integration_path
  fi
fi

# 4) Python environment (pyenv)
export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
export PATH="$PYENV_ROOT/bin:$PATH"

# 5) Conda (guarded; only if installed)
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  if command -v pyenv >/dev/null 2>&1; then
    # Keep --path here to help with non-login shells like VS Code
    eval "$(pyenv init --path)"
    eval "$(pyenv init -)"
  fi

  # >>> conda initialize >>>
  # !! Managed by 'conda init' if you run it. Minimal safe fallback:
  if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    . "$HOME/miniconda3/etc/profile.d/conda.sh"
  elif [ -d "$HOME/miniconda3/bin" ]; then
    export PATH="$HOME/miniconda3/bin:$PATH"
  fi
  # <<< conda initialize <<<
fi

# 6) fzf integration (if installed)
[ -f "$HOME/.fzf.bash" ] && . "$HOME/.fzf.bash"

# 7) Load environment variables from repo .env
if [ -f "/Users/val/projects/dotfiles/.env" ]; then
  set -a
  . "/Users/val/projects/dotfiles/.env"
  set +a
fi

# 8) Aliases and helpers
if command -v code >/dev/null 2>&1; then
  alias c='code .'
fi
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
alias cdn='cd "/Users/val/Library/Mobile Documents/iCloud~md~obsidian/Documents/notes"'
alias cdp='cd "$HOME/projects"'
alias cdd='cd "$HOME/Downloads"'
alias cdm='cd "$HOME/ml"'
alias b='cd -'

# 9) History configuration (XDG path; append; persist across sessions)
HIST_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/bash"
mkdir -p "$HIST_DIR"
export HISTFILE="$HIST_DIR/history"
export HISTSIZE=100000
export HISTFILESIZE=100000
shopt -s histappend
if [[ $- == *i* ]]; then
  # Append after each command and reload new lines from other sessions
  PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi

# 10) Machine-specific overrides
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"


[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path bash)"
