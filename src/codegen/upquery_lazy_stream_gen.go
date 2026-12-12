package codegen

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

// === 1. SQL-like upquery Expression (`from x in src where ... orderby ... skip ... take ... select ...`) ===

func (g *LLVMGenerator) emitQueryExpr(q *ast.QueryExpr) string {
	srcType := g.exprType(q.Source)
	elemType := srcType.BaseListElem()
	resType := g.exprType(q)
	outElem := resType.BaseListElem()

	srcH := g.emitExpr(q.Source)
	srcLen := g.nextTmp()
	g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", srcLen, srcH, q.Pos.Line, q.Pos.Col)

	sc := g.curScopeID
	if sc == "" {
		sc = g.nextTmp()
		g.emit("%s = call i32 @up_scope_current()", sc)
	}

	var skipReg, takeReg string
	if q.Skip != nil {
		skipReg = g.emitExpr(q.Skip)
	}
	if q.Take != nil {
		takeReg = g.emitExpr(q.Take)
	}

	outH := g.nextTmp()
	g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
		outH, sc, llvmElemSize(outElem), llvmElemKind(outElem), q.Pos.Line, q.Pos.Col)

	// Optional key list when `orderby` is specified
	var keyH string
	var keyType *types.Type
	if q.OrderBy != nil {
		keyType = g.exprType(q.OrderBy)
		keyH = g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			keyH, sc, llvmElemSize(keyType), llvmElemKind(keyType), q.Pos.Line, q.Pos.Col)
	}

	idxAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", idxAlloca)
	g.emit("store i64 0, ptr %s", idxAlloca)

	var seenAlloca, takenAlloca string
	if q.OrderBy == nil && q.Skip != nil {
		seenAlloca = g.nextTmp()
		g.emitEntry("%s = alloca i64", seenAlloca)
		g.emit("store i64 0, ptr %s", seenAlloca)
	}
	if q.OrderBy == nil && q.Take != nil {
		takenAlloca = g.nextTmp()
		g.emitEntry("%s = alloca i64", takenAlloca)
		g.emit("store i64 0, ptr %s", takenAlloca)
	}

	varAlloca := g.nextTmp()
	g.emitEntry("%s = alloca %s", varAlloca, llvmType(elemType))

	condLbl := g.nextLabel("q_cond")
	bodyLbl := g.nextLabel("q_body")
	stepLbl := g.nextLabel("q_step")
	endLbl := g.nextLabel("q_end")

	g.emitBr(condLbl)
	g.emitLabel(condLbl)
	ci := g.nextTmp()
	cmp := g.nextTmp()
	g.emit("%s = load i64, ptr %s", ci, idxAlloca)
	g.emit("%s = icmp slt i64 %s, %s", cmp, ci, srcLen)
	g.emitCondBr(cmp, bodyLbl, endLbl)

	g.emitLabel(bodyLbl)
	ep := g.nextTmp()
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, srcH, ci, q.Pos.Line, q.Pos.Col)
	var elemVal string
	if elemType.UnwrapFreeze().Kind == types.KindBool {
		b8 := g.nextTmp()
		elemVal = g.nextTmp()
		g.emit("%s = load i8, ptr %s", b8, ep)
		g.emit("%s = trunc i8 %s to i1", elemVal, b8)
	} else {
		elemVal = g.nextTmp()
		g.emit("%s = load %s, ptr %s", elemVal, llvmStorageType(elemType), ep)
	}
	g.emit("store %s %s, ptr %s", llvmType(elemType), elemVal, varAlloca)

	prevV := g.vscope
	g.vscope = newVarScope(prevV)
	g.vscope.vars[q.VarName] = &localVar{allocaReg: varAlloca, typ: elemType, scopeIDReg: sc}

	// Fused `where` filters
	for wi, w := range q.Wheres {
		wv := g.emitExpr(w)
		passLbl := g.nextLabel(fmt.Sprintf("q_wpass_%d", wi))
		g.emitCondBr(wv, passLbl, stepLbl)
		g.emitLabel(passLbl)
	}

	// Inline skip / take when no orderby is present (enables early-exit!)
	if q.OrderBy == nil && seenAlloca != "" {
		sn := g.nextTmp()
		nsn := g.nextTmp()
		doSkip := g.nextTmp()
		afterSkip := g.nextLabel("q_after_skip")
		g.emit("%s = load i64, ptr %s", sn, seenAlloca)
		g.emit("%s = add i64 %s, 1", nsn, sn)
		g.emit("store i64 %s, ptr %s", nsn, seenAlloca)
		g.emit("%s = icmp slt i64 %s, %s", doSkip, sn, skipReg)
		g.emitCondBr(doSkip, stepLbl, afterSkip)
		g.emitLabel(afterSkip)
	}
	if q.OrderBy == nil && takenAlloca != "" {
		tk := g.nextTmp()
		doneTake := g.nextTmp()
		afterTake := g.nextLabel("q_after_take")
		g.emit("%s = load i64, ptr %s", tk, takenAlloca)
		g.emit("%s = icmp sge i64 %s, %s", doneTake, tk, takeReg)
		g.emitCondBr(doneTake, endLbl, afterTake)
		g.emitLabel(afterTake)
		ntk := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ntk, tk)
		g.emit("store i64 %s, ptr %s", ntk, takenAlloca)
	}

	// Project `select` (and `orderby` key if present)
	projVal := g.emitExpr(q.Select)
	g.emitListElemStore(outH, projVal, outElem, q.Pos)
	if q.OrderBy != nil {
		kv := g.emitExpr(q.OrderBy)
		g.emitListElemStore(keyH, kv, keyType, q.Pos)
	}
	g.vscope = prevV
	g.emitBr(stepLbl)

	g.emitLabel(stepLbl)
	ci2 := g.nextTmp()
	ni := g.nextTmp()
	g.emit("%s = load i64, ptr %s", ci2, idxAlloca)
	g.emit("%s = add i64 %s, 1", ni, ci2)
	g.emit("store i64 %s, ptr %s", ni, idxAlloca)
	g.emitBr(condLbl)

	g.emitLabel(endLbl)

	// If `orderby` was specified: sort (keyH, outH) in-place, then apply skip/take slice if requested
	if q.OrderBy != nil {
		g.emitPairSort(keyH, keyType, outH, outElem, q.OrderDesc, q.Pos)
		g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", keyH)
		if skipReg != "" || takeReg != "" {
			nReg := g.nextTmp()
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, outH, q.Pos.Line, q.Pos.Col)
			st := "0"
			if skipReg != "" {
				st = skipReg
			}
			en := nReg
			if takeReg != "" {
				sum := g.nextTmp()
				g.emit("%s = add i64 %s, %s", sum, st, takeReg)
				gt := g.nextTmp()
				cl := g.nextTmp()
				g.emit("%s = icmp sgt i64 %s, %s", gt, sum, nReg)
				g.emit("%s = select i1 %s, i64 %s, i64 %s", cl, gt, nReg, sum)
				en = cl
			}
			sliced := g.nextTmp()
			g.emit("%s = call i64 @up_list_slice(i64 %s, i64 %s, i64 %s, i32 %d, i32 %d)", sliced, outH, st, en, q.Pos.Line, q.Pos.Col)
			g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", outH)
			return sliced
		}
	}
	return outH
}

