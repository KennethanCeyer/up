package codegen

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

// outBlockFrame tracks registered `out { ... }` / `out expr` statements in a lexical block.
type outBlockFrame struct {
	outs      []*ast.OutStmt
	regAlloca string // entry-block i32 counter of how many `out` statements have executed
	loopDepth int
	pos       token.Pos
}

func collectDirectOuts(blk *ast.BlockStmt) []*ast.OutStmt {
	if blk == nil {
		return nil
	}
	var outs []*ast.OutStmt
	for _, st := range blk.Stmts {
		if o, ok := st.(*ast.OutStmt); ok {
			outs = append(outs, o)
		}
	}
	return outs
}

// emitBlockStmtsWithOut emits statements in `blk`, wrapping the block in an
// exception-resilient LIFO `out` cleanup guard whenever the block contains `out` statements.
func (g *LLVMGenerator) emitBlockStmtsWithOut(blk *ast.BlockStmt) {
	if blk == nil {
		return
	}
	outs := collectDirectOuts(blk)
	prevStmts := g.curBlockStmts
	prevIdx := g.curStmtIdx
	g.curBlockStmts = blk.Stmts
	defer func() {
		g.curBlockStmts = prevStmts
		g.curStmtIdx = prevIdx
	}()
	if len(outs) == 0 {
		for i, stmt := range blk.Stmts {
			if g.terminated {
				break
			}
			g.curStmtIdx = i
			g.emitStmt(stmt)
		}
		return
	}

	regAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i32", regAlloca)
	g.emit("store i32 0, ptr %s", regAlloca)

	frame := outBlockFrame{
		outs:      outs,
		regAlloca: regAlloca,
		loopDepth: len(g.loops),
		pos:       blk.Pos,
	}
	g.outFrames = append(g.outFrames, frame)

	jb := g.nextTmp()
	g.emit("%s = call ptr @up_try_push()", jb)
	jrc := g.nextTmp()
	isCaught := g.nextTmp()
	g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
	g.emit("%s = icmp ne i32 %s, 0", isCaught, jrc)

	bodyLbl := g.nextLabel("out_body")
	unwindLbl := g.nextLabel("out_unwind")
	endLbl := g.nextLabel("out_end")
	g.emitCondBr(isCaught, unwindLbl, bodyLbl)

	g.emitLabel(bodyLbl)
	outIdx := 0
	for _, stmt := range blk.Stmts {
		if g.terminated {
			break
		}
		if _, isOut := stmt.(*ast.OutStmt); isOut {
			outIdx++
			g.emit("store i32 %d, ptr %s", outIdx, regAlloca)
			continue
		}
		g.emitStmt(stmt)
	}
	bodyTerm := g.terminated
	if !bodyTerm {
		g.emit("call void @up_try_pop()")
		g.emitOutFrameRun(frame, false)
		g.emitBr(endLbl)
	}

	g.emitLabel(unwindLbl)
	g.emitOutFrameRun(frame, true)
	// Always rethrow the saved primary exception (or cleanup exception)
	g.emit("call void @up_exc_rethrow(i32 %d, i32 %d)", blk.Pos.Line, blk.Pos.Col)
	g.emit("unreachable")
	g.terminated = true

	g.outFrames = g.outFrames[:len(g.outFrames)-1]

	if !bodyTerm {
		g.emitLabel(endLbl)
	} else {
		g.terminated = true
	}
}

