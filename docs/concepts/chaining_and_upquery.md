# Chaining, upquery, and Reactive Streams

`up` favors left-to-right method chaining for data transformation, type conversion, and formatting so expressions read in execution order.

## Conversion and Formatting Chains

Primitives, `str`, and `Bytes` support method chains directly:

```up
pi = 3.14159
print(pi.to_float(2))         # "3.14"
print((7).to_float(1))        # "7.0"
print("2.718".to_float(2))    # "2.72"
print(pi.to_int(), (42).to_str())

bs = "hello".to_bytes()       # Bytes (len 5)
b2 = "up!".to<bytes>()        # generic .to<T>() chain
print(bs.to<str>(), "42".to<int>(), pi.to<str>(2))
```

For inline error recovery on any expression, attach `.when_error<ErrorType>(err => fallback)` instead of wrapping a single call in a `try` block.

## Lambdas and Trailing Blocks

Short closures can be written as `x => x * 2`, `(a: int, b: int) => a + b`, or a trailing block `{ it * 2 }` with implicit `it`:

```up
total = [1, 2, 3, 4, 5]
    .filter { it % 2 == 1 }
    .map { it * it }
    .reduce(0) { acc, x => acc + x }
```

## SQL-Like `upquery` Expressions

`upquery` provides declarative [SQL](https://en.wikipedia.org/wiki/SQL)- and [LINQ](https://en.wikipedia.org/wiki/Language_Integrated_Query)-style filtering, sorting, slicing, and projection over lists of primitives or class instances:

```up
top = from x in nums
      where x % 2 == 0
      orderby x desc
      skip 1
      take 3
      select x * 10
```

## Fused `.lazy()` and `.lazy().parallel(n)` Pipelines

Calling `.lazy()` fuses chained `.filter`, `.map`, `.skip`, `.take`, `.to_list`, `.sum`, `.count`, `.first`, `.any`, `.all`, `.for_each`, and `.reduce` stages ([loop fusion](https://en.wikipedia.org/wiki/Loop_fission_and_fusion)) into a single native loop with 0 intermediate list allocations:

```up
sum = nums.lazy().filter { it > 5 }.map { it * 2 }.sum()
```

Adding `.parallel(workers)` dispatches the fused pipeline across `FlowPool(workers)`:

```up
squares = nums.lazy().parallel(4).filter { it % 2 == 0 }.map { it * it }.to_list()
```

## Reactive `watch` Variables and Streams

Prefixing a primitive declaration with `watch` lets listeners react whenever its value changes ([reactive programming](https://en.wikipedia.org/wiki/Reactive_programming)), without garbage collection. Chain `.stream()` to filter and transform updates before subscribing:

```up
watch temp = 20
temp.stream()
    .filter { it >= 30 }
    .map { it * 2 }
    .subscribe { v => print("alert:", v) }

temp = 25   # filtered out
temp = 35   # prints "alert: 70"
```

## Template Interpolation

Backtick template strings (`` `...` `` and multi-line ```` ```...``` ````) are the single unified interpolation syntax in `up`. They support `{expr}`, debug `{expr=}`, format specs `{val:.2f}`, and chained filters (`trim`, `upper`, `lower`, `default`, `pad_left`, `pad_right`, `replace`, `truncate`, `quote`, `len`, `repeat`). The legacy `f"..."` prefix is rejected at compile time (`E_DEPRECATED_FSTRING`):

```up
name = "  hello world  "
print(`{name|trim|upper} {name|trim|replace("world", "up")|quote}`)
```

## Single-Line Shorthand (`=>`)

When a body is a single statement or expression, `=>` avoids unnecessary braces across `func`, `get`/`set`, `if`/`else`, `while`, `for`, `with`, `try`/`catch`/`finally`, and `out expr`:

```up
func square(n: int) -> int => n * n
if ready => run() else => wait()
```
