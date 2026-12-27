#!/bin/sh
# Install a prebuilt up compiler release into a versioned store ($UP_HOME/versions/<ver>) and onto PATH.
set -eu

REPO="${UP_REPO:-KennethanCeyer/up}"
INSTALL_DIR="${UP_INSTALL_DIR:-$HOME/.local/bin}"
SHARE_DIR="${UP_HOME:-${UP_SHARE_DIR:-$HOME/.local/share/up}}"
VERSION="${UP_VERSION:-latest}"
USE_SHIM="${UP_SHIM:-0}"
DO_PIN="${UP_PIN:-0}"

for arg in "$@"; do
    case "$arg" in
        --shim) USE_SHIM=1 ;;
        --pin) DO_PIN=1 ;;
        --version=*) VERSION="${arg#--version=}" ;;
    esac
done

fetch() {
    url="$1"
    dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$dest"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$dest" "$url"
    else
        printf 'err  curl or wget is required to download %s\n' "$url" >&2
        exit 1
    fi
}

fetch_text() {
    url="$1"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO- "$url"
    else
        printf 'err  curl or wget is required to fetch %s\n' "$url" >&2
        exit 1
    fi
}

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
case "$OS" in
    linux) OS="linux" ;;
    darwin) OS="darwin" ;;
    *)
        printf 'err  unsupported operating system: %s\n' "$OS" >&2
        exit 1
        ;;
esac
case "$ARCH" in
    x86_64|amd64) ARCH="x86_64" ;;
    aarch64|arm64)
        if [ "$OS" = "darwin" ]; then
            ARCH="arm64"
        else
            ARCH="aarch64"
        fi
        ;;
    *)
        printf 'err  unsupported architecture: %s\n' "$ARCH" >&2
        exit 1
        ;;
esac

resolve_latest_tag() {
    latest_url="https://github.com/$REPO/releases/latest"
    if command -v curl >/dev/null 2>&1; then
        eff=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$latest_url" 2>/dev/null || true)
        case "$eff" in
            */releases/tag/*)
                printf '%s\n' "${eff##*/releases/tag/}"
                return 0
                ;;
        esac
    elif command -v wget >/dev/null 2>&1; then
        loc=$(wget --max-redirect=0 -S "$latest_url" 2>&1 | sed -n 's/^[[:space:]]*[Ll]ocation:[[:space:]]*\([^[:space:]]*\).*/\1/p' | head -n 1 || true)
        case "$loc" in
            */releases/tag/*)
                printf '%s\n' "${loc##*/releases/tag/}"
                return 0
                ;;
        esac
    fi
    api_url="https://api.github.com/repos/$REPO/releases/latest"
    fetch_text "$api_url" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1
}

if [ "$VERSION" = "latest" ]; then
    TAG=$(resolve_latest_tag)
    if [ -z "$TAG" ]; then
        printf 'err  could not resolve latest release tag for %s\n' "$REPO" >&2
        exit 1
    fi
else
    case "$VERSION" in
        v*) TAG="$VERSION" ;;
        *) TAG="v$VERSION" ;;
    esac
fi
VER="${TAG#v}"

ARCHIVE="up-${TAG}-${OS}-${ARCH}.tar.gz"
BASE_URL="https://github.com/$REPO/releases/download/$TAG"

TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/up-install.XXXXXX")
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

fetch "$BASE_URL/$ARCHIVE" "$TMP_DIR/$ARCHIVE"

if fetch "$BASE_URL/SHA256SUMS.txt" "$TMP_DIR/SHA256SUMS.txt" 2>/dev/null; then
    EXPECTED=$(awk -v f="$ARCHIVE" '$2 == f || $2 == ("*" f) { print $1; exit }' "$TMP_DIR/SHA256SUMS.txt")
    if [ -n "$EXPECTED" ]; then
        if command -v sha256sum >/dev/null 2>&1; then
            ACTUAL=$(sha256sum "$TMP_DIR/$ARCHIVE" | awk '{print $1}')
        elif command -v shasum >/dev/null 2>&1; then
            ACTUAL=$(shasum -a 256 "$TMP_DIR/$ARCHIVE" | awk '{print $1}')
        else
            ACTUAL=""
        fi
        if [ -n "$ACTUAL" ] && [ "$ACTUAL" != "$EXPECTED" ]; then
            printf 'err  checksum mismatch for %s\n' "$ARCHIVE" >&2
            printf '     expected %s\n' "$EXPECTED" >&2
            printf '     got      %s\n' "$ACTUAL" >&2
            exit 1
        fi
    fi
