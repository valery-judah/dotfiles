import os
from unittest.mock import patch

from clean_history import _detect_history_file, clean_zsh_history


def test_dry_run_writes_nothing(temp_dir, history_file, commands_file):
    """A dry run leaves the history file alone and writes no backup."""
    with open(history_file) as f:
        before = f.read()
    backup_dir = os.path.join(temp_dir, "backups")

    clean_zsh_history(
        history_file=history_file,
        commands_file=commands_file,
        reload_shell=False,
        dry_run=True,
        backup_dir=backup_dir,
    )

    with open(history_file) as f:
        assert f.read() == before
    assert not os.path.exists(backup_dir)


def test_cleaning_logic(monkeypatch, mock_home_dir, history_file, commands_file):
    """Test the core logic of the zsh history cleaning script."""
    monkeypatch.delenv("DOTFILES_BACKUP_DIR", raising=False)
    monkeypatch.delenv("HISTFILE", raising=False)
    monkeypatch.delenv("XDG_STATE_HOME", raising=False)
    with patch("os.path.expanduser") as mock_expanduser:
        # Point the home directory to our mock directory
        mock_expanduser.return_value = mock_home_dir

        # Change CWD to the temp dir so the script finds the dummy commands file
        original_cwd = os.getcwd()
        os.chdir(os.path.dirname(commands_file))

        try:
            # Run the function
            clean_zsh_history()

            # Check that the history file was cleaned
            with open(history_file, "r") as f:
                lines = f.readlines()

            assert len(lines) == 2
            assert ": 1629882011:0;docker ps\n" in lines
            assert ": 1629882013:0;git push\n" in lines
            assert ": 1629882000:0;ls -l\n" not in lines
            assert ": 1629882001:0;cd ..\n" not in lines
            assert ": 1629882002:0;git status\n" not in lines
            assert ": 1629882003:0;mv old new\n" not in lines
            assert ": 1629882004:0;.\n" not in lines
            assert ": 1629882005:0;cp file1 file2\n" not in lines
            assert ": 1629882006:0;la -a\n" not in lines
            assert ": 1629882007:0;l\n" not in lines
            assert ": 1629882008:0;d\n" not in lines
            assert ": 1629882009:0;exit\n" not in lines
            assert ": 1629882010:0;less my_file.txt\n" not in lines
            assert ": 1629882012:0;git commit -m 'Initial commit'\n" not in lines
            assert ": 1629882014:0;code .\n" not in lines

            # Check that a backup file was created in ~/.backups/dotfiles/history
            backup_dir = os.path.join(mock_home_dir, ".backups", "dotfiles", "history")
            backups = [f for f in os.listdir(backup_dir) if f.endswith(".bak")]
            assert len(backups) == 1
        finally:
            # Restore CWD
            os.chdir(original_cwd)


def test_detect_prefers_xdg_history(monkeypatch, temp_dir):
    """The XDG history file wins over an old ~/.zsh_history."""
    monkeypatch.delenv("HISTFILE", raising=False)
    monkeypatch.setenv("XDG_STATE_HOME", os.path.join(temp_dir, "state"))
    xdg_history = os.path.join(temp_dir, "state", "zsh", "history")
    os.makedirs(os.path.dirname(xdg_history))
    for path in (xdg_history, os.path.join(temp_dir, ".zsh_history")):
        with open(path, "w") as f:
            f.write(": 1:0;echo hi\n")

    with patch("os.path.expanduser", return_value=temp_dir):
        assert _detect_history_file() == xdg_history
