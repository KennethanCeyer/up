package types_test

import (
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/compiler"
)

func TestBuiltinsAllCategoriesTypeCheck(t *testing.T) {
	src := `
class Item {
	id: int
	tag: str
}

func main() {
	# Cat 1-2: formatting, dbg, conversions, chr/ord, typeof, hash, formatFloat
	d = dbg(42)
	s = format("v={}", d)
	c = chr(65)
	o = ord(c)
	tp = typeof(s)
	h = hash(s)
	ff = formatFloat(3.14159, 2)
	b = bool(o)

	# Cat 3-4: math & integer bit ops
	m1 = min(1, 2)
	m2 = max("a", "b")
	cl = clamp(5, 0, 10)
	cl2 = clamp("m", "a", "z")
	fl = floor(3.7)
	ce = ceil(3.2)
	ro = round(3.5)
	tr = trunc(-3.9)
	pw = pow(2.0, 8.0)
	sg = sign(-7)
	nan = isNaN(0.0 / 0.0)
	inf = isInf(1.0 / 0.0)
	fin = isFinite(1.0)
	co = m1.countOnes()
	lz = m1.leadingZeros()
	tz = m1.trailingZeros()
	rl = m1.rotateLeft(3)
	rr = m1.rotateRight(3)
	sb = m1.swapBytes()

	# Cat 5: string methods
	em = s.isEmpty()
	ts = s.trimStart()
	te = s.trimEnd()
	li = s.lastIndexOf("=")
	sp = s.stripPrefix("v=")
	ss = s.stripSuffix("2")
	rp = "ab".repeat(3)
	pl = "1".padLeft(3, "0")
	pr = "1".padRight(3, "0")
	ls = "a\nb".lines()
	cs = "ab".chars()

	# Cat 6: list methods & Go cap/clear/copy
	xs = [3, 1, 2]
	xs.reserve(16)
	lc = xs.cap()
	lc2 = cap(xs)
	le = xs.isEmpty()
	f1 = xs.first()
	l1 = xs.last()
	has2 = xs.contains(2)
	idx2 = xs.indexOf(2)
	xs.sort()
	xs.reverse()
	xs.insert(0, 9)
	r1 = xs.remove(0)
	r2 = xs.swapRemove(0)
	sl = xs.slice(0, 1)
	xs2 = xs.clone()
	xs.extend(xs2)
	jn = ls.join(",")
	mn = xs.minVal()
	mx = xs.maxVal()
	cp = copy(xs, xs2)
	clear(xs2)
	xs.clear()

	# Cat 7: Map methods
	mp = Map<str, int>()
	mp.set("k", 1)
	mc = mp.cap()
	mc2 = cap(mp)
	mc3 = mapCap(mp)
	me = mp.isEmpty()
	gv = mp.getOr("k", 0)
	ks = mp.keys()
	vs = mp.values()
	mp2 = mp.clone()
	clear(mp2)
	mp.clear()

	# Cat 8-10: Optionals, asserts, runtime parity
	opt: str? = "hi"
	on1 = isNil(opt)
	os1 = isSome(opt)
	on2 = opt.isNil()
	os2 = opt.isSome()
	u1 = unwrapOr(opt, "d")
	u2 = opt.unwrapOr("d")
	e1 = expect(opt, "msg")
	e2 = opt.expect("msg")
	assertEq(1, 1)
	assertNe(1, 2)
	assertTrue(true)
	assertFalse(false)
	assertLt(1, 2)
	assertLe(2, 2)
	assertGt(3, 2)
	assertGe(3, 3)
	fz = freeze([1, 2])
	isf = isFrozen(fz)
	print(tp, h, ff, b, m2, cl, cl2, fl, ce, ro, tr, pw, sg, nan, inf, fin, co, lz, tz, rl, rr, sb, em, ts, te, li, sp, ss, rp, pl, pr, len(cs), lc, lc2, le, f1, l1, has2, idx2, r1, r2, len(sl), jn, mn, mx, cp, mc, mc2, mc3, me, gv, len(ks), len(vs), on1, os1, on2, os2, u1, u2, e1, e2, isf)
}
`
	_, _, err := compiler.CheckSource(src)
	if err != nil {
		t.Fatalf("expected all 10 builtin categories to type-check cleanly, got: %v", err)
	}
}