// emitPairSort sorts `outH` in-place according to parallel keys in `keyH` using stable insertion sort.
func (g *LLVMGenerator) emitPairSort(keyH string, keyType *types.Type, outH string, outElem *types.Type, desc bool, pos token.Pos) {
	nReg := g.nextTmp()
	g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, keyH, pos.Line, pos.Col)
	iA := g.nextTmp()
	jA := g.nextTmp()
	g.emitEntry("%s = alloca i64", iA)
	g.emitEntry("%s = alloca i64", jA)
	g.emit("store i64 1, ptr %s", iA)

	outerCond := g.nextLabel("qsort_oc")
	outerBody := g.nextLabel("qsort_ob")
	innerCond := g.nextLabel("qsort_ic")
	innerCmp := g.nextLabel("qsort_icmp")
	innerSwap := g.nextLabel("qsort_sw")
	outerStep := g.nextLabel("qsort_os")
	doneLbl := g.nextLabel("qsort_done")

	g.emitBr(outerCond)
	g.emitLabel(outerCond)
	iv := g.nextTmp()
	oc := g.nextTmp()
	g.emit("%s = load i64, ptr %s", iv, iA)
	g.emit("%s = icmp slt i64 %s, %s", oc, iv, nReg)
	g.emitCondBr(oc, outerBody, doneLbl)

	g.emitLabel(outerBody)
	g.emit("store i64 %s, ptr %s", iv, jA)
	g.emitBr(innerCond)

	g.emitLabel(innerCond)
	jv := g.nextTmp()
	jgt := g.nextTmp()
	g.emit("%s = load i64, ptr %s", jv, jA)
	g.emit("%s = icmp sgt i64 %s, 0", jgt, jv)
	g.emitCondBr(jgt, innerCmp, outerStep)

	g.emitLabel(innerCmp)
	jm1 := g.nextTmp()
	g.emit("%s = sub i64 %s, 1", jm1, jv)
	kp1 := g.nextTmp()
	kp2 := g.nextTmp()
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", kp1, keyH, jm1, pos.Line, pos.Col)
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", kp2, keyH, jv, pos.Line, pos.Col)
	ktSt := llvmStorageType(keyType)
	k1 := g.nextTmp()
	k2 := g.nextTmp()
	g.emit("%s = load %s, ptr %s", k1, ktSt, kp1)
	g.emit("%s = load %s, ptr %s", k2, ktSt, kp2)
	cmpOp := token.GT
	if desc {
		cmpOp = token.LT
	}
	shouldSwap := g.emitBinaryOpValue(pos, cmpOp, keyType, keyType, k1, k2)
	g.emitCondBr(shouldSwap, innerSwap, outerStep)

	g.emitLabel(innerSwap)
	// Swap keys
	g.emit("store %s %s, ptr %s", ktSt, k2, kp1)
	g.emit("store %s %s, ptr %s", ktSt, k1, kp2)
	// Swap values
	vp1 := g.nextTmp()
	vp2 := g.nextTmp()
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", vp1, outH, jm1, pos.Line, pos.Col)
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", vp2, outH, jv, pos.Line, pos.Col)
	vtSt := llvmStorageType(outElem)
	v1 := g.nextTmp()
	v2 := g.nextTmp()
	g.emit("%s = load %s, ptr %s", v1, vtSt, vp1)
	g.emit("%s = load %s, ptr %s", v2, vtSt, vp2)
	g.emit("store %s %s, ptr %s", vtSt, v2, vp1)
	g.emit("store %s %s, ptr %s", vtSt, v1, vp2)
	g.emit("store i64 %s, ptr %s", jm1, jA)
	g.emitBr(innerCond)

	g.emitLabel(outerStep)
	iv2 := g.nextTmp()
	niv := g.nextTmp()
	g.emit("%s = load i64, ptr %s", iv2, iA)
	g.emit("%s = add i64 %s, 1", niv, iv2)
	g.emit("store i64 %s, ptr %s", niv, iA)
	g.emitBr(outerCond)

	g.emitLabel(doneLbl)
}

