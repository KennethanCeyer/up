# Interactive Debugger (`udb` / `up debug` / `upx debug`)

`udb` is the built-in interactive debugger for `up`, supporting both ahead-of-time native LLVM executables (`up debug` / `udb`) and the `upx` Bytecode VM (`up debug --vm` / `udb --vm` / `upx debug`). It provides breakpoints, conditional breakpoints, step over/into/out, watchpoints, call stack and local inspection, live expression evaluation, and scope-aware memory and leak debugging.

<p align="center">
  <img src="../assets/udb_dark.svg#gh-dark-mode-only" width="680" alt="udb interactive debugging session" />
  <img src="../assets/udb_light.svg#gh-light-mode-only" width="680" alt="udb interactive debugging session" />
</p>

<p align="center">
  <sub>Setting function and conditional breakpoints, stepping across frames, inspecting locals, and auditing lexical scope allocations in <code>udb</code>. Recorded with <a href="https://github.com/KennethanCeyer/termrec">termrec</a>.</sub>
</p>

## Quick Start

Launch `udb` against a compiled native binary, switch to the `upx` VM for instant startup without LLVM compilation, or drive scripted sessions in CI:

```bash
# Debug a compiled native binary (default --native mode)
up debug app.up
udb app.up

# Debug instantly on the upx Bytecode VM (zero LLVM compile wait)
up debug --vm app.up
udb --vm app.up
upx debug app.up

# Start with preset breakpoints and run immediately to the first hit
udb -b compute -b "app.up:18 if acc > 10" --no-stop-entry app.up

# Run a non-interactive scripted debugging session (useful in CI or bug reports)
udb --batch "b compute; c; bt; lv; mem; mem scopes; q" app.up

# Build a native binary with unstripped symbols for external tools (gdb, lldb, perf)
up build -g app.up -o app
```

Choose `--native` when investigating exact LLVM codegen behavior, OS RSS, or lexical scope lifetimes; choose `--vm` when you want zero compile latency and arbitrary live expression evaluation inside `p <expr>`.

## Native LLVM and `upx` VM Modes

Both execution modes share the same `udb` command grammar while exposing telemetry tailored to each runtime:

| Aspect | Native Mode (`up debug` / `udb`) | VM Mode (`udb --vm` / `upx debug`) |
| --- | --- | --- |
| Compilation | Compiles with debug hooks and `-g -O0` (SHA-256 cached) | Instant startup (zero LLVM compile step) |
| Runtime hooks | Demand-pruned `runtime/debug.ll` (0 overhead in release builds) | Statement hook inside `UsInterp.execStmt` and `invokeFunc` |
| Debugger isolation | Debugger REPL runs in its own lexical scope with raw `malloc` metadata so user `mem_live()` and `mem_str_live()` counts stay exact | Separate `UpxDbgState` arena counters and `active` re-entrancy guard |
| Expression evaluation (`p`) | Locals, arithmetic (`+ - * / %`), comparisons (`== != < <= > >=`), `len(x)`, `is_alive(x)` | Full `up` expression parser and evaluator in the live lexical environment (`obj.field`, `xs[i]`, method calls) |
| Memory inspection (`mem`) | Live heap objects, live strings, per-step/baseline deltas, lexical scope stack (`scope[0..N]`), process RSS | VM arena lists, objects, environments, step counter, lexical scope chain (`env[0..N]`), process RSS |

## CLI Options

| Flag | Description |
| --- | --- |
| `--native` | Instrument and launch a compiled native LLVM binary (default) |
| `--vm` | Delegate to the `upx` Bytecode VM debugger (`upx debug`) |
| `--dap` | Start Debug Adapter Protocol (DAP) JSON-RPC mode on stdio for IDE integration (such as UpStudio and VS Code) |
| `-b`, `--break <spec>` | Add an initial breakpoint before startup (repeatable) |
| `--batch <cmds>` | Execute semicolon-separated `udb` commands non-interactively |
| `--no-stop-entry` | Run immediately instead of pausing on the first executable line |
| `--no-cache` | Force recompilation of the instrumented debug binary (native mode) |
| `--sandbox` | Enforce `upx` strict capability sandbox during debugging (`upx debug`) |
| `-h`, `--help` | Show CLI usage and interactive command summary |

## Debug Adapter Protocol (`up debug --dap`)

Launch `up debug --dap` (or `up udb --dap`) to drive `udb` from an IDE over standard DAP JSON-RPC with strict `Content-Length` + CRLF (`\r\n\r\n`) framing:

```bash
# Start the stdio DAP server (program is supplied in the DAP launch request)
up debug --dap

# Optionally provide a default target file or preconfigured breakpoints
up debug --dap -b main.up:12 app.up
```

Key DAP capabilities supported in real time:

- **Session lifecycle**: `initialize`, `initialized`, `launch` / `attach` (`program`, `stopOnEntry`, `cwd`, `trace`, `watches`), `configurationDone`, `process`, `exited`, `terminated`, `terminate`, and `disconnect`
- **Breakpoints**: Source line breakpoints (`setBreakpoints`), conditional breakpoints, and function breakpoints (`setFunctionBreakpoints`) before launch and while paused
- **Execution control**: `continue`, `next` (step over), `stepIn`, `stepOut`, and `pause` with real-time `continued` and `stopped` events
- **Live inspection & watch streaming**: `threads`, `stackTrace`, `scopes` (`Locals`, `Watches`, and `Memory & Runtime` with live objects, live strings, scope depth, and RSS KiB), `variables`, and `evaluate` (`watch`, `hover`, and `repl` contexts)
- **Real-time event streams**: User `print(...)` calls stream as DAP `output` (`category: "stdout"`) events without corrupting protocol framing, and watched expression mutations emit `output` (`category: "console"`) events plus `stopped` (`reason: "data breakpoint"`) notifications

