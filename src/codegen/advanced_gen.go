package codegen

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

func (g *LLVMGenerator) emitAssert(s *ast.AssertStmt) {
	cond := g.emitExpr(s.Cond)
	okLbl := g.nextLabel("assert_ok")
	failLbl := g.nextLabel("assert_fail")
	g.emitCondBr(cond, okLbl, failLbl)
	g.emitLabel(failLbl)
	msgReg := "null"
	if s.Message != nil {
		msgReg = g.emitExpr(s.Message)
	}
	g.emit("call void @up_assert_fail(ptr %s, i32 %d, i32 %d)", msgReg, s.Pos.Line, s.Pos.Col)
	g.emit("unreachable")
	g.terminated = true
	g.emitLabel(okLbl)
}

func (g *LLVMGenerator) emitPipeLit(e *ast.PipeLitExpr) string {
	capReg := "8"
	if e.Capacity != nil {
		capReg = g.emitExpr(e.Capacity)
	} else if len(e.InitValues) > 0 {
		capReg = fmt.Sprintf("%d", len(e.InitValues))
	}
	p := g.nextTmp()
	g.emit("%s = call ptr @up_chan_new(i64 %s)", p, capReg)
	for _, iv := range e.InitValues {
		v := g.emitExpr(iv)
		g.emit("call ptr @up_chan_send(ptr %s, i64 %s)", p, v)
	}
	return p
}

func (g *LLVMGenerator) emitSetCtor(call *ast.CallExpr, target *types.CallTarget) string {
	elem := target.ListElem
	h := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_new(i8 %d, i8 0)", h, mapKeyIsStr(elem))
	for _, a := range call.Args {
		v := g.emitExpr(a)
		kb := g.packBits(v, elem)
		g.emit("call i64 @up_gmap_set(i64 %s, i64 %s, i64 1)", h, kb)
	}
	return h
}

func (g *LLVMGenerator) emitSetMethod(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	h := g.emitExpr(fa.Object)
	elem := target.ListElem
	switch target.BuiltinName {
	case "add":
		v := g.emitExpr(call.Args[0])
		kb := g.packBits(v, elem)
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_set(i64 %s, i64 %s, i64 1)", res, h, kb)
		return res
	case "has":
		v := g.emitExpr(call.Args[0])
		kb := g.packBits(v, elem)
		res := g.nextTmp()
		g.emit("%s = call i1 @up_gmap_has(i64 %s, i64 %s)", res, h, kb)
		return res
	case "remove":
		v := g.emitExpr(call.Args[0])
		kb := g.packBits(v, elem)
		res := g.nextTmp()
		g.emit("%s = call i1 @up_gmap_delete(i64 %s, i64 %s)", res, h, kb)
		return res
	case "len":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_len(i64 %s)", res, h)
		return res
	case "to_list":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_keys(i64 %s, i64 %d)", res, h, llvmElemSize(elem))
		return res
	}
	return "0"
}

func (g *LLVMGenerator) emitFlowGroupCtor(call *ast.CallExpr) string {
	fg := g.nextTmp()
	g.emit("%s = call i64 @up_fgroup_new()", fg)
	for _, a := range call.Args {
		fv := g.emitExpr(a)
		g.emit("call i64 @up_fgroup_add(i64 %s, ptr %s)", fg, fv)
	}
	return fg
}

