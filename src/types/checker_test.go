package types_test

import (
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/compiler"
)

func TestTypeInferenceAndVerificationSuccess(t *testing.T) {
	src := `
class Box {
	value = 10
	next: Box? = nil

	func get() {
		return this.value
	}
}

func add(a, b) {
	return a + b
}

func work(n: int) -> int {
	return n * 2
}

func main() {
	const k = 5
	x = add(k, 7)
	y = add(1.5, 2.5)
	b = Box()
	v = b.get()
	xs = [1, 2, 3]
	ys = list_fill(4, 0.0)
	t1 = up work(21)
	r = down t1
	drop(b)
	print(x, y, v, len(xs), len(ys), r)
}
`
	_, res, err := compiler.CheckSource(src)
	if err != nil {
		t.Fatalf("expected type check to pass, got error: %v", err)
	}
	if res.Classes["Box"].FieldMap["value"].Type.Name != "int" {
		t.Errorf("expected Box.value inferred as int, got %s", res.Classes["Box"].FieldMap["value"].Type)
	}
	if res.Classes["Box"].Methods["get"].ReturnType.Name != "int" {
		t.Errorf("expected Box.get return inferred as int, got %s", res.Classes["Box"].Methods["get"].ReturnType)
	}
	if _, ok := res.Functions["fn_add__int_int"]; !ok {
		t.Errorf("expected specialized function fn_add__int_int")
	}
	if _, ok := res.Functions["fn_add__float_float"]; !ok {
		t.Errorf("expected specialized function fn_add__float_float")
	}
}

