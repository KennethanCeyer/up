package parser

import (
	"testing"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/lexer"
)

func TestParsePrecedenceAndConstructs(t *testing.T) {
	src := `
class Pair {
	a: int = 1
	b = 2
	func sum() {
		return this.a + this.b * 3
	}
}

func main() {
	x = 1 + 2 * 3 == 7 && !false
	for i in range(0, 10, 2) {
		if i == 4 {
			continue
		} else {
			break
		}
	}
	scope {
		p = Pair()
		print(p.sum())
	}
}
`
	toks, err := lexer.Tokenize(src)
	if err != nil {
		t.Fatalf("lexer error: %v", err)
	}
	prog, errs := Parse(toks)
	if len(errs) > 0 {
		t.Fatalf("unexpected parse errors: %v", errs)
	}
	if len(prog.Classes) != 1 || prog.Classes[0].Name != "Pair" {
		t.Fatalf("expected 1 class Pair, got %d", len(prog.Classes))
	}
	if len(prog.Functions) != 1 || prog.Functions[0].Name != "main" {
		t.Fatalf("expected 1 func main, got %d", len(prog.Functions))
	}
	ret := prog.Classes[0].Methods[0].Body.Stmts[0].(*ast.ReturnStmt)
	if got := ret.Value.String(); got != "(this.a + (this.b * 3))" {
		t.Errorf("precedence mismatch: got %q, want %q", got, "(this.a + (this.b * 3))")
	}
}

func TestParseAdvancedLanguageConstructs(t *testing.T) {
	src := `
import math
import file as f
import open from file
import { sin, cos as c } from math

type Num = int | float
type Both = A & B
type Small = Pick<User, "name" | "age">
type Public = Omit<User, "secret">

interface Printable {
    func show() -> str
}

interface Detailed : Printable {
    func detail(x: int) -> str
}

abstract class Base : Printable {
    pub x: int = 1
    priv y: int = 2
    prot z: int = 3
    abstract func run() -> int
    virtual func label() -> str => "base"
    get val() -> int => this.x
    set val(v: int) => this.x = v
}

class Child<T> : Base, Detailed where T: Numeric + Comparable {
    item: T
    override func run() -> int => 42
    func show() -> str => "child"
    func detail(x: int) -> str => "d"
}

@trace
@retry(3)
func variadic(nums: ...int) -> int => len(nums)

side func counter(n: int) -> int {
    for i in range(n) { down i }
    return n
}

func main() {
    atomic cnt = 0
    watch temp = 20
    a, b = (1, 2)
    [h, ...rest] = [1, 2, 3]
    { k, m: renamed } = {"k": 1, "m": 2}
    p1 = <>
    p2 = <4>
    p3 = <10, 20>
    q = from x in [1, 2, 3] where x > 1 orderby x desc skip 0 take 2 select x * 2
    s = ` + "`a={a=} {h|trim|upper}`" + `
    s2 = ` + "`raw={b=:.2f} {k|default(\"0\")}`" + `
    assert a == 1, "ok"
    no DivideByZeroError
    no DivideByZeroError, a != 0, "nonzero"
    no (DivideByZeroError, ThrowError), "safe"
    no DivideByZeroError | ThrowError
    out print("done")
    out { pass }
    with open("a") as f1, f2 => pass
    with open("b") as [x1, ...xr] { pass }
    with open("c") as { _, fd } { pass }
    try => throw Error(1, "e")
    catch {
        404 => pass
        "bad" => pass
        _ => pass
    } finally => pass
    match a {
        1..5 if a > 0 => pass
        v: int => pass
        _ => pass
    }
    fn1 = (x: int) => x + 1
    fn2 = x => x * 2
    fn3 = { it + 1 }
    if a == 1 => pass
    else if a == 2 => pass
    else => pass
    while false => break
    for v in [1, 2] => continue
    for i, v in [1, 2] { pass }
    lbl: while false { break lbl }
    fr = freeze(a)
    isI = a is int
    u = up variadic(1, 2)
    _ = down u
    sd = side counter(3)
    _ = down sd
}
`
	toks, err := lexer.Tokenize(src)
	if err != nil {
		t.Fatalf("lexer error: %v", err)
	}
	prog, errs := Parse(toks)
	if len(errs) > 0 {
		t.Fatalf("unexpected parse errors: %v", errs)
	}
	if len(prog.Imports) != 4 || len(prog.TypeDecls) != 4 || len(prog.Interfaces) != 2 || len(prog.Classes) != 2 {
		t.Fatalf("unexpected top-level counts: imports=%d types=%d ifaces=%d classes=%d",
			len(prog.Imports), len(prog.TypeDecls), len(prog.Interfaces), len(prog.Classes))
	}
}

func TestParseErrorRecovery(t *testing.T) {
	badInputs := []string{
		`func (`,
		`class {`,
		`interface {`,
		`type = int`,
		`func f() { if { } }`,
		`func f() { for 123 in range(5) { } }`,
		`func f() { for i in range() { } }`,
		`func f() { match x { 1 } }`,
		`func f() { x = (1 + ) }`,
		`func f() { with { } }`,
		`import`,
		`func f() { from 123 in xs select x }`,
		`func f() { assert }`,
		`func f() { no }`,
	}
	for _, src := range badInputs {
		toks, err := lexer.Tokenize(src)
		if err != nil {
			continue
		}
		_, errs := Parse(toks)
		if len(errs) == 0 {
			t.Errorf("expected parse error for %q, got none", src)
		}
	}
}

func TestParseNestedGenericsConstDestructureAndEdgeForms(t *testing.T) {
	src := `
import "github.com/acme/lib" as acme

class Box<T> {
    val: T
}

interface A { func fa() -> int }
interface B : A { func fb(x: int, y: str) -> bool }

func nested(b: Box<Box<int>>, m: Map<str, [int]>) -> (int, bool) {
    const x: int = 1
    const a, c = (1, 2)
    const [h, ...t] = [1, 2, 3]
    const { k } = {"k": 1}
    u = { _, ok: ? } from b
    with open("a") as f1, f2 {
        pass
    }
    with open("b") as (p1, p2) {
        pass
    }
    return (x + a + c + h + k + len(t), true)
}
`
	toks, err := lexer.Tokenize(src)
	if err != nil {
		t.Fatalf("lex: %v", err)
	}
	prog, errs := Parse(toks)
	if len(errs) > 0 {
		t.Fatalf("parse errors: %v", errs)
	}
	if len(prog.Functions) != 1 || len(prog.Interfaces) != 2 {
		t.Fatalf("unexpected decl counts")
	}
}
