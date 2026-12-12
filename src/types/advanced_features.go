package types

import (
	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// External / hardware / OS errors that no user function can statically guarantee absent.
var unpreventableErrors = map[string]bool{
	"OutOfMemoryError":   true,
	"IoError":            true,
	"NetworkError":       true,
	"OsError":            true,
	"SystemError":        true,
	"StackOverflowError": true,
}

func (c *Checker) checkAssertStmt(s *ast.AssertStmt) {
	ct := c.checkExpr(s.Cond)
	if ct.Kind != KindBool && ct.Kind != KindInvalid {
		c.errorf(s.Cond.NodePos(), "assert condition must be bool, got %s", ct)
	}
	if s.Message != nil {
		mt := c.checkExpr(s.Message)
		if mt.Kind != KindString && mt.Kind != KindInvalid {
			c.errorf(s.Message.NodePos(), "assert message must be string, got %s", mt)
		}
	}
	// Propagate static non-zero facts into current scope (`assert d != 0`, `assert d > 0`, `assert d < 0`)
	c.recordNonZeroFromCond(s.Cond, c.curScope)
}

func (c *Checker) recordNonZeroFromCond(cond ast.Expr, sc *scope) {
	if cond == nil || sc == nil {
		return
	}
	bin, ok := cond.(*ast.BinaryExpr)
	if !ok {
		return
	}
	if bin.Op == token.AND {
		c.recordNonZeroFromCond(bin.Left, sc)
		c.recordNonZeroFromCond(bin.Right, sc)
		return
	}
	isZeroLit := func(e ast.Expr) bool {
		if il, ok := e.(*ast.IntLit); ok && il.Value == 0 {
			return true
		}
		if fl, ok := e.(*ast.FloatLit); ok && fl.Value == 0.0 {
			return true
		}
		return false
	}
	var varName string
	switch bin.Op {
	case token.NEQ, token.GT, token.LT:
		if id, ok := bin.Left.(*ast.IdentExpr); ok && isZeroLit(bin.Right) {
			varName = id.Name
		} else if id, ok := bin.Right.(*ast.IdentExpr); ok && isZeroLit(bin.Left) {
			varName = id.Name
		}
	}
	if varName != "" {
		if sc.nonZeroVars == nil {
			sc.nonZeroVars = make(map[string]bool)
		}
		sc.nonZeroVars[varName] = true
	}
}

func (c *Checker) recordNonZeroFromEarlyExitIf(s *ast.IfStmt) {
	if s == nil || s.Then == nil || !blockAlwaysExits(s.Then) {
		return
	}
	bin, ok := s.Cond.(*ast.BinaryExpr)
	if !ok || bin.Op != token.EQ {
		return
	}
	isZeroLit := func(e ast.Expr) bool {
		if il, ok := e.(*ast.IntLit); ok && il.Value == 0 {
			return true
		}
		if fl, ok := e.(*ast.FloatLit); ok && fl.Value == 0.0 {
			return true
		}
		return false
	}
	var varName string
	if id, ok := bin.Left.(*ast.IdentExpr); ok && isZeroLit(bin.Right) {
		varName = id.Name
	} else if id, ok := bin.Right.(*ast.IdentExpr); ok && isZeroLit(bin.Left) {
		varName = id.Name
	}
	if varName != "" {
		if c.curScope.nonZeroVars == nil {
			c.curScope.nonZeroVars = make(map[string]bool)
		}
		c.curScope.nonZeroVars[varName] = true
	}
}

func blockAlwaysExits(b *ast.BlockStmt) bool {
	if b == nil {
		return false
	}
	for _, s := range b.Stmts {
		switch s.(type) {
		case *ast.ReturnStmt, *ast.ThrowStmt, *ast.BreakStmt, *ast.ContinueStmt:
			return true
		}
	}
	return false
}

func (c *Checker) isVarProvenNonZero(name string) bool {
	for cur := c.curScope; cur != nil; cur = cur.parent {
		if cur.nonZeroVars != nil && cur.nonZeroVars[name] {
			return true
		}
	}
	return false
}

func (c *Checker) checkNoErrorStmt(s *ast.NoErrorStmt) {
	if s.Cond != nil {
		ct := c.checkExpr(s.Cond)
		if ct.Kind == KindString && s.Message == nil {
			s.Message = s.Cond
			s.Cond = nil
		} else {
			if ct.Kind != KindBool && ct.Kind != KindInvalid {
				c.errorf(s.Cond.NodePos(), "'no' guard condition must be bool, got %s", ct)
			}
			c.recordNonZeroFromCond(s.Cond, c.curScope)
		}
	}
	if s.Message != nil {
		mt := c.checkExpr(s.Message)
		if mt.Kind != KindString && mt.Kind != KindInvalid {
			c.errorf(s.Message.NodePos(), "'no' message must be string, got %s", mt)
		}
	}
	for _, name := range s.ErrorNames {
		if unpreventableErrors[name] {
			c.errorf(s.Pos, "cannot guarantee 'no %s': external, OS, I/O, or out-of-memory errors cannot be statically prevented", name)
			continue
		}
		if c.curScope.noErrors == nil {
			c.curScope.noErrors = make(map[string]token.Pos)
		}
		c.curScope.noErrors[name] = s.Pos
	}
}

func (c *Checker) isErrorForbidden(errName string) bool {
	for cur := c.curScope; cur != nil; cur = cur.parent {
		if cur.noErrors != nil {
			if _, ok := cur.noErrors[errName]; ok {
				return true
			}
		}
	}
	return false
}

func (c *Checker) isExprProvenNonZero(e ast.Expr) bool {
	switch ex := e.(type) {
	case *ast.IntLit:
		return ex.Value != 0
	case *ast.FloatLit:
		return ex.Value != 0.0
	case *ast.IdentExpr:
		return c.isVarProvenNonZero(ex.Name)
	}
	return false
}

func (c *Checker) checkDivByZeroGuarantee(pos token.Pos, op token.TokenType, right ast.Expr) {
	if op != token.DIV && op != token.MOD && op != token.FLOOR_DIV {
		return
	}
	if !c.isErrorForbidden("DivideByZeroError") {
		return
	}
	if c.isExprProvenNonZero(right) {
		return
	}
	c.errorf(pos, "violates 'no DivideByZeroError' guarantee: divisor is not proven non-zero (guard with 'assert d != 0' or 'if d == 0 { return }')")
}

func (c *Checker) checkVisibility(pos token.Pos, vis ast.Visibility, ownerClassName, kind, memberName string) {
	if vis == ast.VisPublic || ownerClassName == "" {
		return
	}
	var curClsName string
	if c.curFunc != nil && c.curFunc.OwnerClass != nil {
		curClsName = c.curFunc.OwnerClass.Name
	}
	if vis == ast.VisPrivate {
		if curClsName != ownerClassName {
			c.errorf(pos, "cannot access private %s %s.%s outside class %s", kind, ownerClassName, memberName, ownerClassName)
		}
		return
	}
	if vis == ast.VisProtected {
		if curClsName == "" || !c.isClassSubtype(curClsName, ownerClassName) {
			c.errorf(pos, "cannot access protected %s %s.%s outside class %s or its subclasses", kind, ownerClassName, memberName, ownerClassName)
		}
	}
}

func (c *Checker) settleFlowsInExpr(expr ast.Expr) {
	switch e := expr.(type) {
	case *ast.IdentExpr:
		c.markFlowSettled(e)
	case *ast.TupleExpr:
		for _, el := range e.Elements {
			c.settleFlowsInExpr(el)
		}
	case *ast.ListLit:
		for _, el := range e.Elements {
			c.settleFlowsInExpr(el)
		}
	case *ast.CallExpr:
		for _, a := range e.Args {
			c.settleFlowsInExpr(a)
		}
	}
}

func (c *Checker) checkFlowAggCall(call *ast.CallExpr, objExpr ast.Expr, objType *Type, method string, argTypes []*Type) (*Type, bool) {
	if method != "wait_all" && method != "down_all" && method != "wait_any" {
		return nil, false
	}
	// 1. Tuple of upflows: `(f1, f2, f3).wait_all()` / `(f1, f2, f3).down_all()`
	if objType.Kind == KindTuple && len(objType.Params) > 0 {
		allFlows := true
		resElems := make([]*Type, len(objType.Params))
		for i, pt := range objType.Params {
			if pt.Kind != KindFlow {
				allFlows = false
				break
			}
			resElems[i] = pt.Elem
		}
		if allFlows {
			if len(argTypes) != 0 {
				c.errorf(call.Pos, "%s.%s() takes no arguments", objType, method)
			}
			c.settleFlowsInExpr(objExpr)
			c.setCallTarget(call, &CallTarget{Kind: CallFlowAgg, BuiltinName: "tuple_" + method})
			if method == "down_all" {
				return TupleOf(resElems), true
			}
			if method == "wait_any" {
				return TypeInt, true
			}
			return TypeNil, true
		}
	}
	// 2. List of upflows: `[f1, f2, f3].wait_all()` / `.down_all()` / `.wait_any()`
	if le := objType.BaseListElem(); le != nil && le.Kind == KindFlow {
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "[%s].%s() takes no arguments", le, method)
		}
		c.settleFlowsInExpr(objExpr)
		c.setCallTarget(call, &CallTarget{Kind: CallFlowAgg, BuiltinName: "list_" + method, ListElem: le.Elem})
		if method == "down_all" {
			return ListOf(le.Elem), true
		}
		if method == "wait_any" {
			return TypeInt, true
		}
		return TypeNil, true
	}
	// 3. Set of upflows: `set(f1, f2, f3).wait_all()` / `.down_all()`
	if se := objType.BaseSetElem(); se != nil && se.Kind == KindFlow {
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "Set<%s>.%s() takes no arguments", se, method)
		}
		c.settleFlowsInExpr(objExpr)
		c.setCallTarget(call, &CallTarget{Kind: CallFlowAgg, BuiltinName: "set_" + method, ListElem: se.Elem})
		if method == "down_all" {
			return ListOf(se.Elem), true
		}
		if method == "wait_any" {
			return TypeInt, true
		}
		return TypeNil, true
	}
	return nil, false
}

