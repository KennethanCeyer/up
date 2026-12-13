package types

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

func (c *Checker) classType(cls *ClassInfo) *Type {
	if cls == nil {
		return TypeInvalid
	}
	if cls.DisplayName != "" && cls.DisplayName != cls.Name {
		return ClassOfDisplay(cls.Name, cls.DisplayName)
	}
	return ClassOf(cls.Name)
}

func (c *Checker) isClassSubtype(subName, superName string) bool {
	if subName == superName {
		return true
	}
	cur := c.res.Classes[subName]
	for cur != nil {
		if cur.Name == superName {
			return true
		}
		cur = cur.Parent
	}
	return false
}

func (c *Checker) isAssignable(target, value *Type) bool {
	if IsAssignable(target, value) {
		return true
	}
	if target == nil || value == nil || target.Kind == KindInvalid || value.Kind == KindInvalid {
		return true
	}
	if target.Kind == KindClass && value.Kind == KindClass {
		return c.isClassSubtype(value.Name, target.Name)
	}
	if target.Kind == KindInterface {
		if value.Kind == KindInterface {
			return c.interfaceExtends(value.Name, target.Name)
		}
		if value.Kind == KindClass {
			return c.classImplementsInterface(value.Name, target.Name)
		}
	}
	if target.Kind == KindOptional && target.Elem != nil && target.Elem.Kind == KindInterface {
		if value.Kind == KindNil {
			return true
		}
		return c.isAssignable(target.Elem, value)
	}
	if target.Kind == KindOptional && target.Elem != nil && target.Elem.Kind == KindClass {
		if value.Kind == KindClass {
			return c.isClassSubtype(value.Name, target.Elem.Name)
		}
		if value.Kind == KindOptional && value.Elem != nil && value.Elem.Kind == KindClass {
			return c.isClassSubtype(value.Elem.Name, target.Elem.Name)
		}
	}
	if target.Kind == KindUnion {
		if value.Kind == KindUnion {
			for _, vm := range value.Params {
				if !c.isAssignable(target, vm) {
					return false
				}
			}
			return true
		}
		for _, tm := range target.Params {
			if c.isAssignable(tm, value) {
				return true
			}
		}
		return false
	}
	return false
}

