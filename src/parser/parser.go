package parser

import (
	"fmt"
	"strconv"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/token"
)

type Parser struct {
	tokens           []token.Token
	pos              int
	errors           []diag.Diagnostic
	noTrailingLambda bool
}

func Parse(tokens []token.Token) (*ast.Program, []string) {
	prog, diags := ParseWithDiags(tokens)
	errs := make([]string, 0, len(diags))
	for _, d := range diags {
		errs = append(errs, fmt.Sprintf("%s: %s", d.Pos, d.Message))
	}
	return prog, errs
}

func ParseWithDiags(tokens []token.Token) (*ast.Program, []diag.Diagnostic) {
	p := &Parser{tokens: tokens, pos: 0}
	prog := p.parseProgram()
	return prog, diag.Deduplicate(p.errors)
}

func (p *Parser) cur() token.Token {
	if p.pos >= len(p.tokens) {
		return token.Token{Type: token.EOF}
	}
	return p.tokens[p.pos]
}

func (p *Parser) peek(offset int) token.Token {
	idx := p.pos + offset
	if idx < 0 || idx >= len(p.tokens) {
		return token.Token{Type: token.EOF}
	}
	return p.tokens[idx]
}

func (p *Parser) advance() token.Token {
	tok := p.cur()
	if p.pos < len(p.tokens) {
		p.pos++
	}
	return tok
}

func (p *Parser) expect(tt token.TokenType) (token.Token, bool) {
	tok := p.cur()
	if tok.Type == tt {
		p.advance()
		return tok, true
	}
	p.errorf(tok.Pos, "expected %s, got %s (%q)", tt, tok.Type, tok.Value)
	return tok, false
}

func (p *Parser) errorf(pos token.Pos, format string, args ...any) {
	p.errorDiag("E_PARSE", pos, fmt.Sprintf(format, args...), "")
}

func (p *Parser) errorDiag(code string, pos token.Pos, msg, help string) {
	p.errors = append(p.errors, diag.Diagnostic{
		Code:    code,
		Message: msg,
		Help:    help,
		Pos:     pos,
	})
}

func (p *Parser) skipSemicolons() {
	for p.cur().Type == token.SEMICOLON {
		p.advance()
	}
}

func (p *Parser) parseProgram() *ast.Program {
	prog := &ast.Program{}
	testCount := 0
	for p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.EOF {
			break
		}
		if p.cur().Type == token.IDENT && p.cur().Value == "test" && p.peek(1).Type == token.STRING {
			testTok := p.advance()
			nameTok := p.advance()
			body := p.parseBlockOrArrow(false)
			prog.Functions = append(prog.Functions, &ast.FuncDecl{
				Name:     fmt.Sprintf("__up_test_%d", testCount),
				IsTest:   true,
				TestName: nameTok.Value,
				Body:     body,
				Pos:      testTok.Pos,
			})
			testCount++
			continue
		}
		switch p.cur().Type {
		case token.IMPORT:
			if imp := p.parseImportDecl(); imp != nil {
				prog.Imports = append(prog.Imports, imp)
			}
		case token.TYPE:
			if td := p.parseTypeDecl(); td != nil {
				prog.TypeDecls = append(prog.TypeDecls, td)
			}
		case token.ENUM:
			if ed := p.parseEnumDecl(); ed != nil {
				prog.Enums = append(prog.Enums, ed)
			}
		case token.INTERFACE:
			if id := p.parseInterfaceDecl(); id != nil {
				prog.Interfaces = append(prog.Interfaces, id)
			}
		case token.AT:
			decs := p.parseDecorators()
			if p.cur().Type == token.FUNC || p.cur().Type == token.SIDE {
				if fn := p.parseFuncDecl(false); fn != nil {
					fn.Decorators = decs
					prog.Functions = append(prog.Functions, fn)
				}
			} else {
				p.errorf(p.cur().Pos, "decorators can only be applied to 'func' declarations")
				p.advance()
			}
		case token.CLASS, token.ABSTRACT:
			if cls := p.parseClassDecl(); cls != nil {
				prog.Classes = append(prog.Classes, cls)
			}
		case token.SIDE:
			if fn := p.parseFuncDecl(false); fn != nil {
				prog.Functions = append(prog.Functions, fn)
			}
		case token.FUNC:
			if fn := p.parseFuncDecl(false); fn != nil {
				prog.Functions = append(prog.Functions, fn)
			}
		default:
			tok := p.cur()
			p.errorf(tok.Pos, "unexpected top-level token %s (%q); expected 'import', 'type', 'class', 'func', or 'side func'", tok.Type, tok.Value)
			p.advance()
		}
	}
	return prog
}

func (p *Parser) expectClosingGT() bool {
	if p.cur().Type == token.GT {
		p.advance()
		return true
	}
	if p.cur().Type == token.SHR {
		// Split `>>` into two `>` tokens for nested generics like Box<Box<int>>
		shr := p.tokens[p.pos]
		gt1 := token.Token{Type: token.GT, Value: ">", Pos: shr.Pos}
		gt2 := token.Token{Type: token.GT, Value: ">", Pos: token.Pos{Line: shr.Pos.Line, Col: shr.Pos.Col + 1, Offset: shr.Pos.Offset + 1}}
		tail := append([]token.Token{gt1, gt2}, p.tokens[p.pos+1:]...)
		p.tokens = append(p.tokens[:p.pos], tail...)
		p.advance()
		return true
	}
	p.errorf(p.cur().Pos, "expected '>', got %s (%q)", p.cur().Type, p.cur().Value)
	return false
}

