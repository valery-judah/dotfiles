"""Drive the real yazi with this repo's config in a pseudo-terminal.

Each test copies yazi/ into a temporary config folder, starts yazi in a pty with a fake HOME,
presses keys and checks the result: the repo's own plugins (copy-relative, cycle-layout), the
bookmark file that `ug` reads, the cwd file that `y` reads, zoxide, and compressing with ouch.
Fake clipboard commands capture what yazi copies, so the real clipboard is never touched.
Skipped when yazi or pyte isn't installed.
"""

import fcntl
import os
import pty
import select
import shutil
import signal
import struct
import subprocess
import termios
import time
from collections.abc import Callable
from pathlib import Path

import pytest

pyte = pytest.importorskip("pyte")

pytestmark = pytest.mark.skipif(
    shutil.which("yazi") is None or shutil.which("ya") is None,
    reason="yazi is not installed",
)

ROOT_DIR = Path(__file__).resolve().parent.parent
COLS, ROWS = 150, 40
TIMEOUT = 15.0


# yazi asks "which terminal are you?" (DA1) at startup and, before it exits, waits up to 5 s
# for the answer. A real terminal answers at once; this one answers like a VT220.
DA1_QUERIES = (b"\x1b[c", b"\x1b[0c")
DA1_REPLY = b"\x1b[?62;22c"


class Yazi:
    """yazi running in a pseudo-terminal: keys go in, the screen text comes out."""

    def __init__(self, args: list[str], env: dict[str, str], cwd: Path) -> None:
        pid, fd = pty.fork()
        if pid == 0:  # child: set the window size, then become yazi
            fcntl.ioctl(1, termios.TIOCSWINSZ, struct.pack("HHHH", ROWS, COLS, 0, 0))
            os.chdir(cwd)
            os.execvpe("yazi", ["yazi", *args], env)
        self.pid, self.fd = pid, fd
        self.screen = pyte.Screen(COLS, ROWS)
        self.stream = pyte.ByteStream(self.screen)
        self.running = True

    def __enter__(self) -> "Yazi":
        return self

    def __exit__(self, *_: object) -> None:
        if self.running:
            os.kill(self.pid, signal.SIGKILL)
            os.waitpid(self.pid, 0)
            self.running = False
        os.close(self.fd)

    def pump(self, seconds: float) -> None:
        """Read yazi's output for the given time, or until it exits."""
        end = time.monotonic() + seconds
        while self.running and (left := end - time.monotonic()) > 0:
            ready, _, _ = select.select([self.fd], [], [], min(left, 0.05))
            if not ready:
                continue
            try:
                data = os.read(self.fd, 65536)
            except OSError:
                data = b""
            if not data:
                os.waitpid(self.pid, 0)
                self.running = False
                return
            if any(query in data for query in DA1_QUERIES):
                os.write(self.fd, DA1_REPLY)
            try:
                self.stream.feed(data)
            except Exception:  # an escape sequence pyte doesn't know; the screen stays usable
                pass

    def text(self) -> str:
        return "\n".join(self.screen.display)

    def press(self, keys: str, wait: float = 0.3) -> None:
        """Type keys one at a time, so Esc isn't read together with the next key."""
        for key in keys:
            os.write(self.fd, key.encode())
            self.pump(0.06)
        self.pump(wait)

    def wait_until(self, condition: Callable[[], bool], timeout: float = TIMEOUT) -> bool:
        end = time.monotonic() + timeout
        while not condition() and self.running and time.monotonic() < end:
            self.pump(0.1)
        return condition()

    def wait_for(self, needle: str, timeout: float = TIMEOUT) -> bool:
        return self.wait_until(lambda: needle in self.text(), timeout)

    def copied(self, keys: str, clipboard: Path) -> str | None:
        """Press keys that copy to the clipboard and return what the fake clipboard got."""
        clipboard.unlink(missing_ok=True)
        self.press(keys, 0)
        if not self.wait_until(clipboard.exists, 5):
            return None
        self.pump(0.2)  # let the fake clipboard command finish writing
        return clipboard.read_text(encoding="utf-8").rstrip("\n")

    def quit(self) -> None:
        self.press("q", 0)
        self.wait_until(lambda: not self.running)
        assert not self.running, f"yazi did not quit:\n{self.text()}"


