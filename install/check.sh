# Step "check": report what's set up and what's missing, changing nothing.
# `./install.sh --check` runs only this step, and exits with 1 when something is missing.
# The checks that need a running shell are in check-shell.zsh.

# Formulas that `brew bundle check` found missing, as " a b ", so that the new shell's check
# doesn't report their commands a second time.
BREWFILE_MISSING=" "

step_check() {
  section "Check"
  check_programs
  check_brewfile
  check_clones
  check_links
  check_new_shell
  check_yazi_packages
}

check_programs() {
  local shell
  if have zsh; then
    ok "zsh $(zsh --version | cut -d ' ' -f 2)"
  else
    fail "zsh isn't installed"
    hint "Install it with your package manager, e.g. sudo apt install zsh"
  fi
  shell=$(login_shell)
  if [ "${shell##*/}" = zsh ]; then
    ok "login shell: $shell"
  elif [ -n "$shell" ]; then
    warn "your login shell is $shell, not zsh"
    hint "./install.sh zsh offers to change it; or run chsh -s $(command -v zsh || echo zsh)"
  fi
  if git --version >/dev/null 2>&1; then
    ok "git $(git --version | sed 's/^git version //')"
  else
    fail "git isn't installed"
    hint "macOS: xcode-select --install. Linux: your package manager, e.g. sudo apt install git"
  fi
}

check_brewfile() {
  local report missing
  if ! load_brew; then
    warn "Homebrew isn't installed, so the tools in $(tilde "$BREWFILE") come from elsewhere"
    hint "./install.sh brew installs it (it asks first) and the tools"
    return 0
  fi
  ok "$(brew --version 2>/dev/null | head -n 1)"
  if report=$(brew bundle check --no-upgrade --verbose --file="$BREWFILE" 2>/dev/null); then
    ok "everything in $(tilde "$BREWFILE") is installed"
    return 0
  fi
  # Lines like: → Formula ffmpeg needs to be installed.
  missing=$(printf '%s\n' "$report" \
    | sed -n -E 's/.*(Formula|Cask) ([^ ]+) needs to be.*/\2/p' | tr '\n' ' ')
  BREWFILE_MISSING=" $missing"
  fail "not installed from $(tilde "$BREWFILE"): ${missing:-see brew bundle check --verbose}"
  hint "./install.sh brew installs them"
}

check_clones() {
  local entry repo missing=""
  for entry in "${ZSH_CLONES[@]}"; do
    repo=${entry%%|*}
    if [ ! -e "${entry#*|}" ]; then
      missing="$missing, ${repo#*/}"
    fi
  done
  if [ -z "$missing" ]; then
    ok "oh-my-zsh, powerlevel10k and the zsh plugins are installed"
  else
    fail "not installed: ${missing#, }"
    hint "./install.sh zsh installs them"
  fi
}

check_links() {
  local entry file link wrong=0
  for entry in "${LINKS[@]}"; do
    file=${entry%%|*}
    link=${entry#*|}
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$file" ]; then
      continue
    fi
    wrong=$((wrong + 1))
    if [ -L "$link" ]; then
      fail "$(tilde "$link") links to $(readlink "$link"), not to $(tilde "$file")"
    elif [ -e "$link" ]; then
      fail "$(tilde "$link") isn't a link to $(tilde "$file")"
    else
      fail "$(tilde "$link") is missing: it should link to $(tilde "$file")"
    fi
  done
  if [ "$wrong" = 0 ]; then
    ok "all ${#LINKS[@]} links point into this repo"
  else
    hint "./install.sh links fixes them, and moves what's in the way to ~/.dotfiles_backup_<time>/"
  fi
}

# brewfile_formulas: the Brewfile's formulas for this OS, one per line. Reads the file itself,
# so it works without Homebrew too.
brewfile_formulas() {
  local os=linux line name
  if [ "$(uname -s)" = Darwin ]; then
    os=mac
  fi
  while IFS= read -r line; do
    case $line in
      *"if OS.mac?"*) if [ "$os" != mac ]; then continue; fi ;;
      *"if OS.linux?"*) if [ "$os" != linux ]; then continue; fi ;;
    esac
    name=${line#*\"}
    name=${name%%\"*}
    printf '%s\n' "${name##*/}"
  done < <(grep -E '^[[:space:]]*brew[[:space:]]+"' "$BREWFILE" || true)
}

# formula_commands FORMULA: the commands from a formula that the setup uses.
formula_commands() {
  case $1 in
    uv) printf '%s\n' uv uvx ;;
    yazi) printf '%s\n' yazi ya ;;
    ripgrep) printf '%s\n' rg ;;
    sevenzip) printf '%s\n' 7zz ;;
    poppler) printf '%s\n' pdftoppm ;;
    imagemagick) printf '%s\n' magick ;;
    *) printf '%s\n' "$1" ;;
  esac
}

