package lexer

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/token"
)

type Lexer struct {
	input  string
	pos    int
	line   int
	col    int
	tokens []token.Token
}

func Tokenize(input string) ([]token.Token, error) {
	l := &Lexer{
		input: input,
		pos:   0,
		line:  1,
		col:   1,
	}
	return l.run()
}

func (l *Lexer) currentPos() token.Pos {
	return token.Pos{Line: l.line, Col: l.col, Offset: l.pos}
}

func (l *Lexer) peek() byte {
	if l.pos >= len(l.input) {
		return 0
	}
	return l.input[l.pos]
}

func (l *Lexer) peekAt(offset int) byte {
	idx := l.pos + offset
	if idx < 0 || idx >= len(l.input) {
		return 0
	}
	return l.input[idx]
}

func (l *Lexer) advance() byte {
	if l.pos >= len(l.input) {
		return 0
	}
	ch := l.input[l.pos]
	l.pos++
	if ch == '\n' {
		l.line++
		l.col = 1
	} else {
		l.col++
	}
	return ch
}

func isAlpha(ch byte) bool {
	return (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || ch == '_'
}

func isDigit(ch byte) bool {
	return ch >= '0' && ch <= '9'
}

func (l *Lexer) run() ([]token.Token, error) {
	for l.pos < len(l.input) {
		ch := l.peek()

		if ch == ' ' || ch == '\t' || ch == '\r' || ch == '\n' {
			l.advance()
			continue
		}

		// Line comment (# ...)
		if ch == '#' {
			l.advance()
			for l.pos < len(l.input) && l.peek() != '\n' {
				l.advance()
			}
			continue
		}

		// Block comment
		if ch == '/' && l.peekAt(1) == '*' {
			startPos := l.currentPos()
			l.advance()
			l.advance()
			closed := false
			for l.pos < len(l.input) {
				if l.peek() == '*' && l.peekAt(1) == '/' {
					l.advance()
					l.advance()
					closed = true
					break
				}
				l.advance()
			}
			if !closed {
				return nil, fmt.Errorf("unterminated block comment at %s", startPos)
			}
			continue
		}

		pos := l.currentPos()

		// Multi-line interpolated template string literal: ```...```
		if ch == '`' && l.peekAt(1) == '`' && l.peekAt(2) == '`' {
			l.advance()
			l.advance()
			l.advance()
			var sb strings.Builder
			closed := false
			for l.pos < len(l.input) {
				if l.peek() == '`' && l.peekAt(1) == '`' && l.peekAt(2) == '`' {
					l.advance()
					l.advance()
					l.advance()
					closed = true
					break
				}
				sb.WriteByte(l.advance())
			}
			if !closed {
				return nil, fmt.Errorf("%s: unterminated multi-line template string", pos)
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  token.FSTRING,
				Value: sb.String(),
				Pos:   pos,
			})
			continue
		}

		// Multi-line string literal: """..."""
		if ch == '"' && l.peekAt(1) == '"' && l.peekAt(2) == '"' {
			l.advance()
			l.advance()
			l.advance()
			var sb strings.Builder
			closed := false
			for l.pos < len(l.input) {
				if l.peek() == '"' && l.peekAt(1) == '"' && l.peekAt(2) == '"' {
					l.advance()
					l.advance()
					l.advance()
					closed = true
					break
				}
				c := l.advance()
				if c == '\\' && l.pos < len(l.input) {
					esc := l.advance()
					switch esc {
					case 'n':
						sb.WriteByte('\n')
					case 't':
						sb.WriteByte('\t')
					case 'r':
						sb.WriteByte('\r')
					case '\\':
						sb.WriteByte('\\')
					case '"':
						sb.WriteByte('"')
					case '0':
						sb.WriteByte(0)
					default:
						sb.WriteByte('\\')
						sb.WriteByte(esc)
					}
					continue
				}
				sb.WriteByte(c)
			}
			if !closed {
				return nil, fmt.Errorf("%s: unterminated multi-line string", pos)
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  token.STRING,
				Value: sb.String(),
				Pos:   pos,
			})
			continue
		}

		// Interpolated format/template string literal: f"hello {name}" or `hello {name=} {tag|upper}`
		if ch == '`' {
			l.advance() // consume '`'
			var sb strings.Builder
			for l.pos < len(l.input) && l.peek() != '`' {
				if l.peek() == '\\' && l.pos+1 < len(l.input) {
					l.advance()
					esc := l.advance()
					switch esc {
					case 'n':
						sb.WriteByte('\n')
					case 't':
						sb.WriteByte('\t')
					case 'r':
						sb.WriteByte('\r')
					case '\\':
						sb.WriteByte('\\')
					case '`':
						sb.WriteByte('`')
					default:
						sb.WriteByte(esc)
					}
					continue
				}
				sb.WriteByte(l.advance())
			}
			if l.pos >= len(l.input) {
				return nil, fmt.Errorf("%s: unterminated template string", pos)
			}
			l.advance() // consume closing '`'
			l.tokens = append(l.tokens, token.Token{
				Type:  token.FSTRING,
				Value: sb.String(),
				Pos:   pos,
			})
			continue
		}
		if ch == 'f' && l.peekAt(1) == '"' {
			l.advance() // consume 'f'
			strVal, err := l.readString(pos)
			if err != nil {
				return nil, err
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  token.FSTRING,
				Value: strVal,
				Pos:   pos,
			})
			continue
		}

		// Identifier or keyword
		if isAlpha(ch) {
			start := l.pos
			for l.pos < len(l.input) && (isAlpha(l.peek()) || isDigit(l.peek())) {
				l.advance()
			}
			lit := l.input[start:l.pos]
			l.tokens = append(l.tokens, token.Token{
				Type:  token.LookupIdent(lit),
				Value: lit,
				Pos:   pos,
			})
			continue
		}

		// Number literal (binary 0b, octal 0o, hex 0x, decimal int or float, supporting `_` separators)
		if isDigit(ch) {
			if ch == '0' && (l.peekAt(1) == 'b' || l.peekAt(1) == 'B' || l.peekAt(1) == 'o' || l.peekAt(1) == 'O' || l.peekAt(1) == 'x' || l.peekAt(1) == 'X') {
				prefix0 := l.advance()
				prefix1 := l.advance()
				var numBuf []byte
				numBuf = append(numBuf, prefix0, prefix1)
				digits := 0
				for l.pos < len(l.input) {
					b := l.peek()
					if b == '_' {
						l.advance()
						continue
					}
					valid := false
					switch prefix1 {
					case 'b', 'B':
						valid = b == '0' || b == '1'
					case 'o', 'O':
						valid = b >= '0' && b <= '7'
					case 'x', 'X':
						valid = (b >= '0' && b <= '9') || (b >= 'a' && b <= 'f') || (b >= 'A' && b <= 'F')
					}
					if !valid {
						break
					}
					numBuf = append(numBuf, l.advance())
					digits++
				}
				if digits == 0 {
					return nil, fmt.Errorf("%s: invalid %c%c integer literal with no digits", pos, prefix0, prefix1)
				}
				l.tokens = append(l.tokens, token.Token{
					Type:  token.INT,
					Value: string(numBuf),
					Pos:   pos,
				})
				continue
			}
			var numBuf []byte
			isFloat := false
			for l.pos < len(l.input) && (isDigit(l.peek()) || l.peek() == '_') {
				b := l.advance()
				if b != '_' {
					numBuf = append(numBuf, b)
				}
			}
			if l.peek() == '.' && isDigit(l.peekAt(1)) {
				isFloat = true
				numBuf = append(numBuf, l.advance())
				for l.pos < len(l.input) && (isDigit(l.peek()) || l.peek() == '_') {
					b := l.advance()
					if b != '_' {
						numBuf = append(numBuf, b)
					}
				}
			}
			if l.peek() == 'e' || l.peek() == 'E' {
				if isDigit(l.peekAt(1)) || ((l.peekAt(1) == '+' || l.peekAt(1) == '-') && isDigit(l.peekAt(2))) {
					isFloat = true
					numBuf = append(numBuf, l.advance())
					if l.peek() == '+' || l.peek() == '-' {
						numBuf = append(numBuf, l.advance())
					}
					for l.pos < len(l.input) && (isDigit(l.peek()) || l.peek() == '_') {
						b := l.advance()
						if b != '_' {
							numBuf = append(numBuf, b)
						}
					}
				}
			}
			tokType := token.INT
			if isFloat {
				tokType = token.FLOAT
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  tokType,
				Value: string(numBuf),
				Pos:   pos,
			})
			continue
		}

		// String literal
		if ch == '"' {
			strVal, err := l.readString(pos)
			if err != nil {
				return nil, err
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  token.STRING,
				Value: strVal,
				Pos:   pos,
			})
			continue
		}

		// Byte literal
		if ch == '\'' {
			bVal, err := l.readByteLiteral(pos)
			if err != nil {
				return nil, err
			}
			l.tokens = append(l.tokens, token.Token{
				Type:  token.BYTE,
				Value: string([]byte{bVal}),
				Pos:   pos,
			})
			continue
		}

		// Three-character operators
		three := string([]byte{ch, l.peekAt(1), l.peekAt(2)})
		if three == "..." {
			l.advance()
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: token.ELLIPSIS, Value: three, Pos: pos})
			continue
		}
		if three == "**=" {
			l.advance()
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: token.POW_ASSIGN, Value: three, Pos: pos})
			continue
		}
		if three == "//=" {
			l.advance()
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: token.FLOOR_DIV_ASSIGN, Value: three, Pos: pos})
			continue
		}
		if three == "<<=" {
			l.advance()
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: token.SHL_ASSIGN, Value: three, Pos: pos})
			continue
		}
		if three == ">>=" {
			l.advance()
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: token.SHR_ASSIGN, Value: three, Pos: pos})
			continue
		}

		// Two-character operators
		two := string([]byte{ch, l.peekAt(1)})
		var twoType token.TokenType
		switch two {
		case "->":
			twoType = token.ARROW
		case "=>":
			twoType = token.FAT_ARROW
		case "+=":
			twoType = token.ADD_ASSIGN
		case "-=":
			twoType = token.SUB_ASSIGN
		case "*=":
			twoType = token.MUL_ASSIGN
		case "/=":
			twoType = token.DIV_ASSIGN
		case "%=":
			twoType = token.MOD_ASSIGN
		case "&=":
			twoType = token.BIT_AND_ASSIGN
		case "|=":
			twoType = token.BIT_OR_ASSIGN
		case "^=":
			twoType = token.BIT_XOR_ASSIGN
		case "<<":
			twoType = token.SHL
		case ">>":
			twoType = token.SHR
		case "==":
			twoType = token.EQ
		case "!=":
			twoType = token.NEQ
		case "<=":
			twoType = token.LTE
		case ">=":
			twoType = token.GTE
		case "&&":
			twoType = token.AND
		case "||":
			twoType = token.OR
		case "**":
			twoType = token.POW
		case "//":
			twoType = token.FLOOR_DIV
		case "..":
			twoType = token.DOTDOT
		}
		if twoType != "" {
			l.advance()
			l.advance()
			l.tokens = append(l.tokens, token.Token{Type: twoType, Value: two, Pos: pos})
			continue
		}

		// Single-character operators and delimiters
		l.advance()
		switch ch {
		case '+':
			l.tokens = append(l.tokens, token.Token{Type: token.ADD, Value: "+", Pos: pos})
		case '-':
			l.tokens = append(l.tokens, token.Token{Type: token.SUB, Value: "-", Pos: pos})
		case '*':
			l.tokens = append(l.tokens, token.Token{Type: token.MUL, Value: "*", Pos: pos})
		case '/':
			l.tokens = append(l.tokens, token.Token{Type: token.DIV, Value: "/", Pos: pos})
		case '%':
			l.tokens = append(l.tokens, token.Token{Type: token.MOD, Value: "%", Pos: pos})
		case '@':
			l.tokens = append(l.tokens, token.Token{Type: token.AT, Value: "@", Pos: pos})
		case '&':
			l.tokens = append(l.tokens, token.Token{Type: token.BIT_AND, Value: "&", Pos: pos})
		case '|':
			l.tokens = append(l.tokens, token.Token{Type: token.BIT_OR, Value: "|", Pos: pos})
		case '^':
			l.tokens = append(l.tokens, token.Token{Type: token.BIT_XOR, Value: "^", Pos: pos})
		case '~':
			l.tokens = append(l.tokens, token.Token{Type: token.BIT_NOT, Value: "~", Pos: pos})
		case '=':
			l.tokens = append(l.tokens, token.Token{Type: token.ASSIGN, Value: "=", Pos: pos})
		case '<':
			l.tokens = append(l.tokens, token.Token{Type: token.LT, Value: "<", Pos: pos})
		case '>':
			l.tokens = append(l.tokens, token.Token{Type: token.GT, Value: ">", Pos: pos})
		case '!':
			l.tokens = append(l.tokens, token.Token{Type: token.NOT, Value: "!", Pos: pos})
		case '(':
			l.tokens = append(l.tokens, token.Token{Type: token.LPAREN, Value: "(", Pos: pos})
		case ')':
			l.tokens = append(l.tokens, token.Token{Type: token.RPAREN, Value: ")", Pos: pos})
		case '{':
			l.tokens = append(l.tokens, token.Token{Type: token.LBRACE, Value: "{", Pos: pos})
		case '}':
			l.tokens = append(l.tokens, token.Token{Type: token.RBRACE, Value: "}", Pos: pos})
		case '[':
			l.tokens = append(l.tokens, token.Token{Type: token.LBRACKET, Value: "[", Pos: pos})
		case ']':
			l.tokens = append(l.tokens, token.Token{Type: token.RBRACKET, Value: "]", Pos: pos})
		case ',':
			l.tokens = append(l.tokens, token.Token{Type: token.COMMA, Value: ",", Pos: pos})
		case ':':
			l.tokens = append(l.tokens, token.Token{Type: token.COLON, Value: ":", Pos: pos})
		case '.':
			l.tokens = append(l.tokens, token.Token{Type: token.DOT, Value: ".", Pos: pos})
		case '?':
			l.tokens = append(l.tokens, token.Token{Type: token.QUESTION, Value: "?", Pos: pos})
		case ';':
			l.tokens = append(l.tokens, token.Token{Type: token.SEMICOLON, Value: ";", Pos: pos})
		default:
			return nil, fmt.Errorf("unexpected character %q at %s", ch, pos)
		}
	}

	l.tokens = append(l.tokens, token.Token{Type: token.EOF, Value: "", Pos: l.currentPos()})
	return l.tokens, nil
}

