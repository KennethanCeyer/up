package codegen

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

func mapKeyIsStr(t *types.Type) int {
	if t != nil && t.Kind == types.KindString {
		return 1
	}
	return 0
}

func (g *LLVMGenerator) emitMapLit(e *ast.MapLit) string {
	mt := g.exprType(e)
	kt, vt := mt.BaseMapTypes()
	h := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_new(i8 %d, i8 %d)", h, mapKeyIsStr(kt), llvmElemKind(vt))
	for _, ent := range e.Entries {
		if ent.IsSpread {
			src := g.emitExpr(ent.Value)
			g.emit("call i64 @up_gmap_merge_into(i64 %s, i64 %s)", h, src)
			continue
		}
		kv := g.emitExpr(ent.Key)
		vv := g.emitExpr(ent.Value)
		if vt.IsHeapHandle() && isAliasExpr(ent.Value) {
			g.emit("call void @up_mark_shared(i64 %s)", vv)
		}
		kb := g.packBits(kv, kt)
		vb := g.packBits(vv, vt)
		g.emit("call i64 @up_gmap_set(i64 %s, i64 %s, i64 %s)", h, kb, vb)
	}
	return h
}

func (g *LLVMGenerator) emitMapCtor(target *types.CallTarget) string {
	h := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_new(i8 %d, i8 %d)", h, mapKeyIsStr(target.MapKey), llvmElemKind(target.MapVal))
	return h
}

func (g *LLVMGenerator) emitMapMethod(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	h := g.emitExpr(fa.Object)
	kt := target.MapKey
	vt := target.MapVal
	switch target.BuiltinName {
	case "set":
		kv := g.emitExpr(call.Args[0])
		vv := g.emitExpr(call.Args[1])
		if vt.IsHeapHandle() && isAliasExpr(call.Args[1]) && !g.canMoveLocal(call.Args[1], fa.Object) {
			g.emit("call void @up_mark_shared(i64 %s)", vv)
		}
		kb := g.packBits(kv, kt)
		vb := g.packBits(vv, vt)
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_set(i64 %s, i64 %s, i64 %s)", res, h, kb, vb)
		return res
	case "get":
		kv := g.emitExpr(call.Args[0])
		kb := g.packBits(kv, kt)
		bits := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", bits, h, kb)
		return g.unpackBits(bits, vt)
	case "has":
		kv := g.emitExpr(call.Args[0])
		kb := g.packBits(kv, kt)
		res := g.nextTmp()
		g.emit("%s = call i1 @up_gmap_has(i64 %s, i64 %s)", res, h, kb)
		return res
	case "delete":
		kv := g.emitExpr(call.Args[0])
		kb := g.packBits(kv, kt)
		res := g.nextTmp()
		g.emit("%s = call i1 @up_gmap_delete(i64 %s, i64 %s)", res, h, kb)
		return res
	case "take":
		kv := g.emitExpr(call.Args[0])
		kb := g.packBits(kv, kt)
		bits := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_take(i64 %s, i64 %s)", bits, h, kb)
		res := g.unpackBits(bits, vt)
		if vt.IsHeapHandle() {
			g.emit("call void @up_take_handle(i64 %s)", res)
		}
		return res
	case "len":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_len(i64 %s)", res, h)
		return res
	case "cap":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_cap(i64 %s)", res, h)
		return res
	case "is_empty":
		ln := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_len(i64 %s)", ln, h)
		g.emit("%s = icmp eq i64 %s, 0", res, ln)
		return res
	case "clear":
		g.emit("call void @up_gmap_clear(i64 %s)", h)
		return "0"
	case "keys":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_keys(i64 %s, i64 %d)", res, h, llvmElemSize(kt))
		return res
	case "values":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_values(i64 %s, i64 %d)", res, h, llvmElemSize(vt))
		return res
	case "clone":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_clone(i64 %s)", res, h)
		return res
	case "get_or":
		kv := g.emitExpr(call.Args[0])
		dv := g.emitExpr(call.Args[1])
		kb := g.packBits(kv, kt)
		db := g.packBits(dv, vt)
		bits := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_get_or(i64 %s, i64 %s, i64 %s)", bits, h, kb, db)
		return g.unpackBits(bits, vt)
	}
	return "0"
}

