package codegen

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

func (g *LLVMGenerator) emitThrow(s *ast.ThrowStmt) {
	vt := g.exprType(s.Value)
	val := g.emitExpr(s.Value)
	if vt != nil && vt.Kind == types.KindClass && vt.Name == "Error" {
		g.emit("call void @up_throw_error(i64 %s, i32 %d, i32 %d)", val, s.Pos.Line, s.Pos.Col)
	} else {
		g.emit("call void @up_throw_code_msg(i64 -1, ptr %s, i32 %d, i32 %d)", val, s.Pos.Line, s.Pos.Col)
	}
	g.emit("unreachable")
	g.terminated = true
}

func (g *LLVMGenerator) emitErrorMatchArms(errHandle string, arms []*ast.MatchArm, rethrowIfUnmatched bool, pos token.Pos) {
	errCode := g.nextTmp()
	errMsg := g.nextTmp()
	g.emit("%s = call i64 @up_err_code(i64 %s)", errCode, errHandle)
	g.emit("%s = call ptr @up_err_msg(i64 %s)", errMsg, errHandle)

	endLbl := g.nextLabel("errmatch_end")
	tErr := types.ClassOf("Error")

	for i, arm := range arms {
		bodyLbl := g.nextLabel(fmt.Sprintf("errmatch_body%d", i))
		nextLbl := endLbl
		if i+1 < len(arms) || rethrowIfUnmatched {
			nextLbl = g.nextLabel(fmt.Sprintf("errmatch_next%d", i))
		}

		prevVScope := g.vscope
		g.vscope = newVarScope(prevVScope)
		var bindAlloca string
		if arm.BindName != "" {
			bindAlloca = g.nextTmp()
			g.emitEntry("%s = alloca i64", bindAlloca)
			g.vscope.vars[arm.BindName] = &localVar{
				allocaReg:  bindAlloca,
				typ:        tErr,
				scopeIDReg: g.curScopeID,
			}
		}

		if arm.IsWildcard {
			if arm.Guard == nil {
				if bindAlloca != "" {
					g.emit("store i64 %s, ptr %s", errHandle, bindAlloca)
				}
				g.emitBr(bodyLbl)
			} else {
				if bindAlloca != "" {
					g.emit("store i64 %s, ptr %s", errHandle, bindAlloca)
				}
				guardVal := g.emitExpr(arm.Guard)
				g.emitCondBr(guardVal, bodyLbl, nextLbl)
			}
		} else {
			var condReg string
			for j, pat := range arm.Patterns {
				var patMatch string
				if rng, isRng := pat.(*ast.RangeExpr); isRng {
					loVal := g.emitExpr(rng.Start)
					hiVal := g.emitExpr(rng.End)
					ge := g.nextTmp()
					le := g.nextTmp()
					patMatch = g.nextTmp()
					g.emit("%s = icmp sge i64 %s, %s", ge, errCode, loVal)
					g.emit("%s = icmp sle i64 %s, %s", le, errCode, hiVal)
					g.emit("%s = and i1 %s, %s", patMatch, ge, le)
				} else {
					pt := g.exprType(pat)
					pv := g.emitExpr(pat)
					if pt.Kind == types.KindInt {
						patMatch = g.nextTmp()
						g.emit("%s = icmp eq i64 %s, %s", patMatch, errCode, pv)
					} else if pt.Kind == types.KindString {
						patMatch = g.nextTmp()
						g.emit("%s = call i1 @up_str_contains(ptr %s, ptr %s)", patMatch, errMsg, pv)
					} else {
						patMatch = g.nextTmp()
						g.emit("%s = icmp eq i64 %s, %s", patMatch, errHandle, pv)
					}
				}
				if j == 0 {
					condReg = patMatch
				} else {
					orReg := g.nextTmp()
					g.emit("%s = or i1 %s, %s", orReg, condReg, patMatch)
					condReg = orReg
				}
			}
			if arm.Guard != nil {
				guardLbl := g.nextLabel(fmt.Sprintf("errmatch_guard%d", i))
				g.emitCondBr(condReg, guardLbl, nextLbl)
				g.emitLabel(guardLbl)
				if bindAlloca != "" {
					g.emit("store i64 %s, ptr %s", errHandle, bindAlloca)
				}
				guardVal := g.emitExpr(arm.Guard)
				g.emitCondBr(guardVal, bodyLbl, nextLbl)
			} else {
				g.emitCondBr(condReg, bodyLbl, nextLbl)
			}
		}

		g.emitLabel(bodyLbl)
		if bindAlloca != "" {
			g.emit("store i64 %s, ptr %s", errHandle, bindAlloca)
		}
		if blk, ok := arm.Body.(*ast.BlockStmt); ok {
			g.emitScopedBlock(blk)
		} else {
			g.emitScopedBlock(&ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}, Pos: arm.Pos})
		}
		g.vscope = prevVScope
		if !g.terminated {
			g.emitBr(endLbl)
		}

		if nextLbl != endLbl {
			g.emitLabel(nextLbl)
		}
	}

	if rethrowIfUnmatched {
		g.emit("call void @up_throw_error(i64 %s, i32 %d, i32 %d)", errHandle, pos.Line, pos.Col)
		g.emit("unreachable")
		g.terminated = true
	}
	g.emitLabel(endLbl)
}

