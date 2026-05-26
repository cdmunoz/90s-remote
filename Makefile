# ── Classic Remote 90s — developer shortcuts ──────────────────────────────────
# Run `make` (no target) to see available commands.
# All targets assume you are inside the remote_control/ directory.

.DEFAULT_GOAL := help
.PHONY: help analyze format

# ── Help ──────────────────────────────────────────────────────────────────────

help:
	@echo ""
	@echo "  Classic Remote 90s — Makefile"
	@echo ""
	@echo "  make analyze   Run flutter analyze (lint + type checks)"
	@echo "  make format    Format all Dart source files (lib/ and test/)"
	@echo ""

# ── Code quality ──────────────────────────────────────────────────────────────

## Runs flutter analyze.
## Exit code is non-zero on any error, so CI can gate on this.
analyze:
	flutter analyze

## Formats lib/ and test/ with dart format.
## Enforces 100-char line length for readability on wider screens.
format:
	dart format lib/ test/ --line-length 100
