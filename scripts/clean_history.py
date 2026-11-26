import argparse
import datetime
import os
import re
import shutil
import subprocess
from typing import List, Optional, Set, Tuple


def _detect_history_file(explicit: Optional[str] = None) -> str:
    """Resolve the zsh history file path.

    Priority:
    1) Explicit argument
    2) $HISTFILE if set and exists
    3) ${XDG_STATE_HOME:-~/.local/state}/zsh/history if exists (the file this config uses)
    4) ~/.zsh_history if exists
    5) ~/.zhistory as last resort
    """
    if explicit:
        return explicit

    env_hist = os.environ.get("HISTFILE")
    if env_hist and os.path.exists(env_hist):
        return env_hist

    home = os.path.expanduser("~")
    candidates = [
        os.path.join(
            os.environ.get("XDG_STATE_HOME", os.path.join(home, ".local", "state")),
            "zsh",
            "history",
        ),
        os.path.join(home, ".zsh_history"),
        os.path.join(home, ".zhistory"),
    ]
    for p in candidates:
        if os.path.exists(p):
            return p
    # Default to ~/.zsh_history even if it doesn't exist (caller will handle)
    return os.path.join(home, ".zsh_history")


def _default_backup_dir() -> str:
    """Folder for history backups: $DOTFILES_BACKUP_DIR/history, default ~/.backups/dotfiles."""
    root = os.environ.get("DOTFILES_BACKUP_DIR") or os.path.join(
        os.path.expanduser("~"), ".backups", "dotfiles"
    )
    return os.path.join(root, "history")


def _load_patterns(commands_file: Optional[str]) -> Tuple[Set[str], List[str]]:
    """Load exact and prefix patterns from file if present."""
    exact: Set[str] = set()
    prefixes: List[str] = []
    path = None
    if commands_file is not None:
        path = commands_file
    else:
        # Prefer commands file in CWD, then next to this script
        cwd_candidate = os.path.join(os.getcwd(), "commands_to_remove.txt")
        script_candidate = os.path.join(os.path.dirname(__file__), "commands_to_remove.txt")
        if os.path.exists(cwd_candidate):
            path = cwd_candidate
        elif os.path.exists(script_candidate):
            path = script_candidate

    if path and os.path.exists(path):
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            for line in f:
                s = line.strip()
                if not s:
                    continue
                if s.endswith("*"):
                    prefixes.append(s[:-1])
                else:
                    exact.add(s)
    return exact, prefixes


def _parse_entry(line: str) -> Tuple[str, str]:
    """Split a zsh history line into (prefix, command).

    Prefix includes the timestamp+meta and trailing ';' if present.
    """
    m = re.match(r"^(: \d+:\d+;)(.*)$", line.rstrip("\n"))
    if m:
        return m.group(1), m.group(2)
    return "", line.rstrip("\n")


def _normalize_command(cmd: str) -> str:
    # Collapse all whitespace to single spaces and trim
    cmd = re.sub(r"\s+", " ", cmd.strip())
    return cmd


