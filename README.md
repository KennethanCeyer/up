<p align="center">
  <img src="./docs/logo.svg" width="128" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A self-hosted LLVM 18 compiled systems language with scope-based memory, native concurrency, and an interactive REPL.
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

`up` compiles to native machine code through [LLVM 18 IR](https://llvm.org/docs/LangRef.html) with no [tracing garbage collector](https://en.wikipedia.org/wiki/Tracing_garbage_collection), no object [reference counting](https://en.wikipedia.org/wiki/Reference_counting), and no C runtime files. The [self-hosted](https://en.wikipedia.org/wiki/Self-hosting_%28compilers%29) compiler (`src/` + `runtime/*.ll`) reclaims owned subtrees synchronously on [lexical scope](https://en.wikipedia.org/wiki/Scope_%28computer_science%29#Lexical_scope) exit and container overwrite, isolates eligible cyclic subgraphs in detached micro-regions ([region-based memory management](https://en.wikipedia.org/wiki/Region-based_memory_management)) for batch reclamation on eviction, validates ordinary heap handles with generational checks (`Weak<T>`), and provides [zero-copy](https://en.wikipedia.org/wiki/Zero-copy) `readN` views checked statically by the borrow checker.

## Design Philosophy

- **Automatic reclamation without GC or reference counting:** Owned heap objects are freed deterministically on scope exit and container overwrite without stop-the-world GC cycles (large graph promotion and teardown execute synchronously on the calling thread). Eligible strong cyclic subgraphs stored in long-lived containers are isolated in detached micro-regions and freed on eviction, while generational handles validate ordinary heap dereferences ([Memory Model](./docs/concepts/memory_model.md)).
- **Consistent `camelCase` syntax:** Left-to-right chaining (`.toFloat(2)`, `.toBytes()`, `.to<T>()`, `.readN(offset, n)`), single-line `=>` bodies, destructuring, `match` statements, first-class `enum` statements, multi-line strings, and template interpolation ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).
- **Native concurrency:** Parallel `up` / `down` flows (`upflow<T>`) backed by an M:N [work-stealing](https://en.wikipedia.org/wiki/Work_stealing) pool, `FlowPool`, `<...>` `Pipe` literals, `atomic` primitives, stackful `side` [coroutines](https://en.wikipedia.org/wiki/Coroutine), and `asyncio` / [`io_uring`](https://en.wikipedia.org/wiki/Io_uring) ([Concurrency](./docs/concepts/concurrency.md)).
- **Fast native builds:** Demand-driven runtime IR pruning via zero-copy `readN` scanning and content-addressed build caching ([Run and Build](./docs/commands/run_and_build.md)).
- **Direct C ABI interoperability:** Declarative `@c.extern` (static and lazy dynamic fallback chains), `@c.struct` (regular and packed layouts), `@c.callback`, and scope-managed `CMem` buffers with zero C wrapper files ([C Interoperability](./docs/concepts/c_interop.md)).
- **Static type inference with constraints:** Local, return, and generic inference alongside strict checks for `list<T>`, fixed-length `array[T|N]`, `Weak<T>`, `Frozen<T>`, `interface`, `abstract`/`virtual`, and `no` error guarantees ([Type System](./docs/concepts/type_system.md)).
- **Interactive native REPL and linter:** Persistent LLVM 18 REPL sessions ([Interactive REPL](./docs/commands/repl.md)) and static `camelCase` / performance / cycle checks via `up lint` ([Linter](./docs/commands/lint.md)).
- **Declarative queries and reactive streams:** `upquery`, fused `.lazy()` and `.lazy().parallel(n)` pipelines, and reactive `watch` `.stream()` compile to native loops ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).

Read the full rationale in [Design Philosophy](./docs/concepts/philosophy.md).

## Feature Guides

Each link below opens the corresponding concept guide and runnable examples:

