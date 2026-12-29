#!/bin/zsh
set -eu
cd "${0:A:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
source ./overlay.sh
common=(-Onone -whole-module-optimization -target x86_64-apple-macosx14.0 -sdk "$(xcrun --show-sdk-path)")
xcrun swiftc "${compat[@]}" "${common[@]}" -parse-as-library -application-extension -emit-executable \
  Sources/FinderNewFileExtension/FinderNewFileExtension.swift \
  Sources/Vorssaint/Core/FinderNewFile{Support,Strings}.swift \
  -framework AppKit -framework FinderSync -Xlinker -e -Xlinker _NSExtensionMain -o build/VorssaintFinderNewFile
xcrun swiftc "${compat[@]}" "${common[@]}" -emit-library -module-name VorssaintNowPlaying \
  Sources/NowPlayingAdapter/*.swift Sources/Vorssaint/Services/Notch/NotchPlayback{Source,Command}.swift \
  -o build/libVorssaintNowPlaying.dylib
