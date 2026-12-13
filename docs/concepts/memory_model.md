# Memory Model

`up` reclaims heap memory without a tracing garbage collector and without reference counting. The memory engine combines four mechanisms: lexical block lifetimes, automatic scope promotion, immediate reclamation via 1-bit uniqueness and detached micro-regions, and non-owning generational `Weak<T>` handles.

Because no tracing collector scans the global heap and no atomic reference counts run on every copy, release timing stays deterministic (note that promoting or freeing a large object graph still incurs synchronous traversal cost on the calling thread). Ordinary heap handle dereferences validate a generation counter so dangling handles trap cleanly rather than corrupting memory, while zero-copy `Span<T>` and `StrSpan` views (`{ ptr, len }`) rely on compile-time borrow checking.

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

## Explicit Ownership Transfer (`take`)

When a child object needs to outlive its parent or move between two long-lived containers without entering shared-ownership mode, use `take(obj.field)` or `map.take(key)`.

- `take(obj.field)` loads the field value, clears `obj.field` to `nil` without destroying the moved value, and detaches the moved handle (along with its uniquely-owned children and dynamic strings) into the caller's current scope.
- `map.take(key)` removes `key` from the map and returns its stored value without destroying it, keeping `unique = 1` intact so subsequent moves and deletions reclaim memory immediately.
- For optional fields (`T?`) and maps with handle or `str` values, `take` returns an optional `T?` that must be explicitly unwrapped via `.expect(...)` or `.unwrapOr(...)` before binding to a non-optional `T` (flow-sensitive `if opt != nil` narrowing is not performed). For primitive scalar map values such as `Map<int, int>`, `take(key)` returns `int` (yielding `0` when the key is absent; check `map.has(key)` first when distinguishing a missing key from `0`).

```up
class Job {
    id: int
    tag: str
    child: Job?
    parent: Weak<Job>?
}

func handoff(parents: Map<str, Job>, queue: Map<str, Job>, i: int) {
    p = Job(i, `parent_${i}`, nil, nil)
    c = Job(i + 1, `child_${i}`, nil, nil)
    c.parent = weak(p)
    p.child = c
    parents["old"] = p

    # Move sole ownership of `child` into `queue` before deleting `old`
    queue["job"] = take(parents["old"].child).expect("child exists")
    assert parents.delete("old")          # frees `p` immediately; `c` stays alive
    assert !queue["job"].parent.isAlive()

    # Transfer `c` out of `queue` into a new parent
    next = Job(i + 2, `next_${i}`, nil, nil)
    moved = queue.take("job").expect("job exists")
    moved.parent = weak(next)
    next.child = moved
    parents["new"] = next
    assert parents.delete("new")          # frees both `next` and `c` immediately
}
```

Both `up` (self-hosted) and Go compiler backends support `take(obj.field)` and `map.take(key)` with zero residual handles (`memLive()`) immediately after deletion and zero residual dynamic strings (`memStrLive()`) once the `handoff` function returns.

## Runtime Verification via Generational Handles

Every managed heap object is referenced through a 64-bit generational handle. The low 32 bits index a thread-local slot table of 32-byte entries, and the high 32 bits hold a generation counter whose top bit marks liveness. Destroying a slot clears the live bit, increments the generation counter, and returns the slot index to a freelist for reuse.

On dereference, the runtime verifies that the slot index is in bounds, that the generation matches, and that the dynamic type matches (or is a subtype of) the expected type. Even after aggressive slot reuse (ABA scenarios), a stale handle fails the generation check and stops execution with a file, line, column, and stacktrace.

## Zero-Copy Borrowing (`Span<T>` and `StrSpan`)

For hot loops and parsers where allocating substrings or sublists is too expensive, `readN(offset, n)` returns a lightweight borrowed view (`StrSpan` for `str`, `Span<T>` for `list<T>` and `array[T|N]`). A view is represented as two machine words `{ ptr, len }` with zero heap allocation and zero runtime reference tracking.

Instead of requiring lifetime annotations (`'a`), the compiler tracks each view's source owner statically:

```up
func parseRequest(line: str) -> str {
    # Zero-copy borrowed views: no heap allocation
    method = line.readN(0, 4)
    target = line.readN(4, 12)
    if method.startsWith("GET ") {
        # Convert to an owned `str` when returning out of the function
        return target.toStr()
    }
    return ""
}

func sliceOwned(xs: list<int>) -> list<int> {
    # Borrow inside the function, then copy explicitly with .toList() to return
    view = xs.readN(1, 3)
    return view.toList()
}
```

Two compile-time rules keep every view valid without runtime overhead:

1. **No escaping the owner (`E_BORROW_ESCAPE`)**: a view derived from a local variable cannot be returned from a function, stored in a class field, pushed into a `list`/`Map`, or assigned to an outer variable whose scope outlives the owner. Use `.toStr()` on `StrSpan` or `.toList()` on `Span<T>` whenever an owned copy is needed.
2. **No mutating the owner while a view is still read (`E_BORROW_MUT`)**: while a view (or chained sub-view) has remaining reads ahead in the block or loop, mutating its owner (`push`, `pop`, element assignment, reassignment, or `drop`) is rejected at compile time. Once the view's last read has passed, mutating the owner is immediately allowed again:

```up
xs = [10, 20, 30, 40]
sp = xs.readN(1, 2)
total = sp[0] + sp[1]   # last use of `sp`
xs.push(50)             # valid: `sp` is no longer live
```

```up
xs = [10, 20, 30, 40]
sp = xs.readN(1, 2)
xs.push(50)             # compile error [E_BORROW_MUT]: `sp` is still used on the next line
print(sp[0])
```

## Coming from Python or Go

`up` is designed so Python and Go developers can write idiomatic code immediately without learning lifetime annotations, smart pointer wrappers (`Rc`, `Arc`, `RefCell`), or manual `malloc`/`free`.

Most everyday code works the same way as Python and Go:

- Ordinary local variables, class instances, lists, maps, and return values need no annotations; the compiler automatically promotes returned or stored values into the destination scope.
- `out expr` / `out { ... }` mirrors Go's `defer` (LIFO on block exit, early `return`, `break`, and `continue`).
- `with expr as r { ... }` mirrors Python's `with` and checks at compile time that `r` defines `close()` (`E_WITH_NO_CLOSE`).
- `up call(...)` / `down flow` mirrors Go's goroutines with structured joining.

Because `up` intentionally omits both GC and reference counting, there are five clear boundaries where the compiler guides you with an error code and hint:

| Pattern in Python / Go | Behavior in `up` | Recommended Pattern |
|---|---|---|
| Returning a slice of a local list (`xs[1:3]`) | `readN` returns a borrowed `Span<T>`; returning it directly fails with `E_BORROW_ESCAPE` | Call `.toList()` or `.toStr()` when returning or storing, and use `readN` for zero-copy local reads |
| Appending to a slice while holding a sub-slice view | Rejected with `E_BORROW_MUT` if the view is read after `push`/`pop` | Finish reading the view before mutating, or copy with `.toList()` |
| Passing a mutable object to a goroutine (`go fn(obj)`) | Rejected with `E_NOT_SENDABLE` because heap slots are thread-local | Pass scalar/`str` values to `up`, or transfer data over a `Pipe` |
| Launching a fire-and-forget goroutine | Rejected with `E_FLOW_UNHANDLED` | Settle every `upflow` with `down` or `down_all()` |
| Keeping a long-lived server loop with shared secondary indices | Storing one object in two long-lived maps pins it until the enclosing scope exits | Use `Weak<T>` for secondary indices/observers, `take(obj.field)` / `map.take(key)` for container-to-container handoffs, and `{ ... }` blocks for per-request work |

## Compile-Time Ownership, Borrow, and Lifetime Rules

`up` enforces view lifetimes, thread safety, linear flow consumption, and alias safety statically during compilation so zero-copy operations stay free of runtime overhead:

| Relationship | Ownership & Reclamation Model | Compile-Time Enforcement |
|---|---|---|
| Local temporary objects | Enclosing lexical scope | Scope elision only when proven non-allocating; unified builtin allocation effects |
| Sole-owned trees | Unique ownership (`unique = 1`) + last-use move / `take()` | `unique = 1` is preserved when fresh provenance, safe last-use move, or explicit `take(obj.field)` / `map.take(key)` transfer is proven statically; pure scalar statements and read-only helper calls keep local borrows intact |
| Cyclic graphs (DOM, AST, parent-child) | Detached micro-region | Internal edge updates keep the region alive; external root replacement or deletion destroys the entire micro-region |
| Parent back-pointers & secondary indices | Primary owner + `Weak<T>` | Read-only `.lock()` keeps `unique = 1`; `.lock()` followed by mutation, deletion, or escape marks shared consistently in both outer and inner scopes |
| Zero-copy views (`Span<T>`, `StrSpan`) | Lifetime-bound borrow (`{ ptr, i64 }`) | Returning local views, storing views in fields/containers/outer scopes (`E_BORROW_ESCAPE`), or mutating the borrowed owner/alias while a view is live (`E_BORROW_MUT`) are rejected at compile time |
| Cross-thread `upflow<T>` | Explicit value copy / ownership transfer | Only `Sendable` types (`int`, `float`, `bool`, `nil`, `str`, enums) may cross `up`/`down` boundaries (`E_NOT_SENDABLE`); flows are linearly checked for unhandled (`E_FLOW_UNHANDLED`) and double-consumed (`E_FLOW_CONSUMED`) errors |
| Manual `drop()` and `freeze()` | Static alias group tracking | Use-after-drop (`E_USE_AFTER_DROP`), double-drop (`E_DOUBLE_DROP`), and mutating `Frozen<T>` or its original alias (`E_FROZEN_MUT`) are rejected at compile time |