// === 2. Fused Zero-Allocation Lazy & Parallel Collection Pipelines ===

type lazyStage struct {
	kind   string // "filter", "map", "skip", "take", "parallel"
	call   *ast.CallExpr
	target *types.CallTarget
}

func (g *LLVMGenerator) unwindLazyPipeline(expr ast.Expr) (ast.Expr, []lazyStage) {
	var rev []lazyStage
	cur := expr
	for {
		call, ok := cur.(*ast.CallExpr)
		if !ok {
			break
		}
		ct := g.callTarget(call)
		if ct == nil || ct.Kind != types.CallLazyStage {
			break
		}
		fa := call.Callee.(*ast.FieldAccessExpr)
		if ct.BuiltinName == "lazy" {
			// Reached root `srcList.lazy()`
			stages := make([]lazyStage, len(rev))
			for i := range rev {
				stages[i] = rev[len(rev)-1-i]
			}
			return fa.Object, stages
		}
		rev = append(rev, lazyStage{kind: ct.BuiltinName, call: call, target: ct})
		cur = fa.Object
	}
	return cur, nil
}

func (g *LLVMGenerator) emitLazyTerminal(call *ast.CallExpr, termTarget *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	rootExpr, stages := g.unwindLazyPipeline(fa.Object)
	srcType := g.exprType(rootExpr)
	curElemType := srcType.BaseListElem()
	termElem := termTarget.ListElem
	termKind := termTarget.BuiltinName

	// Check if `.parallel(workers)` is requested on a map-only pipeline (uses FlowPool!)
	var parWorkersExpr ast.Expr
	hasFilterSkipTake := false
	mapStageIdx := -1
	mapCount := 0
	for i, st := range stages {
		switch st.kind {
		case "parallel":
			parWorkersExpr = st.call.Args[0]
		case "map":
			mapStageIdx = i
			mapCount++
		default:
			hasFilterSkipTake = true
		}
	}

	// Fast parallel FlowPool execution when `.parallel(workers)` + single `.map` -> `.to_list()`!
	if parWorkersExpr != nil && !hasFilterSkipTake && mapCount == 1 && termKind == "to_list" {
		wReg := g.emitExpr(parWorkersExpr)
		srcH := g.emitExpr(rootExpr)
		poolH := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_new(i64 %s)", poolH, wReg)
		mStage := stages[mapStageIdx]
		fnSym := g.emitBitsWrapperLambda(mStage.target.Lambda, false)
		outEsz := llvmElemSize(termElem)
		outEk := llvmElemKind(termElem)
		resH := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_map_exec(i64 %s, i64 %s, ptr %s, i64 %d, i8 %d, i8 0)", resH, poolH, srcH, fnSym, outEsz, outEk)
		g.emit("call void @up_tpool_close(i64 %s)", poolH)
		g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", poolH)
		return resH
	}

	// Parallel FlowPool acceleration for `.parallel(workers).filter(...).map(...).to_list()`:
	// First run fused filter into a compact buffer (or if map is after filter), then parallel-map via FlowPool!
	if parWorkersExpr != nil && mapCount == 1 && termKind == "to_list" && mapStageIdx == len(stages)-1 {
		// Pre-stages (filter/skip/take) -> filtered list, then FlowPool parallel map!
		preStages := stages[:mapStageIdx]
		wReg := g.emitExpr(parWorkersExpr)
		midH := g.emitFusedLazyLoop(rootExpr, curElemType, preStages, "to_list", stages[mapStageIdx].target.ListElem, nil, nil, call.Pos)
		poolH := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_new(i64 %s)", poolH, wReg)
		fnSym := g.emitBitsWrapperLambda(stages[mapStageIdx].target.Lambda, false)
		resH := g.nextTmp()
		g.emit("%s = call i64 @up_tpool_map_exec(i64 %s, i64 %s, ptr %s, i64 %d, i8 %d, i8 0)",
			resH, poolH, midH, fnSym, llvmElemSize(termElem), llvmElemKind(termElem))
		g.emit("call void @up_tpool_close(i64 %s)", poolH)
		g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", poolH)
		g.emit("call void @up_down_handle(i64 %s, i32 0, i32 0)", midH)
		return resH
	}

	var initExpr ast.Expr
	if termKind == "reduce" {
		initExpr = call.Args[0]
	}
	return g.emitFusedLazyLoop(rootExpr, curElemType, stages, termKind, termElem, termTarget.Lambda, initExpr, call.Pos)
}

