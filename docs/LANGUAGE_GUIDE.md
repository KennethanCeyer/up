# `up` Language Guide

This guide documents the current syntax, type system, memory model, concurrency architecture, and built-in libraries implemented in the `up` LLVM 18 compiler.

## 1. Memory Model (No GC, No Refcount)

Every heap object (`class`, `[T]`, `Side<T>`, and scope-owned system handles) is allocated in the current thread-local lexical scope and tracked through a generation-tagged 64 bit handle.

- **Deterministic LIFO Teardown:** Exiting a function, block, or `scope { ... }` joins any active `upflow`s created in that scope, runs `deinit()` on live slots in reverse allocation order, and frees scope-owned dynamic strings.
- **Automatic Scope Promotion:** Returning a handle or storing it into an outer-scope variable, field, or list promotes the reachable object graph (cycle-safe) into the enclosing scope. `up obj` explicitly lifts a handle one scope level up.
- **1 Bit Unique Immediate Reclamation & Explicit Transfer (`take`):** Reassigning a variable that holds an unaliased handle frees the overwritten object immediately without waiting for scope exit. Use `take(obj.field)` or `map.take(key)` to transfer sole ownership between long-lived parents or containers without falling back to shared retention.
- **Generational Safety Checks & `Weak<T>`:** Every heap handle carries a 32 bit generation counter checked on dereference so stale handles trap with a native stacktrace. Use `{ ... }` blocks, container eviction, detached micro-regions for cyclic subgraphs, and `Weak<T>` (`.lock() -> T?`) for non-owning references rather than manual `drop()`.
- **String Interpolation & Diagnostics:** Use backtick interpolation (`` `value=${x}` `` or `` `value={x}` ``, with optional format specs and filters such as `` `${n:04d}` `` and `` `${name|upper}` ``). Legacy `f"..."` / `f"""..."""` syntax is rejected with `E_DEPRECATED_FSTRING`. All compile errors print structured `error[E_...]` diagnostics with `^~~~` source spans and `help:` hints to `stderr` and highlight exact error spans in `up lsp`.

## 2. Class Inheritance (`class Derived : Base`)

`up` supports single class inheritance with zero per-object vtable pointer overhead:

```up
class Animal {
    name: str
    func init(name: str) { this.name = name }
    virtual func speak() -> str { return this.name + ": ..." }
}

class Dog : Animal {
    breed: str
    func init(name: str, breed: str) {
        this.name = name
        this.breed = breed
    }
    override func speak() -> str {
        return this.name + " (" + this.breed + "): woof"
    }
}

func main() {
    pet: Animal = Dog("Rex", "Corgi")
    print(pet.speak())
}
```

- **Prefix-Compatible Layout:** `Derived` inherits all fields of `Base` at identical struct offsets, followed by its own fields.
- **Subtype Verification & Explicit Downcasting (`as`, `as?`, `is`):** Upcasting (`Derived -> Base` and `Base?`) is implicit with no runtime overhead. Downcasting (`Base -> Derived`) requires an explicit checked cast (`pet as Dog`, throwing a catchable `Error` on mismatch), a safe optional cast (`pet as? Dog` -> `Dog?`), or a runtime type check (`if pet is Dog { ... }`) with automatic flow-sensitive narrowing. Unrelated class casts (`Cat as Dog`) are rejected at compile time with `E_INVALID_CAST`.
- **Dynamic Dispatch:** Calling an overridden method on a `Base`-typed reference dispatches via an inline LLVM `switch` on the object's runtime `type_id`. Methods without overrides compile to direct static calls.
- **Constructor & Destructor Chaining:** `super(...)` delegates initialization to the parent class inside `func init(...)`. `super.method(...)` invokes the parent implementation statically. On teardown, `deinit()` chains automatically from subclass to base class.

## 3. Variadic Parameters (`...T`) and Spread Calls (`...list`)

The final parameter of a function, method, receiver, or constructor may be variadic:

```up
func sum(nums: List<int>) -> int {
    total = 0
    for i in range(len(nums)) {
        total += nums[i]
    }
    return total
}

func main() {
    xs = [10, 20, 30]
    a = sum(List<int>())       # 0
    b = sum([1, 2, 3, 4])      # 10
    c = sum(xs)                # 60
    print(a, b, c)
}
```

Inside the callee, a variadic parameter `nums: ...T` has list type `[T]`. Unannotated variadic parameters (`items: ...`) infer `T` at each call site.

## 4. Generics, `where` Constraints, and Automatic Type Inference

`up` monomorphizes generic functions and generic classes at compile time for native machine code with zero boxing overhead.

