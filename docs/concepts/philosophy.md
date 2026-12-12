# Design Philosophy

`up` is designed around seven engineering goals that shape its syntax, type system, memory model, and toolchain.

## Deterministic Memory Safety Without GC or Reference Counting

Garbage collectors introduce pause windows and large heap overheads; reference counting adds atomic traffic on every copy and leaves reference cycles behind. Manual borrow checkers avoid both, yet demand explicit lifetime annotations across everyday code.

`up` takes a scope-based approach: lexical `{ ... }` blocks define deterministic lifetimes, and compact generational handles catch stale access at runtime. For the full walkthrough with runnable examples of block lifetimes, automatic promotion, overwrite reclamation, `out`, `with`, and `Frozen<T>`, see [Memory Model](./memory_model.md).

## Expressive, Flexible Syntax

Systems code should not require boilerplate to express simple logic. `up` supports left-to-right method chaining (`.to_float(2)`, `.to_bytes()`, `.to<T>()`, `.filter { ... }.map { ... }`), single-line `=>` bodies for short functions and branches, destructuring across tuples, lists, maps, and `with` blocks, pattern matching with ranges and guards, first-class `enum` statements, multi-line strings, and template interpolation. See [Chaining and upquery](./chaining_and_upquery.md).

## Concurrency Built Into the Language

Concurrency in `up` separates parallel execution from cooperative suspension:

- `up fn(...)` schedules parallel work as a lightweight `upflow<T>`, and the compiler requires every flow to be settled (`down`, `.down()`, `.wait()`, `.detach()`, or grouped) before its block exits.
- `FlowGroup`, `FlowPool`, `ProcessPool`, `<...>` `Pipe` literals, and `atomic` primitives coordinate multi-core work without manual wait-group scaffolding.
- `side func` provides user-space stackful routines that suspend and resume on the calling thread via `down`.
- `asyncio` and Linux `io_uring` integrate directly into normal functions and `up` calls.

See [Concurrency](./concurrency.md) for runnable examples.

## Fast Native Compilation

Slow edit-compile-test loops discourage experimentation in systems languages. `up` lowers directly to pure LLVM 18 IR with no C runtime files, prunes unreachable runtime IR functions before invoking LLVM, and caches compiled artifacts by content hash so rebuilds and test runs stay fast. See [Run and Build](../commands/run_and_build.md).

## Static Type Inference With Strict Guarantees

`up` infers variable types, return types, generic type arguments, and partial container types (`Map<str, _>`) so everyday code stays concise, while checking every type, visibility rule (`pub`/`priv`/`prot`), `list<T>` and fixed-length `array[T|N]` boundary, `Frozen<T>` immutability rule, interface contract, and `no` error guarantee at compile time. See [Type System](./type_system.md).

## Interactive Native REPL for Systems Code

Running `up` or `up repl` starts a persistent native LLVM 18 session that keeps variables, functions, classes, and live heap objects in memory across turns, bringing interactive feedback directly to compiled systems code. See [Interactive REPL](../commands/repl.md).

## Unified Data Queries and Reactive Streams (`upquery`)

Data filtering, transformation, parallelism, and state observation share one model. `upquery` (`from x in xs where ... orderby ... skip ... take ... select ...`), fused zero-allocation `.lazy()` pipelines, `.lazy().parallel(n)` backed by `FlowPool`, and reactive `watch` `.stream()` pipelines all compile down to tight native loops with zero garbage collection. See [Chaining and upquery](./chaining_and_upquery.md).
