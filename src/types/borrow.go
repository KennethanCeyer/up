package types

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// checkBorrows enforces static Span/StrSpan borrow safety, freeze immutability,
// drop safety, and linear upflow tracking in the Go type checker with parity to
// the self-hosted borrow checker.
func (c *Checker) checkBorrows() {
	mutParams := c.computeMutatingParams()

	for _, cf := range c.res.FuncOrder {
		if cf != nil && cf.Decl != nil && cf.Decl.Body != nil {
			c.checkFuncBorrows(cf, mutParams)
		}
	}
	for _, cls := range c.res.Classes {
		if cls == nil || (cls.Decl != nil && len(cls.Decl.TypeParams) > 0) {
			continue
		}
		for _, ovList := range cls.OwnMethodOverloads {
			for _, cf := range ovList {
				if cf != nil && cf.Decl != nil && cf.Decl.Body != nil {
					c.checkFuncBorrows(cf, mutParams)
				}
			}
		}
	}
}

func (c *Checker) computeMutatingParams() map[string]map[int]bool {
	res := make(map[string]map[int]bool)
	allFuncs := make([]*CheckedFunc, 0, len(c.res.FuncOrder))
	allFuncs = append(allFuncs, c.res.FuncOrder...)
	for _, cls := range c.res.Classes {
		if cls == nil || (cls.Decl != nil && len(cls.Decl.TypeParams) > 0) {
			continue
		}
		for _, ovList := range cls.OwnMethodOverloads {
			allFuncs = append(allFuncs, ovList...)
		}
	}
	for _, cf := range allFuncs {
		if cf == nil || cf.Decl == nil || cf.Decl.Body == nil {
			continue
		}
		paramIdx := make(map[string]int)
		for i, p := range cf.Params {
			paramIdx[p.Name] = i
		}
		m := make(map[int]bool)
		collectDirectParamMuts(cf.Decl.Body, paramIdx, m)
		if len(m) > 0 {
			res[cf.SourceName] = m
		}
	}
	for changed := true; changed; {
		changed = false
		for _, cf := range allFuncs {
			if cf == nil || cf.Decl == nil || cf.Decl.Body == nil {
				continue
			}
			paramIdx := make(map[string]int)
			for i, p := range cf.Params {
				paramIdx[p.Name] = i
			}
			m := res[cf.SourceName]
			if m == nil {
				m = make(map[int]bool)
			}
			before := len(m)
			propagateParamMuts(cf.Decl.Body, paramIdx, res, m)
			if len(m) > before {
				res[cf.SourceName] = m
				changed = true
			}
		}
	}
	return res
}

func exprRootIdent(e ast.Expr) string {
	switch x := e.(type) {
	case *ast.IdentExpr:
		return x.Name
	case *ast.FieldAccessExpr:
		return exprRootIdent(x.Object)
	case *ast.IndexExpr:
		return exprRootIdent(x.Object)
	default:
		return ""
	}
}

func isMutatingMethodName(name string) bool {
	switch name {
	case "push", "pop", "clear", "delete", "take", "remove", "swapRemove", "swap_remove", "reserve", "sort", "reverse", "insert", "extend", "append", "appendByte", "append_byte", "set":
		return true
	}
	return false
}

func isViewMethodName(name string) bool {
	switch name {
	case "readN", "read_n", "view", "sliceView", "slice_view":
		return true
	}
	return false
}

