# Memory Model

`up` manages heap memory without a garbage collector and without reference counting. Instead, every heap allocation belongs to the lexical block that created it and is released deterministically when that block ends.

## Block Lifetimes and Scope Ownership

Every `{ ... }` block — a function body, an `if` branch, a loop iteration, or a standalone block — is a lifetime boundary. When execution leaves a block normally or through `return`, `break`, `continue`, or `throw`, the runtime calls `deinit()` on each owned object in reverse order and frees its memory immediately.

```up
func process() {
    kept: Session? = nil
    {
        scratch = list_fill(1024, 1)
        conn = Session("api.internal", 443)
        kept = conn
    }
    # `scratch` is already freed here.
    # `conn` was promoted to `process()` when assigned to `kept`.
    print(kept.host, mem_live())
}
```

When a value moves to an outer variable, a returned result, or a field on an outer object, the compiler emits an automatic scope promotion (`up_promote`) so the handle lives as long as its new owner. You can also lift a handle one scope up explicitly with `up handle`.

Each heap handle carries a 32-bit slot index and a 32-bit generation counter. Dereferencing a freed handle (`drop(x)`) traps immediately with a file, line, column, and stacktrace instead of silently reading stale memory.

## Early Release with `drop` and 1-Bit Unique Free

If you overwrite a variable or pass it to `drop(x)` before its block ends, the runtime checks a single shared bit on the slot. Unshared handles are freed on the spot without waiting for scope exit. Shared handles remain owned by their lexical scope until that scope exits.

## Guaranteed Cleanup with `out`

Use `out` to schedule cleanup code that runs in reverse (LIFO) order whenever the current block exits, including early returns and thrown errors. Both single-line and block forms are supported:

```up
func work(log: [str]) {
    out log.push("outer_closed")
    out {
        log.push("inner_closed")
    }
    log.push("body")
}
```

Each `out` handler runs inside its own exception guard. If an inner cleanup throws an error while closing a resource, every outer `out` handler still executes.

## Scoped Resources with `with`

The `with` statement binds a resource, runs `close()` automatically on exit, and supports inline lifecycle hooks and destructuring:

```up
with file.open("data.txt", "w") as f {
    f.write("hello\n")
}

with Resource("db")
    .add_init(() => print("open"))
    .add_deinit(() => print("close")) as r {
    print(r.name)
}
```

You can destructure tuples (`as a, b`), lists (`as [head, ...rest]`), and objects (`as { _, fd }`) directly in the `as` clause.

## Static Immutability with `Frozen<T>`

Calling `freeze(expr)` returns a static `Frozen<T>` value checked at compile time. Attempting to mutate a `Frozen<[T]>`, `Frozen<Map<K, V>>`, or frozen object is rejected before code generation, keeping type checking O(1) without tracking dynamic state changes across control flow.

```up
xs = [1, 2, 3]
ro = freeze(xs)    # type: Frozen<[int]>
print(ro[0], is_frozen(ro))
```
