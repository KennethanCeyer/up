# Self-Hosting Bootstrap and Achievements

`up` is a fully [self-hosted](https://en.wikipedia.org/wiki/Self-hosting_%28compilers%29) compiler and unified toolchain. Every front-end, middle-end, code generator, and CLI tool lives in [`src/`](../../src/) (19 modules, 20,617 lines of pure `up`), paired with 16 pure [LLVM 18 IR](https://llvm.org/docs/LangRef.html) runtime modules in [`runtime/`](../../runtime/) (26,580 lines, with 0 C runtime source files).

This document records how the compiler transitioned from the initial Go-based [bootstrap](https://en.wikipedia.org/wiki/Bootstrapping_%28compilers%29) compiler to pure self-hosting, compares execution speed, memory usage, and codebase size against the retired Go compiler, and provides reproducible commands for 3-stage [fixed-point](https://en.wikipedia.org/wiki/Fixed_point_%28mathematics%29) ([reproducible builds](https://en.wikipedia.org/wiki/Reproducible_builds)) and 0-byte leak verification.

## Summary of Bootstrap Outcomes

Retiring the Go bootstrap compiler ([`45bea8c`](https://github.com/KennethanCeyer/up/commit/45bea8c)) and completing the self-hosted optimizations and leak fixes ([`c5b0263`](https://github.com/KennethanCeyer/up/commit/c5b0263)) reduced codebase size by 66%, cut peak memory usage by up to 99%, and accelerated concurrent workloads by up to 120x.

| Metric | Retired Go Compiler | Self-Hosted `src/` Compiler | Improvement |
| --- | --- | --- | --- |
| Compiler source size | 72 files / 59,863 lines | 19 `.up` files / 20,617 lines | 74% fewer files, 66% smaller |
| Native compiler binary | Go-built host binary | 2.2 MB native ELF (`-O2`) | Self-compiled |
| 3-stage IR and binary fixed point | N/A | Bit-for-bit identical (`stage2 == stage3`) | Deterministic |
| Full test suite (`up test tests/`) | Partial coverage | 18 files / 140 tests passing | Full coverage |
| Strict leak check (`tests/*_test.up`) | Unverified | 0 leaked bytes, 0 bad frees | 0-byte verified |
| Strict leak check (`benchmarks/*`) | Unverified | 0 leaked bytes, 0 bad frees | 0-byte verified |
| Strict leak check (`up` compiler itself) | Unverified | 0 leaked bytes (8,768 to 17,209 allocs) | 0-byte verified |

![Self-Hosted up vs Go Compiler: Memory and Codebase](../assets/bootstrap_footprint_dark.svg#gh-dark-mode-only)
![Self-Hosted up vs Go Compiler: Memory and Codebase](../assets/bootstrap_footprint_light.svg#gh-light-mode-only)

These measurements established the release gate required to remove the retired Go compiler and keep [`src/`](../../src/) as the sole compiler implementation.

## Performance Comparison Against the Retired Go Compiler

Before removing the Go compiler, both compilers were benchmarked side by side across all 6 suites under [`benchmarks/`](../../benchmarks/README.md) with strict byte-for-byte stdout verification.

![Self-Hosted up vs Go Compiler: Execution Time](../assets/bootstrap_perf_dark.svg#gh-dark-mode-only)
![Self-Hosted up vs Go Compiler: Execution Time](../assets/bootstrap_perf_light.svg#gh-light-mode-only)

| Benchmark | Self-Hosted `src/` (`-O3`) | Retired Go Compiler | Speedup / Memory Gain |
| --- | ---: | ---: | --- |
| [`binary_trees`](../../benchmarks/binary_trees/up/main.up) (D=16) | 232.6 ms / 10.5 MB | 545.0 ms / 19.3 MB | 2.34x faster, 46% lower RSS |
| [`fannkuch_redux`](../../benchmarks/fannkuch_redux/up/main.up) (N=10) | 190.1 ms / 1.6 MB | 234.2 ms | 1.23x faster |
| [`mandelbrot_mt`](../../benchmarks/mandelbrot_mt/up/main.up) (4000x4000) | 374.6 ms / 1.8 MB | 374.8 ms | 1.00x parity |
| [`nbody`](../../benchmarks/nbody/up/main.up) (5M steps) | 628.4 ms / 1.7 MB | 619.7 ms / 1.7 MB | 0.99x parity (improved from 670.6 ms) |
| [`spectral_norm`](../../benchmarks/spectral_norm/up/main.up) (N=2000) | 209.3 ms / 1.8 MB | 276.4 ms | 1.32x faster |
| [`thread_scaling`](../../benchmarks/thread_scaling/up/main.up) (N=8000) | 8.9 ms / 4.8 MB | 1,066.0 ms / 476.2 MB | 120x faster, 99% lower RSS |

Several targeted compiler and runtime improvements produced these gains:

- **Non-inline heap dereference fast path (`@up_deref_heap`)**: Added `@up_deref_heap` in [`runtime/01_core_runtime.ll`](../../runtime/01_core_runtime.ll) and wired non-inline heap classes (size greater than 16 bytes, no subclasses) in [`src/codegen.up`](../../src/codegen.up) to bypass the inline status-byte branch.
- **Scalar field mutation dereference caching (`roDerefCache`)**: Extended read-only dereference caching in [`src/codegen.up`](../../src/codegen.up) so loops that only read and overwrite scalar fields (such as the [`nbody`](../../benchmarks/nbody/up/main.up) integrator) reuse already dereferenced object pointers across iterations.
- **Conditional runtime shutdown and selective IR loading**: Guarded `@up_flow_pool_shutdown` emission behind `hasUpFlow` so single-threaded binaries avoid pulling thread-pool teardown, and added `irLoadRuntimeFor` in [`src/ir_prune.up`](../../src/ir_prune.up) to skip scanning unused optional runtime modules.
- **Optimization and build fast paths**: Added `-fvectorize` and `-fslp-vectorize` at `-O3`, plus a monolithic `--no-cache` path for single-file builds in [`src/compiler.up`](../../src/compiler.up).

With these optimizations in place, the self-hosted compiler matched or outperformed the retired Go compiler across every benchmark category while maintaining strict [IEEE 754](https://en.wikipedia.org/wiki/IEEE_754) output parity.

## Bootstrap Milestones

The transition proceeded in 4 incremental phases, each verified against the full language and memory safety suite before moving to the next phase.

1. **Initial self-hosting subset ([`0d88ecd`](https://github.com/KennethanCeyer/up/commit/0d88ecd))**: Built the first self-hosted compiler capable of compiling itself through 3 stages alongside fixed-length arrays, native `up test`, and scaled multi-language benchmarks.
2. **Modular full-toolchain parity ([`0c78b51`](https://github.com/KennethanCeyer/up/commit/0c78b51), [`2d0b8c8`](https://github.com/KennethanCeyer/up/commit/2d0b8c8), [`9e486b6`](https://github.com/KennethanCeyer/up/commit/9e486b6))**: Split the compiler into modular `.up` files covering lexing, parsing, module loading, type checking, borrow checking, optimization, IR pruning, code generation, linting, documentation generation, package management, REPL, and LSP. Migrated the compiler itself to `camelCase` and zero-copy `readN` scanning, and added a 41-test compiler unit suite, end-to-end toolchain tests, and the production memory gate.
3. **Runtime and codegen maturation ([`0a5d53e`](https://github.com/KennethanCeyer/up/commit/0a5d53e), [`59a3888`](https://github.com/KennethanCeyer/up/commit/59a3888), [`7e0aaef`](https://github.com/KennethanCeyer/up/commit/7e0aaef), [`6a4ff49`](https://github.com/KennethanCeyer/up/commit/6a4ff49))**: Introduced the inline16 segmented slot table, lock-free M:N `upflow` scheduler, 10-category core built-ins, first-class `tcp`/`udp`/AEAD crypto networking, compile-time `@` annotations with `reflect`, and the built-in thread-safe `mock` module.
4. **Performance parity, 0-byte leak audit, and Go compiler retirement ([`45bea8c`](https://github.com/KennethanCeyer/up/commit/45bea8c), [`c5b0263`](https://github.com/KennethanCeyer/up/commit/c5b0263))**: Closed all remaining runtime performance gaps against the Go compiler, eliminated every remaining allocator leak across tests, benchmarks, and compiler execution, verified bit-for-bit 3-stage reproducibility, and removed the 72-file Go codebase.

Each milestone preserved backward compatibility with the test suite so regressions could be isolated immediately at the commit level.

## 0-Byte Memory Leak Audit

Memory safety was audited with [`tests/check_leaks.sh`](../../tests/check_leaks.sh) and [`tests/alloc_tracker.c`](../../tests/alloc_tracker.c) under `UP_LEAK_STRICT=1`, which intercepts `malloc`, `calloc`, `realloc`, and `free` and fails the run if any allocation remains live or any invalid free occurs at process exit.

### Verified Coverage

- **All 18 test suites ([`tests/`](../../tests/))**: Every test binary exited with `live_allocs=0`, `leaked_bytes=0`, and `bad_frees=0`.
- **All 6 benchmarks ([`benchmarks/`](../../benchmarks/README.md))**: Every benchmark workload, including recursive tree allocation ([`binary_trees`](../../benchmarks/binary_trees/up/main.up)) and 8,000-task concurrency ([`thread_scaling`](../../benchmarks/thread_scaling/up/main.up)), exited with `0` leaked bytes and `0` bad frees.
- **Self-hosted `up` compiler execution**: Running the instrumented compiler itself on `emit-llvm` (8,768 allocations) and `check` (17,209 allocations) exited with `live_allocs=0`, `leaked_bytes=0`, and `bad_frees=0`.

### Root Causes Resolved During the Audit

1. **Map overwrite double promotion ([`runtime/05_gmap.ll`](../../runtime/05_gmap.ll))**: `up_gmap_set` previously promoted incoming values before checking whether an existing key was being updated, stripping detached micro-region isolation for cyclic map values. Moving promotion to the new-insertion path restored exact micro-region reclamation on eviction.
2. **Same-region container demotion ([`runtime/01_core_runtime.ll`](../../runtime/01_core_runtime.ll))**: Fixed `up_demote_from_container` so objects sharing the same owner region as their container do not fall through into unique-slot demotion.
3. **Thread-local coroutine stack pool cleanup ([`runtime/12_side_coro.ll`](../../runtime/12_side_coro.ll), [`runtime/01_core_runtime.ll`](../../runtime/01_core_runtime.ll))**: Added `@up_side_stk_drain` and registered it on `@up_g_side_cleanup_fn` so every worker thread frees its pooled 64 KB `side` coroutine stacks on thread exit.
4. **Mock registry teardown ([`runtime/16_mock.ll`](../../runtime/16_mock.ll))**: Updated `@up_mock_reset_all` to free `@up_g_mock_entries` and zero its pointer and capacity.
5. **Fresh string list retention ([`src/codegen.up`](../../src/codegen.up))**: Restored the `strExprIsFresh` guard in `emitStrMarkShared` so freshly constructed strings stored into `list<str>` are freed immediately on `clear()` and `pop()`, and fixed `Map.set` IR emission to call `i64 @up_gmap_set` consistently.
6. **Concurrent build cache safety ([`src/compiler.up`](../../src/compiler.up))**: Isolated temporary `.ll` and `.tmp.o` build artifacts per process ID and committed them into the object cache with atomic renames.

Together, these fixes closed every observed retention and leak path across both compiled user programs and the compiler itself.

## Compiler and Toolchain Modules (`src/`)

The self-hosted compiler organizes its 20,617 lines into 19 focused modules with clear stage boundaries.

| Module | Lines | Responsibility |
| --- | ---: | --- |
| [`token.up`](../../src/token.up) | 179 | `TokKind` enum and token metadata |
| [`lexer.up`](../../src/lexer.up) | 895 | Zero-copy `readN` scanner (`enum`, `@` annotations, multi-line strings, `/* ... */`, hex/bin/oct literals) |
| [`ast.up`](../../src/ast.up) | 106 | Flat-arena `NodeKind` and AST node representation |
| [`parser.up`](../../src/parser.up) | 1,329 | [Recursive-descent](https://en.wikipedia.org/wiki/Recursive_descent_parser) and [Pratt parser](https://en.wikipedia.org/wiki/Operator-precedence_parser#Pratt_parsing) into the flat arena |
| [`loader.up`](../../src/loader.up) | 299 | Recursive local module resolver supporting dot-separated subpaths (`import Foo from dir.mod`) |
| [`diag.up`](../../src/diag.up) | 431 | Byte-span diagnostic formatter and deduplication |
| [`types.up`](../../src/types.up) | 1,577 | Static type checker (`Weak<T>`, `Span<T>`, `StrSpan`, `array[T\|N]`, `enum`, unions, `no`, `reflect`) |
| [`borrow.up`](../../src/borrow.up) | 2,774 | Static borrow, lifetime, `Sendable`, `take`, and `upflow` settlement checker |
| [`optimizer.up`](../../src/optimizer.up) | 536 | Scope-elision and direct-escape analysis pass |
| [`ir_prune.up`](../../src/ir_prune.up) | 565 | Demand-driven runtime IR pruner and selective module loader (`irLoadRuntimeFor`) |
| [`codegen.up`](../../src/codegen.up) | 9,110 | LLVM 18 IR generator with [TBAA](https://llvm.org/docs/LangRef.html#tbaa-metadata) metadata, `@up_deref_heap`, `roDerefCache`, M:N `upflow` thunks, and lock-free line coverage |
| [`compiler.up`](../../src/compiler.up) | 351 | Content-addressed split-IR build cache, atomic temp-object writes, and LLVM driver invocation |
| [`test_runner.up`](../../src/test_runner.up) | 298 | Parallel `up test` orchestrator with `--coverage` and `--cov-profile` reporting |
| [`linter.up`](../../src/linter.up) | 429 | Static style, `readN` loop, strong-cycle, and manual-`drop` checks (`up lint`) |
| [`docgen.up`](../../src/docgen.up) | 728 | Docstring parser and Markdown/JSON API generator (`up doc`) |
| [`pkgmgr.up`](../../src/pkgmgr.up) | 151 | Package manifest (`upkg.toml`) and dependency CLI (`up pkg`) |
| [`repl.up`](../../src/repl.up) | 128 | Persistent native LLVM 18 interactive session (`up repl`) |
| [`lsp.up`](../../src/lsp.up) | 525 | [JSON-RPC](https://en.wikipedia.org/wiki/JSON-RPC) [Language Server Protocol](https://microsoft.github.io/language-server-protocol/) implementation (`up lsp`) |
| [`main.up`](../../src/main.up) | 206 | Unified `up` CLI entrypoint |

The supporting runtime in [`runtime/`](../../runtime/) consists of 16 hand-written LLVM 18 IR modules ([`01_core_runtime.ll`](../../runtime/01_core_runtime.ll) through [`16_mock.ll`](../../runtime/16_mock.ll)) pruned per binary so executables link only the runtime functions they actually reach.

## 3-Stage Fixed-Point Verification

To guarantee that [`src/`](../../src/) reproduces itself bit for bit across consecutive self-hosted compilations, [`src/codegen.up`](../../src/codegen.up) emits deterministic `source_filename` headers independent of temporary file paths or process IDs. Run the 3-stage check as follows:

```bash
up build -O2 --no-cache -o /tmp/up1 src/main.up
/tmp/up1 emit-llvm -o /tmp/stage2.ll src/main.up
/tmp/up1 build -O2 --no-cache -o /tmp/up2 src/main.up
/tmp/up2 emit-llvm -o /tmp/stage3.ll src/main.up
/tmp/up2 build -O2 --no-cache -o /tmp/up3 src/main.up
sha256sum /tmp/stage2.ll /tmp/stage3.ll /tmp/up2 /tmp/up3
```

At commit [`c5b0263`](https://github.com/KennethanCeyer/up/commit/c5b0263), the verified SHA-256 digests matched identically across Stage 2 and Stage 3:

- `stage2.ll` and `stage3.ll`: `d0afa08a8836db9c7bf498ac31c5462b28e8c52f0a6f99ff60017b9b9a425a1e`
- `/tmp/up2` and `/tmp/up3`: `5eeb978e95b476d05a65658675ee7fabe49f4cbae851ecbbe2f2101122abb759`

Matching digests confirm that the compiler reaches a strict fixed point in both generated LLVM IR and final native machine code.

## Reproducing Full Verification

Run the complete test suite and strict allocator leak verification against the self-hosted binary:

```bash
up test --coverage tests/
bash tests/check_leaks.sh tests/*_test.up
```

This executes all 18 test files (140 test cases, including the 30-case production memory gate in [`tests/memory_gate_test.up`](../../tests/memory_gate_test.up), compiler module unit tests in [`tests/compiler_unit_test.up`](../../tests/compiler_unit_test.up), networking and crypto tests in [`tests/tcp_udp_crypto_test.up`](../../tests/tcp_udp_crypto_test.up), and end-to-end CLI toolchain tests in [`tests/toolchains_test.up`](../../tests/toolchains_test.up)) and confirms 0 leaked bytes across every suite.
