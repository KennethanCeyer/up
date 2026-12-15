#!/usr/bin/env bash
set -euo pipefail

# Build a self-contained, dual-ABI (x86_64 + arm64-v8a) signed Android APK from a pure `.up` app!
# Usage: ./examples/android/build_apk.sh <app.up> <pkg_name> <app_label> <out.apk>

if [ "$#" -lt 4 ]; then
    echo "Usage: $0 <app.up> <pkg_name> <app_label> <out.apk>" >&2
    exit 1
fi

APP_UP="$1"
PKG_NAME="$2"
APP_LABEL="$3"
OUT_APK="$4"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SDK_DIR="${ANDROID_SDK_ROOT:-$HOME/.local/opt/android-sdk}"
JAVA_DIR="${JAVA_HOME:-$(ls -d "$HOME/.local/opt/jdk"/jdk-* 2>/dev/null | head -n 1)}"
BUILD_TOOLS="$SDK_DIR/build-tools/34.0.0"
PLATFORM_JAR="$SDK_DIR/platforms/android-34/android.jar"

export JAVA_HOME="$JAVA_DIR"
export PATH="$JAVA_HOME/bin:$BUILD_TOOLS:$PATH"

WORK_DIR="/tmp/up_apk_${PKG_NAME}"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/obj" "$WORK_DIR/dex" "$WORK_DIR/apk_stage/lib/x86_64" "$WORK_DIR/apk_stage/lib/arm64-v8a"

# 1. Compile pure .up app into native Android JNI shared libraries (both x86_64 and arm64-v8a!)
UP_PATH="$SCRIPT_DIR:$REPO_ROOT/src" up build -O2 --target x86_64-linux-android --shared \
    -o "$WORK_DIR/apk_stage/lib/x86_64/libupapp.so" "$APP_UP"
UP_PATH="$SCRIPT_DIR:$REPO_ROOT/src" up build -O2 --target aarch64-linux-android --shared \
    -o "$WORK_DIR/apk_stage/lib/arm64-v8a/libupapp.so" "$APP_UP"

# 2. Generate AndroidManifest.xml with package name & label
sed -e "s|__PKG_NAME__|${PKG_NAME}|g" -e "s|__APP_LABEL__|${APP_LABEL}|g" \
    "$SCRIPT_DIR/host/AndroidManifest.xml" > "$WORK_DIR/AndroidManifest.xml"

# 3. Link manifest into base APK via aapt2
aapt2 link -I "$PLATFORM_JAR" \
    --manifest "$WORK_DIR/AndroidManifest.xml" \
    -o "$WORK_DIR/base.apk"

# 4. Compile thin Java JNI host activity -> classes.dex via javac + d8
D8_BIN="$SDK_DIR/cmdline-tools/latest/bin/d8"
if [ ! -x "$D8_BIN" ]; then D8_BIN="$BUILD_TOOLS/d8"; fi
javac -source 8 -target 8 -Xlint:-options -classpath "$PLATFORM_JAR" \
    -d "$WORK_DIR/obj" \
    "$SCRIPT_DIR/host/src/dev/uplang/android/UpBridge.java" \
    "$SCRIPT_DIR/host/src/dev/uplang/android/UpActivity.java"
"$D8_BIN" --min-api 24 --lib "$PLATFORM_JAR" --output "$WORK_DIR/dex" \
    "$WORK_DIR"/obj/dev/uplang/android/*.class

# 5. Assemble APK (base resources + classes.dex + x86_64/arm64-v8a native up libraries)
cp "$WORK_DIR/base.apk" "$WORK_DIR/unaligned.apk"
cp "$WORK_DIR/dex/classes.dex" "$WORK_DIR/apk_stage/classes.dex"
(cd "$WORK_DIR/apk_stage" && zip -q -r "$WORK_DIR/unaligned.apk" classes.dex && zip -q -0 -r "$WORK_DIR/unaligned.apk" lib)

# 6. Align and sign APK with debug keystore
KEYSTORE="$HOME/.local/share/up/android-debug.keystore"
mkdir -p "$(dirname "$KEYSTORE")"
if [ ! -f "$KEYSTORE" ]; then
    keytool -genkeypair -v -keystore "$KEYSTORE" -storepass android -keypass android \
        -alias updebug -keyalg RSA -keysize 2048 -validity 10000 \
        -dname "CN=up Android Debug,O=uplang,C=US" >/dev/null 2>&1
fi

zipalign -f -p 4 "$WORK_DIR/unaligned.apk" "$WORK_DIR/aligned.apk"
apksigner sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
    --out "$OUT_APK" "$WORK_DIR/aligned.apk"

echo "Built dual-ABI Android APK: $OUT_APK ($(du -h "$OUT_APK" | cut -f1))"
