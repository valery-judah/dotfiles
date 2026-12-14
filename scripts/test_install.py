"""Tests for install.sh. Each test runs a copy of the repo against an empty home folder, with
fake git, brew and other tools, so nothing is downloaded and nothing outside tmp_path changes.
A copy, because the links step also links the repo's own .backups."""

import os
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT_DIR = Path(__file__).resolve().parent.parent
# A new Mac runs install.sh with its /bin/bash 3.2; Linux has a newer bash there.
BASH = "/bin/bash"
CLONES = {
    "ohmyzsh/ohmyzsh": ".oh-my-zsh",
    "romkatv/powerlevel10k": ".oh-my-zsh/custom/themes/powerlevel10k",
    "zsh-users/zsh-completions": ".oh-my-zsh/custom/plugins/zsh-completions",
    "zsh-users/zsh-autosuggestions": ".oh-my-zsh/custom/plugins/zsh-autosuggestions",
    "zsh-users/zsh-syntax-highlighting": ".oh-my-zsh/custom/plugins/zsh-syntax-highlighting",
    "zsh-users/zsh-history-substring-search": (
        ".oh-my-zsh/custom/plugins/zsh-history-substring-search"
    ),
    "Aloxaf/fzf-tab": ".oh-my-zsh/custom/plugins/fzf-tab",
}

FAKE_GIT = """#!/bin/sh
printf '%s\\n' "$*" >> "$FAKE_LOG"
case "$1" in
  --version) echo "git version 9.9.9" ;;
  clone) for dir in "$@"; do :; done; mkdir -p "$dir/.git" ;;
  -C) if [ "$3" = rev-parse ]; then echo 0123abcd; fi ;;
esac
"""

FAKE_BREW = """#!/bin/sh
printf 'brew %s\\n' "$*" >> "$FAKE_LOG"
case "$1" in
  --version) echo "Homebrew 9.9.9" ;;
  --prefix) echo "$HOME/brew-prefix" ;;
esac
"""

# What the zsh step's clones and fzf --zsh would define, as far as the check looks.
FAKE_OH_MY_ZSH = """omz() {}
p10k() {}
_zsh_autosuggest_start() {}
typeset -g ZSH_HIGHLIGHT_VERSION=0.8.0
zle -N fzf-tab-complete
zle -N history-substring-search-up
zle -N history-substring-search-down
autoload -Uz compinit && compinit -u -d "$ZSH_COMPDUMP"
"""
FAKE_FZF = """#!/bin/sh
case "$1" in
  --version) echo "0.99.0" ;;
  --zsh) cat <<'EOF'
for w in fzf-history-widget fzf-file-widget fzf-cd-widget; do zle -N $w; done
bindkey '^R' fzf-history-widget
bindkey '^T' fzf-file-widget
bindkey '\\ec' fzf-cd-widget
EOF
  ;;
esac
"""
FAKE_ZOXIDE = """#!/bin/sh
echo 'z() {}; zi() {}; __zoxide_hook() {}; chpwd_functions+=(__zoxide_hook)'
"""


@pytest.fixture
def repo(tmp_path: Path) -> Path:
    copy = tmp_path / "dotfiles"
    copy.mkdir()
    for name in ("install.sh", "zshenv", "zshrc", "zprofile", "p10k.zsh", "Brewfile"):
        shutil.copy2(ROOT_DIR / name, copy / name)
    for name in ("install", "shell", "bin", "docs"):
        shutil.copytree(ROOT_DIR / name, copy / name)
    # yazi's config without the installed plugins and flavor
    shutil.copytree(
        ROOT_DIR / "yazi", copy / "yazi", ignore=shutil.ignore_patterns("plugins", "flavors")
    )
    return copy


@pytest.fixture
def home(tmp_path: Path) -> Path:
    home_dir = tmp_path / "home"
    (home_dir / ".local" / "bin").mkdir(parents=True)
    return home_dir


def _fake_tool(home: Path, name: str, script: str) -> None:
    # In ~/.local/bin, which the shell config puts first on PATH, ahead of any real one.
    tool = home / ".local" / "bin" / name
    tool.write_text(script, encoding="utf-8")
    tool.chmod(0o755)


