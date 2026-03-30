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
