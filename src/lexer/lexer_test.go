package lexer

import (
	"testing"

	"github.com/KennethanCeyer/up/src/token"
)

func TestTokenizePrimitivesAndOperators(t *testing.T) {
	src := `
# line comment
/* block
   comment */
const pi: float = 3.14_15
ch = 'A'
msg = "hi\n\"up\""
ok = true && !false || nil == nil
x += 10_000 % 3 ** 2 // 2
d = a @ b
`
	toks, err := Tokenize(src)
	if err != nil {
		t.Fatalf("unexpected lexer error: %v", err)
	}

	want := []token.TokenType{
		token.CONST, token.IDENT, token.COLON, token.IDENT, token.ASSIGN, token.FLOAT,
		token.IDENT, token.ASSIGN, token.BYTE,
		token.IDENT, token.ASSIGN, token.STRING,
		token.IDENT, token.ASSIGN, token.TRUE, token.AND, token.NOT, token.FALSE, token.OR, token.NIL, token.EQ, token.NIL,
		token.IDENT, token.ADD_ASSIGN, token.INT, token.MOD, token.INT, token.POW, token.INT, token.FLOOR_DIV, token.INT,
		token.IDENT, token.ASSIGN, token.IDENT, token.AT, token.IDENT,
		token.EOF,
	}
	if len(toks) != len(want) {
		t.Fatalf("token count mismatch: got %d, want %d\ntokens: %v", len(toks), len(want), toks)
	}
	for i, w := range want {
		if toks[i].Type != w {
			t.Errorf("token[%d]: got %s (%q), want %s", i, toks[i].Type, toks[i].Value, w)
		}
	}
	if toks[8].Value != "A" {
		t.Errorf("byte literal value = %q, want %q", toks[8].Value, "A")
	}
	if toks[11].Value != "hi\n\"up\"" {
		t.Errorf("string literal value = %q, want %q", toks[11].Value, "hi\n\"up\"")
	}
}

func TestTokenizeAllOperatorsEscapesRadicesAndTemplates(t *testing.T) {
	src := `
a = 0b1010_0101 + 0o77_1 + 0xFF_0A + 1.5e-3 + 2E+4
b1 = '\n'
b2 = '\t'
b3 = '\r'
b4 = '\0'
b5 = '\\'
b6 = '\''
s = "a\tb\rc\0d\\e\"f"
f1 = ` + "`val={a=} {s|upper}`" + `
f2 = ` + "`raw={a}\\n\\t\\r\\\\\\`\\z`" + `
x -= 1; x *= 2; x /= 3; x %= 4; x **= 2; x //= 2
x &= 5; x |= 6; x ^= 7; x <<= 1; x >>= 2
y = (x != 0) && (x <= 1) || (x >= 2) || (x < 3) || (x > 4)
z = (x & 1) | (x ^ 2) | (~x) | (x << 1) | (x >> 1)
r = 1..10
sp = ...xs
fn = (k: int) -> int => k
q = a ? b : c
w = [1, 2]
m = {a: 1}
`
	toks, err := Tokenize(src)
	if err != nil {
		t.Fatalf("unexpected lexer error: %v", err)
	}
	if len(toks) < 60 {
		t.Fatalf("expected many tokens, got %d", len(toks))
	}
	// Verify byte escape values
	var byteVals []string
	for _, tk := range toks {
		if tk.Type == token.BYTE {
			byteVals = append(byteVals, tk.Value)
		}
	}
	wantBytes := []string{"\n", "\t", "\r", "\x00", "\\", "'"}
	if len(byteVals) != len(wantBytes) {
		t.Fatalf("byte count=%d want %d (%v)", len(byteVals), len(wantBytes), byteVals)
	}
	for i, w := range wantBytes {
		if byteVals[i] != w {
			t.Errorf("byte[%d]=%q want %q", i, byteVals[i], w)
		}
	}
}

func TestLexerErrors(t *testing.T) {
	cases := []string{
		`"unterminated`,
		`"unterminated\`,
		`'`,
		`'a`,
		`'\`,
		`''`,
		`/* unterminated`,
		`f"unterminated`,
		`f"hello {x}"`,
		`f"""item={n}"""`,
		"`unterminated",
		`$`,
		`"\q"`,
		`'\x'`,
		`0b`,
		`0b12`,
		`0o`,
		`0o8`,
		`0x`,
		`0x1g`,
		`'ab'`,
	}
	for _, src := range cases {
		if _, err := Tokenize(src); err == nil {
			t.Errorf("expected lexer error for %q, got nil", src)
		}
	}
}
