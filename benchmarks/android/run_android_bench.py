#!/usr/bin/env python3
"""
Reproducible, fair 4-stack Android benchmark harness:
  - `up` (LLVM 18 -O2 --shared JNI + native Android View host)
  - Native Android Kit (Android NDK C++17 -O2 JNI + identical native Android View host)
  - Kotlin Android (kotlinc 2.1 + ART + native Android Views)
  - Flutter Release (Flutter 3.x AOT Dart + Material UI)

Enforces strict per-run cleanup (`am force-stop`, `pm clear`, `dumpsys gfxinfo reset`,
host page cache drop) and byte-for-byte parity checksums across all 4 stacks.
"""

import json
import os
import platform
import re
import statistics
import subprocess
import sys
import time
from pathlib import Path

EXPECTED_UI_CHK = "491475398"
EXPECTED_ENERGY = "-0.169096567"
EXPECTED_TREES_CHK = "3222190"
EXPECTED_JSON_CHK = "510850816"

ROOT_DIR = Path(__file__).resolve().parents[2]
ANDROID_BENCH_DIR = Path(__file__).resolve().parent
BUILD_OUT = Path("/tmp/up_android_bench_apks")


def run(cmd, check=True, capture=True, timeout=600, env=None):
    res = subprocess.run(
        cmd,
        shell=isinstance(cmd, str),
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.PIPE if capture else None,
        text=True,
        timeout=timeout,
        env=env,
    )
    if check and res.returncode != 0:
        raise RuntimeError(
            f"Command failed (rc={res.returncode}): {cmd}\nSTDOUT:\n{res.stdout}\nSTDERR:\n{res.stderr}"
        )
    return res


def drop_host_caches():
    subprocess.run(
        "sync && sudo -n sh -c 'echo 3 > /proc/sys/vm/drop_caches' 2>/dev/null || true",
        shell=True,
    )


def adb(args, check=True, timeout=120):
    return run(f"adb {args}", check=check, timeout=timeout)


def clean_app_state(pkg):
    adb(f"shell am force-stop {pkg}", check=False)
    adb(f"shell pm clear {pkg}", check=False)
    adb(f"shell dumpsys gfxinfo {pkg} reset", check=False)
    adb("shell am kill-all", check=False)
    adb("shell sync", check=False)
    drop_host_caches()
    time.sleep(1.5)


def wait_for_log(pattern, timeout_s=90):
    rx = re.compile(pattern)
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        out = adb("logcat -d", check=False).stdout
        m = rx.search(out)
        if m:
            return m.group(0), out
        time.sleep(0.4)
    dump = adb("logcat -d", check=False).stdout[-2000:]
    raise TimeoutError(f"Timed out waiting for log pattern {pattern!r}. Tail:\n{dump}")


def read_meminfo(pkg):
    out = adb(f"shell dumpsys meminfo {pkg}", check=False).stdout
    res = {
        "total_pss_kb": 0,
        "private_dirty_kb": 0,
        "native_heap_pss_kb": 0,
        "dalvik_heap_pss_kb": 0,
        "graphics_pss_kb": 0,
        "total_rss_kb": 0,
        "vm_rss_kb": 0,
        "vm_hwm_kb": 0,
    }
    m = re.search(r"TOTAL PSS:\s+(\d+)\s+TOTAL RSS:\s+(\d+)", out)
    if m:
        res["total_pss_kb"] = int(m.group(1))
        res["total_rss_kb"] = int(m.group(2))
    m_tot = re.search(r"^\s*TOTAL\s+(\d+)\s+(\d+)", out, re.MULTILINE)
    if m_tot:
        if res["total_pss_kb"] == 0:
            res["total_pss_kb"] = int(m_tot.group(1))
        res["private_dirty_kb"] = int(m_tot.group(2))
    for key, label in [
        ("native_heap_pss_kb", "Native Heap"),
        ("dalvik_heap_pss_kb", "Dalvik Heap"),
        ("graphics_pss_kb", "Graphics"),
    ]:
        ml = re.search(rf"^\s*{re.escape(label)}\s+(\d+)", out, re.MULTILINE)
        if ml:
            res[key] = int(ml.group(1))

    pid_out = adb(f"shell pidof {pkg}", check=False).stdout.strip()
    if pid_out:
        pid = pid_out.split()[0]
        st = adb(f"shell cat /proc/{pid}/status", check=False).stdout
        mr = re.search(r"VmRSS:\s+(\d+)\s+kB", st)
        mh = re.search(r"VmHWM:\s+(\d+)\s+kB", st)
        if mr:
            res["vm_rss_kb"] = int(mr.group(1))
        if mh:
            res["vm_hwm_kb"] = int(mh.group(1))
    return res


