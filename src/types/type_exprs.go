package types

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// desugarDecorators transforms `@dec` / `@dec(args...)` on top-level functions
// into zero-GC wrapper functions calling the decorator with the underlying function pointer.
func (c *Checker) desugarDecorators() {
	var extra []*ast.FuncDecl
	for i, fn := range c.prog.Functions {
		if len(fn.Decorators) == 0 {
			continue
		}
		if fn.ReceiverType != nil || len(fn.TypeParams) > 0 || fn.IsSide {
			c.errorf(fn.Decorators[0].Pos, "decorators are supported on concrete top-level functions")
			continue
		}
		origName := fn.Name
		hasValueRet := funcDeclReturnsValue(fn)

		// Rename original body to `<name>__undec_0`
		rawFn := *fn
		rawFn.Name = origName + "__undec_0"
		rawFn.Decorators = nil
		extra = append(extra, &rawFn)

		prevName := rawFn.Name
		// Apply decorators bottom-to-top (innermost first, outermost keeps origName)
		for k := len(fn.Decorators) - 1; k >= 0; k-- {
			dec := fn.Decorators[k]
			wrapName := origName
			if k > 0 {
				wrapName = fmt.Sprintf("%s__undec_%d", origName, len(fn.Decorators)-k)
			}
			var callArgs []ast.Expr
			callArgs = append(callArgs, dec.Args...)
			callArgs = append(callArgs, &ast.IdentExpr{Name: prevName, Pos: dec.Pos})
			var wrapParams []*ast.Param
			for _, p := range fn.Params {
				cp := *p
				wrapParams = append(wrapParams, &cp)
				callArgs = append(callArgs, &ast.IdentExpr{Name: p.Name, Pos: p.Pos})
			}
			decCall := &ast.CallExpr{
				Callee: &ast.IdentExpr{Name: dec.Name, Pos: dec.Pos},
				Args:   callArgs,
				Pos:    dec.Pos,
			}
			var bodyStmt ast.Stmt
			if hasValueRet {
				bodyStmt = &ast.ReturnStmt{Value: decCall, Pos: dec.Pos}
			} else {
				bodyStmt = &ast.ExprStmt{Expr: decCall, Pos: dec.Pos}
			}
			wrapper := &ast.FuncDecl{
				Name:       wrapName,
				Params:     wrapParams,
				ReturnType: fn.ReturnType,
				Body:       &ast.BlockStmt{Stmts: []ast.Stmt{bodyStmt}, Pos: dec.Pos},
				ModImports: fn.ModImports,
				Pos:        fn.Pos,
			}
			if k == 0 {
				c.prog.Functions[i] = wrapper
			} else {
				extra = append(extra, wrapper)
			}
			prevName = wrapName
		}
	}
	if len(extra) > 0 {
		// Prepend raw/intermediate functions so they are registered before wrappers reference them.
		c.prog.Functions = append(extra, c.prog.Functions...)
	}
}

func funcDeclReturnsValue(fn *ast.FuncDecl) bool {
	if fn.ReturnType != nil {
		return fn.ReturnType.Name != "nil"
	}
	if fn.Body == nil {
		return false
	}
	var walk func(s ast.Stmt) bool
	walk = func(s ast.Stmt) bool {
		switch st := s.(type) {
		case *ast.ReturnStmt:
			return st.Value != nil
		case *ast.BlockStmt:
			for _, sub := range st.Stmts {
				if walk(sub) {
					return true
				}
			}
		case *ast.IfStmt:
			if walk(st.Then) {
				return true
			}
			if st.Else != nil && walk(st.Else) {
				return true
			}
		case *ast.WhileStmt:
			return walk(st.Body)
		case *ast.ForRangeStmt:
			return walk(st.Body)
		case *ast.ForEachStmt:
			return walk(st.Body)
		case *ast.WithStmt:
			return walk(st.Body)
		case *ast.TryStmt:
			if walk(st.Body) || (st.CatchBody != nil && walk(st.CatchBody)) {
				return true
			}
			for _, a := range st.CatchArms {
				if walk(a.Body) {
					return true
				}
			}
		case *ast.MatchStmt:
			for _, a := range st.Arms {
				if walk(a.Body) {
					return true
				}
			}
		}
		return false
	}
	return walk(fn.Body)
}

