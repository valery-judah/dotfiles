# Step "zsh": oh-my-zsh, the powerlevel10k theme and the zsh plugins, cloned from GitHub, and
# zsh as the login shell. shell/zsh/core.zsh loads them. oh-my-zsh's own installer isn't used:
# it would replace ~/.zshrc.

OMZ_DIR=$HOME/.oh-my-zsh
OMZ_CUSTOM=${ZSH_CUSTOM:-$OMZ_DIR/custom}

# "<GitHub repo>|<folder>" for each clone.
ZSH_CLONES=(
  "ohmyzsh/ohmyzsh|$OMZ_DIR"
  "romkatv/powerlevel10k|$OMZ_CUSTOM/themes/powerlevel10k"
  "zsh-users/zsh-completions|$OMZ_CUSTOM/plugins/zsh-completions"
  "zsh-users/zsh-autosuggestions|$OMZ_CUSTOM/plugins/zsh-autosuggestions"
  "zsh-users/zsh-syntax-highlighting|$OMZ_CUSTOM/plugins/zsh-syntax-highlighting"
  "zsh-users/zsh-history-substring-search|$OMZ_CUSTOM/plugins/zsh-history-substring-search"
  "Aloxaf/fzf-tab|$OMZ_CUSTOM/plugins/fzf-tab"
)

# clone REPO FOLDER
clone() {
  local repo=$1 dir=$2
  info "cloning $repo into $(tilde "$dir")"
  if [ -L "$dir" ]; then
    backup "$dir" # a link to something that's gone
  fi
  mkdir -p "$(dirname "$dir")"
  if ! git clone --depth=1 --quiet "https://github.com/$repo.git" "$dir"; then
    fail "couldn't clone https://github.com/$repo.git"
    return 1
  fi
  CHANGES=$((CHANGES + 1))
}

# update_clone REPO FOLDER: git pull, unless the folder isn't a clone of its own (for example
# a link to Homebrew's powerlevel10k, which `brew upgrade` updates).
update_clone() {
  local repo=$1 dir=$2 before after
  if [ ! -e "$dir/.git" ]; then
    info "${repo#*/}: not a git clone, so not updated here ($(tilde "$dir"))"
    return 0
  fi
  before=$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)
  if ! git -C "$dir" pull --ff-only --quiet; then
    warn "couldn't update $(tilde "$dir"); see git's message above"
    return 0
  fi
  after=$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)
  if [ "$before" = "$after" ]; then
    info "${repo#*/}: up to date"
  else
    info "${repo#*/}: updated"
    CHANGES=$((CHANGES + 1))
  fi
}

# offer_login_shell: ask to make zsh the login shell, if it isn't.
offer_login_shell() {
  local current zsh_path
  current=$(login_shell)
  zsh_path=$(command -v zsh || true)
  if [ -z "$current" ] || [ -z "$zsh_path" ] || [ "${current##*/}" = zsh ]; then
    return 0
  fi
  if ! ask "Your login shell is $current. Change it to zsh ($zsh_path)?"; then
    return 0
  fi
  if chsh -s "$zsh_path"; then
    info "zsh is your login shell from your next login"
    CHANGES=$((CHANGES + 1))
  else
    warn "chsh failed; if it says the shell isn't allowed, add $zsh_path to /etc/shells"
  fi
}

step_zsh() {
  local entry repo dir cloned=0
  section "zsh: oh-my-zsh, powerlevel10k and plugins"
  if ! git --version >/dev/null 2>&1; then
    fail "git isn't installed, so oh-my-zsh and the plugins can't be downloaded"
    hint "macOS: xcode-select --install. Linux: your package manager, e.g. sudo apt install git"
    return 0
  fi
  for entry in "${ZSH_CLONES[@]}"; do
    repo=${entry%%|*}
    dir=${entry#*|}
    if [ ! -e "$dir" ]; then
      if clone "$repo" "$dir"; then
        cloned=$((cloned + 1))
      fi
    elif [ "$UPDATE" = 1 ]; then
      update_clone "$repo" "$dir"
    fi
  done
  if [ "$cloned" = 0 ] && [ "$UPDATE" = 0 ]; then
    ok "oh-my-zsh, powerlevel10k and the plugins are installed (--update updates them)"
  fi
  offer_login_shell
}
