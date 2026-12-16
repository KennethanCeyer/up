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
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/KennethanCeyer/up?style=flat&label=license&labelColor=222222&color=555555" alt="License" /></a>
  <a href="https://uplang.dev"><img src="https://img.shields.io/badge/docs-uplang.dev-555555?style=flat&labelColor=222222" alt="Docs" /></a>
</p>

<p align="center">
  <img src="./docs/assets/demo_dark.svg#gh-dark-mode-only" width="680" alt="up coding and execution demo" />
  <img src="./docs/assets/demo_light.svg#gh-light-mode-only" width="680" alt="up coding and execution demo" />
</p>

> [!WARNING]
> `up` is experimental and under active development. Syntax, standard library modules, and compiler flags can change before 1.0.

`up` compiles directly to native machine code through LLVM 18 without a garbage collector or reference counting. Memory is reclaimed deterministically when lexical scopes exit, concurrent tasks launch with `up` and join with `down`, and one toolchain covers CLI tools, servers, scripts, Web, WebAssembly, desktop GUIs, Android, and iOS.

## Install

Download a native installer (`.dmg`, `.msi`, `.deb`, `.tar.gz`, `.zip`) from [uplang.dev/install](https://uplang.dev/install) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases), or install the latest prebuilt release directly. The release bundles the embedded LLVM 18 and LLD 18 backend, so no separate C compiler or Zig install is needed.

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
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | UP_VERSION=v0.2.0 UP_INSTALL_DIR=~/.local/bin sh
```

Manage side-by-side versions and shell environments after install (see [Upgrade & Env Guide](./docs/commands/upgrade_and_env.md)):

```bash
up upgrade --check
up upgrade
up pin 0.2.0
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

Write a small `.up` program, run it directly, or compile an optimized native binary:

![up code example](./docs/assets/code_preview_dark.svg#gh-dark-mode-only)
![up code example](./docs/assets/code_preview_light.svg#gh-light-mode-only)

![up output example](./docs/assets/output_preview_dark.svg#gh-dark-mode-only)
![up output example](./docs/assets/output_preview_light.svg#gh-light-mode-only)

```bash
up run hello.up                       # compile and run
up build -O3 -o hello hello.up        # standalone native executable
up --script hello.up                  # instant script execution via upx VM/JIT
up test --coverage tests/             # parallel test runner
up repl                               # interactive native REPL
```

For editor support in VS Code (`kennethceyer.up-lang`), see the [VS Code Extension Guide](./docs/editors/vscode.md).

## What `up` Covers

- **Deterministic scope memory:** Owned values free automatically on scope exit, with generational `Weak<T>` handles and zero-copy views (`readN`).
- **Lightweight M:N concurrency:** Launch parallel work with `up` and join with `down`; the compiler catches unhandled flows at build time.
- **Direct C ABI interop:** Call system libraries with `@c.extern`, `@c.struct`, `@c.callback`, and scope-managed `CMem` with no C glue files.
- **Built-in tooling:** `up run`, `up build`, `up test`, `up lint`, `up doc`, `up debug` (`udb`), `up profile`, `up trace`, `up repl`, `up lsp`, and `up pkg`.
- **Multi-platform targets:** Native Linux/macOS/Windows, WebAssembly (`wasm32`/`wasm32-wasi`), Web ES2022/JSX ([`uptrans`](https://uptrans.uplang.dev)), desktop GUIs ([`upkit`](https://upkit.uplang.dev)), and Android/iOS bridges.

<details>
<summary>Companion tools and official packages</summary>

| Project | Purpose |
| --- | --- |
| [`upx`](https://github.com/KennethanCeyer/upx) | Native x86-64 JIT, portable Bytecode VM, and sandboxed script engine (`up --script`) |
| [`uptrans`](https://github.com/KennethanCeyer/uptrans) | Web (ES2022/JSX), Android (Java/JNI), and iOS (Swift/Mach-O) transpiler and bundler |
| [`upkg`](https://upkg.uplang.dev) | GitHub-backed sparse package registry (`up pkg`) |
| [`uplift`](https://uplift.uplang.dev) | Native HTTP, TLS, WebSocket, SSE, OpenAPI, and MCP web framework |
| [`upkit`](https://upkit.uplang.dev) | Cross-platform native desktop GUI toolkit |
| [`up.num`](https://num.uplang.dev) / [`up.ml`](https://ml.uplang.dev) / [`up.image`](https://image.uplang.dev) / [`up.audio`](https://audio.uplang.dev) | Official numerical, ML, 2D graphics, and audio DSP packages (`up pkg add`) |

</details>

## Benchmarks

Collected on an isolated GCP `n2-standard-8` VM (Intel Ice Lake Xeon @ 2.60 GHz, 8 vCPU, 31.3 GiB RAM, Ubuntu 24.04 LTS) with OS page caches dropped before each run. Full sources and raw baselines live in [benchmarks/](./benchmarks/README.md).

![Execution Time](./docs/assets/bench_time_dark.svg#gh-dark-mode-only)
![Execution Time](./docs/assets/bench_time_light.svg#gh-light-mode-only)

![Peak Memory](./docs/assets/bench_memory_dark.svg#gh-dark-mode-only)
![Peak Memory](./docs/assets/bench_memory_light.svg#gh-light-mode-only)

![Lightweight Thread Scaling](./docs/assets/bench_threads_dark.svg#gh-dark-mode-only)
![Lightweight Thread Scaling](./docs/assets/bench_threads_light.svg#gh-light-mode-only)

<details>
<summary>Android 4 stack and multi-module compile-time benchmarks</summary>

![Android 4 Stack Benchmarks](./docs/assets/bench_android_dark.svg#gh-dark-mode-only)
![Android 4 Stack Benchmarks](./docs/assets/bench_android_light.svg#gh-light-mode-only)

![Multi-Module Compile Time](./docs/assets/bench_compile_dark.svg#gh-dark-mode-only)
![Multi-Module Compile Time](./docs/assets/bench_compile_light.svg#gh-light-mode-only)

See [benchmarks/android/](./benchmarks/android/README.md) and [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) for detailed tables and methodology.

</details>

## Documentation

Browse interactive docs at [uplang.dev](https://uplang.dev), or jump straight to key repository guides:

| Guide | What it covers |
| --- | --- |
| [Language Guide](./docs/LANGUAGE_GUIDE.md) | Syntax, types, classes, generics, memory, and concurrency |
| [Reference](./docs/REFERENCE.md) | CLI commands, built-ins, standard library modules, and `mock` |
| [Memory Model](./docs/concepts/memory_model.md) | Lexical scope cleanup, detached micro-regions, `Weak<T>`, and slices |
| [Concurrency](./docs/concepts/concurrency.md) | `up`/`down`, `UpFlow<T>`, `FlowPool`, `Pipe`, `atomic`, and `asyncio` |
| [C Interoperability](./docs/concepts/c_interop.md) | `@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, and `CMem` |
| [Run, Build, Debug & Profile](./docs/commands/run_and_build.md) | Compilation targets, `udb` debugger, `up profile`, and `up trace` |
| [Upgrade, Pin & Env](./docs/commands/upgrade_and_env.md) | Multi-version installs, `.up-version`, and shell setup |
| [WebAssembly, Android & iOS](./docs/concepts/wasm.md) | Cross-compilation for `wasm32`, Android NDK, and iOS Mach-O |
| [Official Packages](./docs/concepts/official_packages.md) | Installing `up.num`, `up.ml`, `up.image`, and `up.audio` via `up pkg` |

## Contributing and License

See [CONTRIBUTING.md](./CONTRIBUTING.md) before opening issues or pull requests. Released under the [Apache License 2.0](./LICENSE).