fi

VER_DIR="$SHARE_DIR/versions/$VER"
mkdir -p "$TMP_DIR/extract" "$INSTALL_DIR" "$SHARE_DIR" "$VER_DIR/bin"
tar -xzf "$TMP_DIR/$ARCHIVE" -C "$TMP_DIR/extract"

if [ ! -f "$TMP_DIR/extract/bin/up" ] || [ ! -d "$TMP_DIR/extract/runtime" ]; then
    printf 'err  unexpected archive layout in %s\n' "$ARCHIVE" >&2
    exit 1
fi

# 1. Populate versioned toolchain store ($UP_HOME/versions/<ver>/)
cp -f "$TMP_DIR/extract/bin/up" "$VER_DIR/bin/up"
chmod +x "$VER_DIR/bin/up"
rm -rf "$VER_DIR/runtime"
cp -R "$TMP_DIR/extract/runtime" "$VER_DIR/runtime"
if [ -d "$TMP_DIR/extract/lib" ]; then
    rm -rf "$VER_DIR/lib"
    cp -R "$TMP_DIR/extract/lib" "$VER_DIR/lib"
fi
printf '%s\n' "$VER" > "$SHARE_DIR/default"

# 2. Sync active runtime/lib and install binary or version-switching shim
rm -rf "$SHARE_DIR/runtime"
cp -R "$TMP_DIR/extract/runtime" "$SHARE_DIR/runtime"
if [ -d "$TMP_DIR/extract/lib" ]; then
    rm -rf "$SHARE_DIR/lib"
    cp -R "$TMP_DIR/extract/lib" "$SHARE_DIR/lib"
fi

if [ "$USE_SHIM" = "1" ]; then
    UP_HOME="$SHARE_DIR" UP_INSTALL_DIR="$INSTALL_DIR" "$VER_DIR/bin/up" env --install-shim >/dev/null
else
    cp -f "$VER_DIR/bin/up" "$INSTALL_DIR/up.new.$$"
    chmod +x "$INSTALL_DIR/up.new.$$"
    mv -f "$INSTALL_DIR/up.new.$$" "$INSTALL_DIR/up"
fi

if [ "$DO_PIN" = "1" ]; then
    printf '%s\n' "$VER" > .up-version
fi

DISPLAY_BIN="$INSTALL_DIR/up"
DISPLAY_RT="$VER_DIR/runtime"
case "$DISPLAY_BIN" in
    "$HOME"/*) DISPLAY_BIN="~/${DISPLAY_BIN#"$HOME"/}" ;;
esac
case "$DISPLAY_RT" in
    "$HOME"/*) DISPLAY_RT="~/${DISPLAY_RT#"$HOME"/}" ;;
esac

VER_STR=$("$VER_DIR/bin/up" version 2>/dev/null || printf 'up %s' "$TAG")
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    printf '\033[1;32mok\033[0m   installed \033[1m%s\033[0m -> \033[36m%s\033[0m (runtime: %s)\n' "$VER_STR" "$DISPLAY_BIN" "$DISPLAY_RT"
else
    printf 'ok   installed %s -> %s (runtime: %s)\n' "$VER_STR" "$DISPLAY_BIN" "$DISPLAY_RT"
fi

case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *)
        DIR_DISPLAY="$INSTALL_DIR"
        case "$DIR_DISPLAY" in
            "$HOME"/*) DIR_DISPLAY="~/${DIR_DISPLAY#"$HOME"/}" ;;
        esac
        printf 'info add %s to PATH to run up from any directory\n' "$DIR_DISPLAY"
        ;;
esac

HAS_EMBEDDED_BACKEND=0
if [ -f "$SHARE_DIR/lib/libup_llvm.so" ] || [ -f "$SHARE_DIR/lib/libup_llvm.dylib" ] || [ -f "$SHARE_DIR/lib/libLLVM.dylib" ] || [ -f "$SHARE_DIR/lib/libLLVM-18.so" ]; then
    HAS_EMBEDDED_BACKEND=1
fi
if [ "$HAS_EMBEDDED_BACKEND" = "0" ] && ! command -v clang-18 >/dev/null 2>&1 && ! command -v clang >/dev/null 2>&1 && ! command -v cc >/dev/null 2>&1 && [ -z "${UP_LLVM_DRIVER:-}" ]; then
    printf 'warn no embedded LLVM backend or system C/LLVM driver found (install clang-18 / llvm@18, or set UP_LLVM_DRIVER)\n'
fi
