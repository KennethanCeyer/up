# Built-In `-O0` Native Backend and Linker

When you run `up run` or `up build -O0`, `up` can compile programs directly into standalone executables in milliseconds without invoking LLVM or an external linker. Starting with `v0.3.0`, this built-in `-O0` native backend and in-process linker are written in `up` itself, lowering the type-checked and borrow-checked AST straight into x86-64 or ARM64 machine code and linking in memory without `libLLVM`, `lld`, `zig`, or `clang`.

## Quick Usage

By default (`UP_BACKEND=auto`), `up run` and `up build -O0` use the built-in native backend automatically when the source program fits the `-O0` native subset, and fall back transparently to the embedded LLVM 18 and LLD 18 backend for `-O1` through `-O3` or full-runtime features.

```bash
# Run with automatic -O0 native backend selection
up run examples/primitives/hello_world.up

# Force the built-in zero-dependency -O0 native backend
up build --backend native -o hello examples/primitives/hello_world.up

# Cross-emit standalone executables or relocatable objects without external linkers
up build --backend native --target aarch64-linux -o hello-arm64 examples/primitives/hello_world.up
up build --backend native --target aarch64-macos -o hello-mac examples/primitives/hello_world.up
up build --backend native --target x86_64-windows -o hello.exe examples/primitives/hello_world.up
up build --backend native -o hello.o examples/primitives/hello_world.up
```

Inspect active backends at any time with `up version --verbose`:

```text
up 0.5.17
backend: native-o0 (x86-64 + arm64 direct emitter & ELF/Mach-O/PE linker) + embedded (libLLVM 18 in-process + lld 18 in-process)
```

## Supported Targets and Output Formats

| Target | Architecture | Container Format | Runtime Interface |
| --- | --- | --- | --- |
| `x86_64-linux` | x86-64 | Static ELF64 (`ET_EXEC`) | Direct Linux syscalls (`write`, `exit_group`) |
| `aarch64-linux` | ARM64 | Static ELF64 (`ET_EXEC`) | Direct Linux syscalls (`write`, `exit_group`) |
| `aarch64-macos` | ARM64 (Apple Silicon) | Signed 64 bit Mach-O (`MH_EXECUTE`) | Darwin syscalls, `libSystem.B.dylib`, in-process SHA-256 `LC_CODE_SIGNATURE` |
| `x86_64-windows` | x86-64 | PE32+ console executable | `KERNEL32.dll` IAT (`GetStdHandle`, `WriteFile`, `ExitProcess`), ASLR-safe RIP-relative addressing |
| `*.o` | x86-64 / ARM64 | Relocatable ELF64 (`ET_REL`) | Standard `.text`, `.rodata`, `.symtab`, `.strtab`, and `.shstrtab` sections |

## Architecture

The native `-O0` pipeline lives in 5 compiler modules under `src/`:

| Module | Responsibility |
| --- | --- |
| [`src/native_ir.up`](../../src/native_ir.up) | Eligibility analyzer and AST lowering to compact stack-and-slot Native IR (`NbOp`, `NbFunc`, `NbProgram`) |
| [`src/native_obj.up`](../../src/native_obj.up) | Shared in-memory `NbObject`, relocation records (`NbRelocKind`), `.rodata` interning, and little/big-endian buffer helpers |
| [`src/native_x64.up`](../../src/native_x64.up) | Direct x86-64 machine-code emitter (integer ALU, SSE2 `f64`, RIP-relative strings, traps, and formatting helpers) |
| [`src/native_arm64.up`](../../src/native_arm64.up) | Direct AArch64 machine-code emitter (64 bit ALU, scalar FP, `ADRP` + `ADD` PC-relative addressing, and formatting helpers) |
| [`src/native_link.up`](../../src/native_link.up) | Multi-object merger, relocation resolver, ELF64 / 64 bit Mach-O / PE32+ linkers, and binary-safe SHA-256 ad-hoc signing |

## Measured `-O0` Speedup and Memory Reduction

Comparing cold `--no-cache` compilation and execution of a multi-function program with recursion, loops, floating-point `sqrt`, string checks, and assertions on Linux `x86_64`:

| Metric | Embedded LLVM `-O0` | Built-In Native `-O0` | Improvement |
| --- | ---: | ---: | ---: |
| Cold compile time | 265.23 ms | 25.67 ms | 10.3x faster |
| Compiler peak RSS | 70.1 MB | 5.0 MB | 92.8% lower |
| Output binary size | 33,968 B | 4,171 B | 87.7% smaller |
| Runtime peak RSS | 1,776 KB | 264 KB | 85.1% lower |

Programs that use classes, heap collections (`List`, `Map`, `Set`), lambdas, `upflow` threads, or C FFI automatically route to the embedded LLVM 18 and LLD 18 backend unless `--backend native` is forced explicitly.
