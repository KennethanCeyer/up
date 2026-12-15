#!/usr/bin/env python3
"""
Master isolated benchmark orchestrator for `up`, `upx`, WebAssembly (`wasm32-wasi`), and Android.
Designed to run on a dedicated, fixed-spec machine (e.g., GCP n2-standard-8 Intel Ice Lake)
with strict per-target cache/memory cleanup between every benchmark run.
"""

import json
import os
import platform
import re
import statistics
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def run(cmd, cwd=None, check=True, timeout=1800, env=None):
    res = subprocess.run(
        cmd,
        shell=isinstance(cmd, str),
        cwd=cwd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        timeout=timeout,
        env=env,
    )
    if check and res.returncode != 0:
        raise RuntimeError(f"Command failed (rc={res.returncode}): {cmd}\nSTDOUT:\n{res.stdout}\nSTDERR:\n{res.stderr}")
    return res


def drop_caches():
    subprocess.run(
        "sync && sudo -n sh -c 'echo 3 > /proc/sys/vm/drop_caches' 2>/dev/null || true",
        shell=True,
    )
    time.sleep(0.5)


def get_meta():
    lscpu = run("lscpu", check=False).stdout
    model = ""
    m = re.search(r"Model name:\s+(.+)", lscpu)
    if m:
        model = m.group(1).strip()
    mem_gib = 0.0
    with open("/proc/meminfo") as f:
        for ln in f:
            if ln.startswith("MemTotal:"):
                mem_gib = round(int(ln.split()[1]) / (1024 * 1024), 1)
    def ver(cmd):
        return run(cmd, check=False).stdout.strip().splitlines()[0] if run(cmd, check=False).stdout.strip() else ""

    return {
        "timestamp_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "os": platform.platform(),
        "kernel": platform.release(),
        "cpu_model": model,
        "vcpus": os.cpu_count(),
        "ram_gib": mem_gib,
        "gcp_machine_type": ver("curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/machine-type 2>/dev/null | awk -F/ '{print $NF}'"),
        "gcp_cpu_platform": ver("curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/cpu-platform 2>/dev/null"),
        "gcp_zone": ver("curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/zone 2>/dev/null | awk -F/ '{print $NF}'"),
        "toolchains": {
            "up": ver("up version 2>&1 || echo self-hosted"),
            "gcc": ver("gcc --version"),
            "g++": ver("g++ --version"),
            "rustc": ver("rustc --version"),
            "go": ver("go version"),
            "dotnet": ver("dotnet --version"),
            "java": ver("java -version 2>&1"),
            "kotlinc": ver("kotlinc -version 2>&1"),
            "python3": ver("python3 --version"),
            "zig": ver("zig version"),
            "luajit": ver("luajit -v 2>&1"),
            "lua": ver("lua5.4 -v 2>&1"),
            "node": ver("node --version"),
            "bun": ver("bun --version"),
            "deno": ver("deno --version"),
            "flutter": ver("flutter --version 2>&1"),
        },
        "cleanup_protocol": "Clean temporary build dirs + sync + /proc/sys/vm/drop_caches before every suite and language target",
    }


def run_up_benchmarks_game():
    suites = ["nbody", "spectral_norm", "fannkuch_redux", "binary_trees", "mandelbrot_mt"]
    langs = ["up", "c", "cpp", "rust", "go", "csharp", "kotlin", "python"]
    out = {}
    for suite in suites:
        print(f"\n=== [up Benchmarks Game] {suite} ===")
        out[suite] = {}
        drop_caches()
        res = run(
            f"UP_BIN=$(which up) BENCH_ONLY={suite} BENCH_LANGS={','.join(langs)} BENCH_RUNS=5 up run benchmarks/run.up",
            cwd=ROOT,
        ).stdout
        print(res.strip())
        for ln in res.splitlines():
            m = re.match(r"\s*(\w+)\s+\|\s+([\d.]+)\s+ms\s+\|\s+([\d.]+)\s+MB\s+\|\s+OK", ln)
            if m:
                out[suite][m.group(1)] = {"median_ms": float(m.group(2)), "rss_mb": float(m.group(3))}
    return out


