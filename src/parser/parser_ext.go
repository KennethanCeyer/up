package parser

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/token"
)

func (p *Parser) parseTryStmt() *ast.TryStmt {
	tryTok := p.advance()
	body := p.parseBlockOrArrow(false)
	ts := &ast.TryStmt{
		Body: body,
		Pos:  tryTok.Pos,
	}

	if p.cur().Type == token.CATCH {
		p.advance()
		if p.cur().Type == token.IDENT {
			ts.CatchVar = p.advance().Value
			ts.CatchBody = p.parseBlockOrArrow(false)
		} else if p.cur().Type == token.LBRACE {
			// Pattern-matching catch block: `catch { 404 => ...; 500..599 => ...; "timeout" => ...; e if ... => ...; _ => ... }`
			p.advance() // consume '{'
			for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
				p.skipSemicolons()
				if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
					break
				}
				armPos := p.cur().Pos
				arm := &ast.MatchArm{Pos: armPos}
				if p.cur().Type == token.IDENT && p.cur().Value == "_" && (p.peek(1).Type == token.FAT_ARROW || p.peek(1).Type == token.IF) {
					p.advance()
					arm.IsWildcard = true
				} else if p.cur().Type == token.IDENT && (p.peek(1).Type == token.FAT_ARROW || p.peek(1).Type == token.IF) {
					arm.BindName = p.advance().Value
					arm.IsWildcard = true
				} else {
					arm.Patterns = append(arm.Patterns, p.parseMatchPattern())
					for p.cur().Type == token.COMMA {
						p.advance()
						arm.Patterns = append(arm.Patterns, p.parseMatchPattern())
					}
				}
				if p.cur().Type == token.IF {
					p.advance()
					arm.Guard = p.parseExpr()
				}
				if _, ok := p.expect(token.FAT_ARROW); !ok {
					p.advance()
					continue
				}
				if p.cur().Type == token.LBRACE {
					arm.Body = p.parseBlock(false)
				} else {
					arm.Body = p.parseStmt()
				}
				ts.CatchArms = append(ts.CatchArms, arm)
				p.skipSemicolons()
			}
			p.expect(token.RBRACE)
		} else {
			p.errorf(p.cur().Pos, "expected catch variable or '{' after 'catch'")
		}
	}

	if p.cur().Type == token.FINALLY {
		p.advance()
		ts.Finally = p.parseBlockOrArrow(false)
	}

	if ts.CatchBody == nil && len(ts.CatchArms) == 0 && ts.Finally == nil {
		p.errorf(tryTok.Pos, "try statement must have a catch or finally block")
	}

	return ts
}

func advancePosByText(base token.Pos, text string) token.Pos {
	p := base
	for idx := 0; idx < len(text); idx++ {
		ch := text[idx]
		p.Offset++
		if ch == '\n' {
			p.Line++
			p.Col = 1
		} else if ch != '\r' && (ch&0xC0) != 0x80 {
			p.Col++
		}
	}
	p.EndOffset = p.Offset
	return p
}

