#!/bin/sh
# Renders Poopsweeper's vector art (App/Sources/Art) to PNGs on macOS:
#   - App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png  (opaque, 1024x1024)
#   - Art/previews/sprites-light.png, Art/previews/sprites-dark.png      (review sheets)
#
# Usage (from anywhere):  Tools/ArtRenderer/render.sh
# Needs only the Swift toolchain from Xcode or the Command Line Tools (macOS 14+).
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

swiftc -O -parse-as-library \
  "$ROOT/Tools/ArtRenderer/ArtRenderer.swift" \
  "$ROOT/App/Sources/Theme/Palette.swift" \
  "$ROOT/App/Sources/Theme/Theme.swift" \
  "$ROOT"/App/Sources/Art/*.swift \
  -o "$BUILD/art-renderer"

"$BUILD/art-renderer" "$ROOT"
