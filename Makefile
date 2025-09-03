SHELL := /bin/bash
PY := python3
CHECK_VSC := scripts/check_vscode_shell_integration.py

HIST_SCRIPT := scripts/clean_history.py
HIST_CMDS := scripts/commands_to_remove.txt

.PHONY: hist-dry-run hist-clean backup-state test workflow install check-vscode help

hist-dry-run:
	$(PY) $(HIST_SCRIPT) --commands-file $(HIST_CMDS) --dry-run

hist-clean:
	$(PY) $(HIST_SCRIPT) --commands-file $(HIST_CMDS)

backup-state:
	bash scripts/backup_state.sh $(if $(TAG),--tag $(TAG),)

test:
	pytest -q

workflow:
	bash scripts/run_workflow.sh

install:
	bash install.sh

check-vscode:
	$(PY) $(CHECK_VSC)

help:
	@echo "Targets:"
	@echo "  hist-dry-run  - Preview history cleaning"
	@echo "  hist-clean    - Clean and reload zsh history"
 	@echo "  backup-state  - Backup zsh history and .env (TAG=optional)"
	@echo "  test          - Run pytest"
	@echo "  workflow      - Run cleaner then tests"
	@echo "  install       - Symlink zsh files into HOME"
	@echo "  check-vscode  - Diagnose VS Code shell integration"