func (c *Checker) resolveClassInheritance(cls *ClassInfo, visiting map[string]bool, done map[string]bool) bool {
	if cls == nil || done[cls.Name] {
		return true
	}
	if visiting[cls.Name] {
		c.errorf(cls.Decl.Pos, "inheritance cycle detected involving class %s", cls.Name)
		return false
	}
	visiting[cls.Name] = true
	defer func() {
		delete(visiting, cls.Name)
		done[cls.Name] = true
	}()

	supers := cls.Decl.Supers
	if len(supers) == 0 && cls.Decl.BaseType != nil {
		supers = []*ast.TypeRef{cls.Decl.BaseType}
	}
	for _, supRef := range supers {
		prevSubst := c.typeParamSubst
		if len(cls.GenericArgs) > 0 && len(cls.Decl.TypeParams) == len(cls.GenericArgs) {
			subst := make(map[string]*Type, len(cls.Decl.TypeParams))
			for i, tp := range cls.Decl.TypeParams {
				subst[tp] = cls.GenericArgs[i]
			}
			c.typeParamSubst = subst
		}
		bt := c.resolveTypeRef(supRef)
		c.typeParamSubst = prevSubst

		if bt.Kind == KindInterface {
			if iface, ok := c.res.Interfaces[bt.Name]; ok {
				cls.Interfaces = append(cls.Interfaces, iface)
			}
			continue
		}
		if bt.Kind == KindClass {
			if cls.Parent != nil {
				c.errorf(supRef.Pos, "class %s cannot inherit from multiple base classes (%s and %s); use interfaces for multiple inheritance", cls.Name, cls.Parent.Name, bt.Name)
				continue
			}
			if IsBuiltinSysClass(bt.Name) {
				c.errorf(supRef.Pos, "cannot inherit from built-in systems class %s", bt.Name)
			} else if parent, ok := c.res.Classes[bt.Name]; ok {
				if parent.Name == cls.Name {
					c.errorf(supRef.Pos, "class %s cannot inherit from itself", cls.Name)
				} else if c.resolveClassInheritance(parent, visiting, done) {
					cls.Parent = parent
					// Register cls as subclass of every ancestor for dynamic dispatch
					for anc := parent; anc != nil; anc = anc.Parent {
						anc.Subclasses = append(anc.Subclasses, cls)
					}
				}
			} else {
				c.errorf(supRef.Pos, "unknown base class %s", supRef.String())
			}
		} else if bt.Kind != KindInvalid {
			c.errorf(supRef.Pos, "base type of class %s must be a class or interface, got %s", cls.Name, bt)
		}
	}

	// Flatten fields: inherited fields first (exact prefix memory layout), then own fields
	allFields := make([]*FieldInfo, 0)
	cls.FieldMap = make(map[string]*FieldInfo)
	if cls.Parent != nil {
		for _, pf := range cls.Parent.Fields {
			cp := *pf
			cp.Index = len(allFields)
			allFields = append(allFields, &cp)
			cls.FieldMap[cp.Name] = &cp
		}
	}
	for _, f := range cls.OwnFields {
		if _, exists := cls.FieldMap[f.Name]; exists {
			c.errorf(f.Decl.Pos, "class %s cannot redeclare inherited field %s", cls.Name, f.Name)
			continue
		}
		f.Index = len(allFields)
		allFields = append(allFields, f)
		cls.FieldMap[f.Name] = f
	}
	cls.Fields = allFields

	// Inherit methods & overloads from parent; validate `override` annotations
	if cls.Parent != nil {
		for k, gfn := range cls.Parent.Getters {
			if _, own := cls.Getters[k]; !own {
				cls.Getters[k] = gfn
			}
		}
		for k, sfn := range cls.Parent.Setters {
			if _, own := cls.Setters[k]; !own {
				cls.Setters[k] = sfn
			}
		}
		for mName, pmList := range cls.Parent.MethodOverloads {
			if mName == "init" || mName == "deinit" {
				continue
			}
			ownList := cls.OwnMethodOverloads[mName]
			for _, pm := range pmList {
				matchedOwn := false
				for _, ownM := range ownList {
					if SameParamSignature(ownM.Params, pm.Params) {
						matchedOwn = true
						break
					}
				}
				if !matchedOwn {
					if _, hasPrimary := cls.Methods[mName]; !hasPrimary {
						cls.Methods[mName] = pm
					}
					cls.MethodOverloads[mName] = append(cls.MethodOverloads[mName], pm)
				}
			}
		}
	}
	// Validate abstract method declarations & concrete class implementation requirements
	for mName, ownList := range cls.OwnMethodOverloads {
		for _, ownM := range ownList {
			if ownM.IsAbstract && !cls.IsAbstract {
				c.errorf(ownM.Decl.Pos, "abstract method %s.%s can only be declared in an abstract class", cls.Name, mName)
			}
		}
	}
	if !cls.IsAbstract {
		for mName, allList := range cls.MethodOverloads {
			for _, m := range allList {
				if m.IsAbstract {
					c.errorf(cls.Decl.Pos, "concrete class %s must implement abstract method %s.%s", cls.Name, m.OwnerClass.Name, mName)
				}
			}
		}
	}
	// Validate every method explicitly marked `override`
	for mName, ownList := range cls.OwnMethodOverloads {
		for _, ownM := range ownList {
			if !ownM.Decl.IsOverride {
				continue
			}
			if cls.Parent == nil {
				c.errorf(ownM.Decl.Pos, "override method %s.%s declared in class with no base class", cls.Name, mName)
				continue
			}
			parentList := cls.Parent.MethodOverloads[mName]
			var matchedParent *CheckedFunc
			for _, pm := range parentList {
				if SameParamSignature(ownM.Params, pm.Params) {
					matchedParent = pm
					break
				}
			}
			if matchedParent == nil {
				c.errorf(ownM.Decl.Pos, "override method %s.%s does not match any method signature in base class %s", cls.Name, mName, cls.Parent.Name)
			} else if ownM.ReturnType != nil && matchedParent.ReturnType != nil && !c.isAssignable(matchedParent.ReturnType, ownM.ReturnType) {
				c.errorf(ownM.Decl.Pos, "override method %s.%s return type %s is incompatible with base %s.%s return type %s",
					cls.Name, mName, ownM.ReturnType, cls.Parent.Name, mName, matchedParent.ReturnType)
			}
		}
	}
	return true
}

