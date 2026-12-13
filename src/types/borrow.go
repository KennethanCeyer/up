package types

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// checkBorrows enforces static Span/StrSpan borrow safety, freeze immutability,
// drop safety, and linear upflow tracking in the Go type checker with parity to
// the self-hosted borrow checker.
func (c *Checker) checkBorrows() {
	// 1. Reject Span<T> / StrSpan stored directly in class fields (E_BORROW_ESCAPE).
	for _, cls := range c.res.Classes {
		if cls == nil || cls.Decl == nil || len(cls.Decl.TypeParams) > 0 {
			continue
		}
		for _, fd := range cls.Decl.Fields {
			if fd != nil && typeRefContainsSpan(fd.Type) {
				c.errorDiag(
					"E_BORROW_ESCAPE",
					fd.Pos,
					fmt.Sprintf("cannot store borrowed view type `%s` in class field `%s.%s`", fd.Type, cls.Name, fd.Name),
					"store an owned `str` or `list<T>` instead",
					token.Pos{},
					"",
				)
			}
		}
	}

	mutParams := c.computeMutatingParams()
	retProv := c.computeReturnProvenance()

	for _, cf := range c.res.FuncOrder {
		if cf != nil && cf.Decl != nil && cf.Decl.Body != nil {
			c.checkFuncBorrows(cf, mutParams, retProv)
		}
	}
	for _, cls := range c.res.Classes {
		if cls == nil || (cls.Decl != nil && len(cls.Decl.TypeParams) > 0) {
			continue
		}
		for _, ovList := range cls.OwnMethodOverloads {
			for _, cf := range ovList {
				if cf != nil && cf.Decl != nil && cf.Decl.Body != nil {
					c.checkFuncBorrows(cf, mutParams, retProv)
				}
			}
		}
	}
}

func typeRefContainsSpan(ref *ast.TypeRef) bool {
	if ref == nil {
		return false
	}
	if ref.Name == "StrSpan" || ref.Name == "Span" {
		return true
	}
	if typeRefContainsSpan(ref.Elem) {
		return true
	}
	for _, a := range ref.TypeArgs {
		if typeRefContainsSpan(a) {
			return true
		}
	}
	for _, m := range ref.Union {
		if typeRefContainsSpan(m) {
			return true
		}
	}
	return false
}

func typeRefIsContainerWithSpan(ref *ast.TypeRef) bool {
	if ref == nil {
		return false
	}
	if ref.IsList && typeRefContainsSpan(ref.Elem) {
		return true
	}
	if (ref.Name == "Map" || ref.Name == "list" || ref.Name == "Set") && len(ref.TypeArgs) > 0 {
		for _, a := range ref.TypeArgs {
			if typeRefContainsSpan(a) {
				return true
			}
		}
	}
	return false
}

func funcMutKey(cf *CheckedFunc) string {
	if cf.IsMethod && cf.OwnerClass != nil && !strings.Contains(cf.SourceName, ".") {
		return cf.OwnerClass.Name + "." + cf.SourceName
	}
	return cf.SourceName
}

// computeMutatingParams computes for every function and method which parameter indices
// may be mutated (with index -1 representing receiver `this` on methods).
func (c *Checker) computeMutatingParams() map[string]map[int]bool {
	res := make(map[string]map[int]bool)
	allFuncs := c.allCheckedFuncs()

	for _, cf := range allFuncs {
		if cf == nil || cf.Decl == nil || cf.Decl.Body == nil {
			continue
		}
		paramIdx := make(map[string]int)
		for i, p := range cf.Params {
			paramIdx[p.Name] = i
		}
		if cf.IsMethod {
			paramIdx["this"] = -1
		}
		m := make(map[int]bool)
		collectDirectParamMuts(cf.Decl.Body, paramIdx, m)
		if len(m) > 0 {
			res[funcMutKey(cf)] = m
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
			if cf.IsMethod {
				paramIdx["this"] = -1
			}
			key := funcMutKey(cf)
			m := res[key]
			if m == nil {
				m = make(map[int]bool)
			}
			before := len(m)
			c.propagateParamMuts(cf, cf.Decl.Body, paramIdx, res, m)
			if len(m) > before {
				res[key] = m
				changed = true
			}
		}
	}
	return res
}

type returnProvenance struct {
	paramIndices map[int]bool
	thisFields   map[string]bool // "" for `this`, or field name e.g. "items" for `this.items`
}

func newReturnProvenance() returnProvenance {
	return returnProvenance{
		paramIndices: make(map[int]bool),
		thisFields:   make(map[string]bool),
	}
}

func (rp returnProvenance) empty() bool {
	return len(rp.paramIndices) == 0 && len(rp.thisFields) == 0
}

func (c *Checker) allCheckedFuncs() []*CheckedFunc {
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
	return allFuncs
}

func (c *Checker) exprTypeInFunc(cf *CheckedFunc, e ast.Expr) *Type {
	if cf != nil && cf.ExprTypes != nil {
		if t, ok := cf.ExprTypes[e]; ok && t != nil {
			return t
		}
	}
	return c.res.ExprTypes[e]
}

// computeReturnProvenance computes for each function/method which parameter indices
// or `this.field` paths may flow into its return value.
func (c *Checker) computeReturnProvenance() map[string]returnProvenance {
	res := make(map[string]returnProvenance)
	allFuncs := c.allCheckedFuncs()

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
			key := funcMutKey(cf)
			rp, ok := res[key]
			if !ok {
				rp = newReturnProvenance()
			}
			before := len(rp.paramIndices) + len(rp.thisFields)
			localOrigins := make(map[string]returnProvenance)
			c.collectReturnProvenance(cf, cf.Decl.Body, paramIdx, localOrigins, res, &rp)
			if len(rp.paramIndices)+len(rp.thisFields) > before {
				res[key] = rp
				changed = true
			}
		}
	}
	return res
}

