# Ensure common user bins are on PATH early (so `code` can be found)
typeset -a _prepend_path=( "$HOME/.local/bin" "$HOME/bin" "/usr/local/bin" )
for _d in $_prepend_path; do
  [[ -d $_d ]] && path=($_d $path)
done
unset _prepend_path _d

# VS Code shell integration (robust; avoids errors when `code` is unavailable)
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  # Newer VS Code versions export the integration path via env var
  if [[ -n "${VSCODE_SHELL_INTEGRATION:-}" && -f "${VSCODE_SHELL_INTEGRATION}" ]]; then
    . "${VSCODE_SHELL_INTEGRATION}"
  else
    # Fallback to locating via `code`/`code-insiders` if available
    if command -v code-insiders >/dev/null 2>&1; then
      _vscode_bin=code-insiders
    elif command -v code >/dev/null 2>&1; then
      _vscode_bin=code
    else
      _vscode_bin=""
    fi
    if [[ -n "$_vscode_bin" ]]; then
      _vs_integration_path="$($_vscode_bin --locate-shell-integration-path zsh 2>/dev/null)"
      [[ -n "$_vs_integration_path" && -f "$_vs_integration_path" ]] && . "$_vs_integration_path"
    fi
    unset _vscode_bin _vs_integration_path
  fi
fi

# VS Code: avoid instant prompt race; disable P10k instant prompt in VS Code terminals
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  POWERLEVEL9K_DISABLE_INSTANT_PROMPT=true
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -z "$POWERLEVEL9K_DISABLE_INSTANT_PROMPT" ]] \
   && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
# plugins=(git)

plugins=(
    git
    docker
    zsh-completions
    fzf-tab
    zsh-history-substring-search
    zsh-autosuggestions
    zsh-syntax-highlighting
)

# Homebrew zsh completions (must be before compinit)
fpath=(/opt/homebrew/share/zsh/site-functions $fpath)

# Improve completion performance and behavior (set before compinit)
ZSH_DISABLE_COMPFIX=true
ZSH_COMPDUMP=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/.zcompdump-$ZSH_VERSION
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' rehash true
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*'

# Use array form for cd search path
typeset -gU path fpath cdpath
cdpath=(. "$HOME/projects" "$HOME/ml")
export CDPATH=${(j/:/)cdpath}

# Optional: cd when typing a dir name without 'cd'
setopt AUTO_CD

# Python environment setup
export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
export PATH="$PYENV_ROOT/bin:$PATH"

# Only run environment managers in interactive shells
if [[ -o interactive ]]; then
  # Ensure Homebrew is on PATH for non-login shells (e.g., VS Code)
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$('/opt/homebrew/bin/brew' shellenv)"
  fi

  # Pyenv initialization (guarded to avoid errors if unavailable)
  if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init --path)"
    eval "$(pyenv init -)"
  fi

  # >>> conda initialize >>>
  # !! Contents within this block are managed by 'conda init' !!
  __conda_setup="$('/Users/val/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
  if [ $? -eq 0 ]; then
      eval "$__conda_setup"
  else
      if [ -f "/Users/val/miniconda3/etc/profile.d/conda.sh" ]; then
          . "/Users/val/miniconda3/etc/profile.d/conda.sh"
      else
          export PATH="/Users/val/miniconda3/bin:$PATH"
      fi
  fi
  unset __conda_setup
  # <<< conda initialize <<<
fi

if [[ -o interactive ]]; then
  source $ZSH/oh-my-zsh.sh
fi

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
# # Example aliases
alias zshconfig="vim ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
if command -v code >/dev/null 2>&1; then
  alias c="code ."
fi

# aliases

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}



# . "$HOME/.local/bin/env"

# History configuration
HIST_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/zsh
mkdir -p "$HIST_DIR"
HISTFILE="$HIST_DIR/history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE \
       HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS HIST_EXPIRE_DUPS_FIRST

# fzf integration (use ~/.fzf.zsh; let it bind Ctrl-R)

# plugins
# Terminal autocomplete fix

# ---------------------
# My Custom CD Aliases
# ---------------------

# Change directory to Notes (Obsidian Vault)
alias cdn='cd "/Users/val/Library/Mobile Documents/iCloud~md~obsidian/Documents/notes"'

# Change directory to Projects
alias cdp='cd ~/projects'

# You could even add one for downloads
alias cdd='cd ~/Downloads'
alias cds='cd ~/system_design'

alias cdm='cd ~/ml'

# back
alias b='cd -'

# Git aliases
alias gc='ga .&&gcam'


[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Load environment variables from .env file
if [ -f /Users/val/projects/dotfiles/.env ]; then
  set -a
  source /Users/val/projects/dotfiles/.env
  set +a
fi

# Quality-of-life shell options
setopt AUTO_PUSHD PUSHD_SILENT PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS NO_BEEP EXTENDED_GLOB

# Powerlevel10k configuration (if present)
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Machine-specific overrides
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
