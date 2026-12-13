package compiler_test

import (
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/compiler"
)

func TestBuiltinsEndToEndGoCompilerParity(t *testing.T) {
	src := `
class Item {
	id: int
	tag: str

	func init(id: int, tag: str) {
		this.id = id
		this.tag = tag
	}
}

func main() {
	# Cat 1-2: dbg, chr, ord, typeof, hash, formatFloat, bool
	assertEq(dbg(7 + 8), 15)
	assertEq(chr(65), "A")
	assertEq(ord("A"), 65)
	assertEq(chr(54620), "한")
	assertEq(ord("한"), 54620)
	assertEq(chr(128640), "🚀")
	assertEq(ord("🚀"), 128640)
	assertEq(ord(""), 0)
	assertEq(chr(-1), "")
	assertEq(typeof(42), "int")
	assertEq(typeof("hi"), "str")
	assertEq(hash("abc"), hash("abc"))
	assertNe(hash("abc"), hash("xyz"))
	assertEq(formatFloat(3.14159, 2), "3.14")
	assertTrue(bool(1))
	assertFalse(bool(0))
	assertTrue(bool("x"))
	assertFalse(bool(""))

	# Cat 3-4: math & integer bit ops
	assertEq(min(10, 3), 3)
	assertEq(max(10, 3), 10)
	assertEq(min("apple", "banana"), "apple")
	assertEq(max("apple", "banana"), "banana")
	assertEq(clamp(5, 0, 10), 5)
	assertEq(clamp(-3, 0, 10), 0)
	assertEq(clamp(99, 0, 10), 10)
	assertEq(clamp("zeta", "alpha", "gamma"), "gamma")
	assertEq(floor(3.7), 3.0)
	assertEq(ceil(3.2), 4.0)
	assertEq(round(3.6), 4.0)
	assertEq(trunc(-3.9), -3.0)
	assertEq(pow(2.0, 10.0), 1024.0)
	assertEq(sign(-99), -1)
	assertEq(sign(0), 0)
	assertEq(sign(99), 1)
	z = 0.0
	o = 1.0
	assertTrue(isNaN(z / z))
	assertTrue(isInf(o / z))
	assertTrue(isFinite(42.0))
	assertFalse(isFinite(o / z))

	v = 240
	assertEq(v.countOnes(), 4)
	assertEq(v.trailingZeros(), 4)
	assertEq(v.leadingZeros(), 56)
	one = 1
	assertEq(one.rotateLeft(4), 16)
	sixteen = 16
	assertEq(sixteen.rotateRight(4), 1)
	assertEq(one.swapBytes().swapBytes(), 1)

	# Cat 5: string methods
	assertTrue("".isEmpty())
	assertFalse("a".isEmpty())
	assertEq("  hi  ".trimStart(), "hi  ")
	assertEq("  hi  ".trimEnd(), "  hi")
	assertEq("ababa".lastIndexOf("ab"), 2)
	assertEq("prefix_x".stripPrefix("prefix_"), "x")
	assertEq("file.up".stripSuffix(".up"), "file")
	assertEq("ab".repeat(3), "ababab")
	assertEq("42".padLeft(5, "0"), "00042")
	assertEq("42".padRight(5, "."), "42...")
	ls = "a\r\nb\r\n".lines()
	assertEq(len(ls), 2)
	assertEq(ls[0], "a")
	assertEq(ls[1], "b")
	cs = "A한🚀".chars()
	assertEq(len(cs), 3)
	assertEq(cs[1], "한")
	assertEq(cs[2], "🚀")

	# Cat 6: list methods & Go cap/clear/copy + zero-residual
	xs = [30, 10, 50, 20, 40]
	assertFalse(xs.isEmpty())
	assertEq(xs.first(), 30)
	assertEq(xs.last(), 40)
	assertTrue(xs.contains(50))
	assertEq(xs.indexOf(20), 3)
	xs.sort()
	assertEq(xs[0], 10)
	assertEq(xs[4], 50)
	xs.reverse()
	assertEq(xs[0], 50)
	xs.reserve(32)
	assertGe(xs.cap(), 32)
	assertGe(cap(xs), 32)
	xs.insert(1, 99)
	assertEq(xs[1], 99)
	assertEq(xs.remove(1), 99)
	sw = xs.swapRemove(0)
	assertEq(sw, 50)
	sl = xs.slice(0, 2)
	assertEq(len(sl), 2)
	cl = xs.clone()
	cl[0] = -1
	assertNe(xs[0], -1)
	xs.extend([7, 8])
	assertEq(xs.last(), 8)
	ss = ["pear", "apple", "banana"]
	ss.sort()
	assertEq(ss.join(","), "apple,banana,pear")
	dst = [0, 0, 0]
	assertEq(copy(dst, [11, 22, 33, 44]), 3)
	assertEq(dst[2], 33)
	clear(dst)
	assertTrue(dst.isEmpty())

	# Cat 7: Map methods
	mp = Map<str, int>()
	assertTrue(mp.isEmpty())
	mp.set("a", 10)
	mp.set("b", 20)
	assertGe(mp.cap(), 2)
	assertEq(cap(mp), mp.cap())
	assertEq(mapCap(mp), mp.cap())
	assertEq(mp.getOr("b", -1), 20)
	assertEq(mp.getOr("nope", -1), -1)
	ks = mp.keys()
	ks.sort()
	assertEq(ks.join(","), "a,b")
	vs = mp.values()
	vs.sort()
	assertEq(vs.first(), 10)
	assertEq(vs.last(), 20)
	mc = mp.clone()
	mc["c"] = 30
	assertFalse(mp.has("c"))
	clear(mc)
	assertTrue(mc.isEmpty())

	# Cat 8-10: Optionals, Error, asserts, runtime
	sSome: str? = "ok"
	sNone: str? = nil
	assertTrue(isSome(sSome))
	assertTrue(isNil(sNone))
	assertTrue(sSome.isSome())
	assertTrue(sNone.isNil())
	assertEq(unwrapOr(sNone, "fb"), "fb")
	assertEq(sNone.unwrapOr("fb"), "fb")
	assertEq(expect(sSome, "err"), "ok")
	assertEq(sSome.expect("err"), "ok")
	err = Error(500, "boom")
	assertEq(err.code(), 500)
	assertEq(err.message(), "boom")
	assertTrue(err.isErr())
	assertFalse(err.isOk())
	w = err.wrap("ctx")
	assertTrue(w.message().contains("ctx"))
	assertLt(1, 2)
	assertLe(2, 2)
	assertGt(5, 3)
	assertGe(5, 5)
	fz = freeze([1, 2])
	assertTrue(isFrozen(fz))
	print("GO_BUILTINS_OK")
}
`
	res, err := compiler.RunSource(src, "2")
	if err != nil {
		t.Fatalf("Go compiler builtins e2e failed: %v", err)
	}
	if res.ExitCode != 0 {
		t.Fatalf("non-zero exit %d\nstdout: %s\nstderr: %s", res.ExitCode, res.Stdout, res.Stderr)
	}
	if strings.TrimSpace(res.Stdout) != "GO_BUILTINS_OK" {
		t.Fatalf("unexpected stdout: %q", res.Stdout)
	}
	if !strings.Contains(res.Stderr, "15") {
		t.Fatalf("expected dbg() output in stderr, got: %q", res.Stderr)
	}
}