// registerTypeDecls resolves top-level `type Alias = ...` declarations.
// Simple/union aliases run before class fields; structural Pick/Omit/Intersection run after class fields.
func (c *Checker) registerSimpleTypeDecls() {
	for _, td := range c.prog.TypeDecls {
		if c.isStructuralTypeExpr(td.Expr) {
			continue
		}
		if _, exists := c.res.TypeAliases[td.Name]; exists {
			c.errorf(td.Pos, "duplicate type declaration %s", td.Name)
			continue
		}
		t := c.resolveTypeRef(td.Expr)
		c.res.TypeAliases[td.Name] = t
		c.recordSymbol("type", td.Name, t, td.Pos)
	}
}

func (c *Checker) registerStructuralTypeDecls() {
	for _, td := range c.prog.TypeDecls {
		if !c.isStructuralTypeExpr(td.Expr) {
			continue
		}
		if _, exists := c.res.TypeAliases[td.Name]; exists {
			c.errorf(td.Pos, "duplicate type declaration %s", td.Name)
			continue
		}
		t := c.resolveStructuralTypeRef(td.Expr, td.Name)
		c.res.TypeAliases[td.Name] = t
		c.recordSymbol("type", td.Name, t, td.Pos)
	}
}

func (c *Checker) isStructuralTypeExpr(ref *ast.TypeRef) bool {
	if ref == nil {
		return false
	}
	if len(ref.Intersect) > 0 {
		return true
	}
	if ref.Name == "Pick" || ref.Name == "Omit" {
		return true
	}
	return false
}

func (c *Checker) resolveStructuralTypeRef(ref *ast.TypeRef, aliasName string) *Type {
	if ref == nil {
		return TypeInvalid
	}
	if len(ref.Intersect) > 0 {
		return c.resolveIntersectTypeRef(ref, aliasName)
	}
	if ref.Name == "Pick" || ref.Name == "Omit" {
		return c.resolvePickOmitTypeRef(ref, aliasName)
	}
	return c.resolveTypeRef(ref)
}

func (c *Checker) extractStringKeyUnion(ref *ast.TypeRef) ([]string, bool) {
	if ref == nil {
		return nil, false
	}
	if ref.LiteralStr != "" {
		return []string{ref.LiteralStr}, true
	}
	if len(ref.Union) > 0 {
		var keys []string
		for _, u := range ref.Union {
			sub, ok := c.extractStringKeyUnion(u)
			if !ok {
				return nil, false
			}
			keys = append(keys, sub...)
		}
		return keys, true
	}
	return nil, false
}