func (p *Parser) parseTypeParams() []string {
	if p.cur().Type != token.LT {
		return nil
	}
	p.advance()
	var tparams []string
	for p.cur().Type != token.GT && p.cur().Type != token.SHR && p.cur().Type != token.EOF {
		tok, ok := p.expect(token.IDENT)
		if !ok {
			break
		}
		tparams = append(tparams, tok.Value)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	p.expectClosingGT()
	return tparams
}

func (p *Parser) parseWhereClauses() []*ast.WhereClause {
	if p.cur().Type != token.WHERE {
		return nil
	}
	p.advance()
	var clauses []*ast.WhereClause
	for {
		tpTok, ok := p.expect(token.IDENT)
		if !ok {
			break
		}
		if _, ok := p.expect(token.COLON); !ok {
			break
		}
		var constraints []string
		cTok, ok := p.expect(token.IDENT)
		if !ok {
			break
		}
		constraints = append(constraints, cTok.Value)
		for p.cur().Type == token.ADD {
			p.advance()
			nextC, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			constraints = append(constraints, nextC.Value)
		}
		clauses = append(clauses, &ast.WhereClause{
			TypeParam:   tpTok.Value,
			Constraints: constraints,
			Pos:         tpTok.Pos,
		})
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	return clauses
}

func (p *Parser) parseTypeRef() *ast.TypeRef {
	first := p.parseIntersectTypeRef()
	if first == nil || p.cur().Type != token.BIT_OR {
		return first
	}
	parts := []*ast.TypeRef{first}
	for p.cur().Type == token.BIT_OR {
		p.advance()
		next := p.parseIntersectTypeRef()
		if next == nil {
			break
		}
		parts = append(parts, next)
	}
	return &ast.TypeRef{Union: parts, Pos: first.Pos}
}

func (p *Parser) parseIntersectTypeRef() *ast.TypeRef {
	first := p.parsePrimaryTypeRef()
	if first == nil || p.cur().Type != token.BIT_AND {
		return first
	}
	parts := []*ast.TypeRef{first}
	for p.cur().Type == token.BIT_AND {
		p.advance()
		next := p.parsePrimaryTypeRef()
		if next == nil {
			break
		}
		parts = append(parts, next)
	}
	return &ast.TypeRef{Intersect: parts, Pos: first.Pos}
}

func (p *Parser) parsePrimaryTypeRef() *ast.TypeRef {
	tok := p.cur()
	if tok.Type == token.STRING {
		p.advance()
		return &ast.TypeRef{LiteralStr: tok.Value, Pos: tok.Pos}
	}
	if tok.Type == token.LPAREN {
		// Function type annotation `(int, string) -> bool`, Tuple type `(int, bool)`, or grouped `(int | float)`
		p.advance()
		var fparams []*ast.TypeRef
		hasComma := false
		if p.cur().Type != token.RPAREN {
			for {
				fp := p.parseTypeRef()
				if fp == nil {
					break
				}
				fparams = append(fparams, fp)
				if p.cur().Type == token.COMMA {
					hasComma = true
					p.advance()
					continue
				}
				break
			}
		}
		p.expect(token.RPAREN)
		if p.cur().Type == token.ARROW {
			p.advance()
			fret := p.parseTypeRef()
			return &ast.TypeRef{IsFunc: true, FuncParams: fparams, FuncReturn: fret, Pos: tok.Pos}
		}
		if len(fparams) == 1 && !hasComma {
			if p.cur().Type == token.QUESTION {
				p.advance()
				fparams[0].Optional = true
			}
			return fparams[0]
		}
		return &ast.TypeRef{IsTuple: true, TupleElems: fparams, Pos: tok.Pos}
	}
	if tok.Type == token.LBRACKET {
		p.advance()
		elem := p.parseTypeRef()
		p.expect(token.RBRACKET)
		opt := false
		if p.cur().Type == token.QUESTION {
			p.advance()
			opt = true
		}
		return &ast.TypeRef{IsList: true, Elem: elem, Optional: opt, Pos: tok.Pos}
	}
	if tok.Type != token.IDENT && tok.Type != token.NIL {
		p.errorf(tok.Pos, "expected type name, got %s (%q)", tok.Type, tok.Value)
		return nil
	}
	p.advance()
	// Constrained fixed-length array type: `array[int|3]`
	if tok.Value == "array" && p.cur().Type == token.LBRACKET {
		p.advance() // consume '['
		elem := p.parseIntersectTypeRef()
		p.expect(token.BIT_OR)
		lenTok, ok := p.expect(token.INT)
		var arrLen int64
		if ok {
			v, err := strconv.ParseInt(lenTok.Value, 0, 64)
			if err != nil || v <= 0 {
				p.errorf(lenTok.Pos, "array length constraint must be a positive integer, got %q", lenTok.Value)
			} else {
				arrLen = v
			}
		}
		p.expect(token.RBRACKET)
		opt := false
		if p.cur().Type == token.QUESTION {
			p.advance()
			opt = true
		}
		return &ast.TypeRef{IsArray: true, Elem: elem, ArrayLen: arrLen, Optional: opt, Pos: tok.Pos}
	}
	var typeArgs []*ast.TypeRef
	if p.cur().Type == token.LT {
		p.advance()
		for p.cur().Type != token.GT && p.cur().Type != token.SHR && p.cur().Type != token.EOF {
			ta := p.parseTypeRef()
			if ta == nil {
				break
			}
			typeArgs = append(typeArgs, ta)
			if p.cur().Type == token.COMMA {
				p.advance()
				continue
			}
			break
		}
		p.expectClosingGT()
	}
	opt := false
	if p.cur().Type == token.QUESTION {
		p.advance()
		opt = true
	}
	return &ast.TypeRef{Name: tok.Value, TypeArgs: typeArgs, Optional: opt, Pos: tok.Pos}
}

func (p *Parser) parseClassDecl() *ast.ClassDecl {
	isAbstract := false
	startPos := p.cur().Pos
	if p.cur().Type == token.ABSTRACT {
		isAbstract = true
		p.advance()
	}
	classTok, ok := p.expect(token.CLASS)
	if !ok {
		return nil
	}
	if !isAbstract {
		startPos = classTok.Pos
	}
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	tparams := p.parseTypeParams()
	var baseType *ast.TypeRef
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
		if len(supers) > 0 {
			baseType = supers[0]
		}
	}
	whereClauses := p.parseWhereClauses()
	if _, ok := p.expect(token.LBRACE); !ok {
		return nil
	}

	cls := &ast.ClassDecl{
		Name:       nameTok.Value,
		IsAbstract: isAbstract,
		TypeParams: tparams,
		BaseType:   baseType,
		Supers:     supers,
		Where:      whereClauses,
		Pos:        startPos,
	}
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
			break
		}
		vis := ast.VisPublic
		if p.cur().Type == token.PUB || p.cur().Type == token.PRIV || p.cur().Type == token.PROT {
			switch p.advance().Type {
			case token.PRIV:
				vis = ast.VisPrivate
			case token.PROT:
				vis = ast.VisProtected
			}
		}
		if p.cur().Type == token.IDENT && (p.cur().Value == "get" || p.cur().Value == "set") && p.peek(1).Type == token.IDENT && p.peek(2).Type == token.LPAREN {
			if acc := p.parseAccessorDecl(vis); acc != nil {
				cls.Methods = append(cls.Methods, acc)
			}
			continue
		}
		if p.cur().Type == token.FUNC || p.cur().Type == token.OVERRIDE || p.cur().Type == token.ABSTRACT || p.cur().Type == token.VIRTUAL {
			if m := p.parseFuncDecl(true); m != nil {
				m.Visibility = vis
				cls.Methods = append(cls.Methods, m)
			}
			continue
		}
		if f := p.parseFieldDecl(); f != nil {
			f.Visibility = vis
			cls.Fields = append(cls.Fields, f)
		} else {
			p.advance()
		}
	}
	p.expect(token.RBRACE)
	return cls
}

func (p *Parser) parseFieldDecl() *ast.FieldDecl {
	pos := p.cur().Pos
	isConst := false
	if p.cur().Type == token.CONST {
		isConst = true
		p.advance()
	}
	nameTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	var typeRef *ast.TypeRef
	if p.cur().Type == token.COLON {
		p.advance()
		typeRef = p.parseTypeRef()
	}
	var defExpr ast.Expr
	if p.cur().Type == token.ASSIGN {
		p.advance()
		defExpr = p.parseExpr()
	}
	if typeRef == nil && defExpr == nil {
		p.errorf(nameTok.Pos, "class field %s must have a type annotation or a default value", nameTok.Value)
		return nil
	}
	p.skipSemicolons()
	return &ast.FieldDecl{
		Name:    nameTok.Value,
		Type:    typeRef,
		Default: defExpr,
		IsConst: isConst,
		Pos:     pos,
	}
}

