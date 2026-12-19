#!/usr/bin/env bash
# Generates the Xcode project and builds Teller.app (Debug).
# The app lands in build/Build/Products/Debug/Teller.app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

scripts/bootstrap.sh
.tools/xcodegen/bin/xcodegen generate --quiet

SIGNING_SETTINGS=()
while IFS= read -r setting; do
    SIGNING_SETTINGS+=("${setting}")
done < <(scripts/signing.sh)
if [[ ${#SIGNING_SETTINGS[@]} -eq 0 ]]; then
    echo "No Apple Development certificate found; signing ad hoc." >&2
    echo "macOS may forget Teller's permissions after each rebuild." >&2
fi

xcodebuild \
    -project Teller.xcodeproj \
    -scheme Teller \
    -configuration Debug \
    -derivedDataPath build \
    -quiet \
    build \
    ${SIGNING_SETTINGS[@]+"${SIGNING_SETTINGS[@]}"}
echo "Built build/Build/Products/Debug/Teller.app"