[Memory Reclamation & Cycles](./docs/concepts/memory_model.md#container-overwrites-evictions-and-strong-cycles)
[`Weak<T>`](./docs/concepts/memory_model.md#non-owning-generational-weakt)
[`readN` Zero-Copy Views](./docs/concepts/memory_model.md#zero-copy-borrowing-spant-and-strspan)
[Explicit Transfer (`take`)](./docs/concepts/memory_model.md#explicit-ownership-transfer-take)
[`out` / `with` Cleanup](./docs/concepts/memory_model.md#guaranteed-cleanup-out-with-and-immutability-frozent)
[`Frozen<T>`](./docs/concepts/memory_model.md#guaranteed-cleanup-out-with-and-immutability-frozent)
[`up` / `down` / `upflow<T>`](./docs/concepts/concurrency.md#parallel-execution-with-up-and-down)
[`FlowPool` / `<...>` Pipe](./docs/concepts/concurrency.md#aggregating-flows-and-worker-pools)
[`side` Routines](./docs/concepts/concurrency.md#stackful-side-routines-side)
[`list<T>` / `array[T|N]`](./docs/concepts/type_system.md#collections-and-fixed-length-arrays)
[`enum` Statements](./docs/concepts/type_system.md#first-class-enum-and-weakt)
[`interface` / `abstract`](./docs/concepts/type_system.md#classes-inheritance-abstract-virtual-and-interface)
[`A | B` / `Pick` / `Omit`](./docs/concepts/type_system.md#type-expressions-unions-pick-omit-and-)
[`no` Error Guarantees](./docs/concepts/type_system.md#compile-time-error-guarantees-with-no)
[`.to<T>()` / `.toBytes()`](./docs/concepts/chaining_and_upquery.md#conversion-and-formatting-chains)
[`upquery` / `.lazy()`](./docs/concepts/chaining_and_upquery.md#sql-like-upquery-expressions)
[Built-ins & Core Methods](./docs/concepts/builtins.md)
[C Interoperability (`import c`)](./docs/concepts/c_interop.md)
[`watch` `.stream()`](./docs/concepts/chaining_and_upquery.md#reactive-watch-variables-and-streams)
[`up test`](./docs/commands/test.md)
[`mock`](./docs/concepts/mocking.md)
[`up lint`](./docs/commands/lint.md)
[`up doc`](./docs/commands/doc.md)
[`up repl`](./docs/commands/repl.md)
[`upkg` / `up lsp`](./docs/commands/pkg_and_lsp.md)
[Language Guide](./docs/LANGUAGE_GUIDE.md)
[Reference Docs](./docs/REFERENCE.md)

## A Quick Look

![up code example](./docs/assets/code_preview_dark.svg#gh-dark-mode-only)
![up code example](./docs/assets/code_preview_light.svg#gh-light-mode-only)

![up output example](./docs/assets/output_preview_dark.svg#gh-dark-mode-only)
![up output example](./docs/assets/output_preview_light.svg#gh-light-mode-only)

Temporary heap values created inside the block are reclaimed on exit, while parallel `up` calls run on the M:N work-helping pool and join via `down`.

## Install

Install the latest prebuilt release (`up` binary and LLVM 18 IR runtime) with one command:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

Requires an [LLVM 18](https://llvm.org/) driver on `PATH` ([`zig`](https://github.com/ziglang/zig) 0.13+ by default, or [`clang-18`](https://clang.llvm.org/) via `UP_LLVM_DRIVER`). `up` emits LLVM 18 IR (`.ll`) and currently delegates lowering, `-O2`/`-O3` optimization, linking, and cross-target sysroots to `zig cc` (embedded Clang 18 and LLD). Removing this external driver requirement is tracked in the [Roadmap](#roadmap) below.

<details>
<summary>Other install options (wget, pinned version, release tarball, build from source)</summary>

With `wget`:

```bash
wget -qO- https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

Pin a specific release or choose a custom install directory:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | UP_VERSION=v0.1.0 UP_INSTALL_DIR=~/.local/bin sh
```

Manual download from [GitHub Releases](https://github.com/KennethanCeyer/up/releases):

```bash
curl -fsSLO https://github.com/KennethanCeyer/up/releases/download/v0.1.0/up-v0.1.0-linux-x86_64.tar.gz
tar -xzf up-v0.1.0-linux-x86_64.tar.gz -C ~/.local
mv ~/.local/runtime ~/.local/share/up/runtime
```

Rebuild the self-hosted compiler from a local clone once `up` is installed:

```bash
up build -O2 -o ~/.local/bin/up src/main.up
up test --coverage tests/
up lint tests/memory_gate_test.up
```

</details>

## Quick Start

Run a file, build a native binary, run tests in parallel, lint code, generate docs, or start the REPL:

```bash
up run examples/benchmarks/nbody.up
up build -O3 -o nbody examples/benchmarks/nbody.up
up test --coverage tests/
up doc src/ -o docs/api
up repl
```

### Interactive Native REPL

`up repl` compiles functions, bindings, and expressions to native LLVM 18 code across a persistent session with `:type`, `:ir`, `:vars`, and `:load` commands ([Interactive REPL](./docs/commands/repl.md)).

<p align="center">
  <img src="./docs/assets/repl_dark.svg#gh-dark-mode-only" width="680" alt="up interactive native REPL demo" />
  <img src="./docs/assets/repl_light.svg#gh-light-mode-only" width="680" alt="up interactive native REPL demo" />
</p>

## Documentation

| Area | Guide | What it covers |
| --- | --- | --- |
| **Reference** | [Reference Documentation](./docs/REFERENCE.md) | Complete index of CLI commands, built-ins, test assertions, standard library modules, and `Mock` APIs |
| **Language Guide** | [Language Guide](./docs/LANGUAGE_GUIDE.md) | End-to-end walkthrough of `up` syntax, control flow, classes, generics, memory, and concurrency |
| **Philosophy** | [Design Philosophy](./docs/concepts/philosophy.md) | Engineering goals behind `up` |
| **Conventions** | [Naming & Style Conventions](./docs/concepts/conventions.md) | `camelCase` identifiers and `@` decorators, `PascalCase` types, docstrings, and `up lint` rules |
| **Memory** | [Memory Model](./docs/concepts/memory_model.md) | Block lifetimes, scope promotion, detached micro-regions, `Weak<T>`, `readN`, generational handles, known boundaries |
| **Concurrency** | [Concurrency](./docs/concepts/concurrency.md) | `up` / `down`, `upflow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side`, `atomic`, `asyncio` |
| **Networking** | [Networking & Crypto](./docs/concepts/networking.md) | First-class `tcp` (`TcpListener`, `TcpStream`), `udp` (`UdpSocket`), `net`, AEAD crypto, and binary file hex I/O |
| **Types** | [Type System](./docs/concepts/type_system.md) | Inference, fixed-width numerics, `str`, `list<T>`, `array[T|N]`, `enum`, `Weak<T>`, unions, `interface`, `no` |
| **Data Flow** | [Chaining and upquery](./docs/concepts/chaining_and_upquery.md) | Lambdas, `.toFloat()` / `.toBytes()` / `.to<T>()`, `upquery`, `.lazy()`, `watch` streams |
| **Built-ins** | [Built-ins and Core Methods](./docs/concepts/builtins.md) | Rust `std` and Go `builtin`-inspired math, bit ops, `str`, `list`, `Map`, optional, and diagnostic APIs |
| **Annotations** | [Annotations & Reflect](./docs/concepts/annotations.md) | Declarative `@` annotations on classes, methods, fields, functions, and enums with compile-time `reflect` |
| **Mocking** | [Mocking, Spies & Stubs](./docs/concepts/mocking.md) | Thread-safe built-in `mock` module with fluent `Mock` handles, `with` RAII cleanup, prefix/contains matchers, and rich verification diagnostics |
| **CLI** | [Run and Build](./docs/commands/run_and_build.md) | `run`, `build`, `-O0`/`-O2`/`-O3`, `--target`, `check`, `emit-llvm` |
| **Linter** | [Linter](./docs/commands/lint.md) | `up lint`, `camelCase`/`PascalCase`, `readN` loop checks, strong-cycle and manual-`drop` checks |
| **Docs** | [Doc Generator](./docs/commands/doc.md) | `up doc`, `##` / `/** ... */` docstring spec, Markdown/JSON reference generation, doc coverage gates |
| **REPL** | [Interactive REPL](./docs/commands/repl.md) | Native LLVM 18 sessions, `:type`, `:ir`, `:vars`, `:load`, history and completion |
| **Testing** | [Testing](./docs/commands/test.md) | `test "..."` blocks, parallel `up test`, native `--coverage` and `--cov-profile` |
| **Tooling** | [Packages and LSP](./docs/commands/pkg_and_lsp.md) | `upkg` (`up pkg`), `upkg.toml`, `up lsp`, VS Code extension |
| **Bootstrap** | [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) | Go compiler comparison tables and charts, bootstrap milestones, 0-byte leak audit, modular `src/` architecture, and 3-stage fixed-point proof |
| **Examples** | [Examples Index](./docs/examples/README.md) | Runnable programs grouped by topic |

## Type System Overview

![up type system overview](./docs/assets/data_structure_dark.svg#gh-dark-mode-only)
![up type system overview](./docs/assets/data_structure_light.svg#gh-light-mode-only)

## Benchmarks

> [!NOTE]
> **Benchmarking environment and caveats:** The measurements below were collected on a shared local development machine (**AMD Ryzen 9 3900X 12-Core / 24-Thread, 31 GiB RAM, Linux 5.15 WSL2**), not on a dedicated isolated bare-metal benchmark runner. Background OS activity and virtualization overhead can introduce variance. Isolated bare-metal benchmark results will be published in a future update.

Toolchains compared: **up** (self-hosted `src/` LLVM 18 `-O3` / `-O2`), **C** (`gcc 11.5`), **C++** (`g++ 11.5`), **Rust** (`rustc 1.100`), **Go** (`go build`), **C#** (`.NET 8 Release`), **Kotlin** (`kotlinc 2.5` on Temurin JDK 21), and **Python** (`CPython 3.13.5`, omitted from AOT compile time). Every implementation produces identical verified output; full multi-language sources and the reproducible runner are kept under [benchmarks/](benchmarks/README.md).

- **Execution Time and Peak Memory:** Scaled [Benchmarks Game](https://benchmarksgame-team.pages.debian.net/benchmarksgame/) (`nbody` N=5M, `spectral norm` N=2000, `fannkuch` N=10, `binary trees` D=16).
- **Multi-Module Compile Time:** Cold builds of 10, 25, and 50 interconnected modules using classes/structs, maps, lists, strings, and cross-module calls.
- **Lightweight Thread Scaling:** Spawning and joining 1,000, 2,000, 4,000, 8,000, and 16,000 concurrent tasks, each running a 2,000-iteration data-dependent LCG+xorshift loop (`up` M:N `upflow`, `Go` goroutines, `C#` `Task.Run`, `Kotlin` JDK 21 virtual threads, `Rust` `std::thread`, `C++` `std::thread`, `Python` `threading.Thread`).

![Execution Time](./docs/assets/bench_time_dark.svg#gh-dark-mode-only)
![Execution Time](./docs/assets/bench_time_light.svg#gh-light-mode-only)

![Peak Memory](./docs/assets/bench_memory_dark.svg#gh-dark-mode-only)
![Peak Memory](./docs/assets/bench_memory_light.svg#gh-light-mode-only)

![Multi-Module Compile Time](./docs/assets/bench_compile_dark.svg#gh-dark-mode-only)
![Multi-Module Compile Time](./docs/assets/bench_compile_light.svg#gh-light-mode-only)

![Lightweight Thread Scaling](./docs/assets/bench_threads_dark.svg#gh-dark-mode-only)
![Lightweight Thread Scaling](./docs/assets/bench_threads_light.svg#gh-light-mode-only)

### Self-Hosted Compiler vs Retired Go Compiler

Before retiring the original Go compiler ([`45bea8c`](https://github.com/KennethanCeyer/up/commit/45bea8c), 72 files / 59,863 lines), the self-hosted [`src/`](./src/) compiler (19 `.up` files / 20,617 lines) was benchmarked against it across all 6 suites with identical stdout and verified at 0 leaked bytes across all 18 test suites, all 6 benchmarks, and the compiler binary itself ([`c5b0263`](https://github.com/KennethanCeyer/up/commit/c5b0263)). See [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) for the full audit, milestones, and 3-stage fixed-point hashes.

| Benchmark | Self-Hosted `src/` (`-O3`) | Retired Go Compiler | Speedup / Memory Gain |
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

## Roadmap

The `0.1.0` milestone completed the self-hosted compiler, 3-stage fixed-point proof, and 0-byte memory leak verification. The next stages focus on removing the external `zig cc` / `clang-18` driver dependency, expanding prebuilt platform coverage, and publishing isolated bare-metal benchmarks.

| Area | Target | Status | Scope |
| --- | --- | --- | --- |
| **Self-hosted compiler & runtime** | `v0.1.0` | Done | 19-module self-hosted compiler (`src/`), 16 LLVM 18 IR runtime modules (`runtime/*.ll`), 3-stage fixed-point verification, and 0-byte leak checks |
| **Unified CLI toolchain** | `v0.1.0` | Done | `up run`, `up build`, `up test --coverage`, `up lint`, `up doc`, `up pkg`, `up repl`, `up lsp`, and built-in `mock` |
| **Embedded LLVM / LLD backend** | `v0.2.0` | Planned | Link `libLLVM` and `lld` in-process (or bundle a self-contained toolchain archive) so `up` requires zero separate `zig` or `clang-18` installation while keeping full `-O3` codegen and cross-linking |
| **Prebuilt macOS & Windows releases** | `v0.2.0` | Planned | Publish `darwin-arm64`, `darwin-x86_64`, and `windows-x86_64` prebuilt binaries alongside `linux-x86_64` via `install.sh` and GitHub Releases |
| **Self-hosted runtime migration** | `v0.3.0` | Planned | Migrate core runtime logic from raw LLVM 18 IR (`runtime/*.ll`) into `.up` modules with minimal target assembly so multiple backends can share one runtime |
| **Built-in `-O0` native backend & linker** | `v0.3.0` | Planned | Direct x86-64/ARM64 machine-code emission and native ELF/PE/Mach-O linking for fast zero-dependency `up run` and `up test`, keeping LLVM for `-O2`/`-O3` release builds |
| **Bare-metal benchmark suite** | `v0.3.0` | Planned | Re-run and publish cross-language execution, memory, compile-time, and thread-scaling benchmarks on an isolated bare-metal runner |

Suggestions and design proposals for upcoming milestones are welcome through the repository issue tracker.

## Contributing and License

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening issues or pull requests. `up` is released under the [Apache License 2.0](LICENSE).
