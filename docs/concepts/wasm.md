# WebAssembly (`wasm32`) Target

`up` compiles `.up` source files directly to 32 bit [WebAssembly](https://webassembly.org/) (`.wasm`) through LLVM 18 with SIMD128, bulk-memory, and demand-pruned runtime lowering. Both **WASI** (`wasm32-wasi`) for server/edge/CLI runtimes and **zero-import freestanding** (`wasm32-freestanding`) for browser and embedded hosts work with no extra runtime setup.

## Quick Start

### WASI Executable (`wasm32-wasi`)

Compile a standard `main()` program to a standalone WASI binary that runs under Node.js WASI, Wasmtime, or edge runtimes:

```bash
# Build a standalone WASI module (default output: <stem>.wasm)
up build --target wasm32-wasi -O3 app.up
up build --target wasi -O3 app.up -o app.wasm

# Inspect lowered wasm32 LLVM 18 IR
up emit-llvm --target wasm32-wasi app.up
```

Run on any WASI Preview 1 runtime (Node.js `node:wasi`, Wasmtime, WasmEdge, Wasmer, Deno):

```javascript
import fs from "node:fs";
import { WASI } from "node:wasi";

const wasi = new WASI({
    version: "preview1",
    args: ["app.wasm", "hello"],
    env: process.env,
    preopens: { "/sandbox": "./sandbox" },
});
const mod = await WebAssembly.compile(fs.readFileSync("app.wasm"));
const inst = await WebAssembly.instantiate(mod, wasi.getImportObject());
wasi.start(inst);
```

### Zero-Import Browser Reactor (`wasm32` / `wasm32-freestanding`)

Mark exported functions with `@wasm.export` (or omit annotations to auto-export all top-level functions in the entry file):

```up
@wasm.export
func add(a: int, b: int) -> int {
    return a + b
}

@wasm.export
func fib(n: int) -> int {
    if n <= 1 { return n }
    a = 0
    b = 1
    for i in range(2, n + 1) {
        c = a + b
        a = b
        b = c
    }
    return b
}
```

Compile with `--target wasm32` (or `--target wasm32-freestanding` / `--target wasm32-unknown-unknown`):

```bash
up build --target wasm32 -Os math_mod.up -o math_mod.wasm
```

Instantiate directly in a browser or JavaScript runtime with **zero imports**:

```javascript
const { instance } = await WebAssembly.instantiateStreaming(fetch("math_mod.wasm"), {});
console.log(instance.exports.add(19n, 23n)); // 42n
console.log(instance.exports.fib(30n));      // 832040n
```

Freestanding builds also export `up_wasm_alloc(bytes: i32) -> i32` and `up_wasm_free(ptr: i32)` for host-side buffer exchange.

## Target Aliases and Build Options

| Flag / Alias | Normalized Target | Runtime Mode |
| --- | --- | --- |
| `--target wasm32-wasi`, `--target wasm32-wasip1`, `--target wasi` | `wasm32-wasi` | Full WASI Preview 1 (`wasi-libc`, stdio, args, env, clock, random, preopened filesystem) |
| `--target wasm32`, `--target wasm32-freestanding`, `--target wasm32-unknown-unknown` | `wasm32-freestanding` | Zero-import browser/embedded reactor with built-in bump + 13 bucket free-list allocator |

Optimization and tuning options:
- `-O0`, `-O2`, `-O3`, `-Os`, `-Oz`: selects LLVM 18 optimization level. Non-`-O0` builds automatically enable `-msimd128 -mbulk-memory -mmutable-globals -msign-ext -mnontrapping-fptoint`.
- `UP_WASM_STACK_SIZE`: overrides the default 32 KiB (`32768`) linear stack size when compiling deeply recursive modules.

## Complete Language & Runtime Support

`up`'s WASM backend supports the full language rather than a restricted subset:

| Feature | WASM Implementation |
| --- | --- |
| Primitives, fixed-width numerics, strings, `StrBuf`, `StrSpan` | Native 32 bit pointers with zero-overhead `alwaysinline` `i64 <-> i32` `size_t` bridges and bulk-memory `memcpy`/`memset` |
| Classes, inheritance, `deinit`, `as` / `as?` / `is`, narrowing | Full generational handle runtime with deterministic LIFO `deinit` and runtime type-parent checks |
| Pure value-graph classes (`no deinit`, non-escaping) | Statically verified **scoped bump arena** with compact 32 bit pointer fields, direct deref, O(1) bulk scope teardown, and slab recycling |
| `List`, `Array`, `Map`, `Set`, `Tuple`, `Record` | Full support with bounds-checked and versioned zero-check loops |
| Generics, closures, receivers, pipelines, `upquery`, `enum`, `match` | Identical IR lowering as native targets |
| Structured exceptions (`try` / `catch` / `finally` / `throw`) | Zero-dependency MVP WASM cooperative unwinding (runs on all WASM engines with zero overhead on non-throwing programs) |
| Concurrency (`up` / `down`, `upflow`, `side` coroutines) | Single-threaded cooperative `upflow` execution and portable yield-buffered `side` coroutines (no x86-64 assembly or POSIX threads required) |
| Standard library (`json`, `regex`, `crypto`, `time`, `file`, `os`, `math`) | WASI `clock_time_get`, `random_get`, `memory.size`, Linux-to-WASI `open()` flag translation, WASI `stat` & `dirent` offsets, `os.platform() == "wasm32"` |
| Memory safety & leak verification | Deterministic scope cleanup with 0 byte leak verification (`UP_LEAK_STRICT=1`) |

## Architecture & Performance Optimizations

1. **Demand-driven IR pruning (`src/wasm_lower.up`)**: Only referenced runtime compatibility helpers and WASI imports are linked into the final `.wasm`, keeping release binaries around 35 to 43 KiB (smaller than equivalent Rust WASI binaries and ~55x smaller than Go WASI binaries).
2. **Compact linear memory layout**: Runtime slot pages shrink to 4 KiB (128 slots), stdout buffer shrinks to 2 KiB, and default stack is 32 KiB, allowing compute workloads to fit in just **2 WASM pages (128 KiB)**.
3. **Scoped bump arena for value-graph classes**: Statically verified classes without `deinit`, inheritance, `Weak<T>`, or cross-scope escape allocate in adaptive 4 KiB -> 64 KiB slabs with 2 instruction bump allocation, compact 4 byte `ptr` fields on `wasm32`, direct pointer dereference, and O(1) bulk scope reset with slab reuse.
4. **32 bit loop & leaf specialization + per-field TBAA**: Fast versioned loops use native 32 bit WASM induction variables, per-field TBAA metadata enables register promotion across struct updates, and quadratic `int -> float` pure leaf kernels specialize to native `i32` + `f64.convert_i32_s`.

## WebAssembly Benchmark Comparison (`up` vs C, Rust, Go)

Measured on Node.js v24 (V8 TurboFan WASI) with identical algorithms, byte-for-byte verified stdout, 1 warmup run, and median of 5 runs via `up run benchmarks/wasm_run.up`:

- `up`: `up build --target wasm32-wasi -O3 --no-cache`
- `c`: `zig cc -target wasm32-wasi -O3 -msimd128 -mbulk-memory -fno-math-errno -Wl,-z,stack-size=32768 -Wl,--gc-sections -Wl,--strip-all`
- `rust`: `rustc --target wasm32-wasip1 -C opt-level=3 -C lto=fat -C target-feature=+simd128,+bulk-memory -C strip=symbols`
- `go`: `GOOS=wasip1 GOARCH=wasm go build -ldflags="-s -w"`

| Benchmark | `up` Time / Mem / Size | `c` Time / Mem / Size | `rust` Time / Mem / Size | `go` Time / Mem / Size |
| --- | --- | --- | --- | --- |
| `binary_trees` | **126.1 ms** / **2.1 MiB (33p)** / 35.2 KiB | 546.4 ms / 4.1 MiB (65p) / 26.8 KiB | 366.8 ms / 5.1 MiB (81p) / 39.6 KiB | 6383.5 ms / 20.0 MiB (320p) / 2338.7 KiB |
| `fannkuch_redux` | 334.2 ms / **128 KiB (2p)** / 42.8 KiB | 315.3 ms / 64 KiB (1p) / 23.6 KiB | 300.6 ms / 1088 KiB (17p) / 41.1 KiB | 1317.6 ms / 8192 KiB (128p) / 2337.6 KiB |
| `spectral_norm` | 533.4 ms / **128 KiB (2p)** / 40.2 KiB | 500.5 ms / 128 KiB (2p) / 26.3 KiB | 430.4 ms / 1088 KiB (17p) / 62.1 KiB | 951.7 ms / 8192 KiB (128p) / 2337.0 KiB |
| `nbody` | 1378.3 ms / **128 KiB (2p)** / 40.9 KiB | 1084.5 ms / 64 KiB (1p) / 23.9 KiB | 921.6 ms / 1088 KiB (17p) / 63.2 KiB | 1653.9 ms / 8192 KiB (128p) / 2338.0 KiB |

Across the 4 benchmark geometric mean, `up` achieves **1.32x faster execution than C**, **1.09x faster execution than Rust**, and **4.54x faster execution than Go**, while using **6.2x less peak linear memory than Rust** and **39.9x less peak linear memory than Go**.
