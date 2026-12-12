# Self-Hosting Bootstrap

`src_up/` contains the modular self-hosted `up` compiler and toolchain written in `up`, backed by the 12 pure LLVM 18 IR runtime modules in `runtime/`.

## Compiler and Toolchain Modules (`src_up/`)

- `token.up`, `lexer.up`, `ast.up`, `parser.up`: `TokKind` and `NodeKind` enums, lexical scanner (`enum`, multi-line strings, `/* ... */`, hex/bin/oct literals), and flat-arena parser.
- `loader.up`: recursive local module resolver supporting dot-separated subpaths (`import Foo from dir.mod`).
- `types.up`, `optimizer.up`: static type checker (`Weak<T>`, `Span<T>` / `StrSpan`, fixed-length `array[T|N]`, `enum`) and scope-elision / direct-escape optimizer.
- `ir_prune.up`, `codegen.up`: zero-copy `readN` runtime IR pruner and LLVM 18 IR generator with TBAA metadata, last-use move transfer, M:N `upflow` thunks, and lock-free line coverage tables.
- `compiler.up`, `test_runner.up`, `linter.up`, `pkgmgr.up`, `repl.up`, `lsp.up`, `main.up`: content-addressed build cache, parallel `up test --coverage` runner, `up lint`, `up pkg`, `up repl`, and `up lsp`.

## Three-Stage Fixed-Point Verification

To confirm that `src_up/` reproduces itself bit for bit without depending on the Go reference compiler:

```bash
go build -o /tmp/up0 .
/tmp/up0 build -O2 -o /tmp/up1 src_up/main.up
/tmp/up1 emit-llvm -o /tmp/stage2.ll src_up/main.up
/tmp/up1 build -O2 --no-cache -o /tmp/up2 src_up/main.up
/tmp/up2 emit-llvm -o /tmp/stage3.ll src_up/main.up
/tmp/up2 build -O2 --no-cache -o /tmp/up3 src_up/main.up
sha256sum /tmp/stage2.ll /tmp/stage3.ll /tmp/up2 /tmp/up3
```

`stage2.ll` and `stage3.ll` produce identical SHA-256 digests, and `/tmp/up2` and `/tmp/up3` are bit-for-bit identical native binaries.

## Verification and Current Status

The Go reference driver in `src/` is currently kept alongside `src_up/` for side-by-side review and regression comparison while self-hosted parity is verified against the full test suite (`./up test --coverage tests/`, including the 25-case production memory gate in `tests/memory_gate_test.up`, compiler module unit tests in `tests/compiler_unit_test.up`, and end-to-end CLI toolchain tests in `tests/toolchains_test.up`).
