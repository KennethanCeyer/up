#!/usr/bin/env bash
set -euo pipefail

# Build Flutter Release APK (AOT Dart) for fair Android comparison.
# Usage: ./build_flutter_apk.sh <out_apk> [x86_64|dual]

OUT_APK="${1:?out_apk}"
ABI_MODE="${2:-x86_64}"
PKG_ID="dev.uplang.bench.flutter"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORK="/tmp/up_bench_flutter_proj"

if [ ! -d "$WORK/android" ]; then
  rm -rf "$WORK"
  flutter create --org dev.uplang.bench --project-name flutter_bench --platforms=android "$WORK" >/dev/null
fi

cp "$SCRIPT_DIR/lib/main.dart" "$WORK/lib/main.dart"

# Ensure package ID & MethodChannel in MainActivity.kt to read `--es bench ui|compute`
MAIN_KT="$(find "$WORK/android/app/src/main/kotlin" -name 'MainActivity.kt' | head -n1)"
PKG_LINE="$(head -n1 "$MAIN_KT")"
cat > "$MAIN_KT" <<EOF
$PKG_LINE

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.uplang.bench.flutter/bench")
            .setMethodCallHandler { call, result ->
                if (call.method == "getBenchMode") {
                    result.success(intent?.getStringExtra("bench") ?: "")
                } else {
                    result.notImplemented()
                }
            }
    }
}
EOF

# Set applicationId cleanly
GRADLE_KTS="$WORK/android/app/build.gradle.kts"
GRADLE_GRV="$WORK/android/app/build.gradle"
if [ -f "$GRADLE_KTS" ]; then
  sed -i "s|applicationId = \".*\"|applicationId = \"$PKG_ID\"|g" "$GRADLE_KTS"
elif [ -f "$GRADLE_GRV" ]; then
  sed -i "s|applicationId \".*\"|applicationId \"$PKG_ID\"|g" "$GRADLE_GRV"
fi

TARGET_PLAT="android-x64"
if [ "$ABI_MODE" = "dual" ]; then
  TARGET_PLAT="android-x64,android-arm64"
fi

(cd "$WORK" && flutter build apk --release --target-platform="$TARGET_PLAT" >/dev/null)
cp "$WORK/build/app/outputs/flutter-apk/app-release.apk" "$OUT_APK"
echo "Built Flutter Release APK ($ABI_MODE): $OUT_APK ($(du -h "$OUT_APK" | cut -f1))"
