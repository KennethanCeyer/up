package compiler_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/compiler"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/types"
)

func runAndExpect(t *testing.T, src string, wantStdout string) {
	t.Helper()
	res, err := compiler.RunSource(src, "2")
	if err != nil {
		t.Fatalf("compile/run failed: %v", err)
	}
	if res.ExitCode != 0 {
		t.Fatalf("non-zero exit code %d\nstdout: %s\nstderr: %s", res.ExitCode, res.Stdout, res.Stderr)
	}
	if res.Stdout != wantStdout {
		t.Fatalf("stdout mismatch:\ngot:\n%s\nwant:\n%s", res.Stdout, wantStdout)
	}
}

func TestPrimitivesListsBitwiseLoopsFunctions(t *testing.T) {
	src := `
func fib(n: int) -> int {
	if n <= 1 {
		return n
	}
	return fib(n - 1) + fib(n - 2)
}

func mul(a, b) {
	return a * b
}

func int.double() {
	return this * 2
}

func main() {
	const base = 10
	f = 1.5
	b = 'A'
	flag = (base == 10) && !(f < 1.0)
	print(flag, int(b), float(base) + f)
	print(fib(10))
	print(mul(6, 7), mul(2.5, 4.0))
	print(21.double())

	# Lists & bitwise
	xs = [1, 2, 3]
	xs.push(4)
	last = xs.pop()
	xs[0] += 9
	print(xs[0], len(xs), last, (5 << 2) | 3, (23 & 7) ^ 2)

	# range with negative step
	sum = 0
	for i in range(10, 0, -2) {
		sum += i
	}
	print(sum)
}
`
	want := "true 65 11.5\n55\n42 10\n42\n10 3 4 23 5\n30\n"
	runAndExpect(t, src, want)
}

func TestUpDownLifecyclePromotionAndCycleFree(t *testing.T) {
	src := `
class Node {
	name: str
	next: Node? = nil

	func init(name: str) {
		this.name = name
	}

	func deinit() {
		print("deinit:" + this.name)
	}
}

func makeGraph() {
	root = Node("root")
	child = Node("child")
	root.next = child
	return root
}

func makeCycle() {
	a = Node("a")
	b = Node("b")
	a.next = b
	b.next = a
	print("cycle_live", mem_live())
}

func main() {
	makeCycle()
	print("after_cycle", mem_live(), mem_freed())

	g = makeGraph()
	print("graph", g.name, g.next.name, mem_live())

	lifted: Node? = nil
	scope {
		n = Node("lifted")
		up n
		lifted = n
	}
	print("lifted_ok", lifted.name)
}
`
	want := strings.Join([]string{
		"cycle_live 2",
		"deinit:b",
		"deinit:a",
		"after_cycle 0 2",
		"graph root child 2",
		"lifted_ok lifted",
		"deinit:lifted",
		"deinit:child",
		"deinit:root",
	}, "\n") + "\n"
	runAndExpect(t, src, want)
}

func TestParallelUpDownTasks(t *testing.T) {
	src := `
func rangeSum(s: int, e: int) -> int {
	acc = 0
	for i in range(s, e) {
		acc += i
	}
	return acc
}

func floatWork(x: float) -> float {
	return sqrt(x) * 2.0
}

func main() {
	t1 = up rangeSum(1, 501)
	t2 = up rangeSum(501, 1001)
	tf = up floatWork(81.0)
	print(down t1 + down t2, down tf)
}
`
	runAndExpect(t, src, "500500 18\n")
}

func TestOneBitUniqueImmediateFreeAndLinkedListAdvance(t *testing.T) {
	src := `
class Item {
	id: int
	next: Item? = nil

	func init(id: int) {
		this.id = id
	}
}

func main() {
	cur = Item(0)
	for i in range(1, 5001) {
		cur = Item(i)
	}
	print("loop_live", mem_live(), "freed", mem_freed(), "id", cur.id)

	head: Item? = Item(10)
	head.next = Item(20)
	head = head.next
	print("advanced", head.id, "alive", is_alive(head), "live", mem_live())
}
`
	want := "loop_live 1 freed 5000 id 5000\nadvanced 20 alive true live 2\n"
	runAndExpect(t, src, want)
}