func (g *LLVMGenerator) emitFusedLazyLoop(
	rootExpr ast.Expr,
	startElem *types.Type,
	stages []lazyStage,
	termKind string,
	termElem *types.Type,
	termLam *types.LambdaCheckInfo,
	reduceInitExpr ast.Expr,
	pos token.Pos,
) string {
	srcH := g.emitExpr(rootExpr)
	srcLen := g.nextTmp()
	g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", srcLen, srcH, pos.Line, pos.Col)

	sc := g.curScopeID
	if sc == "" {
		sc = g.nextTmp()
		g.emit("%s = call i32 @up_scope_current()", sc)
	}

	// Evaluate skip/take bounds before loop and allocate per-stage counters
	skipLimits := make([]string, len(stages))
	skipCounters := make([]string, len(stages))
	takeLimits := make([]string, len(stages))
	takeCounters := make([]string, len(stages))
	for i, st := range stages {
		if st.kind == "skip" {
			skipLimits[i] = g.emitExpr(st.call.Args[0])
			a := g.nextTmp()
			g.emitEntry("%s = alloca i64", a)
			g.emit("store i64 0, ptr %s", a)
			skipCounters[i] = a
		} else if st.kind == "take" {
			takeLimits[i] = g.emitExpr(st.call.Args[0])
			a := g.nextTmp()
			g.emitEntry("%s = alloca i64", a)
			g.emit("store i64 0, ptr %s", a)
			takeCounters[i] = a
		}
	}

	// Terminal accumulator setup
	var outH, accAlloca string
	var accType *types.Type
	switch termKind {
	case "to_list":
		outH = g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			outH, sc, llvmElemSize(termElem), llvmElemKind(termElem), pos.Line, pos.Col)
	case "sum":
		accType = termElem
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca %s", accAlloca, llvmType(accType))
		g.emit("store %s %s, ptr %s", llvmType(accType), llvmZeroValue(accType), accAlloca)
	case "count":
		accType = types.TypeInt
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca i64", accAlloca)
		g.emit("store i64 0, ptr %s", accAlloca)
	case "first":
		accType = termElem
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca %s", accAlloca, llvmType(accType))
		g.emit("store %s %s, ptr %s", llvmType(accType), llvmZeroValue(accType), accAlloca)
	case "any":
		accType = types.TypeBool
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca i1", accAlloca)
		g.emit("store i1 false, ptr %s", accAlloca)
	case "all":
		accType = types.TypeBool
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca i1", accAlloca)
		g.emit("store i1 true, ptr %s", accAlloca)
	case "reduce":
		accType = g.exprType(reduceInitExpr)
		initV := g.emitExpr(reduceInitExpr)
		accAlloca = g.nextTmp()
		g.emitEntry("%s = alloca %s", accAlloca, llvmType(accType))
		g.emit("store %s %s, ptr %s", llvmType(accType), initV, accAlloca)
	}

	idxAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", idxAlloca)
	g.emit("store i64 0, ptr %s", idxAlloca)

	condLbl := g.nextLabel("lz_cond")
	bodyLbl := g.nextLabel("lz_body")
	stepLbl := g.nextLabel("lz_step")
	endLbl := g.nextLabel("lz_end")

	g.emitBr(condLbl)
	g.emitLabel(condLbl)
	ci := g.nextTmp()
	cmp := g.nextTmp()
	g.emit("%s = load i64, ptr %s", ci, idxAlloca)
	g.emit("%s = icmp slt i64 %s, %s", cmp, ci, srcLen)
	g.emitCondBr(cmp, bodyLbl, endLbl)

	g.emitLabel(bodyLbl)
	ep := g.nextTmp()
	g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, srcH, ci, pos.Line, pos.Col)
	var curVal string
	if startElem.UnwrapFreeze().Kind == types.KindBool {
		b8 := g.nextTmp()
		curVal = g.nextTmp()
		g.emit("%s = load i8, ptr %s", b8, ep)
		g.emit("%s = trunc i8 %s to i1", curVal, b8)
	} else {
		curVal = g.nextTmp()
		g.emit("%s = load %s, ptr %s", curVal, llvmStorageType(startElem), ep)
	}
	curTyp := startElem

	// Fused inline stage pipeline (ZERO intermediate lists!)
	for i, st := range stages {
		switch st.kind {
		case "parallel":
			// Handled at outer level or fused seamlessly
		case "filter":
			pred := g.emitInlineLambda(st.target.Lambda, []string{curVal})
			passLbl := g.nextLabel(fmt.Sprintf("lz_f%d", i))
			g.emitCondBr(pred, passLbl, stepLbl)
			g.emitLabel(passLbl)
		case "map":
			curVal = g.emitInlineLambda(st.target.Lambda, []string{curVal})
			curTyp = st.target.Lambda.ReturnType
		case "skip":
			sn := g.nextTmp()
			nsn := g.nextTmp()
			doSkip := g.nextTmp()
			passLbl := g.nextLabel(fmt.Sprintf("lz_s%d", i))
			g.emit("%s = load i64, ptr %s", sn, skipCounters[i])
			g.emit("%s = add i64 %s, 1", nsn, sn)
			g.emit("store i64 %s, ptr %s", nsn, skipCounters[i])
			g.emit("%s = icmp slt i64 %s, %s", doSkip, sn, skipLimits[i])
			g.emitCondBr(doSkip, stepLbl, passLbl)
			g.emitLabel(passLbl)
		case "take":
			tk := g.nextTmp()
			doneTk := g.nextTmp()
			passLbl := g.nextLabel(fmt.Sprintf("lz_t%d", i))
			g.emit("%s = load i64, ptr %s", tk, takeCounters[i])
			g.emit("%s = icmp sge i64 %s, %s", doneTk, tk, takeLimits[i])
			g.emitCondBr(doneTk, endLbl, passLbl)
			g.emitLabel(passLbl)
			ntk := g.nextTmp()
			g.emit("%s = add i64 %s, 1", ntk, tk)
			g.emit("store i64 %s, ptr %s", ntk, takeCounters[i])
		}
	}

	// Terminal consumer
	switch termKind {
	case "to_list":
		g.emitListElemStore(outH, curVal, termElem, pos)
		g.emitBr(stepLbl)
	case "sum":
		oldV := g.nextTmp()
		g.emit("%s = load %s, ptr %s", oldV, llvmType(accType), accAlloca)
		sumV := g.emitBinaryOpValue(pos, token.ADD, accType, curTyp, oldV, curVal)
		g.emit("store %s %s, ptr %s", llvmType(accType), sumV, accAlloca)
		g.emitBr(stepLbl)
	case "count":
		oldC := g.nextTmp()
		newC := g.nextTmp()
		g.emit("%s = load i64, ptr %s", oldC, accAlloca)
		g.emit("%s = add i64 %s, 1", newC, oldC)
		g.emit("store i64 %s, ptr %s", newC, accAlloca)
		g.emitBr(stepLbl)
	case "first":
		g.emit("store %s %s, ptr %s", llvmType(accType), curVal, accAlloca)
		g.emitBr(endLbl) // immediate short-circuit!
	case "for_each":
		g.emitInlineLambda(termLam, []string{curVal})
		g.emitBr(stepLbl)
	case "any":
		hit := g.emitInlineLambda(termLam, []string{curVal})
		hitLbl := g.nextLabel("lz_any_hit")
		g.emitCondBr(hit, hitLbl, stepLbl)
		g.emitLabel(hitLbl)
		g.emit("store i1 true, ptr %s", accAlloca)
		g.emitBr(endLbl)
	case "all":
		ok := g.emitInlineLambda(termLam, []string{curVal})
		missLbl := g.nextLabel("lz_all_miss")
		g.emitCondBr(ok, stepLbl, missLbl)
		g.emitLabel(missLbl)
		g.emit("store i1 false, ptr %s", accAlloca)
		g.emitBr(endLbl)
	case "reduce":
		oldA := g.nextTmp()
		g.emit("%s = load %s, ptr %s", oldA, llvmType(accType), accAlloca)
		newA := g.emitInlineLambda(termLam, []string{oldA, curVal})
		g.emit("store %s %s, ptr %s", llvmType(accType), newA, accAlloca)
		g.emitBr(stepLbl)
	}

	g.emitLabel(stepLbl)
	ci2 := g.nextTmp()
	ni := g.nextTmp()
	g.emit("%s = load i64, ptr %s", ci2, idxAlloca)
	g.emit("%s = add i64 %s, 1", ni, ci2)
	g.emit("store i64 %s, ptr %s", ni, idxAlloca)
	g.emitBr(condLbl)

	g.emitLabel(endLbl)
	if termKind == "to_list" {
		return outH
	}
	if termKind == "for_each" {
		return "0"
	}
	res := g.nextTmp()
	g.emit("%s = load %s, ptr %s", res, llvmType(accType), accAlloca)
	return res
}