@pytest.fixture(scope="module")
def config_template(tmp_path_factory: pytest.TempPathFactory) -> Path:
    """The repo's yazi/ folder with its plugins installed (from GitHub if they're missing)."""
    template = tmp_path_factory.mktemp("yazi-template").resolve() / "yazi"
    shutil.copytree(ROOT_DIR / "yazi", template, ignore=shutil.ignore_patterns("bookmark"))
    if not (template / "plugins" / "yamb.yazi").is_dir():
        env = {**os.environ, "YAZI_CONFIG_HOME": str(template)}
        result = subprocess.run(["ya", "pkg", "install"], env=env, capture_output=True, text=True)
        if not (template / "plugins" / "yamb.yazi").is_dir():
            pytest.skip(f"could not install the yazi plugins: {result.stderr.strip()[-300:]}")
    return template


@pytest.fixture
def project(tmp_path: Path) -> Path:
    """A git repository with two folders to browse."""
    project_dir = tmp_path.resolve() / "project"
    for name in ("docs/a.md", "docs/b.md", "sub/c.txt"):
        (project_dir / name).parent.mkdir(parents=True, exist_ok=True)
        (project_dir / name).write_text(f"{name}\n", encoding="utf-8")
    subprocess.run(["git", "init", "--quiet", str(project_dir)], check=True)
    return project_dir


def make_env(tmp_path: Path, template: Path, *, xdg: bool = False) -> tuple[dict, Path]:
    """An isolated HOME with the config in ~/.config/yazi, or in $XDG_CONFIG_HOME/yazi."""
    tmp_path = tmp_path.resolve()
    home = tmp_path / "home"
    home.mkdir()
    env = {
        "HOME": str(home),
        "PATH": f"{tmp_path / 'fakebin'}:{os.environ['PATH']}",
        "TERM": "xterm-256color",
        "LANG": os.environ.get("LANG", "en_US.UTF-8"),
        "SHELL": "/bin/sh",
        "TMPDIR": os.environ.get("TMPDIR", "/tmp"),
        "YAZI_LOG": "debug",
        "_ZO_DATA_DIR": str(tmp_path / "zoxide"),
    }
    if xdg:
        env["XDG_CONFIG_HOME"] = str(tmp_path / "xdg")
        config_dir = tmp_path / "xdg" / "yazi"
    else:
        config_dir = home / ".config" / "yazi"
    shutil.copytree(template, config_dir)

    (tmp_path / "fakebin").mkdir()
    for tool in ("pbcopy", "wl-copy", "xclip", "xsel"):
        script = tmp_path / "fakebin" / tool
        script.write_text(f'#!/bin/sh\ncat > "{tmp_path}/clipboard.txt"\n', encoding="utf-8")
        script.chmod(0o755)
    return env, config_dir


def plugin_errors(env: dict) -> list[str]:
    """Errors that yazi logged from Lua plugins, such as a plugin that crashed on a key.

    A broken init.lua stops yazi from starting, so the other checks catch it. Other ERROR
    lines are about the machine, not the config: in a container, for example, yazi can't
    read /dev/disk/by-label.
    """
    log = Path(env["HOME"]) / ".local" / "state" / "yazi" / "yazi.log"
    if not log.exists():
        return []
    lines = log.read_text(encoding="utf-8", errors="replace").splitlines()
    return [
        line
        for line in lines
        if " ERROR " in line and ("runtime error" in line or "plugin" in line)
    ]


