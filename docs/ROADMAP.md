# Roadmap

This document tracks the release milestones for `up` from initial self-hosting through `v1.0.0`. It reflects shipped capabilities through `v0.5.17` and the concrete post-`v0.5.x` engineering plan across the compiler, runtime, package toolchain, and first-party ecosystem.

## Release Overview

| Version | Status | Focus |
| --- | --- | --- |
| `v0.1.0` | Done | Self-hosted compiler (`src/`), 3 stage fixed-point verification, 0 byte leak checks, CLI, mobile, and WebAssembly targets |
| `v0.2.0` | Done | Embedded `libLLVM 18` and `lld 18` backend, prebuilt installers (`.dmg`, `.msi`, `.deb`, `.tar.gz`, `.zip`), built-in encodings, ser/de, extended compression, and coverage tooling |
| `v0.3.0` | Done | Self-hosted runtime (`runtime/up/*.up`), direct `-O0` native x86-64/ARM64 backend & linker, `up lsp` IDE extensions + `up debug --dap`, LLVM 18 numeric codegen (`List.cPtr()`, `Simd`, bounds elision, `--fp-contract`), and SSA dominance `-O3` fix |
| `v0.4.0` | Done | Incremental module AST/signature caching, ThinLTO (`--lto=thin`), exhaustive `match` on enums/unions/`bool`, generic interface bounds (`where T: Comparable`), compile-time `reflect` metadata, extended `Simd<f32, 8>`/`Simd<i32, 4>`, and `@vectorize`/`@unroll` loop hints |
| `v0.5.x` | Done | Module `var` globals, class field defaults, `List.sort(cmp)`, mutable closures, `str < >`, char/octal literals, `>>>`/`>>>=`/`//=`/`**=`, `|>`/`<|`, 0-arg trailing blocks, 3-arg `range`, `@embedBytes`, `ByteBuf`, `OptPrim`, Sendable structs across `UpFlow`, `upkg.lock` solver, workspace builds, zero-Zig LLVM 18 + LLD 18 cross-linking, `process.run`/`spawn`, `http.request` (HTTPS/TLS), Bytes-first `crypto`, `date`, `random`, and `chan`/`CancelToken`/`FlowGroup` |
| `v0.6.0` | Planned | Work-stealing M:N scheduler tuning, WASI Preview 2 component model bindings, built-in `up fuzz`, and pre-1.0 standard library stabilization |
| `v1.0.0` | Planned | Stable language specification, C ABI compatibility guarantee, LTS release channels across Linux/macOS/Windows, and 100% verified documentation and reference coverage |

## Shipped `v0.3.0` Milestone

`v0.3.0` completed the self-hosted runtime migration, the built-in zero-dependency `-O0` native backend and linker, and cross-platform latency and peak RSS optimizations.

