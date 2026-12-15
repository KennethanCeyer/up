# Android 4-Stack Benchmarks (`up` vs Native C++ NDK, Kotlin, and Flutter)

This directory contains the complete, reproducible source code, APK build scripts, and isolated measurement harness comparing `up` against **Native Android Kit (C++17 NDK)**, **Kotlin Android (ART)**, and **Flutter 3 Release (AOT Dart)** on identical Android workloads with byte-for-byte verified output parity.

## Fixed Hardware & Emulation Baseline

All measurements in [`results.json`](./results.json) were collected on a dedicated, isolated, fixed-spec GCP VM provisioned solely for this benchmark run and torn down immediately afterward:

| Parameter | Value |
| --- | --- |
| **Cloud Host** | Google Cloud Platform `n2-standard-8` (`us-central1-a`) |
| **Host CPU** | Intel Xeon @ 2.60 GHz (Intel Ice Lake, 8 vCPU) |
| **Host Memory / OS** | 31.3 GiB RAM, Ubuntu 24.04 LTS, Linux `7.0.0-1021-gcp` (`/dev/kvm` nested virtualization) |
| **Android Target** | Android 14 (API 34, `x86_64`, KVM hardware acceleration, 4 vCPU, 4 GiB RAM, `swiftshader_indirect`) |
| **`up` Toolchain** | `up 0.1.0` self-hosted LLVM 18 (`--shared -O2`, Android NDK `27.2.12479018`) |
| **Native Android Kit** | Android NDK `27.2.12479018` `clang++ -O2 -std=c++17 -static-libstdc++` JNI + native Android Views |
| **Kotlin Android** | `kotlinc 2.1.10` (`-jvm-target 1.8`, `d8 --release`) on Android 14 ART + native Android Views |
| **Flutter Release** | `Flutter 3.50.3` (stable, `flutter build apk --release`, AOT Dart + Material UI) |

## Fairness, Parity & Cleanup Protocol

1. **Identical Workloads Across All 4 Stacks:**
   - **UI State + List Re-Render (`--es bench ui`):** Starts with 50 TODO items in a `Scaffold` containing a summary card, progress bar, 3 filter chips (`All`, `Active`, `Done`), and a scrollable column of `CheckBox` + priority `Badge` rows. Over 100 consecutive `Choreographer` / `SchedulerBinding` frames, each frame appends a new item (`51..150`), toggles item `(k * 7) % len`, rotates the filter (`all` -> `active` -> `done`), rebuilds the visible widget tree, and updates a rolling 31-bit checksum. All 4 stacks must match **`ui_chk = 491475398`**.
   - **On-Device Compute (`--es bench compute`):** Runs 1 warmup + 5 measured iterations (reporting per-kernel medians) of:
     - `nbody` (5-body symplectic integrator, `500,000` steps) -> **`energy = -0.169096567`**
     - `binary_trees` (recursive allocation, traversal, and deallocation, `maxDepth = 14`, no custom node pools) -> **`trees_chk = 3222190`**
     - `todo_json` (50-item TODO JSON array serialization, `2,000` cycles) -> **`json_chk = 510850816`**
2. **Strict Pre-Run Cleanup (Zero Cache/Warmup Contamination):**
   Before every single cold-start, UI, and compute trial, [`run_android_bench.py`](./run_android_bench.py) executes:
   - `adb shell am force-stop <pkg>`
   - `adb shell pm clear <pkg>`
   - `adb shell dumpsys gfxinfo <pkg> reset`
   - `adb shell am kill-all`
   - `adb shell sync`
   - Host `sync && echo 3 > /proc/sys/vm/drop_caches`
3. **Sample Sizes & Aggregation:**
   - Cold start: median of 7 clean launches (`am start -W -S`, window/transition/animator scales set to `0`, unlocked display).
   - Idle memory: median of 3 clean launches measured 2.5 s after startup via `dumpsys meminfo <pkg>` and `/proc/<pid>/status`.
   - 100-frame UI & on-device compute: median across 3 clean app launches per stack.

## Measured Results

