#!/bin/zsh
set -eu
cd "${0:A:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
source ./overlay.sh
sed -n '/^enum SMCValueCodec/,$p' Sources/Vorssaint/Services/FanControl/FanControlSupport.swift >build/Codec.swift
xcrun swiftc "${compat[@]}" -Onone -whole-module-optimization -target x86_64-apple-macosx14.0 -sdk "$(xcrun --show-sdk-path)" Sources/Vorssaint/Services/SystemMonitor/SMCClient.swift build/Codec.swift ReadSensors.swift -o build/ReadSensors
build/ReadSensors