def read_gfxinfo(pkg):
    out = adb(f"shell dumpsys gfxinfo {pkg}", check=False).stdout
    res = {
        "total_frames": 0,
        "janky_frames": 0,
        "p50_ms": 0.0,
        "p90_ms": 0.0,
        "p95_ms": 0.0,
        "p99_ms": 0.0,
    }
    m = re.search(r"Total frames rendered:\s+(\d+)", out)
    if m:
        res["total_frames"] = int(m.group(1))
    m = re.search(r"Janky frames:\s+(\d+)", out)
    if m:
        res["janky_frames"] = int(m.group(1))
    for k, pct in [("p50_ms", "50th"), ("p90_ms", "90th"), ("p95_ms", "95th"), ("p99_ms", "99th")]:
        mp = re.search(rf"{pct} percentile:\s+([\d.]+)ms", out)
        if mp:
            res[k] = float(mp.group(1))
    return res


def ensure_emulator():
    devs = adb("devices", check=False).stdout
    if "emulator-" in devs and "\tdevice" in devs:
        print("Android emulator already online.")
        return None
    print("Booting headless KVM Android 14 emulator (up_bench_34)...")
    emu_log = open("/tmp/android_emu_bench.log", "w")
    proc = subprocess.Popen(
        [
            "emulator",
            "-avd",
            "up_bench_34",
            "-no-window",
            "-no-audio",
            "-no-boot-anim",
            "-no-snapshot",
            "-gpu",
            "swiftshader_indirect",
            "-cores",
            "4",
            "-memory",
            "4096",
        ],
        stdout=emu_log,
        stderr=subprocess.STDOUT,
    )
    deadline = time.time() + 180
    while time.time() < deadline:
        st = adb("shell getprop sys.boot_completed", check=False).stdout.strip()
        if st == "1":
            time.sleep(5)
            # Disable animations and unlock screen / keep display awake for deterministic cold starts & Choreographer frames
            adb("shell settings put global window_animation_scale 0", check=False)
            adb("shell settings put global transition_animation_scale 0", check=False)
            adb("shell settings put global animator_duration_scale 0", check=False)
            adb("shell settings put system screen_off_timeout 2147483647", check=False)
            adb("shell svc power stayon true", check=False)
            adb("shell input keyevent 224", check=False)  # KEYCODE_WAKEUP
            adb("shell wm dismiss-keyguard", check=False)
            adb("shell input keyevent 82", check=False)   # KEYCODE_MENU (unlock)
            adb("shell input keyevent 3", check=False)    # KEYCODE_HOME
            time.sleep(2)
            print("Android 14 KVM emulator booted and ready.")
            return proc
        time.sleep(2)
    proc.terminate()
    raise RuntimeError("Android emulator failed to boot within 180s")


