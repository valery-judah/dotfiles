# Step "brew": Homebrew, then the tools in the Brewfile (brew bundle).

# DOTFILES_BREWFILE picks another Brewfile; CI uses a short one.
BREWFILE=${DOTFILES_BREWFILE:-$DOTFILES_DIR/Brewfile}
HOMEBREW_INSTALLER=https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh

# load_brew: put brew on PATH for the rest of this run when it's installed but not on PATH, as
# on Linux or right after installing it. False when Homebrew isn't installed.
load_brew() {
  if have brew; then
    return 0
  fi
  # shellcheck source=../shell/shared/homebrew.sh
  . "$DOTFILES_DIR/shell/shared/homebrew.sh"
  have brew
}

# install_homebrew: ask, then run Homebrew's own installer. False if not installed.
install_homebrew() {
  local script
  info "Homebrew isn't installed. It installs the tools in the Brewfile: fzf, yazi, zoxide"
  info "and the rest. Its installer asks for your password and shows what it will do."
  if ! ask "Install Homebrew now, with the installer from brew.sh?"; then
    return 1
  fi
  if ! script=$(curl -fsSL "$HOMEBREW_INSTALLER"); then
    fail "couldn't download Homebrew's installer from $HOMEBREW_INSTALLER"
    return 1
  fi
  if ! /bin/bash -c "$script"; then
    fail "Homebrew's installer failed; see its messages above"
    return 1
  fi
  load_brew
}

step_brew() {
  section "Homebrew and the Brewfile"
  if ! load_brew && ! install_homebrew; then
    warn "Homebrew isn't installed, so neither are the tools in $(tilde "$BREWFILE")"
    hint "Install them with your package manager, or install Homebrew and run ./install.sh again"
    return 0
  fi
  if [ "$UPDATE" = 1 ]; then
    if ! brew update; then
      warn "brew update failed; see its messages above"
    fi
    if ! brew bundle install --upgrade --file="$BREWFILE"; then
      fail "brew bundle failed; see its messages above"
    fi
  elif ! brew bundle install --no-upgrade --file="$BREWFILE"; then
    fail "brew bundle failed; see its messages above"
  fi
}
