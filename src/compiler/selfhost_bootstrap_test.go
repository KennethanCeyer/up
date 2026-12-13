package compiler_test

import (
	"crypto/sha256"
	"encoding/hex"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/compiler"
)

func sha256File(t *testing.T, p string) string {
	t.Helper()
	b, err := os.ReadFile(p)
	if err != nil {
		t.Fatalf("read %s: %v", p, err)
	}
	sum := sha256.Sum256(b)
	return hex.EncodeToString(sum[:])
}

func TestSelfHostThreeStageBootstrap(t *testing.T) {
	root := filepath.Join("..", "..")
	srcPath := filepath.Join(root, "selfhost", "upc.up")
	if _, err := os.Stat(srcPath); err != nil {
		t.Fatalf("missing selfhost compiler %s: %v", srcPath, err)
	}

	tmp := t.TempDir()
	upc1 := filepath.Join(tmp, "upc1")
	upc2 := filepath.Join(tmp, "upc2")
	upc3 := filepath.Join(tmp, "upc3")
	stage2LL := filepath.Join(tmp, "stage2.ll")
	stage3LL := filepath.Join(tmp, "stage3.ll")

	// Stage 0 (Go bootstrap compiler) -> Stage 1 native compiler (upc1)
	srcBytes, err := os.ReadFile(srcPath)
	if err != nil {
		t.Fatalf("read selfhost source: %v", err)
	}
	if _, err := compiler.BuildSourceWithDir(string(srcBytes), filepath.Dir(srcPath), codegen.BuildOptions{
		OutputPath: upc1,
		OptLevel:   "2",
	}); err != nil {
		t.Fatalf("stage 0 -> upc1 failed: %v", err)
	}

	// Stage 1 (upc1) -> stage2.ll and Stage 2 native compiler (upc2)
	if out, err := exec.Command(upc1, "check", srcPath).CombinedOutput(); err != nil {
		t.Fatalf("upc1 check failed: %v\n%s", err, string(out))
	}
	if out, err := exec.Command(upc1, "emit-llvm", srcPath, "-o", stage2LL).CombinedOutput(); err != nil {
		t.Fatalf("upc1 emit-llvm failed: %v\n%s", err, string(out))
	}
	if out, err := exec.Command(upc1, "build", "-O2", "-o", upc2, srcPath).CombinedOutput(); err != nil {
		t.Fatalf("upc1 -> upc2 failed: %v\n%s", err, string(out))
	}

	// Stage 2 (upc2) -> stage3.ll and Stage 3 native compiler (upc3)
	if out, err := exec.Command(upc2, "emit-llvm", srcPath, "-o", stage3LL).CombinedOutput(); err != nil {
		t.Fatalf("upc2 emit-llvm failed: %v\n%s", err, string(out))
	}
	if out, err := exec.Command(upc2, "build", "-O2", "-o", upc3, srcPath).CombinedOutput(); err != nil {
		t.Fatalf("upc2 -> upc3 failed: %v\n%s", err, string(out))
	}

	// Fixed-point verification: stage2.ll and stage3.ll must be bit-for-bit identical
	h2 := sha256File(t, stage2LL)
	h3 := sha256File(t, stage3LL)
	if h2 != h3 {
		t.Fatalf("bootstrap fixed-point mismatch: stage2.ll=%s != stage3.ll=%s", h2, h3)
	}
	t.Logf("3-stage bootstrap fixed point verified: sha256=%s", h2)

	// Verify Stage 3 compiler runs concurrent `up`/`down` tests cleanly
	t1 := filepath.Join(tmp, "t1.up")
	t2 := filepath.Join(tmp, "t2.up")
	if err := os.WriteFile(t1, []byte("test \"arith\" {\n    assert 6 * 7 == 42\n}\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(t2, []byte("func fib(n: int) -> int {\n    if n <= 1 { return n }\n    return fib(n - 1) + fib(n - 2)\n}\ntest \"flow_fib\" {\n    f = up fib(18)\n    r = down f\n    assert r == 2584\n}\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	out, err := exec.Command(upc3, "test", t1, t2).CombinedOutput()
	if err != nil {
		t.Fatalf("upc3 parallel test failed: %v\n%s", err, string(out))
	}
	s := string(out)
	if !strings.Contains(s, "PASS  arith") || !strings.Contains(s, "PASS  flow_fib") {
		t.Fatalf("unexpected upc3 test output:\n%s", s)
	}
}

func TestSelfHostSrcUpThreeStageBootstrap(t *testing.T) {
	root := filepath.Join("..", "..")
	srcPath := filepath.Join(root, "src_up", "main.up")
	if _, err := os.Stat(srcPath); err != nil {
		t.Fatalf("missing src_up compiler %s: %v", srcPath, err)
	}

	tmp := t.TempDir()
	up1 := filepath.Join(tmp, "up1")
	up2 := filepath.Join(tmp, "up2")
	up3 := filepath.Join(tmp, "up3")
	stage2LL := filepath.Join(tmp, "stage2.ll")
	stage3LL := filepath.Join(tmp, "stage3.ll")

	srcBytes, err := os.ReadFile(srcPath)
	if err != nil {
		t.Fatalf("read src_up main: %v", err)
	}
	if _, err := compiler.BuildSourceWithDir(string(srcBytes), filepath.Dir(srcPath), codegen.BuildOptions{
		OutputPath: up1,
		OptLevel:   "2",
	}); err != nil {
		t.Fatalf("stage 0 -> up1 failed: %v", err)
	}

	run := func(bin string, args ...string) {
		cmd := exec.Command(bin, args...)
		cmd.Dir = root
		if out, err := cmd.CombinedOutput(); err != nil {
			t.Fatalf("%s %v failed: %v\n%s", bin, args, err, string(out))
		}
	}

	run(up1, "emit-llvm", "-o", stage2LL, "src_up/main.up")
	run(up1, "build", "-O2", "--no-cache", "-o", up2, "src_up/main.up")
	run(up2, "emit-llvm", "-o", stage3LL, "src_up/main.up")
	run(up2, "build", "-O2", "--no-cache", "-o", up3, "src_up/main.up")

	h2 := sha256File(t, stage2LL)
	h3 := sha256File(t, stage3LL)
	if h2 != h3 {
		t.Fatalf("src_up bootstrap IR fixed-point mismatch: stage2.ll=%s != stage3.ll=%s", h2, h3)
	}
	b2 := sha256File(t, up2)
	b3 := sha256File(t, up3)
	if b2 != b3 {
		t.Fatalf("src_up bootstrap binary fixed-point mismatch: up2=%s != up3=%s", b2, b3)
	}
	t.Logf("src_up 3-stage fixed point verified: ir=%s bin=%s", h2, b2)
}
