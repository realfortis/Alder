#!/bin/zsh
set -eu
cd "${0:A:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
cp Resources/AlderIcons/{AppIcon.icns,BrandMark.png,MenuBarIcon.png,MenuBarIcon@2x.png} build/
stage=$(mktemp -d "$PWD/build/stage.XXXXXXXX")
app="$stage/Alder.app"
bundle="$app/Contents"
res="$bundle/Resources"
mkdir -p "$bundle"/{MacOS,Frameworks,Resources}
cp build/AlderIntel "$bundle/MacOS/Alder"
cp Resources/Info.plist "$bundle/"
cp TRADEMARKS.md "$res/"
cp LICENSE "$res/LICENSE"
cp Sources/RecorderGIFCodec/vendor/cgif/LICENSE "$res/cgif-LICENSE.txt"
cp build/{AppIcon.icns,BrandMark.png,MenuBarIcon*.png} Resources/agent-prices.json "$res/"
cp -R Resources/{*.lproj,FinderNewFileTemplates,Images,Gifs} "$res/"
if [[ -f build/libVorssaintNowPlaying.dylib ]]; then
    cp Resources/now-playing.pl "$res/"
    cp build/libVorssaintNowPlaying.dylib "$bundle/Frameworks/"
fi
if [[ -f build/VorssaintFinderNewFile ]]; then
    ext="$bundle/PlugIns/VorssaintFinderNewFile.appex"
    mkdir -p "$ext/Contents/"{Resources,MacOS}
    cp build/VorssaintFinderNewFile "$ext/Contents/MacOS/"
    cp Resources/FinderNewFileExtension/Info.plist "$ext/Contents/"
    cp -R Resources/FinderNewFileExtension/*.lproj "$ext/Contents/Resources/"
fi
if [[ -d "$bundle/PlugIns" ]]; then
    codesign -f -s - --entitlements Resources/FinderNewFileExtension/Entitlements.plist "$ext"
fi
for lib in "$bundle"/Frameworks/*.dylib(N); do
    codesign -f -s - --identifier local.alder.intel.now-playing "$lib"
done
codesign -f -s - "$app"
codesign --verify --deep --strict --verbose=2 "$app"
file "$bundle"/MacOS/Alder "$bundle"/Frameworks/*.dylib(N) "$bundle"/PlugIns/*/Contents/MacOS/*(N)
echo "$app" >build/latest
