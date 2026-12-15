# Examples Index

Every file under `examples/` is compiled and executed as part of the test suite. Run any example with `up run <path>`.

## Primitives and Variables

- [primitives/hello_world.up](../../examples/primitives/hello_world.up) — Entry point and printing
- [primitives/arithmetic.up](../../examples/primitives/arithmetic.up) — Numeric operators, `**`, `//`, numeric underscores
- [primitives/bitwise.up](../../examples/primitives/bitwise.up) — Bitwise shifts, masks, and compound assignments
- [primitives/number_bases.up](../../examples/primitives/number_bases.up) — `0b`, `0o`, `0x` literals
- [primitives/fixed_width_types.up](../../examples/primitives/fixed_width_types.up) — `int4`..`int64`, `uint`..`uint64`, `float32`, `float64`
- [primitives/strings.up](../../examples/primitives/strings.up) — `str` literals, indexing, and methods
- [primitives/string_processing.up](../../examples/primitives/string_processing.up) — Trimming, splitting, replacing, joining
- [primitives/formatting.up](../../examples/primitives/formatting.up) — Backtick `` `...` `` formatting and `format()`
- [primitives/template_interpolation.up](../../examples/primitives/template_interpolation.up) — `{a=}`, format specs, and `{v|trim|upper}` template filters
- [variables/inference.up](../../examples/variables/inference.up) — Type inference and `const`
- [variables/destructure.up](../../examples/variables/destructure.up) — Tuple, list, object, map destructuring, and `from` unpack
- [variables/freeze.up](../../examples/variables/freeze.up) — Static `Frozen<T>` immutability
- [variables/hash_compare.up](../../examples/variables/hash_compare.up) — Structural `hash()` and equality
- [variables/watch_subscribe.up](../../examples/variables/watch_subscribe.up) — Reactive `watch` primitives
- [variables/reactive_stream.up](../../examples/variables/reactive_stream.up) — Fused `watch` `.stream().filter().map().subscribe()`

## Control Flow, Loops, and Functions

- [control_flow/if_else_pass.up](../../examples/control_flow/if_else_pass.up) — Branches and `pass`
- [control_flow/match.up](../../examples/control_flow/match.up) — Range, guard, and type-narrowing pattern matching
- [control_flow/break_continue.up](../../examples/control_flow/break_continue.up) — Labeled `break` and `continue`
- [control_flow/shorthand.up](../../examples/control_flow/shorthand.up) — Single-line `=>` bodies and `out expr`
- [loops/for_range.up](../../examples/loops/for_range.up) — `for i in range(...)`
- [loops/for_in.up](../../examples/loops/for_in.up) — Iterating over lists and maps
- [loops/while_loop.up](../../examples/loops/while_loop.up) — `while` loops
- [functions/multi_funcs.up](../../examples/functions/multi_funcs.up) — Multiple functions and multiple return values
- [functions/higher_order.up](../../examples/functions/higher_order.up) — Passing functions as values
- [functions/lambda.up](../../examples/functions/lambda.up) — Arrow lambdas and Kotlin-style `{ it * 2 }`
- [functions/overloading.up](../../examples/functions/overloading.up) — Function overloading by parameter types
- [functions/receiver.up](../../examples/functions/receiver.up) — Type receiver extension functions
- [functions/variadic.up](../../examples/functions/variadic.up) — Variadic `...T` parameters and `...xs` spread calls
- [functions/tail_recursion.up](../../examples/functions/tail_recursion.up) — O(1) stack self-tail-recursion optimization
- [functions/decorators.up](../../examples/functions/decorators.up) — Compile-time `@decorator` wrappers

## Classes, Interfaces, and Collections

