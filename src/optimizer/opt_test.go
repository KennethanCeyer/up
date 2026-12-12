package optimizer

import (
	"testing"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/types"
)

func checkAndOpt(t *testing.T, src string) (*ast.Program, *types.CheckResult, *OptInfo) {
	t.Helper()
	toks, err := lexer.Tokenize(src)
	if err != nil {
		t.Fatalf("lex: %v", err)
	}
	prog, errs := parser.Parse(toks)
	if len(errs) > 0 {
		t.Fatalf("parse: %v", errs)
	}
	res := types.Check(prog)
	if len(res.Diagnostics) > 0 {
		t.Fatalf("typecheck: %v", res.Diagnostics)
	}
	info := Optimize(prog, res)
	return prog, res, info
}

func TestConstantFoldingIntFloatBoolStringAndUnary(t *testing.T) {
	src := `
func main() -> int {
    # Int binary ops + shifts + comparisons + div-by-zero preservation
    a = (1 + 2) + (10 - 4) + (3 * 4) + (20 / 5) + (17 % 5)
    b = (0xF & 0x6) + (0x1 | 0x2) + (0x7 ^ 0x3) + (1 << 4) + (32 >> 2)
    c = -(5) + -(2.5).to_int()
    b1 = (3 == 3) && (3 != 4) && (2 < 3) && (2 <= 2) && (5 > 4) && (5 >= 5)
    b2 = !false || !true

    # Float binary ops + comparisons + unary negation
    f1 = (1.5 + 2.5) + (5.0 - 1.5) + (2.0 * 3.0) + (9.0 / 3.0) + (-1.25)
    fb = (1.0 == 1.0) && (1.0 != 2.0) && (1.0 < 2.0) && (1.0 <= 1.0) && (2.0 > 1.0) && (2.0 >= 2.0)

    # String concatenation folding
    s = "hello" + " " + "up"

    # Algebraic identities
    x = a + 0
    x = 0 + x
    x = x - 0
    x = x * 1
    x = 1 * x
    x = x * 0
    x = 0 * a
    x = a / 1

    # Unfoldable edge cases (div/mod by zero, out-of-range shifts)
    z1 = 0
    if false {
        _ = 10 / 0
        _ = 10 % 0
        _ = 1 << 70
        _ = 1 >> 70
    }
    if b1 && b2 && fb && len(s) > 0 {
        return a + b + c + x + f1.to_int() + z1
    }
    return 0
}
`
	_, _, info := checkAndOpt(t, src)
	if info.Stats.ConstantsFolded < 20 {
		t.Fatalf("expected >=20 folded constants, got %+v", info.Stats)
	}
	if info.Stats.DeadBranchesCut < 1 {
		t.Fatalf("expected >=1 dead branch cut, got %+v", info.Stats)
	}
}

func TestDeadCodeEliminationAndBranchFolding(t *testing.T) {
	src := `
func choose(n: int) -> int {
    if true {
        x = n + 1
        return x
        y = 999
        print(y)
    } else {
        return -1
    }
}

func elseBranch(n: int) -> int {
    if false {
        return 1
    } else if false {
        return 2
    } else {
        while false {
            print("dead")
        }
        return n * 2
    }
}

func main() {
    a = choose(5)
    b = elseBranch(a)
    match b {
        12 => print("ok")
        _ => print("other")
    }
}
`
	_, _, info := checkAndOpt(t, src)
	if info.Stats.DeadBranchesCut < 3 {
		t.Fatalf("expected >=3 dead branches cut, got %+v", info.Stats)
	}
	if info.Stats.DeadStmtsCut < 2 {
		t.Fatalf("expected >=2 dead stmts cut, got %+v", info.Stats)
	}
}

