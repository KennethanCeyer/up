#!/usr/bin/env python3
"""Strict Final-Build Compilation Output Validity Gate for `up`.

Runs against the final stage-3 self-hosted `up` compiler binary and verifies:
  1. Major real-world examples compile cleanly across -O0, -O2, and -O3
  2. Every compiled native binary has a valid OS executable header (ELF / Mach-O / PE)
  3. -O0, -O2, and -O3 produce byte-for-byte identical stdout (optimizer semantic parity)
  4. Numerical Benchmarks Game & SIMD cases match exact reference golden outputs
     (testing BOTH split/cached compilation and monolithic --no-cache compilation!)
  5. Synthesized golden cases (nullable conditions, concurrency/coroutines, unions/match/JSON)
     match exact expected stdout across -O0, -O2, and -O3
  6. Direct `--backend native` (-O0) binaries match LLVM -O2 output byte-for-byte
  7. `up emit-llvm` produces structurally valid LLVM IR (for examples and self-hosted compiler)
  8. Critical compile-time safety & no-truthy/falsy rules reject invalid programs with exact error codes
"""

import argparse
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
IS_WIN = platform.system() == "Windows"
IS_MAC = platform.system() == "Darwin"


def exe_suffix() -> str:
    return ".exe" if IS_WIN else ""


def check_binary_header(bin_path: Path) -> tuple[bool, str]:
    if not bin_path.exists():
        return False, "binary missing"
    size = bin_path.stat().st_size
    # Direct native x86-64 PE emitter produces ultra-compact valid PE32+ binaries (~2.5 KiB)
    min_size = 1024 if IS_WIN else 4096
    if size < min_size:
        return False, f"binary suspiciously small ({size} bytes)"
    with open(bin_path, "rb") as f:
        header = f.read(512)
    magic = header[:4]
    if IS_WIN:
        if magic[:2] != b"MZ":
            return False, f"invalid PE magic: {magic!r}"
        if len(header) >= 0x40:
            pe_off = int.from_bytes(header[0x3C:0x40], "little")
            with open(bin_path, "rb") as f:
                f.seek(pe_off)
                pe_sig = f.read(4)
            if pe_sig != b"PE\x00\x00":
                return False, f"invalid PE signature at 0x{pe_off:x}: {pe_sig!r}"
        return True, f"PE ({size:,} B)"
    if IS_MAC:
        valid_macho = {b"\xcf\xfa\xed\xfe", b"\xfe\xed\xfa\xcf", b"\xca\xfe\xba\xbe", b"\xbe\xba\xfe\xca"}
        if magic not in valid_macho:
            return False, f"invalid Mach-O magic: {magic!r}"
        return True, f"Mach-O ({size:,} B)"
    if magic != b"\x7fELF":
        return False, f"invalid ELF magic: {magic!r}"
    return True, f"ELF ({size:,} B)"


def run_cmd(cmd: list[str], env: dict[str, str], cwd: Path, timeout: int = 120) -> subprocess.CompletedProcess:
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


def normalize_out(s: str) -> str:
    return s.replace("\r\n", "\n")