## Interactive Command Reference

Pressing Enter on an empty prompt repeats the last command (for example, tapping Enter repeatedly after `n` steps line by line).

### Breakpoints

| Command | Aliases | Description |
| --- | --- | --- |
| `break <line>` | `b <line>` | Set a line breakpoint in the current source file |
| `break <file>:<line>` | `b <file>:<line>` | Set a breakpoint at a line in a specific file (basename or path suffix) |
| `break <func>` | `b <func>` | Pause on entry to `<func>` |
| `break <loc> if <cond>` | `b <loc> if <cond>` | Conditional breakpoint; pauses only when `<cond>` evaluates truthy |
| `info breakpoints` | `bl`, `info b` | List active breakpoints with IDs, conditions, and hit counts |
| `delete <id>` | `bd <id>`, `d <id>` | Remove breakpoint `#<id>` |
| `clear` | | Remove all breakpoints |

### Stepping and Execution Control

| Command | Aliases | Description |
| --- | --- | --- |
| `run` | `r` | Start or resume execution |
| `continue` | `c` | Resume until the next breakpoint or watchpoint trigger |
| `next` | `n` | Step over: advance to the next statement at the same or outer call depth |
| `step` | `s` | Step into: advance to the very next statement, entering function calls |
| `finish` | `fin` | Step out: run until the current function returns to its caller |
| `until <line>` | `u <line>` | Run until reaching `<line>` in the current frame (or returning from it) |
| `quit` | `q`, `exit` | End the debugging session immediately |

### Source, Stack, Locals, and Watchpoints

| Command | Aliases | Description |
| --- | --- | --- |
| `list [line]` | `l [line]` | Display a 7 line source window with `->` (current line) and `*` (breakpoints) |
| `backtrace` | `bt`, `where` | Print active call stack frames (`#0 func() at file:line`) |
| `locals` | `lv`, `info locals` | Print all active local variables in the current frame with types and values |
| `print <expr>` | `p <expr>` | Evaluate a local variable, expression, `len(x)`, or `is_alive(x)` |
| `watch <var>` | `w <var>` | Pause automatically whenever `<var>` changes value, showing `old -> new` |
| `info watch` | `wl` | List active watchpoints and their last observed values |
| `wd <id>` | | Delete watchpoint `#<id>` |

### Memory and Scope Debugging

Every stop banner includes live allocation deltas since the previous pause (`[mem: 2 obj (+2), 0 str (+0)]`). 4 dedicated commands provide deeper inspection of `up`'s deterministic scope-based memory model:

| Command | Aliases | Description |
| --- | --- | --- |
| `mem` | `mem stats` | Show live managed objects, live strings, per-step and baseline deltas, scope depth, and OS RSS |
| `mem scopes` | `ms` | Walk every active lexical scope (`scope[0]` root to current) with owned object and string counts |
| `mem leaks` | `ml` | Compare current live allocations against the baseline and list owning scopes when non-zero |
| `mem mark` | `mem baseline` | Reset the leak baseline to the current live counts (useful before stepping through a suspected hotspot) |

### Exact Function Tracing and `jcmd`-Style Diagnostics

Start `udb` with `--trace` (or run `trace on` at any breakpoint) to capture exact nanosecond function enter/exit events and live object/string counts without leaving the debug session. `jcmd` / `diag` provides instant JVM `jcmd`-style runtime inspection:

| Command | Aliases | Description |
| --- | --- | --- |
| `trace on` / `trace off` | | Enable or pause nanosecond function entry/exit tracing |
| `trace reset` / `trace status` | | Clear trace buffer or inspect event count and drop count |
| `trace tree` | `trace top` | Show live per-function calls, inclusive ms, self ms, and object allocations |
| `trace events [N]` | | Print the most recent `N` chronological `fn.enter` / `fn.exit` events |
| `trace export <file.json>` | | Export Chrome Trace / Perfetto JSON directly from the active session |
| `jcmd [vm\|mem\|stack]` | `diag [vm\|mem\|stack]` | Print PID, RSS, call depth, lexical scope ownership, and thread stack dump |

<p align="center">
  <img src="../assets/trace_dark.svg#gh-dark-mode-only" width="680" alt="up trace and udb jcmd tracing demo" />
  <img src="../assets/trace_light.svg#gh-light-mode-only" width="680" alt="up trace and udb jcmd tracing demo" />
</p>

For standalone `-O2` call-tree profiling, flamegraph and subtree SVG generation, and live PID inspection (`up trace ps`, `up trace inspect <pid>`), see [Exact Tracing (`up trace`)](./trace.md) and the [Diagnostics Quicklab](../guides/diagnostics_quicklab.md).

## Native Symbol Builds (`up build -g`)

When profiling with Linux `perf` or inspecting low-level machine state in `gdb` or `lldb`, compile with `-g`:

```bash
up build -g app.up -o app
gdb ./app
```

`up build -g` compiles with `-g` and `-rdynamic` without injecting interactive `udb` pauses, preserving clean symbol tables for external native debuggers.