def test_repo_plugins_and_keys_work(tmp_path, config_template, project):
    env, _ = make_env(tmp_path, config_template)
    clipboard = tmp_path.resolve() / "clipboard.txt"
    cwd_file = tmp_path / "cwd.txt"
    (Path(env["HOME"]) / "notes.txt").write_text("notes\n", encoding="utf-8")

    with Yazi([f"--cwd-file={cwd_file}", str(project / "docs" / "a.md")], env, project) as yazi:
        assert yazi.wait_for("a.md")

        # cycle-layout names each layout as T moves to it; toggle-pane must not fail.
        # Checked first: a new notification waits until older ones (such as "Copied") expire.
        for layout in ("wide preview", "no preview", "no parent", "default"):
            yazi.press("T", 0)
            assert yazi.wait_for(layout, 5), layout
        yazi.press("\\p")
        yazi.press("\\r")

        # copy-relative: paths from the git root, one line per selected file
        assert yazi.copied("cr", clipboard) == "docs/a.md"
        assert yazi.copied("cR", clipboard) == "docs"
        yazi.press("  ")  # select a.md and b.md
        assert yazi.copied("cr", clipboard) == "docs/a.md\ndocs/b.md"
        yazi.press("\x1b")

        # outside a git repository, c r copies the path from home
        yazi.press("gh")
        assert yazi.wait_for("notes.txt")
        assert yazi.copied("cr", clipboard) == "~/notes.txt"
        yazi.press("H")  # back to docs/
        yazi.quit()

    assert cwd_file.read_text(encoding="utf-8") == str(project / "docs")
    if shutil.which("zoxide"):
        visited = subprocess.run(
            ["zoxide", "query", "--list"], env=env, capture_output=True, text=True, check=True
        ).stdout.splitlines()
        assert str(project / "docs") in visited
    assert plugin_errors(env) == []


def test_bookmarks_saved_in_yazi_are_where_ug_reads_them(tmp_path, config_template, project):
    # XDG_CONFIG_HOME moves yazi's config folder; the bookmarks must follow it.
    env, config_dir = make_env(tmp_path, config_template, xdg=True)
    (config_dir / "bookmark").write_text(f"project\t{project}/\tp\n", encoding="utf-8")

    with Yazi([str(project)], env, project) as yazi:
        assert yazi.wait_for("docs")
        yazi.press("ugp", 0)
        assert yazi.wait_for('Jump to "project"')
        yazi.press("ua", 0)  # bookmark docs/, the folder under the cursor
        assert yazi.wait_for("Tag (alias name)")
        yazi.press("\r", 0)
        assert yazi.wait_for("Key (1 character")
        yazi.press("\r", 0)  # keep the suggested key, 0
        assert yazi.wait_for("saved")
        yazi.quit()

    saved = (config_dir / "bookmark").read_text(encoding="utf-8").splitlines()
    assert f"docs\t{project}/docs/\t0" in saved
    shell = subprocess.run(
        ["zsh", "-c", f'source "{ROOT_DIR}/zshrc" >/dev/null 2>&1; ug 0 && print -r -- "$PWD"'],
        env=env,
        capture_output=True,
        text=True,
    )
    assert shell.stdout.strip() == str(project / "docs")
    assert plugin_errors(env) == []


@pytest.mark.skipif(shutil.which("ouch") is None, reason="ouch is not installed")
def test_compress_key_creates_an_archive(tmp_path, config_template, project):
    env, _ = make_env(tmp_path, config_template)
    archive = project / "docs.zip"

    with Yazi([str(project)], env, project) as yazi:
        assert yazi.wait_for("docs")
        yazi.press("C", 0)  # compress docs/, the folder under the cursor
        assert yazi.wait_for("Create archive")
        yazi.press("\r", 0)
        assert yazi.wait_until(archive.exists)
        yazi.quit()

    listing = subprocess.run(
        ["ouch", "list", "--yes", str(archive)], capture_output=True, text=True, check=True
    ).stdout
    assert "docs/a.md" in listing
    assert plugin_errors(env) == []
