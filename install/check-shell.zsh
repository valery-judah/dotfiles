# The checks in `./install.sh --check` that need the shell itself. install/check.sh starts a
# new interactive login zsh in a pseudo-terminal, which loads the config the way a terminal app
# does, and runs this file in it. Each result is a line in $DOTFILES_CHECK_RESULTS: "ok|<text>",
# "warn|<text>", "fail|<text>", or "hint|<text>" (what to do about the line before).
#
# $DOTFILES_CHECK_COMMANDS: commands from the Brewfile, which a new shell should find.
# $DOTFILES_CHECK_BREW_BIN: Homebrew's bin folder, when Homebrew is installed.

() {
  emulate -L zsh
  local name src up down n=0
  local -a results missing files
  local -A registered

  # The widget that a key runs in the main keymap. bindkey prints `"^R" fzf-history-widget`.
  _dotfiles_check_key() {
    local line
    line=$(bindkey -- "$1")
    print -r -- ${line##* }
  }

  # oh-my-zsh, the theme and the plugins (shell/zsh/core.zsh)
  if (( ! ${+functions[omz]} )); then
    results+=("fail|a new shell doesn't load oh-my-zsh"
      "hint|./install.sh zsh links installs it, and links ~/.zshrc to this repo's zshrc")
  else
    (( ${+functions[p10k]} )) || missing+=(powerlevel10k)
    (( ${+widgets[fzf-tab-complete]} )) || missing+=(fzf-tab)
    (( ${+functions[_zsh_autosuggest_start]} )) || missing+=(zsh-autosuggestions)
    (( ${+ZSH_HIGHLIGHT_VERSION} )) || missing+=(zsh-syntax-highlighting)
    (( ${+widgets[history-substring-search-up]} )) || missing+=(zsh-history-substring-search)
    if (( $#missing )); then
      results+=("fail|a new shell loads oh-my-zsh, but not ${(j:, :)missing}"
        "hint|./install.sh zsh installs them")
    else
      results+=("ok|a new shell loads oh-my-zsh, powerlevel10k and the plugins")
    fi
  fi

  # zsh-completions: core.zsh puts its folder on fpath before compinit runs
  src=${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src
  files=($src/_*(N:t))
  if (( $#files )); then
    for name in ${(v)_comps}; do
      registered[$name]=1
    done
    for name in $files; do
      (( ${+registered[$name]} )) && (( ++n ))
    done
    if (( n == 1 )); then
      results+=("ok|zsh-completions: 1 completion loaded")
    elif (( n )); then
      results+=("ok|zsh-completions: $n completions loaded")
    else
      results+=("fail|zsh-completions is installed, but a new shell doesn't load its completions")
    fi
  fi

  # Up and Down, which core.zsh binds for zsh-history-substring-search
  if (( ${+widgets[history-substring-search-up]} )); then
    up=$(_dotfiles_check_key '^[[A')/$(_dotfiles_check_key '^[OA')
    down=$(_dotfiles_check_key '^[[B')/$(_dotfiles_check_key '^[OB')
    if [[ $up == history-substring-search-up/history-substring-search-up
      && $down == history-substring-search-down/history-substring-search-down ]]; then
      results+=("ok|Up and Down search history for what you typed")
    else
      results+=("fail|Up and Down run ${up%%/*} and ${down%%/*}, not the history search")
    fi
  fi

  # fzf's keys (shell/zsh/fzf.zsh) and zoxide (shell/zsh/zoxide.zsh). When the tools are
  # missing, the Brewfile's checks say so.
  if (( ${+commands[fzf]} )); then
    if [[ $(_dotfiles_check_key '^R') == fzf-history-widget
      && $(_dotfiles_check_key '^T') == fzf-file-widget
      && $(_dotfiles_check_key '^[c') == fzf-cd-widget ]]; then
      results+=("ok|fzf keys: Ctrl+R history, Ctrl+T files, Alt+C folders")
      # fzf's own install script (into ~/.fzf) writes a ~/.fzf.zsh that's still needed.
      if [[ -e $HOME/.fzf.zsh && ${commands[fzf]:A} != $HOME/.fzf/* ]]; then
        results+=("hint|~/.fzf.zsh isn't used anymore (shell/zsh/fzf.zsh loads fzf): delete it")
      fi
    else
      results+=("fail|fzf is installed, but Ctrl+R, Ctrl+T and Alt+C don't run it"
        "hint|shell/zsh/fzf.zsh needs fzf 0.48 or newer; this one is $(fzf --version 2>&1)")
    fi
  fi
  if (( ${+commands[zoxide]} )); then
    if (( ${+functions[z]} && ${+functions[zi]} && ${chpwd_functions[(Ie)__zoxide_hook]:-0} ))
    then
      results+=("ok|zoxide: z and zi work, and cd adds folders to its list")
    else
      results+=("fail|zoxide is installed, but a new shell doesn't load it")
    fi
  fi

  # The Brewfile's commands
  missing=()
  for name in ${=DOTFILES_CHECK_COMMANDS}; do
    if (( ! ${+commands[$name]} )); then
      missing+=($name)
    elif [[ -n $DOTFILES_CHECK_BREW_BIN && -x $DOTFILES_CHECK_BREW_BIN/$name
      && $commands[$name] != $DOTFILES_CHECK_BREW_BIN/$name ]]; then
      results+=("warn|$name runs ${commands[$name]/#$HOME/\~}, not $DOTFILES_CHECK_BREW_BIN/$name"
        "hint|Remove the other $name, or put Homebrew's folder first on PATH")
    fi
  done
  if (( $#missing )); then
    results+=("fail|a new shell doesn't find ${(j:, :)missing}"
      "hint|./install.sh brew installs the Brewfile's tools")
  elif [[ -n ${DOTFILES_CHECK_COMMANDS// } ]]; then
    results+=("ok|a new shell finds the Brewfile's commands")
  fi

  print -rl -- $results >> $DOTFILES_CHECK_RESULTS
  unfunction _dotfiles_check_key
}
