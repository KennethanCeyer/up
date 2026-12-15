# Changelog

All notable changes to the `up-lang` Visual Studio Code extension are documented in this file.

## 0.2.0

- Added Visual Studio Code Marketplace packaging metadata, 256x256 PNG icon, `LICENSE`, `.vscodeignore`, and extension documentation.
- Renamed extension display title to `up (.up, .upx)` and introduced `uptrans.serverPath` (default `uptrans`, keeping `upx.serverPath` as a deprecated alias) to avoid confusion with the standalone `upx` VM/JIT runtime.
- Added tilde (`~`) expansion and Windows install-directory resolution (`%LOCALAPPDATA%\up\bin`, `%ProgramFiles%\up\bin`, `%USERPROFILE%\.local\bin`) for language server binaries.
- Added workspace `rootUri` initialization, `up Language Server` OutputChannel logging, diagnostic severity mapping, and snippet completion (`insertText` / `SnippetString`) support.
- Replaced unconditional 400 ms restart loops with exponential backoff, crash limits, and a one-time notification when `up` or `uptrans` is not installed.
- Added the `up: Restart Language Server` (`up.restartLsp`) command and live settings reload on configuration changes.
- Updated `.up` and `.upx` TextMate grammars for strict PascalCase container types (`List`, `Map`, `Array`, `Bytes`, `UpFlow`, `Side`), dotted annotations (`@c.extern`, `@c.struct`, `@wasm.export`), braced selective imports, and `Ptr` / `CMem` / `UdpSocket` system types.

## 0.1.0

- Initial release with `.up` and `.upx` TextMate grammars, language configurations, and built-in stdio JSON-RPC LSP client for diagnostics, hover, inlay hints, completion, and go-to-definition.
