# Interactive REPL

Running `up` with no arguments or `up repl` starts a native [LLVM 18](https://llvm.org/) interactive [REPL](https://en.wikipedia.org/wiki/Read%E2%80%93eval%E2%80%93print_loop) session.

```bash
up
up repl
```

## How the Session Works

On startup, `up` launches a cached persistent host binary (`~/.cache/up/repl/`). Each line or multi-line block you enter compiles into a small shared library (`.so`) and loads directly into the running host process.

- Variables, functions, classes, interfaces, imports, and live heap collections persist across turns without re-running earlier side effects.
- Bare expressions print their value automatically and bind it to `_`.
- Runtime errors are caught per turn so the session stays alive with all prior variables intact.

```text
up> x = 10
up> xs = [1, 2, 3]
up> xs.push(x)
up> xs.sum()
16
up> _ * 2
32
```

## Meta-Commands

| Command | Action |
| --- | --- |
| `:help` | Show available commands |
| `:type <expr>` | Print the statically inferred type of an expression without executing it |
| `:ir <expr>` | Print the generated LLVM 18 IR for an expression or statement |
| `:vars` | List all variables and their types in the current session |
| `:funcs` | List all user-defined functions in the current session |
| `:load <file.up>` | Load declarations from a `.up` file into the session |
| `:reset` | Clear all session bindings and restart the host cleanly |
| `:quit` | Exit the REPL |

## Line Editing and History

In an interactive terminal, the REPL supports command history persisted to `~/.up_history`, arrow-key navigation, `Tab` completion for variables, functions, keywords, and meta-commands, `Ctrl-A` / `Ctrl-E` line jump, `Ctrl-K` / `Ctrl-U` cut, `Ctrl-L` clear screen, and automatic multi-line continuation for unclosed `{`, `(`, or `[`.