// emitOutFrameRun executes every registered `out` in `frame` in strict LIFO order.
// Each individual `out` runs inside its own isolated exception trap so if one cleanup
// fails/throws while closing, every remaining outer `out` cleanup STILL executes!
func (g *LLVMGenerator) emitOutFrameRun(frame outBlockFrame, primaryExcActive bool) {
	savedCode := g.nextTmp()
	savedMsg := g.nextTmp()
	hasErrAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", savedCode)
	g.emitEntry("%s = alloca ptr", savedMsg)
	g.emitEntry("%s = alloca i1", hasErrAlloca)
	g.emit("store i64 0, ptr %s", savedCode)
	g.emit("store ptr null, ptr %s", savedMsg)
	if primaryExcActive {
		g.emit("call void @up_exc_save(ptr %s, ptr %s)", savedCode, savedMsg)
		g.emit("store i1 true, ptr %s", hasErrAlloca)
	} else {
		g.emit("store i1 false, ptr %s", hasErrAlloca)
	}

	for k := len(frame.outs); k >= 1; k-- {
		o := frame.outs[k-1]
		regVal := g.nextTmp()
		shouldRun := g.nextTmp()
		runLbl := g.nextLabel(fmt.Sprintf("out_run_%d", k))
		skipLbl := g.nextLabel(fmt.Sprintf("out_next_%d", k))
		g.emit("%s = load i32, ptr %s", regVal, frame.regAlloca)
		g.emit("%s = icmp sge i32 %s, %d", shouldRun, regVal, k)
		g.emitCondBr(shouldRun, runLbl, skipLbl)

		g.emitLabel(runLbl)
		jb := g.nextTmp()
		g.emit("%s = call ptr @up_try_push()", jb)
		jrc := g.nextTmp()
		threw := g.nextTmp()
		g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
		g.emit("%s = icmp ne i32 %s, 0", threw, jrc)

		execLbl := g.nextLabel(fmt.Sprintf("out_exec_%d", k))
		failLbl := g.nextLabel(fmt.Sprintf("out_fail_%d", k))
		g.emitCondBr(threw, failLbl, execLbl)

		g.emitLabel(execLbl)
		if o.Body != nil {
			g.emitScopedBlock(o.Body)
		} else if o.Expr != nil {
			g.emitExpr(o.Expr)
		}
		if !g.terminated {
			g.emit("call void @up_try_pop()")
			g.emitBr(skipLbl)
		}

		g.emitLabel(failLbl)
		// Cleanup #k threw! Preserve primary error if already present; otherwise save this cleanup's error and CONTINUE to k-1!
		alreadyErr := g.nextTmp()
		g.emit("%s = load i1, ptr %s", alreadyErr, hasErrAlloca)
		keepPrevLbl := g.nextLabel(fmt.Sprintf("out_keep_%d", k))
		saveNewLbl := g.nextLabel(fmt.Sprintf("out_snew_%d", k))
		g.emitCondBr(alreadyErr, keepPrevLbl, saveNewLbl)

		g.emitLabel(keepPrevLbl)
		g.emit("call void @up_exc_clear()")
		g.emitBr(skipLbl)

		g.emitLabel(saveNewLbl)
		g.emit("call void @up_exc_save(ptr %s, ptr %s)", savedCode, savedMsg)
		g.emit("store i1 true, ptr %s", hasErrAlloca)
		g.emitBr(skipLbl)

		g.emitLabel(skipLbl)
	}

	// Restore any captured exception (primary or cleanup)
	sc := g.nextTmp()
	sm := g.nextTmp()
	g.emit("%s = load i64, ptr %s", sc, savedCode)
	g.emit("%s = load ptr, ptr %s", sm, savedMsg)
	g.emit("call void @up_exc_restore(i64 %s, ptr %s)", sc, sm)

	if !primaryExcActive {
		// If a cleanup threw on normal/return/break exit, rethrow it now that ALL cleanups finished!
		hadErr := g.nextTmp()
		rethrowLbl := g.nextLabel("out_cleanup_rethrow")
		okLbl := g.nextLabel("out_cleanup_ok")
		g.emit("%s = load i1, ptr %s", hadErr, hasErrAlloca)
		g.emitCondBr(hadErr, rethrowLbl, okLbl)

		g.emitLabel(rethrowLbl)
		g.emit("call void @up_exc_rethrow(i32 %d, i32 %d)", frame.pos.Line, frame.pos.Col)
		g.emit("unreachable")

		g.emitLabel(okLbl)
	}
}

func (g *LLVMGenerator) unwindOutFramesForReturn() {
	for i := len(g.outFrames) - 1; i >= 0; i-- {
		g.emit("call void @up_try_pop()")
		g.emitOutFrameRun(g.outFrames[i], false)
	}
}