func TestBuiltinsTrapsGoCompiler(t *testing.T) {
	traps := []struct {
		name string
		src  string
	}{
		{"todo", `func main() { todo() }`},
		{"unreachable", `func main() { unreachable("bad state") }`},
		{"expect_nil", `func main() { x: str? = nil; print(x.expect("missing")) }`},
		{"empty_first", `func main() { xs = list<int>(); print(xs.first()) }`},
	}
	for _, tc := range traps {
		t.Run(tc.name, func(t *testing.T) {
			res, err := compiler.RunSource(tc.src, "0")
			if err != nil {
				t.Fatalf("compile failed: %v", err)
			}
			if res.ExitCode == 0 {
				t.Fatalf("expected non-zero trap exit code for %s", tc.name)
			}
		})
	}
}

func TestConcurrencyStringArgsWaitAndRwLockGoParity(t *testing.T) {
	src := `
func workStr(s: str, i: int) -> str {
	return s + "_" + str(i)
}

func main() {
	# 1. RwLock scope-owned creation & teardown (0 B leak)
	for i in range(100) {
		{
			rw = RwLock()
			rw.write_lock()
			rw.unlock()
		}
	}

	# 2. String-returning flow settled via .wait() and .detach() frees unclaimed result string
	for i in range(100) {
		f = up workStr("step", i)
		f.wait()
	}
	for i in range(100) {
		f = up workStr("det", i)
		while !f.is_done() {
			pass
		}
		f.detach()
	}

	# 3. Dynamic string argument cloned across thread boundary survives caller overwrite
	for i in range(50) {
		{
			msg = "payload_" + str(i)
			f = up workStr(msg, i)
			msg = "clobbered_" + str(i)
			got = down f
			assertEq(got, "payload_" + str(i) + "_" + str(i))
		}
	}
	print("GO_CONC_OK")
}
`
	runAndExpect(t, src, "GO_CONC_OK\n")
}