func (c *Checker) resolvePickOmitTypeRef(ref *ast.TypeRef, aliasName string) *Type {
	isPick := ref.Name == "Pick"
	if len(ref.TypeArgs) != 2 {
		c.errorf(ref.Pos, "%s expects 2 type arguments (%s<Class, \"field1\" | \"field2\">), got %d", ref.Name, ref.Name, len(ref.TypeArgs))
		return TypeInvalid
	}
	srcType := c.resolveTypeRef(ref.TypeArgs[0])
	clsName := srcType.BaseClassName()
	cls, ok := c.res.Classes[clsName]
	if !ok || cls == nil {
		c.errorf(ref.TypeArgs[0].Pos, "%s requires a user-defined class as first argument, got %s", ref.Name, srcType)
		return TypeInvalid
	}
	keys, ok := c.extractStringKeyUnion(ref.TypeArgs[1])
	if !ok || len(keys) == 0 {
		c.errorf(ref.TypeArgs[1].Pos, "%s requires string literal key(s) (e.g. \"name\" | \"age\") as second argument", ref.Name)
		return TypeInvalid
	}
	keySet := make(map[string]bool)
	for _, k := range keys {
		if _, hasField := cls.FieldMap[k]; !hasField {
			c.errorf(ref.TypeArgs[1].Pos, "class %s has no field %q for %s", cls.Name, k, ref.Name)
			return TypeInvalid
		}
		keySet[k] = true
	}

	synthName := aliasName
	if synthName == "" {
		synthName = fmt.Sprintf("%s__%s__%s", ref.Name, cls.Name, strings.Join(keys, "_"))
	}
	if existing, exists := c.res.Classes[synthName]; exists {
		return c.classType(existing)
	}
	var fields []*FieldInfo
	fieldMap := make(map[string]*FieldInfo)
	for _, f := range cls.Fields {
		keep := keySet[f.Name]
		if !isPick {
			keep = !keep
		}
		if !keep {
			continue
		}
		nf := &FieldInfo{
			Index:      len(fields),
			Name:       f.Name,
			Type:       f.Type,
			IsConst:    f.IsConst,
			Visibility: ast.VisPublic,
			OwnerClass: synthName,
		}
		fields = append(fields, nf)
		fieldMap[nf.Name] = nf
	}
	info := c.registerSynthClass(synthName, fields, fieldMap, ref.Pos)
	return c.classType(info)
}

func (c *Checker) resolveIntersectTypeRef(ref *ast.TypeRef, aliasName string) *Type {
	var parts []*ClassInfo
	var names []string
	for _, part := range ref.Intersect {
		pt := c.resolveTypeRef(part)
		clsName := pt.BaseClassName()
		cls, ok := c.res.Classes[clsName]
		if !ok || cls == nil {
			c.errorf(part.Pos, "type intersection '&' requires user-defined classes, got %s", pt)
			return TypeInvalid
		}
		parts = append(parts, cls)
		names = append(names, cls.Name)
	}
	synthName := aliasName
	if synthName == "" {
		synthName = "Intersect__" + strings.Join(names, "_")
	}
	if existing, exists := c.res.Classes[synthName]; exists {
		return c.classType(existing)
	}
	var fields []*FieldInfo
	fieldMap := make(map[string]*FieldInfo)
	for _, cls := range parts {
		for _, f := range cls.Fields {
			if prev, dup := fieldMap[f.Name]; dup {
				if !prev.Type.Equal(f.Type) {
					c.errorf(ref.Pos, "conflicting field %q in intersection type (%s vs %s)", f.Name, prev.Type, f.Type)
					return TypeInvalid
				}
				continue
			}
			nf := &FieldInfo{
				Index:      len(fields),
				Name:       f.Name,
				Type:       f.Type,
				IsConst:    f.IsConst,
				Visibility: ast.VisPublic,
				OwnerClass: synthName,
			}
			fields = append(fields, nf)
			fieldMap[nf.Name] = nf
		}
	}
	info := c.registerSynthClass(synthName, fields, fieldMap, ref.Pos)
	return c.classType(info)
}

func (c *Checker) registerSynthClass(name string, fields []*FieldInfo, fieldMap map[string]*FieldInfo, pos token.Pos) *ClassInfo {
	info := &ClassInfo{
		Name:               name,
		DisplayName:        name,
		TypeID:             c.nextTypeID,
		Decl:               &ast.ClassDecl{Name: name, Pos: pos},
		OwnFields:          fields,
		Fields:             fields,
		FieldMap:           fieldMap,
		OwnMethods:         make(map[string]*CheckedFunc),
		Methods:            make(map[string]*CheckedFunc),
		OwnMethodOverloads: make(map[string][]*CheckedFunc),
		MethodOverloads:    make(map[string][]*CheckedFunc),
		Getters:            make(map[string]*CheckedFunc),
		Setters:            make(map[string]*CheckedFunc),
	}
	c.nextTypeID++
	c.res.Classes[name] = info
	c.res.ClassOrder = append(c.res.ClassOrder, info)
	c.recordSymbol("class", name, ClassOf(name), pos)
	return info
}

