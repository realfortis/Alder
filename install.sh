#!/bin/zsh
# SPDX-License-Identifier: GPL-3.0-or-later
# Alder local Intel installer. Run from a reviewed checkout with zsh install.sh.
emulate -LR zsh
set -eu -o pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd "${0:A:h}"
die() { print -u2 -- "$1"; exit 1; }
case "${1:-}" in
  --help) print 'Usage: zsh install.sh [--build-only | --check]'; exit 0 ;;
  --check|--build-only|'') ;;
  *) die 'Use --help for options.' ;;
esac
(( $# <= 1 )) || die 'Only one option is accepted.'
(( EUID != 0 )) || die 'Run as your own user, without sudo.'
[[ $(uname -m) == x86_64 && $(sysctl -in sysctl.proc_translated 2>/dev/null || true) != 1 ]] || die 'Alder requires an Intel Mac.'
os=$(sw_vers -productVersion)
(( ${os%%.*} >= 14 )) || die 'Requires macOS 14 or newer.'
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
[[ -x "$DEVELOPER_DIR/usr/bin/swiftc" ]] || die 'Install Apple Command Line Tools with xcode-select --install, then rerun.'
xcrun swiftc --version
xcrun --show-sdk-path
files=(Sources Resources LICENSE TRADEMARKS.md IntelChecks.swift checks.sh intel.sh extras.sh assemble.sh overlay.sh)
for f in "${files[@]}" Resources/AlderIcons/{AppIcon.icns,BrandMark.png,MenuBarIcon.png,MenuBarIcon@2x.png}; do
  [[ -e "$f" && ! -L "$f" ]] || die "Missing or linked input: $f. Use the complete source archive."
done
[[ -z "$(find Sources Resources -type l -print -quit)" ]] || die 'Unexpected symbolic link in source or resources.'
mode=${1:-install}
[[ "$mode" != --check ]] || { print 'Prerequisite checks passed. Compilation has not been tested.'; exit 0; }
parent="$HOME/Applications"
if [[ "$mode" == --build-only ]]; then
  parent="$PWD/dist"
else
  [[ ! -e /Applications/Alder.app && ! -L /Applications/Alder.app ]] || die 'Alder already exists in /Applications. Use --build-only to review a new copy.'
fi
dest="$parent/Alder.app"
[[ ! -e "$dest" && ! -L "$dest" ]] || die "Existing app left untouched: $dest"
mkdir -p "$parent"
tmp=$(mktemp -d "$parent/.alder-build.XXXXXXXX")
trap '[[ -n "$tmp" && -d "$tmp" ]] && /bin/rm -rf -- "$tmp"' EXIT
trap 'exit 130' INT TERM HUP
cp -R "${files[@]}" "$tmp/"
cd "$tmp"
print '[1/4] Checking Intel support'
/bin/zsh checks.sh
print '[2/4] Compiling Alder. This may take several minutes.'
/bin/zsh intel.sh
print '[3/4] Building Finder extension and media adapter'
/bin/zsh extras.sh
print '[4/4] Signing locally and verifying the app'
/bin/zsh assemble.sh
app=$(cat build/latest)
[[ "$app" == "$PWD"/build/stage.*/Alder.app && -d "$app" ]] || die 'Unexpected staging path.'
for bin in "$app/Contents/MacOS/Alder" "$app/Contents/Frameworks/libVorssaintNowPlaying.dylib" "$app/Contents/PlugIns/VorssaintFinderNewFile.appex/Contents/MacOS/VorssaintFinderNewFile"; do
  [[ -f "$bin" ]] && file -b "$bin" | grep -q x86_64 || die "Missing Intel component: $bin"
done
codesign --verify --deep --strict "$app"
[[ ! -e "$dest" && ! -L "$dest" ]] || die 'Destination now exists. Stopping.'
mv -n "$app" "$dest"
[[ ! -e "$app" ]] || die 'Could not move the finished app.'
codesign --verify --deep --strict "$dest"
print "Alder is ready at $dest"
