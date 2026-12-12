package types

import (
	"github.com/KennethanCeyer/up/src/ast"
)

func (c *Checker) checkQueryExpr(q *ast.QueryExpr) *Type {
	srcType := c.checkExpr(q.Source)
	elem := srcType.BaseListElem()
	if elem == nil {
		if srcType.Kind != KindInvalid {
			c.errorf(q.Source.NodePos(), "query 'from' source must be a list, got %s", srcType)
		}
		return TypeInvalid
	}

	prev := c.curScope
	c.curScope = newScope(prev)
	c.curScope.vars[q.VarName] = &varEntry{typ: elem, isConst: true, pos: q.Pos}
	c.recordSymbol("var", q.VarName, elem, q.Pos)

	for _, w := range q.Wheres {
		wt := c.checkExpr(w)
		if wt.Kind != KindBool && wt.Kind != KindInvalid {
			c.errorf(w.NodePos(), "query 'where' clause must be bool, got %s", wt)
		}
	}
	if q.OrderBy != nil {
		kt := c.checkExpr(q.OrderBy)
		if kt.Kind != KindInvalid && !kt.IsNumeric() && kt.Kind != KindString {
			c.errorf(q.OrderBy.NodePos(), "query 'orderby' key must be numeric or str, got %s", kt)
		}
	}
	if q.Skip != nil {
		st := c.checkExpr(q.Skip)
		if st.Kind != KindInt && st.Kind != KindInvalid {
			c.errorf(q.Skip.NodePos(), "query 'skip' count must be int, got %s", st)
		}
	}
	if q.Take != nil {
		tt := c.checkExpr(q.Take)
		if tt.Kind != KindInt && tt.Kind != KindInvalid {
			c.errorf(q.Take.NodePos(), "query 'take' count must be int, got %s", tt)
		}
	}

	var selType *Type = TypeInvalid
	if q.Select != nil {
		selType = c.checkExpr(q.Select)
	}
	c.curScope = prev
	if selType.Kind == KindInvalid {
		return TypeInvalid
	}
	return ListOf(selType)
}

func (c *Checker) checkLazyEntryMethod(call *ast.CallExpr, elemType *Type, method string) (*Type, bool) {
	if method != "lazy" {
		return nil, false
	}
	if len(call.Args) != 0 {
		c.errorf(call.Pos, ".lazy() takes no arguments, got %d", len(call.Args))
	}
	c.setCallTarget(call, &CallTarget{Kind: CallLazyStage, BuiltinName: "lazy", ListElem: elemType})
	return LazyOf(elemType), true
}

