<p align="center">
  <img src="./docs/logo_dark.svg#gh-dark-mode-only" width="144" alt="up logo" />
  <img src="./docs/logo_light.svg#gh-light-mode-only" width="144" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A compiled systems language with scope-based memory, lightweight M:N concurrency, and expressive syntax.
</p>

<p align="center">
  <a href="https://github.com/KennethanCeyer/up/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/KennethanCeyer/up/ci.yml?branch=main&style=flat&label=CI&labelColor=222222" alt="CI" /></a>
  <a href="https://github.com/KennethanCeyer/up/releases"><img src="https://img.shields.io/github/v/release/KennethanCeyer/up?style=flat&label=release&labelColor=222222&color=555555" alt="Release" /></a>
  <a href="https://apps.microsoft.com/detail/9P5PRHHQS76M"><img src="https://img.shields.io/badge/Microsoft_Store-available-555555?style=flat&labelColor=222222" alt="Microsoft Store" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/KennethanCeyer/up?style=flat&label=license&labelColor=222222&color=555555" alt="License" /></a>
  <a href="https://uplang.dev"><img src="https://img.shields.io/badge/docs-uplang.dev-555555?style=flat&labelColor=222222" alt="Docs" /></a>
</p>

<p align="center">
  <img src="./docs/assets/demo_dark.svg#gh-dark-mode-only" width="680" alt="up coding and execution demo" />
  <img src="./docs/assets/demo_light.svg#gh-light-mode-only" width="680" alt="up coding and execution demo" />
</p>

> [!WARNING]
> `up` is experimental and under active development. Syntax, standard library modules, and compiler flags can change before 1.0.

`up` compiles directly to machine code through LLVM 18 without a garbage collector or reference counting. Memory is reclaimed deterministically when lexical scopes exit, concurrent tasks launch with `up` and join with `down`, and one toolchain covers CLI tools, servers, scripts, Web, WebAssembly, desktop GUIs, Android, and iOS.

## Install