func (p *Parser) parseFString(raw string, pos token.Pos, quoteLen int) *ast.FStringExpr {
	if quoteLen <= 0 {
		quoteLen = 1
	}
	contentBase := pos
	contentBase.Offset += quoteLen
	contentBase.Col += quoteLen
	contentBase.EndOffset = contentBase.Offset

	fs := &ast.FStringExpr{Pos: pos}
	var lit strings.Builder
	flushLit := func() {
		if lit.Len() > 0 {
			fs.Parts = append(fs.Parts, ast.FStringPart{IsExpr: false, Literal: lit.String()})
			lit.Reset()
		}
	}

	i := 0
	for i < len(raw) {
		ch := raw[i]
		if ch == '{' {
			if i+1 < len(raw) && raw[i+1] == '{' {
				lit.WriteByte('{')
				i += 2
				continue
			}
			flushLit()
			openBraceIdx := i
			bracePos := advancePosByText(contentBase, raw[:openBraceIdx])
			bracePos.EndOffset = bracePos.Offset + 1
			i++ // consume '{'
			depth := 1
			start := i
			for i < len(raw) && depth > 0 {
				if raw[i] == '{' {
					depth++
				} else if raw[i] == '}' {
					depth--
					if depth == 0 {
						break
					}
				}
				i++
			}
			if depth != 0 {
				p.errorDiag("E_UNTERMINATED_INTERP", bracePos, "unterminated '{' in template string", "add a closing '}' or escape a literal brace with '{{'")
				break
			}
			closeBraceIdx := i
			inner := raw[start:closeBraceIdx]
			i++ // consume '}'

			trimLead := 0
			for trimLead < len(inner) && (inner[trimLead] == ' ' || inner[trimLead] == '\t' || inner[trimLead] == '\r' || inner[trimLead] == '\n') {
				trimLead++
			}
			exprStartPos := advancePosByText(contentBase, raw[:start+trimLead])
			closePos := advancePosByText(contentBase, raw[:closeBraceIdx])
			closePos.EndOffset = closePos.Offset + 1

			exprSrc := strings.TrimSpace(inner)
			spec := ""
			var filters []ast.FStringFilter
			debugPrefix := ""

			// 1. Extract trailing template filters: `{expr|upper|trim}` or `{expr|default("N/A")}`
			exprSrc, filters = splitTemplateFilters(exprSrc)

			// 2. Find top-level ':' for format specifier (ignoring ':' inside strings/parens/brackets/braces)
			pDepth := 0
			bDepth := 0
			cDepth := 0
			inStr := false
			for j := 0; j < len(exprSrc); j++ {
				c := exprSrc[j]
				if c == '"' && (j == 0 || exprSrc[j-1] != '\\') {
					inStr = !inStr
					continue
				}
				if inStr {
					continue
				}
				switch c {
				case '(':
					pDepth++
				case ')':
					pDepth--
				case '[':
					bDepth++
				case ']':
					bDepth--
				case '{':
					cDepth++
				case '}':
					cDepth--
				case ':':
					if pDepth == 0 && bDepth == 0 && cDepth == 0 {
						spec = strings.TrimSpace(exprSrc[j+1:])
						exprSrc = strings.TrimSpace(exprSrc[:j])
						j = len(exprSrc) // break
					}
				}
			}

			// 3. Support debug interpolation `{a=}` / `{a + 1=}` (trailing '=' not part of ==, !=, <=, >=)
			if len(exprSrc) >= 2 && exprSrc[len(exprSrc)-1] == '=' {
				prevCh := exprSrc[len(exprSrc)-2]
				if prevCh != '=' && prevCh != '!' && prevCh != '<' && prevCh != '>' {
					rawExprLabel := strings.TrimSpace(exprSrc[:len(exprSrc)-1])
					debugPrefix = rawExprLabel + "="
					exprSrc = rawExprLabel
				}
			}

			subToks, err := lexer.TokenizeAt(exprSrc, exprStartPos)
			if err != nil {
				if se, ok := err.(*diag.SingleError); ok {
					p.errors = append(p.errors, se.Diag)
				} else {
					p.errorDiag("E_PARSE", exprStartPos, fmt.Sprintf("invalid expression in template string: %v", err), "")
				}
				continue
			}
			// Point EOF token of inner expression at closing '}' so missing RHS reports the '}' location
			if len(subToks) > 0 && subToks[len(subToks)-1].Type == token.EOF {
				subToks[len(subToks)-1].Pos = closePos
			}
			subP := &Parser{tokens: subToks, pos: 0}
			subExpr := subP.parseExpr()
			for _, se := range subP.errors {
				p.errors = append(p.errors, se)
			}
			if subExpr != nil {
				if debugPrefix != "" {
					fs.Parts = append(fs.Parts, ast.FStringPart{IsExpr: false, Literal: debugPrefix})
				}
				fs.Parts = append(fs.Parts, ast.FStringPart{
					IsExpr:     true,
					Expr:       subExpr,
					FormatSpec: spec,
					Filters:    filters,
				})
			}
			continue
		}
		if ch == '}' && i+1 < len(raw) && raw[i+1] == '}' {
			lit.WriteByte('}')
			i += 2
			continue
		}
		lit.WriteByte(ch)
		i++
	}
	flushLit()
	return fs
}