func TestBuiltinsSafetyRejections(t *testing.T) {
	cases := []struct {
		name string
		src  string
		want string
	}{
		{
			name: "borrow_clear_method",
			src:  `func main() { xs = [1, 2, 3]; v = xs.readN(0, 2); xs.clear(); print(v[0]) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "borrow_sort_method",
			src:  `func main() { xs = [3, 1, 2]; v = xs.readN(0, 2); xs.sort(); print(v[0]) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "borrow_clear_builtin",
			src:  `func main() { xs = [1, 2, 3]; v = xs.readN(0, 2); clear(xs); print(v[0]) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "borrow_copy_builtin",
			src:  `func main() { xs = [1, 2, 3]; ys = [4, 5, 6]; v = xs.readN(0, 2); copy(xs, ys); print(v[0]) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "frozen_sort",
			src:  `func main() { fz = freeze([3, 1, 2]); fz.sort() }`,
			want: "frozen",
		},
		{
			name: "frozen_clear",
			src:  `func main() { fz = freeze([1, 2]); clear(fz) }`,
			want: "frozen",
		},
		{
			name: "fixed_array_clear",
			src:  `func main() { a = array(1, 2, 3); a.clear() }`,
			want: "fixed-size",
		},
		{
			name: "fixed_array_clear_builtin",
			src:  `func main() { a = array(1, 2, 3); clear(a) }`,
			want: "fixed-size",
		},
		{
			name: "direct_call_provenance_borrow_mut",
			src:  `func first(xs: list<int>) -> list<int> { return xs }; func main() { xs = [1, 2]; v = first(xs).readN(0, 1); xs[0] = 5; print(v[0]) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "freeze_take_field_reject",
			src:  `class C { id: int }; class P { child: C? = nil }; func main() { p = P(); fz = freeze(p); x = take(p.child); print(fz, x) }`,
			want: "E_FROZEN_MUT",
		},
		{
			name: "linear_flow_rebind_double_consume",
			src:  `func w(x: int) -> int { return x }; func main() { f1 = up w(1); f2 = f1; a = down f1; b = down f2; print(a + b) }`,
			want: "E_FLOW_CONSUMED",
		},
		{
			name: "weak_not_sendable",
			src:  `class Box { id: int }; func w(x: Weak<Box>) -> int { return 1 }; func main() { b = Box(1); wk = weak(b); f = up w(wk); print(down f) }`,
			want: "E_NOT_SENDABLE",
		},
		{
			name: "use_after_drop",
			src:  `class Box { id: int }; func main() { b = Box(1); drop(b); print(b.id) }`,
			want: "E_USE_AFTER_DROP",
		},
		{
			name: "double_drop",
			src:  `class Box { id: int }; func main() { b = Box(1); drop(b); drop(b) }`,
			want: "E_DOUBLE_DROP",
		},
		{
			name: "borrow_escape_list_lit",
			src:  `func main() { xs = [1, 2]; v = xs.readN(0, 1); ys = [v]; print(len(ys)) }`,
			want: "E_BORROW_ESCAPE",
		},
		{
			name: "borrow_intra_stmt_order",
			src:  `func bump(xs: list<int>) -> int { xs[0] = 9; return 1 }; func pair(a: int, b: int) -> int { return a + b }; func main() { xs = [1, 2]; v = xs.readN(0, 1); print(pair(bump(xs), v[0])) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "borrow_same_call_mut_view",
			src:  `func mr(xs: list<int>, v: list<int>) -> int { xs[0] = 9; return v[0] }; func main() { xs = [1, 2]; v = xs.readN(0, 1); print(mr(xs, v)) }`,
			want: "E_BORROW_MUT",
		},
		{
			name: "flow_one_branch_unsettled",
			src:  `func w(x: int) -> int { return x }; func main() { f = up w(1); if true { print(down f) } }`,
			want: "E_FLOW_UNHANDLED",
		},
		{
			name: "with_no_close",
			src:  `class Plain { id: int }; func main() { with Plain(1) as p { print(p.id) } }`,
			want: "E_WITH_NO_CLOSE",
		},
		{
			name: "optional_take_non_opt_reject",
			src:  `class Box { id: int }; class H { c: Box? = nil }; func main() { h = H(); k: Box = take(h.c); print(k.id) }`,
			want: "cannot assign",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, _, err := compiler.CheckSource(tc.src)
			if err == nil {
				t.Fatalf("expected error containing %q, got nil", tc.want)
			}
			if !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("expected error containing %q, got: %v", tc.want, err)
			}
		})
	}
}

func TestGoBranchFlowConsumptionAccepted(t *testing.T) {
	src := `
func work(x: int) -> int { return x + 1 }
func main() {
	f = up work(10)
	cond = true
	if cond {
		print(down f)
	} else {
		print(down f)
	}
}
`
	if _, _, err := compiler.CheckSource(src); err != nil {
		t.Fatalf("expected valid branch flow consumption to pass, got: %v", err)
	}
}

func TestGoLinearFlowMoveAccepted(t *testing.T) {
	src := `
func work(x: int) -> int { return x + 1 }
func main() {
	f = up work(10)
	g = f
	print(down g)
}
`
	if _, _, err := compiler.CheckSource(src); err != nil {
		t.Fatalf("expected valid linear flow move g = f; down g to pass, got: %v", err)
	}
}
