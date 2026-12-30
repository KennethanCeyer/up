# `up` Reference Documentation

Complete quick-reference index for the `up` language, built-in functions, standard library modules, `mock` testing API, and CLI commands. For narrative tutorials and design rationale, see the [Language Guide](./LANGUAGE_GUIDE.md) and the topic guides linked below.

## Language and Runtime Guides

| Topic | Document |
| --- | --- |
| Complete Language Tour | [docs/LANGUAGE_GUIDE.md](./LANGUAGE_GUIDE.md) |
| Naming & Style Conventions | [docs/concepts/conventions.md](./concepts/conventions.md) |
| Scope-Based Memory Model & `Weak<T>` / `readN` | [docs/concepts/memory_model.md](./concepts/memory_model.md) |
| Concurrency (`up`/`down`, `FlowPool`, `Pipe`, `side`, `asyncio`) | [docs/concepts/concurrency.md](./concepts/concurrency.md) |
| Type System (casting `as`/`as?`/`is`, fluid numerics, `enum`, `interface`, `Json`) | [docs/concepts/type_system.md](./concepts/type_system.md) |
| Chaining, `upquery` (`join`, `left join`, `cross join`, `group by`, `having`, `distinct`, `@upqueryProvider`), `.lazy()`, and `watch` Streams | [docs/concepts/chaining_and_upquery.md](./concepts/chaining_and_upquery.md) |
| Built-ins & Core Methods | [docs/concepts/builtins.md](./concepts/builtins.md) |
| Annotations (`@...`) & Compile-Time `reflect` | [docs/concepts/annotations.md](./concepts/annotations.md) |
| C Interoperability (`import c`, `@c.extern`, `@c.struct`, `@c.callback`) | [docs/concepts/c_interop.md](./concepts/c_interop.md) |
| Networking (`tcp`, `udp`, `net`, `http`) & Crypto | [docs/concepts/networking.md](./concepts/networking.md) |
| Built-in Compression (`compress`) & Archives | [docs/concepts/compression.md](./concepts/compression.md) |
| Built-in Encodings & Structured Ser/De (`encoding`, `jsonl`, `csv`, `toml`, `yaml`, `xlsx`, `ini`, `xml`, `msgpack`, `cbor`) | [docs/concepts/encoding_and_serde.md](./concepts/encoding_and_serde.md) |
| Official First-Party `upkg` Packages (`up.num`, `up.image`, `up.audio`, `up.ml`, `up.data`, `up.plot`) & `upnote` | [docs/concepts/official_packages.md](./concepts/official_packages.md) |
| Mocking, Spies & Fluent `Mock` Handles | [docs/concepts/mocking.md](./concepts/mocking.md) |

## CLI Command Reference

