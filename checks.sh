#!/bin/zsh
set -eu
cd "${0:A:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
source ./overlay.sh
mkdir -p build/cache
xcrun swiftc "${compat[@]}" -Onone -whole-module-optimization -target x86_64-apple-macosx14.0 -sdk "$(xcrun --show-sdk-path)" Sources/Vorssaint/Services/Metrics/{CPUCoreSampler,TemperatureSensorSelector}.swift IntelChecks.swift -o build/IntelChecks
build/IntelChecks