- **Self-hosted runtime (`up build-runtime`):** Migrated 33 core runtime functions across 5 pure `.up` modules under `runtime/up/` (`bits.up`, `math_core.up`, `path_core.up`, `str_core.up`, `hash_core.up`), compiled deterministically into `runtime/selfhost_up.ll` with `--check` CI enforcement ([Self-Hosted Runtime](./concepts/self_hosted_runtime.md)).
- **Direct `-O0` native backend and linker:** Emits x86-64 and ARM64 machine code directly into static ELF64 (`x86_64`, `aarch64`), ad-hoc SHA-256 signed 64 bit Mach-O (`arm64`), PE32+ (`x86_64` with `KERNEL32.dll` IAT), and relocatable `.o` objects, cutting cold `-O0` compile time by 10.3x and compiler peak RSS by 92.8% ([Native Backend](./concepts/native_backend.md)).
- **Runtime and codegen speedups:** Added lambda scope elision and single-deref environment unpacking (cutting closure call latency by 51%), static non-throwing `try` elision, outer-loop `roDerefCache` preservation, Apple Silicon `apple-m1` codegen tuning, dirty-guarded scope compaction, and oversized scope buffer reclamation across strings, tasks, and regions.
- **Built-in encoding, ser/de, and compression:** Portable zero-dependency `encoding`, `jsonl`, `csv`, `toml`, `yaml`, `xlsx`, `ini`, `xml`, `msgpack`, `cbor`, `zstd`, `lz4Frame`, `lzw`, `ltz`, `snappy`, and `xxhash64` modules with automatic IR pruning.
- **IDE LSP extensions & `up debug --dap`:** Shipped full `up lsp` IDE support (`documentSymbol`, `workspace/symbol`, `inlayHint`, `semanticTokens`, `formatting`, `rename`, `prepareRename`, `codeAction`) and Debug Adapter Protocol (`up debug --dap`) for VS Code and UpStudio.
- **LLVM 18 numeric codegen & SSA `-O3` dominance fix:** Added zero-copy `List<T>.cPtr()` / `Bytes.cPtr()`, zero-initialized `listFill` fast path, 2-arg `range` + compound/affine bounds-check elision, `Simd` / `accel_simd.ll` wiring, opt-in `--fp-contract` (preserving strict IEEE-754 parity by default across `-O0`..`-O3`), and fixed `list.len` SSA dominance under LLVM `-O3`.
- **Zero-error cross-platform verification:** Verified 3 stage fixed-point IR reproducibility, 0 leaked bytes at `-O0` and `-O2`, 100% docstring coverage across new modules, and `>=95%` test coverage across Linux, macOS, and Windows.

## Shipped `v0.4.0` Milestone

`v0.4.0` delivers incremental multi-file build throughput, ThinLTO release linking, stronger static safety, compile-time type reflection, and extended portable SIMD ergonomics.

- **Incremental module compilation & ThinLTO (`src/inc_cache.up`, `--lto=thin`):** Persists per-module lexed token streams and exported interface signature hashes (`v04_mods/*.upmod`, `v04_graphs/*.upgraph`) so body-only edits skip re-lexing unchanged modules and recompile only the single modified compilation unit, paired with parallel LLVM codegen and ThinLTO (`--lto=thin` / `--thinlto`, in-process `LLVMWriteBitcodeToFile` + LLD `--thinlto-cache-dir`) for `-O2`/`-O3` releases.
- **Exhaustive `match` & stack tagged unions (`E_NON_EXHAUSTIVE_MATCH`):** Enforces compile-time exhaustiveness across enums, tagged scalar unions (`type Val = int | float | str` lowered to zero-allocation `{ i8, i64 }`), class unions (`type Shape = Circle | Rect`), and `bool`, with type-pattern arms (`x: int => ...`, `c: Circle => ...`), flow-sensitive `if v is T` narrowing, and `as` / `as?` union casts.
- **First-class `interface`, `abstract class`, and generic `where` bounds (`E_BOUND_NOT_SATISFIED`, `E_INTERFACE_NOT_IMPLEMENTED`, `E_ABSTRACT_INSTANTIATION`):** Adds bodyless `interface` methods, multi-interface conformance (`class Circle : Shape, Detailed`), `abstract` / `override` verification with zero-vtable LLVM `switch` dispatch, and zero-boxing AST monomorphization for generic functions and classes with `where` / inline bounds (`Comparable`, `Equatable`, `Numeric`, `Integer`, `Printable`, `Hashable`, user interfaces, and base classes).
- **Compile-time `reflect` metadata expansion:** Adds zero-cost compile-time intrinsics `reflect.typeName<T>()`, `typeKind<T>()`, `sizeOf<T>()`, `fieldCount<T>()`, `fields<T>()`, `fieldType<T>(name)`, `hasField<T>(name)`, `methods<T>()`, `hasMethod<T>(name)`, `enumVariants<E>()`, `implements<T, I>()`, `typeInfoJson<T>()`, and `allTypesJson()` (usable inside generic functions too).
- **Extended SIMD lanes & loop auto-vectorization hints:** Expands portable hardware SIMD vectors to `Simd<f32, 8>`, `Simd<f32, 4>`, `Simd<i32, 4>`, `Simd<i64, 4>`, and `Simd<f64, 4>` (`Simd`), plus `@vectorize(width = N, interleave = K)` and `@unroll(N)` annotations emitting LLVM 18 `!llvm.loop` metadata.