# Major real-world compilation cases: (relative_path, opt_levels, required_substrings, check_parity)
MAJOR_CASES: list[tuple[str, list[str], list[str], bool]] = [
    ("examples/primitives/hello_world.up", ["-O0", "-O2"], ["Hello"], True),
    ("examples/primitives/arithmetic.up", ["-O0", "-O2"], [], True),
    ("examples/primitives/bitwise.up", ["-O0", "-O2"], [], True),
    ("examples/primitives/formatting.up", ["-O0", "-O2"], [], True),
    ("examples/primitives/strings.up", ["-O0", "-O2"], [], True),
    ("examples/primitives/template_interpolation.up", ["-O0", "-O2"], [], True),
    ("examples/classes/class_basics.up", ["-O0", "-O2"], [], True),
    ("examples/classes/generics.up", ["-O0", "-O2"], [], True),
    ("examples/classes/abstract_virtual.up", ["-O0", "-O2"], [], True),
    ("examples/collections/list.up", ["-O0", "-O2"], [], True),
    ("examples/collections/map.up", ["-O0", "-O2"], [], True),
    ("examples/collections/set_flatmap.up", ["-O0", "-O2"], [], True),
    ("examples/collections/array_constraints.up", ["-O0", "-O2"], [], True),
    ("examples/control_flow/if_else_pass.up", ["-O0", "-O2"], [], True),
    ("examples/loops/for_in.up", ["-O0", "-O2"], [], True),
    ("examples/loops/while_loop.up", ["-O0", "-O2"], [], True),
    ("examples/errors/try_catch.up", ["-O0", "-O2"], [], True),
    ("examples/functional_programming.up", ["-O0", "-O2"], [], True),
    ("examples/functions/higher_order.up", ["-O0", "-O2"], [], True),
    ("examples/functions/receiver.up", ["-O0", "-O2"], [], True),
    ("examples/functions/tail_recursion.up", ["-O2", "-O3"], [], True),
    ("examples/memory/borrow_views.up", ["-O0", "-O2"], [], True),
    ("examples/memory/unique_free.up", ["-O0", "-O2"], [], True),
    ("examples/memory/weak_and_cycles.up", ["-O0", "-O2"], [], True),
    ("examples/modules/imports.up", ["-O0", "-O2"], [], True),
    ("examples/variables/freeze.up", ["-O0", "-O2"], [], True),
    ("examples/variables/hash_compare.up", ["-O0", "-O2"], [], True),
    ("examples/stdlib/math.up", ["-O0", "-O2"], [], True),
    ("examples/stdlib/regex.up", ["-O0", "-O2"], [], True),
    ("examples/stdlib/crypto.up", ["-O0", "-O2"], [], True),
    ("examples/accel/simd.up", ["-O0", "-O3"], ["float_simd: 6.0 17.0 3.0", "int_simd: 10 160", "simd_reg: 24.0 -4.0"], True),
    ("examples/accel/matmul.up", ["-O0", "-O3"], ["matmul: 4.0 5.0", "relu: 0.0 2.0", "softmax_sum: 1.00"], True),
    ("examples/accel/superscalar.up", ["-O0", "-O3"], [], True),
    ("examples/benchmarks/nbody.up", ["-O0", "-O2", "-O3"], ["-0.169075164", "-0.169087605"], True),
    ("examples/benchmarks/spectral_norm.up", ["-O0", "-O2", "-O3"], ["1.274224116"], True),
    ("examples/benchmarks/mandelbrot.up", ["-O2", "-O3"], [], True),
    ("examples/benchmarks/fannkuch_redux.up", ["-O2", "-O3"], ["Pfannkuchen("], True),
    ("examples/benchmarks/binary_trees.up", ["-O2", "-O3"], ["stretch tree", "long lived tree"], True),
]

