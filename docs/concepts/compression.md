# Built-in Compression (`compress`)

`up` ships with a self-contained `compress` standard library module (`runtime/compress.ll` and `runtime/compress_ext.ll`). All codecs compile to native LLVM 18 machine code with scope-based memory cleanup across Linux (glibc and musl), macOS, Windows, and WebAssembly (`wasm32-wasi`), with no external C libraries required.

## Import

```up
import compress
import bytes
import file
```

## Supported Formats and Checksums

| Category | Standard / Format | Functions |
| --- | --- | --- |
| Checksums | IEEE 802.3 CRC-32, RFC 1950 Adler-32, XXHash64 | `crc32`, `crc32Bytes`, `adler32`, `adler32Bytes`, `xxhash64`, `xxhash64Bytes` |
| Raw Deflate | RFC 1951 (Stored, Fixed, and Dynamic Huffman inflate; LZ77 hash-chain deflate levels 0 to 9) | `deflate`, `deflateBytes`, `inflate`, `inflateStr` |
| Zlib | RFC 1950 (header and Adler-32 verification) | `zlibCompress`, `zlibCompressBytes`, `zlibDecompress`, `zlibDecompressStr` |
| Gzip | RFC 1952 (header flags plus CRC-32 and ISIZE verification) | `gzipCompress`, `gzipCompressBytes`, `gzipDecompress`, `gzipDecompressStr` |
| Zstandard | RFC 8878 (Raw, RLE, and FSE/Huffman compressed blocks with XXHash64 checksum) | `zstdCompress`, `zstdCompressBytes`, `zstdDecompress`, `zstdDecompressStr` |
| LZ4 Block and Frame | Raw LZ4 block and official `0x184D2204` LZ4 Frame with XXH32 checksum | `lz4Compress`, `lz4CompressBytes`, `lz4Decompress`, `lz4DecompressStr`, `lz4FrameCompress`, `lz4FrameCompressBytes`, `lz4FrameDecompress`, `lz4FrameDecompressStr` |
| LTZ | `LTZ1` adaptive framed codec (raw, Deflate, or MTF plus Deflate with CRC-32 footer) | `ltzCompress`, `ltzCompressBytes`, `ltzDecompress`, `ltzDecompressStr` |
| LZW | Variable-width 9 to 12 bit LZW with clear and end codes | `lzwCompress`, `lzwCompressBytes`, `lzwDecompress`, `lzwDecompressStr` |
| Snappy | Standard Snappy raw block format | `snappyCompress`, `snappyCompressBytes`, `snappyDecompress`, `snappyDecompressStr` |
| RLE | PackBits run-length encoding | `rleEncode`, `rleDecode` |
| ZIP Archive | PKZIP (Store and Deflate, CRC-32 verified) | `zipPack`, `zipList`, `zipExtract` |
| TAR Archive | POSIX `ustar` archive (composable with `gzip` or `zstd`) | `tarPack`, `tarList`, `tarExtract` |

## Examples

### Gzip, Zstandard, and LTZ Compression

```up
import compress
import file

func main() {
    payload = "Deterministic scope-managed native compression.\n" * 64

    # RFC 1952 Gzip
    gz = compress.gzipCompress(payload, 6)
    file.writeBytes("sample.txt.gz", gz)
    assert(compress.gzipDecompressStr(file.readBytes("sample.txt.gz")) == payload)

    # RFC 8878 Zstandard (interoperable with the standard zstd CLI)
    zst = compress.zstdCompress(payload, 3)
    assert(compress.zstdDecompressStr(zst) == payload)

    # LTZ1 adaptive high-ratio frame
    ltz = compress.ltzCompress(payload, 6)
    assert(compress.ltzDecompressStr(ltz) == payload)
}
```

### LZ4 Frame, LZW, and Snappy

```up
import compress

func main() {
    data = "column_chunk_header_0000" * 256

    l4 = compress.lz4FrameCompress(data)
    assert(compress.lz4FrameDecompressStr(l4) == data)

    lw = compress.lzwCompress(data)
    assert(compress.lzwDecompressStr(lw) == data)

    sn = compress.snappyCompress(data)
    assert(compress.snappyDecompressStr(sn) == data)
}
```

### ZIP and TAR Archives

```up
import compress
import bytes

func main() {
    names = ["hello.txt", "nested/config.toml"]
    contents = [bytes.fromStr("hello\n"), bytes.fromStr("port = 8080\n")]

    archive = compress.zipPack(names, contents, 6)
    entries = compress.zipList(archive)
    assert(len(entries) == 2)
    assert(compress.zipExtract(archive, "hello.txt").toStr() == "hello\n")

    tarBall = compress.tarPack(names, contents)
    tarGz = compress.gzipCompressBytes(tarBall, 6)
    restoredTar = compress.gzipDecompress(tarGz)
    assert(compress.tarExtract(restoredTar, "nested/config.toml").toStr() == "port = 8080\n")
}
```
