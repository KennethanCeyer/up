# Testing (`up test`)

`up` supports built-in `test` blocks alongside runtime and leak assertions, executed concurrently by the `up test` runner.

## Writing Tests

Declare tests directly inside `*_test.up` files (or alongside code) with `test "description" { ... }` or single-line `test "description" => ...`:

```up
test "conversion chains" {
    {
        assertEq((3.14159).toFloat(2), "3.14")
        bs = "hello".toBytes()
        assertEq(bs.len(), 5)
        assertEq(bs.to<str>(), "hello")
    }
    assertNoLeak()
}

test "arithmetic" => assertEq(2 + 2, 4)
```

Built-in test assertions:
- `assert cond, "message"`: fails with the message when `cond` is false.
- `assertTrue(cond)` / `assertFalse(cond)`: boolean assertions.
- `assertEq(actual, expected)` / `assertNe(actual, unexpected)`: equality and inequality assertions.
- `assertGt(a, b)` / `assertGe(a, b)` / `assertLt(a, b)` / `assertLe(a, b)`: ordering assertions.
- `assertNoLeak()`: fails if `memLive()` is non-zero.

For spies, stubs, and `with mock.fn(...) as m` scoped mocking, see [Mocking, Spies & Stubs](../concepts/mocking.md). For the full standard library and built-in index, see [up Reference Documentation](../REFERENCE.md).

## Running Tests

Invoke `up test` on the current repository, specific directories, or single files, and add `--coverage` or `-f` to inspect line hits or focus on a subset of cases:

```bash
up test                                  # discover and run *_test.up under current directory
up test tests/                           # run all tests in a directory
up test math_test.up                     # run a single test file
up test -f "conversion"                  # run only tests matching a substring
up test -j 8                             # set parallel worker count
up test --coverage tests/                # measure native LLVM line coverage with console bars
up test --coverage --cov-uncovered tests/ # include coalesced uncovered line ranges in console
up test --cov-profile cov.out tests/     # write count-mode coverage profile
up test --cov-md COVERAGE.md tests/      # export GitHub-ready Markdown coverage report
up test --cov-json cov.json tests/       # export machine-readable JSON coverage report
up test --cov-lcov cov.lcov tests/       # export LCOV report for IDE and CI tools
up test --cov-html cov.html tests/       # export standalone interactive HTML viewer
up test --cov-serve --cov-port 4173 tests/ # serve interactive coverage UI over local HTTP
up test --no-cache tests/                # bypass the content-addressed binary cache
```

## Coverage Command (`up coverage`)

Use `up coverage` to extract line coverage, format existing `--cov-profile` files into console tables or documentation artifacts, or launch the local interactive Light and Dark HTML web viewer:

```bash
# Run tests with coverage, print console table with uncovered lines, and export Markdown + HTML
up coverage tests/ --uncovered --md COVERAGE.md --html coverage.html

# Inspect an existing profile without re-running tests
up coverage report cov.out --uncovered --min-coverage 95

# Convert an existing profile to Markdown, JSON, LCOV, or standalone HTML
up coverage md cov.out -o COVERAGE.md
up coverage json cov.out -o coverage.json
up coverage lcov cov.out -o coverage.lcov
up coverage html cov.out -o coverage.html

# Serve interactive coverage UI locally (also exposes /api/coverage.json, /coverage.md, /coverage.lcov)
up coverage serve tests/ --port 4173
up coverage serve cov.out --port 4173
```

Pass `--no-color` (or set `NO_COLOR=1`) to disable ANSI terminal highlighting in CI logs.

`up test` compiles test files in parallel across available CPU cores, reuses content-addressed build artifacts across runs (including imported module hashes), isolates each test in its own scope and exception guard, and checks that no heap allocations leak after each test completes.

When `--coverage` is enabled, the compiler inserts lock-free inline `i64` counters for every instrumented source line across both test files and imported local modules. On completion, `up test` merges hits from all parallel workers into a per-file and total coverage summary while caching instrumented binaries so repeated runs finish in milliseconds.