func (g *LLVMGenerator) emitMapIndexGet(e *ast.IndexExpr, kt, vt *types.Type) string {
	h := g.emitExpr(e.Object)
	kv := g.emitExpr(e.Index)
	kb := g.packBits(kv, kt)
	bits := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", bits, h, kb)
	return g.unpackBits(bits, vt)
}

func (g *LLVMGenerator) emitMapIndexAssign(s *ast.AssignStmt, target *ast.IndexExpr, kt, vt *types.Type) {
	h := g.emitExpr(target.Object)
	kv := g.emitExpr(target.Index)
	kb := g.packBits(kv, kt)
	if s.Op == token.ASSIGN {
		nv := g.emitExpr(s.Value)
		if vt.IsHeapHandle() && isAliasExpr(s.Value) && !g.canMoveLocal(s.Value, target) {
			g.emit("call void @up_mark_shared(i64 %s)", nv)
		}
		vb := g.packBits(nv, vt)
		g.emit("call i64 @up_gmap_set(i64 %s, i64 %s, i64 %s)", h, kb, vb)
		return
	}
	curBits := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", curBits, h, kb)
	curVal := g.unpackBits(curBits, vt)
	rhsVal := g.emitExpr(s.Value)
	resVal := g.emitCompoundOp(s.Pos, s.Op, vt, curVal, rhsVal)
	vb := g.packBits(resVal, vt)
	g.emit("call i64 @up_gmap_set(i64 %s, i64 %s, i64 %s)", h, kb, vb)
}

