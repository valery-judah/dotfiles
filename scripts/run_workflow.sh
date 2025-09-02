#!/bin/bash

# This script runs the zsh history cleaner and then executes the test suite.

echo "--- Running Zsh History Cleaner ---"
python3 clean_history.py

echo ""
echo "--- Running Test Suite ---"
pytest