### Generic Functions & `where` Clauses

```up
func maxOf<T>(a: T, b: T) -> T where T: Comparable {
    if a > b => return a
    return b
}

func main() {
    # Explicit type argument or automatic inference
    x = maxOf<int>(3, 9)
    y = maxOf(1.5, 2.75)
    z = maxOf("alpha", "omega")
    print(x, y, z)
}
```

### Generic Classes & Automatic Constructor Inference

```up
class Box<T> {
    value: T
    func init(v: T) { this.value = v }
    func get() -> T { return this.value }
}

class Accum<T> where T: Numeric {
    total: T
    func init(start: T) { this.total = start }
    func add(x: T) -> T {
        this.total += x
        return this.total
    }
}

func main() {
    b1 = Box<int>(42)
    b2 = Box("inferred")       # inferred as Box<str>
    acc = Accum(10)            # inferred as Accum<int>
    print(b1.get(), b2.get(), acc.add(5))
}
```

### Supported `where` Constraints

- `Numeric`: `int`, `float`, `byte`
- `Integer`: `int`, `byte`
- `Comparable`: `int`, `float`, `byte`, `str`
- `Equatable`: any non-`nil` type
- `Printable`: any valid type
- `<BaseClass>`: any class equal to or inheriting from `<BaseClass>`
- Multiple constraints can be combined with `+` (`where T: Numeric + Comparable`) and separated by `,` (`where T: Numeric, U: Animal`).

### Unannotated Automatic Generic Functions

Functions that omit parameter types (`func double(x) { return x + x }`) automatically specialize per call-site argument types.

## 5. Concurrency (`UpFlow<T>`, `FlowGroup`, `Pipe`, `CancelToken`, `Side<T>`)

- **`up fn(args...)` -> `UpFlow<R>`:** Launches a parallel execution flow with Kotlin-style fluent chaining and structured error handling:
  - `up compute(4).then { it + 2 }.pipe_to(p).then { it * 2 }.down()`
  - Pipe operators: `acc >> p` (send `int` or `Atomic`), `p >> a` and `a <<= p` (receive into `a`).
  - `fail("msg")` triggers a structured recoverable flow error (deterministically unwinding the stage scope with zero leaks). Downstream `.then { ... }` stages short-circuit automatically; `.recover { err => fallback }` or `.or_else(defaultVal)` recovers cleanly; `.is_err()` and `.error()` inspect error state.
  - `down f` joins the flow and returns `R`; `f.is_done()` checks completion lock-free; `f.wait()` joins without consuming the return value.
- **`FlowGroup`, `Pipe`, and `CancelToken`:** Orchestrates multiple `upflow`s and pipe-driven dataflows:
  - `g = FlowGroup()`, `tok = g.token()`, `p = g.pipe(cap)` (or `pipe.new(cap)`)
  - `g.add(f1).add(f2)`, `winner = g.wait_any()`, `g.cancel().wait_all()`, `g.count()`, `g.done_count()`
- **Side Routines (`side func` / `side fn(...)` -> `Side<T>`):** User-space stackful cooperative routines. Inside a `side func`, `down val` suspends and yields `val`; outside, `down s` or `s.next()` resumes until `s.done()` is true.

## 6. Operators, `Map<K, V>`, Native `Atomic`, SIMD/ML, and Lambdas

- **Comments & Numbers:** `#` single-line comments, `/* ... */` block comments, numeric underscores (`123_456`, `3.14_15`), Python power `**` / `**=`, and floor division `//` / `//=`.
- **Null-Safe Navigation, Calling, Indexing, Elvis, Ternary, and `const`:**
  - Safe navigation and calling: `user?.profile?.name`, `obj?.method(arg)`, `items?.[0]` short-circuit on `nil` and return `T?`.
  - Null-coalescing (Elvis): both `opt ?: fallback` and `opt ?? fallback` unwrap `T?` to `T` and evaluate `fallback` only when the left side is `nil`.
  - Conditional ternary and nullable conditions: `cond ? thenExpr : elseExpr` (short-circuiting, right-associative, supports optional `nil` branches). Conditions in `? :`, `if`, and `while` accept `bool` or non-boolean nullable `T?` (equivalent to `a != nil`, with automatic non-nil narrowing in the `then` branch). Non-nullable Truthy/Falsy types (`int`, `float`, `str`, collections, classes) and ambiguous `bool?` are rejected at compile time with `E_TYPE_MISMATCH`; `!`, `&&`, `||`, and `assert` strictly require `bool`.
  - Immutable bindings (`const`): both block-local `const limit = 100` and module-level `const MAX_CONN: int = 1024`; reassignment is rejected at compile time with `E_CONST_MUT`.