func (p *Parser) parseFuncDecl(inClass bool) *ast.FuncDecl {
	isSide := false
	isOverride := false
	isAbstract := false
	isVirtual := false
	startPos := p.cur().Pos
	if inClass {
		for p.cur().Type == token.OVERRIDE || p.cur().Type == token.ABSTRACT || p.cur().Type == token.VIRTUAL {
			switch p.advance().Type {
			case token.OVERRIDE:
				isOverride = true
			case token.ABSTRACT:
				isAbstract = true
			case token.VIRTUAL:
				isVirtual = true
			}
		}
	}
	if !inClass && p.cur().Type == token.SIDE {
		isSide = true
		p.advance()
	}
	funcTok, ok := p.expect(token.FUNC)
	if !ok {
		return nil
	}
	if !isSide && !isOverride && !isAbstract && !isVirtual {
		startPos = funcTok.Pos
	}

	var receiverType *ast.TypeRef
	var funcName string

	if !inClass && !isSide && p.cur().Type == token.LBRACKET {
		receiverType = p.parseTypeRef()
		if _, ok := p.expect(token.DOT); !ok {
			return nil
		}
		mTok, ok := p.expect(token.IDENT)
		if !ok {
			return nil
		}
		funcName = mTok.Value
	} else {
		firstTok, ok := p.expect(token.IDENT)
		if !ok {
			return nil
		}
		funcName = firstTok.Value
		if !inClass && !isSide && p.cur().Type == token.DOT {
			p.advance()
			mTok, ok := p.expect(token.IDENT)
			if !ok {
				return nil
			}
			receiverType = &ast.TypeRef{Name: firstTok.Value, Pos: firstTok.Pos}
			funcName = mTok.Value
		}
	}

	tparams := p.parseTypeParams()

	if _, ok := p.expect(token.LPAREN); !ok {
		return nil
	}
	var params []*ast.Param
	if p.cur().Type != token.RPAREN {
		for {
			paramTok, ok := p.expect(token.IDENT)
			if !ok {
				break
			}
			var paramType *ast.TypeRef
			isVariadic := false
			if p.cur().Type == token.COLON {
				p.advance()
				if p.cur().Type == token.ELLIPSIS {
					p.advance()
					isVariadic = true
					if p.cur().Type != token.COMMA && p.cur().Type != token.RPAREN {
						paramType = p.parseTypeRef()
					}
				} else {
					paramType = p.parseTypeRef()
				}
			}
			params = append(params, &ast.Param{
				Name:       paramTok.Value,
				Type:       paramType,
				IsVariadic: isVariadic,
				Pos:        paramTok.Pos,
			})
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
	whereClauses := p.parseWhereClauses()

	var body *ast.BlockStmt
	if isAbstract {
		p.skipSemicolons()
	} else {
		body = p.parseFuncBody(retType)
	}
	return &ast.FuncDecl{
		Name:         funcName,
		ReceiverType: receiverType,
		TypeParams:   tparams,
		Where:        whereClauses,
		IsSide:       isSide,
		IsOverride:   isOverride,
		IsAbstract:   isAbstract,
		IsVirtual:    isVirtual,
		Params:       params,
		ReturnType:   retType,
		Body:         body,
		Pos:          startPos,
	}
}

func (p *Parser) parseBlockOrArrow(explicitScope bool) *ast.BlockStmt {
	if p.cur().Type == token.FAT_ARROW {
		arrow := p.advance()
		st := p.parseStmt()
		var stmts []ast.Stmt
		if st != nil {
			stmts = append(stmts, st)
		}
		return &ast.BlockStmt{Stmts: stmts, ExplicitScope: explicitScope, Pos: arrow.Pos}
	}
	return p.parseBlock(explicitScope)
}

func (p *Parser) parseFuncBody(retType *ast.TypeRef) *ast.BlockStmt {
	if p.cur().Type == token.FAT_ARROW {
		arrow := p.advance()
		st := p.parseStmt()
		if es, isExpr := st.(*ast.ExprStmt); isExpr && (retType == nil || retType.Name != "nil") {
			st = &ast.ReturnStmt{Value: es.Expr, Pos: es.Pos}
		}
		var stmts []ast.Stmt
		if st != nil {
			stmts = append(stmts, st)
		}
		return &ast.BlockStmt{Stmts: stmts, Pos: arrow.Pos}
	}
	return p.parseBlock(false)
}

func (p *Parser) parseBlock(explicitScope bool) *ast.BlockStmt {
	lbrace, ok := p.expect(token.LBRACE)
	if !ok {
		return &ast.BlockStmt{ExplicitScope: explicitScope, Pos: lbrace.Pos}
	}
	blk := &ast.BlockStmt{ExplicitScope: explicitScope, Pos: lbrace.Pos}
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
			break
		}
		if len(blk.Stmts) > 0 && p.pos > 0 {
			prevTok := p.tokens[p.pos-1]
			curTok := p.cur()
			if prevTok.Type != token.SEMICOLON && prevTok.Type != token.RBRACE && prevTok.Type != token.LBRACE && curTok.Pos.Line == prevTok.Pos.Line {
				if (prevTok.Type == token.STRING || prevTok.Type == token.FSTRING) && (curTok.Type == token.STRING || curTok.Type == token.FSTRING) {
					p.errorDiag("E_ADJACENT_LITERAL", curTok.Pos, "adjacent string literals are not allowed", "use '+' to concatenate strings or separate statements with a newline or ';'")
				} else {
					p.errorDiag("E_PARSE", curTok.Pos, fmt.Sprintf("unexpected token %s (%q) on the same line", curTok.Type, curTok.Value), "separate statements with a newline or ';'")
				}
				// Recover to next line, ';', or '}'
				badLine := curTok.Pos.Line
				for p.cur().Type != token.EOF && p.cur().Type != token.RBRACE && p.cur().Type != token.SEMICOLON && p.cur().Pos.Line == badLine {
					p.advance()
				}
				continue
			}
		}
		if stmt := p.parseStmt(); stmt != nil {
			blk.Stmts = append(blk.Stmts, stmt)
		} else {
			p.advance()
		}
	}
	p.expect(token.RBRACE)
	return blk
}

