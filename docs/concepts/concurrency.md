# Concurrency

`up` separates parallel execution (`upflow`, backed by an M:N [work-stealing](https://en.wikipedia.org/wiki/Work_stealing) scheduler) from cooperative user-space suspension (`side` [coroutines](https://en.wikipedia.org/wiki/Coroutine)), and backs I/O operations with `asyncio` and Linux [`io_uring`](https://en.wikipedia.org/wiki/Io_uring).

## Parallel Execution with `up` and `down`

Prefixing a call with `up` runs it concurrently and returns an `UpFlow<T>` handle. Prefixing that handle with `down` (or calling `.down()`) waits for the result and joins the flow:

```up
func compute(n: int) -> int => n * n

func main() {
    f1 = up compute(12)
    f2 = up compute(15)
    a, b = (f1, f2).down_all()
    print(a, b)
}
```

Every `UpFlow<T>` created in a block must be settled (`down`, `.down()`, `down_all()`, `.wait()`, or `.detach()`) before the block exits (enforced statically like [linear types](https://en.wikipedia.org/wiki/Substructural_type_system#Linear_type_systems)). Leaving an unhandled flow (`E_FLOW_UNHANDLED`) or consuming a flow twice (`E_FLOW_CONSUMED`) is a compile-time error.

Because heap slots live on [thread-local](https://en.wikipedia.org/wiki/Thread-local_storage) tables for lock-free allocation, arguments and return values crossing an `up` task boundary must be `Sendable` (`int`, `float`, `bool`, `nil`, `str`, `Bytes`, `Simd`, `enum`, `Atomic`, `Chan`, `CancelToken`, or POD/Sendable structs and tuples whose fields are Sendable). Passing or returning non-Sendable thread-local heap handles (`List`, `Map`, `Set`, `Weak<T>`, `Span<T>`, closures, or classes with non-Sendable fields) across `up` is rejected at compile time (`E_NOT_SENDABLE`). String, `Bytes`, and Sendable struct results are marshalled across the task box on completion and adopted into the caller's scope by both single `down` and `(f1, f2).down_all()`, while any unconsumed result from a partial failure is freed automatically during scope exit.

Flows can also be awaited with `down` or `.down()` and combined in expressions:

```up
func fetch(id: int) -> int => id * 10

func main() {
    f = up fetch(3)
    res = (down f) * 2
    print(res)
}
```

## Aggregating Flows and Worker Pools

You can spawn a batch of concurrent flows in a `List<UpFlow<T>>` and collect their results in order:

```up
func compute(n: int) -> int => n * n

func main() {
    flows = [up compute(1), up compute(2), up compute(3)]
    results = List<int>()
    for i in range(len(flows)) {
        results.push(down flows[i])
    }
    print(results[0], results[1], results[2])
}
```

For bounded fan-out work, spawn parallel `up` tasks across worker batches and join them deterministically:

```up
func doubleVal(x: int) -> int => x * 2

func main() {
    inputs = [1, 2, 3, 4]
    flows = List<UpFlow<int>>()
    for i in range(len(inputs)) {
        flows.push(up doubleVal(inputs[i]))
    }
    doubled = List<int>()
    for i in range(len(flows)) {
        doubled.push(down flows[i])
    }
    print(doubled[0], doubled[3])
}
```

## Pipes (`import pipe`)

`pipe` passes values safely between concurrent flows with bounded FIFO buffering (`pipe.new(capacity)`, `pipe.send(p, v)`, `pipe.recv(p)`):

```up
import pipe

func main() {
    p = pipe.new(4)
    pipe.send(p, 42)
    val = pipe.recv(p)
    pipe.close(p)
    print(val)
}
```

## Stackful Side Routines (`side`)

A `side func` is a cooperative user-space [stackful coroutine](https://en.wikipedia.org/wiki/Coroutine) with its own stack and direct register [context switching](https://en.wikipedia.org/wiki/Context_switch). Unlike `upflow`, it runs on the calling thread and suspends explicitly when it executes `down value`. The caller resumes it with `down handle` or `.next()`:

```up
side func fib() -> int {
    a = 0
    b = 1
    while true {
        down a
        a, b = (b, a + b)
    }
    return a
}

func main() {
    s = side fib()
    print(down s, down s, down s)   # 0 1 1
}
```

## Native `atomic` Primitives and `asyncio`

Declare `atomic count = 0` to lower `+=`, `-=`, `|=`, and loads/stores directly to hardware [atomic instructions](https://en.wikipedia.org/wiki/Fetch-and-add) without wrapping the integer in an object.

For file and socket I/O, `import asyncio` works with ordinary functions: calling `asyncio.read_file(path, n)` directly completes inline, while `up asyncio.read_file(path, n)` launches it asynchronously as an `UpFlow<str>`. For batched Linux kernel I/O, `IoRing(entries)` exposes direct `io_uring` submission and completion rings.