- **Built-in `Map<K, V>`:** `{ "alice": 90, "bob": 80 }` literals, `Map<int, str>()`, `m[k]`, `m[k] = v`, `m[k] += 1`, `len(m)`, `.set()`, `.get()`, `.has()`, `.delete()`, `.len()`, `.keys()`.
- **Native Ergonomic `Atomic`:** Direct operators (`a += 1`, `a -= 1`, `a |= mask`, `a &= mask`, `a ^= mask`, `a = 0`, `print(a)`) compiled directly to LLVM `atomicrmw`/`store atomic`, plus `.load()`, `.get()`, `.inc()`, `.dec()`, `.min()`, `.max()`, `.swap()`, `.cas()`.
- **Hardware SIMD & Superscalar ILP Acceleration (`runtime/accel_simd.ll`, `@`, `accel`, `Simd`):**
  - Direct list-native SIMD & 16 wide superscalar FMA on `[float]` (4 independent `<4 x double>` accumulators to saturate CPU execution ports): `a @ b`, `.dot(b)`, `.sum()`, `.min_val()`, `.max_val()`, `.add(b)`, `.sub(b)`, `.mul(b)`, `.div(b)`, `.scale(s)`, `.fma(b, c)`, `.abs()`, `.sqrt()`, `.clamp(lo, hi)`, `.norm()`, `.relu()`, `.softmax()`, `.sigmoid()`.
  - Direct list-native SIMD & 16 wide superscalar ops on `[int]`: `a @ b`, `.dot(b)`, `.sum()`, `.min_val()`, `.max_val()`, `.add(b)`, `.sub(b)`, `.mul(b)`, `.scale(s)`.
  - Vectorized 2D matrix multiplication: `[[float]] @ [[float]] -> [[float]]`.
  - Explicit superscalar width control via `Accel`: `Accel.simd_lanes()`, `Accel.ilp_width()`, `Accel.dot_ilp(a, b, ways)` (`1`/`2`/`4` independent accumulators), `Accel.axpy(alpha, x, y)`.
  - Explicit portable `Simd` register value ops across `Simd` (`Simd<f64, 4>`), `Simd<f32, 8>`, `Simd<f32, 4>`, `Simd<i32, 4>`, and `Simd<i64, 4>`: constructors, `.splat(v)`, `.load`/`.store`, `.loadPtr`/`.storePtr`, `.fma(b, c)`, `.relu()`, `.clamp(lo, hi)`, `.sqrt()`, `.abs()`, `.max(b)`, `.min(b)`, `.band`/`.bor`/`.bxor`, `.norm()`, `.dot(b)`, `.sum()`, `.lane(i)`, `.lanes()`, plus `@vectorize(width = 8)` and `@unroll(4)` loop auto-vectorization hints.
- **Immutability Boundary (`freeze`), Structural Hashing, and O(1) Comparison:**
  - `freeze x` locks a mutable variable in place from that point onward; `freeze(expr)` creates an immutable collection. Any subsequent reassignment, field mutation, index mutation, or mutating collection method (`push`, `pop`, `set`, `delete`) is rejected at compile time (and guarded at runtime).
  - Freezing a `[T]` or `Map<K, V>` computes and caches its 64 bit structural hash once (`hash(x)` returns it in O(1); `Map` hashing is order-independent).
  - Structural `==` and `!=` on `[T]` and `Map<K, V>` use a fast path comparing handle identity, length, and cached frozen hashes in O(1) before scanning elements.
- **Multiple Return Values, Destructuring, and `from` Pattern Unpack:**
  - Zero-allocation value tuples: `func divmod(a: int, b: int) -> (int, int) { return a // b, a % b }`.
  - Auto-destructuring: `q, r = divmod(17, 5)` and `q, _ = divmod(17, 5)`.
  - JS-style list & object/map destructuring: `[first, second, ...rest] = xs`, `{ name, age } = user`, `{ name: alias } = user`, `{ host, port } = cfgMap`.
  - Pattern unpack (`from`): `ok = { _, ok: ? } from try_parse("8080")`, `val = { ?, true } from try_parse("8080")`, `name = { name: ?, active: true } from user`.
- **Deep Type Inference (Partial Map Enforcement & Inheritance LUB):**
  - Partial wildcard enforcement: `scores: Map<str, _> = { "a": 1 }` enforces `str` keys and infers `int` values; `labels: Map<_, str> = { 1: "one" }` enforces `str` values and infers `int` keys.
  - Automatic Least-Upper-Bound (LUB) inference across class inheritance: `[Dog(...), Cat(...)]` infers `[Animal]`, `{ "d": Dog(...), "c": Cat(...) }` infers `Map<str, Animal>`, and multi-branch returns infer the common superclass `Animal`.
