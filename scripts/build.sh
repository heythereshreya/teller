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

APP="build/Build/Products/Debug/Teller.app"

# Xcode signs ad hoc (see project.yml). Re-sign with a stable certificate when
# there is one, so macOS keeps Teller's permissions across rebuilds.
IDENTITY="$(scripts/signing.sh)"
if [[ -n "${IDENTITY}" ]]; then
    # Sign nested code first: the hardened runtime refuses to load a library
    # signed by a different certificate than the app.
    while IFS= read -r -d '' nested; do
        codesign --force --options runtime --timestamp=none \
            --sign "${IDENTITY}" "${nested}"
    done < <(find "${APP}/Contents" \( -name '*.dylib' -o -name '*.framework' \) -print0)
    codesign --force --options runtime --timestamp=none \
        --entitlements App/Teller.entitlements \
        --sign "${IDENTITY}" "${APP}"
    codesign --verify --strict "${APP}"
    echo "Signed with certificate ${IDENTITY}."
else
    echo "No signing certificate found; Teller is signed ad hoc." >&2
    echo "Run scripts/make-signing-cert.sh once so permissions survive rebuilds." >&2
fi

echo "Built ${APP}"