func (c *Checker) resolveExprReturnProv(cf *CheckedFunc, e ast.Expr, paramIdx map[string]int, localOrigins map[string]returnProvenance, allProv map[string]returnProvenance) returnProvenance {
	out := newReturnProvenance()
	if e == nil {
		return out
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		if pi, ok := paramIdx[x.Name]; ok {
			out.paramIndices[pi] = true
		}
		if lp, ok := localOrigins[x.Name]; ok {
			for pi := range lp.paramIndices {
				out.paramIndices[pi] = true
			}
			for tf := range lp.thisFields {
				out.thisFields[tf] = true
			}
		}
	case *ast.ThisExpr:
		out.thisFields[""] = true
	case *ast.FieldAccessExpr:
		if _, isThis := x.Object.(*ast.ThisExpr); isThis {
			out.thisFields[x.Field] = true
			return out
		}
		sub := c.resolveExprReturnProv(cf, x.Object, paramIdx, localOrigins, allProv)
		for pi := range sub.paramIndices {
			out.paramIndices[pi] = true
		}
		for tf := range sub.thisFields {
			if tf == "" {
				out.thisFields[x.Field] = true
			} else {
				out.thisFields[tf+"."+x.Field] = true
			}
		}
	case *ast.IndexExpr:
		sub := c.resolveExprReturnProv(cf, x.Object, paramIdx, localOrigins, allProv)
		for pi := range sub.paramIndices {
			out.paramIndices[pi] = true
		}
		for tf := range sub.thisFields {
			out.thisFields[tf] = true
		}
	case *ast.CallExpr:
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			if cp, ok := allProv[id.Name]; ok {
				for pi := range cp.paramIndices {
					if pi >= 0 && pi < len(x.Args) {
						ap := c.resolveExprReturnProv(cf, x.Args[pi], paramIdx, localOrigins, allProv)
						for k := range ap.paramIndices {
							out.paramIndices[k] = true
						}
						for tf := range ap.thisFields {
							out.thisFields[tf] = true
						}
					}
				}
			}
		} else if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			if fa.Field == "expect" || fa.Field == "unwrap" {
				return c.resolveExprReturnProv(cf, fa.Object, paramIdx, localOrigins, allProv)
			}
			if rt := c.exprTypeInFunc(cf, fa.Object); rt != nil {
				if cn := rt.BaseClassName(); cn != "" {
					if cp, ok := allProv[cn+"."+fa.Field]; ok {
						for pi := range cp.paramIndices {
							if pi >= 0 && pi < len(x.Args) {
								ap := c.resolveExprReturnProv(cf, x.Args[pi], paramIdx, localOrigins, allProv)
								for k := range ap.paramIndices {
									out.paramIndices[k] = true
								}
								for tf := range ap.thisFields {
									out.thisFields[tf] = true
								}
							}
						}
						if len(cp.thisFields) > 0 {
							rp := c.resolveExprReturnProv(cf, fa.Object, paramIdx, localOrigins, allProv)
							for k := range rp.paramIndices {
								out.paramIndices[k] = true
							}
							for tf := range rp.thisFields {
								for ctf := range cp.thisFields {
									if tf == "" {
										out.thisFields[ctf] = true
									} else if ctf == "" {
										out.thisFields[tf] = true
									} else {
										out.thisFields[tf+"."+ctf] = true
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return out
}

func (c *Checker) collectReturnProvenance(cf *CheckedFunc, blk *ast.BlockStmt, paramIdx map[string]int, localOrigins map[string]returnProvenance, allProv map[string]returnProvenance, out *returnProvenance) {
	if blk == nil {
		return
	}
	mergeInto := func(dst *returnProvenance, src returnProvenance) {
		for pi := range src.paramIndices {
			dst.paramIndices[pi] = true
		}
		for tf := range src.thisFields {
			dst.thisFields[tf] = true
		}
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.VarDeclStmt:
			if s.Value != nil {
				rp := c.resolveExprReturnProv(cf, s.Value, paramIdx, localOrigins, allProv)
				if !rp.empty() {
					localOrigins[s.Name] = rp
				}
			}
		case *ast.AssignStmt:
			if id, ok := s.Target.(*ast.IdentExpr); ok && s.Op == token.ASSIGN {
				rp := c.resolveExprReturnProv(cf, s.Value, paramIdx, localOrigins, allProv)
				if !rp.empty() {
					cur, exists := localOrigins[id.Name]
					if !exists {
						cur = newReturnProvenance()
					}
					mergeInto(&cur, rp)
					localOrigins[id.Name] = cur
				}
			}
		case *ast.ReturnStmt:
			if s.Value != nil {
				rp := c.resolveExprReturnProv(cf, s.Value, paramIdx, localOrigins, allProv)
				mergeInto(out, rp)
			}
		case *ast.BlockStmt:
			c.collectReturnProvenance(cf, s, paramIdx, localOrigins, allProv, out)
		case *ast.IfStmt:
			c.collectReturnProvenance(cf, s.Then, paramIdx, localOrigins, allProv, out)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				c.collectReturnProvenance(cf, eb, paramIdx, localOrigins, allProv, out)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				c.collectReturnProvenance(cf, &ast.BlockStmt{Stmts: []ast.Stmt{ei}}, paramIdx, localOrigins, allProv, out)
			}
		case *ast.WhileStmt:
			c.collectReturnProvenance(cf, s.Body, paramIdx, localOrigins, allProv, out)
		case *ast.ForRangeStmt:
			c.collectReturnProvenance(cf, s.Body, paramIdx, localOrigins, allProv, out)
		case *ast.ForEachStmt:
			c.collectReturnProvenance(cf, s.Body, paramIdx, localOrigins, allProv, out)
		case *ast.MatchStmt:
			for _, arm := range s.Arms {
				if ab, ok := arm.Body.(*ast.BlockStmt); ok {
					c.collectReturnProvenance(cf, ab, paramIdx, localOrigins, allProv, out)
				} else if arm.Body != nil {
					c.collectReturnProvenance(cf, &ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}}, paramIdx, localOrigins, allProv, out)
				}
			}
		case *ast.TryStmt:
			c.collectReturnProvenance(cf, s.Body, paramIdx, localOrigins, allProv, out)
			c.collectReturnProvenance(cf, s.CatchBody, paramIdx, localOrigins, allProv, out)
			c.collectReturnProvenance(cf, s.Finally, paramIdx, localOrigins, allProv, out)
		}
	}
}

func exprRootIdent(e ast.Expr) string {
	switch x := e.(type) {
	case *ast.IdentExpr:
		return x.Name
	case *ast.ThisExpr:
		return "this"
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
	markExpr := func(e ast.Expr) {
		if root := exprRootIdent(e); root != "" {
			if pi, ok := paramIdx[root]; ok {
				out[pi] = true
			}
		}
	}
	var scanExpr func(e ast.Expr)
	scanExpr = func(e ast.Expr) {
		if e == nil {
			return
		}
		switch x := e.(type) {
		case *ast.CallExpr:
			if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok && isMutatingMethodName(fa.Field) {
				markExpr(fa.Object)
			} else if id, ok := x.Callee.(*ast.IdentExpr); ok && (id.Name == "clear" || id.Name == "copy" || id.Name == "take") && len(x.Args) >= 1 {
				markExpr(x.Args[0])
			}
			for _, a := range x.Args {
				scanExpr(a)
			}
		case *ast.BinaryExpr:
			scanExpr(x.Left)
			scanExpr(x.Right)
		case *ast.UnaryExpr:
			scanExpr(x.Operand)
		case *ast.FieldAccessExpr:
			scanExpr(x.Object)
		case *ast.IndexExpr:
			scanExpr(x.Object)
			scanExpr(x.Index)
		}
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.VarDeclStmt:
			scanExpr(s.Value)
		case *ast.AssignStmt:
			if idx, ok := s.Target.(*ast.IndexExpr); ok {
				markExpr(idx.Object)
			} else if fa, ok := s.Target.(*ast.FieldAccessExpr); ok {
				markExpr(fa.Object)
			}
			scanExpr(s.Value)
		case *ast.ExprStmt:
			scanExpr(s.Expr)
		case *ast.ReturnStmt:
			scanExpr(s.Value)
		case *ast.BlockStmt:
			collectDirectParamMuts(s, paramIdx, out)
		case *ast.IfStmt:
			collectDirectParamMuts(s.Then, paramIdx, out)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				collectDirectParamMuts(eb, paramIdx, out)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				collectDirectParamMuts(&ast.BlockStmt{Stmts: []ast.Stmt{ei}}, paramIdx, out)
			}
		case *ast.WhileStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		case *ast.ForRangeStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		case *ast.ForEachStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
		case *ast.MatchStmt:
			for _, arm := range s.Arms {
				if ab, ok := arm.Body.(*ast.BlockStmt); ok {
					collectDirectParamMuts(ab, paramIdx, out)
				} else if arm.Body != nil {
					collectDirectParamMuts(&ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}}, paramIdx, out)
				}
			}
		case *ast.TryStmt:
			collectDirectParamMuts(s.Body, paramIdx, out)
			collectDirectParamMuts(s.CatchBody, paramIdx, out)
			collectDirectParamMuts(s.Finally, paramIdx, out)
		}
	}
}