func (c *Checker) checkLazyMethod(call *ast.CallExpr, elemType *Type, method string) (*Type, bool) {
	switch method {
	case "filter":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.filter expects 1 predicate lambda")
			return LazyOf(elemType), true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Lazy.filter expects a lambda predicate")
			return LazyOf(elemType), true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, TypeBool, true)
		if linfo != nil && linfo.ReturnType != nil && linfo.ReturnType.Kind != KindBool && linfo.ReturnType.Kind != KindInvalid {
			c.errorf(lam.Pos, "Lazy.filter predicate must return bool, got %s", linfo.ReturnType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyStage, BuiltinName: "filter", ListElem: elemType, Lambda: linfo})
		return LazyOf(elemType), true

	case "map":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.map expects 1 transform lambda")
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Lazy.map expects a lambda transform")
			return TypeInvalid, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, nil, true)
		outElem := TypeInvalid
		if linfo != nil && linfo.ReturnType != nil {
			outElem = linfo.ReturnType
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyStage, BuiltinName: "map", ListElem: elemType, Lambda: linfo})
		return LazyOf(outElem), true

	case "skip", "take":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.%s expects 1 int count argument", method)
			return LazyOf(elemType), true
		}
		at := c.checkExpr(call.Args[0])
		if at.Kind != KindInt && at.Kind != KindInvalid {
			c.errorf(call.Args[0].NodePos(), "Lazy.%s count must be int, got %s", method, at)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyStage, BuiltinName: method, ListElem: elemType})
		return LazyOf(elemType), true

	case "parallel":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.parallel expects 1 int worker count argument")
			return LazyOf(elemType), true
		}
		at := c.checkExpr(call.Args[0])
		if at.Kind != KindInt && at.Kind != KindInvalid {
			c.errorf(call.Args[0].NodePos(), "Lazy.parallel workers must be int, got %s", at)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyStage, BuiltinName: "parallel", ListElem: elemType})
		return LazyOf(elemType), true

	case "to_list":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "Lazy.to_list() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "to_list", ListElem: elemType})
		return ListOf(elemType), true

	case "sum":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "Lazy.sum() takes no arguments")
		}
		if !elemType.IsNumeric() && elemType.Kind != KindInvalid {
			c.errorf(call.Pos, "Lazy.sum() requires numeric elements, got %s", elemType)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "sum", ListElem: elemType})
		return elemType, true

	case "count":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "Lazy.count() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "count", ListElem: elemType})
		return TypeInt, true

	case "first":
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "Lazy.first() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "first", ListElem: elemType})
		return elemType, true

	case "for_each":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.for_each expects 1 lambda argument")
			return TypeNil, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Lazy.for_each expects a lambda")
			return TypeNil, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, nil, true)
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "for_each", ListElem: elemType, Lambda: linfo})
		return TypeNil, true

	case "any", "all":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Lazy.%s expects 1 predicate lambda", method)
			return TypeBool, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Lazy.%s expects a lambda predicate", method)
			return TypeBool, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, TypeBool, true)
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: method, ListElem: elemType, Lambda: linfo})
		return TypeBool, true

	case "reduce":
		if len(call.Args) != 2 {
			c.errorf(call.Pos, "Lazy.reduce expects (init, lambda)")
			return TypeInvalid, true
		}
		initT := c.checkExpr(call.Args[0])
		lam, ok := call.Args[1].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[1].NodePos(), "Lazy.reduce expects a lambda as 2nd argument")
			return initT, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{initT, elemType}, initT, true)
		c.setCallTarget(call, &CallTarget{Kind: CallLazyTerm, BuiltinName: "reduce", ListElem: elemType, Lambda: linfo})
		return initT, true
	}
	c.errorf(call.Pos, "Lazy<%s> has no method %s", elemType, method)
	return TypeInvalid, true
}

func (c *Checker) checkStreamMethod(call *ast.CallExpr, elemType *Type, method string) (*Type, bool) {
	switch method {
	case "filter":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Stream.filter expects 1 predicate lambda")
			return StreamOf(elemType), true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Stream.filter expects a lambda predicate")
			return StreamOf(elemType), true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, TypeBool, true)
		c.setCallTarget(call, &CallTarget{Kind: CallStreamStage, BuiltinName: "filter", ListElem: elemType, Lambda: linfo})
		return StreamOf(elemType), true

	case "map":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Stream.map expects 1 transform lambda")
			return TypeInvalid, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Stream.map expects a lambda transform")
			return TypeInvalid, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, nil, true)
		outElem := TypeInvalid
		if linfo != nil && linfo.ReturnType != nil {
			outElem = linfo.ReturnType
		}
		c.setCallTarget(call, &CallTarget{Kind: CallStreamStage, BuiltinName: "map", ListElem: elemType, Lambda: linfo})
		return StreamOf(outElem), true

	case "subscribe":
		if len(call.Args) != 1 {
			c.errorf(call.Pos, "Stream.subscribe expects 1 callback lambda")
			return TypeNil, true
		}
		lam, ok := call.Args[0].(*ast.LambdaExpr)
		if !ok {
			c.errorf(call.Args[0].NodePos(), "Stream.subscribe expects a lambda")
			return TypeNil, true
		}
		linfo, _ := c.checkLambda(lam, []*Type{elemType}, nil, true)
		c.setCallTarget(call, &CallTarget{Kind: CallStreamSub, BuiltinName: "subscribe", ListElem: elemType, Lambda: linfo})
		return TypeNil, true
	}
	c.errorf(call.Pos, "Stream<%s> has no method %s", elemType, method)
	return TypeInvalid, true
}