var templateFilterNames = map[string]bool{
	"upper": true, "lower": true, "trim": true, "len": true, "quote": true,
	"default": true, "replace": true, "pad_left": true, "pad_right": true,
	"truncate": true, "repeat": true,
}

func splitTemplateFilters(raw string) (string, []ast.FStringFilter) {
	// Split on top-level single '|' characters (never '||')
	var segs []string
	start := 0
	pDepth, bDepth, cDepth := 0, 0, 0
	inStr := false
	for i := 0; i < len(raw); i++ {
		c := raw[i]
		if c == '"' && (i == 0 || raw[i-1] != '\\') {
			inStr = !inStr
			continue
		}
		if inStr {
			continue
		}
		switch c {
		case '(':
			pDepth++
		case ')':
			pDepth--
		case '[':
			bDepth++
		case ']':
			bDepth--
		case '{':
			cDepth++
		case '}':
			cDepth--
		case '|':
			if pDepth == 0 && bDepth == 0 && cDepth == 0 {
				if i+1 < len(raw) && raw[i+1] == '|' {
					i++
					continue
				}
				segs = append(segs, strings.TrimSpace(raw[start:i]))
				start = i + 1
			}
		}
	}
	if len(segs) == 0 {
		return raw, nil
	}
	segs = append(segs, strings.TrimSpace(raw[start:]))

	// Verify trailing segments are known template filters (so bitwise `a | 1` is untouched!)
	firstFilterIdx := -1
	for idx := 1; idx < len(segs); idx++ {
		fname := segs[idx]
		if lp := strings.IndexByte(fname, '('); lp >= 0 {
			fname = strings.TrimSpace(fname[:lp])
		}
		if templateFilterNames[fname] {
			firstFilterIdx = idx
			break
		}
	}
	if firstFilterIdx < 0 {
		return raw, nil
	}
	exprPart := strings.Join(segs[:firstFilterIdx], " | ")
	var filters []ast.FStringFilter
	for _, seg := range segs[firstFilterIdx:] {
		f := ast.FStringFilter{Name: seg}
		if lp := strings.IndexByte(seg, '('); lp >= 0 && strings.HasSuffix(seg, ")") {
			f.Name = strings.TrimSpace(seg[:lp])
			argBody := strings.TrimSpace(seg[lp+1 : len(seg)-1])
			if argBody != "" {
				var cur strings.Builder
				inS := false
				for k := 0; k < len(argBody); k++ {
					ch := argBody[k]
					if ch == '"' && (k == 0 || argBody[k-1] != '\\') {
						inS = !inS
						continue
					}
					if ch == ',' && !inS {
						f.Args = append(f.Args, strings.TrimSpace(cur.String()))
						cur.Reset()
						continue
					}
					cur.WriteByte(ch)
				}
				f.Args = append(f.Args, strings.TrimSpace(cur.String()))
			}
		}
		filters = append(filters, f)
	}
	return exprPart, filters
}

func (p *Parser) parseModuleSpec() (modPath string, isRemote bool, ok bool) {
	if p.cur().Type == token.STRING {
		tok := p.advance()
		return tok.Value, true, true
	}
	var segs []string
	// Allow optional leading ./ or ../
	for p.cur().Type == token.DOT || p.cur().Type == token.DOTDOT {
		if p.cur().Type == token.DOTDOT {
			p.advance()
			segs = append(segs, "..")
		} else {
			p.advance()
			segs = append(segs, ".")
		}
		if p.cur().Type == token.DIV {
			p.advance()
		} else {
			break
		}
	}
	first, okIdent := p.expect(token.IDENT)
	if !okIdent {
		return "", false, false
	}
	segs = append(segs, first.Value)
	for p.cur().Type == token.DIV || p.cur().Type == token.DOT {
		p.advance()
		next, okSeg := p.expect(token.IDENT)
		if !okSeg {
			return "", false, false
		}
		segs = append(segs, next.Value)
	}
	return strings.Join(segs, "/"), false, true
}

