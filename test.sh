#!/bin/sh
set -eu
cd "$(dirname "$0")"

mkdir -p build/ModuleCache
xcrun swiftc -j 2 -swift-version 5 -parse-as-library -target "$(uname -m)-apple-macosx13.0" \
    -module-cache-path build/ModuleCache \
    Sources/KeepAwake.swift Sources/Strings.swift Tests/KeepAwakeTests.swift \
    -o build/KeepAwakeTests
build/KeepAwakeTests
