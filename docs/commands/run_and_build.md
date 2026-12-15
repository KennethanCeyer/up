# Run and Build Commands

`up` compiles source files directly to native executables through LLVM 18 IR.

## `up run`

Compiles a `.up` file to a temporary native binary and executes it with stdin, stdout, and stderr attached directly to your terminal:

```bash
up run examples/primitives/hello_world.up
up run -O3 examples/benchmarks/nbody.up
up examples/primitives/hello_world.up       # shorthand for `up run`
```

Optimization levels:
- `-O0`: fastest compile time for quick edits.
- `-O2`: default balanced optimization.
- `-O3`: aggressive [LLVM](https://llvm.org/) optimization, inlining, and [SIMD](https://en.wikipedia.org/wiki/Single_instruction,_multiple_data) [auto-vectorization](https://en.wikipedia.org/wiki/Automatic_vectorization).

## `up --script`

Executes a `.up` source file directly on the decoupled [`upx`](https://github.com/KennethanCeyer/upx) Bytecode VM and JIT engine with no LLVM compilation step. Use `up --script` (or the shorthand `up script`) for fast iteration, shell automation, and capability-sandboxed execution on the exact same `.up` files you compile with `up build`:

```bash
up --script examples/primitives/hello_world.up
up script examples/primitives/hello_world.up
up --script task.up --sandbox --max-steps 500000
up --script repl
```

Dispatch rules:
- When the first argument ends in `.up`, `.upx`, or `.us`, `up --script` automatically runs `upx run <file> [extra args...]`.
- Any other first argument is forwarded verbatim to `upx <subcmd...>`.
- Requires the `upx` binary on `PATH` ([upx installation guide](https://upx.uplang.dev/install)).

## `up build`

Compiles a `.up` file into a standalone native binary:

```bash
up build examples/benchmarks/nbody.up
up build -O3 -o nbody examples/benchmarks/nbody.up
```

### Debug Symbol Builds (`-g` / `--debug`)

Pass `-g` (or `--debug`) to `up build` to emit an unstripped native executable with `-rdynamic` symbols for external debuggers and profilers (`gdb`, `lldb`, Linux `perf`). When no explicit `-O*` flag is passed alongside `-g`, the compiler defaults to `-O0` so function frames stay uninlined and easy to inspect:

```bash
up build -g -o app main.up
up build -g -O2 -o app-opt main.up
```

For source-level interactive breakpoints, stepping, lexical scope memory inspection, and exact call-tree tracing, use [Interactive Debugger (`udb`)](./debug.md) and [Exact Tracing (`up trace`)](./trace.md).

### Incremental Caching (`--incremental` / `-i`)

Splits compilation into per-function and per-class LLVM units backed by a content-addressed `.o` cache. Only modified units are recompiled in parallel before linking:

```bash
up build --incremental -O2 -o app main.up
```

### Cross-Compilation (`--target`) and Shared Libraries (`--shared`)

Compiles to another architecture, OS, Android NDK target, or WebAssembly runtime using an [LLVM target triple](https://llvm.org/docs/LangRef.html#target-triple). Pass `--shared` to emit a position-independent shared library (`.so`) instead of a standalone executable:

```bash
up build --target aarch64-linux-gnu -O2 -o app-arm64 main.up
up build --target aarch64-linux-android -O2 -o app-android main.up
up build --shared --target aarch64-linux-android -O2 -o libupapp.so app.up
up build --shared --target x86_64-linux-android24 -O2 -o libupapp.so app.up
up build --target wasm32-wasi -O3 app.up                   # WASI executable (outputs app.wasm)
up build --target wasm32 -Os -o lib.wasm browser_mod.up    # Zero-import browser WASM reactor
up emit-llvm --target wasm32-wasi app.up                   # Inspect lowered wasm32 LLVM 18 IR
```

For Android targets, `up` automatically discovers the Android NDK LLVM 18 clang toolchain via `ANDROID_NDK_HOME`, `ANDROID_NDK_ROOT`, `ANDROID_SDK_ROOT`, `ANDROID_HOME`, `~/.local/opt/android-sdk/ndk/*`, or `~/Android/Sdk/ndk/*`, links against Bionic (`-lm -llog`, plus `-landroid` with `--shared`), and attaches `runtime/android_compat.ll` (and `runtime/android_jni.ll` for `--shared` JNI libraries).

See [Android Target](../concepts/android.md) and [WebAssembly (`wasm32`) Target](../concepts/wasm.md) for platform-specific setup, JNI UI apps, and packaging scripts.

## `up check`

Runs lexing, parsing, module resolution, and static type checking without generating machine code. Prints inferred types for all top-level functions and classes:

```bash
up check examples/classes/generics.up
```

## `up emit-llvm`

Prints the generated LLVM 18 IR to stdout for inspecting optimizations, SIMD vectorization, or calling conventions:

```bash
up emit-llvm examples/benchmarks/spectral_norm.up
```

## Selecting the LLVM Driver

`up` compiles `.up` source files into LLVM 18 IR (`.ll`) and invokes an external LLVM 18 driver for machine-code lowering, optimization, linking, and cross-target C library sysroots. By default `up` invokes [`zig cc`](https://github.com/ziglang/zig) because a single Zig 0.13+ archive bundles [Clang 18](https://clang.llvm.org/), [LLD](https://lld.llvm.org/), and Linux/Windows/macOS cross-compilation sysroots without requiring a full system LLVM or MinGW installation.

Set `UP_LLVM_DRIVER` to use another Clang 18 toolchain instead:

```bash
UP_LLVM_DRIVER=clang-18 up build -O3 main.up
```

Work toward removing this external driver requirement through an embedded LLVM/LLD backend and a built-in native `-O0` backend is tracked in the [Roadmap](../../README.md#roadmap).