func (c *Checker) checkWhereClauses(owner string, clauses []*ast.WhereClause, subst map[string]*Type, pos token.Pos) bool {
	ok := true
	for _, wc := range clauses {
		bt, exists := subst[wc.TypeParam]
		if !exists {
			c.errorf(wc.Pos, "unknown type parameter %s in where clause of %s", wc.TypeParam, owner)
			ok = false
			continue
		}
		if bt == nil || bt.Kind == KindInvalid {
			continue
		}
		for _, cname := range wc.Constraints {
			if !c.satisfiesConstraint(bt, cname) {
				c.errorf(pos, "type argument %s for %s does not satisfy constraint %s (required by where clause on %s)",
					bt.String(), wc.TypeParam, cname, owner)
				ok = false
			}
		}
	}
	return ok
}

func (c *Checker) satisfiesConstraint(t *Type, constraint string) bool {
	if t == nil || t.Kind == KindInvalid {
		return true
	}
	if _, isIface := c.res.Interfaces[constraint]; isIface {
		if t.Kind == KindInterface {
			return c.interfaceExtends(t.Name, constraint)
		}
		if clsName := t.BaseClassName(); clsName != "" {
			return c.classImplementsInterface(clsName, constraint)
		}
		return false
	}
	switch constraint {
	case "Numeric":
		return t.IsNumeric()
	case "Integer":
		return t.IsInteger()
	case "Comparable":
		return t.IsNumeric() || t.Kind == KindString
	case "Equatable":
		return t.Kind != KindNil && t.Kind != KindInvalid
	case "Printable":
		return t.Kind != KindInvalid
	default:
		if t.Kind == KindClass {
			if _, ok := c.res.Classes[constraint]; ok {
				return c.isClassSubtype(t.Name, constraint)
			}
			if IsBuiltinSysClass(constraint) {
				return t.Name == constraint
			}
		}
		return false
	}
}

// commonSupertype computes the Least Upper Bound (LUB) of two types across class inheritance hierarchies.
func (c *Checker) commonSupertype(a, b *Type) *Type {
	if a == nil || b == nil {
		return nil
	}
	if a.Kind == KindInvalid || b.Kind == KindInvalid {
		return TypeInvalid
	}
	if a.Kind == KindWildcard {
		return b
	}
	if b.Kind == KindWildcard {
		return a
	}
	if a.Equal(b) {
		return a
	}
	if a.Kind == KindNil && b.IsHeapHandle() {
		return OptionalOf(b)
	}
	if b.Kind == KindNil && a.IsHeapHandle() {
		return OptionalOf(a)
	}
	if a.Kind == KindOptional && b.Kind == KindOptional {
		if inner := c.commonSupertype(a.Elem, b.Elem); inner != nil {
			return OptionalOf(inner)
		}
		return nil
	}
	if a.Kind == KindOptional && b.Kind != KindOptional {
		if b.Kind == KindNil {
			return a
		}
		if inner := c.commonSupertype(a.Elem, b); inner != nil {
			return OptionalOf(inner)
		}
		return nil
	}
	if b.Kind == KindOptional && a.Kind != KindOptional {
		if a.Kind == KindNil {
			return b
		}
		if inner := c.commonSupertype(a, b.Elem); inner != nil {
			return OptionalOf(inner)
		}
		return nil
	}
	if a.Kind == KindClass && b.Kind == KindClass {
		anc := make(map[string]bool)
		for cur := c.res.Classes[a.Name]; cur != nil; cur = cur.Parent {
			anc[cur.Name] = true
		}
		for cur := c.res.Classes[b.Name]; cur != nil; cur = cur.Parent {
			if anc[cur.Name] {
				return c.classType(cur)
			}
		}
		// Check common implemented interface
		if ca := c.res.Classes[a.Name]; ca != nil {
			for _, ia := range ca.Interfaces {
				if c.classImplementsInterface(b.Name, ia.Name) {
					return InterfaceOf(ia.Name)
				}
			}
		}
		return nil
	}
	if a.Kind == KindList && b.Kind == KindList {
		if inner := c.commonSupertype(a.Elem, b.Elem); inner != nil {
			return ListOf(inner)
		}
		return nil
	}
	if a.Kind == KindMap && b.Kind == KindMap && a.Key.Equal(b.Key) {
		if inner := c.commonSupertype(a.Elem, b.Elem); inner != nil {
			return MapOf(a.Key, inner)
		}
		return nil
	}
	return nil
}

