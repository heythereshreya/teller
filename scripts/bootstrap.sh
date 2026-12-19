#!/usr/bin/env bash
# Downloads the pinned XcodeGen into .tools/, checking its checksum.
# Safe to run more than once.
set -euo pipefail

VERSION="2.49.1"
SHA256="85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b"
URL="https://github.com/yonaskolb/XcodeGen/releases/download/${VERSION}/xcodegen.zip"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS="${ROOT}/.tools"
BIN="${TOOLS}/xcodegen/bin/xcodegen"

if [[ -x "${BIN}" ]] && [[ "$("${BIN}" --version)" == *"${VERSION}"* ]]; then
    exit 0
fi

echo "Downloading XcodeGen ${VERSION}..."
mkdir -p "${TOOLS}"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT
ZIP="${WORK}/xcodegen.zip"
curl --fail --silent --show-error --location --output "${ZIP}" "${URL}"
echo "${SHA256}  ${ZIP}" | shasum -a 256 --check --quiet
rm -rf "${TOOLS}/xcodegen"
unzip -q "${ZIP}" -d "${TOOLS}"
echo "XcodeGen ready at ${BIN}"