- **Lambdas, Default/Named Arguments, Trailing Blocks, and Expression Control Flow:**
  - Arrow and block lambdas: `(x: int) => x * 2`, `x => x + 1`, `{ it * 2 }`, `{ acc, x => acc + x }`, and function types `(int) -> int` or optional `((UiNode) -> nil)?`.
  - Default parameter values and named arguments across functions, constructors, methods, and receiver methods: `func text(v: str, size: int = 16, bold: bool = false)` called as `text("Hello", bold = true)`.
  - Multi-statement trailing block lambdas: `column(gap = 12) { it.text("Header", bold = true); it.button("Save", onClick = "save") }` and bare trailing blocks `center { ... }`, with nested `it` scope shadowing and identical syntax in both `up` and `upx`.
  - Value-producing `if` and `match` expressions: `label = if active { "On" } else { "Off" }` and `title = match tab { 0 => "All" 1 => "Active" _ => "Done" }`.
  - Polymorphic discard placeholder `_`: `_ = expr1` and `_ = expr2` may discard expressions of different types in the same scope without creating a variable binding.
  - Zero-allocation inline list chains: `.filter { it > 0 }.map { it * 2 }.reduce(0) { acc, x => acc + x }`, `.forEach { ... }`, `.any { ... }`, `.all { ... }`, `.countWhere { ... }`.

## 7. Pattern Matching (`match`)

```up
enum Grade { Fail, Pass, Honors }

func gradeLabel(g: Grade) -> str {
    return match g {
        Grade.Fail => "fail"
        Grade.Pass => "pass"
        Grade.Honors => "honors"
    }
}

func main() {
    print(gradeLabel(Grade.Honors))
}
```

## 8. Built-in Systems & Standard Libraries

- **Structured Exceptions & Error Pattern Matching (`try` / `catch` / `finally` / `throw`):**
  - `throw errors.new(404, "missing")` or `throw "timeout"` deterministically unwinds nested scopes with zero memory leaks.
  - `try { ... } catch { 404 => ...; 500..599 => ...; "timeout" => ...; e if e.code() == 403 => ...; e => ... } finally { ... }` and direct `match err { ... }` on `Error` values.
- **String Formatting, List Repetition, Multi-Assignment & Control Flow:**
  - Backtick template interpolation `` `val={x:.2f} hex={n:x} pad={k:04d}` ``, multi-line ```` ```...``` ````, and `format("id={:04d} ok={}", id, ok)` (deprecated `f"..."` is rejected with `E_DEPRECATED_FSTRING`).
  - `[0] * 15`, `[1, 2] * 3`, `"- " * 5`.
  - Parallel swap & multi-assignment: `a, b = b, a`, `a, b = f1(), f2()`, `arr[i], arr[j] = arr[j], arr[i]`.
  - Automatic SIMD lowering on `[float]`/`[int]` operators (`a + b`, `a - b`, `a * b`, `a / b`, `a * 2.0`) and LLVM loop auto-vectorization metadata on pure `for` loops.
  - Polymorphism: class inheritance, interfaces, generics with `where T: Interface` bounds, and verified `override func` with runtime virtual dispatch.
  - Flow control: `pass`, `for x in xs`, `for i, x in xs`, `for k, v in m`, labeled loops (`outer: for ... { break outer; continue outer }`).
