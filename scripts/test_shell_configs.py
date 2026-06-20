import os
import subprocess
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent


def _shell_env(home_dir: Path) -> dict[str, str]:
    env = os.environ.copy()
    env["HOME"] = str(home_dir)
    env["TERM_PROGRAM"] = ""
    env.pop("DOTFILES_ROOT", None)
    env.pop("VSCODE_SHELL_INTEGRATION", None)
    env.pop("ZDOTDIR", None)
    return env


def _install_fake_yazi(bin_dir: Path, args_file: Path) -> None:
    (bin_dir / "yazi").write_text(
        (
            "#!/bin/sh\n"
            "args_file=\"$YAZI_ARGS_FILE\"\n"
            "cwd_file=\"\"\n"
            "for arg in \"$@\"; do\n"
            "  printf '%s\\n' \"$arg\" >> \"$args_file\"\n"
            "  case \"$arg\" in\n"
            "    --cwd-file=*) cwd_file=${arg#--cwd-file=} ;;\n"
            "  esac\n"
            "done\n"
            "if [ -n \"$cwd_file\" ] && [ -n \"$YAZI_TARGET_CWD\" ]; then\n"
            "  printf '%s\\0' \"$YAZI_TARGET_CWD\" > \"$cwd_file\"\n"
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


def test_bashrc_sources_modules_and_local_override(tmp_path):
    (tmp_path / ".bashrc").symlink_to(ROOT_DIR / "bashrc")
    (tmp_path / ".bashrc.local").write_text(
        'export DOTFILES_TEST_MARKER="bash-local"\n',
        encoding="utf-8",
    )

    result = subprocess.run(
        [
            "bash",
            "-c",
            (
                'source "$HOME/.bashrc" && '
                "declare -F mkcd >/dev/null && "
                "declare -F y >/dev/null && "
                'printf \'%s\\n\' "$DOTFILES_ROOT" "$HISTFILE" "$DOTFILES_TEST_MARKER"'
            ),
        ],
        check=True,
        capture_output=True,
        text=True,
        env=_shell_env(tmp_path),
    )

    assert result.stdout.splitlines() == [
        str(ROOT_DIR),
        str(tmp_path / ".local" / "state" / "bash" / "history"),
        "bash-local",
    ]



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
                'hash -r && '
                'cd "$HOME/project" && '
                'y && '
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
