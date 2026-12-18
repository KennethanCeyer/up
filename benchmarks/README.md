# Multi-Language Benchmarks

This directory contains the complete, auditable source code, checked-in JSON baselines, chart renderer, and isolated benchmark runners for every chart in [README.md](../README.md), organized so every comparison can be inspected and reproduced independently.

## Directory Layout

```text
benchmarks/
  binary_trees/    {up, c, cpp, rust, go, csharp, kotlin, python}/
  fannkuch_redux/  {up, c, cpp, rust, go, csharp, kotlin, python}/
  mandelbrot_mt/   {up, c, cpp, rust, go, csharp, kotlin, python}/
  nbody/           {up, c, cpp, rust, go, csharp, kotlin, python}/
  spectral_norm/   {up, c, cpp, rust, go, csharp, kotlin, python}/
  thread_scaling/  {up, cpp, rust, go, csharp, kotlin, python}/
  android/         4-stack Android suite (up vs Native C++ NDK, Kotlin ART, Flutter Release)
  run.up           Reproducible pure-up build, output-verification, and timing runner
  wasm_run.up      Reproducible wasm32-wasi build, parity, time, linear-memory, and size runner
  run_all_isolated.py  Master isolated runner with OS page-cache drops between suites and targets
  render_charts.up     Pure-up monochrome Light/Dark SVG chart generator
  results.json         Checked-in raw measurements and hardware metadata
```

## Isolated Hardware & Cleanup Protocol

All results below and in [results.json](./results.json) were collected on a single dedicated, fixed-spec VM provisioned for this run and torn down afterward:

- **Instance:** Google Cloud Platform `n2-standard-8` (`us-central1-a`)
- **CPU / RAM / OS:** Intel Xeon @ 2.60 GHz (Intel Ice Lake, 8 vCPU), 31.3 GiB RAM, Ubuntu 24.04 LTS, Linux `7.0.0-1021-gcp` (`/dev/kvm` enabled)
- **Toolchains:** `up 0.4.0` (embedded in-process LLVM 18 + LLD 18; official `n2-standard-8` runs `#50168954464` native, `#50185330589` multi-module cold compile, `#50192153176` `wasm32-wasi`; managed-runtime peer baselines from `#50010113614` on identical `n2-standard-8` spec), `gcc 13.3.0`, `g++ 13.3.0`, `rustc 1.100.1`, `go 1.23.6`, `.NET 8.0.134`, `kotlinc 2.1.10` + OpenJDK `21.0.13.1`, `Python 3.12.3`, `Node.js v24.24.0`, `Android NDK 27.2.12479018`, `Flutter 3.50.3`
- **Cleanup between runs:** Before every suite and every cold-compile target, [`run_all_isolated.py`](./run_all_isolated.py) removes temporary build/compiler caches (`UP_CACHE_DIR`, `go clean -cache`, `bin`/`obj`, temp build folders) and flushes OS caches (`sync && echo 3 > /proc/sys/vm/drop_caches`).

## Fairness Rules