func defaultModuleAlias(modPath string) string {
	s := modPath
	if idx := strings.IndexByte(s, '@'); idx >= 0 {
		s = s[:idx]
	}
	s = strings.TrimSuffix(s, ".up")
	s = strings.TrimRight(s, "/")
	if idx := strings.LastIndexByte(s, '/'); idx >= 0 {
		s = s[idx+1:]
	}
	return s
}

func (p *Parser) parseImportDecl() *ast.ImportDecl {
	impTok := p.advance() // consume 'import'
	imp := &ast.ImportDecl{Pos: impTok.Pos}

	// Case 1: `import { a, b as c } from <mod>`
	if p.cur().Type == token.LBRACE {
		p.advance()
		for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
			nameTok, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			item := ast.ImportItem{Name: nameTok.Value, Alias: nameTok.Value, Pos: nameTok.Pos}
			if p.cur().Type == token.AS {
				p.advance()
				if aTok, ok := p.expect(token.IDENT); ok {
					item.Alias = aTok.Value
				}
			}
			imp.Items = append(imp.Items, item)
			if p.cur().Type == token.COMMA {
				p.advance()
				if p.cur().Type == token.RBRACE {
					break
				}
				continue
			}
			break
		}
		p.expect(token.RBRACE)
		if _, ok := p.expect(token.FROM); !ok {
			return nil
		}
		modPath, isRemote, ok := p.parseModuleSpec()
		if !ok {
			return nil
		}
		imp.ModulePath = modPath
		imp.IsRemote = isRemote
		imp.Alias = defaultModuleAlias(modPath)
		p.skipSemicolons()
		return imp
	}

	// Case 2: `import open [as fopen][, remove] from <mod>`
	isSymbolImport := false
	if p.cur().Type == token.IDENT {
		t1 := p.peek(1).Type
		if t1 == token.FROM || t1 == token.COMMA {
			isSymbolImport = true
		} else if t1 == token.AS && p.peek(2).Type == token.IDENT && (p.peek(3).Type == token.FROM || p.peek(3).Type == token.COMMA) {
			isSymbolImport = true
		}
	}
	if isSymbolImport {
		for {
			nameTok, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			item := ast.ImportItem{Name: nameTok.Value, Alias: nameTok.Value, Pos: nameTok.Pos}
			if p.cur().Type == token.AS {
				p.advance()
				if aTok, ok := p.expect(token.IDENT); ok {
					item.Alias = aTok.Value
				}
			}
			imp.Items = append(imp.Items, item)
			if p.cur().Type == token.COMMA {
				p.advance()
				continue
			}
			break
		}
		if _, ok := p.expect(token.FROM); !ok {
			return nil
		}
		modPath, isRemote, ok := p.parseModuleSpec()
		if !ok {
			return nil
		}
		imp.ModulePath = modPath
		imp.IsRemote = isRemote
		imp.Alias = defaultModuleAlias(modPath)
		p.skipSemicolons()
		return imp
	}

	// Case 3: `import <mod> [as <alias>]`
	modTok := p.cur()
	modPath, isRemote, ok := p.parseModuleSpec()
	if !ok {
		return nil
	}
	imp.Pos = modTok.Pos
	imp.ModulePath = modPath
	imp.IsRemote = isRemote
	imp.Alias = defaultModuleAlias(modPath)
	if p.cur().Type == token.AS {
		p.advance()
		if aTok, ok := p.expect(token.IDENT); ok {
			imp.Alias = aTok.Value
		}
	}
	p.skipSemicolons()
	return imp
}

