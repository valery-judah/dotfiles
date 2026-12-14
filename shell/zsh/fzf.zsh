# fzf in the shell: Ctrl+R searches history, Ctrl+T puts files on the prompt, Alt+C goes to a
# folder, and `**<Tab>` completes paths with fzf.
#
# `fzf --zsh` (fzf 0.48 or newer) prints the script; it's cached (shell/zsh/cached-init.zsh).
# This file loads after oh-my-zsh, so fzf's Tab hands every other completion to fzf-tab.
if [[ -o interactive ]]; then
  if _dotfiles_cached_init fzf --zsh; then
    source "$REPLY"
  elif [[ -r $HOME/.fzf.zsh ]]; then
    # fzf installed with its own install script, which writes this file.
    source "$HOME/.fzf.zsh"
  fi
fi