// emitStandaloneLambda compiles a standalone first-class lambda expression into an internal LLVM function
// and returns its function pointer (`ptr`).
func (g *LLVMGenerator) emitStandaloneLambda(lam *ast.LambdaExpr) string {
	info := g.res.Lambdas[lam]
	if info == nil {
		return "null"
	}
	g.lambdaCount++
	fnName := fmt.Sprintf("@up_lambda_%d", g.lambdaCount)

	// Save enclosing function generator state
	savedEntry := g.entryBuf.String()
	savedBody := g.bodyBuf.String()
	savedCurBlock := g.curBlock
	savedTerm := g.terminated
	savedFnScope := g.fnScopeReg
	savedCurScope := g.curScopeID
	savedHasFrame := g.hasFrame
	savedVScope := g.vscope
	savedThis := g.thisReg
	savedLoops := g.loops
	savedTmp := g.tmpCount
	savedLbl := g.lblCount
	savedTCO := g.tcoLoopLabel
	savedFunc := g.curFunc

	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.tmpCount = 0
	g.lblCount = 0
	g.terminated = false
	g.hasFrame = false
	g.vscope = newVarScope(nil)
	g.thisReg = ""
	g.loops = nil
	g.tcoLoopLabel = ""

	synthCF := &types.CheckedFunc{
		MangledName: fmt.Sprintf("lambda_%d", g.lambdaCount),
		SourceName:  "<lambda>",
		ReturnType:  info.ReturnType,
		ExprTypes:   g.res.ExprTypes,
		VarDecls:    g.res.VarDecls,
		VarTypes:    g.res.VarTypes,
		CallInfo:    g.res.CallTargets,
	}
	if savedFunc != nil {
		synthCF.ExprTypes = savedFunc.ExprTypes
		synthCF.VarDecls = savedFunc.VarDecls
		synthCF.VarTypes = savedFunc.VarTypes
		synthCF.CallInfo = savedFunc.CallInfo
	}
	g.curFunc = synthCF

	var paramDecls []string
	for i, name := range info.ParamNames {
		pt := info.ParamTypes[i]
		lt := llvmType(pt)
		argReg := fmt.Sprintf("%%p_%d", i)
		paramDecls = append(paramDecls, fmt.Sprintf("%s %s", lt, argReg))
		alloca := g.nextTmp()
		g.emitEntry("%s = alloca %s", alloca, lt)
		g.emitEntry("store %s %s, ptr %s", lt, argReg, alloca)
		g.vscope.vars[name] = &localVar{allocaReg: alloca, typ: pt}
	}

	g.emitLabel("body")
	sc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", sc)
	g.fnScopeReg = sc
	g.curScopeID = sc
	for _, name := range info.ParamNames {
		g.vscope.vars[name].scopeIDReg = sc
	}

	retTy := llvmType(info.ReturnType)
	if lam.BodyExpr != nil {
		val := g.emitExpr(lam.BodyExpr)
		if info.ReturnType != nil && info.ReturnType.Kind != types.KindNil {
			if info.ReturnType.IsHeapHandle() {
				psc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", psc, sc)
				g.emit("call void @up_promote(i64 %s, i32 %s)", val, psc)
			} else if info.ReturnType.Kind == types.KindString {
				psc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", psc, sc)
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, psc)
			}
			g.emit("call void @up_scope_exit(i32 %s)", sc)
			g.emit("ret %s %s", retTy, val)
		} else {
			g.emit("call void @up_scope_exit(i32 %s)", sc)
			g.emit("ret void")
		}
		g.terminated = true
	} else if lam.BodyBlock != nil {
		stmts := lam.BodyBlock.Stmts
		for i, st := range stmts {
			if g.terminated {
				break
			}
			if i == len(stmts)-1 {
				if es, ok := st.(*ast.ExprStmt); ok && info.ReturnType != nil && info.ReturnType.Kind != types.KindNil {
					val := g.emitExpr(es.Expr)
					if info.ReturnType.IsHeapHandle() {
						psc := g.nextTmp()
						g.emit("%s = call i32 @up_scope_parent(i32 %s)", psc, sc)
						g.emit("call void @up_promote(i64 %s, i32 %s)", val, psc)
					} else if info.ReturnType.Kind == types.KindString {
						psc := g.nextTmp()
						g.emit("%s = call i32 @up_scope_parent(i32 %s)", psc, sc)
						g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, psc)
					}
					g.emit("call void @up_scope_exit(i32 %s)", sc)
					g.emit("ret %s %s", retTy, val)
					g.terminated = true
					continue
				}
			}
			g.emitStmt(st)
		}
		if !g.terminated {
			g.emit("call void @up_scope_exit(i32 %s)", sc)
			if retTy == "void" {
				g.emit("ret void")
			} else {
				g.emit("ret %s %s", retTy, llvmZeroValue(info.ReturnType))
			}
		}
	}

	fmt.Fprintf(&g.taskDefs, "define internal %s %s(%s) {\nentry:\n", retTy, fnName, strings.Join(paramDecls, ", "))
	g.taskDefs.WriteString(g.entryBuf.String())
	g.taskDefs.WriteString("  br label %body\n")
	g.taskDefs.WriteString(g.bodyBuf.String())
	g.taskDefs.WriteString("}\n\n")

	// Restore enclosing function generator state
	g.entryBuf.Reset()
	g.entryBuf.WriteString(savedEntry)
	g.bodyBuf.Reset()
	g.bodyBuf.WriteString(savedBody)
	g.curBlock = savedCurBlock
	g.terminated = savedTerm
	g.fnScopeReg = savedFnScope
	g.curScopeID = savedCurScope
	g.hasFrame = savedHasFrame
	g.vscope = savedVScope
	g.thisReg = savedThis
	g.loops = savedLoops
	g.tmpCount = savedTmp
	g.lblCount = savedLbl
	g.tcoLoopLabel = savedTCO
	g.curFunc = savedFunc

	return fnName
}

