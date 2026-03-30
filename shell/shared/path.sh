# Common PATH bootstrap shared by bash and zsh.
for d in "$HOME/.local/bin" "$HOME/bin" "/usr/local/bin"; do
  [ -d "$d" ] && PATH="$d:$PATH"
done
export PATH

export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
export PATH="$PYENV_ROOT/bin:$PATH"