- [classes/class_basics.up](../../examples/classes/class_basics.up) — Fields, `init`, `deinit`, and methods
- [classes/encapsulation.up](../../examples/classes/encapsulation.up) — `pub`, `priv`, `prot`, `get`, and `set`
- [classes/inheritance.up](../../examples/classes/inheritance.up) — Single inheritance and `super`
- [classes/overriding.up](../../examples/classes/overriding.up) — `override` and dynamic dispatch
- [classes/abstract_virtual.up](../../examples/classes/abstract_virtual.up) — `abstract class`, `abstract func`, and `virtual func`
- [classes/interfaces.up](../../examples/classes/interfaces.up) — Multiple `interface` implementation and inheritance
- [classes/method_overloading.up](../../examples/classes/method_overloading.up) — Overloaded methods and constructors
- [classes/generics.up](../../examples/classes/generics.up) — Generic classes/functions and `where` constraints
- [classes/type_expressions.up](../../examples/classes/type_expressions.up) — Tagged unions `A | B`, `Pick`, `Omit`, `&`
- [classes/reflect.up](../../examples/classes/reflect.up) — Runtime type reflection
- [collections/list.up](../../examples/collections/list.up) — Contiguous `List<T>` and methods
- [collections/array_constraints.up](../../examples/collections/array_constraints.up) — Fixed-size `Array[T|N]` cutting/padding and `.to<T>()` / `.to_bytes()` chaining
- [collections/map.up](../../examples/collections/map.up) — Typed `Map<K, V>` and partial type inference
- [collections/set_flatmap.up](../../examples/collections/set_flatmap.up) — `Set<T>` and `.flat_map`
- [collections/spread_set_ops.up](../../examples/collections/spread_set_ops.up) — Spread literals and `|` / `&` collection operators
- [collections/strbuf.up](../../examples/collections/strbuf.up) — Mutable string builder `StrBuf`
- [collections/upquery_lazy_parallel.up](../../examples/collections/upquery_lazy_parallel.up) — `upquery`, `.lazy()`, and `.lazy().parallel(n)`

## Memory, Concurrency, and Errors

- [memory/block_lifetime.up](../../examples/memory/block_lifetime.up) — Block-scoped lifetimes, shadowing, and `.to_float()` chains
- [memory/scope_ownership.up](../../examples/memory/scope_ownership.up) — `scope`, `up obj`, `drop()`, and `mem_live()`
- [memory/unique_free.up](../../examples/memory/unique_free.up) — 1 bit unique immediate free on overwrite
- [memory/borrow_views.up](../../examples/memory/borrow_views.up) — Zero-copy `Span<T>` / `StrSpan` borrowing and `.toStr()` / `.toList()` copies
- [memory/weak_and_cycles.up](../../examples/memory/weak_and_cycles.up) — Detached micro-region cycle reclamation and `Weak<T>` observers
- [concurrency/up.up](../../examples/concurrency/up.up) — Spawning and joining parallel flows
- [concurrency/upflow.up](../../examples/concurrency/upflow.up) — `.then()`, `.recover()`, `.or_else()` flow pipelines
- [concurrency/flow_group.up](../../examples/concurrency/flow_group.up) — `FlowGroup` coordination
- [concurrency/flow_aggregation.up](../../examples/concurrency/flow_aggregation.up) — Tuple, list, and set flow aggregation
- [concurrency/pools.up](../../examples/concurrency/pools.up) — `FlowPool` and `ProcessPool`
- [concurrency/pipe.up](../../examples/concurrency/pipe.up) — `<...>` pipe literals and `>>` / `<<=`
- [concurrency/side.up](../../examples/concurrency/side.up) — Stackful `side func` cooperative routines
- [concurrency/atomic.up](../../examples/concurrency/atomic.up) — `Atomic` operations
- [concurrency/atomic_primitives.up](../../examples/concurrency/atomic_primitives.up) — Native `atomic` primitive variables
- [concurrency/lock_rwlock.up](../../examples/concurrency/lock_rwlock.up) — `Lock` and `RwLock`
- [errors/try_catch.up](../../examples/errors/try_catch.up) — `try` / `catch` / `finally` and `throw`
- [errors/error_match.up](../../examples/errors/error_match.up) — Pattern matching on caught errors
- [errors/errors_wrap.up](../../examples/errors/errors_wrap.up) — `Error(code, msg)` construction and wrapping
- [errors/flow_recover.up](../../examples/errors/flow_recover.up) — Recovering failed `upflow`s
- [errors/out_cleanup.up](../../examples/errors/out_cleanup.up) — Exception-resilient LIFO `out` cleanup
- [errors/when_error_chain.up](../../examples/errors/when_error_chain.up) — Inline `.when_error<T>()` chaining
- [errors/assert_no_error.up](../../examples/errors/assert_no_error.up) — Runtime `assert` and compile-time `no` guarantees

## I/O, Networking, Hardware Acceleration, and Stdlib

