# Ranger notes

Notes from using [ranger](https://github.com/ranger/ranger) before switching to yazi. Ranger isn't installed or configured by this repo; the file manager here is yazi (see the [yazi runbook](yazi.md)). These notes are kept for the key mapping and for the ideas that carried over.

References: [ranger on the ArchWiki](https://wiki.archlinux.org/title/ranger), [ranger wiki on GitHub](https://github.com/ranger/ranger/wiki), [How to use ranger, the command line file browser](https://luxagraf.net/src/how-use-ranger-command-line-file-browser) (useful settings and mapping shell scripts to short keys).

## Ranger to yazi

| Task | ranger | yazi |
| --- | --- | --- |
| Go back / forward | `H` / `L` | `H` / `L` |
| Find a file by name | `/text`, then `n` / `N` | `/text`, then `n` / `N` |
| Filter the list | `zf` + expression, `zf` + `Enter` to clear | `f`, `Esc` to clear |
| Sort | `o` + key | `,` + key |
| Rename | `cw`; `I` / `A` / `a` put the cursor at the start / end / before the extension | `r`; the cursor starts before the extension, and `I` / `A` work in the input |
| Copy files from several directories | `ya` / `da` add to the copy buffer | select in each directory, then `y` once: the selection spans directories |
| Visual selection | `V` | `v` |
| Places | `g` + key | `g` + key (`gh`, `gc`, `gd`), your own in `keymap.toml`, or bookmarks (`u` + key) |
| Cd to the last directory on exit | needs a shell wrapper (ranger issue #1554) | `y` |

## Searching

| Key | Action |
| --- | --- |
| `/text` | go to the next file whose name matches |
| `n` / `N` | next / previous match |
| `f` | find as you type (`:scout`) |
| `:search` | search, from the console |

## History

| Key | Action |
| --- | --- |
| `H` / `L` | go back / forward |
| `''` | go to the previous jump location |

## Sorting

`o` + a key sorts the list (`oX` in the help). Sorting can be fixed per folder in `rc.conf`, for example to keep a downloads folder newest first:

```text
setlocal path=~/Downloads sort ctime
```

To see the size of all directories: `vdcv`, or map a key that does the same:

```text
map dC chain mark_files all=True toggle=True; get_cumulative_size; mark_files all=True toggle=True
```

## Filters

To select only some files: set a filter (`zf` + expression), select everything in the result (`v`), and turn the filter off again (`zf` + `Enter`).

The filter stack works the same way, with more control:

| Key | Action |
| --- | --- |
| `.d` | show only directories |
| `.f` | show only files |
| `.n` | filter by name (`:filter_stack add name .py$`) |
| `.c` | clear the filters |

`:filter .py$` (bound to `zf`) is the older single filter.

## Tagging and marking

| Key | Action |
| --- | --- |
| `t` | tag the file with `*` |
| `"` + symbol | tag the file with any symbol |
| `v` | mark (or unmark) all files |
| `uv` | unmark all files |
| `4 Space` | mark the next 4 files |
| `V` | visual mode; `uV` unmarks the same way |

## Renaming

Highlight a file and press `cw`, like changing a word in vim. The console opens with `:rename`; type the new name and press `Enter`. `%s` stands for the current name, so `:rename %s.txt` adds an extension. `I` and `A` open the same console with the cursor at the start or the end of the name, and `a` before the extension.

## Ideas that weren't set up in ranger

- Short keys for `:travel`, `:shell vim`, zip and unzip (yazi: `C` compresses, `o` extracts).
- `map pf console touch%space` and a similar key for `mkdir` (yazi: `a` creates a file, or a directory when the name ends with `/`).
- `:r` for `:rename` and `:t` for `:terminal`.
- Navigate as you type, like nnn ([ranger issue #1429](https://github.com/ranger/ranger/issues/1429)).
- Cd to the last directory on exit ([ranger issue #1554](https://github.com/ranger/ranger/issues/1554), [cd into a folder and start a shell](https://unix.stackexchange.com/questions/342064/ranger-cd-into-a-folder-and-invoke-shell)); in this repo, `y` does it for yazi.