func hasWildcard(t *Type) bool {
	if t == nil {
		return false
	}
	switch t.Kind {
	case KindWildcard:
		return true
	case KindList, KindOptional, KindFlow, KindSide:
		return hasWildcard(t.Elem)
	case KindMap:
		return hasWildcard(t.Key) || hasWildcard(t.Elem)
	case KindTuple:
		for _, p := range t.Params {
			if hasWildcard(p) {
				return true
			}
		}
	}
	return false
}

func (c *Checker) resolvePartialType(annotated, inferred *Type) *Type {
	if annotated == nil || inferred == nil || inferred.Kind == KindInvalid {
		return annotated
	}
	switch annotated.Kind {
	case KindWildcard:
		return inferred
	case KindList:
		if elem := inferred.BaseListElem(); elem != nil {
			re := c.resolvePartialType(annotated.Elem, elem)
			if annotated.ArrayLen > 0 {
				return ArrayOf(re, annotated.ArrayLen)
			}
			return ListOf(re)
		}
	case KindMap:
		if ik, iv := inferred.BaseMapTypes(); ik != nil && iv != nil {
			rk := c.resolvePartialType(annotated.Key, ik)
			rv := c.resolvePartialType(annotated.Elem, iv)
			return MapOf(rk, rv)
		}
	case KindTuple:
		if inferred.Kind == KindTuple && len(annotated.Params) == len(inferred.Params) {
			ps := make([]*Type, len(annotated.Params))
			for i := range annotated.Params {
				ps[i] = c.resolvePartialType(annotated.Params[i], inferred.Params[i])
			}
			return TupleOf(ps)
		}
	case KindOptional:
		if inferred.Kind == KindOptional {
			return OptionalOf(c.resolvePartialType(annotated.Elem, inferred.Elem))
		}
		if inferred.Kind != KindNil {
			return OptionalOf(c.resolvePartialType(annotated.Elem, inferred))
		}
	}
	return annotated
}

func (c *Checker) unifyTypeRef(ref *ast.TypeRef, actual *Type, tparamSet map[string]bool, subst map[string]*Type, pos token.Pos) {
	if ref == nil || actual == nil || actual.Kind == KindInvalid {
		return
	}
	if ref.IsList {
		if elem := actual.BaseListElem(); elem != nil {
			c.unifyTypeRef(ref.Elem, elem, tparamSet, subst, pos)
		}
		return
	}
	if ref.Name == "Map" && len(ref.TypeArgs) == 2 {
		if mk, mv := actual.BaseMapTypes(); mk != nil && mv != nil {
			c.unifyTypeRef(ref.TypeArgs[0], mk, tparamSet, subst, pos)
			c.unifyTypeRef(ref.TypeArgs[1], mv, tparamSet, subst, pos)
		}
		return
	}
	if tparamSet[ref.Name] {
		if prev, exists := subst[ref.Name]; exists {
			if c.isAssignable(prev, actual) {
				return
			}
			if c.isAssignable(actual, prev) {
				subst[ref.Name] = actual
				return
			}
			if lub := c.commonSupertype(prev, actual); lub != nil {
				subst[ref.Name] = lub
				return
			}
			c.errorf(pos, "conflicting inferred types for generic parameter %s: %s and %s", ref.Name, prev, actual)
		} else {
			if actual.Kind == KindNil {
				return
			}
			subst[ref.Name] = actual
		}
		return
	}
	if len(ref.TypeArgs) > 0 && actual.Kind == KindClass {
		if cls, ok := c.res.Classes[actual.Name]; ok && cls.GenericBase == ref.Name && len(cls.GenericArgs) == len(ref.TypeArgs) {
			for i, ta := range ref.TypeArgs {
				c.unifyTypeRef(ta, cls.GenericArgs[i], tparamSet, subst, pos)
			}
		}
	}
}