func TestRuntimeSafetyVerification(t *testing.T) {
	cases := []struct {
		name           string
		src            string
		wantCompileErr string
		wantStderr     string
	}{
		{
			name: "use-after-free via alias after drop rejected at compile time",
			src: `
class User {
	name: str
	func init(name: str) { this.name = name }
}
func main() {
	a = User("kim")
	b = a
	drop(a)
	print(b.name)
}
`,
			wantCompileErr: "E_USE_AFTER_DROP",
		},
		{
			name: "use-after-free via helper drop traps at runtime",
			src: `
class User {
	name: str
	func init(name: str) { this.name = name }
}
func release(u: User) { drop(u) }
func main() {
	a = User("kim")
	b = a
	release(a)
	print(b.name)
}
`,
			wantStderr: "use-after-free detected",
		},
		{
			name: "double-free via drop rejected at compile time",
			src: `
class User {
	name: str
	func init(name: str) { this.name = name }
}
func main() {
	a = User("kim")
	drop(a)
	drop(a)
}
`,
			wantCompileErr: "E_DOUBLE_DROP",
		},
		{
			name: "double-down on task rejected at compile time",
			src: `
func work() -> int { return 1 }
func main() {
	t = up work()
	a = down t
	b = down t
	print(a, b)
}
`,
			wantCompileErr: "E_FLOW_CONSUMED",
		},
		{
			name: "panic includes automatic native stacktrace",
			src: `
func boom() {
	panic("something broke")
}
func caller() {
	boom()
}
func main() {
	caller()
}
`,
			wantStderr: "#0 boom",
		},
		{
			name: "list index out of bounds",
			src: `
func main() {
	xs = [1, 2, 3]
	print(xs[5])
}
`,
			wantStderr: "index out of bounds",
		},
		{
			name: "nil handle dereference",
			src: `
class User {
	name: str
	func init(name: str) { this.name = name }
}
func main() {
	u: User? = nil
	print(u.name)
}
`,
			wantStderr: "nil handle dereference",
		},
		{
			name: "division by zero",
			src: `
func main() {
	x = 0
	print(10 / x)
}
`,
			wantStderr: "division by zero",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			res, err := compiler.RunSource(tc.src, "0")
			if tc.wantCompileErr != "" {
				if err == nil {
					t.Fatalf("expected compile error %q, got success (exit=%d stdout=%q)", tc.wantCompileErr, res.ExitCode, res.Stdout)
				}
				if !strings.Contains(err.Error(), tc.wantCompileErr) {
					t.Fatalf("compile error = %q, want substring %q", err.Error(), tc.wantCompileErr)
				}
				return
			}
			if err != nil {
				t.Fatalf("unexpected build error: %v", err)
			}
			if res.ExitCode == 0 {
				t.Fatalf("expected non-zero exit code for %s, got 0 (stdout=%q)", tc.name, res.Stdout)
			}
			if !strings.Contains(res.Stderr, tc.wantStderr) {
				t.Fatalf("stderr = %q, want substring %q", res.Stderr, tc.wantStderr)
			}
		})
	}
}

