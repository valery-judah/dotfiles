# Cheat sheet

The most used commands from the [runbook](runbook.md). Type `h` in the terminal, or press Ctrl+G at the prompt, to search this list with fzf; Enter puts the chosen command on the prompt so you can edit and run it. For the tools and patterns behind this, see [terminal-help-tools.md](terminal-help-tools.md).

To add a line, add a row to a table below: one command per row. Write a `|` inside a command as `\|`. Rows in sections whose name ends with "keys" are key presses, so `h` only shows them.

## shell

| Command | What it does |
| --- | --- |
| `h` | Search this cheat sheet |
| `h <text>` | Search this cheat sheet, starting with `<text>` |
| `h --edit` | Open this cheat sheet in the editor |
| `y` | Open yazi here; the shell moves to the folder yazi was in when you quit |
| `y <path>` | Open yazi in `<path>` |
| `z <part>` | Go to the folder you use most whose path contains `<part>` (zoxide) |
| `zi` | Pick one of the folders you visited with fzf (zoxide) |
| `ug` | Pick a yazi bookmark with fzf and go there |
| `ug <key>` | Go to the bookmark with that key or tag (also `ug1`, `ugp`, ...) |
| `ug --reload` | Rebuild the `ug<key>` aliases after bookmarks change outside `y` |
| `uv run poe ug-list` | List bookmarks and their aliases |
| `mkcd <dir>` | Create a folder and go into it |
| `copypath <path>` | Copy the absolute path of a file or folder |
| `zip-here <archive> <file>` | Add files to `<archive>.zip` in the current folder |
| `b` | Go back to the previous folder |
| `c` | Open the current folder in VS Code |
| `gc` | Stage everything and commit with a message |

## shell keys

| Key | What it does |
| --- | --- |
| `Ctrl+G` | Search this cheat sheet; the text on the prompt becomes the search text |
| `Ctrl+R` | Search the shell history with fzf |
| `Ctrl+T` | Pick files below this folder with fzf and put them on the prompt |
| `Alt+C` | Pick a folder below this one with fzf and go there |
| `Up` / `Down` | Go through past commands that contain what you typed |

## yazi keys

| Key | What it does |
| --- | --- |
| `u a` | Add a bookmark |
| `u g` | Jump to a bookmark by key |
| `u G` | Search bookmarks with fzf |
| `u r` | Rename a bookmark |
| `u d` | Delete a bookmark by key |
| `T` | Cycle column layouts |
| `\ p` | Show or hide the preview |
| `\ r` | Reset the column widths |
| `c r` | Copy the path of the file, relative to the git root |
| `c R` | Copy the path of the current folder, relative to the git root |
| `C` | Compress the selected files with ouch |

## python

| Command | What it does |
| --- | --- |
| `uv add <package>` | Add a package to the project |
| `uv run <command>` | Run a command in the project environment |
| `uvx <tool>` | Run a tool once without installing it |
| `uv tool install <package>` | Install a command for every shell |
| `uv tool list` | List installed uv tools |
| `uv python install 3.12` | Install a Python version |
| `uv python pin 3.12` | Set the project's Python version |

## history

| Command | What it does |
| --- | --- |
| `uv run poe hist-dry-run` | Preview the history cleanup |
| `uv run poe hist-clean` | Clean the history; a backup goes to `~/.backups/dotfiles/history/` |
| `make backup-state TAG=<name>` | Copy the history and `.env` to `~/.backups/dotfiles/snapshots/<name>/` |
| `open ~/.backups/dotfiles` | Open the backup folder in Finder |

## config

| Command | What it does |
| --- | --- |
| `exec zsh` | Reload the shell config in this terminal |
| `make check-shell` | Check the shell files for syntax errors |
| `uv run poe verify` | Run formatting, lint, and tests |
| `./install.sh` | Set up or repair this computer: tools, zsh plugins, links, yazi plugins, then a check |
| `./install.sh --check` | Check what's set up and what's missing, changing nothing |
| `./install.sh --update` | Update the tools, oh-my-zsh, the zsh plugins and yazi's plugins |
| `zsh -f` | Start zsh with no config, to fix a broken config |
| `for i in 1 2 3; do /usr/bin/time -p zsh -l -i -c exit 2>&1 \| grep real; done` | Measure shell start time |
