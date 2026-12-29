# Android Target (`aarch64` & `x86_64`)

`up` cross-compiles `.up` programs directly into native Android executables and JNI shared libraries (`libupapp.so`) through LLVM 18 and the Android NDK without C wrapper files, a garbage collector, or Gradle boilerplate.

<p align="center">
  <img src="../assets/android_up_apps.webp" width="300" alt="Animated recording of up Android 14 apps: Flutter Counter, TODO App, Complex Dashboard, and Android Widgets" />
  <img src="../assets/android_sdk_demo.webp" width="300" alt="Animated recording of SdkDemoActivity on Android 14 with live SharedPreferences persistence and native Android Toast" />
</p>

<p align="center">
  <sub>Left: Real Android 14 (API 34) emulator showcase cycling through <code>flutter_counter.up</code>, <code>todo_app.up</code>, <code>complex_dashboard.up</code>, and <code>android_widgets.up</code>. Right: <code>SdkDemoActivity.up</code> transpiled via <code>uptrans emit-java --android</code> running live with <code>SharedPreferences</code> and native <code>Toast</code>.</sub>
</p>

## Step-by-Step Setup & Build Guide

1. **Install prerequisites**: Install `up`, Android SDK Platform 34 (`android-34`), Build-Tools 35 (`aapt2`, `d8`, `apksigner`), `platform-tools` (`adb`), and Android NDK 27+.
2. **Export environment variables**:
   ```bash
   export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
   export ANDROID_NDK_HOME="$ANDROID_SDK_ROOT/ndk/27.2.12479018"
   export PATH="$ANDROID_SDK_ROOT/platform-tools:$PATH"
   ```
3. **Cross-compile native binaries or JNI shared libraries**:
   ```bash
   # Standalone CLI executable (os.platform() returns "android")
   up build --target aarch64-linux-android -O2 -o app-arm64 main.up

   # Native JNI shared library (.so) for an Android APK
   UP_PATH=examples/android up build --shared --target aarch64-linux-android -O2 -o libupapp.so examples/android/todo_app.up
   ```
4. **Package, sign, and install a dual-ABI (`arm64-v8a` + `x86_64`) APK**:
   ```bash
   ./examples/android/build_apk.sh examples/android/todo_app.up dev.uplang.todo "up TODO" /tmp/todo.apk
   adb install -r /tmp/todo.apk
   adb shell am start -n dev.uplang.todo/dev.uplang.android.UpActivity
   ```
5. **Verify zero native memory leaks**: Run `adb logcat -d -s UpAndroid` and confirm `memLive=0` after every render and tap frame.

## Toolchain Discovery & Runtime Bridge

When `--target` contains `android`, the compiler configures the Android target automatically:

- **NDK Clang Discovery**: Resolves `<arch>-linux-android<api>-clang` (default API 24) from `ANDROID_NDK_HOME`, `ANDROID_NDK_ROOT`, `ANDROID_SDK_ROOT`, `ANDROID_HOME`, `~/.local/opt/android-sdk/ndk/*`, or `~/Android/Sdk/ndk/*`. Override with `UP_LLVM_DRIVER` if needed.
- **Bionic Compatibility (`runtime/android_compat.ll`)**: Maps glibc `@__errno_location` to Bionic `@__errno` and declares `@__android_log_write`, linking with `-lm -llog` (and `-landroid` under `--shared`).
- **Pure LLVM 18 JNI Bridge (`runtime/android_jni.ll`)**: Under `--shared`, exports `Java_dev_uplang_android_UpBridge_nativeInit`, `nativeRender`, `nativeDispatch`, and `nativeMemLive` directly from LLVM IR. Each JNI frame wraps calls in `@up_scope_enter` and `@up_scope_exit`, keeping `memLive` at `0` after every render and interaction frame.

## Declarative UI in Isomorphic `up`

The same `.up` declarative UI syntax runs natively on Android via `up build --shared`, natively on desktop/server via `up run`, and in scripting mode via `up --script` (`upx`):

```up
import UiNode, scaffold, column, row, card from up_ui

func renderView(count: int, dark: bool) -> UiNode {
    return scaffold("Counter", dark = dark, fab = "+", fabAction = "inc") {
        it.column(gap = 12) {
            it.card(padding = 20) {
                it.text(`Count: {count}`, size = 28, bold = true)
                it.row(gap = 8) {
                    it.button("Decrement", onClick = "dec", variant = "outline")
                    it.button("Increment", onClick = "inc", variant = "primary")
                }
            }
        }
    }
}
```