func (g *LLVMGenerator) emitTry(s *ast.TryStmt) {
	jb := g.nextTmp()
	g.emit("%s = call ptr @up_try_push()", jb)
	jrc := g.nextTmp()
	isCaught := g.nextTmp()
	g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
	g.emit("%s = icmp ne i32 %s, 0", isCaught, jrc)

	tryLbl := g.nextLabel("try_body")
	catchLbl := g.nextLabel("try_catch")
	finLbl := g.nextLabel("try_finally")

	g.emitCondBr(isCaught, catchLbl, tryLbl)

	// Try body
	g.emitLabel(tryLbl)
	g.emitScopedBlock(s.Body)
	if !g.terminated {
		g.emit("call void @up_try_pop()")
		g.emitBr(finLbl)
	}

	// Catch body (allocate caught Error inside its own catch scope so it is freed immediately when catch exits)
	g.emitLabel(catchLbl)
	catchScope := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", catchScope)
	prevCatchScope := g.curScopeID
	g.curScopeID = catchScope
	errH := g.nextTmp()
	g.emit("%s = call i64 @up_exc_take_error()", errH)
	if s.CatchBody != nil {
		prevVScope := g.vscope
		g.vscope = newVarScope(prevVScope)
		alloca := g.nextTmp()
		g.emitEntry("%s = alloca i64", alloca)
		g.emit("store i64 %s, ptr %s", errH, alloca)
		g.vscope.vars[s.CatchVar] = &localVar{
			allocaReg:  alloca,
			typ:        types.ClassOf("Error"),
			scopeIDReg: catchScope,
		}
		g.emitBlockStmts(s.CatchBody)
		g.vscope = prevVScope
		g.curScopeID = prevCatchScope
		if !g.terminated {
			g.emit("call void @up_scope_exit(i32 %s)", catchScope)
			g.emitBr(finLbl)
		}
	} else if len(s.CatchArms) > 0 {
		g.emitErrorMatchArms(errH, s.CatchArms, true, s.Pos)
		g.curScopeID = prevCatchScope
		if !g.terminated {
			g.emit("call void @up_scope_exit(i32 %s)", catchScope)
			g.emitBr(finLbl)
		}
	} else {
		// try ... finally without catch: run finally then rethrow
		g.curScopeID = prevCatchScope
		if s.Finally != nil {
			g.emitScopedBlock(s.Finally)
		}
		if !g.terminated {
			g.emit("call void @up_throw_error(i64 %s, i32 %d, i32 %d)", errH, s.Pos.Line, s.Pos.Col)
			g.emit("unreachable")
			g.terminated = true
		}
		g.emitLabel(finLbl)
		if s.Finally != nil {
			g.emitScopedBlock(s.Finally)
		}
		return
	}

	// Finally block
	g.emitLabel(finLbl)
	if s.Finally != nil {
		g.emitScopedBlock(s.Finally)
	}
}

