# Memory Model

`up` reclaims heap memory without a tracing garbage collector and without reference counting. The memory engine combines four mechanisms: lexical block lifetimes, automatic scope promotion, immediate reclamation via 1-bit uniqueness and detached micro-regions, and non-owning generational `Weak<T>` handles.

Because no background collector scans the heap and no atomic reference counts run on every copy, release timing stays deterministic and predictable. At the same time, every heap access checks a generation counter so dangling handles trap cleanly rather than corrupting memory.

## Lexical Blocks as Lifetime Boundaries

Every `{ ... }` block defines a scope frame on a thread-local scope stack. Function bodies, `if` branches, loop iterations, and standalone brace blocks all use the same mechanism. When a class instance, `list`, `Map`, or dynamic `str` is allocated, the runtime records it in the currently active scope frame.

When control leaves the block through normal fallthrough, `return`, `break`, `continue`, or `throw`, the runtime tears down the frame in reverse creation order, invokes any `deinit()` hook, and frees the backing memory immediately.

```up
class Packet {
    size: int
    func init(size: int) { this.size = size }
    func deinit() { print("freed packet:", this.size) }
}

func main() {
    print("before block:", memLive())
    {
        p1 = Packet(64)
        p2 = Packet(128)
        print("inside block:", p1.size, p2.size, "live:", memLive())
    }
    # Both p2 and p1 are destroyed in reverse order before this line runs.
    print("after block:", memLive())
}
```

Loop iterations follow the same rule. Allocations created inside a loop body that do not escape to an outer scope are released at the end of every iteration, keeping peak memory flat across long loops.

## Scope Promotion and Direct Escape

Values created inside a helper function or inner block often need to outlive that block. Whenever a heap value is assigned to an outer variable, stored in an outer container, or returned from a function, the runtime invokes `up_promote` to move the value and its reachable subgraph into the destination's scope.

```up
class Config {
    host: str
    port: int
    func init(host: str, port: int) {
        this.host = host
        this.port = port
    }
}

func buildConfig(prod: bool) -> Config {
    scratch = listFill(512, 1)
    if prod {
        return Config("api.prod.internal", 443)
    }
    return Config("localhost", 8080)
}
```

In `buildConfig`, `scratch` is released when the function returns while the returned `Config` moves to the caller's scope. For pure constructor helpers that only return freshly allocated values (such as recursive tree builders), the static optimizer applies direct-escape allocation so the objects are allocated directly into the caller's scope without pushing an intermediate scope frame.

## Immediate Reclamation, Last-Use Move, and Detached Micro-Regions

Relying only on lexical scope exit would let memory accumulate inside long-lived scopes such as server loops or persistent caches. `up` handles long-lived updates at three levels without introducing reference counting:

1. **1-bit uniqueness and last-use move**: Every freshly allocated slot starts with a 1-bit `unique` flag set. When a variable, class field, `list` slot, or `Map` entry is overwritten, the runtime frees the displaced object and its unique children right away. When a local variable is passed to an outer container or field at its last use in a block (for example `tmp = Node(i); cache["hot"] = tmp`), the compiler transfers sole ownership directly without clearing the `unique` bit. Calling `list.pop()` on an outer list demotes a unique popped element back into the caller's current scope so loop-local pops free on iteration exit.
2. **Detached micro-regions for strong cycles**: If a subgraph built inside a block, loop, or helper contains mutual strong references (such as `parent.child = child; child.parent = parent` or a DOM/AST cyclic mesh), its `unique` bit is cleared. When that subgraph is stored into a long-lived `Map` entry or outer variable, the runtime isolates it inside a detached micro-region rather than flattening it into the outer lexical scope. Overwriting or deleting that `Map` entry (or overwriting the outer variable) destroys the entire micro-region immediately, reclaiming both `parent` and `child` right on that line. If another outer variable extracts a node out of the entry before deletion (`escaped = m["k"].child`), `up_promote` lifts the escaped subgraph out of the micro-region into the outer scope so it stays valid.

Explicit manual `drop()` is discouraged (and flagged by `up lint`) because releasing a non-optional `T` mid-scope breaks the type contract that a value of type `T` stays valid while in scope. By contrast, a `{ ... }` block cannot exit while a synchronous child call is still on the stack, and any value stored into an outer scope is promoted before the block closes. When early release is needed, isolate the allocation inside a `{ ... }` block, clear an optional `T? = nil`, delete from a container, or hold a `Weak<T>` whose `.lock() -> T?` makes absence explicit in the type system.

