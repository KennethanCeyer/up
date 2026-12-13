package diag_test

import (
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/compiler"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/token"
)

func TestComputeLineColUnicodeAndUTF16(t *testing.T) {
	// Korean (3 UTF-8 bytes = 1 code point, 1 UTF-16 unit)
	srcKr := "func main() {\n    print(\"한글\", missingValue)\n}\n"
	offKr := strings.Index(srcKr, "missingValue")
	l1, c1, u16 := diag.ComputeLineCol(srcKr, offKr)
	if l1 != 2 || c1 != 17 || u16 != 16 {
		t.Fatalf("korean pos: got (%d, %d, u16=%d), want (2, 17, u16=16)", l1, c1, u16)
	}

	// Emoji (4 UTF-8 bytes = 1 code point, 2 UTF-16 surrogate units)
	srcEm := "func main() {\n    print(\"😀\", missingValue)\n}\n"
	offEm := strings.Index(srcEm, "missingValue")
	l2, c2, u16e := diag.ComputeLineCol(srcEm, offEm)
	if l2 != 2 || c2 != 16 || u16e != 16 {
		t.Fatalf("emoji pos: got (%d, %d, u16=%d), want (2, 16, u16=16)", l2, c2, u16e)
	}
}

func TestRenderCLICaretAndHelp(t *testing.T) {
	src := "func main() {\n    total = 42\n    print(totla)\n}\n"
	off := strings.Index(src, "totla")
	d := diag.Diagnostic{
		Code:       "E_UNDEFINED_NAME",
		Message:    "undefined variable totla",
		Help:       "did you mean `total` (defined at line 2)?",
		Pos:        token.Pos{File: "main.up", Line: 3, Col: 11, Offset: off, EndOffset: off + 5},
		RelatedPos: token.Pos{File: "main.up", Line: 2, Col: 5},
		RelatedMsg: "`total` defined here",
	}
	out := diag.RenderCLI(d, map[string]string{"main.up": src})
	for _, want := range []string{
		"error[E_UNDEFINED_NAME]: undefined variable totla",
		"--> main.up:3:11",
		"3 |     print(totla)",
		"^~~~~",
		"note: `total` defined here (main.up:2:5)",
		"help: did you mean `total` (defined at line 2)?",
	} {
		if !strings.Contains(out, want) {
			t.Errorf("RenderCLI missing %q in:\n%s", want, out)
		}
	}
}