- [io/file_io.up](../../examples/io/file_io.up), [io/with_statement.up](../../examples/io/with_statement.up), [io/with_hooks_destructure.up](../../examples/io/with_hooks_destructure.up) — Files and deterministic `with` cleanup
- [io/console_io.up](../../examples/io/console_io.up), [io/user_input.up](../../examples/io/user_input.up), [io/interactive_console.up](../../examples/io/interactive_console.up) — Console I/O, input buffering, raw mode, ANSI styles
- [io/asyncio.up](../../examples/io/asyncio.up), [io/io_uring.up](../../examples/io/io_uring.up), [io/zero_copy.up](../../examples/io/zero_copy.up) — Async I/O, Linux `io_uring`, zero-copy transfers
- [io/scheduler_signals.up](../../examples/io/scheduler_signals.up), [io/shared_memory.up](../../examples/io/shared_memory.up) — `epoll` scheduler, POSIX signals, POSIX shared memory
- [net/tcp.up](../../examples/net/tcp.up), [net/udp.up](../../examples/net/udp.up), [net/http.up](../../examples/net/http.up) — TCP, UDP, and HTTP client/server
- [accel/simd.up](../../examples/accel/simd.up), [accel/matmul.up](../../examples/accel/matmul.up), [accel/superscalar.up](../../examples/accel/superscalar.up) — SIMD registers, `@` dot/matmul, ILP acceleration
- [stdlib/math.up](../../examples/stdlib/math.up), [stdlib/random.up](../../examples/stdlib/random.up), [stdlib/time_date.up](../../examples/stdlib/time_date.up), [stdlib/os_path_fs.up](../../examples/stdlib/os_path_fs.up), [stdlib/logging.up](../../examples/stdlib/logging.up)
- [stdlib/bytes_bits.up](../../examples/stdlib/bytes_bits.up), [stdlib/crypto.up](../../examples/stdlib/crypto.up), [stdlib/json.up](../../examples/stdlib/json.up), [stdlib/regex.up](../../examples/stdlib/regex.up), [stdlib/c_interop.up](../../examples/stdlib/c_interop.up), [stdlib/ffi_dynlib.up](../../examples/stdlib/ffi_dynlib.up)
- [modules/imports.up](../../examples/modules/imports.up) — Local and subdirectory module imports
- [benchmarks/nbody.up](../../examples/benchmarks/nbody.up), [benchmarks/spectral_norm.up](../../examples/benchmarks/spectral_norm.up), [benchmarks/fannkuch_redux.up](../../examples/benchmarks/fannkuch_redux.up), [benchmarks/binary_trees.up](../../examples/benchmarks/binary_trees.up), [benchmarks/mandelbrot.up](../../examples/benchmarks/mandelbrot.up) — Benchmarks Game suite

## Android Declarative UI

- [android/up_ui.up](../../examples/android/up_ui.up) — Pure `up` declarative UI widget library (`scaffold`, `column`, `row`, `stack`, `grid`, `card`, `barChart`, JSON and HTML output)
- [android/flutter_counter.up](../../examples/android/flutter_counter.up) — Flutter-style counter app with FAB, Light/Dark theme toggle, and action history
- [android/android_widgets.up](../../examples/android/android_widgets.up) — Native Android widget showcase (`Switch`, `CheckBox`, `RadioGroup`, `SeekBar`, `ProgressBar`, `AlertDialog`, `Snackbar`, `BottomNav`)
- [android/todo_app.up](../../examples/android/todo_app.up) — Interactive TODO app with filters, search, completion progress, and strikethrough rendering
- [android/complex_dashboard.up](../../examples/android/complex_dashboard.up) — Multi-section dashboard with `Stack`/`Positioned`, 2 column KPI `Grid`, segmented tabs, custom `Canvas` `BarChart`, drawer, and nested 3x2 grid

## Diagnostics, Profiling, and Tracing Quicklab

- [quicklab_diagnostics/pipeline_slow.up](../../examples/quicklab_diagnostics/pipeline_slow.up) — Multi-stage pipeline with intentional quadratic and string-concatenation bottlenecks for `up trace`, `udb`, and `up profile`
- [quicklab_diagnostics/pipeline_fast.up](../../examples/quicklab_diagnostics/pipeline_fast.up) — Optimized O(N) histogram and `StrBuf` version producing identical verified output (`quicklab_result 6606`) for [Diagnostics Quicklab](../guides/diagnostics_quicklab.md)