## Known Boundaries and Engineering Tradeoffs

Every memory strategy without tracing GC and without reference counting has clear boundaries that developers should understand upfront:

- **Same-scope multi-root sharing**: If a single object is stored simultaneously into two independent strong containers at the same long-lived scope depth without using `Weak<T>` for the secondary index, its `unique` bit is cleared and its ownership lifts to that shared scope. Deleting from both containers leaves the object alive until that enclosing scope exits. Using `Weak<T>` on secondary indices, explicit `take()` handoffs, or enclosing request work in `{ ... }` blocks avoids this retention cleanly.
- **Compiler implementation scope**: The self-hosted compiler (`src_up/` + `runtime/*.ll`) is the primary reference compiler for language memory safety guarantees, zero-copy `Span<T>` / `StrSpan` views, detached micro-region cycle reclamation, and the M:N work-helping `upflow` pool. The Go compiler (`go build`) serves as the bootstrap compiler and uses embedded IR with different runtime representation for views and detached micro-regions.
- **`.detach()` scope contract**: Calling `f.detach()` settles a linear `upflow` and discards its result, reclaiming any unclaimed payload and task box atomically with zero leaked bytes. In the self-hosted compiler, `upflow` tasks are registered on the enclosing **function scope** (`fnScope`), so inner `{ ... }` blocks exit without waiting on detached tasks, already-finished detached tasks are recycled immediately inside long-running loops, and any still-running detached task finishes before the enclosing function returns so thread-local task slabs stay safe. In the Go bootstrap compiler, `.detach()` detaches the underlying OS thread immediately so the submitting function can return before the background task completes.
- **Synchronous graph traversal cost**: While there are no global stop-the-world GC pauses, promoting or reclaiming a large cyclic or tree subgraph executes synchronously on the thread that triggers the overwrite or scope exit.
- **31-bit per-slot generation counter**: Ordinary heap handles check a 31-bit generation counter (plus 1 alive bit, skipping 0) on dereference. After 2,147,483,647 reuses of the exact same slot index, generation numbers wrap; `Span<T>` / `StrSpan` views carry `{ ptr, len }` without runtime generation tags and rely on compile-time borrow checking.
- **Parallel heap access**: The current runtime stores slots on thread-local tables to avoid lock contention during allocation and dereference. Passing dynamic `str` values across `up` clones a task-owned copy cleaned up on task exit, while heap handles and `Weak<T>` are rejected across thread boundaries with `E_NOT_SENDABLE`.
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

- [tests/memory_gate_test.up](../../tests/memory_gate_test.up): 30-case production memory gate covering ownership, aliasing, cycles, `Weak<T>`, `out`/`with`/`try`, compile-time rejections, and runtime traps.
- [tests/memory_stress_test.up](../../tests/memory_stress_test.up): 300,000-iteration scaling stress and adversarial non-leak safety suite verifying constant `memLive()`, `memStrLive()`, `memScopeSlots()`, `memScopeRegions()`, and `mapCap()`.
- [tests/long_running_retention_test.up](../../tests/long_running_retention_test.up): long-running server retention suite covering fixed-size order books, semantic equivalence across helper refactors, explicit `take()` handoffs, compiler error recovery, and LSP `didClose` cleanup.
- [tests/compile_safety_test.up](../../tests/compile_safety_test.up): dedicated compile-time negative test suite for `E_BORROW_ESCAPE`, `E_BORROW_MUT`, `E_NOT_SENDABLE`, `E_FLOW_UNHANDLED`, `E_FLOW_CONSUMED`, `E_USE_AFTER_DROP`, `E_DOUBLE_DROP`, `E_FROZEN_MUT`, and `E_WITH_NO_CLOSE`.
- [tests/diagnostics_and_spec_test.up](../../tests/diagnostics_and_spec_test.up): unified CLI/LSP diagnostic span, Unicode/UTF-16 range, Levenshtein `help:` suggestion, and specification parity suite.
- [tests/check_leaks.sh](../../tests/check_leaks.sh): LD-wrap (`malloc`/`calloc`/`realloc`/`free`) byte-level allocation verifier enforcing `0` leaked bytes at process exit.

- [examples/memory/block_lifetime.up](../../examples/memory/block_lifetime.up)
- [examples/memory/scope_ownership.up](../../examples/memory/scope_ownership.up)
- [examples/memory/unique_free.up](../../examples/memory/unique_free.up)
- [examples/memory/borrow_views.up](../../examples/memory/borrow_views.up)
- [examples/memory/weak_and_cycles.up](../../examples/memory/weak_and_cycles.up)
- [examples/errors/out_cleanup.up](../../examples/errors/out_cleanup.up)
- [examples/io/with_statement.up](../../examples/io/with_statement.up)
- [examples/variables/freeze.up](../../examples/variables/freeze.up)
