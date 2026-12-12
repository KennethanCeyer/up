package token

import (
	"strings"
	"testing"
)

func TestTokenAndPosStringAndKeywords(t *testing.T) {
	pos := Pos{Line: 3, Col: 7}
	if pos.String() != "3:7" {
		t.Fatalf("Pos.String() = %q, want 3:7", pos.String())
	}
	tok := Token{Type: FUNC, Value: "func", Pos: pos}
	s := tok.String()
	if !strings.Contains(s, "FUNC") || !strings.Contains(s, "func") || !strings.Contains(s, "3:7") {
		t.Fatalf("unexpected Token.String(): %q", s)
	}
	if LookupIdent("func") != FUNC {
		t.Fatalf("LookupIdent(func) != FUNC")
	}
	if LookupIdent("abstract") != ABSTRACT {
		t.Fatalf("LookupIdent(abstract) != ABSTRACT")
	}
	if LookupIdent("virtual") != VIRTUAL {
		t.Fatalf("LookupIdent(virtual) != VIRTUAL")
	}
	if LookupIdent("interface") != INTERFACE {
		t.Fatalf("LookupIdent(interface) != INTERFACE")
	}
	if LookupIdent("not_a_keyword") != IDENT {
		t.Fatalf("LookupIdent(not_a_keyword) != IDENT")
	}
}
