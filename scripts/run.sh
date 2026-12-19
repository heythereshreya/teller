#!/usr/bin/env bash
# Builds Teller, quits any copy already running, and opens the new build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

scripts/build.sh
osascript -e 'tell application id "com.tellerapp.Teller" to quit' 2>/dev/null || true
open build/Build/Products/Debug/Teller.app
echo "Teller is running. Look for the ear icon in the menu bar."