func TestTypeCheckerRejectsInvalidPrograms(t *testing.T) {
	cases := []struct {
		name    string
		src     string
		wantErr string
	}{
		{
			name: "var type mismatch",
			src: `func main() {
				x: int = "hello"
			}`,
			wantErr: "cannot assign value of type str to variable x of type int",
		},
		{
			name: "reassignment type mismatch after inference",
			src: `func main() {
				x = 10
				x = "nope"
			}`,
			wantErr: "type mismatch assigning str to x of type int",
		},
		{
			name: "const mutation",
			src: `func main() {
				const c = 1
				c = 2
			}`,
			wantErr: "cannot assign to constant c",
		},
		{
			name: "non-bool if condition",
			src: `func main() {
				if 123 {
					print(1)
				}
			}`,
			wantErr: "if condition must be bool",
		},
		{
			name: "return type mismatch",
			src: `func f() -> int {
				return "wrong"
			}
			func main() {}`,
			wantErr: "cannot return str from function f expecting int",
		},
		{
			name: "missing return on branch",
			src: `func f(b: bool) -> int {
				if b {
					return 1
				}
			}
			func main() {}`,
			wantErr: "not all control paths return a value",
		},
		{
			name: "nil assigned to non-optional class",
			src: `class A { x = 1 }
			func main() {
				a: A = nil
			}`,
			wantErr: "cannot assign value of type nil to variable a of type A",
		},
		{
			name: "down on primitive outside side",
			src: `func main() {
				x = 10
				down x
			}`,
			wantErr: "'down' expects an upflow or side handle",
		},
		{
			name: "up on primitive",
			src: `func main() {
				x = 10
				up x
			}`,
			wantErr: "'up' expects either a function call to launch a task or a class/list handle to lift",
		},
		{
			name: "break outside loop",
			src: `func main() {
				break
			}`,
			wantErr: "break statement outside of loop",
		},
		{
			name: "this outside method",
			src: `func main() {
				print(this)
			}`,
			wantErr: "'this' can only be used inside a class method or receiver function",
		},
		{
			name: "inferred template bad call",
			src: `func double(x) {
				return x + x
			}
			func main() {
				double(true)
			}`,
			wantErr: "operator '+' cannot be applied to bool and bool",
		},
		{
			name: "list element type mismatch",
			src: `func main() {
				xs = [1, "two"]
			}`,
			wantErr: "list literal element 1 has type str, expected int",
		},
		{
			name: "bitwise on float",
			src: `func main() {
				x = 1.5 & 2.5
			}`,
			wantErr: "operator & requires matching int or byte operands",
		},
		{
			name: "where constraint violation",
			src: `func add_num<T>(a: T, b: T) -> T where T: Numeric {
				return a + b
			}
			func main() {
				add_num("a", "b")
			}`,
			wantErr: "does not satisfy constraint Numeric",
		},
		{
			name: "where class inheritance constraint violation",
			src: `class Animal { name = "a" }
			class Rock { mass = 1 }
			func pet<T>(x: T) where T: Animal {}
			func main() {
				pet(Rock())
			}`,
			wantErr: "does not satisfy constraint Animal",
		},
		{
			name: "inheritance cycle detection",
			src: `class A : B { x = 1 }
			class B : A { y = 2 }
			func main() {}`,
			wantErr: "inheritance cycle detected",
		},
		{
			name: "variadic param must be last",
			src: `func bad(xs: ...int, tail: int) {}
			func main() {}`,
			wantErr: "must be the last parameter",
		},
		{
			name: "super outside subclass",
			src: `class Solo {
				func init() { super() }
			}
			func main() {}`,
			wantErr: "has no base class for super",
		},
		{
			name: "Frozen<int> rejects reassignment",
			src: `func main() {
				x = freeze(10)
				x = 20
			}`,
			wantErr: "cannot reassign frozen variable x of type Frozen<int>",
		},
		{
			name: "Frozen<[int]> rejects list push mutation",
			src: `func main() {
				xs = freeze([1, 2, 3])
				xs.push(4)
			}`,
			wantErr: "cannot mutate frozen type Frozen<list<int>>",
		},
		{
			name: "Frozen<[int]> rejects list index mutation",
			src: `func main() {
				xs = freeze([1, 2, 3])
				xs[0] = 99
			}`,
			wantErr: "cannot mutate frozen type Frozen<list<int>>",
		},
		{
			name: "Frozen<Map> rejects map index mutation",
			src: `func main() {
				m = freeze({ "a": 1 })
				m["a"] = 2
			}`,
			wantErr: "cannot mutate frozen type Frozen<Map<str, int>>",
		},
		{
			name: "Frozen<Class> rejects class field mutation",
			src: `class Box { v: int; func init(v: int) { this.v = v } }
			func main() {
				b = freeze(Box(1))
				b.v = 2
			}`,
			wantErr: "cannot mutate frozen type Frozen<Box>",
		},
		{
			name: "Frozen<[int]> cannot decay to mutable [int] parameter",
			src: `func mutate(a: [int]) { a.push(1) }
			func main() {
				xs = freeze([1, 2])
				mutate(xs)
			}`,
			wantErr: "expects list<int>, got Frozen<list<int>>",
		},
		{
			name: "partial Map type enforcement rejects mismatched fixed key",
			src: `func main() {
				m: Map<str, _> = { 1: "bad" }
			}`,
			wantErr: "cannot assign value of type Map<int, str>",
		},
		{
			name: "override without matching base signature rejected",
			src: `class Base {
				func greet(x: int) -> int { return x }
			}
			class Child : Base {
				override func greet(x: str) -> str { return x }
			}
			func main() {}`,
			wantErr: "does not match any method signature in base class Base",
		},
		{
			name: "duplicate identical overload signature rejected",
			src: `func calc(x: int) -> int { return x }
			func calc(y: int) -> int { return y * 2 }
			func main() {}`,
			wantErr: "duplicate function declaration calc",
		},
		{
			name: "discarded upflow statement rejected",
			src: `func work(x: int) -> int { return x }
			func main() {
				up work(1)
			}`,
			wantErr: "unsettled upflow discarded",
		},
		{
			name: "unsettled upflow variable going out of scope rejected",
			src: `func work(x: int) -> int { return x }
			func main() {
				f = up work(1)
			}`,
			wantErr: "unsettled upflow 'f' goes out of scope",
		},
		{
			name: "calling stdlib module without import rejected",
			src: `func main() {
				p = path.join("a", "b")
			}`,
			wantErr: "undefined variable path",
		},
		{
			name: "no OutOfMemoryError rejected as unpreventable external error",
			src: `func main() {
				no OutOfMemoryError
			}`,
			wantErr: "cannot guarantee 'no OutOfMemoryError'",
		},
		{
			name: "no IoError rejected as unpreventable external error",
			src: `func main() {
				no IoError
			}`,
			wantErr: "cannot guarantee 'no IoError'",
		},
		{
			name: "no DivideByZeroError rejects unguarded division",
			src: `func f(a: int, b: int) -> int {
				no DivideByZeroError
				return a / b
			}
			func main() {}`,
			wantErr: "violates 'no DivideByZeroError' guarantee",
		},
		{
			name: "private field access outside class rejected",
			src: `class Vault {
				priv secret: int = 42
			}
			func main() {
				v = Vault()
				print(v.secret)
			}`,
			wantErr: "cannot access private field Vault.secret",
		},
		{
			name: "protected field access outside subclass rejected",
			src: `class Base {
				prot key: int = 7
			}
			func main() {
				b = Base()
				print(b.key)
			}`,
			wantErr: "cannot access protected field Base.key",
		},
		{
			name: "writing read-only getter property rejected",
			src: `class Ro {
				priv _v: int = 1
				get val() -> int { return this._v }
			}
			func main() {
				r = Ro()
				r.val = 5
			}`,
			wantErr: "property Ro.val is read-only",
		},
		{
			name: "union is check on non-member type rejected",
			src: `type Num = int | float
			func main() {
				x: Num = 1
				b = x is str
			}`,
			wantErr: "type str is not a member of union type",
		},
		{
			name: "Pick unknown field rejected",
			src: `class User { name: str }
			type Bad = Pick<User, "missing">
			func main() {}`,
			wantErr: "class User has no field \"missing\" for Pick",
		},
		{
			name: "intersection conflicting field types rejected",
			src: `class A { x: int }
			class B { x: str }
			type AB = A & B
			func main() {}`,
			wantErr: "conflicting field \"x\" in intersection type",
		},
		{
			name: "fixed-width signed/unsigned mismatch rejected",
			src: `func main() {
				a: int8 = 5
				b: uint8 = 5
				c = a + b
			}`,
			wantErr: "operator '+' cannot be applied to int8 and uint8",
		},
		{
			name: "when_error handler return type mismatch rejected",
			src: `func get_num() -> int { return 1 }
			func main() {
				v = get_num().when_error(e => "wrong")
			}`,
			wantErr: ".when_error() handler returns str, expected int",
		},
		{
			name: "missing interface method rejected",
			src: `interface Greeter { func greet() -> str }
			class Bot : Greeter { id: int }
			func main() {}`,
			wantErr: "class Bot does not implement interface Greeter: missing method greet",
		},
		{
			name: "mismatched interface return type rejected",
			src: `interface Greeter { func greet() -> str }
			class Bot : Greeter { func greet() -> int { return 1 } }
			func main() {}`,
			wantErr: "method Bot.greet returns int, but interface Greeter requires str",
		},
		{
			name: "multiple base classes rejected in favor of interfaces",
			src: `class A { a: int }
			class B { b: int }
			class C : A, B { c: int }
			func main() {}`,
			wantErr: "cannot inherit from multiple base classes",
		},
		{
			name: "instantiating abstract class rejected",
			src: `abstract class Shape { abstract func area() -> float }
			func main() { s = Shape() }`,
			wantErr: "cannot instantiate abstract class Shape",
		},
		{
			name: "concrete subclass missing abstract method rejected",
			src: `abstract class Shape { abstract func area() -> float }
			class Box : Shape { w: float }
			func main() {}`,
			wantErr: "concrete class Box must implement abstract method Shape.area",
		},
		{
			name: "abstract method inside non-abstract class rejected",
			src: `class Bad { abstract func run() -> int }
			func main() {}`,
			wantErr: "abstract method Bad.run can only be declared in an abstract class",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, _, err := compiler.CheckSource(tc.src)
			if err == nil {
				t.Fatalf("expected error containing %q, got nil", tc.wantErr)
			}
			if !strings.Contains(err.Error(), tc.wantErr) {
				t.Fatalf("error = %q, want substring %q", err.Error(), tc.wantErr)
			}
		})
	}
}