func TestExamplesAndBenchmarksGame(t *testing.T) {
	repoRoot := filepath.Join("..", "..")
	examples := []struct {
		file        string
		wantSubstrs []string
	}{
		// primitives
		{"examples/primitives/hello_world.up", []string{"Hello, world!\n"}},
		{"examples/primitives/arithmetic.up", []string{"total: 123456\n", "power: 1024\n", "floor_div: -4 rem: 2\n"}},
		{"examples/primitives/bitwise.up", []string{"and: 8 or: 14 xor: 6\n", "shl: 16 shr: 16 not: -1\n"}},
		{"examples/primitives/strings.up", []string{"clean: up-lang-native upper: UP-LANG-NATIVE\n", "joined: up_lang_native padded: 00042 rep: ababab\n", "parsed: 130\n"}},
		{"examples/primitives/number_bases.up", []string{"bases: 166 493 16711850\n", "popcount: 4 ctz: 7 bswap32: 2018915346\n", "bits: 8 true 188 672\n"}},
		{"examples/primitives/string_processing.up", []string{"REPORT.... ALICE=092 | BOB=085 | CAROL=098\n", "avg: 91 masked: token=****_42 sub: uplang idx: 2\n"}},
		{"examples/primitives/formatting.up", []string{"fstring: lang=up pi=3.14 hex=ff HEX=FF pad=0007\n", "format: item=cpu price=199.5 code=009\n"}},
		// variables
		{"examples/variables/inference.up", []string{"basic: int float\n", "partial_map: Map<str, int> 95 Map<int, str> two\n", "lub: list<Animal> Rex Mimi Map<str, Animal>\n"}},
		{"examples/variables/destructure.up", []string{"tuple: 3 2 5\n", "swap: 20 10 100 200 3 2 1\n", "list: 10 20 3 30 50\n", "obj: alice 29 alice true 127.0.0.1 prod\n", "from: true 8080 alice\n"}},
		{"examples/variables/freeze.up", []string{"limit: 15 25 Frozen<int>\n", "frozen: false true true true true\n", "values: 4 10 strict 127.0.0.1 8080\n"}},
		{"examples/variables/hash_compare.up", []string{"list_hash_eq: true false\n", "list_eq: true false true\n", "map_hash_eq: true\n", "map_eq: true false true\n"}},
		{"examples/variables/watch_subscribe.up", []string{"delta: 20 -> 25\n", "latest: 25\n", "delta: 25 -> 30\n", "latest: 30\n", "final: 40 subs: 2 0\n"}},
		// loops
		{"examples/loops/for_range.up", []string{"sums: 10 14 20\n"}},
		{"examples/loops/for_in.up", []string{"list: 60 80 map: 170\n"}},
		{"examples/loops/while_loop.up", []string{"n: 64 steps: 6\n"}},
		// control_flow
		{"examples/control_flow/if_else_pass.up", []string{"negative zero positive\n"}},
		{"examples/control_flow/break_continue.up", []string{"odd_sum: 25 found: 23\n"}},
		{"examples/control_flow/match.up", []string{"zero fail pass honors bonus-even\n"}},
		// functions
		{"examples/functions/multi_funcs.up", []string{"sum: 25 lo: 7 hi: 18\n"}},
		{"examples/functions/higher_order.up", []string{"result: 12\n"}},
		{"examples/functions/lambda.up", []string{"total: 24 has_gt10: true all_even: true big_cnt: 2\n"}},
		{"examples/functions/variadic.up", []string{"direct: 10\n", "spread: 60\n"}},
		{"examples/functions/overloading.up", []string{"circle: 12.56\n", "rect: 12.0\n", "square: 25\n"}},
		{"examples/functions/receiver.up", []string{"double: 24 sum: 10\n"}},
		{"examples/functions/tail_recursion.up", []string{"sumTail(10000000): 50000005000000\n", "gcd(1071, 462): 21\n"}},
		// classes
		{"examples/classes/class_basics.up", []string{"value: 15\n", "deinit: hits 15\n"}},
		{"examples/classes/inheritance.up", []string{"Rex Husky animal:Rex/Husky\n"}},
		{"examples/classes/overriding.up", []string{"circle:c1(r=5)[10]\n", "rect:r1(3x4)[14]\n"}},
		{"examples/classes/method_overloading.up", []string{"ctors: 0 7 7 3 4\n", "methods: 17 10\n"}},
		{"examples/classes/generics.up", []string{"box: 42 hello\n", "max: 25 zeta\n", "sum: 7 4.0\n"}},
		{"examples/classes/reflect.up", []string{"name: Packet kind: class typeof: Packet\n", "fields: 2 id int true\n", "methods: true\n"}},
		{"examples/classes/encapsulation.up", []string{"encap: alice 250 250 alice:vip:250\n"}},
		// collections
		{"examples/collections/list.up", []string{"xs: 3 10 40\n", "zeros: 15 0 0\n", "pat: 6 8 filled: 4 9\n", "ctors: 3 3 3 4\n"}},
		{"examples/collections/map.up", []string{"ages: 2 31 false true\n", "codes: OK true 2\n"}},
		{"examples/collections/strbuf.up", []string{"len: 15 str: id=42 status=ok\n"}},
		{"examples/collections/set_flatmap.up", []string{"set: 4 true 6 1 true\n", "flat_map: 6 1 10 3 30\n"}},
		{"examples/collections/spread_set_ops.up", []string{
			"map_spread: 1 20 3 len: 3\n",
			"map_union: 1 200 4 len: 3\n",
			"map_inter: 1 true 2 false\n",
			"concat_len: 8 mid: 99\n",
			"list_union: 5 1 3 5\n",
			"list_inter: 1 3\n",
			"simd_add: 11 22 33\n",
		}},
		// errors
		{"examples/errors/try_catch.up", []string{"caught(400): age must be >= 0 cleaned: true leaked: 0\n"}},
		{"examples/errors/error_match.up", []string{"not-found server-5xx forbidden:access denied timed-out ok:200\n", "match_err: 5xx\n"}},
		{"examples/errors/errors_wrap.up", []string{"is_err: true code: 404 msg: load_config(up_missing_cfg_999.toml): file not found\n"}},
		{"examples/errors/flow_recover.up", []string{"ok: 50 recovered: -1 fallback: 99\n", "is_err: true msg: division by zero\n"}},
		{"examples/errors/assert_no_error.up", []string{"assert_no: 7 2 0\n"}},
		// concurrency
		{"examples/concurrency/up.up", []string{"r1: 500500 r2: 1500500 total: 2001000\n"}},
		{"examples/concurrency/upflow.up", []string{"mid: 35 final: 70\n"}},
		{"examples/concurrency/flow_group.up", []string{"count: 3 done: 3 sum: 60\n"}},
		{"examples/concurrency/flow_aggregation.up", []string{"tuple: 10 20 30 list: 40 50 pipe: 100 200\n"}},
		{"examples/concurrency/pools.up", []string{"fpool: 3 2 12 42\n", "ppool: 2 1 36 91\n"}},
		{"examples/concurrency/pipe.up", []string{"first: 42 second: 99 sent: 2\n"}},
		{"examples/concurrency/side.up", []string{"fib_count: 7 vals: 0 1 1 2 3 5 8\n"}},
		{"examples/concurrency/atomic.up", []string{"counter: 3000 cas: true flags: 4\n"}},
		{"examples/concurrency/atomic_primitives.up", []string{"atomic_prim: 14 14 true 250 4\n"}},
		{"examples/concurrency/lock_rwlock.up", []string{"lock_try_while_held: false rw_vals: 77 77\n"}},
		// memory
		{"examples/memory/scope_ownership.up", []string{"inside_alive: true true\n", "survived: api.local 443 live: 1\n", "after_drop: false live: 0\n"}},
		{"examples/memory/unique_free.up", []string{"final_id: 10000 live: 1 freed: 10000\n"}},
		// accel
		{"examples/accel/simd.up", []string{"float_simd: 6.0 17.0 3.0\n", "int_simd: 10 160\n", "simd_reg: 24.0 -4.0\n"}},
		{"examples/accel/superscalar.up", []string{"width: 4 16\n", "dot: 306.0 306.0 306.0 306.0\n", "sum: 153.0 axpy0: 4.0 loop: 4950\n"}},
		{"examples/accel/matmul.up", []string{"matmul: 4.0 5.0\n", "relu: 0.0 2.0\n", "softmax_sum: 1.00\n"}},
		// io
		{"examples/io/console_io.up", []string{"step1:done\n", "term: true true\n"}},
		{"examples/io/file_io.up", []string{"cursor: 10 10 CDE HI IJ\n"}},
		{"examples/io/zero_copy.up", []string{"copied: 25 content: zero-copy-kernel-transfer\n"}},
		{"examples/io/io_uring.up", []string{"uring: 2 2 15 hello io_uring!\n"}},
		{"examples/io/asyncio.up", []string{"asyncio: 11 13 async-io-ok uring-overlap\n"}},
		{"examples/io/with_statement.up", []string{"with: with-ok guarded: 42 closed: 1 caught: true leaked: 0\n"}},
		{"examples/io/scheduler_signals.up", []string{"sched: 1 777 ready\n", "sig: false true false\n"}},
		// modules
		{"examples/modules/imports.up", []string{"mod: 12 17 18 19 25 30 21 pkg/mod.up\n"}},
		// net
		{"examples/net/socket_udp.up", []string{"udp: 8 1\n"}},
		{"examples/net/net_tcp.up", []string{"tcp: 16 tcp-zero-copy-ok\n"}},
		{"examples/net/http.up", []string{"get: 200 hello:/health\n", "post: 201 echo:id=9 handled: 2\n"}},
		// stdlib
		{"examples/stdlib/math.up", []string{"trig: 1.00 1.00\n", "logs: 6.0 3.0\n", "round: 3.0 4.0 10.0\n"}},
		{"examples/stdlib/time_date.up", []string{"date: 2026-12-13T15:30:45Z 2026-12-13 15:30:45 2026-12-20 604800\n", "time: true true\n"}},
		{"examples/stdlib/os_path_fs.up", []string{"os: linux true true active\n", "path: /var/log/app.log /var/log app.log .log true\n", "fs: true true fs-ok proc: proc-ok\n"}},
		{"examples/stdlib/json.up", []string{"parsed: true up true 443\n", "built: {\"name\":\"node1\",\"workers\":8}\n", "map_doc: 95 88\n", "map_json: 95 prod true\n"}},
		{"examples/stdlib/regex.up", []string{"match: true true first: 8080\n", "count: 2 replaced: port X and X\n"}},
		{"examples/stdlib/logging.up", []string{"[INFO] service started\n", "[WARN] high load test\n", "level: 1\n"}},
		{"examples/stdlib/ffi_dynlib.up", []string{"dynlib: true 1.00\n"}},
		{"examples/stdlib/bytes_bits.up", []string{"bin: 8 2303741511 -1234 44100 89504e47\n", "xor: ABCD\n"}},
		{"examples/stdlib/crypto.up", []string{
			"sha256: ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad\n",
			"hmac_len: 64 chacha: hello-uplang-crypto true\n",
			"enc: dXAtbGFuZw== up-lang 5550 UP rnd: 16\n",
		}},
		// benchmarks
		{"examples/benchmarks/binary_trees.up", []string{"stretch tree of depth 15\t check: 65535\n", "long lived tree of depth 14\t check: 32767\n"}},
		{"examples/benchmarks/nbody.up", []string{"-0.169075164\n", "-0.169087605\n"}},
		{"examples/primitives/fixed_width_types.up", []string{"fixed: 2 125 60000 3000000000 18446744073709551610 true\n", "signed: -120 -30000 -2000000000 3 42 252\n", "hdr: 4 15 1280 9001 -4 0.5\n"}},
		{"examples/primitives/template_interpolation.up", []string{"a=42 b=3.14 a + 8=50\n", "user=HELLO WORLD fallback=guest code=00042\n", "\"hello up\" short=hello n=11\n"}},
		{"examples/classes/type_expressions.up", []string{"union: 10 2.5 12.5 int:42 float:7 str:up\n", "struct: Ada 36 admin system 2\n"}},
		{"examples/classes/interfaces.up", []string{"ifaces: User(Ada) Product(Compiler) {\"id\":1,\"name\":\"Ada\"} 1:User(Ada) 99:Product(Compiler) true\n"}},
		{"examples/classes/abstract_virtual.up", []string{"circle:c1 12.56\n", "shape:r1 12\n", "total: 24.56\n"}},
		{"examples/memory/block_lifetime.up", []string{"events: 6 inner_x:99:sum:768 nested_alive:true drop:deep_nested after_nested_drop:true drop:inner_temp outer_x:10:kept:promoted\n", "chaining: 3.14 7.0 2.72\n"}},
		{"examples/collections/array_constraints.up", []string{"cut: 3 10 30\n", "pad: 5 7 8 0 0\n", "chain: 2 20 4 0 4 99\n", "conv: 5 hello 3 up! 42 3.14\n"}},
		{"examples/collections/upquery_lazy_parallel.up", []string{"upquery: 3 80 60 40\n", "items: 3 mug book lamp\n", "lazy: 3 9 25 49 sum: 80 first: 7 cnt: 4\n", "parallel: 5 4 100 220\n"}},
		{"examples/variables/reactive_stream.up", []string{"alert: 60\n", "alert: 80\n", "final_sensor: 40\n"}},
		{"examples/control_flow/shorthand.up", []string{"shorthand: 30 0 7 0 body cleaned\n"}},
		{"examples/functions/decorators.up", []string{"decorators: 34 10\n"}},
		{"examples/errors/out_cleanup.up", []string{"early: 10 1 outer_first\n", "resilient: 4 body_done newest_closed inner_close_throws outer_resource_closed close failed\n"}},
		{"examples/errors/when_error_chain.up", []string{"when_error: guest(404) user-7 denied(403) 403\n"}},
		{"examples/io/with_hooks_destructure.up", []string{"hooks: 6 init:127.0.0.1 use:127.0.0.1:5432 deinit:5432 pair:200:ok-handle pair_done unpack:ok-handle\n"}},
		{"examples/io/interactive_console.up", []string{"console: true true true 65 B false\n"}},
		{"examples/io/shared_memory.up", []string{"shm: 4096 16 shared-zero-copy 60 4 true\n"}},
		{"examples/stdlib/random.up", []string{"random: true true 16 true true\n"}},
		{"examples/benchmarks/spectral_norm.up", []string{"1.274224116\n"}},
		{"examples/benchmarks/fannkuch_redux.up", []string{"8629\n", "Pfannkuchen(9) = 30\n"}},
		{"examples/benchmarks/mandelbrot.up", []string{"mandelbrot 1000 checksum: 2058638933\n"}},
	}

	for _, ex := range examples {
		t.Run(ex.file, func(t *testing.T) {
			fullPath := filepath.Join(repoRoot, ex.file)
			data, err := os.ReadFile(fullPath)
			if err != nil {
				t.Fatalf("read %s: %v", ex.file, err)
			}
			res, err := compiler.RunSourceWithDir(string(data), filepath.Dir(fullPath), "3")
			if err != nil {
				t.Fatalf("run %s failed: %v", ex.file, err)
			}
			if res.ExitCode != 0 {
				t.Fatalf("%s exited %d: %s", ex.file, res.ExitCode, res.Stderr)
			}
			for _, sub := range ex.wantSubstrs {
				if !strings.Contains(res.Stdout, sub) {
					t.Fatalf("%s stdout = %q, want substring %q", ex.file, res.Stdout, sub)
				}
			}
		})
	}
}

