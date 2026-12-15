# Linter (`up lint`)

`up lint` statically inspects `.up` source files for naming conventions, systems performance patterns, and memory-safety pitfalls without compiling or executing the code.

## Usage

Pass one or more source files or project directories to run all built-in rules statically:

```bash
up lint <file.up | directory...>
```

When passed one or more directories, `up lint` discovers all `.up` files recursively, prints any diagnostics in `file:line: [rule] message` format, and exits with code `0` when clean or `1` when issues are found.

## Built-In Rules

| Rule | What it checks |
| --- | --- |
| `naming/camel-case` | Functions, methods, fields, parameters, variables, and `@` decorators/annotations use `camelCase` (`UPPER_SNAKE_CASE` allowed for constants). See [Naming and Style Conventions](../concepts/conventions.md). |
| `naming/pascal-case` | Classes and `enum` declarations use `PascalCase`. |
| `perf/prefer-read-n` | Flags heap-allocating `slice()` calls inside `for`/`while` loops where zero-copy `readN(offset, n)` applies. |
| `memory/strong-cycle` | Detects mutual strong class-field cycles (`A <-> B`) and notes where `Weak<T>` can break non-owning back-edges. |
| `memory/avoid-manual-drop` | Flags manual `drop()` on non-optional handles; prefer `{ ... }` scopes, container eviction, or `Weak<T>`. |
| `correctness/self-assign` | Flags redundant self-assignments (`x = x`). |
| `style/empty-block` | Flags empty `if`, `while`, or `for` blocks. |
| `style/prefer-multiline-string` | Flags 4 or more consecutive `.append("...\n")` calls on the same buffer where a multi-line string literal (`"""..."""` or ```` ```...``` ````) is clearer. |
