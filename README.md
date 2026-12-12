<p align="center">
  <img src="./docs/logo.svg" width="128" alt="up logo" />
</p>

<h1 align="center">up</h1>

<p align="center">
  A compiled systems language built on LLVM 18 with deterministic scope memory, native concurrency, and an interactive REPL.
</p>

`up` compiles directly to native machine code through pure LLVM 18 IR with no garbage collector, no reference counting, and no C runtime files. It uses lexical block scopes to release heap memory at predictable points, while keeping everyday syntax close to Python and Go.

## Design Philosophy

- **Deterministic memory safety:** Every `{ ... }` block owns the heap values created inside it, freeing them deterministically on exit with automatic outer promotion and generation-checked handles.
- **Expressive syntax:** Method chaining (`.to_float(2)`, `.to_bytes()`, `.to<T>()`), single-line `=>` bodies, destructuring, pattern matching, and template interpolation keep code concise.
- **Native concurrency:** `up` / `down` flows (`upflow<T>`), `FlowPool`, `<...>` `Pipe` literals, `atomic` primitives, stackful `side` routines, and `asyncio` / `io_uring` are built into the core language.
- **Fast native builds:** Demand-driven runtime IR pruning and content-addressed per-unit incremental compilation keep LLVM 18 builds fast.
- **Broad static type inference:** Local, return, and generic type inference work alongside strict compile-time checks for `Frozen<T>`, `interface`, `abstract`/`virtual`, and `no` error guarantees.
- **Interactive native REPL:** Hot-loaded LLVM 18 sessions keep live variables, classes, functions, and heap objects across turns.
- **Declarative queries and reactive flows:** `upquery`, fused zero-allocation `.lazy()` and `.lazy().parallel(n)` pipelines, and reactive `watch` `.stream()` compile to native loops.

Read the full rationale in [Design Philosophy](./docs/concepts/philosophy.md).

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

Every `{ ... }` block defines a lifetime boundary. In the example above, `tmp` is freed as soon as the inner block closes, so `mem_live()` is already `0` on the next line. Meanwhile `up score(...)` runs in parallel as an `upflow`, and `(f1, f2).down_all()` collects both results before continuing.

## Quick Start

Build the compiler with Go 1.22+ and an LLVM 18 driver (`zig cc` by default, or configure `UP_LLVM_DRIVER`):

```bash
go build -o up .
```

Run a program, build a native binary, or open the interactive REPL:

```bash
./up run examples/benchmarks/nbody.up
./up build -O3 -o nbody examples/benchmarks/nbody.up
./up repl
```

See [Run and Build](./docs/commands/run_and_build.md) and [Interactive REPL](./docs/commands/repl.md) for all CLI options.

## Documentation

Core concepts unique to `up` and command references live in dedicated guides:

| Area | Guide | What it covers |
| --- | --- | --- |
| **Philosophy** | [Design Philosophy](./docs/concepts/philosophy.md) | Why `up` exists and its seven design principles |
| **Memory** | [Memory Model](./docs/concepts/memory_model.md) | Scope ownership, block lifetimes, auto-promotion, `drop`, `out`, `with`, `Frozen<T>` |
| **Concurrency** | [Concurrency](./docs/concepts/concurrency.md) | `up` / `down`, `upflow<T>`, `FlowGroup`, `FlowPool`, `Pipe`, `side` routines, `atomic`, `asyncio` |
| **Types** | [Type System](./docs/concepts/type_system.md) | Inference, fixed-width numerics, `str`, unions, `Pick`/`Omit`, `interface`, `abstract`/`virtual`, `no` |
| **Data Flow** | [Chaining and upquery](./docs/concepts/chaining_and_upquery.md) | Lambdas, `.to_float()` / `.to_bytes()` / `.to<T>()`, `upquery`, `.lazy()`, reactive `watch` |
| **CLI** | [Run and Build](./docs/commands/run_and_build.md) | `run`, `build`, `-O0`/`-O2`/`-O3`, `--incremental`, `--target`, `check`, `emit-llvm` |
| **REPL** | [Interactive REPL](./docs/commands/repl.md) | Hot-loaded native sessions, `:type`, `:ir`, `:vars`, `:load`, history and completion |
| **Testing** | [Testing](./docs/commands/test.md) | `test "..."` blocks, assertions, leak verification, parallel `up test` runner |
| **Tooling** | [Packages and LSP](./docs/commands/pkg_and_lsp.md) | `upkg` (`up pkg`), `upkg.toml`, `up lsp`, VS Code extension |
| **Examples** | [Examples Index](./docs/examples/README.md) | Runnable programs grouped by topic |

## Type System Overview

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/data_structure_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/data_structure_light.svg">
  <img alt="up type system overview" src="./docs/assets/data_structure_light.svg">
</picture>

## Benchmarks

Benchmarks run on Linux x86_64 against C (`gcc 11.5 -O3`), C++ (`g++ 11.5 -O3`), Rust (`rustc 1.100 -C opt-level=3`), Go (`go build`), C# (`.NET 8 Release`), Kotlin (`kotlinc 2.5` on JDK 21), and Python (`CPython 3.13.5`). Every implementation produces identical verified output.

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
