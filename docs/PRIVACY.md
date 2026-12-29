# Privacy

Alder is built to be local-first. Core features run on your Mac, and there is no Alder account, cloud dashboard, telemetry or update check. Alder operates no servers. The connections the app can make are listed below; each belongs to a feature you enable or invoke or an explicit request to delete an old link.

## The short version

- **No account, no subscription.** Nothing to sign up for, nothing behind a paywall.
- **No telemetry.** No usage statistics, crash reports, advertising or device identifiers are gathered, and nothing is sold or shared.
- **No automatic update check.** The upstream updater is disconnected. Alder asks no server whether a newer version exists.
- **No feedback service.** Alder does not send feedback to Vorssaint or anyone else. The feedback form appears only when an Alder-owned endpoint is configured in the app's Info.plist (`AlderFeedbackEndpoint`).
- **Capture uploads are disabled.** Build 112 has no temporary link upload implementation. Previously created links can remain live on the upstream service until deleted or expired. If you explicitly delete an old link, Alder sends a deletion request using its saved record. A share destination you select separately has its own privacy policy.
- **Your settings stay local.** Preferences live in `~/Library/Preferences/local.alder.intel.plist` and `~/Library/Preferences/local.alder.intel.finder-new-file-menu.plist`. An optional settings file lives in `$XDG_CONFIG_HOME/alder-intel/settings.plist` (or `~/.config/alder-intel/settings.plist`) and is read at launch and written only when you choose to save it. Settings exports can contain your text snippets, so store them carefully.

## What is read, and where it stays

Everything Alder shows you is read on your Mac through native macOS APIs and shown locally:

- **System monitor:** CPU, memory, disk, network rates, battery, power and temperatures. On Intel Macs temperatures come from the read-only AppleSMC client and prefer per-core keys with CPU-region fallbacks. Fan speeds are read-only; Alder writes nothing to the SMC.
- **Clipboard history** (text, images and copied files) stays in `~/Library/Application Support/local.alder.intel`. Content marked confidential by its source app is not recorded. Copy text from screen uses Apple's Vision framework on device and deletes the temporary capture after reading. Automatic clearing only empties the system clipboard on this Mac.
- **Recent captures and the copied-screenshot cache** stay in `~/Library/Caches/local.alder.intel`. Copied screenshots are kept privately for a bounded time so other apps can finish reading them.
- **Command Bar** keeps local usage counts and keyed digests of search prefixes to rank results; they are excluded from settings backups and can be cleared with Forget learned ranking.
- **AI Agents** (off on new setups until you enable it) reads the local session logs Claude Code, Codex, GitHub Copilot, OpenCode and Cursor already keep on your Mac. Only token counts, model names, times, session identifiers, recorded costs and project folder names are taken; prompts, replies, tool output and file contents are not kept. Account identifiers and email addresses are not saved in the usage archive. Alder never reads agent sign-in tokens; the Claude Code and Codex command-line tools it starts contact their own providers using their own sign-in.
- **Dynamic Island (notch):** calendar events are read-only and stay in memory; notification mirroring reads only new visible banners through Accessibility and keeps at most 50 notices in memory; camera preview frames go only to the local preview; imported lyrics stay in memory; the optional live equalizer computes levels from audio in memory and does not record, store or send audio.
- **Screenshots and recordings** are processed on device. Audio-only recordings save `.m4a` or audio-only `.mov` files locally. Nothing is uploaded automatically.
- **Shelf, snippets, wallpapers, scratchpad** and other tool data stay on this Mac under `~/Library/Application Support/local.alder.intel` or in application preferences.
- **Permissions:** each macOS permission is used only for the feature it belongs to; see [PERMISSIONS.md](PERMISSIONS.md).

## Network connections

Build 112 makes the connections below only through the feature named, and never on their own beyond the described schedule. Requests use ephemeral sessions without stored cookies where the feature allows it; standard request data such as your public IP address is processed by the receiving provider under its own policy. Alder does not add account details or device identifiers.

1. **Internet speed test**, only when you start a test in the Network section: `speed.cloudflare.com` for latency and download/upload throughput.
2. **Online lyrics lookup**, only after you enable the separate lookup option and while the lyrics view is open: the current song's title, artist, album and duration go to `lrclib.net`; if matching fails, artist names and album titles may be sent to `musicbrainz.org` to verify aliases, and the song title may be checked against recording credits there. No audio, artwork, local paths or listening history are sent. Lyrics stay in memory for the current song.
3. **Firefox/Zen covers**, only after you turn on Find covers for Firefox and Zen: the matched YouTube tab supplies a video ID to load its thumbnail from `i.ytimg.com`; when no YouTube tab matches, the song's title and artist and your Mac's region go to `itunes.apple.com`, and album art is loaded only from Apple's `mzstatic.com`. Redirects are rejected and responses are capped at 4 MB.
4. **AI price list**, only while the AI Agents section is on: the public model price list is downloaded from `raw.githubusercontent.com/vorssaint/vorssaint-utils/main/Resources/agent-prices.json` at most once a day (again a few hours after a failed attempt) with a standard user agent carrying the app name and version. The list is validated and stored locally; when a download fails, the newer of the saved and bundled list is used. Turn it off with Keep prices up to date.
5. **App updates**, only with the feature enabled and only for the sources you leave on: the Homebrew source runs the local `brew` command; the App Store source sends store identifiers, or bundle identifiers as a fallback, and your region to `uclient-api.itunes.apple.com` / `itunes.apple.com`; the Online source requests update URLs declared inside installed apps (often `github.com` or the developer's host) and downloads the public catalog from `formulae.brew.sh`. Checks run when you open the list or press Check now, and on a schedule only if you set one.
6. **Homebrew manager**, only when you use it: search, install and uninstall run the local `brew` command (which may contact Homebrew, GitHub and package hosts); popularity badges read aggregate JSON from `formulae.brew.sh`.
7. **Radial menu favicons**, only on an explicit request for a website you added: fetches that site's favicon through an ephemeral session.
8. **Music artwork and metadata** for the Dynamic Island: lookups to Apple's public catalog (`itunes.apple.com`) and artwork hosts (`mzstatic.com`, `i.ytimg.com`) for the current song, as described under covers above.
9. **Claude Code and Codex command-line tools** started for AI Agents: they contact their own providers under their own sign-in and settings, as described in upstream's privacy notes; Alder gives them only the questions needed for limits/resets and keeps only percentages, renewal times and reset identifiers.

Inspect captures before sharing through any other application.