func (c *Checker) checkSetMethod(call *ast.CallExpr, setType *Type, method string, argTypes []*Type) *Type {
	elem := setType.BaseSetElem()
	switch method {
	case "add":
		if len(argTypes) != 1 || !c.isAssignable(elem, argTypes[0]) {
			c.errorf(call.Pos, "%s.add() expects 1 argument of type %s", setType, elem)
		}
		if elem.Kind == KindFlow && len(call.Args) == 1 {
			c.markFlowSettled(call.Args[0])
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetMethod, BuiltinName: "add", ListElem: elem})
		return setType
	case "has":
		if len(argTypes) != 1 || !c.isAssignable(elem, argTypes[0]) {
			c.errorf(call.Pos, "%s.has() expects 1 argument of type %s", setType, elem)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetMethod, BuiltinName: "has", ListElem: elem})
		return TypeBool
	case "remove":
		if len(argTypes) != 1 || !c.isAssignable(elem, argTypes[0]) {
			c.errorf(call.Pos, "%s.remove() expects 1 argument of type %s", setType, elem)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetMethod, BuiltinName: "remove", ListElem: elem})
		return TypeBool
	case "len":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.len() takes no arguments", setType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetMethod, BuiltinName: "len", ListElem: elem})
		return TypeInt
	case "to_list":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "%s.to_list() takes no arguments", setType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetMethod, BuiltinName: "to_list", ListElem: elem})
		return ListOf(elem)
	default:
		c.errorf(call.Pos, "Set type %s has no method %s", setType, method)
		return TypeInvalid
	}
}

