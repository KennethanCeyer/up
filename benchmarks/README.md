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
- **Toolchains:** `up 0.3.0` (commit `af0330f`, embedded in-process LLVM 18 + LLD 18, run `#50010113614`), `gcc 13.3.0`, `g++ 13.3.0`, `rustc 1.100.1`, `go 1.23.6`, `.NET 8.0.134`, `kotlinc 2.1.10` + OpenJDK `21.0.13.1`, `Python 3.12.3`, `Node.js v24.24.0`, `Android NDK 27.2.12479018`, `Flutter 3.50.3`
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
| **`up`** (`src -O3`) | **399.8 ms** / 1.8 MB | **194.8 ms** / 1.8 MB | **206.3 ms** / 1.5 MB | **176.6 ms** / 10.5 MB | **520.3 ms** / 1.9 MB |
| **C** (`gcc 13.3 -O3`) | 288.6 ms / 1.7 MB | 195.8 ms / 2.2 MB | 248.1 ms / 1.5 MB | 237.0 ms / 9.5 MB | 527.7 ms / 1.7 MB |
| **C++** (`g++ 13.3 -O3`) | 287.5 ms / 1.7 MB | 195.6 ms / 2.2 MB | 245.6 ms / 1.5 MB | 234.2 ms / 9.5 MB | 547.9 ms / 3.9 MB |
| **Rust** (`rustc 1.100 -O`) | 278.6 ms / 2.0 MB | 219.0 ms / 2.2 MB | 196.5 ms / 2.1 MB | 298.1 ms / 10.1 MB | 546.2 ms / 2.4 MB |
| **Go** (`go 1.23.6`) | 405.2 ms / 1.7 MB | 249.8 ms / 1.5 MB | 223.4 ms / 1.7 MB | 574.8 ms / 11.5 MB | 549.4 ms / 1.6 MB |
| **C#** (`.NET 8 Release`) | 609.3 ms / 27.9 MB | 280.4 ms / 27.9 MB | 248.8 ms / 27.9 MB | 288.8 ms / 71.7 MB | 549.7 ms / 28.1 MB |
| **Kotlin** (`2.1.10` / JDK 21) | 454.8 ms / 45.4 MB | 637.8 ms / 44.5 MB | 304.6 ms / 43.5 MB | 221.5 ms / 319.9 MB | 645.3 ms / 42.9 MB |
| **Python** (`3.12.3`) | 21.11 s / 10.4 MB | 21.25 s / 10.6 MB | 5.60 s / 10.0 MB | 1.61 s / 18.0 MB | 40.65 s / 10.4 MB |

### Lightweight Thread Scaling (`1K` to `16K` Tasks, 2,000 step Data-Dependent Work/Task)

| Language | 1K Tasks | 4K Tasks | 16K Tasks | 16K Peak RSS |
| --- | ---: | ---: | ---: | ---: |
| **`up`** (`upflow`) | **2.25 ms** | **3.86 ms** | **10.83 ms** | **3.8 MB** |
| **Go** (goroutines) | 2.55 ms | 4.41 ms | 13.25 ms | 5.4 MB |
| **C#** (`Task.Run`) | 38.91 ms | 45.24 ms | 76.71 ms | 32.3 MB |
| **Kotlin** (JDK 21 VT) | 70.80 ms | 79.87 ms | 116.94 ms | 57.8 MB |
| **C++** (`std::thread`) | 24.70 ms | 98.16 ms | 382.97 ms | 133.1 MB |
| **Rust** (`std::thread`) | 31.09 ms | 118.52 ms | 466.17 ms | 134.1 MB |
| **Python** (`threading`) | 493.43 ms | 1,934.57 ms | 7,589.54 ms | 46.1 MB |

### Multi-Module Cold Compile Time (Median of 3, Cache Cleared & OS Page Cache Dropped Per Build)

