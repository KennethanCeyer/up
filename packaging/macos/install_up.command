#!/bin/bash
# macOS DMG installer for the up programming language toolchain.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_BIN="${UP_INSTALL_DIR:-$HOME/.local/bin}"
TARGET_SHARE="${UP_HOME:-${UP_SHARE_DIR:-$HOME/.local/share/up}}"
VER="${UP_DMG_VERSION:-@UP_VERSION@}"

if [ ! -f "$SRC_DIR/bin/up" ] || [ ! -d "$SRC_DIR/runtime" ]; then
    echo "error: expected bin/up and runtime/ next to Install up.command" >&2
    exit 1
fi

mkdir -p "$TARGET_BIN" "$TARGET_SHARE"

# Stream executable and dylib bytes into fresh inodes so macOS does not propagate
# com.apple.quarantine from a browser-downloaded DMG onto installed binaries.
install_fresh_file() {
    local src="$1"
    local dst="$2"
    local mode="$3"
    local tmp="${dst}.new.$$"
    mkdir -p "$(dirname "$dst")"
    cat "$src" > "$tmp"
    chmod "$mode" "$tmp"
    mv -f "$tmp" "$dst"
}

install_fresh_file "$SRC_DIR/bin/up" "$TARGET_BIN/up" 755

rm -rf "$TARGET_SHARE/runtime"
cp -R "$SRC_DIR/runtime" "$TARGET_SHARE/runtime"

HAS_EMBEDDED_LIB=0
if [ -d "$SRC_DIR/lib" ]; then
    rm -rf "$TARGET_SHARE/lib"
    mkdir -p "$TARGET_SHARE/lib"
    for f in "$SRC_DIR/lib"/*; do
        [ -e "$f" ] || continue
        base="$(basename "$f")"
        if [ -f "$f" ]; then
            install_fresh_file "$f" "$TARGET_SHARE/lib/$base" 755
            if [ "$base" = "libup_llvm.dylib" ]; then
                HAS_EMBEDDED_LIB=1
            fi
        fi
    done
fi

# Populate the versioned toolchain store ($UP_HOME/versions/<ver>) to match install.sh
VER_DIR=""
UNREPLACED_VER="@""UP_VERSION@"
if [ -n "$VER" ] && [ "$VER" != "$UNREPLACED_VER" ]; then
    VER_DIR="$TARGET_SHARE/versions/$VER"
    mkdir -p "$VER_DIR/bin"
    install_fresh_file "$SRC_DIR/bin/up" "$VER_DIR/bin/up" 755
    rm -rf "$VER_DIR/runtime"
    cp -R "$SRC_DIR/runtime" "$VER_DIR/runtime"
    if [ -d "$TARGET_SHARE/lib" ]; then
        rm -rf "$VER_DIR/lib"
        mkdir -p "$VER_DIR/lib"
        for f in "$TARGET_SHARE/lib"/*; do
            [ -f "$f" ] || continue
            install_fresh_file "$f" "$VER_DIR/lib/$(basename "$f")" 755
        done
    fi
    printf '%s\n' "$VER" > "$TARGET_SHARE/default"
fi

# Clear any macOS quarantine attribute BEFORE first execution (use /usr/bin/xattr
# explicitly so third-party Python/Conda xattr on PATH cannot shadow Apple's tool).
if [ -x /usr/bin/xattr ]; then
    /usr/bin/xattr -dr com.apple.quarantine "$TARGET_BIN/up" "$TARGET_SHARE" 2>/dev/null || true
fi

# Ensure Mach-O binaries carry at least a valid ad-hoc signature without overwriting
# an existing Developer ID signature.
if [ -x /usr/bin/codesign ]; then
    for bin in         "$TARGET_BIN/up"         "$TARGET_SHARE/lib/libup_llvm.dylib"         "${VER_DIR:+$VER_DIR/bin/up}"         "${VER_DIR:+$VER_DIR/lib/libup_llvm.dylib}"; do
        if [ -n "$bin" ] && [ -f "$bin" ]; then
            if ! /usr/bin/codesign --verify "$bin" >/dev/null 2>&1; then
                /usr/bin/codesign --force --sign - "$bin" >/dev/null 2>&1 || true
            fi
        fi
    done
fi

# Idempotently register install bin directory in shell profile(s) without duplicating lines.
if [ "$TARGET_BIN" = "$HOME/.local/bin" ]; then
    PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
    PATH_NEEDLE='.local/bin'
else
    PATH_LINE="export PATH=\"${TARGET_BIN}:\$PATH\""
    PATH_NEEDLE="$TARGET_BIN"
fi

ensure_path_in_profile() {
    local profile="$1"
    if [ -f "$profile" ] && grep -qsF "$PATH_NEEDLE" "$profile"; then
        return 0
    fi
    if [ -s "$profile" ]; then
        printf '\n%s\n' "$PATH_LINE" >> "$profile"
    else
        printf '%s\n' "$PATH_LINE" >> "$profile"
    fi
    echo "Added $TARGET_BIN to $profile (open a new terminal to run up)."
}

if [[ ":$PATH:" != *":$TARGET_BIN:"* ]]; then
    ensure_path_in_profile "$HOME/.zshrc"
    case "${SHELL:-}" in
        */bash)
            if [ -f "$HOME/.bash_profile" ]; then
                ensure_path_in_profile "$HOME/.bash_profile"
            else
                ensure_path_in_profile "$HOME/.bashrc"
            fi
            ;;
    esac
fi

echo "Installed up to $TARGET_BIN/up"
echo "Runtime copied to $TARGET_SHARE/runtime"
if [ "$HAS_EMBEDDED_LIB" = "1" ]; then
    echo "Embedded LLVM 18 + LLD 18 backend copied to $TARGET_SHARE/lib/libup_llvm.dylib"
elif ! command -v clang-18 >/dev/null 2>&1 && ! command -v clang >/dev/null 2>&1 && [ -z "${UP_LLVM_DRIVER:-}" ]; then
    echo "Note: this Intel x64 package uses an external LLVM driver (install via: brew install llvm@18)."
fi

"$TARGET_BIN/up" version --verbose
