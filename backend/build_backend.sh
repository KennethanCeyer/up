#!/usr/bin/env bash
# Build the in-process LLVM 18 + LLD 18 shared backend library (`libup_llvm.so` / `libup_llvm.dylib`).
# Usage:
#   bash backend/build_backend.sh [output_dir] [--lld-only]
set -euo pipefail

OUT_DIR="${1:-dist/lib}"
MODE="${2:-full}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/up_llvm_backend.cpp"
mkdir -p "$OUT_DIR"

LLVM_CFG="${LLVM_CONFIG:-}"
if [ -z "$LLVM_CFG" ]; then
    for cand in llvm-config-18 /opt/homebrew/opt/llvm@18/bin/llvm-config /usr/local/opt/llvm@18/bin/llvm-config llvm-config; do
        if command -v "$cand" >/dev/null 2>&1; then
            LLVM_CFG="$cand"
            break
        fi
    done
fi
if [ -z "$LLVM_CFG" ]; then
    echo "error: llvm-config-18 not found (install llvm-18-dev + liblld-18-dev, or brew install llvm@18 lld@18)" >&2
    exit 1
fi

CXX="${CXX:-}"
if [ -z "$CXX" ]; then
    for cand in clang++-18 clang++ g++ c++; do
        if command -v "$cand" >/dev/null 2>&1; then
            CXX="$cand"
            break
        fi
    done
fi

CXXFLAGS="$($LLVM_CFG --cxxflags | sed 's/-fno-exceptions//g')"
LDFLAGS="$($LLVM_CFG --ldflags)"
LIBDIR="$($LLVM_CFG --libdir)"
OS="$(uname -s)"

# Discover extra lld include/lib paths
EXTRA_INC=""
EXTRA_LIB=""
for pfx in "$($LLVM_CFG --prefix)" /opt/homebrew/opt/llvm@18 /usr/local/opt/llvm@18 /opt/homebrew/opt/lld /usr/local/opt/lld /usr/lib/llvm-18; do
    if [ -d "$pfx/include/lld" ]; then EXTRA_INC="$EXTRA_INC -I$pfx/include"; fi
    if [ -d "$pfx/lib" ]; then EXTRA_LIB="$EXTRA_LIB -L$pfx/lib"; fi
done

LLD_LIBS="-llldELF -llldMachO -llldCOFF -llldWasm -llldCommon"
LLVM_COMPS="all"

if [ "$OS" = "Darwin" ]; then
    if [ "$MODE" = "--lld-only" ]; then
        OUT="$OUT_DIR/libup_lld.dylib"
        $CXX -std=c++17 -O2 -fPIC -shared -DUP_LLD_ONLY \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB $LLD_LIBS -lLLVM \
            -Wl,-rpath,@loader_path -Wl,-install_name,@rpath/libup_lld.dylib \
            -o "$OUT"
    else
        OUT="$OUT_DIR/libup_llvm.dylib"
        LLVM_LIBS="$($LLVM_CFG --libs $LLVM_COMPS --link-static)"
        SYS_LIBS="$($LLVM_CFG --system-libs --link-static)"
        # Prefer static libzstd.a on macOS so libup_llvm.dylib has zero Homebrew runtime dependency
        for zcand in /opt/homebrew/opt/zstd/lib/libzstd.a /usr/local/opt/zstd/lib/libzstd.a; do
            if [ -f "$zcand" ]; then
                SYS_LIBS="$(printf '%s' "$SYS_LIBS" | sed "s|-lzstd|$zcand|g")"
                break
            fi
        done
        if [ -d /opt/homebrew/lib ]; then EXTRA_LIB="$EXTRA_LIB -L/opt/homebrew/lib"; fi
        if [ -d /usr/local/lib ]; then EXTRA_LIB="$EXTRA_LIB -L/usr/local/lib"; fi
        $CXX -std=c++17 -O2 -fPIC -shared \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB $LLD_LIBS $LLVM_LIBS $SYS_LIBS \
            -Wl,-install_name,@rpath/libup_llvm.dylib \
            -o "$OUT"
        otool -L "$OUT" || true
    fi
    ls -lh "$OUT"
else
    if [ "$MODE" = "--lld-only" ]; then
        OUT="$OUT_DIR/libup_lld.so"
        $CXX -std=c++17 -O2 -fPIC -shared -DUP_LLD_ONLY \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB -Wl,--start-group $LLD_LIBS -Wl,--end-group -lLLVM-18 \
            -Wl,-rpath,'$ORIGIN' -Wl,--as-needed -Wl,-z,defs \
            -o "$OUT"
    else
        OUT="$OUT_DIR/libup_llvm.so"
        LLVM_LIBS="$($LLVM_CFG --libs $LLVM_COMPS --link-static)"
        if [ ! -f "$LIBDIR/libPolly.a" ]; then
            LLVM_LIBS="$(printf '%s' "$LLVM_LIBS" | sed 's/-lPollyISL//g; s/-lPolly//g')"
        fi
        SYS_LIBS="$($LLVM_CFG --system-libs --link-static)"
        $CXX -std=c++17 -O2 -fPIC -shared \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB \
            -Wl,--start-group $LLD_LIBS $LLVM_LIBS -Wl,--end-group \
            $SYS_LIBS -Wl,--as-needed -Wl,-z,defs -Wl,--export-dynamic \
            -o "$OUT"
    fi
    ls -lh "$OUT"
fi

if command -v python3 >/dev/null 2>&1; then
    python3 - "$OUT" "$MODE" <<'PY'
import ctypes, sys
path, mode = sys.argv[1], sys.argv[2]
lib = ctypes.CDLL(path)
assert hasattr(lib, "up_lld_link"), f"{path} missing up_lld_link"
if mode != "--lld-only":
    for sym in ("LLVMContextCreate", "LLVMParseIRInContext", "LLVMRunPasses", "LLVMTargetMachineEmitToFile"):
        assert hasattr(lib, sym), f"{path} missing {sym}"
print(f"Verified {path}: up_lld_link + LLVM-C symbols exported and loadable via dlopen!")
PY
fi
