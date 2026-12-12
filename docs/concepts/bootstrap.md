# Self-Hosting Bootstrap

`selfhost/upc.up` is a self-hosting `up` compiler written in `up`. It lexes, parses into a flat arena AST, emits pure LLVM 18 IR with a self-contained runtime, caches compiled outputs by content hash, and runs multi-file test suites concurrently with `up` and `down`.

## Compiler Pipeline

The self-hosted binary implements five subcommands:

- `upc check <file.up>` parses the file and reports class, function, and `test` counts.
- `upc emit-llvm <file.up> [-o out.ll]` emits LLVM 18 IR directly without invoking external tools.
- `upc build [-O0|-O2|-O3] [-o out] <file.up>` compiles to a native executable using the content-addressed cache under `/tmp/upc-selfhost-cache/`.
- `upc run [-O0|-O2|-O3] <file.up>` builds with cache reuse and runs the resulting binary.
- `upc test <file1.up> [file2.up]` compiles and runs test files in parallel via `up` and `down`.

## Three-Stage Fixed-Point Verification

To confirm that the compiler reproduces itself without depending on the Go bootstrap driver, build through three stages and compare the generated LLVM 18 IR:

```bash
go build -o up .
./up build -O2 -o upc1 selfhost/upc.up
./upc1 emit-llvm selfhost/upc.up -o stage2.ll
./upc1 build -O2 -o upc2 selfhost/upc.up
./upc2 emit-llvm selfhost/upc.up -o stage3.ll
./upc2 build -O2 -o upc3 selfhost/upc.up
sha256sum stage2.ll stage3.ll
```

`stage2.ll` and `stage3.ll` match bit for bit, and a subsequent stage built from `upc3` produces an identical native binary. The automated Go test `TestSelfHostThreeStageBootstrap` in `src/compiler/selfhost_bootstrap_test.go` verifies this three-stage loop and executes a parallel `upc3 test` run on every full test pass.

## Scope and Current Boundaries

`selfhost/upc.up` targets the core subset required to compile itself and run standard test files: classes, methods, `list<T>`, `Map<K, V>`, `StrBuf`, `up` / `down` flows, `file`, `os`, `process`, `crypto`, `assert`, and `test` blocks. Full language features such as `upquery`, `io_uring`, `Frozen<T>`, `side`, `REPL`, and `LSP` continue to live in the Go reference driver while self-hosting coverage expands incrementally on the `feat/self-host-bootstrap` branch.
