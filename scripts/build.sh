#!/usr/bin/env bash
# Generates the Xcode project and builds Teller.app (Debug).
# The app lands in build/Build/Products/Debug/Teller.app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

scripts/bootstrap.sh
.tools/xcodegen/bin/xcodegen generate --quiet

xcodebuild \
    -project Teller.xcodeproj \
    -scheme Teller \
    -configuration Debug \
    -derivedDataPath build \
    -quiet \
    build
echo "Built build/Build/Products/Debug/Teller.app"