func (g *LLVMGenerator) emitFlowAgg(call *ast.CallExpr, target *types.CallTarget) string {
	if target.BuiltinName == "call_down_all" {
		fps := make([]string, len(call.Args))
		resElems := make([]*types.Type, len(call.Args))
		for i, arg := range call.Args {
			ft := g.exprType(arg)
			fps[i] = g.emitExpr(arg)
			if ft != nil && ft.Kind == types.KindFlow {
				resElems[i] = ft.Elem
			} else {
				resElems[i] = types.TypeNil
			}
		}
		for _, fp := range fps {
			g.emit("call void @up_task_join_base(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		}
		for _, fp := range fps {
			g.emit("call void @up_flow_assert_ok(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		}
		vals := make([]string, len(call.Args))
		for i, fp := range fps {
			if resElems[i] != nil && resElems[i].Kind != types.KindNil {
				vals[i] = g.emitTaskLoadResult(fp, resElems[i])
			}
		}
		if len(resElems) == 1 {
			if vals[0] == "" {
				return "0"
			}
			return vals[0]
		}
		outTup := types.TupleOf(resElems)
		outTy := llvmType(outTup)
		cur := "undef"
		for i, et := range resElems {
			nxt := g.nextTmp()
			v := vals[i]
			if v == "" {
				v = "0"
			}
			g.emit("%s = insertvalue %s %s, %s %s, %d", nxt, outTy, cur, llvmType(et), v, i)
			cur = nxt
		}
		return cur
	}
	fa := call.Callee.(*ast.FieldAccessExpr)
	objType := g.exprType(fa.Object)
	objVal := g.emitExpr(fa.Object)

	switch target.BuiltinName {
	case "tuple_wait_all", "tuple_down_all", "tuple_wait_any":
		tupTy := llvmType(objType)
		if target.BuiltinName == "tuple_wait_any" {
			fg := g.nextTmp()
			g.emit("%s = call i64 @up_fgroup_new()", fg)
			for i := range objType.Params {
				fp := g.nextTmp()
				g.emit("%s = extractvalue %s %s, %d", fp, tupTy, objVal, i)
				g.emit("call i64 @up_fgroup_add(i64 %s, ptr %s)", fg, fp)
			}
			res := g.nextTmp()
			g.emit("%s = call i64 @up_fgroup_wait_any(i64 %s)", res, fg)
			return res
		}
		fps := make([]string, len(objType.Params))
		resElems := make([]*types.Type, len(objType.Params))
		vals := make([]string, len(objType.Params))
		for i, pt := range objType.Params {
			fp := g.nextTmp()
			g.emit("%s = extractvalue %s %s, %d", fp, tupTy, objVal, i)
			fps[i] = fp
			resElems[i] = pt.Elem
			g.emit("call void @up_task_join_base(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		}
		for _, fp := range fps {
			g.emit("call void @up_flow_assert_ok(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		}
		if target.BuiltinName == "tuple_down_all" {
			for i, pt := range objType.Params {
				if pt.Elem != nil && pt.Elem.Kind != types.KindNil {
					vals[i] = g.emitTaskLoadResult(fps[i], pt.Elem)
				}
			}
		}
		if target.BuiltinName == "tuple_wait_all" {
			return "0"
		}
		outTup := types.TupleOf(resElems)
		outTy := llvmType(outTup)
		cur := "undef"
		for i, et := range resElems {
			nxt := g.nextTmp()
			v := vals[i]
			if v == "" {
				v = "0"
			}
			g.emit("%s = insertvalue %s %s, %s %s, %d", nxt, outTy, cur, llvmType(et), v, i)
			cur = nxt
		}
		return cur

	case "list_wait_all", "list_down_all", "list_wait_any", "set_wait_all", "set_down_all", "set_wait_any":
		listH := objVal
		tempKeys := false
		if strings.HasPrefix(target.BuiltinName, "set_") {
			listH = g.nextTmp()
			g.emit("%s = call i64 @up_gmap_keys(i64 %s, i64 8)", listH, objVal)
			tempKeys = true
		}
		nReg := g.nextTmp()
		g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, listH, call.Pos.Line, call.Pos.Col)
		isDown := strings.HasSuffix(target.BuiltinName, "down_all")
		isAny := strings.HasSuffix(target.BuiltinName, "wait_any")

		if isAny {
			fg := g.nextTmp()
			g.emit("%s = call i64 @up_fgroup_new()", fg)
			idxAlloca := g.nextTmp()
			g.emitEntry("%s = alloca i64", idxAlloca)
			g.emit("store i64 0, ptr %s", idxAlloca)
			condLbl := g.nextLabel("fagg_cond")
			bodyLbl := g.nextLabel("fagg_body")
			endLbl := g.nextLabel("fagg_end")
			g.emitBr(condLbl)
			g.emitLabel(condLbl)
			iv := g.nextTmp()
			cmp := g.nextTmp()
			g.emit("%s = load i64, ptr %s", iv, idxAlloca)
			g.emit("%s = icmp slt i64 %s, %s", cmp, iv, nReg)
			g.emitCondBr(cmp, bodyLbl, endLbl)
			g.emitLabel(bodyLbl)
			ep := g.nextTmp()
			fp := g.nextTmp()
			g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, listH, iv, call.Pos.Line, call.Pos.Col)
			g.emit("%s = load ptr, ptr %s", fp, ep)
			g.emit("call i64 @up_fgroup_add(i64 %s, ptr %s)", fg, fp)
			ivn := g.nextTmp()
			g.emit("%s = add i64 %s, 1", ivn, iv)
			g.emit("store i64 %s, ptr %s", ivn, idxAlloca)
			g.emitBr(condLbl)
			g.emitLabel(endLbl)
			if tempKeys {
				g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", listH)
			}
			res := g.nextTmp()
			g.emit("%s = call i64 @up_fgroup_wait_any(i64 %s)", res, fg)
			return res
		}

		var outList string
		if isDown {
			outList = g.nextTmp()
			g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
				outList, g.curScopeID, llvmElemSize(target.ListElem), llvmElemKind(target.ListElem), call.Pos.Line, call.Pos.Col)
		}
		idxAlloca := g.nextTmp()
		g.emitEntry("%s = alloca i64", idxAlloca)
		g.emit("store i64 0, ptr %s", idxAlloca)
		condLbl := g.nextLabel("fagg_cond")
		bodyLbl := g.nextLabel("fagg_body")
		endLbl := g.nextLabel("fagg_end")
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		iv := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", iv, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, iv, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ep := g.nextTmp()
		fp := g.nextTmp()
		g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, listH, iv, call.Pos.Line, call.Pos.Col)
		g.emit("%s = load ptr, ptr %s", fp, ep)
		g.emit("call void @up_task_join_base(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		g.emit("call void @up_flow_assert_ok(ptr %s, i32 %d, i32 %d)", fp, call.Pos.Line, call.Pos.Col)
		if isDown && target.ListElem != nil && target.ListElem.Kind != types.KindNil {
			rv := g.emitTaskLoadResult(fp, target.ListElem)
			g.emitListElemStore(outList, rv, target.ListElem, call.Pos)
		}
		ivn := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ivn, iv)
		g.emit("store i64 %s, ptr %s", ivn, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		if tempKeys {
			g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", listH)
		}
		if isDown {
			return outList
		}
		return "0"
	}
	return "0"
}

func (g *LLVMGenerator) emitAtomicPrimMethod(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	id := fa.Object.(*ast.IdentExpr)
	lv, _ := g.vscope.lookup(id.Name)
	cell := g.nextTmp()
	g.emit("%s = load ptr, ptr %s", cell, lv.allocaReg)

	switch target.BuiltinName {
	case "load", "get":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_load(ptr %s)", r, cell)
		return r
	case "inc":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_inc(ptr %s)", r, cell)
		return r
	case "dec":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_dec(ptr %s)", r, cell)
		return r
	case "swap":
		v := g.emitExpr(call.Args[0])
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_swap(ptr %s, i64 %s)", r, cell, v)
		return r
	case "cas":
		exp := g.emitExpr(call.Args[0])
		des := g.emitExpr(call.Args[1])
		r := g.nextTmp()
		g.emit("%s = call i1 @up_atomic_cas(ptr %s, i64 %s, i64 %s)", r, cell, exp, des)
		return r
	case "add":
		v := g.emitExpr(call.Args[0])
		g.emit("call ptr @up_atomic_add(ptr %s, i64 %s)", cell, v)
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_load(ptr %s)", r, cell)
		return r
	case "sub":
		v := g.emitExpr(call.Args[0])
		g.emit("call ptr @up_atomic_sub(ptr %s, i64 %s)", cell, v)
		r := g.nextTmp()
		g.emit("%s = call i64 @up_atomic_load(ptr %s)", r, cell)
		return r
	case "store":
		v := g.emitExpr(call.Args[0])
		g.emit("call ptr @up_atomic_store(ptr %s, i64 %s)", cell, v)
		return v
	}
	return "0"
}

// emitBitsWrapperLambda compiles a lambda into a standalone LLVM function taking i64 bit-packed args and returning i64 (or void).
func (g *LLVMGenerator) emitBitsWrapperLambda(info *types.LambdaCheckInfo, voidRet bool) string {
	g.lambdaCount++
	fnName := fmt.Sprintf("@up_cb_%d", g.lambdaCount)

	// Save current function generator state
	savedCurFunc := g.curFunc
	savedEntry := g.entryBuf.String()
	savedBody := g.bodyBuf.String()
	savedBlock := g.curBlock
	savedTerm := g.terminated
	savedFnScope := g.fnScopeReg
	savedCurScope := g.curScopeID
	savedHasFrame := g.hasFrame
	savedVScope := g.vscope
	savedLoops := g.loops
	savedWith := g.withFrames
	savedTmp := g.tmpCount
	savedLbl := g.lblCount

	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.curBlock = "entry"
	g.terminated = false
	g.hasFrame = false
	g.loops = nil
	g.withFrames = nil
	g.vscope = newVarScope(nil)
	retTyp := info.ReturnType
	if voidRet {
		retTyp = types.TypeNil
	}
	g.curFunc = &types.CheckedFunc{SourceName: "lambda", ReturnType: retTyp}

	var llvmParams []string
	for i := range info.ParamTypes {
		llvmParams = append(llvmParams, fmt.Sprintf("i64 %%p%d", i))
	}

	sc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", sc)
	g.fnScopeReg = sc
	g.curScopeID = sc

	for i, pName := range info.ParamNames {
		pt := info.ParamTypes[i]
		unpacked := g.unpackBits(fmt.Sprintf("%%p%d", i), pt)
		alloca := g.nextTmp()
		g.emitEntry("%s = alloca %s", alloca, llvmType(pt))
		g.emit("store %s %s, ptr %s", llvmType(pt), unpacked, alloca)
		g.vscope.vars[pName] = &localVar{allocaReg: alloca, typ: pt, scopeIDReg: sc}
	}

	var retVal string
	if info.Expr.BodyExpr != nil {
		retVal = g.emitExpr(info.Expr.BodyExpr)
	} else if info.Expr.BodyBlock != nil {
		g.emitBlockStmts(info.Expr.BodyBlock)
	}

	if !g.terminated {
		if voidRet {
			g.emit("call void @up_scope_exit(i32 %s)", sc)
			g.emit("ret void")
		} else {
			bits := "0"
			if retVal != "" && info.ReturnType != nil && info.ReturnType.Kind != types.KindNil {
				bits = g.packBits(retVal, info.ReturnType)
			}
			g.emit("call void @up_scope_exit(i32 %s)", sc)
			g.emit("ret i64 %s", bits)
		}
	}

	retSig := "i64"
	if voidRet {
		retSig = "void"
	}
	fmt.Fprintf(&g.taskDefs, "define internal %s %s(%s) {\nentry:\n%s%s}\n\n",
		retSig, fnName, strings.Join(llvmParams, ", "), g.entryBuf.String(), g.bodyBuf.String())

	// Restore generator state
	g.curFunc = savedCurFunc
	g.entryBuf.Reset()
	g.entryBuf.WriteString(savedEntry)
	g.bodyBuf.Reset()
	g.bodyBuf.WriteString(savedBody)
	g.curBlock = savedBlock
	g.terminated = savedTerm
	g.fnScopeReg = savedFnScope
	g.curScopeID = savedCurScope
	g.hasFrame = savedHasFrame
	g.vscope = savedVScope
	g.loops = savedLoops
	g.withFrames = savedWith
	g.tmpCount = savedTmp
	g.lblCount = savedLbl

	return fnName
}

func (g *LLVMGenerator) emitWatchMethod(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	id := fa.Object.(*ast.IdentExpr)
	lv, _ := g.vscope.lookup(id.Name)
	wh := g.nextTmp()
	g.emit("%s = load i64, ptr %s", wh, lv.allocaReg)

	switch target.BuiltinName {
	case "subscribe":
		fnSym := g.emitBitsWrapperLambda(target.Lambda, true)
		arity := len(target.Lambda.ParamNames)
		g.emit("call void @up_watch_sub(i64 %s, ptr %s, i8 %d)", wh, fnSym, arity)
		return "0"
	case "unsubscribe_all":
		g.emit("call void @up_watch_clear(i64 %s)", wh)
		return "0"
	case "subscriber_count":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_watch_count(i64 %s)", r, wh)
		return r
	}
	return "0"
}

func (g *LLVMGenerator) emitPoolChainCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	poolH := g.emitExpr(fa.Object)
	listH := g.emitExpr(call.Args[0])
	fnSym := g.emitBitsWrapperLambda(target.Lambda, false)

	outElem := target.Lambda.ReturnType
	outEsz := llvmElemSize(outElem)
	outEk := llvmElemKind(outElem)
	if outElem == nil || outElem.Kind == types.KindNil {
		outEsz = 8
		outEk = 0
	}

	switch target.BuiltinName {
	case "FlowPool.map":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_map_exec(i64 %s, i64 %s, ptr %s, i64 %d, i8 %d, i8 0)", r, poolH, listH, fnSym, outEsz, outEk)
		return r
	case "FlowPool.for_each":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_map_exec(i64 %s, i64 %s, ptr %s, i64 8, i8 0, i8 1)", r, poolH, listH, fnSym)
		g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", r)
		return "0"
	case "ProcessPool.map":
		r := g.nextTmp()
		g.emit("%s = call i64 @up_ppool_map_exec(i64 %s, i64 %s, ptr %s, i64 %d, i8 %d)", r, poolH, listH, fnSym, outEsz, outEk)
		return r
	}
	return "0"
}

func (g *LLVMGenerator) emitArrayBuiltin(call *ast.CallExpr, elem *types.Type) string {
	n := int64(len(call.Args))
	h := g.nextTmp()
	g.emit("%s = call i64 @up_list_new(i32 %s, i64 %d, i64 %d, i8 %d, i32 %d, i32 %d)",
		h, g.curScopeID, n, llvmElemSize(elem), llvmElemKind(elem), call.Pos.Line, call.Pos.Col)
	for i, el := range call.Args {
		val := g.emitExpr(el)
		ep := g.nextTmp()
		g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %d, i32 %d, i32 %d)", ep, h, i, el.NodePos().Line, el.NodePos().Col)
		if elem.IsHeapHandle() {
			if isAliasExpr(el) {
				g.emit("call void @up_mark_shared(i64 %s)", val)
			}
			g.emit("call void @up_promote(i64 %s, i32 %s)", val, g.curScopeID)
			g.emit("store i64 %s, ptr %s", val, ep)
		} else if elem.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, g.curScopeID)
			g.emit("store ptr %s, ptr %s", val, ep)
		} else if elem.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, val)
			g.emit("store i8 %s, ptr %s", b8, ep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
		}
	}
	return h
}

func (g *LLVMGenerator) emitAtomicPrimAssign(lv *localVar, op token.TokenType, val string) {
	cell := g.nextTmp()
	g.emit("%s = load ptr, ptr %s", cell, lv.allocaReg)
	switch op {
	case token.ASSIGN:
		g.emit("call ptr @up_atomic_store(ptr %s, i64 %s)", cell, val)
	case token.ADD_ASSIGN:
		g.emit("call ptr @up_atomic_add(ptr %s, i64 %s)", cell, val)
	case token.SUB_ASSIGN:
		g.emit("call ptr @up_atomic_sub(ptr %s, i64 %s)", cell, val)
	case token.BIT_AND_ASSIGN:
		g.emit("call ptr @up_atomic_and(ptr %s, i64 %s)", cell, val)
	case token.BIT_OR_ASSIGN:
		g.emit("call ptr @up_atomic_or(ptr %s, i64 %s)", cell, val)
	case token.BIT_XOR_ASSIGN:
		g.emit("call ptr @up_atomic_xor(ptr %s, i64 %s)", cell, val)
	}
}
