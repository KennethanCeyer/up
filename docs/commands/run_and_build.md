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

### Incremental Module Builds & ThinLTO (`--lto=thin` / `--no-cache`)

`up` caches per-module token streams, exported interface signature hashes (`v04_mods/*.upmod` & `v04_graphs/*.upgraph`), and content-addressed `.o` compilation units automatically on every build. Editing a function body inside 1 source file skips re-lexing unchanged modules and recompiles only the single affected unit in parallel before linking.

For `-O2`/`-O3` release builds, enable cross-module **ThinLTO** with `--lto=thin` (or `--thinlto`, `UP_LTO=thin`):

```bash
UP_CACHE_STATS=1 up build -O2 -o app main.up         # inspect module & object unit cache hits
up build -O2 --lto=thin -o app-lto main.up            # cross-module ThinLTO release build
up build -O3 --lto=off -o app-fast main.up            # disable ThinLTO explicitly
up build --no-cache -O2 -o app-clean main.up          # bypass all module and object caches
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

## Embedded LLVM 18 / LLD 18 Backend & Driver Selection

Starting with `v0.2.0`, `up` compiles LLVM 18 IR directly to native object files in-process via `libLLVM` (`LLVMParseIRInContext`, `LLVMRunPasses`, `LLVMTargetMachineEmitToFile`) and links executables and libraries via in-process `lld` (`ELF`, `Mach-O`, `COFF`, and `WebAssembly`) with bundled minimal CRT/sysroot stubs. No separate `zig` or `clang-18` installation is required for native `-O0`/`-O2`/`-O3` builds or cross-linking to Linux (`x86_64`/`aarch64`, glibc & musl), macOS, iOS, Windows, and freestanding `wasm32`.

Inspect the active backend at any time:

```bash
up version --verbose
```

Control backend selection via environment variables when needed:

```bash
UP_BACKEND=embedded up build -O3 main.up          # require embedded in-process LLVM + LLD
UP_BACKEND=driver up build -O3 main.up            # force external system driver (clang-18 / clang / cc)
UP_LLVM_DRIVER=clang-18 up build -O3 main.up      # use a specific external Clang 18 driver
UP_LLVM_LIB=/path/to/libup_llvm.so up build main.up
```

Work toward a built-in native `-O0` backend and self-hosted `.up` runtime migration is tracked in the [Roadmap](../../README.md#roadmap).
