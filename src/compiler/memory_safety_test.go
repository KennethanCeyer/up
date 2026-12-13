package compiler_test

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/compiler"
)

func TestMemorySafetyZeroLeakAllPaths(t *testing.T) {
	// 1. Block scopes, loop iteration release (constant memory across 2000 iterations),
	//    exception unwinding in try/catch, early return, break/continue, out cleanup,
	//    and concurrent up/down flows must all leave mem_live() == 0.
	src := `
class Res {
    id: int
    data: [int]
    func init(id: int) {
        this.id = id
        this.data = list_fill(32, id)
    }
}

func make_and_throw(flag: bool) -> int {
    a = Res(1)
    b = {"k": 10, "v": 20}
    if flag {
        throw Error(500, "boom")
    }
    return a.id + b["k"]
}

func early_ret(n: int) -> int {
    r = Res(n)
    if n > 0 {
        return r.id * 2
    }
    return 0
}

func worker(x: int) -> int {
    r = Res(x)
    return r.data.sum()
}

func main() {
    # A. Nested block scoping & immediate deterministic release
    {
        r1 = Res(10)
        {
            r2 = Res(20)
            xs = [1, 2, 3, 4]
            _ = r2.id + len(xs)
        }
        _ = r1.id
    }
    live_after_blocks = mem_live()

    # B. Loop iteration scope stress: 1000 iterations must NOT accumulate leaks
    acc = 0
    for i in range(1000) {
        tmp = Res(i)
        acc += tmp.id
        if i == 500 {
            continue
        }
    }
    live_after_loop = mem_live()

    # C. Exception unwinding (bad path) must release objects allocated inside try
    caught_msg = ""
    try {
        _ = make_and_throw(true)
    } catch e {
        caught_msg = e.message()
    }
    live_after_throw = mem_live()

    # D. Early return & explicit drop
    er = early_ret(7)
    live_after_ret = mem_live()

    # E. Concurrent up/down flow allocations
    f1 = up worker(2)
    f2 = up worker(3)
    s1, s2 = (f1, f2).down_all()
    live_after_flows = mem_live()

    # F. Explicit drop of single handle
    {
        manual = Res(99)
        alive_before = is_alive(manual)
        drop(manual)
        alive_after = is_alive(manual)
        print("manual:", alive_before, alive_after)
    }
    live_final = mem_live()

    print("live:", live_after_blocks, live_after_loop, live_after_throw, live_after_ret, live_after_flows, live_final)
    print("vals:", acc, caught_msg, er, s1, s2)
}
`
	res, err := compiler.RunSource(src, "2")
	if err != nil {
		t.Fatalf("memory safety test failed: %v", err)
	}
	wantManual := "manual: true false\n"
	wantLive := "live: 0 0 0 0 0 0\n"
	wantVals := "vals: 499500 boom 14 64 96\n"
	if !strings.Contains(res.Stdout, wantManual) || !strings.Contains(res.Stdout, wantLive) || !strings.Contains(res.Stdout, wantVals) {
		t.Fatalf("unexpected memory safety output:\ngot:\n%s\nwant substrings:\n%s%s%s", res.Stdout, wantManual, wantLive, wantVals)
	}
}

func TestMemorySafetyBadPathsTrapAtRuntime(t *testing.T) {
	badCases := []struct {
		name        string
		src         string
		wantErrPart string
	}{
		{
			name: "use after drop traps safely",
			src: `
class Box {
    v: int
    func init(v: int) { this.v = v }
}
func releaseBox(x: Box) { drop(x) }
func main() {
    b = Box(42)
    releaseBox(b)
    print(b.v)
}
`,
			wantErrPart: "use-after-free",
		},
		{
			name: "list index out of bounds traps",
			src: `
func main() {
    xs = [10, 20, 30]
    print(xs[9])
}
`,
			wantErrPart: "bounds",
		},
		{
			name: "list negative index out of bounds traps",
			src: `
func main() {
    xs = [10, 20]
    print(xs[-1])
}
`,
			wantErrPart: "bounds",
		},
		{
			name: "integer division by zero traps",
			src: `
func main() {
    a = 100
    b = 0
    print(a / b)
}
`,
			wantErrPart: "division by zero",
		},
		{
			name: "integer modulo by zero traps",
			src: `
func main() {
    a = 100
    b = 0
    print(a % b)
}
`,
			wantErrPart: "zero",
		},
		{
			name: "assert failure traps with custom message",
			src: `
func main() {
    x = 3
    assert x == 5, "expected five"
}
`,
			wantErrPart: "expected five",
		},
		{
			name: "uncaught throw traps with error message",
			src: `
func main() {
    throw Error(403, "access denied")
}
`,
			wantErrPart: "access denied",
		},
		{
			name: "nil optional dereference traps",
			src: `
class Node {
    v: int
    func init(v: int) { this.v = v }
}
func main() {
    n: Node? = nil
    print(n.v)
}
`,
			wantErrPart: "nil",
		},
	}

	for _, tc := range badCases {
		t.Run(tc.name, func(t *testing.T) {
			res, err := compiler.RunSource(tc.src, "0")
			if err != nil {
				t.Fatalf("unexpected compile failure: %v", err)
			}
			if res.ExitCode == 0 {
				t.Fatalf("expected non-zero runtime trap containing %q, but exited 0 with stdout=%q stderr=%q",
					tc.wantErrPart, res.Stdout, res.Stderr)
			}
			if !strings.Contains(strings.ToLower(res.Stderr), strings.ToLower(tc.wantErrPart)) {
				t.Fatalf("runtime stderr did not mention %q; exit=%d got: %q", tc.wantErrPart, res.ExitCode, res.Stderr)
			}
		})
	}
}