| Command | Summary | Guide |
| --- | --- | --- |
| `up run [-O0\|-O2\|-O3] <file.up>` | Compile and execute a source file | [run_and_build.md](./commands/run_and_build.md) |
| `up build [-O0\|-O2\|-O3\|-Os] [--lto=thin\|off] [-g] [-o out] [--target t] <file.up>` | Build native or cross-target binary with incremental module caching, ThinLTO (`--lto=thin`), `wasm32`, Windows, Android, and `-g` symbols | [run_and_build.md](./commands/run_and_build.md), [wasm.md](./concepts/wasm.md), [debug.md](./commands/debug.md) |
| `up debug [--native\|--vm] [--trace] [-b spec] [--batch cmds] <file.up>` | Launch interactive `udb` debugger (breakpoints, stepping, watchpoints, live tracing, `jcmd`, memory/scope/leak inspection) | [debug.md](./commands/debug.md) |
| `up trace [run\|calltree\|flame\|events\|mem.histogram\|vm.stats\|ps\|inspect]` | Exact call-tree tracing, monochrome flamegraph/subtree SVGs, Perfetto JSON, and `jcmd`-style PID diagnostics | [trace.md](./commands/trace.md), [diagnostics_quicklab.md](./guides/diagnostics_quicklab.md) |
| `up check <file.up>` | Run lexer, parser, type checker, and borrow checker without codegen | [run_and_build.md](./commands/run_and_build.md) |
| `up emit-llvm [-o out.ll] <file.up>` | Emit pruned LLVM 18 IR | [run_and_build.md](./commands/run_and_build.md) |
| `up test [--coverage] [--cov-profile f] [-f pat] [--no-cache] [paths...]` | Run `test "..."` suites in parallel with native statement coverage | [test.md](./commands/test.md) |
| `up profile [run\|save\|compare\|chart\|diff-chart\|tree\|flame\|list\|show\|delete]` | Statistical per-feature benchmarks, monochrome SVG charts, call subtrees, versioned snapshots, and regression gates | [profile.md](./commands/profile.md), [PERFORMANCE.md](./PERFORMANCE.md) |
| `up lint [paths...]` | Enforce `camelCase` / `PascalCase`, `readN` loops, and cycle rules | [lint.md](./commands/lint.md) |
| `up doc [paths...] [-o dir] [--single f] [--check] [--min-coverage N]` | Generate Markdown/JSON API docs and verify docstring coverage | [doc.md](./commands/doc.md) |
| `up pkg <init\|add\|install\|remove\|list>` | Manage `upkg.toml`, `$UP_PKG_DIR` (`~/.up/pkg`), and `up.lock` | [pkg_and_lsp.md](./commands/pkg_and_lsp.md) |
| `up repl` | Start persistent LLVM 18 interactive REPL | [repl.md](./commands/repl.md) |
| `up lsp` | Start Language Server Protocol server for editors | [pkg_and_lsp.md](./commands/pkg_and_lsp.md) |

## Test Assertion Built-Ins

| Function | Behavior |
| --- | --- |
| `assert cond [, msg]` | Fails the test if `cond` is false |
| `assertTrue(cond)` / `assertFalse(cond)` | Boolean assertions |
| `assertEq(actual, expected)` / `assertNe(actual, unexpected)` | Structural equality / inequality assertions |
| `assertGt(a, b)` / `assertGe(a, b)` / `assertLt(a, b)` / `assertLe(a, b)` | Ordering assertions |
| `assertNoLeak()` | Fails if live managed heap allocations (`memLive()`) are non-zero |

## Standard Library Modules

Import any standard library module by its lowercase name (`import json`, `import mock`, `import tcp`):

