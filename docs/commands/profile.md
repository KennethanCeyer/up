# Profiling and Performance Snapshots (`up profile`)

`up profile` measures individual language features and whole programs across `N` timed iterations with warmup, computes full distribution statistics, persists versioned JSON snapshots, and detects performance or memory regressions across commits.

<p align="center">
  <img src="../assets/profile_dark.svg#gh-dark-mode-only" width="680" alt="up profile and snapshot comparison demo" />
  <img src="../assets/profile_light.svg#gh-light-mode-only" width="680" alt="up profile and snapshot comparison demo" />
</p>

<p align="center">
  <sub>Running feature benchmarks, saving a versioned snapshot, and comparing against a baseline with <code>up profile</code>. Recorded with <a href="https://github.com/KennethanCeyer/termrec">termrec</a>.</sub>
</p>

## Quick Start

Run the built-in 25 feature suite or target individual files with explicit iteration counts, warmup rounds, and target triples:

```bash
# Run the built-in 25 feature profile suite (default: -O3, N=10, warmup=2)
up profile

# Profile a single feature file or filter by category/name
up profile -n 20 -w 3 -f collections benchmarks/profile/features_prof.up

# Profile a whole program executable
up profile -n 10 benchmarks/nbody/up/main.up

# Profile on WebAssembly (wasm32-wasi via Node.js WASI)
up profile --target wasm32-wasi -n 5 benchmarks/profile/features_prof.up
```

Each run prints an aligned summary table containing latency percentiles, dispersion (`StdDev` and `CV%`), peak memory, and managed heap leaks so you can judge both speed and measurement stability immediately.

## Versioned Snapshot Workflow

Save named snapshots before and after compiler or runtime changes to track latency, variance, binary size, and memory usage over time:

```bash
# 1. Capture a baseline snapshot (stored under .up-profiles/<name>.json)
up profile save v0.1.0-base -n 10 -w 2 -O3 --no-cache benchmarks/profile/features_prof.up

# 2. List all saved snapshots with git commit, target, and case counts
up profile list

# 3. After making changes, compare immediately against the baseline
up profile save v0.1.0-after -n 10 -w 2 -O3 --baseline v0.1.0-base --md docs/PERFORMANCE.md

# 4. Or compare any two historical snapshots offline
up profile compare v0.1.0-base v0.1.0-after --threshold 5.0

# 5. Enforce a CI regression gate (exits with code 2 if any case regresses > threshold%)
up profile compare v0.1.0-base v0.1.0-after --threshold 5.0 --fail-on-regression
```

Other snapshot management commands:
- `up profile show <name> [--md report.md]`: print a stored snapshot as a terminal table or export Markdown.
- `up profile delete <name>`: remove a stored snapshot JSON file.
- `UP_PROFILE_DIR` or `--dir <dir>`: change the snapshot directory (default `.up-profiles`).

## Writing Feature Profile Suites (`*_prof.up`)

Files ending in `_prof.up` (without `main()`) are compiled into an isolated in-process timing harness with nanosecond monotonic clocks (`time.nowNs()`) and per-iteration leak checks (`mem_live()`). Tag zero-argument functions with `@profile("<category>")` or prefix their names with `prof_<category>_`:

```up
@profile("collections")
func prof_collections_list_push_sum() {
    xs = List<int>()
    for i in range(200000) {
        xs.push(i * 3 + 1)
    }
    sum = 0
    for i in range(len(xs)) { sum += xs[i] }
    assert(sum > 0)
}
```

Files containing `func main()` are automatically profiled as whole-process binaries, recording cold/warm compile time, output binary size, peak RSS (or peak WASM linear memory), and end-to-end execution latency.

## Collected Statistics

Every profiled case records:

| Metric | Meaning |
| --- | --- |
| `N` | Number of measured iterations (after warmup iterations complete) |
| `Min` / `Max` | Fastest and slowest observed run (ms) |
| `Mean` / `Median (P50)` | Arithmetic mean and 50th percentile (ms) |
| `P95` / `P99` | Tail latency percentiles (ms) |
| `StdDev` / `CV (%)` | Sample standard deviation and coefficient of variation (`stddev / mean * 100`) |
| `Peak RSS (KiB)` | Peak resident memory (native) or peak linear memory (`wasm32-wasi`) |
| `Compile (ms)` / `Size (KiB)` | Compilation latency and stripped binary footprint |
| `Leak` | Live heap objects remaining after each profiled iteration (`0` required) |

## CLI Reference

| Option | Default | Description |
| --- | --- | --- |
| `-n, --runs <N>` | `10` | Measured iterations per case |
| `-w, --warmup <W>` | `2` | Unmeasured warmup iterations |
| `-O0\|-O1\|-O2\|-O3\|-Os` | `-O3` | LLVM 18 optimization level |
| `--target <triple>` | `native` | Target triple (`native`, `wasm32-wasi`) |
| `-f, --filter <pat>` | none | Substring filter on category or case name |
| `--save <name>` | none | Persist snapshot under `.up-profiles/<name>.json` |
| `--baseline <name>` | none | Compare current run against a saved snapshot |
| `--threshold <pct>` | `5.0` | Percentage threshold for `FASTER` / `SLOWER` status |
| `--fail-on-regression` | off | Exit with status `2` when regressions exceed threshold |
| `--md <file>` | none | Export full Markdown tables (including baseline delta) |
| `--json <file>` | none | Export raw snapshot JSON |
| `--no-cache` | off | Bypass build cache to measure cold compile time |
| `--dir <dir>` | `.up-profiles` | Snapshot storage directory |

## Charts, Diff Charts, and Call-Tree Subtree Views

Generate adaptive Light and Dark monochrome SVGs directly from any saved snapshot or profile a program's exact call subtree to identify which callee owns the latency:

```bash
# Distribution chart (mean bar, median tick, min..p95 whisker, CV%)
up profile chart v0.1.0-native-features -o docs/assets/profile_chart

# Diverging delta chart comparing two snapshots
up profile diff-chart quicklab-before quicklab-after -o docs/assets/profile_diff

# Exact call-tree subtree and flamegraph view for a program
up profile tree examples/quicklab_diagnostics/pipeline_slow.up
up profile flame -o out/flame examples/quicklab_diagnostics/pipeline_slow.up
```

<p align="center">
  <img src="../assets/profile_chart_dark.svg#gh-dark-mode-only" width="680" alt="up profile distribution chart dark" />
  <img src="../assets/profile_chart_light.svg#gh-light-mode-only" width="680" alt="up profile distribution chart light" />
</p>

<p align="center">
  <img src="../assets/profile_diff_dark.svg#gh-dark-mode-only" width="680" alt="up profile diff chart dark" />
  <img src="../assets/profile_diff_light.svg#gh-light-mode-only" width="680" alt="up profile diff chart light" />
</p>

See [Performance Ledger](../PERFORMANCE.md), [Exact Call-Tree Tracing (`up trace`)](./trace.md), and the [Diagnostics Quicklab](../guides/diagnostics_quicklab.md) for a step-by-step optimization walkthrough.
