#!/usr/bin/env python3
"""Reproducible compiler-phase and runtime performance regression suite for `up`.

Usage:
  python3 benchmarks/perf_regression.py --up /path/to/up --runtime runtime --out results.json
  python3 benchmarks/perf_regression.py --compare base.json head.json --threshold 15
"""

import argparse
import json
import os
import resource
import statistics
import subprocess
import sys
import tempfile
import time

MICROBENCH_SRC = r'''
import json
import regex

class Shape {
    x: int
    y: int
    func init(x: int, y: int) {
        this.x = x
        this.y = y
    }
    virtual func score(k: int) -> int {
        return this.x * k + this.y
    }
}

class Rect extends Shape {
    w: int
    func init(x: int, y: int, w: int) {
        this.x = x
        this.y = y
        this.w = w
    }
    virtual func score(k: int) -> int {
        return (this.x + this.w) * k - this.y
    }
}

func benchIntLoop() -> int {
    s = 0
    for i in range(2000000) {
        s = (s + i * 3) ^ (i >> 2)
    }
    return s
}

func benchFloatLoop() -> float {
    acc = 1.0
    for i in range(1, 500000) {
        f = float(i)
        acc = acc + 1.0 / (f * f + 1.0)
    }
    return acc
}

func benchStrings() -> int {
    total = 0
    for i in range(5000) {
        s = "alpha,beta,gamma," + str(i)
        parts = s.split(",")
        joined = parts.join("-").replace("beta", "BETA")
        total += len(joined)
    }
    return total
}

func benchListMap() -> int {
    xs = List<int>()
    m = Map<str, int>()
    for i in range(10000) {
        xs.push(i * 7 % 997)
        m["k" + str(i % 256)] = i
    }
    acc = 0
    for i in range(256) {
        k = "k" + str(i)
        if m.has(k) { acc += m[k] }
    }
    while len(xs) > 100 { _ = xs.pop() }
    return acc + len(xs)
}

func benchJson() -> int {
    payload = "{\"name\":\"up\",\"items\":[1,2,3,4,5,6,7,8],\"nested\":{\"ok\":true,\"val\":42}}"
    acc = 0
    for i in range(4000) {
        doc = json.parse(payload)
        acc += doc.get("items").len() + doc.get("nested").get("val").asInt()
        _ = doc.stringify()
    }
    return acc
}

func benchRegex() -> int {
    rx = regex.compile("[0-9]+")
    acc = 0
    for i in range(2000) {
        acc += rx.count("id=123 code=456 port=8080")
        _ = rx.replaceAll("a12 b34 c56", "#")
    }
    return acc
}

func makeAdder(base: int) -> func(int) -> int {
    return (x: int) => x + base
}

func benchClosures() -> int {
    f1 = makeAdder(7)
    f2 = makeAdder(13)
    acc = 0
    for i in range(200000) {
        acc += f1(i) - f2(i)
    }
    return acc
}

func benchOop() -> int {
    objs = List<Shape>()
    for i in range(20) {
        if i % 2 == 0 {
            objs.push(Shape(i, i + 1))
        } else {
            objs.push(Rect(i, i + 1, i + 2))
        }
    }
    acc = 0
    for r in range(5000) {
        for i in range(len(objs)) {
            acc += objs[i].score(r & 7)
        }
    }
    return acc
}

func main() {
    args = os.args()
    which = "all"
    if len(args) > 1 { which = args[1] }
    if which == "int_loop" { print(benchIntLoop()) }
    else if which == "float_loop" { print(benchFloatLoop()) }
    else if which == "strings" { print(benchStrings()) }
    else if which == "list_map" { print(benchListMap()) }
    else if which == "json" { print(benchJson()) }
    else if which == "regex" { print(benchRegex()) }
    else if which == "closures" { print(benchClosures()) }
    else if which == "oop" { print(benchOop()) }
    else {
        print(benchIntLoop(), benchStrings(), benchListMap(), benchJson(), benchRegex(), benchClosures(), benchOop())
    }
}
'''


