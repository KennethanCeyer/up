package token

import "fmt"

type Pos struct {
	File      string
	Line      int
	Col       int
	Offset    int
	EndOffset int
}

func (p Pos) String() string {
	if p.File != "" {
		return fmt.Sprintf("%s:%d:%d", p.File, p.Line, p.Col)
	}
	return fmt.Sprintf("%d:%d", p.Line, p.Col)
}

type TokenType string

const (
	EOF     TokenType = "EOF"
	ILLEGAL TokenType = "ILLEGAL"

	IDENT  TokenType = "IDENT"
	INT    TokenType = "INT"
	FLOAT  TokenType = "FLOAT"
	STRING  TokenType = "STRING"
	FSTRING TokenType = "FSTRING"
	BYTE    TokenType = "BYTE"

	// Core language keywords
	UP       TokenType = "UP"
	DOWN     TokenType = "DOWN"
	SIDE     TokenType = "SIDE"
	MATCH    TokenType = "MATCH"
	FUNC     TokenType = "FUNC"
	CLASS     TokenType = "CLASS"
	ENUM      TokenType = "ENUM"
	INTERFACE TokenType = "INTERFACE"
	THIS     TokenType = "THIS"
	SUPER    TokenType = "SUPER"
	WHERE    TokenType = "WHERE"
	RETURN   TokenType = "RETURN"
	IF       TokenType = "IF"
	ELSE     TokenType = "ELSE"
	FOR      TokenType = "FOR"
	IN       TokenType = "IN"
	WHILE    TokenType = "WHILE"
	BREAK    TokenType = "BREAK"
	CONTINUE TokenType = "CONTINUE"
	PASS     TokenType = "PASS"
	TRY      TokenType = "TRY"
	CATCH    TokenType = "CATCH"
	FINALLY  TokenType = "FINALLY"
	THROW    TokenType = "THROW"
	OVERRIDE TokenType = "OVERRIDE"
	ABSTRACT TokenType = "ABSTRACT"
	VIRTUAL  TokenType = "VIRTUAL"
	CONST    TokenType = "CONST"
	FREEZE   TokenType = "FREEZE"
	FROM     TokenType = "FROM"
	IMPORT   TokenType = "IMPORT"
	AS       TokenType = "AS"
	WITH     TokenType = "WITH"
	ASSERT   TokenType = "ASSERT"
	NO       TokenType = "NO"
	ATOMIC   TokenType = "ATOMIC"
	WATCH    TokenType = "WATCH"
	PUB      TokenType = "PUB"
	PRIV     TokenType = "PRIV"
	PROT     TokenType = "PROT"
	TYPE     TokenType = "TYPE"
	IS       TokenType = "IS"
	SCOPE    TokenType = "SCOPE"
	TRUE     TokenType = "TRUE"
	FALSE    TokenType = "FALSE"
	NIL      TokenType = "NIL"

	// Arithmetic & assignment
	ADD              TokenType = "+"
	SUB              TokenType = "-"
	MUL              TokenType = "*"
	DIV              TokenType = "/"
	FLOOR_DIV        TokenType = "//"
	POW              TokenType = "**"
	AT               TokenType = "@"
	MOD              TokenType = "%"
	ASSIGN           TokenType = "="
	ADD_ASSIGN       TokenType = "+="
	SUB_ASSIGN       TokenType = "-="
	MUL_ASSIGN       TokenType = "*="
	DIV_ASSIGN       TokenType = "/="
	FLOOR_DIV_ASSIGN TokenType = "//="
	POW_ASSIGN       TokenType = "**="
	MOD_ASSIGN       TokenType = "%="

	// Bitwise
	BIT_AND        TokenType = "&"
	BIT_OR         TokenType = "|"
	BIT_XOR        TokenType = "^"
	BIT_NOT        TokenType = "~"
	SHL            TokenType = "<<"
	SHR            TokenType = ">>"
	BIT_AND_ASSIGN TokenType = "&="
	BIT_OR_ASSIGN  TokenType = "|="
	BIT_XOR_ASSIGN TokenType = "^="
	SHL_ASSIGN     TokenType = "<<="
	SHR_ASSIGN     TokenType = ">>="

	// Comparison & logical
	EQ  TokenType = "=="
	NEQ TokenType = "!="
	LT  TokenType = "<"
	LTE TokenType = "<="
	GT  TokenType = ">"
	GTE TokenType = ">="
	AND TokenType = "&&"
	OR  TokenType = "||"
	NOT TokenType = "!"

	// Delimiters
	LPAREN    TokenType = "("
	RPAREN    TokenType = ")"
	LBRACE    TokenType = "{"
	RBRACE    TokenType = "}"
	LBRACKET  TokenType = "["
	RBRACKET  TokenType = "]"
	COMMA     TokenType = ","
	COLON     TokenType = ":"
	DOT       TokenType = "."
	DOTDOT    TokenType = ".."
	ELLIPSIS  TokenType = "..."
	ARROW     TokenType = "->"
	FAT_ARROW TokenType = "=>"
	QUESTION  TokenType = "?"
	SEMICOLON TokenType = ";"
)

var keywords = map[string]TokenType{
	"up":       UP,
	"down":     DOWN,
	"side":     SIDE,
	"match":    MATCH,
	"func":      FUNC,
	"class":     CLASS,
	"enum":      ENUM,
	"interface": INTERFACE,
	"this":      THIS,
	"super":    SUPER,
	"where":    WHERE,
	"return":   RETURN,
	"if":       IF,
	"else":     ELSE,
	"for":      FOR,
	"in":       IN,
	"while":    WHILE,
	"break":    BREAK,
	"continue": CONTINUE,
	"pass":     PASS,
	"try":      TRY,
	"catch":    CATCH,
	"finally":  FINALLY,
	"throw":    THROW,
	"override": OVERRIDE,
	"abstract": ABSTRACT,
	"virtual":  VIRTUAL,
	"const":    CONST,
	"freeze":   FREEZE,
	"from":     FROM,
	"import":   IMPORT,
	"as":       AS,
	"with":     WITH,
	"assert":   ASSERT,
	"no":       NO,
	"atomic":   ATOMIC,
	"watch":    WATCH,
	"pub":      PUB,
	"priv":     PRIV,
	"prot":     PROT,
	"type":     TYPE,
	"is":       IS,
	"scope":    SCOPE,
	"true":     TRUE,
	"false":    FALSE,
	"nil":      NIL,
}

func LookupIdent(ident string) TokenType {
	if tok, ok := keywords[ident]; ok {
		return tok
	}
	return IDENT
}

type Token struct {
	Type     TokenType
	Value    string
	Pos      Pos
	QuoteLen int
}

func (t Token) String() string {
	return fmt.Sprintf("{Type: %s, Value: %q, Pos: %s}", t.Type, t.Value, t.Pos)
}