| Module | Key APIs | Guide |
| --- | --- | --- |
| `mock` | Fluent `Mock` handle (`mock.fn(name)` / `with mock.fn(name) as m`), `.returns`, `.returnsOnce`, `.when`, `.whenPrefix`, `.whenContains`, `.expectCalled`, `.expectTimes`, `.expectAtLeast`, `.expectAtMost`, `.expectCalledWith`, `.expectCalledWithPrefix`, `.expectCalledWithContains`, `.expectFirstArg`, `.expectLastArg`, `.expectNthArg`, `.clearCalls`, `.clearStubs`, `.reset`, plus module-level `mock.*` helpers | [mocking.md](./concepts/mocking.md) |
| `json` | `json.parse`, `json.object`, `json.array`, `.get`, `.at`, `.has`, `.kind`, `.asStr`, `.asInt`, `.asBool`, `.setStr`, `.setInt`, `.setBool`, `.set`, `.push`, `.keys`, `.stringify` | [builtins.md](./concepts/builtins.md) |
| `crypto` | `sha256`, `hmacSha256`, `hkdfSha256`, `hkdfExtractSha256`, `hkdfExpandSha256`, `pbkdf2Sha256`, `sha1Bytes`, `md5Bytes`, `base64Encode`, `base64Decode`, `hexEncode`, `hexDecode`, `randomHex`, `constEq`, ChaCha20 & AEAD primitives | [networking.md](./concepts/networking.md) |
| `bits` | `popcount`, `clz`, `ctz`, `rotl`, `rotr`, `bswap32`, `bswap64`, `get`, `set`, `clear`, `toggle`, `extract`, `insert` | [builtins.md](./concepts/builtins.md) |
| `encoding` | `base64Encode`/`base64Decode`, `base64UrlEncode`/`base64UrlDecode`, `base32Encode`/`base32Decode`, `base58Encode`/`base58Decode`, `hexEncode`/`hexDecode`, `urlEncode`/`urlDecode`, `queryParse`/`queryStringify`, `htmlEscape`/`htmlUnescape`, `utf8Valid`, `utf8Len`, `utf16LeEncode`/`utf16LeDecode`, `latin1Encode`/`latin1Decode`, `varintEncode`/`varintDecode`, `zigzagEncode`/`zigzagDecode` | [encoding_and_serde.md](./concepts/encoding_and_serde.md) |
| `jsonl` / `csv` / `toml` / `yaml` / `xlsx` / `ini` / `xml` / `msgpack` / `cbor` | Structured text, spreadsheet, and binary serialization/deserialization unified on `Json` values (`parse`, `stringify`, `parseRecords`, `parseTyped`, `read`/`readSheet`/`write`/`writeSheet`, `encode`/`decode`) | [encoding_and_serde.md](./concepts/encoding_and_serde.md) |
| `compress` | `crc8Slice`, `crc16Slice`, `crc32`, `crc32Slice`, `crc32Ogg`, `crc32OggSlice`, `crc32OggUpdate`, `adler32`, `xxhash64`, `deflate`/`inflate`/`inflateBounded` (RFC 1951), `zlibCompress`/`zlibDecompress`/`zlibDecompressBounded` (RFC 1950), `gzipCompress`/`gzipDecompress`/`gzipDecompressBounded` (RFC 1952), `zstdCompress`/`zstdDecompress`/`zstdDecompressBounded` (RFC 8878), `lz4Compress`/`lz4FrameCompress`, `lzwCompress`, `ltzCompress`, `snappyCompress`, `rleEncode`/`rleDecode`, `zipPack`/`zipList`/`zipExtract`, `tarPack`/`tarList`/`tarExtract` | [compression.md](./concepts/compression.md) |
| `net` / `tcp` / `udp` / `http` | `TcpListener`, `TcpStream`, `UdpSocket`, `net.listenReuse`, `net.acceptNb`, `net.connect`, `net.readFd`, `net.lastReadBuf`, `net.writeAllFd`, `net.writev2Fd`, `net.sendFileFd`, `net.echoOnceFd`, `net.wsEchoFd`, `net.wsUnmask`, `net.writeWsFrameFd`, `http.get`, `http.post`, `http.request`, `http.requestTls`, `http.requestOnceTls`, `http.getUrl`, `http.postUrl`, `http.putUrl`, `http.patchUrl`, `http.deleteUrl`, `http.downloadFile` | [networking.md](./concepts/networking.md) |
| `asyncio` | Non-blocking `epoll` / `WSAPoll` event loop (`loopNew`, `loopAdd`, `loopMod`, `loopDel`, `loopWait`, `loopClose`), `eventfd` wakeups (`wakeNew`, `wakeSignal`, `wakeDrain`), thread-safe fd handoff queues (`fdqNew`, `fdqPush`, `fdqPop`, `fdqFree`), and async file byte I/O (`readBytes`, `writeBytes`) | [concurrency.md](./concepts/concurrency.md) |
| `cancel` | Lock-free hierarchical cancellation tokens (`newRoot`, `newChild`, `trigger`, `triggerReason`, `isCancelled`, `setDeadlineMs`, `release`) | [concurrency.md](./concepts/concurrency.md) |
| `atomic` | Lock-free atomic integer counters and CAS operations | [concurrency.md](./concepts/concurrency.md) |
| `file` / `path` / `os` / `sys` / `process` / `io` | `file.open`, `file.readAll`, `file.writeAll`, `file.append`, `file.appendBytes`, `file.copy`, `file.copyDir`, `file.removeAll`, `file.exists`, `path.join`, `path.base`, `path.dir`, `path.ext`, `path.stem`, `path.clean`, `path.isAbs`, `os.args`, `os.env`, `os.tempDir`, `os.cpuTimeUs`, `sys.tempDir`, `sys.cpuTimeUs`, `os.exit`, `process.run`, `process.runEnv`, `process.runInherit`, `process.spawn`, `io.print`, `io.flush` | [builtins.md](./concepts/builtins.md) |
| `term` | Terminal dimensions, TTY detection, raw mode, ANSI colors, line reading (`readLinePrompt`, `eof`), and PTY (`ptySpawn`, `ptyWrite`, `ptyResize`, `ptyClose`) | [builtins.md](./concepts/builtins.md) |
| `reflect` | Compile-time `@` annotations (`annotationsJson`, `invokeId`, `invoke`) and type metadata (`typeName<T>`, `typeKind<T>`, `sizeOf<T>`, `fields<T>`, `fieldType<T>`, `hasField<T>`, `methods<T>`, `hasMethod<T>`, `enumVariants<E>`, `implements<T, I>`, `typeInfoJson<T>`, `allTypesJson`) | [annotations.md](./concepts/annotations.md) |
| `c` | Direct C ABI interop: `@c.extern`, `@c.struct`, `@c.callback`, `Ptr`, scope-owned `CMem`, UTF-16 helpers, `c.sizeOf<T>()`, `c.load<T>()`, `c.store()`, `c.fnPtr()`, `c.handleOf()`, `c.spawnThread()` | [c_interop.md](./concepts/c_interop.md) |
| `time` / `date` / `math` / `random` / `regex` / `strings` / `fmt` / `bytes` / `log` / `errors` / `signal` / `pipe` / `lock` / `dynlib` | Timers (`nowMs`, `nowUs`, `sleepMs`), math (`bf16ToBits`, `bitsToBf16`, `f16ToBits`, `bitsToF16`, `lerp`, `degToRad`, `radToDeg`, `clamp`, `isNaN`, `isInf`), PRNG, regex matching, UTF-8 string utilities (`charWidth`, `displayWidth`, `padLeft`, `padRight`, `reverse`), formatting (`formatInt`, `formatFloat`, `formatStr`), byte hashing (`fnv1a32`, `fnv1a32Slice`, `fnv1a64`), structured logging, POSIX signals, typed pipes, mutexes, dynamic C library FFI | [builtins.md](./concepts/builtins.md) |

