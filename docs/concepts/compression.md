# Built-in Compression (`compress`)

`up` ships with a self-contained, zero-dependency `compress` standard library module (`runtime/compress.ll`). All algorithms run natively via LLVM 18 with deterministic scope-based cleanup (0-byte leak verified) across Linux (glibc & musl), macOS, Windows, and WebAssembly (`wasm32-wasi`).

## Import

```up
import compress
import bytes
import file
```

## Supported Formats & Checksums

| Category | Standard / Format | Functions |
| --- | --- | --- |
| **Checksums** | IEEE 802.3 CRC-32, RFC 1950 Adler-32 | `crc32`, `crc32Bytes`, `adler32`, `adler32Bytes` |
| **Raw Deflate** | RFC 1951 (Stored, Fixed & Dynamic Huffman inflate; LZ77 hash-chain deflate levels 0–9) | `deflate`, `deflateBytes`, `inflate`, `inflateStr` |
| **Zlib** | RFC 1950 (header + Adler-32 verification) | `zlibCompress`, `zlibCompressBytes`, `zlibDecompress`, `zlibDecompressStr` |
| **Gzip** | RFC 1952 (FEXTRA/FNAME/FCOMMENT/FHCRC + CRC-32/ISIZE verification) | `gzipCompress`, `gzipCompressBytes`, `gzipDecompress`, `gzipDecompressStr` |
| **LZ4 Block** | High-throughput LZ4 block compression | `lz4Compress`, `lz4CompressBytes`, `lz4Decompress`, `lz4DecompressStr` |
| **RLE** | PackBits-style run-length encoding | `rleEncode`, `rleDecode` |
| **ZIP Archive** | PKZIP (Store & Deflate, CRC-32 verified) | `zipPack`, `zipList`, `zipExtract` |
| **TAR Archive** | POSIX `ustar` archive (composable with `gzip` for `.tar.gz`) | `tarPack`, `tarList`, `tarExtract` |

## Examples

### Gzip & Zlib Compression

```up
import compress
import file

func main() {
    payload = "Deterministic scope-managed native compression.\n" * 64

    # RFC 1952 Gzip
    gz = compress.gzipCompress(payload, 6)
    file.writeBytes("sample.txt.gz", gz)
    restored = compress.gzipDecompressStr(file.readBytes("sample.txt.gz"))
    assertEq(restored, payload)

    # RFC 1950 Zlib
    z = compress.zlibCompress(payload, 9)
    assertEq(compress.zlibDecompressStr(z), payload)
}
```

### Fast LZ4 Block Compression

```up
import compress

func main() {
    data = "tensor_block_header_0000" * 512
    packed = compress.lz4Compress(data)
    unpacked = compress.lz4DecompressStr(packed)
    assertEq(unpacked, data)
}
```

### Creating and Extracting `.zip` and `.tar.gz` Archives

```up
import compress
import bytes

func main() {
    names = ["README.txt", "config/app.json"]
    files = [
        bytes.fromStr("up built-in archive support\n"),
        bytes.fromStr("{\"version\":\"0.1.0\"}\n")
    ]

    # PKZIP archive with Deflate compression
    zipBytes = compress.zipPack(names, files, 6)
    entries = compress.zipList(zipBytes)
    print(entries[0], compress.zipExtract(zipBytes, "README.txt").toStr())

    # POSIX ustar TAR + Gzip (.tar.gz)
    tarBytes = compress.tarPack(names, files)
    tgzBytes = compress.gzipCompressBytes(tarBytes, 6)
    unpackedTar = compress.gzipDecompress(tgzBytes)
    print(compress.tarExtract(unpackedTar, "config/app.json").toStr())
}
```

### Error Handling

All decompressors and archive readers validate headers, bounds, and integrity checksums (Adler-32 / CRC-32). Malformed or truncated streams throw a catchable `Error` cleanly without leaking intermediate buffers:

```up
import compress
import bytes

func safeInflate(raw: Bytes) -> str {
    try {
        return compress.gzipDecompressStr(raw)
    } catch e {
        print("decompression error:", e.message())
        return ""
    }
}
```

## Binary File I/O Companion APIs

Binary payloads (compressed streams, images, audio, `.npy` arrays, and model weights) can be read and written directly as `Bytes` without NUL-byte truncation:

```up
import file

raw = file.readBytes("archive.zip")
header = file.readBytesRange("weights.safetensors", 0, 8)
written = file.writeBytes("copy.zip", raw)
```

## Measured Benchmarks

Measured on a 972 KB structured JSON corpus (Linux x86_64, LLVM 18 `-O3` for `up`, CPython 3.12 `zlib`/`gzip`, Node.js 22 `zlib`):

| Operation | `up` (`compress.*`, `-O3`) | Python 3.12 (`zlib`/`gzip`) | Node.js 22 (`zlib`) |
| --- | ---: | ---: | ---: |
| **Zlib Compress (level 6)** | **3.95 ms** (246 MB/s) | 6.37 ms (153 MB/s) | 11.13 ms (87 MB/s) |
| **Zlib Decompress** | 3.92 ms (248 MB/s) | 1.27 ms (768 MB/s) | 3.40 ms (286 MB/s) |
| **Gzip Compress (level 6)** | 9.89 ms (98 MB/s) | 6.41 ms (152 MB/s) | 3.76 ms (259 MB/s) |
| **LZ4 Block Compress** | **0.61 ms** (1,594 MB/s) | — | — |
| **LZ4 Block Decompress** | **2.98 ms** (326 MB/s) | — | — |

