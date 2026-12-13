package types

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

func isValidMapKeyType(t *Type) bool {
	if t == nil || t.Kind == KindInvalid || t.Kind == KindWildcard {
		return true
	}
	return t.Kind == KindString || t.Kind == KindInt || t.Kind == KindByte || t.Kind == KindBool
}

func (c *Checker) checkMapLit(e *ast.MapLit, expected *Type) *Type {
	if len(e.Entries) == 0 {
		if expected != nil {
			if k, v := expected.BaseMapTypes(); k != nil && v != nil && k.Kind != KindWildcard && v.Kind != KindWildcard {
				return c.setExprType(e, MapOf(k, v))
			}
		}
		c.errorf(e.Pos, "cannot infer key/value types of empty map literal '{}'; annotate as Map<K, V> or use Map<K, V>()")
		return c.setExprType(e, TypeInvalid)
	}
	var expK, expV *Type
	if expected != nil {
		expK, expV = expected.BaseMapTypes()
		if expK != nil && expK.Kind == KindWildcard {
			expK = nil
		}
		if expV != nil && expV.Kind == KindWildcard {
			expV = nil
		}
	}
	var firstK, firstV *Type
	for i, ent := range e.Entries {
		var kt, vt *Type
		if ent.IsSpread {
			st := c.checkExpr(ent.Value)
			sk, sv := st.BaseMapTypes()
			if sk == nil || sv == nil {
				if st.Kind != KindInvalid {
					c.errorf(ent.Value.NodePos(), "map spread '...' requires a Map, got %s", st)
				}
				kt, vt = TypeInvalid, TypeInvalid
			} else {
				kt, vt = sk, sv
			}
		} else {
			kt = c.checkExprWithExpected(ent.Key, expK)
			vt = c.checkExprWithExpected(ent.Value, expV)
		}
		if i == 0 {
			firstK, firstV = kt, vt
			if expK != nil && c.isAssignable(expK, firstK) {
				firstK = expK
			}
			if expV != nil && c.isAssignable(expV, firstV) {
				firstV = expV
			}
			if !isValidMapKeyType(firstK) {
				pos := e.Pos
				if ent.Key != nil {
					pos = ent.Key.NodePos()
				}
				c.errorf(pos, "Map key type must be string, int, byte, or bool, got %s", firstK)
			}
			continue
		}
		if !c.isAssignable(firstK, kt) {
			pos := e.Pos
			if ent.Key != nil {
				pos = ent.Key.NodePos()
			} else if ent.Value != nil {
				pos = ent.Value.NodePos()
			}
			c.errorf(pos, "map entry %d key has type %s, expected %s", i, kt, firstK)
		}
		if !c.isAssignable(firstV, vt) {
			if expV == nil {
				if lub := c.commonSupertype(firstV, vt); lub != nil {
					firstV = lub
					continue
				}
			}
			c.errorf(ent.Value.NodePos(), "map entry %d value has type %s, expected %s", i, vt, firstV)
		}
	}
	if firstK == nil || firstV == nil || firstK.Kind == KindInvalid || firstV.Kind == KindInvalid {
		return c.setExprType(e, TypeInvalid)
	}
	return c.setExprType(e, MapOf(firstK, firstV))
}

func (c *Checker) checkNotFrozenTarget(expr ast.Expr, pos token.Pos, opDesc string) {
	cur := expr
	for {
		if t := c.res.ExprTypes[cur]; t != nil && t.IsFrozenType() {
			c.errorDiag("E_FROZEN_MUT", pos, fmt.Sprintf("cannot mutate frozen type %s (%s)", t, opDesc), "make a mutable copy before mutating", token.Pos{}, "")
			return
		}
		switch e := cur.(type) {
		case *ast.IdentExpr:
			if entry, ok := c.curScope.lookup(e.Name); ok && entry.typ.IsFrozenType() {
				c.errorDiag("E_FROZEN_MUT", pos, fmt.Sprintf("cannot mutate frozen type %s (%s)", entry.typ, opDesc), "make a mutable copy before mutating", token.Pos{}, "")
			}
			return
		case *ast.FieldAccessExpr:
			cur = e.Object
		case *ast.IndexExpr:
			cur = e.Object
		default:
			return
		}
	}
}