func (g *LLVMGenerator) emitWithFrameCleanup(frame withCleanupFrame) {
	for i := len(frame.resources) - 1; i >= 0; i-- {
		r := frame.resources[i]
		// 1. Run inline `.add_deinit(...)` hooks in reverse order, each exception-guarded
		for h := len(r.info.DeinitHooks) - 1; h >= 0; h-- {
			hk := r.info.DeinitHooks[h]
			if hk.Info == nil {
				continue
			}
			sCode := g.nextTmp()
			sMsg := g.nextTmp()
			g.emitEntry("%s = alloca i64", sCode)
			g.emitEntry("%s = alloca ptr", sMsg)
			g.emit("call void @up_exc_save(ptr %s, ptr %s)", sCode, sMsg)

			jb := g.nextTmp()
			g.emit("%s = call ptr @up_try_push()", jb)
			jrc := g.nextTmp()
			threw := g.nextTmp()
			g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
			g.emit("%s = icmp ne i32 %s, 0", threw, jrc)

			runLbl := g.nextLabel("wd_run")
			failLbl := g.nextLabel("wd_fail")
			doneLbl := g.nextLabel("wd_done")
			g.emitCondBr(threw, failLbl, runLbl)

			g.emitLabel(runLbl)
			var pvals []string
			if len(hk.Info.ParamNames) == 1 {
				pvals = []string{r.valReg}
			}
			g.emitInlineLambda(hk.Info, pvals)
			if !g.terminated {
				g.emit("call void @up_try_pop()")
				g.emitBr(doneLbl)
			}

			g.emitLabel(failLbl)
			g.emitBr(doneLbl)

			g.emitLabel(doneLbl)
			c0 := g.nextTmp()
			m0 := g.nextTmp()
			g.emit("%s = load i64, ptr %s", c0, sCode)
			g.emit("%s = load ptr, ptr %s", m0, sMsg)
			g.emit("call void @up_exc_restore(i64 %s, ptr %s)", c0, m0)
		}
		// 2. Run built-in / class close() / unlock() cleanup
		switch r.info.CleanupKind {
		case types.WithCleanupSysClose:
			if r.info.Type != nil && r.info.Type.IsSyncSharedHandle() {
				g.emit("call ptr @%s(ptr %s)", r.info.SysCloseLLVM, r.valReg)
			} else {
				g.emit("call void @%s(i64 %s)", r.info.SysCloseLLVM, r.valReg)
			}
		case types.WithCleanupLock:
			g.emit("call ptr @up_lock_release(ptr %s)", r.valReg)
		case types.WithCleanupRwLock:
			g.emit("call ptr @up_rwlock_unlock(ptr %s)", r.valReg)
		case types.WithCleanupUserClose:
			if r.info.UserCloseMethod != nil {
				retTy := llvmType(r.info.UserCloseMethod.ReturnType)
				if retTy == "void" {
					g.emit("call void @up_%s(i64 %s)", r.info.UserCloseMethod.MangledName, r.valReg)
				} else {
					g.emit("call %s @up_%s(i64 %s)", retTy, r.info.UserCloseMethod.MangledName, r.valReg)
				}
			}
		}
	}
}

func (g *LLVMGenerator) emitWith(s *ast.WithStmt) {
	withScope := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", withScope)
	prevScope := g.curScopeID
	g.curScopeID = withScope

	prevVScope := g.vscope
	g.vscope = newVarScope(prevVScope)

	infos := g.res.WithCleanups[s]
	frame := withCleanupFrame{
		scopeReg:  withScope,
		loopDepth: len(g.loops),
	}

	for i, item := range s.Items {
		info := infos[i]
		evalExpr := item.Expr
		if info.BaseExpr != nil {
			evalExpr = info.BaseExpr
		}
		val := g.emitExpr(evalExpr)
		if info.CleanupKind == types.WithCleanupLock {
			g.emit("call ptr @up_lock_acquire(ptr %s)", val)
		}
		// Run inline `.add_init(...)` hooks in source order
		for _, hk := range info.InitHooks {
			if hk.Info == nil {
				continue
			}
			var pvals []string
			if len(hk.Info.ParamNames) == 1 {
				pvals = []string{val}
			}
			g.emitInlineLambda(hk.Info, pvals)
		}
		g.emitWithDestructureBind(item, info, val, withScope)
		frame.resources = append(frame.resources, withResource{info: info, valReg: val})
	}

	g.withFrames = append(g.withFrames, frame)

	jb := g.nextTmp()
	g.emit("%s = call ptr @up_try_push()", jb)
	jrc := g.nextTmp()
	isCaught := g.nextTmp()
	g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
	g.emit("%s = icmp ne i32 %s, 0", isCaught, jrc)

	bodyLbl := g.nextLabel("with_body")
	catchLbl := g.nextLabel("with_unwind")
	endLbl := g.nextLabel("with_end")

	g.emitCondBr(isCaught, catchLbl, bodyLbl)

	g.emitLabel(bodyLbl)
	g.emitBlockStmts(s.Body)
	if !g.terminated {
		g.emit("call void @up_try_pop()")
		g.emitWithFrameCleanup(frame)
		g.emit("call void @up_scope_exit(i32 %s)", withScope)
		g.emitBr(endLbl)
	}

	g.emitLabel(catchLbl)
	g.emitWithFrameCleanup(frame)
	g.emit("call void @up_scope_exit(i32 %s)", withScope)
	g.emit("call void @up_exc_rethrow(i32 %d, i32 %d)", s.Pos.Line, s.Pos.Col)
	g.emit("unreachable")
	g.terminated = true

	g.withFrames = g.withFrames[:len(g.withFrames)-1]
	g.vscope = prevVScope
	g.curScopeID = prevScope

	g.emitLabel(endLbl)
}

