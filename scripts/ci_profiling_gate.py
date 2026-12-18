#!/usr/bin/env python3
"""Strict CI Profiling & Performance Gate for `up`.

Runs against the final stage-3 self-hosted `up` compiler binary and enforces:
  1. Completeness: all 25 per-feature profile benchmarks across 8 categories succeed
  2. Zero Heap Leaks: `leaked == 0` across every single profiled case
  3. Statistical Integrity: valid monotonic min <= median <= p95 <= p99 <= max
  4. Binary Size Ceiling: compiled feature-suite executable stays under budget
  5. Peak Memory Ceiling: peak RSS stays under budget across all 25 cases
  6. Cold Compile Latency Ceiling: cold -O3 build time stays under budget
  7. Runtime Latency Ceilings: per-case and aggregate median latency budgets
  8. Hardware-Independent Optimizer Effectiveness: -O3 beats -O0 on compute loop (>=1.5x)
  9. Call-Tree Profiler Validity: `up profile tree` succeeds with structured output
 10. Optional Compiler-Phase + Microbenchmark Suite (`benchmarks/perf_regression.py`)
 11. Baseline Delta Report vs `.up-profiles/v0.1.0-native-features.json`
"""

import argparse
import json
import math
import os
import platform
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
IS_WIN = platform.system() == "Windows"

EXPECTED_CATEGORIES = {
    "compute",
    "strings",
    "collections",
    "memory",
    "abstraction",
    "exceptions",
    "concurrency",
    "stdlib",
}


def run_cmd(cmd: list[str], env: dict[str, str], cwd: Path, timeout: int = 300) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        env=env,
        cwd=str(cwd),
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )


def main() -> int:
    ap = argparse.ArgumentParser(description="Strict CI profiling gate for up")
    ap.add_argument("--up", default=os.environ.get("UP_BIN", "up"), help="Path to final stage-3 up binary")
    ap.add_argument("--runtime", default=os.environ.get("UP_RUNTIME_DIR", str(ROOT / "runtime")))
    ap.add_argument("--runs", type=int, default=5)
    ap.add_argument("--warmup", type=int, default=1)
    ap.add_argument("--max-case-ms", type=float, default=600.0 if IS_WIN else 300.0)
    ap.add_argument("--max-total-ms", type=float, default=3000.0 if IS_WIN else 1500.0)
    ap.add_argument("--max-compile-ms", type=float, default=120000.0 if IS_WIN else 60000.0)
    ap.add_argument("--max-bin-bytes", type=int, default=4 * 1024 * 1024 if IS_WIN else 2 * 1024 * 1024)
    ap.add_argument("--max-rss-kib", type=int, default=196608 if IS_WIN else 131072)
    ap.add_argument("--min-o3-speedup", type=float, default=2.0)
    ap.add_argument("--with-perf-suite", action="store_true", help="Also run benchmarks/perf_regression.py phase & runtime gate")
    ap.add_argument("--json", dest="json_out", default="", help="Write JSON profiling gate report")
    ap.add_argument("--md", dest="md_out", default="", help="Write Markdown profiling gate summary")
    ap.add_argument("--github-summary", action="store_true", help="Append Markdown summary to GITHUB_STEP_SUMMARY")
    args = ap.parse_args()

    t_start = time.perf_counter()
    env = os.environ.copy()
    env["UP_RUNTIME_DIR"] = str(Path(args.runtime).resolve())
    env["NO_COLOR"] = "1"

    checks: list[dict] = []
    failures: list[str] = []

    def record(name: str, ok: bool, detail: str) -> None:
        checks.append({"name": name, "ok": ok, "detail": detail})
        print(f"[{'PASS' if ok else 'FAIL'}] {name}: {detail}")
        if not ok:
            failures.append(f"{name}: {detail}")

    head_data: dict = {}
    compare_table = ""
    perf_data: dict = {}

    with tempfile.TemporaryDirectory(prefix="up-prof-gate-") as td:
        tmp = Path(td)
        snap_dir = tmp / "snaps"
        cache_dir = tmp / "cache"
        snap_dir.mkdir(parents=True, exist_ok=True)
        cache_dir.mkdir(parents=True, exist_ok=True)
        env["UP_CACHE_DIR"] = str(cache_dir)

        head_json = tmp / "ci_head.json"
        head_md = tmp / "ci_head.md"
        prof_suite = ROOT / "benchmarks" / "profile" / "features_prof.up"

        # 1. Run full 25-feature profile suite at -O3 with cold compile measurement
        p_prof = run_cmd(
            [
                args.up, "profile", "save", "ci-head",
                "-n", str(args.runs),
                "-w", str(args.warmup),
                "-O3", "--no-cache",
                "--dir", str(snap_dir),
                "--json", str(head_json),
                "--md", str(head_md),
                str(prof_suite),
            ],
            env, ROOT, timeout=300,
        )
        if p_prof.returncode != 0 or not head_json.exists():
            record(
                "feature_suite_exec",
                False,
                f"up profile failed (rc={p_prof.returncode}): {(p_prof.stderr or p_prof.stdout).strip()[:400]}",
            )
        else:
            head_data = json.loads(head_json.read_text(encoding="utf-8"))
            cases = head_data.get("cases", [])
            cats = {c.get("category", "") for c in cases}

            # Gate 1: Completeness
            comp_ok = len(cases) >= 25 and EXPECTED_CATEGORIES.issubset(cats)
            record(
                "completeness_25_cases_8_categories",
                comp_ok,
                f"{len(cases)} cases across {len(cats)} categories ({', '.join(sorted(cats))})",
            )

            # Gate 2: Zero managed heap leaks
            leaked_cases = [f"{c['name']}={c.get('leaked')}" for c in cases if c.get("leaked", -1) != 0]
            record(
                "zero_heap_leaks",
                len(leaked_cases) == 0,
                "0 leaks across all cases" if not leaked_cases else f"leaks detected: {', '.join(leaked_cases)}",
            )

            # Gate 3: Statistical integrity
            stat_errs = []
            for c in cases:
                nm = c.get("name", "?")
                vals = [c.get(k, float("nan")) for k in ("minMs", "meanMs", "medianMs", "p95Ms", "p99Ms", "maxMs")]
                if any(not isinstance(v, (int, float)) or not math.isfinite(v) or v < 0 for v in vals):
                    stat_errs.append(f"{nm}: non-finite/negative")
                elif c.get("n") != args.runs:
                    stat_errs.append(f"{nm}: n={c.get('n')} != {args.runs}")
                elif not (vals[0] <= vals[2] + 1e-6 and vals[2] <= vals[3] + 1e-6 and vals[3] <= vals[4] + 1e-6 and vals[4] <= vals[5] + 1e-6):
                    stat_errs.append(f"{nm}: non-monotonic percentiles {vals}")
            record(
                "statistical_integrity",
                len(stat_errs) == 0,
                f"all {len(cases)} cases have valid monotonic statistics" if not stat_errs else "; ".join(stat_errs[:5]),
            )

            # Gate 4: Binary footprint ceiling
            max_bin = max((c.get("binBytes", 0) for c in cases), default=0)
            bin_ok = 4096 <= max_bin <= args.max_bin_bytes
            record(
                "binary_size_budget",
                bin_ok,
                f"{max_bin:,} B ({max_bin / 1024.0:.1f} KiB) <= {args.max_bin_bytes:,} B budget",
            )

            # Gate 5: Peak RSS memory ceiling
            max_rss = max((c.get("peakRssKib", 0) for c in cases), default=0)
            rss_ok = max_rss <= args.max_rss_kib
            record(
                "peak_rss_budget",
                rss_ok,
                f"{max_rss:,} KiB ({max_rss / 1024.0:.1f} MiB) <= {args.max_rss_kib:,} KiB budget",
            )

            # Gate 6: Cold -O3 compile latency ceiling
            max_compile = max((c.get("compileMs", 0.0) for c in cases), default=0.0)
            compile_ok = 0.0 < max_compile <= args.max_compile_ms
            record(
                "cold_compile_latency_budget",
                compile_ok,
                f"{max_compile:.1f} ms <= {args.max_compile_ms:.0f} ms budget",
            )

            # Gate 7: Per-case and aggregate runtime latency ceilings
            slow_cases = [f"{c['name']}={c['medianMs']:.2f}ms" for c in cases if c.get("medianMs", 0.0) > args.max_case_ms]
            total_median_ms = sum(c.get("medianMs", 0.0) for c in cases)
            slowest = max(cases, key=lambda c: c.get("medianMs", 0.0)) if cases else {"name": "none", "medianMs": 0.0}
            record(
                "per_case_latency_budget",
                len(slow_cases) == 0,
                f"slowest={slowest['name']} ({slowest['medianMs']:.2f} ms) <= {args.max_case_ms:.0f} ms" if not slow_cases else f"exceeded budget: {', '.join(slow_cases)}",
            )
            record(
                "aggregate_latency_budget",
                total_median_ms <= args.max_total_ms,
                f"sum(median)={total_median_ms:.2f} ms <= {args.max_total_ms:.0f} ms budget",
            )

            # Gate 8: Hardware-independent -O3 vs -O0 optimizer effectiveness check
            opt_case_name = "prof_collections_list_indexed_kernel"
            o3_case = next((c for c in cases if c.get("name") == opt_case_name), None)
            o0_json = tmp / "o0_kernel.json"
            p_o0 = run_cmd(
                [
                    args.up, "profile", "run",
                    "-n", str(args.runs),
                    "-w", str(args.warmup),
                    "-O0", "--no-cache",
                    "-f", opt_case_name,
                    "--dir", str(snap_dir),
                    "--json", str(o0_json),
                    str(prof_suite),
                ],
                env, ROOT, timeout=180,
            )
            if p_o0.returncode != 0 or not o0_json.exists() or o3_case is None:
                record(
                    "optimizer_o3_vs_o0_speedup",
                    False,
                    f"-O0 reference profile failed (rc={p_o0.returncode}): {(p_o0.stderr or p_o0.stdout).strip()[:200]}",
                )
            else:
                o0_cases = json.loads(o0_json.read_text(encoding="utf-8")).get("cases", [])
                o0_case = next((c for c in o0_cases if c.get("name") == opt_case_name), None)
                if o0_case is None:
                    record("optimizer_o3_vs_o0_speedup", False, f"{opt_case_name} missing in -O0 profile")
                else:
                    o0_ms = float(o0_case["medianMs"])
                    o3_ms = max(float(o3_case["medianMs"]), 0.001)
                    speedup = o0_ms / o3_ms
                    record(
                        "optimizer_o3_vs_o0_speedup",
                        speedup >= args.min_o3_speedup,
                        f"{opt_case_name}: -O0={o0_ms:.2f} ms vs -O3={o3_ms:.2f} ms ({speedup:.2f}x speedup >= {args.min_o3_speedup:.1f}x)",
                    )

            # Baseline comparison report (informational delta vs committed v0.1.0 snapshot)
            base_snap = ROOT / ".up-profiles" / "v0.1.0-native-features.json"
            if base_snap.exists():
                shutil.copy2(base_snap, snap_dir / base_snap.name)
                p_cmp = run_cmd(
                    [args.up, "profile", "compare", "v0.1.0-native-features", "ci-head", "--dir", str(snap_dir)],
                    env, ROOT, timeout=60,
                )
                if p_cmp.returncode == 0:
                    compare_table = p_cmp.stdout.strip()
                    record("baseline_snapshot_compare", True, "compared ci-head against v0.1.0-native-features")
                else:
                    record("baseline_snapshot_compare", False, f"compare failed (rc={p_cmp.returncode}): {p_cmp.stderr.strip()[:200]}")

        # Gate 9: Call-tree profiler (`up profile tree`) structural integrity
        quicklab_fast = ROOT / "examples" / "quicklab_diagnostics" / "pipeline_fast.up"
        if quicklab_fast.exists():
            p_tree = run_cmd([args.up, "profile", "tree", str(quicklab_fast)], env, ROOT, timeout=120)
            tree_out = p_tree.stdout + "\n" + p_tree.stderr
            tree_ok = p_tree.returncode == 0 and ("main" in tree_out or "ms" in tree_out or "us" in tree_out)
            record(
                "call_tree_profiler",
                tree_ok,
                "up profile tree produced structured call tree" if tree_ok else f"rc={p_tree.returncode}: {tree_out.strip()[:200]}",
            )

        # Gate 10: Optional compiler-phase + runtime microbenchmark suite
        if args.with_perf_suite:
            perf_json = tmp / "perf_regression.json"
            p_perf = run_cmd(
                [
                    sys.executable,
                    str(ROOT / "benchmarks" / "perf_regression.py"),
                    "--up", args.up,
                    "--runtime", str(Path(args.runtime).resolve()),
                    "--repo", str(ROOT),
                    "--runs", "3",
                    "--out", str(perf_json),
                ],
                env, ROOT, timeout=300,
            )
            if p_perf.returncode != 0 or not perf_json.exists():
                record(
                    "compiler_phase_perf_suite",
                    False,
                    f"perf_regression.py failed (rc={p_perf.returncode}): {(p_perf.stderr or p_perf.stdout).strip()[:300]}",
                )
            else:
                perf_data = json.loads(perf_json.read_text(encoding="utf-8")).get("metrics", {})
                budgets = {
                    "phase_check_lexer": 5000.0,
                    "phase_emit_llvm_self": 25000.0,
                    "phase_build_micro_O3": 60000.0,
                    "phase_test_core": 30000.0,
                    "rt_int_loop": 2000.0,
                    "rt_float_loop": 2000.0,
                    "rt_strings": 2000.0,
                    "rt_list_map": 2000.0,
                    "rt_json": 2000.0,
                    "rt_regex": 2000.0,
                    "rt_closures": 2000.0,
                    "rt_oop": 2000.0,
                }
                phase_errs = []
                for metric, limit in budgets.items():
                    if metric not in perf_data:
                        phase_errs.append(f"{metric}: missing")
                    elif perf_data[metric]["median_ms"] > limit:
                        phase_errs.append(f"{metric}={perf_data[metric]['median_ms']:.1f}ms > {limit:.0f}ms")
                record(
                    "compiler_phase_perf_suite",
                    len(phase_errs) == 0,
                    f"all {len(budgets)} compiler-phase & runtime metrics within strict budgets"
                    if not phase_errs else "; ".join(phase_errs),
                )

    elapsed_ms = (time.perf_counter() - t_start) * 1000.0
    passed = sum(1 for c in checks if c["ok"])
    failed = len(failures)

    payload = {
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "platform": f"{platform.system()} {platform.machine()}",
        "up_bin": args.up,
        "total_checks": len(checks),
        "passed": passed,
        "failed": failed,
        "elapsed_ms": round(elapsed_ms, 1),
        "checks": checks,
        "profile_snapshot": head_data,
        "compiler_phase_metrics": perf_data,
    }

    md_lines = [
        f"## Strict Profiling Gate ({platform.system()} {platform.machine()})",
        "",
        f"- **Status:** {'PASS' if failed == 0 else 'FAIL'} (`{passed}/{len(checks)}` gates passed in `{elapsed_ms / 1000.0:.1f}s`)",
        "",
        "| Gate | Status | Details |",
        "| --- | --- | --- |",
    ]
    for c in checks:
        st = "PASS" if c["ok"] else "FAIL"
        det = c["detail"].replace("|", "\\|")
        md_lines.append(f"| `{c['name']}` | **{st}** | {det} |")

    if perf_data:
        md_lines += [
            "",
            "### Compiler Phase & Runtime Microbenchmarks",
            "",
            "| Metric | Median (ms) | Min (ms) | Max (ms) |",
            "| --- | ---: | ---: | ---: |",
        ]
        for k in sorted(perf_data.keys()):
            m = perf_data[k]
            md_lines.append(f"| `{k}` | {m['median_ms']:.2f} | {m['min_ms']:.2f} | {m['max_ms']:.2f} |")

    if compare_table:
        md_lines += [
            "",
            "<details><summary>Delta vs v0.1.0-native-features baseline</summary>",
            "",
            "```text",
            compare_table,
            "```",
            "",
            "</details>",
        ]
    md_text = "\n".join(md_lines) + "\n"

    if args.json_out:
        Path(args.json_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json_out).write_text(json.dumps(payload, indent=2), encoding="utf-8")
    if args.md_out:
        Path(args.md_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.md_out).write_text(md_text, encoding="utf-8")
    if args.github_summary:
        gh_sum = os.environ.get("GITHUB_STEP_SUMMARY", "")
        if gh_sum:
            with open(gh_sum, "a", encoding="utf-8") as f:
                f.write("\n" + md_text + "\n")

    print(f"\n[ci_profiling_gate] checks={len(checks)}, passed={passed}, failed={failed}, elapsed={elapsed_ms/1000.0:.1f}s")
    if failed > 0:
        print("FAILURES:")
        for fl in failures:
            print(f"  - {fl}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
