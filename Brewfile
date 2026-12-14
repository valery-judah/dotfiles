# Tools this config uses. ./install.sh installs them with `brew bundle`, and its check
# (./install.sh --check) reports any that are missing.
# Works with Homebrew on macOS and on Linux; casks (fonts) are macOS only.

brew "uv"        # Python versions, venvs and tools
brew "fzf"       # fuzzy finder: ug, h, fzf-tab, yazi bookmarks
brew "yazi"      # file manager (config in yazi/)
brew "ouch"      # yazi: compress with C (ouch.yazi)
brew "zip" if OS.linux?  # zip-here; macOS has zip

# yazi search, jumps and archives
brew "fd"        # s: search file names
brew "ripgrep"   # S: search file contents
brew "zoxide"    # Z: jump to a folder you visited before
brew "sevenzip"  # o on an archive: extract it, and preview its contents

# yazi previews (optional; check what yazi finds with `ya env`)
brew "jq"            # JSON
brew "poppler"       # PDF
brew "ffmpeg"        # video thumbnails (large: remove this line if you don't need them)
brew "imagemagick"   # HEIC, JPEG XL, fonts
brew "resvg"         # SVG
brew "chafa"         # images as text characters, for terminals without image support,
                     # such as macOS Terminal.app; not needed in Ghostty, kitty, WezTerm or iTerm2

# Nerd Font for powerlevel10k and yazi icons; set it as the terminal font
cask "font-meslo-lg-nerd-font" if OS.mac?
