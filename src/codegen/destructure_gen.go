package codegen

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

func (g *LLVMGenerator) emitTupleExpr(e *ast.TupleExpr) string {
	tt := g.exprType(e)
	tupTy := llvmType(tt)
	cur := "undef"
	for i, el := range e.Elements {
		val := g.emitExpr(el)
		et := tt.Params[i]
		next := g.nextTmp()
		g.emit("%s = insertvalue %s %s, %s %s, %d", next, tupTy, cur, llvmType(et), val, i)
		cur = next
	}
	return cur
}

func (g *LLVMGenerator) bindDestructureLocal(name string, vt *types.Type, valReg string, isAlias bool) {
	if name == "_" {
		return
	}
	lt := llvmType(vt)
	if existing, ok := g.vscope.lookup(name); ok {
		if vt.IsHeapHandle() {
			oldH := g.nextTmp()
			g.emit("%s = load i64, ptr %s", oldH, existing.allocaReg)
			if isAlias {
				g.emit("call void @up_mark_shared(i64 %s)", valReg)
			}
			g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldH, valReg, existing.scopeIDReg)
		} else if vt.Kind == types.KindString && existing.scopeIDReg != "" {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, existing.scopeIDReg)
		}
		g.emit("store %s %s, ptr %s", lt, valReg, existing.allocaReg)
		return
	}
	alloca := g.nextTmp()
	g.emitEntry("%s = alloca %s", alloca, lt)
	if vt.IsHeapHandle() {
		if isAlias {
			g.emit("call void @up_mark_shared(i64 %s)", valReg)
		}
		if g.curScopeID != "" {
			g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, g.curScopeID)
		}
	} else if vt.Kind == types.KindString && g.curScopeID != "" {
		g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, g.curScopeID)
	}
	g.emit("store %s %s, ptr %s", lt, valReg, alloca)
	g.vscope.vars[name] = &localVar{
		allocaReg:  alloca,
		typ:        vt,
		scopeIDReg: g.curScopeID,
	}
}

func (g *LLVMGenerator) storeDestructureTarget(target ast.Expr, vt *types.Type, valReg string, isAlias bool, pos token.Pos) {
	switch t := target.(type) {
	case *ast.IdentExpr:
		g.bindDestructureLocal(t.Name, vt, valReg, isAlias)
	case *ast.FieldAccessExpr:
		objType := g.exprType(t.Object)
		cls := g.res.Classes[objType.BaseClassName()]
		fi := cls.FieldMap[t.Field]
		objH := g.emitExpr(t.Object)
		pay := g.nextTmp()
		g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)", pay, objH, cls.TypeID, t.Pos.Line, t.Pos.Col)
		gep := g.nextTmp()
		g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, pay, fi.Index)
		if fi.Type.IsHeapHandle() {
			oldH := g.nextTmp()
			g.emit("%s = load i64, ptr %s", oldH, gep)
			if isAlias {
				g.emit("call void @up_mark_shared(i64 %s)", valReg)
			}
			osc := g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", osc, objH)
			g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldH, valReg, osc)
			g.emit("store i64 %s, ptr %s", valReg, gep)
		} else if fi.Type.Kind == types.KindString {
			osc := g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", osc, objH)
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, osc)
			g.emit("store ptr %s, ptr %s", valReg, gep)
		} else if fi.Type.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, valReg)
			g.emit("store i8 %s, ptr %s", b8, gep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(fi.Type), valReg, gep)
		}
	case *ast.IndexExpr:
		ot := g.exprType(t.Object)
		if mk, mv := ot.BaseMapTypes(); mk != nil {
			h := g.emitExpr(t.Object)
			kv := g.emitExpr(t.Index)
			kb := g.packBits(kv, mk)
			vb := g.packBits(valReg, mv)
			g.emit("call i64 @up_gmap_set(i64 %s, i64 %s, i64 %s)", h, kb, vb)
			return
		}
		listH := g.emitExpr(t.Object)
		idxV := g.emitExpr(t.Index)
		elem := ot.BaseListElem()
		ep := g.nextTmp()
		g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, listH, idxV, t.Pos.Line, t.Pos.Col)
		if elem.IsHeapHandle() {
			oldH := g.nextTmp()
			g.emit("%s = load i64, ptr %s", oldH, ep)
			if isAlias {
				g.emit("call void @up_mark_shared(i64 %s)", valReg)
			}
			osc := g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", osc, listH)
			g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldH, valReg, osc)
			g.emit("store i64 %s, ptr %s", valReg, ep)
		} else if elem.Kind == types.KindString {
			osc := g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", osc, listH)
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, osc)
			g.emit("store ptr %s, ptr %s", valReg, ep)
		} else if elem.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, valReg)
			g.emit("store i8 %s, ptr %s", b8, ep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(elem), valReg, ep)
		}
	}
}