GOLDEN_PROGRAMS: list[tuple[str, str, str]] = [
    (
        "nullable_conditions_no_truthy_falsy",
        r'''
class Item {
    name: str
    func init(name: str) { this.name = name }
}

func takeStr(s: str) -> str => "ok:" + s

func main() {
    sEmpty: str? = ""
    sNil: str? = nil
    iZero: int? = 0
    fZero: float? = 0.0
    xsEmpty: List<int>? = List<int>()
    bFlag: bool? = false
    it: Item? = Item("core")
    noIt: Item? = nil

    r1 = sEmpty ? "non-nil-empty" : "nil"
    r2 = sNil ? "non-nil" : "nil"
    r3 = iZero? "non-nil-zero":"nil"
    r4 = fZero ? "non-nil-fzero" : "nil"
    r5 = xsEmpty ? "non-nil-list" : "nil"
    r6 = bFlag != nil ? "bool-set" : "bool-nil"
    r7 = (bFlag == true) ? "true" : "not-true"
    r8: str = sEmpty ? takeStr(sEmpty) : "miss"
    r9 = it ? it.name : "none"
    r10 = noIt ? noIt.name : "none"
    print(r1, r2, r3, r4, r5, r6, r7, r8, r9, r10)
}
''',
        "non-nil-empty nil non-nil-zero non-nil-fzero non-nil-list bool-set not-true ok: core none",
    ),
    (
        "concurrency_upflow_side_atomic",
        r'''
import atomic

func work(x: int) -> int => x * x + 1

side func fibGen(n: int) -> int {
    a = 0
    b = 1
    for i in range(n) {
        down a
        nxt = a + b
        a = b
        b = nxt
    }
    return 0
}

func main() {
    f1 = up work(6)
    f2 = up work(7)
    sumFlow = (down f1) + (down f2)

    g = side fibGen(7)
    fibSum = 0
    while !g.done() {
        fibSum += g.next()
    }

    ctr = atomic.new(10)
    _ = atomic.add(ctr, 5)
    _ = atomic.sub(ctr, 2)
    val = atomic.load(ctr)
    atomic.free(ctr)
    print(sumFlow, fibSum, val)
}
''',
        "87 20 13",
    ),
    (
        "tagged_union_exhaustive_match_json_records",
        r'''
import json

enum Color { Red, Green, Blue }
type Val = int | float | str
type Point = {x: int, y: int}

func describe(v: Val) -> str {
    return match v {
        n: int => `int:{n}`
        f: float => `float:{f}`
        s: str => `str:{s}`
    }
}

func colorCode(c: Color) -> int {
    return match c {
        Color.Red => 10
        Color.Green => 20
        Color.Blue => 30
    }
}

func main() {
    v: Val = 42
    p: Point = {x: 3, y: 4}
    doc = json.parse("{\"k\":\"ok\",\"n\":7}")
    print(describe(v), colorCode(Color.Blue), p.x + p.y, doc["k"] as str, doc["n"] as int)
}
''',
        "int:42 30 7 ok 7",
    ),
]

NATIVE_BACKEND_PROGRAMS: list[tuple[str, str, str]] = [
    (
        "native_int_arith_loops_funcs",
        r'''
func fib(n: int) -> int {
    if n <= 1 { return n }
    return fib(n - 1) + fib(n - 2)
}

func sumRange(n: int) -> int {
    s = 0
    for i in range(n) {
        if i % 2 == 0 {
            s = s + i
        } else {
            s = s + 1
        }
    }
    return s
}

func main() {
    print(fib(10))
    print(sumRange(10))
}
''',
        "55\n25",
    ),
]

NEGATIVE_DIAG_CASES: list[tuple[str, str, str]] = [
    ("truthy_if_int", 'func main() {\n    if 1 { print(1) }\n}\n', "E_TYPE_MISMATCH"),
    ("truthy_ter_zero", 'func main() {\n    _ = 0 ? "a" : "b"\n}\n', "E_TYPE_MISMATCH"),
    ("truthy_ter_str", 'func main() {\n    _ = "" ? "a" : "b"\n}\n', "E_TYPE_MISMATCH"),
    ("ambiguous_opt_bool", 'func main() {\n    f: bool? = false\n    _ = f ? "a" : "b"\n}\n', "E_TYPE_MISMATCH"),
    ("cross_domain_int_float", 'func main() {\n    x: int = 1\n    y: float = x\n    print(y)\n}\n', "E_TYPE_MISMATCH"),
    ("const_mutation", 'func main() {\n    const k = 10\n    k = 20\n    print(k)\n}\n', "E_CONST_MUT"),
    ("use_after_drop", 'class A { v: int }\nfunc main() {\n    a = A(1)\n    drop(a)\n    print(a.v)\n}\n', "E_USE_AFTER_DROP"),
    ("borrow_mut_conflict", 'func main() {\n    xs = [1, 2, 3]\n    v = xs.readN(0, 2)\n    xs.push(4)\n    print(v[0])\n}\n', "E_BORROW_MUT"),
    ("unrelated_class_cast", 'class A { v: int }\nclass B { v: int }\nfunc main() {\n    a = A(1)\n    _ = a as B\n}\n', "E_INVALID_CAST"),
    ("non_exhaustive_match", 'enum E { A, B }\nfunc main() {\n    x = E.A\n    _ = match x {\n        E.A => 1\n    }\n}\n', "E_NON_EXHAUSTIVE_MATCH"),
    ("deprecated_fstring", 'func main() {\n    x = 1\n    print(f"val={x}")\n}\n', "E_DEPRECATED_FSTRING"),
]


