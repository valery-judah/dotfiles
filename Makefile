SHELL := /bin/bash

.PHONY: hist-dry-run hist-clean backup-state fmt fmt-check lint test verify workflow install \
	check-shell help

hist-dry-run:
	uv run poe hist-dry-run

hist-clean:
	uv run poe hist-clean

backup-state:
	bash scripts/backup_state.sh $(if $(TAG),--tag $(TAG),)

test:
	uv run poe test

fmt:
	uv run poe fmt

fmt-check:
	uv run poe fmt-check

lint:
	uv run poe lint

verify:
	uv run poe verify

workflow:
	uv run poe workflow

install:
	bash install.sh

check-shell:
	zsh -n zshenv zshrc zprofile shell/zsh/*.zsh shell/shared/*.sh install/*.zsh .zshrc.local.example
	bash -n install.sh install/*.sh scripts/*.sh

help:
	@echo "Targets:"
	@echo "  hist-dry-run  - Preview history cleaning via uv/poe"
	@echo "  hist-clean    - Clean and reload zsh history via uv/poe"
	@echo "  backup-state  - Backup zsh history and .env to ~/.backups/dotfiles (TAG=optional)"
	@echo "  fmt           - Format Python files via uv/poe"
	@echo "  fmt-check     - Check Python formatting via uv/poe"
	@echo "  lint          - Run Python lint checks via uv/poe"
	@echo "  test          - Run pytest via uv/poe"
	@echo "  verify        - Run Python verification via uv/poe"
	@echo "  workflow      - Run cleaner then tests via uv/poe"
	@echo "  install       - Set up this computer: tools, zsh plugins, links, yazi (install.sh)"
	@echo "  check-shell   - Run shell syntax checks"
	@echo ""
	@echo "Primary Python workflow: uv sync && uv run poe --help"
