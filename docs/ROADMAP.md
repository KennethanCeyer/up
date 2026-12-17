# Roadmap

This document tracks the release milestones for `up` from initial self-hosting through `v1.0.0`. It reflects shipped capabilities through `v0.3.0` and the concrete post-`v0.3.0` engineering plan across the compiler, runtime, package toolchain, and first-party ecosystem.

## Release Overview

| Version | Status | Focus |
| --- | --- | --- |
| `v0.1.0` | Done | Self-hosted compiler (`src/`), 3 stage fixed-point verification, 0 byte leak checks, CLI, mobile, and WebAssembly targets |
| `v0.2.0` | Done | Embedded `libLLVM 18` and `lld 18` backend, prebuilt installers (`.dmg`, `.msi`, `.deb`, `.tar.gz`, `.zip`), built-in encodings, ser/de, extended compression, and coverage tooling |
| `v0.3.0` | Done | Self-hosted runtime (`runtime/up/*.up`), direct `-O0` native x86-64/ARM64 backend & linker, `up lsp` IDE extensions + `up debug --dap`, LLVM 18 numeric codegen (`List.cPtr()`, `Simd`, bounds elision, `--fp-contract`), and SSA dominance `-O3` fix |
| `v0.4.0` | Planned | Incremental module compilation, ThinLTO, match exhaustiveness, generic interface bounds, and compile-time reflection expansion |
| `v0.5.0` | Planned | Work-stealing M:N scheduler tuning, `upkg.lock` deterministic dependency resolution, workspace builds, and WASI Preview 2 / mobile zero-copy FFI |
| `v0.6.0` | Planned | Built-in `up fuzz` compiler and runtime fuzzing, continuous 0 byte leak and RSS regression gates on GCP `n2-standard-8`, and pre-1.0 standard library stabilization |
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

## Post-`v0.3.0` Roadmap

### `v0.4.0` Incremental Builds, ThinLTO, and Static Safety

Following `v0.3.0`, `v0.4.0` focuses on multi-file build throughput, link-time optimization, and stronger static guarantees.

- **Incremental module builds:** Cache parsed ASTs, type signatures, and object files per module so editing 1 source file only recompiles affected units, paired with parallel LLVM codegen and ThinLTO for `-O2`/`-O3` releases.
- **Static safety improvements:** Enforce exhaustive `match` checks on enums and tagged unions, add generic interface constraints (`where T: Comparable`), and expand compile-time `reflect` metadata.
- **Extended SIMD ergonomics:** Expand portable vector lanes (`Simd<f32, 8>`, `Simd<i32, 4>`) and auto-vectorization hints on top of the `v0.3.0` `Simd` / `List<T>.cPtr()` foundation.

### `v0.5.0` Concurrency Runtime, Package Lockfiles, and Component Model

`v0.5.0` hardens multi-core server execution and multi-package project management.

- **M:N scheduler and backpressure:** Tune the work-stealing `UpFlow` scheduler for lower tail latency under high contention, add structured cancellation propagation through `FlowGroup` and `FlowPool`, and introduce bounded backpressure `Pipe<T>` queues.
- **Deterministic package management (`upkg.lock`):** Add lockfile generation and verification, SemVer constraint resolution for nested transitive graphs, multi-package workspace builds, and signed registry checksums.
- **WASI Preview 2 and mobile FFI:** Support the WebAssembly Component Model (WIT bindings) alongside zero-copy buffer sharing across Android JNI and iOS Swift/Mach-O bridges.

### `v0.6.0` Fuzzing, Security Audits, and Pre-1.0 Stabilization

`v0.6.0` acts as the pre-1.0 hardening release with no breaking feature churn.

- **Continuous fuzzing (`up fuzz`):** Add coverage-guided fuzz targets for the lexer, parser, typechecker, IR pruner, compression codecs, and structured ser/de parsers.
- **Ecosystem memory and performance gates:** Enforce automated 0 byte leak checks, peak RSS ceilings, and reproducible GCP `n2-standard-8` benchmark regression checks across `up` and all official packages.
- **Standard library audit:** Finalize module naming, error codes, and deprecation removals so every documented API is ready for long-term compatibility.

### `v1.0.0` Stability Guarantee

`v1.0.0` commits to long-term compatibility for production systems.

- **Language and ABI stability:** Freeze core syntax, lexical scope memory semantics, `@c.extern` / `@c.struct` ABI layout rules, and `upkg.toml` manifest schemas under SemVer.
- **Cross-platform LTS binaries:** Ship reproducible, SLSA-attested releases across Linux (`x86_64`, `aarch64`, glibc and musl), macOS (`arm64`), and Windows (`x86_64`) with zero external toolchain dependencies.
- **Complete verified documentation:** Guarantee 100% docstring coverage and automated execution of every runnable documentation and Playground snippet on every commit.
