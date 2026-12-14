# Type System

`up` is statically typed with local and inter-procedural [type inference](https://en.wikipedia.org/wiki/Type_inference). You can omit annotations when the compiler can derive types from initializers or call sites, and write explicit types wherever you want strict contracts.

## Primitives and Fixed-Width Numerics

The canonical text type is `str`. Standard numeric types are 64-bit `int` and `float`, alongside fixed-width systems types lowered directly to native LLVM integers and floats:

- Signed integers: `int4`, `int8`, `int16`, `int32`, `int64` (`int`)
- Unsigned integers: `uint4`, `uint8`, `uint16`, `uint32`, `uint64` (`uint`)
- Floating point: `float32`, `float64` (`float`)
- Other primitives: `bool`, `byte`, `nil`

Numeric literals support `_` separators (`1_000_000`) and `0b`, `0o`, `0x` bases.

## Collections and Fixed-Length Arrays

`up` separates growable lists (`List<T>`, also accepted via shorthand `[T]` or legacy alias `list<T>`) from length-constrained fixed arrays (`Array[T|N]`):

- `List<T>` grows and shrinks dynamically with `.push()` and `.pop()`.
- `Array[T|N]` enforces exact length `N` at compile time and rejects `.push()` or `.pop()`.
- Assigning or converting a `List<T>` into `Array[T|N]` (via `arr: Array[int|3] = xs`, `xs.to<Array[int|3]>()`, or `xs.toArray(3)`) automatically cuts extra elements when longer than `N` and zero-pads missing elements when shorter than `N`.
- Converting back with `arr.to<List<int>>()` produces a growable list copy.
- Reading a contiguous window without allocating a copy uses `arr.readN(offset, n)` (or `str.readN(offset, n)`), returning a 2-word register view (`Span<T>` / `StrSpan`).
- All container, buffer, and handle types follow consistent PascalCase naming: `List<T>`, `Array[T|N]`, `Map<K, V>`, `Set<T>`, `Bytes`, `Span<T>`, `StrSpan`, `StrBuf`, `Weak<T>`, `Frozen<T>`, `UpFlow<T>`, `Side<T>` (lowercase `list`, `array`, `bytes`, `upflow`, `side` remain accepted as compatibility aliases).

```up
xs: List<int> = [10, 20, 30, 40, 50]
cut: Array[int|3] = xs              # [10, 20, 30]
pad: Array[int|5] = [7, 8]          # [7, 8, 0, 0, 0]
window = cut.readN(1, 2)            # zero-copy Span<int> view: [20, 30]
grown = cut.to<List<int>>()
```

## Maps, Sets, Tuples, and Structural Records

### Map Literals and Computed Keys

Map literals infer `Map<K, V>` directly from their entries:

- Bare identifiers before `:` are treated as string literal keys (`{a: 1, b: 2}` infers `Map<str, int>`).
- Quoted strings and scalar expressions work as keys (`{"hello-world": 1}`, `{1: "one"}`).
- Bracketed expressions `[expr]: val` evaluate dynamic computed keys at runtime (`b = "a"; m = {[b]: 1}`).
- All keys in a map must share one hashable type: primitives (`int`, `float`, `bool`, `byte`), `str`, enums, or tuples of hashable types. Unhashable keys such as `list<int>` or `(int, list<int>)` are rejected at compile time with `E_UNHASHABLE_KEY`.

```up
b = "a"
m = {[b]: 1, c: 2}                  # Map<str, int>
grid = {(1, 2): 10, (3, 4): 20}     # Map<(int, int), int>
```

### Set Literals and `Set<T>`

Braced value lists `{e1, e2, ...}` infer `Set<T>` when entries have no `:`. Empty sets use the typed constructor `Set<T>()`:

```up
nums = {1, 2, 2, 3}                 # Set<int> (len == 3)
coords = {(1, 2), (3, 4)}           # Set<(int, int)>
both = coords.union({(5, 6)})
```

### Tuples

Tuple literals `(a, b)` compile to canonical scope-managed struct handles with positional access (`t.0`, `t.1`), destructuring (`x, y = t`), structural equality (`==`, `!=`), and structural hashing (`hash(t)`). Any tuple composed recursively of hashable types can be used directly as a `Map` key or `Set` element.

### Fixed-Field Structural Records

When you need a fixed set of named fields checked at compile time with heterogeneous types and flat struct layout, use a structural record:

- **Inferred from a literal:** `v = {a: 1, b: "ok"} as record` infers `{a: int, b: str}`. Computed keys `[expr]` are rejected with `E_RECORD_DYNAMIC_KEY`.
- **Explicit annotation:** `v: {a: int, b: str} = {a: 1, b: "ok"}` (also accepted as `Record<{a: int, b: str}>` or `Map<{a: int, b: str}>`).
- **Named alias:** `type Point = {x: int, y: int}` can be used in variable annotations, parameters, and return types.

Structural record identity is field-order independent (`{a: int, b: str}` and `{b: str, a: int}` are identical types). Accessing an unknown field fails at compile time with `E_UNDEFINED_FIELD`, and missing or extra fields fail with `E_RECORD_MISSING_FIELD` or `E_RECORD_EXTRA_FIELD`.

```up
type Point = {x: int, y: int}

func sumPoint(p: Point) -> int => p.x + p.y

v = {a: 1, b: "hi"} as record
typed: Map<{a: int, b: int}> = {a: 10, b: 20}
p: Point = {x: 3, y: 4}
```

## First-Class `enum` and `Weak<T>`

`enum` is a statement usable both at module level and inside local blocks. Values default to auto-incrementing integers (`0, 1, 2, ...`) and can assign explicit integer or `str` values:

```up
enum Status { Ok, Retry = 10, Failed }
enum Role { Admin = "admin", Guest = "guest" }
```

`Weak<T>` (`weak(x)`) creates a non-owning generational handle with `.isAlive() -> bool` and `.lock() -> T?` so optional non-owning references stay explicit in the type system without reference counting.

See [examples/collections/array_constraints.up](../../examples/collections/array_constraints.up).

## Classes, Inheritance, `abstract`, `virtual`, and `interface`

Classes support single inheritance, `pub` / `priv` / `prot` visibility, `get` / `set` properties, and constructor or method overloading.

- Use `abstract class` and bodyless `abstract func` when subclasses must supply an implementation. Attempting to instantiate an abstract class or omitting an abstract method is a compile-time error.
- Use `virtual func` and `override func` for polymorphic dispatch, compiled to zero-[vtable](https://en.wikipedia.org/wiki/Virtual_method_table) LLVM `switch` dispatch.
- Use `interface` for multiple behavioral contracts (`class User : Entity, Identifiable, Serializable`), including interface inheritance (`interface Detailed : Printable`).

```up
interface Named {
    func name() -> str
}

abstract class Shape : Named {
    abstract func area() -> float
    virtual func label() -> str => "shape"
}
```

## Generics and `where` Constraints

Functions and classes can take type parameters with optional `where` constraints (`Numeric`, `Integer`, `Comparable`, `Equatable`, `Printable`, a base class, or an interface). Type arguments are inferred from call arguments when omitted:

```up
func maxOf<T>(a: T, b: T) -> T where T: Comparable {
    if a > b => return a
    return b
}
```

Generics are [monomorphized](https://en.wikipedia.org/wiki/Monomorphization) at compile time so there is no boxing overhead.

## Type Expressions: Unions, `Pick`, `Omit`, and `&`

You can name and compose types with `type`:

```up
type Num = int | float
type PublicUser = Omit<User, "password">
type UserBadge = Pick<User, "id" | "name">
type Combined = Profile & Timestamps
```

[Tagged unions](https://en.wikipedia.org/wiki/Tagged_union) (`int | float`) live on the stack and narrow inside `if v is int` or `match v { x: int => ... }`.

## Compile-Time Error Guarantees with `no`

Alongside runtime `assert cond, "msg"`, `no` declares that a specific preventable error category cannot occur from that point onward in the current block:

```up
func safeDiv(a: int, b: int) -> int {
    no DivideByZeroError, b != 0, "divisor must be non-zero"
    return a / b
}
```

You can also group errors (`no (DivideByZeroError, ThrowError), "safe"` or `no ErrA | ErrB`). External or OS-level failures such as `OutOfMemoryError`, `IoError`, `NetworkError`, and `OsError` cannot be guaranteed away and are rejected if passed to `no`.