// === 3. Fused Zero-GC Reactive Stream Pipelines (`watch.stream().filter(...).map(...).subscribe(...)`) ===

func (g *LLVMGenerator) emitStreamSubscribe(call *ast.CallExpr, subTarget *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	var rev []lazyStage
	cur := fa.Object
	var watchIdent *ast.IdentExpr
	var watchElem *types.Type
	for {
		c, ok := cur.(*ast.CallExpr)
		if !ok {
			break
		}
		ct := g.callTarget(c)
		if ct == nil || ct.Kind != types.CallStreamStage {
			break
		}
		cfa := c.Callee.(*ast.FieldAccessExpr)
		if ct.BuiltinName == "stream" {
			watchIdent, _ = cfa.Object.(*ast.IdentExpr)
			watchElem = ct.ListElem
			break
		}
		rev = append(rev, lazyStage{kind: ct.BuiltinName, call: c, target: ct})
		cur = cfa.Object
	}
	if watchIdent == nil {
		return "0"
	}
	stages := make([]lazyStage, len(rev))
	for i := range rev {
		stages[i] = rev[len(rev)-1-i]
	}

	// Compile the entire reactive filter+map+subscribe chain into ONE native callback function!
	g.lambdaCount++
	fnName := fmt.Sprintf("@up_stream_cb_%d", g.lambdaCount)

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
	savedOut := g.outFrames
	savedTmp := g.tmpCount
	savedLbl := g.lblCount

	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.curBlock = "body"
	g.terminated = false
	g.hasFrame = false
	g.loops = nil
	g.withFrames = nil
	g.outFrames = nil
	g.vscope = newVarScope(nil)
	g.curFunc = &types.CheckedFunc{SourceName: "stream_cb", ReturnType: types.TypeNil}

	g.emitLabel("body")
	sc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", sc)
	g.fnScopeReg = sc
	g.curScopeID = sc

	exitLbl := g.nextLabel("stream_exit")
	curVal := g.unpackBits("%raw_bits", watchElem)
	for i, st := range stages {
		switch st.kind {
		case "filter":
			pred := g.emitInlineLambda(st.target.Lambda, []string{curVal})
			passLbl := g.nextLabel(fmt.Sprintf("stream_f%d", i))
			g.emitCondBr(pred, passLbl, exitLbl)
			g.emitLabel(passLbl)
		case "map":
			curVal = g.emitInlineLambda(st.target.Lambda, []string{curVal})
		}
	}
	g.emitInlineLambda(subTarget.Lambda, []string{curVal})
	if !g.terminated {
		g.emitBr(exitLbl)
	}
	g.emitLabel(exitLbl)
	g.emit("call void @up_scope_exit(i32 %s)", sc)
	g.emit("ret void")

	fmt.Fprintf(&g.funcs, "define internal void %s(i64 %%raw_bits) {\nentry:\n", fnName)
	g.funcs.WriteString(g.entryBuf.String())
	g.funcs.WriteString("  br label %body\n")
	g.funcs.WriteString(g.bodyBuf.String())
	g.funcs.WriteString("}\n\n")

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
	g.outFrames = savedOut
	g.tmpCount = savedTmp
	g.lblCount = savedLbl

	// Subscribe the fused native callback to the watch variable!
	lv, _ := g.vscope.lookup(watchIdent.Name)
	wh := g.nextTmp()
	g.emit("%s = load i64, ptr %s", wh, lv.allocaReg)
	g.emit("call void @up_watch_sub(i64 %s, ptr %s, i8 1)", wh, fnName)
	return "0"
}