func (c *Checker) instantiateGenericClass(baseName string, typeArgs []*Type, pos token.Pos) *ClassInfo {
	clsDecl, ok := c.res.GenericClasses[baseName]
	if !ok {
		return nil
	}
	if len(typeArgs) != len(clsDecl.TypeParams) {
		c.errorf(pos, "generic class %s expects %d type argument(s), got %d", baseName, len(clsDecl.TypeParams), len(typeArgs))
		return nil
	}

	subst := make(map[string]*Type, len(clsDecl.TypeParams))
	var mangledParts []string
	var displayParts []string
	for i, tp := range clsDecl.TypeParams {
		ta := typeArgs[i]
		if ta == nil || ta.Kind == KindInvalid {
			return nil
		}
		subst[tp] = ta
		mangledParts = append(mangledParts, sanitizeTypeName(ta))
		displayParts = append(displayParts, ta.String())
	}

	c.checkWhereClauses(baseName, clsDecl.Where, subst, pos)

	mangledName := baseName + "__" + strings.Join(mangledParts, "_")
	if existing, ok := c.res.Classes[mangledName]; ok {
		return existing
	}

	displayName := fmt.Sprintf("%s<%s>", baseName, strings.Join(displayParts, ", "))
	info := &ClassInfo{
		Name:               mangledName,
		DisplayName:        displayName,
		GenericBase:        baseName,
		GenericArgs:        append([]*Type(nil), typeArgs...),
		TypeID:             c.nextTypeID,
		Decl:               clsDecl,
		FieldMap:           make(map[string]*FieldInfo),
		OwnMethods:         make(map[string]*CheckedFunc),
		Methods:            make(map[string]*CheckedFunc),
		OwnMethodOverloads: make(map[string][]*CheckedFunc),
		MethodOverloads:    make(map[string][]*CheckedFunc),
		Getters:            make(map[string]*CheckedFunc),
		Setters:            make(map[string]*CheckedFunc),
	}
	c.nextTypeID++
	c.res.Classes[mangledName] = info
	c.res.ClassOrder = append(c.res.ClassOrder, info)

	prevSubst := c.typeParamSubst
	c.typeParamSubst = subst
	defer func() { c.typeParamSubst = prevSubst }()

	for idx, f := range clsDecl.Fields {
		if _, exists := info.FieldMap[f.Name]; exists {
			c.errorf(f.Pos, "duplicate field %s in class %s", f.Name, displayName)
			continue
		}
		var fType *Type
		if f.Type != nil {
			fType = c.resolveTypeRef(f.Type)
		}
		fi := &FieldInfo{
			Index:   idx,
			Name:    f.Name,
			Type:    fType,
			IsConst: f.IsConst,
			Default: f.Default,
			Decl:    f,
		}
		info.OwnFields = append(info.OwnFields, fi)
		info.Fields = append(info.Fields, fi)
		info.FieldMap[f.Name] = fi
	}

	for _, m := range clsDecl.Methods {
		existingList := info.OwnMethodOverloads[m.Name]
		params := c.buildCheckedParams(info.Name+"."+m.Name, m.Params, false)
		dupSig := false
		for _, ex := range existingList {
			if SameParamSignature(ex.Params, params) {
				dupSig = true
				break
			}
		}
		if dupSig {
			c.errorf(m.Pos, "duplicate method %s with identical signature in class %s", m.Name, displayName)
			continue
		}
		isOv := len(existingList) > 0
		cf := c.registerMethodOverload(info, m, params, subst, isOv)
		if !isOv {
			info.OwnMethods[m.Name] = cf
			info.Methods[m.Name] = cf
		}
		info.OwnMethodOverloads[m.Name] = append(info.OwnMethodOverloads[m.Name], cf)
		info.MethodOverloads[m.Name] = append(info.MethodOverloads[m.Name], cf)
		if m.Name == "init" {
			if info.InitFunc == nil {
				info.InitFunc = cf
			}
			info.InitOverloads = append(info.InitOverloads, cf)
		} else if m.Name == "deinit" {
			info.DeinitFunc = cf
		}
	}

	// Resolve inheritance & flatten fields/methods for this generic instantiation
	c.resolveClassInheritance(info, make(map[string]bool), make(map[string]bool))

	// Check default field expressions
	prevScope := c.curScope
	for _, fi := range info.OwnFields {
		if fi.Default != nil {
			c.curScope = newScope(nil)
			defType := c.checkExprWithExpected(fi.Default, fi.Type)
			if fi.Type == nil {
				fi.Type = defType
			} else if !c.isAssignable(fi.Type, defType) {
				c.errorf(fi.Decl.Pos, "cannot assign %s to field %s.%s of type %s", defType, displayName, fi.Name, fi.Type)
			}
		}
	}
	c.curScope = prevScope

	// Check instantiated method bodies immediately so return types are inferred
	for _, m := range clsDecl.Methods {
		if cf, ok := info.OwnMethods[m.Name]; ok {
			c.checkFuncBody(cf)
		}
	}

	return info
}

