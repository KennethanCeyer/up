# iOS / iPhone Native Examples (`up` + SwiftUI / UIKit)

This directory provides a complete native iOS host (SwiftUI + UIKit + C bridging header + Swift Package Manager manifest) and cross-compilation script for running isomorphic `up_ui.up` applications on iPhone and iOS Simulator.

## Cross-Compiling Mach-O Libraries (Linux or macOS)

You can cross-compile `ios_showcase.up` — or any existing `examples/android/*.up` app such as `todo_app.up` — into Mach-O static libraries directly from Linux or macOS without requiring Xcode:

```bash
./examples/ios/build_ios_lib.sh examples/ios/ios_showcase.up /tmp/up_ios_build
```

This produces:

- `/tmp/up_ios_build/ios-arm64/libupapp.a` (`Mach-O 64-bit arm64` for iPhone devices, ~110 KB)
- `/tmp/up_ios_build/ios-sim-arm64/libupapp.a` (`Mach-O 64-bit arm64` for Apple Silicon Simulators, ~110 KB)
- `/tmp/up_ios_build/ios-sim-x86_64/libupapp.a` (`Mach-O 64-bit x86_64` for Intel Simulators, ~87 KB)
- `/tmp/up_ios_build/headers/{UpBridge.h,module.modulemap}`

When run on macOS with Xcode installed, the same script automatically combines the simulator slices via `lipo` and produces a universal `/tmp/up_ios_build/UpApp.xcframework`.

## Running Logic & JSON Tree Verification Locally

Because `ios_showcase.up` is isomorphic `up`, you can verify its logic and emitted JSON widget tree on Linux/macOS/Windows directly:

```bash
UP_PATH=examples/android up run examples/ios/ios_showcase.up
```

## Integrating Into an Xcode Project (SwiftUI or UIKit)

1. Link `UpApp.xcframework` (or the appropriate `libupapp.a` slice) in your Xcode target.
2. Add the local Swift package at `examples/ios/Package.swift` (module `UpIosHost`).
3. Present `UpSwiftUIHost()` in SwiftUI or push `UpUIKitViewController()` in UIKit.
