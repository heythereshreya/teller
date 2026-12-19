#!/usr/bin/env bash
# Creates a self-signed code-signing certificate named "Teller Local Signing"
# in your login keychain. Run it once per Mac. It doesn't need Xcode or an
# Apple ID.
#
# Why: macOS ties permissions like Screen Recording to an app's signature.
# Ad hoc builds get a new signature every time, so permissions never stick.
# Signing every build with this one certificate keeps them.
#
# macOS asks for your login password once, to let this certificate sign code.
set -euo pipefail

NAME="Teller Local Signing"
KEYCHAIN="${HOME}/Library/Keychains/login.keychain-db"

if security find-certificate -c "${NAME}" "${KEYCHAIN}" >/dev/null 2>&1; then
    echo "\"${NAME}\" already exists. Nothing to do."
    exit 0
fi

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

cat >"${WORK}/cert.conf" <<CONF
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = ${NAME}
[ext]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CONF

# A random password only protects the temporary .p12 file below.
PASSWORD="$(openssl rand -hex 16)"

openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -config "${WORK}/cert.conf" \
    -keyout "${WORK}/key.pem" -out "${WORK}/cert.pem" 2>/dev/null
openssl pkcs12 -export \
    -inkey "${WORK}/key.pem" -in "${WORK}/cert.pem" \
    -name "${NAME}" -passout "pass:${PASSWORD}" \
    -out "${WORK}/teller.p12"

# -T lets codesign use the key without asking each time.
security import "${WORK}/teller.p12" -k "${KEYCHAIN}" \
    -P "${PASSWORD}" -T /usr/bin/codesign

echo "Asking macOS to trust \"${NAME}\" for code signing (enter your password)..."
security add-trusted-cert -r trustRoot -p codeSign -k "${KEYCHAIN}" "${WORK}/cert.pem"

echo "Created \"${NAME}\". Rebuild Teller with scripts/run.sh."
