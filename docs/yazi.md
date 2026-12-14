# Yazi runbook

How to use [yazi](https://yazi-rs.github.io/docs/quick-start) with the config in this repo (`yazi/`, linked to `~/.config/yazi`). Keys marked *this repo* come from `yazi/keymap.toml`; all other keys are yazi's defaults. Press `~` (or `F1`) inside yazi for the full list. For setting up a new computer, see the [runbook](runbook.md#set-up-a-new-computer). Coming from ranger: [ranger notes](ranger.md).

Contents:

1. [Moving around](#moving-around)
2. [Finding files and text](#finding-files-and-text)
3. [Working with files](#working-with-files)
4. [Shell and quitting](#shell-and-quitting)
5. [Setup](#setup)
6. [Search details](#search-details)
7. [Troubleshooting](#troubleshooting)
8. [Ideas](#ideas)

## Moving around

### Navigation

| Key | Action |
| --- | --- |
| `h` / `l` | parent directory / enter directory |
| `j` / `k` | next / previous file |
| `gg` / `G` | top / bottom |
| `Ctrl-u` / `Ctrl-d` | half page up / down |
| `Ctrl-b` / `Ctrl-f` | full page up / down |

### Go fast to a directory or file

| Key | Action |
| --- | --- |
| `gh` | go home |
| `gc` | go to `~/.config` |
| `gd` | go to `~/Downloads` |
| `gt` | go to the trash |
| `g Space` | type a path to jump to |
| `gf` | follow the symlink under the cursor |
| `z` | jump to a file or directory with fzf |
| `Z` | jump to a directory with zoxide (it offers folders you visited in yazi before) |

For your own `g` + key shortcuts, see [Folder shortcuts without a plugin](#folder-shortcuts-without-a-plugin). For places that change often, use bookmarks.

### Bookmarks

Bookmarks come from the [yamb.yazi](https://github.com/h-hg/yamb.yazi) plugin (*this repo*). Each bookmark has a tag (its name), a path and a one-character key. They are saved in the file `bookmark` in yazi's config folder (`~/.config/yazi`, or `$YAZI_CONFIG_HOME` or `$XDG_CONFIG_HOME/yazi` when set), one per line, and survive restarts.

| Key | Action |
| --- | --- |
| `ua` | bookmark the file or directory under the cursor: type a tag, then a key (for example `p` for projects) |
| `ug` | show bookmarks with their keys, press a key to jump |
| `uG` | search bookmarks with fzf |
| `ud` / `uD` | delete a bookmark by key / with fzf |
| `ur` | rename a bookmark |

- `uG` and `uD` need `fzf`.
- The same bookmarks work from the shell: `ug1`, `ug <tag>`, or `ug` to pick with fzf. See [`ug` in the runbook](runbook.md#jump-to-yazi-bookmarks-from-the-shell-ug).
- The bookmark file holds absolute paths, so it's kept per computer and not in git.

How yamb is set up here (`ya pkg add h-hg/yamb` added it to `yazi/package.toml`):

```lua
-- yazi/init.lua
local config_dir = os.getenv("YAZI_CONFIG_HOME")
	or ((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/yazi")

require("yamb"):setup {
	path = config_dir .. "/bookmark",
	jump_notify = true,
	cli = "fzf",
}
```

yamb's own default is always `~/.config/yazi/bookmark`. The `path` line keeps the file in the folder yazi actually reads its config from, which is also where `ug` looks; without it, bookmarks were lost when `XDG_CONFIG_HOME` pointed elsewhere.

```toml
# yazi/keymap.toml (one entry per key; the others follow the same pattern)
[[mgr.prepend_keymap]]
on = [ "u", "a" ]
run = "plugin yamb save"
desc = "Add bookmark"
```

The other actions are `jump_by_key`, `jump_by_fzf`, `delete_by_key`, `delete_by_fzf`, `rename_by_key`, `rename_by_fzf` and `delete_all`. Older yamb docs write `plugin yamb -- save`; this repo uses the current form, `plugin yamb save`.

### History

| Key | Action |
| --- | --- |
| `H` / `L` | go back / go forward |

### Tabs

| Key | Action |
| --- | --- |
| `tt` | new tab in the current directory |
| `tr` | rename the tab |
| `1`-`9` | switch to a tab |
| `[` / `]` | previous / next tab |
| `{` / `}` | move the tab left / right |
| `Ctrl-c` | close the tab (quits on the last one) |

- `tt` opens the new tab next to the current one, in the same directory, with the cursor on the same file and the same sort and line mode.
- At most 9 tabs can be open.
- Each tab has its own selection, but the yank is shared by all tabs: `y` in one tab, switch with `2`, `p` there. One tab per directory is the easy way to copy between two directories.
- `y ~/notes ~/projects` (or `yazi ...`) opens one tab per directory, up to 9.
- Tabs aren't saved when you quit; the next start opens one tab.

## Finding files and text

### Overview

| Key | Looks at | Where | Result |
| --- | --- | --- | --- |
| `/` / `?` | file names | current directory | moves the cursor to the next / previous match |
| `f` | file names | current directory | hides the files that don't match |
| `s` | file names (fd) | current directory and all subdirectories | list of matching files |
| `S` | file contents (ripgrep) | current directory and all subdirectories | list of files that contain the text |
| `z` | file and directory paths (fzf) | current directory and all subdirectories | jumps to the file you pick |

`s`, `S` and `z` need `fd`, `ripgrep` and `fzf`; all three are in the `Brewfile`.

### Names in the current directory

| Key | Action |
| --- | --- |
| `/` / `?` | find next / previous file by name |
| `n` / `N` | next / previous match |
| `f` | filter the files by name; `Esc` removes the filter |
| `.` | show or hide hidden files |

More about `S`, `z` and seeing the matching lines: [Search details](#search-details).

## Working with files

### Selection

| Key | Action |
| --- | --- |
| `Space` | select or unselect the file and move down |
| `Ctrl-a` | select all files in the current directory |
| `Ctrl-r` | invert the selection in the current directory |
| `v` | visual mode (select a range) |
| `V` | visual mode that unselects |
| `Esc` | leave visual mode or clear the selection |

- Across directories: each tab keeps one list of selected files, stored as full paths, and leaving a directory doesn't clear it. Select files in directory A, go to directory B, select more, then press `y` once to copy all of them. The status bar shows how many files are selected. A directory and a file inside it can't be selected at the same time.
- In search results: the results of `s`, `S` and `z` work like a directory, so `Space`, `Ctrl-a`, `Ctrl-r` and `v` work there too. In `z`, `Tab` marks several files inside fzf, and they come back selected in yazi.
- `Esc` clears in this order: find, visual mode, filter, selection, and last the search results. So the first `Esc` in search results clears the selection. To keep it, yank with `y` before pressing `Esc`, or leave the results with `h`.
- Ranger keeps marks per directory and collects files from several directories with `ya` (add to the copy list). In yazi the selection itself already spans directories.

### Operations

| Key | Action |
| --- | --- |
| `y` / `x` | copy (yank) / cut |
| `p` / `P` | paste / paste and overwrite |
| `Y` or `X` | cancel the yank |
| `-` / `_` | symlink with absolute / relative path |
| `d` / `D` | move to trash / delete permanently |
| `a` | create a file; end the name with `/` to create a directory |
| `C` | compress the selected files, or the file under the cursor, into an archive (*this repo*) |

To copy several files: select them (in one or several directories), `y`, go to the target directory, `p`. The yank stays active while you move between directories, so you can paste the same files in more than one place.

To compress files: select them (or put the cursor on one file or folder) and press `C`. A prompt asks for the archive name; it starts as the name of the file under the cursor, or of the current directory when files are selected, plus `.zip`. Press `Enter` to create the archive in the current directory.

- `C` runs the `ouch.yazi` plugin, which uses the `ouch` tool (in the `Brewfile`).
- The format comes from the extension you type: `.zip`, `.tar.gz`, `.tar.zst`, `.7z` and others.
- Each file or folder is stored under its own name, without its parent folders, so selected files from different directories end up side by side in the archive.
- If the archive already exists, the prompt asks before overwriting it.
- `.DS_Store` files are included.
- To extract an archive, press `o` on it: it's extracted into the current directory. `O` shows the other choices. Extracting and the archive preview use yazi's built-in support, which needs `7zz` (`sevenzip` in the `Brewfile`).

To add files to an existing zip archive instead of overwriting it, and to leave out `.DS_Store` files, use the script `zip-here` from the shell (or from yazi's `;` prompt): `zip-here archive.zip file1 folder2`.

### Renaming

| Key | Action |
| --- | --- |
| `r` | rename; the cursor is placed before the extension |
| `r` with several files selected | open all the names in `$EDITOR` for bulk renaming |

In the rename input, the vim keys work: `I` start of the name, `A` end of the name, `Esc` normal mode, `w`/`b`/`e` move by word.

### File details

The field shown next to each name is the line mode. Only one field is shown at a time, and the same field is shown for files and folders. To show two fields, see [Show two fields next to each name](#show-two-fields-next-to-each-name).

| Key | Shows | For a folder |
| --- | --- | --- |
| `ms` | size | the total size if yazi has calculated it, otherwise the number of items (only for folders yazi has opened) |
| `mm` | modified time | same as for files |
| `mb` | birth (creation) time | same as for files |
| `mp` | permissions | same as for files |
| `mo` | owner:group | same as for files |
| `mn` | nothing (the default) | |

### Sorting

`,` + a lowercase letter sorts ascending, and `,` + the uppercase letter sorts descending.

| Keys | Sort by |
| --- | --- |
| `,a` / `,A` | name, alphabetical |
| `,n` / `,N` | name, natural (`file2` before `file10`) |
| `,m` / `,M` | modified time: `,m` oldest first, `,M` newest first |
| `,b` / `,B` | birth time |
| `,s` / `,S` | size: `,s` smallest first, `,S` largest first |
| `,e` / `,E` | extension |
| `,r` | random |

- Sorting by modified time, birth time or size also switches the line mode to that field.
- The total size of folders is calculated only while the sort is by size. With any other sort, a folder shows its number of items.
- Folders always come before files, unless `sort_dir_first` is turned off (see [Default view and sort](#default-view-and-sort)).

### Copy paths

| Key | Copies |
| --- | --- |
| `cc` | full path of the file under the cursor |
| `cd` | full path of the current directory |
| `cr` | path of the file relative to the git repository root, for example `docs/yazi.md` (*this repo*) |
| `cR` | path of the current directory relative to the git repository root, `.` at the root (*this repo*) |
| `cf` | file name |
| `cn` | file name without extension |

- With several files selected, each key copies one path per line.
- `cr` and `cR` come from the repo's own plugin `copy-relative` (see [Configuration in this repo](#configuration-in-this-repo)). Outside a git repository they copy the path from home, for example `~/Downloads/x.pdf`. A path reached through a symlink to another repository (such as `~/.config/yazi`) is also copied from home.
- On Linux, copying needs a clipboard tool: `wl-clipboard` on Wayland, or `xclip` or `xsel` on X11.

### Open and preview

| Key | Action |
| --- | --- |
| `o` or `Enter` | open |
| `O` | choose the program to open with |
| `J` / `K` | scroll the preview |
| `Tab` | file info (spot) |

`Tab` opens the spot window, a box with details about the file under the cursor (type, size, dates, permissions). Keys in the spot window:

| Key | Action |
| --- | --- |
| `j` / `k` | move between the lines of the details |
| `h` / `l` | show the previous / next file without closing the window |
| `cc` | copy the selected line |
| `Esc`, `Tab` or `Ctrl-c` | close the window |

When you type a path (for example after `g Space`), `Tab` accepts the selected completion.

### Previews

Yazi previews text and code itself. For other files it runs external tools, all in the `Brewfile`: `poppler` (PDF), `ffmpeg` (video), `imagemagick` (HEIC, JPEG XL, fonts), `resvg` (SVG), `jq` (JSON) and `sevenzip` (archive contents). `ya env` lists which ones yazi finds.

How images look depends on the terminal:

- Ghostty, kitty, WezTerm and iTerm2 show real images.
- macOS Terminal.app can't show images. With `chafa` installed, yazi draws them with text characters instead; without it, image, PDF and video previews stay empty.

### Column layout

The three columns are the parent directory (left), the current directory (middle) and the preview (right). Setup: [Column widths](#column-widths).

| Key | Action |
| --- | --- |
| `T` | cycle layouts: default, wide preview, no preview, no parent (*this repo*) |
| `\p` | show or hide the preview (*this repo*) |
| `\P` | maximize or restore the preview (*this repo*) |
| `\h` | show or hide the parent column (*this repo*) |
| `\c` | maximize or restore the current column (*this repo*) |
| `\r` | back to the default widths (*this repo*) |

## Shell and quitting

| Key | Action |
| --- | --- |
| `;` | run a shell command in the background |
| `:` | run a shell command in the terminal and return when it ends |
| `w` | task manager (copy and delete jobs) |
| `q` | quit |
| `Q` | quit without writing the cwd file |
| `Ctrl-z` | suspend yazi and go to the shell it was started from; `fg` brings it back |

A shell command runs a normal terminal command without quitting yazi. Press `;` or `:`, type the command and press `Enter`; `Esc` cancels. The command runs with `sh -c` in the current directory.

| Key | What happens | Use it for |
| --- | --- | --- |
| `;` | runs in the background; yazi stays on screen and the output isn't shown | commands that only do something: `mkdir -p a/b`, `touch x.md`, `open -a Preview %s` |
| `:` | yazi steps aside, the command gets the whole terminal, and yazi comes back when it ends | commands you need to see or type into: `git log`, `rg -n 'text' \| less`, `nvim`, `htop` |

With `;` errors aren't shown either: if nothing seems to happen, run the same command with `:`.

Placeholders in the command are replaced with paths in quotes:

| Placeholder | Becomes |
| --- | --- |
| `%s` | the selected files, or the file under the cursor if nothing is selected |
| `%s1` | the first of them |
| `%h` | the file under the cursor |
| `%d` | the directory of each selected file |
| `%y` | the yanked files (`y` or `x`); experimental in yazi 26.9 |
| `%%` | a literal `%` |

| Example | What it does |
| --- | --- |
| `; open %s` | open the selected files in their default apps (macOS; on Linux use `xdg-open`) |
| `: wc -l %s` | count the lines in each selected file and show the result |
| `: git diff %h \| less` | show the git changes of the file under the cursor |
| `: zsh` | open a shell in the current directory; `exit` returns to yazi |

## Setup

### Cd to directory on exit

Start yazi with `y` (a shell function in [`shell/shared/helpers.sh`](../shell/shared/helpers.sh)), and `q` leaves the shell in the last directory. `Q` quits without changing the directory.

### Folder shortcuts without a plugin

For a few permanent places, bind `g` + key in `yazi/keymap.toml`, like ranger's `gX`. Use the `[[mgr.prepend_keymap]]` form that the file already uses (mixing it with a `[mgr]` table in the same file is invalid TOML), and pick keys that yazi doesn't use already (`gc`, `gd`, `gh`, `gt` and `gf` are taken):

```toml
[[mgr.prepend_keymap]]
on = [ "g", "p" ]
run = "cd ~/projects"
desc = "Go to projects"

[[mgr.prepend_keymap]]
on = [ "g", "n" ]
run = "cd ~/notes"
desc = "Go to notes"
```

Inside yazi, press the keys one after the other (`g`, then `p`). The help menu (`~` or `F1`) lists them with their `desc`. Paths here are in git, so keep them to folders that exist on every computer; personal places are better as [bookmarks](#bookmarks).

### Show two fields next to each name

Add a custom line mode in `yazi/init.lua`. It reuses the built-in `size` and `mtime` line modes:

```lua
function Linemode:size_mtime()
	return self:size() .. "  " .. self:mtime()
end
```

Then bind a key to it in `keymap.toml`:

```toml
[[mgr.prepend_keymap]]
on = [ "m", "a" ]
run = "linemode size_mtime"
desc = "Linemode: size and modified time"
```

### Default view and sort

The view and sort that yazi starts with go in `yazi.toml` under `[mgr]`. There is no `yazi.toml` in `yazi/` yet, so yazi uses the defaults shown here:

```toml
[mgr]
sort_by        = "alphabetical"  # natural, mtime, btime, size, extension, random
sort_reverse   = false
sort_dir_first = true            # folders before files
sort_sensitive = false           # true: uppercase and lowercase are sorted apart
linemode       = "none"          # size, mtime, btime, permissions, owner, or a custom one
```

### Column widths

The widths are set with `ratio` in `yazi.toml` under `[mgr]`. The numbers are relative widths of the parent, current and preview columns; the default `[1, 4, 3]` gives them 1/8, 4/8 and 3/8 of the screen. A `0` hides a column, and at least one number must be above zero.

```toml
[mgr]
ratio = [ 1, 4, 3 ]
```

| `ratio` | Result |
| --- | --- |
| `[1, 3, 4]` | wider preview |
| `[2, 4, 2]` | wider parent column |
| `[0, 1, 1]` | no parent column |
| `[1, 4, 0]` | no preview |

To change the widths while yazi runs, two plugins are bound in `keymap.toml`:

- `toggle-pane` (official, installed with `ya pkg add yazi-rs/plugins:toggle-pane`): hides or maximizes one column, and pressing the key again brings it back. Its commands are `min-parent`, `min-current`, `min-preview` (hide), `max-parent`, `max-current`, `max-preview` (maximize) and `reset`, run as `plugin toggle-pane min-preview`. Docs: [toggle-pane.yazi](https://github.com/yazi-rs/plugins/tree/main/toggle-pane.yazi).
- `cycle-layout` (the repo's own, `yazi/plugins/cycle-layout.yazi/main.lua`): `T` moves to the next layout in a list and shows its name. The first layout is the `ratio` yazi started with. To change the list, edit `LAYOUTS` at the top of `main.lua`.

### Configuration in this repo

Tested with yazi 26.9.1 from Homebrew; toggle-pane needs 26.8.15 or newer. `~/.config/yazi` (or `$YAZI_CONFIG_HOME`, or `$XDG_CONFIG_HOME/yazi`) is a symlink to the repo's `yazi/` folder, so yazi reads and writes the files in the repo.

| File in `yazi/` | What it holds | In git |
| --- | --- | --- |
| `keymap.toml` | custom keys: bookmarks (`u` + key), column layout (`T`, `\` + key), relative paths (`cr`, `cR`), compress (`C`) | yes |
| `init.lua` | plugin setup: yamb (bookmark file in the config folder) and zoxide (remember the folders visited in yazi, for `Z`) | yes |
| `package.toml` | installed plugins (yamb, toggle-pane, ouch) and flavors (flexoki-dark) with pinned versions, written by `ya pkg add` | yes |
| `theme.toml` | picks the `flexoki-dark` flavor | yes |
| `bookmark` | the bookmarks, one per line: tag, path, key, separated by tabs | no (per computer) |
| `plugins/` | plugin code, downloaded by `ya pkg` | no |
| `plugins/cycle-layout.yazi/` | the repo's own plugin for `T` | yes |
| `plugins/copy-relative.yazi/` | the repo's own plugin for `cr` and `cR` | yes |
| `flavors/` | flavor (color theme) code, downloaded by `ya pkg` | no |

- The ignored paths are listed in `.gitignore`.
- The `y` shell function is in `shell/shared/helpers.sh`, and `zshrc` loads it.
- The script `zip-here` is in `bin/`. `install.sh` links the scripts in `bin/` into `~/.local/bin`, which is on `PATH`.
- On a new computer, `install.sh` creates the config symlink and runs `ya pkg install`, which downloads the plugins and flavors listed in `package.toml`. To update them, run `ya pkg upgrade` and commit the new pins in `package.toml`.
- The tools yazi uses are in the `Brewfile`: `fzf`, `fd`, `ripgrep`, `zoxide`, `ouch`, `sevenzip`, and the preview tools (see [Previews](#previews)).
- `scripts/test_yazi_config.py` starts the real yazi with this config in a pseudo-terminal and presses keys: `c r` / `c R`, `T`, `\ p`, bookmarks saved where `ug` reads them, `C`, and the cwd file `y` uses. It also fails when a plugin logs an error, which yazi otherwise only writes to its log. Run it with `uv run poe test` after updating yazi or the plugins; it is skipped when yazi isn't installed.
- All keys that aren't in `keymap.toml` are yazi's defaults. The full list is in `yazi-config/preset/keymap-default.toml` in the yazi source, or press `~` (or `F1`) inside yazi.

## Search details

### Search file contents with ripgrep

Press `S`, type the text, and press `Enter`.

- Yazi runs `rg --files-with-matches --smart-case` in the current directory and its subdirectories.
- The result is a list of the files that contain the text. It doesn't show the matching lines; open a file with `o` to see them.
- The text is a regular expression, so `foo.*bar` matches `foo` followed later by `bar` on the same line. Escape special characters such as `.` or `(` with `\`.
- Smart case: an all-lowercase pattern ignores case, and a pattern with any uppercase letter matches case exactly.
- Files listed in `.gitignore` are skipped. Hidden files are searched only while they are shown (`.`).
- The result list works like a directory: select files, yank, delete or rename them. `Esc` leaves the result list (if files are selected, the first `Esc` clears the selection; see [Selection](#selection)), and `Ctrl-s` stops a search that is still running.
- `s` works the same way for file names, using fd.

To pass extra ripgrep options, add a key in `keymap.toml`. For example, to search only Markdown files:

```toml
[[mgr.prepend_keymap]]
on = [ "g", "S" ]
run = "search --via=rg --args='-t md'"
desc = "Search Markdown file contents"
```

### Pick files with fzf

Press `z`. fzf lists all files and directories under the current directory, and you type part of a path to narrow the list.

- Picking a directory goes into it; picking a file moves the cursor to it.
- `Tab` in fzf marks several files; after `Enter` they are selected in yazi, ready to yank, move or delete.
- fzf search syntax: a space between words means all words must match, `'word` matches exactly, `^word` at the start, `word$` at the end, `!word` excludes, and `a | b` matches either.

`z` searches paths only. It doesn't look inside files.

### See the matching lines

Yazi's `S` lists files only. To see the lines that match, run ripgrep from yazi's shell prompt: press `:` and type `rg -n 'text' | less`. The output opens in `less`, and `q` returns to yazi.

## Troubleshooting

- **What yazi sees:** `ya env` prints the config files it reads, the detected terminal, which preview tools and clipboard commands it finds, and its version. Run it in a terminal; it needs one.
- **A plugin key does nothing, or `q` asks "There are unfinished tasks, quit anyway?":** a plugin failed. Failed plugin runs stay in the task list (`w` shows them), so quitting asks first. Plugin errors are written to the log: start yazi with `YAZI_LOG=debug yazi`, repeat the key, and read `~/.local/state/yazi/yazi.log`. After a yazi upgrade, `uv run poe test` checks the repo's plugins.
- **`Z` shows nothing:** zoxide only knows folders you visited in yazi (or in a shell with `zoxide init`). Browse a few folders first.
- **No image previews:** see [Previews](#previews); in Terminal.app, install `chafa`.
- **Bookmarks from yazi aren't seen by `ug` (or the other way round):** both use the `bookmark` file in yazi's config folder. Check that `YAZI_CONFIG_HOME` or `XDG_CONFIG_HOME` are the same in the shell and in yazi.

## Ideas

Not set up yet:

- A plugin that combines ripgrep and fzf, showing matching lines with a preview. Candidates are listed in [awesome-yazi](https://github.com/AnirudhG07/awesome-yazi).
- `g` + key shortcuts for a few fixed places (see [Folder shortcuts without a plugin](#folder-shortcuts-without-a-plugin)).
- `zoxide init zsh` in the shell, so `Z` in yazi (and `z` in the shell) also know the folders visited with `cd`. It costs a few milliseconds per shell start; cache its output instead of running `eval "$(zoxide init zsh)"` each time.
