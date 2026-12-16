<p align="center">
  <img src="./docs/logo_dark.svg#gh-dark-mode-only" width="144" alt="up logo" />
  <img src="./docs/logo_light.svg#gh-light-mode-only" width="144" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A self-hosted LLVM 18 compiled systems language with scope-based memory, lightweight M:N concurrency, and expressive syntax.
</p>

<p align="center">
  <a href="https://github.com/KennethanCeyer/up/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/KennethanCeyer/up/ci.yml?branch=main&style=flat&label=CI&labelColor=222222" alt="CI" /></a>
  <a href="https://github.com/KennethanCeyer/up/releases"><img src="https://img.shields.io/github/v/release/KennethanCeyer/up?style=flat&label=release&labelColor=222222&color=555555" alt="Release" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/KennethanCeyer/up?style=flat&label=license&labelColor=222222&color=555555" alt="License" /></a>
  <a href="./docs/concepts/bootstrap.md"><img src="https://img.shields.io/badge/self--hosted-LLVM%2018-555555?style=flat&labelColor=222222" alt="Self-hosted LLVM 18" /></a>
</p>

<p align="center">
  <img src="./docs/assets/demo_dark.svg#gh-dark-mode-only" width="680" alt="up coding and execution demo" />
  <img src="./docs/assets/demo_light.svg#gh-light-mode-only" width="680" alt="up coding and execution demo" />
</p>

<p align="center">
  <sub>Writing parallel <code>up</code> / <code>down</code> code, running with <code>up run</code>, and compiling an LLVM <code>-O3</code> native binary. Recorded with <a href="https://github.com/KennethanCeyer/termrec">termrec</a>.</sub>
</p>

> [!WARNING]
> **Experimental project under active development.** `up` is not finished and is not intended for production use. Language syntax, runtime internals, standard library packages, and compiler flags can change without notice.

