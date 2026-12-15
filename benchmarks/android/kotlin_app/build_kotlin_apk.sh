#!/usr/bin/env bash
set -euo pipefail

# Build Kotlin Android APK (kotlinc -jvm-target 1.8 + d8 --release) for fair ART comparison.
# Usage: ./build_kotlin_apk.sh <out_apk>

OUT_APK="${1:?out_apk}"
PKG_ID="dev.uplang.bench.kotlin"
APP_LABEL="Kotlin Bench"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK_DIR="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
[ -d "$SDK_DIR" ] || SDK_DIR="$HOME/.local/opt/android-sdk"
BT_DIR=$(ls -d "$SDK_DIR/build-tools"/* 2>/dev/null | sort -V | tail -n 1)
PLATFORM_JAR="$SDK_DIR/platforms/android-34/android.jar"
D8_BIN="$SDK_DIR/cmdline-tools/latest/bin/d8"
[ -x "$D8_BIN" ] || D8_BIN="$BT_DIR/d8"

WORK="/tmp/up_bench_kotlin"
rm -rf "$WORK"
mkdir -p "$WORK/dex" "$WORK/apk_stage"

kotlinc -jvm-target 1.8 -classpath "$PLATFORM_JAR" \
  "$SCRIPT_DIR/BenchActivity.kt" -include-runtime -d "$WORK/app.jar"

"$D8_BIN" --release --min-api 24 --lib "$PLATFORM_JAR" --output "$WORK/dex" "$WORK/app.jar"

cat > "$WORK/AndroidManifest.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="$PKG_ID"
    android:versionCode="1"
    android:versionName="1.0">
    <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="34" />
    <application android:label="$APP_LABEL" android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity android:name=".BenchActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

"$BT_DIR/aapt2" link --manifest "$WORK/AndroidManifest.xml" -I "$PLATFORM_JAR" \
  --min-sdk-version 24 --target-sdk-version 34 -o "$WORK/base.apk"

cp "$WORK/dex/"*.dex "$WORK/apk_stage/"
(cd "$WORK/apk_stage" && zip -q -r "$WORK/base.apk" *.dex)
"$BT_DIR/zipalign" -f 4 "$WORK/base.apk" "$WORK/aligned.apk"

KEYSTORE="$HOME/.up_android_debug.keystore"
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkey -v -keystore "$KEYSTORE" -storepass android -alias androiddebugkey \
    -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
"$BT_DIR/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
  --out "$OUT_APK" "$WORK/aligned.apk"

echo "Built Kotlin Android APK: $OUT_APK ($(du -h "$OUT_APK" | cut -f1))"