func TestCompilerDiagnosticsAllAuditProbesAndFixedCounterparts(t *testing.T) {
	cases := []struct {
		name     string
		bad      string
		wantCode string
		wantLoc  string
		wantSub  string
		fixed    string
	}{
		{
			name:     "f_triple_assign",
			bad:      "func main() {\n    n = 42\n    s = f\"\"\"item={n}\"\"\"\n    print(s)\n}\n",
			wantCode: "E_DEPRECATED_FSTRING",
			wantLoc:  ":3:9",
			wantSub:  "help:",
			fixed:    "func main() {\n    n = 42\n    s = ```item={n}```\n    print(s)\n}\n",
		},
		{
			name:     "f_simple",
			bad:      "func main() {\n    n = 42\n    print(f\"item={n}\")\n}\n",
			wantCode: "E_DEPRECATED_FSTRING",
			wantLoc:  ":3:11",
			wantSub:  "help:",
			fixed:    "func main() {\n    n = 42\n    print(`item={n}`)\n}\n",
		},
		{
			name:     "adjacent_string_literals",
			bad:      "func main() {\n    s = \"a\" \"b\"\n    print(s)\n}\n",
			wantCode: "E_ADJACENT_LITERAL",
			wantLoc:  ":2:13",
			wantSub:  "help:",
			fixed:    "func main() {\n    s = \"a\" + \"b\"\n    print(s)\n}\n",
		},
		{
			name:     "invalid_char",
			bad:      "func main() {\n    print($42)\n}\n",
			wantCode: "E_INVALID_CHAR",
			wantLoc:  ":2:11",
			wantSub:  "^",
			fixed:    "func main() {\n    print(42)\n}\n",
		},
		{
			name:     "invalid_hex",
			bad:      "func main() {\n    print(0x)\n}\n",
			wantCode: "E_INVALID_NUMBER",
			wantLoc:  ":2:11",
			wantSub:  "help:",
			fixed:    "func main() {\n    print(0x10)\n}\n",
		},
		{
			name:     "bad_binary",
			bad:      "func main() {\n    print(0b12)\n}\n",
			wantCode: "E_INVALID_NUMBER",
			wantLoc:  ":2:11",
			wantSub:  "help:",
			fixed:    "func main() {\n    print(0b10)\n}\n",
		},
		{
			name:     "open_block_comment",
			bad:      "func main() {\n    print(42)\n}\n/* missing end\n",
			wantCode: "E_UNTERMINATED_COMMENT",
			wantLoc:  ":4:1",
			wantSub:  "help:",
			fixed:    "func main() {\n    print(42)\n}\n/* closed */\n",
		},
		{
			name:     "template_unclosed",
			bad:      "func main() {\n    x = 42\n    print(`value={x`)\n}\n",
			wantCode: "E_UNTERMINATED_INTERP",
			wantLoc:  ":3:18",
			wantSub:  "help:",
			fixed:    "func main() {\n    x = 42\n    print(`value={x}`)\n}\n",
		},
		{
			name:     "undefined_name_typo",
			bad:      "func main() {\n    total = 42\n    print(totla)\n}\n",
			wantCode: "E_UNDEFINED_NAME",
			wantLoc:  ":3:11",
			wantSub:  "did you mean `total`",
			fixed:    "func main() {\n    total = 42\n    print(total)\n}\n",
		},
		{
			name:     "unknown_field_typo",
			bad:      "class Box {\n    value: int\n}\nfunc main() {\n    b = Box(1)\n    print(b.vaule)\n}\n",
			wantCode: "E_UNDEFINED_FIELD",
			wantLoc:  ":6:13",
			wantSub:  "did you mean `.value`",
			fixed:    "class Box {\n    value: int\n}\nfunc main() {\n    b = Box(1)\n    print(b.value)\n}\n",
		},
		{
			name:     "unknown_enum_typo",
			bad:      "enum Color { Red, Blue }\nfunc main() {\n    c = Color.Bleu\n    print(c)\n}\n",
			wantCode: "E_UNDEFINED_ENUM",
			wantLoc:  ":3:15",
			wantSub:  "did you mean `Color.Blue`",
			fixed:    "enum Color { Red, Blue }\nfunc main() {\n    c = Color.Blue\n    print(c)\n}\n",
		},
		{
			name:     "type_int_mismatch",
			bad:      "func main() {\n    amount: int = \"oops\"\n    print(amount)\n}\n",
			wantCode: "E_TYPE_MISMATCH",
			wantLoc:  ":2:19",
			wantSub:  "^~~~~~",
			fixed:    "func main() {\n    amount: int = 42\n    print(amount)\n}\n",
		},
		{
			name:     "bad_argument_type",
			bad:      "func twice(x: int) -> int { return x * 2 }\nfunc main() {\n    print(twice(\"x\"))\n}\n",
			wantCode: "E_INVALID_ARG_TYPE",
			wantLoc:  ":3:17",
			wantSub:  "help:",
			fixed:    "func twice(x: int) -> int { return x * 2 }\nfunc main() {\n    print(twice(3))\n}\n",
		},
		{
			name:     "arity_mismatch",
			bad:      "func twice(x: int) -> int { return x * 2 }\nfunc main() {\n    print(twice())\n}\n",
			wantCode: "E_ARITY_MISMATCH",
			wantLoc:  ":3:11",
			wantSub:  "help:",
			fixed:    "func twice(x: int) -> int { return x * 2 }\nfunc main() {\n    print(twice(3))\n}\n",
		},
		{
			name:     "string_type_help",
			bad:      "func main() {\n    name: string = \"up\"\n    print(name)\n}\n",
			wantCode: "E_UNKNOWN_TYPE",
			wantLoc:  ":2:11",
			wantSub:  "use `str`",
			fixed:    "func main() {\n    name: str = \"up\"\n    print(name)\n}\n",
		},
		{
			name:     "borrow_mut",
			bad:      "func main() {\n    xs = [1, 2, 3]\n    v = xs.readN(0, 2)\n    xs[0] = 9\n    print(v[0])\n}\n",
			wantCode: "E_BORROW_MUT",
			wantLoc:  ":4:5",
			wantSub:  "help:",
			fixed:    "func main() {\n    xs = [1, 2, 3]\n    v = xs.readN(0, 2)\n    print(v[0])\n    xs[0] = 9\n}\n",
		},
		{
			name:     "borrow_escape",
			bad:      "func bad() -> Span<int> {\n    xs = [1, 2, 3]\n    return xs.readN(0, 2)\n}\nfunc main() { print(bad()[0]) }\n",
			wantCode: "E_BORROW_ESCAPE",
			wantLoc:  ":3:",
			wantSub:  "help:",
			fixed:    "func ok() -> list<int> {\n    xs = [1, 2, 3]\n    return xs.readN(0, 2).toList()\n}\nfunc main() { print(ok()[0]) }\n",
		},
		{
			name:     "multiline_interpolation_position",
			bad:      "func main() {\n    x = 1\n    s = ```\nline2 {missingVar}\n```\n    print(s)\n}\n",
			wantCode: "E_UNDEFINED_NAME",
			wantLoc:  ":4:8",
			wantSub:  "^~~~~~~~~~",
			fixed:    "func main() {\n    x = 1\n    s = ```\nline2 {x}\n```\n    print(s)\n}\n",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, _, err := compiler.CheckSourceWithFile(tc.bad, tc.name+".up", "")
			if err == nil {
				t.Fatalf("expected error %s, got nil", tc.wantCode)
			}
			msg := err.Error()
			if !strings.Contains(msg, tc.wantCode) {
				t.Errorf("missing error code %q in:\n%s", tc.wantCode, msg)
			}
			if !strings.Contains(msg, tc.wantLoc) {
				t.Errorf("missing location %q in:\n%s", tc.wantLoc, msg)
			}
			if !strings.Contains(msg, "^") {
				t.Errorf("missing caret underline in:\n%s", msg)
			}
			if tc.wantSub != "" && !strings.Contains(msg, tc.wantSub) {
				t.Errorf("missing %q in:\n%s", tc.wantSub, msg)
			}
			// Verify fixed counterpart passes check cleanly
			if _, _, err2 := compiler.CheckSourceWithFile(tc.fixed, tc.name+"_fixed.up", ""); err2 != nil {
				t.Errorf("expected fixed counterpart to pass check, got:\n%v", err2)
			}
		})
	}
}
