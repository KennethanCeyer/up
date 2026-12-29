#!/usr/bin/env python3
"""Isolated GCP n2-standard-8 runner for compile_time_ms (10/25/50 modules) + wasm32_wasi."""

import json
import os
import re
import shutil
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


def run_compile_time():
    print("\n=== [up Multi-Module Cold Compile Time] ===")
    print("up version --verbose:", run("up version --verbose", check=False).stdout.strip())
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
        imports, calls = [], []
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

        # 5. Go (go build cold cache)
        go_dir = work / "go"
        go_dir.mkdir()
        (go_dir / "go.mod").write_text("module benchmod\ngo 1.21\n")
        gimports, gcalls = [], []
        for i in range(n):
            p = go_dir / f"m{i}"
            p.mkdir()
            (p / f"m{i}.go").write_text(f"package m{i}\nfunc F{i}(x int64) int64 {{ s := x; for k := int64(0); k < 10; k++ {{ s += k * {i + 1} }}; return s }}\n")
            gimports.append(f'\t"benchmod/m{i}"')
            gcalls.append(f"\tacc += m{i}.F{i}(acc % 17)")
        (go_dir / "main.go").write_text('package main\nimport (\n\t"fmt"\n' + "\n".join(gimports) + '\n)\nfunc main() {\n\tvar acc int64 = 1\n' + "\n".join(gcalls) + '\n\tfmt.Println(acc)\n}\n')
        ms_go = measure_cmd(
            "GOTOOLCHAIN=local go build -o app .",
            cwd=go_dir,
            pre_clean=lambda: run(f"rm -f {go_dir}/app && GOTOOLCHAIN=local go clean -cache"),
        )
        results.setdefault("go", {})[str(n)] = ms_go

        print(f"    up={ms_up}ms c={ms_c}ms cpp={ms_cpp}ms rust={ms_rs}ms go={ms_go}ms", flush=True)

    run(f"rm -rf {work}")
    return results


def run_wasm_benchmarks():
    has_wasi_c = bool(
        (os.environ.get("WASI_SDK_PATH") and os.path.exists(os.path.join(os.environ["WASI_SDK_PATH"], "bin", "clang")))
        or (os.environ.get("UP_WASI_SYSROOT") and (shutil.which("clang-18") or shutil.which("clang")))
        or shutil.which("zig")
    )
    if not has_wasi_c:
        print("\n=== [up WebAssembly wasm32-wasi] SKIPPED (no WASI_SDK_PATH / UP_WASI_SYSROOT+clang available for C peer) ===", flush=True)
        return {}
    print("\n=== [up WebAssembly wasm32-wasi] ===", flush=True)
    if shutil.which("rustup"):
        run("rustup target add wasm32-wasip1", check=False)
    drop_caches()
    res = run("UP_BIN=$(which up) up run benchmarks/wasm_run.up", cwd=ROOT).stdout
    print(res.strip(), flush=True)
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


def main():
    ct = run_compile_time()
    wasm = run_wasm_benchmarks()
    out = {"compile_time_ms": ct, "wasm32_wasi": wasm}
    payload = json.dumps(out, indent=2) + "\n"
    (ROOT / "benchmarks" / "compile_wasm_results.json").write_text(payload)
    out_dir = os.environ.get("BENCH_OUT_DIR")
    if out_dir:
        (Path(out_dir) / "compile_wasm_results.json").write_text(payload)
    print("\n=== COMPILE_WASM_RESULTS_JSON ===", flush=True)
    print(payload, flush=True)
    print("Saved compile_wasm_results.json", flush=True)


if __name__ == "__main__":
    main()
