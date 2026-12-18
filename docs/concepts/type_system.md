# Type System

In `up` and `upx`, you write ordinary types like `int`, `float`, `str`, and `bool`, and the compiler infers local types and checks them ahead of time. Underneath, the **domain-strong, family-fluid** static type system with local and inter-procedural [type inference](https://en.wikipedia.org/wiki/Type_inference) keeps every value in an unboxed native domain (integer, floating-point, text, boolean, nominal class, or typed collection), so compiled code avoids heap boxing while related numeric widths mix without ceremony and JSON data converts directly into `int`, `float`, `str`, and `bool`.

## Primitives and Fluid Numeric Families

The canonical text type is `str`. Standard numeric types are 64 bit `int` and `float`, alongside fixed-width systems types lowered directly to native LLVM integers and floats:

- **Integer family:** `int` (`int64`), `uint` (`uint64`), `int4`, `int8`, `int16`, `int32`, `uint4`, `uint8`, `uint16`, `uint32`, `byte`
- **Floating-point family:** `float` (`float64`), `float32`, `float64`
- **Other primitives:** `bool`, `nil`

Within the same numeric family, widths and signedness interoperate without mandatory cast ceremony: everyday application code simply writes `int`, `float`, and `str`, and fixed-width fields (`uint8`, `int4`, `int32`, `float32`) mix directly with `int` or `float` inside their own family. Across distinct numeric domains (`int <-> float`), conversions must be explicit so fractional truncation or domain changes are always visible in source code.

Numeric literals support `_` separators (`1_000_000`) and `0b`, `0o`, `0x` bases.

## Type Casting and Runtime Type Checking (`as`, `as?`, `is`)

`up` and `upx` provide 3 explicit type operators with identical static and runtime rules:

- `expr as T`: **checked cast / explicit conversion**. Succeeds with zero boxing when valid; throws a catchable `Error` at runtime if a checked downcast, string parse, optional unwrap, or `Json` extraction fails.
- `expr as? T`: **safe cast**. Always returns `T?`, producing `nil` instead of throwing when a downcast, string parse, non-finite float-to-int conversion, or `Json` extraction does not match.
- `expr is T`: **runtime type check**. Returns `bool` and narrows local variables inside `if x is Derived { ... }`.

### Conversion and Casting Matrix

| Source -> Target | Implicit? | Explicit Operator | Behavior |
|---|---|---|---|
| Integer family <-> Integer family (`int`, `uint`, `int4`..`int64`, `uint4`..`uint64`, `byte`) | Yes | `as uint8`, `as int4` | Fluid by default; explicit `as` masks/sign-extends to the target bit width |
| Float family <-> Float family (`float`, `float32`, `float64`) | Yes | `as float32`, `as float` | Fluid by default; `as float32` rounds to IEEE-754 binary32 |
| `int` <-> `float` (cross numeric domain) | **No** (`E_TYPE_MISMATCH`) | `x as float`, `y as int`, `y as? int` | Explicit conversion; `float as int` truncates toward zero; `as? int` returns `nil` for `NaN`/`Inf` |
| Primitives <-> `str` / `bool` | **No** (`E_TYPE_MISMATCH`) | `x as str`, `s as int`, `s as? int`, `x as bool` | Strict full-string parsing for `str -> int/float`; `as?` returns `nil` on invalid input |
| `Derived` -> `Base` (class upcast) | **Yes** (no runtime cost) | `d as Base` | Prefix-compatible struct layout; 0 runtime cost |
| `Base` -> `Derived` (class downcast) | **No** (`E_TYPE_MISMATCH`) | `b as Derived`, `b as? Derived` | Verifies runtime `type_id` via static parent table; zero boxing |
| `ClassA` -> unrelated `ClassB` | **No** (`E_TYPE_MISMATCH`) | **Compile error** (`E_INVALID_CAST`) | Disjoint single-inheritance classes are rejected statically |
| `Json` -> `int` / `float` / `str` / `bool` | **No** (`E_TYPE_MISMATCH`) | `doc["k"] as T`, `doc["k"] as? T` | Checks runtime JSON kind once at the boundary; extracted values are native unboxed scalars |
| `T?` -> `T` (optional unwrap) | **No** (`E_TYPE_MISMATCH`) | `opt as T`, `opt ?: fallback`, `.expect()` | Checked unwrap throws on `nil` |

### Explicit `int` <-> `float` and Scalar Conversions

Mixing `int` and `float` in assignments, function arguments, returns, arithmetic (`+`, `-`, `*`, `/`), comparisons (`<`, `==`), or ternary branches is rejected at compile time with `E_TYPE_MISMATCH`:

```up
count: int = 7
ratio: float = (count as float) / 2.0      # 3.5 (explicit int -> float)
whole: int = ratio as int                  # 3   (explicit truncation)

parsed = "42" as? int                      # int? -> Some(42)
fallback = ("bad" as? int) ?: 0            # 0
```

### Nullable Conditions and Strict No-Truthy/Falsy Rules

Branch conditions (`a ? X : Y`, `if a { ... }`, `while a { ... }`) accept **`bool`** or **non-boolean nullable `T?`** (checking presence `a != nil`, with automatic flow-sensitive narrowing from `T?` to `T` in the non-nil branch). `up` deliberately rejects implicit Truthy/Falsy conversions and ambiguous `bool?` conditions at compile time (`E_TYPE_MISMATCH`):

- **Allowed:** `bool`, `str?`, `int?`, `float?`, `Box?`, `List<T>?`, `Map<K, V>?`, etc. Non-nil zero or empty values (`x: int? = 0`, `s: str? = ""`, `xs: List<int>? = []`) are **present** (non-nil) and always take the `then` branch.
- **Rejected (`E_TYPE_MISMATCH`):** non-nullable `int`, `float`, `str`, `List<T>`, `Map<K, V>`, class instances (no implicit Truthy/Falsy), and `bool?` (ambiguous between `!= nil` and `== true`; disambiguate explicitly with `flag != nil`, `flag == true`, or `flag ?: false`).
- **Strict boolean operators:** `!`, `&&`, `||`, and `assert` require `bool` operands only.

```up
name: str? = ""
label: str = name ? name : "anonymous"     # "" (non-nil empty str takes then-branch)
zero: int? = 0
tag = zero ? "present" : "missing"         # "present" (non-nil 0 is NOT falsy)
flag: bool? = false
explicit = flag != nil ? "set" : "unset"   # "set" (explicit presence check for bool?)
print(label, tag, explicit)
```

```up
# compile error [E_TYPE_MISMATCH]: non-nullable Truthy/Falsy and ambiguous bool? are rejected
x = 1
_ = x ? "yes" : "no"
```

### Class Inheritance Upcasting, Downcasting, and Narrowing

Single class inheritance uses prefix-compatible struct layouts and a static `type_id` parent table, so upcasts are implicit and downcasts verify the exact runtime hierarchy without heap wrappers:

```up
class Animal {
    name: str
    func init(name: str) { this.name = name }
}

class Dog : Animal {
    breed: str
    func init(name: str, breed: str) {
        this.name = name
        this.breed = breed
    }
    func fetch(item: str) -> str => `${this.name} fetched ${item}`
}

class Cat : Animal {
    func init(name: str) { this.name = name }
}

func handle(pet: Animal) -> str {
    # 1. Runtime type check with automatic flow-sensitive narrowing
    if pet is Dog {
        return pet.fetch("ball")
    }

    # 2. Safe optional downcast (`as?` -> `Cat?`)
    maybeCat = pet as? Cat
    if maybeCat.isSome() {
        return (maybeCat?.name ?: "") + " purrs"
    }

    # 3. Checked downcast (`as` throws catchable Error on mismatch)
    dog = pet as Dog
    return dog.breed
}
```

Unrelated class casts (such as `cat as Dog` or `cat is Dog` when `cat` has static type `Cat`) are rejected at compile time with `E_INVALID_CAST`.

### JSON and Dynamic Map Boundaries

Unstructured JSON payloads stay isolated behind the `Json` type and extract directly into `up`'s everyday unboxed types (`int`, `float`, `str`, `bool`). Because JSON uses standard `int`, `float`, and `str` rather than forcing narrow bit-width casts, parsing and building payloads stays concise while business logic remains 100% unboxed:

```up
import json

doc = json.parse("{\"service\":\"api\",\"port\":8080,\"rate\":1.5,\"tls\":true}")

name: str = doc["service"] as str
port: int = (doc["port"] as? int) ?: 3000
rate: float = doc["rate"] as float
tls: bool = doc["tls"] as bool

if doc["port"] is int {
    print(name, port, rate, tls)
}

out = json.object()
out["ok"] = true
out["port"] = port
```

Floats in JSON (`1.5`) are not silently truncated by `as? int` (which returns `nil`) or `as int` (which throws a catchable cast error); extract as `float` first and truncate explicitly with `(doc["rate"] as float) as int` when desired.

## Collections and Fixed-Length Arrays

`up` separates growable lists (`List<T>`, also accepted via shorthand `[T]`) from length-constrained fixed arrays (`Array[T|N]`):

- `List<T>` grows and shrinks dynamically with `.push()` and `.pop()`.
- `Array[T|N]` enforces exact length `N` at compile time and rejects `.push()` or `.pop()`.
- Assigning or converting a `List<T>` into `Array[T|N]` (via `arr: Array[int|3] = xs`, `xs.to<Array[int|3]>()`, or `xs.toArray(3)`) automatically cuts extra elements when longer than `N` and zero-pads missing elements when shorter than `N`.
- Converting back with `arr.to<List<int>>()` produces a growable list copy.
- Reading a contiguous window without allocating a copy uses `arr.readN(offset, n)` (or `str.readN(offset, n)`), returning a 2 word register view (`Span<T>` / `StrSpan`).
- All container, buffer, and handle types follow strict PascalCase naming: `List<T>`, `Array[T|N]`, `Map<K, V>`, `Set<T>`, `Bytes`, `Span<T>`, `StrSpan`, `StrBuf`, `Weak<T>`, `Frozen<T>`, `UpFlow<T>`, `Side<T>`. Lowercase names such as `list<T>`, `array[T|N]`, `bytes`, `upflow<T>`, and `side<T>` are rejected at compile time (while `side` remains a statement/expression keyword and `bytes` remains the standard library module namespace).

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
- All keys in a map must share one hashable type: primitives (`int`, `float`, `bool`, `byte`), `str`, enums, or tuples of hashable types. Unhashable keys such as `List<int>` or `(int, List<int>)` are rejected at compile time with `E_UNHASHABLE_KEY`.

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

func main() {
    v = {a: 1, b: "hi"} as record
    typed: Map<{a: int, b: int}> = {a: 10, b: 20}
    p: Point = {x: 3, y: 4}
    print(v.a, typed.a, sumPoint(p))
}
```

## Built-in `enum` and `Weak<T>`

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

## Exhaustive `match` and Tagged Unions (`v0.4.0`)

[Tagged unions](https://en.wikipedia.org/wiki/Tagged_union) (`type Val = int | float | str`) live on the stack (`{ i8, i64 }`), while class unions (`type Shape = Circle | Rect`) reuse zero-overhead runtime `type_id` handles. The compiler enforces compile-time **exhaustiveness** (`E_NON_EXHAUSTIVE_MATCH`) on `match` over enums, unions, and `bool`:

```up
enum Color { Red, Green, Blue }
type Val = int | float | str

func describe(v: Val) -> str {
    return match v {
        n: int => `int:{n}`
        f: float => `float:{f}`
        s: str => `str:{s}`
    }
}

func colorId(c: Color) -> int {
    return match c {
        Color.Red => 1
        Color.Green => 2
        Color.Blue => 3
    }
}

func main() {
    x: Val = 42
    if x is int {
        print(describe(x), x + 8, colorId(Color.Blue))
    }
}
```

## Compile-Time Error Guarantees with `no`

Alongside runtime `assert cond, "msg"`, `no` declares that a specific preventable error category cannot occur from that point onward in the current block:

```up
func safeDiv(a: int, b: int) -> int {
    no DivideByZeroError, b != 0
    return a / b
}
```

You can also group errors (`no (DivideByZeroError, ThrowError), "safe"` or `no ErrA | ErrB`). External or OS-level failures such as `OutOfMemoryError`, `IoError`, `NetworkError`, and `OsError` cannot be guaranteed away and are rejected if passed to `no`.