// emitInlineLambda evaluates an inline lambda expression (for list & upflow chaining) with full outer scope capture.
func (g *LLVMGenerator) emitInlineLambda(info *types.LambdaCheckInfo, paramVals []string) string {
	prevScope := g.vscope
	g.vscope = newVarScope(prevScope)
	for i, name := range info.ParamNames {
		pt := info.ParamTypes[i]
		lt := llvmType(pt)
		alloca := g.nextTmp()
		g.emitEntry("%s = alloca %s", alloca, lt)
		g.emit("store %s %s, ptr %s", lt, paramVals[i], alloca)
		g.vscope.vars[name] = &localVar{allocaReg: alloca, typ: pt, scopeIDReg: g.curScopeID}
	}

	var result string
	lam := info.Expr
	if lam.BodyExpr != nil {
		result = g.emitExpr(lam.BodyExpr)
	} else if lam.BodyBlock != nil {
		stmts := lam.BodyBlock.Stmts
		for i, st := range stmts {
			if g.terminated {
				break
			}
			if i == len(stmts)-1 {
				if es, ok := st.(*ast.ExprStmt); ok {
					result = g.emitExpr(es.Expr)
					continue
				}
				if rs, ok := st.(*ast.ReturnStmt); ok {
					if rs.Value != nil {
						result = g.emitExpr(rs.Value)
					}
					continue
				}
			}
			g.emitStmt(st)
		}
	}
	g.vscope = prevScope
	return result
}

func (g *LLVMGenerator) emitListElemLoad(listHandle, idxReg string, elem *types.Type, pos token.Pos) string {
	ep := g.nextTmp()
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, listHandle, idxReg, pos.Line, pos.Col)
	if elem.Kind == types.KindBool {
		b8 := g.nextTmp()
		v := g.nextTmp()
		g.emit("%s = load i8, ptr %s", b8, ep)
		g.emit("%s = trunc i8 %s to i1", v, b8)
		return v
	}
	v := g.nextTmp()
	g.emit("%s = load %s, ptr %s", v, llvmStorageType(elem), ep)
	return v
}

func (g *LLVMGenerator) emitListElemStore(listHandle, valReg string, elem *types.Type, pos token.Pos) {
	ep := g.nextTmp()
	g.emit("%s = call ptr @up_list_push_slot(i64 %s, i32 %d, i32 %d)", ep, listHandle, pos.Line, pos.Col)
	if elem.IsHeapHandle() {
		sc := g.nextTmp()
		g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
		g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, sc)
		g.emit("store i64 %s, ptr %s", valReg, ep)
	} else if elem.Kind == types.KindString {
		sc := g.nextTmp()
		g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
		g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, sc)
		g.emit("store ptr %s, ptr %s", valReg, ep)
	} else if elem.Kind == types.KindBool {
		b8 := g.nextTmp()
		g.emit("%s = zext i1 %s to i8", b8, valReg)
		g.emit("store i8 %s, ptr %s", b8, ep)
	} else {
		g.emit("store %s %s, ptr %s", llvmStorageType(elem), valReg, ep)
	}
}

