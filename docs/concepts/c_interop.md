# C Interoperability (`import c`)

`up` provides direct C ABI interoperability through the `c` standard library module and three built-in annotations: `@c.extern`, `@c.struct`, and `@c.callback`. Together they let `up` programs call C libraries, bind platform APIs such as Win32, GTK3, Cairo, POSIX PTYs, and JavaScriptCore, and pass native C-ABI function pointers back to C without writing C wrapper files or separate shared libraries.

Because `up` compiles directly to LLVM 18 IR, every `@c.extern` declaration, `@c.struct` layout, and `@c.callback` wrapper lowers straight to native machine instructions and platform calling conventions.

## Design Overview

The C interop layer follows the same ownership and minimalism rules as the rest of `up`:

- **Declarative annotations under `@c.*`:** External functions (`@c.extern`), C-compatible memory layouts (`@c.struct`), and C-callable callbacks (`@c.callback`) reuse the language's `@` annotation syntax instead of introducing separate foreign-block keywords.
- **Scope-managed raw buffers (`CMem`):** `c.alloc(n)` and `c.utf16(s)` return a `CMem` handle tied to the current lexical scope. Exiting the scope frees the underlying allocation automatically, preventing memory leaks in FFI glue code.
- **Lazy dynamic symbol loading with fallbacks:** `@c.extern(lib = "...")` resolves shared libraries and symbols on first call and caches the function pointer in an atomic slot, avoiding compile-time header coupling and supporting `|`-separated fallback chains across Linux distributions and Windows DLLs.
- **Zero-overhead static calls:** Omitting `lib` on `@c.extern` emits a direct LLVM `call` to the linked C symbol with no indirection.

## 1. Calling External C Functions (`@c.extern`)

Attach `@c.extern` to a bodyless `func` declaration to bind an external C symbol.

### Static Linkage

When `lib` is omitted, the compiler emits a direct external declaration for the linker (`libc`, `libm`, or any library linked into the binary):

```up
import c

@c.extern
func abs(x: int32) -> int32

@c.extern(sym = "strlen")
func cStrlen(s: str) -> int64

@c.extern(sym = "snprintf", variadic = true)
func cSnprintfPair(buf: Ptr, size: int64, fmt: str, label: str, count: int32) -> int32
```

