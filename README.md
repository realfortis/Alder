# Alder for Intel Macs

Alder puts system monitoring, window controls and everyday shortcuts in the macOS menu bar. Check CPU load, keep the Mac awake during a long export, switch between windows or create a file in Finder. Choose the features you want in Settings.

**Intel x86_64 · macOS 14+ target · Source preview 3.4.7 (112) · GPL-3.0-or-later**

[Install](#install-on-an-intel-mac) · [Gallery](docs/GALLERY.md) · [Features](#feature-guide) · [Permissions](#permissions) · [Privacy](docs/PRIVACY.md) · [Troubleshooting](#troubleshooting) · [Uninstall](#uninstall)

> **Preview for local testing.** There is no notarized download. The installer builds and signs a copy on your Mac. Testing covers one Intel Mac running macOS 15.7.7. See [known limitations](#known-limitations) before relying on a feature.
>
> **Capture privacy.** Build 112 removes the temporary screenshot and recording upload code. Local saving and ordinary macOS sharing remain available. Check the destination before sending a file.

Alder is an independent fork of [Vorssaint 3.4.7](https://github.com/vorssaint/vorssaint-utils/tree/v3.4.7). The original developers do not maintain or endorse this port. See [credits](CREDITS.md) for attribution and [build notes](ALDER.md) for changes.

## Screenshots

<table>
<tr><th>Active timer</th><th>Window switcher</th></tr>
<tr><td width="50%" align="center"><img width="350" src="docs/screenshots/active-timer.png" alt="Alder menu bar with a running timer"></td><td width="50%" align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/window-switcher-dark.png"><img width="440" alt="Alder Window switcher settings" src="docs/screenshots/window-switcher-light.png"></picture></td></tr>
<tr><td>A one-hour Keep Awake session running in the menu bar. The panel offers quick extensions and a stop switch.</td><td>Choose window previews, large icons or a simple list when switching between apps.</td></tr>
</table>

[Explore the full gallery](docs/GALLERY.md)

The gallery contains 16 views, including light and dark examples. Screenshots show an isolated build with example settings. A visible control does not establish that its hardware integration has been tested.

## Feature guide

| What you want to do | Where to start | What to expect |
|---|---|---|
| Investigate a busy Mac | System Monitor | Compare CPU, memory, disk and network activity. Sensor availability varies by model. Missing readings do not mean zero. |
| Keep a download running | Keep Awake | Start a timed session with the lid open. Check the countdown in the menu bar and stop early when finished. |
| Organize a workspace | Window Layout and Window Switcher | Snap windows into place, then switch using a list, icons or previews. Try icons first if you prefer to avoid screen access. |
| Find an open window | Dock Preview | Hover over an app to inspect its windows. Thumbnail access requires screen recording permission. |
| Reduce repeated typing | Text Snippets, clipboard history and Shelf | Store reusable text or hold copied items for later. Review [local storage](docs/PRIVACY.md) before enabling clipboard history. |
| Trigger actions quickly | Command Bar, radial menu and Super Key | Choose a shortcut that does not conflict with Spotlight or your other utilities. Start with a single action. |
| Create a document in place | Alder New File | Enable the Finder extension and open the context menu in a writable folder. [Template provenance](Resources/FinderNewFileTemplates/README.md) covers supported formats. |
| Adjust sound | Volume Mixer and equalizer | Per-app sound processing may require system audio access. A microphone grant is separate. |
| Capture an explanation | Screenshot and recorder | Test with an empty document, save locally and inspect the file before sharing. Leave microphone capture off unless needed. |
| See activity at a glance | Dynamic Island | Configure media, timers or calendar information. Calendar access is optional. Online artwork and lyrics may disclose track information. |
| Review storage | Cleaner and uninstaller | Inspect every proposed path and keep backups. Deletion workflows have limited test coverage. |

### First session

1. Open Alder and look for the Alder icon in the menu bar. Open Settings and browse the feature library.
2. Start with the monitor and a short Keep Awake session. Stop the timer from the panel and confirm it clears.
3. Enable features one at a time. When macOS prompts for access, check the [permission table](#permissions) and decline anything you do not plan to use.
4. Try a window shortcut on a disposable document. If another utility handles the same shortcut, change one binding and test again.

## Tested hardware

| | |
|---|---|
| Hardware | Intel Mac with an integrated GPU |
| OS | macOS 15.7.7 |
| Build | 112 (`CFBundleShortVersionString` 3.4.7), `local.alder.intel` |
| Binaries | `x86_64` only: the app, the New File Finder extension, the Now Playing library |

Other Intel Macs and macOS 14 have not been tested. Apple silicon is not supported by this build. Post-15 macOS releases may drop or change Intel hardware APIs.

## What is different from Vorssaint 3.4.7

- **Intel-only build.** The Swift app, the C GIF codec, the Finder extension and the Now Playing library are compiled for `x86_64` with deployment target macOS 14. Use the Intel scripts in this repository.
- **Own identity.** New name, new app icon and menu bar icon (drawn in code by `icon.py`), bundle identifier `local.alder.intel`, helper identifiers under that prefix, and separate preferences. There is no migration from Vorssaint settings.
- **Read-only sensors and no fan control.** Alder ships without the privileged fan helper. Fan speeds are shown read-only when the SMC exposes them; manual fan speeds, curves and writes are disabled. The AppleSMC client only reads. Intel temperature selection prefers per-core keys (`TC1C`…) and falls back to CPU-region keys (`TC0P`, `TCBC`…).
- **No self-update.** The upstream updater is disconnected: there are no update checks, no update feed requests and no installer. Replace the app manually.
- **Finder extension naming.** The New File extension is shown as `Alder New File` (`Alder · <localized name>` in the Finder menu) in all 18 languages, using the same name table as its bundle display name.
- **Self-protection.** Cleaner, uninstaller and the app-updates helper treat Alder's own bundle and helpers as protected, as upstream does for its own.
- **No feedback to upstream.** Alder has no feedback service and never sends to Vorssaint's. The feedback form, its Settings card, the menu panel button and the Command Bar actions appear only if an Alder-owned endpoint is configured in the app's Info.plist (`AlderFeedbackEndpoint`); without it feedback is unavailable. See [Network behaviour](#network-behaviour) before sharing captures.

## Install on an Intel Mac

This source preview needs macOS 14 or later and Apple's standalone [Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools). The tested toolchain is Swift 6.1 with the macOS 15.4 SDK. Run `xcode-select --install` first if the tools are missing.

### Why a local build is needed

This preview distributes source. Finder cannot launch source code. Apple’s Swift and Clang compilers turn it into a native app, a media adapter and a Finder extension. The scripts select the standalone Command Line Tools directory directly so different Xcode selections do not silently change the build. A full Xcode installation by itself may leave that directory missing.

The installer uses the built-in `codesign` tool to sign the nested components and then the app. This lets macOS check that the bundle has stayed intact since assembly. An ad-hoc signature provides no verified publisher identity. A future drag-and-drop release would need a separate [Developer ID distribution process](https://developer.apple.com/developer-id/). Never send anyone your Apple ID, developer certificate, signing key or passwords to install Alder.

| Goal | Command | What changes |
|---|---|---|
| Check compatibility | `zsh install.sh --check` | Reports the toolchain and checks inputs. Does not compile or launch Alder. |
| Try a separate build | `zsh install.sh --build-only` | Creates `dist/Alder.app` inside this folder. Useful when another copy is installed. |
| Install for this user | `zsh install.sh` | Creates `~/Applications/Alder.app`. The per-user folder avoids writing to system Applications. |

### From a GitHub ZIP

1. Choose the revision you intend to review. On GitHub select **Code → Download ZIP**. Unzip the download in Finder.
2. Open the extracted folder and confirm that `install.sh`, `Sources` and `Resources` are together. Review the installer and the scripts it invokes. Keep the complete folder together.
3. Open Terminal, type `cd ` with a trailing space, drag the extracted folder into Terminal and press Return. This also handles spaces in the folder name.
4. Run the check below. It prints the Swift toolchain and SDK path and checks hardware, OS and inputs. A passing result does not guarantee compilation.

```sh
zsh install.sh --check
```

5. Run the installer from that same folder. Leave Terminal open until you see **Alder is ready at** followed by a path. One test build took about 15 minutes. Build time varies with CPU load and cooling.

```sh
zsh install.sh
```

The installer checks the Mac, compiles the app, Finder extension and media library, signs them locally, and verifies the result. Allow several minutes. Open **Alder** from your home folder’s **Applications** directory (`~/Applications/Alder.app`). The app uses the menu bar. Only grant permissions to features you choose to use.

- No administrator password, Apple developer account, Homebrew or Python is needed for installation. The icon assets are included.
- `zsh install.sh --check` checks prerequisites without building. `zsh install.sh --build-only` writes `dist/Alder.app` instead of installing.
- The installer refuses to overwrite an existing Alder. To update, build with `--build-only`, quit the existing app, keep a backup and use Finder to replace it in the same folder. Keep only one active copy.
- The signature is ad hoc. It is for local use and can change when you rebuild. Do not redistribute locally built copies as trusted, notarized releases.

### From GitHub Desktop

1. On the repository page choose **Code → Open with GitHub Desktop**. Select an empty local destination and clone. Cloning keeps the source history so you can compare revisions later.
2. In Desktop choose **Repository → Show in Finder**. Open Terminal in that folder using step 3 above. Review the selected branch and files before running code.
3. Run the check, then choose one build command from the table. Pulling new source later does not update the installed application. Rebuild and follow the update steps.

### What the four installer stages do

1. **Check Intel support.** The sensor and topology checks exercise CPU sampling. They catch incompatible hardware before the long Swift compilation.
2. **Build the application.** The compiler uses a temporary workspace to isolate generated objects and module caches. The overlay handles duplicate Swift headers without modifying your SDK.
3. **Build integrations.** Finder needs a separate extension for its context menu. The media adapter supplies Now Playing integration. Packaging them does not grant access to other apps.
4. **Assemble and verify.** The installer checks the executable architecture and signatures before moving the app. It stops when the destination already exists to protect a working copy. No launch, login item or feature permission is required during installation.

### Verify a local build

For the default installation, run the following commands. For a trial build, substitute `dist/Alder.app` in the first line.

```sh
app="$HOME/Applications/Alder.app"
file "$app/Contents/MacOS/Alder"
/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Contents/Info.plist"
codesign --verify --deep --strict --verbose=2 "$app"
```

Expect an x86_64 executable and build number 112 for this revision. Signature verification checks the bundle's integrity. It cannot establish the publisher's identity. Review the source before building. If macOS blocks a copy, stop and verify its origin. Leave system security protections enabled.

### Update or roll back

Alder does not fetch its own updates. A separate feature can look for updates to other applications.

1. Back up important settings and data with the app closed. Keep a backup of the working bundle outside active Applications folders.
2. Use a fresh source folder and run `zsh install.sh --build-only`. Verify `dist/Alder.app` as described above.
3. Quit the running copy. Replace the old bundle in its original folder with Finder. Do not run both copies together.
4. Launch from the final location. Recheck permissions, login item and Finder extension. Test your usual shortcuts.
5. If you need to revert, quit Alder and restore the previous bundle. Restore data from the matching backup if needed. Older versions may not understand newer preferences.

### Manual build for contributors

Use Python 3 and Pillow only to regenerate artwork with `icon.py`. The test generator also uses Python 3.

From the extracted source directory (`Alder/` inside the archive) run, in order:

```sh
zsh checks.sh      # Intel topology, temperature-selection and live CPU checks
zsh intel.sh       # the app binary (build/AlderIntel)
zsh extras.sh      # the New File Finder extension and the Now Playing library
zsh assemble.sh    # stages Alder.app, signs it ad-hoc, prints its path
cat build/latest
```

`assemble.sh` prints a staged `Alder.app` path and records it in `build/latest`. The bundle is ad-hoc signed locally (`codesign -s -`), not Developer ID signed and not notarized. Copy it to `/Applications` yourself or run it from the staged location.

#### Compiler troubleshooting

- Run one Swift compile at a time, and use a fresh `build/cache` after a failed or interrupted compile. A stale or damaged module cache produces unrelated errors such as `type 'OperationQueue?' has no member 'main'` or `NSAttributedString has no member 'append'`. If that happens, delete `build/cache` and rebuild all three steps.
- This toolchain has a duplicate `SwiftBridging` declaration. `overlay.sh` uses a virtual file overlay and a physical cache path to work around it; no SDK file is edited.

### Tests

```sh
zsh tests.sh                           # build and run the full suite
zsh tests.sh --list                    # compiles the test runner and lists the suites
build/metrics-tests --suite=keep-awake # run one suite (55 suites in total)
zsh qa.sh                              # GUI smoke test; needs a staged app and a desktop session
```

The suites use synthetic data and simulated services alongside live framework, timing and layout checks. Run them in a logged-in desktop session on an idle machine, especially the recorder suite. A passing suite cannot establish that a permission prompt or external device works on your Mac.

## Permissions

Every permission is optional and requested only when a feature you enabled needs it. Deny one and that feature stays off or falls back; the rest of the app keeps working. You can review or revoke grants in System Settings › Privacy & Security at any time. The [permissions guide](docs/PERMISSIONS.md) explains each one; the table below is the summary.

| Permission | Optional | Powers |
|---|---|---|
| Accessibility | Yes | Scroll direction, Window Layout, app and window switcher, Dock Preview, Dock click to minimize, middle click, paste as plain text, Finder cut and paste, quit on close, radial menu key actions, optional notch notification mirroring and keyboard feedback |
| Screen Recording | Yes | Switcher and Dock preview thumbnails and titles, screenshots, copy text from screen, magnifier in the color picker, screen recordings and Mac sound in audio-only recordings |
| System Audio Recording | Yes | Volume Mixer, live equalizer, recorder when recording Mac sound |
| Microphone | Yes | Microphone track in audio-only and screen recordings, only when you turn it on |
| Camera | Yes | Camera preview mirror, floating or in the notch |
| Calendars | Yes | Upcoming appointments in the notch (read-only) |
| Bluetooth | Yes | Accessory battery levels, optional accessory alerts in the notch, Bluetooth on sleep |
| Files and Folders | Yes | Monitoring downloads in a folder you choose |
| Notifications | Yes | Keep awake, battery and Monitor alerts |
| Full Disk Access | Yes | Deeper uninstaller scan and the optional cleanup offer for apps moved to the Trash |
| Administrator (one time) | Yes | Closed-lid keep-awake (`pmset disablesleep`); asks for a password each time, or offers a one-time sudoers rule limited to that single command |
| Automation | Yes | Finder actions and supported music playback controls |
| App Management | Yes | Installing, updating or removing apps through the Homebrew manager, App updates and the disk image installer |

Rebuilding or replacing the ad-hoc signed app changes its code signature, so macOS may ask you to grant optional permissions again.

### Choosing permissions safely

Start with system monitoring and a timed Keep Awake session with the lid open. Granting every permission in advance is unnecessary. The [permission guide](docs/PERMISSIONS.md) explains what each feature reads or controls.

- **Window control and previews are separate.** Accessibility lets Alder act on windows and input. Screen recording lets it read visible pixels. Use an icon-only switcher if you do not want thumbnails.
- **Audio sources are separate.** Recording computer sound does not require capturing your voice. Keep the microphone off unless you intend to include it.
- **File access has a scope.** Choose a specific folder when prompted. Skip deeper cleanup if you do not want to grant Full Disk Access. Back up files before trying removal tools.
- **Closed-lid behaviour changes a system power setting.** The ordinary timer needs no administrator access. Leave the lid-open mode selected if you do not want elevated changes. Disable closed-lid mode before uninstalling.
- **Revoke access** under System Settings → Privacy & Security. Select the relevant category, switch off Alder and reopen it. A dependent feature may stop working while unrelated tools remain available.

## Network behaviour

Alder operates no servers of its own. There is no account, subscription, telemetry, analytics, crash reporting or tracking, and no automatic update check. The app contacts the network only through the features below, and each one is described in more detail in the privacy guide.

**Feedback and captures.** This source ships without a feedback endpoint. Both temporary link creators reject requests before making a connection. Old preferences cannot re-enable them. If a previous build saved link records, the link list remains available so you can explicitly request deletion from the original service. Removing the app does not revoke an existing remote link. A macOS Share extension or another application may transmit a file you give it.

Connections made by features you choose to use:

1. **Speed test** (Network section), only when you start a test: `speed.cloudflare.com` for latency and throughput.
2. **Online lyrics lookup**, only after you enable it: the current song's title, artist, album and duration go to `lrclib.net`; if matching fails, artist names and album titles may go to `musicbrainz.org` to verify aliases. No account or listening history is sent.
3. **Covers for Firefox-based browsers**, only after you turn it on: a song's video thumbnail comes from `i.ytimg.com` (video ID only); without a matching YouTube tab, the title, artist and your Mac's region go to `itunes.apple.com`, and artwork is loaded from `mzstatic.com`. Requests use an ephemeral session without cookies and reject redirects.
4. **AI Agents**, off on new setups until you enable it: while it is on, the public model price list is downloaded from `raw.githubusercontent.com/vorssaint/vorssaint-utils/main/Resources/agent-prices.json` at most once a day (a newer saved copy or the bundled list is used when this fails; turn it off with Keep prices up to date). The section also runs the local Claude Code and Codex command-line tools, which contact their own providers with their own sign-in that Alder never reads.
5. **App updates**, only with the feature enabled and when its sources are enabled: the Homebrew source runs the local `brew` command; the App Store source sends store or bundle identifiers and your region to `uclient-api.itunes.apple.com` / `itunes.apple.com`; the Online source checks the update URLs declared inside installed apps (often `github.com` or the developer's release host) and downloads the public catalog from `formulae.brew.sh`. Checks run when you open the list or press Check now, and on a schedule only if you set one.
6. **Homebrew manager**, only when you use it: runs the local `brew` command (which may contact Homebrew, GitHub and package vendor hosts) and reads popularity badges from `formulae.brew.sh`.
7. **Radial menu favicons**, only on an explicit request for a website you added: fetches that site's favicon.
8. **Music artwork and metadata** for the Dynamic Island: lookups against Apple's public catalog (`itunes.apple.com`) and artwork hosts (`mzstatic.com`, `i.ytimg.com`), as described in [docs/PRIVACY.md](docs/PRIVACY.md).

The privacy guide also covers external AI command-line tools and their own provider connections. The full explanation of what is read, kept and sent is in [docs/PRIVACY.md](docs/PRIVACY.md).

## Known limitations

- **Intel only.** Apple silicon Macs need the upstream Vorssaint release.
- **Verified on one Mac and one OS version.** The hardware family, OS and build are listed under [Tested hardware](#tested-hardware). Camera, microphone, screen capture, Accessibility-gated actions, file deletion, external sharing, sign-in and permission-dependent workflows have not been validated end to end by this project.
- **Fan control is unavailable.** No privileged helper is installed and no fan speed is ever written. Fan RPM is read-only.
- **No automatic updates.** Check for a newer Alder build manually. Do not run the upstream updater; it would try to install an Apple silicon release.
- **No built-in feedback destination.** Feedback is hidden until the Alder project configures its own endpoint via `AlderFeedbackEndpoint` in `Resources/Info.plist`.
- **Ad-hoc signature.** macOS Gatekeeper or a rebuild can require re-granting permissions. There is no Developer ID signature or notarization.
- **Post-macOS-15 features are absent on this OS.** Features gated to macOS 26/27 (for example the macOS 27 AirPlay routing) do not appear on older systems; that is upstream behaviour, not specific to Alder.
- **Document compatibility.** The optional Finder extension uses [MIT-licensed MenuWish templates](Resources/FinderNewFileTemplates/README.md). Test a blank document in your editor before relying on older iWork versions.

## Troubleshooting

| Symptom | What to check |
|---|---|
| Terminal cannot find install.sh | Run `pwd` and `ls install.sh`. Change into the extracted project folder, not its parent or the ZIP file. |
| The check reports missing tools | The scripts use `/Library/Developer/CommandLineTools` directly. Install the standalone tools, wait for installation to finish and retry the check. |
| The check succeeds but Swift fails | Compare the Swift and SDK versions with the tested versions above. Capture the first compiler error. Use a fresh extraction and run only one build at a time. |
| Existing app left untouched | Check both Applications folders and the source folder's `dist` directory. Use the update procedure above. |
| No main window appears | Look in the menu bar. Check Activity Monitor for Alder before opening a second copy. |
| A shortcut works but thumbnails are blank | Accessibility and screen capture are separate grants. Check the exact copy in Privacy & Security, then quit and reopen it. |
| Finder has no New File entry | Check the Finder extension in System Settings, confirm only one copy is active and try a local folder you own. |
| Fan controls are missing | RPM display depends on the SMC. Alder cannot change fan speeds. |
| A new build asks for permissions again | Local signatures can change. Review the app location and grant only the access you need. |

### Reporting a problem

Include the build number, macOS version, Intel model family, steps to reproduce, expected behaviour and actual result. For compiler problems include the first relevant error and Swift version. Replace usernames, home paths and private filenames with placeholders. [Security and disclosure](SECURITY.md) explains what to keep out of public issues.

## Uninstall

For a system-wide installation, substitute `/Applications` for `~/Applications` in these steps.

1. Turn off any feature that changed a system setting (closed-lid keep-awake, Space order, pointer acceleration, scroll direction, Super key mapping) or release it from Settings, and turn off the login item (System Settings › General › Login Items & Extensions) and the Finder extension (System Settings › General › Login Items & Extensions › Finder Extensions, or Finder › Settings › Extensions: uncheck **Alder New File**).
2. Quit Alder from the menu bar.
3. Run the detach helper from the installed bundle so the login item, sleep state and Space arrangement are restored:

   ```sh
   ~/Applications/Alder.app/Contents/MacOS/Alder --uninstall
   ```

4. Move `~/Applications/Alder.app` to the Trash. Grant or revoke its Privacy & Security entries in System Settings as you wish.
5. For optional data removal, use Finder → Go → Go to Folder to inspect the locations below. Back up anything you want to keep. Removing application support can permanently remove clipboard history and other stored data.

| Location | Contents |
|---|---|
| `~/Library/Application Support/local.alder.intel` | Local app data |
| `~/Library/Caches/local.alder.intel` | Caches, including recent captures |
| `~/Library/Preferences/local.alder.intel.plist` | App preferences |
| `~/Library/Preferences/local.alder.intel.finder-new-file-menu.plist` | Finder menu preferences |
| `~/Library/Saved Application State/local.alder.intel.savedState` | Saved window state |
| `~/.config/alder-intel` | Optional configuration files |

Files saved or exported elsewhere remain in their chosen folders.

## Contributing

Use the manual build steps above. The app source lives in `Sources/Vorssaint` to keep upstream comparisons practical. Intel checks live in `IntelChecks.swift`. Historical build, signing and uninstall scripts under `Tests/Fixtures/Upstream` are text inputs for regression tests. Never run them to install or remove Alder.

Keep pull requests focused. Describe the user-visible change, include regression coverage and list the hardware and macOS version used. For UI changes include light and dark screenshots with synthetic content. Preserve attribution and include the source and license of new assets. Review the staged diff before submitting.

## Documentation

- [Privacy](docs/PRIVACY.md) — what is read locally, what each connection sends
- [Permissions](docs/PERMISSIONS.md) — every macOS permission in plain words
- [Alder build notes](ALDER.md) — rebuild steps, changes, tested features
- [Credits and provenance](CREDITS.md) — what came from upstream and what is new

## License

[GPL-3.0-or-later](LICENSE), copyright 2026 Vorssaint and Alder contributors. The license covers the source code only; the upstream Vorssaint name, logo and look remain covered by [TRADEMARKS.md](TRADEMARKS.md), and Alder does not use them.