func TestCrossCompileAarch64(t *testing.T) {
	src := `
func main() {
	print("cross")
}
`
	outPath := filepath.Join(t.TempDir(), "prog_arm64")
	if _, err := compiler.BuildSource(src, codegen.BuildOptions{
		OptLevel:   "2",
		Target:     "aarch64-linux-gnu",
		OutputPath: outPath,
	}); err != nil {
		t.Fatalf("cross-compile failed: %v", err)
	}
	info, err := os.Stat(outPath)
	if err != nil || info.Size() == 0 {
		t.Fatalf("expected non-empty cross-compiled binary, err=%v", err)
	}
}

func TestTailRecursionOptimizationAtO0(t *testing.T) {
	src := `
func sumTail(n: int, acc: int) -> int {
	if n == 0 {
		return acc
	}
	return sumTail(n - 1, acc + n)
}

func gcd(a: int, b: int) -> int {
	if b == 0 {
		return a
	}
	return gcd(b, a % b)
}

func main() {
	# 5,000,000 recursive calls at -O0 would instantly stack-overflow without compiler TCO!
	print(sumTail(5_000_000, 0), gcd(1071, 462))
}
`
	compiled, err := compiler.CompileSource(src)
	if err != nil {
		t.Fatalf("compile failed: %v", err)
	}
	if compiled.Opt.Stats.SelfTailCalls < 2 {
		t.Fatalf("expected at least 2 self-tail-calls detected, got %d", compiled.Opt.Stats.SelfTailCalls)
	}
	res, err := compiler.RunSource(src, "0")
	if err != nil {
		t.Fatalf("run -O0 failed: %v", err)
	}
	if res.ExitCode != 0 {
		t.Fatalf("exit code %d stderr: %s", res.ExitCode, res.Stderr)
	}
	want := "12500002500000 21\n"
	if res.Stdout != want {
		t.Fatalf("stdout = %q, want %q", res.Stdout, want)
	}
}

