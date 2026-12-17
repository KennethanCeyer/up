# Memory Model

In `up`, values free automatically when the `{ ... }` block that created them finishes, without a [tracing garbage collector](https://en.wikipedia.org/wiki/Tracing_garbage_collection), [reference counting](https://en.wikipedia.org/wiki/Reference_counting), or manual lifetime annotations. Underneath, the memory engine combines 4 mechanisms: [lexical scope](https://en.wikipedia.org/wiki/Scope_%28computer_science%29#Lexical_scope) lifetimes, automatic scope promotion, immediate reclamation via 1 bit uniqueness and detached micro-regions ([region-based memory management](https://en.wikipedia.org/wiki/Region-based_memory_management)), and non-owning generational `Weak<T>` ([weak reference](https://en.wikipedia.org/wiki/Weak_reference)) handles.

Because no tracing collector scans the global heap and no atomic reference counts run on every copy, release timing stays deterministic (note that promoting or freeing a large object graph still incurs synchronous traversal cost on the calling thread). Ordinary heap handle dereferences validate a generation counter so dangling handles trap cleanly rather than corrupting memory, while zero-copy `Span<T>` and `StrSpan` views (`{ ptr, len }`) rely on compile-time borrow checking.

## Lexical Blocks as Lifetime Boundaries

Every `{ ... }` block defines a scope frame on a thread-local scope stack. Function bodies, `if` branches, loop iterations, and standalone brace blocks all use the same mechanism. When a class instance, `List`, `Map`, or dynamic `str` is allocated, the runtime records it in the currently active scope frame.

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

In `buildConfig`, `scratch` is released when the function returns while the returned `Config` moves to the caller's scope. For pure constructor helpers that only return freshly allocated values (such as recursive tree builders), the static optimizer applies direct-escape allocation ([escape analysis](https://en.wikipedia.org/wiki/Escape_analysis)) so the objects are allocated directly into the caller's scope without pushing an intermediate scope frame.

## Container Overwrites, Evictions, and Strong Cycles

Lexical block exit handles short-lived allocations cleanly, but long-lived scopes (such as an event loop, a server main function, or a persistent `Map` cache) do not exit until the program finishes. If overwriting `cache["hot"]` left every displaced object attached to `main`'s scope, memory would grow without bound.

To reclaim displaced objects immediately without adding reference counters, `up` tracks ownership metadata directly inside a thread-local 32 byte slot table ([`runtime/core_runtime.ll`](../../runtime/core_runtime.ll)).

### Handle, Slot, Scope, and Micro-Region Layout

Every managed heap value in `up` is a 64 bit handle pointing into a 32 byte `UpSlot` entry:

```text
64 bit Handle (passed by value in a register)
 63     62                           32 31                            0
+------+------------------------------+------------------------------+
| live |       31 bit generation      |       32 bit slot index      |
+------+------------------------------+------------------------------+
                                                    |
                                                    v
UpSlot (exact 32 bytes in thread-local segmented table)
+---------------------+----------------------------------------------+
| pay0, pay1 (16 B)   | heap/slab32 ptr, or inline payload (<=16 B)  |
| gen (4 B)           | bit 31 = alive, bits 0..30 = generation      |
| owner_scope (4 B)   | > 0 : lexical scope depth (1, 2, 3, ...)     |
|                     | < 0 : detached micro-region ID (-1, -2, ...) |
| promote_mark (4 B)  | 32 bit epoch used for cycle-safe graph walk  |
| type_id (2 B)       | runtime type ID (user class or builtin)      |
| state (1 B)         | bit 0 = alive, bit 1 = destroying,           |
|                     | bit 2 = unique (1 bit sole ownership)        |
| kind (1 B)          | alloc kind (heap/slab32/inline16) + hooks    |
+---------------------+----------------------------------------------+
```

2 fields drive immediate reclamation:

- **`state` bit 2 (`unique`)**: Every freshly allocated slot starts with `unique = 1`, meaning only 1 strong reference owns it. If a second strong alias is kept live in the same scope, the compiler emits a mark that clears `unique` to `0`.
- **`owner_scope` sign**: A positive number (`1`, `2`, `3`, ...) attaches the slot to a lexical `{ ... }` frame (`UpScope`). A negative number (`-1`, `-2`, ...) attaches the slot to a **detached micro-region** (`UpRegion`), which is owned by a single container entry or outer variable instead of an enclosing `{ ... }` block.

With those 2 fields in place, the runtime handles overwrites, pops, and cyclic graphs across 4 concrete scenarios.

### 1. Immediate Overwrite Reclamation (`unique = 1`) and Last-Use Move

When a variable, class field, `List` slot, or `Map` entry is overwritten, the runtime checks the displaced slot's `unique` bit. If `unique == 1`, the runtime destroys the displaced object and recursively frees any of its children that also have `unique == 1` right on the assignment line.

To keep `unique == 1` across everyday helper variables, the compiler performs **last-use move analysis**: if a local variable is passed into a container or field and is never read again in that block, the compiler transfers sole ownership directly without clearing `unique`.

```up
class Entry {
    id: int
    func init(id: int) { this.id = id }
}

func main() {
    cache = Map<str, Entry>()       # scope 1 (main)
    for i in range(1000) {          # scope 2 (loop body)
        tmp = Entry(i)              # slot #2: owner_scope = +2, unique = 1
        cache["hot"] = tmp          # last use of `tmp` -> moves with unique = 1
    }
    print("live:", memLive())       # 2 objects total: `cache` + latest Entry(999)
}
```

Here is what happens inside the slot table between iteration `i = 0` and iteration `i = 1`:

```text
After i = 0:
  cache["hot"] ---> Slot #2 { Entry(0), owner_scope = +1, unique = 1 }

During i = 1 (cache["hot"] = Entry(1)):
  1. New Entry(1) allocated at Slot #3 { owner_scope = +2, unique = 1 }.
  2. up_gmap_set / up_overwrite sees old value Slot #2 has unique == 1.
  3. Slot #2 is freed immediately (alive = 0, gen += 1, returned to freelist).
  4. Slot #3 moves into cache["hot"] { owner_scope = +1, unique = 1 }.

After i = 1:
  cache["hot"] ---> Slot #3 { Entry(1), owner_scope = +1, unique = 1 }
  Live objects stay flat at 2 across all 1,000 iterations.
```

If another local variable keeps reading `tmp` after the store (for example `cache["hot"] = tmp; print(tmp.id)`), `tmp` is no longer a last-use move. In that case the compiler clears `unique` to `0` so the local read stays valid, and ownership lifts to the shared scope.

### 2. Demoting Popped Elements on `list.pop()`

A similar lifetime transition happens in reverse when a loop pops items out of a long-lived outer `List`. While an element lives in `queue` (scope 1), its `owner_scope` is `+1`. If `pop()` left `owner_scope` at `+1`, popped elements would pile up until `main()` exited.

Instead, `list.pop()` invokes `up_demote_from_container`: if the popped element has `unique == 1`, its `owner_scope` (along with its unique children) is moved down from the container's outer scope (`+1`) into the caller's active scope (`+2`).

```up
func drain(queue: List<Entry>) {    # queue lives in scope 1
    while len(queue) > 0 {          # scope 2 (loop iteration)
        item = queue.pop()          # item.owner_scope demoted: +1 -> +2
        # Process `item` here.
    }                               # scope 2 exits -> `item` is freed immediately
}
```

```text
Before pop():  queue[last] -> Slot #5 { owner_scope = +1 (outer), unique = 1 }
After pop():   item        -> Slot #5 { owner_scope = +2 (loop),  unique = 1 }
At end of '}' : Scope +2 tears down -> Slot #5 freed right away
```

### 3. Strong Cycles and Detached Micro-Regions (`owner_scope < 0`)

1 bit uniqueness alone cannot free a **strong [reference cycle](https://en.wikipedia.org/wiki/Circular_reference)** such as a parent and child pointing at each other (`parent.left = child; child.right = parent`) or a cyclic AST/DOM subgraph. Because both nodes hold strong pointers to each other, their `unique` bits are cleared to `0`, so the runtime cannot blindly free one node without checking the rest of the cycle.

If the runtime simply promoted `parent` and `child` into `main`'s lexical scope (`owner_scope = +1`), overwriting `cache["hot"]` in a loop would leak every old cycle until `main` returned.

To prevent that retention, `up` isolates the cyclic subgraph inside a **detached micro-region** (`UpRegion`) with a negative `owner_scope` (`-1`, `-2`, ...) owned exclusively by the container entry:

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
    cache = Map<str, Node>()        # scope 1
    for i in range(1000) {          # scope 2
        parent = Node(i)            # initially owner_scope = +2
        child = Node(i * 10)        # initially owner_scope = +2
        parent.left = child
        child.right = parent        # mutual cycle -> unique cleared to 0
        cache["hot"] = parent       # isolates {parent, child} in micro-region -1
    }
    # Only `cache` + the latest (parent, child) cycle remain live (3 objects total).
    print("live:", memLive())
    cache.delete("hot")             # destroys micro-region -1 in one batch
    print("after delete:", memLive())   # 1 object total (`cache`)
}
```

Step by step, here is what happens inside the runtime on each iteration:

```text
Step A: Inside loop body (scope +2), build the cycle
  Slot #10 { Node(0), owner_scope = +2, unique = 0 } <---+
       | left                                            | right
       v                                                 |
  Slot #11 { Node(0), owner_scope = +2, unique = 0 } ----+

Step B: Store `cache["hot"] = parent` (up_gmap_set -> up_overwrite)
  1. Runtime detects a non-unique subgraph leaving inner scope +2 into Map entry.
  2. Allocates detached micro-region R(-1) attached to cache["hot"].
  3. Runs cycle-safe DFS (stamping `promote_mark = ++epoch` on each visited slot)
     so the cycle terminates in O(edges) without looping forever.
  4. Moves both slots into R(-1):
       R(-1).slots = [ Slot #10, Slot #11 ]
       Slot #10.owner_scope = -1
       Slot #11.owner_scope = -1
  5. Scope +2 exits with nothing left to free.

Step C: Next iteration overwrites `cache["hot"]` (or calls `cache.delete("hot")`)
  1. Runtime reads evicted entry Slot #10 -> sees owner_scope == -1 (micro-region).
  2. Calls up_region_destroy(R(-1)):
     - Marks every slot in R(-1) as destroying, invokes deinit hooks, frees payloads.
     - Frees any dynamic strings owned by R(-1).
     - Recycles R(-1) ID onto the region freelist.
  3. Both Node(0) slots are reclaimed immediately on that line.
```

#### What If a Node Escapes Before Eviction?

Sometimes a program reads a node out of a cyclic cache entry and stores it in an outer variable before deleting the entry:

```up
func main() {
    cache = Map<str, Node>()
    {
        p = Node(1)
        c = Node(2)
        p.left = c
        c.right = p
        cache["k"] = p              # both p and c live in micro-region R(-1)
    }

    saved = cache["k"].left         # escape into scope +1 -> up_promote lifts c (and reachable p) out of R(-1)
    cache.delete("k")               # destroys R(-1), skipping slots already lifted to scope +1
    print("still valid:", saved.expect("node").id)
}
```

```text
Before `saved = cache["k"].left`:
  R(-1) owns: [ Slot(p), Slot(c) ]

During `saved = cache["k"].left`:
  up_promote walks from Slot(c) -> updates owner_scope from -1 to +1 (main)
  Scope +1 now owns: [ Slot(c), Slot(p) ]

During `cache.delete("k")`:
  up_region_destroy(R(-1)) skips any slot whose owner_scope != -1.
  `saved` remains completely valid and is freed when `main()` exits.
```

#### Breaking Non-Owning Back-Edges (`memory/strong-cycle`)

Even though detached micro-regions reclaim self-contained cycles on eviction, `up lint` proactively reports mutual strong class fields with `[memory/strong-cycle]`. Whenever a back-pointer (such as `child.parent`) only needs to inspect the parent and does not need to keep the parent alive, `up` guides you to replace the strong back-edge with `Weak<T>`. That keeps every node on the `unique = 1` fast path with 0 micro-region overhead:

```up
# Flagged by `up lint` [memory/strong-cycle]: both directions hold strong handles
class StrongTreeNode {
    id: int
    child: StrongTreeNode?
    parent: StrongTreeNode?         # strong back-edge clears `unique` to 0
}

# Recommended in `up`: parent owns child (`unique = 1`), child holds non-owning Weak<TreeNode>
class TreeNode {
    id: int
    child: TreeNode?
    parent: Weak<TreeNode>?         # non-owning back-edge keeps `unique = 1`
    func init(id: int) {
        this.id = id
        this.child = nil
        this.parent = nil
    }
}

func main() {
    cache = Map<str, TreeNode>()
    for i in range(1000) {
        p = TreeNode(i)
        c = TreeNode(i * 10)
        c.parent = weak(p)
        p.child = c
        cache["hot"] = p            # freed directly via unique = 1, no micro-region needed
    }
    cache.delete("hot")             # frees both p and c immediately
}
```

### 4. Shared Roots Across 2 Strong Containers

Detached micro-regions reclaim cycles that belong to a single owning container entry. If you intentionally store the **same** object strongly in 2 independent long-lived containers at the same scope depth, neither container owns it exclusively:

```up
# Retention pitfall: both maps hold strong references at scope +1 -> `unique` becomes 0
primary = Map<str, Entry>()
secondary = Map<str, Entry>()
e = Entry(42)
primary["a"] = e
secondary["b"] = e                  # shared at scope +1; deleting from primary will not free `e` yet
```

Depending on intent, `up` guides you to prevent shared-root retention in 1 of 2 ways:

1. **Keep 1 owner and make the secondary index `Weak<T>`** (when both maps need to read the object while the primary map owns its lifetime):

```up
primary = Map<str, Entry>()
secondary = Map<str, Weak<Entry>>()
{
    e = Entry(42)
    secondary["b"] = weak(e)        # non-owning: does NOT clear `unique`
    primary["a"] = e                # sole strong owner: keeps unique = 1
}
primary.delete("a")                 # frees Entry(42) immediately; secondary["b"].isAlive() is now false
```

2. **Transfer ownership explicitly with `take()`** (when the object is moving from one container to another):

```up
staging = Map<str, Entry>()
active = Map<str, Entry>()
staging["a"] = Entry(42)
active["b"] = staging.take("a").expect("entry exists")  # moves with unique = 1 intact
active.delete("b")                                      # frees Entry(42) immediately
```

### Why Manual `drop()` Is Discouraged (`memory/avoid-manual-drop`)

Explicit manual `drop()` is discouraged (flagged by `up lint` as `[memory/avoid-manual-drop]`, and rejected by the compiler with `E_USE_AFTER_DROP` / `E_DOUBLE_DROP` if accessed again) because freeing a non-optional `T` mid-scope breaks the invariant that a variable of type `T` stays valid until its block ends:

```up
# Avoid: flagged by `up lint` [memory/avoid-manual-drop] and fails with E_USE_AFTER_DROP on reuse
func bad() {
    buf = Entry(1)
    drop(buf)
    print(buf.id)                   # compile error [E_USE_AFTER_DROP]
}
```

Instead of calling `drop()`, `up` guides you to express early release through the type system and lexical blocks:

```up
# 1. Isolate temporary allocations in a `{ ... }` block (freed deterministically at `}`)
func scopedRelease() {
    {
        buf = Entry(1)
        print(buf.id)
    }                               # `buf` is freed here before the next step runs
}

# 2. Use an optional `T?` and clear it with `nil` (compiler forces nil handling before reuse)
func optionalRelease() {
    conn: Entry? = Entry(1)
    print(conn.expect("open").id)
    conn = nil                      # frees Entry(1) immediately; `conn` is now explicitly nil
}

# 3. Evict from an owning container (or hold a `Weak<T>` observer with `.lock() -> T?`)
func containerRelease() {
    sessions = Map<str, Entry>()
    sessions["s1"] = Entry(1)
    observer = weak(sessions["s1"])
    sessions.delete("s1")           # frees Entry(1) immediately
    assert observer.lock() == nil   # absence is explicit in the type system
}
```

## Non-Owning Generational `Weak<T>`

Some patterns intentionally avoid keeping targets alive: event observer lists, weak caches, and secondary index maps. Because every handle in `up` already carries a `(slot_idx, generation)` pair, `Weak<T>` requires no heap control block and no reference counter.

- `weak(x)` creates a `Weak<T>` without promoting `x` and without clearing `x`'s `unique` bit.
- `w.isAlive()` checks the slot's live flag and 32 bit generation counter.
- `w.lock()` returns `T?` if the target is still alive, or `nil` if the target has been reclaimed (including after the slot index has been reused by a newer object).

```up
func main() {
    observers = List<Weak<Node>>()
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

When a child object needs to outlive its parent or move between 2 long-lived containers without entering shared-ownership mode, use `take(obj.field)` or `map.take(key)`.

- `take(obj.field)` loads the field value, clears `obj.field` to `nil` without destroying the moved value, and detaches the moved handle (along with its uniquely-owned children and dynamic strings) into the caller's current scope.
- `map.take(key)` removes `key` from the map and returns its stored value without destroying it, keeping `unique = 1` intact so subsequent moves and deletions reclaim memory immediately.
- For optional fields (`T?`) and maps with handle or `str` values, `take` returns an optional `T?` that must be explicitly unwrapped via `.expect(...)` or `.unwrapOr(...)` before binding to a non-optional `T` ([flow-sensitive typing](https://en.wikipedia.org/wiki/Flow-sensitive_typing) `if opt != nil` narrowing is not performed). For primitive scalar map values such as `Map<int, int>`, `take(key)` returns `int` (yielding `0` when the key is absent; check `map.has(key)` first when distinguishing a missing key from `0`).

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

Both `take(obj.field)` and `map.take(key)` leave zero residual handles (`memLive()`) immediately after deletion and zero residual dynamic strings (`memStrLive()`) once the `handoff` function returns.

## Runtime Verification via Generational Handles

Every managed heap object is referenced through a 64 bit generational handle. The low 32 bits index a thread-local slot table of 32 byte entries, and the high 32 bits hold a generation counter whose top bit marks liveness. Destroying a slot clears the live bit, increments the generation counter, and returns the slot index to a freelist for reuse.

On dereference, the runtime verifies that the slot index is in bounds, that the generation matches, and that the dynamic type matches (or is a subtype of) the expected type. Even after aggressive slot reuse ([ABA problem](https://en.wikipedia.org/wiki/ABA_problem) scenarios), a stale handle fails the generation check and stops execution with a file, line, column, and stacktrace.

## Zero-Copy Borrowing (`Span<T>` and `StrSpan`)

For hot loops and parsers where allocating substrings or sublists is too expensive, `readN(offset, n)` returns a lightweight [zero-copy](https://en.wikipedia.org/wiki/Zero-copy) borrowed view (`StrSpan` for `str`, `Span<T>` for `List<T>` and `Array[T|N]`). A view is represented as 2 machine words `{ ptr, len }` with 0 heap allocation and 0 runtime reference tracking.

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

func sliceOwned(xs: List<int>) -> List<int> {
    # Borrow inside the function, then copy explicitly with .toList() to return
    view = xs.readN(1, 3)
    return view.toList()
}
```

2 compile-time rules keep every view valid without runtime overhead:

1. **No escaping the owner (`E_BORROW_ESCAPE`)**: a view derived from a local variable cannot be returned from a function, stored in a class field, pushed into a `List`/`Map`, or assigned to an outer variable whose scope outlives the owner. Use `.toStr()` on `StrSpan` or `.toList()` on `Span<T>` whenever an owned copy is needed.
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

When you do need to mutate `xs` while preserving the sliced elements afterward, materialize an owned copy with `.toList()` (or `.toStr()` for `StrSpan`) before mutating:

```up
xs = [10, 20, 30, 40]
saved = xs.readN(1, 2).toList()     # owned copy detached from `xs`
xs.push(50)                         # valid: no live borrow on `xs`
print(saved[0])                     # 20
```

## Coming from Python or Go

`up` is designed so Python and Go developers can write idiomatic code immediately without learning lifetime annotations, smart pointer wrappers (`Rc`, `Arc`, `RefCell`), or manual `malloc`/`free`.

Most everyday code works the same way as Python and Go:

- Ordinary local variables, class instances, lists, maps, and return values need no annotations; the compiler automatically promotes returned or stored values into the destination scope.
- `out expr` / `out { ... }` mirrors Go's `defer` (LIFO on block exit, early `return`, `break`, and `continue`).
- `with expr as r { ... }` mirrors Python's `with` and checks at compile time that `r` defines `close()` (`E_WITH_NO_CLOSE`).
- `up call(...)` / `down flow` mirrors Go's goroutines with structured joining.

Because `up` intentionally omits both GC and reference counting, there are 5 clear boundaries where the compiler guides you with an error code and hint:

| Pattern in Python / Go | Behavior in `up` | Recommended Pattern |
|---|---|---|
| Returning a slice of a local list (`xs[1:3]`) | `readN` returns a borrowed `Span<T>`; returning it directly fails with `E_BORROW_ESCAPE` | Call `.toList()` or `.toStr()` when returning or storing, and use `readN` for zero-copy local reads |
| Appending to a slice while holding a sub-slice view | Rejected with `E_BORROW_MUT` if the view is read after `push`/`pop` | Finish reading the view before mutating, or copy with `.toList()` |
| Passing a mutable object to a goroutine (`go fn(obj)`) | Rejected with `E_NOT_SENDABLE` because heap slots are thread-local | Pass scalar/`str` values to `up`, or transfer data over a `Pipe` |
| Launching a fire-and-forget goroutine | Rejected with `E_FLOW_UNHANDLED` | Settle every `upflow` with `down` or `down_all()` |
| Keeping a long-lived server loop with shared secondary indices | Storing one object in 2 long-lived maps pins it until the enclosing scope exits | Use `Weak<T>` for secondary indices/observers, `take(obj.field)` / `map.take(key)` for container-to-container handoffs, and `{ ... }` blocks for per-request work |

## Compile-Time Ownership, Borrow, and Lifetime Rules

`up` enforces view lifetimes, thread safety, linear flow consumption, and alias safety statically during compilation so zero-copy operations stay free of runtime overhead:

| Relationship | Ownership & Reclamation Model | Compile-Time Enforcement |
|---|---|---|
| Local temporary objects | Enclosing lexical scope | Scope elision only when proven non-allocating; unified builtin allocation effects |
| Sole-owned trees | Unique ownership (`unique = 1`) + last-use move / `take()` | `unique = 1` is preserved when fresh provenance, safe last-use move, or explicit `take(obj.field)` / `map.take(key)` transfer is proven statically; pure scalar statements and read-only helper calls keep local borrows intact |
| Cyclic graphs (DOM, AST, parent-child) | Detached micro-region | Internal edge updates keep the region alive; external root replacement or deletion destroys the entire micro-region |
| Parent back-pointers & secondary indices | Primary owner + `Weak<T>` | Read-only `.lock()` keeps `unique = 1`; `.lock()` followed by mutation, deletion, or escape marks shared consistently in both outer and inner scopes |
| Zero-copy views (`Span<T>`, `StrSpan`) | Lifetime-bound borrow (`{ ptr, i64 }`) | Returning local views, storing views in fields/containers/outer scopes (`E_BORROW_ESCAPE`), or mutating the borrowed owner/alias while a view is live (`E_BORROW_MUT`) are rejected at compile time |
| Cross-thread `UpFlow<T>` | Explicit value copy / ownership transfer | Only `Sendable` types (`int`, `float`, `bool`, `nil`, `str`, enums) may cross `up`/`down` boundaries (`E_NOT_SENDABLE`); flows are linearly checked for unhandled (`E_FLOW_UNHANDLED`) and double-consumed (`E_FLOW_CONSUMED`) errors |
| Manual `drop()` and `freeze()` | Static alias group tracking | Use-after-drop (`E_USE_AFTER_DROP`), double-drop (`E_DOUBLE_DROP`), and mutating `Frozen<T>` or its original alias (`E_FROZEN_MUT`) are rejected at compile time |

## Known Boundaries and Engineering Tradeoffs

Every memory strategy without tracing GC and without reference counting has clear boundaries that developers should understand upfront:

- **Same-scope multi-root sharing**: If a single object is stored simultaneously into 2 independent strong containers at the same long-lived scope depth without using `Weak<T>` for the secondary index, its `unique` bit is cleared and its ownership lifts to that shared scope. Deleting from both containers leaves the object alive until that enclosing scope exits. Using `Weak<T>` on secondary indices, explicit `take()` handoffs, or enclosing request work in `{ ... }` blocks avoids this retention cleanly.
- **`.detach()` scope contract**: Calling `f.detach()` settles a linear `upflow` and discards its result, reclaiming any unclaimed payload and task box atomically with zero leaked bytes. `upflow` tasks are registered on the enclosing **function scope** (`fnScope`), so inner `{ ... }` blocks exit without waiting on detached tasks, already-finished detached tasks are recycled immediately inside long-running loops, and any still-running detached task finishes before the enclosing function returns so thread-local task slabs stay safe.
- **Synchronous graph traversal cost**: While there are no global stop-the-world GC pauses, promoting or reclaiming a large cyclic or tree subgraph executes synchronously on the thread that triggers the overwrite or scope exit.
- **31 bit per-slot generation counter**: Ordinary heap handles check a 31 bit generation counter (plus 1 alive bit, skipping 0) on dereference. After 2,147,483,647 reuses of the exact same slot index, generation numbers wrap; `Span<T>` / `StrSpan` views carry `{ ptr, len }` without runtime generation tags and rely on compile-time borrow checking.
- **Parallel heap access**: The current runtime stores slots on thread-local tables to avoid lock contention during allocation and dereference. Passing dynamic `str` values across `up` clones a task-owned copy cleaned up on task exit, while heap handles and `Weak<T>` are rejected across thread boundaries with `E_NOT_SENDABLE`.
- **Slot indirection cost**: Checking generational safety on class handles requires an indirection through the 32 byte slot table.

## Guaranteed Cleanup (`out`, `with`) and Immutability (`Frozen<T>`)

For non-memory resources such as files, sockets, and locks, `out` registers [LIFO](https://en.wikipedia.org/wiki/LIFO_%28computing%29) cleanup actions on block exit (covering normal exit, early `return`, and thrown errors), and `with` binds resources with automatic `close()` ([RAII](https://en.wikipedia.org/wiki/Resource_acquisition_is_initialization)) and inline lifecycle hooks.

```up
func writeLog(steps: List<str>) {
    out steps.push("closeOuter")
    out {
        steps.push("closeInner")
    }
    steps.push("work")
}
```

To enforce read-only access statically, `freeze(expr)` returns a distinct `Frozen<T>` type verified during type checking so mutations on frozen lists, maps, or class instances are rejected at compile time.

## Gate Verification and Examples

- [tests/memory_gate_test.up](../../tests/memory_gate_test.up): 30 case production memory gate covering ownership, aliasing, cycles, `Weak<T>`, `out`/`with`/`try`, compile-time rejections, and runtime traps.
- [tests/memory_stress_test.up](../../tests/memory_stress_test.up): 300,000 iteration scaling stress and adversarial non-leak safety suite verifying constant `memLive()`, `memStrLive()`, `memScopeSlots()`, `memScopeRegions()`, and `mapCap()`.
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
