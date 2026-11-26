# Command help in the terminal: tools and patterns

Research from 2026-11-26 on how developers keep their most used commands at hand in the terminal, and what this repo uses. The repo's own tool is `h` (see the [cheat sheet](cheatsheet.md) and the [runbook](runbook.md#shell-commands-and-aliases)).

## What this repo uses

- `h` searches [cheatsheet.md](cheatsheet.md) with fzf. Enter puts the chosen command on the prompt, so you can edit it before running it. Key presses (sections whose name ends with "keys") are only shown.
- Ctrl+G opens the same search from the prompt. The text you already typed becomes the search text, and the chosen command replaces it. This follows navi's widget (see below). Ctrl+G used to clear the line (`send-break`); Ctrl+C does the same.
- The cheat sheet is a markdown table, so it can be read on GitHub and needs no extra tool.

## 1. Personal cheat sheets searched with fzf

- [navi](https://github.com/denisidoro/navi) is the best-known tool of this type. It uses fzf, and it can run as a command or as a shell widget, like Ctrl+R. The widget is bound to Ctrl+G by default, and the commands it picks go into the shell history and can be edited before running. Cheat sheets use navi's own `.cheat` format, and `navi repo browse` adds community cheat sheets. ([docs](https://docs.rs/crate/navi/latest))
- [pet](https://github.com/knqyf263/pet) is a snippet manager. Snippets can have placeholders such as `<subject=world>`, where the part after `=` is the default, and pet asks for each value when you pick the snippet. It uses fzf (or peco) to pick, set with `selectcmd` in its config.
- Both ask you for the values of placeholders. `h` leaves placeholders such as `<package>` in the command for you to edit.

## 2. Short examples for any command, written by the community

- [tldr pages](https://hackaday.com/2024/12/14/tldr-pages-keeps-it-short-wherever-you-need-it) are short, example-first pages for common commands. [tealdeer](https://best-of-web.builder.io/library/dbrgn/tealdeer) is a fast Rust client that keeps a local copy, so it works offline: `brew install tealdeer`, then `tldr tar`.
- cheat.sh covers commands and many programming languages in more detail, and needs only curl: `curl cht.sh/tar`. It sends each query to an outside server. ([comparison](https://dev.to/randaz/the-ultimate-cheat-sheet-cli-man-pages-tldr-and-cheatsh-19bc))
- These cover commands that you don't use often enough to add to your own cheat sheet.

## 3. Short command names and name clashes

- One- and two-letter names for daily commands are common: `z` (zoxide), `y` (yazi), `g` (git), `k` (kubectl), `d` (docker).
- To avoid clashing with system commands, some people [start personal scripts with a comma](https://rhodesmill.org/brandon/2009/commands-with-comma), like `,copypath`. Typing `,` and pressing Tab then lists all of them. ([Hacker News discussion, 2026](https://hn.nuxt.dev/item/46890814))
- `h` and `ug` don't clash with any command on this machine today.

## 4. Help that comes to you while you work

- zsh-you-should-use, an oh-my-zsh plugin, reminds you of an alias when you type the full command it replaces.
- yazi has a built-in help menu (`~` or F1) that lists every key, including the custom keys from `yazi/keymap.toml` with their `desc`.
- `uv run poe --help` and `make help` list this repo's tasks.

## 5. Searching history and jumping to folders

- atuin or fzf's Ctrl+R search the shell history, which often replaces a cheat sheet for commands you've typed before.
- zoxide (`z proj`) learns which folders you visit most and jumps by part of the name. It works alongside `ug` bookmarks.

## Options not taken yet

- Install tealdeer for commands not in the cheat sheet.
- Add zsh-you-should-use to the oh-my-zsh plugins in `shell/zsh/core.zsh`.
- Switch to navi if placeholders that ask for values become important. That means moving `cheatsheet.md` to navi's `.cheat` format, which isn't a markdown table.
