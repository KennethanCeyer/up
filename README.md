<p align="center">
  <img src="./docs/logo.svg" width="128" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A compiled systems language built on LLVM 18 with scope-based memory, native concurrency, and an interactive REPL.
</p>

> [!WARNING]
> **Experimental project under active development.** `up` is not finished and is not intended for production use. Language syntax, runtime internals, standard library packages, and compiler flags can change without notice.

`up` compiles to native machine code through LLVM 18 IR with no tracing garbage collector, no reference counting, and no C runtime files. Heap lifetimes follow lexical `{ ... }` blocks, with container reclamation, detached micro-regions for cyclic subgraphs, generational `Weak<T>` handles, and zero-copy `readN` views.

## Design Philosophy

- **Deterministic memory without GC or reference counting:** Lexical `{ ... }` blocks own heap allocations, container overwrites and detached micro-regions reclaim cyclic subgraphs without pausing, and generational handles validate accesses at runtime ([Memory Model](./docs/concepts/memory_model.md)).
- **Consistent `camelCase` syntax:** Left-to-right chaining (`.toFloat(2)`, `.toBytes()`, `.to<T>()`, `.readN(offset, n)`), single-line `=>` bodies, destructuring, `match` statements, first-class `enum` statements, multi-line strings, and template interpolation ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).
- **Native concurrency:** Parallel `up` / `down` flows (`upflow<T>`) backed by an M:N work-helping pool, `FlowPool`, `<...>` `Pipe` literals, `atomic` primitives, stackful `side` routines, and `asyncio` / `io_uring` ([Concurrency](./docs/concepts/concurrency.md)).
- **Fast native builds:** Demand-driven runtime IR pruning via zero-copy `readN` scanning and content-addressed build caching ([Run and Build](./docs/commands/run_and_build.md)).
- **Static type inference with constraints:** Local, return, and generic inference alongside strict checks for `list<T>`, fixed-length `array[T|N]`, `Weak<T>`, `Frozen<T>`, `interface`, `abstract`/`virtual`, and `no` error guarantees ([Type System](./docs/concepts/type_system.md)).
- **Interactive native REPL and linter:** Persistent LLVM 18 REPL sessions ([Interactive REPL](./docs/commands/repl.md)) and static `camelCase` / performance / cycle checks via `up lint` ([Linter](./docs/commands/lint.md)).
- **Declarative queries and reactive streams:** `upquery`, fused `.lazy()` and `.lazy().parallel(n)` pipelines, and reactive `watch` `.stream()` compile to native loops ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).

Read the full rationale in [Design Philosophy](./docs/concepts/philosophy.md).

## Feature Guides

Each link below opens the corresponding concept guide and runnable examples:

[`{ ... }` Scope Lifetimes](./docs/concepts/memory_model.md#lexical-blocks-as-lifetime-boundaries)
[`Weak<T>`](./docs/concepts/memory_model.md#non-owning-generational-weakt)
[`readN` Zero-Copy Views](./docs/concepts/memory_model.md#zero-copy-views-with-readn)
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
[`watch` `.stream()`](./docs/concepts/chaining_and_upquery.md#reactive-watch-variables-and-streams)
[`up test`](./docs/commands/test.md)
[`up lint`](./docs/commands/lint.md)
[`up repl`](./docs/commands/repl.md)
[`upkg` / `up lsp`](./docs/commands/pkg_and_lsp.md)

## A Quick Look

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/code_preview_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/code_preview_light.svg">
  <img alt="up code example" src="./docs/assets/code_preview_light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/output_preview_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/output_preview_light.svg">
  <img alt="up output example" src="./docs/assets/output_preview_light.svg">
</picture>

Every `{ ... }` block defines a deterministic lifetime boundary. When the inner block exits, temporary heap values created inside it are freed immediately, while parallel `up` calls run on the M:N work-helping pool and join cleanly via `down`.

## Quick Start

Build the compiler with Go 1.22+ and an LLVM 18 driver (`zig cc` by default, or configure `UP_LLVM_DRIVER`):

```bash
go build -o up .
```

Or bootstrap the self-hosted compiler in `src_up/`:

```bash
./up build -O2 -o up_self src_up/main.up
./up_self test --coverage tests/
./up_self lint tests/memory_gate_test.up
```

Run a file, build a native binary, run tests in parallel, lint code, or start the REPL:

```bash
./up run examples/benchmarks/nbody.up
./up build -O3 -o nbody examples/benchmarks/nbody.up
./up test --coverage tests/
./up repl
```

## Documentation

| Area | Guide | What it covers |
| --- | --- | --- |
| **Philosophy** | [Design Philosophy](./docs/concepts/philosophy.md) | Engineering goals behind `up` |
| **Memory** | [Memory Model](./docs/concepts/memory_model.md) | Block lifetimes, scope promotion, detached micro-regions, `Weak<T>`, `readN`, generational handles, known boundaries |
| **Concurrency** | [Concurrency](./docs/concepts/concurrency.md) | `up` / `down`, `upflow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side`, `atomic`, `asyncio` |
| **Types** | [Type System](./docs/concepts/type_system.md) | Inference, fixed-width numerics, `str`, `list<T>`, `array[T|N]`, `enum`, `Weak<T>`, unions, `interface`, `no` |
| **Data Flow** | [Chaining and upquery](./docs/concepts/chaining_and_upquery.md) | Lambdas, `.toFloat()` / `.toBytes()` / `.to<T>()`, `upquery`, `.lazy()`, `watch` streams |
| **CLI** | [Run and Build](./docs/commands/run_and_build.md) | `run`, `build`, `-O0`/`-O2`/`-O3`, `--target`, `check`, `emit-llvm` |
| **Linter** | [Linter](./docs/commands/lint.md) | `up lint`, `camelCase`/`PascalCase`, `readN` loop checks, strong-cycle and manual-`drop` checks |
| **REPL** | [Interactive REPL](./docs/commands/repl.md) | Native LLVM 18 sessions, `:type`, `:ir`, `:vars`, `:load`, history and completion |
| **Testing** | [Testing](./docs/commands/test.md) | `test "..."` blocks, parallel `up test`, native `--coverage` and `--cov-profile` |
| **Tooling** | [Packages and LSP](./docs/commands/pkg_and_lsp.md) | `upkg` (`up pkg`), `upkg.toml`, `up lsp`, VS Code extension |
| **Bootstrap** | [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) | Modular `src_up/` compiler, `runtime/*.ll`, 3-stage fixed-point verification |
| **Examples** | [Examples Index](./docs/examples/README.md) | Runnable programs grouped by topic |

## Type System Overview

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/data_structure_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/data_structure_light.svg">
  <img alt="up type system overview" src="./docs/assets/data_structure_light.svg">
</picture>

## Benchmarks

> [!NOTE]
> **Benchmarking environment and caveats:** The measurements below were collected on a shared local development machine (**AMD Ryzen 9 3900X 12-Core / 24-Thread, 31 GiB RAM, Linux 5.15 WSL2**), not on a dedicated isolated bare-metal benchmark runner. Background OS activity and virtualization overhead can introduce variance. Isolated bare-metal benchmark results will be published in a future update.

Toolchains compared: **up** (self-hosted `src_up/` LLVM 18 `-O3` / `-O2`), **C** (`gcc 11.5`), **C++** (`g++ 11.5`), **Rust** (`rustc 1.100`), **Go** (`go build`), **C#** (`.NET 8 Release`), **Kotlin** (`kotlinc 2.5` on Temurin JDK 21), and **Python** (`CPython 3.13.5`, omitted from AOT compile time). Every implementation produces identical verified output.

- **Execution Time and Peak Memory:** Scaled Benchmarks Game (`nbody` N=5M, `spectral norm` N=2000, `fannkuch` N=10, `binary trees` D=16).
- **Multi-Module Compile Time:** Cold builds of 10, 25, and 50 interconnected modules using classes/structs, maps, lists, strings, and cross-module calls.
- **Lightweight Thread Scaling:** Spawning and joining 1,000, 2,000, 4,000, 8,000, and 16,000 concurrent tasks (`up` M:N `upflow`, `Go` goroutines, `C#` `Task.Run`, `Kotlin` JDK 21 virtual threads, `Rust` `std::thread`, `C++` `std::thread`, `Python` `threading.Thread`).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/bench_time_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/bench_time_light.svg">
  <img alt="Execution Time" src="./docs/assets/bench_time_light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/bench_memory_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/bench_memory_light.svg">
  <img alt="Peak Memory" src="./docs/assets/bench_memory_light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/bench_compile_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/bench_compile_light.svg">
  <img alt="Multi-Module Compile Time" src="./docs/assets/bench_compile_light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/bench_threads_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/bench_threads_light.svg">
  <img alt="Lightweight Thread Scaling" src="./docs/assets/bench_threads_light.svg">
</picture>

## Contributing and License

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening issues or pull requests. `up` is released under the [Apache License 2.0](LICENSE).