func (g *LLVMGenerator) emitListChainCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	listH := g.emitExpr(fa.Object)
	elem := target.ListElem
	lam := target.Lambda

	nReg := g.nextTmp()
	g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, listH, call.Pos.Line, call.Pos.Col)
	idxAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", idxAlloca)
	g.emit("store i64 0, ptr %s", idxAlloca)

	condLbl := g.nextLabel("chain_cond")
	bodyLbl := g.nextLabel("chain_body")
	endLbl := g.nextLabel("chain_end")

	switch target.BuiltinName {
	case "map":
		outElem := lam.ReturnType
		outH := g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			outH, g.curScopeID, llvmElemSize(outElem), llvmElemKind(outElem), call.Pos.Line, call.Pos.Col)
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		mv := g.emitInlineLambda(lam, []string{ev})
		g.emitListElemStore(outH, mv, outElem, call.Pos)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		return outH

	case "flat_map":
		outElem := lam.ReturnType.BaseListElem()
		outH := g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			outH, g.curScopeID, llvmElemSize(outElem), llvmElemKind(outElem), call.Pos.Line, call.Pos.Col)
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		subH := g.emitInlineLambda(lam, []string{ev})
		g.emit("call i64 @up_list_append_all(i64 %s, i64 %s)", outH, subH)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		return outH

	case "filter":
		outH := g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			outH, g.curScopeID, llvmElemSize(elem), llvmElemKind(elem), call.Pos.Line, call.Pos.Col)
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		keep := g.emitInlineLambda(lam, []string{ev})
		keepLbl := g.nextLabel("flt_keep")
		nextLbl := g.nextLabel("flt_next")
		g.emitCondBr(keep, keepLbl, nextLbl)
		g.emitLabel(keepLbl)
		g.emitListElemStore(outH, ev, elem, call.Pos)
		g.emitBr(nextLbl)
		g.emitLabel(nextLbl)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		return outH

	case "reduce":
		accType := lam.ReturnType
		accLT := llvmType(accType)
		initVal := g.emitExpr(call.Args[0])
		accAlloca := g.nextTmp()
		g.emitEntry("%s = alloca %s", accAlloca, accLT)
		g.emit("store %s %s, ptr %s", accLT, initVal, accAlloca)
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		curAcc := g.nextTmp()
		g.emit("%s = load %s, ptr %s", curAcc, accLT, accAlloca)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		nextAcc := g.emitInlineLambda(lam, []string{curAcc, ev})
		g.emit("store %s %s, ptr %s", accLT, nextAcc, accAlloca)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		finalAcc := g.nextTmp()
		g.emit("%s = load %s, ptr %s", finalAcc, accLT, accAlloca)
		return finalAcc

	case "for_each":
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		g.emitInlineLambda(lam, []string{ev})
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		return "0"

	case "any", "all":
		isAny := target.BuiltinName == "any"
		resAlloca := g.nextTmp()
		g.emitEntry("%s = alloca i1", resAlloca)
		if isAny {
			g.emit("store i1 false, ptr %s", resAlloca)
		} else {
			g.emit("store i1 true, ptr %s", resAlloca)
		}
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		pred := g.emitInlineLambda(lam, []string{ev})
		hitLbl := g.nextLabel("pred_hit")
		contLbl := g.nextLabel("pred_cont")
		if isAny {
			g.emitCondBr(pred, hitLbl, contLbl)
		} else {
			g.emitCondBr(pred, contLbl, hitLbl)
		}
		g.emitLabel(hitLbl)
		if isAny {
			g.emit("store i1 true, ptr %s", resAlloca)
		} else {
			g.emit("store i1 false, ptr %s", resAlloca)
		}
		g.emitBr(endLbl)
		g.emitLabel(contLbl)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		res := g.nextTmp()
		g.emit("%s = load i1, ptr %s", res, resAlloca)
		return res

	case "count_where":
		cntAlloca := g.nextTmp()
		g.emitEntry("%s = alloca i64", cntAlloca)
		g.emit("store i64 0, ptr %s", cntAlloca)
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, ci, elem, call.Pos)
		pred := g.emitInlineLambda(lam, []string{ev})
		inc := g.nextTmp()
		cur := g.nextTmp()
		nxt := g.nextTmp()
		g.emit("%s = zext i1 %s to i64", inc, pred)
		g.emit("%s = load i64, ptr %s", cur, cntAlloca)
		g.emit("%s = add i64 %s, %s", nxt, cur, inc)
		g.emit("store i64 %s, ptr %s", nxt, cntAlloca)
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		res := g.nextTmp()
		g.emit("%s = load i64, ptr %s", res, cntAlloca)
		return res
	}
	return "0"
}