func (c *Checker) propagateParamMuts(cf *CheckedFunc, blk *ast.BlockStmt, paramIdx map[string]int, allMuts map[string]map[int]bool, out map[int]bool) {
	if blk == nil {
		return
	}
	markExpr := func(e ast.Expr) {
		if root := exprRootIdent(e); root != "" {
			if pi, ok := paramIdx[root]; ok {
				out[pi] = true
			}
		}
	}
	var scanExpr func(e ast.Expr)
	scanExpr = func(e ast.Expr) {
		if e == nil {
			return
		}
		switch x := e.(type) {
		case *ast.CallExpr:
			if id, ok := x.Callee.(*ast.IdentExpr); ok {
				if cm, ok := allMuts[id.Name]; ok {
					for ai, arg := range x.Args {
						if cm[ai] {
							markExpr(arg)
						}
					}
				}
			} else if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
				if rt := c.exprTypeInFunc(cf, fa.Object); rt != nil {
					if cn := rt.BaseClassName(); cn != "" {
						if cm, ok := allMuts[cn+"."+fa.Field]; ok {
							if cm[-1] {
								markExpr(fa.Object)
							}
							for ai, arg := range x.Args {
								if cm[ai] {
									markExpr(arg)
								}
							}
						}
					}
				}
				scanExpr(fa.Object)
			}
			for _, a := range x.Args {
				scanExpr(a)
			}
		case *ast.BinaryExpr:
			scanExpr(x.Left)
			scanExpr(x.Right)
		case *ast.UnaryExpr:
			scanExpr(x.Operand)
		case *ast.FieldAccessExpr:
			scanExpr(x.Object)
		case *ast.IndexExpr:
			scanExpr(x.Object)
			scanExpr(x.Index)
		}
	}
	for _, st := range blk.Stmts {
		switch s := st.(type) {
		case *ast.VarDeclStmt:
			scanExpr(s.Value)
		case *ast.AssignStmt:
			scanExpr(s.Value)
		case *ast.ExprStmt:
			scanExpr(s.Expr)
		case *ast.ReturnStmt:
			scanExpr(s.Value)
		case *ast.BlockStmt:
			c.propagateParamMuts(cf, s, paramIdx, allMuts, out)
		case *ast.IfStmt:
			c.propagateParamMuts(cf, s.Then, paramIdx, allMuts, out)
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				c.propagateParamMuts(cf, eb, paramIdx, allMuts, out)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				c.propagateParamMuts(cf, &ast.BlockStmt{Stmts: []ast.Stmt{ei}}, paramIdx, allMuts, out)
			}
		case *ast.WhileStmt:
			c.propagateParamMuts(cf, s.Body, paramIdx, allMuts, out)
		case *ast.ForRangeStmt:
			c.propagateParamMuts(cf, s.Body, paramIdx, allMuts, out)
		case *ast.ForEachStmt:
			c.propagateParamMuts(cf, s.Body, paramIdx, allMuts, out)
		case *ast.MatchStmt:
			for _, arm := range s.Arms {
				if ab, ok := arm.Body.(*ast.BlockStmt); ok {
					c.propagateParamMuts(cf, ab, paramIdx, allMuts, out)
				} else if arm.Body != nil {
					c.propagateParamMuts(cf, &ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}}, paramIdx, allMuts, out)
				}
			}
		case *ast.TryStmt:
			c.propagateParamMuts(cf, s.Body, paramIdx, allMuts, out)
			c.propagateParamMuts(cf, s.CatchBody, paramIdx, allMuts, out)
			c.propagateParamMuts(cf, s.Finally, paramIdx, allMuts, out)
		}
	}
}

type activeBorrow struct {
	viewVar   string
	ownerKeys map[string]bool
	ownerDep  int
	pos       token.Pos
}

type rangeLoopInfo struct {
	varName string
	bound   int
	lenOf   string
}

type borrowState struct {
	depth             int
	params            map[string]bool
	varDepth          map[string]int
	borrows           map[string]activeBorrow
	aliases           map[string]map[string]bool // variable -> set of possible origin owner keys
	frozenRoots       map[string]bool
	droppedRoots      map[string]bool
	flowConsumed      map[string]bool
	flowDeclPos       map[string]token.Pos
	flowListElems     map[string][]bool
	flowListDynamic   map[string]bool
	flowListPushBound map[string]int
	rangeLoops        []rangeLoopInfo
	branchDepth       int
	loopStmts         []ast.Stmt
	outStmts          []ast.Stmt
	remStmts          []ast.Stmt
	remExprs          []ast.Expr
}

func cloneFlowListMap(m map[string][]bool) map[string][]bool {
	out := make(map[string][]bool, len(m))
	for k, v := range m {
		cp := make([]bool, len(v))
		copy(cp, v)
		out[k] = cp
	}
	return out
}

