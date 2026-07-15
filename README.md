# Dewdrop

A minimal [Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/) menu-bar app for macOS 26 (Tahoe) that reminds you to **hydrate, blink, and stand** — built for long days in front of the screen.

- Lives in the menu bar with a glass popover: live countdowns, per-reminder toggles, snooze, pause, and a global "never full-screen" switch.
- A configuration window (glass sidebar, clean forms) to add/remove reminders and edit content, cadence (hours + minutes), interruption style, and sound.
- Two interruption styles per reminder: a **gentle** system notification, or an **enforced** full-screen glass break overlay.
- Smart behavior: pauses when you step away (idle detection), respects macOS **Focus / Do Not Disturb**, and snooze/temporary-disable.
- Fully local. No tracking, no network, no accounts.

## Install (Homebrew)

```sh
brew install --cask erfany/dewdrop/dewdrop
```

or, as two steps:

```sh
brew tap erfany/dewdrop
brew install --cask dewdrop
```

> **Note:** Dewdrop is not signed with an Apple Developer ID or notarized (it's a personal project). The cask removes the download quarantine on install so it launches normally. On first launch, allow notifications when prompted so gentle reminders can appear.

Update and uninstall:

```sh
brew upgrade --cask dewdrop
brew uninstall --cask dewdrop
```

## Build from source

Requires macOS 26 (Tahoe) and Xcode 26+.

```sh
make run        # build + launch
make install    # build and copy Dewdrop.app to /Applications
make help       # list all targets
```

## Requirements

- macOS 26 (Tahoe) or newer — Liquid Glass is a macOS 26 API.

## License

All rights reserved (personal project). Open an issue if you'd like this to change.
