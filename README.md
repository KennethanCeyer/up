<p align="center">
  <img src="./docs/logo.svg" width="128" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A compiled systems language built on LLVM 18 with deterministic scope memory, native concurrency, and an interactive REPL.
</p>

> [!WARNING]
> **Experimental project under active development.** `up` is not finished and is not intended for production use. Language syntax, runtime internals, standard library packages, and compiler flags can change without notice.

`up` compiles directly to native machine code through pure LLVM 18 IR with no garbage collector, no reference counting, and no C runtime files. It ties heap lifetimes to lexical `{ ... }` blocks so memory is freed at predictable points while keeping everyday code concise.

## Design Philosophy

- **Deterministic memory safety:** Every `{ ... }` block owns the heap values created inside it, releasing them on exit with automatic outer promotion and generation-checked handles ([Memory Model](./docs/concepts/memory_model.md)).
- **Expressive syntax:** Left-to-right chaining (`.to_float(2)`, `.to_bytes()`, `.to<T>()`), single-line `=>` bodies, destructuring, pattern matching, and template interpolation reduce boilerplate ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).
- **Native concurrency:** Parallel `up` / `down` flows (`upflow<T>`), `FlowPool`, `<...>` `Pipe` literals, `atomic` primitives, stackful `side` routines, and `asyncio` / `io_uring` live directly in the language ([Concurrency](./docs/concepts/concurrency.md)).
- **Fast native builds:** Demand-driven runtime IR pruning and content-addressed per-unit incremental builds keep LLVM 18 compilation fast ([Run and Build](./docs/commands/run_and_build.md)).
- **Static type inference with constraints:** Local, return, and generic inference pair with strict checks for `list<T>`, fixed-size `array[T|N]`, `Frozen<T>`, `interface`, `abstract`/`virtual`, and `no` error guarantees ([Type System](./docs/concepts/type_system.md)).
- **Interactive native REPL:** Hot-loaded LLVM 18 sessions keep variables, classes, functions, and heap collections alive across turns ([Interactive REPL](./docs/commands/repl.md)).
- **Declarative queries and reactive streams:** `upquery`, fused zero-allocation `.lazy()` and `.lazy().parallel(n)` pipelines, and reactive `watch` `.stream()` compile to native loops ([Chaining and upquery](./docs/concepts/chaining_and_upquery.md)).

Read the full rationale in [Design Philosophy](./docs/concepts/philosophy.md).

## Feature Guides

Each syntax badge below links directly to its concept guide and runnable examples:

[`{ ... }` Scope Lifetimes](./docs/concepts/memory_model.md#lexical-blocks-as-lifetime-boundaries)
[`out` / `with` Cleanup](./docs/concepts/memory_model.md#guaranteed-cleanup-with-out-and-with)
[`Frozen<T>`](./docs/concepts/memory_model.md#static-immutability-with-frozent)
[`up` / `down` / `upflow<T>`](./docs/concepts/concurrency.md#parallel-execution-with-up-and-down)
[`FlowPool` / `<...>` Pipe](./docs/concepts/concurrency.md#aggregating-flows-and-worker-pools)
[`side` Routines](./docs/concepts/concurrency.md#stackful-side-routines-side)
[`list<T>` / `array[T|N]`](./docs/concepts/type_system.md#collections-and-fixed-length-arrays)
[`interface` / `abstract`](./docs/concepts/type_system.md#classes-inheritance-abstract-virtual-and-interface)
[`A | B` / `Pick` / `Omit`](./docs/concepts/type_system.md#type-expressions-unions-pick-omit-and-)
[`no` Error Guarantees](./docs/concepts/type_system.md#compile-time-error-guarantees-with-no)
[`.to<T>()` / `.to_bytes()`](./docs/concepts/chaining_and_upquery.md#conversion-and-formatting-chains)
[`upquery` / `.lazy()`](./docs/concepts/chaining_and_upquery.md#sql-like-upquery-expressions)
[`watch` `.stream()`](./docs/concepts/chaining_and_upquery.md#reactive-watch-variables-and-streams)
[`up test`](./docs/commands/test.md)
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

Every `{ ... }` block acts as a deterministic lifetime boundary. In this snippet, `tmp` is freed as soon as the inner block closes, so `mem_live()` is `0` on the following line. Meanwhile `up score(...)` runs in parallel as an `upflow`, and `(f1, f2).down_all()` joins both results.

## Quick Start

Build the compiler with Go 1.22+ and an LLVM 18 driver (`zig cc` by default, or configure `UP_LLVM_DRIVER`):

```bash
go build -o up .
```

Run a file, build a native binary, run tests in parallel, or start the REPL:

```bash
./up run examples/benchmarks/nbody.up
./up build -O3 -o nbody examples/benchmarks/nbody.up
./up test tests/
./up repl
```

## Documentation

| Area | Guide | What it covers |
| --- | --- | --- |
| **Philosophy** | [Design Philosophy](./docs/concepts/philosophy.md) | Seven engineering principles behind `up` |
| **Memory** | [Memory Model](./docs/concepts/memory_model.md) | Scope ownership, block lifetimes, promotion, `drop`, `out`, `with`, `Frozen<T>` |
| **Concurrency** | [Concurrency](./docs/concepts/concurrency.md) | `up` / `down`, `upflow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side`, `atomic`, `asyncio` |
| **Types** | [Type System](./docs/concepts/type_system.md) | Inference, fixed-width numerics, `str`, `list<T>`, `array[T|N]`, unions, `interface`, `no` |
| **Data Flow** | [Chaining and upquery](./docs/concepts/chaining_and_upquery.md) | Lambdas, `.to_float()` / `.to_bytes()` / `.to<T>()`, `upquery`, `.lazy()`, `watch` streams |
| **CLI** | [Run and Build](./docs/commands/run_and_build.md) | `run`, `build`, `-O0`/`-O2`/`-O3`, `--incremental`, `--target`, `check`, `emit-llvm` |
| **REPL** | [Interactive REPL](./docs/commands/repl.md) | Hot-loaded native sessions, `:type`, `:ir`, `:vars`, `:load`, history and completion |
| **Testing** | [Testing](./docs/commands/test.md) | `test "..."` blocks, `assert_eq`/`assert_ne`/`assert_no_leak`, parallel `up test` runner |
| **Tooling** | [Packages and LSP](./docs/commands/pkg_and_lsp.md) | `upkg` (`up pkg`), `upkg.toml`, `up lsp`, VS Code extension |
| **Bootstrap** | [Self-Hosting Bootstrap](./docs/concepts/bootstrap.md) | `selfhost/upc.up`, 3-stage fixed-point LLVM 18 IR verification |
| **Examples** | [Examples Index](./docs/examples/README.md) | Runnable programs grouped by topic |

## Type System Overview

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/data_structure_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/data_structure_light.svg">
  <img alt="up type system overview" src="./docs/assets/data_structure_light.svg">
</picture>

## Benchmarks

> [!NOTE]
> **Benchmarking environment and caveats:** The numbers below were measured on a local development machine (**AMD Ryzen 9 3900X 12-Core / 24-Thread, 31 GiB RAM, Linux 5.15 WSL2**) rather than a dedicated, isolated bare-metal benchmark runner. Background OS activity and virtualization overhead can introduce variance. Dedicated isolated bare-metal benchmark numbers will be published in a future update.

Toolchains compared: **up** (LLVM 18 `-O3`), **C** (`gcc 11.5 -O3`), **C++** (`g++ 11.5 -O3`), **Rust** (`rustc 1.100 -C opt-level=3`), **Go** (`go build`, warm cache), **C#** (`.NET 8 Release`), **Kotlin** (`kotlinc 2.5` on Temurin JDK 21), and **Python** (`CPython 3.13.5`, omitted from the AOT compile time chart). Every implementation produces identical verified output.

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
  <img alt="Compile Time" src="./docs/assets/bench_compile_light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/bench_threads_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/bench_threads_light.svg">
  <img alt="Multi Thread mandelbrot" src="./docs/assets/bench_threads_light.svg">
</picture>

## Contributing and License

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening issues or pull requests. `up` is released under the [Apache License 2.0](LICENSE).
