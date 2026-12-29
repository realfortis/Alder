#!/bin/zsh
set -eu
cd "${0:A:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
source ./overlay.sh
mkdir -p build/cache
sdk=$(xcrun --show-sdk-path)
target=x86_64-apple-macosx14.0
for file in Sources/RecorderGIFCodec/{RecorderGIFCodec.c,vendor/cgif/cgif_raw.c}; do
  if [[ -f build/$file:t.o && build/$file:t.o -nt $file ]]; then continue; fi
  xcrun clang -O2 -target "$target" -isysroot "$sdk" -c "$file" -o build/$file:t.o
done
xcrun swiftc "${compat[@]}" -Onone -whole-module-optimization -num-threads 4 -target "$target" -sdk "$sdk" -I Sources/VMStatisticsCompat -I Sources/HIDEventSystem -I Sources/CoreAudioTapCompat -I Sources/RecorderGIFCodec Sources/Vorssaint/**/*.swift build/*.c.o -o build/AlderIntel