func TestConstantFoldingAndDeadCodeElimination(t *testing.T) {
	src := `
func compute(x: int) -> int {
	a = (2 + 3 * 4) + 0
	if false {
		return 9999
	}
	if true {
		return x * 1 + a
	}
	return 0
}

func main() {
	print(compute(28))
}
`
	compiled, err := compiler.CompileSource(src)
	if err != nil {
		t.Fatalf("compile failed: %v", err)
	}
	if compiled.Opt.Stats.ConstantsFolded < 4 {
		t.Errorf("expected constant folding >= 4, got %d", compiled.Opt.Stats.ConstantsFolded)
	}
	if compiled.Opt.Stats.DeadBranchesCut < 2 {
		t.Errorf("expected dead branches cut >= 2, got %d", compiled.Opt.Stats.DeadBranchesCut)
	}
	runAndExpect(t, src, "42\n")
}

func TestIncrementalIDETypeInference(t *testing.T) {
	src := `
func helper(a: int) {
	return a * 2
}

func main() {
	v = helper(21)
	print(v)
}
`
	toks, err := lexer.Tokenize(src)
	if err != nil {
		t.Fatalf("lex: %v", err)
	}
	prog, errs := parser.Parse(toks)
	if len(errs) > 0 {
		t.Fatalf("parse: %v", errs)
	}

	idx, checkRes := types.BuildTypeIndex(prog)
	if len(checkRes.Diagnostics) > 0 {
		t.Fatalf("unexpected diagnostics: %v", checkRes.Diagnostics)
	}
	hints := idx.InlayHints()
	if len(hints) == 0 {
		t.Fatalf("expected non-empty IDE inlay hints")
	}
	if sym, ok := idx.HoverAt(7, 2); !ok || sym.Name != "v" || sym.Type != "int" {
		t.Fatalf("expected HoverAt(7,2) -> v: int, got ok=%v sym=%+v", ok, sym)
	}

	// Incrementally recheck ONLY `main` with a type error without rechecking the rest of the file
	badBody := &ast.BlockStmt{
		Stmts: []ast.Stmt{
			&ast.VarDeclStmt{
				Name:  "bad",
				Type:  &ast.TypeRef{Name: "int"},
				Value: &ast.StringLit{Value: "oops"},
			},
		},
	}
	diags, err := idx.RecheckFunction("main", badBody)
	if err != nil {
		t.Fatalf("RecheckFunction failed: %v", err)
	}
	if len(diags) != 1 || !strings.Contains(diags[0].Message, "cannot assign value of type str") {
		t.Fatalf("expected 1 incremental type diagnostic, got: %v", diags)
	}
}