func (p *Parser) parseWithStmt() *ast.WithStmt {
	wTok := p.advance() // consume 'with'
	ws := &ast.WithStmt{Pos: wTok.Pos}
	for {
		itemPos := p.cur().Pos
		expr := p.parseExprNoTrailing()
		item := ast.WithItem{Expr: expr, Pos: itemPos}
		if p.cur().Type == token.AS {
			p.advance()
			switch p.cur().Type {
			case token.LPAREN:
				p.advance()
				item.DestructureKind = ast.WithDestrTuple
				for p.cur().Type != token.RPAREN && p.cur().Type != token.EOF {
					if nt, ok := p.expect(token.IDENT); ok {
						item.Names = append(item.Names, nt.Value)
					} else {
						break
					}
					if p.cur().Type == token.COMMA {
						p.advance()
						if p.cur().Type == token.RPAREN {
							break
						}
						continue
					}
					break
				}
				p.expect(token.RPAREN)
			case token.LBRACKET:
				p.advance()
				item.DestructureKind = ast.WithDestrList
				for p.cur().Type != token.RBRACKET && p.cur().Type != token.EOF {
					if p.cur().Type == token.ELLIPSIS {
						p.advance()
						if nt, ok := p.expect(token.IDENT); ok {
							item.RestName = nt.Value
						}
						break
					}
					if nt, ok := p.expect(token.IDENT); ok {
						item.Names = append(item.Names, nt.Value)
					} else {
						break
					}
					if p.cur().Type == token.COMMA {
						p.advance()
						if p.cur().Type == token.RBRACKET {
							break
						}
						continue
					}
					break
				}
				p.expect(token.RBRACKET)
			case token.LBRACE:
				p.advance()
				item.DestructureKind = ast.WithDestrObject
				for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
					if nt, ok := p.expect(token.IDENT); ok {
						df := ast.DestructureField{Key: nt.Value, Bind: nt.Value, Pos: nt.Pos}
						if p.cur().Type == token.COLON {
							p.advance()
							if lt, ok := p.expect(token.IDENT); ok {
								df.Bind = lt.Value
							}
						}
						item.DestructureFields = append(item.DestructureFields, df)
					} else {
						break
					}
					if p.cur().Type == token.COMMA {
						p.advance()
						if p.cur().Type == token.RBRACE {
							break
						}
						continue
					}
					break
				}
				p.expect(token.RBRACE)
			default:
				if nTok, ok := p.expect(token.IDENT); ok {
					// Check for bare tuple destructuring: `with pair() as f1, f2 { ... }`
					if p.cur().Type == token.COMMA && p.isWithBareTupleRest() {
						item.DestructureKind = ast.WithDestrTuple
						item.Names = append(item.Names, nTok.Value)
						for p.cur().Type == token.COMMA {
							p.advance()
							if nt, ok := p.expect(token.IDENT); ok {
								item.Names = append(item.Names, nt.Value)
							}
						}
					} else {
						item.Name = nTok.Value
					}
				}
			}
		}
		ws.Items = append(ws.Items, item)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	ws.Body = p.parseBlockOrArrow(false)
	return ws
}

func (p *Parser) isWithBareTupleRest() bool {
	// At token COMMA after `as <ident>`. Returns true iff all remaining comma-separated tokens before `{` are plain IDENTs.
	i := p.pos
	for i < len(p.tokens) && p.tokens[i].Type == token.COMMA {
		if i+1 >= len(p.tokens) || p.tokens[i+1].Type != token.IDENT {
			return false
		}
		next := i + 2
		if next >= len(p.tokens) {
			return false
		}
		if p.tokens[next].Type == token.LBRACE {
			return true
		}
		if p.tokens[next].Type != token.COMMA {
			return false
		}
		i = next
	}
	return false
}