def run_thread_scaling():
    print("\n=== [up Thread Scaling] ===")
    langs = ["up", "go", "csharp", "kotlin", "rust", "cpp", "python"]
    out = {}
    drop_caches()
    res = run(
        f"UP_BIN=$(which up) BENCH_ONLY=thread_scaling BENCH_LANGS={','.join(langs)} BENCH_RUNS=5 up run benchmarks/run.up",
        cwd=ROOT,
    ).stdout
    print(res.strip())
    for ln in res.splitlines():
        m = re.match(r"\s*(\w+)\s+N=\s*(\d+)\s+\|\s+([\d.]+)\s+ms\s+\|\s+([\d.]+)\s+MB\s+\|\s+OK", ln)
        if m:
            lang, n, ms, mb = m.group(1), m.group(2), float(m.group(3)), float(m.group(4))
            out.setdefault(lang, {})[n] = {"median_ms": ms, "rss_mb": mb}
    return out


def run_compile_time():
    print("\n=== [up Multi-Module Cold Compile Time] ===")
    counts = [10, 25, 50]
    results = {}
    work = Path("/tmp/up_compile_bench_iso")

    def measure_cmd(cmd, cwd, pre_clean=None, runs=3):
        times = []
        for _ in range(runs):
            if pre_clean:
                pre_clean()
            drop_caches()
            t0 = time.perf_counter()
            run(cmd, cwd=cwd)
            times.append((time.perf_counter() - t0) * 1000.0)
        return round(statistics.median(times), 1)

    for n in counts:
        print(f"  -- {n} modules --")
        run(f"rm -rf {work}")
        work.mkdir(parents=True, exist_ok=True)
        # 1. up
        up_dir = work / "up"
        up_dir.mkdir()
        imports = []
        calls = []
        for i in range(n):
            (up_dir / f"m{i}.up").write_text(
                f"func f{i}(x: int) -> int {{\n    s = x\n    for k in range(10) {{ s = s + k * {i + 1} }}\n    return s\n}}\n"
            )
            imports.append(f"import f{i} from m{i}")
            calls.append(f"    acc += f{i}(acc % 17)")
        (up_dir / "main.up").write_text("\n".join(imports) + "\nfunc main() {\n    acc = 1\n" + "\n".join(calls) + "\n    print(acc)\n}\n")
        cdir = work / "up_cache"
        ms_up = measure_cmd(
            f"UP_CACHE_DIR={cdir} up build -O2 --no-cache -o {up_dir}/app main.up",
            cwd=up_dir,
            pre_clean=lambda: run(f"rm -rf {cdir} {up_dir}/app"),
        )
        results.setdefault("up", {})[str(n)] = ms_up

        # 2. C (gcc -O2)
        c_dir = work / "c"
        c_dir.mkdir()
        decls, ccalls, srcs = [], [], []
        for i in range(n):
            (c_dir / f"m{i}.c").write_text(f"long long f{i}(long long x) {{ long long s = x; for (int k = 0; k < 10; k++) s += k * {i + 1}; return s; }}\n")
            decls.append(f"long long f{i}(long long);")
            ccalls.append(f"acc += f{i}(acc % 17);")
            srcs.append(f"m{i}.c")
        (c_dir / "main.c").write_text("#include <stdio.h>\n" + "\n".join(decls) + "\nint main(){ long long acc=1; " + " ".join(ccalls) + ' printf("%lld\\n", acc); return 0; }\n')
        ms_c = measure_cmd(f"gcc -O2 main.c {' '.join(srcs)} -o app", cwd=c_dir, pre_clean=lambda: run(f"rm -f {c_dir}/app"))
        results.setdefault("c", {})[str(n)] = ms_c

        # 3. C++ (g++ -O2)
        cpp_dir = work / "cpp"
        cpp_dir.mkdir()
        srcs = []
        for i in range(n):
            (cpp_dir / f"m{i}.cpp").write_text(f"#include <vector>\nlong long f{i}(long long x) {{ long long s = x; for (int k = 0; k < 10; k++) s += k * {i + 1}; return s; }}\n")
            srcs.append(f"m{i}.cpp")
        (cpp_dir / "main.cpp").write_text("#include <iostream>\n" + "\n".join(decls) + "\nint main(){ long long acc=1; " + " ".join(ccalls) + ' std::cout << acc << "\\n"; return 0; }\n')
        ms_cpp = measure_cmd(f"g++ -O2 main.cpp {' '.join(srcs)} -o app", cwd=cpp_dir, pre_clean=lambda: run(f"rm -f {cpp_dir}/app"))
        results.setdefault("cpp", {})[str(n)] = ms_cpp

        # 4. Rust (rustc -O)
        rs_dir = work / "rs"
        rs_dir.mkdir()
        mods, rcalls = [], []
        for i in range(n):
            (rs_dir / f"m{i}.rs").write_text(f"pub fn f{i}(x: i64) -> i64 {{ let mut s = x; for k in 0..10 {{ s += k * {i + 1}; }} s }}\n")
            mods.append(f"mod m{i};")
            rcalls.append(f"acc += m{i}::f{i}(acc % 17);")
        (rs_dir / "main.rs").write_text("\n".join(mods) + "\nfn main() { let mut acc: i64 = 1; " + " ".join(rcalls) + ' println!("{}", acc); }\n')
        ms_rs = measure_cmd("rustc -O main.rs -o app", cwd=rs_dir, pre_clean=lambda: run(f"rm -f {rs_dir}/app"))
        results.setdefault("rust", {})[str(n)] = ms_rs

        # 5. Go (go build -a cold package compile, stdlib cached)
        go_dir = work / "go"
        go_dir.mkdir()
        (go_dir / "go.mod").write_text("module benchmod\ngo 1.23\n")
        gimports, gcalls = [], []
        for i in range(n):
            p = go_dir / f"m{i}"
            p.mkdir()
            (p / f"m{i}.go").write_text(f"package m{i}\nfunc F{i}(x int64) int64 {{ s := x; for k := int64(0); k < 10; k++ {{ s += k * {i + 1} }}; return s }}\n")
            gimports.append(f'\t"benchmod/m{i}"')
            gcalls.append(f"\tacc += m{i}.F{i}(acc % 17)")
        (go_dir / "main.go").write_text('package main\nimport (\n\t"fmt"\n' + "\n".join(gimports) + '\n)\nfunc main() {\n\tvar acc int64 = 1\n' + "\n".join(gcalls) + "\n\tfmt.Println(acc)\n}\n")
        ms_go = measure_cmd("go build -o app .", cwd=go_dir, pre_clean=lambda: run(f"rm -f {go_dir}/app && go clean -cache"))
        results.setdefault("go", {})[str(n)] = ms_go

        # 6. C# (dotnet build -c Release --no-incremental)
        cs_dir = work / "cs"
        cs_dir.mkdir()
        (cs_dir / "App.csproj").write_text("<Project Sdk=\"Microsoft.NET.Sdk\"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net8.0</TargetFramework></PropertyGroup></Project>\n")
        cscalls = []
        for i in range(n):
            (cs_dir / f"M{i}.cs").write_text(f"public static class M{i} {{ public static long F{i}(long x) {{ long s = x; for (int k = 0; k < 10; k++) s += k * {i + 1}; return s; }} }}\n")
            cscalls.append(f"acc += M{i}.F{i}(acc % 17);")
        (cs_dir / "Program.cs").write_text("using System; class Program { static void Main() { long acc = 1; " + " ".join(cscalls) + " Console.WriteLine(acc); } }\n")
        # Restore once before timing compile
        run("dotnet restore --nologo -v q", cwd=cs_dir)
        ms_cs = measure_cmd("dotnet build -c Release --no-restore --no-incremental --nologo -v q", cwd=cs_dir, pre_clean=lambda: run(f"rm -rf {cs_dir}/bin {cs_dir}/obj/Release"))
        results.setdefault("csharp", {})[str(n)] = ms_cs

        # 7. Kotlin (kotlinc)
        kt_dir = work / "kt"
        kt_dir.mkdir()
        ktcalls, ktsrcs = [], []
        for i in range(n):
            (kt_dir / f"M{i}.kt").write_text(f"fun f{i}(x: Long): Long {{ var s = x; for (k in 0L until 10L) s += k * {i + 1}; return s }}\n")
            ktcalls.append(f"acc += f{i}(acc % 17)")
            ktsrcs.append(f"M{i}.kt")
        (kt_dir / "Main.kt").write_text("fun main() { var acc = 1L; " + "; ".join(ktcalls) + "; println(acc) }\n")
        ms_kt = measure_cmd(f"kotlinc Main.kt {' '.join(ktsrcs)} -include-runtime -d app.jar", cwd=kt_dir, pre_clean=lambda: run(f"rm -f {kt_dir}/app.jar"))
        results.setdefault("kotlin", {})[str(n)] = ms_kt
        print(f"    up={ms_up}ms c={ms_c}ms cpp={ms_cpp}ms rust={ms_rs}ms go={ms_go}ms cs={ms_cs}ms kt={ms_kt}ms")

    run(f"rm -rf {work}")
    return results