- **Math, Strings, Console I/O, Terminal, Time & Date:** `import math`, `import strings`, `import io` (`print`, `println`, `eprint`, `readLine`, `input`, `readAll`, `readByte`, cursor and terminal helpers), `import term` (ANSI styling, interactive prompts, PTY), top-level `write`, `eprint`, `input`, `readLine`, `format`, `sleep(ms)`, `import time` (`nowMs`, `nowUs`, `nowNs`, `nowSec`, `sinceMs`, `sinceNs`, `sleepMs`, `sleepUs`, `sleepSec`), `import date` (`now`, `utc`, `fromUnix`, `of`, `.year`/`.month`/`.day`/`.hour`/`.minute`/`.second`/`.weekday`/`.unix`/`.iso`/`.formatDate`/`.formatTime`/`.addDays`/`.addSeconds`/`.diffSeconds`), and `File` cursor methods (`.tell()`, `.seekCur()`, `.seekEnd()`, `.flush()`).
- **Data Structures & Hashing:** `StrBuf`, `Map<K, V>`, `Set<T>`, `freeze`, `isFrozen(x)`, `hash(x)`.
- **Systems, Sync, I/O & Networking:** `import accel`, `Simd`, `Atomic` / `import atomic`, `Lock` / `import lock`, `import sync` (`mutex`, `mutexLock`, `mutexUnlock`, `mutexFree`, `rwlockNew`, `rwlockReadLock`, `rwlockWriteLock`, `rwlockUnlock`, `rwlockFree`, `atomic*`), `import thread`, `import file` (`open` -> `File` with zero-copy `copyTo`, `readAll`, `writeAll`, `append`, `appendBytes`, `readBytes`, `writeBytes`, `readHex`, `writeHex`, `size`, `mode`, `mtime`, `chmod`, `symlink`, `readLink`, `copy`, `copyDir`, `removeAll`, `exists`, `mkdir`, `mkdirAll`, `listDir`, `tempDir`, `rename`, `remove`), `import asyncio` (`loopNew`, `loopAdd`, `loopWait`, `readFile`, `writeFile`, `copyZeroCopy`), `import tcp` (`listen`, `listenNb`, `bind`, `connect`, `dial` -> `TcpListener`, `TcpStream`), `import udp` (`bind`, `new` -> `UdpSocket`), `import net` (low-level descriptor, `readBytesFd`/`writeBytesFd`, `resolve`, and WebSocket helpers), `import http` (`bind`, `get`, `post`, `request`, `requestTls`, `getUrl`, `postUrl`, `putUrl`, `deleteUrl`, `patchUrl`, `downloadFile` -> `HttpServer`, `HttpRequest`, `HttpResponse`), `import signal` (`sigInt`, `sigTerm`, `sigUsr1`, `sigUsr2`, `sigHup`, `listen`, `received`, `clear`, `raise`, `wait`), `import cancel`, `import pipe`, `import crypto` (Bytes-first `sha256Bytes`, `hmacSha256Bytes`, `pbkdf2Sha256`, `hkdfSha256`, `chacha20XorBytes`, `aeadSealBytes`/`aeadOpenBytes`, `randomBytes`, `sha256File`). See [Networking & Crypto](./concepts/networking.md).
- **OS, Path, Errors, Logging & C Interop:** `import os` (`pid`, `ppid`, `hostname`, `platform`, `cpuCount`, `rssBytes`, `env`, `hasEnv`, `setEnv`, `args`, `cwd`, `exit`), `import path` (`join`, `base`, `dir`, `ext`, `isAbs`), `import env`, `import process` (`exec`, `capture`, `spawnBg`, `killGroup`), `import errors` (`new`, `wrap`, `ok` -> `Error` with `.code()`, `.message()`, `.isOk()`, `.isErr()`), `import log` (`setLevel`, `level`, `debug`, `info`, `warn`, `error`), `import c` (`@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, `CMem`, `c.alloc`, `c.utf16`, `c.fnPtr`, `c.sizeOf<T>()`, `c.load<T>()`, `c.store()`; see [C Interoperability](./concepts/c_interop.md)), `import dynlib` (`open` -> `DynLib`).
- **Native Parsers:** `import json` (`parse`, `object`, `array`, `fromMap`, `stringify` -> `Json`), `import regex` (`compile` -> `Regex`).
- **Introspection, Testing & Core Built-ins:** `import reflect` (compile-time `@` annotations plus `reflect.typeName<T>()`, `sizeOf<T>()`, `fields<T>()`, `methods<T>()`, `implements<T, I>()`, `typeInfoJson<T>()`, `allTypesJson()`), `import mock` (thread-safe spies, stubs, `stubOnce`, `stubWhen`, verification assertions; see [Mocking, Spies & Stubs](./concepts/mocking.md)), `typeof(x)`, `stacktrace()`, `panic(msg)`, `todo([msg])`, `unreachable([msg])`, `dbg(x)`, `listFill(n, val)`, `c.alignOf<T>()`.
- **v0.5.x Value Types, Optionals, Buffers & Coroutines:** Stack-allocated `{ i8, i64 }` `OptPrim` optionals (`int?`, `float?`, `bool?`) with `.isNil()`, `.isSome()`, `.unwrapOr(def)`, and `.expect(msg)`; mutable `ByteBuf` and zero-copy `StrSpan` views with `.isEmpty()`; structural `record` literals (`{ ... } as record`); `UpQueryGroup<K, T>` from `group ... by ... into g`; `no ErrType [, cond]` guard statements; and `for x in side gen()` stackful coroutine iteration. For the full 12 category reference of built-in functions and `int`/`str`/`List`/`Map`/optional methods, see [Built-in Functions and Core Methods](./concepts/builtins.md).