func (p *Parser) parseTypeDecl() *ast.TypeDecl {
	tok := p.advance() // consume 'type'
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	if _, ok := p.expect(token.ASSIGN); !ok {
		return nil
	}
	expr := p.parseTypeRef()
	p.skipSemicolons()
	return &ast.TypeDecl{Name: nameTok.Value, Expr: expr, Pos: tok.Pos}
}

func (p *Parser) parseDecorators() []*ast.Decorator {
	var decs []*ast.Decorator
	for p.cur().Type == token.AT {
		atTok := p.advance()
		nameTok, ok := p.expect(token.IDENT)
		if !ok {
			break
		}
		dec := &ast.Decorator{Name: nameTok.Value, Pos: atTok.Pos}
		if p.cur().Type == token.LPAREN && p.cur().Pos.Line == nameTok.Pos.Line {
			p.advance()
			dec.Args = p.parseCallArgs()
			p.expect(token.RPAREN)
		}
		decs = append(decs, dec)
		p.skipSemicolons()
	}
	return decs
}

func (p *Parser) isOutStmtStart() bool {
	next := p.peek(1)
	if next.Pos.Line != p.cur().Pos.Line && next.Type != token.LBRACE {
		return false
	}
	switch next.Type {
	case token.LBRACE, token.IDENT, token.TRY, token.IF, token.WITH, token.THROW, token.UP, token.DOWN:
		return true
	}
	return false
}

func (p *Parser) parseOutStmt() *ast.OutStmt {
	tok := p.advance() // consume contextual 'out'
	if p.cur().Type == token.LBRACE {
		body := p.parseBlock(false)
		return &ast.OutStmt{Body: body, Pos: tok.Pos}
	}
	expr := p.parseExpr()
	p.skipSemicolons()
	return &ast.OutStmt{Expr: expr, Pos: tok.Pos}
}

func (p *Parser) parseInterfaceDecl() *ast.InterfaceDecl {
	tok := p.advance() // consume 'interface'
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	var supers []*ast.TypeRef
	if p.cur().Type == token.COLON {
		p.advance()
		for {
			tref := p.parseTypeRef()
			if tref != nil {
				supers = append(supers, tref)
			}
			if p.cur().Type == token.COMMA {
				p.advance()
				continue
			}
			break
		}
	}
	if _, ok := p.expect(token.LBRACE); !ok {
		return nil
	}
	id := &ast.InterfaceDecl{Name: nameTok.Value, Supers: supers, Pos: tok.Pos}
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
			break
		}
		if p.cur().Type == token.FUNC {
			p.advance()
		}
		mTok, ok := p.expect(token.IDENT)
		if !ok {
			p.advance()
			continue
		}
		if _, ok := p.expect(token.LPAREN); !ok {
			continue
		}
		var params []*ast.Param
		if p.cur().Type != token.RPAREN {
			for {
				ptok, ok := p.expect(token.IDENT)
				if !ok {
					break
				}
				var ptype *ast.TypeRef
				if p.cur().Type == token.COLON {
					p.advance()
					ptype = p.parseTypeRef()
				}
				params = append(params, &ast.Param{Name: ptok.Value, Type: ptype, Pos: ptok.Pos})
				if p.cur().Type == token.COMMA {
					p.advance()
					if p.cur().Type == token.RPAREN {
						break
					}
					continue
				}
				break
			}
		}
		p.expect(token.RPAREN)
		var retType *ast.TypeRef
		if p.cur().Type == token.ARROW {
			p.advance()
			retType = p.parseTypeRef()
		}
		id.Methods = append(id.Methods, &ast.InterfaceMethod{
			Name:       mTok.Value,
			Params:     params,
			ReturnType: retType,
			Pos:        mTok.Pos,
		})
		p.skipSemicolons()
	}
	p.expect(token.RBRACE)
	return id
}

