package optimizer

import (
	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

type OptStats struct {
	ConstantsFolded   int
	DeadBranchesCut   int
	DeadStmtsCut      int
	SelfTailCalls     int
	GeneralTailCalls  int
	DirectEscapeFuncs int
}

type OptInfo struct {
	Stats            OptStats
	SelfTailReturns  map[*ast.ReturnStmt]bool
	TailCallReturns  map[*ast.ReturnStmt]bool
	SelfTailFuncs    map[*types.CheckedFunc]bool
	DirectAllocFuncs map[*types.CheckedFunc]bool
}

// Optimize performs constant folding, algebraic simplification, dead branch/code elimination,
// tail-call/tail-recursion detection, and direct-escape scope analysis on the checked AST.
func Optimize(prog *ast.Program, res *types.CheckResult) *OptInfo {
	info := &OptInfo{
		SelfTailReturns:  make(map[*ast.ReturnStmt]bool),
		TailCallReturns:  make(map[*ast.ReturnStmt]bool),
		SelfTailFuncs:    make(map[*types.CheckedFunc]bool),
		DirectAllocFuncs: make(map[*types.CheckedFunc]bool),
	}

	opt := &optimizer{res: res, info: info}
	for _, cf := range res.FuncOrder {
		opt.optimizeFunc(cf)
	}
	return info
}

type optimizer struct {
	res     *types.CheckResult
	info    *OptInfo
	curFunc *types.CheckedFunc
}

func (o *optimizer) exprType(e ast.Expr) *types.Type {
	if o.curFunc != nil {
		if t, ok := o.curFunc.ExprTypes[e]; ok {
			return t
		}
	}
	if t, ok := o.res.ExprTypes[e]; ok {
		return t
	}
	return types.TypeInvalid
}

func (o *optimizer) setExprType(e ast.Expr, t *types.Type) {
	o.res.ExprTypes[e] = t
	if o.curFunc != nil {
		o.curFunc.ExprTypes[e] = t
	}
}

func (o *optimizer) callTarget(call *ast.CallExpr) *types.CallTarget {
	if o.curFunc != nil {
		if t, ok := o.curFunc.CallInfo[call]; ok {
			return t
		}
	}
	return o.res.CallTargets[call]
}

func (o *optimizer) optimizeFunc(cf *types.CheckedFunc) {
	o.curFunc = cf
	if cf.Decl == nil || cf.Decl.Body == nil {
		return
	}
	cf.Decl.Body.Stmts = o.optStmts(cf.Decl.Body.Stmts)
	if !cf.IsSide {
		o.detectTailCalls(cf, cf.Decl.Body)
	}

	if cf.ReturnType != nil && cf.ReturnType.IsHeapHandle() && !cf.IsSide && !o.info.SelfTailFuncs[cf] {
		if o.isDirectEscapeOnly(cf.Decl.Body) {
			o.info.DirectAllocFuncs[cf] = true
			o.info.Stats.DirectEscapeFuncs++
		}
	}
}

func (o *optimizer) isDirectEscapeOnly(blk *ast.BlockStmt) bool {
	if blk == nil {
		return true
	}
	for _, s := range blk.Stmts {
		switch st := s.(type) {
		case *ast.ReturnStmt:
			if o.exprHasForbiddenLocalSideEffect(st.Value) {
				return false
			}
		case *ast.IfStmt:
			if o.exprHasForbiddenLocalSideEffect(st.Cond) || !o.isDirectEscapeOnly(st.Then) {
				return false
			}
			if st.Else != nil {
				switch eb := st.Else.(type) {
				case *ast.BlockStmt:
					if !o.isDirectEscapeOnly(eb) {
						return false
					}
				case *ast.IfStmt:
					if !o.isDirectEscapeOnly(&ast.BlockStmt{Stmts: []ast.Stmt{eb}}) {
						return false
					}
				}
			}
		default:
			// Any local variable declaration, loop, or statement could create non-escaping locals
			return false
		}
	}
	return true
}

func (o *optimizer) exprHasForbiddenLocalSideEffect(e ast.Expr) bool {
	if e == nil {
		return false
	}
	switch ex := e.(type) {
	case *ast.UpExpr, *ast.DownExpr:
		return true
	case *ast.UnaryExpr:
		return o.exprHasForbiddenLocalSideEffect(ex.Operand)
	case *ast.BinaryExpr:
		return o.exprHasForbiddenLocalSideEffect(ex.Left) || o.exprHasForbiddenLocalSideEffect(ex.Right)
	case *ast.FieldAccessExpr:
		return o.exprHasForbiddenLocalSideEffect(ex.Object)
	case *ast.IndexExpr:
		return o.exprHasForbiddenLocalSideEffect(ex.Object) || o.exprHasForbiddenLocalSideEffect(ex.Index)
	case *ast.CallExpr:
		for _, a := range ex.Args {
			if o.exprHasForbiddenLocalSideEffect(a) {
				return true
			}
		}
		return false
	case *ast.SideExpr:
		return true
	default:
		return false
	}
}

func (o *optimizer) optStmts(stmts []ast.Stmt) []ast.Stmt {
	out := make([]ast.Stmt, 0, len(stmts))
	for i, s := range stmts {
		optS, keep := o.optStmt(s)
		if keep && optS != nil {
			out = append(out, optS)
		}
		switch optS.(type) {
		case *ast.ReturnStmt, *ast.BreakStmt, *ast.ContinueStmt:
			if i+1 < len(stmts) {
				o.info.Stats.DeadStmtsCut += len(stmts) - (i + 1)
			}
			return out
		}
	}
	return out
}

func (o *optimizer) optStmt(stmt ast.Stmt) (ast.Stmt, bool) {
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		s.Stmts = o.optStmts(s.Stmts)
		return s, true

	case *ast.VarDeclStmt:
		s.Value = o.optExpr(s.Value)
		return s, true

	case *ast.AssignStmt:
		s.Value = o.optExpr(s.Value)
		if fa, ok := s.Target.(*ast.FieldAccessExpr); ok {
			fa.Object = o.optExpr(fa.Object)
		} else if idx, ok := s.Target.(*ast.IndexExpr); ok {
			idx.Object = o.optExpr(idx.Object)
			idx.Index = o.optExpr(idx.Index)
		}
		return s, true

	case *ast.ExprStmt:
		s.Expr = o.optExpr(s.Expr)
		return s, true

	case *ast.ReturnStmt:
		if s.Value != nil {
			s.Value = o.optExpr(s.Value)
		}
		return s, true

	case *ast.IfStmt:
		s.Cond = o.optExpr(s.Cond)
		s.Then.Stmts = o.optStmts(s.Then.Stmts)
		if s.Else != nil {
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				eb.Stmts = o.optStmts(eb.Stmts)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				optE, _ := o.optStmt(ei)
				s.Else = optE
			}
		}
		if bl, ok := s.Cond.(*ast.BoolLit); ok {
			o.info.Stats.DeadBranchesCut++
			if bl.Value {
				return s.Then, true
			}
			if s.Else != nil {
				return s.Else, true
			}
			return nil, false
		}
		return s, true

	case *ast.MatchStmt:
		s.Subject = o.optExpr(s.Subject)
		for _, arm := range s.Arms {
			for i, pat := range arm.Patterns {
				if rng, isRng := pat.(*ast.RangeExpr); isRng {
					rng.Start = o.optExpr(rng.Start)
					rng.End = o.optExpr(rng.End)
				} else {
					arm.Patterns[i] = o.optExpr(pat)
				}
			}
			if arm.Guard != nil {
				arm.Guard = o.optExpr(arm.Guard)
			}
			arm.Body, _ = o.optStmt(arm.Body)
		}
		return s, true

	case *ast.WhileStmt:
		s.Cond = o.optExpr(s.Cond)
		s.Body.Stmts = o.optStmts(s.Body.Stmts)
		if bl, ok := s.Cond.(*ast.BoolLit); ok && !bl.Value {
			o.info.Stats.DeadBranchesCut++
			return nil, false
		}
		return s, true

	case *ast.ForRangeStmt:
		if s.Start != nil {
			s.Start = o.optExpr(s.Start)
		}
		s.End = o.optExpr(s.End)
		if s.Step != nil {
			s.Step = o.optExpr(s.Step)
		}
		s.Body.Stmts = o.optStmts(s.Body.Stmts)
		return s, true

	default:
		return stmt, true
	}
}

