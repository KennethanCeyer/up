# Packages (`upkg`) and Editor Support (`up lsp`)

## Modules Without Namespaces & Strict Explicit Imports

File paths define modules directly. You do not write `namespace` or `package` declarations at the top of `.up` files. Every file has an isolated import scope so every symbol's origin is explicit and demand-driven LLVM IR tree-shaking compiles only reachable declarations:

```up
import math                                      # qualified namespace only: math.sin(x)
import file as f                                 # aliased namespace only: f.readAll(p)
import open from file                            # explicit selective stdlib symbol
import { area as rectArea, Circle } from sub.geometry
from sub.geometry import { perimeter }           # `from ... import ...` form
import up.ml as ml                               # qualified package namespace: ml.Linear(...)
```

- **No implicit leaks:** `import mod` and `import mod as alias` bind only the namespace (`mod.sym` / `alias.sym`) and never dump symbols into unqualified scope. Using an unimported symbol or standard library module is rejected at compile time (`E_UNIMPORTED_SYMBOL`, `E_UNIMPORTED_MODULE`).
- **Private symbols:** Top-level declarations prefixed with `_` are private to their defining file (`E_PRIVATE_SYMBOL`).
- **Barrel `mod.up` manifests:** A package entry file named `mod.up` re-exports public symbols from submodules in its own directory subtree; regular `.up` files never transitively re-export their private imports.
- **Demand-driven tree-shaking:** `up` prunes unreachable user functions, classes, and runtime intrinsics before LLVM IR emission.

Standard library packages are lowercase (`file`, `path`, `math`, `strings`, `os`, `io`, `time`, `date`, `net`, `tcp`, `udp`, `http`, `json`, `jsonl`, `csv`, `toml`, `yaml`, `xlsx`, `ini`, `xml`, `msgpack`, `cbor`, `encoding`, `compress`, `regex`, `crypto`, `random`, `bytes`, `asyncio`, `cancel`, `atomic`, `lock`, `pipe`, `signal`, `dynlib`, `term`, `log`, `errors`, `reflect`, `mock`, `c`, `accel`).

### Circular Imports

Like C# assemblies, `up` compiles all reachable modules into a single multi-pass compilation unit. Circular imports across 2 or more files (`a.up` importing `b.up` while `b.up` imports `a.up`), mutual class references, mutual function recursion, enums, braced selective imports (`import { A, B } from mod`), and cross-file class inheritance are resolved independent of declaration order:

- Module paths are canonicalized before deduplication so relative (`a.up`, `./a.up`), absolute, and subdirectory cycles load each file once.
- Class and method tables are registered before validating field types or flattening inherited layouts, so subclasses share exact field prefix layouts with base classes regardless of module order.
- Only structural **class inheritance cycles** (`class A : B` and `class B : A`, or `class Self : Self`) are rejected at compile time with `E_INHERIT_CYCLE`.

## Package Management (`upkg` / `up pkg`)

`upkg` and `up pkg` are aliases for the same command. External GitHub repositories are mapped to short names inside `upkg.toml` ([TOML](https://toml.io/en/)) so remote URLs stay out of `.up` source files.

```bash
upkg init myapp
upkg search ml
upkg add httpkit github.com/acme/httpkit@^1.2.0
upkg add --dev testkit github.com/acme/testkit
upkg list
upkg install
upkg install --frozen      # CI verification without modifying up.lock
upkg install --offline     # resolve from up.lock and $UP_PKG_DIR cache only
upkg install --profile     # print phase timing and deduplication telemetry
upkg tree                  # inspect dependency graph, (*) deduped and [isolated] nodes
upkg check                 # verify up.lock matches upkg.toml offline
upkg remove testkit
```

Example `upkg.toml`:

```toml
[package]
name = "myapp"
version = "0.1.0"

[dependencies]
httpkit = "github.com/acme/httpkit@^1.2.0"

[dev]
testkit = "github.com/acme/testkit"
```

### Dependency Resolution, Deduplication, and Nested Version Isolation

`up pkg install` resolves the full transitive dependency graph into Lockfile v2 (`up.lock`) with cached repositories stored under `$UP_PKG_DIR` (default `~/.up/pkg`):

- **Transitive `[dev]` isolation**: Root `[dependencies]` and `[dev]` are installed, while `[dev]` entries inside transitive packages are skipped.
- **Same-version and canonical deduplication**: Diamond dependencies pointing to the same canonical repository and version, normalized URL or path aliases, or identical git commit SHAs collapse to a single cached checkout, lockfile entry, and compiled module.
- **SemVer 2.0 range unification**: Supports `^`, `~`, `>=`, `<=`, `>`, `<`, `=`, `*`, `.x`, compound ranges (`>=1.0.0,<2.0.0`), and strict pre-1.0 caret rules (`^0.2.0` excludes `0.3.0`). Compatible constraints across diamond branches and tree depths intersect onto a single shared version.
- **Nested multi-version coexistence**: When incompatible versions of the same package (such as `common@v1.0.0` and `common@v2.0.0`) or same-name packages from different repositories coexist, `up.lock` records explicit parent-to-child edges. `loader.up` resolves imports relative to the owning package so root dependencies never shadow nested requirements, and colliding top-level symbols are isolated per package instance so all versions compile and run together in one binary.
- **Circular package dependencies**: Package-level cycles (`A -> B -> A`) terminate during resolution and compile under the multi-pass loader.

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

`up lsp` starts a stdio [Language Server Protocol](https://microsoft.github.io/language-server-protocol/) (LSP 3.17) server with strict `Content-Length` + CRLF (`\r\n\r\n`) framing, providing:

- Real-time diagnostics with exact [UTF-16](https://en.wikipedia.org/wiki/UTF-16) token ranges (handling multibyte Unicode and surrogate pairs) and per-file URI attribution for errors in imported modules
- Clean document lifecycle management (`textDocument/didClose` removes closed documents from the server cache immediately)
- Hover signatures for variables, functions, classes, methods, and standard library modules (`textDocument/hover`)
- Dot-completion and keyword/builtin completion (`textDocument/completion`)
- Inlay type hints (`textDocument/inlayHint`) and go-to-definition (`textDocument/definition`)
- Hierarchical document outline symbols (`textDocument/documentSymbol`) covering constants, enums and members, interfaces, classes with fields/constructors/methods, and top-level functions
- Idempotent document formatting (`textDocument/formatting`) honoring `tabSize` and `insertSpaces` while preserving comments and multi-line triple-quoted strings
- Lexer-backed symbol renaming (`textDocument/rename`) with scope isolation for function/method locals and multi-document updates for top-level declarations
- Full semantic token highlighting (`textDocument/semanticTokens/full`) with delta-encoded LSP 3.17 token types and modifiers
- Workspace-wide symbol search (`workspace/symbol`) across both open editor buffers and `.up` source files under the initialized workspace root

The official VS Code extension (`kennethceyer.up-lang`, source in [editors/vscode-up](../../editors/vscode-up)) provides [TextMate grammar](https://macromates.com/manual/en/language_grammars) syntax highlighting for `.up`, `.up.d.type`, and `.upx` files wired directly to `up lsp` and `uptrans lsp`. See the [Visual Studio Code Extension Guide](../editors/vscode.md) for Marketplace installation, `.vsix` packaging, configuration, and maintainer publishing steps.