func (g *LLVMGenerator) unwindOutFramesForLoop(targetIdx int) {
	for i := len(g.outFrames) - 1; i >= 0; i-- {
		if g.outFrames[i].loopDepth > targetIdx {
			g.emit("call void @up_try_pop()")
			g.emitOutFrameRun(g.outFrames[i], false)
		}
	}
}

// === Union Types ({ i32, i64 }) & `is` ===

func (g *LLVMGenerator) emitCoerceToTarget(val string, from, to *types.Type) string {
	if from == nil || to == nil || from.Equal(to) {
		return val
	}
	if from.Kind == types.KindNil && to.Kind == types.KindOptional && to.Elem != nil && to.Elem.Kind == types.KindString {
		return "null"
	}
	// Automatic cutting & zero-padding coercion between list<T> and fixed-size array[T|N]
	if to.Kind == types.KindList && from.Kind == types.KindList && from.ArrayLen != to.ArrayLen {
		elem := to.Elem
		esz := llvmElemSize(elem)
		ek := llvmElemKind(elem)
		targetLen := int64(-1)
		if to.ArrayLen > 0 {
			targetLen = to.ArrayLen
		}
		res := g.nextTmp()
		g.emit("%s = call i64 @up_list_fit_array(i64 %s, i64 %d, i64 %d, i8 %d, i32 0, i32 0)",
			res, val, targetLen, esz, ek)
		return res
	}
	if to.Kind == types.KindUnion {
		if from.Kind != types.KindUnion {
			idx := to.UnionMemberIndex(from)
			if idx < 0 {
				// Subclass matching a base class in the union
				for i, m := range to.Params {
					if m.Kind == types.KindClass && from.Kind == types.KindClass {
						idx = i
						break
					}
				}
			}
			if idx < 0 {
				idx = 0
			}
			bits := g.packBits(val, from)
			u1 := g.nextTmp()
			u2 := g.nextTmp()
			g.emit("%s = insertvalue { i32, i64 } undef, i32 %d, 0", u1, idx)
			g.emit("%s = insertvalue { i32, i64 } %s, i64 %s, 1", u2, u1, bits)
			return u2
		}
		// Narrower union -> wider union: remap tag via switch
		tag := g.nextTmp()
		bits := g.nextTmp()
		g.emit("%s = extractvalue { i32, i64 } %s, 0", tag, val)
		g.emit("%s = extractvalue { i32, i64 } %s, 1", bits, val)
		resAlloca := g.nextTmp()
		g.emitEntry("%s = alloca i32", resAlloca)
		g.emit("store i32 0, ptr %s", resAlloca)
		endLbl := g.nextLabel("uconv_end")
		var swCases []string
		caseLbls := make([]string, len(from.Params))
		for i := range from.Params {
			caseLbls[i] = g.nextLabel(fmt.Sprintf("uconv_c%d", i))
			swCases = append(swCases, fmt.Sprintf("i32 %d, label %%%s", i, caseLbls[i]))
		}
		g.emit("switch i32 %s, label %%%s [ %s ]", tag, endLbl, strings.Join(swCases, " "))
		for i, fm := range from.Params {
			g.emitLabel(caseLbls[i])
			ti := to.UnionMemberIndex(fm)
			if ti < 0 {
				ti = 0
			}
			g.emit("store i32 %d, ptr %s", ti, resAlloca)
			g.emitBr(endLbl)
		}
		g.emitLabel(endLbl)
		newTag := g.nextTmp()
		u1 := g.nextTmp()
		u2 := g.nextTmp()
		g.emit("%s = load i32, ptr %s", newTag, resAlloca)
		g.emit("%s = insertvalue { i32, i64 } undef, i32 %s, 0", u1, newTag)
		g.emit("%s = insertvalue { i32, i64 } %s, i64 %s, 1", u2, u1, bits)
		return u2
	}
	return val
}

func (g *LLVMGenerator) emitUnboxUnion(uVal string, target *types.Type) string {
	bits := g.nextTmp()
	g.emit("%s = extractvalue { i32, i64 } %s, 1", bits, uVal)
	return g.unpackBits(bits, target)
}