def clean_zsh_history(
    history_file: Optional[str] = None,
    commands_file: Optional[str] = None,
    reload_shell: bool = True,
    dry_run: bool = False,
    backup_dir: Optional[str] = None,
):
    """
    Clean zsh history by:
    - Removing commands listed in commands_to_remove.txt (exact or prefix*)
    - Removing trivial/garbage entries (<=2 chars, non-alpha)
    - Normalizing whitespace within commands
    - Deduplicating by normalized command (keep most recent occurrence)
    """
    hist_path = _detect_history_file(history_file)
    if not os.path.exists(hist_path):
        print(f"History file not found at {hist_path}")
        return

    exact, prefixes = _load_patterns(commands_file)

    # Read history
    try:
        with open(hist_path, "r", encoding="utf-8", errors="ignore") as f:
            lines = f.readlines()
    except Exception:
        with open(hist_path, "r", encoding="latin-1", errors="ignore") as f:
            lines = f.readlines()

    # First pass: decide which entries to keep, track last index per normalized command
    last_index: dict[str, int] = {}
    filtered_out = set()
    parsed: List[Tuple[str, str]] = []
    for idx, line in enumerate(lines):
        prefix, cmd = _parse_entry(line)
        norm = _normalize_command(cmd)

        # Skip empty after normalization
        if not norm:
            filtered_out.add(idx)
            parsed.append((prefix, cmd))
            continue

        # Apply configured filters
        if norm in exact or any(norm.startswith(p) for p in prefixes):
            filtered_out.add(idx)
            parsed.append((prefix, cmd))
            continue

        # Remove very short or non-alpha-only commands
        if len(norm) <= 2 or not any(c.isalpha() for c in norm):
            filtered_out.add(idx)
            parsed.append((prefix, cmd))
            continue

        parsed.append((prefix, norm))  # store normalized version
        last_index[norm] = idx  # most recent occurrence wins

    # Second pass: write kept lines, preserving order but keeping only most-recent duplicates
    kept = 0
    out_lines: List[str] = []
    for idx, (prefix, norm_cmd) in enumerate(parsed):
        if idx in filtered_out:
            continue
        # Only keep if this is the last occurrence of the normalized command
        if last_index.get(norm_cmd) != idx:
            continue
        if prefix:
            out_lines.append(f"{prefix}{norm_cmd}\n")
        else:
            out_lines.append(f"{norm_cmd}\n")
        kept += 1

    removed = len(lines) - kept

    if dry_run:
        print(f"Dry run: would keep {kept} entries, remove {removed}.")
        print("No changes written.")
        return

    # Back up before writing. A dry run changes nothing, so it needs no backup.
    timestamp = datetime.datetime.now().strftime("%Y%m%d%H%M%S")
    backup_dir = backup_dir or _default_backup_dir()
    os.makedirs(backup_dir, exist_ok=True)
    backup_file = os.path.join(backup_dir, f"history_{timestamp}.bak")
    shutil.copy2(hist_path, backup_file)
    print(f"Backed up history file to {backup_file}")

    # Write back atomically-ish
    tmp_path = f"{hist_path}.tmp.{timestamp}"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.writelines(out_lines)
    os.replace(tmp_path, hist_path)
    try:
        os.chmod(hist_path, 0o600)
    except Exception:
        pass

    print(f"Zsh history cleaned successfully. Kept {kept}, removed {removed}.")
    print("Run 'exec zsh' in open terminals to load the cleaned history.")

    if reload_shell:
        try:
            subprocess.run(["zsh", "-i", "-c", "fc -R"], check=True)
        except (subprocess.CalledProcessError, FileNotFoundError):
            print("\nCould not automatically reload zsh history.")
            print("Open a new terminal or run 'fc -R' manually.")


def _build_arg_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="Clean and normalize zsh history")
    p.add_argument(
        "--history", dest="history_file", help="Path to history file (defaults to detection)"
    )
    p.add_argument("--commands-file", dest="commands_file", help="Path to commands_to_remove.txt")
    p.add_argument(
        "--no-reload",
        dest="reload_shell",
        action="store_false",
        help="Do not reload zsh history after cleaning",
    )
    p.add_argument(
        "--dry-run", dest="dry_run", action="store_true", help="Show changes without writing"
    )
    p.add_argument(
        "--backup-dir",
        dest="backup_dir",
        help="Folder for the backup (default: $DOTFILES_BACKUP_DIR/history or "
        "~/.backups/dotfiles/history)",
    )
    return p


if __name__ == "__main__":
    args = _build_arg_parser().parse_args()
    clean_zsh_history(
        history_file=args.history_file,
        commands_file=args.commands_file,
        reload_shell=args.reload_shell,
        dry_run=args.dry_run,
        backup_dir=args.backup_dir,
    )