```up
class Node {
    id: int
    left: Node?
    right: Node?
    func init(id: int) {
        this.id = id
        this.left = nil
        this.right = nil
    }
}

func main() {
    cache = Map<str, Node>()
    for i in range(1000) {
        parent = Node(i)
        child = Node(i * 10)
        parent.left = child
        child.right = parent
        cache["hot"] = parent
    }
    # Only the Map and the latest (parent, child) cycle remain live (3 objects total).
    print("live:", memLive())
    cache.delete("hot")
    print("after delete:", memLive())
}
```

## Non-Owning Generational `Weak<T>`

Some patterns intentionally avoid keeping targets alive: event observer lists, weak caches, and secondary index maps. Because every handle in `up` already carries a `(slot_idx, generation)` pair, `Weak<T>` requires no heap control block and no reference counter.

- `weak(x)` creates a `Weak<T>` without promoting `x` and without clearing `x`'s `unique` bit.
- `w.isAlive()` checks the slot's live flag and 32-bit generation counter.
- `w.lock()` returns `T?` if the target is still alive, or `nil` if the target has been reclaimed (including after the slot index has been reused by a newer object).

```up
func main() {
    observers = list<Weak<Node>>()
    {
        listener = Node(1)
        observers.push(weak(listener))
        print("inside:", observers[0].isAlive())
    }
    # `listener` was freed when the inner block exited; the observer list did not pin it.
    print("outside:", observers[0].isAlive(), observers[0].lock() == nil)
}
```

## Runtime Verification via Generational Handles

Every managed heap object is referenced through a 64-bit generational handle. The low 32 bits index a thread-local slot table of 32-byte entries, and the high 32 bits hold a generation counter whose top bit marks liveness. Destroying a slot clears the live bit, increments the generation counter, and returns the slot index to a freelist for reuse.

On dereference, the runtime verifies that the slot index is in bounds, that the generation matches, and that the dynamic type matches (or is a subtype of) the expected type. Even after aggressive slot reuse (ABA scenarios), a stale handle fails the generation check and stops execution with a file, line, column, and stacktrace.

## Known Boundaries and Engineering Tradeoffs

Every memory strategy without tracing GC and without reference counting has clear boundaries that developers should understand upfront:

- **Same-scope multi-root sharing**: If a single object is stored simultaneously into two independent strong containers at the same long-lived scope depth without using `Weak<T>` for the secondary index, its `unique` bit is cleared and its ownership lifts to that shared scope. Deleting from both containers leaves the object alive until that enclosing scope exits. Using `Weak<T>` on secondary indices or enclosing request work in `{ ... }` blocks avoids this retention cleanly.
- **Parallel heap access**: The current runtime stores slots on thread-local tables to avoid lock contention during allocation and dereference. Cross-thread sharing of mutable heap values uses channels (`pipe`), `atomic` primitives, or explicit synchronization while shared cross-thread heap handles are under active development.
- **Slot indirection cost**: Checking generational safety on class handles requires an indirection through the 32-byte slot table.

## Guaranteed Cleanup (`out`, `with`) and Immutability (`Frozen<T>`)

For non-memory resources such as files, sockets, and locks, `out` registers LIFO cleanup actions on block exit (covering normal exit, early `return`, and thrown errors), and `with` binds resources with automatic `close()` and inline lifecycle hooks.

```up
func writeLog(steps: list<str>) {
    out steps.push("closeOuter")
    out {
        steps.push("closeInner")
    }
    steps.push("work")
}
```

To enforce read-only access statically, `freeze(expr)` returns a distinct `Frozen<T>` type verified during type checking so mutations on frozen lists, maps, or class instances are rejected at compile time.

## Gate Verification and Examples

All of the behaviors above—including strong parent-child cycles, DOM/AST cyclic meshes, nested container churn, re-entrant `deinit()`, partial constructor throws, self-assignment, ABA slot-reuse traps, and `Weak<T>`—are continuously enforced by [tests/memory_gate_test.up](../../tests/memory_gate_test.up).

- [examples/memory/block_lifetime.up](../../examples/memory/block_lifetime.up)
- [examples/memory/scope_ownership.up](../../examples/memory/scope_ownership.up)
- [examples/memory/unique_free.up](../../examples/memory/unique_free.up)
- [examples/errors/out_cleanup.up](../../examples/errors/out_cleanup.up)
- [examples/io/with_statement.up](../../examples/io/with_statement.up)
- [examples/variables/freeze.up](../../examples/variables/freeze.up)
