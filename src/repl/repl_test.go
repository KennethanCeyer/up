package repl

import (
	"os"
	"strings"
	"testing"
	"time"
)

func TestReplPersistentNativeSession(t *testing.T) {
	sess, err := NewSession("")
	if err != nil {
		t.Fatalf("NewSession failed: %v", err)
	}
	defer sess.Close()

	mustEval := func(code, wantOut string) {
		t.Helper()
		t0 := time.Now()
		res, err := sess.Eval(code)
		dt := time.Since(t0)
		if err != nil {
			t.Fatalf("Eval(%q) error: %v", code, err)
		}
		if res.Stderr != "" {
			t.Fatalf("Eval(%q) unexpected stderr: %q", code, res.Stderr)
		}
		if res.Stdout != wantOut {
			t.Fatalf("Eval(%q) stdout = %q, want %q (took %v)", code, res.Stdout, wantOut, dt)
		}
		t.Logf("REPL turn %-42q -> %q (%v)", code, strings.TrimSpace(res.Stdout), dt)
	}

	// 1. Bare expression auto-print & `_` last result
	mustEval("1 + 2 * 3", "7\n")
	mustEval("_ * 10", "70\n")

	// 2. Persistent variables WITHOUT re-executing previous side effects!
	mustEval("x = 10", "")
	mustEval(`print("once")`, "once\n")
	mustEval("x += 5", "")
	mustEval("x * 2", "30\n") // MUST NOT re-print "once"!

	// 3. Persistent live heap collections across turns
	mustEval("xs = [1, 2, 3]", "")
	mustEval("xs.push(4)", "")
	mustEval("len(xs)", "4\n")
	mustEval("xs[3]", "4\n")

	// 4. Persistent user functions, classes, and interfaces across turns
	mustEval("func triple(n: int) -> int { return n * 3 }", "")
	mustEval("triple(x)", "45\n")
	mustEval("class Point { x: int; y: int }", "")
	mustEval("p = Point(3, 4)", "")
	mustEval("p.x * p.x + p.y * p.y", "25\n")

	// 5. Stdlib imports + Frozen<T>
	mustEval("import math", "")
	mustEval("math.floor(3.9)", "3\n")
	mustEval("fx = freeze(99)", "")
	mustEval(":type fx", "Frozen<int>\n")

	// 6. Runtime exception recovery keeps session alive and preserves `x`!
	res, err := sess.Eval(`throw Error(404, "missing")`)
	if err != nil {
		t.Fatalf("Eval throw failed: %v", err)
	}
	if !strings.Contains(res.Stderr, "RuntimeError (404): missing") {
		t.Fatalf("expected caught RuntimeError in stderr, got %q", res.Stderr)
	}
	mustEval("x + 1", "16\n")

	// 7. Meta commands (:vars, :funcs, :reset)
	varsRes, _ := sess.Eval(":vars")
	if !strings.Contains(varsRes.Stdout, "x") || !strings.Contains(varsRes.Stdout, "Frozen<int>") {
		t.Fatalf(":vars missing expected bindings: %q", varsRes.Stdout)
	}
	mustEval(":reset", "session reset\n")
	errRes, _ := sess.Eval("x")
	if !strings.Contains(errRes.Stderr, "undefined variable x") {
		t.Fatalf("expected x undefined after :reset, got %q", errRes.Stderr)
	}
}

func TestReplMetaCommandsCompletionContinuationAndPiped(t *testing.T) {
	sess, err := NewSession("")
	if err != nil {
		t.Fatalf("NewSession failed: %v", err)
	}
	defer sess.Close()

	// NeedsMoreInput balance checks
	if !NeedsMoreInput("func foo(x: int) {") {
		t.Fatalf("expected unclosed brace to need more input")
	}
	if !NeedsMoreInput("x = (1 + 2") {
		t.Fatalf("expected unclosed paren to need more input")
	}
	if !NeedsMoreInput("xs = [1, 2") {
		t.Fatalf("expected unclosed bracket to need more input")
	}
	if NeedsMoreInput("x = 1 + 2") {
		t.Fatalf("complete line should not need more input")
	}
	if NeedsMoreInput(`s = "{not open}" # {comment`) {
		t.Fatalf("string/comment braces should not trigger continuation")
	}

	// Meta commands: :help, :ir, :funcs, :type error, :load, unknown meta, syntax/type error
	if r, _ := sess.Eval(":help"); !strings.Contains(r.Stdout, ":type") {
		t.Fatalf(":help output unexpected: %q", r.Stdout)
	}
	_, _ = sess.Eval("func sq(n: int) -> int => n * n")
	if r, _ := sess.Eval(":funcs"); !strings.Contains(r.Stdout, "sq") {
		t.Fatalf(":funcs missing sq: %q", r.Stdout)
	}
	if r, _ := sess.Eval(":ir sq(4)"); !strings.Contains(r.Stdout, "define") {
		t.Fatalf(":ir missing LLVM IR: stdout=%q stderr=%q", r.Stdout, r.Stderr)
	}
	if r, _ := sess.Eval(":unknown"); !strings.Contains(r.Stderr, "unknown command") {
		t.Fatalf("expected unknown command error, got %+v", r)
	}
	if r, _ := sess.Eval("x = $"); r.Stderr == "" {
		t.Fatalf("expected lexer error in stderr")
	}
	if r, _ := sess.Eval("func ("); r.Stderr == "" {
		t.Fatalf("expected parse error in stderr")
	}

	// Completion
	_, _ = sess.Eval("myvar = 123")
	c1 := sess.Complete("myv")
	if len(c1) == 0 || c1[0] != "myvar" {
		t.Fatalf("Complete(myv) = %v", c1)
	}
	c2 := sess.Complete(":h")
	if len(c2) == 0 || c2[0] != ":help" {
		t.Fatalf("Complete(:h) = %v", c2)
	}
	c3 := sess.Complete("sq")
	if len(c3) == 0 {
		t.Fatalf("Complete(sq) empty")
	}

	// :load file (with main stripped)
	tmpFile := t.TempDir() + "/lib.up"
	_ = os.WriteFile(tmpFile, []byte("func add7(n: int) -> int { return n + 7 }\nfunc main() { print(0) }\n"), 0644)
	if r, _ := sess.Eval(":load " + tmpFile); r.Stderr != "" {
		t.Fatalf(":load failed: %+v", r)
	}
	if r, _ := sess.Eval("add7(5)"); r.Stdout != "12\n" {
		t.Fatalf("add7(5) = %q, want 12\\n", r.Stdout)
	}
	if r, _ := sess.Eval(":load /nonexistent/file.up"); r.Stderr == "" {
		t.Fatalf("expected error loading nonexistent file")
	}

	// Piped loop smoke test + history helpers
	var outBuf strings.Builder
	in := strings.NewReader("a = 4\na * 5\n:quit\n")
	if err := runPipedLoop(sess, in, &outBuf, &outBuf); err != nil {
		t.Fatalf("runPipedLoop failed: %v", err)
	}
	if !strings.Contains(outBuf.String(), "20") {
		t.Fatalf("runPipedLoop output missing 20: %q", outBuf.String())
	}
	histFile := t.TempDir() + "/hist"
	appendHistory(histFile, "x = 1")
	appendHistory(histFile, "y = 2")
	hist := loadHistory(histFile)
	if len(hist) != 2 || hist[0] != "x = 1" || hist[1] != "y = 2" {
		t.Fatalf("unexpected history: %v", hist)
	}
}