![Android 4-Stack Benchmarks](../../docs/assets/bench_android_dark.svg#gh-dark-mode-only)
![Android 4-Stack Benchmarks](../../docs/assets/bench_android_light.svg#gh-light-mode-only)

### Startup, Footprint & Packaging

| Stack | APK Size (`x86_64`) | APK Size (`dual` x64+arm64) | Cold Start (median of 7) | Idle Total PSS | Idle Private Dirty | Post-Compute Total PSS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** | **256.6 KB** | **634 ms** | **26.7 MB** | 20.6 MB | 31.9 MB |
| **Native C++ NDK (`-O2`)** | 564.5 KB | 1,160.6 KB | 669 ms | 27.0 MB | **20.4 MB** | **29.6 MB** |
| **Kotlin Android (ART)** | 1,344.4 KB | 1,344.4 KB | 761 ms | 33.3 MB | 26.9 MB | 34.7 MB |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB | 30,859.8 KB | 904 ms | 65.6 MB | 40.3 MB | 74.9 MB |

### 100-Frame UI State + List Re-Render (`chk = 491475398`)

| Stack | Build Median / Frame | Build p95 / Frame | `gfxinfo` p50 | `gfxinfo` p95 | Post-UI Total PSS | Native `memLive` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | 25.67 ms | 47.74 ms | **65.0 ms** | 93.0 ms | 359.2 MB | **0 bytes** |
| **Native C++ NDK (`-O2`)** | 21.77 ms | 41.74 ms | **65.0 ms** | **81.0 ms** | 402.4 MB | 0 bytes |
| **Kotlin Android (ART)** | 19.28 ms | 45.10 ms | **65.0 ms** | 101.0 ms | 400.3 MB | n/a (GC) |
| **Flutter 3 Release (AOT Dart)** | **15.37 ms** | **37.19 ms** | 150.0 ms | 150.0 ms | **85.2 MB** | n/a (GC) |

> [!NOTE]
> **Architectural note on post-UI memory and `gfxinfo`:** `up`, Native C++ NDK, and Kotlin all render through standard Android `View` widgets (`CheckBox`, `TextView`, `LinearLayout`) inside a `ScrollView`, so rebuilding 50 to 150 live Android `View` trees on 100 consecutive frames accumulates transient Android View/Skia allocations (359 - 402 MB PSS) until ART GC compacts them; within that shared Android View model, `up` reports `memLive = 0` leaked native bytes and uses 41 - 43 MB less PSS than both Native C++ NDK and Kotlin. Flutter renders onto its own Dart widget-diff engine and Skia canvas without inflating Android `View` objects per row (keeping post-UI PSS at 85.2 MB), while incurring higher per-frame software rasterization cost (`gfxinfo` p50 of 150.0 ms vs 65.0 ms) under SwiftShader emulation.

### On-Device Compute Kernels (Verified Parity Across All 4 Stacks)

| Stack | `nbody` (500k steps) | `binary_trees` (`D=14`) | `todo_json` (2,000x) | Compute Total | Post-Compute PSS |
| --- | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **33.41 ms** | 216.86 ms | 45.71 ms | 296.05 ms | 31.9 MB |
| **Native C++ NDK (`-O2`)** | 36.75 ms | 203.34 ms | **8.91 ms** | 249.48 ms | **29.6 MB** |
| **Kotlin Android (ART)** | 37.70 ms | 50.89 ms | 19.81 ms | **109.90 ms** | 34.7 MB |
| **Flutter 3 Release (AOT Dart)** | 135.20 ms | **23.80 ms** | 21.48 ms | 180.50 ms | 74.9 MB |

> [!NOTE]
> **Allocator behavior on `binary_trees`:** `up` and Native C++ NDK perform deterministic per-node deallocation via Bionic `malloc`/`free` (zero GC pauses and zero heap retention, ~203 - 217 ms on Android's Scudo allocator). Kotlin (ART generational GC) and Flutter (Dart bump-pointer nursery) allocate rapidly during the tree burst and defer reclamation, visible in higher peak RSS (`VmHWM = 329.3 MB` in Kotlin vs `138.6 MB` in `up`).

## Directory Layout & Reproduction

```text
benchmarks/android/
  up_app/         bench_app.up + build_up_bench_apk.sh
  native_cpp/     native_bench.cpp + build_native_apk.sh
  kotlin_app/     BenchActivity.kt + build_kotlin_apk.sh
  flutter_app/    lib/main.dart + build_flutter_apk.sh
  run_android_bench.py   Automated clean-state 4-stack benchmark harness
  results.json           Checked-in raw measurements & hardware metadata
```

Reproduce the full 4-stack Android benchmark and regenerate the SVG charts on any Linux x86-64 host with KVM, Android SDK/NDK, `kotlinc`, Flutter, and `up`:

```bash
python3 -u benchmarks/android/run_android_bench.py
up run benchmarks/render_charts.up
```