## Shipped `v0.5.x` Milestone (`v0.5.0` – `v0.5.17`)

`v0.5.x` delivers full language ergonomics, zero-Zig cross-compilation, deterministic lockfile & workspace packaging, Bytes-first stdlib completeness, and unified compiler/runtime sharing across `up`, `upx`, and `uptrans`.

- **Language & memory semantics:** Module `var` globals, class field defaults, `List.sort(cmp)`, mutable per-iteration closure captures, `str < >`, char/octal literals, `>>>`/`>>>=`/`//=`/`**=`, `|>`/`<|`, 0-arg trailing blocks, 3-arg `range`, `@embed`/`@embedBytes`, `{ i8, i64 }` `OptPrim` (`unwrapOr`/`expect`), deep structural collection equality, `no ErrType [, cond]`, `out` LIFO on throw, `for..in Side<T>` with early-drop 0-byte leak safety, `Simd`/`Simd?` full ABI & heap safety, `Frozen<T?>` & multi-word `UpQueryGroup` parity, Sendable struct marshaling across `UpFlow`, and native `-O0`/`LLVM` `int(float)` parity.
- **Standard library, packaging & zero-Zig backend:** `ByteBuf`, `Bytes.isEmpty`, `process.run`/`spawn`, HTTPS/TLS `http.request`/`requestOnceTls`, Bytes-first `crypto` (including HKDF), `bits`, `date`, `random`, `chan`/`CancelToken`/`FlowGroup`, cross-platform `path.stem`/`clean`, `upkg.lock` deterministic dependency resolution (`src/pkg_lock.up`), multi-package workspace builds (`src/pkg_workspace.up`), shared `tc_core`/`dbg_common` modules, and zero-Zig embedded LLVM 18 + LLD 18 cross-linking across Linux, macOS, Windows, iOS, Android, and WebAssembly.

## Post-`v0.5.x` Roadmap

### `v0.6.0` Scheduler Tuning, WASI Preview 2, Fuzzing, and Pre-1.0 Stabilization

`v0.6.0` acts as the pre-1.0 hardening release with no breaking feature churn.

- **M:N scheduler and WASI Preview 2:** Tune the work-stealing `UpFlow` scheduler for lower tail latency under high contention and add WASI Preview 2 component model bindings.

- **Continuous fuzzing (`up fuzz`):** Add coverage-guided fuzz targets for the lexer, parser, typechecker, IR pruner, compression codecs, and structured ser/de parsers.
- **Ecosystem memory and performance gates:** Enforce automated 0 byte leak checks, peak RSS ceilings, and reproducible GCP `n2-standard-8` benchmark regression checks across `up` and all official packages.
- **Standard library audit:** Finalize module naming, error codes, and deprecation removals so every documented API is ready for long-term compatibility.

### `v1.0.0` Stability Guarantee

`v1.0.0` commits to long-term compatibility for production systems.

- **Language and ABI stability:** Freeze core syntax, lexical scope memory semantics, `@c.extern` / `@c.struct` ABI layout rules, and `upkg.toml` manifest schemas under SemVer.
- **Cross-platform LTS binaries:** Ship reproducible, SLSA-attested releases across Linux (`x86_64`, `aarch64`, glibc and musl), macOS (`arm64`), and Windows (`x86_64`) with zero external toolchain dependencies.
- **Complete verified documentation:** Guarantee 100% docstring coverage and automated execution of every runnable documentation and Playground snippet on every commit.