func (c *Checker) checkPoolChainCall(call *ast.CallExpr, poolClass, method string) (*Type, bool) {
	if method != "map" && method != "for_each" {
		return nil, false
	}
	if len(call.Args) != 2 {
		c.errorf(call.Pos, "%s.%s(list, lambda) expects 2 arguments", poolClass, method)
		return TypeInvalid, true
	}
	listType := c.checkExpr(call.Args[0])
	elemType := listType.BaseListElem()
	if elemType == nil {
		if listType.Kind != KindInvalid {
			c.errorf(call.Args[0].NodePos(), "%s.%s() first argument must be a list, got %s", poolClass, method, listType)
		}
		return TypeInvalid, true
	}
	lam, ok := call.Args[1].(*ast.LambdaExpr)
	if !ok {
		c.errorf(call.Args[1].NodePos(), "%s.%s() second argument must be a lambda (e.g. { it * 2 })", poolClass, method)
		return TypeInvalid, true
	}
	var expRet *Type
	if method == "for_each" {
		expRet = TypeNil
	}
	info, _ := c.checkLambda(lam, []*Type{elemType}, expRet, false)
	c.setCallTarget(call, &CallTarget{
		Kind:        CallPoolChain,
		BuiltinName: poolClass + "." + method,
		ListElem:    elemType,
		Lambda:      info,
	})
	if method == "for_each" {
		return TypeNil, true
	}
	return ListOf(info.ReturnType), true
}

