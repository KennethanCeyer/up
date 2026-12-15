# iOS Target (`aarch64-apple-ios` & Simulators)

`up` cross-compiles `.up` programs directly into native iOS Mach-O static libraries (`libupapp.a`) and object files (`.o`) through LLVM 18 and Zig's Clang/LLD driver without C wrapper files or a garbage collector.

## Quick Start

Cross-compile any isomorphic `.up` app into Mach-O static libraries for iPhone devices and both iOS Simulator architectures directly from Linux or macOS:

```bash
# iPhone device (Mach-O arm64)
UP_PATH=examples/android:src up build --target aarch64-apple-ios -O2 -o libupapp_arm64.a examples/ios/ios_showcase.up

# Apple Silicon iOS Simulator (Mach-O arm64-simulator)
UP_PATH=examples/android:src up build --target aarch64-apple-ios-simulator -O2 -o libupapp_sim_arm64.a examples/ios/ios_showcase.up

# Intel iOS Simulator (Mach-O x86_64-simulator)
UP_PATH=examples/android:src up build --target x86_64-apple-ios-simulator -O2 -o libupapp_sim_x64.a examples/ios/ios_showcase.up
```

Shorthand targets `--target ios` (`aarch64-ios`) and `--target ios-sim` (`aarch64-ios-simulator`) are also supported, and `os.platform()` automatically returns `"ios"`.

Build all three Mach-O slices (plus a universal `UpApp.xcframework` on macOS with Xcode):

```bash
./examples/ios/build_ios_lib.sh examples/ios/ios_showcase.up /tmp/up_ios_build
```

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

For Swift/UIKit/SwiftUI transpilation and SPM bridge generation, see [`uptrans/docs/ios_interop.md`](../../uptrans/docs/ios_interop.md).