def collect_env_meta():
    cpu_model = ""
    try:
        lscpu = run("lscpu").stdout
        m = re.search(r"Model name:\s+(.+)", lscpu)
        if m:
            cpu_model = m.group(1).strip()
    except Exception:
        pass
    mem_gb = 0.0
    try:
        with open("/proc/meminfo") as f:
            for ln in f:
                if ln.startswith("MemTotal:"):
                    mem_gb = round(int(ln.split()[1]) / (1024 * 1024), 1)
    except Exception:
        pass
    avd_api = adb("shell getprop ro.build.version.sdk", check=False).stdout.strip()
    avd_rel = adb("shell getprop ro.build.version.release", check=False).stdout.strip()
    avd_abi = adb("shell getprop ro.product.cpu.abi", check=False).stdout.strip()
    avd_cores = adb("shell nproc", check=False).stdout.strip()
    avd_ram = adb("shell grep MemTotal /proc/meminfo", check=False).stdout.strip()
    flutter_ver = run("flutter --version 2>&1 | head -n1", check=False).stdout.strip()
    kotlin_ver = run("kotlinc -version 2>&1 | head -n1", check=False).stdout.strip()
    ndk_dir = os.environ.get("ANDROID_NDK_HOME", "")
    return {
        "host_os": platform.platform(),
        "host_cpu": cpu_model,
        "host_vcpus": os.cpu_count(),
        "host_ram_gib": mem_gb,
        "gcp_machine_type": run(
            "curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/machine-type 2>/dev/null | awk -F/ '{print $NF}'",
            check=False,
        ).stdout.strip(),
        "gcp_cpu_platform": run(
            "curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/cpu-platform 2>/dev/null",
            check=False,
        ).stdout.strip(),
        "gcp_zone": run(
            "curl -fs -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/zone 2>/dev/null | awk -F/ '{print $NF}'",
            check=False,
        ).stdout.strip(),
        "android_api": avd_api,
        "android_release": avd_rel,
        "android_abi": avd_abi,
        "android_vcpus": avd_cores,
        "android_ram": avd_ram,
        "flutter_version": flutter_ver,
        "kotlin_version": kotlin_ver,
        "ndk_path": ndk_dir,
        "timestamp_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    }


def build_all_apks():
    BUILD_OUT.mkdir(parents=True, exist_ok=True)
    specs = [
        {
            "id": "up",
            "label": "up (LLVM 18 -O2 JNI)",
            "pkg": "dev.uplang.bench.up",
            "activity": "dev.uplang.bench.up/dev.uplang.android.UpActivity",
            "x64_apk": BUILD_OUT / "bench_up_x64.apk",
            "dual_apk": BUILD_OUT / "bench_up_dual.apk",
            "build_x64": f"bash {ANDROID_BENCH_DIR}/up_app/build_up_bench_apk.sh {BUILD_OUT}/bench_up_x64.apk x86_64",
            "build_dual": f"bash {ANDROID_BENCH_DIR}/up_app/build_up_bench_apk.sh {BUILD_OUT}/bench_up_dual.apk dual",
        },
        {
            "id": "native_cpp",
            "label": "Native Android Kit (C++17 NDK -O2)",
            "pkg": "dev.uplang.bench.nativecpp",
            "activity": "dev.uplang.bench.nativecpp/dev.uplang.android.UpActivity",
            "x64_apk": BUILD_OUT / "bench_native_x64.apk",
            "dual_apk": BUILD_OUT / "bench_native_dual.apk",
            "build_x64": f"bash {ANDROID_BENCH_DIR}/native_cpp/build_native_apk.sh {BUILD_OUT}/bench_native_x64.apk x86_64",
            "build_dual": f"bash {ANDROID_BENCH_DIR}/native_cpp/build_native_apk.sh {BUILD_OUT}/bench_native_dual.apk dual",
        },
        {
            "id": "kotlin",
            "label": "Kotlin Android (ART)",
            "pkg": "dev.uplang.bench.kotlin",
            "activity": "dev.uplang.bench.kotlin/.BenchActivity",
            "x64_apk": BUILD_OUT / "bench_kotlin.apk",
            "dual_apk": BUILD_OUT / "bench_kotlin.apk",
            "build_x64": f"bash {ANDROID_BENCH_DIR}/kotlin_app/build_kotlin_apk.sh {BUILD_OUT}/bench_kotlin.apk",
            "build_dual": None,
        },
        {
            "id": "flutter",
            "label": "Flutter 3 Release (AOT Dart)",
            "pkg": "dev.uplang.bench.flutter",
            "activity": "dev.uplang.bench.flutter/dev.uplang.bench.flutter_bench.MainActivity",
            "x64_apk": BUILD_OUT / "bench_flutter_x64.apk",
            "dual_apk": BUILD_OUT / "bench_flutter_dual.apk",
            "build_x64": f"bash {ANDROID_BENCH_DIR}/flutter_app/build_flutter_apk.sh {BUILD_OUT}/bench_flutter_x64.apk x86_64",
            "build_dual": f"bash {ANDROID_BENCH_DIR}/flutter_app/build_flutter_apk.sh {BUILD_OUT}/bench_flutter_dual.apk dual",
        },
    ]

    for s in specs:
        print(f"Building {s['label']} (x86_64)...")
        run(s["build_x64"], capture=True)
        if s["build_dual"]:
            print(f"Building {s['label']} (dual x86_64+arm64-v8a)...")
            run(s["build_dual"], capture=True)
        s["apk_x64_bytes"] = s["x64_apk"].stat().st_size
        s["apk_dual_bytes"] = s["dual_apk"].stat().st_size
        print(
            f"  APK size: x86_64={s['apk_x64_bytes']/1024:.1f} KB, dual={s['apk_dual_bytes']/1024:.1f} KB"
        )
    return specs


def bench_stack(s, cold_runs=7, ui_runs=3, compute_runs=3):
    pkg = s["pkg"]
    act = s["activity"]
    print(f"\n========== Benchmarking {s['label']} ({pkg}) ==========")

    # Clean install single-ABI x86_64 release APK
    adb(f"uninstall {pkg}", check=False)
    adb(f"install -r {s['x64_apk']}")
    # Force consistent AOT compilation state for ART/Dex apps (speed-profile / nothing extra)
    time.sleep(1.0)

    # 1. Cold Start Latency (median of cold_runs, full force-stop + pm clear + cache drop every run)
    cold_total_ms = []
    cold_wait_ms = []
    idle_mems = []
    for r in range(cold_runs):
        clean_app_state(pkg)
        adb("shell input keyevent 3", check=False)  # Return to Launcher home for clean cold start
        time.sleep(0.5)
        adb("logcat -c", check=False)
        out = adb(f"shell am start -W -S -n {act}").stdout
        m_tot = re.search(r"TotalTime:\s+(\d+)", out)
        m_wait = re.search(r"WaitTime:\s+(\d+)", out)
        if not m_tot and not m_wait:
            raise RuntimeError(f"Failed to parse TotalTime/WaitTime from am start -W:\n{out}")
        tot_v = int(m_tot.group(1)) if m_tot else int(m_wait.group(1))
        wait_v = int(m_wait.group(1)) if m_wait else tot_v
        cold_total_ms.append(tot_v)
        cold_wait_ms.append(wait_v)
        if r < 3:
            time.sleep(2.5)
            idle_mems.append(read_meminfo(pkg))
        print(f"  [Cold Start {r+1}/{cold_runs}] TotalTime={tot_v}ms WaitTime={wait_v}ms")

    # 2. 100-Frame UI State + List Re-Render Benchmark (3 clean runs)
    ui_build_med = []
    ui_build_p95 = []
    ui_build_avg = []
    ui_gfx_p50 = []
    ui_gfx_p95 = []
    ui_mems = []
    ui_mem_live = 0
    for r in range(ui_runs):
        clean_app_state(pkg)
        adb("logcat -c", check=False)
        adb(f"shell am start -W -S -n {act} --es bench ui")
        line, _ = wait_for_log(r"BENCH_UI\|frames=\d+\|[^\r\n]+", timeout_s=120)
        kv = dict(p.split("=", 1) for p in line.split("|")[1:] if "=" in p)
        if kv.get("checksum") != EXPECTED_UI_CHK:
            raise AssertionError(
                f"UI CHECKSUM MISMATCH for {s['id']}: got {kv.get('checksum')} != expected {EXPECTED_UI_CHK}"
            )
        ui_build_med.append(float(kv["build_median_ms"]))
        ui_build_p95.append(float(kv["build_p95_ms"]))
        ui_build_avg.append(float(kv["build_avg_ms"]))
        ui_mem_live = max(ui_mem_live, int(kv.get("memLive", "0")))
        gfx = read_gfxinfo(pkg)
        ui_gfx_p50.append(gfx["p50_ms"])
        ui_gfx_p95.append(gfx["p95_ms"])
        ui_mems.append(read_meminfo(pkg))
        print(
            f"  [UI 100-Frame {r+1}/{ui_runs}] build_med={kv['build_median_ms']}ms build_p95={kv['build_p95_ms']}ms "
            f"gfx_p50={gfx['p50_ms']}ms gfx_p95={gfx['p95_ms']}ms PSS={ui_mems[-1]['total_pss_kb']/1024:.1f}MB chk=OK"
        )

    # 3. On-Device Compute Benchmark (3 clean runs, each run takes median of 5 internal iterations after 1 warmup)
    comp_nbody = []
    comp_trees = []
    comp_json = []
    comp_total = []
    comp_mems = []
    for r in range(compute_runs):
        clean_app_state(pkg)
        adb("logcat -c", check=False)
        adb(f"shell am start -W -S -n {act} --es bench compute")
        line, _ = wait_for_log(r"BENCH_COMPUTE_MEDIAN\|[^\r\n]+", timeout_s=180)
        parts = line.split("|raw=", 1)
        head_kv = dict(p.split("=", 1) for p in parts[0].split("|")[1:] if "=" in p)
        raw_kv = dict(p.split("=", 1) for p in parts[1].split("|")[1:] if "=" in p) if len(parts) > 1 else {}
        if raw_kv.get("energy") != EXPECTED_ENERGY:
            raise AssertionError(f"ENERGY MISMATCH for {s['id']}: {raw_kv.get('energy')} != {EXPECTED_ENERGY}")
        if raw_kv.get("trees_chk") != EXPECTED_TREES_CHK:
            raise AssertionError(f"TREES CHK MISMATCH for {s['id']}: {raw_kv.get('trees_chk')} != {EXPECTED_TREES_CHK}")
        if raw_kv.get("json_chk") != EXPECTED_JSON_CHK:
            raise AssertionError(f"JSON CHK MISMATCH for {s['id']}: {raw_kv.get('json_chk')} != {EXPECTED_JSON_CHK}")
        comp_nbody.append(float(head_kv["nbody_ms"]))
        comp_trees.append(float(head_kv["trees_ms"]))
        comp_json.append(float(head_kv["json_ms"]))
        comp_total.append(float(head_kv["total_ms"]))
        comp_mems.append(read_meminfo(pkg))
        print(
            f"  [Compute {r+1}/{compute_runs}] nbody={head_kv['nbody_ms']}ms trees={head_kv['trees_ms']}ms "
            f"json={head_kv['json_ms']}ms total={head_kv['total_ms']}ms PSS={comp_mems[-1]['total_pss_kb']/1024:.1f}MB parity=OK"
        )

    # Clean up app after testing so it cannot affect next stack
    clean_app_state(pkg)

    def med_mem(lst):
        out = {}
        for k in lst[0].keys():
            out[k] = round(statistics.median([m[k] for m in lst]) / 1024.0, 2)
        return out

    return {
        "id": s["id"],
        "label": s["label"],
        "pkg": pkg,
        "apk_x64_kb": round(s["apk_x64_bytes"] / 1024.0, 1),
        "apk_dual_kb": round(s["apk_dual_bytes"] / 1024.0, 1),
        "cold_start_ms": {
            "median": round(statistics.median(cold_total_ms), 1),
            "min": min(cold_total_ms),
            "max": max(cold_total_ms),
            "wait_median": round(statistics.median(cold_wait_ms), 1),
            "raw": cold_total_ms,
        },
        "memory_idle_mb": med_mem(idle_mems),
        "ui_100frames": {
            "build_median_ms": round(statistics.median(ui_build_med), 3),
            "build_p95_ms": round(statistics.median(ui_build_p95), 3),
            "build_avg_ms": round(statistics.median(ui_build_avg), 3),
            "gfx_p50_ms": round(statistics.median(ui_gfx_p50), 2),
            "gfx_p95_ms": round(statistics.median(ui_gfx_p95), 2),
            "mem_live_after_frames": ui_mem_live,
            "checksum": EXPECTED_UI_CHK,
            "memory_after_ui_mb": med_mem(ui_mems),
        },
        "compute": {
            "nbody_500k_ms": round(statistics.median(comp_nbody), 2),
            "binary_trees_d14_ms": round(statistics.median(comp_trees), 2),
            "todo_json_2000x_ms": round(statistics.median(comp_json), 2),
            "total_ms": round(statistics.median(comp_total), 2),
            "energy": EXPECTED_ENERGY,
            "trees_chk": EXPECTED_TREES_CHK,
            "json_chk": EXPECTED_JSON_CHK,
            "memory_after_compute_mb": med_mem(comp_mems),
        },
    }


def main():
    emu_proc = ensure_emulator()
    try:
        meta = collect_env_meta()
        specs = build_all_apks()
        results = {
            "meta": meta,
            "parity_baseline": {
                "ui_100frame_checksum": EXPECTED_UI_CHK,
                "nbody_500k_energy": EXPECTED_ENERGY,
                "binary_trees_d14_checksum": EXPECTED_TREES_CHK,
                "todo_json_2000x_checksum": EXPECTED_JSON_CHK,
                "protocol": {
                    "cold_start_runs": 7,
                    "ui_runs": 3,
                    "compute_runs": 3,
                    "compute_inner_runs": 5,
                    "cleanup_per_run": "am force-stop + pm clear + dumpsys gfxinfo reset + am kill-all + host drop_caches",
                },
            },
            "stacks": [],
        }
        for s in specs:
            results["stacks"].append(bench_stack(s))

        out_path = ANDROID_BENCH_DIR / "results.json"
        out_path.write_text(json.dumps(results, indent=2) + "\n")
        print(f"\nSaved Android 4-stack benchmark results to {out_path}")
    finally:
        if emu_proc is not None:
            adb("emu kill", check=False)
            time.sleep(2)
            emu_proc.terminate()


if __name__ == "__main__":
    main()
