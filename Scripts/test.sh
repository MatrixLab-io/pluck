#!/bin/bash
# Runs the PluckCore tests, with or without full Xcode.
set -euo pipefail
source "$(dirname "$0")/toolchain-env.sh"
exec swift test --package-path "$ROOT/PluckCore" ${SWIFT_FLAGS[@]+"${SWIFT_FLAGS[@]}"} "$@"
