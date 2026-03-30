import os
import shutil
import tempfile

import pytest


@pytest.fixture
def temp_dir():
    """Create a temporary directory for test files."""
    test_dir = tempfile.mkdtemp()
    yield test_dir
    shutil.rmtree(test_dir)


@pytest.fixture
def mock_home_dir(temp_dir):
    """Create a mock home directory within the temporary directory."""
    return temp_dir


@pytest.fixture
def history_file(mock_home_dir):
    """Create a dummy .zsh_history file."""
    history_file_path = os.path.join(mock_home_dir, ".zsh_history")
    with open(history_file_path, "w") as f:
        f.write(": 1629882000:0;ls -l\n")
        f.write(": 1629882001:0;cd ..\n")
        f.write(": 1629882002:0;git status\n")
        f.write(": 1629882003:0;mv old new\n")
        f.write(": 1629882004:0;.\n")
        f.write(": 1629882005:0;cp file1 file2\n")
        f.write(": 1629882006:0;la -a\n")
        f.write(": 1629882007:0;l\n")
        f.write(": 1629882008:0;d\n")
        f.write(": 1629882009:0;exit\n")
        f.write(": 1629882010:0;less my_file.txt\n")
        f.write(": 1629882011:0;docker ps\n")
        f.write(": 1629882012:0;git commit -m 'Initial commit'\n")
        f.write(": 1629882013:0;git push\n")
        f.write(": 1629882014:0;code .\n")
    return history_file_path


@pytest.fixture
def commands_file(temp_dir):
    """Create a dummy commands_to_remove.txt file."""
    commands_file_path = os.path.join(temp_dir, "commands_to_remove.txt")
    with open(commands_file_path, "w") as f:
        f.write(".\n")
        f.write("..\n")
        f.write("cd*\n")
        f.write("mv*\n")
        f.write("cp*\n")
        f.write("la*\n")
        f.write("l*\n")
        f.write("d\n")
        f.write("exit\n")
        f.write("less*\n")
        f.write("ls*\n")
        f.write("code*\n")
        f.write("git add .\n")
        f.write("git status\n")
        f.write("git commit*\n")
    return commands_file_path