func (g *LLVMGenerator) emitDestructureTuple(s *ast.DestructureTupleStmt) {
	vt := g.exprType(s.Value)
	val := g.emitExpr(s.Value)
	if vt.Kind == types.KindTuple {
		tupTy := llvmType(vt)
		if len(s.Targets) > 0 {
			for i, t := range s.Targets {
				ev := g.nextTmp()
				g.emit("%s = extractvalue %s %s, %d", ev, tupTy, val, i)
				g.storeDestructureTarget(t, vt.Params[i], ev, false, s.Pos)
			}
			return
		}
		for i, name := range s.Names {
			if name == "_" {
				continue
			}
			ev := g.nextTmp()
			g.emit("%s = extractvalue %s %s, %d", ev, tupTy, val, i)
			g.bindDestructureLocal(name, vt.Params[i], ev, false)
		}
		return
	}
	if elem := vt.BaseListElem(); elem != nil {
		if len(s.Targets) > 0 {
			for i, t := range s.Targets {
				ev := g.emitListElemLoad(val, fmt.Sprintf("%d", i), elem, s.Pos)
				g.storeDestructureTarget(t, elem, ev, true, s.Pos)
			}
			return
		}
		for i, name := range s.Names {
			if name == "_" {
				continue
			}
			ev := g.emitListElemLoad(val, fmt.Sprintf("%d", i), elem, s.Pos)
			g.bindDestructureLocal(name, elem, ev, true)
		}
	}
}

func (g *LLVMGenerator) emitDestructureList(s *ast.DestructureListStmt) {
	vt := g.exprType(s.Value)
	listH := g.emitExpr(s.Value)
	elem := vt.BaseListElem()
	for i, name := range s.Names {
		if name == "_" {
			continue
		}
		ev := g.emitListElemLoad(listH, fmt.Sprintf("%d", i), elem, s.Pos)
		g.bindDestructureLocal(name, elem, ev, true)
	}
	if s.RestName != "" && s.RestName != "_" {
		nReg := g.nextTmp()
		g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, listH, s.Pos.Line, s.Pos.Col)
		startIdx := len(s.Names)
		outH := g.nextTmp()
		sc := g.curScopeID
		if sc == "" {
			sc = g.nextTmp()
			g.emit("%s = call i32 @up_scope_current()", sc)
		}
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
			outH, sc, llvmElemSize(elem), llvmElemKind(elem), s.Pos.Line, s.Pos.Col)
		idxPtr := g.nextTmp()
		g.emitEntry("%s = alloca i64", idxPtr)
		g.emit("store i64 %d, ptr %s", startIdx, idxPtr)
		condLbl := g.nextLabel("rest_cond")
		bodyLbl := g.nextLabel("rest_body")
		endLbl := g.nextLabel("rest_end")
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		iVal := g.nextTmp()
		g.emit("%s = load i64, ptr %s", iVal, idxPtr)
		cmp := g.nextTmp()
		g.emit("%s = icmp slt i64 %s, %s", cmp, iVal, nReg)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ev := g.emitListElemLoad(listH, iVal, elem, s.Pos)
		if elem.IsHeapHandle() {
			g.emit("call void @up_mark_shared(i64 %s)", ev)
		}
		g.emitListElemStore(outH, ev, elem, s.Pos)
		iNext := g.nextTmp()
		g.emit("%s = add i64 %s, 1", iNext, iVal)
		g.emit("store i64 %s, ptr %s", iNext, idxPtr)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		g.bindDestructureLocal(s.RestName, types.ListOf(elem), outH, false)
	}
}

