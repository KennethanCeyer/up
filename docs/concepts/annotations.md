# Annotations and Compile-Time Reflection (`@` and `reflect`)

`up` provides built-in declarative `@` annotations and a compile-time `reflect` ([reflection](https://en.wikipedia.org/wiki/Reflective_programming)) module so frameworks, serialization layers, validators, and HTTP/MVC routers can attach structured metadata to declarations without runtime parsing overhead or macro preprocessing.

## Syntax

Annotations (decorators) start with `@` followed by a `camelCase` identifier (or dotted qualified name where every segment is `camelCase`) and an optional argument list:

```up
@marker
@routeGroup("/api/v1/users")
@apiParam(name = "id", in = "path", type = "string", required = true)
@rateLimit(100, windowSec = 60)
func listUsers() -> nil {
    print("users")
}
```

### Supported Targets

Annotations can be stacked directly above any of the following declarations:

| Target | `kind` | `owner` | `target` | `meta` |
| --- | --- | --- | --- | --- |
| `class`, `interface`, `abstract class` | `"class"` | `""` | Class name | Parent class name (or `""`) |
| `enum` | `"enum"` | `""` | Enum name | `""` |
| Top-level `func` / `side func` | `"func"` | `""` | Function name | Return type |
| Class method (`func` / `side func`) | `"method"` | Class name | Method name | Return type |
| Class field (`name: Type`) | `"field"` | Class name | Field name | Field type |

Docstrings (`## ...`) placed above a stack of annotations automatically remain attached to the underlying declaration when generating API documentation with `up doc`.

### Supported Argument Literals

Positional and named (`key = value`) arguments may be freely combined inside `(...)`:

- **Strings**: `"path"`, `"/users/:id"`
- **Integers**: `200`, `-1`
- **Floats**: `0.5`, `-2.5`
- **Booleans**: `true`, `false`
- **Null**: `nil`
- **Identifiers / dotted names**: `UserDto`, `Status.Ok` (serialized as string names)

Keywords such as `in` or `type` are accepted as named argument keys (for example, `@apiParam(name = "id", in = "path", type = "string")`).

## Compile-Time Introspection (`import reflect`)

At compile time, the `up` compiler collects every `@` annotation across the entry file and all transitively imported modules, serializes them once into an immutable read-only string constant in the binary, and exposes them through the `reflect` standard library module:

- `reflect.annotationCount() -> int`: Returns the total number of annotations compiled into the binary as an immediate compile-time integer constant.
- `reflect.annotationsJson() -> str`: Returns a JSON array describing every compiled annotation, including each invocable function or method's deterministic `callableId`.
- `reflect.callableId(key: str) -> int`: Resolves the 1 based dispatch ID for an annotated 1 argument function (`"health"`) or 0 argument constructible class method (`"UserController.getUser"`), or `0` if absent.
- `reflect.invokeId(id: int, arg: T) -> bool`: Dispatches directly to the annotated function or class method identified by `id` using an O(1) LLVM `switch` [jump table](https://en.wikipedia.org/wiki/Branch_table), instantiating the enclosing class automatically when invoking a method.
- `reflect.invoke(key: str, arg: T) -> bool`: Invokes the annotated function or class method named `key` with `arg` and returns `true` when matched.

### Compile-Time Type Metadata (`v0.4.0`)

`v0.4.0` expands `reflect` with zero-cost compile-time type introspection (also supported inside generic functions):

- `reflect.typeName<T>() -> str` and `reflect.typeKind<T>() -> str` (`"class"`, `"interface"`, `"abstract_class"`, `"enum"`, `"union"`, `"primitive"`, `"simd"`, `"list"`, `"map"`, `"set"`, `"tuple"`, `"record"`)
- `reflect.sizeOf<T>() -> int` and `reflect.fieldCount<T>() -> int`
- `reflect.fields<T>() -> List<str>`, `reflect.fieldType<T>(name) -> str`, `reflect.hasField<T>(name) -> bool`
- `reflect.methods<T>() -> List<str>`, `reflect.hasMethod<T>(name) -> bool`
- `reflect.enumVariants<E>() -> List<str>`
- `reflect.implements<T, I>() -> bool` (checks interface and built-in constraint conformance at compile time)
- `reflect.typeInfoJson<T>() -> str` and `reflect.allTypesJson() -> str`

```up
import reflect

interface Named {
    func name() -> str
}

class Account : Named {
    id: int
    email: str

    func init(id: int, email: str) {
        this.id = id
        this.email = email
    }

    func name() -> str => this.email
}

func main() {
    print(reflect.typeName<Account>(), reflect.fieldCount<Account>(), reflect.implements<Account, Named>())
    print(reflect.fieldType<Account>("email"), reflect.hasMethod<Account>("name"))
}
```

### JSON Schema

Each entry in `reflect.annotationsJson()` has the following shape:

```json
{
  "name": "apiParam",
  "kind": "method",
  "owner": "UserController",
  "target": "getUser",
  "meta": "Response",
  "file": "src/controllers/user_controller.up",
  "line": 18,
  "args": [],
  "named": {
    "name": "id",
    "in": "path",
    "type": "string",
    "required": true
  }
}
```

## Declarative MVC Controller and Schema DTO Example

Combine `@schemaField` and `@routeGroup` annotations with `reflect` to inspect DTO schemas and route handlers at runtime without manual registration tables:

```up
import reflect
import json

class UserDto {
    @schemaField(type = "string", required = true, example = "42")
    id: str

    @schemaField(type = "string", required = true, example = "Ada Lovelace")
    name: str
}

@routeGroup("/api/v1/users")
@apiTag("users", description = "User management endpoints")
class UserController {
    @get("/:id")
    @apiSummary("Fetch a user by ID")
    @apiParam(name = "id", in = "path", type = "string", required = true)
    @apiResponse(status = 200, schema = "UserDto", description = "User found")
    func getUser(id: str) -> str {
        return "{\"id\":\"" + id + "\"}"
    }
}

func main() {
    print("Compiled annotations: " + str(reflect.annotationCount()))
    parsed = json.parse(reflect.annotationsJson())
    print(str(parsed.len()) + " records available for MVC & OpenAPI discovery")
}
```

## Linting Rules

`up lint` validates that decorator/annotation names use `camelCase` (`naming/camel-case`). For dotted decorators such as `@http.get`, every dot-separated segment (`http`, `get`) is checked. See [Naming and Style Conventions](./conventions.md) for the full language convention guide.
