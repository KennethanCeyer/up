# up (.up, .upx) for Visual Studio Code

Official Visual Studio Code language extension for the [up](https://uplang.dev) programming language (`.up`, `.up.d.type`, and `.upx`).

## Features

- **Syntax Highlighting**: TextMate grammars for native `.up` source files, `.up.d.type` declaration files, and `.upx` reactive UI components with JSX markup.
- **Diagnostics**: Live syntax and static type error reporting powered by `up lsp` and `uptrans lsp`.
- **Hover Documentation**: Type signatures and builtin documentation on hover.
- **Go to Definition**: Jump to declarations across `.up` and `.upx` modules.
- **Inlay Type Hints**: Inline inferred types for bindings in `.up` files.
- **Completion**: Dot-triggered member and symbol completion.
- **Automatic Binary Reload**: Restarts the language server when the `up` or `uptrans` binary on disk is updated.

## Prerequisites

Syntax highlighting works immediately after installing this extension. To enable diagnostics, hover documentation, inlay hints, completion, and go-to-definition, install the `up` toolchain so `up` (and optionally `uptrans` for `.upx` projects) is available in `PATH` or configured in settings.

See the installation guide at [uplang.dev/install](https://uplang.dev/install) for Windows MSI, macOS DMG, Linux DEB, and tarball installers.

## Configuration

Configure custom binary paths in VS Code `settings.json` when the toolchain is not on `PATH`:

```json
{
  "up.serverPath": "~/.local/bin/up",
  "uptrans.serverPath": "~/.local/bin/uptrans"
}
```

| Setting | Default | Description |
| --- | --- | --- |
| `up.serverPath` | `up` | Path to the `up` compiler binary (invoked with `lsp`). |
| `uptrans.serverPath` | `uptrans` | Path to the `uptrans` binary for `.upx` and web-module `.up` files (invoked with `lsp`). |

The extension automatically probes common install locations on Linux, macOS (`~/.local/bin`, `/usr/local/bin`, `/usr/bin`), and Windows (`%LOCALAPPDATA%\up\bin`, `%ProgramFiles%\up\bin`, `%USERPROFILE%\.local\bin`).

## Commands

Open the Command Palette (`Ctrl+Shift+P` or `Cmd+Shift+P`) and run:

- `up: Restart Language Server` (`up.restartLsp`): Reloads settings and restarts both the `up` and `uptrans` language servers.

## Documentation and Source

- [Editor Setup and Publishing Guide](https://github.com/KennethanCeyer/up/blob/main/docs/editors/vscode.md)
- [Language Documentation](https://uplang.dev/docs)
- [Source Repository](https://github.com/KennethanCeyer/up)
- [Issue Tracker](https://github.com/KennethanCeyer/up/issues)

## License

Apache-2.0. See [LICENSE](https://github.com/KennethanCeyer/up/blob/main/LICENSE).
