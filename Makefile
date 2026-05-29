# ── Classic Remote 90s — developer shortcuts ──────────────────────────────────
# Run `make` (no target) to see available commands.
# All targets assume you are inside the remote_control/ directory.

.DEFAULT_GOAL := help
.PHONY: help analyze format generate generate_clean

# ── Help ──────────────────────────────────────────────────────────────────────

help:
	@echo ""
	@echo "  Classic Remote 90s — Makefile"
	@echo ""
	@echo "  make analyze         Run flutter analyze (lint + type checks)"
	@echo "  make format          Format all Dart source files (lib/ and test/)"
	@echo "  make generate        Regenerate code (Mockito mocks, etc.)"
	@echo "  make generate_clean  Regenerate code, deleting conflicting outputs"
	@echo ""

# ── Code quality ──────────────────────────────────────────────────────────────

## Runs flutter analyze.
## Exit code is non-zero on any error, so CI can gate on this.
analyze:
	flutter analyze

## Formats lib/ and test/ with dart format.
## Enforces 80-char line length for readability on wider screens.
format:
	dart format lib/ test/ --line-length 80

# ── Code generation ───────────────────────────────────────────────────────────

## Runs build_runner once (fails if outputs conflict with existing files).
generate:
	dart run build_runner build

## Runs build_runner, overwriting any conflicting generated files.
## Use this after removing or renaming annotated classes.
generate_clean:
	dart run build_runner build --delete-conflicting-outputs
