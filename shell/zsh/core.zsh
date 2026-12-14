export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# zsh-completions isn't a plugin here: oh-my-zsh loads plugins after compinit, which never sees
# completion files added then. Its folder goes on fpath below instead, as its README says.
plugins=(
  git
  docker
  fzf-tab
  zsh-history-substring-search
  zsh-autosuggestions
  zsh-syntax-highlighting
)

typeset -gU path PATH fpath
fpath=("$HOME/.zsh/completions" ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/zsh/site-functions}
  $fpath)
# Completions for many more commands; last, so the ones from zsh and Homebrew come first.
if [[ -d ${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src ]]; then
  fpath+=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src")
fi

ZSH_DISABLE_COMPFIX=true
ZSH_COMPDUMP=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/.zcompdump-$ZSH_VERSION
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' rehash true
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*'

setopt AUTO_CD

if [[ -o interactive && -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# Up and Down search history for what's typed so far, anywhere in a command
# (zsh-history-substring-search). Terminals send ^[[A for Up, or ^[OA once oh-my-zsh turns on
# application mode, so bind both, in emacs and vi insert mode.
if (( ${+widgets[history-substring-search-up]} )); then
  for _dotfiles_keymap in emacs viins; do
    bindkey -M "$_dotfiles_keymap" '^[[A' history-substring-search-up
    bindkey -M "$_dotfiles_keymap" '^[OA' history-substring-search-up
    bindkey -M "$_dotfiles_keymap" '^[[B' history-substring-search-down
    bindkey -M "$_dotfiles_keymap" '^[OB' history-substring-search-down
  done
  unset _dotfiles_keymap
fi