def main() -> int:
    ap = argparse.ArgumentParser(description="Final-build compilation output validity gate for up")
    ap.add_argument("--up", default=os.environ.get("UP_BIN", "up"), help="Path to final stage-3 up binary")
    ap.add_argument("--runtime", default=os.environ.get("UP_RUNTIME_DIR", str(ROOT / "runtime")))
    ap.add_argument("--json", dest="json_out", default="", help="Write JSON validation report")
    ap.add_argument("--md", dest="md_out", default="", help="Write Markdown validation summary")
    ap.add_argument("--github-summary", action="store_true", help="Append Markdown summary to GITHUB_STEP_SUMMARY")
    args = ap.parse_args()

    t_start = time.perf_counter()
    env = os.environ.copy()
    env["UP_RUNTIME_DIR"] = str(Path(args.runtime).resolve())

    results: list[dict] = []
    failures: list[str] = []

    def record(group: str, name: str, ok: bool, detail: str, elapsed_ms: float) -> None:
        results.append({
            "group": group,
            "name": name,
            "ok": ok,
            "detail": detail,
            "elapsed_ms": round(elapsed_ms, 1),
        })
        tag = "PASS" if ok else "FAIL"
        print(f"[{tag}] {group}/{name}: {detail} ({elapsed_ms:.0f}ms)")
        if not ok:
            failures.append(f"{group}/{name}: {detail}")

    with tempfile.TemporaryDirectory(prefix="up-final-valid-") as td:
        tmp = Path(td)
        cache_dir = tmp / "cache"
        cache_dir.mkdir(parents=True, exist_ok=True)
        env["UP_CACHE_DIR"] = str(cache_dir)

        # 0. Verify compiler identity
        t0 = time.perf_counter()
        vp = run_cmd([args.up, "version", "--verbose"], env, ROOT)
        ok_ver = vp.returncode == 0 and "up " in vp.stdout
        record("compiler", "version", ok_ver, vp.stdout.strip().splitlines()[0] if ok_ver else vp.stderr.strip(), (time.perf_counter() - t0) * 1000)

        # 1. Major cases matrix (-O0 / -O2 / -O3 + binary header + parity + golden substrings)
        for idx, (rel, opts, want_subs, check_parity) in enumerate(MAJOR_CASES):
            src_path = ROOT / rel
            if not src_path.exists():
                record("major", rel, False, "source file missing", 0.0)
                continue
            t0 = time.perf_counter()
            outputs: dict[str, str] = {}
            bin_info: list[str] = []
            case_ok = True
            err_msg = ""

            for opt in opts:
                out_bin = tmp / f"major_{idx}_{opt.lstrip('-')}{exe_suffix()}"
                cp = run_cmd([args.up, "build", opt, "-o", str(out_bin), str(src_path)], env, ROOT, timeout=180)
                if cp.returncode != 0:
                    case_ok = False
                    err_msg = f"build {opt} failed (rc={cp.returncode}): {(cp.stderr or cp.stdout).strip()[:300]}"
                    break
                hdr_ok, hdr_desc = check_binary_header(out_bin)
                if not hdr_ok:
                    case_ok = False
                    err_msg = f"build {opt} artifact invalid: {hdr_desc}"
                    break
                bin_info.append(f"{opt}:{hdr_desc}")

                rp = run_cmd([str(out_bin)], env, ROOT, timeout=60)
                if rp.returncode != 0:
                    case_ok = False
                    err_msg = f"run {opt} failed (rc={rp.returncode}): {(rp.stderr or rp.stdout).strip()[:300]}"
                    break
                norm_stdout = normalize_out(rp.stdout)
                outputs[opt] = norm_stdout
                for sub in want_subs:
                    if sub not in norm_stdout:
                        case_ok = False
                        err_msg = f"run {opt} missing golden substring {sub!r} in stdout={norm_stdout.strip()[:200]!r}"
                        break
                if not case_ok:
                    break

            if case_ok and check_parity and len(opts) >= 2:
                base_opt = opts[0]
                for opt in opts[1:]:
                    if outputs[opt] != outputs[base_opt]:
                        case_ok = False
                        err_msg = (
                            f"optimizer parity mismatch {base_opt} vs {opt}: "
                            f"{outputs[base_opt].strip()[:120]!r} != {outputs[opt].strip()[:120]!r}"
                        )
                        break

            detail = (", ".join(bin_info) + (" [parity OK]" if check_parity and len(opts) >= 2 else "")) if case_ok else err_msg
            record("major", rel, case_ok, detail, (time.perf_counter() - t0) * 1000)

        # 2. Split-cache vs Monolithic (--no-cache) parity on flat-POD & flat-list benchmarks
        for tag, rel, want_sub in [
            ("nbody_split_vs_mono", "examples/benchmarks/nbody.up", "-0.169087605"),
            ("spectral_split_vs_mono", "examples/benchmarks/spectral_norm.up", "1.274224116"),
        ]:
            t0 = time.perf_counter()
            b_split = tmp / f"{tag}_split{exe_suffix()}"
            b_mono = tmp / f"{tag}_mono{exe_suffix()}"
            c1 = run_cmd([args.up, "build", "-O2", "-o", str(b_split), str(ROOT / rel)], env, ROOT, timeout=180)
            c2 = run_cmd([args.up, "build", "-O2", "--no-cache", "-o", str(b_mono), str(ROOT / rel)], env, ROOT, timeout=180)
            if c1.returncode != 0 or c2.returncode != 0:
                record("split_parity", tag, False, f"build failed split={c1.returncode} mono={c2.returncode}: {(c1.stderr or c2.stderr).strip()[:200]}", (time.perf_counter() - t0) * 1000)
            else:
                r1 = run_cmd([str(b_split)], env, ROOT, timeout=60)
                r2 = run_cmd([str(b_mono)], env, ROOT, timeout=60)
                ok = r1.returncode == 0 and r2.returncode == 0 and normalize_out(r1.stdout) == normalize_out(r2.stdout) and want_sub in r1.stdout
                detail = f"split == mono == {want_sub}" if ok else f"split(rc={r1.returncode})={r1.stdout.strip()!r} vs mono(rc={r2.returncode})={r2.stdout.strip()!r}"
                record("split_parity", tag, ok, detail, (time.perf_counter() - t0) * 1000)

        # 3. Synthesized golden multi-opt parity programs (-O0, -O2, -O3)
        for name, code, expected in GOLDEN_PROGRAMS:
            t0 = time.perf_counter()
            g_src = tmp / f"golden_{name}.up"
            g_src.write_text(code, encoding="utf-8")
            g_ok = True
            g_err = ""
            g_outs: dict[str, str] = {}
            for opt in ("-O0", "-O2", "-O3"):
                gb = tmp / f"golden_{name}_{opt.lstrip('-')}{exe_suffix()}"
                cp = run_cmd([args.up, "build", opt, "-o", str(gb), str(g_src)], env, ROOT)
                if cp.returncode != 0:
                    g_ok = False
                    g_err = f"build {opt} failed: {(cp.stderr or cp.stdout).strip()[:200]}"
                    break
                hdr_ok, hdr_desc = check_binary_header(gb)
                if not hdr_ok:
                    g_ok = False
                    g_err = f"artifact {opt} invalid: {hdr_desc}"
                    break
                rp = run_cmd([str(gb)], env, ROOT)
                if rp.returncode != 0:
                    g_ok = False
                    g_err = f"run {opt} failed (rc={rp.returncode})"
                    break
                got = normalize_out(rp.stdout).strip()
                g_outs[opt] = got
                if got != expected:
                    g_ok = False
                    g_err = f"run {opt} stdout={got!r}, expected={expected!r}"
                    break
            if g_ok and not (g_outs["-O0"] == g_outs["-O2"] == g_outs["-O3"]):
                g_ok = False
                g_err = f"parity mismatch across -O0/-O2/-O3: {g_outs}"
            record("golden", name, g_ok, "exact golden + -O0/-O2/-O3 parity" if g_ok else g_err, (time.perf_counter() - t0) * 1000)

        # 4. Direct native -O0 backend parity vs LLVM -O2
        native_cases: list[tuple[str, Path, str | None]] = [
            ("examples/primitives/hello_world.up", ROOT / "examples/primitives/hello_world.up", None),
        ]
        for n_name, n_code, n_exp in NATIVE_BACKEND_PROGRAMS:
            nf = tmp / f"{n_name}.up"
            nf.write_text(n_code, encoding="utf-8")
            native_cases.append((n_name, nf, n_exp))

        for idx, (label, src_path, want_exact) in enumerate(native_cases):
            t0 = time.perf_counter()
            nat_bin = tmp / f"native_{idx}{exe_suffix()}"
            llvm_bin = tmp / f"llvm_ref_{idx}{exe_suffix()}"
            c_nat = run_cmd([args.up, "build", "--backend", "native", "-o", str(nat_bin), str(src_path)], env, ROOT)
            c_llvm = run_cmd([args.up, "build", "-O2", "-o", str(llvm_bin), str(src_path)], env, ROOT)
            if c_nat.returncode != 0:
                record("native_backend", label, False, f"native build failed: {(c_nat.stderr or c_nat.stdout).strip()[:200]}", (time.perf_counter() - t0) * 1000)
                continue
            if c_llvm.returncode != 0:
                record("native_backend", label, False, f"llvm ref build failed: {(c_llvm.stderr or c_llvm.stdout).strip()[:200]}", (time.perf_counter() - t0) * 1000)
                continue
            hdr_ok, hdr_desc = check_binary_header(nat_bin)
            if not hdr_ok:
                record("native_backend", label, False, f"invalid native binary: {hdr_desc}", (time.perf_counter() - t0) * 1000)
                continue
            r_nat = run_cmd([str(nat_bin)], env, ROOT)
            r_llvm = run_cmd([str(llvm_bin)], env, ROOT)
            nat_out = normalize_out(r_nat.stdout)
            llvm_out = normalize_out(r_llvm.stdout)
            ok = r_nat.returncode == 0 and r_llvm.returncode == 0 and nat_out == llvm_out
            if ok and want_exact is not None and nat_out.strip() != want_exact:
                ok = False
            detail = f"{hdr_desc}, stdout matches LLVM -O2" if ok else f"mismatch nat(rc={r_nat.returncode})={nat_out!r} vs llvm(rc={r_llvm.returncode})={llvm_out!r}"
            record("native_backend", label, ok, detail, (time.perf_counter() - t0) * 1000)

        # 5. LLVM IR structural integrity verification (emit-llvm)
        llvm_as = shutil.which("llvm-as-18") or shutil.which("llvm-as")
        for tag, rel in [("nbody_ir", "examples/benchmarks/nbody.up"), ("self_compiler_ir", "src/main.up")]:
            t0 = time.perf_counter()
            ir_path = tmp / f"{tag}.ll"
            ep = run_cmd([args.up, "emit-llvm", "-o", str(ir_path), str(ROOT / rel)], env, ROOT, timeout=180)
            if ep.returncode != 0 or not ir_path.exists():
                record("llvm_ir", tag, False, f"emit-llvm failed: {(ep.stderr or ep.stdout).strip()[:200]}", (time.perf_counter() - t0) * 1000)
                continue
            ir_txt = ir_path.read_text(encoding="utf-8", errors="replace")
            define_cnt = len(re.findall(r"(?m)^define\b", ir_txt))
            close_fn_cnt = len(re.findall(r"(?m)^\}\s*$", ir_txt))
            ok = (
                len(ir_txt) > 1000
                and define_cnt > 0
                and define_cnt == close_fn_cnt
                and "@main(" in ir_txt
            )
            detail = f"{len(ir_txt):,} bytes, {define_cnt} functions balanced"
            if ok and llvm_as:
                bc_path = tmp / f"{tag}.bc"
                vp_ir = run_cmd([llvm_as, str(ir_path), "-o", str(bc_path)], env, ROOT, timeout=120)
                if vp_ir.returncode != 0:
                    ok = False
                    detail = f"llvm-as rejected IR: {vp_ir.stderr.strip()[:250]}"
                else:
                    detail += ", llvm-as verified"
            elif not ok:
                detail = f"structural IR check failed (len={len(ir_txt)}, defines={define_cnt}, close={close_fn_cnt})"
            record("llvm_ir", tag, ok, detail, (time.perf_counter() - t0) * 1000)

        # 6. Negative compile-time diagnostic validity gate
        for name, code, want_err in NEGATIVE_DIAG_CASES:
            t0 = time.perf_counter()
            nf = tmp / f"neg_{name}.up"
            nf.write_text(code, encoding="utf-8")
            cp = run_cmd([args.up, "check", str(nf)], env, ROOT)
            comb = cp.stdout + "\n" + cp.stderr
            ok = cp.returncode != 0 and want_err in comb
            detail = f"rejected with [{want_err}]" if ok else f"expected rc!=0 + {want_err}, got rc={cp.returncode} out={comb.strip()[:200]!r}"
            record("negative_diag", name, ok, detail, (time.perf_counter() - t0) * 1000)

    total_ms = (time.perf_counter() - t_start) * 1000.0
    passed = sum(1 for r in results if r["ok"])
    failed = len(failures)

    summary_payload = {
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "platform": f"{platform.system()} {platform.machine()}",
        "up_bin": args.up,
        "total": len(results),
        "passed": passed,
        "failed": failed,
        "elapsed_ms": round(total_ms, 1),
        "results": results,
    }

    md_lines = [
        f"## Final-Build Compilation Output Validity Gate ({platform.system()} {platform.machine()})",
        "",
        f"- **Status:** {'PASS' if failed == 0 else 'FAIL'} (`{passed}/{len(results)}` checks passed in `{total_ms / 1000.0:.1f}s`)",
        "",
        "| Group | Case | Status | Details | Time |",
        "| --- | --- | --- | --- | ---: |",
    ]
    for r in results:
        st = "PASS" if r["ok"] else "FAIL"
        det = r["detail"].replace("|", "\\|")
        md_lines.append(f"| `{r['group']}` | `{r['name']}` | **{st}** | {det} | {r['elapsed_ms']:.0f} ms |")
    md_text = "\n".join(md_lines) + "\n"

    if args.json_out:
        Path(args.json_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json_out).write_text(json.dumps(summary_payload, indent=2), encoding="utf-8")
    if args.md_out:
        Path(args.md_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.md_out).write_text(md_text, encoding="utf-8")
    if args.github_summary:
        gh_sum = os.environ.get("GITHUB_STEP_SUMMARY", "")
        if gh_sum:
            with open(gh_sum, "a", encoding="utf-8") as f:
                f.write("\n" + md_text + "\n")

    print(f"\n[ci_validate_final_build] total={len(results)}, passed={passed}, failed={failed}, elapsed={total_ms/1000.0:.1f}s")
    if failed > 0:
        print("FAILURES:")
        for fl in failures:
            print(f"  - {fl}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