func (g *LLVMGenerator) emitIsExpr(e *ast.IsExpr) string {
	vt := g.exprType(e.Expr)
	tt := g.res.IsTargetTypes[e]
	val := g.emitExpr(e.Expr)
	if vt == nil || tt == nil {
		return "false"
	}
	if vt.Kind == types.KindUnion {
		idx := vt.UnionMemberIndex(tt)
		if idx < 0 {
			return "false"
		}
		tag := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = extractvalue { i32, i64 } %s, 0", tag, val)
		g.emit("%s = icmp eq i32 %s, %d", res, tag, idx)
		return res
	}
	if tt.Kind == types.KindInterface {
		if iface, ok := g.res.Interfaces[tt.Name]; ok {
			if vt.Kind == types.KindClass {
				for _, impl := range iface.Implementors {
					if impl.Name == vt.Name {
						return "true"
					}
				}
				return "false"
			}
			if vt.Kind == types.KindInterface {
				if len(iface.Implementors) == 0 {
					return "false"
				}
				tid := g.nextTmp()
				g.emit("%s = call i32 @up_handle_type_id(i64 %s)", tid, val)
				var acc string
				for i, impl := range iface.Implementors {
					eq := g.nextTmp()
					g.emit("%s = icmp eq i32 %s, %d", eq, tid, impl.TypeID)
					if i == 0 {
						acc = eq
					} else {
						orR := g.nextTmp()
						g.emit("%s = or i1 %s, %s", orR, acc, eq)
						acc = orR
					}
				}
				return acc
			}
		}
	}
	if vt.Equal(tt) {
		return "true"
	}
	return "false"
}

func (g *LLVMGenerator) emitInterfaceMethodCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	iface := target.Interface
	mi := target.InterfaceMethod
	recvVal := g.emitExpr(fa.Object)
	argStrs := []string{fmt.Sprintf("i64 %s", recvVal)}
	argStrs = append(argStrs, g.emitCallArgList(call, mi.Params, target)...)
	argJoined := strings.Join(argStrs, ", ")
	retTy := llvmType(mi.ReturnType)

	if len(iface.Implementors) == 0 {
		return llvmZeroValue(mi.ReturnType)
	}
	if len(iface.Implementors) == 1 {
		// Monomorphic devirtualization: direct static call!
		impl := iface.Implementors[0]
		m := findImplMethod(impl, mi)
		if retTy == "void" {
			g.emit("call void @up_%s(%s)", m.MangledName, argJoined)
			return "0"
		}
		r := g.nextTmp()
		g.emit("%s = call %s @up_%s(%s)", r, retTy, m.MangledName, argJoined)
		return r
	}

	tid := g.nextTmp()
	g.emit("%s = call i32 @up_handle_type_id(i64 %s)", tid, recvVal)
	defLbl := g.nextLabel("icall_def")
	endLbl := g.nextLabel("icall_end")
	lbls := make([]string, len(iface.Implementors))
	var swCases []string
	for i, impl := range iface.Implementors {
		lbls[i] = g.nextLabel(fmt.Sprintf("icall_c%d", i))
		swCases = append(swCases, fmt.Sprintf("i32 %d, label %%%s", impl.TypeID, lbls[i]))
	}
	g.emit("switch i32 %s, label %%%s [ %s ]", tid, defLbl, strings.Join(swCases, " "))

	var phiEntries []string
	for i, impl := range iface.Implementors {
		g.emitLabel(lbls[i])
		m := findImplMethod(impl, mi)
		if retTy == "void" {
			g.emit("call void @up_%s(%s)", m.MangledName, argJoined)
		} else {
			r := g.nextTmp()
			g.emit("%s = call %s @up_%s(%s)", r, retTy, m.MangledName, argJoined)
			phiEntries = append(phiEntries, fmt.Sprintf("[ %s, %%%s ]", r, g.curBlock))
		}
		g.emitBr(endLbl)
	}
	g.emitLabel(defLbl)
	if retTy != "void" {
		phiEntries = append(phiEntries, fmt.Sprintf("[ %s, %%%s ]", llvmZeroValue(mi.ReturnType), g.curBlock))
	}
	g.emitBr(endLbl)

	g.emitLabel(endLbl)
	if retTy == "void" {
		return "0"
	}
	res := g.nextTmp()
	g.emit("%s = phi %s %s", res, retTy, strings.Join(phiEntries, ", "))
	return res
}

