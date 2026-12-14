# Self-Hosting Architecture

`src/` contains the modular self-hosted `up` compiler and toolchain written entirely in `up`, backed by the 16 pure LLVM 18 IR runtime modules in `runtime/`.

## Compiler and Toolchain Modules (`src/`)

- `token.up`, `lexer.up`, `ast.up`, `parser.up`: `TokKind` and `NodeKind` enums, lexical scanner (`enum`, `@` annotations, multi-line strings, `/* ... */`, hex/bin/oct literals), and flat-arena parser.
- `loader.up`: recursive local module resolver supporting dot-separated subpaths (`import Foo from dir.mod`).
- `types.up`, `borrow.up`, `optimizer.up`, `diag.up`: static type checker (`Weak<T>`, `Span<T>` / `StrSpan`, fixed-length `array[T|N]`, `enum`), static borrow/lifetime/Sendable/flow checker, scope-elision / direct-escape optimizer, and byte-span diagnostics.
- `ir_prune.up`, `codegen.up`: demand-driven runtime IR pruner with selective module loading and LLVM 18 IR generator with TBAA metadata, last-use move transfer, M:N `upflow` thunks, and lock-free line coverage tables.
- `compiler.up`, `test_runner.up`, `linter.up`, `docgen.up`, `pkgmgr.up`, `repl.up`, `lsp.up`, `main.up`: content-addressed split-IR build cache, parallel `up test --coverage` runner, `up lint`, `up doc`, `up pkg`, `up repl`, and `up lsp`.

## Three-Stage Fixed-Point Verification

To confirm that `src/` reproduces itself bit for bit across consecutive self-hosted builds:

```bash
up build -O2 --no-cache -o /tmp/up1 src/main.up
/tmp/up1 emit-llvm -o /tmp/stage2.ll src/main.up
/tmp/up1 build -O2 --no-cache -o /tmp/up2 src/main.up
/tmp/up2 emit-llvm -o /tmp/stage3.ll src/main.up
/tmp/up2 build -O2 --no-cache -o /tmp/up3 src/main.up
sha256sum /tmp/stage2.ll /tmp/stage3.ll /tmp/up2 /tmp/up3
```

`stage2.ll` and `stage3.ll` produce identical SHA-256 digests, and `/tmp/up2` and `/tmp/up3` are bit-for-bit identical native binaries.

## Verification

Verify the compiler and runtime against the full test suite and strict 0-byte allocator leak tracker:

```bash
up test --coverage tests/
bash tests/check_leaks.sh tests/*_test.up
```

This runs all test suites (including the 30-case production memory gate in `tests/memory_gate_test.up`, compiler module unit tests in `tests/compiler_unit_test.up`, networking/crypto tests in `tests/tcp_udp_crypto_test.up`, and end-to-end CLI toolchain tests in `tests/toolchains_test.up`).