Install on Windows from the [Microsoft Store](https://apps.microsoft.com/detail/9P5PRHHQS76M) (`ms-windows-store://pdp/?ProductId=9P5PRHHQS76M`), download an installer (`.dmg`, `.msi`, `.deb`) or archive (`.tar.gz`, `.zip`) from [uplang.dev/install](https://uplang.dev/install) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases), or install the latest release directly. The release bundles LLVM 18 and LLD 18, so no separate C compiler or Zig install is needed.

macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

<details>
<summary>Other install options (wget, version pinning, upgrades, build from source)</summary>

Install with `wget` or pin a version and target directory:

```bash
wget -qO- https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | UP_VERSION=v0.5.16 UP_INSTALL_DIR=~/.local/bin sh
```

Manage side-by-side versions and shell environments after install (see [Upgrade & Env Guide](./docs/commands/upgrade_and_env.md)):

```bash
up upgrade --check
up upgrade
up pin 0.5.16
eval "$(up env --export)"
```

Rebuild the self-hosted compiler from a local clone once `up` is installed:

```bash
git clone https://github.com/KennethanCeyer/up.git
cd up
up build -O2 -o ~/.local/bin/up src/main.up
```

</details>

## Quick Start

Write a small `.up` program, run it directly, or compile an optimized binary:

![up code example](./docs/assets/code_preview_dark.svg#gh-dark-mode-only)
![up code example](./docs/assets/code_preview_light.svg#gh-light-mode-only)

![up output example](./docs/assets/output_preview_dark.svg#gh-dark-mode-only)
![up output example](./docs/assets/output_preview_light.svg#gh-light-mode-only)

```bash
up run hello.up                       # compile and run
up build -O3 -o hello hello.up        # standalone executable
up --script hello.up                  # script execution via upx VM/JIT
up test --coverage tests/             # parallel test runner
up repl                               # interactive REPL
```

For editor support in VS Code (`kennethceyer.up-lang`), see the [VS Code Extension Guide](./docs/editors/vscode.md), or try the desktop IDE [UpStudio](https://studio.uplang.dev).

<details>
<summary>Interactive REPL, udb debugger, profiler, and flamegraph previews</summary>

`up repl` compiles functions, bindings, and expressions with LLVM 18 across a persistent session with `:type`, `:ir`, `:vars`, and `:load` commands ([Interactive REPL](./docs/commands/repl.md)):

<p align="center">
  <img src="./docs/assets/repl_dark.svg#gh-dark-mode-only" width="680" alt="up interactive REPL demo" />
  <img src="./docs/assets/repl_light.svg#gh-light-mode-only" width="680" alt="up interactive REPL demo" />
</p>

`udb` (`up debug` / `upx debug`) supports breakpoints, conditional breakpoints, stepping, watchpoints, expression evaluation, and scope-aware memory and leak telemetry across both compiled LLVM binaries and the `upx` VM ([Interactive Debugger](./docs/commands/debug.md)):

<p align="center">
  <img src="./docs/assets/udb_dark.svg#gh-dark-mode-only" width="680" alt="udb interactive debugger demo" />
  <img src="./docs/assets/udb_light.svg#gh-light-mode-only" width="680" alt="udb interactive debugger demo" />
</p>

`up profile` and `up trace` measure latency distributions (`min`, `mean`, `median`, `p95`, `p99`, `max`, `CV%`), render monochrome SVG distribution/diff charts and call-tree flamegraphs, and flag performance regressions ([Profiler Guide](./docs/commands/profile.md), [Exact Tracing](./docs/commands/trace.md)):

<p align="center">
  <img src="./docs/assets/profile_dark.svg#gh-dark-mode-only" width="680" alt="up profile and snapshot comparison demo" />
  <img src="./docs/assets/profile_light.svg#gh-light-mode-only" width="680" alt="up profile and snapshot comparison demo" />
</p>

<p align="center">
  <img src="./docs/assets/trace_flame_dark.svg#gh-dark-mode-only" width="680" alt="up trace call-tree flamegraph dark" />
  <img src="./docs/assets/trace_flame_light.svg#gh-light-mode-only" width="680" alt="up trace call-tree flamegraph light" />
</p>

</details>

## What `up` Covers

- **Deterministic scope memory:** Owned values free automatically on scope exit without a GC or borrow-checker annotations, backed by detached micro-regions, generational `Weak<T>` handles, and zero-copy views (`readN`).
- **Lightweight M:N concurrency:** Launch parallel work with `up` and join with `down`; the compiler catches unhandled flows at build time, paired with `UpFlow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `atomic`, and `asyncio`.
- **Direct C ABI interop:** Call system libraries directly with `@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, and scope-managed `CMem` with no C glue files.
- **Built-in tooling:** `up run`, `up build`, `up test --coverage`, `up lint`, `up doc`, `up debug` (`udb`), `up profile`, `up trace`, `up repl`, `up lsp`, `up pkg`, and built-in `mock`.
- **Multi-platform targets:** Linux, macOS, and Windows binaries, WebAssembly (`wasm32`/`wasm32-wasi`), Web ES2022/JSX ([`uptrans`](https://uptrans.uplang.dev)), desktop GUIs ([`upkit`](https://upkit.uplang.dev)), and Android/iOS bridges.

<details>
<summary>Companion tools and official packages</summary>

| Project | Purpose |
| --- | --- |
| [`upx`](https://upx.uplang.dev) | x86-64 JIT, portable Bytecode VM, and sandboxed script runner (`up --script`) |
| [`uptrans`](https://uptrans.uplang.dev) | Web (ES2022/JSX), Android (Java/JNI), and iOS (Swift/Mach-O) transpiler and bundler |
| [`upkg`](https://upkg.uplang.dev) | GitHub-backed sparse package registry (`up pkg`) |
| [`UpStudio`](https://studio.uplang.dev) | Cocoa/Win32/GTK3 desktop IDE with live `up lsp`, `udb`, flamegraphs, and AI assistant |
| [`uplift`](https://uplift.uplang.dev) | HTTP, TLS, WebSocket, SSE, OpenAPI, and MCP web framework |
| [`upkit`](https://upkit.uplang.dev) | Cross-platform desktop GUI toolkit |
| [`up.num`](https://num.uplang.dev) / [`up.ml`](https://ml.uplang.dev) | Official numerical computing and machine learning / LLM packages (`up pkg add`) |
| [`up.image`](https://image.uplang.dev) / [`up.audio`](https://audio.uplang.dev) | Official 2D raster/vector image codecs and real-time audio DSP packages (`up pkg add`) |
| [`up.graphics`](https://github.com/KennethanCeyer/up.graphics) / [`up.game`](https://github.com/KennethanCeyer/up.game) | Official 2D/2.5D graphics engine and deterministic game engine (`up pkg add`) |

</details>

## Benchmarks

> [!NOTE]
> **Environment:** Collected on an isolated **GCP `n2-standard-8` (Intel Ice Lake Xeon @ 2.60 GHz, 8 vCPU, 31.3 GiB RAM, Ubuntu 24.04 LTS, KVM enabled)** provisioned per run and torn down afterward. Build caches and Linux page caches (`sync && echo 3 > /proc/sys/vm/drop_caches`) are cleared before each suite. Full sources and raw JSON baselines live in [benchmarks/](./benchmarks/README.md).
>
> `up` is still early, and synthetic benchmarks do not cover every workload. If you hit unexpected performance behavior or regressions in your own code, please open an [issue](https://github.com/KennethanCeyer/up/issues/new/choose).

Toolchains compared: **up** (self-hosted `src/` LLVM 18 `-O3` / `-O2`), **C** (`gcc 13.3.0`), **C++** (`g++ 13.3.0`), **Rust** (`rustc 1.100.1`), **Go** (`go 1.23.6`), **C#** (`.NET 8.0.134 Release`), **Kotlin** (`kotlinc 2.1.10` on OpenJDK 21), **Python** (`CPython 3.12.3`), **Android NDK** (`27.2`), and **Flutter** (`3.50.3` Release AOT).

![Execution Time](./docs/assets/bench_time_dark.svg#gh-dark-mode-only)
![Execution Time](./docs/assets/bench_time_light.svg#gh-light-mode-only)

![Peak Memory](./docs/assets/bench_memory_dark.svg#gh-dark-mode-only)
![Peak Memory](./docs/assets/bench_memory_light.svg#gh-light-mode-only)

![Lightweight Thread Scaling](./docs/assets/bench_threads_dark.svg#gh-dark-mode-only)
![Lightweight Thread Scaling](./docs/assets/bench_threads_light.svg#gh-light-mode-only)

<details>
<summary>Android 4 stack comparison, multi-module compile time, and self-hosted bootstrap proof</summary>

![Android 4 Stack Benchmarks](./docs/assets/bench_android_dark.svg#gh-dark-mode-only)
![Android 4 Stack Benchmarks](./docs/assets/bench_android_light.svg#gh-light-mode-only)

| Stack | APK (`x86_64` / dual) | Cold Start (median of 7) | Idle PSS | Post-Compute PSS | `nbody` (500k) | UI Build (100f med) | `gfxinfo` p50 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **`up` (LLVM 18 -O2 JNI)** | **148.5 KB** / **256.6 KB** | **634 ms** | **26.7 MB** | 31.9 MB | **33.4 ms** | 25.67 ms (`memLive=0`) | **65.0 ms** |
| **C++ NDK (`-O2`)** | 564.5 KB / 1,160.6 KB | 669 ms | 27.0 MB | **29.6 MB** | 36.8 ms | 21.77 ms | **65.0 ms** |
| **Kotlin Android (ART)** | 1,344.4 KB | 761 ms | 33.3 MB | 34.7 MB | 37.7 ms | 19.28 ms | **65.0 ms** |
| **Flutter 3 Release (AOT Dart)** | 16,235.7 KB / 30,859.8 KB | 904 ms | 65.6 MB | 74.9 MB | 135.2 ms | **15.37 ms** | 150.0 ms |

![Multi-Module Compile Time](./docs/assets/bench_compile_dark.svg#gh-dark-mode-only)
![Multi-Module Compile Time](./docs/assets/bench_compile_light.svg#gh-light-mode-only)

See [benchmarks/android/](./benchmarks/android/README.md) and [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) for detailed tables, 3 stage fixed-point hashes, and 0 byte leak verification.

</details>

## Documentation

Browse interactive docs at [uplang.dev](https://uplang.dev), or jump straight to key repository guides:

| Guide | What it covers |
| --- | --- |
| [Language Guide](./docs/LANGUAGE_GUIDE.md) | End-to-end walkthrough of syntax, types, classes, generics, memory, and concurrency |
| [Reference](./docs/REFERENCE.md) | Complete index of CLI commands, built-ins, standard library modules, and `mock` |
| [Memory Model](./docs/concepts/memory_model.md) | Lexical scope cleanup, detached micro-regions, `Weak<T>`, and zero-copy `readN` slices |
| [Concurrency](./docs/concepts/concurrency.md) | `up`/`down`, `UpFlow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side`, `atomic`, and `asyncio` |
| [C Interoperability](./docs/concepts/c_interop.md) | `@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, and `CMem` |
| [Run, Build, Debug & Profile](./docs/commands/run_and_build.md) | Compilation targets, `udb` debugger, `up profile`, and `up trace` |
| [Upgrade, Pin & Env](./docs/commands/upgrade_and_env.md) | Multi-version installs, `.up-version`, and shell setup |
| [WebAssembly, Android & iOS](./docs/concepts/wasm.md) | Cross-compilation for `wasm32`, [Android NDK](./docs/concepts/android.md), and [iOS Mach-O](./docs/concepts/ios.md) |
| [Official Packages](./docs/concepts/official_packages.md) | Installing `up.data`, `up.plot`, `up.num`, `up.ml`, `up.image`, `up.audio`, `up.graphics`, and `up.game` via `up pkg` |
| [Native `-O0` Backend](./docs/concepts/native_backend.md) | Direct x86-64/ARM64 machine-code emitter and ELF64/Mach-O/PE32+ linker |
| [Self-Hosted Runtime](./docs/concepts/self_hosted_runtime.md) | Pure `.up` runtime modules (`runtime/up/*.up`) and `up build-runtime` |
| [Roadmap](./docs/ROADMAP.md) | Shipped milestones (`v0.1.0` to `v0.5.17`) and post-`v0.5.x` plans through `v1.0.0` |

<details>
<summary>Complete documentation index and type system diagram</summary>

![up type system overview](./docs/assets/data_structure_dark.svg#gh-dark-mode-only)
![up type system overview](./docs/assets/data_structure_light.svg#gh-light-mode-only)

| Area | Guide | What it covers |
| --- | --- | --- |
| **Philosophy & Style** | [Design Philosophy](./docs/concepts/philosophy.md), [Conventions](./docs/concepts/conventions.md) | Engineering goals, naming conventions, docstrings, and `up lint` rules |
| **Types & Data Flow** | [Type System](./docs/concepts/type_system.md), [Chaining & upquery](./docs/concepts/chaining_and_upquery.md), [Built-ins](./docs/concepts/builtins.md) | Inference, fixed-width numerics, unions, interfaces, lambdas, `.lazy()`, and `watch` streams |
| **Annotations & Mock** | [Annotations & Reflect](./docs/concepts/annotations.md), [Mocking](./docs/concepts/mocking.md) | Declarative `@` annotations, compile-time `reflect`, and thread-safe `mock` spies/stubs |
| **Networking & Compression** | [Networking & Crypto](./docs/concepts/networking.md), [Compression](./docs/concepts/compression.md) | `tcp`, `udp`, AEAD crypto, CRC-32, Deflate/Gzip, LZ4, ZIP, and TAR |
| **Diagnostics & Tooling** | [Debug (`udb`)](./docs/commands/debug.md), [Trace](./docs/commands/trace.md), [Profiler](./docs/commands/profile.md), [Linter](./docs/commands/lint.md), [Doc](./docs/commands/doc.md), [REPL](./docs/commands/repl.md), [Test](./docs/commands/test.md), [Packages & LSP](./docs/commands/pkg_and_lsp.md) | Full developer diagnostic and tooling command manuals |
| **Bootstrap & Examples** | [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md), [Examples Index](./docs/examples/README.md) | 3 stage fixed-point proof, 0 byte leak audit, and categorized runnable programs |

</details>

<details>
<summary>Roadmap (v0.1.0 to v1.0.0)</summary>

| Area | Target | Status | Scope |
| --- | --- | --- | --- |
| **Self-hosted compiler and unified CLI** | `v0.1.0` | Done | Modular self-hosted compiler (`src/`, now 64 `.up` modules), 3 stage fixed-point proof, 0 byte leak verification, full CLI, mobile, and WASM targets |
| **Embedded LLVM / LLD and built-in codecs** | `v0.2.0` | Done | In-process `libLLVM 18` and `lld 18`, standalone `.dmg`/`.msi`/`.deb`/`.tar.gz`/`.zip` releases, built-in ser/de and compression, and coverage UI |
| **Self-hosted runtime, `-O0` native backend, LSP/DAP & numeric codegen** | `v0.3.0` | Done | Pure `.up` runtime (`runtime/up/*.up`), direct x86-64/ARM64 `-O0` backend & ELF64/Mach-O/PE32+ linker (10.3x faster `-O0`, 92.8% lower RSS), `up lsp` IDE extensions + `up debug --dap`, `List.cPtr()` / `Simd` / bounds-elision / `--fp-contract`, and SSA `-O3` dominance fix |
| **Incremental builds, ThinLTO, and static safety** | `v0.4.0` | Done | Module-level AST/signature caching (`v04_mods`/`v04_graphs`), parallel LLVM codegen & ThinLTO (`--lto=thin`), exhaustive `match` on enums/unions/`bool`, generic interface bounds (`where T: Comparable`), compile-time `reflect` metadata, extended `Simd<f32, 8>`/`Simd<i32, 4>`, and `@vectorize`/`@unroll` loop hints |
| **Ecosystem ergonomics, Bytes-first stdlib, and concurrency wiring** | `v0.5.0`–`v0.5.17` | Done | Module `var` globals, class field defaults, `List.sort(cmp)`, mutable closure captures, `str`/`StrSpan < >`, char/octal literals, `>>>`/`>>>=`/`//=`/`**=`, `|>`/`<|`, 0-arg trailing blocks, 3-arg `range`, `@embedBytes`, `ByteBuf`, `OptPrim`, `no ErrType`, `Simd` full ABI, `process.run`/`spawn`, `http.request` (HTTPS/mTLS/IP SAN), Bytes-first streaming `crypto`, `sync.rwlock*`, `date`, `random`, `chan`/`CancelToken`/`FlowGroup`, and cross-OS/WASM hardening |
| **Scheduler tuning, lockfiles, and WASI P2** | `v0.6.0` | Planned | Work-stealing scheduler tuning, `upkg.lock` deterministic dependency solver, workspace builds, WebAssembly Component Model / mobile zero-copy FFI, built-in `up fuzz`, and pre-1.0 ABI stabilization |
| **1.0 stability freeze** | `v1.0.0` | Planned | Automated GCP `n2-standard-8` RSS and latency gates, standard library audit, and stable `v1.0.0` language and ABI guarantee |

See [docs/ROADMAP.md](./docs/ROADMAP.md) for detailed milestone deliverables.

</details>

## Contributing and License

See [CONTRIBUTING.md](./CONTRIBUTING.md) before opening issues or pull requests. Released under the [Apache License 2.0](./LICENSE).
