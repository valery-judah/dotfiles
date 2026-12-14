import os
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT_DIR = Path(__file__).resolve().parent.parent


def _shell_env(home_dir: Path) -> dict[str, str]:
    env = os.environ.copy()
    env["HOME"] = str(home_dir)
    env["TERM_PROGRAM"] = ""
    # Drop variables that point outside the fake HOME; CI runners set XDG_CONFIG_HOME. A shell
    # that runs the tests may export FPATH, which would hide completions the config misses.
    for name in (
        "DOTFILES_ROOT",
        "FPATH",
        "VSCODE_SHELL_INTEGRATION",
        "ZDOTDIR",
        "XDG_CONFIG_HOME",
        "XDG_STATE_HOME",
        "XDG_CACHE_HOME",
        "YAZI_CONFIG_HOME",
    ):
        env.pop(name, None)
    # Interactive shells load zoxide, whose cd hook writes to its database: keep it in HOME.
    env["_ZO_DATA_DIR"] = str(home_dir / ".zoxide")
    return env


def _install_fake_init_tool(
    bin_dir: Path, tool: str, init_args: str, function: str, calls_file: Path, name: str
) -> None:
    """A tool whose init command (`zoxide init zsh`, `fzf --zsh`) defines a function that says
    which copy of the tool made it. Each call is logged to calls_file."""
    bin_dir.mkdir()
    script = (
        "#!/bin/sh\n"
        'printf "%s\\n" "$*" >> "CALLS"\n'
        'if [ "$*" = "INIT_ARGS" ]; then\n'
        "  printf '%s\\n' 'FUNCTION() { print -r -- \"FUNCTION from NAME\"; }'\n"
        "fi\n"
    )
    for placeholder, value in (
        ("CALLS", str(calls_file)),
        ("INIT_ARGS", init_args),
        ("FUNCTION", function),
        ("NAME", name),
    ):
        script = script.replace(placeholder, value)
    (bin_dir / tool).write_text(script, encoding="utf-8")
    (bin_dir / tool).chmod(0o755)


def _install_fake_oh_my_zsh(home_dir: Path, script: str) -> None:
    """An oh-my-zsh.sh that core.zsh sources, made of just `script`."""
    omz_dir = home_dir / ".oh-my-zsh"
    omz_dir.mkdir(exist_ok=True)
    (omz_dir / "oh-my-zsh.sh").write_text(script, encoding="utf-8")


def _install_fake_yazi(bin_dir: Path, args_file: Path) -> None:
    (bin_dir / "yazi").write_text(
        (
            "#!/bin/sh\n"
            'args_file="$YAZI_ARGS_FILE"\n'
            'cwd_file=""\n'
            'for arg in "$@"; do\n'
            '  printf \'%s\\n\' "$arg" >> "$args_file"\n'
            '  case "$arg" in\n'
            "    --cwd-file=*) cwd_file=${arg#--cwd-file=} ;;\n"
            "  esac\n"
            "done\n"
            'if [ -n "$cwd_file" ] && [ -n "$YAZI_TARGET_CWD" ]; then\n'
            '  printf \'%s\\0\' "$YAZI_TARGET_CWD" > "$cwd_file"\n'
            "fi\n"
        ),
        encoding="utf-8",
    )
    (bin_dir / "yazi").chmod(0o755)


