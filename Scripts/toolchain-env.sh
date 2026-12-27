# Sourced by the other scripts. Fills SWIFT_FLAGS with whatever this toolchain
# needs; with full Xcode selected it stays empty.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SWIFT_FLAGS=()
DEV_DIR="$(xcode-select -p)"

if [[ "$DEV_DIR" == */CommandLineTools ]]; then
  # From SDK 27, SwiftUI's @State is a macro whose plugin ships only with Xcode.
  # Use the newest older SDK, where it is still a property wrapper.
  sdk="$(ls -d "$DEV_DIR"/SDKs/MacOSX{14,15,26}.*.sdk 2>/dev/null | sort -V | tail -1 || true)"
  [[ -n "$sdk" ]] || { echo "error: no macOS 14-26 SDK found; install Xcode" >&2; exit 1; }
  export SDKROOT="$sdk"
  SWIFT_FLAGS+=(--sdk "$sdk")

  # Some upgraded Command Line Tools keep a stale *.private.swiftinterface that
  # breaks every Package.swift. Point SwiftPM at a copy without it.
  api="$DEV_DIR/usr/lib/swift/pm/ManifestAPI"
  if compgen -G "$api/PackageDescription.swiftmodule/*.private.swiftinterface" >/dev/null; then
    libs="$ROOT/.build/manifest-libs-$(stat -f %m "$api/libPackageDescription.dylib")"
    if [[ ! -d "$libs" ]]; then # build aside, then move, so parallel runs are safe
      mkdir -p "$libs.$$"
      cp -R "$api" "$libs.$$/"
      rm -f "$libs.$$"/ManifestAPI/PackageDescription.swiftmodule/*.private.swiftinterface
      mv -n "$libs.$$" "$libs"
    fi
    export SWIFTPM_CUSTOM_LIBS_DIR="$libs"
    SWIFT_FLAGS+=(-Xswiftc -plugin-path -Xswiftc "$DEV_DIR/usr/lib/swift/host/plugins/testing")
  fi
fi