func (p *Parser) parseStmt() ast.Stmt {
	switch p.cur().Type {
	case token.CONST:
		return p.parseConstDecl()
	case token.IF:
		return p.parseIfStmt()
	case token.MATCH:
		return p.parseMatchStmt()
	case token.TRY:
		return p.parseTryStmt()
	case token.THROW:
		tok := p.advance()
		val := p.parseExpr()
		p.skipSemicolons()
		return &ast.ThrowStmt{Value: val, Pos: tok.Pos}
	case token.WHILE:
		return p.parseWhileStmt()
	case token.FOR:
		return p.parseForStmt()
	case token.RETURN:
		return p.parseReturnStmt()
	case token.BREAK:
		tok := p.advance()
		label := ""
		if p.cur().Type == token.IDENT && p.cur().Pos.Line == tok.Pos.Line {
			label = p.advance().Value
		}
		p.skipSemicolons()
		return &ast.BreakStmt{Label: label, Pos: tok.Pos}
	case token.CONTINUE:
		tok := p.advance()
		label := ""
		if p.cur().Type == token.IDENT && p.cur().Pos.Line == tok.Pos.Line {
			label = p.advance().Value
		}
		p.skipSemicolons()
		return &ast.ContinueStmt{Label: label, Pos: tok.Pos}
	case token.PASS:
		tok := p.advance()
		p.skipSemicolons()
		return &ast.PassStmt{Pos: tok.Pos}
	case token.WITH:
		return p.parseWithStmt()
	case token.ASSERT:
		return p.parseAssertStmt()
	case token.NO:
		return p.parseNoErrorStmt()
	case token.ATOMIC:
		return p.parseModifiedVarDecl(true, false)
	case token.WATCH:
		return p.parseModifiedVarDecl(false, true)
	case token.SCOPE:
		p.advance()
		return p.parseBlock(true)
	case token.LBRACE:
		if ds, ok := p.tryParseObjectDestructure(false); ok {
			return ds
		}
		return p.parseBlock(false)
	case token.LBRACKET:
		if ds, ok := p.tryParseListDestructure(false); ok {
			return ds
		}
	case token.FUNC:
		return p.parseFuncDecl(false)
	case token.ENUM:
		return p.parseEnumDecl()
	case token.IDENT:
		if p.cur().Value == "out" && p.isOutStmtStart() {
			return p.parseOutStmt()
		}
		if p.peek(1).Type == token.COLON {
			if p.peek(2).Type == token.FOR || p.peek(2).Type == token.WHILE {
				lbl := p.advance().Value
				p.advance() // consume ':'
				if p.cur().Type == token.WHILE {
					ws := p.parseWhileStmt()
					ws.Label = lbl
					return ws
				}
				fs := p.parseForStmt()
				switch f := fs.(type) {
				case *ast.ForRangeStmt:
					f.Label = lbl
				case *ast.ForEachStmt:
					f.Label = lbl
				}
				return fs
			}
			return p.parseTypedVarDecl(false)
		}
		if p.peek(1).Type == token.COMMA {
			if ds, ok := p.tryParseTupleDestructure(false); ok {
				return ds
			}
		}
		if p.peek(1).Type == token.ASSIGN && p.peek(2).Type == token.LBRACE {
			if us, ok := p.tryParseUnpackFrom(false); ok {
				return us
			}
		}
	}

	startPos := p.cur().Pos
	expr := p.parseExpr()
	if expr == nil {
		return nil
	}
	if p.cur().Type == token.COMMA {
		targets := []ast.Expr{expr}
		for p.cur().Type == token.COMMA {
			p.advance()
			targets = append(targets, p.parseExpr())
		}
		if _, ok := p.expect(token.ASSIGN); !ok {
			return nil
		}
		val := p.parseMultiRHS()
		p.skipSemicolons()
		return &ast.DestructureTupleStmt{Targets: targets, Value: val, Pos: startPos}
	}
	if isAssignOp(p.cur().Type) {
		opTok := p.advance()
		val := p.parseExpr()
		p.skipSemicolons()
		return &ast.AssignStmt{
			Target: expr,
			Op:     opTok.Type,
			Value:  val,
			Pos:    startPos,
		}
	}
	p.skipSemicolons()
	return &ast.ExprStmt{Expr: expr, Pos: startPos}
}

func isAssignOp(tt token.TokenType) bool {
	switch tt {
	case token.ASSIGN, token.ADD_ASSIGN, token.SUB_ASSIGN, token.MUL_ASSIGN, token.DIV_ASSIGN,
		token.FLOOR_DIV_ASSIGN, token.POW_ASSIGN, token.MOD_ASSIGN,
		token.BIT_AND_ASSIGN, token.BIT_OR_ASSIGN, token.BIT_XOR_ASSIGN, token.SHL_ASSIGN, token.SHR_ASSIGN:
		return true
	}
	return false
}

func (p *Parser) parseConstDecl() ast.Stmt {
	constTok := p.advance()
	if p.cur().Type == token.LBRACKET {
		if ds, ok := p.tryParseListDestructure(true); ok {
			return ds
		}
	}
	if p.cur().Type == token.LBRACE {
		if ds, ok := p.tryParseObjectDestructure(true); ok {
			return ds
		}
	}
	if p.cur().Type == token.IDENT && p.peek(1).Type == token.COMMA {
		if ds, ok := p.tryParseTupleDestructure(true); ok {
			return ds
		}
	}
	if p.cur().Type == token.IDENT && p.peek(1).Type == token.ASSIGN && p.peek(2).Type == token.LBRACE {
		if us, ok := p.tryParseUnpackFrom(true); ok {
			return us
		}
	}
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
		Name:    nameTok.Value,
		Type:    typeRef,
		Value:   val,
		IsConst: true,
		Pos:     constTok.Pos,
	}
}