func (p *Parser) parseQueryExpr() *ast.QueryExpr {
	tok := p.advance() // consume 'from'
	varTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	if _, ok := p.expect(token.IN); !ok {
		return nil
	}
	src := p.parseExprNoTrailing()
	q := &ast.QueryExpr{
		VarName: varTok.Value,
		Source:  src,
		Pos:     tok.Pos,
	}
	for p.cur().Type != token.EOF {
		if p.cur().Type == token.WHERE {
			p.advance()
			q.Wheres = append(q.Wheres, p.parseExprNoTrailing())
			continue
		}
		if p.cur().Type == token.IDENT && p.cur().Value == "orderby" {
			p.advance()
			q.OrderBy = p.parseExprNoTrailing()
			if p.cur().Type == token.IDENT && (p.cur().Value == "asc" || p.cur().Value == "desc") {
				q.OrderDesc = p.advance().Value == "desc"
			}
			continue
		}
		if p.cur().Type == token.IDENT && p.cur().Value == "skip" {
			p.advance()
			q.Skip = p.parseExprNoTrailing()
			continue
		}
		if p.cur().Type == token.IDENT && p.cur().Value == "take" {
			p.advance()
			q.Take = p.parseExprNoTrailing()
			continue
		}
		if p.cur().Type == token.IDENT && p.cur().Value == "select" {
			p.advance()
			q.Select = p.parseExprNoTrailing()
			break
		}
		p.errorf(p.cur().Pos, "expected 'where', 'orderby', 'skip', 'take', or 'select' in query expression, got %s (%q)", p.cur().Type, p.cur().Value)
		break
	}
	if q.Select == nil {
		p.errorf(tok.Pos, "query expression requires a 'select' clause")
	}
	return q
}

func (p *Parser) parseAssertStmt() *ast.AssertStmt {
	tok := p.advance() // consume 'assert'
	cond := p.parseExpr()
	var msg ast.Expr
	if p.cur().Type == token.COMMA {
		p.advance()
		msg = p.parseExpr()
	}
	p.skipSemicolons()
	return &ast.AssertStmt{Cond: cond, Message: msg, Pos: tok.Pos}
}

func (p *Parser) parseNoErrorStmt() *ast.NoErrorStmt {
	tok := p.advance() // consume 'no'
	var names []string
	if p.cur().Type == token.LPAREN {
		p.advance()
		for p.cur().Type != token.RPAREN && p.cur().Type != token.EOF {
			errTok, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			names = append(names, errTok.Value)
			if p.cur().Type == token.COMMA {
				p.advance()
				if p.cur().Type == token.RPAREN {
					break
				}
				continue
			}
			break
		}
		p.expect(token.RPAREN)
	} else {
		errTok, ok := p.expect(token.IDENT)
		if !ok {
			return nil
		}
		names = append(names, errTok.Value)
		for p.cur().Type == token.BIT_OR {
			p.advance()
			nt, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			names = append(names, nt.Value)
		}
	}
	var cond, msg ast.Expr
	if p.cur().Type == token.COMMA {
		p.advance()
		first := p.parseExpr()
		if p.cur().Type == token.COMMA {
			p.advance()
			cond = first
			msg = p.parseExpr()
		} else {
			switch first.(type) {
			case *ast.StringLit, *ast.FStringExpr:
				msg = first
			default:
				cond = first
			}
		}
	}
	p.skipSemicolons()
	return &ast.NoErrorStmt{ErrorNames: names, Cond: cond, Message: msg, Pos: tok.Pos}
}

func (p *Parser) parseModifiedVarDecl(isAtomic, isWatch bool) ast.Stmt {
	tok := p.advance() // consume 'atomic' or 'watch'
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	var typeRef *ast.TypeRef
	if p.cur().Type == token.COLON {
		p.advance()
		typeRef = p.parseTypeRef()
	}
	if _, ok := p.expect(token.ASSIGN); !ok {
		return nil
	}
	val := p.parseExpr()
	p.skipSemicolons()
	return &ast.VarDeclStmt{
		Name:     nameTok.Value,
		Type:     typeRef,
		Value:    val,
		IsAtomic: isAtomic,
		IsWatch:  isWatch,
		Pos:      tok.Pos,
	}
}

