#!/bin/sh
# Regenerates Artwork/StayLit.png and Resources/StayLit.icns from source.
set -eu
cd "$(dirname "$0")/.."

mkdir -p build/ModuleCache build/icons
xcrun swiftc -j 2 -swift-version 5 -parse-as-library -module-cache-path build/ModuleCache \
    Sources/StatusIcon.swift scripts/draw-icons.swift -o build/draw-icons
build/draw-icons build/icons
iconutil -c icns build/icons/StayLit.iconset -o Resources/StayLit.icns
echo "Wrote Artwork/StayLit.png and Resources/StayLit.icns (menu bar preview: build/icons/menubar.png)"