1. **Identical algorithms and problem sizes:**
   - `binary_trees`: `minDepth=4`, `maxDepth=16`, `stretchDepth=17`, single-threaded recursive allocation, checksum traversal, and deallocation (`malloc`/`free` in C/C++, `Box` in Rust, lexical scopes in `up`, GC in Go/C#/Kotlin/Python). No custom arenas or node pools in any language.
   - `fannkuch_redux`: `N=10`, identical permutation-flipping inner loop across all 8 languages (`73196` / `Pfannkuchen(10) = 38`).
   - `mandelbrot_mt`: `4000x4000`, `maxIter=50`, 4 equal horizontal bands combined with XOR checksum.
   - `nbody`: 5 body [symplectic integrator](https://en.wikipedia.org/wiki/Symplectic_integrator), `5,000,000` steps, `dt=0.01`, matching 9 decimal start and end energy (`-0.169075164`, `-0.169096567`).
   - `spectral_norm`: `N=2000`, 10 [power iterations](https://en.wikipedia.org/wiki/Power_iteration) of `evalA` / `evalAu` / `evalAtu`, matching `1.274224153`.
   - `thread_scaling`: `N in {1000, 2000, 4000, 8000, 16000}` concurrent tasks, each executing a 2,000 iteration data-dependent [LCG](https://en.wikipedia.org/wiki/Linear_congruential_generator) + [xorshift](https://en.wikipedia.org/wiki/Xorshift) loop, summed after joining all tasks.
2. **Standard library only:** No third-party packages, crates, or external runtimes. In `thread_scaling`, languages with built-in M:N schedulers use their standard concurrency primitive (`up` `upflow`, Go goroutines, C# `Task.Run`, Kotlin JDK 21 virtual threads), while languages without a stdlib M:N runtime use standard OS threads (`C++` `std::thread`, `Rust` `std::thread`, `Python` `threading.Thread`).
3. **Byte-for-byte output verification:** Every runner asserts that every language produces the exact same stdout or parity checksum before recording timings or memory.
4. **Standard release flags:**
   - `up`: `up build -O3 --no-cache` (`-O2 --no-cache` for multi-module compile time)
   - `c`: `gcc -O3 ... -lm` (`-lpthread` for `mandelbrot_mt`)
   - `cpp`: `g++ -O3 -std=c++17 ... -lm` (`-lpthread` where needed)
   - `rust`: `rustc -O`
   - `go`: `go build`
   - `csharp`: `dotnet build -c Release`
   - `kotlin`: `kotlinc -include-runtime -d app.jar` executed on OpenJDK 21
   - `python`: `python3`

## Running

```bash
# Run the complete isolated campaign (up, upx, wasm32-wasi, and Android 4 stack)
python3 -u benchmarks/run_all_isolated.py

# Regenerate all monochrome Light/Dark SVG charts from checked-in JSON baselines
up run benchmarks/render_charts.up

# Run a single native suite or subset of languages
UP_BIN=$(which up) BENCH_ONLY=binary_trees,thread_scaling BENCH_LANGS=up,c,rust,go up run benchmarks/run.up

# Run WebAssembly (wasm32-wasi) comparison across up, C, Rust, and Go on Node.js WASI
UP_BIN=$(which up) up run benchmarks/wasm_run.up
```

## Latest Measured Results (GCP `n2-standard-8`, Intel Ice Lake)

### Benchmarks Game (Median of 5 Runs / Peak RSS)

| Language | `nbody` (5M) | `spectral_norm` (2000) | `fannkuch_redux` (10) | `binary_trees` (D=16) | `mandelbrot_mt` (4000x4000) |
| --- | ---: | ---: | ---: | ---: | ---: |
| **`up`** (`src -O3`) | **270.0 ms** / **1.5 MB** | **194.5 ms** / **1.7 MB** | **183.7 ms** / **1.4 MB** | **192.3 ms** / 10.5 MB | **519.4 ms** / 1.8 MB |
| **C** (`gcc 13.3 -O3`) | 273.7 ms / 1.7 MB | 196.2 ms / 2.2 MB | 248.5 ms / 1.5 MB | 238.2 ms / 9.5 MB | 527.2 ms / 1.7 MB |
| **C++** (`g++ 13.3 -O3`) | 272.9 ms / 1.6 MB | 195.9 ms / 2.1 MB | 246.3 ms / 1.5 MB | 235.6 ms / 9.5 MB | 548.6 ms / 3.8 MB |
| **Rust** (`rustc 1.100 -O`) | 270.4 ms / 2.0 MB | 218.9 ms / 2.2 MB | 196.2 ms / 2.0 MB | 298.6 ms / 10.1 MB | 547.1 ms / 2.3 MB |
| **Go** (`go 1.23.6`) | 400.5 ms / 1.7 MB | 250.5 ms / 1.7 MB | 223.5 ms / 1.6 MB | 570.3 ms / 12.0 MB | 552.4 ms / 1.5 MB |
| **C#** (`.NET 8 Release`) | 609.3 ms / 27.9 MB | 280.4 ms / 27.9 MB | 248.8 ms / 27.9 MB | 288.8 ms / 71.7 MB | 549.7 ms / 28.1 MB |
| **Kotlin** (`2.1.10` / JDK 21) | 454.8 ms / 45.4 MB | 637.8 ms / 44.5 MB | 304.6 ms / 43.5 MB | 221.5 ms / 319.9 MB | 645.3 ms / 42.9 MB |
| **Python** (`3.12.3`) | 21.11 s / 10.4 MB | 21.25 s / 10.6 MB | 5.60 s / 10.0 MB | 1.61 s / 18.0 MB | 40.65 s / 10.4 MB |

### Lightweight Thread Scaling (`1K` to `16K` Tasks, 2,000 step Data-Dependent Work/Task)

| Language | 1K Tasks | 4K Tasks | 16K Tasks | 16K Peak RSS |
| --- | ---: | ---: | ---: | ---: |
| **`up`** (`upflow`) | **2.07 ms** | **3.62 ms** | **10.54 ms** | **3.3 MB** |
| **Go** (goroutines) | 2.45 ms | 4.47 ms | 12.29 ms | 5.8 MB |
| **C#** (`Task.Run`) | 38.91 ms | 45.24 ms | 76.71 ms | 32.3 MB |
| **Kotlin** (JDK 21 VT) | 70.80 ms | 79.87 ms | 116.94 ms | 57.8 MB |
| **C++** (`std::thread`) | 25.43 ms | 97.82 ms | 387.44 ms | 133.1 MB |
| **Rust** (`std::thread`) | 30.01 ms | 116.53 ms | 463.98 ms | 134.3 MB |
| **Python** (`threading`) | 493.43 ms | 1,934.57 ms | 7,589.54 ms | 46.1 MB |

### Multi-Module Cold Compile Time (Median of 3, Cache Cleared & OS Page Cache Dropped Per Build)

| Language | 10 Modules | 25 Modules | 50 Modules |
| --- | ---: | ---: | ---: |
| **`up`** (`src -O2 --no-cache`) | 407.6 ms | **508.3 ms** | **476.9 ms** |
| **C** (`gcc -O2`) | **350.3 ms** | 560.2 ms | 882.6 ms |
| **Rust** (`rustc -O`) | 897.6 ms | 1,031.4 ms | 977.6 ms |
| **Go** (`go build`, `go clean -cache`) | 3,364.0 ms | 3,463.7 ms | 3,366.9 ms |
| **C#** (`dotnet build -c Release --no-incremental`) | 1,197.5 ms | 1,144.6 ms | 3,886.3 ms |
| **C++** (`g++ -O2`) | 1,434.4 ms | 2,903.2 ms | 5,246.1 ms |
| **Kotlin** (`kotlinc -include-runtime`) | 4,424.4 ms | 4,745.4 ms | 5,202.5 ms |

### WebAssembly (`wasm32-wasi`, Node.js v24.24.0 V8 WASI, Median of 5 Runs)

All 4 languages are compiled with release optimizations (`up -O3`, `zig cc -O3 -msimd128 -mbulk-memory -fno-math-errno`, `rustc -C opt-level=3 -C lto=fat -C target-feature=+simd128,+bulk-memory`, `GOOS=wasip1 GOARCH=wasm go build -ldflags="-s -w"`) and verified for byte-for-byte stdout parity via `up run benchmarks/wasm_run.up`.

| Language | `binary_trees` (D=16) | `fannkuch_redux` (10) | `spectral_norm` (2000) | `nbody` (5M) |
| --- | ---: | ---: | ---: | ---: |
| **`up`** (`wasm32-wasi -O3`) | **81.9 ms** / **2.1 MiB (33p)** / 35.3 KiB | **188.3 ms** / 128 KiB (2p) / 39.0 KiB | **209.8 ms** / **128 KiB (2p)** / 36.7 KiB | 409.1 ms / **64 KiB (1p)** / 34.2 KiB |
| **C** (`zig cc -O3 -msimd128`) | 442.2 ms / 4.1 MiB (65p) / **26.8 KiB** | 212.1 ms / **64 KiB (1p)** / **23.6 KiB** | 210.9 ms / 128 KiB (2p) / **26.3 KiB** | 333.7 ms / **64 KiB (1p)** / **23.9 KiB** |
| **Rust** (`wasm32-wasip1 -O3 LTO`) | 263.5 ms / 5.1 MiB (81p) / 39.6 KiB | 196.2 ms / 1088 KiB (17p) / 41.1 KiB | 211.0 ms / 1088 KiB (17p) / 62.1 KiB | **324.7 ms** / 1088 KiB (17p) / 63.2 KiB |
| **Go** (`wasip1/wasm -s -w`) | 2,788.9 ms / 49.3 MiB (789p) / 2,050.2 KiB | 485.1 ms / 25.3 MiB (405p) / 2,049.1 KiB | 362.3 ms / 25.3 MiB (405p) / 2,048.6 KiB | 556.8 ms / 25.3 MiB (405p) / 2,049.8 KiB |

### Android 4 Stack Summary (`up` vs Native C++ NDK, Kotlin, and Flutter)

Measured on Android 14 (API 34 `x86_64` KVM, 4 vCPU, 4 GiB RAM) on the same isolated GCP `n2-standard-8` host. See [benchmarks/android/README.md](./android/README.md) for the complete breakdown, memory metrics (`PSS`, `Private Dirty`, `VmRSS`, `VmHWM`), `gfxinfo` percentiles, and per-kernel timings.

| Stack | APK (`x86_64` / dual) | Cold Start | Idle PSS | Post-Compute PSS | `nbody` (500k) | UI 100f Med |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** / **256.6 KB** | **634 ms** | **26.7 MB** | 31.9 MB | **33.4 ms** | 25.67 ms (`memLive=0`) |
| **Native C++ NDK (`-O2`)** | 564.5 KB / 1,160.6 KB | 669 ms | 27.0 MB | **29.6 MB** | 36.8 ms | 21.77 ms |
| **Kotlin Android (ART)** | 1,344.4 KB | 761 ms | 33.3 MB | 34.7 MB | 37.7 ms | 19.28 ms |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB / 30,859.8 KB | 904 ms | 65.6 MB | 74.9 MB | 135.2 ms | **15.37 ms** |
