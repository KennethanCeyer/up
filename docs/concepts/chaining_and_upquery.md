# Chaining, upquery, and Reactive Streams

`up` favors left-to-right method chaining for data transformation, type conversion, and formatting so expressions read in execution order.

## Conversion and Formatting Chains

Primitives, `str`, and `Bytes` support method chains directly:

```up
pi = 3.14159
print(pi.to_float(2))         # "3.14"
print((7).to_float(1))        # "7.0"
print("2.718".toFloat())      # 2.718
print(pi.to_int(), (42).to_str())

bs = "hello".to_bytes()       # Bytes (len 5)
b2 = "up!".to<Bytes>()        # generic .to<T>() chain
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

`upquery` provides declarative [SQL](https://en.wikipedia.org/wiki/SQL)- and [LINQ](https://en.wikipedia.org/wiki/Language_Integrated_Query)-style filtering, O(N + M) hash joins, left outer joins, cross joins, grouping, aggregations, multi-key stable sorting, deduplication, slicing, and ORM SQL pushdown directly over native LLVM 18 loops:

```up
top = from x in nums
      where x % 2 == 0
      orderby x desc
      skip 1
      take 3
      select x * 10
```

### Joins (`join`, `left join`, `cross join`, Multi-`from`)

Equi-joins (`on x.id == y.userId`) lower automatically to an O(N + M) hash join backed by scoped hash tables with 0-byte leaks. In a `left join`, the right-hand binding has optional type `T?` (`nil` when unmatched), composing naturally with `?.` and `??`:

```up
class User {
    id: int
    name: str
    dept: str
}

class Order {
    id: int
    userId: int
    amount: int
}

func main() {
    users = [User(1, "Alice", "eng"), User(2, "Bob", "eng"), User(3, "Carol", "sales")]
    orders = [Order(10, 1, 120), Order(11, 1, 80), Order(12, 2, 250)]

    # Inner hash join + left outer join + multi-key stable orderby
    rows = from u in users
           left join o in orders on u.id == o.userId
           orderby u.dept asc, u.name asc
           select u.name + ":" + str(o?.amount ?? 0)
    print(len(rows), rows[0], rows[3])
}
```

### Grouping, `having`, Aggregations, Multi-Key `orderby`, and `distinct`

Use `group <itemExpr> by <keyExpr> into <g>` or the shorthand `groupby <keyExpr> into <g>` with `having <predicate>`. Each group handle `g` (`UpQueryGroup<K, T>`) exposes `.key`, `.count()`, `.count(it => pred)`, `.sum(it => ...)`, `.avg(it => ...)`, `.min(it => ...)`, `.max(it => ...)`, and `.items()`. Composite tuple keys such as `(u.dept, o.year)` are supported natively:

```up
class Sale {
    dept: str
    amount: int
}

func main() {
    sales = [Sale("eng", 120), Sale("eng", 80), Sale("sales", 50), Sale("eng", 200)]

    summary = from s in sales
              groupby s.dept into g
              having g.count() >= 2
              orderby g.sum(it => it.amount) desc, g.key asc
              select g.key + "=" + str(g.sum(it => it.amount)) + "/" + str(g.min(it => it.amount)) + ".." + str(g.max(it => it.amount))

    depts = from s in sales orderby s.dept asc select distinct s.dept
    print(summary[0], len(depts), depts[0], depts[1])
}
```

### ORM SQL Pushdown (`@upqueryProvider`)

Annotate a query source class (such as an ORM `Table<T>` / `DbSet<T>` / `Query<T>`) with `@upqueryProvider`. When `from u in source ...` targets a `@upqueryProvider`, the compiler type-checks every clause against the model type `T` at compile time, captures outer runtime variables as indexed parameters (preventing SQL injection), and lowers the clauses directly into provider builder calls (`upqueryBegin`, `upqueryJoin`, `upqueryParam`, `upqueryWhere`, `upqueryGroupBy`, `upqueryHaving`, `upqueryOrderBy`, `upqueryDistinct`, `upquerySkip`, `upqueryTake`, `upquerySelect`) or single-shot `upqueryPlan(planJson, params)` without loading table rows into memory:

```up
class Account {
    id: int
    tier: str
}

class SqlPlan {
    sql: str
    paramCount: int
}

class QueryBuilder {
    table: str
    whereJson: str
    paramCount: int

    func init(table: str) {
        this.table = table
        this.whereJson = ""
        this.paramCount = 0
    }

    func upqueryParam(idx: int, ty: str, val: str) -> QueryBuilder {
        this.paramCount += 1
        return this
    }

    func upqueryWhere(exprJson: str) -> QueryBuilder {
        this.whereJson = exprJson
        return this
    }

    func upquerySelect(selJson: str, selType: str) -> SqlPlan {
        return SqlPlan("SELECT " + selType + " FROM " + this.table + " WHERE " + this.whereJson, this.paramCount)
    }
}

@upqueryProvider
class Table<T> {
    name: str
    func init(name: str) { this.name = name }
    func upquerySource() -> str { return this.name }
    func upqueryBegin(alias: str) -> QueryBuilder { return QueryBuilder(this.name) }
}

func main() {
    accounts = Table<Account>("accounts")
    minId = 10
    plan = from a in accounts where a.id >= minId select a.tier
    print(plan.paramCount, plan.sql.startsWith("SELECT str FROM accounts"))
}
```

## Fused `.lazy()` and `.lazy().parallel(n)` Pipelines

Calling `.lazy()` fuses chained `.filter`, `.map`, `.skip`, `.take`, `.to_list`, `.sum`, `.count`, `.first`, `.any`, `.all`, `.for_each`, and `.reduce` stages ([loop fusion](https://en.wikipedia.org/wiki/Loop_fission_and_fusion)) into a single native loop with 0 intermediate list allocations:

```up
sum = nums.filter { it > 5 }.map { it * 2 }.reduce(0) { acc, x => acc + x }
```

Adding `.parallel(workers)` dispatches the fused pipeline across `FlowPool(workers)`:

```up
squares = nums.filter { it % 2 == 0 }.map { it * it }
```

## Composable Filter & Transform Pipelines

Chain `.filter`, `.map`, and `.forEach` cleanly over typed lists with zero garbage collection:

```up
func main() {
    temps = [20, 25, 35, 40]
    alerts = temps
        .filter { it >= 30 }
        .map { it * 2 }
    print("alerts:", alerts[0], alerts[1])
}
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

func main() {
    ready = true
    if ready => print(square(6)) else => print(0)
}
```
