# Diagnostics Quicklab: Profiling, Subtree Tracing, and `udb` Optimization

This hands-on lab walks through a complete performance and memory investigation using `up profile`, `up trace` (`jcmd`), and `udb`. Starting from a real multi-stage pipeline with two hidden bottlenecks, you will capture baseline charts, pinpoint the exact slow subtree, inspect live scope allocations inside `udb`, apply targeted fixes, and verify the improvement with before/after diff charts.

## End-to-End Diagnostic Workflow

Each tool in the diagnostic chain answers a different question: `up profile` establishes statistical latency and dispersion, `up trace` isolates the slow call subtree, `udb` exposes live variables and scope ownership inside that subtree, and `up profile diff-chart` confirms the optimization quantitatively.

```mermaid
flowchart LR
  A["1. Baseline Profile (up profile save + chart)"] --> B["2. Subtree Trace (up trace --svg --tree-svg)"]
  B --> C["3. Live Debug (udb --trace + mem scopes + jcmd)"]
  C --> D["4. Targeted Fix (O(N) + StrBuf)"]
  D --> E["5. Verify Speedup (up profile diff-chart)"]
```

## Lab Setup

The lab uses two runnable programs in `examples/quicklab_diagnostics/` that compute the exact same verified output:

- **Baseline**: [pipeline_slow.up](../../examples/quicklab_diagnostics/pipeline_slow.up) — computes a pairwise XOR score with a nested loop in `scoreHotspot()` and builds a CSV summary with repeated string concatenation in `formatReport()`.
- **Optimized**: [pipeline_fast.up](../../examples/quicklab_diagnostics/pipeline_fast.up) — replaces the quadratic scan with a 64 bucket frequency histogram and switches `formatReport()` to `StrBuf`.

Verify both produce identical output first:

```bash
up run examples/quicklab_diagnostics/pipeline_slow.up
up run examples/quicklab_diagnostics/pipeline_fast.up
# Both print: quicklab_result 6606
```

---

## Step 1: Capture a Baseline Snapshot and Distribution Chart

Start by measuring the baseline across multiple runs and generating a monochrome distribution chart to establish ground truth before changing any code:

```bash
# Save a named baseline snapshot
up profile save quicklab-before -n 10 -w 2 -O3 examples/quicklab_diagnostics/pipeline_slow.up

# Render Dark & Light distribution charts from the 25 feature baseline snapshot
up profile chart v0.1.0-native-features -o docs/assets/profile_chart
```

<p align="center">
  <img src="../assets/profile_chart_dark.svg#gh-dark-mode-only" width="680" alt="up profile distribution chart dark" />
  <img src="../assets/profile_chart_light.svg#gh-light-mode-only" width="680" alt="up profile distribution chart light" />
</p>

Each horizontal bar shows `mean` latency, the interior tick marks `median` (`p50`), and the whisker spans `min..p95` alongside `CV%` variance so noisy runs stand out immediately.

---

## Step 2: Pinpoint the Bottleneck Subtree with `up trace`

Next, trace the exact call tree of `pipeline_slow.up` to discover which subtree dominates both execution time and allocations:

```bash
up trace vm.stats \
  --svg docs/assets/trace_flame \
  --tree-svg docs/assets/trace_subtree \
  --json /tmp/quicklab_trace.json \
  --mermaid /tmp/quicklab_tree.mmd \
  examples/quicklab_diagnostics/pipeline_slow.up
```

The terminal call tree immediately flags `runPipeline()` -> `scoreHotspot()` as `[HOTSPOT]` and shows `formatReport()` allocating hundreds of intermediate strings in the memory histogram:

```text
Call-Tree Subtree Profile (total=7.77ms, events=12, peak_obj=2, peak_str=1, rss=1784 KiB)
  main()  100.0%  incl=7.77ms  self=0.010ms  calls=1  +0 obj  +0 str
  └── runPipeline()  99.9%  incl=7.76ms  self=0.001ms  calls=1  +0 obj  +0 str [HOTSPOT]
      ├── scoreHotspot()  93.0%  incl=7.23ms  self=7.23ms  calls=1  +0 obj  +0 str [HOTSPOT]
      ├── formatReport()  5.4%  incl=0.416ms  self=0.416ms  calls=1  +0 obj  +1 str
      ├── ingestRecords()  0.9%  incl=0.070ms  self=0.070ms  calls=1  +1 obj  +0 str
      └── normalizeBatch()  0.6%  incl=0.044ms  self=0.044ms  calls=1  +1 obj  +0 str
```