func TestLoaderFullASTRewriteCoverage(t *testing.T) {
	// Exercises multi-file loader rewriting across virtually all AST statement and expression kinds.
	dir := t.TempDir()
	modCode := `
class Item {
    val: int
    func init(v: int) { this.val = v }
    func get() -> int => this.val
}

side func mod_gen(n: int) -> int {
    down n
    return n + 1
}

func mod_work(n: int) -> int {
    a, b = (n, n + 1)
    [h, ...rest] = [1, 2, 3]
    m = {"k": a + b + h + len(rest)}
    { k } = m
    out_v = k
    for x in [1, 2] {
        out_v += x
    }
    match n {
        1 => out_v += 10
        _ => out_v += 20
    }
    try {
        assert out_v > 0, "positive"
        if n < 0 {
            throw Error(1, "neg")
        }
    } catch e {
        out_v = -1
    } finally {
        out_v += 0
    }
    it = Item(out_v)
    fr = freeze(it.get())
    f = up mod_helper(fr)
    r = down f
    s = side mod_gen(5)
    sv = down s
    q = from z in [1, 2, 3] where z > 1 orderby z desc select z * 2
    lam = (x: int) => x + 1
    msg = ` + "`r={r} q={q[0]}`" + `
    {
        out { out_v += 0 }
        out_v += lam(0)
    }
    if len(msg) > 0 && (r is int) {
        return r + sv + q[0]
    }
    return 0
}

func mod_helper(v: int) -> int => v + 1
`
	if err := os.WriteFile(filepath.Join(dir, "richmod.up"), []byte(modCode), 0644); err != nil {
		t.Fatal(err)
	}
	mainCode := `
import richmod
func main() {
    print(richmod.mod_work(1))
}
`
	res, err := compiler.RunSourceWithDir(mainCode, dir, "0")
	if err != nil {
		t.Fatalf("richmod loader test failed: %v", err)
	}
	if strings.TrimSpace(res.Stdout) == "" {
		t.Fatalf("expected non-empty output from richmod")
	}
}

func TestOverwriteNonEmptyStrListNoCrashAndNoLeak(t *testing.T) {
	// Regression test for up_destroy_slot running visit before deinit frees list data.
	src := `
class Holder {
    items: list<str>
    func init() {
        this.items = list<str>()
    }
    func pop_one(xs: list<str>) -> list<str> {
        res = list<str>()
        for i in range(len(xs) - 1) {
            res.push(xs[i])
        }
        return res
    }
    func cycle() {
        this.items.push("alpha")
        this.items.push("beta")
        this.items = this.pop_one(this.items)
        this.items = this.pop_one(this.items)
    }
}

func main() {
    {
        h = Holder()
        for i in range(25) {
            h.cycle()
        }
        print(len(h.items))
    }
    print("live:", mem_live())
}
`
	res, err := compiler.RunSource(src, "0")
	if err != nil {
		t.Fatalf("compile/run failed: %v", err)
	}
	if res.ExitCode != 0 {
		t.Fatalf("expected exit 0, got %d stderr=%q", res.ExitCode, res.Stderr)
	}
	if !strings.Contains(res.Stdout, "live: 0") {
		t.Fatalf("expected zero live objects after scope exit, got:\n%s", res.Stdout)
	}
}