func (c *Checker) checkMapMethod(call *ast.CallExpr, mapType *Type, method string, argTypes []*Type) *Type {
	kType, vType := mapType.BaseMapTypes()
	if fa, ok := call.Callee.(*ast.FieldAccessExpr); ok && (method == "set" || method == "delete" || method == "take" || method == "clear") {
		c.checkNotFrozenTarget(fa.Object, call.Pos, method+"()")
	}
	switch method {
	case "set":
		if len(argTypes) != 2 || !c.isAssignable(kType, argTypes[0]) || !c.isAssignable(vType, argTypes[1]) {
			c.errorf(call.Pos, "%s.set() expects (%s, %s)", mapType, kType, vType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "set", MapKey: kType, MapVal: vType})
		return MapOf(kType, vType)
	case "get":
		if len(argTypes) != 1 || !c.isAssignable(kType, argTypes[0]) {
			c.errorf(call.Pos, "%s.get() expects 1 argument of type %s", mapType, kType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "get", MapKey: kType, MapVal: vType})
		return vType
	case "getOr", "get_or":
		if len(argTypes) != 2 || !c.isAssignable(kType, argTypes[0]) || !c.isAssignable(vType, argTypes[1]) {
			c.errorf(call.Pos, "%s.getOr() expects (%s, %s)", mapType, kType, vType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "get_or", MapKey: kType, MapVal: vType})
		return vType
	case "has":
		if len(argTypes) != 1 || !c.isAssignable(kType, argTypes[0]) {
			c.errorf(call.Pos, "%s.has() expects 1 argument of type %s", mapType, kType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "has", MapKey: kType, MapVal: vType})
		return TypeBool
	case "delete":
		if len(argTypes) != 1 || !c.isAssignable(kType, argTypes[0]) {
			c.errorf(call.Pos, "%s.delete() expects 1 argument of type %s", mapType, kType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "delete", MapKey: kType, MapVal: vType})
		return TypeBool
	case "take":
		if len(argTypes) != 1 || !c.isAssignable(kType, argTypes[0]) {
			c.errorf(call.Pos, "%s.take() expects 1 argument of type %s", mapType, kType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "take", MapKey: kType, MapVal: vType})
		if vType.Kind != KindOptional && (vType.IsHeapHandle() || vType.Kind == KindString) {
			return OptionalOf(vType)
		}
		return vType
	case "len":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.len() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "len", MapKey: kType, MapVal: vType})
		return TypeInt
	case "cap":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.cap() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "cap", MapKey: kType, MapVal: vType})
		return TypeInt
	case "isEmpty", "is_empty":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.isEmpty() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "is_empty", MapKey: kType, MapVal: vType})
		return TypeBool
	case "clear":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.clear() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "clear", MapKey: kType, MapVal: vType})
		return TypeNil
	case "keys":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.keys() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "keys", MapKey: kType, MapVal: vType})
		return ListOf(kType)
	case "values":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.values() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "values", MapKey: kType, MapVal: vType})
		return ListOf(vType)
	case "clone":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.clone() takes no arguments", mapType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapMethod, BuiltinName: "clone", MapKey: kType, MapVal: vType})
		return MapOf(kType, vType)
	default:
		c.errorf(call.Pos, "map type %s has no method %s", mapType, method)
		return TypeInvalid
	}
}