def run_wasm_benchmarks():
    print("\n=== [up WebAssembly wasm32-wasi] ===")
    drop_caches()
    res = run("UP_BIN=$(which up) up run benchmarks/wasm_run.up", cwd=ROOT).stdout
    print(res.strip())
    out = {}
    for ln in res.splitlines():
        mr = re.match(
            r"\|\s*`(\w+)`\s*\|\s*`(\w+)`\s*\|\s*([\d.]+)\s*(?:ms)?\s*\|\s*([\d.]+)\s*KiB\s*\|\s*(\d+)\s*\|\s*([\d.]+)\s*KiB\s*\|",
            ln.strip(),
        )
        if mr:
            suite, lang = mr.group(1), mr.group(2)
            out.setdefault(suite, {})[lang] = {
                "median_ms": float(mr.group(3)),
                "mem_kib": float(mr.group(4)),
                "pages": int(mr.group(5)),
                "size_kib": float(mr.group(6)),
            }
    return out


def run_upx_benchmarks():
    print("\n=== [upx Benchmarks] ===")
    drop_caches()
    res = run("UP_BIN=$(which up) UPX_BIN=$(which upx) up run benchmarks/run.up", cwd=ROOT / "upx").stdout
    print(res.strip())
    return json.loads((ROOT / "upx" / "benchmarks" / "results.json").read_text())


