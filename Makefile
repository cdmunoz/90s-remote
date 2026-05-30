# ── 90s Remote — developer shortcuts ─────────────────────────────────────────
# Run `make` (no target) to see available commands.
# All targets assume you are inside the remote_control/ directory.

.DEFAULT_GOAL := help
.PHONY: help analyze format generate generate_clean icons apk

# ── Help ──────────────────────────────────────────────────────────────────────

help:
	@echo ""
	@echo "  90s Remote — Makefile"
	@echo ""
	@echo "  make analyze         Run flutter analyze (lint + type checks)"
	@echo "  make format          Format all Dart source files (lib/ and test/)"
	@echo "  make generate        Regenerate code (Mockito mocks, etc.)"
	@echo "  make generate_clean  Regenerate code, deleting conflicting outputs"
	@echo "  make icons           Generate launcher icons for all Android densities"
	@echo "  make apk             Build signed release APK (requires android/key.properties)"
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

# ── Assets & build ────────────────────────────────────────────────────────────

## Regenerates all Android launcher icon sizes from assets/icons/icon.png.
## Run this after replacing the source icon.
icons:
	dart run flutter_launcher_icons

## Builds a signed release APK ready to share.
## Requires android/key.properties with your keystore credentials.
## Output: build/app/outputs/flutter-apk/app-release.apk
apk:
	flutter build apk --release
	@echo ""
	@echo "  ✓ APK generado en: build/app/outputs/flutter-apk/app-release.apk"
	@echo ""
