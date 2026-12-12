# Design Philosophy

`up` is designed around seven engineering goals that shape its syntax, type system, memory model, and toolchain.

## 1. Deterministic Memory Safety Without GC or Reference Counting

Garbage collectors introduce stop-the-world pauses and large heap overheads; reference counting adds atomic traffic on every copy and leaks cycles. Manual borrow checkers avoid both, but demand explicit lifetime annotations across everyday code.

`up` ties every heap allocation to the lexical `{ ... }` block that created it. Objects are destroyed in reverse order the moment their block exits, promoted automatically when assigned to an outer variable or returned, and freed immediately on overwrite when unshared. Every handle carries a 32-bit generation counter so use-after-free and out-of-bounds access trap deterministically instead of corrupting memory.

## 2. Expressive, Flexible Syntax

Systems code should not require boilerplate to express simple logic. `up` supports left-to-right method chaining (`.to_float(2)`, `.to_bytes()`, `.to<T>()`, `.filter { ... }.map { ... }`), single-line `=>` bodies for short functions and branches, destructuring across tuples, lists, maps, and `with` blocks, pattern matching with ranges and guards, and template interpolation with inline filters.

## 3. Concurrency Built Into the Language

Concurrency in `up` separates parallel execution from cooperative suspension:

- `up fn(...)` runs in parallel as an `upflow<T>`, and the compiler requires every flow to be settled (`down`, `.down()`, `.wait()`, `.detach()`, or grouped) before its block exits.
- `FlowGroup`, `FlowPool`, `ProcessPool`, `<...>` `Pipe` literals, and `atomic` primitives coordinate multi-core work without manual lock or wait-group scaffolding.
- `side func` provides user-space stackful routines that suspend and resume on the calling thread via `down`.
- `asyncio` and Linux `io_uring` integrate directly into normal functions and `up` calls.

## 4. Fast Native Compilation

Slow edit-compile-test loops discourage experimentation in systems languages. `up` lowers directly to pure LLVM 18 IR with no C runtime files, prunes unreachable runtime IR functions before invoking LLVM, and splits builds into per-function and per-class content-addressed `.o` units for parallel incremental rebuilds.

## 5. Static Type Inference With Strict Guarantees

`up` infers variable types, return types, generic type arguments, and partial container types (`Map<str, _>`) so everyday code stays uncluttered, while still checking every type, visibility rule (`pub`/`priv`/`prot`), `Frozen<T>` immutability boundary, interface contract, and `no` error guarantee at compile time.

## 6. Interactive Native REPL for Systems Code

Running `up` or `up repl` starts a persistent native LLVM 18 session that hot-loads each turn as a small shared library. Variables, functions, classes, and live heap objects stay in memory across turns without re-running prior side effects, giving systems code the same interactive feedback loop developers expect from Python.

## 7. Unified Data Queries and Reactive Streams (`upquery`)

Data filtering, transformation, parallelism, and state observation share one mental model. `upquery` (`from x in xs where ... orderby ... skip ... take ... select ...`), fused zero-allocation `.lazy()` pipelines, `.lazy().parallel(n)` backed by `FlowPool`, and reactive `watch` `.stream()` pipelines all compile down to tight native loops with zero garbage collection.