func collectDirectParamMuts(blk *ast.BlockStmt, paramIdx map[string]int, out map[int]bool) {
	if blk == nil {
		return
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.AssignStmt:
			if idx, ok := s.Target.(*ast.IndexExpr); ok {
				if root := exprRootIdent(idx.Object); root != "" {
					if pi, ok := paramIdx[root]; ok {
						out[pi] = true
					}
				}
			}
		case *ast.ExprStmt:
			if call, ok := s.Expr.(*ast.CallExpr); ok {
				if fa, ok := call.Callee.(*ast.FieldAccessExpr); ok && isMutatingMethodName(fa.Field) {
					if root := exprRootIdent(fa.Object); root != "" {
						if pi, ok := paramIdx[root]; ok {
							out[pi] = true
						}
					}
				} else if id, ok := call.Callee.(*ast.IdentExpr); ok && (id.Name == "clear" || id.Name == "copy" || id.Name == "take") && len(call.Args) >= 1 {
					if root := exprRootIdent(call.Args[0]); root != "" {
						if pi, ok := paramIdx[root]; ok {
							out[pi] = true
						}
					}
				}
			}
		case *ast.BlockStmt:
			collectDirectParamMuts(s, paramIdx, out)
		case *ast.IfStmt:
			collectDirectParamMuts(s.Then, paramIdx, out)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				collectDirectParamMuts(eb, paramIdx, out)
			}
		case *ast.WhileStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		case *ast.ForRangeStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		case *ast.ForEachStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		}
	}
}

func propagateParamMuts(blk *ast.BlockStmt, paramIdx map[string]int, allMuts map[string]map[int]bool, out map[int]bool) {
	if blk == nil {
		return
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.ExprStmt:
			if call, ok := s.Expr.(*ast.CallExpr); ok {
				if id, ok := call.Callee.(*ast.IdentExpr); ok {
					if cm, ok := allMuts[id.Name]; ok {
						for ai, arg := range call.Args {
							if cm[ai] {
								if root := exprRootIdent(arg); root != "" {
									if pi, ok := paramIdx[root]; ok {
										out[pi] = true
									}
								}
							}
						}
					}
				}
			}
		case *ast.BlockStmt:
			propagateParamMuts(s, paramIdx, allMuts, out)
		case *ast.IfStmt:
			propagateParamMuts(s.Then, paramIdx, allMuts, out)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				propagateParamMuts(eb, paramIdx, allMuts, out)
			}
		case *ast.WhileStmt:
			propagateParamMuts(s.Body, paramIdx, allMuts, out)
		case *ast.ForRangeStmt:
			propagateParamMuts(s.Body, paramIdx, allMuts, out)
		case *ast.ForEachStmt:
			propagateParamMuts(s.Body, paramIdx, allMuts, out)
		}
	}
}

type activeBorrow struct {
	viewVar  string
	ownerKey string
	ownerDep int
	pos      token.Pos
}

type borrowState struct {
	depth        int
	params       map[string]bool
	varDepth     map[string]int
	borrows      map[string]activeBorrow
	aliases      map[string]string
	frozenRoots  map[string]bool
	droppedRoots map[string]bool
	flowConsumed map[string]bool
	loopStmts    []ast.Stmt
	remExprs     []ast.Expr
}

