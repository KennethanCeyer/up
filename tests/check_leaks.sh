#!/usr/bin/env bash
set -euo pipefail

UP_BIN="${UP_BIN:-up}"
OPT="${OPT:-0}"
STRICT="${UP_LEAK_STRICT:-1}"

if [ $# -lt 1 ]; then
    echo "Usage: $0 <file.up> [file2.up ...]" >&2
    exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TRACKER_C="$SCRIPT_DIR/alloc_tracker.c"

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/up-leaks-$(id -u).XXXXXX")"
cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

TRACKER_O="$WORK_DIR/up_alloc_tracker.o"

if [ -n "${CC:-}" ]; then
    LINKER_CMD="$CC"
elif command -v gcc >/dev/null 2>&1; then
    LINKER_CMD="gcc"
elif command -v clang-18 >/dev/null 2>&1; then
    LINKER_CMD="clang-18"
elif command -v clang >/dev/null 2>&1; then
    LINKER_CMD="clang"
elif command -v cc >/dev/null 2>&1; then
    LINKER_CMD="cc"
else
    echo "error: no C compiler found on PATH (gcc, clang, or cc required for alloc_tracker.c)" >&2
    exit 1
fi
WRAP_FLAGS="-Wl,--wrap=malloc -Wl,--wrap=calloc -Wl,--wrap=realloc -Wl,--wrap=free"
PROBE_C="$WORK_DIR/wrap_probe.c"
printf 'int main(void){return 0;}\n' > "$PROBE_C"
if ! $LINKER_CMD "$PROBE_C" -Wl,--wrap=free -o "$WORK_DIR/wrap_probe" >/dev/null 2>&1; then
    WRAP_FLAGS="-Wl,-wrap,malloc -Wl,-wrap,calloc -Wl,-wrap,realloc -Wl,-wrap,free"
fi
rm -f "$PROBE_C" "$WORK_DIR/wrap_probe"

$LINKER_CMD -O2 -c "$TRACKER_C" -o "$TRACKER_O"

FAILED=0
for src in "$@"; do
    base="$(basename "$src" .up)"
    obj="$WORK_DIR/up_leak_${base}_O${OPT}.o"
    bin="$WORK_DIR/up_leak_${base}_O${OPT}"

    "$UP_BIN" build -O"$OPT" -c --no-cache -o "$obj" "$src"
    $LINKER_CMD "$obj" "$TRACKER_O" -lm -lpthread -ldl $WRAP_FLAGS -o "$bin"

    echo "=== Leak Check (-O${OPT}): $src ==="
    if UP_BIN="$UP_BIN" UP_LEAK_STRICT="$STRICT" "$bin"; then
        echo "OK: $src (-O${OPT})"
    else
        echo "LEAK OR FAIL: $src (-O${OPT})" >&2
        FAILED=1
    fi
done

exit "$FAILED"