func (g *LLVMGenerator) emitFormatValue(val string, t *types.Type, spec string) string {
	t = t.UnwrapFreeze()
	if t == nil {
		return g.internString("nil")
	}
	spec = strings.TrimSpace(spec)
	if spec != "" {
		if t.Kind == types.KindFloat && strings.HasPrefix(spec, ".") && strings.HasSuffix(spec, "f") {
			precStr := spec[1 : len(spec)-1]
			if prec, err := strconv.Atoi(precStr); err == nil {
				d := val
				if t.IsFloat32() {
					d = g.nextTmp()
					g.emit("%s = fpext float %s to double", d, val)
				}
				res := g.nextTmp()
				g.emit("%s = call ptr @up_format_float(double %s, i64 %d)", res, d, prec)
				return res
			}
		}
		if t.Kind == types.KindInt {
			w := g.widenIntToI64(val, t)
			if spec == "x" {
				res := g.nextTmp()
				g.emit("%s = call ptr @up_format_int_hex(i64 %s, i1 false)", res, w)
				return res
			}
			if spec == "X" {
				res := g.nextTmp()
				g.emit("%s = call ptr @up_format_int_hex(i64 %s, i1 true)", res, w)
				return res
			}
			if strings.HasPrefix(spec, "0") && strings.HasSuffix(spec, "d") && len(spec) >= 3 {
				if width, err := strconv.Atoi(spec[1 : len(spec)-1]); err == nil {
					res := g.nextTmp()
					g.emit("%s = call ptr @up_format_int_pad(i64 %s, i64 %d)", res, w, width)
					return res
				}
			}
		}
	}

	if t.Kind == types.KindClass && t.Name == "Atomic" {
		lv := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_load(ptr %s)", lv, val)
		g.emit("%s = call ptr @up_int_to_str(i64 %s)", res, lv)
		return res
	}
	return g.emitStrSingleVal(val, t)
}

func (g *LLVMGenerator) emitFString(e *ast.FStringExpr) string {
	sb := g.nextTmp()
	g.emit("%s = call i64 @up_strbuf_new()", sb)
	for _, part := range e.Parts {
		if !part.IsExpr {
			sp := g.internString(part.Literal)
			g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, sp)
		} else {
			et := g.exprType(part.Expr)
			ev := g.emitExpr(part.Expr)
			fs := g.emitFormatValue(ev, et, part.FormatSpec)
			for _, flt := range part.Filters {
				fs = g.emitTemplateFilter(fs, flt)
			}
			g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, fs)
		}
	}
	res := g.nextTmp()
	g.emit("%s = call ptr @up_strbuf_str(i64 %s)", res, sb)
	g.emit("call void @up_down_handle(i64 %s, i32 %d, i32 %d)", sb, e.Pos.Line, e.Pos.Col)
	return res
}