Use `sym = "..."` when the `up` function name differs from the C symbol name (for example, to preserve `up`'s `camelCase` naming convention while binding a `snake_case` or `PascalCase` C API).

### Lazy Dynamic Libraries and Fallback Chains

Pass `lib = "..."` to load a shared library dynamically on first call. Separate candidate library names with `|` so a single declaration works across versioned SONAMEs or operating systems:

```up
import c

@c.extern(lib = "libm.so.6|libm.so|msvcrt.dll", sym = "sqrt")
func cSqrt(x: float64) -> float64

@c.extern(lib = "libgtk-3.so.0|libgtk-3.so", sym = "gtk_init_check")
func gtkInitCheck(argc: Ptr, argv: Ptr) -> int32

@c.extern(lib = "user32.dll", sym = "GetSystemMetrics")
func getSystemMetrics(index: int32) -> int32
```

The runtime opens each library at most once, caches resolved function pointers safely across threads, and traps with a clear diagnostic if a required symbol cannot be found. Before calling an optional library, check availability with `c.hasLib("libgtk-3.so.0|libgtk-3.so")` or `c.hasSym("libm.so.6", "sqrt")`.

### Variadic C Functions

Pass `variadic = true` on `@c.extern` to bind C variadic functions such as `snprintf`, `ioctl`, or `fcntl` with explicit, type-checked parameter signatures matching each call pattern:

```up
import c

@c.extern(sym = "snprintf", variadic = true)
func cSnprintfPair(buf: Ptr, size: int64, fmt: str, label: str, count: int32) -> int32

func formatPair(label: str, count: int32) -> str {
    buf = c.alloc(64)
    cSnprintfPair(buf.ptr(), 64, "%s=%d", label, count)
    return buf.readStr()
}
```

### Type Marshaling Rules

Parameters and return types in `@c.extern` and `@c.callback` follow standard C ABI mappings:

| `up` Type | C / LLVM ABI Type | Notes |
| --- | --- | --- |
| `int8`, `uint8`, `byte` | `int8_t`, `uint8_t` (`i8`) | Exact 8-bit integer |
| `int16`, `uint16` | `int16_t`, `uint16_t` (`i16`) | Exact 16-bit integer |
| `int32`, `uint32` | `int32_t`, `uint32_t` (`i32`) | Exact 32-bit integer |
| `int64`, `uint64`, `int` | `int64_t`, `uint64_t` (`i64`) | 64-bit integer |
| `float32` | `float` (`float`) | IEEE 754 single precision |
| `float64`, `float` | `double` (`double`) | IEEE 754 double precision |
| `bool` | `i1` / `int32` | Zero-extended to integer where C expects `int` |
| `Ptr` | `void*` (`ptr`) | Raw untyped address (non-owning) |
| `str` (parameter) | `const char*` (`ptr`) | Passes the NUL-terminated UTF-8 data pointer directly |
| `str` (return) | `const char*` -> `str` | Copies the returned C string into a scope-owned `up` `str` (`""` if `NULL`) |

## 2. Raw Pointers (`Ptr`) and Scope-Managed Buffers (`CMem`)

Two types separate non-owning addresses from owned allocations:

- **`Ptr`**: A raw 64-bit pointer value. `Ptr` is copyable, sendable across threads, and never freed automatically. Construct pointers with `c.null()`, `c.ptr(addr)`, `c.fnPtr(callback)`, `mem.ptr()`, `bytes.ptr()`, or `structVal.cPtr()`.
- **`CMem`**: A scope-owned heap buffer returned by `c.alloc(size)` (zero-initialized) or `c.utf16(s)` (NUL-terminated UTF-16LE). Exiting the enclosing lexical scope frees the buffer automatically with zero leaked bytes.

### Pointer and Buffer Operations

Both `Ptr` and `CMem` support typed reads, typed writes, pointer arithmetic, and UTF-8 / UTF-16 string conversion:

```up
import c

func inspectBuffer() -> (int32, str) {
    buf = c.alloc(64)
    buf.writeI32(0, 42)
    buf.writeF64(8, 3.5)

    p = buf.ptr().offset(16)
    p.writeU8(0, 117) # 'u'
    p.writeU8(1, 112) # 'p'
    p.writeU8(2, 0)

    n = buf.readI32(0)
    s = p.readStr()
    return n, s
}
```

Key methods on `Ptr` (and forwarded directly on `CMem`):

| Method | Signature | Description |
| --- | --- | --- |
| `isNull()` | `() -> bool` | Returns `true` when the address is `0` |
| `addr()` | `() -> int` | Converts the pointer address to a 64-bit integer |
| `offset(bytes)` | `(int) -> Ptr` | Returns a pointer shifted by `bytes` |
| `readI8` / `readU8` / `readI16` / `readU16` / `readI32` / `readU32` / `readI64` | `(off: int) -> int` | Reads a fixed-width integer at byte offset `off` |
| `readF32` / `readF64` | `(off: int) -> float` | Reads a 32-bit or 64-bit floating-point value at `off` |
| `readPtr(off)` | `(int) -> Ptr` | Reads a pointer-sized field at `off` |
| `readStr()` / `readStrN(n)` | `() -> str` / `(int) -> str` | Copies a NUL-terminated or length-bounded UTF-8 string into the current scope |
| `readUtf16()` / `readUtf16N(units)` | `() -> str` / `(int) -> str` | Decodes UTF-16LE (including surrogate pairs) into a scope-owned UTF-8 `str` |
| `writeI8` .. `writeI64`, `writeF32`, `writeF64`, `writePtr` | `(off: int, val)` | Writes a typed scalar at byte offset `off` |
| `writeUtf16(s, maxUnits)` | `(str, int) -> int` | Encodes UTF-8 `s` to NUL-terminated UTF-16LE |
| `copyFrom(src, len)` | `(Ptr, int)` | Copies `len` bytes from `src` (`memmove`-safe) |
| `fill(byteVal, len)` | `(int, int)` | Fills `len` bytes with `byteVal` (`memset`) |

For long-lived allocations that outlive a lexical scope or must be shared across OS threads, use explicit raw heap helpers: `c.malloc(size)`, `c.calloc(count, elemSize)`, `c.realloc(p, newSize)`, and `c.free(p)`. To pass a zero-copy pointer into an existing `Bytes` buffer, call `buf.ptr()`.

### UTF-16 Strings for Windows APIs

Windows wide-character APIs (`*W` functions) expect UTF-16LE pointers. `c.utf16(s)` encodes any UTF-8 string, including multibyte characters and emoji surrogate pairs, into a scope-managed `CMem`:

```up
import c

@c.extern(lib = "kernel32.dll", sym = "GetFileAttributesW")
func getFileAttributesW(filePath: Ptr) -> uint32

func winPathExists(p: str) -> bool {
    w = c.utf16(p)
    return getFileAttributesW(w.ptr()) != 4294967295
}
```

## 3. C-Compatible Structs (`@c.struct`)

Annotate a `class` with `@c.struct` to give it standard C struct layout, field alignment, and padding. Add `packed = true` for 1-byte packed binary headers and protocol frames.

```up
import c

@c.struct
class WinRect {
    left: int32
    top: int32
    right: int32
    bottom: int32
}

@c.struct(packed = true)
class PackedHeader {
    magic: uint8
    flags: uint16
    length: uint32
}

@c.struct
class WindowInfo {
    bounds: WinRect
    titleBuf: array[uint8|32]
    visible: int32
}
```

### Layout Inspection and Interop Helpers

The compiler computes exact C ABI sizes, alignments, and byte offsets at compile time:

- `c.sizeOf<T>() -> int`: Total size of `@c.struct` type `T` in bytes (including trailing alignment padding).
- `c.alignOf<T>() -> int`: Alignment requirement of `T` in bytes.
- `c.offsetOf<T>("fieldName") -> int`: Exact byte offset of a field within `T`.
- `c.fieldPtr(basePtr, T, "fieldName") -> Ptr`: Pointer to a field inside raw memory.
- `val.cPtr() -> Ptr`: Direct pointer to the in-place C layout of an `up` `@c.struct` instance (for passing `&rect` to a C function).
- `c.load<T>(ptr) -> T`: Copies a `@c.struct` value from raw C memory into a scope-managed `up` instance.
- `c.store(ptr, val)`: Copies an `up` `@c.struct` instance into raw C memory.

Passing a `@c.struct` directly to a Win32 API looks like normal `up` code:

```up
import c

@c.struct
class WinRect {
    left: int32
    top: int32
    right: int32
    bottom: int32
}

@c.extern(lib = "user32.dll", sym = "GetWindowRect")
func getWindowRect(hwnd: Ptr, rectOut: Ptr) -> int32

func windowSize(hwnd: Ptr) -> (int, int) {
    rc = WinRect()
    getWindowRect(hwnd, rc.cPtr())
    return int(rc.right - rc.left), int(rc.bottom - rc.top)
}
```

Attempting to use `c.sizeOf<T>()`, `c.alignOf<T>()`, `c.offsetOf<T>(...)`, `c.load<T>(...)`, or `.cPtr()` on a regular class without `@c.struct` fails at compile time with `E_C_STRUCT_REQUIRED`.

## 4. C-Callable Callbacks (`@c.callback`)

Many C libraries accept function pointers for comparators (`qsort`), window procedures (`WndProc`), GTK signal handlers (`g_signal_connect`), or OS thread entry points. Annotate a top-level `func` with `@c.callback` and pass `c.fnPtr(fn)` to C:

```up
import c

@c.extern
func qsort(base: Ptr, nmemb: int64, size: int64, cmp: Ptr) -> nil

@c.callback
func compareI32(a: Ptr, b: Ptr) -> int32 {
    va = a.readI32(0)
    vb = b.readI32(0)
    if va < vb { return -1 }
    if va > vb { return 1 }
    return 0
}

func sortFive() -> list<int> {
    buf = c.alloc(20)
    buf.writeI32(0, 40)
    buf.writeI32(4, 10)
    buf.writeI32(8, 50)
    buf.writeI32(12, 20)
    buf.writeI32(16, 30)

    qsort(buf.ptr(), 5, 4, c.fnPtr(compareI32))

    out = list<int>()
    for i in range(5) {
        out.push(buf.readI32(i * 4))
    }
    return out
}
```

Passing a function without `@c.callback` to `c.fnPtr(...)` is rejected at compile time with `E_C_CALLBACK_REQUIRED`.

### Passing `up` Objects Through `void* userData`

When a C callback runs on the same thread that created an `up` object (such as a GTK3 or Win32 main event loop), you can convert the object handle to a `Ptr` and restore it inside the callback:

```up
userPtr = c.handleOf(appState)
# inside @c.callback running on the same thread:
state = c.fromHandle<AppState>(userPtr)
```

For process-wide state needed inside callbacks that do not accept a `userData` pointer (such as a Win32 `WndProc` before `WM_CREATE`), use the runtime's 256 atomic global slots:

- `c.setGlobal(slot: int, val: Ptr)`
- `c.getGlobal(slot: int) -> Ptr`

### OS Threads and Thread-Local Handle Safety

`up`'s managed heap handles use thread-local storage for lock-free scope allocation. Never dereference a managed `up` handle (`class`, `list`, `Map`, `str`) on a different OS thread than the one that allocated it.

When spawning a background OS thread with `c.spawnThread(c.fnPtr(entry), argPtr)` and joining it with `c.joinThread(tid)`:

1. Allocate shared cross-thread state with `c.calloc(...)` or `c.malloc(...)` and exchange data through `Ptr` reads and writes.
2. `@c.callback` wrappers run a fresh lexical scope for temporary `up` objects created on that thread, and `c.spawnThread` invokes runtime thread cleanup automatically before the thread exits.
3. Free the shared raw buffer with `c.free(p)` after `c.joinThread(tid)` completes.

## 5. Cross-Platform Architecture Pattern

Combining `@c.extern` fallback chains, `@c.struct`, `CMem`, and `@c.callback` lets libraries target Linux, Windows, and macOS from pure `.up` source files with no C compiler toolchain required for end users. For example, [`upkit`](https://github.com/KennethanCeyer/upkit) and [`upterm`](https://github.com/KennethanCeyer/upterm) bind POSIX `forkpty`, Windows ConPTY, Win32 + DWM + GDI+ + IMM32, Linux GTK3 + Cairo + Pango + GdkPixbuf, and JavaScriptCore directly in `.up` modules and ship as single self-contained binaries.

For a complete runnable example, see [examples/stdlib/c_interop.up](../../examples/stdlib/c_interop.up) and the test suite in [tests/c_interop_test.up](../../tests/c_interop_test.up).
