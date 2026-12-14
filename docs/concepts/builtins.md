# Built-in Functions and Core Methods

`up` provides a cohesive set of built-in functions and value methods inspired by Rust `std` and Go `builtin` / core standard packages (`strings`, `slices`, `maps`, `math`, `math/bits`). Every built-in uses idiomatic `camelCase` naming (with `snake_case` compatibility aliases where applicable), compiles directly to pure LLVM 18 IR without GC or reference counting, and integrates with the compile-time borrow checker (`E_BORROW_MUT`), `Frozen<T>` immutability (`E_FROZEN_MUT`), and fixed-length array checks (`E_FIXED_ARRAY_MUT`).

## 1. Formatting, I/O, and Debug

| Built-in | Signature / Behavior | Rust / Go Reference |
| --- | --- | --- |
| `print(...)` | Prints space-separated values followed by a newline to stdout | Rust `println!`, Go `fmt.Println` |
| `eprint(...)` | Prints space-separated values followed by a newline to stderr | Rust `eprintln!` |
| `write(...)` | Prints space-separated values without a trailing newline and flushes stdout | Rust `print!`, Go `fmt.Print` |
| `format(fmt, ...)` | Formats `{}` placeholders into an owned `str` | Rust `format!`, Go `fmt.Sprintf` |
| `input([prompt])` | Optionally writes a prompt and reads one line from stdin | Python `input` |
| `readLine()` | Reads one line from stdin without prompt | Rust `stdin().read_line` |
| `dbg(x)` | Prints `[file:line] <value>` to stderr and returns `x` unchanged | Rust `dbg!(x)` |

## 2. Type Conversions and Introspection

| Built-in | Signature / Behavior | Rust / Go Reference |
| --- | --- | --- |
| `int(x)`, `float(x)`, `str(x)`, `byte(x)`, `bool(x)` | Explicit primitive conversions (`bool` handles numeric non-zero and non-empty `str`) | Go `int(x)`, `float64(x)`, `byte(x)` |
| `chr(cp)` | Encodes a Unicode scalar value (`0..0x10FFFF`) into a UTF-8 `str` (`""` if invalid) | Rust `char::from_u32`, Go `string(rune)` |
| `ord(s)` | Decodes the first UTF-8 codepoint of `s` (`0` if empty) | Rust `s.chars().next()`, Go `utf8.DecodeRuneInString` |
| `typeof(x)` | Returns the static type name string of `x` | Go `reflect.TypeOf` |
| `hash(x)` | Returns a deterministic 64-bit hash (`int`, `float`, `bool`, `str`, `list`, `Map`) | Rust `Hash` |
| `formatFloat(x, prec)` | Formats `float` with `prec` decimal digits | Go `strconv.FormatFloat` |

## 3. Comparison and Math Primitives