func findImplMethod(cls *types.ClassInfo, req *types.InterfaceMethodInfo) *types.CheckedFunc {
	if overloads := cls.MethodOverloads[req.Name]; len(overloads) > 0 {
		for _, m := range overloads {
			if types.SameParamSignature(m.Params, req.Params) {
				return m
			}
		}
	}
	return cls.Methods[req.Name]
}

func (g *LLVMGenerator) emitPrintSingleVal(val string, at *types.Type) {
	at = at.UnwrapFreeze()
	switch at.Kind {
	case types.KindInt:
		w := g.widenIntToI64(val, at)
		if at.IsUnsigned() {
			g.emit("call void @up_print_u64(i64 %s)", w)
		} else {
			g.emit("call void @up_print_int(i64 %s)", w)
		}
	case types.KindFloat:
		d := val
		if at.IsFloat32() {
			d = g.nextTmp()
			g.emit("%s = fpext float %s to double", d, val)
		}
		g.emit("call void @up_print_float(double %s)", d)
	case types.KindBool:
		b8 := g.nextTmp()
		g.emit("%s = zext i1 %s to i8", b8, val)
		g.emit("call void @up_print_bool(i8 %s)", b8)
	case types.KindByte:
		g.emit("call void @up_print_byte(i8 %s)", val)
	case types.KindString:
		g.emit("call void @up_print_str(ptr %s)", val)
	case types.KindNil:
		g.emit("call void @up_print_nil()")
	case types.KindUnion:
		tag := g.nextTmp()
		bits := g.nextTmp()
		g.emit("%s = extractvalue { i32, i64 } %s, 0", tag, val)
		g.emit("%s = extractvalue { i32, i64 } %s, 1", bits, val)
		endLbl := g.nextLabel("uprint_end")
		var swCases []string
		caseLbls := make([]string, len(at.Params))
		for i := range at.Params {
			caseLbls[i] = g.nextLabel(fmt.Sprintf("uprint_c%d", i))
			swCases = append(swCases, fmt.Sprintf("i32 %d, label %%%s", i, caseLbls[i]))
		}
		g.emit("switch i32 %s, label %%%s [ %s ]", tag, endLbl, strings.Join(swCases, " "))
		for i, m := range at.Params {
			g.emitLabel(caseLbls[i])
			mv := g.unpackBits(bits, m)
			g.emitPrintSingleVal(mv, m)
			g.emitBr(endLbl)
		}
		g.emitLabel(endLbl)
	case types.KindClass, types.KindList, types.KindOptional, types.KindMap, types.KindSet:
		if at.Kind == types.KindClass && at.Name == "Atomic" {
			av := g.nextTmp()
			g.emit("%s = call i64 @up_atomic_load(ptr %s)", av, val)
			g.emit("call void @up_print_int(i64 %s)", av)
		} else {
			g.emit("call void @up_print_handle(i64 %s)", val)
		}
	}
}