func (g *LLVMGenerator) emitFieldLoadByName(objH string, cls *types.ClassInfo, fieldName string, pos token.Pos) (string, *types.Type) {
	fi := cls.FieldMap[fieldName]
	pay := g.nextTmp()
	g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)", pay, objH, cls.TypeID, pos.Line, pos.Col)
	gep := g.nextTmp()
	g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, pay, fi.Index)
	if fi.Type.Kind == types.KindBool {
		b8 := g.nextTmp()
		v := g.nextTmp()
		g.emit("%s = load i8, ptr %s", b8, gep)
		g.emit("%s = trunc i8 %s to i1", v, b8)
		return v, fi.Type
	}
	v := g.nextTmp()
	g.emit("%s = load %s, ptr %s", v, llvmStorageType(fi.Type), gep)
	return v, fi.Type
}

func (g *LLVMGenerator) emitMapKeyLoad(mapH string, key string, vt *types.Type) string {
	kPtr := g.internString(key)
	kb := g.nextTmp()
	g.emit("%s = ptrtoint ptr %s to i64", kb, kPtr)
	bits := g.nextTmp()
	g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", bits, mapH, kb)
	return g.unpackBits(bits, vt)
}

func (g *LLVMGenerator) emitDestructureObject(s *ast.DestructureObjectStmt) {
	vt := g.exprType(s.Value)
	val := g.emitExpr(s.Value)
	if clsName := vt.BaseClassName(); clsName != "" {
		cls := g.res.Classes[clsName]
		for _, f := range s.Fields {
			fv, ft := g.emitFieldLoadByName(val, cls, f.Key, f.Pos)
			g.bindDestructureLocal(f.Bind, ft, fv, true)
		}
		return
	}
	if mk, mv := vt.BaseMapTypes(); mk != nil {
		for _, f := range s.Fields {
			fv := g.emitMapKeyLoad(val, f.Key, mv)
			g.bindDestructureLocal(f.Bind, mv, fv, true)
		}
	}
}

func (g *LLVMGenerator) emitUnpackFrom(s *ast.UnpackFromStmt) {
	vt := g.exprType(s.Value)
	val := g.emitExpr(s.Value)

	var capturedReg string
	var capturedType *types.Type
	isAlias := false

	emitAssertMatch := func(actualReg string, slotType *types.Type, slot ast.UnpackSlot) {
		expectedReg := g.emitExpr(slot.MatchExpr)
		eqReg := g.emitBinaryOpValue(slot.Pos, token.EQ, slotType, slotType, actualReg, expectedReg)
		okLbl := g.nextLabel("unpack_ok")
		failLbl := g.nextLabel("unpack_fail")
		g.emitCondBr(eqReg, okLbl, failLbl)
		g.emitLabel(failLbl)
		errMsg := g.internString("pattern unpack match failed")
		g.emit("call void @up_flow_fail_throw(ptr %s, i32 %d, i32 %d)", errMsg, slot.Pos.Line, slot.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		g.emitLabel(okLbl)
	}

	switch {
	case vt.Kind == types.KindTuple:
		tupTy := llvmType(vt)
		for i, slot := range s.Slots {
			if slot.Kind == ast.UnpackDiscard {
				continue
			}
			slotType := vt.Params[i]
			ev := g.nextTmp()
			g.emit("%s = extractvalue %s %s, %d", ev, tupTy, val, i)
			if slot.Kind == ast.UnpackCapture {
				capturedReg = ev
				capturedType = slotType
			} else if slot.Kind == ast.UnpackMatch {
				emitAssertMatch(ev, slotType, slot)
			}
		}

	case vt.BaseClassName() != "":
		cls := g.res.Classes[vt.BaseClassName()]
		isAlias = true
		for _, slot := range s.Slots {
			if slot.Kind == ast.UnpackDiscard {
				continue
			}
			fv, ft := g.emitFieldLoadByName(val, cls, slot.FieldName, slot.Pos)
			if slot.Kind == ast.UnpackCapture {
				capturedReg = fv
				capturedType = ft
			} else if slot.Kind == ast.UnpackMatch {
				emitAssertMatch(fv, ft, slot)
			}
		}

	default:
		if mk, mv := vt.BaseMapTypes(); mk != nil {
			isAlias = true
			for _, slot := range s.Slots {
				if slot.Kind == ast.UnpackDiscard {
					continue
				}
				fv := g.emitMapKeyLoad(val, slot.FieldName, mv)
				if slot.Kind == ast.UnpackCapture {
					capturedReg = fv
					capturedType = mv
				} else if slot.Kind == ast.UnpackMatch {
					emitAssertMatch(fv, mv, slot)
				}
			}
		}
	}

	if capturedType != nil {
		g.bindDestructureLocal(s.TargetName, capturedType, capturedReg, isAlias)
	}
}
