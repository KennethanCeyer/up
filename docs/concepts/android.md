# Android Target (`aarch64` & `x86_64`)

`up` cross-compiles `.up` programs directly into native Android executables and JNI shared libraries (`libupapp.so`) through LLVM 18 and the Android NDK without C wrapper files, a garbage collector, or Gradle boilerplate.

## Quick Start

Cross-compile a native CLI executable for Android (`os.platform()` returns `"android"`):

```bash
up build --target aarch64-linux-android -O2 -o app-arm64 main.up
up build --target x86_64-linux-android24 -O2 -o app-x64 main.up
```

Build a JNI shared library (`--shared`) for an Android APK:

```bash
UP_PATH=examples/android up build --shared --target aarch64-linux-android -O2 -o libupapp.so examples/android/todo_app.up
```

Package and install any of the showcase apps onto a connected Android device or emulator (`x86_64` and `arm64-v8a` dual-ABI APK):

```bash
./examples/android/build_apk.sh examples/android/todo_app.up dev.uplang.todo "up TODO" /tmp/todo.apk
adb install -r /tmp/todo.apk
adb shell am start -n dev.uplang.todo/dev.uplang.android.UpActivity
```

## Toolchain Discovery & Runtime Bridge

When `--target` contains `android`, the compiler configures the Android target automatically:

- **NDK Clang Discovery**: Resolves `<arch>-linux-android<api>-clang` (default API 24) from `ANDROID_NDK_HOME`, `ANDROID_NDK_ROOT`, `ANDROID_SDK_ROOT`, `ANDROID_HOME`, `~/.local/opt/android-sdk/ndk/*`, or `~/Android/Sdk/ndk/*`. Override with `UP_LLVM_DRIVER` if needed.
- **Bionic Compatibility (`runtime/18_android_compat.ll`)**: Maps glibc `@__errno_location` to Bionic `@__errno` and declares `@__android_log_write`, linking with `-lm -llog` (and `-landroid` under `--shared`).
- **Pure LLVM 18 JNI Bridge (`runtime/19_android_jni.ll`)**: Under `--shared`, exports `Java_dev_uplang_android_UpBridge_nativeInit`, `nativeRender`, `nativeDispatch`, and `nativeMemLive` directly from LLVM IR. Each JNI frame wraps calls in `@up_scope_enter` and `@up_scope_exit`, keeping `memLive` at `0` after every render and interaction frame.

## Declarative UI in Isomorphic `up`

The same `.up` declarative UI syntax runs natively on Android via `up build --shared`, natively on desktop/server via `up run`, and in scripting mode via `up --script` (`upx`):

```up
import UiNode, scaffold, column, row, card from up_ui

func renderView(count: int, dark: bool) -> UiNode {
    return scaffold("Counter", dark = dark, fab = "+", fabAction = "inc") {
        it.column(gap = 12) {
            it.card(padding = 20) {
                it.text(`Count: ${count}`, size = 28, bold = true)
                it.row(gap = 8) {
                    it.button("Decrement", onClick = "dec", variant = "outline")
                    it.button("Increment", onClick = "inc", variant = "primary")
                }
            }
        }
    }
}
```

Key language features supporting Flutter and Android declarative layouts include default parameter values, named arguments, multi-statement trailing block lambdas with nested `it` scoping, `if` and `match` expressions, `${expr}` / `{expr}` backtick interpolation, and `json.stringify`.

## Verified Android 14 Showcase Applications

All four example apps under [examples/android/](../../examples/android/) compile with dual-ABI (`x86_64` + `arm64-v8a`) native libraries and have been verified end-to-end on Android 14 (`emulator-5554`) with UI automation, theme switching, and `memLive == 0` checks on every JNI frame:

| App | Source | APK Size | Demonstrated Patterns |
| --- | --- | ---: | --- |
| Flutter Counter | [flutter_counter.up](../../examples/android/flutter_counter.up) | ~224 KB | `scaffold`, `center`, `card`, FAB, Light/Dark toggle, action history |
| Android Widgets | [android_widgets.up](../../examples/android/android_widgets.up) | ~252 KB | `switchToggle`, `checkbox`, `radioGroup`, `slider`, `progress`, `input`, `AlertDialog`, `Snackbar`, `BottomNav` |
| Interactive TODO | [todo_app.up](../../examples/android/todo_app.up) | ~288 KB | Progress summary, `EditText` input, Add/FAB, strikethrough completion, filter `chip`s, search, delete |
| Complex Dashboard | [complex_dashboard.up](../../examples/android/complex_dashboard.up) | ~272 KB | `stack` + `positioned` badge, 2-column `grid`, segmented `tabs`, native `Canvas` `barChart`, drawer, `wrap` chips, `listTile`, nested 3x2 grid |

See [examples/android/README.md](../../examples/android/README.md) for build prerequisites and step-by-step emulator instructions.
