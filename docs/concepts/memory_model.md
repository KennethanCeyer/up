# Memory Model

`up` manages heap memory without a garbage collector and without reference counting. Every heap allocation is owned by the lexical `{ ... }` block in which it is created, and the runtime reclaims that allocation as soon as control leaves the block. Because lifetimes follow the block structure already written in the source code, developers can see where memory is allocated and where it is freed simply by reading the braces.

## Lexical Blocks as Lifetime Boundaries

Every `{ ... }` block in `up` defines a scope frame on a thread-local scope stack. Function bodies, `if` branches, loop iterations, and standalone brace blocks all behave the same way. Whenever a class instance, list, map, or dynamic string is allocated on the heap, the runtime records its slot in the currently active scope frame.

When execution leaves that block, either by reaching the closing `}` or by jumping out via `return`, `break`, `continue`, or `throw`, the runtime walks the frame's allocations in reverse creation order, invokes any `deinit()` hook, and frees the memory right away.

```up
class Packet {
    size: int
    func init(size: int) { this.size = size }
    func deinit() { print("freed packet:", this.size) }
}

func main() {
    print("before block:", mem_live())
    {
        p1 = Packet(64)
        p2 = Packet(128)
        print("inside block:", p1.size, p2.size, "live:", mem_live())
    }
    # Both p2 and p1 are destroyed in reverse order before this line runs.
    print("after block:", mem_live())
}
```

Running this program prints `before block: 0`, then `inside block: 64 128 live: 2`, followed by `freed packet: 128`, `freed packet: 64`, and finally `after block: 0`. No manual `free` call is required, and no background collector waits for a pause window.

The same rule applies to loop bodies and standalone blocks inside long-running functions. Wrapping temporary work in `{ ... }` keeps peak memory flat across millions of iterations.

```up
func sum_batches() -> int {
    total = 0
    for round in range(100) {
        buf = list_fill(256, round)
        total += buf[0]
        # `buf` is released at the end of each iteration.
    }
    print("after loop live:", mem_live())
    return total
}
```

Because each iteration has its own scope frame, `buf` never accumulates across rounds, and `mem_live()` is `0` as soon as the loop ends.

## Extending Lifetimes with Scope Promotion

Restricting values strictly to the block that constructed them would make it hard to build objects in helper functions or populate state conditionally. Whenever a heap value moves to a longer-lived destination, the compiler emits an automatic scope promotion (`up_promote`) that transfers ownership to the destination's enclosing scope.

Promotion happens in three everyday situations: assigning a local value to an outer variable, storing a value inside a field or collection owned by an outer scope, and returning a value from a function. Any child handles reachable from that value are promoted along with it in a single graph walk, so the returned structure stays completely intact while unrelated temporary values are still freed on block exit.

```up
class Config {
    host: str
    port: int
    func init(host: str, port: int) {
        this.host = host
        this.port = port
    }
}

func build_config(prod: bool) -> Config {
    scratch = list_fill(512, 1)
    if prod {
        return Config("api.prod.internal", 443)
    }
    return Config("localhost", 8080)
    # `scratch` is released when `build_config` returns; the returned Config is promoted to the caller.
}

func main() {
    active: Config? = nil
    {
        temp_buf = list_fill(1024, 0)
        cfg = build_config(true)
        active = cfg
    }
    # `temp_buf` is already gone. `active` survived because assigning `active = cfg` promoted it to `main`.
    print(active.host, active.port, "live:", mem_live())
}
```

At the end of the inner `{ ... }` block in `main`, `temp_buf` is destroyed immediately, while `cfg` has already been promoted to `main`'s scope by the assignment to `active`. When you need to lift a handle up by one scope explicitly without assigning it to an outer variable yet, you can write `up handle`.

## Early Reclamation with Overwrite Free and `drop`

Waiting until the closing `}` is not always ideal when a variable is repeatedly replaced inside a single scope. To avoid holding dead values until scope exit, every slot tracks a single-bit unique flag.

When a heap value is created and bound to one variable, its unique bit is set. If that variable is overwritten with a new value, the runtime sees that no other binding aliases the old handle and frees the old object immediately. Once a handle is copied into a second variable or stored in another container, the unique bit is cleared; overwriting one alias leaves the object alive until its owning scope exits.

