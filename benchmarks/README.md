# Multi-Language Benchmarks

This directory contains the complete, auditable source code for every language included in the `up` benchmark charts in [README.md](../README.md), organized by benchmark and language folder so that every comparison can be inspected and reproduced independently.

## Directory Layout

```text
benchmarks/
  binary_trees/    {up, c, cpp, rust, go, csharp, kotlin, python}/
  fannkuch_redux/  {up, c, cpp, rust, go, csharp, kotlin, python}/
  mandelbrot_mt/   {up, c, cpp, rust, go, csharp, kotlin, python}/
  nbody/           {up, c, cpp, rust, go, csharp, kotlin, python}/
  spectral_norm/   {up, c, cpp, rust, go, csharp, kotlin, python}/
  thread_scaling/  {up, cpp, rust, go, csharp, kotlin, python}/
  run.up           Reproducible pure-up build, output-verification, and timing runner
  wasm_run.up      Reproducible wasm32-wasi build, parity, time, linear-memory, and size runner
```

## Fairness Rules

1. **Identical algorithms and problem sizes:**
   - `binary_trees`: `minDepth=4`, `maxDepth=16`, `stretchDepth=17`, single-threaded recursive allocation, checksum traversal, and deallocation (`malloc`/`free` in C/C++, `Box` in Rust, lexical scopes in `up`, GC in Go/C#/Kotlin/Python). No custom arenas or node pools in any language.
   - `fannkuch_redux`: `N=10`, identical permutation-flipping inner loop across all 8 languages (`73196` / `Pfannkuchen(10) = 38`).
   - `mandelbrot_mt`: `4000x4000`, `maxIter=50`, 4 equal horizontal bands combined with XOR checksum.
   - `nbody`: 5-body [symplectic integrator](https://en.wikipedia.org/wiki/Symplectic_integrator), `5,000,000` steps, `dt=0.01`, matching 9-decimal start and end energy (`-0.169075164`, `-0.169096567`).
   - `spectral_norm`: `N=2000`, 10 [power iterations](https://en.wikipedia.org/wiki/Power_iteration) of `evalA` / `evalAu` / `evalAtu`, matching `1.274224153`.
   - `thread_scaling`: `N ∈ {1000, 2000, 4000, 8000, 16000}` concurrent tasks, each executing a 2,000-iteration data-dependent [LCG](https://en.wikipedia.org/wiki/Linear_congruential_generator)+[xorshift](https://en.wikipedia.org/wiki/Xorshift) loop (`x = ((x * 1103515245 + 12345) ^ (x >> 13)) & 2147483647`, `acc += x & 1023`, overflow-free across signed 64-bit integers and non-vectorizable), summed after joining all tasks.
2. **Standard library only:** No third-party packages, crates, or external runtimes. In `thread_scaling`, languages with built-in M:N schedulers use their standard concurrency primitive (`up` `upflow`, Go goroutines, C# `Task.Run`, Kotlin JDK 21 virtual threads), while languages without a stdlib M:N runtime use standard OS threads (`C++` `std::thread`, `Rust` `std::thread`, `Python` `threading.Thread`).
3. **Byte-for-byte output verification:** `run.up` asserts that every language produces the exact same stdout on every benchmark before recording timings or RSS.
4. **Standard release flags:**
   - `up`: `up build -O3 --no-cache`
   - `c`: `gcc -O3 ... -lm` (`-lpthread` for `mandelbrot_mt`)
   - `cpp`: `g++ -O3 -std=c++17 ... -lm` (`-lpthread` where needed)
   - `rust`: `rustc -O`
   - `go`: `go build`
   - `csharp`: `dotnet build -c Release`
   - `kotlin`: `kotlinc -include-runtime -d app.jar` executed on JDK 21
   - `python`: `python3`

## Running

```bash
# Verify stdout parity and measure all available toolchains
UP_BIN=/path/to/up up run benchmarks/run.up

# Run a single suite or subset of languages
UP_BIN=/path/to/up BENCH_ONLY=binary_trees,thread_scaling BENCH_LANGS=up,c,rust,go up run benchmarks/run.up

# Run WebAssembly (wasm32-wasi) comparison across up, C, Rust, and Go on Node.js WASI
UP_BIN=/path/to/up up run benchmarks/wasm_run.up
```

## Latest Measured Results

Measured on **AMD Ryzen 9 3900X (12C/24T), 31 GiB RAM, Linux 5.15 WSL2** with the self-hosted `src/` compiler (`-O3` for runtime benchmarks, `-O2` for multi-module compile time). All outputs were verified byte-for-byte identical across all languages.

### Benchmarks Game (Median Time / Peak RSS)

| Language | `nbody` (5M) | `spectral_norm` (2000) | `fannkuch_redux` (10) | `binary_trees` (D=16) | `mandelbrot_mt` (4000×4000) |
|---|---:|---:|---:|---:|---:|
| **up** (`src` `-O3`) | **462.2 ms** / 1.8 MB | **199.8 ms** / 1.9 MB | **167.6 ms** / 1.5 MB | **192.7 ms** / 10.5 MB | **361.7 ms** / 1.9 MB |
| **C** (`gcc -O3`) | 492.6 ms / 2.0 MB | 205.0 ms / 1.9 MB | 228.8 ms / 1.5 MB | 215.5 ms / 9.5 MB | 361.4 ms / 1.7 MB |
| **C++** (`g++ -O3`) | 488.2 ms / 1.8 MB | 203.1 ms / 1.9 MB | 225.6 ms / 1.5 MB | 203.0 ms / 9.5 MB | 353.3 ms / 3.9 MB |
| **Rust** (`rustc -O`) | 263.4 ms / 2.0 MB | 199.2 ms / 2.1 MB | 155.2 ms / 1.9 MB | 304.1 ms / 10.1 MB | 363.7 ms / 2.3 MB |
| **Go** (`go build`) | 422.9 ms / 3.6 MB | 199.0 ms / 3.6 MB | 192.1 ms / 3.6 MB | 788.0 ms / 18.5 MB | 357.1 ms / 3.6 MB |
| **C#** (`.NET 8 Release`) | 674.4 ms / 27.2 MB | 328.3 ms / 27.1 MB | 280.5 ms / 29.1 MB | 399.8 ms / 51.8 MB | 468.3 ms / 27.6 MB |
| **Kotlin** (JDK 21) | 556.0 ms / 50.8 MB | 407.7 ms / 50.1 MB | 286.0 ms / 46.8 MB | 194.0 ms / 299.5 MB | 464.2 ms / 46.3 MB |
| **Python** (3.13.5) | 25.99 s / 9.5 MB | 28.42 s / 9.6 MB | 5.67 s / 9.3 MB | 1.98 s / 17.0 MB | 43.64 s / 9.8 MB |

### Lightweight Thread Scaling (`1K` → `16K` Tasks, 2,000-step Data-Dependent Work/Task)

Sequential baseline for 16,000 tasks in `up` is `55.3 ms`; parallel `upflow` completes in `9.9 ms` (`5.6×` multi-core speedup including spawn/join).

| Language | 1K Tasks | 4K Tasks | 16K Tasks | 16K Peak RSS |
|---|---:|---:|---:|---:|
| **up** (`upflow`) | 4.2 ms | 5.2 ms | **9.9 ms** | **5.5 MB** |
| **Go** (goroutines) | 4.0 ms | 7.2 ms | 13.5 ms | 10.6 MB |
| **C#** (`Task.Run`) | 112.0 ms | 123.3 ms | 160.8 ms | 36.7 MB |
| **Kotlin** (JDK 21 VT) | 132.3 ms | 152.8 ms | 198.3 ms | 81.7 MB |
| **Rust** (`std::thread`) | 72.7 ms | 287.2 ms | 1,131.7 ms | 135.0 MB |
| **C++** (`std::thread`) | 66.3 ms | 269.5 ms | 1,141.8 ms | 134.8 MB |
| **Python** (`threading`) | 663.7 ms | 2,232.3 ms | 9,172.3 ms | 178.6 MB |

### Multi-Module Cold User Compile Time (Median)

| Language | 10 Modules | 25 Modules | 50 Modules |
|---|---:|---:|---:|
| **up** (`src -O2 --no-cache`) | 701.0 ms | 1,323.9 ms | 1,396.3 ms |
| **Rust** (`rustc -O`) | 511.7 ms | 570.4 ms | 556.8 ms |
| **Go** (`go build`, stdlib cached) | 331.0 ms | 570.1 ms | 747.0 ms |
| **C** (`gcc -O2`) | 325.8 ms | 898.7 ms | 1,342.6 ms |
| **C#** (`dotnet build -c Release`) | 2,053.0 ms | 2,094.5 ms | 1,407.5 ms |
| **Kotlin** (`kotlinc`) | 9,947.9 ms | 12,574.0 ms | 12,469.3 ms |
| **C++** (`g++ -O2`) | 4,595.9 ms | 11,035.6 ms | 18,319.2 ms |

### WebAssembly (`wasm32-wasi`, Node.js v24 V8 WASI, Median of 5 Runs)

All 4 languages are compiled with release optimizations (`up -O3`, `zig cc -O3 -msimd128 -mbulk-memory -fno-math-errno`, `rustc -C opt-level=3 -C lto=fat -C target-feature=+simd128,+bulk-memory`, `GOOS=wasip1 GOARCH=wasm go build -ldflags="-s -w"`) and verified for byte-for-byte stdout parity via `up run benchmarks/wasm_run.up`.

| Language | `binary_trees` (D=16) | `fannkuch_redux` (10) | `spectral_norm` (2000) | `nbody` (5M) |
|---|---:|---:|---:|---:|
| **up** (`wasm32-wasi -O3`) | **126.1 ms** / **2.1 MiB (33p)** / 35.2 KiB | 334.2 ms / **128 KiB (2p)** / 42.8 KiB | 533.4 ms / **128 KiB (2p)** / 40.2 KiB | 1378.3 ms / **128 KiB (2p)** / 40.9 KiB |
| **C** (`zig cc -O3 -msimd128`) | 546.4 ms / 4.1 MiB (65p) / 26.8 KiB | 315.3 ms / 64 KiB (1p) / 23.6 KiB | 500.5 ms / 128 KiB (2p) / 26.3 KiB | 1084.5 ms / 64 KiB (1p) / 23.9 KiB |
| **Rust** (`wasm32-wasip1 -O3 LTO`) | 366.8 ms / 5.1 MiB (81p) / 39.6 KiB | 300.6 ms / 1088 KiB (17p) / 41.1 KiB | 430.4 ms / 1088 KiB (17p) / 62.1 KiB | 921.6 ms / 1088 KiB (17p) / 63.2 KiB |
| **Go** (`wasip1/wasm -s -w`) | 6383.5 ms / 20.0 MiB (320p) / 2338.7 KiB | 1317.6 ms / 8192 KiB (128p) / 2337.6 KiB | 951.7 ms / 8192 KiB (128p) / 2337.0 KiB | 1653.9 ms / 8192 KiB (128p) / 2338.0 KiB |