def main():
    meta = get_meta()
    print("=== ISOLATED BENCHMARK ENVIRONMENT ===")
    print(json.dumps(meta, indent=2))
    stages = set(os.environ.get("BENCH_STAGES", "up,upx,android").split(","))

    # 1. Native up benchmarks (Benchmarks Game, Thread Scaling, Cold Compile Time, WebAssembly)
    if "up" in stages:
        up_results = {
            "meta": meta,
            "benchmarks_game": run_up_benchmarks_game(),
            "thread_scaling": run_thread_scaling(),
            "compile_time_ms": run_compile_time(),
            "wasm32_wasi": run_wasm_benchmarks(),
        }
        (ROOT / "benchmarks" / "results.json").write_text(json.dumps(up_results, indent=2) + "\n")
        print("\nSaved benchmarks/results.json")

    # 2. upx benchmarks
    if "upx" in stages:
        upx_data = run_upx_benchmarks()
        upx_data["meta"] = meta
        upx_data["environment"] = {
            "instance": f"GCP {meta['gcp_machine_type']} ({meta['gcp_cpu_platform']}, {meta['vcpus']} vCPU, {meta['ram_gib']} GiB RAM)"
        }
        (ROOT / "upx" / "benchmarks" / "results.json").write_text(json.dumps(upx_data, indent=2) + "\n")
        print("Saved upx/benchmarks/results.json")

    # 3. Android 4-stack benchmarks (up vs Native C++ NDK vs Kotlin vs Flutter Release)
    if "android" in stages:
        drop_caches()
        subprocess.run(
            ["python3", "-u", str(ROOT / "benchmarks" / "android" / "run_android_bench.py")],
            cwd=ROOT,
            check=True,
            timeout=2400,
        )
    print("\nALL ISOLATED BENCHMARKS COMPLETE!")


if __name__ == "__main__":
    main()
