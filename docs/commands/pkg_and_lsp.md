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

### Circular Imports

Like C# assemblies, `up` compiles all reachable modules into a single multi-pass compilation unit. Circular imports across 2 or more files (`a.up` importing `b.up` while `b.up` imports `a.up`), mutual class references, mutual function recursion, enums, braced selective imports (`import { A, B } from mod`), and cross-file class inheritance are resolved independent of declaration order:

- Module paths are canonicalized before deduplication so relative (`a.up`, `./a.up`), absolute, and subdirectory cycles load each file once.
- Class and method tables are registered before validating field types or flattening inherited layouts, so subclasses share exact field prefix layouts with base classes regardless of module order.
- Only structural **class inheritance cycles** (`class A : B` and `class B : A`, or `class Self : Self`) are rejected at compile time with `E_INHERIT_CYCLE`.

## Package Management (`upkg` / `up pkg`)

`upkg` and `up pkg` are aliases for the same command. External GitHub repositories are mapped to short names inside `upkg.toml` ([TOML](https://toml.io/en/)) so remote URLs stay out of `.up` source files.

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

## Language Server (`up lsp`) and Diagnostics

Both CLI commands (`up check`, `up build`, `up run`, `up test`) and `up lsp` share a unified byte-span diagnostic engine.

CLI diagnostics are written to `stderr` with structured error codes, Unicode-aware `file:line:col` locations, `^~~~` source token underlines, and actionable `help:` suggestions (including [Levenshtein distance](https://en.wikipedia.org/wiki/Levenshtein_distance) closest-name hints for typos and backtick migration hints for removed `f"..."` syntax):

```text
error[E_UNDEFINED_NAME]: undefined variable totla
  --> main.up:3:11
    |
  3 |     print(totla)
    |           ^~~~~
  help: did you mean `total`?
```

`up lsp` starts a stdio [Language Server Protocol](https://microsoft.github.io/language-server-protocol/) server providing:

- Real-time diagnostics with exact [UTF-16](https://en.wikipedia.org/wiki/UTF-16) token ranges (handling multibyte Unicode and surrogate pairs) and per-file URI attribution for errors in imported modules
- Clean document lifecycle management (`textDocument/didClose` removes closed documents from the server cache immediately)
- Hover signatures for variables, functions, classes, methods, and standard library modules
- Dot-completion and keyword/builtin completion
- Inlay type hints for inferred variables
- Go-to-definition

The official VS Code extension (`kennethanceyer.up-lang`, source in [editors/vscode-up](../../editors/vscode-up)) provides [TextMate grammar](https://macromates.com/manual/en/language_grammars) syntax highlighting for `.up`, `.up.d.type`, and `.upx` files wired directly to `up lsp` and `uptrans lsp`. See the [Visual Studio Code Extension Guide](../editors/vscode.md) for Marketplace installation, `.vsix` packaging, configuration, and maintainer publishing steps.
