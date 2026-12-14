# zoxide: `z <part of a path>` jumps to a folder you visited before, and `zi` picks one with
# fzf. Each cd adds the folder to zoxide's list, which yazi's Z key uses too.
# `zoxide init zsh` is cached (shell/zsh/cached-init.zsh), so a new shell doesn't run it.
if [[ -o interactive ]] && _dotfiles_cached_init zoxide init zsh; then
  source "$REPLY"
fi