# brewfile_commands: the commands of the Brewfile's formulas, on one line, without the ones
# check_brewfile found missing.
brewfile_commands() {
  local formula
  for formula in $(brewfile_formulas); do
    case $BREWFILE_MISSING in
      *" $formula "*) ;;
      *) formula_commands "$formula" ;;
    esac
  done | tr '\n' ' '
}

# run_in_terminal COMMAND: run a command line in a pseudo-terminal, so that zsh turns on its
# line editor as in a terminal app. `script` takes different options on macOS and Linux.
run_in_terminal() {
  if [ "$(uname -s)" = Darwin ]; then
    script -q /dev/null /bin/sh -c "$1"
  elif have script; then
    script -q -e -c "$1" /dev/null
  else
    /bin/sh -c "$1"
  fi
}

# terminal_text: the text a terminal would show of the output on stdin, without carriage
# returns, the ^D and backspaces that `script` echoes, escape codes, or empty lines.
terminal_text() {
  local esc
  esc=$(printf '\033')
  tr -d '\r\004\010' \
    | sed -e 's/\^D//g' -e "s/$esc\[[0-9;?]*[A-Za-z]//g" -e "s/$esc[()][0-9A-Za-z]//g" \
    | grep -v '^[[:space:]]*$' || true
}

# check_new_shell: start a new interactive login zsh in a pseudo-terminal, which loads the
# config the way a terminal app does, and run check-shell.zsh in it. Anything else the shell
# prints while starting is reported too: a terminal would show it.
check_new_shell() {
  local results output kind text brew_bin=""
  if ! have zsh; then
    return 0
  fi
  if have brew; then
    brew_bin="$(brew --prefix)/bin"
  fi
  results=$(mktemp "${TMPDIR:-/tmp}/dotfiles-check.XXXXXX")
  output=$(
    cd "$HOME" || exit 0
    # A new terminal doesn't get these from the shell that runs install.sh. Inherited, they
    # hide problems: an FPATH from a working shell would hide missing completions.
    unset FPATH DOTFILES_ROOT
    if [ "${TERM:-dumb}" = dumb ]; then
      TERM=xterm-256color
    fi
    # No Terminal.app session restore, p10k instant prompt or oh-my-zsh update check: they
    # would print text that isn't about the config.
    export TERM SHELL_SESSIONS_DISABLE=1 POWERLEVEL9K_DISABLE_INSTANT_PROMPT=true \
      DISABLE_AUTO_UPDATE=true DOTFILES_CHECK_RESULTS="$results" \
      DOTFILES_CHECK_SCRIPT="$DOTFILES_DIR/install/check-shell.zsh" \
      DOTFILES_CHECK_COMMANDS="$(brewfile_commands)" DOTFILES_CHECK_BREW_BIN="$brew_bin"
    run_in_terminal 'zsh -l -i -c '\''source "$DOTFILES_CHECK_SCRIPT"'\''' </dev/null 2>&1
  ) || true
  output=$(printf '%s\n' "$output" | terminal_text)
  if [ ! -s "$results" ]; then
    rm -f "$results"
    fail "a new zsh didn't get to the end of its startup files"
    if [ -n "$output" ]; then
      printf '%s\n' "$output" | head -n 10 | sed 's/^/          /'
    fi
    return 0
  fi
  while IFS='|' read -r kind text; do
    case $kind in
      ok) ok "$text" ;;
      warn) warn "$text" ;;
      fail) fail "$text" ;;
      hint) hint "$text" ;;
    esac
  done <"$results"
  rm -f "$results"
  if [ -n "$output" ]; then
    warn "a new shell printed this while starting, so every new terminal shows it:"
    printf '%s\n' "$output" | head -n 10 | sed 's/^/          /'
  fi
}

# yazi_packages: "<plugins or flavors>|<name>" for each package in yazi/package.toml.
yazi_packages() {
  awk '
    /^\[\[plugin\.deps\]\]/ { kind = "plugins" }
    /^\[\[flavor\.deps\]\]/ { kind = "flavors" }
    /^use[ \t]*=/ {
      name = $0
      sub(/^use[ \t]*=[ \t]*"/, "", name); sub(/".*/, "", name)
      sub(/.*[:\/]/, "", name); sub(/\.yazi$/, "", name)
      print kind "|" name
    }' "$DOTFILES_DIR/yazi/package.toml"
}

check_yazi_packages() {
  local kind name file found="" missing=""
  if ! have ya; then
    return 0 # the Brewfile's checks report a missing yazi
  fi
  while IFS='|' read -r kind name; do
    file=main.lua
    if [ "$kind" = flavors ]; then
      file=flavor.toml
    fi
    if [ -f "$DOTFILES_DIR/yazi/$kind/$name.yazi/$file" ]; then
      found="$found, $name"
    else
      missing="$missing, $name"
    fi
  done < <(yazi_packages)
  if [ -n "$missing" ]; then
    fail "yazi packages not installed: ${missing#, }"
    hint "./install.sh yazi installs them"
  elif [ -n "$found" ]; then
    ok "yazi plugins and flavor: ${found#, }"
  fi
}