## Core Type Methods

| Type | Common Methods |
| --- | --- |
| `str` | `.trim()`, `.trimStart()`, `.trimEnd()`, `.stripPrefix(p)`, `.stripSuffix(s)`, `.toLower()`, `.toUpper()`, `.split(sep)`, `.lines()`, `.chars()`, `.contains(sub)`, `.startsWith(pre)`, `.endsWith(suf)`, `.indexOf(sub)`, `.lastIndexOf(sub)`, `.replace(old, new)`, `.repeat(n)`, `.padLeft(w, c)`, `.padRight(w, c)`, `.readN(off, n)`, `.byteAt(i)`, `.toInt()`, `.toFloat()`, `.toBytes()` |
| `List<T>` | `.push(v)`, `.pop()`, `.insert(i, v)`, `.remove(i)`, `.swapRemove(i)`, `.first()`, `.last()`, `.contains(v)`, `.indexOf(v)`, `.reverse()`, `.sort()`, `.extend(xs)`, `.slice(s, e)`, `.clone()`, `.readN(off, n)`, `.toArray(n)`, `.join(sep)`, `.sum()`, `.minVal()`, `.maxVal()`, `.clear()`, `.reserve(n)`, `.lazy()`, `.parallel(n)` |
| `Array[T\|N]` | `.len()`, `.readN(off, n)`, `.to<List<T>>()` |
| `Map<K, V>` | `.has(k)`, `.get(k)`, `.getOr(k, def)`, `.set(k, v)`, `.delete(k)`, `.take(k)`, `.merge(other)`, `.keys()`, `.values()`, `.clone()`, `.len()`, `.cap()`, `.isEmpty()`, `.clear()` |
| `Set<T>` | `.add(v)`, `.addAll(o)`, `.extend(o)`, `.has(v)`, `.delete(v)`, `.union(o)`, `.intersect(o)`, `.diff(o)`, `.isSubset(o)`, `.isSuperset(o)`, `.isDisjoint(o)`, `.clone()`, `.toList()`, `.len()`, `.cap()`, `.isEmpty()`, `.clear()` |
| `Bytes` | `.len()`, `.get(i)`, `.set(i, v)`, `.readStr(off, n)`, `.readU16Le(off)`, `.writeU16Le(off, v)`, `.readI16Le(off)`, `.readU24Le(off)`, `.writeU24Le(off, v)`, `.readU24Be(off)`, `.writeU24Be(off, v)`, `.readU32Le(off)`, `.writeU32Le(off, v)`, `.readU32Be(off)`, `.writeU32Be(off, v)`, `.slice(s, e)`, `.copyFrom(...)`, `.toStr()`, `.toHex()`, `.ptr()` |
| `ByteBuf` | `.pushU8(b)`, `.pushU16Le(v)`, `.pushU24Le(v)`, `.pushU24Be(v)`, `.pushU32Le(v)`, `.pushU64Le(v)`, `.pushBytesRange(b, off, n)`, `.pushByteBuf(o)`, `.pushPtr(p, n)`, `.readStr(off, n)`, `.toBytes()`, `.toHex()`, `.fnv1a32()`, `.len()`, `.clear()` |
| `StrBuf` | `.append(s)`, `.appendByte(b)`, `.appendInt(n)`, `.appendFloat(x [, prec])`, `.appendLine(s)`, `.isEmpty()`, `.str()`, `.len()`, `.clear()` |
| `StrSpan` | `.len()`, `.byteAt(i)`, `.trim()`, `.trimStart()`, `.trimEnd()`, `.stripPrefix(p)`, `.stripSuffix(s)`, `.startsWith(p)`, `.endsWith(s)`, `.contains(sub)`, `.indexOf(sub)`, `.lastIndexOf(sub)`, `.eqStr(s)`, `.toInt()`, `.toFloat()`, `.toStr()` |
| `Simd<T, N>` | `Simd` (`Simd<f64, 4>`), `Simd<f32, 8>`, `Simd<f32, 4>`, `Simd<i32, 4>`, `Simd<i64, 4>`: `.splat`, `.load`, `.store`, `.loadPtr`, `.storePtr`, `.fma`, `.relu`, `.clamp`, `.sqrt`, `.abs`, `.max`, `.min`, `.band`/`.bor`/`.bxor`, `.sum`, `.dot`, `.norm`, `.lane`, `.lanes()` |
| `Mock` | `.returns(v)`, `.returnsOnce(v)`, `.when(a, v)`, `.whenPrefix(p, v)`, `.whenContains(s, v)`, `.call(a)`, `.record(a)`, `.expectCalled()`, `.expectTimes(n)`, `.expectAtLeast(n)`, `.expectAtMost(n)`, `.expectCalledWith(a)`, `.clearCalls()`, `.clearStubs()`, `.reset()`, `.close()` |
| `T?` (`OptPrim` / optional) | `.isNil()`, `.isSome()`, `.unwrapOr(defaultVal)`, `.expect(msg)` — stack-allocated `{ i8, i64 }` for `int?`/`float?`/`bool?`/`uint64?` |
| `Frozen<T>` / `Frozen<T?>` | Compile-time deep immutability wrapper (`freeze(x)` / `isFrozen(x)`); blocks field/index/method mutations (`E_FROZEN_MUT`) |
| `UpQueryGroup<K, T>` | Produced by `from x in xs group x by key into g`; fields `.key: K`, `.items: List<T>`, aggregates `.count()`, `.sum(...)`, `.avg(...)`, `.min(...)`, `.max(...)` |
| `Side<T>` | Stackful cooperative coroutine (`side fn(...)`, `down s`, `s.done()`, and `for x in side fn(...)`) with automatic boxed yield reclamation on early drop |
| `no ErrType [, cond]` | Concise guard statement throwing `ErrType` when `cond` holds (or unconditionally when omitted) |
| `reflect` / `c` / `accel` | Compile-time `reflect.typeName<T>()`, `sizeOf<T>()`, `fields<T>()`, `fieldType<T>(name)`, `methods<T>()`, `implements<T, I>()`, `typeInfoJson<T>()`, `allTypesJson()`; `c.alignOf<T>()`; `listFill(n, val)`; `accel` hardware SIMD/BLAS kernels |
