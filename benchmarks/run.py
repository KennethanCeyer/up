#!/usr/bin/env python3
"""Reproducible multi-language benchmark runner with strict output parity checks."""
import argparse
import glob
import os
import re
import shutil
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BG_SUITES = ["binary_trees", "fannkuch_redux", "mandelbrot_mt", "nbody", "spectral_norm"]
ALL_LANGS = ["up", "c", "cpp", "rust", "go", "csharp", "kotlin", "python"]
THREAD_COUNTS = [1000, 2000, 4000, 8000, 16000]
RSS_RE = re.compile(r"Maximum resident set size \(kbytes\): (\d+)")


def clean_env():
    env = os.environ.copy()
    if "LD_LIBRARY_PATH" in env:
        parts = [p for p in env["LD_LIBRARY_PATH"].split(":") if p]
        if parts:
            env["LD_LIBRARY_PATH"] = ":".join(parts)
        else:
            del env["LD_LIBRARY_PATH"]
    return env


def run_measured(cmd, env, runs=5, rss_runs=3, warmup=1):
    out0 = None
    for _ in range(warmup):
        r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=180)
        if r.returncode != 0:
            raise RuntimeError(f"failed: {cmd}\n{r.stdout}\n{r.stderr}")
        out0 = r.stdout.strip()
    times = []
    for _ in range(runs):
        t0 = time.perf_counter()
        r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=180)
        dt = (time.perf_counter() - t0) * 1000.0
        if r.returncode != 0:
            raise RuntimeError(f"failed: {cmd}\n{r.stdout}\n{r.stderr}")
        times.append(dt)
        if out0 is None:
            out0 = r.stdout.strip()
    rss = []
    for _ in range(rss_runs):
        r = subprocess.run(["/usr/bin/time", "-v"] + cmd, env=env, capture_output=True, text=True, timeout=180)
        m = RSS_RE.search(r.stderr)
        if m:
            rss.append(int(m.group(1)))
    return round(statistics.median(times), 2), int(statistics.median(rss)), out0


def build_lang(suite, lang, src_dir, build_dir, up_bin, env):
    out_bin = build_dir / f"{suite}_{lang}"
    if lang == "up":
        cdir = tempfile.mkdtemp(prefix="up_bench_cache_")
        e = env.copy()
        e["UP_CACHE_DIR"] = cdir
        r = subprocess.run([up_bin, "build", "-O3", "--no-cache", "-o", str(out_bin), str(src_dir / "main.up")], env=e, capture_output=True, text=True)
        shutil.rmtree(cdir, ignore_errors=True)
        if r.returncode != 0:
            raise RuntimeError(f"up build {suite}: {r.stdout}\n{r.stderr}")
        return [str(out_bin)]
    if lang == "c":
        flags = ["gcc", "-O3", str(src_dir / "main.c"), "-o", str(out_bin), "-lm"]
        if suite == "mandelbrot_mt":
            flags.append("-lpthread")
        subprocess.run(flags, env=env, check=True)
        return [str(out_bin)]
    if lang == "cpp":
        flags = ["g++", "-O3", "-std=c++17", str(src_dir / "main.cpp"), "-o", str(out_bin), "-lm"]
        if suite in ("mandelbrot_mt", "thread_scaling"):
            flags.append("-lpthread")
        subprocess.run(flags, env=env, check=True)
        return [str(out_bin)]
    if lang == "rust":
        subprocess.run(["rustc", "-O", str(src_dir / "main.rs"), "-o", str(out_bin)], env=env, check=True)
        return [str(out_bin)]
    if lang == "go":
        subprocess.run(["go", "build", "-o", str(out_bin), str(src_dir / "main.go")], cwd=str(src_dir), env=env, check=True)
        return [str(out_bin)]
    if lang == "csharp":
        cs_work = build_dir / f"cs_{suite}"
        shutil.copytree(src_dir, cs_work, dirs_exist_ok=True)
        subprocess.run(["dotnet", "build", "-c", "Release", "--nologo", "-v", "q"], cwd=str(cs_work), env=env, check=True)
        dlls = sorted(glob.glob(str(cs_work / "bin/Release/net*/bench.dll")))
        return ["dotnet", dlls[0]]
    if lang == "kotlin":
        jar = build_dir / f"{suite}_kt.jar"
        kotlinc = os.environ.get("KOTLINC_BIN", "kotlinc")
        java = os.environ.get("JAVA_BIN", "java")
        subprocess.run([kotlinc, str(src_dir / "Main.kt"), "-include-runtime", "-d", str(jar)], env=env, check=True)
        return [java, "-jar", str(jar)]
    if lang == "python":
        py = src_dir / ("main_threads.py" if suite == "thread_scaling" else "main.py")
        return ["python3", str(py)]
    raise ValueError(lang)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default=",".join(BG_SUITES + ["thread_scaling"]))
    ap.add_argument("--langs", default=",".join(ALL_LANGS))
    ap.add_argument("--runs", type=int, default=5)
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args()

    suites = [s.strip() for s in args.only.split(",") if s.strip()]
    langs = [l.strip() for l in args.langs.split(",") if l.strip()]
    up_bin = os.environ.get("UP_BIN", "up")
    env = clean_env()

    with tempfile.TemporaryDirectory(prefix="up_bench_build_") as td:
        bdir = Path(td)
        for suite in suites:
            print(f"\n=== {suite} ===", flush=True)
            if suite == "thread_scaling":
                expected = {}
                for lang in langs:
                    sdir = ROOT / suite / lang
                    if not sdir.is_dir():
                        continue
                    cmd = build_lang(suite, lang, sdir, bdir, up_bin, env)
                    counts = [1000] if args.verify_only else THREAD_COUNTS
                    for n in counts:
                        runs = 1 if args.verify_only else args.runs
                        rss_runs = 1 if args.verify_only else 3
                        t_ms, rss_kb, out = run_measured(cmd + [str(n)], env, runs=runs, rss_runs=rss_runs, warmup=0 if args.verify_only else 1)
                        if n not in expected:
                            expected[n] = out
                        elif out != expected[n]:
                            raise AssertionError(f"OUTPUT MISMATCH in {suite} {lang} N={n}: {out!r} != {expected[n]!r}")
                        print(f"  {lang:8s} N={n:5d} | {t_ms:7.2f} ms | {rss_kb/1024.0:6.2f} MB | OK", flush=True)
            else:
                ref_out = None
                for lang in langs:
                    sdir = ROOT / suite / lang
                    if not sdir.is_dir():
                        continue
                    cmd = build_lang(suite, lang, sdir, bdir, up_bin, env)
                    runs = 1 if (args.verify_only or lang == "python") else args.runs
                    rss_runs = 1 if (args.verify_only or lang == "python") else 3
                    t_ms, rss_kb, out = run_measured(cmd, env, runs=runs, rss_runs=rss_runs, warmup=0 if (args.verify_only or lang == "python") else 1)
                    if ref_out is None:
                        ref_out = out
                    elif out != ref_out:
                        raise AssertionError(f"OUTPUT MISMATCH in {suite} {lang}:\nGOT:\n{out}\nEXPECTED:\n{ref_out}")
                    print(f"  {lang:8s} | {t_ms:8.2f} ms | {rss_kb/1024.0:6.2f} MB | OK", flush=True)


if __name__ == "__main__":
    main()
