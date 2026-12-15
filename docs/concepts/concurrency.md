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

Because heap slots live on [thread-local](https://en.wikipedia.org/wiki/Thread-local_storage) tables for lock-free allocation, arguments and return values crossing an `up` task boundary must be `Sendable` (`int`, `float`, `bool`, `nil`, `str`, or `enum`). Passing or returning thread-local heap handles (`class`, `List`, `Map`, `Weak<T>`, `Span<T>`) across `up` is rejected at compile time (`E_NOT_SENDABLE`). String results are copied into the task box on completion and adopted into the caller's scope by both single `down` and `(f1, f2).down_all()`, while any unconsumed string result from a partial failure is freed automatically during scope exit.

Flows can also be chained without intermediate blocking:

```up
res = (up fetch(1))
    .then { it * 2 }
    .recover { err => 0 }
    .down()
```

## Aggregating Flows and Worker Pools

You can collect multiple flows using tuples, lists, sets, or `FlowGroup`:

```up
results = [up compute(1), up compute(2), up compute(3)].wait_all()
```

For fixed-concurrency batch work, `FlowPool(workers)` schedules tasks across a bounded pool of upflow workers, and `ProcessPool(workers)` isolates CPU-bound work across OS child processes via [`fork(2)`](https://man7.org/linux/man-pages/man2/fork.2.html):

```up
with FlowPool(4) as pool {
    doubled = pool.map([1, 2, 3, 4], { it * 2 })
}
```

## Pipes (`<...>`)

`Pipe` passes values safely between concurrent flows. You can create a pipe with literal syntax (`<>`, `<capacity>`, `<100, 200>`) and transfer values with `>>` or `<<=`:

```up
p = <4>
42 >> p
val <<= p
```

## Stackful Side Routines (`side`)

A `side func` is a cooperative user-space [stackful coroutine](https://en.wikipedia.org/wiki/Coroutine) with its own stack and direct register [context switching](https://en.wikipedia.org/wiki/Context_switch). Unlike `upflow`, it runs on the calling thread and suspends explicitly when it executes `down value`. The caller resumes it with `down handle` or `.next()`:

```up
side func fib() -> int {
    a = 0
    b = 1
    while true {
        down a
        a, b = b, a + b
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
