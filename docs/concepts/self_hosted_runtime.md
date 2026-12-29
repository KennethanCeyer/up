# Self-Hosted Runtime Migration

Core runtime helpers in `up` are written in `up` itself under [`runtime/up/`](../../runtime/up/) instead of hand-written LLVM IR, making them easier to read, test, and maintain. Starting with `v0.3.0`, `up build-runtime` compiles these `.up` runtime modules deterministically to replace the older hand-written IR in `runtime/*.ll`.

## Workflow

`up build-runtime` compiles every `.up` module under `runtime/up/` through the standard parser, type checker, borrow checker, optimizer, and code generator into a single deterministic IR bundle at `runtime/selfhost_up.ll`.

```bash
# Recompile runtime/up/*.up into runtime/selfhost_up.ll
up build-runtime

# Verify runtime/selfhost_up.ll matches runtime/up/*.up bit for bit (enforced in CI)
up build-runtime --check
```

Functions annotated with `@rt.export(sym = "up_...", inline = "always")` are emitted directly under their exact `@up_*` runtime symbol names without `u_` prefixes or dead docstring string constants. Internal helper functions receive module-scoped `@up_rt_<module>_<name>` symbols so the demand-driven IR pruner in [`src/ir_prune.up`](../../src/ir_prune.up) traces transitive dependencies automatically.

## Migrated Runtime Modules (`runtime/up/`)

| Module | Scope |
| --- | --- |
| [`runtime/up/bits.up`](../../runtime/up/bits.up) | All `bits.*` 64 bit intrinsics (`popcount`, `clz`, `ctz`, `rotl`, `rotr`, `bswap32`, `bswap64`, `get`, `set`, `clear`, `toggle`, `extract`, `insert`) |
| [`runtime/up/math_core.up`](../../runtime/up/math_core.up) | `math.pi`, `math.e`, `isNaN`, `isInf`, `isFinite`, `clamp`, `bf16ToBits`, `bitsToBf16`, `lerp`, `degToRad`, `radToDeg` |
| [`runtime/up/path_core.up`](../../runtime/up/path_core.up) | Cross-platform `path.join`, `path.base`, `path.dir`, `path.ext`, `path.stem`, `path.clean`, and `path.isAbs` |
| [`runtime/up/str_core.up`](../../runtime/up/str_core.up) | `strings.join`, `repeat`, `padLeft`, `padRight`, `reverse`, `charWidth`, and format specifiers |
| [`runtime/up/hash_core.up`](../../runtime/up/hash_core.up) | `crypto.constEq`, SplitMix64, FNV-1a (`32`/`64`/`Slice`), Adler-32, CRC-8, CRC-16, and Ogg CRC-32 |
| [`runtime/up/crypto_core.up`](../../runtime/up/crypto_core.up) | Bytes-first HKDF-SHA256 (`hkdfExtractSha256`, `hkdfExpandSha256`) and crypto helpers |
| [`runtime/up/fs_os_core.up`](../../runtime/up/fs_os_core.up) | Safe recursive directory copy (`file.copyDir`) and filesystem helpers |
| [`runtime/up/http_core.up`](../../runtime/up/http_core.up) | HTTP/1.1 + HTTPS/TLS client (`http.request`, `http.requestOnceTls`, redirects, chunked decoding) |

All 8 modules are verified with 100% docstring coverage (`up doc runtime/up/ --coverage --check --min-coverage 100`), 0 lint issues (`up lint runtime/up/`), 0 leaked bytes, and bit-for-bit 3 stage self-hosting reproducibility.

## Override Precedence and Bootstrap Compatibility

[`src/ir_prune.up`](../../src/ir_prune.up) loads `runtime/selfhost_up.ll` on demand ahead of legacy `.ll` files and skips any duplicate legacy `@up_*` definition whose symbol is already provided by `runtime/selfhost_up.ll`. Hand-written definitions for the migrated `bits`, `math`, `path`, `strings`, and `hash` symbols have been removed from `runtime/bytes_bits_crypto.ll` and `runtime/corelib.ll`.
