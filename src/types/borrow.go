package types

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// checkBorrows enforces static Span/StrSpan borrow safety in the Go type checker
// with parity to the self-hosted borrow checker (E_BORROW_MUT and E_BORROW_ESCAPE).
func (c *Checker) checkBorrows() {
	// 1. Collect inter-procedural parameter mutation summary (which params each func mutates).
	mutParams := c.computeMutatingParams()

	// 2. Check every concrete function and method body.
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
	// Fixed-point propagation across call chains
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
				} else if id, ok := call.Callee.(*ast.IdentExpr); ok && (id.Name == "clear" || id.Name == "copy") && len(call.Args) >= 1 {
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
	pos      token.Pos
}

func (c *Checker) checkFuncBorrows(cf *CheckedFunc, mutParams map[string]map[int]bool) {
	params := make(map[string]bool)
	for _, p := range cf.Params {
		params[p.Name] = true
	}
	locals := make(map[string]bool)
	borrows := make(map[string]activeBorrow) // viewVar -> activeBorrow
	aliases := make(map[string]string)       // local alias -> root ownerKey
	frozenRoots := make(map[string]bool)     // root ownerKey frozen via freeze(...)
	flowConsumed := make(map[string]bool)    // linear upflow consumption/move tracking
	c.checkBlockBorrows(cf.Decl.Body, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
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
			// Direct call chain: `first(xs).readN(0, 1)` -> trace heap/container argument provenance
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
			return ""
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

func (c *Checker) checkBlockBorrows(
	blk *ast.BlockStmt,
	params map[string]bool,
	locals map[string]bool,
	borrows map[string]activeBorrow,
	aliases map[string]string,
	frozenRoots map[string]bool,
	flowConsumed map[string]bool,
	mutParams map[string]map[int]bool,
) {
	if blk == nil {
		return
	}
	stmts := blk.Stmts
	checkFrozen := func(ownerKey string, mutPos token.Pos) {
		if ownerKey == "" {
			return
		}
		if frozenRoots[ownerKey] || frozenRoots[baseRootName(ownerKey)] {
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
	var scanExprEffects func(e ast.Expr, pos token.Pos, curIdx int)
	checkMut := func(ownerKey string, mutPos token.Pos, curIdx int) {
		if ownerKey == "" {
			return
		}
		checkFrozen(ownerKey, mutPos)
		for vname, b := range borrows {
			if b.ownerKey != ownerKey && baseRootName(b.ownerKey) != ownerKey {
				continue
			}
			// Check if vname is used in any subsequent statement in this block
			usedLater := false
			for j := curIdx + 1; j < len(stmts); j++ {
				if stmtUsesIdent(stmts[j], vname) {
					usedLater = true
					break
				}
			}
			if usedLater {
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
	scanExprEffects = func(e ast.Expr, pos token.Pos, curIdx int) {
		if e == nil {
			return
		}
		switch x := e.(type) {
		case *ast.FreezeExpr:
			if ok := ownerKeyOf(x.Expr, aliases); ok != "" {
				frozenRoots[ok] = true
				frozenRoots[baseRootName(ok)] = true
			}
			scanExprEffects(x.Expr, pos, curIdx)
		case *ast.DownExpr:
			if id, ok := x.Target.(*ast.IdentExpr); ok {
				if t := c.res.ExprTypes[x.Target]; t != nil && t.Kind == KindFlow {
					if flowConsumed[id.Name] {
						c.errorDiag("E_FLOW_CONSUMED", x.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", id.Name), "each upflow can only be settled once", token.Pos{}, "")
					}
					flowConsumed[id.Name] = true
				}
			}
			scanExprEffects(x.Target, pos, curIdx)
		case *ast.CallExpr:
			if id, ok := x.Callee.(*ast.IdentExpr); ok {
				if id.Name == "take" && len(x.Args) == 1 {
					if ok := ownerKeyOf(x.Args[0], aliases); ok != "" {
						checkMut(ok, x.Pos, curIdx)
					}
				} else if (id.Name == "drop" || id.Name == "clear" || id.Name == "copy") && len(x.Args) >= 1 {
					checkMut(ownerKeyOf(x.Args[0], aliases), x.Pos, curIdx)
				} else if cm, ok := mutParams[id.Name]; ok {
					for ai, arg := range x.Args {
						if cm[ai] {
							checkMut(ownerKeyOf(arg, aliases), arg.NodePos(), curIdx)
						}
					}
				}
			} else if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
				if (fa.Field == "down" || fa.Field == "wait" || fa.Field == "detach") {
					if fid, ok := fa.Object.(*ast.IdentExpr); ok {
						if ft := c.res.ExprTypes[fa.Object]; ft != nil && ft.Kind == KindFlow {
							if flowConsumed[fid.Name] {
								c.errorDiag("E_FLOW_CONSUMED", x.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", fid.Name), "each upflow can only be settled once", token.Pos{}, "")
							}
							flowConsumed[fid.Name] = true
						}
					}
				}
				if isMutatingMethodName(fa.Field) {
					checkMut(ownerKeyOf(fa.Object, aliases), x.Pos, curIdx)
				}
				scanExprEffects(fa.Object, pos, curIdx)
			}
			for _, a := range x.Args {
				scanExprEffects(a, pos, curIdx)
			}
		case *ast.BinaryExpr:
			scanExprEffects(x.Left, pos, curIdx)
			scanExprEffects(x.Right, pos, curIdx)
		case *ast.UnaryExpr:
			scanExprEffects(x.Operand, pos, curIdx)
		case *ast.FieldAccessExpr:
			scanExprEffects(x.Object, pos, curIdx)
		case *ast.IndexExpr:
			scanExprEffects(x.Object, pos, curIdx)
			scanExprEffects(x.Index, pos, curIdx)
		}
	}

	for i, st := range stmts {
		switch s := st.(type) {
		case *ast.VarDeclStmt:
			scanExprEffects(s.Value, s.Pos, i)
			if vt := c.res.ExprTypes[s.Value]; vt != nil && vt.Kind == KindFlow {
				if rid, ok := s.Value.(*ast.IdentExpr); ok {
					if flowConsumed[rid.Name] {
						c.errorDiag("E_FLOW_CONSUMED", s.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", rid.Name), "each upflow can only be moved or settled once", token.Pos{}, "")
					}
					flowConsumed[rid.Name] = true
				}
				flowConsumed[s.Name] = false
			}
			locals[s.Name] = true
			if owner := viewOwnerOfExpr(s.Value, borrows, aliases); owner != "" {
				borrows[s.Name] = activeBorrow{viewVar: s.Name, ownerKey: owner, pos: s.Pos}
			} else if ok := ownerKeyOf(s.Value, aliases); ok != "" {
				// Track local alias to field or container (e.g. a = h.items)
				if _, isField := s.Value.(*ast.FieldAccessExpr); isField {
					aliases[s.Name] = ok
				} else if _, isId := s.Value.(*ast.IdentExpr); isId {
					aliases[s.Name] = ok
				}
			}
		case *ast.AssignStmt:
			scanExprEffects(s.Value, s.Pos, i)
			if id, ok := s.Target.(*ast.IdentExpr); ok {
				if vt := c.res.ExprTypes[s.Value]; vt != nil && vt.Kind == KindFlow {
					if rid, ok := s.Value.(*ast.IdentExpr); ok {
						if flowConsumed[rid.Name] {
							c.errorDiag("E_FLOW_CONSUMED", s.Pos, fmt.Sprintf("upflow `%s` was already consumed or moved", rid.Name), "each upflow can only be moved or settled once", token.Pos{}, "")
						}
						flowConsumed[rid.Name] = true
					}
					flowConsumed[id.Name] = false
				}
				if !locals[id.Name] && !params[id.Name] {
					locals[id.Name] = true
				}
				if owner := viewOwnerOfExpr(s.Value, borrows, aliases); owner != "" {
					borrows[id.Name] = activeBorrow{viewVar: id.Name, ownerKey: owner, pos: s.Pos}
				} else {
					delete(borrows, id.Name)
					if s.Op == token.ASSIGN {
						if ok2 := ownerKeyOf(s.Value, aliases); ok2 != "" {
							if _, isField := s.Value.(*ast.FieldAccessExpr); isField {
								aliases[id.Name] = ok2
							} else if _, isId := s.Value.(*ast.IdentExpr); isId {
								aliases[id.Name] = ok2
							}
						}
					}
					checkMut(ownerKeyOf(s.Target, aliases), s.Pos, i)
				}
			} else if idx, ok := s.Target.(*ast.IndexExpr); ok {
				checkMut(ownerKeyOf(idx.Object, aliases), s.Pos, i)
			} else if fa, ok := s.Target.(*ast.FieldAccessExpr); ok {
				checkMut(ownerKeyOf(fa, aliases), s.Pos, i)
			}
		case *ast.ExprStmt:
			scanExprEffects(s.Expr, s.Pos, i)
		case *ast.ReturnStmt:
			scanExprEffects(s.Value, s.Pos, i)
			if s.Value != nil {
				if owner := viewOwnerOfExpr(s.Value, borrows, aliases); owner != "" {
					root := owner
					for k := 0; k < len(root); k++ {
						if root[k] == '.' {
							root = root[:k]
							break
						}
					}
					if locals[root] && !params[root] {
						rpos := s.Value.NodePos()
						if rpos.Line == 0 {
							rpos = s.Pos
						}
						c.errorDiag(
							"E_BORROW_ESCAPE",
							rpos,
							fmt.Sprintf("cannot return borrowed view referencing local `%s`", root),
							"return an owned copy (e.g. `.toStr()`) or pass the buffer in as a parameter",
							token.Pos{},
							"",
						)
					}
				}
			}
		case *ast.BlockStmt:
			c.checkBlockBorrows(s, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
		case *ast.IfStmt:
			c.checkBlockBorrows(s.Then, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				c.checkBlockBorrows(eb, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
			}
		case *ast.WhileStmt:
			c.checkBlockBorrows(s.Body, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
		case *ast.ForRangeStmt:
			c.checkBlockBorrows(s.Body, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
		case *ast.ForEachStmt:
			c.checkBlockBorrows(s.Body, params, locals, borrows, aliases, frozenRoots, flowConsumed, mutParams)
		}
	}
}