func (p *Parser) tryParseTupleDestructure(isConst bool) (*ast.DestructureTupleStmt, bool) {
	savedPos := p.pos
	savedErr := len(p.errors)
	startPos := p.cur().Pos
	var names []string
	for {
		if p.cur().Type != token.IDENT {
			p.pos = savedPos
			p.errors = p.errors[:savedErr]
			return nil, false
		}
		names = append(names, p.advance().Value)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	if len(names) < 2 || p.cur().Type != token.ASSIGN {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume '='
	val := p.parseMultiRHS()
	p.skipSemicolons()
	return &ast.DestructureTupleStmt{Names: names, Value: val, IsConst: isConst, Pos: startPos}, true
}

func (p *Parser) parseMultiRHS() ast.Expr {
	first := p.parseExpr()
	if p.cur().Type != token.COMMA {
		return first
	}
	elems := []ast.Expr{first}
	for p.cur().Type == token.COMMA {
		p.advance()
		elems = append(elems, p.parseExpr())
	}
	return &ast.TupleExpr{Elements: elems, Pos: first.NodePos()}
}

func (p *Parser) tryParseListDestructure(isConst bool) (*ast.DestructureListStmt, bool) {
	savedPos := p.pos
	savedErr := len(p.errors)
	startPos := p.advance().Pos // consume '['
	var names []string
	var restName string
	for p.cur().Type != token.RBRACKET && p.cur().Type != token.EOF {
		if p.cur().Type == token.ELLIPSIS {
			p.advance()
			if p.cur().Type != token.IDENT {
				p.pos = savedPos
				p.errors = p.errors[:savedErr]
				return nil, false
			}
			restName = p.advance().Value
			if p.cur().Type == token.COMMA {
				p.advance()
			}
			break
		}
		if p.cur().Type != token.IDENT {
			p.pos = savedPos
			p.errors = p.errors[:savedErr]
			return nil, false
		}
		names = append(names, p.advance().Value)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	if p.cur().Type != token.RBRACKET {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume ']'
	if p.cur().Type != token.ASSIGN {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume '='
	val := p.parseExpr()
	p.skipSemicolons()
	return &ast.DestructureListStmt{Names: names, RestName: restName, Value: val, IsConst: isConst, Pos: startPos}, true
}

func (p *Parser) tryParseObjectDestructure(isConst bool) (*ast.DestructureObjectStmt, bool) {
	savedPos := p.pos
	savedErr := len(p.errors)
	startPos := p.advance().Pos // consume '{'
	var fields []ast.DestructureField
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		if p.cur().Type != token.IDENT {
			p.pos = savedPos
			p.errors = p.errors[:savedErr]
			return nil, false
		}
		keyTok := p.advance()
		bind := keyTok.Value
		if p.cur().Type == token.COLON {
			p.advance()
			if p.cur().Type != token.IDENT {
				p.pos = savedPos
				p.errors = p.errors[:savedErr]
				return nil, false
			}
			bind = p.advance().Value
		}
		fields = append(fields, ast.DestructureField{Key: keyTok.Value, Bind: bind, Pos: keyTok.Pos})
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	if len(fields) == 0 || p.cur().Type != token.RBRACE {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume '}'
	if p.cur().Type != token.ASSIGN {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume '='
	val := p.parseExpr()
	p.skipSemicolons()
	return &ast.DestructureObjectStmt{Fields: fields, Value: val, IsConst: isConst, Pos: startPos}, true
}

func (p *Parser) tryParseUnpackFrom(isConst bool) (*ast.UnpackFromStmt, bool) {
	savedPos := p.pos
	savedErr := len(p.errors)
	nameTok := p.advance() // target ident
	p.advance()            // consume '='
	p.advance()            // consume '{'
	var slots []ast.UnpackSlot
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		slotPos := p.cur().Pos
		var slot ast.UnpackSlot
		slot.Pos = slotPos
		if p.cur().Type == token.IDENT && p.peek(1).Type == token.COLON {
			slot.FieldName = p.advance().Value
			p.advance() // consume ':'
		}
		if p.cur().Type == token.QUESTION {
			p.advance()
			slot.Kind = ast.UnpackCapture
		} else if p.cur().Type == token.IDENT && p.cur().Value == "_" {
			p.advance()
			slot.Kind = ast.UnpackDiscard
		} else {
			slot.Kind = ast.UnpackMatch
			slot.MatchExpr = p.parseExpr()
		}
		slots = append(slots, slot)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	if p.cur().Type != token.RBRACE {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume '}'
	if p.cur().Type != token.FROM {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		return nil, false
	}
	p.advance() // consume 'from'
	val := p.parseExpr()
	p.skipSemicolons()
	return &ast.UnpackFromStmt{TargetName: nameTok.Value, Slots: slots, Value: val, IsConst: isConst, Pos: nameTok.Pos}, true
}

func (p *Parser) parseTypedVarDecl(isConst bool) ast.Stmt {
	nameTok := p.advance()
	p.expect(token.COLON)
	typeRef := p.parseTypeRef()
	if _, ok := p.expect(token.ASSIGN); !ok {
		return nil
	}
	val := p.parseExpr()
	p.skipSemicolons()
	return &ast.VarDeclStmt{
		Name:    nameTok.Value,
		Type:    typeRef,
		Value:   val,
		IsConst: isConst,
		Pos:     nameTok.Pos,
	}
}

func (p *Parser) parseExprNoTrailing() ast.Expr {
	prev := p.noTrailingLambda
	p.noTrailingLambda = true
	e := p.parseExpr()
	p.noTrailingLambda = prev
	return e
}

func (p *Parser) parseIfStmt() *ast.IfStmt {
	ifTok := p.advance()
	cond := p.parseExprNoTrailing()
	thenBlk := p.parseBlockOrArrow(false)
	var elseStmt ast.Stmt
	if p.cur().Type == token.ELSE {
		p.advance()
		if p.cur().Type == token.IF {
			elseStmt = p.parseIfStmt()
		} else {
			elseStmt = p.parseBlockOrArrow(false)
		}
	}
	return &ast.IfStmt{Cond: cond, Then: thenBlk, Else: elseStmt, Pos: ifTok.Pos}
}

func (p *Parser) parseMatchStmt() *ast.MatchStmt {
	mTok := p.advance()
	subj := p.parseExprNoTrailing()
	if _, ok := p.expect(token.LBRACE); !ok {
		return nil
	}
	ms := &ast.MatchStmt{Subject: subj, Pos: mTok.Pos}
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
			break
		}
		armPos := p.cur().Pos
		arm := &ast.MatchArm{Pos: armPos}
		if p.cur().Type == token.IDENT && p.cur().Value == "_" && p.peek(1).Type != token.COLON {
			p.advance()
			arm.IsWildcard = true
		} else if p.cur().Type == token.IDENT && p.peek(1).Type == token.COLON {
			// Union type-narrowing arm: `x: int => ...` or `_: float => ...`
			arm.BindName = p.advance().Value
			p.advance() // consume ':'
			arm.BindType = p.parseTypeRef()
		} else if p.cur().Type == token.IDENT && p.peek(1).Type == token.IF {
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
		ms.Arms = append(ms.Arms, arm)
		p.skipSemicolons()
	}
	p.expect(token.RBRACE)
	return ms
}

func (p *Parser) parseMatchPattern() ast.Expr {
	startPos := p.cur().Pos
	lo := p.parseExpr()
	if p.cur().Type == token.DOTDOT {
		p.advance()
		hi := p.parseExpr()
		return &ast.RangeExpr{Start: lo, End: hi, Pos: startPos}
	}
	return lo
}

func (p *Parser) parseWhileStmt() *ast.WhileStmt {
	whileTok := p.advance()
	cond := p.parseExprNoTrailing()
	body := p.parseBlockOrArrow(false)
	return &ast.WhileStmt{Cond: cond, Body: body, Pos: whileTok.Pos}
}

func (p *Parser) parseForStmt() ast.Stmt {
	forTok := p.advance()
	varTok, ok := p.expect(token.IDENT)
	if !ok {
		return nil
	}
	var secondName string
	if p.cur().Type == token.COMMA {
		p.advance()
		v2, ok := p.expect(token.IDENT)
		if !ok {
			return nil
		}
		secondName = v2.Value
	}
	if _, ok := p.expect(token.IN); !ok {
		return nil
	}
	if secondName == "" && p.cur().Type == token.IDENT && p.cur().Value == "range" && p.peek(1).Type == token.LPAREN {
		rangeTok := p.advance()
		p.advance() // consume '('
		var args []ast.Expr
		if p.cur().Type != token.RPAREN {
			args = append(args, p.parseExpr())
			for p.cur().Type == token.COMMA {
				p.advance()
				args = append(args, p.parseExpr())
			}
		}
		p.expect(token.RPAREN)

		if len(args) < 1 || len(args) > 3 {
			p.errorf(rangeTok.Pos, "range() expects 1 to 3 arguments, got %d", len(args))
			return nil
		}

		var startExpr, endExpr, stepExpr ast.Expr
		switch len(args) {
		case 1:
			endExpr = args[0]
		case 2:
			startExpr = args[0]
			endExpr = args[1]
		case 3:
			startExpr = args[0]
			endExpr = args[1]
			stepExpr = args[2]
		}

		body := p.parseBlockOrArrow(false)
		return &ast.ForRangeStmt{
			VarName: varTok.Value,
			Start:   startExpr,
			End:     endExpr,
			Step:    stepExpr,
			Body:    body,
			Pos:     forTok.Pos,
		}
	}

	iterExpr := p.parseExprNoTrailing()
	body := p.parseBlockOrArrow(false)
	idxName := ""
	valName := varTok.Value
	if secondName != "" {
		idxName = varTok.Value
		valName = secondName
	}
	return &ast.ForEachStmt{
		IndexName: idxName,
		ValueName: valName,
		Iterable:  iterExpr,
		Body:      body,
		Pos:       forTok.Pos,
	}
}

func (p *Parser) parseReturnStmt() *ast.ReturnStmt {
	retTok := p.advance()
	next := p.cur()
	if next.Type == token.RBRACE || next.Type == token.SEMICOLON || next.Type == token.EOF || next.Pos.Line > retTok.Pos.Line {
		p.skipSemicolons()
		return &ast.ReturnStmt{Value: nil, Pos: retTok.Pos}
	}
	val := p.parseExpr()
	if p.cur().Type == token.COMMA {
		elems := []ast.Expr{val}
		for p.cur().Type == token.COMMA {
			p.advance()
			elems = append(elems, p.parseExpr())
		}
		val = &ast.TupleExpr{Elements: elems, Pos: val.NodePos()}
	}
	p.skipSemicolons()
	return &ast.ReturnStmt{Value: val, Pos: retTok.Pos}
}

// Expressions (precedence climbing)

func (p *Parser) parseExpr() ast.Expr {
	return p.parseOr()
}

func (p *Parser) parseOr() ast.Expr {
	left := p.parseAnd()
	for p.cur().Type == token.OR {
		op := p.advance()
		right := p.parseAnd()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseAnd() ast.Expr {
	left := p.parseBitOr()
	for p.cur().Type == token.AND {
		op := p.advance()
		right := p.parseBitOr()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseBitOr() ast.Expr {
	left := p.parseBitXor()
	for p.cur().Type == token.BIT_OR {
		op := p.advance()
		right := p.parseBitXor()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseBitXor() ast.Expr {
	left := p.parseBitAnd()
	for p.cur().Type == token.BIT_XOR {
		op := p.advance()
		right := p.parseBitAnd()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseBitAnd() ast.Expr {
	left := p.parseEquality()
	for p.cur().Type == token.BIT_AND {
		op := p.advance()
		right := p.parseEquality()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseEquality() ast.Expr {
	left := p.parseComparison()
	for p.cur().Type == token.EQ || p.cur().Type == token.NEQ {
		op := p.advance()
		right := p.parseComparison()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseComparison() ast.Expr {
	left := p.parseShift()
	for p.cur().Type == token.LT || p.cur().Type == token.LTE || p.cur().Type == token.GT || p.cur().Type == token.GTE || p.cur().Type == token.IS {
		if p.cur().Type == token.IS {
			isTok := p.advance()
			tref := p.parseTypeRef()
			left = &ast.IsExpr{Expr: left, Type: tref, Pos: isTok.Pos}
			continue
		}
		op := p.advance()
		right := p.parseShift()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseShift() ast.Expr {
	left := p.parseAdditive()
	for p.cur().Type == token.SHL || p.cur().Type == token.SHR {
		op := p.advance()
		right := p.parseAdditive()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseAdditive() ast.Expr {
	left := p.parseMultiplicative()
	for p.cur().Type == token.ADD || p.cur().Type == token.SUB {
		op := p.advance()
		right := p.parseMultiplicative()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseMultiplicative() ast.Expr {
	left := p.parseUnary()
	for p.cur().Type == token.MUL || p.cur().Type == token.DIV || p.cur().Type == token.FLOOR_DIV || p.cur().Type == token.MOD || p.cur().Type == token.AT {
		op := p.advance()
		right := p.parseUnary()
		left = &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parseUnary() ast.Expr {
	switch p.cur().Type {
	case token.UP:
		tok := p.advance()
		// Support fluent chaining directly on `up fn(args...).then { ... }.recover { ... }.await()`
		if p.cur().Type == token.IDENT && (p.peek(1).Type == token.LPAREN || p.peek(1).Type == token.LT) {
			fnIdent := &ast.IdentExpr{Name: p.advance().Value, Pos: tok.Pos}
			var typeArgs []*ast.TypeRef
			if p.cur().Type == token.LT {
				if ta, ok := p.tryParseCallTypeArgs(); ok {
					typeArgs = ta
				}
			}
			if p.cur().Type == token.LPAREN {
				lparen := p.advance()
				args := p.parseCallArgs()
				p.expect(token.RPAREN)
				upExpr := ast.Expr(&ast.UpExpr{
					Target: &ast.CallExpr{Callee: fnIdent, TypeArgs: typeArgs, Args: args, Pos: lparen.Pos},
					Pos:    tok.Pos,
				})
				return p.continuePostfix(upExpr)
			}
			return &ast.UpExpr{Target: p.continuePostfix(fnIdent), Pos: tok.Pos}
		}
		target := p.parseUnary()
		return &ast.UpExpr{Target: target, Pos: tok.Pos}
	case token.DOWN:
		tok := p.advance()
		target := p.parseUnary()
		return &ast.DownExpr{Target: target, Pos: tok.Pos}
	case token.SIDE:
		tok := p.advance()
		target := p.parsePostfix()
		call, ok := target.(*ast.CallExpr)
		if !ok {
			p.errorf(tok.Pos, "'side' expression requires a side function call")
			return nil
		}
		return &ast.SideExpr{Call: call, Pos: tok.Pos}
	case token.SUB, token.NOT, token.BIT_NOT:
		op := p.advance()
		operand := p.parseUnary()
		return &ast.UnaryExpr{Op: op.Type, Operand: operand, Pos: op.Pos}
	}
	return p.parsePower()
}

func (p *Parser) parsePower() ast.Expr {
	left := p.parsePostfix()
	if p.cur().Type == token.POW {
		op := p.advance()
		right := p.parseUnary() // right-associative and allows 2 ** -3
		return &ast.BinaryExpr{Left: left, Op: op.Type, Right: right, Pos: op.Pos}
	}
	return left
}

func (p *Parser) parsePostfix() ast.Expr {
	expr := p.parsePrimary()
	if expr == nil {
		return nil
	}
	return p.continuePostfix(expr)
}

func (p *Parser) continuePostfix(expr ast.Expr) ast.Expr {
	for {
		switch p.cur().Type {
		case token.DOT:
			_ = p.advance()
			var fieldTok token.Token
			if p.cur().Type == token.IDENT || p.cur().Type == token.DOWN || p.cur().Type == token.UP {
				fieldTok = p.advance()
			} else {
				var ok bool
				fieldTok, ok = p.expect(token.IDENT)
				if !ok {
					return expr
				}
			}
			expr = &ast.FieldAccessExpr{Object: expr, Field: fieldTok.Value, Pos: fieldTok.Pos}
		case token.LT:
			// Speculative parse for explicit generic call: `fn<T1, T2>(args...)` vs comparison `a < b`
			if typeArgs, ok := p.tryParseCallTypeArgs(); ok {
				lparen := p.advance()
				args := p.parseCallArgs()
				p.expect(token.RPAREN)
				expr = &ast.CallExpr{Callee: expr, TypeArgs: typeArgs, Args: args, Pos: lparen.Pos}
				continue
			}
			return expr
		case token.LPAREN:
			if p.pos > 0 && p.cur().Pos.Line > p.tokens[p.pos-1].Pos.Line {
				return expr
			}
			lparen := p.advance()
			args := p.parseCallArgs()
			p.expect(token.RPAREN)
			call := &ast.CallExpr{Callee: expr, Args: args, Pos: lparen.Pos}
			// Kotlin-style trailing block lambda after args: `xs.reduce(0) { acc, x => acc + x }`
			if !p.noTrailingLambda && p.cur().Type == token.LBRACE && (p.pos == 0 || p.cur().Pos.Line == p.tokens[p.pos-1].Pos.Line) {
				if _, isFA := expr.(*ast.FieldAccessExpr); isFA {
					lam := p.parseBracedLambda()
					call.Args = append(call.Args, lam)
				}
			}
			expr = call
		case token.LBRACE:
			// Kotlin-style trailing block lambda without parens: `xs.map { it * 2 }`
			if !p.noTrailingLambda && (p.pos == 0 || p.cur().Pos.Line == p.tokens[p.pos-1].Pos.Line) {
				if _, isFA := expr.(*ast.FieldAccessExpr); isFA {
					lPos := p.cur().Pos
					lam := p.parseBracedLambda()
					expr = &ast.CallExpr{Callee: expr, Args: []ast.Expr{lam}, Pos: lPos}
					continue
				}
			}
			return expr
		case token.LBRACKET:
			if p.pos > 0 && p.cur().Pos.Line > p.tokens[p.pos-1].Pos.Line {
				return expr
			}
			lb := p.advance()
			idx := p.parseExpr()
			p.expect(token.RBRACKET)
			expr = &ast.IndexExpr{Object: expr, Index: idx, Pos: lb.Pos}
		default:
			return expr
		}
	}
}

func (p *Parser) parsePrimary() ast.Expr {
	tok := p.cur()
	switch tok.Type {
	case token.NIL:
		p.advance()
		return &ast.NilLit{Pos: tok.Pos}
	case token.TRUE:
		p.advance()
		return &ast.BoolLit{Value: true, Pos: tok.Pos}
	case token.FALSE:
		p.advance()
		return &ast.BoolLit{Value: false, Pos: tok.Pos}
	case token.INT:
		p.advance()
		val, err := strconv.ParseInt(tok.Value, 0, 64)
		if err != nil {
			if uval, uerr := strconv.ParseUint(tok.Value, 0, 64); uerr == nil {
				return &ast.IntLit{Value: int64(uval), Pos: tok.Pos}
			}
			p.errorf(tok.Pos, "invalid integer literal %q: %v", tok.Value, err)
			return &ast.IntLit{Value: 0, Pos: tok.Pos}
		}
		return &ast.IntLit{Value: val, Pos: tok.Pos}
	case token.FLOAT:
		p.advance()
		val, err := strconv.ParseFloat(tok.Value, 64)
		if err != nil {
			p.errorf(tok.Pos, "invalid float literal %q: %v", tok.Value, err)
			return &ast.FloatLit{Value: 0, Raw: tok.Value, Pos: tok.Pos}
		}
		return &ast.FloatLit{Value: val, Raw: tok.Value, Pos: tok.Pos}
	case token.BYTE:
		p.advance()
		var b byte
		if len(tok.Value) > 0 {
			b = tok.Value[0]
		}
		return &ast.ByteLit{Value: b, Pos: tok.Pos}
	case token.STRING:
		p.advance()
		return &ast.StringLit{Value: tok.Value, Pos: tok.Pos}
	case token.FSTRING:
		p.advance()
		return p.parseFString(tok.Value, tok.Pos, tok.QuoteLen)
	case token.LT:
		return p.parsePipeLit()
	case token.LBRACKET:
		p.advance()
		var elems []ast.Expr
		parseElem := func() ast.Expr {
			if p.cur().Type == token.ELLIPSIS {
				ep := p.advance().Pos
				return &ast.SpreadExpr{Expr: p.parseExpr(), Pos: ep}
			}
			return p.parseExpr()
		}
		if p.cur().Type != token.RBRACKET {
			elems = append(elems, parseElem())
			for p.cur().Type == token.COMMA {
				p.advance()
				if p.cur().Type == token.RBRACKET {
					break
				}
				elems = append(elems, parseElem())
			}
		}
		p.expect(token.RBRACKET)
		return &ast.ListLit{Elements: elems, Pos: tok.Pos}
	case token.LBRACE:
		return p.parseMapOrBracedLambda()
	case token.FREEZE:
		p.advance()
		if p.cur().Type == token.LPAREN {
			p.advance()
			inner := p.parseExpr()
			p.expect(token.RPAREN)
			return &ast.FreezeExpr{Expr: inner, Pos: tok.Pos}
		}
		inner := p.parseUnary()
		return &ast.FreezeExpr{Expr: inner, Pos: tok.Pos}
	case token.FROM:
		return p.parseQueryExpr()
	case token.THIS:
		p.advance()
		return &ast.ThisExpr{Pos: tok.Pos}
	case token.SUPER:
		p.advance()
		return &ast.SuperExpr{Pos: tok.Pos}
	case token.IDENT:
		if !p.noTrailingLambda && p.peek(1).Type == token.FAT_ARROW {
			p.advance()
			p.advance() // consume =>
			return p.finishArrowLambda([]*ast.Param{{Name: tok.Value, Pos: tok.Pos}}, tok.Pos)
		}
		p.advance()
		return &ast.IdentExpr{Name: tok.Value, Pos: tok.Pos}
	case token.LPAREN:
		if !p.noTrailingLambda {
			if lam, ok := p.tryParseParenLambda(); ok {
				return lam
			}
		}
		p.advance()
		expr := p.parseExpr()
		if p.cur().Type == token.COMMA {
			elems := []ast.Expr{expr}
			for p.cur().Type == token.COMMA {
				p.advance()
				if p.cur().Type == token.RPAREN {
					break
				}
				elems = append(elems, p.parseExpr())
			}
			p.expect(token.RPAREN)
			return &ast.TupleExpr{Elements: elems, Pos: tok.Pos}
		}
		p.expect(token.RPAREN)
		return expr
	default:
		p.errorf(tok.Pos, "unexpected token %s (%q) in expression", tok.Type, tok.Value)
		p.advance()
		return nil
	}
}

func (p *Parser) finishArrowLambda(params []*ast.Param, pos token.Pos) *ast.LambdaExpr {
	if p.cur().Type == token.LBRACE {
		blk := p.parseBlock(false)
		return &ast.LambdaExpr{Params: params, BodyBlock: blk, Pos: pos}
	}
	body := p.parseExpr()
	return &ast.LambdaExpr{Params: params, BodyExpr: body, Pos: pos}
}

func (p *Parser) tryParseParenLambda() (*ast.LambdaExpr, bool) {
	savedPos := p.pos
	savedErr := len(p.errors)
	savedToks := append([]token.Token(nil), p.tokens...)

	startPos := p.advance().Pos // consume '('
	var params []*ast.Param
	if p.cur().Type != token.RPAREN {
		for {
			if p.cur().Type != token.IDENT {
				p.pos = savedPos
				p.errors = p.errors[:savedErr]
				p.tokens = savedToks
				return nil, false
			}
			ptok := p.advance()
			var ptype *ast.TypeRef
			if p.cur().Type == token.COLON {
				p.advance()
				ptype = p.parseTypeRef()
				if ptype == nil || len(p.errors) > savedErr {
					p.pos = savedPos
					p.errors = p.errors[:savedErr]
					p.tokens = savedToks
					return nil, false
				}
			}
			params = append(params, &ast.Param{Name: ptok.Value, Type: ptype, Pos: ptok.Pos})
			if p.cur().Type == token.COMMA {
				p.advance()
				continue
			}
			break
		}
	}
	if p.cur().Type != token.RPAREN {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		p.tokens = savedToks
		return nil, false
	}
	p.advance() // consume ')'
	if p.cur().Type != token.FAT_ARROW {
		p.pos = savedPos
		p.errors = p.errors[:savedErr]
		p.tokens = savedToks
		return nil, false
	}
	p.advance() // consume '=>'
	return p.finishArrowLambda(params, startPos), true
}

func (p *Parser) parseMapOrBracedLambda() ast.Expr {
	startPos := p.cur().Pos
	// `{}` -> empty map literal
	if p.peek(1).Type == token.RBRACE {
		p.advance()
		p.advance()
		return &ast.MapLit{Pos: startPos}
	}
	// `{ ...other_map, "key": val }` -> map literal starting with spread
	if p.peek(1).Type == token.ELLIPSIS {
		p.advance() // consume '{'
		var entries []ast.MapEntry
		for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
			if p.cur().Type == token.ELLIPSIS {
				p.advance()
				v := p.parseExpr()
				entries = append(entries, ast.MapEntry{Value: v, IsSpread: true})
			} else {
				k := p.parseExpr()
				p.expect(token.COLON)
				v := p.parseExpr()
				entries = append(entries, ast.MapEntry{Key: k, Value: v})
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
		return &ast.MapLit{Entries: entries, Pos: startPos}
	}
	// Speculatively check if `{ key: val, ... }`
	savedPos := p.pos
	savedErr := len(p.errors)
	savedToks := append([]token.Token(nil), p.tokens...)
	p.advance() // consume '{'
	firstKey := p.parseExpr()
	if firstKey != nil && len(p.errors) == savedErr && p.cur().Type == token.COLON {
		p.advance() // consume ':'
		firstVal := p.parseExpr()
		entries := []ast.MapEntry{{Key: firstKey, Value: firstVal}}
		for p.cur().Type == token.COMMA {
			p.advance()
			if p.cur().Type == token.RBRACE {
				break
			}
			if p.cur().Type == token.ELLIPSIS {
				p.advance()
				v := p.parseExpr()
				entries = append(entries, ast.MapEntry{Value: v, IsSpread: true})
			} else {
				k := p.parseExpr()
				p.expect(token.COLON)
				v := p.parseExpr()
				entries = append(entries, ast.MapEntry{Key: k, Value: v})
			}
		}
		p.expect(token.RBRACE)
		return &ast.MapLit{Entries: entries, Pos: startPos}
	}
	p.pos = savedPos
	p.errors = p.errors[:savedErr]
	p.tokens = savedToks
	return p.parseBracedLambda()
}

func (p *Parser) parseBracedLambda() *ast.LambdaExpr {
	lbrace := p.advance() // consume '{'
	// Check explicit Kotlin braced params: `{ a, b => expr }` or `{ x: int => expr }`
	savedPos := p.pos
	savedErr := len(p.errors)
	savedToks := append([]token.Token(nil), p.tokens...)
	var params []*ast.Param
	parsedParams := false
	if p.cur().Type == token.IDENT {
		for {
			if p.cur().Type != token.IDENT {
				break
			}
			ptok := p.advance()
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
		if len(p.errors) == savedErr && p.cur().Type == token.FAT_ARROW {
			p.advance() // consume '=>'
			parsedParams = true
		} else {
			p.pos = savedPos
			p.errors = p.errors[:savedErr]
			p.tokens = savedToks
			params = nil
		}
	}

	// Parse body inside `{ ... }`: either a single expression or statements ending with optional expr
	var stmts []ast.Stmt
	for p.cur().Type != token.RBRACE && p.cur().Type != token.EOF {
		p.skipSemicolons()
		if p.cur().Type == token.RBRACE || p.cur().Type == token.EOF {
			break
		}
		stmts = append(stmts, p.parseStmt())
		p.skipSemicolons()
	}
	p.expect(token.RBRACE)

	lam := &ast.LambdaExpr{
		Params:     params,
		ImplicitIt: !parsedParams,
		Pos:        lbrace.Pos,
	}
	if len(stmts) == 1 {
		if es, ok := stmts[0].(*ast.ExprStmt); ok {
			lam.BodyExpr = es.Expr
			return lam
		}
	}
	lam.BodyBlock = &ast.BlockStmt{Stmts: stmts, Pos: lbrace.Pos}
	return lam
}

func (p *Parser) parseCallArgs() []ast.Expr {
	prev := p.noTrailingLambda
	p.noTrailingLambda = false
	defer func() { p.noTrailingLambda = prev }()
	var args []ast.Expr
	if p.cur().Type == token.RPAREN {
		return args
	}
	for {
		if p.cur().Type == token.ELLIPSIS {
			pos := p.advance().Pos
			args = append(args, &ast.SpreadExpr{Expr: p.parseExpr(), Pos: pos})
		} else {
			args = append(args, p.parseExpr())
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
	return args
}

func (p *Parser) tryParseCallTypeArgs() ([]*ast.TypeRef, bool) {
	savedPos := p.pos
	savedErrLen := len(p.errors)
	savedToks := append([]token.Token(nil), p.tokens...)

	p.advance() // consume '<'
	var args []*ast.TypeRef
	for p.cur().Type != token.GT && p.cur().Type != token.SHR && p.cur().Type != token.EOF {
		ta := p.parseTypeRef()
		if ta == nil || len(p.errors) > savedErrLen {
			p.pos = savedPos
			p.errors = p.errors[:savedErrLen]
			p.tokens = savedToks
			return nil, false
		}
		args = append(args, ta)
		if p.cur().Type == token.COMMA {
			p.advance()
			continue
		}
		break
	}
	if len(args) == 0 || !p.expectClosingGT() || len(p.errors) > savedErrLen || p.cur().Type != token.LPAREN {
		p.pos = savedPos
		p.errors = p.errors[:savedErrLen]
		p.tokens = savedToks
		return nil, false
	}
	return args, true
}
