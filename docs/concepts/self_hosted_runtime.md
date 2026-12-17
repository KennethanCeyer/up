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

| Module | Exported Functions | Scope |
| --- | ---: | --- |
| [`runtime/up/bits.up`](../../runtime/up/bits.up) | 13 | All `bits.*` 64 bit intrinsics (`popcount`, `clz`, `ctz`, `rotl`, `rotr`, `bswap32`, `bswap64`, `get`, `set`, `clear`, `toggle`, `extract`, `insert`) |
| [`runtime/up/math_core.up`](../../runtime/up/math_core.up) | 6 | `math.pi`, `math.e`, `isNaN`, `isInf`, `isFinite`, and `math.clamp` |
| [`runtime/up/path_core.up`](../../runtime/up/path_core.up) | 5 | `path.join`, `path.base`, `path.dir`, `path.ext`, and `path.isAbs` |
| [`runtime/up/str_core.up`](../../runtime/up/str_core.up) | 4 | `strings.join`, `strings.repeat`, `strings.padLeft`, and `strings.padRight` |
| [`runtime/up/hash_core.up`](../../runtime/up/hash_core.up) | 4 | `crypto.constEq`, SplitMix64 `up_hash_mix64`, FNV-1a `up_hash_fnv1a_up`, and Adler-32 `up_adler32_up` |

All 5 modules are verified with 100% docstring coverage (`up doc runtime/up/ --coverage --check --min-coverage 100`), 0 lint issues (`up lint runtime/up/`), 0 leaked bytes, and bit-for-bit 3 stage self-hosting reproducibility.

## Override Precedence and Bootstrap Compatibility

[`src/ir_prune.up`](../../src/ir_prune.up) loads `runtime/selfhost_up.ll` ahead of legacy `.ll` files and skips any duplicate legacy `@up_*` definition whose symbol is already provided by `runtime/selfhost_up.ll`. Hand-written definitions for the 20 migrated `up_bits_*`, `up_math_*`, and `up_crypto_const_eq` symbols have been removed completely from `runtime/bytes_bits_crypto.ll` and `runtime/corelib.ll`, while compiler-bootstrap path and string helpers retain clean Stage 1 bootstrap compatibility when building from `v0.2.0`.
