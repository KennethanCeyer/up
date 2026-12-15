# Design Philosophy

`up` is designed around 7 practical engineering goals that shape its syntax, type system, memory model, and toolchain.

## Deterministic Memory Without GC or Reference Counting

[Tracing garbage collectors](https://en.wikipedia.org/wiki/Tracing_garbage_collection) introduce pause windows and extra heap overhead, while [reference counting](https://en.wikipedia.org/wiki/Reference_counting) adds atomic updates on copies and struggles with [reference cycles](https://en.wikipedia.org/wiki/Circular_reference). Borrow checkers avoid both at the cost of explicit lifetime annotations across everyday code.

`up` ties heap lifetimes to lexical `{ ... }` blocks, adds container-level reclamation and detached micro-regions for strong cyclic subgraphs, provides non-owning generational `Weak<T>` handles, and validates handles with 32 bit generation counters at runtime. For the full walkthrough including known tradeoffs, see [Memory Model](./memory_model.md).

## Expressive, Consistent Syntax (`camelCase`)

`up` uses `camelCase` for functions, methods, fields, variables, and `@` decorators, and `PascalCase` for classes, interfaces, and enums (`up lint` enforces these rules statically; see [Naming and Style Conventions](./conventions.md)). Left-to-right chaining (`.toFloat(2)`, `.toBytes()`, `.to<T>()`, `.readN(offset, n)`), single-line `=>` bodies, destructuring, `match` statements, first-class `enum` declarations, multi-line strings, and template interpolation keep common code direct. See [Chaining and upquery](./chaining_and_upquery.md).

## Concurrency Built Into the Language

Concurrency separates parallel execution from cooperative suspension:

- `up fn(...)` schedules parallel work as a lightweight `UpFlow<T>` backed by an M:N work-helping worker pool, and the compiler verifies that flows are settled before scope exit.
- `FlowGroup`, `FlowPool`, `ProcessPool`, `<...>` `Pipe` literals, and `atomic` primitives coordinate multi-core work directly.
- `side func` provides user-space stackful routines that suspend and resume on the calling thread via `down`.
- `asyncio` and Linux `io_uring` integrate directly into standard functions and `up` calls.

See [Concurrency](./concurrency.md) for runnable examples.

## Fast Native Compilation

`up` lowers directly to LLVM 18 IR with no C runtime files, prunes unreachable runtime IR functions using zero-copy `readN` scanning before invoking LLVM, and caches compiled outputs by content hash so rebuilds and test runs stay fast. See [Run and Build](../commands/run_and_build.md).

## Static Type Inference With Constraints

`up` infers local variable types, return types, generic type arguments, and partial container types (`Map<str, _>`), while checking types, visibility (`pub`/`priv`/`prot`), `List<T>` and fixed-length `Array[T|N]` bounds, `Weak<T>`, `Frozen<T>`, `interface` contracts, and `no` error guarantees at compile time. See [Type System](./type_system.md).

## Interactive Native REPL

Running `up` or `up repl` starts a persistent native LLVM 18 session that keeps variables, functions, classes, and heap collections alive across turns. See [Interactive REPL](../commands/repl.md).

## Unified Queries and Reactive Streams (`upquery`)

`upquery` (`from x in xs where ... orderby ... skip ... take ... select ...`), fused `.lazy()` pipelines, `.lazy().parallel(n)` backed by `FlowPool`, and reactive `watch` `.stream()` pipelines compile directly to native loops. See [Chaining and upquery](./chaining_and_upquery.md).