func TestPartialIncrementalCompilationCache(t *testing.T) {
	cacheDir := t.TempDir()
	binPath := filepath.Join(t.TempDir(), "inc_prog")

	srcV1 := `
func unchangedA(x: int) -> int { return x + 10 }
func unchangedB(x: int) -> int { return x * 3 }
func target(x: int) -> int { return unchangedA(x) + unchangedB(x) }
func main() { print(target(5)) }
`
	// Cold build: compiles all units
	_, stats1, err := compiler.BuildIncremental(srcV1, compiler.IncrementalOptions{
		OptLevel:   "2",
		OutputPath: binPath,
		CacheDir:   cacheDir,
	})
	if err != nil {
		t.Fatalf("cold incremental build failed: %v", err)
	}
	if stats1.CacheMisses != stats1.TotalUnits || stats1.CacheHits != 0 {
		t.Fatalf("expected cold build all misses, got %+v", stats1)
	}
	out1, err := exec.Command(binPath).CombinedOutput()
	if err != nil || string(out1) != "30\n" {
		t.Fatalf("v1 output = %q (err=%v), want 30\\n", string(out1), err)
	}

	// Edit ONLY `target` -> runtime, unchangedA, unchangedB, and main must ALL be cache hits!
	srcV2 := `
func unchangedA(x: int) -> int { return x + 10 }
func unchangedB(x: int) -> int { return x * 3 }
func target(x: int) -> int { return unchangedA(x) + unchangedB(x) + 100 }
func main() { print(target(5)) }
`
	_, stats2, err := compiler.BuildIncremental(srcV2, compiler.IncrementalOptions{
		OptLevel:   "2",
		OutputPath: binPath,
		CacheDir:   cacheDir,
	})
	if err != nil {
		t.Fatalf("warm incremental build failed: %v", err)
	}
	if stats2.CacheMisses != 1 || stats2.CacheHits != stats2.TotalUnits-1 {
		t.Fatalf("expected exactly 1 unit recompiled (target) and %d cache hits, got %+v", stats2.TotalUnits-1, stats2)
	}
	out2, err := exec.Command(binPath).CombinedOutput()
	if err != nil || string(out2) != "130\n" {
		t.Fatalf("v2 output = %q (err=%v), want 130\\n", string(out2), err)
	}
}

func TestAutoSimdLoopVectorizeMetadata(t *testing.T) {
	srcBytes, err := os.ReadFile("../../examples/accel/superscalar.up")
	if err != nil {
		t.Fatalf("read example: %v", err)
	}
	compiled, err := compiler.CompileSource(string(srcBytes))
	if err != nil {
		t.Fatalf("compile failed: %v", err)
	}
	if !strings.Contains(compiled.LLVMIR, "llvm.loop.vectorize.enable") {
		t.Errorf("expected automatic SIMD loop vectorize metadata in LLVM IR")
	}
}