func cloneBoolMap(m map[string]bool) map[string]bool {
	out := make(map[string]bool, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func cloneStrMap(m map[string]string) map[string]string {
	out := make(map[string]string, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func cloneBorrowMap(m map[string]activeBorrow) map[string]activeBorrow {
	out := make(map[string]activeBorrow, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func cloneIntMap(m map[string]int) map[string]int {
	out := make(map[string]int, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func (s *borrowState) clone() *borrowState {
	return &borrowState{
		depth:        s.depth,
		params:       s.params,
		varDepth:     cloneIntMap(s.varDepth),
		borrows:      cloneBorrowMap(s.borrows),
		aliases:      cloneStrMap(s.aliases),
		frozenRoots:  cloneBoolMap(s.frozenRoots),
		droppedRoots: cloneBoolMap(s.droppedRoots),
		flowConsumed: cloneBoolMap(s.flowConsumed),
		loopStmts:    append([]ast.Stmt(nil), s.loopStmts...),
		remExprs:     append([]ast.Expr(nil), s.remExprs...),
	}
}

func borrowBlockAlwaysExits(blk *ast.BlockStmt) bool {
	if blk == nil {
		return false
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.ReturnStmt, *ast.ThrowStmt:
			return true
		case *ast.BlockStmt:
			if borrowBlockAlwaysExits(s) {
				return true
			}
		case *ast.IfStmt:
			if eb, ok := s.Else.(*ast.BlockStmt); ok && borrowBlockAlwaysExits(s.Then) && borrowBlockAlwaysExits(eb) {
				return true
			}
		}
	}
	return false
}

func (c *Checker) checkFuncBorrows(cf *CheckedFunc, mutParams map[string]map[int]bool) {
	st := &borrowState{
		depth:        1,
		params:       make(map[string]bool),
		varDepth:     make(map[string]int),
		borrows:      make(map[string]activeBorrow),
		aliases:      make(map[string]string),
		frozenRoots:  make(map[string]bool),
		droppedRoots: make(map[string]bool),
		flowConsumed: make(map[string]bool),
	}
	for _, p := range cf.Params {
		st.params[p.Name] = true
		st.varDepth[p.Name] = 0
	}
	c.checkBlockBorrows(cf.Decl.Body, st, mutParams)
}

func baseRootName(ownerKey string) string {
	for i := 0; i < len(ownerKey); i++ {
		if ownerKey[i] == '.' {
			return ownerKey[:i]
		}
	}
	return ownerKey
}

func ownerKeyOf(e ast.Expr, aliases map[string]string) string {
	switch x := e.(type) {
	case *ast.IdentExpr:
		if r, ok := aliases[x.Name]; ok {
			return r
		}
		return x.Name
	case *ast.FieldAccessExpr:
		base := ownerKeyOf(x.Object, aliases)
		if base != "" {
			return base + "." + x.Field
		}
		return ""
	case *ast.IndexExpr:
		base := ownerKeyOf(x.Object, aliases)
		if base != "" {
			return base + ".*"
		}
		return ""
	default:
		return ""
	}
}

func viewOwnerOfExpr(e ast.Expr, borrows map[string]activeBorrow, aliases map[string]string) string {
	if e == nil {
		return ""
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		if b, ok := borrows[x.Name]; ok {
			return b.ownerKey
		}
	case *ast.CallExpr:
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok && isViewMethodName(fa.Field) {
			if bOwner := viewOwnerOfExpr(fa.Object, borrows, aliases); bOwner != "" {
				return bOwner
			}
			if oc := ownerKeyOf(fa.Object, aliases); oc != "" {
				return oc
			}
			if innerCall, ok := fa.Object.(*ast.CallExpr); ok {
				for _, arg := range innerCall.Args {
					if ao := ownerKeyOf(arg, aliases); ao != "" {
						return ao
					}
				}
				if ifa, ok := innerCall.Callee.(*ast.FieldAccessExpr); ok {
					if ro := ownerKeyOf(ifa.Object, aliases); ro != "" {
						return ro
					}
				}
			}
			return "__TEMP__"
		}
	}
	return ""
}

func stmtUsesIdent(st ast.Stmt, name string) bool {
	if st == nil {
		return false
	}
	switch s := st.(type) {
	case *ast.VarDeclStmt:
		return exprUsesIdent(s.Value, name)
	case *ast.AssignStmt:
		return exprUsesIdent(s.Target, name) || exprUsesIdent(s.Value, name)
	case *ast.ExprStmt:
		return exprUsesIdent(s.Expr, name)
	case *ast.ReturnStmt:
		return exprUsesIdent(s.Value, name)
	case *ast.AssertStmt:
		return exprUsesIdent(s.Cond, name)
	case *ast.BlockStmt:
		for _, sub := range s.Stmts {
			if stmtUsesIdent(sub, name) {
				return true
			}
		}
	case *ast.IfStmt:
		if exprUsesIdent(s.Cond, name) || stmtUsesIdent(s.Then, name) {
			return true
		}
		if es, ok := s.Else.(ast.Stmt); ok {
			return stmtUsesIdent(es, name)
		}
	case *ast.WhileStmt:
		return exprUsesIdent(s.Cond, name) || stmtUsesIdent(s.Body, name)
	case *ast.ForRangeStmt:
		return exprUsesIdent(s.Start, name) || exprUsesIdent(s.End, name) || exprUsesIdent(s.Step, name) || stmtUsesIdent(s.Body, name)
	case *ast.ForEachStmt:
		return exprUsesIdent(s.Iterable, name) || stmtUsesIdent(s.Body, name)
	}
	return false
}

func exprUsesIdent(e ast.Expr, name string) bool {
	if e == nil {
		return false
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		return x.Name == name
	case *ast.UnaryExpr:
		return exprUsesIdent(x.Operand, name)
	case *ast.BinaryExpr:
		return exprUsesIdent(x.Left, name) || exprUsesIdent(x.Right, name)
	case *ast.FieldAccessExpr:
		return exprUsesIdent(x.Object, name)
	case *ast.IndexExpr:
		return exprUsesIdent(x.Object, name) || exprUsesIdent(x.Index, name)
	case *ast.CallExpr:
		if exprUsesIdent(x.Callee, name) {
			return true
		}
		for _, a := range x.Args {
			if exprUsesIdent(a, name) {
				return true
			}
		}
	case *ast.FStringExpr:
		for _, part := range x.Parts {
			if part.IsExpr && exprUsesIdent(part.Expr, name) {
				return true
			}
		}
	case *ast.ListLit:
		for _, el := range x.Elements {
			if exprUsesIdent(el, name) {
				return true
			}
		}
	}
	return false
}

func ownerMatchesBorrow(borrowOwner, mutOwner string) bool {
	if borrowOwner == "" || borrowOwner == "__TEMP__" || mutOwner == "" {
		return false
	}
	if borrowOwner == mutOwner {
		return true
	}
	if len(borrowOwner) > len(mutOwner) && borrowOwner[:len(mutOwner)] == mutOwner && borrowOwner[len(mutOwner)] == '.' {
		return true
	}
	if baseRootName(borrowOwner) == mutOwner {
		return true
	}
	return false
}

func (c *Checker) checkBlockBorrows(
	blk *ast.BlockStmt,
	st *borrowState,
	mutParams map[string]map[int]bool,
) {
	if blk == nil {
		return
	}
	stmts := blk.Stmts

	isViewUsedLater := func(vname string, curIdx int) bool {
		for _, re := range st.remExprs {
			if exprUsesIdent(re, vname) {
				return true
			}
		}
		for j := curIdx + 1; j < len(stmts); j++ {
			if stmtUsesIdent(stmts[j], vname) {
				return true
			}
		}
		for _, ls := range st.loopStmts {
			if stmtUsesIdent(ls, vname) {
				return true
			}
		}
		return false
	}

	checkFrozen := func(ownerKey string, mutPos token.Pos) {
		if ownerKey == "" {
			return
		}
		if st.frozenRoots[ownerKey] || st.frozenRoots[baseRootName(ownerKey)] {
			c.errorDiag(
				"E_FROZEN_MUT",
				mutPos,
				fmt.Sprintf("cannot mutate `%s` after freeze()", ownerKey),
				"make a mutable copy before mutating",
				token.Pos{},
				"",
			)
		}
	}

	checkMut := func(ownerKey string, mutPos token.Pos, curIdx int) {
		if ownerKey == "" {
			return
		}
		checkFrozen(ownerKey, mutPos)
		for vname, b := range st.borrows {
			if !ownerMatchesBorrow(b.ownerKey, ownerKey) {
				continue
			}
			if isViewUsedLater(vname, curIdx) {
				c.errorDiag(
					"E_BORROW_MUT",
					mutPos,
					fmt.Sprintf("cannot mutate `%s` while borrowed view `%s` is still live", ownerKey, vname),
					fmt.Sprintf("finish using `%s` or copy it before mutating `%s`", vname, ownerKey),
					b.pos,
					fmt.Sprintf("view `%s` borrows `%s` here", vname, ownerKey),
				)
			}
		}
	}

	checkCallMutViewConflict := func(mutPath string, args []ast.Expr, skipIdx int, callPos token.Pos) {
		if mutPath == "" {
			return
		}
		for j, arg := range args {
			if j == skipIdx {
				continue
			}
			for vname, b := range st.borrows {
				if ownerMatchesBorrow(b.ownerKey, mutPath) && exprUsesIdent(arg, vname) {
					c.errorDiag(
						"E_BORROW_MUT",
						callPos,
						fmt.Sprintf("cannot pass mutated `%s` together with active borrowed view `%s`", mutPath, vname),
						fmt.Sprintf("finish reading `%s` or copy it before mutating `%s`", vname, mutPath),
						b.pos,
						fmt.Sprintf("view `%s` borrows `%s` here", vname, mutPath),
					)
				}
			}
		}
	}

	var scanExprEffects func(e ast.Expr, pos token.Pos, curIdx int, allowDropped bool)
	scanExprEffects = func(e ast.Expr, pos token.Pos, curIdx int, allowDropped bool) {
		if e == nil {
			return
		}
		switch x := e.(type) {
		case *ast.IdentExpr:
			if !allowDropped {
				root := ownerKeyOf(x, st.aliases)
				if st.droppedRoots[root] || st.droppedRoots[baseRootName(root)] {
					c.errorDiag(
						"E_USE_AFTER_DROP",
						x.Pos,
						fmt.Sprintf("use of `%s` after drop()", x.Name),
						"prefer `{ ... }` block scopes over manual drop()",
						token.Pos{},
						"",
					)
				}
			}
		case *ast.FreezeExpr:
			if ok := ownerKeyOf(x.Expr, st.aliases); ok != "" {
				st.frozenRoots[ok] = true
				st.frozenRoots[baseRootName(ok)] = true
			}
			scanExprEffects(x.Expr, pos, curIdx, false)
		case *ast.ListLit:
			for _, el := range x.Elements {
				scanExprEffects(el, pos, curIdx, false)
				if viewOwnerOfExpr(el, st.borrows, st.aliases) != "" {
					c.errorDiag("E_BORROW_ESCAPE", el.NodePos(), "cannot store borrowed view in list literal", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
			}
		case *ast.DownExpr:
			if id, ok := x.Target.(*ast.IdentExpr); ok {
				if t := c.res.ExprTypes[x.Target]; t != nil && t.Kind == KindFlow {
					if st.flowConsumed[id.Name] {
						c.errorDiag("E_FLOW_CONSUMED", x.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", id.Name), "each upflow can only be settled once", token.Pos{}, "")
					}
					st.flowConsumed[id.Name] = true
				}
			}
			scanExprEffects(x.Target, pos, curIdx, false)
		case *ast.CallExpr:
			if id, ok := x.Callee.(*ast.IdentExpr); ok {
				if id.Name == "isAlive" || id.Name == "is_alive" {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, true)
					}
					return
				}
				if id.Name == "drop" && len(x.Args) == 1 {
					scanExprEffects(x.Args[0], pos, curIdx, true)
					root := ownerKeyOf(x.Args[0], st.aliases)
					if root != "" {
						if st.droppedRoots[root] || st.droppedRoots[baseRootName(root)] {
							c.errorDiag("E_DOUBLE_DROP", x.Pos, fmt.Sprintf("`%s` was already dropped", root), "remove the duplicate drop() call", token.Pos{}, "")
						}
						st.droppedRoots[root] = true
						st.droppedRoots[baseRootName(root)] = true
						checkMut(root, x.Pos, curIdx)
					}
					return
				}
				if id.Name == "take" && len(x.Args) == 1 {
					scanExprEffects(x.Args[0], pos, curIdx, false)
					if ok := ownerKeyOf(x.Args[0], st.aliases); ok != "" {
						checkMut(ok, x.Pos, curIdx)
					}
					return
				}
				if (id.Name == "clear" || id.Name == "copy") && len(x.Args) >= 1 {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, false)
					}
					if ok := ownerKeyOf(x.Args[0], st.aliases); ok != "" {
						checkMut(ok, x.Pos, curIdx)
						checkCallMutViewConflict(ok, x.Args, 0, x.Pos)
					}
					return
				}
				if (id.Name == "listFill" || id.Name == "list_fill") && len(x.Args) >= 2 {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, false)
					}
					if viewOwnerOfExpr(x.Args[1], st.borrows, st.aliases) != "" {
						c.errorDiag("E_BORROW_ESCAPE", x.Args[1].NodePos(), "cannot store borrowed view in listFill()", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
					}
					return
				}
				isCtor := c.res.Classes[id.Name] != nil
				cm := mutParams[id.Name]
				for ai, arg := range x.Args {
					remBase := len(st.remExprs)
					for j := ai + 1; j < len(x.Args); j++ {
						st.remExprs = append(st.remExprs, x.Args[j])
					}
					scanExprEffects(arg, pos, curIdx, false)
					st.remExprs = st.remExprs[:remBase]
					if isCtor && viewOwnerOfExpr(arg, st.borrows, st.aliases) != "" {
						c.errorDiag("E_BORROW_ESCAPE", arg.NodePos(), fmt.Sprintf("cannot pass borrowed view into class constructor `%s`", id.Name), "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
					}
					if cm != nil && cm[ai] {
						ap := ownerKeyOf(arg, st.aliases)
						checkMut(ap, arg.NodePos(), curIdx)
						checkCallMutViewConflict(ap, x.Args, ai, x.Pos)
					}
				}
				return
			}
			if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
				if fa.Field == "down" || fa.Field == "wait" || fa.Field == "detach" {
					if fid, ok := fa.Object.(*ast.IdentExpr); ok {
						if ft := c.res.ExprTypes[fa.Object]; ft != nil && ft.Kind == KindFlow {
							if st.flowConsumed[fid.Name] {
								c.errorDiag("E_FLOW_CONSUMED", x.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", fid.Name), "each upflow can only be settled once", token.Pos{}, "")
							}
							st.flowConsumed[fid.Name] = true
						}
					}
				}
				remRecvBase := len(st.remExprs)
				st.remExprs = append(st.remExprs, x.Args...)
				scanExprEffects(fa.Object, pos, curIdx, false)
				st.remExprs = st.remExprs[:remRecvBase]
				for ai, a := range x.Args {
					remArgBase := len(st.remExprs)
					for j := ai + 1; j < len(x.Args); j++ {
						st.remExprs = append(st.remExprs, x.Args[j])
					}
					scanExprEffects(a, pos, curIdx, false)
					st.remExprs = st.remExprs[:remArgBase]
					if fa.Field == "push" && viewOwnerOfExpr(a, st.borrows, st.aliases) != "" {
						c.errorDiag("E_BORROW_ESCAPE", a.NodePos(), "cannot push borrowed view into list", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
					}
				}
				if isMutatingMethodName(fa.Field) {
					rp := ownerKeyOf(fa.Object, st.aliases)
					checkMut(rp, x.Pos, curIdx)
					checkCallMutViewConflict(rp, x.Args, -1, x.Pos)
				}
				return
			}
			for _, a := range x.Args {
				scanExprEffects(a, pos, curIdx, false)
			}
		case *ast.BinaryExpr:
			st.remExprs = append(st.remExprs, x.Right)
			scanExprEffects(x.Left, pos, curIdx, false)
			st.remExprs = st.remExprs[:len(st.remExprs)-1]
			scanExprEffects(x.Right, pos, curIdx, false)
		case *ast.UnaryExpr:
			scanExprEffects(x.Operand, pos, curIdx, false)
		case *ast.FieldAccessExpr:
			scanExprEffects(x.Object, pos, curIdx, false)
		case *ast.IndexExpr:
			scanExprEffects(x.Object, pos, curIdx, false)
			scanExprEffects(x.Index, pos, curIdx, false)
		}
	}

	resolveOwnerDepth := func(owner string) int {
		if owner == "" || owner == "__TEMP__" {
			return st.depth
		}
		b := baseRootName(owner)
		if d, ok := st.varDepth[b]; ok {
			return d
		}
		return st.depth
	}

	for i, s0 := range stmts {
		switch s := s0.(type) {
		case *ast.VarDeclStmt:
			scanExprEffects(s.Value, s.Pos, i, false)
			if vt := c.res.ExprTypes[s.Value]; vt != nil && vt.Kind == KindFlow {
				if rid, ok := s.Value.(*ast.IdentExpr); ok {
					if st.flowConsumed[rid.Name] {
						c.errorDiag("E_FLOW_CONSUMED", s.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", rid.Name), "each upflow can only be moved or settled once", token.Pos{}, "")
					}
					st.flowConsumed[rid.Name] = true
				}
				st.flowConsumed[s.Name] = false
			}
			st.varDepth[s.Name] = st.depth
			if owner := viewOwnerOfExpr(s.Value, st.borrows, st.aliases); owner != "" {
				od := resolveOwnerDepth(owner)
				st.borrows[s.Name] = activeBorrow{viewVar: s.Name, ownerKey: owner, ownerDep: od, pos: s.Pos}
			} else if ok := ownerKeyOf(s.Value, st.aliases); ok != "" {
				if _, isField := s.Value.(*ast.FieldAccessExpr); isField {
					st.aliases[s.Name] = ok
				} else if _, isId := s.Value.(*ast.IdentExpr); isId {
					st.aliases[s.Name] = ok
				}
			}
		case *ast.AssignStmt:
			scanExprEffects(s.Value, s.Pos, i, false)
			if id, ok := s.Target.(*ast.IdentExpr); ok {
				if vt := c.res.ExprTypes[s.Value]; vt != nil && vt.Kind == KindFlow {
					if rid, ok := s.Value.(*ast.IdentExpr); ok {
						if st.flowConsumed[rid.Name] {
							c.errorDiag("E_FLOW_CONSUMED", s.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", rid.Name), "each upflow can only be moved or settled once", token.Pos{}, "")
						}
						st.flowConsumed[rid.Name] = true
					}
					st.flowConsumed[id.Name] = false
				}
				vdep, existed := st.varDepth[id.Name]
				if !existed {
					vdep = st.depth
					st.varDepth[id.Name] = vdep
				}
				if owner := viewOwnerOfExpr(s.Value, st.borrows, st.aliases); owner != "" {
					od := resolveOwnerDepth(owner)
					if od > vdep {
						c.errorDiag("E_BORROW_ESCAPE", s.Pos, fmt.Sprintf("borrowed view `%s` cannot outlive its owner `%s`", id.Name, owner), "copy it with `.toStr()` or `.toList()` before assigning to outer scope", token.Pos{}, "")
					}
					st.borrows[id.Name] = activeBorrow{viewVar: id.Name, ownerKey: owner, ownerDep: od, pos: s.Pos}
				} else {
					delete(st.borrows, id.Name)
					if s.Op == token.ASSIGN {
						if ok2 := ownerKeyOf(s.Value, st.aliases); ok2 != "" {
							if _, isField := s.Value.(*ast.FieldAccessExpr); isField {
								st.aliases[id.Name] = ok2
							} else if _, isId := s.Value.(*ast.IdentExpr); isId {
								st.aliases[id.Name] = ok2
							}
						}
					}
					checkMut(ownerKeyOf(s.Target, st.aliases), s.Pos, i)
				}
			} else if idx, ok := s.Target.(*ast.IndexExpr); ok {
				if viewOwnerOfExpr(s.Value, st.borrows, st.aliases) != "" {
					c.errorDiag("E_BORROW_ESCAPE", s.Value.NodePos(), "cannot store borrowed view into container element", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
				checkMut(ownerKeyOf(idx.Object, st.aliases), s.Pos, i)
			} else if fa, ok := s.Target.(*ast.FieldAccessExpr); ok {
				if viewOwnerOfExpr(s.Value, st.borrows, st.aliases) != "" {
					c.errorDiag("E_BORROW_ESCAPE", s.Value.NodePos(), fmt.Sprintf("cannot store borrowed view into class field `.%s`", fa.Field), "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
				checkMut(ownerKeyOf(fa, st.aliases), s.Pos, i)
			}
		case *ast.ExprStmt:
			scanExprEffects(s.Expr, s.Pos, i, false)
		case *ast.ReturnStmt:
			scanExprEffects(s.Value, s.Pos, i, false)
			if s.Value != nil {
				if owner := viewOwnerOfExpr(s.Value, st.borrows, st.aliases); owner != "" {
					root := baseRootName(owner)
					if owner == "__TEMP__" || !st.params[root] {
						rpos := s.Value.NodePos()
						if rpos.Line == 0 {
							rpos = s.Pos
						}
						c.errorDiag(
							"E_BORROW_ESCAPE",
							rpos,
							fmt.Sprintf("cannot return borrowed view referencing local `%s`", root),
							"return an owned copy (e.g. `.toStr()` or `.toList()`) or pass the buffer in as a parameter",
							token.Pos{},
							"",
						)
					}
				}
			}
		case *ast.BlockStmt:
			inner := st.clone()
			inner.depth = st.depth + 1
			c.checkBlockBorrows(s, inner, mutParams)
			for k, v := range st.flowConsumed {
				if !v && inner.flowConsumed[k] {
					st.flowConsumed[k] = true
				}
			}
			for k, v := range inner.frozenRoots {
				if v {
					st.frozenRoots[k] = true
				}
			}
			for k, v := range inner.droppedRoots {
				if v {
					st.droppedRoots[k] = true
				}
			}
		case *ast.IfStmt:
			scanExprEffects(s.Cond, s.Pos, i, false)
			thenSt := st.clone()
			thenSt.depth = st.depth + 1
			c.checkBlockBorrows(s.Then, thenSt, mutParams)
			thenExits := borrowBlockAlwaysExits(s.Then)

			elseSt := st.clone()
			elseSt.depth = st.depth + 1
			elseExits := false
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				c.checkBlockBorrows(eb, elseSt, mutParams)
				elseExits = borrowBlockAlwaysExits(eb)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				c.checkBlockBorrows(&ast.BlockStmt{Stmts: []ast.Stmt{ei}}, elseSt, mutParams)
			}

			for k, pre := range st.flowConsumed {
				if pre {
					continue
				}
				tc := thenSt.flowConsumed[k]
				ec := elseSt.flowConsumed[k]
				if thenExits && !elseExits {
					st.flowConsumed[k] = ec
				} else if elseExits && !thenExits {
					st.flowConsumed[k] = tc
				} else if tc && ec {
					st.flowConsumed[k] = true
				} else if tc != ec {
					c.errorDiag("E_FLOW_UNHANDLED", s.Pos, fmt.Sprintf("upflow `%s` must be settled on all branches of if/else", k), "settle the upflow on both branches or after the if/else", token.Pos{}, "")
					st.flowConsumed[k] = true
				}
			}
			for k, v := range thenSt.aliases {
				if !thenExits {
					st.aliases[k] = v
				}
			}
			for k, v := range elseSt.aliases {
				if !elseExits {
					st.aliases[k] = v
				}
			}
		case *ast.WhileStmt:
			scanExprEffects(s.Cond, s.Pos, i, false)
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			c.checkBlockBorrows(s.Body, loopSt, mutParams)
		case *ast.ForRangeStmt:
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			c.checkBlockBorrows(s.Body, loopSt, mutParams)
		case *ast.ForEachStmt:
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			c.checkBlockBorrows(s.Body, loopSt, mutParams)
		}
	}
}
