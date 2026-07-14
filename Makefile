# Dewdrop — build/test/run/install entry points.
# This Makefile is the single source of truth for all repeated SDLC commands.
# Do not invoke `swift build`/`swift run` directly; go through these targets.

APP_NAME   := Dewdrop
BUNDLE_ID  := com.erfan.dewdrop
DIST_DIR   := dist
APP_BUNDLE := $(DIST_DIR)/$(APP_NAME).app
INFO_PLIST := Dewdrop-Info.plist
INSTALL_DIR := /Applications

RELEASE_BIN = $(shell swift build -c release --show-bin-path)/$(APP_NAME)

.DEFAULT_GOAL := build
.PHONY: build release test clean dev bundle run install uninstall fmt help

## build: debug build
build:
	swift build

## release: optimized release build
release:
	swift build -c release

## test: run the test suite
test:
	swift test

## dev: run the raw executable (fast iteration, logs in terminal)
dev:
	swift run $(APP_NAME)

## bundle: assemble a runnable Dewdrop.app in ./dist from the release build
bundle: release
	@rm -rf "$(APP_BUNDLE)"
	@mkdir -p "$(APP_BUNDLE)/Contents/MacOS"
	@mkdir -p "$(APP_BUNDLE)/Contents/Resources"
	@cp "$(RELEASE_BIN)" "$(APP_BUNDLE)/Contents/MacOS/$(APP_NAME)"
	@cp "$(INFO_PLIST)" "$(APP_BUNDLE)/Contents/Info.plist"
	@codesign --force --sign - --identifier "$(BUNDLE_ID)" "$(APP_BUNDLE)"
	@echo "Bundled and ad-hoc signed $(APP_BUNDLE)"

## run: build the .app bundle and launch it (menu-bar app behaves correctly)
run: bundle
	@open "$(APP_BUNDLE)"

## install: build the bundle and copy it to /Applications
install: bundle
	@rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"
	@cp -R "$(APP_BUNDLE)" "$(INSTALL_DIR)/$(APP_NAME).app"
	@echo "Installed to $(INSTALL_DIR)/$(APP_NAME).app"

## uninstall: remove Dewdrop from /Applications
uninstall:
	@rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"
	@echo "Removed $(INSTALL_DIR)/$(APP_NAME).app"

## fmt: format Swift sources (no-op if swift-format is unavailable)
fmt:
	@command -v swift-format >/dev/null 2>&1 && swift-format -i -r Sources || echo "swift-format not installed; skipping"

## clean: remove build and distribution artifacts
clean:
	swift package clean
	@rm -rf "$(DIST_DIR)"

## help: list available targets
help:
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/^## //'