func TestModulesPrivacyCycleAndGitHubBundle(t *testing.T) {
	dir := t.TempDir()

	// 1. Private symbol rejection
	if err := os.WriteFile(filepath.Join(dir, "secret.up"), []byte(`
func _hidden() -> int { return 99 }
func public_fn() -> int { return _hidden() }
`), 0644); err != nil {
		t.Fatal(err)
	}
	if _, _, err := compiler.CheckSourceWithDir(`
import _hidden from secret
func main() { print(_hidden()) }
`, dir); err == nil || !strings.Contains(err.Error(), "cannot import private symbol") {
		t.Fatalf("expected private import rejection, got: %v", err)
	}
	if _, _, err := compiler.CheckSourceWithDir(`
import secret
func main() { print(secret._hidden()) }
`, dir); err == nil || !strings.Contains(err.Error(), "cannot access private symbol") {
		t.Fatalf("expected private member access rejection, got: %v", err)
	}

	// 2. Cyclic import detection
	_ = os.WriteFile(filepath.Join(dir, "cyc_a.up"), []byte("import cyc_b\nfunc fa() -> int { return cyc_b.fb() }\n"), 0644)
	_ = os.WriteFile(filepath.Join(dir, "cyc_b.up"), []byte("import cyc_a\nfunc fb() -> int { return cyc_a.fa() }\n"), 0644)
	if _, _, err := compiler.CheckSourceWithDir("import cyc_a\nfunc main() { print(cyc_a.fa()) }\n", dir); err == nil || !strings.Contains(err.Error(), "cyclic import detected") {
		t.Fatalf("expected cyclic import error, got: %v", err)
	}

	// 3. Reject direct github.com URL in import statement (must map via upkg.toml!)
	if _, _, err := compiler.CheckSourceWithDir(`
import "github.com/acme/kit/calc"
func main() {}
`, dir); err == nil || !strings.Contains(err.Error(), "upkg.toml") {
		t.Fatalf("expected direct github URL rejection pointing to upkg.toml, got: %v", err)
	}

	// 4. upkg.toml [dependencies] and [dev] package name mapping (Python-style package names, zero URLs in code!)
	pkgDir := t.TempDir()
	ghModDir := filepath.Join(pkgDir, "github.com", "acme", "kit")
	if err := os.MkdirAll(ghModDir, 0755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(ghModDir, "calc.up"), []byte(`
func double_add(x: int, y: int) -> int {
	return x * 2 + y
}
`), 0644); err != nil {
		t.Fatal(err)
	}
	devModDir := filepath.Join(pkgDir, "github.com", "acme", "mocktools")
	if err := os.MkdirAll(devModDir, 0755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(devModDir, "mod.up"), []byte(`
func mock_id() -> int { return 777 }
`), 0644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "upkg.toml"), []byte(`
[package]
name = "demo_app"
version = "0.1.0"

[dependencies]
kit = "github.com/acme/kit"

[dev]
mocktools = "github.com/acme/mocktools"
`), 0644); err != nil {
		t.Fatal(err)
	}
	t.Setenv("UP_PKG_DIR", pkgDir)
	res, err := compiler.RunSourceWithDir(`
import double_add from kit.calc
import mocktools
func main() {
	print("upkg:", double_add(10, 5), mocktools.mock_id())
}
`, dir, "2")
	if err != nil {
		t.Fatalf("upkg bundle run failed: %v", err)
	}
	if res.Stdout != "upkg: 25 777\n" {
		t.Fatalf("upkg bundle stdout = %q, want %q", res.Stdout, "upkg: 25 777\n")
	}
}

func TestUserConsoleInputExample(t *testing.T) {
	data, err := os.ReadFile("../../examples/io/user_input.up")
	if err != nil {
		t.Fatalf("read user_input.up: %v", err)
	}
	res, err := compiler.RunSourceWithStdin(string(data), "../../examples/io", "2", "Ada\n36\n98.5\nhello console\n")
	if err != nil {
		t.Fatalf("run user_input.up failed: %v", err)
	}
	want := "Name: user: Ada age=36 score=98.5 note=hello console\n"
	if res.Stdout != want {
		t.Fatalf("stdout = %q, want %q", res.Stdout, want)
	}
}