// emitFlowChainCall implements Kotlin-style fluent chaining & structured error propagation on upflow<T>.
func (g *LLVMGenerator) emitFlowChainCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	flowPtr := g.emitExpr(fa.Object)
	inElem := target.ListElem

	switch target.BuiltinName {
	case "is_err":
		res := g.nextTmp()
		g.emit("%s = call i1 @up_flow_is_err(ptr %s)", res, flowPtr)
		return res

	case "error":
		res := g.nextTmp()
		g.emit("%s = call ptr @up_flow_error_str(ptr %s)", res, flowPtr)
		return res

	case "down":
		g.emit("call void @up_task_join_base(ptr %s, i32 %d, i32 %d)", flowPtr, call.Pos.Line, call.Pos.Col)
		g.emit("call void @up_flow_assert_ok(ptr %s, i32 %d, i32 %d)", flowPtr, call.Pos.Line, call.Pos.Col)
		if inElem == nil || inElem.Kind == types.KindNil {
			return "0"
		}
		rp := g.nextTmp()
		bits := g.nextTmp()
		g.emit("%s = getelementptr %%UpFlowBox, ptr %s, i32 0, i32 1", rp, flowPtr)
		g.emit("%s = load i64, ptr %s", bits, rp)
		return g.unpackBits(bits, inElem)

	case "or_else":
		g.emit("call void @up_task_join_group(ptr %s)", flowPtr)
		isErr := g.nextTmp()
		g.emit("%s = call i1 @up_flow_is_err(ptr %s)", isErr, flowPtr)
		okLbl := g.nextLabel("flow_ok")
		errLbl := g.nextLabel("flow_or_else")
		endLbl := g.nextLabel("flow_or_end")
		g.emitCondBr(isErr, errLbl, okLbl)

		lt := llvmType(inElem)
		resAlloca := g.nextTmp()
		if lt != "void" {
			g.emitEntry("%s = alloca %s", resAlloca, lt)
		}
		g.emitLabel(okLbl)
		if lt != "void" {
			rp := g.nextTmp()
			bits := g.nextTmp()
			g.emit("%s = getelementptr %%UpFlowBox, ptr %s, i32 0, i32 1", rp, flowPtr)
			g.emit("%s = load i64, ptr %s", bits, rp)
			v := g.unpackBits(bits, inElem)
			g.emit("store %s %s, ptr %s", lt, v, resAlloca)
		}
		g.emitBr(endLbl)

		g.emitLabel(errLbl)
		defVal := g.emitExpr(call.Args[0])
		if lt != "void" {
			g.emit("store %s %s, ptr %s", lt, defVal, resAlloca)
		}
		g.emitBr(endLbl)

		g.emitLabel(endLbl)
		if lt == "void" {
			return "0"
		}
		out := g.nextTmp()
		g.emit("%s = load %s, ptr %s", out, lt, resAlloca)
		return out

	case "then":
		lam := target.Lambda
		outElem := lam.ReturnType
		g.emit("call void @up_task_join_group(ptr %s)", flowPtr)
		isErr := g.nextTmp()
		g.emit("%s = call i1 @up_flow_is_err(ptr %s)", isErr, flowPtr)
		okLbl := g.nextLabel("then_ok")
		propLbl := g.nextLabel("then_prop_err")
		caughtLbl := g.nextLabel("then_caught")
		runLbl := g.nextLabel("then_run")
		endLbl := g.nextLabel("then_end")

		resBoxAlloca := g.nextTmp()
		g.emitEntry("%s = alloca ptr", resBoxAlloca)
		g.emitCondBr(isErr, propLbl, okLbl)

		// Short-circuit: propagate upstream error directly without executing lambda
		g.emitLabel(propLbl)
		emsg := g.nextTmp()
		errBox := g.nextTmp()
		g.emit("%s = call ptr @up_flow_error_str(ptr %s)", emsg, flowPtr)
		g.emit("%s = call ptr @up_flow_make_err(i32 %s, ptr %s)", errBox, g.curScopeID, emsg)
		g.emit("store ptr %s, ptr %s", errBox, resBoxAlloca)
		g.emitBr(endLbl)

		// Protected execution of stage lambda via _setjmp so fail("...") inside .then is caught cleanly!
		g.emitLabel(okLbl)
		stageScope := g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", stageScope)
		jb := g.nextTmp()
		g.emit("%s = call ptr @up_flow_err_jmp_ptr()", jb)
		g.emit("call void @up_flow_err_set_active(i8 1)")
		jrc := g.nextTmp()
		jfail := g.nextTmp()
		g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
		g.emit("%s = icmp ne i32 %s, 0", jfail, jrc)
		g.emitCondBr(jfail, caughtLbl, runLbl)

		g.emitLabel(runLbl)
		var paramVals []string
		if inElem != nil && inElem.Kind != types.KindNil {
			rp := g.nextTmp()
			bits := g.nextTmp()
			g.emit("%s = getelementptr %%UpFlowBox, ptr %s, i32 0, i32 1", rp, flowPtr)
			g.emit("%s = load i64, ptr %s", bits, rp)
			paramVals = []string{g.unpackBits(bits, inElem)}
		}
		prevSc := g.curScopeID
		g.curScopeID = stageScope
		outVal := g.emitInlineLambda(lam, paramVals)
		g.curScopeID = prevSc
		g.emit("call void @up_flow_err_set_active(i8 0)")
		if outElem != nil && outElem.IsHeapHandle() {
			g.emit("call void @up_promote(i64 %s, i32 %s)", outVal, prevSc)
		} else if outElem != nil && outElem.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", outVal, prevSc)
		}
		g.emit("call void @up_scope_exit(i32 %s)", stageScope)
		outBits := g.packBits(outVal, outElem)
		okBox := g.nextTmp()
		g.emit("%s = call ptr @up_flow_make_ready(i32 %s, i64 %s)", okBox, prevSc, outBits)
		g.emit("store ptr %s, ptr %s", okBox, resBoxAlloca)
		g.emitBr(endLbl)

		g.emitLabel(caughtLbl)
		g.emit("call void @up_scope_exit(i32 %s)", stageScope)
		cmsg := g.nextTmp()
		cbox := g.nextTmp()
		g.emit("%s = call ptr @up_flow_err_take_msg()", cmsg)
		g.emit("%s = call ptr @up_flow_make_err(i32 %s, ptr %s)", cbox, prevSc, cmsg)
		g.emit("call void @free(ptr %s)", cmsg)
		g.emit("store ptr %s, ptr %s", cbox, resBoxAlloca)
		g.emitBr(endLbl)

		g.emitLabel(endLbl)
		finalBox := g.nextTmp()
		g.emit("%s = load ptr, ptr %s", finalBox, resBoxAlloca)
		return finalBox

	case "recover":
		lam := target.Lambda
		g.emit("call void @up_task_join_group(ptr %s)", flowPtr)
		isErr := g.nextTmp()
		g.emit("%s = call i1 @up_flow_is_err(ptr %s)", isErr, flowPtr)
		passLbl := g.nextLabel("rec_pass")
		recLbl := g.nextLabel("rec_run")
		endLbl := g.nextLabel("rec_end")

		resBoxAlloca := g.nextTmp()
		g.emitEntry("%s = alloca ptr", resBoxAlloca)
		g.emitCondBr(isErr, recLbl, passLbl)

		g.emitLabel(passLbl)
		g.emit("store ptr %s, ptr %s", flowPtr, resBoxAlloca)
		g.emitBr(endLbl)

		g.emitLabel(recLbl)
		emsg := g.nextTmp()
		g.emit("%s = call ptr @up_flow_error_str(ptr %s)", emsg, flowPtr)
		recVal := g.emitInlineLambda(lam, []string{emsg})
		recBits := g.packBits(recVal, inElem)
		recBox := g.nextTmp()
		g.emit("%s = call ptr @up_flow_make_ready(i32 %s, i64 %s)", recBox, g.curScopeID, recBits)
		g.emit("store ptr %s, ptr %s", recBox, resBoxAlloca)
		g.emitBr(endLbl)

		g.emitLabel(endLbl)
		finalBox := g.nextTmp()
		g.emit("%s = load ptr, ptr %s", finalBox, resBoxAlloca)
		return finalBox

	case "pipe_to":
		pipePtr := g.emitExpr(call.Args[0])
		g.emit("call void @up_task_join_group(ptr %s)", flowPtr)
		isErr := g.nextTmp()
		g.emit("%s = call i1 @up_flow_is_err(ptr %s)", isErr, flowPtr)
		sendLbl := g.nextLabel("pipe_send")
		skipLbl := g.nextLabel("pipe_skip")
		g.emitCondBr(isErr, skipLbl, sendLbl)
		g.emitLabel(sendLbl)
		rp := g.nextTmp()
		bits := g.nextTmp()
		g.emit("%s = getelementptr %%UpFlowBox, ptr %s, i32 0, i32 1", rp, flowPtr)
		g.emit("%s = load i64, ptr %s", bits, rp)
		g.emit("call ptr @up_chan_send(ptr %s, i64 %s)", pipePtr, bits)
		g.emitBr(skipLbl)
		g.emitLabel(skipLbl)
		return flowPtr
	}
	return "0"
}
