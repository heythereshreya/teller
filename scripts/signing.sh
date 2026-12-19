#!/usr/bin/env bash
# Finds the Apple Development certificate in the login keychain and prints
# xcodebuild settings that sign with it. A stable signature lets macOS keep
# Teller's permissions across rebuilds.
#
# Prints nothing if there is no such certificate (for example on CI), and the
# build then falls back to local ad hoc signing from project.yml.
set -euo pipefail

IDENTITY_LINE="$(security find-identity -v -p codesigning 2>/dev/null \
    | grep '"Apple Development:' | head -n 1 || true)"
if [[ -z "${IDENTITY_LINE}" ]]; then
    exit 0
fi

# The line looks like:  1) 0123ABCD... "Apple Development: Name (ABC123)"
HASH="$(awk '{print $2}' <<<"${IDENTITY_LINE}")"
NAME="$(sed -E 's/^[^"]*"([^"]+)".*$/\1/' <<<"${IDENTITY_LINE}")"

# The team ID is the certificate's organisational unit (OU).
TEAM="$(security find-certificate -c "${NAME}" -p 2>/dev/null \
    | openssl x509 -noout -subject -nameopt multiline 2>/dev/null \
    | awk -F' = ' '/organizationalUnitName/ {print $2; exit}')"
if [[ -z "${TEAM}" ]]; then
    echo "Found \"${NAME}\" but couldn't read its team ID; signing ad hoc." >&2
    exit 0
fi

echo "Signing with \"${NAME}\" (team ${TEAM})." >&2
printf '%s\n' "CODE_SIGN_IDENTITY=${HASH}" "DEVELOPMENT_TEAM=${TEAM}"