func (c *Checker) inferGenericClassArgs(clsDecl *ast.ClassDecl, callArgs []ast.Expr, argTypes []*Type, pos token.Pos) ([]*Type, bool) {
	tparamSet := make(map[string]bool, len(clsDecl.TypeParams))
	for _, tp := range clsDecl.TypeParams {
		tparamSet[tp] = true
	}
	subst := make(map[string]*Type)

	// Find init method if present
	var initDecl *ast.FuncDecl
	for _, m := range clsDecl.Methods {
		if m.Name == "init" {
			initDecl = m
			break
		}
	}

	if initDecl != nil {
		for i, p := range initDecl.Params {
			if p.IsVariadic {
				for j := i; j < len(argTypes); j++ {
					if _, isSpread := callArgs[j].(*ast.SpreadExpr); isSpread {
						if elem := argTypes[j].BaseListElem(); elem != nil {
							c.unifyTypeRef(p.Type, elem, tparamSet, subst, pos)
						}
					} else {
						c.unifyTypeRef(p.Type, argTypes[j], tparamSet, subst, pos)
					}
				}
				break
			}
			if i < len(argTypes) {
				c.unifyTypeRef(p.Type, argTypes[i], tparamSet, subst, pos)
			}
		}
	} else {
		for i, f := range clsDecl.Fields {
			if i < len(argTypes) && f.Type != nil {
				c.unifyTypeRef(f.Type, argTypes[i], tparamSet, subst, pos)
			}
		}
	}

	res := make([]*Type, len(clsDecl.TypeParams))
	for i, tp := range clsDecl.TypeParams {
		t, ok := subst[tp]
		if !ok {
			c.errorf(pos, "cannot infer generic type argument %s for class %s; specify %s<...>(...)", tp, clsDecl.Name, clsDecl.Name)
			return nil, false
		}
		res[i] = t
	}
	return res, true
}