func (c *Checker) checkIsExpr(e *ast.IsExpr) *Type {
	valType := c.checkExpr(e.Expr)
	targetType := c.resolveTypeRef(e.Type)
	if valType.Kind == KindInvalid || targetType.Kind == KindInvalid {
		return TypeBool
	}
	c.res.IsTargetTypes[e] = targetType
	if valType.Kind == KindUnion {
		if valType.UnionMemberIndex(targetType) < 0 {
			c.errorf(e.Pos, "type %s is not a member of union type %s", targetType, valType)
		}
	}
	return TypeBool
}

func (c *Checker) checkOutStmt(s *ast.OutStmt) {
	if s.Body != nil {
		c.checkScopedBlock(s.Body)
	} else if s.Expr != nil {
		c.checkExpr(s.Expr)
	}
}

func (c *Checker) checkWithHookMethod(call *ast.CallExpr, objType *Type, methodName string) (*Type, bool) {
	if methodName != "add_init" && methodName != "add_deinit" {
		return nil, false
	}
	if len(call.Args) != 1 {
		c.errorf(call.Pos, ".%s() expects 1 callback lambda argument, got %d", methodName, len(call.Args))
		return objType, true
	}
	lam, isLam := call.Args[0].(*ast.LambdaExpr)
	if !isLam {
		c.errorf(call.Args[0].NodePos(), ".%s() expects a lambda argument (e.g. () => { ... } or r => { ... })", methodName)
		return objType, true
	}
	var paramTypes []*Type
	if len(lam.Params) == 1 || (lam.ImplicitIt && lambdaUsesIt(lam)) {
		paramTypes = []*Type{objType}
	} else if len(lam.Params) > 1 {
		c.errorf(lam.Pos, ".%s() lambda takes 0 or 1 parameter, got %d", methodName, len(lam.Params))
		return objType, true
	}
	linfo, _ := c.checkLambda(lam, paramTypes, nil, true)
	c.setCallTarget(call, &CallTarget{
		Kind:        CallWithHook,
		BuiltinName: methodName,
		Lambda:      linfo,
	})
	return objType, true
}

func (c *Checker) checkWhenErrorMethod(call *ast.CallExpr, objType *Type) (*Type, bool) {
	errFilter := ""
	if len(call.TypeArgs) > 1 {
		c.errorf(call.Pos, ".when_error expects at most 1 error type argument, got %d", len(call.TypeArgs))
		return objType, true
	}
	if len(call.TypeArgs) == 1 {
		errFilter = call.TypeArgs[0].Name
	}
	if len(call.Args) != 1 {
		c.errorf(call.Pos, ".when_error() expects 1 handler lambda argument, got %d", len(call.Args))
		return objType, true
	}
	lam, isLam := call.Args[0].(*ast.LambdaExpr)
	if !isLam {
		c.errorf(call.Args[0].NodePos(), ".when_error() expects a lambda handler (e.g. err => fallback)")
		return objType, true
	}
	tErr := ClassOf("Error")
	var paramTypes []*Type
	if len(lam.Params) == 1 || (lam.ImplicitIt && lambdaUsesIt(lam)) {
		paramTypes = []*Type{tErr}
	} else if len(lam.Params) > 1 {
		c.errorf(lam.Pos, ".when_error() lambda takes 0 or 1 (Error) parameter, got %d", len(lam.Params))
		return objType, true
	}
	linfo, _ := c.checkLambda(lam, paramTypes, objType, true)
	if linfo != nil && linfo.ReturnType != nil && objType.Kind != KindInvalid && objType.Kind != KindNil {
		if !c.isAssignable(objType, linfo.ReturnType) {
			c.errorf(lam.Pos, ".when_error() handler returns %s, expected %s", linfo.ReturnType, objType)
		}
	}
	c.setCallTarget(call, &CallTarget{
		Kind:        CallWhenError,
		BuiltinName: errFilter,
		Lambda:      linfo,
	})
	return objType, true
}