func TestCompilerErrorPathsAndMultiFileLoader(t *testing.T) {
	// 1. Lex / Parse / Type error propagation in CheckSource, CompileSource, BuildSource, RunSource
	if _, _, err := compiler.CheckSource(`func main() { x = $ }`); err == nil {
		t.Fatalf("expected lex error")
	}
	if _, _, err := compiler.CheckSource(`func main( { }`); err == nil {
		t.Fatalf("expected parse error")
	}
	if _, err := compiler.CompileSource(`func main() { x: int = "bad" }`); err == nil {
		t.Fatalf("expected type error in CompileSource")
	}
	if _, err := compiler.BuildSource(`func main() { x: int = "bad" }`, codegen.BuildOptions{OutputPath: filepath.Join(t.TempDir(), "out"), OptLevel: "0"}); err == nil {
		t.Fatalf("expected type error in BuildSource")
	}
	if _, err := compiler.RunSource(`func main() { x: int = "bad" }`, "0"); err == nil {
		t.Fatalf("expected type error in RunSource")
	}

	// 2. Successful BuildSource + execute + CompileSource IR inspection
	src := `func main() { print((3.14159).to_float(2), (5).to_float(1)) }`
	cr, err := compiler.CompileSource(src)
	if err != nil || !strings.Contains(cr.LLVMIR, "@up_format_float") {
		t.Fatalf("CompileSource failed or missing @up_format_float: err=%v", err)
	}
	bin := filepath.Join(t.TempDir(), "prog")
	if _, err := compiler.BuildSource(src, codegen.BuildOptions{OutputPath: bin, OptLevel: "1"}); err != nil {
		t.Fatalf("BuildSource failed: %v", err)
	}
	out, err := exec.Command(bin).CombinedOutput()
	if err != nil || string(out) != "3.14 5.0\n" {
		t.Fatalf("built binary output = %q err=%v", string(out), err)
	}

	// 3. Multi-file module loader rewriting (classes, methods, fields, types, control flow, subdirs)
	dir := t.TempDir()
	sub := filepath.Join(dir, "sub")
	if err := os.MkdirAll(sub, 0755); err != nil {
		t.Fatal(err)
	}
	modCode := `
class Counter {
    val: int = 0
    func init(v: int) { this.val = v }
    func inc(by: int) -> int {
        for i in range(by) {
            if i == 0 { this.val += 1 }
            else { this.val += 1 }
        }
        return this.val
    }
}

func make_counter(start: int) -> Counter {
    c = Counter(start)
    while false { break }
    return c
}
`
	if err := os.WriteFile(filepath.Join(sub, "ctr.up"), []byte(modCode), 0644); err != nil {
		t.Fatal(err)
	}
	mainCode := `
import sub.ctr as c
import { make_counter } from sub.ctr

func main() {
    a = c.Counter(10)
    b = make_counter(20)
    print(a.inc(2), b.inc(3))
}
`
	runOut, err := compiler.RunSourceWithDir(mainCode, dir, "0")
	if err != nil || runOut.Stdout != "12 23\n" {
		t.Fatalf("RunSourceWithDir = %+v err=%v, want 12 23", runOut, err)
	}

	// 4. Missing module error
	if _, _, err := compiler.CheckSourceWithDir(`import no_such_mod
func main() {}`, dir); err == nil {
		t.Fatalf("expected missing module error")
	}
}

func TestUpTestRunnerAndFixedArrayConstraints(t *testing.T) {
	// 1. Fixed-size array[T|N] rejects length-mutating push() and pop()
	_, _, err := compiler.CheckSource(`func main() {
		a: array[int|3] = [1, 2, 3]
		a.push(4)
	}`)
	if err == nil || !strings.Contains(err.Error(), "cannot mutate length of fixed-size array[int|3]") {
		t.Fatalf("expected fixed-size array push rejection, got: %v", err)
	}

	// 2. Parallel `up test` runner: cold compile + warm cache hit + failure detection
	cacheDir := t.TempDir()
	testDir := t.TempDir()
	p1 := filepath.Join(testDir, "a_test.up")
	p2 := filepath.Join(testDir, "b_test.up")
	_ = os.WriteFile(p1, []byte(`
test "arrays and to_bytes" {
    {
        xs: list<int> = [1, 2, 3, 4]
        a: array[int|2] = xs
        assert_eq(len(a), 2)
        assert_eq(a[1], 2)
        assert_eq("hi".to_bytes().to<str>(), "hi")
    }
    assert_no_leak()
}
`), 0644)
	_ = os.WriteFile(p2, []byte(`
test "expected fail" {
    assert_eq(1, 2, "one is not two")
}
test "shorthand pass" => assert_eq(3 * 4, 12)
`), 0644)

	suite1, err := compiler.RunTestSuite([]string{testDir}, compiler.TestOptions{CacheDir: cacheDir, Workers: 4})
	if err != nil {
		t.Fatalf("RunTestSuite cold failed: %v", err)
	}
	if suite1.Passed != 2 || suite1.Failed != 1 || suite1.CacheHits != 0 {
		t.Fatalf("unexpected cold suite result: %+v", suite1)
	}
	// Second run must hit cache for both files!
	suite2, err := compiler.RunTestSuite([]string{testDir}, compiler.TestOptions{CacheDir: cacheDir, Workers: 4})
	if err != nil {
		t.Fatalf("RunTestSuite warm failed: %v", err)
	}
	if suite2.Passed != 2 || suite2.Failed != 1 || suite2.CacheHits != 2 {
		t.Fatalf("expected 2 cache hits on warm run, got: %+v", suite2)
	}
}