func (g *LLVMGenerator) emitStrSingleVal(val string, at *types.Type) string {
	at = at.UnwrapFreeze()
	switch at.Kind {
	case types.KindString:
		return val
	case types.KindInt:
		w := g.widenIntToI64(val, at)
		res := g.nextTmp()
		if at.IsUnsigned() {
			g.emit("%s = call ptr @up_str_from_u64(i64 %s)", res, w)
		} else {
			g.emit("%s = call ptr @up_int_to_str(i64 %s)", res, w)
		}
		return res
	case types.KindFloat:
		d := val
		if at.IsFloat32() {
			d = g.nextTmp()
			g.emit("%s = fpext float %s to double", d, val)
		}
		res := g.nextTmp()
		g.emit("%s = call ptr @up_float_to_str(double %s)", res, d)
		return res
	case types.KindBool:
		b8 := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = zext i1 %s to i8", b8, val)
		g.emit("%s = call ptr @up_bool_to_str(i8 %s)", res, b8)
		return res
	case types.KindByte:
		res := g.nextTmp()
		g.emit("%s = call ptr @up_byte_to_str(i8 %s)", res, val)
		return res
	case types.KindNil:
		return g.internString("nil")
	case types.KindUnion:
		tag := g.nextTmp()
		bits := g.nextTmp()
		g.emit("%s = extractvalue { i32, i64 } %s, 0", tag, val)
		g.emit("%s = extractvalue { i32, i64 } %s, 1", bits, val)
		resAlloca := g.nextTmp()
		g.emitEntry("%s = alloca ptr", resAlloca)
		g.emit("store ptr %s, ptr %s", g.internString(""), resAlloca)
		endLbl := g.nextLabel("ustr_end")
		var swCases []string
		caseLbls := make([]string, len(at.Params))
		for i := range at.Params {
			caseLbls[i] = g.nextLabel(fmt.Sprintf("ustr_c%d", i))
			swCases = append(swCases, fmt.Sprintf("i32 %d, label %%%s", i, caseLbls[i]))
		}
		g.emit("switch i32 %s, label %%%s [ %s ]", tag, endLbl, strings.Join(swCases, " "))
		for i, m := range at.Params {
			g.emitLabel(caseLbls[i])
			mv := g.unpackBits(bits, m)
			sv := g.emitStrSingleVal(mv, m)
			g.emit("store ptr %s, ptr %s", sv, resAlloca)
			g.emitBr(endLbl)
		}
		g.emitLabel(endLbl)
		out := g.nextTmp()
		g.emit("%s = load ptr, ptr %s", out, resAlloca)
		return out
	default:
		res := g.nextTmp()
		g.emit("%s = call ptr @up_handle_to_str(i64 %s)", res, val)
		return res
	}
}

// === Fixed-Width Numeric Casts & Widening ===

func (g *LLVMGenerator) widenIntToI64(val string, t *types.Type) string {
	bits := t.IntBits()
	if bits == 64 {
		return val
	}
	res := g.nextTmp()
	if t.IsUnsigned() {
		g.emit("%s = zext i%d %s to i64", res, bits, val)
	} else {
		g.emit("%s = sext i%d %s to i64", res, bits, val)
	}
	return res
}

func (g *LLVMGenerator) emitNumericCast(val string, from, to *types.Type) string {
	from = from.UnwrapFreeze()
	to = to.UnwrapFreeze()
	if from == nil || to == nil || from.Equal(to) {
		return val
	}
	toTy := llvmType(to)
	fromTy := llvmType(from)
	if fromTy == toTy {
		return val
	}
	res := g.nextTmp()
	if to.Kind == types.KindFloat {
		if from.Kind == types.KindFloat {
			if to.IsFloat32() {
				g.emit("%s = fptrunc double %s to float", res, val)
			} else {
				g.emit("%s = fpext float %s to double", res, val)
			}
			return res
		}
		if from.IsUnsigned() || from.Kind == types.KindBool {
			g.emit("%s = uitofp %s %s to %s", res, fromTy, val, toTy)
		} else {
			g.emit("%s = sitofp %s %s to %s", res, fromTy, val, toTy)
		}
		return res
	}
	// Target is integer or byte
	if from.Kind == types.KindFloat {
		if to.IsUnsigned() {
			g.emit("%s = fptoui %s %s to %s", res, fromTy, val, toTy)
		} else {
			g.emit("%s = fptosi %s %s to %s", res, fromTy, val, toTy)
		}
		return res
	}
	fromBits := from.IntBits()
	if from.Kind == types.KindBool {
		fromBits = 1
	}
	toBits := to.IntBits()
	if toBits == fromBits {
		return val
	}
	if toBits < fromBits {
		g.emit("%s = trunc %s %s to %s", res, fromTy, val, toTy)
	} else if from.IsUnsigned() || from.Kind == types.KindBool {
		g.emit("%s = zext %s %s to %s", res, fromTy, val, toTy)
	} else {
		g.emit("%s = sext %s %s to %s", res, fromTy, val, toTy)
	}
	return res
}

// === Inline `with` Hooks, `with ... as` Destructuring, & `.when_error<T>` ===

