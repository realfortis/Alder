# Alder for Intel Macs

An unofficial local port of [Vorssaint 3.4.7](https://github.com/vorssaint/vorssaint-utils/releases/tag/v3.4.7), modified December 2026. Upstream copyrights remain with the respective authors. The application source is GPL-3.0-or-later. See LICENSE, TRADEMARKS.md and the third-party notices in Sources. Alder is independent of the original project.

## Rebuild

Use an Intel Mac, the standalone Apple Command Line Tools with Swift 6.1 and macOS 15.4 SDK, and the bundled icons. Run `zsh install.sh` for a local installation. Python and Pillow are only needed to regenerate artwork. For a manual build run these commands in order.

```
zsh checks.sh
zsh intel.sh
zsh extras.sh
zsh assemble.sh
cat build/latest
```

The final line prints a local, ad-hoc signed app path. Use these scripts for Alder. The upstream build.sh and release tooling are retained as historical reference only and target Apple silicon. This build uses an isolated compiler cache and a virtual file overlay for a duplicate SwiftBridging declaration in older Command Line Tools installations. No SDK files are edited.


Run one Swift compile at a time, and install a fresh cache after a failed or interrupted compile. A stale or damaged module cache (entries left by an interrupted or concurrent compile, or by an earlier cache-path setup) makes later builds stop with unrelated errors such as `type 'OperationQueue?' has no member 'main'` or `NSAttributedString has no member 'append'`. If that happens, delete `build/cache` (and rebuild all three targets: `intel.sh`, `extras.sh`, `assemble.sh`); the overlay and the physical cache path in `overlay.sh` are already correct.

## Changes

- Native x86_64 compilation for the Swift app, C codec, Finder extension and media adapter. The deployment target is macOS 14. The local test system runs macOS 15.7.7.
- New app and menu icons, local.alder.intel bundle identity and separate preferences. No legacy app migration. Settings file folder changed to alder-intel.
- Disconnected upstream updater. Install future versions manually. Rebuilding or replacing an ad-hoc signed app can require granting optional permissions again.
- Read-only AppleSMC client. No privileged helper, fan writes or fan controls. Intel temperature selection prefers per-core keys and uses CPU-region readings when necessary.
- IntelChecks.swift tests topology, sensor classification and live sampling. The obsolete upstream admin-update fixture is excluded because Alder has no updater. Run zsh tests.sh --list to compile and list the remaining upstream suites. The QA script exercises the GUI using a separate bundle ID and briefly asserts idle sleep prevention. It requires an interactive desktop.

## Use

Open Alder in Applications and look for the stacked chevrons in the menu bar. Use the first-run feature picker to choose the modules you want. Optional features may request permissions. Review those individually. Quit Alder before moving it to the Trash. Disable any login item or Finder extension you enabled first.

## Intel build 110 · December 28, 2026

- The cleaner, uninstaller and application updater now protect the Alder bundle namespace. The test launch uses the same feature checks as the app.
- The Spaces watcher coalesces repeat notifications while the previous reply for that request is waiting on the main thread.
- The test fixtures now use Alder's real relay name, copied-file attribute, audio devices, extension identity, settings paths and disabled fan behavior.
- This is a private test build. See the publishing checklist before sharing any source or binary. Feedback and temporary uploads still reference upstream services.

## Intel build 110 · December 29, 2026

- The Finder extension's toolbar label, Finder menu title and bundle display name now come from one table of Alder names (all 18 languages), so they can no longer disagree with `FinderNewFileExtension/*.lproj/InfoPlist.strings`.
- In-app update notes strip the GitHub distribution footer whether it names Vorssaint or Alder; upstream release bodies are cleaned as before.
- Test fixtures: the Dock-click suite rejects the old upstream bundle identifiers as own; the Quit apps runtime fixture covers Alder's hidden own app and targets the kept row explicitly; updated release-note footer fixture.
- Build note: a damaged shared clang module cache caused the earlier "no member" compile failures. The cache was replaced and the rebuild note above documents the remedy.

## Intel build 111 · December 29, 2026

- Feedback is Alder-owned: the hard-coded upstream endpoint `screenshots.vorssaint.com/v1/feedback` is gone. `FeedbackService` reads an optional `AlderFeedbackEndpoint` HTTPS URL from Info.plist (same JSON contract: POST `{kind,message,diagnostics}` → 201 `{"id":…}`) and treats an absent or invalid value as unavailable. While unavailable, the Settings feedback card, the menu-panel button, the Command Bar "Report a bug" / "Suggest a feature" actions and `openFeedbackWindow` are hidden or inert. The bundle build is 111.

For current limitations see [README](README.md#known-limitations). The upstream build scripts are stored as test fixtures.

## Intel build 112 · December 29, 2026

- Removed the screenshot and recording upload implementations, disabled the upload shortcut for legacy configurations, and retained deletion of previous links.
- Replaced upstream promotional artwork with a generated tour graphic. The original source is in `tour.py`.
- Moved upstream script samples into test fixtures. The test runner compiles its own C objects so it works from a fresh checkout.
