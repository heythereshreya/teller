#!/usr/bin/env bash
# Prints the SHA-1 of the certificate Teller's builds should be signed with:
# an Apple Development certificate if you have one, otherwise
# "Teller Local Signing" (made by scripts/make-signing-cert.sh).
#
# Prints nothing if neither exists (for example on CI), and the build stays
# ad hoc signed.
set -euo pipefail

IDENTITIES="$(security find-identity -p codesigning 2>/dev/null || true)"

for NAME in '"Apple Development:' '"Teller Local Signing"'; do
    # A line looks like:  1) 0123ABCD... "Apple Development: Name (ABC123)"
    HASH="$(grep -F "${NAME}" <<<"${IDENTITIES}" | head -n 1 | awk '{print $2}' || true)"
    if [[ -n "${HASH}" ]]; then
        echo "${HASH}"
        exit 0
    fi
done
