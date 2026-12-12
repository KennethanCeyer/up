package types

import (
	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

func (c *Checker) bindDestructureVar(node ast.Node, name string, typ *Type, isConst bool, pos token.Pos) {
	if name == "_" {
		return
	}
	if entry, exists := c.curScope.lookup(name); exists {
		if entry.typ.IsFrozenType() {
			c.errorf(pos, "cannot reassign frozen variable %s of type %s", name, entry.typ)
		} else if entry.isConst {
			c.errorf(pos, "cannot assign to constant %s", name)
		} else if !c.isAssignable(entry.typ, typ) {
			c.errorf(pos, "cannot assign %s to variable %s of type %s", typ, name, entry.typ)
		}
		return
	}
	c.curScope.vars[name] = &varEntry{typ: typ, isConst: isConst, pos: pos}
	kind := "var"
	if isConst {
		kind = "const"
	}
	c.recordSymbol(kind, name, typ, pos)
}

func (c *Checker) checkTupleExpr(e *ast.TupleExpr, expected *Type) *Type {
	var expElems []*Type
	if expected != nil && expected.Kind == KindTuple {
		expElems = expected.Params
	}
	elemTypes := make([]*Type, len(e.Elements))
	for i, el := range e.Elements {
		var exp *Type
		if i < len(expElems) {
			exp = expElems[i]
		}
		et := c.checkExprWithExpected(el, exp)
		if exp != nil && c.isAssignable(exp, et) {
			et = exp
		}
		elemTypes[i] = et
	}
	return c.setExprType(e, TupleOf(elemTypes))
}

func (c *Checker) checkDestructureTargetExpr(target ast.Expr, valType *Type, isConst bool, pos token.Pos) {
	switch t := target.(type) {
	case *ast.IdentExpr:
		c.bindDestructureVar(t, t.Name, valType, isConst, t.Pos)
		c.setExprType(t, valType)
	case *ast.FieldAccessExpr:
		c.checkNotFrozenTarget(t.Object, pos, "field mutation")
		objType := c.checkExpr(t.Object)
		clsName := objType.BaseClassName()
		if clsName == "" {
			if objType.Kind != KindInvalid {
				c.errorf(t.Pos, "cannot assign field %s on non-class type %s", t.Field, objType)
			}
			return
		}
		cls := c.res.Classes[clsName]
		fi, ok := cls.FieldMap[t.Field]
		if !ok {
			c.errorf(t.Pos, "class %s has no field %s", cls.Name, t.Field)
			return
		}
		if fi.IsConst {
			c.errorf(pos, "cannot modify constant field %s.%s", cls.Name, fi.Name)
		}
		c.setExprType(t, fi.Type)
		if !c.isAssignable(fi.Type, valType) {
			c.errorf(pos, "cannot assign %s to field %s.%s of type %s", valType, cls.Name, fi.Name, fi.Type)
		}
	case *ast.IndexExpr:
		c.checkNotFrozenTarget(t.Object, pos, "index mutation")
		objType := c.checkExpr(t.Object)
		idxType := c.checkExpr(t.Index)
		if mk, mv := objType.BaseMapTypes(); mk != nil {
			if !c.isAssignable(mk, idxType) {
				c.errorf(t.Index.NodePos(), "map key must be %s, got %s", mk, idxType)
			}
			c.setExprType(t, mv)
			if !c.isAssignable(mv, valType) {
				c.errorf(pos, "cannot assign %s to map value of type %s", valType, mv)
			}
			return
		}
		if idxType.Kind != KindInt && idxType.Kind != KindInvalid {
			c.errorf(t.Index.NodePos(), "index must be int, got %s", idxType)
		}
		elemType := objType.BaseListElem()
		if elemType == nil {
			if objType.Kind != KindInvalid {
				c.errorf(t.Pos, "cannot assign into index of non-list type %s", objType)
			}
			return
		}
		c.setExprType(t, elemType)
		if !c.isAssignable(elemType, valType) {
			c.errorf(pos, "cannot assign %s to list element of type %s", valType, elemType)
		}
	default:
		c.errorf(pos, "invalid multi-assignment target")
	}
}

func (c *Checker) checkDestructureTuple(s *ast.DestructureTupleStmt) {
	valType := c.checkExpr(s.Value)
	c.setVarType(s, valType)
	count := len(s.Names)
	if len(s.Targets) > 0 {
		count = len(s.Targets)
	}
	if valType.Kind == KindInvalid {
		if len(s.Targets) > 0 {
			for _, t := range s.Targets {
				c.checkDestructureTargetExpr(t, TypeInvalid, s.IsConst, s.Pos)
			}
		} else {
			for _, name := range s.Names {
				c.bindDestructureVar(s, name, TypeInvalid, s.IsConst, s.Pos)
			}
		}
		return
	}
	if valType.Kind == KindTuple {
		if count != len(valType.Params) {
			c.errorf(s.Pos, "tuple destructuring expects %d target(s) for %s, got %d", len(valType.Params), valType, count)
			return
		}
		if len(s.Targets) > 0 {
			for i, t := range s.Targets {
				c.checkDestructureTargetExpr(t, valType.Params[i], s.IsConst, s.Pos)
			}
		} else {
			for i, name := range s.Names {
				c.bindDestructureVar(s, name, valType.Params[i], s.IsConst, s.Pos)
			}
		}
		return
	}
	if elem := valType.BaseListElem(); elem != nil {
		if len(s.Targets) > 0 {
			for _, t := range s.Targets {
				c.checkDestructureTargetExpr(t, elem, s.IsConst, s.Pos)
			}
		} else {
			for _, name := range s.Names {
				c.bindDestructureVar(s, name, elem, s.IsConst, s.Pos)
			}
		}
		return
	}
	c.errorf(s.Pos, "cannot destructure value of type %s into %d variables", valType, count)
}

func (c *Checker) checkDestructureList(s *ast.DestructureListStmt) {
	valType := c.checkExpr(s.Value)
	c.setVarType(s, valType)
	if valType.Kind == KindInvalid {
		for _, name := range s.Names {
			c.bindDestructureVar(s, name, TypeInvalid, s.IsConst, s.Pos)
		}
		if s.RestName != "" {
			c.bindDestructureVar(s, s.RestName, TypeInvalid, s.IsConst, s.Pos)
		}
		return
	}
	elem := valType.BaseListElem()
	if elem == nil {
		c.errorf(s.Pos, "list destructuring requires a list value, got %s", valType)
		return
	}
	for _, name := range s.Names {
		c.bindDestructureVar(s, name, elem, s.IsConst, s.Pos)
	}
	if s.RestName != "" {
		c.bindDestructureVar(s, s.RestName, ListOf(elem), s.IsConst, s.Pos)
	}
}

func (c *Checker) checkDestructureObject(s *ast.DestructureObjectStmt) {
	valType := c.checkExpr(s.Value)
	c.setVarType(s, valType)
	if valType.Kind == KindInvalid {
		for _, f := range s.Fields {
			c.bindDestructureVar(s, f.Bind, TypeInvalid, s.IsConst, f.Pos)
		}
		return
	}
	if clsName := valType.BaseClassName(); clsName != "" {
		cls, ok := c.res.Classes[clsName]
		if !ok {
			c.errorf(s.Pos, "cannot destructure built-in class %s by field names", clsName)
			return
		}
		for _, f := range s.Fields {
			fi, exists := cls.FieldMap[f.Key]
			if !exists {
				c.errorf(f.Pos, "class %s has no field %s", cls.Name, f.Key)
				c.bindDestructureVar(s, f.Bind, TypeInvalid, s.IsConst, f.Pos)
				continue
			}
			c.bindDestructureVar(s, f.Bind, fi.Type, s.IsConst, f.Pos)
		}
		return
	}
	if mk, mv := valType.BaseMapTypes(); mk != nil {
		if mk.Kind != KindString {
			c.errorf(s.Pos, "object destructuring on Map requires string keys, got %s", valType)
			return
		}
		for _, f := range s.Fields {
			c.bindDestructureVar(s, f.Bind, mv, s.IsConst, f.Pos)
		}
		return
	}
	c.errorf(s.Pos, "object destructuring requires a class instance or Map<string, V>, got %s", valType)
}

func (c *Checker) checkUnpackFrom(s *ast.UnpackFromStmt) {
	valType := c.checkExpr(s.Value)
	if valType.Kind == KindInvalid {
		c.bindDestructureVar(s, s.TargetName, TypeInvalid, s.IsConst, s.Pos)
		c.setVarType(s, TypeInvalid)
		return
	}

	var capturedType *Type
	captureCount := 0

	switch {
	case valType.Kind == KindTuple:
		if len(s.Slots) > len(valType.Params) {
			c.errorf(s.Pos, "unpack pattern has %d slots, but tuple %s only has %d", len(s.Slots), valType, len(valType.Params))
			return
		}
		for i, slot := range s.Slots {
			slotType := valType.Params[i]
			switch slot.Kind {
			case ast.UnpackCapture:
				captureCount++
				capturedType = slotType
			case ast.UnpackMatch:
				mt := c.checkExprWithExpected(slot.MatchExpr, slotType)
				if !c.isAssignable(slotType, mt) {
					c.errorf(slot.Pos, "unpack match pattern expects %s, got %s", slotType, mt)
				}
			}
		}

	case valType.BaseClassName() != "":
		clsName := valType.BaseClassName()
		cls, ok := c.res.Classes[clsName]
		if !ok {
			c.errorf(s.Pos, "cannot unpack built-in class %s", clsName)
			return
		}
		for _, slot := range s.Slots {
			if slot.Kind == ast.UnpackDiscard && slot.FieldName == "" {
				continue
			}
			if slot.FieldName == "" {
				c.errorf(slot.Pos, "class unpack slot must specify a field name (e.g. field: ?)")
				continue
			}
			fi, exists := cls.FieldMap[slot.FieldName]
			if !exists {
				c.errorf(slot.Pos, "class %s has no field %s", cls.Name, slot.FieldName)
				continue
			}
			switch slot.Kind {
			case ast.UnpackCapture:
				captureCount++
				capturedType = fi.Type
			case ast.UnpackMatch:
				mt := c.checkExprWithExpected(slot.MatchExpr, fi.Type)
				if !c.isAssignable(fi.Type, mt) {
					c.errorf(slot.Pos, "unpack match for field %s expects %s, got %s", slot.FieldName, fi.Type, mt)
				}
			}
		}

	default:
		if mk, mv := valType.BaseMapTypes(); mk != nil && mk.Kind == KindString {
			for _, slot := range s.Slots {
				if slot.Kind == ast.UnpackDiscard && slot.FieldName == "" {
					continue
				}
				if slot.FieldName == "" {
					c.errorf(slot.Pos, "map unpack slot must specify a key name (e.g. key: ?)")
					continue
				}
				switch slot.Kind {
				case ast.UnpackCapture:
					captureCount++
					capturedType = mv
				case ast.UnpackMatch:
					mt := c.checkExprWithExpected(slot.MatchExpr, mv)
					if !c.isAssignable(mv, mt) {
						c.errorf(slot.Pos, "unpack match for key %s expects %s, got %s", slot.FieldName, mv, mt)
					}
				}
			}
		} else {
			c.errorf(s.Pos, "from-unpack requires a tuple, class instance, or Map<string, V>, got %s", valType)
			return
		}
	}

	if captureCount != 1 {
		c.errorf(s.Pos, "from-unpack pattern must contain exactly one '?' capture slot, got %d", captureCount)
		return
	}
	c.setVarType(s, capturedType)
	c.bindDestructureVar(s, s.TargetName, capturedType, s.IsConst, s.Pos)
}
