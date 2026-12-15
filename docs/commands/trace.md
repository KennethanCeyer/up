# Exact Call-Tree Tracing and Runtime Diagnostics (`up trace` / `up jcmd`)

`up trace` (alias: `up jcmd`) provides deterministic function-level call-tree profiling, flat monochrome flamegraph and call-subtree SVG generation, Chrome Trace / Perfetto JSON export, per-function memory allocation histograms, and `jcmd`-style live process diagnostics.

<p align="center">
  <img src="../assets/trace_dark.svg#gh-dark-mode-only" width="680" alt="up trace and jcmd diagnostics demo" />
  <img src="../assets/trace_light.svg#gh-light-mode-only" width="680" alt="up trace and jcmd diagnostics demo" />
</p>

<p align="center">
  <sub>Running call-tree tracing, generating flamegraph and subtree diagrams, inspecting live processes with <code>up trace ps</code> and <code>inspect</code>, and viewing live traces inside <code>udb</code>. Recorded with <a href="https://github.com/KennethanCeyer/termrec">termrec</a>.</sub>
</p>

## Why Exact Subtree Tracing

Aggregate benchmark tables tell you that a program is slow, while a call-tree trace isolates which exact subtree and leaf function own the latency and allocations. `up trace` compiles with lightweight function entry/exit hooks (`runtime/debug.ll`) at `-O2` (default) without per-statement pauses, so loop bodies execute at native LLVM speed while every call edge records nanosecond timestamps and live object/string counts.

## Visual Output: Flamegraph and Subtree Diagram

<p align="center">
  <img src="../assets/trace_flame_dark.svg#gh-dark-mode-only" width="680" alt="up trace flamegraph dark" />
  <img src="../assets/trace_flame_light.svg#gh-light-mode-only" width="680" alt="up trace flamegraph light" />
</p>

<p align="center">
  <img src="../assets/trace_subtree_dark.svg#gh-dark-mode-only" width="680" alt="up trace call subtree diagram dark" />
  <img src="../assets/trace_subtree_light.svg#gh-light-mode-only" width="680" alt="up trace call subtree diagram light" />
</p>

Both SVG views use pure declarative markup (zero `<script>` tags) with adaptive Light (`#FFFFFF`) and Dark (`#000000`) monochrome palettes. In the subtree diagram, any callee contributing 35% or more of total inclusive runtime is highlighted in high-contrast primary fill along the critical call path.

## Quick Start

Start with a terminal call-tree summary, then export monochrome SVG diagrams, Perfetto timelines, or inspect live running processes as needed:

```bash
# 1. Print hierarchical ASCII call tree and Top Hotspots by Self Time
up trace examples/quicklab_diagnostics/pipeline_slow.up

# 2. Generate monochrome flamegraph SVGs, subtree diagram SVGs, Perfetto JSON, and Mermaid
up trace vm.stats \
  --svg out/flame \
  --tree-svg out/subtree \
  --json out/trace.json \
  --mermaid out/calltree.mmd \
  examples/quicklab_diagnostics/pipeline_slow.up

# 3. Inspect per-function object and string allocation counts (jcmd mem.histogram)
up trace mem.histogram examples/quicklab_diagnostics/pipeline_slow.up

# 4. Print exact chronological flight-recorder events (fn.enter / fn.exit)
up trace events --limit 30 examples/quicklab_diagnostics/pipeline_slow.up

# 5. List running up / upx / udb processes and inspect a live PID (jcmd -l / VM.info)
up trace ps
up trace inspect <pid>
```

Once a slow subtree stands out in the call tree or flamegraph, attach `udb --trace` on that function to inspect its local variables and lexical scope ownership line by line.

## Subcommands and Flags

| Subcommand | Equivalent Workflow | Output |
| --- | --- | --- |
| `up trace [run\|calltree] <file.up>` | Exact call-tree profiling | ASCII call subtree with `[HOTSPOT]` markers + Top Hotspots by Self Time |
| `up trace flame -o <prefix> <file.up>` | Flamegraph export | `<prefix>_dark.svg` and `<prefix>_light.svg` icicle flamegraphs |
| `up trace events [--limit N] <file.up>` | JFR-style event timeline | Timestamped `fn.enter` / `fn.exit` stream with call depth and live obj/str counts |
| `up trace mem.histogram <file.up>` | `jcmd GC.class_histogram` | Functions ranked by allocated managed objects, strings, and peak live count |
| `up trace vm.stats <file.up>` | `jcmd VM.info` + trace | Combined call subtree, self-time hotspots, allocation histogram, and RSS |
| `up trace ps` | `jcmd -l` | Lists active `up`, `upx`, and `udb` processes with PID, threads, RSS, and command |
| `up trace inspect <pid>` | `jcmd <pid> VM.native_memory` | Reads `/proc/<pid>` for state, threads, `VmRSS`, `VmPeak`, `VmSize`, open FDs, and context switches |

| Flag | Description |
| --- | --- |
| `-O0`, `-O2`, `-O3` | LLVM optimization level for the traced binary (default: `-O2`) |
| `--svg <prefix>`, `-o <prefix>` | Write `<prefix>_dark.svg` and `<prefix>_light.svg` flamegraph views |
| `--tree-svg <prefix>` | Write `<prefix>_dark.svg` and `<prefix>_light.svg` node-edge call-subtree diagrams |
| `--json <path.json>` | Export Chrome Trace / Perfetto JSON (`ph: "B"` / `"E"` events with line and memory args) |
| `--mermaid <path.mmd>` | Export a `flowchart TD` Mermaid call tree |
| `--top`, `--events`, `--hist` | Add hotspot table, event timeline, or allocation histogram to any subcommand |
| `--limit <N>` | Maximum event rows printed by `events` (default: 40) |
| `--no-cache` | Force recompilation of the traced binary |

## Perfetto and Chrome Trace Integration

The JSON written by `--json` (or `trace export <path.json>` inside `udb`) follows the standard Trace Event Format. Open `https://ui.perfetto.dev` or `chrome://tracing` and load the file to inspect exact nanosecond call spans alongside per-span `live_obj` and `live_str` arguments.

## Live Tracing Inside `udb`

When you already have an interactive `udb` or `upx debug` session open, start with `--trace` or toggle tracing at any breakpoint:

```text
udb> trace on
udb> c
udb> trace tree
udb> trace events 20
udb> trace export session_trace.json
udb> jcmd vm
udb> jcmd mem
udb> jcmd stack
```

See [Interactive Debugger (`udb`)](./debug.md) and the [Diagnostics Quicklab](../guides/diagnostics_quicklab.md) for a full walkthrough.