func cloneBoolMap(m map[string]bool) map[string]bool {
	out := make(map[string]bool, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func cloneAliasMap(m map[string]map[string]bool) map[string]map[string]bool {
	out := make(map[string]map[string]bool, len(m))
	for k, set := range m {
		out[k] = cloneBoolMap(set)
	}
	return out
}

func cloneBorrowMap(m map[string]activeBorrow) map[string]activeBorrow {
	out := make(map[string]activeBorrow, len(m))
	for k, v := range m {
		v.ownerKeys = cloneBoolMap(v.ownerKeys)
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

func clonePosMap(m map[string]token.Pos) map[string]token.Pos {
	out := make(map[string]token.Pos, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

func (s *borrowState) clone() *borrowState {
	return &borrowState{
		depth:             s.depth,
		params:            s.params,
		varDepth:          cloneIntMap(s.varDepth),
		borrows:           cloneBorrowMap(s.borrows),
		aliases:           cloneAliasMap(s.aliases),
		frozenRoots:       cloneBoolMap(s.frozenRoots),
		droppedRoots:      cloneBoolMap(s.droppedRoots),
		flowConsumed:      cloneBoolMap(s.flowConsumed),
		flowDeclPos:       clonePosMap(s.flowDeclPos),
		flowListElems:     cloneFlowListMap(s.flowListElems),
		flowListDynamic:   cloneBoolMap(s.flowListDynamic),
		flowListPushBound: cloneIntMap(s.flowListPushBound),
		rangeLoops:        append([]rangeLoopInfo(nil), s.rangeLoops...),
		branchDepth:       s.branchDepth,
		loopStmts:         append([]ast.Stmt(nil), s.loopStmts...),
		outStmts:          append([]ast.Stmt(nil), s.outStmts...),
		remStmts:          append([]ast.Stmt(nil), s.remStmts...),
		remExprs:          append([]ast.Expr(nil), s.remExprs...),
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

func (c *Checker) hasFlowUnhandledNear(pos token.Pos) bool {
	for _, d := range c.res.Diagnostics {
		if d.Code == "E_FLOW_UNHANDLED" && d.Pos.Line == pos.Line {
			return true
		}
	}
	return false
}

func (c *Checker) checkFuncBorrows(cf *CheckedFunc, mutParams map[string]map[int]bool, retProv map[string]returnProvenance) {
	st := &borrowState{
		depth:             1,
		params:            make(map[string]bool),
		varDepth:          make(map[string]int),
		borrows:           make(map[string]activeBorrow),
		aliases:           make(map[string]map[string]bool),
		frozenRoots:       make(map[string]bool),
		droppedRoots:      make(map[string]bool),
		flowConsumed:      make(map[string]bool),
		flowDeclPos:       make(map[string]token.Pos),
		flowListElems:     make(map[string][]bool),
		flowListDynamic:   make(map[string]bool),
		flowListPushBound: make(map[string]int),
	}
	for _, p := range cf.Params {
		st.params[p.Name] = true
		st.varDepth[p.Name] = 0
	}
	c.checkBlockBorrows(cf, cf.Decl.Body, st, mutParams, retProv)
}

func baseRootName(ownerKey string) string {
	for i := 0; i < len(ownerKey); i++ {
		if ownerKey[i] == '.' {
			return ownerKey[:i]
		}
	}
	return ownerKey
}

func (c *Checker) ownerKeysOf(cf *CheckedFunc, e ast.Expr, aliases map[string]map[string]bool, retProv map[string]returnProvenance) map[string]bool {
	out := make(map[string]bool)
	if e == nil {
		return out
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		if set, ok := aliases[x.Name]; ok && len(set) > 0 {
			for k := range set {
				out[k] = true
			}
			return out
		}
		out[x.Name] = true
	case *ast.ThisExpr:
		out["this"] = true
	case *ast.FieldAccessExpr:
		bases := c.ownerKeysOf(cf, x.Object, aliases, retProv)
		for b := range bases {
			if b != "" {
				out[b+"."+x.Field] = true
			}
		}
	case *ast.IndexExpr:
		bases := c.ownerKeysOf(cf, x.Object, aliases, retProv)
		for b := range bases {
			if b != "" {
				out[b+".*"] = true
			}
		}
	case *ast.CallExpr:
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			if id.Name == "expect" || id.Name == "unwrap" {
				if len(x.Args) >= 1 {
					return c.ownerKeysOf(cf, x.Args[0], aliases, retProv)
				}
			}
			if cp, ok := retProv[id.Name]; ok {
				for pi := range cp.paramIndices {
					if pi >= 0 && pi < len(x.Args) {
						for k := range c.ownerKeysOf(cf, x.Args[pi], aliases, retProv) {
							out[k] = true
						}
					}
				}
			}
		} else if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			if fa.Field == "expect" || fa.Field == "unwrap" {
				return c.ownerKeysOf(cf, fa.Object, aliases, retProv)
			}
			if rt := c.exprTypeInFunc(cf, fa.Object); rt != nil {
				if cn := rt.BaseClassName(); cn != "" {
					if cp, ok := retProv[cn+"."+fa.Field]; ok {
						for pi := range cp.paramIndices {
							if pi >= 0 && pi < len(x.Args) {
								for k := range c.ownerKeysOf(cf, x.Args[pi], aliases, retProv) {
									out[k] = true
								}
							}
						}
						if len(cp.thisFields) > 0 {
							rb := c.ownerKeysOf(cf, fa.Object, aliases, retProv)
							for r := range rb {
								for tf := range cp.thisFields {
									if tf == "" {
										out[r] = true
									} else {
										out[r+"."+tf] = true
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return out
}

func (c *Checker) viewOwnerKeysOfExpr(cf *CheckedFunc, e ast.Expr, borrows map[string]activeBorrow, aliases map[string]map[string]bool, retProv map[string]returnProvenance) map[string]bool {
	if e == nil {
		return nil
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		if b, ok := borrows[x.Name]; ok && len(b.ownerKeys) > 0 {
			return cloneBoolMap(b.ownerKeys)
		}
	case *ast.CallExpr:
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok && isViewMethodName(fa.Field) {
			if bo := c.viewOwnerKeysOfExpr(cf, fa.Object, borrows, aliases, retProv); len(bo) > 0 {
				return bo
			}
			if oc := c.ownerKeysOf(cf, fa.Object, aliases, retProv); len(oc) > 0 {
				return oc
			}
			if innerCall, ok := fa.Object.(*ast.CallExpr); ok {
				out := make(map[string]bool)
				for _, arg := range innerCall.Args {
					for k := range c.ownerKeysOf(cf, arg, aliases, retProv) {
						out[k] = true
					}
				}
				if ifa, ok := innerCall.Callee.(*ast.FieldAccessExpr); ok {
					for k := range c.ownerKeysOf(cf, ifa.Object, aliases, retProv) {
						out[k] = true
					}
				}
				if len(out) > 0 {
					return out
				}
			}
			return map[string]bool{"__TEMP__": true}
		}
	}
	return nil
}

func firstKey(m map[string]bool) string {
	for k := range m {
		return k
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
	case *ast.DestructureTupleStmt:
		if exprUsesIdent(s.Value, name) {
			return true
		}
		for _, t := range s.Targets {
			if exprUsesIdent(t, name) {
				return true
			}
		}
	case *ast.ExprStmt:
		return exprUsesIdent(s.Expr, name)
	case *ast.ReturnStmt:
		return exprUsesIdent(s.Value, name)
	case *ast.AssertStmt:
		return exprUsesIdent(s.Cond, name)
	case *ast.OutStmt:
		return stmtUsesIdent(s.Body, name) || exprUsesIdent(s.Expr, name)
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
	case *ast.MatchStmt:
		if exprUsesIdent(s.Subject, name) {
			return true
		}
		for _, arm := range s.Arms {
			if exprUsesIdent(arm.Guard, name) || stmtUsesIdent(arm.Body, name) {
				return true
			}
		}
	case *ast.TryStmt:
		if stmtUsesIdent(s.Body, name) || stmtUsesIdent(s.CatchBody, name) || stmtUsesIdent(s.Finally, name) {
			return true
		}
		for _, arm := range s.CatchArms {
			if stmtUsesIdent(arm.Body, name) {
				return true
			}
		}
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
	case *ast.TupleExpr:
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
	// Prefix match: mutating parent `h` or `mat` or `mat.*` conflicts with child borrow `h.items` or `mat.*` or `mat.*.*`
	if strings.HasPrefix(borrowOwner, mutOwner+".") {
		return true
	}
	// Reverse prefix match for indexed elements: mutating `mat.*.*` conflicts with borrowing `mat.*`
	if strings.HasPrefix(mutOwner, borrowOwner+".") && strings.HasSuffix(mutOwner, ".*") {
		return true
	}
	// Mutating root variable `h` conflicts with borrowing `h.items`
	if baseRootName(borrowOwner) == mutOwner {
		return true
	}
	return false
}

func anyOwnerMatches(borrowOwners, mutOwners map[string]bool) (string, bool) {
	for bo := range borrowOwners {
		for mo := range mutOwners {
			if ownerMatchesBorrow(bo, mo) {
				return mo, true
			}
		}
	}
	return "", false
}

func (c *Checker) checkBlockBorrows(
	cf *CheckedFunc,
	blk *ast.BlockStmt,
	st *borrowState,
	mutParams map[string]map[int]bool,
	retProv map[string]returnProvenance,
) {
	if blk == nil {
		return
	}
	stmts := blk.Stmts
	localDeclaredFlows := make([]string, 0)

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
		for _, os := range st.outStmts {
			if stmtUsesIdent(os, vname) {
				return true
			}
		}
		for _, rs := range st.remStmts {
			if stmtUsesIdent(rs, vname) {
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

	checkFrozenKeys := func(ownerKeys map[string]bool, mutPos token.Pos) {
		for ok := range ownerKeys {
			if ok == "" {
				continue
			}
			if st.frozenRoots[ok] || st.frozenRoots[baseRootName(ok)] {
				c.errorDiag(
					"E_FROZEN_MUT",
					mutPos,
					fmt.Sprintf("cannot mutate `%s` after freeze()", ok),
					"make a mutable copy before mutating",
					token.Pos{},
					"",
				)
				return
			}
		}
	}

	checkMutKeys := func(ownerKeys map[string]bool, mutPos token.Pos, curIdx int) {
		if len(ownerKeys) == 0 {
			return
		}
		checkFrozenKeys(ownerKeys, mutPos)
		for vname, b := range st.borrows {
			mutKey, matched := anyOwnerMatches(b.ownerKeys, ownerKeys)
			if !matched {
				continue
			}
			if isViewUsedLater(vname, curIdx) {
				c.errorDiag(
					"E_BORROW_MUT",
					mutPos,
					fmt.Sprintf("cannot mutate `%s` while borrowed view `%s` is still live", mutKey, vname),
					fmt.Sprintf("finish using `%s` or copy it before mutating `%s`", vname, mutKey),
					b.pos,
					fmt.Sprintf("view `%s` borrows `%s` here", vname, mutKey),
				)
			}
		}
	}

	checkCallMutViewConflict := func(mutKeys map[string]bool, args []ast.Expr, skipIdx int, callPos token.Pos) {
		if len(mutKeys) == 0 {
			return
		}
		for j, arg := range args {
			if j == skipIdx {
				continue
			}
			for vname, b := range st.borrows {
				if mk, ok := anyOwnerMatches(b.ownerKeys, mutKeys); ok && exprUsesIdent(arg, vname) {
					c.errorDiag(
						"E_BORROW_MUT",
						callPos,
						fmt.Sprintf("cannot pass mutated `%s` together with active borrowed view `%s`", mk, vname),
						fmt.Sprintf("finish reading `%s` or copy it before mutating `%s`", vname, mk),
						b.pos,
						fmt.Sprintf("view `%s` borrows `%s` here", vname, mk),
					)
				}
			}
		}
	}

	recomputeFlowListState := func(vname string) {
		if st.flowListDynamic[vname] {
			st.flowConsumed[vname] = false
			return
		}
		els, ok := st.flowListElems[vname]
		if !ok {
			return
		}
		allDone := true
		for _, done := range els {
			if !done {
				allDone = false
				break
			}
		}
		st.flowConsumed[vname] = allDone
	}

	initFlowList := func(vname string, count int, pos token.Pos) {
		els := make([]bool, count)
		st.flowListElems[vname] = els
		st.flowListDynamic[vname] = false
		st.flowListPushBound[vname] = -1
		if _, existed := st.flowDeclPos[vname]; !existed {
			localDeclaredFlows = append(localDeclaredFlows, vname)
		}
		st.flowDeclPos[vname] = pos
		st.flowConsumed[vname] = (count == 0)
	}

	pushFlowList := func(vname string) {
		if len(st.loopStmts) > 0 || st.branchDepth > 0 {
			st.flowListDynamic[vname] = true
			if len(st.rangeLoops) > 0 && len(st.loopStmts) == 1 && st.branchDepth == 0 {
				rb := st.rangeLoops[len(st.rangeLoops)-1].bound
				if rb > 0 && st.flowListPushBound[vname] <= 0 {
					st.flowListPushBound[vname] = rb
				} else {
					st.flowListPushBound[vname] = -1
				}
			} else {
				st.flowListPushBound[vname] = -1
			}
			if _, ok := st.flowListElems[vname]; !ok {
				st.flowListElems[vname] = nil
			}
			st.flowConsumed[vname] = false
			return
		}
		st.flowListElems[vname] = append(st.flowListElems[vname], false)
		st.flowConsumed[vname] = false
	}

	consumeFlowListAll := func(vname string, pos token.Pos) {
		els := st.flowListElems[vname]
		anyConsumed := false
		for i := range els {
			if els[i] {
				anyConsumed = true
			}
			els[i] = true
		}
		st.flowListElems[vname] = els
		if anyConsumed || (st.flowConsumed[vname] && (len(els) > 0 || st.flowListDynamic[vname])) {
			c.errorDiag("E_FLOW_CONSUMED", pos, fmt.Sprintf("upflow list `%s` has elements that were already consumed", vname), "each upflow element can only be settled once", token.Pos{}, "")
		}
		st.flowListDynamic[vname] = false
		st.flowConsumed[vname] = true
	}

	consumeFlowListIndex := func(vname string, idxExpr ast.Expr, pos token.Pos) {
		if il, ok := idxExpr.(*ast.IntLit); ok {
			k := int(il.Value)
			els := st.flowListElems[vname]
			if k >= 0 && k < len(els) {
				if els[k] {
					c.errorDiag("E_FLOW_CONSUMED", pos, fmt.Sprintf("upflow `%s[%d]` was already consumed", vname, k), "each upflow element can only be settled once", token.Pos{}, "")
				} else {
					els[k] = true
					st.flowListElems[vname] = els
					recomputeFlowListState(vname)
				}
			} else if st.flowListDynamic[vname] && k >= 0 {
				for len(els) <= k {
					els = append(els, false)
				}
				els[k] = true
				st.flowListElems[vname] = els
				st.flowConsumed[vname] = false
			} else if st.flowConsumed[vname] {
				c.errorDiag("E_FLOW_CONSUMED", pos, fmt.Sprintf("upflow `%s[%d]` was already consumed", vname, k), "each upflow element can only be settled once", token.Pos{}, "")
			}
			return
		}
		if idxId, ok := idxExpr.(*ast.IdentExpr); ok {
			els := st.flowListElems[vname]
			isDyn := st.flowListDynamic[vname]
			pb := st.flowListPushBound[vname]
			for li := len(st.rangeLoops) - 1; li >= 0; li-- {
				rl := st.rangeLoops[li]
				if rl.varName == idxId.Name {
					if rl.lenOf == vname || (!isDyn && len(els) > 0 && rl.bound == len(els)) || (isDyn && pb > 0 && rl.bound == pb) {
						consumeFlowListAll(vname, pos)
						return
					}
					break
				}
			}
		}
	}

	consumeFlowExpr := func(e ast.Expr, pos token.Pos) {
		if id, ok := e.(*ast.IdentExpr); ok {
			if t := c.exprTypeInFunc(cf, e); t != nil && t.Kind == KindFlow {
				if st.flowConsumed[id.Name] {
					c.errorDiag("E_FLOW_CONSUMED", pos, fmt.Sprintf("upflow `%s` was already consumed or moved", id.Name), "each upflow can only be settled once", token.Pos{}, "")
				}
				st.flowConsumed[id.Name] = true
			}
		} else if idx, ok := e.(*ast.IndexExpr); ok {
			if cid, ok := idx.Object.(*ast.IdentExpr); ok {
				if ct := c.exprTypeInFunc(cf, idx.Object); ct != nil {
					if le := ct.BaseListElem(); le != nil && le.Kind == KindFlow {
						consumeFlowListIndex(cid.Name, idx.Index, pos)
					}
				}
			}
		}
	}

	consumeFlowAggregate := func(e ast.Expr, pos token.Pos) {
		switch x := e.(type) {
		case *ast.TupleExpr:
			for _, el := range x.Elements {
				consumeFlowExpr(el, pos)
			}
		case *ast.ListLit:
			for _, el := range x.Elements {
				consumeFlowExpr(el, pos)
			}
		case *ast.IdentExpr:
			if t := c.exprTypeInFunc(cf, x); t != nil {
				if le := t.BaseListElem(); le != nil && le.Kind == KindFlow {
					consumeFlowListAll(x.Name, pos)
					return
				}
			}
			consumeFlowExpr(x, pos)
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
				roots := c.ownerKeysOf(cf, x, st.aliases, retProv)
				for root := range roots {
					if st.droppedRoots[root] || st.droppedRoots[baseRootName(root)] {
						c.errorDiag(
							"E_USE_AFTER_DROP",
							x.Pos,
							fmt.Sprintf("use of `%s` after drop()", x.Name),
							"prefer `{ ... }` block scopes over manual drop()",
							token.Pos{},
							"",
						)
						return
					}
				}
			}
		case *ast.FreezeExpr:
			for ok := range c.ownerKeysOf(cf, x.Expr, st.aliases, retProv) {
				st.frozenRoots[ok] = true
				st.frozenRoots[baseRootName(ok)] = true
			}
			scanExprEffects(x.Expr, pos, curIdx, false)
		case *ast.ListLit:
			for _, el := range x.Elements {
				scanExprEffects(el, pos, curIdx, false)
				if len(c.viewOwnerKeysOfExpr(cf, el, st.borrows, st.aliases, retProv)) > 0 {
					c.errorDiag("E_BORROW_ESCAPE", el.NodePos(), "cannot store borrowed view in list literal", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
			}
		case *ast.TupleExpr:
			for _, el := range x.Elements {
				scanExprEffects(el, pos, curIdx, false)
			}
		case *ast.DownExpr:
			consumeFlowExpr(x.Target, x.Pos)
			scanExprEffects(x.Target, pos, curIdx, false)
		case *ast.CallExpr:
			if id, ok := x.Callee.(*ast.IdentExpr); ok {
				if id.Name == "Map" || id.Name == "list" || id.Name == "Set" {
					for _, ta := range x.TypeArgs {
						if typeRefContainsSpan(ta) {
							c.errorDiag("E_BORROW_ESCAPE", ta.Pos, fmt.Sprintf("cannot store borrowed view type `%s` in `%s` container", ta, id.Name), "store an owned `str` or `list<T>` instead", token.Pos{}, "")
						}
					}
				}
				if id.Name == "down_all" || id.Name == "downAll" {
					for _, a := range x.Args {
						consumeFlowExpr(a, x.Pos)
						scanExprEffects(a, pos, curIdx, false)
					}
					return
				}
				if id.Name == "FlowGroup" {
					for _, a := range x.Args {
						consumeFlowExpr(a, x.Pos)
						scanExprEffects(a, pos, curIdx, false)
					}
					return
				}
				if id.Name == "isAlive" || id.Name == "is_alive" {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, true)
					}
					return
				}
				if id.Name == "drop" && len(x.Args) == 1 {
					scanExprEffects(x.Args[0], pos, curIdx, true)
					roots := c.ownerKeysOf(cf, x.Args[0], st.aliases, retProv)
					for root := range roots {
						if st.droppedRoots[root] || st.droppedRoots[baseRootName(root)] {
							c.errorDiag("E_DOUBLE_DROP", x.Pos, fmt.Sprintf("`%s` was already dropped", root), "remove the duplicate drop() call", token.Pos{}, "")
						}
						st.droppedRoots[root] = true
						st.droppedRoots[baseRootName(root)] = true
					}
					checkMutKeys(roots, x.Pos, curIdx)
					return
				}
				if id.Name == "take" && len(x.Args) == 1 {
					scanExprEffects(x.Args[0], pos, curIdx, false)
					checkMutKeys(c.ownerKeysOf(cf, x.Args[0], st.aliases, retProv), x.Pos, curIdx)
					return
				}
				if (id.Name == "clear" || id.Name == "copy") && len(x.Args) >= 1 {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, false)
					}
					mk := c.ownerKeysOf(cf, x.Args[0], st.aliases, retProv)
					checkMutKeys(mk, x.Pos, curIdx)
					checkCallMutViewConflict(mk, x.Args, 0, x.Pos)
					return
				}
				if (id.Name == "listFill" || id.Name == "list_fill") && len(x.Args) >= 2 {
					for _, a := range x.Args {
						scanExprEffects(a, pos, curIdx, false)
					}
					if len(c.viewOwnerKeysOfExpr(cf, x.Args[1], st.borrows, st.aliases, retProv)) > 0 {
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
					// Passing an upflow to a user function transfers ownership to that callee.
					if !isCtor {
						if at := c.exprTypeInFunc(cf, arg); at != nil && at.Kind == KindFlow {
							consumeFlowExpr(arg, arg.NodePos())
						}
					}
					scanExprEffects(arg, pos, curIdx, false)
					st.remExprs = st.remExprs[:remBase]
					if isCtor && len(c.viewOwnerKeysOfExpr(cf, arg, st.borrows, st.aliases, retProv)) > 0 {
						c.errorDiag("E_BORROW_ESCAPE", arg.NodePos(), fmt.Sprintf("cannot pass borrowed view into class constructor `%s`", id.Name), "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
					}
					if cm != nil && cm[ai] {
						ap := c.ownerKeysOf(cf, arg, st.aliases, retProv)
						checkMutKeys(ap, arg.NodePos(), curIdx)
						checkCallMutViewConflict(ap, x.Args, ai, x.Pos)
					}
				}
				return
			}
			if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
				if fa.Field == "down" || fa.Field == "wait" || fa.Field == "detach" ||
					fa.Field == "or_else" || fa.Field == "orElse" || fa.Field == "recover" || fa.Field == "then" {
					consumeFlowExpr(fa.Object, x.Pos)
				} else if fa.Field == "is_err" || fa.Field == "isErr" || fa.Field == "error" {
					if fid, ok := fa.Object.(*ast.IdentExpr); ok {
						if ft := c.exprTypeInFunc(cf, fa.Object); ft != nil && ft.Kind == KindFlow {
							st.flowConsumed[fid.Name] = true
						}
					}
				}
				if fa.Field == "down_all" || fa.Field == "wait_all" || fa.Field == "wait_any" {
					consumeFlowAggregate(fa.Object, x.Pos)
				}
				if fa.Field == "add" && len(x.Args) == 1 {
					if rt := c.exprTypeInFunc(cf, fa.Object); rt != nil && (rt.Kind == KindClass && rt.Name == "FlowGroup" || rt.Kind == KindSet) {
						consumeFlowExpr(x.Args[0], x.Pos)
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
					if fa.Field == "push" && len(c.viewOwnerKeysOfExpr(cf, a, st.borrows, st.aliases, retProv)) > 0 {
						c.errorDiag("E_BORROW_ESCAPE", a.NodePos(), "cannot push borrowed view into list", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
					}
					if fa.Field == "push" {
						if at := c.exprTypeInFunc(cf, a); at != nil && at.Kind == KindFlow {
							consumeFlowExpr(a, a.NodePos())
							if rid, ok := fa.Object.(*ast.IdentExpr); ok {
								pushFlowList(rid.Name)
							}
						}
					}
				}
				mutRecv := isMutatingMethodName(fa.Field)
				var methodMut map[int]bool
				if rt := c.exprTypeInFunc(cf, fa.Object); rt != nil {
					if cn := rt.BaseClassName(); cn != "" {
						if cm, ok := mutParams[cn+"."+fa.Field]; ok {
							methodMut = cm
							if cm[-1] {
								mutRecv = true
							}
						}
					}
				}
				if mutRecv {
					rp := c.ownerKeysOf(cf, fa.Object, st.aliases, retProv)
					checkMutKeys(rp, x.Pos, curIdx)
					checkCallMutViewConflict(rp, x.Args, -1, x.Pos)
				}
				if methodMut != nil {
					for ai, arg := range x.Args {
						if methodMut[ai] {
							ap := c.ownerKeysOf(cf, arg, st.aliases, retProv)
							checkMutKeys(ap, arg.NodePos(), curIdx)
							checkCallMutViewConflict(ap, x.Args, ai, x.Pos)
						}
					}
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

	resolveMaxOwnerDepth := func(owners map[string]bool) int {
		maxD := 0
		for owner := range owners {
			if owner == "" || owner == "__TEMP__" {
				if st.depth > maxD {
					maxD = st.depth
				}
				continue
			}
			b := baseRootName(owner)
			if d, ok := st.varDepth[b]; ok {
				if d > maxD {
					maxD = d
				}
			} else if st.depth > maxD {
				maxD = st.depth
			}
		}
		return maxD
	}

	recordAliasIfApplicable := func(varName string, rhs ast.Expr) {
		if vt := c.exprTypeInFunc(cf, rhs); vt != nil {
			if vt.Kind == KindInt || vt.Kind == KindFloat || vt.Kind == KindBool || vt.Kind == KindByte || vt.Kind == KindNil {
				delete(st.aliases, varName)
				return
			}
		}
		switch rhs.(type) {
		case *ast.IdentExpr, *ast.FieldAccessExpr, *ast.IndexExpr, *ast.CallExpr:
			okSet := c.ownerKeysOf(cf, rhs, st.aliases, retProv)
			if len(okSet) > 0 {
				st.aliases[varName] = okSet
			} else {
				delete(st.aliases, varName)
			}
		default:
			delete(st.aliases, varName)
		}
	}

	for i, s0 := range stmts {
		switch s := s0.(type) {
		case *ast.VarDeclStmt:
			if typeRefIsContainerWithSpan(s.Type) {
				c.errorDiag("E_BORROW_ESCAPE", s.Pos, fmt.Sprintf("cannot store borrowed view type in `%s` container", s.Type), "store an owned `str` or `list<T>` instead", token.Pos{}, "")
			}
			scanExprEffects(s.Value, s.Pos, i, false)
			if vt := c.exprTypeInFunc(cf, s.Value); vt != nil && vt.Kind == KindFlow {
				if rid, ok := s.Value.(*ast.IdentExpr); ok {
					consumeFlowExpr(rid, s.Pos)
				}
				st.flowConsumed[s.Name] = false
				st.flowDeclPos[s.Name] = s.Pos
				localDeclaredFlows = append(localDeclaredFlows, s.Name)
			} else if vt != nil {
				if le := vt.BaseListElem(); le != nil && le.Kind == KindFlow {
					if ll, ok := s.Value.(*ast.ListLit); ok && len(ll.Elements) > 0 {
						for _, el := range ll.Elements {
							consumeFlowExpr(el, s.Pos)
						}
						initFlowList(s.Name, len(ll.Elements), s.Pos)
					} else {
						initFlowList(s.Name, 0, s.Pos)
					}
				}
			}
			st.varDepth[s.Name] = st.depth
			if owners := c.viewOwnerKeysOfExpr(cf, s.Value, st.borrows, st.aliases, retProv); len(owners) > 0 {
				od := resolveMaxOwnerDepth(owners)
				st.borrows[s.Name] = activeBorrow{viewVar: s.Name, ownerKeys: owners, ownerDep: od, pos: s.Pos}
			} else {
				recordAliasIfApplicable(s.Name, s.Value)
			}
		case *ast.AssignStmt:
			scanExprEffects(s.Value, s.Pos, i, false)
			if id, ok := s.Target.(*ast.IdentExpr); ok {
				if vt := c.exprTypeInFunc(cf, s.Value); vt != nil && vt.Kind == KindFlow {
					if rid, ok := s.Value.(*ast.IdentExpr); ok {
						consumeFlowExpr(rid, s.Pos)
					}
					if _, existed := st.flowDeclPos[id.Name]; !existed {
						localDeclaredFlows = append(localDeclaredFlows, id.Name)
					}
					st.flowConsumed[id.Name] = false
					st.flowDeclPos[id.Name] = s.Pos
				} else if vt != nil {
					if le := vt.BaseListElem(); le != nil && le.Kind == KindFlow {
						if ll, ok := s.Value.(*ast.ListLit); ok && len(ll.Elements) > 0 {
							for _, el := range ll.Elements {
								consumeFlowExpr(el, s.Pos)
							}
							initFlowList(id.Name, len(ll.Elements), s.Pos)
						} else {
							initFlowList(id.Name, 0, s.Pos)
						}
					}
				}
				vdep, existed := st.varDepth[id.Name]
				if !existed {
					vdep = st.depth
					st.varDepth[id.Name] = vdep
				}
				if owners := c.viewOwnerKeysOfExpr(cf, s.Value, st.borrows, st.aliases, retProv); len(owners) > 0 {
					od := resolveMaxOwnerDepth(owners)
					if od > vdep {
						c.errorDiag("E_BORROW_ESCAPE", s.Pos, fmt.Sprintf("borrowed view `%s` cannot outlive its owner `%s`", id.Name, firstKey(owners)), "copy it with `.toStr()` or `.toList()` before assigning to outer scope", token.Pos{}, "")
					}
					st.borrows[id.Name] = activeBorrow{viewVar: id.Name, ownerKeys: owners, ownerDep: od, pos: s.Pos}
				} else {
					delete(st.borrows, id.Name)
					if s.Op == token.ASSIGN {
						if existed {
							// Reassigning an existing variable mutates its previous binding (e.g. `xs = [9, 8]`)
							checkMutKeys(c.ownerKeysOf(cf, s.Target, st.aliases, retProv), s.Pos, i)
						}
						recordAliasIfApplicable(id.Name, s.Value)
					} else {
						// Compound assignment (e.g. `s += "_extra"`) mutates the variable in place
						checkMutKeys(c.ownerKeysOf(cf, s.Target, st.aliases, retProv), s.Pos, i)
					}
				}
			} else if idx, ok := s.Target.(*ast.IndexExpr); ok {
				if len(c.viewOwnerKeysOfExpr(cf, s.Value, st.borrows, st.aliases, retProv)) > 0 {
					c.errorDiag("E_BORROW_ESCAPE", s.Value.NodePos(), "cannot store borrowed view into container element", "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
				checkMutKeys(c.ownerKeysOf(cf, idx.Object, st.aliases, retProv), s.Pos, i)
			} else if fa, ok := s.Target.(*ast.FieldAccessExpr); ok {
				if len(c.viewOwnerKeysOfExpr(cf, s.Value, st.borrows, st.aliases, retProv)) > 0 {
					c.errorDiag("E_BORROW_ESCAPE", s.Value.NodePos(), fmt.Sprintf("cannot store borrowed view into class field `.%s`", fa.Field), "copy it with `.toStr()` or `.toList()` first", token.Pos{}, "")
				}
				checkMutKeys(c.ownerKeysOf(cf, fa, st.aliases, retProv), s.Pos, i)
			}
		case *ast.DestructureTupleStmt:
			scanExprEffects(s.Value, s.Pos, i, false)
			for _, t := range s.Targets {
				if idx, ok := t.(*ast.IndexExpr); ok {
					checkMutKeys(c.ownerKeysOf(cf, idx.Object, st.aliases, retProv), s.Pos, i)
				} else if fa, ok := t.(*ast.FieldAccessExpr); ok {
					checkMutKeys(c.ownerKeysOf(cf, fa, st.aliases, retProv), s.Pos, i)
				}
			}
		case *ast.ExprStmt:
			scanExprEffects(s.Expr, s.Pos, i, false)
		case *ast.AssertStmt:
			scanExprEffects(s.Cond, s.Pos, i, false)
		case *ast.OutStmt:
			if s.Body != nil {
				st.outStmts = append(st.outStmts, s.Body)
			} else if s.Expr != nil {
				st.outStmts = append(st.outStmts, &ast.ExprStmt{Expr: s.Expr, Pos: s.Pos})
			}
		case *ast.WithStmt:
			for _, it := range s.Items {
				scanExprEffects(it.Expr, s.Pos, i, false)
			}
			inner := st.clone()
			inner.depth = st.depth + 1
			inner.remStmts = append(inner.remStmts, stmts[i+1:]...)
			c.checkBlockBorrows(cf, s.Body, inner, mutParams, retProv)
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
		case *ast.ReturnStmt:
			if s.Value != nil {
				if vt := c.exprTypeInFunc(cf, s.Value); vt != nil && vt.Kind == KindFlow {
					consumeFlowExpr(s.Value, s.Pos)
				}
				scanExprEffects(s.Value, s.Pos, i, false)
				if owners := c.viewOwnerKeysOfExpr(cf, s.Value, st.borrows, st.aliases, retProv); len(owners) > 0 {
					for owner := range owners {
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
							break
						}
					}
				}
			}
		case *ast.BlockStmt:
			inner := st.clone()
			inner.depth = st.depth + 1
			inner.remStmts = append(inner.remStmts, stmts[i+1:]...)
			c.checkBlockBorrows(cf, s, inner, mutParams, retProv)
			for k, v := range st.flowConsumed {
				if _, isFL := st.flowListElems[k]; isFL {
					st.flowListElems[k] = append([]bool(nil), inner.flowListElems[k]...)
					st.flowListDynamic[k] = inner.flowListDynamic[k]
					st.flowListPushBound[k] = inner.flowListPushBound[k]
					st.flowConsumed[k] = inner.flowConsumed[k]
				} else if !v && inner.flowConsumed[k] {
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
			thenSt.branchDepth = st.branchDepth + 1
			thenSt.remStmts = append(thenSt.remStmts, stmts[i+1:]...)
			c.checkBlockBorrows(cf, s.Then, thenSt, mutParams, retProv)
			thenExits := borrowBlockAlwaysExits(s.Then)

			elseSt := st.clone()
			elseSt.depth = st.depth + 1
			elseSt.branchDepth = st.branchDepth + 1
			elseSt.remStmts = append(elseSt.remStmts, stmts[i+1:]...)
			elseExits := false
			if eb, ok := s.Else.(*ast.BlockStmt); ok {
				c.checkBlockBorrows(cf, eb, elseSt, mutParams, retProv)
				elseExits = borrowBlockAlwaysExits(eb)
			} else if ei, ok := s.Else.(*ast.IfStmt); ok {
				c.checkBlockBorrows(cf, &ast.BlockStmt{Stmts: []ast.Stmt{ei}}, elseSt, mutParams, retProv)
			}

			for k, pre := range st.flowConsumed {
				if preEls, isFL := st.flowListElems[k]; isFL {
					if thenExits && !elseExits {
						st.flowListElems[k] = append([]bool(nil), elseSt.flowListElems[k]...)
						st.flowListDynamic[k] = elseSt.flowListDynamic[k]
						recomputeFlowListState(k)
					} else if elseExits && !thenExits {
						st.flowListElems[k] = append([]bool(nil), thenSt.flowListElems[k]...)
						st.flowListDynamic[k] = thenSt.flowListDynamic[k]
						recomputeFlowListState(k)
					} else {
						mEls := make([]bool, len(preEls))
						copy(mEls, preEls)
						tEls := thenSt.flowListElems[k]
						eEls := elseSt.flowListElems[k]
						for ei := range preEls {
							if !preEls[ei] {
								tv := ei < len(tEls) && tEls[ei]
								ev := ei < len(eEls) && eEls[ei]
								if tv && ev {
									mEls[ei] = true
								} else if !tv && !ev {
									mEls[ei] = false
								} else {
									c.errorDiag("E_FLOW_UNHANDLED", s.Pos, fmt.Sprintf("upflow `%s[%d]` must be settled on all branches of if/else", k, ei), "settle the upflow on both branches or after the if/else", token.Pos{}, "")
									mEls[ei] = true
								}
							}
						}
						st.flowListElems[k] = mEls
						st.flowListDynamic[k] = thenSt.flowListDynamic[k] || elseSt.flowListDynamic[k]
						recomputeFlowListState(k)
					}
					continue
				}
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
			// Union may-alias origin sets across reachable branches (fixes #34 regression!).
			mergedAliases := make(map[string]map[string]bool)
			addAliases := func(src map[string]map[string]bool) {
				for k, set := range src {
					if mergedAliases[k] == nil {
						mergedAliases[k] = make(map[string]bool)
					}
					for o := range set {
						mergedAliases[k][o] = true
					}
				}
			}
			if !thenExits {
				addAliases(thenSt.aliases)
			}
			if !elseExits {
				addAliases(elseSt.aliases)
			}
			if !thenExits || !elseExits {
				st.aliases = mergedAliases
			}
		case *ast.MatchStmt:
			scanExprEffects(s.Subject, s.Pos, i, false)
			armStates := make([]*borrowState, 0, len(s.Arms))
			armExits := make([]bool, 0, len(s.Arms))
			hasWildcard := false
			for _, arm := range s.Arms {
				if arm.IsWildcard && arm.Guard == nil {
					hasWildcard = true
				}
				astSt := st.clone()
				astSt.depth = st.depth + 1
				astSt.remStmts = append(astSt.remStmts, stmts[i+1:]...)
				var bodyBlk *ast.BlockStmt
				if ab, ok := arm.Body.(*ast.BlockStmt); ok {
					bodyBlk = ab
				} else if arm.Body != nil {
					bodyBlk = &ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}}
				}
				c.checkBlockBorrows(cf, bodyBlk, astSt, mutParams, retProv)
				armStates = append(armStates, astSt)
				armExits = append(armExits, borrowBlockAlwaysExits(bodyBlk))
			}
			for k, pre := range st.flowConsumed {
				if pre {
					continue
				}
				allConsumed := hasWildcard && len(armStates) > 0
				anyConsumed := false
				for idx, astSt := range armStates {
					if astSt.flowConsumed[k] {
						anyConsumed = true
					} else if !armExits[idx] {
						allConsumed = false
					}
				}
				if allConsumed {
					st.flowConsumed[k] = true
				} else if anyConsumed {
					c.errorDiag("E_FLOW_UNHANDLED", s.Pos, fmt.Sprintf("upflow `%s` must be settled on all match arms", k), "settle the upflow in every arm (including a wildcard `_` arm) or after match", token.Pos{}, "")
					st.flowConsumed[k] = true
				}
			}
			// Union may-alias sets from all reachable arms (and pre-state if non-exhaustive).
			mergedAliases := make(map[string]map[string]bool)
			addAliases := func(src map[string]map[string]bool) {
				for k, set := range src {
					if mergedAliases[k] == nil {
						mergedAliases[k] = make(map[string]bool)
					}
					for o := range set {
						mergedAliases[k][o] = true
					}
				}
			}
			if !hasWildcard {
				addAliases(st.aliases)
			}
			for idx, astSt := range armStates {
				if !armExits[idx] {
					addAliases(astSt.aliases)
				}
			}
			if len(mergedAliases) > 0 {
				st.aliases = mergedAliases
			}
		case *ast.TryStmt:
			// Check try body with `finally` and trailing statements visible for borrow liveness.
			trySt := st.clone()
			trySt.depth = st.depth + 1
			if s.Finally != nil {
				trySt.remStmts = append(trySt.remStmts, s.Finally)
			}
			trySt.remStmts = append(trySt.remStmts, stmts[i+1:]...)
			c.checkBlockBorrows(cf, s.Body, trySt, mutParams, retProv)

			// Catch can be entered at any point in `try` (before `try` settles an outer flow),
			// so start catch from the pre-try flow state!
			catchSt := st.clone()
			catchSt.depth = st.depth + 1
			if s.Finally != nil {
				catchSt.remStmts = append(catchSt.remStmts, s.Finally)
			}
			catchSt.remStmts = append(catchSt.remStmts, stmts[i+1:]...)
			if s.CatchBody != nil {
				c.checkBlockBorrows(cf, s.CatchBody, catchSt, mutParams, retProv)
			}
			for _, arm := range s.CatchArms {
				if ab, ok := arm.Body.(*ast.BlockStmt); ok {
					c.checkBlockBorrows(cf, ab, catchSt, mutParams, retProv)
				} else if arm.Body != nil {
					c.checkBlockBorrows(cf, &ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}}, catchSt, mutParams, retProv)
				}
			}

			// Finally always executes after both try and catch.
			finSt := st.clone()
			finSt.depth = st.depth + 1
			finSt.remStmts = append(finSt.remStmts, stmts[i+1:]...)
			if s.Finally != nil {
				c.checkBlockBorrows(cf, s.Finally, finSt, mutParams, retProv)
			}

			for k, pre := range st.flowConsumed {
				if pre {
					continue
				}
				tc := trySt.flowConsumed[k] || finSt.flowConsumed[k]
				cc := catchSt.flowConsumed[k] || finSt.flowConsumed[k]
				if tc && cc {
					st.flowConsumed[k] = true
				} else if tc != cc {
					c.errorDiag("E_FLOW_UNHANDLED", s.Pos, fmt.Sprintf("upflow `%s` may remain unsettled if try throws into catch", k), "settle the upflow in both try and catch (or in finally)", token.Pos{}, "")
					st.flowConsumed[k] = true
				}
			}
		case *ast.WhileStmt:
			scanExprEffects(s.Cond, s.Pos, i, false)
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			loopSt.remStmts = append(loopSt.remStmts, stmts[i+1:]...)
			c.checkBlockBorrows(cf, s.Body, loopSt, mutParams, retProv)
			for k := range st.flowListElems {
				if loopSt.flowListDynamic[k] {
					st.flowListDynamic[k] = true
					st.flowConsumed[k] = false
				}
			}
		case *ast.ForRangeStmt:
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			loopSt.remStmts = append(loopSt.remStmts, stmts[i+1:]...)
			startZero := s.Start == nil
			if il, ok := s.Start.(*ast.IntLit); ok && il.Value == 0 {
				startZero = true
			}
			rl := rangeLoopInfo{varName: s.VarName, bound: -1}
			if startZero && s.End != nil {
				if il, ok := s.End.(*ast.IntLit); ok {
					rl.bound = int(il.Value)
				} else if call, ok := s.End.(*ast.CallExpr); ok {
					if cid, ok := call.Callee.(*ast.IdentExpr); ok && cid.Name == "len" && len(call.Args) == 1 {
						if aid, ok := call.Args[0].(*ast.IdentExpr); ok {
							rl.lenOf = aid.Name
						}
					}
				}
			}
			loopSt.rangeLoops = append(loopSt.rangeLoops, rl)
			c.checkBlockBorrows(cf, s.Body, loopSt, mutParams, retProv)
			for k := range st.flowListElems {
				if loopSt.flowListDynamic[k] {
					st.flowListDynamic[k] = true
					st.flowListPushBound[k] = loopSt.flowListPushBound[k]
					st.flowConsumed[k] = false
				} else if loopSt.flowConsumed[k] && !st.flowConsumed[k] {
					// Full-range consumption loop settled all elements of k.
					st.flowListElems[k] = append([]bool(nil), loopSt.flowListElems[k]...)
					st.flowListDynamic[k] = false
					st.flowConsumed[k] = true
				}
			}
		case *ast.ForEachStmt:
			loopSt := st.clone()
			loopSt.depth = st.depth + 1
			loopSt.loopStmts = append(loopSt.loopStmts, s)
			loopSt.remStmts = append(loopSt.remStmts, stmts[i+1:]...)
			forInFlowList := ""
			if itId, ok := s.Iterable.(*ast.IdentExpr); ok {
				if itT := c.exprTypeInFunc(cf, s.Iterable); itT != nil {
					if le := itT.BaseListElem(); le != nil && le.Kind == KindFlow {
						forInFlowList = itId.Name
						loopSt.flowConsumed[s.ValueName] = false
						loopSt.flowDeclPos[s.ValueName] = s.Pos
					}
				}
			}
			c.checkBlockBorrows(cf, s.Body, loopSt, mutParams, retProv)
			if forInFlowList != "" {
				if loopSt.flowConsumed[s.ValueName] {
					consumeFlowListAll(forInFlowList, s.Pos)
				} else {
					c.errorDiag("E_FLOW_UNHANDLED", s.Pos, fmt.Sprintf("upflow `%s` from `%s` must be settled inside for-in loop", s.ValueName, forInFlowList), "call `down`, `.wait()`, or `.detach()` on each element", token.Pos{}, "")
				}
			}
			for k := range st.flowListElems {
				if loopSt.flowListDynamic[k] {
					st.flowListDynamic[k] = true
					st.flowConsumed[k] = false
				}
			}
		}
	}

	// Verify all upflows declared in this block were settled along every reaching path.
	for _, fname := range localDeclaredFlows {
		if !st.flowConsumed[fname] {
			pos := st.flowDeclPos[fname]
			if !c.hasFlowUnhandledNear(pos) {
				c.errorDiag(
					"E_FLOW_UNHANDLED",
					pos,
					fmt.Sprintf("upflow `%s` must be settled on all execution paths before leaving scope", fname),
					"call `down`, `.wait()`, `.detach()`, or `down_all()` outside conditional/0-iteration loops",
					token.Pos{},
					"",
				)
			}
		}
	}
}
