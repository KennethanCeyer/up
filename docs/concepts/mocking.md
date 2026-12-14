# Built-in Mocking, Spies, and Stubs (`mock`)

`up` provides a native, thread-safe `mock` standard library module compiled directly into the runtime with zero external dependencies. When a binary does not import `mock`, the LLVM IR pruner omits the mock runtime completely.

## Importing

```up
import mock
```

## Capabilities

| Category | Function | Signature | Description |
| --- | --- | --- | --- |
| **Spy** | `mock.spy` | `(name: str) -> nil` | Registers a named spy entry. |
| **Spy** | `mock.record` | `(name: str, arg: str) -> nil` | Records an invocation and its serialized argument payload without altering control flow. |
| **Spy** | `mock.callCount` | `(name: str) -> int` | Returns total recorded invocations for `name`. |
| **Spy** | `mock.called` | `(name: str) -> bool` | Returns `true` when `callCount(name) > 0`. |
| **Spy** | `mock.calledWith` | `(name: str, arg: str) -> bool` | Returns `true` if any recorded call matched `arg` exactly. |
| **Spy** | `mock.lastArg` | `(name: str) -> str` | Returns the most recent argument recorded for `name`, or `""`. |
| **Spy** | `mock.argAt` | `(name: str, idx: int) -> str` | Returns the 0-based `idx`-th argument recorded for `name`, or `""`. |
| **Spy** | `mock.args` | `(name: str) -> list<str>` | Returns all recorded arguments in invocation order. |
| **Stub** | `mock.stub` | `(name: str, retVal: str) -> nil` | Sets the default return value for `mock.call(name, arg)`. |
| **Stub** | `mock.stubOnce` | `(name: str, retVal: str) -> nil` | Enqueues a one-shot return value consumed in FIFO order. |
| **Stub** | `mock.stubWhen` | `(name: str, arg: str, retVal: str) -> nil` | Returns `retVal` whenever `mock.call(name, arg)` is invoked with exact `arg`. |
| **Stub** | `mock.hasStub` | `(name: str) -> bool` | Returns `true` if any default, queued, or conditional stub is active for `name`. |
| **Call** | `mock.call` | `(name: str, arg: str) -> str` | Records the call (acting as a spy) and resolves the return value using priority `stubWhen` > `stubOnce` > `stub` > `""`. |
| **Verify** | `mock.verifyCalled` | `(name: str) -> nil` | Fails the test if `name` was never called. |
| **Verify** | `mock.verifyNotCalled` | `(name: str) -> nil` | Fails the test if `name` was called at least once. |
| **Verify** | `mock.verifyTimes` | `(name: str, expected: int) -> nil` | Fails the test if `callCount(name) != expected`. |
| **Verify** | `mock.verifyCalledWith` | `(name: str, arg: str) -> nil` | Fails the test if no recorded call matched `arg`. |
| **Lifecycle** | `mock.reset` | `(name: str) -> nil` | Clears recorded calls and stubs for a single mock entry. |
| **Lifecycle** | `mock.resetAll` | `() -> nil` | Clears every registered spy, stub, and call history. |

## Resolution Order in `mock.call`

When `mock.call(name, arg)` executes, it always appends `arg` to the spy history first, then resolves its return value in deterministic priority order:

1. **`mock.stubWhen(name, arg, val)`**: Exact argument match (always wins when matched).
2. **`mock.stubOnce(name, val)`**: Next unread value from the FIFO queue.
3. **`mock.stub(name, val)`**: Default fallback stub return value.
4. **`""`**: Empty string if no stub matched.

## Patterns

### 1. Spying on Side Effects

```up
import mock

func sendAuditEvent(event: str) -> nil {
    mock.record("audit.log", event)
}

test "spy verifies audit calls" {
    mock.resetAll()
    mock.spy("audit.log")

    sendAuditEvent("vault_unlock")
    sendAuditEvent("queue_enqueue")

    mock.verifyCalled("audit.log")
    mock.verifyTimes("audit.log", 2)
    mock.verifyCalledWith("audit.log", "vault_unlock")
    assertEq(mock.lastArg("audit.log"), "queue_enqueue")
    assertEq(len(mock.args("audit.log")), 2)
    mock.resetAll()
}
```

### 2. Stubbing Sequential and Conditional Responses

```up
import mock

func fetchUpstream(path: str) -> str {
    if mock.hasStub("upstream.http") {
        return mock.call("upstream.http", path)
    }
    return "live-response"
}

test "stubOnce and stubWhen priority" {
    mock.resetAll()
    mock.stub("upstream.http", "200:default")
    mock.stubOnce("upstream.http", "503:warming")
    mock.stubWhen("upstream.http", "/api/status", "200:ok")

    assertEq(fetchUpstream("/api/status"), "200:ok")
    assertEq(fetchUpstream("/api/queue"), "503:warming")
    assertEq(fetchUpstream("/api/queue"), "200:default")

    mock.verifyTimes("upstream.http", 3)
    mock.resetAll()
}
```

### 3. Thread-Safe Spies Across `upflow` Workers

The internal mock registry is synchronized with an atomic spinlock, making `mock.record`, `mock.call`, and `mock.callCount` safe when handlers execute across multiple `upflow` worker threads.