// Fixed-width numeric type lookup and cast helpers
func lookupFixedNumericType(name string) (*Type, bool) {
	switch name {
	case "int4":
		return TypeInt4, true
	case "int8":
		return TypeInt8, true
	case "int16":
		return TypeInt16, true
	case "int32":
		return TypeInt32, true
	case "int64":
		return TypeInt64, true
	case "uint":
		return TypeUint, true
	case "uint4":
		return TypeUint4, true
	case "uint8":
		return TypeUint8, true
	case "uint16":
		return TypeUint16, true
	case "uint32":
		return TypeUint32, true
	case "uint64":
		return TypeUint64, true
	case "float32":
		return TypeFloat32, true
	case "float64":
		return TypeFloat64, true
	}
	return nil, false
}

func (c *Checker) checkFixedWidthCast(call *ast.CallExpr, name string, argTypes []*Type) (*Type, bool) {
	target, ok := lookupFixedNumericType(name)
	if !ok {
		return nil, false
	}
	c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: name})
	if len(argTypes) != 1 {
		c.errorf(call.Pos, "%s() expects 1 numeric argument, got %d", name, len(argTypes))
		return target, true
	}
	if argTypes[0].Kind != KindInvalid && !argTypes[0].IsNumeric() && argTypes[0].Kind != KindBool {
		c.errorf(call.Pos, "%s() cannot convert %s", name, argTypes[0])
	}
	return target, true
}

func isIntLiteralExpr(e ast.Expr) bool {
	switch x := e.(type) {
	case *ast.IntLit:
		return true
	case *ast.UnaryExpr:
		if x.Op == token.SUB || x.Op == token.ADD {
			_, ok := x.Operand.(*ast.IntLit)
			return ok
		}
	}
	return false
}

func isFloatLiteralExpr(e ast.Expr) bool {
	switch x := e.(type) {
	case *ast.FloatLit:
		return true
	case *ast.UnaryExpr:
		if x.Op == token.SUB || x.Op == token.ADD {
			_, ok := x.Operand.(*ast.FloatLit)
			return ok
		}
	}
	return false
}

func (c *Checker) coerceNumericPair(left ast.Expr, lt *Type, right ast.Expr, rt *Type) (*Type, *Type) {
	if lt.Equal(rt) {
		return lt, rt
	}
	if lt.Kind == KindInt && rt.Kind == KindInt {
		if isIntLiteralExpr(right) && !isIntLiteralExpr(left) {
			c.retypeNumericLit(right, lt)
			return lt, lt
		}
		if isIntLiteralExpr(left) && !isIntLiteralExpr(right) {
			c.retypeNumericLit(left, rt)
			return rt, rt
		}
	}
	if lt.Kind == KindFloat && rt.Kind == KindFloat {
		if isFloatLiteralExpr(right) && !isFloatLiteralExpr(left) {
			c.retypeNumericLit(right, lt)
			return lt, lt
		}
		if isFloatLiteralExpr(left) && !isFloatLiteralExpr(right) {
			c.retypeNumericLit(left, rt)
			return rt, rt
		}
	}
	return lt, rt
}

func (c *Checker) retypeNumericLit(e ast.Expr, target *Type) {
	c.setExprType(e, target)
	if u, ok := e.(*ast.UnaryExpr); ok {
		c.setExprType(u.Operand, target)
	}
}

func lambdaUsesIt(lam *ast.LambdaExpr) bool {
	if lam == nil || !lam.ImplicitIt {
		return false
	}
	return strings.Contains(lam.String(), "it")
}

func (c *Checker) tryCoerceArgLiteral(target *Type, arg ast.Expr, got *Type) bool {
	if target == nil || got == nil {
		return false
	}
	if target.Kind == KindInt && got.Kind == KindInt && isIntLiteralExpr(arg) {
		c.retypeNumericLit(arg, target)
		return true
	}
	if target.Kind == KindFloat && got.Kind == KindFloat && isFloatLiteralExpr(arg) {
		c.retypeNumericLit(arg, target)
		return true
	}
	return false
}
