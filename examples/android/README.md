# Android Declarative UI Examples

This directory contains an isomorphic declarative UI toolkit written in pure `up` ([up_ui.up](./up_ui.up)), a zero-Gradle native Android View host ([host/](./host/)), an APK build script ([build_apk.sh](./build_apk.sh)), and four complete Android applications verified on Android 14.

## Prerequisites

- `up` built and available on `PATH`
- Android SDK with `platforms;android-34`, `build-tools;34.0.0`, `cmdline-tools;latest`, and `ndk;27.2.12479018` (or another NDK r27+ with LLVM 18 clang)
- OpenJDK 17 or 21 (`javac`, `keytool`)
- `adb` and an Android device or emulator

## Building and Running an APK

Use `build_apk.sh` to compile dual-ABI (`x86_64` and `arm64-v8a`) `libupapp.so` binaries, package resources with `aapt2`, compile the thin Java host with `javac` + `d8`, align with `zipalign`, and sign with `apksigner`:

```bash
./examples/android/build_apk.sh examples/android/flutter_counter.up dev.uplang.counter "up Counter" /tmp/counter.apk
./examples/android/build_apk.sh examples/android/android_widgets.up dev.uplang.widgets "up Widgets" /tmp/widgets.apk
./examples/android/build_apk.sh examples/android/todo_app.up dev.uplang.todo "up TODO" /tmp/todo.apk
./examples/android/build_apk.sh examples/android/complex_dashboard.up dev.uplang.dashboard "up Dashboard" /tmp/dashboard.apk
```

Install and launch on a running emulator or device:

```bash
adb install -r /tmp/todo.apk
adb shell am start -n dev.uplang.todo/dev.uplang.android.UpActivity
```

## Running the Same UI Logic Locally

Each app renders its widget tree through `up_ui.up` and verifies its JSON output natively on desktop with `up run`:

```bash
UP_PATH=examples/android up run examples/android/todo_app.up
```

## Architecture

1. **Application Logic (`.up`)**: Owns all state, layout composition, event handlers, and validation. Exports `upAndroidInit(w, h)`, `upAndroidRender() -> str`, and `upAndroidDispatch(action, payload) -> str`.
2. **JNI Bridge (`runtime/19_android_jni.ll`)**: Pure LLVM 18 IR trampolines for `dev.uplang.android.UpBridge`. Every call executes inside a deterministic lexical scope so `nativeMemLive()` stays at `0` between frames.
3. **Native Android Host (`host/src/dev/uplang/android/UpActivity.java`)**: Renders the widget tree into native Android `View` widgets (`LinearLayout`, `FrameLayout`, `ScrollView`, `TextView`, `Button`, `EditText`, `CheckBox`, `Switch`, `SeekBar`, `ProgressBar`, `RadioGroup`, `AlertDialog`, and a custom `Canvas` `BarChartView`) with Light and Dark monochrome themes.
