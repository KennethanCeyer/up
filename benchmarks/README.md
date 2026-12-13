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
  run.py           Reproducible build, output-verification, and timing runner
```

## Fairness Rules

1. **Identical algorithms and problem sizes:**
   - `binary_trees`: `minDepth=4`, `maxDepth=16`, `stretchDepth=17`, single-threaded recursive allocation, checksum traversal, and deallocation (`malloc`/`free` in C/C++, `Box` in Rust, lexical scopes in `up`, GC in Go/C#/Kotlin/Python). No custom arenas or node pools in any language.
   - `fannkuch_redux`: `N=10`, identical permutation-flipping inner loop across all 8 languages (`73196` / `Pfannkuchen(10) = 38`).
   - `mandelbrot_mt`: `4000x4000`, `maxIter=50`, 4 equal horizontal bands combined with XOR checksum.
   - `nbody`: 5-body symplectic integrator, `5,000,000` steps, `dt=0.01`, matching 9-decimal start and end energy (`-0.169075164`, `-0.169096567`).
   - `spectral_norm`: `N=2000`, 10 power iterations of `evalA` / `evalAu` / `evalAtu`, matching `1.274224153`.
   - `thread_scaling`: `N ∈ {1000, 2000, 4000, 8000, 16000}` concurrent tasks, each executing the same 200-iteration integer bit-mix loop `((id * 31 + j) ^ (j * 7)) & 1023`, summed after joining all tasks.
2. **Standard library only:** No third-party packages, crates, or external runtimes. In `thread_scaling`, languages with built-in M:N schedulers use their standard concurrency primitive (`up` `upflow`, Go goroutines, C# `Task.Run`, Kotlin JDK 21 virtual threads), while languages without a stdlib M:N runtime use standard OS threads (`C++` `std::thread`, `Rust` `std::thread`, `Python` `threading.Thread`).
3. **Byte-for-byte output verification:** `run.py` asserts that every language produces the exact same stdout on every benchmark before recording timings or RSS.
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
UP_BIN=/path/to/up python3 benchmarks/run.py

# Run a single suite or subset of languages
UP_BIN=/path/to/up python3 benchmarks/run.py --only binary_trees,thread_scaling --langs up,c,rust,go
```
