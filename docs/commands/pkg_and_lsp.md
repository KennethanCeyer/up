# Packages (`upkg`) and Editor Support (`up lsp`)

## Modules Without Namespaces

File paths define modules directly. You do not write `namespace` or `package` declarations at the top of `.up` files:

```up
import math
import file as f
import open from file
import { area, Circle } from sub.geometry
```

Standard library packages are lowercase (`file`, `path`, `math`, `strings`, `os`, `io`, `time`, `date`, `net`, `http`, `json`, `regex`, `crypto`, `random`, `shm`, `asyncio`, `dynlib`, `log`, `errors`).

## Package Management (`upkg` / `up pkg`)

`upkg` and `up pkg` are aliases for the same command. External GitHub repositories are mapped to short names inside `upkg.toml` so remote URLs stay out of `.up` source files.

```bash
upkg init myapp
upkg add httpkit github.com/acme/httpkit@v1.0.0
upkg add --dev testkit github.com/acme/testkit
upkg list
upkg install
upkg remove testkit
```

Example `upkg.toml`:

```toml
[package]
name = "myapp"
version = "0.1.0"

[dependencies]
httpkit = "github.com/acme/httpkit@v1.0.0"

[dev]
testkit = "github.com/acme/testkit"
```

Resolved commit hashes are recorded in `up.lock`, and cached packages live under `$UP_PKG_DIR` (default `~/.up/pkg`).

## Language Server (`up lsp`) and VS Code

`up lsp` starts a stdio Language Server Protocol server providing:

- Real-time diagnostics for lexer, parser, and type errors
- Hover signatures for variables, functions, classes, methods, and standard library modules
- Dot-completion and keyword/builtin completion
- Inlay type hints for inferred variables
- Go-to-definition

The VS Code extension source lives in [editors/vscode-up](../../editors/vscode-up) with TextMate syntax highlighting (`syntaxes/up.tmLanguage.json`) wired directly to `up lsp`.
