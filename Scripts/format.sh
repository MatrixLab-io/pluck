#!/bin/bash
# Formats all Swift files. With --check, only reports problems (used by CI).
set -euo pipefail
cd "$(dirname "$0")/.."
FILES=(Package.swift PluckCore/Package.swift Pluck PluckCore/Sources PluckCore/Tests)
if [[ "${1:-}" == "--check" ]]; then
  swift format lint --strict --recursive "${FILES[@]}"
else
  swift format --in-place --recursive "${FILES[@]}"
fi
