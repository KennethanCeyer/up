# Testing (`up test`)

`up` supports first-class `test` blocks alongside runtime and leak assertions, executed concurrently by the `up test` runner.

## Writing Tests

Declare tests directly inside `*_test.up` files (or alongside code) with `test "description" { ... }` or single-line `test "description" => ...`:

```up
test "conversion chains" {
    assert_eq((3.14159).to_float(2), "3.14")
    bs = "hello".to_bytes()
    assert_eq(bs.len(), 5)
    assert_eq(bs.to<str>(), "hello")
    assert_no_leak()
}

test "arithmetic" => assert_eq(2 + 2, 4)
```

Built-in test helpers:
- `assert cond, "message"`: fails with the message when `cond` is false.
- `assert_eq(actual, expected)`: fails when values differ.
- `assert_ne(actual, unexpected)`: fails when values are equal.
- `assert_no_leak()`: fails if `mem_live()` is non-zero.

## Running Tests

```bash
up test                                  # discover and run *_test.up under current directory
up test tests/                           # run all tests in a directory
up test math_test.up                     # run a single test file
up test -f "conversion"                  # run only tests matching a substring
up test -j 8                             # set parallel worker count
up test --coverage tests/                # measure native LLVM statement-line coverage
up test --cov-profile cov.out tests/     # write count-mode coverage profile
up test --no-cache tests/                # bypass the content-addressed binary cache
```

`up test` compiles test files in parallel across available CPU cores, reuses content-addressed build artifacts across runs (including imported module hashes), isolates each test in its own scope and exception guard, and checks that no heap allocations leak after each test completes.

When `--coverage` is enabled, the compiler inserts lock-free inline `i64` counters for every instrumented source line across both test files and imported local modules. On completion, `up test` merges hits from all parallel workers into a per-file and total coverage summary while caching instrumented binaries so repeated runs finish in milliseconds.