func (o *optimizer) optExpr(expr ast.Expr) ast.Expr {
	if expr == nil {
		return nil
	}
	origType := o.exprType(expr)
	switch e := expr.(type) {
	case *ast.UnaryExpr:
		e.Operand = o.optExpr(e.Operand)
		switch e.Op {
		case token.SUB:
			if il, ok := e.Operand.(*ast.IntLit); ok {
				o.info.Stats.ConstantsFolded++
				r := &ast.IntLit{Value: -il.Value, Pos: e.Pos}
				o.setExprType(r, origType)
				return r
			}
			if fl, ok := e.Operand.(*ast.FloatLit); ok {
				o.info.Stats.ConstantsFolded++
				r := &ast.FloatLit{Value: -fl.Value, Pos: e.Pos}
				o.setExprType(r, origType)
				return r
			}
		case token.NOT:
			if bl, ok := e.Operand.(*ast.BoolLit); ok {
				o.info.Stats.ConstantsFolded++
				r := &ast.BoolLit{Value: !bl.Value, Pos: e.Pos}
				o.setExprType(r, origType)
				return r
			}
		case token.BIT_NOT:
			if il, ok := e.Operand.(*ast.IntLit); ok {
				o.info.Stats.ConstantsFolded++
				r := &ast.IntLit{Value: ^il.Value, Pos: e.Pos}
				o.setExprType(r, origType)
				return r
			}
		}
		return e

	case *ast.BinaryExpr:
		e.Left = o.optExpr(e.Left)
		e.Right = o.optExpr(e.Right)

		// Integer constant folding
		if l, lok := e.Left.(*ast.IntLit); lok {
			if r, rok := e.Right.(*ast.IntLit); rok {
				if folded := o.foldIntBinOp(e.Pos, e.Op, l.Value, r.Value, origType); folded != nil {
					o.info.Stats.ConstantsFolded++
					return folded
				}
			}
		}
		// Float constant folding
		if l, lok := e.Left.(*ast.FloatLit); lok {
			if r, rok := e.Right.(*ast.FloatLit); rok {
				if folded := o.foldFloatBinOp(e.Pos, e.Op, l.Value, r.Value, origType); folded != nil {
					o.info.Stats.ConstantsFolded++
					return folded
				}
			}
		}
		// Bool constant folding
		if l, lok := e.Left.(*ast.BoolLit); lok {
			if r, rok := e.Right.(*ast.BoolLit); rok {
				var res bool
				matched := true
				switch e.Op {
				case token.AND:
					res = l.Value && r.Value
				case token.OR:
					res = l.Value || r.Value
				case token.EQ:
					res = l.Value == r.Value
				case token.NEQ:
					res = l.Value != r.Value
				default:
					matched = false
				}
				if matched {
					o.info.Stats.ConstantsFolded++
					out := &ast.BoolLit{Value: res, Pos: e.Pos}
					o.setExprType(out, types.TypeBool)
					return out
				}
			}
		}
		// String literal concat folding
		if l, lok := e.Left.(*ast.StringLit); lok {
			if r, rok := e.Right.(*ast.StringLit); rok && e.Op == token.ADD {
				o.info.Stats.ConstantsFolded++
				out := &ast.StringLit{Value: l.Value + r.Value, Pos: e.Pos}
				o.setExprType(out, types.TypeString)
				return out
			}
		}

		// Algebraic identities
		if r, rok := e.Right.(*ast.IntLit); rok {
			switch {
			case (e.Op == token.ADD || e.Op == token.SUB || e.Op == token.BIT_OR || e.Op == token.BIT_XOR || e.Op == token.SHL || e.Op == token.SHR) && r.Value == 0:
				o.info.Stats.ConstantsFolded++
				return e.Left
			case (e.Op == token.MUL || e.Op == token.DIV) && r.Value == 1:
				o.info.Stats.ConstantsFolded++
				return e.Left
			}
		}
		if l, lok := e.Left.(*ast.IntLit); lok {
			switch {
			case (e.Op == token.ADD || e.Op == token.BIT_OR || e.Op == token.BIT_XOR) && l.Value == 0:
				o.info.Stats.ConstantsFolded++
				return e.Right
			case e.Op == token.MUL && l.Value == 1:
				o.info.Stats.ConstantsFolded++
				return e.Right
			}
		}
		return e

	case *ast.CallExpr:
		if fa, ok := e.Callee.(*ast.FieldAccessExpr); ok {
			fa.Object = o.optExpr(fa.Object)
		}
		for i, a := range e.Args {
			e.Args[i] = o.optExpr(a)
		}
		return e

	case *ast.FieldAccessExpr:
		e.Object = o.optExpr(e.Object)
		return e

	case *ast.IndexExpr:
		e.Object = o.optExpr(e.Object)
		e.Index = o.optExpr(e.Index)
		return e

	case *ast.ListLit:
		for i, el := range e.Elements {
			e.Elements[i] = o.optExpr(el)
		}
		return e

	case *ast.MapLit:
		for i := range e.Entries {
			e.Entries[i].Key = o.optExpr(e.Entries[i].Key)
			e.Entries[i].Value = o.optExpr(e.Entries[i].Value)
		}
		return e

	case *ast.LambdaExpr:
		if e.BodyExpr != nil {
			e.BodyExpr = o.optExpr(e.BodyExpr)
		}
		if e.BodyBlock != nil {
			e.BodyBlock.Stmts = o.optStmts(e.BodyBlock.Stmts)
		}
		return e

	case *ast.UpExpr:
		e.Target = o.optExpr(e.Target)
		return e

	case *ast.DownExpr:
		e.Target = o.optExpr(e.Target)
		return e

	case *ast.SpreadExpr:
		e.Expr = o.optExpr(e.Expr)
		return e

	case *ast.SideExpr:
		for i, a := range e.Call.Args {
			e.Call.Args[i] = o.optExpr(a)
		}
		return e

	default:
		return expr
	}
}

