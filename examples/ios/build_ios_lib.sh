#!/usr/bin/env bash
set -euo pipefail

# Cross-compile any isomorphic `.up` app into iOS Mach-O static libraries (`arm64` device,
# `arm64` Apple Silicon simulator, and `x86_64` Intel simulator) on Linux or macOS.
# On macOS with Xcode installed, also packages a universal `UpApp.xcframework`.
#
# Usage: ./examples/ios/build_ios_lib.sh <app.up> <out_dir>

APP_UP="${1:-examples/ios/ios_showcase.up}"
OUT_DIR="${2:-/tmp/up_ios_build}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
UP_BIN="${UP_BIN:-up}"

mkdir -p "$OUT_DIR/ios-arm64" "$OUT_DIR/ios-sim-arm64" "$OUT_DIR/ios-sim-x86_64" "$OUT_DIR/headers"

echo "Building Mach-O arm64 (iPhone device)..."
UP_PATH="$REPO_ROOT/examples/android:$REPO_ROOT/src" "$UP_BIN" build -O2 \
  --target aarch64-apple-ios -o "$OUT_DIR/ios-arm64/libupapp.a" "$APP_UP"

echo "Building Mach-O arm64 (iOS Simulator - Apple Silicon)..."
UP_PATH="$REPO_ROOT/examples/android:$REPO_ROOT/src" "$UP_BIN" build -O2 \
  --target aarch64-apple-ios-simulator -o "$OUT_DIR/ios-sim-arm64/libupapp.a" "$APP_UP"

echo "Building Mach-O x86_64 (iOS Simulator - Intel)..."
UP_PATH="$REPO_ROOT/examples/android:$REPO_ROOT/src" "$UP_BIN" build -O2 \
  --target x86_64-apple-ios-simulator -o "$OUT_DIR/ios-sim-x86_64/libupapp.a" "$APP_UP"

cp "$SCRIPT_DIR/host/UpBridge.h" "$OUT_DIR/headers/UpBridge.h"
cp "$SCRIPT_DIR/host/module.modulemap" "$OUT_DIR/headers/module.modulemap"

if command -v xcodebuild >/dev/null 2>&1 && command -v lipo >/dev/null 2>&1; then
  mkdir -p "$OUT_DIR/ios-sim-universal"
  lipo -create \
    "$OUT_DIR/ios-sim-arm64/libupapp.a" \
    "$OUT_DIR/ios-sim-x86_64/libupapp.a" \
    -output "$OUT_DIR/ios-sim-universal/libupapp.a"

  rm -rf "$OUT_DIR/UpApp.xcframework"
  xcodebuild -create-xcframework \
    -library "$OUT_DIR/ios-arm64/libupapp.a" -headers "$OUT_DIR/headers" \
    -library "$OUT_DIR/ios-sim-universal/libupapp.a" -headers "$OUT_DIR/headers" \
    -output "$OUT_DIR/UpApp.xcframework"
  echo "Created universal XCFramework: $OUT_DIR/UpApp.xcframework"
else
  echo "Built iOS Mach-O static libraries in $OUT_DIR (run on macOS with xcodebuild to bundle UpApp.xcframework)."
fi
