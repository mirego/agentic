.PHONY: help setup

help:
	@echo "════════════════════════════════════════════════════════"
	@echo "  agentic"
	@echo "════════════════════════════════════════════════════════"
	@echo ""
	@echo "Setup:"
	@echo "  make setup           Initial project setup"
	@echo ""

setup:
	ln -sf AGENTS.md CLAUDE.md

.DEFAULT_GOAL := help