func (c *Checker) checkLambda(lam *ast.LambdaExpr, expectedParams []*Type, expectedRet *Type, inlineOnly bool) (*LambdaCheckInfo, *Type) {
	var paramNames []string
	var paramTypes []*Type

	if lam.ImplicitIt {
		if len(expectedParams) == 0 {
			paramNames = nil
			paramTypes = nil
		} else {
			paramNames = []string{"it"}
			paramTypes = []*Type{expectedParams[0]}
		}
	} else {
		for i, p := range lam.Params {
			paramNames = append(paramNames, p.Name)
			if p.Type != nil {
				paramTypes = append(paramTypes, c.resolveTypeRef(p.Type))
			} else if i < len(expectedParams) && expectedParams[i] != nil {
				paramTypes = append(paramTypes, expectedParams[i])
			} else {
				c.errorf(p.Pos, "cannot infer type of lambda parameter %s; add a type annotation", p.Name)
				paramTypes = append(paramTypes, TypeInvalid)
			}
		}
	}

	prevScope := c.curScope
	prevFunc := c.curFunc
	prevReturns := c.returnSeen

	if inlineOnly {
		c.curScope = newScope(prevScope)
	} else {
		// Standalone function-pointer lambda has its own lexical scope
		c.curScope = newScope(nil)
	}
	for i, name := range paramNames {
		c.curScope.vars[name] = &varEntry{typ: paramTypes[i], isConst: false, pos: lam.Pos}
	}

	var retType *Type
	if lam.BodyExpr != nil {
		retType = c.checkExprWithExpected(lam.BodyExpr, expectedRet)
	} else if lam.BodyBlock != nil {
		synthFunc := &CheckedFunc{
			SourceName:     "<lambda>",
			ReturnType:     expectedRet,
			TypeParamSubst: c.typeParamSubst,
			ExprTypes:      make(map[ast.Expr]*Type),
			VarDecls:       make(map[*ast.AssignStmt]bool),
			VarTypes:       make(map[ast.Node]*Type),
			CallInfo:       make(map[*ast.CallExpr]*CallTarget),
		}
		if prevFunc != nil {
			synthFunc.ExprTypes = prevFunc.ExprTypes
			synthFunc.VarDecls = prevFunc.VarDecls
			synthFunc.VarTypes = prevFunc.VarTypes
			synthFunc.CallInfo = prevFunc.CallInfo
		}
		c.curFunc = synthFunc
		c.returnSeen = nil
		stmts := lam.BodyBlock.Stmts
		for i, st := range stmts {
			if i == len(stmts)-1 {
				if es, ok := st.(*ast.ExprStmt); ok && len(c.returnSeen) == 0 && (expectedRet == nil || expectedRet.Kind != KindNil) {
					et := c.checkExprWithExpected(es.Expr, expectedRet)
					if et.Kind != KindNil {
						c.returnSeen = append(c.returnSeen, et)
					}
					continue
				}
			}
			c.checkStmt(st)
		}
		if expectedRet != nil {
			retType = expectedRet
		} else if len(c.returnSeen) > 0 {
			retType = c.returnSeen[0]
		} else {
			retType = TypeNil
		}
	} else {
		retType = TypeNil
	}

	c.curScope = prevScope
	c.curFunc = prevFunc
	c.returnSeen = prevReturns

	info := &LambdaCheckInfo{
		Expr:       lam,
		ParamNames: paramNames,
		ParamTypes: paramTypes,
		ReturnType: retType,
		InlineOnly: inlineOnly,
	}
	c.res.Lambdas[lam] = info
	ft := FuncOf(paramTypes, retType)
	c.setExprType(lam, ft)
	return info, ft
}

func (c *Checker) checkListChainCall(call *ast.CallExpr, elemType *Type, method string) (*Type, bool) {
	switch method {
	case "map", "filter", "for_each", "any", "all", "count_where":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "[%s].%s() expects 1 lambda argument", elemType, method)
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "[%s].%s() requires a lambda expression (e.g. { it * 2 })", elemType, method)
			return TypeInvalid, true
		}
		var expRet *Type
		switch method {
		case "filter", "any", "all", "count_where":
			expRet = TypeBool
		case "for_each":
			expRet = TypeNil
		}
		info, _ := c.checkLambda(lam, []*Type{elemType}, expRet, true)
		if (method == "filter" || method == "any" || method == "all" || method == "count_where") && info.ReturnType.Kind != KindBool && info.ReturnType.Kind != KindInvalid {
			c.errorf(lam.Pos, "%s predicate must return bool, got %s", method, info.ReturnType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallListChain, BuiltinName: method, ListElem: elemType, Lambda: info})
		switch method {
		case "map":
			return ListOf(info.ReturnType), true
		case "filter":
			return ListOf(elemType), true
		case "for_each":
			return TypeNil, true
		case "any", "all":
			return TypeBool, true
		case "count_where":
			return TypeInt, true
		}
	case "flat_map":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "[%s].flat_map() expects 1 lambda argument", elemType)
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "[%s].flat_map() requires a lambda expression returning a list (e.g. { [it, it * 2] })", elemType)
			return TypeInvalid, true
		}
		info, _ := c.checkLambda(lam, []*Type{elemType}, nil, true)
		outElem := info.ReturnType.BaseListElem()
		if outElem == nil {
			if info.ReturnType.Kind != KindInvalid {
				c.errorf(lam.Pos, "flat_map() lambda must return a list, got %s", info.ReturnType)
			}
			return TypeInvalid, true
		}
		c.setCallTarget(call, &CallTarget{Kind: CallListChain, BuiltinName: "flat_map", ListElem: elemType, Lambda: info})
		return ListOf(outElem), true
	case "reduce":
		if len(call.Args) != 2 {
			c.errorf(call.Pos, "[%s].reduce(init, lambda) expects 2 arguments", elemType)
			return TypeInvalid, true
		}
		initType := c.checkExpr(call.Args[0])
		lam, ok := call.Args[1].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[1].NodePos(), "reduce() second argument must be a lambda (e.g. { acc, x => acc + x })")
			return TypeInvalid, true
		}
		info, _ := c.checkLambda(lam, []*Type{initType, elemType}, initType, true)
		if !c.isAssignable(initType, info.ReturnType) {
			c.errorf(lam.Pos, "reduce() lambda returns %s, expected accumulator type %s", info.ReturnType, initType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallListChain, BuiltinName: "reduce", ListElem: elemType, Lambda: info})
		return initType, true
	}
	return nil, false
}