Inspect the two generated SVG views to confirm both the width proportion (flamegraph) and call-path hierarchy (subtree diagram):

<p align="center">
  <img src="../assets/trace_flame_dark.svg#gh-dark-mode-only" width="680" alt="Quicklab flamegraph dark" />
  <img src="../assets/trace_flame_light.svg#gh-light-mode-only" width="680" alt="Quicklab flamegraph light" />
</p>

<p align="center">
  <img src="../assets/trace_subtree_dark.svg#gh-dark-mode-only" width="680" alt="Quicklab call subtree diagram dark" />
  <img src="../assets/trace_subtree_light.svg#gh-light-mode-only" width="680" alt="Quicklab call subtree diagram light" />
</p>

---

## Step 3: Step Into the Hotspot with `udb --trace` and `jcmd`

Now attach `udb` with live tracing enabled, break on `scoreHotspot` and `formatReport`, and inspect lexical scope allocations and runtime diagnostics:

```bash
udb --trace examples/quicklab_diagnostics/pipeline_slow.up
```

At the `udb>` prompt, step through both hotspots and inspect the live trace summary, lexical scope stack, and `jcmd` runtime status:

```text
udb> b scoreHotspot
udb> b formatReport
udb> c                    # stops at scoreHotspot() entry
udb> bt                   # #0 scoreHotspot() -> #1 runPipeline() -> #2 main()
udb> fin                  # step out of scoreHotspot()
udb> trace tree           # verify scoreHotspot() self time vs ingestRecords/normalizeBatch
udb> c                    # stops at formatReport() entry
udb> mem mark             # zero the leak/allocation baseline before the loop
udb> fin                  # finish formatReport()
udb> mem                  # inspect +600 live string delta inside the scope
udb> mem scopes           # confirm which lexical scope owns the temporary strings
udb> jcmd vm              # inspect PID, RSS, call depth, and trace buffer status
udb> trace export /tmp/quicklab_udb.json
udb> c
```

Watch the complete live session recorded with `termrec`:

<p align="center">
  <img src="../assets/trace_dark.svg#gh-dark-mode-only" width="680" alt="up trace and udb live tracing session" />
  <img src="../assets/trace_light.svg#gh-light-mode-only" width="680" alt="up trace and udb live tracing session" />
</p>

---

## Step 4: Inspect a Running Process (`up trace ps` and `up trace inspect`)

For long-running services or background workers, `up trace` offers `jcmd`-style zero-restart process discovery and inspection:

```bash
# List active up, upx, and udb processes
up trace ps

# Inspect a live PID for RSS, peak memory, threads, open FDs, and context switches
up trace inspect <pid>
```

---

## Step 5: Optimize and Verify with Before/After Diff Charts

Switch to `pipeline_fast.up` (O(N) 64 bucket histogram in `scoreHotspot()` and `StrBuf` in `formatReport()`), capture the new snapshot, and render a diverging diff chart:

```bash
up profile save quicklab-after -n 10 -w 2 -O3 examples/quicklab_diagnostics/pipeline_fast.up
up profile compare quicklab-before quicklab-after --threshold 5
up profile diff-chart quicklab-before quicklab-after -o docs/assets/profile_diff
```

<p align="center">
  <img src="../assets/profile_diff_dark.svg#gh-dark-mode-only" width="680" alt="Quicklab before vs after diff chart dark" />
  <img src="../assets/profile_diff_light.svg#gh-light-mode-only" width="680" alt="Quicklab before vs after diff chart light" />
</p>

Re-running `up trace mem.histogram examples/quicklab_diagnostics/pipeline_fast.up` confirms both dramatic latency reduction in `scoreHotspot()` and near-zero temporary string churn in `formatReport()`, with `Leak = 0` at scope exit.

## Quicklab Checklist

1. Baseline first (`up profile save` + `up profile chart`) so every optimization is grounded in measured `mean`, `p95`, and `CV%`.
2. Locate the dominant subtree (`up trace vm.stats --svg --tree-svg`) before guessing which loop to rewrite.
3. Confirm allocation ownership inside `udb` (`mem scopes`, `mem mark`, `trace tree`, `jcmd vm`).
4. Gate regressions automatically in CI (`up profile compare <base> <head> --fail-on-regression`).