| Built-in | Signature / Behavior | Rust / Go Reference |
| --- | --- | --- |
| `abs(x)` | Absolute value for `int` or `float` | Rust `abs`, Go `math.Abs` |
| `sqrt(x)` | Square root (`float -> float`) | Rust `f64::sqrt`, Go `math.Sqrt` |
| `min(a, b)`, `max(a, b)` | Minimum / maximum over `int`, `float`, or `str` | Rust `cmp::min`/`max`, Go `min`/`max` |
| `clamp(x, lo, hi)` | Clamps `x` into `[lo, hi]` for `int`, `float`, or `str` | Rust `Ord::clamp` / `f64::clamp` |
| `floor(x)`, `ceil(x)`, `round(x)`, `trunc(x)` | Rounding and truncation (`float -> float`) | Rust `f64::floor`/`ceil`/`round`/`trunc`, Go `math.Floor`/`Ceil`/`Round`/`Trunc` |
| `pow(base, exp)` | Floating-point exponentiation (`float`) | Rust `f64::powf`, Go `math.Pow` |
| `sign(x)` | Returns `-1`, `0`, or `1` (matching `int` or `float` input) | Rust `signum` |
| `isNaN(x)`, `isInf(x)`, `isFinite(x)` | [IEEE 754](https://en.wikipedia.org/wiki/IEEE_754) floating-point classification | Rust `f64::is_nan`/`is_infinite`/`is_finite`, Go `math.IsNaN`/`IsInf` |

## 4. Integer Bit Operations (`int` Methods)

All integer bit methods lower directly to [LLVM intrinsics](https://llvm.org/docs/LangRef.html#bit-manipulation-intrinsics) (`@llvm.ctpop`, `@llvm.ctlz`, `@llvm.cttz`, `@llvm.fshl`, `@llvm.fshr`, `@llvm.bswap`):

- `x.countOnes() -> int` (Rust `count_ones`, Go `bits.OnesCount64`)
- `x.leadingZeros() -> int` (Rust `leading_zeros`, Go `bits.LeadingZeros64`)
- `x.trailingZeros() -> int` (Rust `trailing_zeros`, Go `bits.TrailingZeros64`)
- `x.rotateLeft(k) -> int` (Rust `rotate_left`, Go `bits.RotateLeft64`)
- `x.rotateRight(k) -> int` (Rust `rotate_right`, Go `bits.RotateRight64`)
- `x.swapBytes() -> int` (Rust `swap_bytes`, Go `bits.ReverseBytes64`)

## 5. String (`str` and `StrSpan`) Methods

- **Inspection:** `len()`, `isEmpty()`, `byteAt(i)`, `contains(sub)`, `startsWith(pre)`, `endsWith(suf)`, `indexOf(sub)`, `lastIndexOf(sub)`
- **Slicing & Zero-Copy Views:** `slice(start, end)`, `readN(offset, n) -> StrSpan` (`StrSpan` supports `len()`, `isEmpty()`, `byteAt(i)`, `startsWith(pre)`, `readN(...)`, `toStr()`)
- **Trimming & Stripping:** `trim()`, `trimStart()`, `trimEnd()`, `stripPrefix(pre)`, `stripSuffix(suf)`
- **Transformation & Splitting:** `replace(old, new)`, `split(sep)`, `lines()`, `chars()` (UTF-8 codepoints), `repeat(n)`, `padLeft(width, ch)`, `padRight(width, ch)`, `toUpper()`, `toLower()`
- **Parsing & Bytes:** `toInt()`, `toFloat()`, `toBytes()`

## 6. List (`list<T>`, `Span<T>`) Methods and Go Collection Built-ins

- **Capacity & Emptiness:** `len()`, `cap()`, `isEmpty()`, `reserve(additional)`, `clear()`
- **Access & Search:** `first()`, `last()`, `contains(v)`, `indexOf(v)`, `readN(offset, n) -> Span<T>` (`Span<T>` supports `len()`, `isEmpty()`, `readN(...)`, `toList()`)
- **Mutation & Ordering:** `push(v)`, `pop()`, `insert(idx, v)`, `remove(idx)`, `swapRemove(idx)`, `reverse()`, `sort()` (in-place O(N log N) [heapsort](https://en.wikipedia.org/wiki/Heapsort) for `int`, `float`, and `str`), `extend(other)`
- **Copying & Aggregation:** `slice(start, end)`, `clone()`, `join(sep)` (`list<str>`), `sum()`, `minVal()`, `maxVal()`, `toArray(N)`
- **Go-style Collection Built-ins:** `len(x)`, `cap(x)`, `clear(x)`, `copy(dst, src) -> int`

> [!NOTE]
> `clear()`, `remove()`, and `swapRemove()` immediately reclaim owned heap elements and dynamic strings before scope exit, preserving `up`'s zero-residual memory guarantee in long-running loops.

## 7. Map (`Map<K, V>`) and Set (`Set<T>`) Methods

`Map<K, V>` and `Set<T>` accept any hashable key or element type: primitives, `str`, enums, and hashable tuples such as `(int, int)` or `(str, int)`.

**`Map<K, V>`:**
- **Inspection:** `len()`, `cap()`, `isEmpty()`, `has(k)`, `get(k)`, `getOr(k, default)`
- **Mutation:** `set(k, v)`, `delete(k) -> bool`, `take(k) -> V?` (for handle/`str` values; primitive scalar maps return `V`, yielding `0` when absent), `clear()` (also callable via `clear(m)`, `cap(m)`, `mapCap(m)`)
- **Extraction & Copying:** `keys() -> list<K>`, `values() -> list<V>`, `clone() -> Map<K, V>`

**`Set<T>`:**
- **Inspection:** `len()`, `cap()`, `isEmpty()`, `has(x)` / `contains(x)`
- **Mutation:** `add(x)` / `insert(x)`, `delete(x)` / `remove(x) -> bool`, `clear()`
- **Algebra & Conversion:** `union(other)`, `intersect(other)`, `diff(other)` / `difference(other)`, `clone()`, `toList() -> list<T>`
- **Iteration & Equality:** `for x in s`, `s1 == s2`, `s1 != s2`, `hash(s)`, `freeze(s)`, `isFrozen(s)`

## 8. Optional (`T?`) and `Error` Helpers

Available both as standalone functions and as methods on optional values (`Class?`, `list<T>?`, `Map<K, V>?`, `str?`):

- `isNil(x)` / `x.isNil() -> bool`
- `isSome(x)` / `x.isSome() -> bool`
- `unwrapOr(x, default)` / `x.unwrapOr(default) -> T`
- `expect(x, msg)` / `x.expect(msg) -> T` (traps with `msg` and file:line if `nil`)
- `Error(code, msg)` methods: `.code()`, `.message()`, `.isOk()`, `.isErr()`, `.wrap(ctx)`

## 9. Panic, Assertions, and Diagnostics

- **Traps & Flow Errors:** `panic(msg)`, `fail(msg)`, `todo([msg])`, `unreachable([msg])`, `stacktrace()`
- **Assertions:** `assert cond`, `assertEq(a, b [, msg])`, `assertNe(a, b [, msg])`, `assertTrue(cond [, msg])`, `assertFalse(cond [, msg])`, `assertLt(a, b [, msg])`, `assertLe(a, b [, msg])`, `assertGt(a, b [, msg])`, `assertGe(a, b [, msg])`, `assertNoLeak()`

## 10. Memory, Ownership, and Compile-Time Safety

- **Ownership & Inspection:** `take(obj.field)`, `map.take(key)`, `weak(x)`, `freeze(x)`, `isFrozen(x)`, `isAlive(x)`, `drop(x)`, `memLive()`, `memFreed()`, `memStrLive()`, `memScopeSlots()`, `memScopeRegions()`, `mapCap(m)`, `clockMs()`, `sleep(ms)`
- **Compile-Time Safety Guarantees:**
  - Mutating any list or map via `clear`, `reserve`, `insert`, `remove`, `swapRemove`, `reverse`, `sort`, `extend`, `set`, `clear(x)`, or `copy(dst, src)` while a borrowed `readN` view is still live is rejected at compile time with `E_BORROW_MUT`.
  - Calling mutating operations on a `Frozen<T>` value is rejected at compile time with `E_FROZEN_MUT`.
  - Calling length-changing operations (`push`, `pop`, `clear`, `reserve`, `insert`, `remove`, `swapRemove`, `extend`, `clear(arr)`) on a fixed-length `array[T|N]` is rejected at compile time with `E_FIXED_ARRAY_MUT`.

## 11. Built-in Terminal & Interactive Shell (`import term`)

`import term` provides zero-GC, scope-owned [ANSI escape code](https://en.wikipedia.org/wiki/ANSI_escape_code) styling, capability detection, key decoding, command history, and an interactive line editor in pure LLVM 18 IR ([`runtime/13_term.ll`](../../runtime/13_term.ll)):

- **Capabilities & Color Control:** `term.isTty()`, `term.isStdinTty()`, `term.width()`, `term.height()`, `term.colorEnabled()` (respects [`NO_COLOR`](https://no-color.org/), `FORCE_COLOR`, `TERM=dumb`, and `isatty`), `term.supportsTrueColor()`, `term.setColor(enabled)`, `term.resetColor()`
- **Composable Styling:** `term.style(text, codes)`, `term.fg(text, code256)`, `term.bg(text, code256)`, `term.rgb(text, r, g, b)`, `term.bgRgb(text, r, g, b)`, `term.bold`, `term.dim`, `term.italic`, `term.underline`, `term.inverse`, `term.red`, `term.green`, `term.yellow`, `term.blue`, `term.magenta`, `term.cyan`, `term.gray`, `term.white`
- **Layout & Measurement:** `term.stripAnsi(s)`, `term.visibleLen(s)` (UTF-8 and East Asian wide-character aware), `term.hr(width)`, `term.bar(ratio, width)`
- **Interactive Shell & History:** `term.readLinePrompt(prompt)`, `term.eof()`, `term.confirm(prompt, defaultYes)`, `term.readKey()`, `term.rawMode(enable)`, `term.stdinReady(timeoutMs)`, `term.clear()`, `term.clearLine()`, `term.moveTo(row, col)`, `term.hideCursor()`, `term.showCursor()`, `term.historyAdd(line)`, `term.historyLen()`, `term.historyGet(i)`, `term.historyClear()`, `term.historyLoad(path)`, `term.historySave(path)`

## 12. Built-in Mocking, Spies, and Stubs (`import mock`)

`import mock` provides a thread-safe native mocking, spying, and stubbing registry in pure LLVM 18 IR (`runtime/16_mock.ll`) that is automatically pruned out of binaries that do not import `mock`:

- **Spies & History:** `mock.spy(name)`, `mock.record(name, arg)`, `mock.callCount(name) -> int`, `mock.called(name) -> bool`, `mock.calledWith(name, arg) -> bool`, `mock.lastArg(name) -> str`, `mock.argAt(name, idx) -> str`, `mock.args(name) -> list<str>`
- **Stubs & Calls:** `mock.stub(name, retVal)`, `mock.stubOnce(name, retVal)` (FIFO sequence), `mock.stubWhen(name, arg, retVal)` (exact argument matcher), `mock.hasStub(name) -> bool`, `mock.call(name, arg) -> str` (records the call and resolves `stubWhen` > `stubOnce` > `stub` > `""`)
- **Verification & Reset:** `mock.verifyCalled(name)`, `mock.verifyNotCalled(name)`, `mock.verifyTimes(name, expected)`, `mock.verifyCalledWith(name, arg)`, `mock.reset(name)`, `mock.resetAll()`

See [docs/concepts/mocking.md](./mocking.md) for full usage patterns, and [tests/builtins_test.up](../../tests/builtins_test.up), [tests/term_test.up](../../tests/term_test.up), and [tests/mock_test.up](../../tests/mock_test.up) for executable examples covering all twelve categories.