def _env(home: Path) -> dict[str, str]:
    env = os.environ.copy()
    for name in list(env):
        if name.startswith(("XDG_", "DOTFILES_", "ZSH", "YAZI_", "HOMEBREW_")) or name in (
            "FPATH",
            "ZDOTDIR",
        ):
            del env[name]
    env["HOME"] = str(home)
    env["TERM_PROGRAM"] = ""
    env["FAKE_LOG"] = str(home / "fake.log")
    # Keep the real Homebrew out: homebrew.sh only looks for it when this isn't set.
    env["HOMEBREW_PREFIX"] = str(home / "no-homebrew")
    env["PATH"] = f"{home / '.local' / 'bin'}:/usr/bin:/bin:/usr/sbin:/sbin"
    return env


def _install(repo: Path, home: Path, *args: str, **env: str) -> subprocess.CompletedProcess:
    # No stdin: install.sh asks questions only in a terminal.
    return subprocess.run(
        [BASH, str(repo / "install.sh"), *args],
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        env={**_env(home), **env},
    )


def _log(home: Path) -> list[str]:
    log = home / "fake.log"
    return log.read_text(encoding="utf-8").splitlines() if log.exists() else []


def test_zsh_and_links_steps_set_up_an_empty_home(repo, home):
    _fake_tool(home, "git", FAKE_GIT)

    result = _install(repo, home, "zsh", "links")

    assert result.returncode == 0, result.stdout + result.stderr
    clones = [line.split() for line in _log(home) if line.startswith("clone")]
    assert [(words[3], words[4]) for words in clones] == [
        (f"https://github.com/{repo_name}.git", str(home / folder))
        for repo_name, folder in CLONES.items()
    ]
    links = {
        home / ".zshenv": repo / "zshenv",
        home / ".zshrc": repo / "zshrc",
        home / ".zprofile": repo / "zprofile",
        home / ".p10k.zsh": repo / "p10k.zsh",
        home / ".config" / "yazi": repo / "yazi",
        home / ".local" / "bin" / "copypath": repo / "bin" / "copypath",
        home / ".local" / "bin" / "zip-here": repo / "bin" / "zip-here",
        repo / ".backups": home / ".backups" / "dotfiles",
    }
    for link, target in links.items():
        assert link.is_symlink() and os.readlink(link) == str(target), link
    assert "Open a new terminal" in result.stdout


def test_running_again_changes_nothing(repo, home):
    _fake_tool(home, "git", FAKE_GIT)
    _install(repo, home, "zsh", "links")
    calls_before = len(_log(home))

    result = _install(repo, home, "zsh", "links")

    assert result.returncode == 0, result.stdout + result.stderr
    assert _log(home)[calls_before:] == ["--version"]
    assert "oh-my-zsh, powerlevel10k and the plugins are installed" in result.stdout
    assert "links are in place" in result.stdout
    assert not list(home.glob(".dotfiles_backup_*"))
    assert "Open a new terminal" not in result.stdout


def test_links_step_moves_an_existing_file_aside(repo, home):
    (home / ".zshrc").write_text("# my old zshrc\n", encoding="utf-8")

    result = _install(repo, home, "links")

    assert result.returncode == 0, result.stdout + result.stderr
    assert os.readlink(home / ".zshrc") == str(repo / "zshrc")
    (backup,) = home.glob(".dotfiles_backup_*/.zshrc")
    assert backup.read_text(encoding="utf-8") == "# my old zshrc\n"


def test_update_pulls_git_clones_only(repo, home):
    _fake_tool(home, "git", FAKE_GIT)
    for folder in CLONES.values():
        (home / folder / ".git").mkdir(parents=True)
    # powerlevel10k from Homebrew: a link to a folder that isn't a clone of its own.
    theme = home / CLONES["romkatv/powerlevel10k"]
    shutil.rmtree(theme)
    (home / "brew-p10k").mkdir()
    theme.symlink_to(home / "brew-p10k")

    result = _install(repo, home, "--update", "zsh")

    assert result.returncode == 0, result.stdout + result.stderr
    pulled = [line.split()[1] for line in _log(home) if " pull " in line]
    assert pulled == [str(home / folder) for folder in CLONES.values() if home / folder != theme]
    assert "powerlevel10k: not a git clone" in result.stdout