def test_zshrc_sources_modules_and_local_override(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    (tmp_path / ".zshrc.local").write_text(
        'export DOTFILES_TEST_MARKER="zsh-local"\n',
        encoding="utf-8",
    )

    result = subprocess.run(
        [
            "zsh",
            "-c",
            (
                'source "$HOME/.zshrc" && '
                "typeset -f mkcd >/dev/null && "
                "typeset -f y >/dev/null && "
                'print -r -- "$DOTFILES_ROOT" && '
                'print -r -- "$HISTFILE" && '
                'print -r -- "$DOTFILES_TEST_MARKER"'
            ),
        ],
        check=True,
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == [
        str(ROOT_DIR),
        str(tmp_path / ".local" / "state" / "zsh" / "history"),
        "zsh-local",
    ]


def test_zshrc_preserves_zsh_module_path(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")

    result = subprocess.run(
        [
            "zsh",
            "-c",
            (
                'source "$HOME/.zshrc" >/dev/null 2>&1; '
                "autoload -Uz compinit && "
                "zmodload zsh/parameter && "
                "print -r -- ok"
            ),
        ],
        check=True,
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == ["ok"]


def test_y_defaults_to_current_directory_and_updates_cwd_in_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    args_file = tmp_path / "yazi-args.txt"
    _install_fake_yazi(bin_dir, args_file)

    project_dir = tmp_path / "project"
    target_dir = project_dir / "subdir"
    target_dir.mkdir(parents=True)

    env = _shell_env(tmp_path)
    env["PATH"] = f"{bin_dir}:{env['PATH']}"
    env["YAZI_ARGS_FILE"] = str(args_file)
    env["YAZI_TARGET_CWD"] = str(target_dir)

    result = subprocess.run(
        [
            "zsh",
            "-c",
            (
                'source "$HOME/.zshrc" && '
                'export PATH="$HOME/bin:$PATH" && '
                "hash -r && "
                'cd "$HOME/project" && '
                "y && "
                'print -r -- "$PWD"'
            ),
        ],
        check=True,
        capture_output=True,
        text=True,
        env=env,
    )

    assert result.stdout.splitlines() == [str(target_dir)]
    assert args_file.read_text(encoding="utf-8").splitlines()[0] == "."


def test_bin_copypath_uses_pbcopy(tmp_path):
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    capture_file = tmp_path / "clipboard.txt"
    (bin_dir / "pbcopy").write_text(
        f'#!/bin/sh\ncat > "{capture_file}"\n',
        encoding="utf-8",
    )
    (bin_dir / "pbcopy").chmod(0o755)
    nested_dir = tmp_path / "project"
    nested_dir.mkdir()
    target_file = nested_dir / "notes.txt"
    target_file.write_text("sample\n", encoding="utf-8")

    env = os.environ.copy()
    env["PATH"] = f"{bin_dir}:{env['PATH']}"

    subprocess.run(
        ["sh", str(ROOT_DIR / "bin" / "copypath"), "./notes.txt"],
        check=True,
        capture_output=True,
        text=True,
        cwd=nested_dir,
        env=env,
    )

    assert capture_file.read_text(encoding="utf-8") == f"{target_file}\n"


def _install_fake_clipboard(bin_dir: Path, name: str, capture_file: Path) -> None:
    (bin_dir / name).write_text(f'#!/bin/sh\ncat > "{capture_file}"\n', encoding="utf-8")
    (bin_dir / name).chmod(0o755)


def test_bin_copypath_prefers_wl_copy_on_wayland(tmp_path):
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    wayland_capture = tmp_path / "wayland.txt"
    other_capture = tmp_path / "other.txt"
    _install_fake_clipboard(bin_dir, "wl-copy", wayland_capture)
    _install_fake_clipboard(bin_dir, "pbcopy", other_capture)
    _install_fake_clipboard(bin_dir, "xclip", other_capture)
    target_file = tmp_path / "notes.txt"
    target_file.write_text("sample\n", encoding="utf-8")

    env = os.environ.copy()
    env["PATH"] = f"{bin_dir}:{env['PATH']}"
    env["WAYLAND_DISPLAY"] = "wayland-0"

    subprocess.run(
        ["sh", str(ROOT_DIR / "bin" / "copypath"), "notes.txt"],
        check=True,
        capture_output=True,
        text=True,
        cwd=tmp_path,
        env=env,
    )

    assert wayland_capture.read_text(encoding="utf-8") == f"{target_file.resolve()}\n"
    assert not other_capture.exists()


def test_bin_copypath_fails_without_clipboard_tool(tmp_path):
    # A PATH with no clipboard tools at all; copypath only needs realpath besides builtins.
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    realpath = shutil.which("realpath")
    if realpath:
        (bin_dir / "realpath").symlink_to(realpath)
    (tmp_path / "notes.txt").write_text("sample\n", encoding="utf-8")

    result = subprocess.run(
        ["/bin/sh", str(ROOT_DIR / "bin" / "copypath"), "notes.txt"],
        capture_output=True,
        text=True,
        cwd=tmp_path,
        env={"PATH": str(bin_dir), "HOME": str(tmp_path)},
    )

    assert result.returncode != 0
    assert "no clipboard tool found" in result.stderr


def _write_yazi_bookmarks(home_dir: Path) -> tuple[Path, Path]:
    by_key_dir = home_dir / "experiments" / "phased"
    by_tag_dir = home_dir / "notes"
    by_key_dir.mkdir(parents=True)
    by_tag_dir.mkdir(parents=True)
    bookmark_file = home_dir / ".config" / "yazi" / "bookmark"
    bookmark_file.parent.mkdir(parents=True)
    bookmark_file.write_text(
        f"phased\t{by_key_dir}/\t1\nnotes\t{by_tag_dir}/\tn\n",
        encoding="utf-8",
    )
    return by_key_dir, by_tag_dir


def test_ug_jumps_to_yazi_bookmark_in_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    by_key_dir, by_tag_dir = _write_yazi_bookmarks(tmp_path)

    result = subprocess.run(
        [
            "zsh",
            "-c",
            (
                'source "$HOME/.zshrc"\n'
                "alias ug1\n"
                'eval ug1 && print -r -- "$PWD"\n'
                'ug notes && print -r -- "$PWD"\n'
                "ug missing || print -r -- failed\n"
            ),
        ],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == [
        "ug1='ug 1'",
        str(by_key_dir),
        str(by_tag_dir),
        "failed",
    ]


def test_ug_reload_picks_up_new_bookmarks_in_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    _write_yazi_bookmarks(tmp_path)
    new_dir = tmp_path / "sources"
    new_dir.mkdir()
    bookmark_file = tmp_path / ".config" / "yazi" / "bookmark"

    result = subprocess.run(
        [
            "zsh",
            "-c",
            (
                'source "$HOME/.zshrc"\n'
                f"printf 'sources\\t{new_dir}/\\ts\\n' >> '{bookmark_file}'\n"
                "ug --reload >/dev/null\n"
                "alias ugs\n"
            ),
        ],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == ["ugs='ug s'"]


def test_h_lists_cheat_sheet_rows_in_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")

    result = subprocess.run(
        ["zsh", "-c", 'source "$HOME/.zshrc"\nh --list\n'],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    lines = result.stdout.splitlines()
    assert any(line.startswith("shell      ug --reload ") for line in lines)
    assert any(line.startswith("yazi keys  u a ") for line in lines)
    assert any("2>&1 | grep real" in line for line in lines)
    assert not any(line.split()[1:2] in (["Command"], ["Key"], ["---"]) for line in lines)


def test_h_puts_chosen_command_on_the_prompt_in_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    # A fake fzf that picks the first row containing $FAKE_FZF_PICK.
    (bin_dir / "fzf").write_text(
        '#!/bin/sh\ngrep -F -- "$FAKE_FZF_PICK" | head -n 1\n', encoding="utf-8"
    )
    (bin_dir / "fzf").chmod(0o755)
    env = _shell_env(tmp_path)
    env["PATH"] = f"{bin_dir}:{env['PATH']}"

    def pick(text: str) -> str:
        env["FAKE_FZF_PICK"] = text
        result = subprocess.run(
            [
                "zsh",
                "-c",
                (
                    f'source "$HOME/.zshrc"\npath=("{bin_dir}" $path)\n'
                    'h\nread -z line && print -r -- "pushed: $line"\n'
                ),
            ],
            capture_output=True,
            text=True,
            env=env,
        )
        return result.stdout.strip()

    assert pick("Rebuild the ug") == "pushed: ug --reload"
    # Key presses are only shown; nothing goes on the prompt.
    assert pick("Add a bookmark").startswith("yazi keys  u a ")


def test_ctrl_g_opens_h_in_interactive_zsh(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")

    result = subprocess.run(
        ["zsh", "-i", "-c", 'bindkey "^G"; bindkey -M viins "^G"'],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == ['"^G" _h_widget', '"^G" _h_widget']


def _tool_env(home_dir: Path, path: str) -> dict[str, str]:
    env = _shell_env(home_dir)
    env["PATH"] = path
    # A set HOMEBREW_PREFIX stops homebrew.sh from putting the real tools first on PATH.
    env["HOMEBREW_PREFIX"] = str(home_dir / "no-homebrew")
    return env


@pytest.mark.parametrize(
    ("tool", "init_args", "function"),
    [("zoxide", "init zsh", "z"), ("fzf", "--zsh", "fzf_marker")],
)
def test_init_script_is_cached_and_rebuilt_when_the_tool_changes(
    tmp_path, tool, init_args, function
):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    calls_file = tmp_path / "calls.txt"
    for name in ("a", "b"):
        _install_fake_init_tool(
            tmp_path / f"tool-{name}", tool, init_args, function, calls_file, name
        )
    cache_file = tmp_path / ".cache" / "zsh" / f"{tool}-init.zsh"

    def run(tool_dir: Path) -> str:
        env = _tool_env(tmp_path, f"{tool_dir}:{os.environ['PATH']}")
        result = subprocess.run(
            ["zsh", "-i", "-c", function], capture_output=True, text=True, env=env
        )
        return result.stdout.strip()

    assert run(tmp_path / "tool-a") == f"{function} from a"
    assert run(tmp_path / "tool-a") == f"{function} from a"
    # The second shell sourced the cache instead of running the tool again.
    assert calls_file.read_text(encoding="utf-8").splitlines() == [init_args]
    stamp = cache_file.read_text(encoding="utf-8").splitlines()[0]
    assert stamp.startswith(f"# {tool} {init_args}: {tmp_path / 'tool-a' / tool} ")

    # A different binary (as after an upgrade) rebuilds the cache.
    assert run(tmp_path / "tool-b") == f"{function} from b"
    assert calls_file.read_text(encoding="utf-8").splitlines() == [init_args, init_args]


def test_shell_starts_without_zoxide_or_fzf(tmp_path):
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    env = _tool_env(tmp_path, "/usr/bin:/bin:/usr/sbin:/sbin")

    result = subprocess.run(
        ["zsh", "-i", "-c", "whence -w z zi; bindkey '^T'"],
        capture_output=True,
        text=True,
        env=env,
    )

    assert result.stdout.splitlines() == ["z: none", "zi: none", '"^T" transpose-chars']
    assert "zoxide" not in result.stderr
    assert "fzf" not in result.stderr


def test_fzf_falls_back_to_fzf_zsh_without_fzf_on_path(tmp_path):
    # fzf's own install script puts fzf in ~/.fzf and writes ~/.fzf.zsh, which adds it to PATH.
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    (tmp_path / ".fzf.zsh").write_text("fzf_from_dotfile() {}\n", encoding="utf-8")
    env = _tool_env(tmp_path, "/usr/bin:/bin:/usr/sbin:/sbin")

    result = subprocess.run(
        ["zsh", "-i", "-c", "whence -w fzf_from_dotfile"],
        capture_output=True,
        text=True,
        env=env,
    )

    assert result.stdout.splitlines() == ["fzf_from_dotfile: function"]


def test_zsh_completions_load_before_oh_my_zsh_runs_compinit(tmp_path):
    # oh-my-zsh runs compinit before it loads plugins, so zsh-completions only works when its
    # folder is on fpath before oh-my-zsh.sh runs.
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    src = tmp_path / ".oh-my-zsh" / "custom" / "plugins" / "zsh-completions" / "src"
    src.mkdir(parents=True)
    (src / "_fakecmd").write_text("#compdef fakecmd\n_message fake\n", encoding="utf-8")
    _install_fake_oh_my_zsh(
        tmp_path,
        'print -r -- "plugins: $plugins"\n'
        'autoload -Uz compinit && compinit -u -d "$ZSH_COMPDUMP"\n',
    )

    result = subprocess.run(
        ["zsh", "-i", "-c", "print -r -- ${_comps[fakecmd]}"],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    plugins_line, completion = result.stdout.splitlines()
    assert "zsh-completions" not in plugins_line.split()
    assert completion == "_fakecmd"


def test_up_and_down_search_history_for_what_was_typed(tmp_path):
    # zsh-history-substring-search only defines its widgets; core.zsh binds the arrow keys.
    (tmp_path / ".zshrc").symlink_to(ROOT_DIR / "zshrc")
    _install_fake_oh_my_zsh(
        tmp_path, "zle -N history-substring-search-up\nzle -N history-substring-search-down\n"
    )
    keys = "'^[[A' '^[OA' '^[[B' '^[OB'"

    result = subprocess.run(
        ["zsh", "-i", "-c", f"for k in {keys}; do bindkey $k; bindkey -M viins $k; done"],
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    widgets = [line.split()[1] for line in result.stdout.splitlines()]
    assert widgets == ["history-substring-search-up"] * 4 + ["history-substring-search-down"] * 4


def test_login_shell_puts_own_folders_then_homebrew_before_system_folders(tmp_path):
    # As in a login shell started from a shell that loaded Homebrew already (exec zsh -l, a
    # tmux window): macOS's /etc/zprofile has moved the system folders first again.
    (tmp_path / ".zprofile").symlink_to(ROOT_DIR / "zprofile")
    brew_bin = tmp_path / "brew" / "bin"
    local_bin = tmp_path / ".local" / "bin"
    brew_bin.mkdir(parents=True)
    local_bin.mkdir(parents=True)
    env = _shell_env(tmp_path)
    env["HOMEBREW_PREFIX"] = str(tmp_path / "brew")
    env["PATH"] = f"/usr/bin:/bin:{brew_bin}:{local_bin}"

    result = subprocess.run(
        ["zsh", "-l", "-c", "print -rl -- $path"],
        check=True,
        capture_output=True,
        text=True,
        env=env,
    )

    path = result.stdout.splitlines()
    assert path.index(str(local_bin)) < path.index(str(brew_bin)) < path.index("/usr/bin")


def test_zshenv_stops_the_global_compinit_on_ubuntu(tmp_path):
    # Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc does, unless ~/.zshenv sets
    # skip_global_compinit; oh-my-zsh runs it again. Other systems have nothing to stop.
    zshrc = "print -r -- compdef=${+functions[compdef]}\n"
    (tmp_path / ".zshrc").write_text(zshrc, encoding="utf-8")

    def global_compinit_runs() -> bool:
        result = subprocess.run(
            ["zsh", "-i", "-c", "true"],
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            env=_shell_env(tmp_path),
        )
        # compinit defines compdef, or stops at an insecure folder and says so on stderr
        return "compdef=1" in result.stdout or "compinit" in result.stderr

    if not global_compinit_runs():
        pytest.skip("this system's zsh doesn't run compinit before ~/.zshrc")
    (tmp_path / ".zshenv").symlink_to(ROOT_DIR / "zshenv")

    assert not global_compinit_runs()
