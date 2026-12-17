# Roadmap

This document tracks the release milestones for `up` from initial self-hosting through `v1.0.0`. It reflects shipped capabilities, active `v0.3.0` work, and the concrete post-`v0.3.0` engineering plan across the compiler, runtime, package toolchain, and first-party ecosystem.

## Release Overview

| Version | Status | Focus |
| --- | --- | --- |
| `v0.1.0` | Done | Self-hosted compiler (`src/`), 3 stage fixed-point verification, 0 byte leak checks, CLI, mobile, and WebAssembly targets |
| `v0.2.0` | Done | Embedded `libLLVM 18` and `lld 18` backend, prebuilt installers (`.dmg`, `.msi`, `.deb`, `.tar.gz`, `.zip`), built-in encodings, ser/de, extended compression, and coverage tooling |
| `v0.3.0` | In Progress | Self-hosted runtime migration (`runtime/up/*.up`), direct `-O0` native x86-64/ARM64 codegen for instant dev builds, and cross-OS RSS and latency optimization |
| `v0.4.0` | Planned | Incremental module compilation, first-class SIMD and zero-copy buffer primitives, match exhaustiveness, generic interface bounds, and full IDE LSP/DAP integration |
| `v0.5.0` | Planned | Work-stealing M:N scheduler tuning, `upkg.lock` deterministic dependency resolution, workspace builds, and WASI Preview 2 / mobile zero-copy FFI |
| `v0.6.0` | Planned | Built-in `up fuzz` compiler and runtime fuzzing, continuous 0 byte leak and RSS regression gates on GCP `n2-standard-8`, and pre-1.0 standard library stabilization |
| `v1.0.0` | Planned | Stable language specification, C ABI compatibility guarantee, LTS release channels across Linux/macOS/Windows, and 100% verified documentation and reference coverage |

## Current Milestone: `v0.3.0`

`v0.3.0` focuses on shrinking runtime maintenance overhead, cutting edit-compile-run latency, and tightening peak memory across the compiler and first-party tools.

- **Self-hosted runtime (`up build-runtime`):** Migrate core runtime modules from hand-written LLVM IR into `.up` sources under `runtime/up/` compiled deterministically into `runtime/selfhost_up.ll`.
- **Direct `-O0` native backend:** Bypass full LLVM optimization passes for debug and dev builds by emitting native x86-64 and ARM64 machine code directly from Native IR.
- **Built-in encoding, ser/de, and compression (landed on `main`):** Ship portable zero-dependency `encoding`, `jsonl`, `csv`, `toml`, `yaml`, `xlsx`, `ini`, `xml`, `msgpack`, `cbor`, `zstd`, `lz4Frame`, `lzw`, `ltz`, `snappy`, and `xxhash64` modules with automatic IR pruning.
- **Peak RSS and leak discipline:** Maintain strict 0 byte leak verification across `up` and every derived repository, while optimizing heap buffers in hot runtime and CLI paths.

## Post-`v0.3.0` Roadmap

### `v0.4.0` Compiler Speed, SIMD Primitives, and Language Ergonomics

Once `v0.3.0` completes the self-hosted runtime and fast `-O0` backend, `v0.4.0` targets multi-file build throughput and high-throughput numeric workloads.

- **Incremental module builds:** Cache parsed ASTs, type signatures, and object files per module so editing 1 source file only recompiles affected units, paired with parallel LLVM codegen and ThinLTO for `-O2`/`-O3` releases.
- **SIMD and zero-copy numeric primitives:** Expose portable `Simd<f64, 4>` / `Simd<f32, 8>` vectors, `List<T>.cPtr()` raw buffer views, FMA contraction at `-O3`, and fast zero-initialized `listFill` to accelerate `up.num`, `up.ml`, `up.image`, and `up.audio`.
- **Static safety improvements:** Enforce exhaustive `match` checks on enums and tagged unions, add generic interface constraints (`where T: Comparable`), and expand compile-time `reflect` metadata.
- **IDE protocol parity:** Complete `up lsp` (`documentSymbol`, `formatting`, `rename`, `semanticTokens`, `workspace/symbol`) and `udb` DAP framing for VS Code and UpStudio.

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