def test_brew_step_without_homebrew_or_a_terminal_installs_nothing(repo, home):
    _fake_tool(home, "curl", '#!/bin/sh\necho "curl $*" >> "$FAKE_LOG"\n')

    result = _install(repo, home, "brew")

    assert result.returncode == 0, result.stdout + result.stderr
    assert "Homebrew isn't installed" in result.stdout
    assert _log(home) == []


def test_brew_step_installs_the_brewfile(repo, home):
    _fake_tool(home, "brew", FAKE_BREW)
    brewfile = f"--file={repo / 'Brewfile'}"

    _install(repo, home, "brew")
    assert _log(home) == [f"brew bundle install --no-upgrade {brewfile}"]

    (home / "fake.log").unlink()
    _install(repo, home, "--update", "brew")
    assert _log(home) == ["brew update", f"brew bundle install --upgrade {brewfile}"]


def test_check_reports_what_is_missing(repo, home):
    brewfile = home / "Brewfile"
    brewfile.write_text('brew "dotfiles-test-missing-tool"\n', encoding="utf-8")

    result = _install(repo, home, "--check", DOTFILES_BREWFILE=str(brewfile))

    assert result.returncode == 1
    assert "fail  not installed: ohmyzsh, powerlevel10k, zsh-completions" in result.stdout
    assert "fail  ~/.zshrc is missing: it should link to" in result.stdout
    assert "fail  a new shell doesn't load oh-my-zsh" in result.stdout
    assert "fail  a new shell doesn't find dotfiles-test-missing-tool" in result.stdout
    assert "problems: see the lines marked fail." in result.stdout


def test_check_passes_when_everything_is_set_up(repo, home):
    _fake_tool(home, "git", FAKE_GIT)
    _fake_tool(home, "brew", FAKE_BREW)
    _fake_tool(home, "fzf", FAKE_FZF)
    _fake_tool(home, "zoxide", FAKE_ZOXIDE)
    brewfile = home / "Brewfile"
    brewfile.write_text('brew "fzf"\nbrew "zoxide"\n', encoding="utf-8")
    assert _install(repo, home, "zsh", "links").returncode == 0
    (home / ".oh-my-zsh" / "oh-my-zsh.sh").write_text(FAKE_OH_MY_ZSH, encoding="utf-8")
    src = home / CLONES["zsh-users/zsh-completions"] / "src"
    src.mkdir()
    (src / "_fakecmd").write_text("#compdef fakecmd\n_message fake\n", encoding="utf-8")

    result = _install(repo, home, "--check", DOTFILES_BREWFILE=str(brewfile))

    assert result.returncode == 0, result.stdout + result.stderr
    lines = result.stdout.splitlines()
    for expected in (
        "ok    Homebrew 9.9.9",
        "ok    everything in ~/Brewfile is installed",
        "ok    oh-my-zsh, powerlevel10k and the zsh plugins are installed",
        "ok    all 8 links point into this repo",
        "ok    a new shell loads oh-my-zsh, powerlevel10k and the plugins",
        "ok    zsh-completions: 1 completion loaded",
        "ok    Up and Down search history for what you typed",
        "ok    fzf keys: Ctrl+R history, Ctrl+T files, Alt+C folders",
        "ok    zoxide: z and zi work, and cd adds folders to its list",
        "ok    a new shell finds the Brewfile's commands",
    ):
        assert f"  {expected}" in lines, (expected, result.stdout)
    assert "fail" not in result.stdout


def test_check_stops_a_new_shell_that_waits_for_an_answer(repo, home):
    # Like zsh's menu for new users, or compinit asking about insecure folders: the check
    # stops the shell after a while and shows what it printed, instead of waiting forever.
    (home / ".zshrc").write_text("print -n 'Continue? [y/n] '\nsleep 30\n", encoding="utf-8")

    result = _install(repo, home, "--check", DOTFILES_NEW_SHELL_SECONDS="2")

    assert result.returncode == 1
    assert "fail  a new zsh was still starting after 2 seconds" in result.stdout
    assert "          Continue? [y/n]" in result.stdout


def test_unknown_option_shows_the_usage(repo, home):
    result = _install(repo, home, "--frobnicate")

    assert result.returncode == 2
    assert "unknown option or step: --frobnicate" in result.stderr
    assert "Usage: ./install.sh" in result.stderr