func TestTailCallsAndDirectEscapeAnalysis(t *testing.T) {
	src := `
class Node {
    v: int
    func init(v: int) { this.v = v }
}

func sum_tco(n: int, acc: int) -> int {
    if n <= 0 {
        return acc
    }
    return sum_tco(n - 1, acc + n)
}

func helper(x: int) -> int { return x + 1 }

func gen_tail(x: int) -> int {
    if x > 0 {
        return helper(x)
    }
    match x {
        0 => return helper(10)
        _ => {
            return helper(20)
        }
    }
}

func direct_node(flag: bool) -> Node {
    if flag {
        return Node(1)
    } else if !flag {
        return Node(2)
    } else {
        return Node(3)
    }
}

func non_direct_with_local(flag: bool) -> Node {
    n = Node(5)
    return n
}

func non_direct_with_up() -> Node {
    return Node(down (up helper(1)))
}

func main() {
    a = sum_tco(10, 0)
    b = gen_tail(a)
    n1 = direct_node(true)
    n2 = non_direct_with_local(false)
    n3 = non_direct_with_up()
    print(b, n1.v, n2.v, n3.v)
}
`
	_, _, info := checkAndOpt(t, src)
	if info.Stats.SelfTailCalls < 1 {
		t.Fatalf("expected >=1 self tail call, got %+v", info.Stats)
	}
	if info.Stats.GeneralTailCalls < 1 {
		t.Fatalf("expected >=1 general tail call, got %+v", info.Stats)
	}
	if info.Stats.DirectEscapeFuncs < 1 {
		t.Fatalf("expected >=1 direct escape func, got %+v", info.Stats)
	}
}

func TestOptimizerLoopsAndContainers(t *testing.T) {
	src := `
func work(xs: [int]) -> int {
    total = 0
    for i in range(0, 5, 1 + 0) {
        if i == 2 { continue }
        total += i
    }
    for v in xs {
        total += v
    }
    m = {"a": 1 + 2}
    arr = [1 + 1, 2 * 2]
    t1, t2 = (1 + 2, 3 + 4)
    {
        total += m["a"] + arr[0] + t1 + t2
    }
    return total
}

func makePair() -> (int, int) { return (1 + 2, 3 + 4) }

func directChecks(xs: [int], idx: int) -> [int] {
    if idx > 0 {
        return xs
    }
    return [xs[0], idx]
}

side func gen() -> int {
    down (1 + 2)
    return 3 + 4
}

func extraFold(n: int) -> int {
    # Bool short-circuit & unary folding
    a = (true && (n > 0)) || (false && (n < 0))
    b = (false || (n > 0)) && (true || (n < 0))
    c = (n + 0) + (0 + n) + (n - 0) + (n * 1) + (1 * n) + (n * 0) + (0 * n) + (n / 1)
    d = -(1.5)
    e = -(10)
    f = ~0
    s = "ab" == "ab"
    s2 = "ab" != "cd"
    if a && b && s && s2 {
        return c + d.to_int() + e + f
    }
    return 0
}

func main() {
    a, b = makePair()
    s = side gen()
    v = down s
    print(work([1, 2]), a, b, len(directChecks([10, 20], 1)), v, extraFold(3))
}
`
	_, _, info := checkAndOpt(t, src)
	if info.Stats.ConstantsFolded < 5 {
		t.Fatalf("expected >=5 constants folded in loops/containers, got %+v", info.Stats)
	}
}

func TestOptimizerTryCatchWhileAndForbiddenSideEffects(t *testing.T) {
	src := `
class Box {
    v: int
    func init(v: int) { this.v = v }
}

func compute(x: int) -> int {
    r = 0
    while (1 == 1) {
        r += x
        break
    }
    try {
        r += 2 + 3
    } catch e {
        r += 1
    } finally {
        r += 0
    }
    if x > 0 {
        return r
    } else if x == 0 {
        return 1 + 1
    }
    return -r
}

side func sgen() -> int {
    down 1
    return 2
}

func makeBoxWithSide(flag: bool) -> Box {
    if flag {
        s = side sgen()
        return Box(down s)
    }
    return Box(1)
}

func main() {
    b = makeBoxWithSide(false)
    print(compute(3), b.v)
}
`
	_, _, info := checkAndOpt(t, src)
	if info.Stats.ConstantsFolded < 2 {
		t.Fatalf("expected constants folded, got %+v", info.Stats)
	}
}
