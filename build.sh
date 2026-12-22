#!/bin/sh
set -eu
cd "$(dirname "$0")"

mkdir -p build/ModuleCache
stage=$(mktemp -d build/.bundle.XXXXXX)
trap 'rm -rf "$stage"' EXIT
app="$stage/StayLit.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

xcrun swiftc -j 2 -swift-version 5 -O -target "$(uname -m)-apple-macosx13.0" \
    -module-cache-path build/ModuleCache -file-prefix-map "$PWD=." Sources/*.swift \
    -o "$app/Contents/MacOS/StayLit"
strip -S -x "$app/Contents/MacOS/StayLit"

plutil -lint Resources/Info.plist
cp -X Resources/Info.plist "$app/Contents/Info.plist"
cp -X Resources/StayLit.icns "$app/Contents/Resources/StayLit.icns"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict "$app"
if [ -e build/StayLit.app ]; then mv build/StayLit.app "$stage/previous.app"; fi
mv "$app" build/StayLit.app
echo "Built build/StayLit.app"
