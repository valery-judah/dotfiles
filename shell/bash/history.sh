HIST_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/bash"
mkdir -p "$HIST_DIR"
export HISTFILE="$HIST_DIR/history"
export HISTSIZE=100000
export HISTFILESIZE=100000

shopt -s histappend
if [[ $- == *i* ]]; then
  PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
