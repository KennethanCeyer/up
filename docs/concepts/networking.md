# Networking and Authenticated Cryptography

`up` provides both scope-owned high-level socket handles (`import tcp`, `import udp`) and low-level non-blocking descriptor APIs (`import net`, `import asyncio`) compiled directly to pure LLVM 18 IR with deterministic cleanup on scope exit.

## First-Class TCP (`import tcp`)

`TcpListener` and `TcpStream` are scope-owned [TCP](https://en.wikipedia.org/wiki/Transmission_Control_Protocol) runtime handles backed by `@up_fd_deinit`. Sockets close automatically when their owning scope exits, and explicit `.close()` calls are [idempotent](https://en.wikipedia.org/wiki/Idempotence).

```up
import tcp

listener = tcp.listen("127.0.0.1", 0, 128)
if listener.isValid() {
    port = listener.port()
    client = tcp.dial("127.0.0.1", port, 2500)
    server = listener.accept()
    client.writeAll("hello")
    msg = server.read(1024)
    print(msg, server.peerHost(), server.peerPort())
}
```

### `tcp` Module Functions

| Function | Return Type | Behavior |
| --- | --- | --- |
| `tcp.listen(host, port [, backlog])` | `TcpListener` | Binds a blocking TCP listener (`SO_REUSEADDR`, `SO_REUSEPORT`, `TCP_NODELAY`) |
| `tcp.listenNb(host, port [, backlog])` | `TcpListener` | Binds a non-blocking TCP listener suitable for `asyncio` |
| `tcp.bind(host, port [, backlog])` | `TcpListener` | Alias for `tcp.listen` |
| `tcp.connect(host, port)` | `TcpStream` | Connects to `host:port` |
| `tcp.dial(host, port, timeoutMs)` | `TcpStream` | Non-blocking connect bounded by `timeoutMs` via [`poll(2)`](https://man7.org/linux/man-pages/man2/poll.2.html) |

### `TcpListener` and `TcpStream` Methods

- **`TcpListener`**: `isValid() -> bool`, `fd() -> int`, `port() -> int`, `accept() -> TcpStream`, `acceptNb() -> TcpStream`, `setNonBlocking(en: bool) -> bool`, `close() -> int`
- **`TcpStream`**: `isValid() -> bool`, `fd() -> int`, `read(maxBytes: int) -> str`, `write(data: str) -> int`, `writeAll(data: str) -> int`, `sendFile(f: File) -> int`, `peerHost() -> str`, `peerPort() -> int`, `localPort() -> int`, `setNoDelay(en: bool) -> bool`, `setKeepAlive(en: bool) -> bool`, `setTimeout(readMs: int, writeMs: int) -> bool`, `setNonBlocking(en: bool) -> bool`, `shutdownWrite() -> int`, `peerClosed() -> bool`, `close() -> int`

## First-Class UDP (`import udp`)

`UdpSocket` manages a connectionless IPv4 [UDP](https://en.wikipedia.org/wiki/User_Datagram_Protocol) datagram socket and tracks the last sender address and port populated on every `recv`.

```up
import udp

srv = udp.bind("127.0.0.1", 0)
cli = udp.new()
cli.sendTo("127.0.0.1", srv.port(), "ping")
payload = srv.recv(1024)
srv.sendTo(srv.lastPeerHost(), srv.lastPeerPort(), "pong")
```

### `udp` Module and `UdpSocket` Methods

- **Constructors**: `udp.bind(host: str, port: int) -> UdpSocket`, `udp.new() -> UdpSocket`
- **Methods**: `isValid() -> bool`, `fd() -> int`, `port() -> int`, `sendTo(host: str, port: int, data: str) -> int`, `recv(maxBytes: int) -> str` (alias: `recvFrom`), `lastPeerHost() -> str`, `lastPeerPort() -> int`, `setBroadcast(en: bool) -> bool`, `setTimeout(readMs: int, writeMs: int) -> bool`, `setNonBlocking(en: bool) -> bool`, `close() -> int`

## Low-Level Descriptor Networking (`import net`)

When multiplexing hundreds of sockets on an `asyncio` event loop, use raw descriptor operations from `import net`:

- **TCP descriptors**: `net.listenReuse(host, port, backlog)`, `net.listenBlocking(host, port, backlog)`, `net.accept(fd)`, `net.acceptNb(fd)`, `net.connect(host, port)`, `net.connectTimeout(host, port, timeoutMs)`, `net.readFd(fd, max)`, `net.writeFd(fd, data)`, `net.writeAllFd(fd, data)`, `net.writeSliceFd(fd, data, off, cnt)`, `net.writev2Fd(fd, head, body)`, `net.sendFileFd(sfd, ffd, off, cnt)`, `net.sendFileRespFd(sfd, hdr, ffd, off, cnt)`, `net.openReadFd(path)`, `net.fileSizeFd(ffd)`, `net.peerHost(fd)`, `net.peerPort(fd)`, `net.port(fd)`, `net.peerClosed(fd)`, `net.shutdownWrite(fd)`, `net.closeFd(fd)`, `net.lastStatus()`, `net.setNonBlocking(fd, en)`, `net.setNoDelay(fd, en)`, `net.setKeepAlive(fd, en)`, `net.setTimeout(fd, readMs, writeMs)`, `net.setQuickAck(fd)`
- **[WebSocket](https://en.wikipedia.org/wiki/WebSocket) frame helpers**: `net.wsUnmask(raw, dataOff, payLen, maskOff)`, `net.writeWsFrameFd(fd, opcode, fin, payload)`
- **UDP descriptors**: `net.udpNew()`, `net.udpBind(host, port)`, `net.udpSendTo(fd, host, port, data)`, `net.udpRecvFrom(fd, max)`, `net.udpLastPeerHost()`, `net.udpLastPeerPort()`, `net.udpSetBroadcast(fd, en)`
- **Local interface discovery**: `net.localIpv4() -> str` determines the active outbound LAN IPv4 address using the OS routing table without sending network packets.

## Binary-Safe AEAD Cryptography and File Hex I/O

For end-to-end encrypted protocols and arbitrary binary payloads (including embedded `0x00` bytes):

- **`crypto.randomHex(nBytes: int) -> str`**: Cryptographically random bytes encoded as lowercase hex.
- **`crypto.constEq(a: str, b: str) -> bool`** (alias: `crypto.constTimeEq`): Constant-time string comparison resisting [timing attacks](https://en.wikipedia.org/wiki/Timing_attack).
- **`crypto.base64Encode(s)` / `crypto.base64Decode(s)`** (aliases: `b64Enc` / `b64Dec`), **`crypto.hexEncode(s)` / `crypto.hexDecode(s)`** (aliases: `hexEnc` / `hexDec`), **`crypto.sha256(s)`** ([SHA-256](https://en.wikipedia.org/wiki/SHA-2)), **`crypto.hmacSha256(key, msg)`** ([HMAC](https://en.wikipedia.org/wiki/HMAC)), **`crypto.sha1B64(s)`**.
- **`crypto.chacha20Hex(key, nonce, ctr, dataHex) -> str`**: Binary-safe [ChaCha20](https://en.wikipedia.org/wiki/Salsa20#ChaCha_variant) XOR on hex-encoded payloads (`crypto.chacha20Xor` for string payloads).
- **`crypto.aeadSeal(key, nonce, aad, ptHex) -> str`**: Encrypt-then-MAC [AEAD](https://en.wikipedia.org/wiki/Authenticated_encryption) using domain-separated ChaCha20 encryption and HMAC-SHA256 authentication tag.
- **`crypto.aeadVerify(key, nonce, aad, sealedHex) -> bool`**: Constant-time authentication tag verification.
- **`crypto.aeadOpen(key, nonce, aad, sealedHex) -> str`**: Verifies the tag in constant time and decrypts to plaintext hex, returning `""` on any authentication failure.
- **`file.readHex(path) -> str`**, **`file.writeHex(path, hex) -> int`**, **`file.size(path) -> int`** (alias: `file.fileSize`): Lossless binary file I/O preserving all zero bytes.

See [tests/tcp_udp_crypto_test.up](../../tests/tcp_udp_crypto_test.up) and [tests/net_async_doc_test.up](../../tests/net_async_doc_test.up) for executable verification suites.
