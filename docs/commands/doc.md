# Documentation Generator (`up doc`)

`up doc` parses structured docstrings from `.up` source files, generates Markdown or JSON API reference documentation, and enforces documentation coverage gates.

## Docstring Specification

`up` recognizes 3 docstring forms that coexist cleanly with ordinary `#` line comments and `/* ... */` block comments:

1. **Module-level docstrings (`##!` or `/**! ... */`)**: Placed at the top of a file before declarations to document the module's purpose and architecture.
2. **Line docstrings (`## ...`)**: Consecutive `##` lines immediately preceding an `enum`, `class`, method, `func`, `side func`, or type receiver extension `func T.method`.
3. **Block docstrings (`/** ... */`)**: Multi-line block doc comments immediately preceding a declaration. Optional leading `* ` prefixes on interior lines are stripped automatically.

### Structured Tags

Inside any docstring, the following tags are parsed into structured reference sections:

| Tag | Meaning |
| --- | --- |
| `@param <name> <description>` | Documents a function or method parameter |
| `@returns <description>` | Documents the return value (`@return` is also accepted) |
| `@throws <description>` | Documents a thrown error condition |
| `@example` | Starts a runnable `up` code example block |
| `@since <version>` | Records the version introducing the symbol |
| `@deprecated <reason>` | Marks a symbol as deprecated with migration guidance |

### Example

Place module-level `##!` comments at the top of the file and attach `##` blocks directly above exported functions or classes:

```up
##! HTTP routing and parameter extraction primitives.

## Matches an incoming request path against a registered pattern.
## @param pattern Route pattern such as `/users/:id`.
## @param path Incoming request path.
## @returns `true` when every static and dynamic segment matches.
## @example
## ok = matchRoute("/users/:id", "/users/42")
func matchRoute(pattern: str, path: str) -> bool {
    return len(pattern) > 0 && len(path) > 0
}
```

## CLI Usage

Inspect docstring coverage, generate multi-file or single-file API references, or fail CI when public coverage falls below a threshold:

```bash
# Inspect docstring coverage in console with per-module bars and missing symbols
up doc src/ --coverage

# Enforce a 100% documentation coverage quality gate in CI
up doc src/ --check --min-coverage 100

# Export docstring coverage reports as Markdown, JSON, or standalone HTML
up doc src/ --cov-md DOC_COVERAGE.md --cov-json doc_cov.json --cov-html doc_cov.html

# Generate per-module Markdown or HTML reference files plus index
up doc src/ -o docs/api
up doc src/ -o docs/api-html --format html

# Generate a single combined Markdown, HTML, or JSON reference file
up doc src/ --single docs/REFERENCE.md
up doc src/ --format html --single docs/reference.html
up doc src/ --format json --single docs/api.json

# Serve interactive API Reference (/) and Docstring Coverage Dashboard (/coverage) locally
up doc src/ --serve --port 4174
```

Internal symbols whose names begin with `_` (excluding receiver extensions) and the `main` entry point are omitted from public coverage totals. When `--check` or `--min-coverage` fails, `up doc` prints each undocumented symbol with `file:line` and exits with status `1`. Pass `--no-color` (or set `NO_COLOR=1`) to disable ANSI terminal colors.
