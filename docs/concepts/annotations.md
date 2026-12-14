# Annotations and Compile-Time Reflection (`@` and `reflect`)

`up` provides first-class declarative `@` annotations and a zero-overhead compile-time `reflect` module so frameworks, serialization layers, validators, and HTTP/MVC routers can attach structured metadata to declarations without runtime parsing overhead or macro preprocessing.

## Syntax

Annotations start with `@` followed by a PascalCase identifier (or dotted qualified name) and an optional argument list:

```up
@Marker
@Controller("/api/v1/users")
@ApiParam(name = "id", in = "path", type = "string", required = true)
@RateLimit(100, windowSec = 60)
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

Keywords such as `in` or `type` are accepted as named argument keys (for example, `@ApiParam(name = "id", in = "path", type = "string")`).

## Compile-Time Introspection (`import reflect`)

At compile time, the `up` compiler collects every `@` annotation across the entry file and all transitively imported modules, serializes them once into an immutable read-only string constant in the binary, and exposes them through the `reflect` standard library module:

- `reflect.annotationCount() -> int`: Returns the total number of annotations compiled into the binary as an immediate compile-time integer constant.
- `reflect.annotationsJson() -> str`: Returns a JSON array describing every compiled annotation, including each invocable function or method's deterministic `callableId`.
- `reflect.callableId(key: str) -> int`: Resolves the 1-based dispatch ID for an annotated 1-argument function (`"health"`) or 0-arg constructible class method (`"UserController.getUser"`), or `0` if absent.
- `reflect.invokeId(id: int, arg: T) -> bool`: Dispatches directly to the annotated function or class method identified by `id` using an O(1) LLVM `switch` jump table, instantiating the enclosing class automatically when invoking a method.
- `reflect.invoke(key: str, arg: T) -> bool`: Invokes the annotated function or class method named `key` with `arg` and returns `true` when matched.

### JSON Schema

Each entry in `reflect.annotationsJson()` has the following shape:

```json
{
  "name": "ApiParam",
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

## Example: Declarative MVC Controller and Schema DTO

```up
import reflect
import json

class UserDto {
    @SchemaField(type = "string", required = true, example = "42")
    id: str

    @SchemaField(type = "string", required = true, example = "Ada Lovelace")
    name: str
}

@Controller("/api/v1/users")
@ApiTag("users", description = "User management endpoints")
class UserController {
    @Get("/:id")
    @ApiSummary("Fetch a user by ID")
    @ApiParam(name = "id", in = "path", type = "string", required = true)
    @ApiResponse(status = 200, schema = "UserDto", description = "User found")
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

`up lint` validates that annotation names use PascalCase (`naming/pascal-case`). For dotted annotations such as `@http.Get`, the final segment (`Get`) is checked.