`up` compiles directly to native machine code through [LLVM 18 IR](https://llvm.org/docs/LangRef.html) without a [tracing garbage collector](https://en.wikipedia.org/wiki/Tracing_garbage_collection), object [reference counting](https://en.wikipedia.org/wiki/Reference_counting), or C runtime files. The [self-hosted](https://en.wikipedia.org/wiki/Self-hosting_%28compilers%29) compiler (`src/` and `runtime/*.ll`) reclaims owned subtrees synchronously on lexical scope exit, isolates eligible cyclic graphs in detached micro-regions, validates non-owning handles with generational checks (`Weak<T>`), and compiles high-level pipelines, DSLs, and lightweight threads directly to native code.

## Isomorphic Language & Platform Support

A core goal of `up` is serving as a single isomorphic language across systems programming, backend services, data pipelines, web apps, desktop GUIs, and mobile targets:

- **Dependency Reuse**: Share domain models, parsers, validators, and cryptography directly across server, browser, desktop, and CLI without rewrites or glue layers.
- **Real Threading in Scripts**: Run `.up` scripts instantly with `up --script` (powered by the decoupled `upx` Bytecode VM and JIT) or compile natively with `upflow` M:N threads and `.lazy().parallel(n)` without a GIL or single-threaded ceiling.
- **Identical Logic Everywhere**: Execute the exact same business rules and validation on both client and server, eliminating drift and duplicate maintenance.
- **Cross-Device Screen Portability**: Port shared state and declarative UI layouts across web (`uptrans`), desktop (`upkit`), Android (`examples/android`), and iOS (`examples/ios`).

| Domain | Status | Platforms | Toolchain & Stack |
| --- | --- | --- | --- |
| Systems Programming | ✅ Supported | Linux, macOS, Windows | `up` LLVM 18, `@c.extern`, `CMem`, `atomic`, `io_uring` |
| Backend & Networking | ✅ Supported | Linux, macOS, Windows | [`uplift`](https://uplift.uplang.dev) async HTTP/SSE/WS, `tcp`/`udp`/`net`, `upflow`, OpenAPI |
| Data Analysis & Pipelines | ✅ Supported | Linux, macOS, Windows | `upquery`, fused `.lazy().parallel(n)`, reactive `watch` streams, SIMD `-O3` |
| Web & SSR | ✅ Supported | Browser, SSR / Node | [`uptrans`](https://uptrans.uplang.dev) ES2022 + `.upx` React 19 JSX + zero-dep native bundler |
| WebAssembly (`wasm32`) | ✅ Supported | Browser WASM, WASI (Node, Wasmtime, Edge) | LLVM 18 `--target wasm32-wasi` & zero-import `--target wasm32` (`@wasm.export`, SIMD128) |
| Desktop GUI Applications | ✅ Supported | macOS, Linux, Windows | [`upkit`](https://upkit.uplang.dev) cross-platform GUI toolkit, [`upterm`](https://upterm.uplang.dev) |
| Mobile (Android) | ✅ Supported | Android (`aarch64`, `x86_64`) | LLVM NDK cross-compile (`--target aarch64-linux-android`, `--shared`), `uptrans emit-java` & native JNI bridge, declarative `up_ui` |
| Mobile (iOS) | ✅ Supported | iOS (`aarch64` device, `arm64` & `x86_64` simulator) | LLVM Mach-O cross-compile (`--target aarch64-apple-ios`), `uptrans emit-swift` & C-ABI bridge (`UpBridge.h`), SwiftUI/UIKit host |

## Key Strengths

Expand any section below for verified examples and implementation details.

<details>
<summary>Expressive syntax, chaining, and DSL extensibility</summary>

`up` combines static native compilation with receiver methods, single-expression `=>` bodies, left-to-right method chaining, SQL-like `upquery` pipelines, fused `.lazy()` iterators, reactive `watch` streams, and `@` annotations inspectable at compile time via `reflect`:

```up
# Receiver extension methods and single-expression bodies
func int.clamp(lo: int, hi: int) -> int => if it < lo { lo } else if it > hi { hi } else { it }

# Declarative upquery compiled to native loops
highScores = upquery items where item.score >= 80 orderby item.score desc select item.name

# Chained formatting and zero-copy views
label = (128).clamp(0, 100).toFloat(2)
head = buf.readN(0, 16)
```

Guides: [Chaining and upquery](./docs/concepts/chaining_and_upquery.md), [Annotations and Reflect](./docs/concepts/annotations.md).

</details>

<details>
<summary>Lightweight M:N concurrency with compile-time flow settlement</summary>

Parallel work is launched with `up` (`UpFlow<T>`) on an M:N work-stealing pool and joined with `down`. The compiler rejects unhandled flows at compile time (`E_FLOW_UNHANDLED`). `FlowPool`, `<...>` `Pipe` literals, stackful `side` coroutines, `atomic` primitives, and `asyncio` / `io_uring` are built into the language:

```up
func taskWork(id: int) -> int {
    x = (id * 2654435761 + 1013904223) & 2147483647
    acc = 0
    for j in range(2000) {
        x = ((x * 1103515245 + 12345) ^ (x >> 13)) & 2147483647
        acc += x & 1023
    }
    return acc
}

func runParallel(n: int) -> int {
    flows = List<UpFlow<int>>()
    for i in range(n) { flows.push(up taskWork(i)) }
    tot = 0
    for i in range(len(flows)) { tot += down flows[i] }
    return tot
}
```

In the `thread_scaling` benchmark below, spawning and joining 8,000 concurrent tasks completes in **8.9 ms** with **4.8 MB** peak RSS. Guide: [Concurrency](./docs/concepts/concurrency.md).

</details>

<details>
<summary>Strict static types and deterministic scope-based memory</summary>

Local, return, and generic type inference work alongside fixed-width numerics, fixed-length `Array[T|N]`, first-class `enum`, `interface`, `abstract`/`virtual`, union types (`A | B`), `Pick`/`Omit`, `Frozen<T>`, `Weak<T>`, and compile-time `no` error guarantees. Owned heap subtrees are freed deterministically on scope exit and container overwrite, verified at 0 leaked bytes across all 18 test suites and 6 benchmarks:

```up
type UserSummary = Pick<User, "id" | "name">

func parsePort(raw: str) -> int | str {
    n = raw.toInt()
    if n <= 0 || n > 65535 { return "invalid port" }
    return n
}

func readHeader(data: Bytes) -> int {
    slice = data.readN(0, 4)   # borrow-checked zero-copy view
    return len(slice)
}
```

Guides: [Type System](./docs/concepts/type_system.md), [Memory Model](./docs/concepts/memory_model.md).

</details>

<details>
<summary>Direct C ABI interoperability with zero C wrapper files</summary>

`@c.extern`, `@c.struct` (regular and packed), `@c.callback`, and scope-managed `CMem` buffers call system libraries directly from `.up` without writing C glue code or leaking raw allocations:

```up
import c

@c.extern(lib = "libc.so.6", sym = "uname")
func sysUname(buf: Ptr) -> int32

func hostArch() -> str {
    buf = c.alloc(512)          # freed automatically on scope exit
    _ = sysUname(buf.ptr())
    return buf.ptr().offset(260).readStr()
}
```

Guide: [C Interoperability](./docs/concepts/c_interop.md).

</details>

<details>
<summary>Built-in developer tooling and companion projects</summary>

`up` ships with an LLVM 18 interactive REPL (`up repl`), parallel test runner with coverage (`up test --coverage`), built-in `mock` module, linter (`up lint`), documentation generator (`up doc`), package manager (`up pkg`), and LSP server (`up lsp`).

| Project | Role | Execution / Output |
| --- | --- | --- |
| [**up**](https://github.com/KennethanCeyer/up) | Native AOT compiler and toolchain | LLVM 18 `-O0`/`-O2`/`-O3` native binaries, 1.4 - 1.8 MB RSS |
| [**upx**](https://github.com/KennethanCeyer/upx) | Scripting VM and sandbox engine (`up --script`) | Native x86-64 JIT + portable register Bytecode VM, 3.2 - 3.4 MB RSS |
| [**uptrans**](https://github.com/KennethanCeyer/uptrans) | Multi-target transpiler and ecosystem bridge | ES2022/JSX web bundles, Java 8 Android SDK + JNI bridges, Swift 5.9 iOS + Mach-O C-ABI bridges |
| [**up.image**](https://github.com/KennethanCeyer/up.image) | Official `upkg` 2D graphics & image processing | Vector/raster canvas, filters, PNG/JPEG/BMP/TGA/QOI/SVG codecs ([image.uplang.dev](https://image.uplang.dev)) |
| [**up.audio**](https://github.com/KennethanCeyer/up.audio) | Official `upkg` audio DSP & synthesis | WAV/AIFF/AU codecs, PolyBLEP/FM/Karplus-Strong synths, Biquad/FIR, FFT/STFT/MFCC, studio FX ([audio.uplang.dev](https://audio.uplang.dev)) |
| [**up.num**](https://github.com/KennethanCeyer/up.num) | Official `upkg` N-D numerical computing | `NdArray`, broadcasting, blocked/parallel linear algebra, FFT, statistics, ODEs, sparse, `.npy` ([num.uplang.dev](https://num.uplang.dev)) |
| [**up.ml**](https://github.com/KennethanCeyer/up.ml) | Official `upkg` machine learning & LLMs | Reverse-mode autograd, CNN/RNN/Transformer, Llama/Qwen/Gemma (`safetensors`/GGUF), LoRA/DPO, RL, distributed & edge serving, multi-backend devices ([ml.uplang.dev](https://ml.uplang.dev)) |

</details>

## A Quick Look

![up code example](./docs/assets/code_preview_dark.svg#gh-dark-mode-only)
![up code example](./docs/assets/code_preview_light.svg#gh-light-mode-only)

![up output example](./docs/assets/output_preview_dark.svg#gh-dark-mode-only)
![up output example](./docs/assets/output_preview_light.svg#gh-light-mode-only)

Temporary heap values created inside the block are reclaimed on exit, while parallel `up` calls run on the M:N work-helping pool and join via `down`.

## Install

Install the latest prebuilt release (`up` binary, LLVM 18 IR runtime, and embedded in-process LLVM 18 + LLD 18 backend) with one command — no separate `zig` or `clang-18` installation required:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

Prebuilt releases for `linux-x86_64`, `linux-aarch64`, `darwin-arm64`, `darwin-x86_64`, and `windows-x86_64` bundle the in-process LLVM 18 codegen and LLD 18 linker (`ELF`, `Mach-O`, `COFF`, `WebAssembly`) together with minimal cross-linking sysroot stubs. You can still opt into an external driver (`zig cc` or `clang-18`) at any time via `UP_BACKEND=driver` or `UP_LLVM_DRIVER`, and inspect the active backend with `up version --verbose`.

<details>
<summary>Other install options (wget, pinned version, release tarball, build from source)</summary>

With `wget`:

```bash
wget -qO- https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

Pin a specific release or choose a custom install directory:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | UP_VERSION=v0.2.0 UP_INSTALL_DIR=~/.local/bin sh
```

Manual download from [GitHub Releases](https://github.com/KennethanCeyer/up/releases):

```bash
curl -fsSLO https://github.com/KennethanCeyer/up/releases/download/v0.2.0/up-v0.2.0-linux-x86_64.tar.gz
tar -xzf up-v0.2.0-linux-x86_64.tar.gz -C ~/.local
mv ~/.local/runtime ~/.local/share/up/runtime
mv ~/.local/lib ~/.local/share/up/lib
```

Rebuild the self-hosted compiler from a local clone once `up` is installed:

```bash
up build -O2 -o ~/.local/bin/up src/main.up
up test --coverage tests/
up lint tests/memory_gate_test.up
```

</details>

### Upgrading, Version Pinning & Environment Configuration

`up` never emits unsolicited auto-update notifications during compilation or CI runs. Instead, every version installs cleanly side-by-side in `$UP_HOME/versions/<ver>/` (with its matching `bin/up`, `runtime/`, and `lib/`), and can be pinned per project or per shell environment:

<p align="center">
  <img src="./docs/assets/upgrade-env-demo.svg" width="800" alt="up compiler upgrade, version pinning, and env configuration demo" />
</p>

```bash
up upgrade --check                     # check latest compiler release
up upgrade                             # upgrade to latest (SHA256 verified)
up upgrade 0.1.0 --no-default          # install another version side-by-side
up pin 0.2.0                           # write .up-version (or --toml for upkg.toml)
eval "$(up env --export)"              # configure UP_HOME, UP_VERSION, UP_RUNTIME_DIR, PATH
up env --install-shim                  # optional version-aware auto-switching shim
```

Resolution precedence: `UP_VERSION` env var → `.up-version` → `upkg.toml` `[toolchain]` → `$UP_HOME/default` → running binary. See [`docs/commands/upgrade_and_env.md`](./docs/commands/upgrade_and_env.md) for all shells (`bash`, `zsh`, `fish`, `pwsh`, `dotenv`) and CI examples.

## Quick Start

Install or build `up`, then run, compile, test, profile, trace, or debug any `.up` source file through the single CLI binary:

```bash
up --script examples/primitives/hello_world.up
up run examples/benchmarks/nbody.up
up build -O3 -o nbody examples/benchmarks/nbody.up
up test --coverage tests/
up doc src/ -o docs/api
up repl
```

### Script Mode (`up --script`)

Use `up --script` (or `up script`) to execute any `.up` file immediately on the decoupled [`upx`](https://github.com/KennethanCeyer/upx) Bytecode VM and JIT engine without waiting for an LLVM compile step. The exact same source file can run as a script during rapid iteration or automation, then compile ahead-of-time to a native `-O3` executable with `up build` when you are ready to ship:

```bash
up --script task.up                         # instant VM/JIT execution (zero LLVM compile wait)
up --script task.up --sandbox --max-steps 500000  # forward capability sandbox flags to upx
up --script check task.up                   # forward any upx subcommand directly
```

When the first argument ends in `.up` (or legacy `.us`), `up --script` invokes `upx run` automatically; otherwise it forwards the subcommand straight to `upx` on `PATH` ([Run and Build Commands](./docs/commands/run_and_build.md#up---script)). For `.upx` JSX web apps, use [`uptrans`](https://github.com/KennethanCeyer/uptrans).

<details>
<summary>Interactive native REPL preview</summary>

`up repl` compiles functions, bindings, and expressions to native LLVM 18 code across a persistent session with `:type`, `:ir`, `:vars`, and `:load` commands ([Interactive REPL](./docs/commands/repl.md)).

<p align="center">
  <img src="./docs/assets/repl_dark.svg#gh-dark-mode-only" width="680" alt="up interactive native REPL demo" />
  <img src="./docs/assets/repl_light.svg#gh-light-mode-only" width="680" alt="up interactive native REPL demo" />
</p>

</details>

<details>
<summary>Interactive debugger (udb) and profiler (up profile) previews</summary>

`udb` (`up debug` / `upx debug`) supports breakpoints, conditional breakpoints, step over/into/out, watchpoints, expression evaluation, and scope-aware memory and leak debugging across both native LLVM binaries and the `upx` VM ([Interactive Debugger](./docs/commands/debug.md)).

<p align="center">
  <img src="./docs/assets/udb_dark.svg#gh-dark-mode-only" width="680" alt="udb interactive debugger demo" />
  <img src="./docs/assets/udb_light.svg#gh-light-mode-only" width="680" alt="udb interactive debugger demo" />
</p>

`up profile` measures individual language features and whole programs across `N` iterations with distribution statistics (`min`, `mean`, `median`, `p95`, `p99`, `max`, `CV%`), renders monochrome SVG distribution/diff charts and call-tree flamegraphs, and flags regressions ([Profiler Guide](./docs/commands/profile.md), [Exact Tracing](./docs/commands/trace.md), [Diagnostics Quicklab](./docs/guides/diagnostics_quicklab.md)).

<p align="center">
  <img src="./docs/assets/profile_dark.svg#gh-dark-mode-only" width="680" alt="up profile and snapshot comparison demo" />
  <img src="./docs/assets/profile_light.svg#gh-light-mode-only" width="680" alt="up profile and snapshot comparison demo" />
</p>

<p align="center">
  <img src="./docs/assets/trace_flame_dark.svg#gh-dark-mode-only" width="680" alt="up trace call-tree flamegraph dark" />
  <img src="./docs/assets/trace_flame_light.svg#gh-light-mode-only" width="680" alt="up trace call-tree flamegraph light" />
</p>

</details>

## Benchmarks

> [!NOTE]
> **Benchmarking environment:** Collected on an isolated, fixed-spec **GCP `n2-standard-8` (Intel Ice Lake Xeon @ 2.60 GHz, 8 vCPU, 31.3 GiB RAM, Ubuntu 24.04 LTS, Linux 7.0, KVM enabled)** provisioned solely for benchmarking and torn down afterward. Temporary build caches and Linux page caches (`sync && echo 3 > /proc/sys/vm/drop_caches`) are cleared before every suite and target so warmup or disk caching cannot skew results. All language implementations produce identical verified output; full sources, raw JSON baselines, and the isolated runner live under [benchmarks/](benchmarks/README.md).
>
> **Empirical validation posture:** Even where benchmark numbers look strong, `up` is still in active empirical validation, and we take a conservative stance on performance claims. Real-world feedback, edge cases, and issue reports from running `up` on your own workloads directly help us battle-test and verify the compiler and runtime. If you spot a discrepancy or want to share production workload data, please open an [issue](https://github.com/KennethanCeyer/up/issues/new/choose).

Toolchains compared: **up** (`0.1.0` self-hosted `src/` LLVM 18 `-O3` / `-O2`), **C** (`gcc 13.3.0`), **C++** (`g++ 13.3.0`), **Rust** (`rustc 1.100.1`), **Go** (`go 1.23.6`), **C#** (`.NET 8.0.134 Release`), **Kotlin** (`kotlinc 2.1.10` on OpenJDK 21.0.13.1), **Python** (`CPython 3.12.3`, omitted from AOT compile time), **Android NDK** (`27.2.12479018`), and **Flutter** (`3.50.3` Release AOT).

![Execution Time](./docs/assets/bench_time_dark.svg#gh-dark-mode-only)
![Execution Time](./docs/assets/bench_time_light.svg#gh-light-mode-only)

![Peak Memory](./docs/assets/bench_memory_dark.svg#gh-dark-mode-only)
![Peak Memory](./docs/assets/bench_memory_light.svg#gh-light-mode-only)

![Lightweight Thread Scaling](./docs/assets/bench_threads_dark.svg#gh-dark-mode-only)
![Lightweight Thread Scaling](./docs/assets/bench_threads_light.svg#gh-light-mode-only)

### Android 4 Stack Comparison (`up` vs Native C++ NDK, Kotlin, and Flutter)

Measured on the same isolated GCP `n2-standard-8` host inside a KVM-accelerated **Android 14 (API 34 `x86_64`, 4 vCPU, 4 GiB RAM)** emulator with `am force-stop`, `pm clear`, `dumpsys gfxinfo reset`, `am kill-all`, and host page-cache drops before every single trial. All four stacks render the identical TODO widget tree and verify byte-for-byte parity checksums (`ui_chk=491475398`, `energy=-0.169096567`, `trees_chk=3222190`, `json_chk=510850816`). Full methodology and raw data live in [benchmarks/android/](benchmarks/android/README.md).

![Android 4 Stack Benchmarks](./docs/assets/bench_android_dark.svg#gh-dark-mode-only)
![Android 4 Stack Benchmarks](./docs/assets/bench_android_light.svg#gh-light-mode-only)

| Stack | APK (`x86_64` / dual) | Cold Start (median of 7) | Idle PSS | Post-Compute PSS | `nbody` (500k) | UI Build (100f med) | `gfxinfo` p50 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** / **256.6 KB** | **634 ms** | **26.7 MB** | 31.9 MB | **33.4 ms** | 25.67 ms (`memLive=0`) | **65.0 ms** |
| **Native C++ NDK (`-O2`)** | 564.5 KB / 1,160.6 KB | 669 ms | 27.0 MB | **29.6 MB** | 36.8 ms | 21.77 ms | **65.0 ms** |
| **Kotlin Android (ART)** | 1,344.4 KB | 761 ms | 33.3 MB | 34.7 MB | 37.7 ms | 19.28 ms | **65.0 ms** |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB / 30,859.8 KB | 904 ms | 65.6 MB | 74.9 MB | 135.2 ms | **15.37 ms** | 150.0 ms |

<details>
<summary>Multi-module compile time and self-hosted compiler vs retired Go compiler</summary>

![Multi-Module Compile Time](./docs/assets/bench_compile_dark.svg#gh-dark-mode-only)
![Multi-Module Compile Time](./docs/assets/bench_compile_light.svg#gh-light-mode-only)

Before retiring the original Go compiler ([`45bea8c`](https://github.com/KennethanCeyer/up/commit/45bea8c), 72 files / 59,863 lines), the self-hosted [`src/`](./src/) compiler (19 `.up` files / 20,617 lines) was verified at 0 leaked bytes across all 18 test suites, all 6 benchmarks, and the compiler binary itself ([`c5b0263`](https://github.com/KennethanCeyer/up/commit/c5b0263)). See [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) for the full audit and 3 stage fixed-point hashes.

| Benchmark | Self-Hosted `src/` (`-O3`) | Retired Go Compiler | Measured Delta |
| --- | ---: | ---: | --- |
| [`binary_trees`](./benchmarks/binary_trees/up/main.up) (D=16) | 232.6 ms / 10.5 MB | 545.0 ms / 19.3 MB | 2.34x faster, 46% lower RSS |
| [`fannkuch_redux`](./benchmarks/fannkuch_redux/up/main.up) (N=10) | 190.1 ms / 1.6 MB | 234.2 ms | 1.23x faster |
| [`mandelbrot_mt`](./benchmarks/mandelbrot_mt/up/main.up) (4000x4000) | 374.6 ms / 1.8 MB | 374.8 ms | 1.00x parity |
| [`nbody`](./benchmarks/nbody/up/main.up) (5M steps) | 628.4 ms / 1.7 MB | 619.7 ms / 1.7 MB | 0.99x parity |
| [`spectral_norm`](./benchmarks/spectral_norm/up/main.up) (N=2000) | 209.3 ms / 1.8 MB | 276.4 ms | 1.32x faster |
| [`thread_scaling`](./benchmarks/thread_scaling/up/main.up) (N=8000) | 8.9 ms / 4.8 MB | 1,066.0 ms / 476.2 MB | 120x faster, 99% lower RSS |

![Self-Hosted up vs Go Compiler: Execution Time](./docs/assets/bootstrap_perf_dark.svg#gh-dark-mode-only)
![Self-Hosted up vs Go Compiler: Execution Time](./docs/assets/bootstrap_perf_light.svg#gh-light-mode-only)

![Self-Hosted up vs Go Compiler: Memory and Codebase](./docs/assets/bootstrap_footprint_dark.svg#gh-dark-mode-only)
![Self-Hosted up vs Go Compiler: Memory and Codebase](./docs/assets/bootstrap_footprint_light.svg#gh-light-mode-only)

</details>

## Documentation

- [`docs/commands/upgrade_and_env.md`](./docs/commands/upgrade_and_env.md) — `up upgrade`, `up pin`, `up env`, versioned toolchain store, and shell/CI setup
<details>
<summary>Full documentation index and type system diagram</summary>

![up type system overview](./docs/assets/data_structure_dark.svg#gh-dark-mode-only)
![up type system overview](./docs/assets/data_structure_light.svg#gh-light-mode-only)

| Area | Guide | What it covers |
| --- | --- | --- |
| **Reference** | [Reference Documentation](./docs/REFERENCE.md) | Complete index of CLI commands, built-ins, test assertions, standard library modules, and `Mock` APIs |
| **Language Guide** | [Language Guide](./docs/LANGUAGE_GUIDE.md) | End-to-end walkthrough of `up` syntax, control flow, classes, generics, memory, and concurrency |
| **Philosophy** | [Design Philosophy](./docs/concepts/philosophy.md) | Engineering goals behind `up` |
| **Conventions** | [Naming and Style Conventions](./docs/concepts/conventions.md) | `camelCase` identifiers and `@` decorators, `PascalCase` types, docstrings, and `up lint` rules |
| **Memory** | [Memory Model](./docs/concepts/memory_model.md) | Block lifetimes, scope promotion, detached micro-regions, `Weak<T>`, `readN`, generational handles |
| **Concurrency** | [Concurrency](./docs/concepts/concurrency.md) | `up` / `down`, `UpFlow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side`, `atomic`, `asyncio` |
| **Networking** | [Networking and Crypto](./docs/concepts/networking.md) | First-class `tcp` (`TcpListener`, `TcpStream`), `udp` (`UdpSocket`), `net`, AEAD crypto, hex I/O |
| **Compression** | [Built-in Compression](./docs/concepts/compression.md) | Built-in zero-dependency `compress` module: CRC-32, Adler-32, Deflate/Inflate, Zlib, Gzip, LZ4, RLE, ZIP, TAR |
| **Official Packages** | [Official First-Party `upkg` Packages](./docs/concepts/official_packages.md) | Modular official packages (`up.image`, `up.audio`, `up.num`, `up.ml`) installed via `up pkg add` |
| **Types** | [Type System](./docs/concepts/type_system.md) | Inference, fixed-width numerics, `str`, `List<T>`, `Array[T|N]`, `enum`, `Weak<T>`, unions, `interface`, `no` |
| **Data Flow** | [Chaining and upquery](./docs/concepts/chaining_and_upquery.md) | Lambdas, `.toFloat()` / `.toBytes()` / `.to<T>()`, `upquery`, `.lazy()`, `watch` streams |
| **Built-ins** | [Built-ins and Core Methods](./docs/concepts/builtins.md) | Math, bit ops, `str`, `List`, `Map`, optional, and diagnostic APIs |
| **Annotations** | [Annotations and Reflect](./docs/concepts/annotations.md) | Declarative `@` annotations on classes, methods, fields, functions, and enums with compile-time `reflect` |
| **C Interop** | [C Interoperability](./docs/concepts/c_interop.md) | `@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, `CMem` |
| **WebAssembly** | [WebAssembly (`wasm32`)](./docs/concepts/wasm.md) | `--target wasm32-wasi`, zero-import `--target wasm32`, `@wasm.export`, SIMD128, WASI benchmarks |
| **Android** | [Android Target](./docs/concepts/android.md) | `--target aarch64-linux-android`, `--shared` JNI bridge, Android SDK interop (`uptrans`), 4 stack benchmarks |
| **iOS** | [iOS Target](./docs/concepts/ios.md) | `--target aarch64-apple-ios`, Mach-O `.a` / XCFramework, zero-leak C-ABI bridge, SwiftUI/UIKit host |
| **Mocking** | [Mocking, Spies and Stubs](./docs/concepts/mocking.md) | Thread-safe built-in `mock` module, `with` cleanup, matchers, verification diagnostics |
| **CLI** | [Run and Build](./docs/commands/run_and_build.md) | `run`, `build`, `-O0`/`-O2`/`-O3`, `-g`, `--target`, `check`, `emit-llvm` |
| **Debug (`udb`)** | [Interactive Debugger](./docs/commands/debug.md), [Exact Tracing (`up trace`)](./docs/commands/trace.md) | `up debug`, `udb`, `upx debug`, `up trace` (`jcmd`): breakpoints, stepping, watchpoints, call-tree flamegraphs, live PID inspection |
| **Profiling** | [Profiler](./docs/commands/profile.md), [Performance Ledger](./docs/PERFORMANCE.md), [Diagnostics Quicklab](./docs/guides/diagnostics_quicklab.md) | `up profile` statistical benchmarks (`min`/`mean`/`p95`/`CV%`), monochrome SVG charts, versioned snapshots, hands-on Quicklab |
| **Linter / Docs** | [Linter](./docs/commands/lint.md), [Doc Generator](./docs/commands/doc.md) | `up lint` static checks, `up doc` Markdown/JSON reference generation |
| **REPL / Test** | [Interactive REPL](./docs/commands/repl.md), [Testing](./docs/commands/test.md) | Native LLVM 18 REPL, parallel `up test --coverage` |
| **Tooling** | [Packages and LSP](./docs/commands/pkg_and_lsp.md), [VS Code Extension](./docs/editors/vscode.md) | `upkg` (`up pkg`), `upkg.toml`, `up lsp`, VS Code Marketplace install and publishing guide |
| **Bootstrap** | [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) | Milestones, 0 byte leak audit, modular `src/` architecture, 3 stage fixed-point proof |
| **Examples** | [Examples Index](./docs/examples/README.md) | Runnable programs grouped by topic |

</details>

## Roadmap

<details>
<summary>Milestones and planned work (v0.1.0 - v0.3.0)</summary>

The `0.1.0` milestone completed the self-hosted compiler, 3 stage fixed-point proof, and 0 byte memory leak verification. The `0.2.0` milestone added the embedded in-process LLVM 18 + LLD 18 backend and prebuilt cross-platform installers so `up` runs out of the box without a separate `zig` or `clang-18` installation. Upcoming `0.3.0` work focuses on migrating the LLVM IR runtime into `.up` modules and adding a built-in zero-dependency `-O0` native backend.

| Area | Target | Status | Scope |
| --- | --- | --- | --- |
| **Self-hosted compiler and runtime** | `v0.1.0` | Done | 19 module self-hosted compiler (`src/`), 16 LLVM 18 IR runtime modules (`runtime/*.ll`), 3 stage fixed-point verification, 0 byte leak checks |
| **Unified CLI toolchain** | `v0.1.0` | Done | `up run`, `up build`, `up debug` (`udb`), `up profile`, `up test --coverage`, `up lint`, `up doc`, `up pkg`, `up repl`, `up lsp`, built-in `mock` |
| **Embedded LLVM / LLD backend** | `v0.2.0` | Done | In-process `libLLVM` 18 IR codegen (`-O0`..`-O3`, parallel split units) + in-process `lld` 18 (`ELF`, `Mach-O`, `COFF`, `WebAssembly`) and minimal CRT/sysroot stubs so `up` requires no separate `zig` or `clang-18` install |
| **Prebuilt macOS and Windows releases** | `v0.2.0` | Done | Standalone `darwin-arm64`, `darwin-x86_64`, `windows-x86_64`, `linux-x86_64`, and `linux-aarch64` releases (`.dmg`, `.msi`, `.deb`, `.tar.gz`, `.zip`) with SHA-256 checksums and provenance attestation |
| **Self-hosted runtime migration** | `v0.3.0` | Planned | Migrate core runtime logic from raw LLVM 18 IR (`runtime/*.ll`) into `.up` modules |
| **Built-in `-O0` native backend and linker** | `v0.3.0` | Planned | Direct x86-64/ARM64 machine-code emission and native linking for fast zero-dependency `up run` and `up test` |
| **Mobile targets (Android & iOS)** | `v0.1.0` | Done | Android NDK (`aarch64`/`x86_64` `--shared` JNI + `uptrans emit-java` & native JNI bridge), iOS Mach-O (`aarch64-apple-ios` & simulator `.a` + `uptrans emit-swift` & zero-leak C-ABI bridge), SwiftUI/UIKit & Android hosts |
| **Isolated fixed-spec benchmark suite** | `v0.1.0` | Done | Cross-language execution, memory, compile-time, thread-scaling, `wasm32-wasi`, `upx`, and Android 4 stack benchmarks on an isolated GCP `n2-standard-8` runner with per-run cache cleanup |

</details>

## Code signing policy

Free code signing provided by [SignPath.io](https://signpath.io/), certificate by [SignPath Foundation](https://signpath.org/).

- **Committers and reviewers**: [@KennethanCeyer](https://github.com/KennethanCeyer)
- **Approvers**: [@KennethanCeyer](https://github.com/KennethanCeyer)
- **Privacy policy**: This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it.

## Contributing and License

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening issues or pull requests. `up` is released under the [Apache License 2.0](LICENSE).