func (c *Checker) checkFlowChainCall(call *ast.CallExpr, flowElem *Type, method string) (*Type, bool) {
	if fa, ok := call.Callee.(*ast.FieldAccessExpr); ok {
		switch method {
		case "then", "recover", "or_else", "down", "is_err", "error", "pipe_to":
			c.markFlowSettled(fa.Object)
		}
	}
	switch method {
	case "then":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "upflow.then() expects 1 lambda argument")
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "upflow.then() requires a lambda expression (e.g. .then { it * 2 })")
			return TypeInvalid, true
		}
		var expParams []*Type
		if flowElem != nil && flowElem.Kind != KindNil {
			expParams = []*Type{flowElem}
		}
		info, _ := c.checkLambda(lam, expParams, nil, true)
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "then", ListElem: flowElem, Lambda: info})
		return FlowOf(info.ReturnType), true

	case "recover":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "upflow.recover() expects 1 lambda argument")
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "upflow.recover() requires a lambda expression (e.g. .recover { -1 })")
			return TypeInvalid, true
		}
		info, _ := c.checkLambda(lam, []*Type{TypeString}, flowElem, true)
		if !c.isAssignable(flowElem, info.ReturnType) {
			c.errorf(lam.Pos, "upflow.recover() lambda returns %s, expected %s", info.ReturnType, flowElem)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "recover", ListElem: flowElem, Lambda: info})
		return FlowOf(flowElem), true

	case "or_else":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "upflow.or_else() expects 1 fallback value argument")
			return TypeInvalid, true
		}
		dt := c.checkExprWithExpected(call.Args[0], flowElem)
		if !c.isAssignable(flowElem, dt) {
			c.errorf(call.Args[0].NodePos(), "upflow.or_else() fallback expects %s, got %s", flowElem, dt)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "or_else", ListElem: flowElem})
		return flowElem, true

	case "down":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "upflow.down() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "down", ListElem: flowElem})
		return flowElem, true

	case "is_err":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "upflow.is_err() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "is_err", ListElem: flowElem})
		return TypeBool, true

	case "error":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "upflow.error() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "error", ListElem: flowElem})
		return TypeString, true

	case "pipe_to":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "upflow.pipe_to() expects 1 Pipe argument")
			return TypeInvalid, true
		}
		pt := c.checkExpr(call.Args[0])
		if pt.Kind != KindClass || pt.Name != "Pipe" {
			c.errorf(call.Args[0].NodePos(), "upflow.pipe_to() expects Pipe, got %s", pt)
		}
		if flowElem.Kind != KindInt && flowElem.Kind != KindInvalid {
			c.errorf(call.Pos, "upflow.pipe_to() currently requires upflow<int>, got upflow<%s>", flowElem)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowChain, BuiltinName: "pipe_to", ListElem: flowElem})
		return FlowOf(flowElem), true
	}
	return nil, false
}