func TestGoExpectOwnershipAndWeakRetentionParity(t *testing.T) {
	src := `
class Node {
	id: int
	tag: str
	child: Node?
	parent: Weak<Node>?
	func init(id: int, tag: str) {
		this.id = id
		this.tag = tag
		this.child = nil
		this.parent = nil
	}
}

class WNode {
	id: int
	mate: WNode?
	observer: Weak<WNode>?
	payload: WNode?
	func init(id: int) {
		this.id = id
		this.mate = nil
		this.observer = nil
		this.payload = nil
	}
}

func leaf(x: int) -> str { return "v_" + str(x) }

func main() {
	base = memLive()
	# 1. Shared child via .expect() stays alive after parent deletion
	{
		parents = Map<str, Node>()
		queue = Map<str, Node>()
		for i in range(50) {
			{
				p = Node(i, "p_" + str(i))
				c = Node(i + 100, "c_" + str(i))
				c.parent = weak(p)
				p.child = c
				parents["old"] = p
			}
			queue["job"] = parents["old"].child.expect("missing child")
			assert parents.delete("old")
			assert isAlive(queue["job"])
			assert queue["job"].id == i + 100
			assert !queue["job"].parent.isAlive()
			assert queue.delete("job")
		}
	}
	assert memLive() == base

	# 2. Explicit take().expect() preserves unique=1 (no over-sharing)
	{
		parents = Map<str, Node>()
		queue = Map<str, Node>()
		for i in range(500) {
			{
				p = Node(i, "p_" + str(i))
				c = Node(i + 1000, "c_" + str(i))
				c.parent = weak(p)
				p.child = c
				parents["old"] = p
			}
			queue["job"] = take(parents["old"].child).expect("missing child")
			assert parents.delete("old")
			assert isAlive(queue["job"])
			assert queue.delete("job")
		}
		assert memLive() == base + 2
	}
	assert memLive() == base

	# 3. Weak back-pointer replacement stays O(1) (4 live before delete, 1 after)
	{
		cache = Map<str, WNode>()
		cache["hot"] = WNode(0)
		for i in range(2000) {
			a = WNode(i * 2 + 1)
			b = WNode(i * 2 + 2)
			a.mate = b
			assert i >= 0
			b.observer = weak(a)
			cache["hot"].payload = a
		}
		assert memLive() - base == 4
		assert cache.delete("hot")
		assert memLive() - base == 1
	}
	assert memLive() == base

	# 4. Functional down_all(f0, f1) works end-to-end
	f0 = up leaf(1)
	f1 = up leaf(2)
	s0, s1 = down_all(f0, f1)
	assertEq(s0, "v_1")
	assertEq(s1, "v_2")

	print("GO_PARITY_OK")
}
`
	runAndExpect(t, src, "GO_PARITY_OK\n")
}

func TestGoCondMoveDownAllExcMapRehashAndUnwrapOr(t *testing.T) {
	src := `
class Item {
	id: int
	tag: str
	child: Item?
	func init(id: int, tag: str) {
		this.id = id
		this.tag = tag
		this.child = nil
	}
}

func failWorker(i: int, shouldFail: bool) -> str {
	if shouldFail {
		throw Error("boom_" + str(i))
	}
	return "ok_" + str(i)
}

func main() {
	base = memLive()

	# 1. Conditional store into Map must NOT prematurely move outer variable item
	{
		table = Map<int, Item>()
		item = Item(7, "stay_alive")
		enabled = true
		if enabled {
			table[1] = item
		}
		assert table.delete(1)
		assert isAlive(item)
		assertEq(item.id, 7)
	}
	assert memLive() == base

	# 2. Functional down_all() propagates worker exceptions to caller catch (including nested try)
	caught = 0
	for i in range(500) {
		try {
			try {
				f1 = up failWorker(i, true)
				f2 = up failWorker(i, false)
				a, b = down_all(f1, f2)
				assert len(a) + len(b) >= 0
			} catch inner {
				assert inner.message().contains("boom_")
				throw inner
			}
		} catch outer {
			assert outer.message().contains("boom_")
			caught += 1
		}
	}
	assertEq(caught, 500)
	assert memLive() == base

	# 3. Map tombstone compaction keeps capacity <= 16 across 100k distinct insert/delete
	{
		m = Map<int, int>()
		for i in range(100000) {
			m[i] = i + 1
			assert m.delete(i)
		}
		assertEq(len(m), 0)
		assert mapCap(m) <= 16
	}
	assert memLive() == base

	# 4. take().unwrapOr(fallback) preserves unique=1 on success path and protects fallback on nil path
	{
		parents = Map<str, Item>()
		queue = Map<str, Item>()
		fallback = Item(999, "fb")
		for i in range(2000) {
			{
				p = Item(i, "p_" + str(i))
				c = Item(i + 10000, "c_" + str(i))
				p.child = c
				parents["old"] = p
			}
			queue["job"] = take(parents["old"].child).unwrapOr(fallback)
			assert parents.delete("old")
			assert isAlive(queue["job"])
			assertEq(queue["job"].id, i + 10000)
			assert queue.delete("job")
		}
		assert memLive() == base + 3

		empty: Item? = nil
		queue["fb"] = empty.unwrapOr(fallback)
		assert queue.delete("fb")
		assert isAlive(fallback)
		assertEq(fallback.id, 999)
	}
	assert memLive() == base

	print("GO_ALL_7_OK")
}
`
	runAndExpect(t, src, "GO_ALL_7_OK\n")
}
