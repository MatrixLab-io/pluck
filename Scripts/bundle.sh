#!/bin/bash
# Assembles build/Pluck.app with SwiftPM, for Macs without full Xcode.
# Asset and string catalogs need Xcode's compilers, so this build omits them;
# strings fall back to their English keys.
# Usage: Scripts/bundle.sh [debug|release]
set -euo pipefail
source "$(dirname "$0")/toolchain-env.sh"
CONFIG="${1:-debug}"
APP="$ROOT/build/Pluck.app"

setting() { # last value wins, as in Xcode
  cat "$ROOT/Config/Pluck.xcconfig" "$ROOT/Config/Local.xcconfig" 2>/dev/null |
    sed -nE "s/^$1 *= *(.*[^ ]) *$/\1/p" | tail -1
}

BUILD=(swift build --package-path "$ROOT" -c "$CONFIG" ${SWIFT_FLAGS[@]+"${SWIFT_FLAGS[@]}"})
"${BUILD[@]}"
BIN="$("${BUILD[@]}" --show-bin-path)/Pluck"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Pluck"
printf 'APPL????' > "$APP/Contents/PkgInfo"

plist="$(<"$ROOT/Pluck/Resources/Info.plist")"
plist="${plist//'$(EXECUTABLE_NAME)'/Pluck}"
plist="${plist//'$(PRODUCT_NAME)'/Pluck}"
for key in PRODUCT_BUNDLE_IDENTIFIER MARKETING_VERSION CURRENT_PROJECT_VERSION MACOSX_DEPLOYMENT_TARGET; do
  plist="${plist//"\$($key)"/$(setting "$key")}"
done
printf '%s\n' "$plist" > "$APP/Contents/Info.plist"
plutil -lint -s "$APP/Contents/Info.plist"

IDENTITY="$(setting CODE_SIGN_IDENTITY)"
[[ "$IDENTITY" != "-" ]] || echo "note: ad-hoc signed; run Scripts/setup-signing.sh to keep permissions between builds" >&2
codesign --force --options runtime --sign "$IDENTITY" "$APP"
codesign --verify --strict "$APP"
echo "Built $APP"
