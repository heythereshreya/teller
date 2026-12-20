#!/usr/bin/env bash
# Runs the same checks as CI: formatting, core logic tests, app build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

echo "Checking formatting..."
xcrun swift-format lint --strict --recursive App TellerCore

echo "Testing TellerCore..."
swift test --package-path TellerCore

echo "Building the app..."
scripts/build.sh
