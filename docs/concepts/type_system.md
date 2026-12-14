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

`up` separates growable lists (`list<T>`, also accepted via shorthand `[T]`) from length-constrained fixed arrays (`array[T|N]`):

- `list<T>` grows and shrinks dynamically with `.push()` and `.pop()`.
- `array[T|N]` enforces exact length `N` at compile time and rejects `.push()` or `.pop()`.
- Assigning or converting a `list<T>` into `array[T|N]` (via `arr: array[int|3] = xs`, `xs.to<array[int|3]>()`, or `xs.toArray(3)`) automatically cuts extra elements when longer than `N` and zero-pads missing elements when shorter than `N`.
- Converting back with `arr.to<list<int>>()` produces a growable list copy.
- Reading a contiguous window without allocating a copy uses `arr.readN(offset, n)` (or `str.readN(offset, n)`), returning a 2-word register view (`Span<T>` / `StrSpan`).

```up
xs: list<int> = [10, 20, 30, 40, 50]
cut: array[int|3] = xs              # [10, 20, 30]
pad: array[int|5] = [7, 8]          # [7, 8, 0, 0, 0]
window = cut.readN(1, 2)            # zero-copy Span<int> view: [20, 30]
grown = cut.to<list<int>>()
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