| Language | 10 Modules | 25 Modules | 50 Modules |
| --- | ---: | ---: | ---: |
| **`up`** (`src -O2 --no-cache`) | 656.2 ms | 741.4 ms | 877.8 ms |
| **C** (`gcc -O2`) | **310.3 ms** | **483.9 ms** | **771.6 ms** |
| **Rust** (`rustc -O`) | 815.9 ms | 824.5 ms | 831.1 ms |
| **Go** (`go build`, `go clean -cache`) | 3,409.4 ms | 3,309.2 ms | 3,345.9 ms |
| **C#** (`dotnet build -c Release --no-incremental`) | 1,197.5 ms | 1,144.6 ms | 3,886.3 ms |
| **C++** (`g++ -O2`) | 1,391.1 ms | 2,729.0 ms | 4,952.9 ms |
| **Kotlin** (`kotlinc -include-runtime`) | 4,424.4 ms | 4,745.4 ms | 5,202.5 ms |

### WebAssembly (`wasm32-wasi`, Node.js v24.24.0 V8 WASI, Median of 5 Runs)

All 4 languages are compiled with release optimizations (`up -O3`, `zig cc -O3 -msimd128 -mbulk-memory -fno-math-errno`, `rustc -C opt-level=3 -C lto=fat -C target-feature=+simd128,+bulk-memory`, `GOOS=wasip1 GOARCH=wasm go build -ldflags="-s -w"`) and verified for byte-for-byte stdout parity via `up run benchmarks/wasm_run.up`.

| Language | `binary_trees` (D=16) | `fannkuch_redux` (10) | `spectral_norm` (2000) | `nbody` (5M) |
| --- | ---: | ---: | ---: | ---: |
| **`up`** (`wasm32-wasi -O3`) | **81.9 ms** / **2.1 MiB (33p)** / 35.2 KiB | 215.4 ms / 128 KiB (2p) / 42.8 KiB | **209.7 ms** / **128 KiB (2p)** / 40.2 KiB | 431.6 ms / 128 KiB (2p) / 40.9 KiB |
| **C** (`zig cc -O3 -msimd128`) | 429.4 ms / 4.1 MiB (65p) / **26.8 KiB** | 212.0 ms / **64 KiB (1p)** / **23.6 KiB** | 212.3 ms / 128 KiB (2p) / **26.3 KiB** | 336.7 ms / **64 KiB (1p)** / **23.9 KiB** |
| **Rust** (`wasm32-wasip1 -O3 LTO`) | 261.2 ms / 5.1 MiB (81p) / 39.6 KiB | **196.0 ms** / 1088 KiB (17p) / 41.1 KiB | 210.8 ms / 1088 KiB (17p) / 62.1 KiB | **323.8 ms** / 1088 KiB (17p) / 63.2 KiB |
| **Go** (`wasip1/wasm -s -w`) | 2,807.1 ms / 49.4 MiB (791p) / 2,283.0 KiB | 483.6 ms / 25.4 MiB (407p) / 2,281.8 KiB | 359.6 ms / 25.4 MiB (407p) / 2,281.3 KiB | 554.3 ms / 25.4 MiB (407p) / 2,282.6 KiB |

### Android 4 Stack Summary (`up` vs Native C++ NDK, Kotlin, and Flutter)

Measured on Android 14 (API 34 `x86_64` KVM, 4 vCPU, 4 GiB RAM) on the same isolated GCP `n2-standard-8` host. See [benchmarks/android/README.md](./android/README.md) for the complete breakdown, memory metrics (`PSS`, `Private Dirty`, `VmRSS`, `VmHWM`), `gfxinfo` percentiles, and per-kernel timings.

| Stack | APK (`x86_64` / dual) | Cold Start | Idle PSS | Post-Compute PSS | `nbody` (500k) | UI 100f Med |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** / **256.6 KB** | **634 ms** | **26.7 MB** | 31.9 MB | **33.4 ms** | 25.67 ms (`memLive=0`) |
| **Native C++ NDK (`-O2`)** | 564.5 KB / 1,160.6 KB | 669 ms | 27.0 MB | **29.6 MB** | 36.8 ms | 21.77 ms |
| **Kotlin Android (ART)** | 1,344.4 KB | 761 ms | 33.3 MB | 34.7 MB | 37.7 ms | 19.28 ms |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB / 30,859.8 KB | 904 ms | 65.6 MB | 74.9 MB | 135.2 ms | **15.37 ms** |