func (c *Checker) verifyCallArgsWithVariadic(pos token.Pos, name string, params []*CheckedParam, callArgs []ast.Expr, argTypes []*Type) (int, *Type, bool) {
	hasVar := len(params) > 0 && params[len(params)-1].IsVariadic
	if !hasVar {
		for i, ca := range callArgs {
			if _, isSpread := ca.(*ast.SpreadExpr); isSpread {
				c.errorf(ca.NodePos(), "cannot use spread '...' on argument %d of non-variadic %s", i+1, name)
			}
		}
		if len(argTypes) != len(params) {
			c.errorDiag("E_ARITY_MISMATCH", pos, fmt.Sprintf("%s expects %d argument(s), got %d", name, len(params), len(argTypes)), fmt.Sprintf("pass %d argument(s) to `%s`", len(params), name), token.Pos{}, "")
			return 0, nil, false
		}
		for i, p := range params {
			if !c.isAssignable(p.Type, argTypes[i]) && !c.tryCoerceArgLiteral(p.Type, callArgs[i], argTypes[i]) {
				argPos := pos
				if i < len(callArgs) && callArgs[i] != nil && callArgs[i].NodePos().Line > 0 {
					argPos = callArgs[i].NodePos()
				}
				c.errorDiag("E_INVALID_ARG_TYPE", argPos, fmt.Sprintf("argument %d (%s) of %s expects %s, got %s", i+1, p.Name, name, p.Type, argTypes[i]), fmt.Sprintf("convert or pass a %s value for parameter `%s`", p.Type, p.Name), token.Pos{}, "")
			}
		}
		return 0, nil, false
	}

	fixedCount := len(params) - 1
	varParam := params[fixedCount]
	if len(argTypes) < fixedCount {
		c.errorf(pos, "%s expects at least %d argument(s), got %d", name, fixedCount, len(argTypes))
		return fixedCount, varParam.VariadicElem, false
	}
	for i := 0; i < fixedCount; i++ {
		if _, isSpread := callArgs[i].(*ast.SpreadExpr); isSpread {
			c.errorf(callArgs[i].NodePos(), "cannot use spread '...' for non-variadic argument %d of %s", i+1, name)
		}
		if !c.isAssignable(params[i].Type, argTypes[i]) {
			c.errorf(pos, "argument %d (%s) of %s expects %s, got %s", i+1, params[i].Name, name, params[i].Type, argTypes[i])
		}
	}

	trailing := len(argTypes) - fixedCount
	if trailing == 1 {
		if sp, isSpread := callArgs[fixedCount].(*ast.SpreadExpr); isSpread {
			if !c.isAssignable(varParam.Type, argTypes[fixedCount]) {
				c.errorf(sp.Pos, "spread argument of %s expects %s, got %s", name, varParam.Type, argTypes[fixedCount])
			}
			return fixedCount, varParam.VariadicElem, true
		}
	}

	for i := fixedCount; i < len(argTypes); i++ {
		if sp, isSpread := callArgs[i].(*ast.SpreadExpr); isSpread {
			c.errorf(sp.Pos, "spread argument '...' must be the sole argument for variadic parameter %s of %s", varParam.Name, name)
			continue
		}
		if !c.isAssignable(varParam.VariadicElem, argTypes[i]) {
			c.errorf(callArgs[i].NodePos(), "variadic argument %d of %s expects %s, got %s", i+1, name, varParam.VariadicElem, argTypes[i])
		}
	}
	return fixedCount, varParam.VariadicElem, false
}

