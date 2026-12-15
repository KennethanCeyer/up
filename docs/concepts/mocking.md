# Built-in Mocking, Spies, and Stubs (`mock`)

`up` provides a native, thread-safe `mock` ([test double / mock object](https://en.wikipedia.org/wiki/Mock_object)) standard library module compiled directly into the runtime with 0 external dependencies. When a binary does not import `mock`, the LLVM IR pruner omits the mock runtime completely.

For the full symbol index across all standard library modules, see the [up Reference Documentation](../REFERENCE.md#standard-library-modules).

## Importing

Bring the built-in `mock` module into scope at the top of any test file:

```up
import mock
```

## Fluent `Mock` Handle and Automatic `with` Cleanup

The recommended way to define spies and stubs is through a first-class `Mock` handle created with `mock.fn(name)` (aliases: `mock.on(name)`, `mock.create(name)`). Every setup and verification method returns the same `Mock` handle for left-to-right chaining, and binding it in a `with` block resets the mock automatically on block exit (even if an assertion or exception aborts the block):

```up
import mock

func fetchUpstream(path: str) -> str {
    if mock.hasStub("upstream.http") {
        return mock.call("upstream.http", path)
    }
    return "live:" + path
}

test "fluent Mock handle with automatic RAII cleanup" {
    with mock.fn("upstream.http") as upstream {
        upstream
            .returns("200:default")
            .returnsOnce("503:warming")
            .when("/api/status", "200:ok")
            .whenPrefix("/admin/", "403:forbidden")
            .whenContains("timeout", "504:timeout")

        assertEq(fetchUpstream("/api/status"), "200:ok")
        assertEq(fetchUpstream("/admin/users"), "403:forbidden")
        assertEq(fetchUpstream("/jobs?mode=timeout"), "504:timeout")
        assertEq(fetchUpstream("/jobs"), "503:warming")
        assertEq(fetchUpstream("/jobs"), "200:default")

        upstream
            .expectCalled()
            .expectTimes(5)
            .expectAtLeast(3)
            .expectAtMost(5)
            .expectCalledWith("/api/status")
            .expectNotCalledWith("/never")
            .expectCalledWithPrefix("/admin/")
            .expectCalledWithContains("timeout")
            .expectFirstArg("/api/status")
            .expectNthArg(1, "/admin/users")
            .expectLastArg("/jobs")
    }
    // `upstream` is reset automatically when the `with` block exits
}
```

You can also pass `Mock` handles into helper functions (`func configureAuthMock(m: Mock) -> Mock`) to reuse test fixtures across suites.

## Resolution Priority in `call`

When `m.call(arg)` or `mock.call(name, arg)` executes, it always records `arg` in the spy history first, then resolves its return value in deterministic priority order:

1. **Exact match** (`m.when(arg, val)` / `mock.stubWhen`)
2. **Prefix match** (`m.whenPrefix(prefix, val)` / `mock.stubWhenPrefix`)
3. **Substring match** (`m.whenContains(sub, val)` / `mock.stubWhenContains`)
4. **One-shot FIFO queue** (`m.returnsOnce(val)` / `mock.stubOnce`)
5. **Default fallback** (`m.returns(val)` / `mock.stub`)
6. **`""`** (empty string when no stub matched)

## Fluent `Mock` Handle API

| Category | Method | Return | Description |
| --- | --- | --- | --- |
| **Create** | `mock.fn(name)` / `mock.on(name)` | `Mock` | Registers and returns a fluent `Mock` handle bound to `name`. |
| **Stub** | `m.returns(val)` | `Mock` | Sets the default fallback return value. |
| **Stub** | `m.returnsOnce(val)` | `Mock` | Enqueues a one-shot FIFO return value. |
| **Stub** | `m.when(arg, val)` | `Mock` | Returns `val` when invoked with exact `arg`. |
| **Stub** | `m.whenPrefix(prefix, val)` | `Mock` | Returns `val` when invoked with an argument starting with `prefix`. |
| **Stub** | `m.whenContains(sub, val)` | `Mock` | Returns `val` when invoked with an argument containing `sub`. |
| **Invoke** | `m.call(arg)` | `str` | Records `arg` and resolves the highest-priority stub. |
| **Invoke** | `m.record(arg)` | `Mock` | Records an invocation without resolving a stub. |
| **Inspect** | `m.name()` / `m.hasStub()` / `m.called()` / `m.callCount()` | `str` / `bool` / `int` | Reads metadata, stub state, and invocation counts. |
| **Inspect** | `m.calledWith(a)` / `m.calledWithPrefix(p)` / `m.calledWithContains(s)` | `bool` | Checks whether any recorded call matched. |
| **Inspect** | `m.firstArg()` / `m.lastArg()` / `m.argAt(i)` / `m.args()` | `str` / `list<str>` | Reads recorded argument history. |
| **Verify** | `m.expectCalled()` / `m.expectNotCalled()` / `m.expectCalledOnce()` | `Mock` | Asserts invocation presence with formatted diagnostics (mock name + counts). |
| **Verify** | `m.expectTimes(n)` / `m.expectAtLeast(n)` / `m.expectAtMost(n)` | `Mock` | Asserts exact or bounded call counts. |
| **Verify** | `m.expectCalledWith(a)` / `m.expectNotCalledWith(a)` | `Mock` | Asserts exact argument presence or absence. |
| **Verify** | `m.expectCalledWithPrefix(p)` / `m.expectCalledWithContains(s)` | `Mock` | Asserts prefix or substring argument matches. |
| **Verify** | `m.expectFirstArg(a)` / `m.expectLastArg(a)` / `m.expectNthArg(i, a)` | `Mock` | Asserts positional call arguments. |
| **Lifecycle** | `m.clearCalls()` / `m.clearStubs()` / `m.reset()` / `m.close()` | `Mock` / `nil` | Clears call history, clears stubs, or resets both (`close()` runs automatically on `with` exit). |

## Module-Level `mock.*` Functions

Every capability is also available as a standalone function under `mock.*` for lightweight seams and backward compatibility:

- **Spy & inspect:** `mock.spy`, `mock.record`, `mock.callCount`, `mock.called`, `mock.calledWith`, `mock.calledWithPrefix`, `mock.calledWithContains`, `mock.firstArg`, `mock.lastArg`, `mock.argAt`, `mock.args`
- **Stub & call:** `mock.stub`, `mock.stubOnce`, `mock.stubWhen`, `mock.stubWhenPrefix`, `mock.stubWhenContains`, `mock.hasStub`, `mock.call`
- **Verify:** `mock.verifyCalled`, `mock.verifyNotCalled`, `mock.verifyCalledOnce`, `mock.verifyTimes`, `mock.verifyAtLeast`, `mock.verifyAtMost`, `mock.verifyCalledWith`, `mock.verifyNotCalledWith`, `mock.verifyCalledWithPrefix`, `mock.verifyCalledWithContains`, `mock.verifyLastArg`, `mock.verifyNthArg`
- **Lifecycle:** `mock.clearCalls`, `mock.clearStubs`, `mock.reset`, `mock.resetAll`

## Thread-Safe Spies Across `upflow` Workers

The internal mock registry is synchronized with an atomic [spinlock](https://en.wikipedia.org/wiki/Spinlock), making `m.record`, `m.call`, `mock.record`, and `mock.callCount` safe when handlers execute concurrently across multiple `upflow` worker threads.

## Related Documentation

- [Testing (`up test`)](../commands/test.md)
- [up Reference Documentation](../REFERENCE.md)
- [Language Guide](../LANGUAGE_GUIDE.md)