func (l *Lexer) readString(startPos token.Pos) (string, error) {
	l.advance() // opening "
	var sb strings.Builder
	for l.pos < len(l.input) {
		ch := l.advance()
		if ch == '"' {
			return sb.String(), nil
		}
		if ch == '\\' {
			if l.pos >= len(l.input) {
				return "", fmt.Errorf("unterminated escape sequence in string at %s", startPos)
			}
			esc := l.advance()
			switch esc {
			case 'n':
				sb.WriteByte('\n')
			case 't':
				sb.WriteByte('\t')
			case 'r':
				sb.WriteByte('\r')
			case '\\':
				sb.WriteByte('\\')
			case '"':
				sb.WriteByte('"')
			case '0':
				sb.WriteByte(0)
			default:
				return "", fmt.Errorf("unknown escape sequence \\%c at %s", esc, l.currentPos())
			}
			continue
		}
		sb.WriteByte(ch)
	}
	return "", fmt.Errorf("unterminated string literal at %s", startPos)
}

func (l *Lexer) readByteLiteral(startPos token.Pos) (byte, error) {
	l.advance() // opening '
	if l.pos >= len(l.input) {
		return 0, fmt.Errorf("unterminated byte literal at %s", startPos)
	}
	var val byte
	ch := l.advance()
	if ch == '\\' {
		if l.pos >= len(l.input) {
			return 0, fmt.Errorf("unterminated escape in byte literal at %s", startPos)
		}
		esc := l.advance()
		switch esc {
		case 'n':
			val = '\n'
		case 't':
			val = '\t'
		case 'r':
			val = '\r'
		case '\\':
			val = '\\'
		case '\'':
			val = '\''
		case '0':
			val = 0
		default:
			return 0, fmt.Errorf("unknown byte escape \\%c at %s", esc, l.currentPos())
		}
	} else if ch == '\'' {
		return 0, fmt.Errorf("empty byte literal at %s", startPos)
	} else {
		val = ch
	}
	if l.pos >= len(l.input) || l.advance() != '\'' {
		return 0, fmt.Errorf("unterminated byte literal at %s", startPos)
	}
	return val, nil
}
