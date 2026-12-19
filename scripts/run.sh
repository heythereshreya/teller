#!/usr/bin/env bash
# Builds Teller, quits any copy already running, and opens the new build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

scripts/build.sh
# Quit the running copy and wait up to 10 seconds for it to exit, so `open`
# doesn't race against it.
osascript -e 'tell application id "com.tellerapp.Teller" to quit' 2>/dev/null || true
for _ in $(seq 1 20); do
    pgrep -xq Teller || break
    sleep 0.5
done
if pgrep -xq Teller; then
    echo "The old Teller is still running. Quit it from its menu and run this again." >&2
    exit 1
fi

open build/Build/Products/Debug/Teller.app
echo "Teller is running. Look for the ear icon in the menu bar."