func (g *LLVMGenerator) emitTemplateFilter(sReg string, flt ast.FStringFilter) string {
	switch flt.Name {
	case "upper":
		r := g.nextTmp()
		g.emit("%s = call ptr @up_str_to_upper(ptr %s)", r, sReg)
		return r
	case "lower":
		r := g.nextTmp()
		g.emit("%s = call ptr @up_str_to_lower(ptr %s)", r, sReg)
		return r
	case "trim":
		r := g.nextTmp()
		g.emit("%s = call ptr @up_str_trim(ptr %s)", r, sReg)
		return r
	case "len":
		n := g.nextTmp()
		r := g.nextTmp()
		g.emit("%s = call i64 @up_str_len(ptr %s)", n, sReg)
		g.emit("%s = call ptr @up_int_to_str(i64 %s)", r, n)
		return r
	case "quote":
		q := g.internString("\"")
		t1 := g.nextTmp()
		t2 := g.nextTmp()
		g.emit("%s = call ptr @up_str_concat(ptr %s, ptr %s)", t1, q, sReg)
		g.emit("%s = call ptr @up_str_concat(ptr %s, ptr %s)", t2, t1, q)
		return t2
	case "default":
		fb := ""
		if len(flt.Args) >= 1 {
			fb = flt.Args[0]
		}
		n := g.nextTmp()
		isEmpty := g.nextTmp()
		r := g.nextTmp()
		g.emit("%s = call i64 @up_str_len(ptr %s)", n, sReg)
		g.emit("%s = icmp eq i64 %s, 0", isEmpty, n)
		g.emit("%s = select i1 %s, ptr %s, ptr %s", r, isEmpty, g.internString(fb), sReg)
		return r
	case "replace":
		if len(flt.Args) >= 2 {
			r := g.nextTmp()
			g.emit("%s = call ptr @up_str_replace(ptr %s, ptr %s, ptr %s)", r, sReg, g.internString(flt.Args[0]), g.internString(flt.Args[1]))
			return r
		}
	case "pad_left":
		if len(flt.Args) >= 1 {
			w, _ := strconv.Atoi(flt.Args[0])
			fill := " "
			if len(flt.Args) >= 2 && flt.Args[1] != "" {
				fill = flt.Args[1]
			}
			r := g.nextTmp()
			g.emit("%s = call ptr @up_strings_pad_left(ptr %s, i64 %d, ptr %s)", r, sReg, w, g.internString(fill))
			return r
		}
	case "pad_right":
		if len(flt.Args) >= 1 {
			w, _ := strconv.Atoi(flt.Args[0])
			fill := " "
			if len(flt.Args) >= 2 && flt.Args[1] != "" {
				fill = flt.Args[1]
			}
			r := g.nextTmp()
			g.emit("%s = call ptr @up_strings_pad_right(ptr %s, i64 %d, ptr %s)", r, sReg, w, g.internString(fill))
			return r
		}
	case "truncate":
		if len(flt.Args) >= 1 {
			w, _ := strconv.Atoi(flt.Args[0])
			r := g.nextTmp()
			g.emit("%s = call ptr @up_str_slice(ptr %s, i64 0, i64 %d)", r, sReg, w)
			return r
		}
	case "repeat":
		if len(flt.Args) >= 1 {
			w, _ := strconv.Atoi(flt.Args[0])
			r := g.nextTmp()
			g.emit("%s = call ptr @up_strings_repeat(ptr %s, i64 %d)", r, sReg, w)
			return r
		}
	}
	return sReg
}

func (g *LLVMGenerator) emitFormatBuiltin(call *ast.CallExpr) string {
	// Fast compile-time path when format string is a literal (supports {}, {:.2f}, {:x}, {:X}, {:05d})
	if slit, ok := call.Args[0].(*ast.StringLit); ok {
		fmtStr := slit.Value
		sb := g.nextTmp()
		g.emit("%s = call i64 @up_strbuf_new()", sb)
		argIdx := 1
		var lit strings.Builder
		flushLit := func() {
			if lit.Len() > 0 {
				sp := g.internString(lit.String())
				g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, sp)
				lit.Reset()
			}
		}
		for i := 0; i < len(fmtStr); i++ {
			if fmtStr[i] == '{' {
				if i+1 < len(fmtStr) && fmtStr[i+1] == '{' {
					lit.WriteByte('{')
					i++
					continue
				}
				closeIdx := strings.IndexByte(fmtStr[i+1:], '}')
				if closeIdx >= 0 {
					flushLit()
					inner := fmtStr[i+1 : i+1+closeIdx]
					spec := ""
					if strings.HasPrefix(inner, ":") {
						spec = inner[1:]
					}
					if argIdx < len(call.Args) {
						at := g.exprType(call.Args[argIdx])
						av := g.emitExpr(call.Args[argIdx])
						fs := g.emitFormatValue(av, at, spec)
						g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, fs)
						argIdx++
					}
					i = i + 1 + closeIdx
					continue
				}
			} else if fmtStr[i] == '}' && i+1 < len(fmtStr) && fmtStr[i+1] == '}' {
				lit.WriteByte('}')
				i++
				continue
			}
			lit.WriteByte(fmtStr[i])
		}
		flushLit()
		res := g.nextTmp()
		g.emit("%s = call ptr @up_strbuf_str(i64 %s)", res, sb)
		g.emit("call void @up_down_handle(i64 %s, i32 %d, i32 %d)", sb, call.Pos.Line, call.Pos.Col)
		return res
	}

	// Dynamic runtime format string path
	fmtVal := g.emitExpr(call.Args[0])
	sc := g.curScopeID
	if sc == "" {
		sc = g.nextTmp()
		g.emit("%s = call i32 @up_scope_current()", sc)
	}
	listH := g.nextTmp()
	g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 8, i8 2, i32 %d, i32 %d)", listH, sc, call.Pos.Line, call.Pos.Col)
	for i := 1; i < len(call.Args); i++ {
		at := g.exprType(call.Args[i])
		av := g.emitExpr(call.Args[i])
		fs := g.emitFormatValue(av, at, "")
		g.emitListElemStore(listH, fs, types.TypeString, call.Pos)
	}
	res := g.nextTmp()
	g.emit("%s = call ptr @up_format_dynamic(ptr %s, i64 %s)", res, fmtVal, listH)
	return res
}
