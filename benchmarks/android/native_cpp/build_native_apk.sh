#!/usr/bin/env bash
set -euo pipefail

# Build Native Android NDK C++17 (-O2) APK using the exact same native Android View host as `up`.
# Usage: ./build_native_apk.sh <out_apk> [x86_64|dual]

OUT_APK="${1:?out_apk}"
ABI_MODE="${2:-x86_64}"
PKG_ID="dev.uplang.bench.nativecpp"
APP_LABEL="Native C++ Bench"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
HOST_DIR="$ROOT_DIR/examples/android/host"

SDK_DIR="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
[ -d "$SDK_DIR" ] || SDK_DIR="$HOME/.local/opt/android-sdk"
BT_DIR=$(ls -d "$SDK_DIR/build-tools"/* 2>/dev/null | sort -V | tail -n 1)
PLATFORM_JAR="$SDK_DIR/platforms/android-34/android.jar"
NDK_DIR="${ANDROID_NDK_HOME:-$(ls -d "$SDK_DIR"/ndk/* 2>/dev/null | sort | tail -n1)}"
NDK_BIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
D8_BIN="$SDK_DIR/cmdline-tools/latest/bin/d8"
[ -x "$D8_BIN" ] || D8_BIN="$BT_DIR/d8"

WORK="/tmp/up_bench_native_${ABI_MODE}"
rm -rf "$WORK"
mkdir -p "$WORK/apk_stage/lib/x86_64" "$WORK/classes" "$WORK/dex"

"$NDK_BIN/x86_64-linux-android24-clang++" -O2 -std=c++17 -fPIC -shared \
  "$SCRIPT_DIR/native_bench.cpp" -llog -landroid -static-libstdc++ \
  -o "$WORK/apk_stage/lib/x86_64/libupapp.so"

if [ "$ABI_MODE" = "dual" ]; then
  mkdir -p "$WORK/apk_stage/lib/arm64-v8a"
  "$NDK_BIN/aarch64-linux-android24-clang++" -O2 -std=c++17 -fPIC -shared \
    "$SCRIPT_DIR/native_bench.cpp" -llog -landroid -static-libstdc++ \
    -o "$WORK/apk_stage/lib/arm64-v8a/libupapp.so"
fi

sed -e "s|__PKG_NAME__|$PKG_ID|g" -e "s|__APP_LABEL__|$APP_LABEL|g" \
  "$HOST_DIR/AndroidManifest.xml" > "$WORK/AndroidManifest.xml"

javac -source 8 -target 8 -classpath "$PLATFORM_JAR" -d "$WORK/classes" \
  "$HOST_DIR/src/dev/uplang/android/UpBridge.java" \
  "$HOST_DIR/src/dev/uplang/android/UpActivity.java"

"$D8_BIN" --release --min-api 24 --lib "$PLATFORM_JAR" --output "$WORK/dex" \
  "$WORK/classes/dev/uplang/android/"*.class

"$BT_DIR/aapt2" link --manifest "$WORK/AndroidManifest.xml" -I "$PLATFORM_JAR" \
  --min-sdk-version 24 --target-sdk-version 34 -o "$WORK/base.apk"

cp "$WORK/dex/classes.dex" "$WORK/apk_stage/classes.dex"
(cd "$WORK/apk_stage" && zip -q -r "$WORK/base.apk" classes.dex && zip -q -0 -r "$WORK/base.apk" lib)
"$BT_DIR/zipalign" -f -p 4 "$WORK/base.apk" "$WORK/aligned.apk"

KEYSTORE="$HOME/.up_android_debug.keystore"
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkey -v -keystore "$KEYSTORE" -storepass android -alias androiddebugkey \
    -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
"$BT_DIR/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
  --out "$OUT_APK" "$WORK/aligned.apk"

echo "Built Native C++ NDK APK ($ABI_MODE): $OUT_APK ($(du -h "$OUT_APK" | cut -f1))"
