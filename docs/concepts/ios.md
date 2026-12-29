# iOS Target (`aarch64-apple-ios` & Simulators)

`up` cross-compiles `.up` programs directly into native iOS Mach-O static libraries (`libupapp.a`) and object files (`.o`) through the embedded LLVM 18 + LLD 18 backend and pure-`up` Unix `ar` archiver without C wrapper files, Zig, or a garbage collector.

<p align="center">
  <img src="../assets/ios_workflow_dark.svg#gh-dark-mode-only" width="820" alt="Animated recording of uptrans emit-swift, SwiftPM bridge generation, and Mach-O arm64 cross-compilation" />
  <img src="../assets/ios_workflow_light.svg#gh-light-mode-only" width="820" alt="Animated recording of uptrans emit-swift, SwiftPM bridge generation, and Mach-O arm64 cross-compilation" />
</p>

<p align="center">
  <sub>Live recording of <code>uptrans emit-swift</code>, <code>uptrans ios bridge --spm</code>, <code>up build --target aarch64-apple-ios</code>, and Mach-O exported symbol verification (<code>_up_ios_*</code>, <code>_up_native_*</code>).</sub>
</p>

## Step-by-Step Build & Xcode Integration Guide

1. **Cross-compile Mach-O static libraries (Linux or macOS)**:
   ```bash
   # Build all three slices: iPhone arm64, Apple Silicon Simulator arm64, Intel Simulator x86_64
   ./examples/ios/build_ios_lib.sh examples/ios/ios_showcase.up /tmp/up_ios_build

   # Or compile a single slice manually (shorthand --target ios and --target ios-sim also work)
   UP_PATH=examples/android:src up build --target aarch64-apple-ios -O2 -o libupapp_arm64.a examples/ios/ios_showcase.up
   ```
2. **Generate custom C-ABI bridges and Swift Package layout (`uptrans`)**:
   ```bash
   uptrans ios bridge uptrans/examples/native_bridge/calc_engine.up --module CalcEngine --spm -o /tmp/ios-calc
   UP_EXTRA_IR=/tmp/ios-calc/CalcEngine_ios.ll \
     up build -O2 --target aarch64-apple-ios -o /tmp/ios-calc/libcalcengine_arm64.a \
     uptrans/examples/native_bridge/calc_engine.up
   ```
3. **Create a universal `.xcframework` (macOS with Xcode 15+)**:
   ```bash
   lipo -create /tmp/up_ios_build/libupapp_sim_arm64.a /tmp/up_ios_build/libupapp_sim_x64.a -output /tmp/up_ios_build/libupapp_sim.a
   xcodebuild -create-xcframework \
     -library /tmp/up_ios_build/libupapp_arm64.a -headers examples/ios/host \
     -library /tmp/up_ios_build/libupapp_sim.a   -headers examples/ios/host \
     -output /tmp/up_ios_build/UpApp.xcframework
   ```
4. **Link in Xcode**: Open your iOS app project -> `File -> Add Package Dependencies -> Add Local...` -> select `examples/ios/` (or drag `UpApp.xcframework` into `Frameworks, Libraries, and Embedded Content`).
5. **Mount in SwiftUI or UIKit**: Present `UpSwiftUIHost()` (or `UpUIKitViewController`) and verify `up_ios_mem_live() == 0` after every call.

## Runtime Compatibility & Zero-Leak C-ABI Bridge

When `--target` matches an iOS triple, the compiler configures the Darwin target automatically:

- **Darwin Compatibility (`runtime/ios_compat.ll`)**: Maps glibc `@__errno_location` to Darwin libSystem `@__error`.
- **Zero-Leak C-ABI Bridge (`runtime/ios_bridge.ll`)**: Exports `up_ios_init`, `up_ios_render`, `up_ios_dispatch`, `up_ios_mem_live`, and `up_ios_free_str` directly from LLVM 18 IR. Every call executes inside `@up_scope_enter` / `@up_scope_exit` and duplicates the UTF-8 result via `strdup` before exiting the scope so `up_ios_mem_live()` stays `0` on every frame.
- **Isomorphic Entry Point Aliasing**: Apps defining `upIosInit`/`upIosRender`/`upIosDispatch`, `upAppInit`/`upAppRender`/`upAppDispatch`, or existing Android apps defining `upAndroidInit`/`upAndroidRender`/`upAndroidDispatch` (such as `examples/android/todo_app.up`) bind automatically to `up_ios_*` with zero source edits.
- **Custom Native C-ABI Exports (`UP_EXTRA_IR`)**: Use `uptrans ios bridge <file.up> --spm` to generate `UpBridge.h`, `module.modulemap`, Swift wrappers, and LLVM 18 IR thunks (`*_ios.ll`) for arbitrary primitive/string `.up` functions, then compile with `UP_EXTRA_IR=<Name>_ios.ll up build --target aarch64-apple-ios ...`.

## Native SwiftUI & UIKit Host (`examples/ios/`)

The reference iOS host under [`examples/ios/`](../../examples/ios/) renders the exact same `up_ui.up` declarative widget tree used by `UpActivity.java` on Android:

| File | Purpose |
| --- | --- |
| [`examples/ios/host/UpBridge.h`](../../examples/ios/host/UpBridge.h) | C bridging header declaring `up_ios_*` functions |
| [`examples/ios/host/module.modulemap`](../../examples/ios/host/module.modulemap) | Clang / Swift module map for SPM and XCFramework |
| [`examples/ios/host/UpBridge.swift`](../../examples/ios/host/UpBridge.swift) | `@MainActor ObservableObject` store (`UpAppStore`) + `UpIosSdk` adapter (`UserDefaults`, `UIPasteboard`, Haptics, `UIDevice`) |
| [`examples/ios/host/UpSwiftUIHost.swift`](../../examples/ios/host/UpSwiftUIHost.swift) | Native SwiftUI renderer for `scaffold`, `column`, `row`, `grid`, `stack`, `card`, `button`, `chip`, `checkbox`, `switch`, `progress`, `input`, `tabs`, `bottomNav`, `FAB` |
| [`examples/ios/host/UpUIKitViewController.swift`](../../examples/ios/host/UpUIKitViewController.swift) | Drop-in `UIViewController` embedding `UpSwiftUIHost` inside existing UIKit apps |
| [`examples/ios/Package.swift`](../../examples/ios/Package.swift) | Swift 5.9 Package Manager manifest (iOS 15+) |
| [`examples/ios/build_ios_lib.sh`](../../examples/ios/build_ios_lib.sh) | Builds `arm64`, `arm64-sim`, and `x86_64-sim` Mach-O `.a` libraries (and `UpApp.xcframework` on macOS) |

For Swift/UIKit/SwiftUI transpilation and SPM bridge generation, see [`uptrans/docs/ios_interop.md`](https://github.com/KennethanCeyer/uptrans/blob/main/docs/ios_interop.md).