func (c *Checker) specializeTemplate(name string, explicitTypeArgs []*ast.TypeRef, callArgs []ast.Expr, argTypes []*Type, callPos token.Pos) (*CheckedFunc, int, *Type, bool) {
	tmpl := c.templates[name]
	hasVar := len(tmpl.Params) > 0 && tmpl.Params[len(tmpl.Params)-1].IsVariadic
	fixedCount := len(tmpl.Params)
	if hasVar {
		fixedCount--
	}

	if hasVar {
		if len(argTypes) < fixedCount {
			c.errorf(callPos, "function %s expects at least %d argument(s), got %d", name, fixedCount, len(argTypes))
			return nil, 0, nil, false
		}
	} else if len(argTypes) != len(tmpl.Params) {
		c.errorf(callPos, "function %s expects %d argument(s), got %d", name, len(tmpl.Params), len(argTypes))
		return nil, 0, nil, false
	}

	subst := make(map[string]*Type)
	tparamSet := make(map[string]bool, len(tmpl.TypeParams))
	for _, tp := range tmpl.TypeParams {
		tparamSet[tp] = true
	}

	if len(explicitTypeArgs) > 0 {
		if len(explicitTypeArgs) != len(tmpl.TypeParams) {
			c.errorf(callPos, "generic function %s expects %d type argument(s), got %d", name, len(tmpl.TypeParams), len(explicitTypeArgs))
			return nil, 0, nil, false
		}
		for i, ta := range explicitTypeArgs {
			subst[tmpl.TypeParams[i]] = c.resolveTypeRef(ta)
		}
	} else if len(tmpl.TypeParams) > 0 {
		// Automatic type-inference generics! Unify parameter TypeRefs against call argument types
		for i := 0; i < fixedCount; i++ {
			c.unifyTypeRef(tmpl.Params[i].Type, argTypes[i], tparamSet, subst, callPos)
		}
		if hasVar {
			vp := tmpl.Params[fixedCount]
			for j := fixedCount; j < len(argTypes); j++ {
				if _, isSpread := callArgs[j].(*ast.SpreadExpr); isSpread {
					if elem := argTypes[j].BaseListElem(); elem != nil {
						c.unifyTypeRef(vp.Type, elem, tparamSet, subst, callPos)
					}
				} else {
					c.unifyTypeRef(vp.Type, argTypes[j], tparamSet, subst, callPos)
				}
			}
		}
		for _, tp := range tmpl.TypeParams {
			if _, ok := subst[tp]; !ok {
				c.errorf(callPos, "cannot infer generic type parameter %s for %s; specify %s<...>(...)", tp, name, name)
				return nil, 0, nil, false
			}
		}
	}

	if len(tmpl.Where) > 0 {
		if !c.checkWhereClauses(name, tmpl.Where, subst, callPos) {
			return nil, 0, nil, false
		}
	}

	prevSubst := c.typeParamSubst
	c.typeParamSubst = subst
	defer func() { c.typeParamSubst = prevSubst }()

	var keyParts []string
	for _, tp := range tmpl.TypeParams {
		keyParts = append(keyParts, sanitizeTypeName(subst[tp]))
	}

	var params []*CheckedParam
	for i := 0; i < fixedCount; i++ {
		p := tmpl.Params[i]
		at := argTypes[i]
		if p.Type != nil {
			expected := c.resolveTypeRef(p.Type)
			if !c.isAssignable(expected, at) {
				c.errorf(callPos, "argument %d (%s) of %s expects %s, got %s", i+1, p.Name, name, expected, at)
				return nil, 0, nil, false
			}
			at = expected
		} else if at.Kind == KindNil || at.Kind == KindInvalid {
			c.errorf(callPos, "cannot infer parameter %s of %s from %s", p.Name, name, at)
			return nil, 0, nil, false
		}
		if len(tmpl.TypeParams) == 0 {
			keyParts = append(keyParts, sanitizeTypeName(at))
		}
		params = append(params, &CheckedParam{Name: p.Name, Type: at, Pos: p.Pos})
	}

	var varStart int
	var varElem *Type
	var hasSpread bool
	if hasVar {
		vp := tmpl.Params[fixedCount]
		if vp.Type != nil {
			varElem = c.resolveTypeRef(vp.Type)
		} else {
			// Unannotated variadic parameter: infer element type from arguments
			if len(argTypes) == fixedCount {
				c.errorf(callPos, "cannot infer element type of unannotated variadic parameter %s with 0 arguments", vp.Name)
				return nil, 0, nil, false
			}
			if _, isSp := callArgs[fixedCount].(*ast.SpreadExpr); isSp {
				varElem = argTypes[fixedCount].BaseListElem()
			} else {
				varElem = argTypes[fixedCount]
			}
			if varElem == nil || varElem.Kind == KindNil || varElem.Kind == KindInvalid {
				c.errorf(callPos, "cannot infer element type of variadic parameter %s", vp.Name)
				return nil, 0, nil, false
			}
		}
		if len(tmpl.TypeParams) == 0 {
			keyParts = append(keyParts, "var_"+sanitizeTypeName(varElem))
		}
		params = append(params, &CheckedParam{
			Name:         vp.Name,
			Type:         ListOf(varElem),
			IsVariadic:   true,
			VariadicElem: varElem,
			Pos:          vp.Pos,
		})
		varStart, varElem, hasSpread = c.verifyCallArgsWithVariadic(callPos, name, params, callArgs, argTypes)
	}

	mangled := "fn_" + name + "__" + strings.Join(keyParts, "_")
	if existing, ok := c.res.Functions[mangled]; ok {
		return existing, varStart, varElem, hasSpread
	}

	var retType *Type
	if tmpl.ReturnType != nil {
		retType = c.resolveTypeRef(tmpl.ReturnType)
	}

	substCopy := make(map[string]*Type, len(subst))
	for k, v := range subst {
		substCopy[k] = v
	}
	cf := &CheckedFunc{
		MangledName:    mangled,
		SourceName:     name,
		IsSide:         tmpl.IsSide,
		Params:         params,
		ReturnType:     retType,
		TypeParamSubst: substCopy,
		Decl:           tmpl,
		ExprTypes:      make(map[ast.Expr]*Type),
		VarDecls:       make(map[*ast.AssignStmt]bool),
		VarTypes:       make(map[ast.Node]*Type),
		CallInfo:       make(map[*ast.CallExpr]*CallTarget),
	}
	c.res.Functions[mangled] = cf
	c.res.FuncOrder = append(c.res.FuncOrder, cf)
	c.checkFuncBody(cf)
	return cf, varStart, varElem, hasSpread
}