def run_timed(cmd, env=None, cwd=None, runs=5, warmup=1):
    for _ in range(warmup):
        subprocess.run(cmd, env=env, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    times_ms = []
    peak_rss_kb = 0
    for _ in range(runs):
        t0 = time.perf_counter()
        p = subprocess.run(cmd, env=env, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
        dt = (time.perf_counter() - t0) * 1000.0
        times_ms.append(dt)
        ru = resource.getrusage(resource.RUSAGE_CHILDREN)
        if ru.ru_maxrss > peak_rss_kb:
            peak_rss_kb = ru.ru_maxrss
    return {
        "median_ms": round(statistics.median(times_ms), 2),
        "min_ms": round(min(times_ms), 2),
        "max_ms": round(max(times_ms), 2),
        "peak_rss_kb": peak_rss_kb,
    }


def measure_suite(up_bin, runtime_dir, repo_dir, runs):
    env = os.environ.copy()
    env["UP_RUNTIME_DIR"] = os.path.abspath(runtime_dir)
    results = {}

    with tempfile.TemporaryDirectory() as td:
        env["UP_CACHE_DIR"] = os.path.join(td, "cache")
        os.makedirs(env["UP_CACHE_DIR"], exist_ok=True)

        # 1. Compiler phase latencies
        results["phase_check_lexer"] = run_timed(
            [up_bin, "check", os.path.join(repo_dir, "src/lexer.up")],
            env=env, cwd=repo_dir, runs=runs, warmup=1,
        )
        results["phase_emit_llvm_self"] = run_timed(
            [up_bin, "emit-llvm", "-o", os.path.join(td, "self.ll"), os.path.join(repo_dir, "src/main.up")],
            env=env, cwd=repo_dir, runs=max(3, runs - 2), warmup=1,
        )

        # Build microbenchmark binary (-O3) and measure cold build
        bench_src = os.path.join(td, "micro.up")
        bench_bin = os.path.join(td, "micro_bin")
        with open(bench_src, "w") as f:
            f.write("import os\n" + MICROBENCH_SRC)

        results["phase_build_micro_O3"] = run_timed(
            [up_bin, "build", "-O3", "--no-cache", "-o", bench_bin, bench_src],
            env=env, cwd=repo_dir, runs=3, warmup=0,
        )
        results["phase_test_core"] = run_timed(
            [up_bin, "test", os.path.join(repo_dir, "tests/core_features_test.up")],
            env=env, cwd=repo_dir, runs=3, warmup=1,
        )

        # 2. Core runtime microbenchmarks
        for name in ["int_loop", "float_loop", "strings", "list_map", "json", "regex", "closures", "oop"]:
            results["rt_" + name] = run_timed([bench_bin, name], env=env, runs=runs, warmup=1)

    return results


def compare_results(base_path, head_path, threshold_pct):
    with open(base_path) as f:
        base = json.load(f)["metrics"]
    with open(head_path) as f:
        head = json.load(f)["metrics"]

    print(f"{'Metric':<26} {'Base (ms)':>10} {'Head (ms)':>10} {'Delta':>9} {'Status':>8}")
    print("-" * 68)
    regressions = []
    for k in sorted(set(base.keys()) & set(head.keys())):
        b = base[k]["median_ms"]
        h = head[k]["median_ms"]
        delta = ((h - b) / b * 100.0) if b > 0 else 0.0
        # Ignore tiny <2ms jitter on sub-10ms cases
        is_reg = delta > threshold_pct and (h - b) > 2.0
        status = "REGRESS" if is_reg else "OK"
        if is_reg:
            regressions.append((k, b, h, delta))
        print(f"{k:<26} {b:10.2f} {h:10.2f} {delta:+8.1f}% {status:>8}")
    if regressions:
        print(f"\nFAIL: {len(regressions)} performance regression(s) > {threshold_pct}% detected.")
        return 1
    print(f"\nPASS: no regressions > {threshold_pct}%.")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--up", default="up")
    ap.add_argument("--runtime", default="runtime")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--runs", type=int, default=5)
    ap.add_argument("--out", default="")
    ap.add_argument("--compare", nargs=2, metavar=("BASE", "HEAD"))
    ap.add_argument("--threshold", type=float, default=15.0)
    args = ap.parse_args()

    if args.compare:
        sys.exit(compare_results(args.compare[0], args.compare[1], args.threshold))

    metrics = measure_suite(args.up, args.runtime, args.repo, args.runs)
    payload = {
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "metrics": metrics,
    }
    if args.out:
        with open(args.out, "w") as f:
            json.dump(payload, f, indent=2)
    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