Key language features supporting Flutter and Android declarative layouts include default parameter values, named arguments, multi-statement trailing block lambdas with nested `it` scoping, `if` and `match` expressions, `{expr}` backtick interpolation, and `json.stringify`.

## Verified Android 14 Showcase Applications

All 4 example apps under [examples/android/](../../examples/android/) compile with dual-ABI (`x86_64` + `arm64-v8a`) native libraries and have been verified end-to-end on Android 14 (`emulator-5554`) with UI automation, theme switching, and `memLive == 0` checks on every JNI frame:

| App | Source | APK Size | Demonstrated Patterns |
| --- | --- | ---: | --- |
| Flutter Counter | [flutter_counter.up](../../examples/android/flutter_counter.up) | ~224 KB | `scaffold`, `center`, `card`, FAB, Light/Dark toggle, action history |
| Android Widgets | [android_widgets.up](../../examples/android/android_widgets.up) | ~252 KB | `switchToggle`, `checkbox`, `radioGroup`, `slider`, `progress`, `input`, `AlertDialog`, `Snackbar`, `BottomNav` |
| Interactive TODO | [todo_app.up](../../examples/android/todo_app.up) | ~288 KB | Progress summary, `EditText` input, Add/FAB, strikethrough completion, filter `chip`s, search, delete |
| Complex Dashboard | [complex_dashboard.up](../../examples/android/complex_dashboard.up) | ~272 KB | `stack` + `positioned` badge, 2 column `grid`, segmented `tabs`, native `Canvas` `barChart`, drawer, `wrap` chips, `listTile`, nested 3x2 grid |

See [examples/android/README.md](../../examples/android/README.md) for build prerequisites and step-by-step emulator instructions.

## Android SDK & Java/Kotlin Ecosystem Interop (`uptrans`)

When an Android app needs direct access to Android SDK APIs (`Activity`, `SharedPreferences`, `Toast`, `Intent`, `ClipboardManager`, `Build`, `NotificationManager`, Jetpack Compose, or existing Kotlin/Gradle libraries), pair `up` with [`uptrans`](https://github.com/KennethanCeyer/uptrans/blob/main/docs/android_interop.md):

- **`uptrans emit-java <app.up> --android`**: Transpiles `.up` classes and Android `Activity` subclasses into Java 8+ source compiled cleanly by `javac -classpath android.jar` and `d8 --release`.
- **`uptrans android bridge <app.up> --gradle`**: Generates a typed `public static native` JNI bridge (`*Bridge.java`), pure LLVM 18 IR JNI thunks (`*_jni.ll`, linked via `UP_EXTRA_IR`), an Android SDK helper adapter (`*Sdk.java`), a Gradle `build.gradle.kts` AAR module, and a Kotlin/Jetpack Compose client wrapper.

See [uptrans Android Ecosystem Interop Guide](https://github.com/KennethanCeyer/uptrans/blob/main/docs/android_interop.md) for full examples, SDK mapping tables, and Gradle setup.

## Android 4 Stack Performance Benchmarks

Measured on an isolated GCP `n2-standard-8` (Intel Ice Lake, 8 vCPU, 31.3 GiB RAM) running KVM-accelerated Android 14 (API 34 `x86_64`, 4 vCPU, 4 GiB RAM) with `am force-stop`, `pm clear`, `dumpsys gfxinfo reset`, `am kill-all`, and host page-cache drops before every trial. All 4 stacks render the identical TODO widget tree and verify byte-for-byte parity checksums (`ui_chk=491475398`, `energy=-0.169096567`, `trees_chk=3222190`, `json_chk=510850816`):

| Stack | APK Size (`x86_64` / dual) | Cold Start (median of 7) | Idle PSS | Post-Compute PSS | `nbody` (500k) | `gfxinfo` p50 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** / **256.6 KB** | **634 ms** | **26.7 MB** | 31.9 MB | **33.4 ms** | **65.0 ms** |
| **Native C++ NDK (`-O2`)** | 564.5 KB / 1,160.6 KB | 669 ms | 27.0 MB | **29.6 MB** | 36.8 ms | **65.0 ms** |
| **Kotlin Android (ART)** | 1,344.4 KB | 761 ms | 33.3 MB | 34.7 MB | 37.7 ms | **65.0 ms** |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB / 30,859.8 KB | 904 ms | 65.6 MB | 74.9 MB | 135.2 ms | 150.0 ms |

Full benchmark sources, charts, and reproduction instructions live in [benchmarks/android/README.md](../../benchmarks/android/README.md).