func (o *optimizer) foldIntBinOp(pos token.Pos, op token.TokenType, a, b int64, origType *types.Type) ast.Expr {
	switch op {
	case token.ADD:
		r := &ast.IntLit{Value: a + b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.SUB:
		r := &ast.IntLit{Value: a - b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.MUL:
		r := &ast.IntLit{Value: a * b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.DIV:
		if b == 0 {
			return nil // preserve runtime div-by-zero error
		}
		r := &ast.IntLit{Value: a / b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.MOD:
		if b == 0 {
			return nil
		}
		r := &ast.IntLit{Value: a % b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.BIT_AND:
		r := &ast.IntLit{Value: a & b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.BIT_OR:
		r := &ast.IntLit{Value: a | b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.BIT_XOR:
		r := &ast.IntLit{Value: a ^ b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.SHL:
		if b < 0 || b >= 64 {
			return nil
		}
		r := &ast.IntLit{Value: a << uint(b), Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.SHR:
		if b < 0 || b >= 64 {
			return nil
		}
		r := &ast.IntLit{Value: a >> uint(b), Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.EQ:
		r := &ast.BoolLit{Value: a == b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.NEQ:
		r := &ast.BoolLit{Value: a != b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.LT:
		r := &ast.BoolLit{Value: a < b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.LTE:
		r := &ast.BoolLit{Value: a <= b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.GT:
		r := &ast.BoolLit{Value: a > b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.GTE:
		r := &ast.BoolLit{Value: a >= b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	}
	return nil
}

func (o *optimizer) foldFloatBinOp(pos token.Pos, op token.TokenType, a, b float64, origType *types.Type) ast.Expr {
	switch op {
	case token.ADD:
		r := &ast.FloatLit{Value: a + b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.SUB:
		r := &ast.FloatLit{Value: a - b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.MUL:
		r := &ast.FloatLit{Value: a * b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.DIV:
		r := &ast.FloatLit{Value: a / b, Pos: pos}
		o.setExprType(r, origType)
		return r
	case token.EQ:
		r := &ast.BoolLit{Value: a == b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.NEQ:
		r := &ast.BoolLit{Value: a != b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.LT:
		r := &ast.BoolLit{Value: a < b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.LTE:
		r := &ast.BoolLit{Value: a <= b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.GT:
		r := &ast.BoolLit{Value: a > b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	case token.GTE:
		r := &ast.BoolLit{Value: a >= b, Pos: pos}
		o.setExprType(r, types.TypeBool)
		return r
	}
	return nil
}

func (o *optimizer) detectTailCalls(cf *types.CheckedFunc, blk *ast.BlockStmt) {
	if blk == nil {
		return
	}
	for _, s := range blk.Stmts {
		switch st := s.(type) {
		case *ast.ReturnStmt:
			call, ok := st.Value.(*ast.CallExpr)
			if !ok {
				continue
			}
			ct := o.callTarget(call)
			if ct == nil || ct.Kind != types.CallFunc || ct.Func == nil {
				continue
			}
			if ct.Func == cf && cf.ReceiverType == nil {
				o.info.SelfTailReturns[st] = true
				o.info.SelfTailFuncs[cf] = true
				o.info.Stats.SelfTailCalls++
			} else if ct.Func.ReturnType != nil && cf.ReturnType != nil && ct.Func.ReturnType.Equal(cf.ReturnType) {
				o.info.TailCallReturns[st] = true
				o.info.Stats.GeneralTailCalls++
			}
		case *ast.BlockStmt:
			o.detectTailCalls(cf, st)
		case *ast.IfStmt:
			o.detectTailCalls(cf, st.Then)
			if st.Else != nil {
				switch eb := st.Else.(type) {
				case *ast.BlockStmt:
					o.detectTailCalls(cf, eb)
				case *ast.IfStmt:
					o.detectTailCalls(cf, &ast.BlockStmt{Stmts: []ast.Stmt{eb}})
				}
			}
		case *ast.MatchStmt:
			for _, arm := range st.Arms {
				if blk, ok := arm.Body.(*ast.BlockStmt); ok {
					o.detectTailCalls(cf, blk)
				} else if arm.Body != nil {
					o.detectTailCalls(cf, &ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}})
				}
			}
		case *ast.WhileStmt:
			o.detectTailCalls(cf, st.Body)
		case *ast.ForRangeStmt:
			o.detectTailCalls(cf, st.Body)
		}
	}
}
