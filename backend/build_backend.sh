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
    MACOS_MIN_VER="${UP_MACOS_MIN_VERSION:-14.0}"
    if [ "$MODE" = "--lld-only" ]; then
        OUT="$OUT_DIR/libup_lld.dylib"
        $CXX -std=c++17 -O2 -fPIC -shared -mmacosx-version-min="$MACOS_MIN_VER" -DUP_LLD_ONLY \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB $LLD_LIBS -lLLVM \
            -Wl,-rpath,@loader_path -Wl,-install_name,@rpath/libup_lld.dylib \
            -o "$OUT"
    else
        OUT="$OUT_DIR/libup_llvm.dylib"
        LLVM_LIBS="$($LLVM_CFG --libs $LLVM_COMPS --link-static)"
        SYS_LIBS="$($LLVM_CFG --system-libs --link-static)"
        # Resolve static .a archives directly by path without -L$LIBDIR / -L/opt/homebrew/lib
        # so Apple's ld never links Homebrew's libunwind.1.dylib or libc++.1.dylib at runtime.
        STATIC_ARCHIVES=""
        for tok in $LLD_LIBS $LLVM_LIBS; do
            case "$tok" in
                -l*)
                    base="${tok#-l}"
                    found=""
                    for adir in "$LIBDIR" /opt/homebrew/opt/llvm@18/lib /usr/local/opt/llvm@18/lib /opt/homebrew/opt/lld/lib /usr/local/opt/lld/lib; do
                        if [ -f "$adir/lib${base}.a" ]; then
                            found="$adir/lib${base}.a"
                            break
                        fi
                    done
                    if [ -n "$found" ]; then
                        STATIC_ARCHIVES="$STATIC_ARCHIVES $found"
                    else
                        STATIC_ARCHIVES="$STATIC_ARCHIVES $tok"
                    fi
                    ;;
                *)
                    STATIC_ARCHIVES="$STATIC_ARCHIVES $tok"
                    ;;
            esac
        done
        # Prefer static libzstd.a on macOS so libup_llvm.dylib has zero Homebrew runtime dependency
        for zcand in /opt/homebrew/opt/zstd/lib/libzstd.a /usr/local/opt/zstd/lib/libzstd.a; do
            if [ -f "$zcand" ]; then
                SYS_LIBS="$(printf '%s' "$SYS_LIBS" | sed "s|-lzstd|$zcand|g")"
                break
            fi
        done
        $CXX -std=c++17 -O2 -fPIC -shared -mmacosx-version-min="$MACOS_MIN_VER" \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $STATIC_ARCHIVES $SYS_LIBS \
            -Wl,-install_name,@rpath/libup_llvm.dylib \
            -o "$OUT"
        if command -v vtool >/dev/null 2>&1; then
            vtool -show-build "$OUT"
            if ! vtool -show-build "$OUT" | grep -E "minos[[:space:]]+${MACOS_MIN_VER}(\.0)?$" >/dev/null 2>&1; then
                echo "error: $OUT deployment target minos does not match $MACOS_MIN_VER" >&2
                exit 1
            fi
        fi
        otool -L "$OUT"
        if otool -L "$OUT" | tail -n +2 | grep -E "(/opt/homebrew|/usr/local/opt|/usr/local/Cellar)" >/dev/null 2>&1; then
            echo "error: $OUT still dynamically depends on Homebrew runtime libraries" >&2
            exit 1
        fi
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
        # Strip distro-fragile optional deps (-lxml2, -ltinfo) satisfied by hidden stubs in
        # up_llvm_backend.cpp, and statically archive libz.a / libzstd.a / libstdc++ when available
        # so libup_llvm.so runs cleanly across Ubuntu, Debian, Fedora, and Arch with only base glibc.
        SYS_LIBS="$($LLVM_CFG --system-libs --link-static | sed 's/-lxml2//g; s/-ltinfo//g')"
        ARCH_TRIPLET="$(uname -m)-linux-gnu"
        for zcand in "/usr/lib/${ARCH_TRIPLET}/libz.a" /usr/lib/libz.a /usr/lib64/libz.a; do
            if [ -f "$zcand" ]; then
                SYS_LIBS="$(printf '%s' "$SYS_LIBS" | sed "s|-lz\b|$zcand|g")"
                break
            fi
        done
        for zscand in "/usr/lib/${ARCH_TRIPLET}/libzstd.a" /usr/lib/libzstd.a /usr/lib64/libzstd.a; do
            if [ -f "$zscand" ]; then
                SYS_LIBS="$(printf '%s' "$SYS_LIBS" | sed "s|-lzstd\b|$zscand|g")"
                break
            fi
        done
        $CXX -std=c++17 -O2 -fPIC -shared -DUP_PORTABLE_LINUX \
            -static-libstdc++ -static-libgcc \
            $CXXFLAGS $EXTRA_INC "$SRC" \
            $LDFLAGS $EXTRA_LIB \
            -Wl,--start-group $LLD_LIBS $LLVM_LIBS -Wl,--end-group \
            -Wl,--as-needed $SYS_LIBS -Wl,--exclude-libs,libz.a:libzstd.a:libstdc++.a:libgcc.a:libgcc_eh.a -Wl,-z,defs -Wl,--export-dynamic \
            -o "$OUT"
        if command -v ldd >/dev/null 2>&1; then
            ldd "$OUT"
            if ldd "$OUT" | grep -E "libxml2|libtinfo|libzstd|libz\.so|libstdc\+\+" >/dev/null 2>&1; then
                echo "error: $OUT still dynamically depends on non-base Linux libraries" >&2
                exit 1
            fi
        fi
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
