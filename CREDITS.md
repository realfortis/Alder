# Credits and provenance

Alder is a modified version of Vorssaint 3.4.7. This page records what came from upstream, what is original to Alder, and where the name and icons came from.

## Upstream: Vorssaint 3.4.7

- **Source:** <https://github.com/vorssaint/vorssaint-utils/tree/v3.4.7>
- **License:** GPL-3.0-or-later (see `LICENSE`). Upstream copyright notices and SPDX identifiers are kept in every source file.
- The application, tests, localizations (18 languages), documentation, Finder New File templates and third-party components are based on Vorssaint 3.4.7, copyright 2026 Vorssaint and its contributors.
- Upstream's app icon (designed by [@divisionseven](https://github.com/divisionseven)) and brand assets are **not** used by Alder.
- `TRADEMARKS.md` is upstream's and remains in force for the Vorssaint name, logo, icon and identity.

## Original to Alder

Dated modifications: December 28–29, 2026. The main changes are listed in `ALDER.md`; every edited file keeps its upstream notice, and this page and `ALDER.md` serve as the dated modification notes.

- **Build:** Intel (`x86_64`) build scripts (`intel.sh`, `extras.sh`, `assemble.sh`, `overlay.sh`, `checks.sh`, `sensors.sh`, `tests.sh`, `qa.sh`, `icon.py`, `IntelChecks.swift`, `ReadSensors.swift`), targeting macOS 14 with the standalone Command Line Tools and a SwiftBridging module overlay. Upstream `build.sh` and release tooling are retained only as historical reference.
- **Hardware:** read-only AppleSMC access, Intel temperature key selection in `TemperatureSensorSelector`, flat CPU topology handling, fan control and the privileged helper disabled.
- **Identity:** the name **Alder**, bundle identifier `local.alder.intel` (Developer variant `local.alder.intel.dev`, QA variant `local.alder.intel.qa`), Finder extension `local.alder.intel.finder-new-file`, the "Alder · …" Finder display names, settings folder `alder-intel`, and a disconnected self-updater.
- **Finder extension naming:** `FinderNewFileStrings.displayName(_:)` and its use for the toolbar and menu titles.
- **Update notes:** `ReleaseNotes.isDistributionFooter` accepts the GitHub footer with either product name.
- **Feedback:** removed the upstream feedback endpoint; `FeedbackService` is Alder-configured (`AlderFeedbackEndpoint`) and the entry points are hidden while no Alder endpoint exists.
- **Tests:** Intel checks, Alder-namespace protection checks and updated fixtures (see `ALDER.md`).
- **Docs:** this file, `README.md`, `docs/PRIVACY.md` and `docs/PERMISSIONS.md` as adapted for Alder.

## The Alder name

The name was chosen for this fork; it is not taken from Vorssaint or from any other product. It has **not** had a formal trademark search.

On December 29, 2026 a web search turned up an unrelated commercial Mac app that is also called Alder (voice dictation and voice workflows, `alder.dzgapp.com`, listed on MacUpdate). There is no connection between the two.

## The Alder icons

Original to Alder and generated in code by `icon.py` (Pillow): a rounded dark-teal tile with three stacked chevrons in gold, mint and teal, plus a black template variant for the menu bar and a matching brand mark. They are not derived from Vorssaint's ringed-planet icon or logo, and no third-party artwork is used. Regenerate with `python3 icon.py` (called by `assemble.sh`).

## Third-party components

- **cgif** — MIT License, Copyright (c) 2021–2026 Daniel Löbl, vendored in `Sources/RecorderGIFCodec/vendor/cgif/LICENSE`.
- Other third-party notices from the upstream tree remain in their original files. Upstream's `CHANGELOG.md` and `docs/` may mention packages used by upstream tooling that Alder's build does not call.

## Upstream acknowledgements

- Vorssaint's app icon was designed by [@divisionseven](https://github.com/divisionseven). Alder does not use that icon.
- Feature ideas, bug reports and translations came from the Vorssaint community; Alder inherits the 3.4.7 translations unchanged apart from the name replacements described in `ALDER.md`.

## Media and templates

The gallery was captured from an isolated Alder build. The tour graphic is drawn by `tour.py` with Pillow. The upstream promotional images, brand assets and demo GIFs are excluded. The blank Office and iWork files are unmodified [MenuWish templates](Resources/FinderNewFileTemplates/README.md) distributed with the [MIT notice](Resources/FinderNewFileTemplates/LICENSE-MenuWish.txt). The file named Blank.key is a Keynote document.