func (g *LLVMGenerator) emitWithHookCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	val := g.emitExpr(fa.Object)
	if target.BuiltinName == "add_init" && target.Lambda != nil {
		var pvals []string
		if len(target.Lambda.ParamNames) == 1 {
			pvals = []string{val}
		}
		g.emitInlineLambda(target.Lambda, pvals)
	}
	return val
}

func (g *LLVMGenerator) emitWhenErrorCall(call *ast.CallExpr, target *types.CallTarget) string {
	fa := call.Callee.(*ast.FieldAccessExpr)
	resType := g.exprType(call)
	resLLVM := llvmType(resType)

	var resAlloca string
	if resLLVM != "void" {
		resAlloca = g.nextTmp()
		g.emitEntry("%s = alloca %s", resAlloca, resLLVM)
		g.emit("store %s %s, ptr %s", resLLVM, llvmZeroValue(resType), resAlloca)
	}

	jb := g.nextTmp()
	g.emit("%s = call ptr @up_try_push()", jb)
	jrc := g.nextTmp()
	caught := g.nextTmp()
	g.emit("%s = call i32 @_setjmp(ptr %s)", jrc, jb)
	g.emit("%s = icmp ne i32 %s, 0", caught, jrc)

	tryLbl := g.nextLabel("we_try")
	catchLbl := g.nextLabel("we_catch")
	endLbl := g.nextLabel("we_end")
	g.emitCondBr(caught, catchLbl, tryLbl)

	// Try evaluating the chained expression
	g.emitLabel(tryLbl)
	val := g.emitExpr(fa.Object)
	if !g.terminated {
		g.emit("call void @up_try_pop()")
		if resAlloca != "" {
			val = g.emitCoerceToTarget(val, g.exprType(fa.Object), resType)
			g.emit("store %s %s, ptr %s", resLLVM, val, resAlloca)
		}
		g.emitBr(endLbl)
	}

	// Error caught -> check optional <ErrType> filter, then invoke handler
	g.emitLabel(catchLbl)
	if target.BuiltinName != "" {
		filterStr := g.internString(target.BuiltinName)
		matched := g.nextTmp()
		handleLbl := g.nextLabel("we_handle")
		rethrowLbl := g.nextLabel("we_rethrow")
		g.emit("%s = call i1 @up_exc_matches_name(ptr %s)", matched, filterStr)
		g.emitCondBr(matched, handleLbl, rethrowLbl)

		g.emitLabel(rethrowLbl)
		g.emit("call void @up_exc_rethrow(i32 %d, i32 %d)", call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")

		g.emitLabel(handleLbl)
	}
	catchSc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", catchSc)
	prevSc := g.curScopeID
	g.curScopeID = catchSc
	errH := g.nextTmp()
	g.emit("%s = call i64 @up_exc_take_error()", errH)
	var pvals []string
	if target.Lambda != nil && len(target.Lambda.ParamNames) == 1 {
		pvals = []string{errH}
	}
	fbVal := "0"
	if target.Lambda != nil {
		fbVal = g.emitInlineLambda(target.Lambda, pvals)
	}
	if !g.terminated {
		if resAlloca != "" {
			if target.Lambda != nil && target.Lambda.ReturnType != nil {
				fbVal = g.emitCoerceToTarget(fbVal, target.Lambda.ReturnType, resType)
			}
			// Promote returned heap handle / string out of catchSc to prevSc
			if prevSc != "" {
				if resType.IsHeapHandle() {
					g.emit("call void @up_promote(i64 %s, i32 %s)", fbVal, prevSc)
				} else if resType.Kind == types.KindString {
					g.emit("call void @up_str_promote(ptr %s, i32 %s)", fbVal, prevSc)
				}
			}
			g.emit("store %s %s, ptr %s", resLLVM, fbVal, resAlloca)
		}
		g.emit("call void @up_scope_exit(i32 %s)", catchSc)
		g.emitBr(endLbl)
	}
	g.curScopeID = prevSc

	g.emitLabel(endLbl)
	if resAlloca == "" {
		return "0"
	}
	out := g.nextTmp()
	g.emit("%s = load %s, ptr %s", out, resLLVM, resAlloca)
	return out
}

func (g *LLVMGenerator) emitWithDestructureBind(item ast.WithItem, info types.WithItemInfo, val string, withScope string) {
	bindLocal := func(name string, t *types.Type, v string) {
		if name == "" || name == "_" || t == nil || t.Kind == types.KindInvalid {
			return
		}
		alloca := g.nextTmp()
		lt := llvmType(t)
		g.emitEntry("%s = alloca %s", alloca, lt)
		g.emit("store %s %s, ptr %s", lt, v, alloca)
		g.vscope.vars[name] = &localVar{
			allocaReg:  alloca,
			typ:        t,
			scopeIDReg: withScope,
		}
	}

	switch item.DestructureKind {
	case ast.WithDestrSingle:
		bindLocal(item.Name, info.Type, val)

	case ast.WithDestrTuple:
		tupTy := llvmType(info.Type)
		for idx, nm := range item.Names {
			if idx >= len(info.Type.Params) {
				break
			}
			ev := g.nextTmp()
			g.emit("%s = extractvalue %s %s, %d", ev, tupTy, val, idx)
			bindLocal(nm, info.Type.Params[idx], ev)
		}

	case ast.WithDestrList:
		elem := info.Type.BaseListElem()
		for idx, nm := range item.Names {
			ep := g.nextTmp()
			g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %d, i32 %d, i32 %d)", ep, val, idx, item.Pos.Line, item.Pos.Col)
			var ev string
			if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				ev = g.nextTmp()
				g.emit("%s = load i8, ptr %s", b8, ep)
				g.emit("%s = trunc i8 %s to i1", ev, b8)
			} else {
				ev = g.nextTmp()
				g.emit("%s = load %s, ptr %s", ev, llvmStorageType(elem), ep)
			}
			bindLocal(nm, elem, ev)
		}
		if item.RestName != "" && item.RestName != "_" {
			ln := g.nextTmp()
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", ln, val, item.Pos.Line, item.Pos.Col)
			sl := g.nextTmp()
			g.emit("%s = call i64 @up_list_slice(i64 %s, i64 %d, i64 %s, i32 %d, i32 %d)", sl, val, len(item.Names), ln, item.Pos.Line, item.Pos.Col)
			bindLocal(item.RestName, types.ListOf(elem), sl)
		}

	case ast.WithDestrObject:
		if info.Type.Kind == types.KindTuple {
			tupTy := llvmType(info.Type)
			for idx, df := range item.DestructureFields {
				if df.Key == "_" || idx >= len(info.Type.Params) {
					continue
				}
				ev := g.nextTmp()
				g.emit("%s = extractvalue %s %s, %d", ev, tupTy, val, idx)
				bindLocal(df.Bind, info.Type.Params[idx], ev)
			}
		} else if clsName := info.Type.BaseClassName(); clsName != "" {
			cls := g.res.Classes[clsName]
			payloadPtr := g.nextTmp()
			g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)", payloadPtr, val, cls.TypeID, item.Pos.Line, item.Pos.Col)
			for _, df := range item.DestructureFields {
				if df.Key == "_" {
					continue
				}
				fi := cls.FieldMap[df.Key]
				gep := g.nextTmp()
				g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, payloadPtr, fi.Index)
				var fv string
				if fi.Type.Kind == types.KindBool {
					b8 := g.nextTmp()
					fv = g.nextTmp()
					g.emit("%s = load i8, ptr %s", b8, gep)
					g.emit("%s = trunc i8 %s to i1", fv, b8)
				} else {
					fv = g.nextTmp()
					g.emit("%s = load %s, ptr %s", fv, llvmStorageType(fi.Type), gep)
				}
				bindLocal(df.Bind, fi.Type, fv)
			}
		} else if mk, mv := info.Type.BaseMapTypes(); mk != nil {
			for _, df := range item.DestructureFields {
				if df.Key == "_" {
					continue
				}
				ks := g.internString(df.Key)
				kb := g.packBits(ks, types.TypeString)
				bits := g.nextTmp()
				g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", bits, val, kb)
				v := g.unpackBits(bits, mv)
				bindLocal(df.Bind, mv, v)
			}
		}
	}
}
