#!/bin/bash
# Picks a stable code signing identity for local builds, so macOS keeps the
# Screen Recording grant between builds. Uses Apple Development if present,
# otherwise creates a self-signed "Pluck Dev" certificate in the login keychain.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NAME="Pluck Dev"
identities="$(security find-identity -p codesigning)"

if apple="$(grep -oE '"Apple Development: [^"]+"' <<<"$identities" | head -1 | tr -d '"')" && [[ -n "$apple" ]]; then
  NAME="$apple"
elif ! grep -q "\"$NAME\"" <<<"$identities"; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  cat > "$tmp/cert.conf" <<CONF
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = $NAME
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CONF
  pass="$(/usr/bin/openssl rand -hex 16)"
  /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -config "$tmp/cert.conf" \
    -keyout "$tmp/key.pem" -out "$tmp/cert.pem" 2>/dev/null
  /usr/bin/openssl pkcs12 -export -name "$NAME" -inkey "$tmp/key.pem" -in "$tmp/cert.pem" \
    -out "$tmp/cert.p12" -passout "pass:$pass"
  security import "$tmp/cert.p12" -k "$(security login-keychain | tr -d ' "')" -P "$pass" -T /usr/bin/codesign
fi

echo "CODE_SIGN_IDENTITY = $NAME" > "$ROOT/Config/Local.xcconfig"
echo "Signing identity: $NAME"
