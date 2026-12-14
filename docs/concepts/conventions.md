# Naming and Style Conventions

`up` follows one consistent naming rule across the language, standard library, and ecosystem packages: **types use `PascalCase`; everything else — including functions, methods, fields, variables, parameters, and `@` decorators — uses `camelCase`**.

`up lint` enforces these naming conventions statically alongside memory-safety and systems-performance rules.

## Identifier Naming Summary

| Construct | Convention | Lint Rule | Examples |
| --- | --- | --- | --- |
| Classes, interfaces, abstract classes | `PascalCase` | `naming/pascal-case` | `HttpServer`, `UserRoutes`, `MiloHealthDto` |
| Enums and enum variants | `PascalCase` | `naming/pascal-case` | `HttpStatus`, `HttpStatus.NotFound` |
| Generic type parameters | `PascalCase` (single uppercase letter or short name) | — | `T`, `K`, `V`, `Item` |
| Functions, methods, and receivers | `camelCase` | `naming/camel-case` | `parseRequest`, `sendFile`, `readN` |
| Variables, loop variables, parameters | `camelCase` | `naming/camel-case` | `clientFd`, `maxRetries`, `idx` |
| Class fields | `camelCase` | `naming/camel-case` | `workerCount`, `openApiPath` |
| Decorators / annotations (`@name`, `@ns.name`) | `camelCase` (every dotted segment) | `naming/camel-case` | `@routeGroup("/api")`, `@get("/:id")`, `@middleware("auth")`, `@http.post("/items")` |
| Constants | `UPPER_SNAKE_CASE` or `camelCase` | `naming/camel-case` | `MAX_HEADER_BYTES`, `defaultPort` |
| Source files and module directories | `snake_case` | — | `http_parser.up`, `static_files.up` |

### Why Decorators Use `camelCase`

In `up`, `@` decorators act like declarative function calls attaching compile-time metadata or hooks to a target declaration. Using `camelCase` keeps decorators aligned with functions, methods, built-ins, and chained expressions while reserving `PascalCase` exclusively for type names:

```up
@apiSchema(description = "User profile payload")
class UserDto {
    @schemaField(type = "string", required = true, example = "42")
    id: str

    @schemaField(type = "string", required = true, example = "Ada")
    name: str
}

@routeGroup("/api/v1", tag = "users")
@middleware("require-auth")
@rateLimit(120)
class UserRoutes {
    @get("/:id")
    @apiSummary("Fetch user by ID")
    @apiResponse(status = 200, schema = UserDto)
    func getUser(c: Context) -> nil {
        c.json("{\"id\":\"" + c.param("id") + "\"}")
    }
}

@before
func traceRequest(c: Context) -> nil {
    c.setLocal("traced", "1")
}
```

For qualified decorators such as `@http.get("/health")` or `@api.rateLimit(60)`, every dot-separated segment uses `camelCase`.

## Docstrings and API Documentation

Public modules, classes, enums, functions, and methods should include `##` docstrings so `up doc --check --min-coverage 95` passes:

- Place a module summary at the top of each `.up` file with `##! ...`.
- Place `## ...` above decorator stacks; `up doc` automatically attaches the docstring to the underlying declaration.
- Document parameters and return values with `## @param name Description.` and `## @returns Description.`.

See [Doc Generator](../commands/doc.md) for the full docstring specification.

## Performance and Memory Idioms

`up lint` checks common systems-programming patterns in addition to naming:

- **Zero-copy slicing in loops (`perf/prefer-read-n`):** Prefer `buf.readN(offset, n)` over allocating `slice()` inside `for`/`while` loops.
- **Scoped lifetimes over manual drops (`memory/avoid-manual-drop`):** Let lexical `{ ... }` scopes, container eviction, or `Weak<T>` manage cleanup rather than calling `drop()` on non-optional handles.
- **Cycle breaking (`memory/strong-cycle`):** Use `Weak<T>` for non-owning back-edges between mutually referencing classes.
- **String construction (`style/prefer-multiline-string`):** Use triple-quoted (`"""..."""`) or triple-backtick (```` ```...``` ````) multi-line strings instead of four or more consecutive multi-line `.append(...)` calls.
- **Interpolation:** Use backtick template literals (`` `id=${id}` ``) instead of deprecated `f"..."` strings.

See [Linter](../commands/lint.md) and [Annotations & Reflect](./annotations.md) for complete reference details.