```up
class Buffer {
    id: int
    func init(id: int) { this.id = id }
    func deinit() { print("reclaimed buffer:", this.id) }
}

func main() {
    # Unique handle: overwriting frees Buffer(1) right away.
    cur = Buffer(1)
    cur = Buffer(2)
    print("after unique overwrite, live:", mem_live())

    # Shared handle: copying `cur` into `alias` clears the unique bit.
    alias = cur
    cur = Buffer(3)
    print("alias still valid:", alias.id, "live:", mem_live())
}
```

In the first half of `main`, `Buffer(1)` is destroyed the moment `cur = Buffer(2)` runs, so `mem_live()` stays at `1`. In the second half, `alias = cur` marks `Buffer(2)` as shared, so replacing `cur` with `Buffer(3)` keeps `alias` valid and `mem_live()` is `2` until `main` finishes.

When you want to release a specific handle before its block closes, call `drop(x)`. Calling `drop` runs `deinit()`, frees the backing memory, and invalidates the handle right at that line.

## Runtime Safety with Generational Handles

Allowing explicit `drop(x)` and early overwrite reclamation raises an obvious question: what happens if another part of the program holds a copy of a handle after its memory has been freed?

Every heap value in `up` is represented as a 64-bit generational handle. The low 32 bits store an index into a thread-local slot table of compact 32-byte entries, and the high 32 bits hold a generation counter whose top bit indicates whether the slot is live. When an object is destroyed, the runtime clears the live bit, increments the generation counter, and returns the slot to a freelist so subsequent allocations can reuse it safely.

```up
class Session {
    token: str
    func init(token: str) { this.token = token }
}

func main() {
    s = Session("abc")
    stale = s
    drop(s)
    # Dereferencing `stale.token` traps immediately with a generation mismatch error,
    # reporting the exact file, line, column, and stacktrace.
    print("s alive:", is_alive(s), "stale alive:", is_alive(stale))
}
```

On every dereference, the runtime checks that the slot index is in bounds and compares the handle's 32-bit generation word against the slot's current generation word. Even if the slot index has already been reused by a newer object, the generation numbers no longer match, and execution stops cleanly with a file, line, column, and stacktrace before any stale memory read can occur.

## Guaranteed Cleanup with `out` and `with`

Heap memory is only part of resource management; files, sockets, locks, and temporary state often need cleanup logic attached to a specific block. The `out` statement registers code that runs in reverse (LIFO) order whenever the enclosing block exits, covering normal fallthrough, early `return`, and thrown errors. Both single-line and brace-block forms work:

```up
func write_log(steps: list<str>) {
    out steps.push("close_outer")
    out {
        steps.push("close_inner")
    }
    steps.push("work")
}
```

Each `out` block runs inside its own exception guard. If an inner cleanup handler throws an error while closing a resource, every outer `out` handler still runs so earlier resources are not leaked.

For objects that follow an acquire-and-close lifecycle, `with` binds the resource, guarantees `close()` on block exit, and supports inline lifecycle hooks and destructuring in the `as` clause:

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

The `as` binding accepts tuple (`as a, b`), list (`as [head, ...rest]`), and object (`as { _, fd }`) destructuring patterns directly.

## Static Immutability with `Frozen<T>`

Scope ownership controls when memory is freed, while `Frozen<T>` controls whether a value can be mutated at all. Calling `freeze(expr)` produces a new value with the static type `Frozen<T>` checked during type checking.

```up
nums = [1, 2, 3]
ro = freeze(nums)    # type: Frozen<list<int>>
print(ro[0], is_frozen(ro))
```

Attempting to push, assign into, or modify fields on a `Frozen<list<T>>`, `Frozen<Map<K, V>>`, or frozen class instance is rejected at compile time. Producing a distinct static type keeps immutability visible in function signatures and lets the type checker verify read-only access in constant time without tracking mutable-to-immutable state transitions across branches.

## Related Examples

- [examples/memory/block_lifetime.up](../../examples/memory/block_lifetime.up)
- [examples/memory/scope_ownership.up](../../examples/memory/scope_ownership.up)
- [examples/memory/unique_free.up](../../examples/memory/unique_free.up)
- [examples/errors/out_cleanup.up](../../examples/errors/out_cleanup.up)
- [examples/io/with_statement.up](../../examples/io/with_statement.up)
- [examples/io/with_hooks_destructure.up](../../examples/io/with_hooks_destructure.up)
- [examples/variables/freeze.up](../../examples/variables/freeze.up)