func (p *Parser) parsePipeLit() ast.Expr {
	openTok := p.advance() // consume '<'
	lit := &ast.PipeLitExpr{Pos: openTok.Pos}
	if p.cur().Type == token.GT {
		p.advance()
		return lit
	}
	// Parse elements at additive/shift precedence so '>' cleanly terminates the pipe literal `<100, 200>`
	first := p.parseShift()
	if p.cur().Type == token.COMMA {
		lit.InitValues = append(lit.InitValues, first)
		for p.cur().Type == token.COMMA {
			p.advance()
			if p.cur().Type == token.GT {
				break
			}
			lit.InitValues = append(lit.InitValues, p.parseShift())
		}
	} else {
		lit.Capacity = first
	}
	p.expect(token.GT)
	return lit
}

func (p *Parser) parseAccessorDecl(vis ast.Visibility) *ast.FuncDecl {
	kindTok := p.advance() // 'get' or 'set'
	isGet := kindTok.Value == "get"
	propTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	if _, ok := p.expect(token.LPAREN); !ok {
		return nil
	}
	var params []*ast.Param
	if p.cur().Type != token.RPAREN {
		for {
			ptok, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			var ptype *ast.TypeRef
			if p.cur().Type == token.COLON {
				p.advance()
				ptype = p.parseTypeRef()
			}
			params = append(params, &ast.Param{Name: ptok.Value, Type: ptype, Pos: ptok.Pos})
			if p.cur().Type == token.COMMA {
				p.advance()
				continue
			}
			break
		}
	}
	p.expect(token.RPAREN)
	var retType *ast.TypeRef
	if p.cur().Type == token.ARROW {
		p.advance()
		retType = p.parseTypeRef()
	}
	body := p.parseFuncBody(retType)
	mName := "__get_" + propTok.Value
	if !isGet {
		mName = "__set_" + propTok.Value
	}
	return &ast.FuncDecl{
		Name:       mName,
		Visibility: vis,
		IsGetter:   isGet,
		IsSetter:   !isGet,
		PropName:   propTok.Value,
		Params:     params,
		ReturnType: retType,
		Body:       body,
		Pos:        kindTok.Pos,
	}
}

func (p *Parser) parseEnumDecl() *ast.EnumDecl {
	enumTok := p.advance() // consume 'enum'
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	if _, ok := p.expect(token.LBRACE); !ok {
		return nil
	}
	ed := &ast.EnumDecl{Name: nameTok.Value, Pos: enumTok.Pos}
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE {
			break
		}
		mTok, ok := p.expect(token.IDENT)
		if !ok {
			p.advance()
			continue
		}
		mem := &ast.EnumMember{Name: mTok.Value, Pos: mTok.Pos}
		if p.cur().Type == token.ASSIGN {
			p.advance()
			mem.HasValue = true
			if p.cur().Type == token.STRING {
				mem.IsString = true
				mem.StrVal = p.advance().Value
			} else if p.cur().Type == token.SUB && p.peek(1).Type == token.INT {
				p.advance()
				vTok := p.advance()
				val, _ := strconv.ParseInt(strings.ReplaceAll(vTok.Value, "_", ""), 0, 64)
				mem.IntVal = -val
			} else if p.cur().Type == token.INT {
				vTok := p.advance()
				val, _ := strconv.ParseInt(strings.ReplaceAll(vTok.Value, "_", ""), 0, 64)
				mem.IntVal = val
			} else {
				p.errorf(p.cur().Pos, "enum member %s expects int or str value, got %s", mem.Name, p.cur().Type)
				p.advance()
			}
		}
		ed.Members = append(ed.Members, mem)
		if p.cur().Type == token.COMMA {
			p.advance()
		}
		p.skipSemicolons()
	}
	p.expect(token.RBRACE)
	p.skipSemicolons()
	return ed
}