func (c *Checker) checkAtomicPrimMethod(call *ast.CallExpr, method string, argTypes []*Type) (*Type, bool) {
	switch method {
	case "load", "get", "inc", "dec":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "atomic.%s() takes no arguments", method)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallAtomicPrimMethod, BuiltinName: method})
		return TypeInt, true
	case "swap":
		if len(argTypes) != 1 || argTypes[0].Kind != KindInt {
			c.errorf(call.Pos, "atomic.swap() expects 1 int argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallAtomicPrimMethod, BuiltinName: "swap"})
		return TypeInt, true
	case "cas":
		if len(argTypes) != 2 || argTypes[0].Kind != KindInt || argTypes[1].Kind != KindInt {
			c.errorf(call.Pos, "atomic.cas(expected, desired) expects 2 int arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallAtomicPrimMethod, BuiltinName: "cas"})
		return TypeBool, true
	case "add", "sub", "store":
		if len(argTypes) != 1 || argTypes[0].Kind != KindInt {
			c.errorf(call.Pos, "atomic.%s() expects 1 int argument", method)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallAtomicPrimMethod, BuiltinName: method})
		return TypeInt, true
	}
	return nil, false
}

func (c *Checker) checkWatchMethod(call *ast.CallExpr, elemType *Type, method string) (*Type, bool) {
	switch method {
	case "subscribe":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "watch.subscribe() expects 1 lambda callback")
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "watch.subscribe() requires a lambda (e.g. { old, new => ... } or { it => ... })")
			return TypeInvalid, true
		}
		var expParams []*Type
		if lam.ImplicitIt || len(lam.Params) == 1 {
			expParams = []*Type{elemType}
		} else {
			expParams = []*Type{elemType, elemType}
		}
		info, _ := c.checkLambda(lam, expParams, TypeNil, false)
		c.setCallTarget(call, &CallTarget{Kind: CallWatchMethod, BuiltinName: "subscribe", ListElem: elemType, Lambda: info})
		return TypeNil, true
	case "unsubscribe_all":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "watch.unsubscribe_all() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallWatchMethod, BuiltinName: "unsubscribe_all", ListElem: elemType})
		return TypeNil, true
	case "subscriber_count":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "watch.subscriber_count() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallWatchMethod, BuiltinName: "subscriber_count", ListElem: elemType})
		return TypeInt, true
	case "stream":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "watch.stream() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallStreamStage, BuiltinName: "stream", ListElem: elemType})
		return StreamOf(elemType), true
	}
	return nil, false
}