func TestBatchCtoETypeCheckerDiagnosticsAndFeatures(t *testing.T) {
	rejectCases := []struct {
		name    string
		src     string
		wantErr string
	}{
		{
			name: "instantiate abstract class",
			src: `abstract class Shape {
				abstract func area() -> float
			}
			func main() { s = Shape() }`,
			wantErr: "cannot instantiate abstract class Shape",
		},
		{
			name: "missing abstract method override",
			src: `abstract class Shape {
				abstract func area() -> float
			}
			class Bad : Shape { x: int = 1 }
			func main() {}`,
			wantErr: "must implement abstract method Shape.area",
		},
		{
			name: "missing interface method",
			src: `interface Named { func name() -> str }
			class Ghost : Named { x: int = 1 }
			func main() {}`,
			wantErr: "does not implement interface Named",
		},
		{
			name: "unpreventable no OutOfMemoryError",
			src: `func main() {
				no OutOfMemoryError
			}`,
			wantErr: "cannot be statically prevented",
		},
		{
			name: "mutate Frozen list",
			src: `func main() {
				xs = freeze([1, 2, 3])
				xs.push(4)
			}`,
			wantErr: "cannot mutate frozen type",
		},
		{
			name: "private field access outside class",
			src: `class Secret {
				priv key: int = 7
			}
			func main() {
				s = Secret()
				print(s.key)
			}`,
			wantErr: "private",
		},
		{
			name: "invalid to_float precision type",
			src: `func main() {
				x = 3.14
				print(x.to_float("bad"))
			}`,
			wantErr: "integer precision",
		},
		{
			name: "invalid str to_float precision type",
			src: `func main() {
				print("3.14".to_float("bad"))
			}`,
			wantErr: "integer precision",
		},
		{
			name: "block scoped variable not visible outside block",
			src: `func main() {
				{
					inner = 42
				}
				print(inner)
			}`,
			wantErr: "undefined",
		},
		{
			name: "invalid where constraint violation",
			src: `func double_num<T>(x: T) -> T where T: Numeric { return x + x }
			func main() {
				_ = double_num("nope")
			}`,
			wantErr: "constraint",
		},
		{
			name: "unsettled upflow must be downed",
			src: `func work() -> int => 1
			func main() {
				f = up work()
			}`,
			wantErr: "down",
		},
		{
			name: "invalid union assignment",
			src: `type Num = int | float
			func main() {
				x: Num = "text"
			}`,
			wantErr: "cannot assign",
		},
		{
			name: "invalid upquery non-list source",
			src: `func main() {
				q = from x in 42 select x
			}`,
			wantErr: "list",
		},
		{
			name: "invalid watch non-primitive",
			src: `class A { x: int = 1 }
			func main() {
				watch a = A()
			}`,
			wantErr: "primitive",
		},
		{
			name: "invalid atomic non-int",
			src: `func main() {
				atomic s = "hi"
			}`,
			wantErr: "int",
		},
	}

	for _, tc := range rejectCases {
		t.Run(tc.name, func(t *testing.T) {
			_, _, err := compiler.CheckSource(tc.src)
			if err == nil {
				t.Fatalf("expected type error containing %q, got nil", tc.wantErr)
			}
			if !strings.Contains(strings.ToLower(err.Error()), strings.ToLower(tc.wantErr)) {
				t.Fatalf("error = %q, want substring %q", err.Error(), tc.wantErr)
			}
		})
	}
}
