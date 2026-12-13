package types

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

type importEnv struct {
	stdModules  map[string]*StdModule
	userModules map[string]*ast.ResolvedModule
	stdFuncs    map[string]*BuiltinSysMethod
	userFuncs   map[string]string // local alias -> prefixed AST func name
	userClasses map[string]string // local alias -> prefixed AST class name
	userEnums   map[string]string // local alias -> prefixed AST enum name
}

func newImportEnv() *importEnv {
	return &importEnv{
		stdModules:  make(map[string]*StdModule),
		userModules: make(map[string]*ast.ResolvedModule),
		stdFuncs:    make(map[string]*BuiltinSysMethod),
		userFuncs:   make(map[string]string),
		userClasses: make(map[string]string),
		userEnums:   make(map[string]string),
	}
}

func (c *Checker) buildImportEnv(imports []*ast.ImportDecl, reportErrors bool) *importEnv {
	env := newImportEnv()
	for _, imp := range imports {
		// 1. Standard library module
		if !imp.IsRemote {
			if sm, ok := BuiltinStdModules[imp.ModulePath]; ok {
				if len(imp.Items) == 0 {
					env.stdModules[imp.Alias] = sm
				} else {
					for _, item := range imp.Items {
						fn, ok := sm.Functions[item.Name]
						if !ok {
							if reportErrors {
								c.errorf(item.Pos, "module %q has no exported function %q", imp.ModulePath, item.Name)
							}
							continue
						}
						env.stdFuncs[item.Alias] = fn
					}
				}
				continue
			}
		}

		// 2. Loaded user module (.up file or github.com bundle)
		if c.prog.ResolvedModules != nil {
			if rm, ok := c.prog.ResolvedModules[imp.ModulePath]; ok {
				if len(imp.Items) == 0 {
					env.userModules[imp.Alias] = rm
				} else {
					for _, item := range imp.Items {
						if rm.PrivateNames[item.Name] || strings.HasPrefix(item.Name, "_") {
							if reportErrors {
								c.errorf(item.Pos, "cannot import private symbol %q from module %q", item.Name, imp.ModulePath)
							}
							continue
						}
						if fnName, ok := rm.ExportsFuncs[item.Name]; ok {
							env.userFuncs[item.Alias] = fnName
						} else if clsName, ok := rm.ExportsClass[item.Name]; ok {
							env.userClasses[item.Alias] = clsName
						} else if enName, ok := rm.ExportsEnums[item.Name]; ok {
							env.userEnums[item.Alias] = enName
						} else if reportErrors {
							c.errorf(item.Pos, "module %q has no exported symbol %q", imp.ModulePath, item.Name)
						}
					}
				}
				continue
			}
		}

		if reportErrors {
			c.errorf(imp.Pos, "unknown module %q", imp.ModulePath)
		}
	}
	return env
}

func (c *Checker) checkStdModuleCall(call *ast.CallExpr, sm *StdModule, fnName string, argTypes []*Type) (*Type, bool) {
	// Polymorphic Map -> JSON helpers: json.from_map(map) and json.stringify(map | Json)
	if sm.Name == "json" && (fnName == "from_map" || fnName == "stringify") {
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "json.%s expects 1 argument, got %d", fnName, len(argTypes))
			return TypeInvalid, true
		}
		at := argTypes[0].UnwrapFreeze()
		if fnName == "stringify" && at.BaseClassName() == "Json" {
			m := sm.Functions["stringify"]
			c.setCallTarget(call, &CallTarget{Kind: CallSysStatic, SysMethod: m})
			return TypeString, true
		}
		if mk, mv := at.BaseMapTypes(); mk != nil {
			if mk.Kind != KindString {
				c.errorf(call.Pos, "json.%s requires Map<string, V> with string keys, got %s", fnName, at)
				return TypeInvalid, true
			}
			mv = mv.UnwrapFreeze()
			if mv.Kind != KindInt && mv.Kind != KindFloat && mv.Kind != KindString && mv.Kind != KindBool {
				c.errorf(call.Pos, "json.%s supports Map<string, int|float|string|bool>, got %s", fnName, at)
				return TypeInvalid, true
			}
			c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "json_" + fnName + "_map", MapVal: mv})
			if fnName == "from_map" {
				return ClassOf("Json"), true
			}
			return TypeString, true
		}
		c.errorf(call.Pos, "json.%s expects a Map<string, V> or Json value, got %s", fnName, argTypes[0])
		return TypeInvalid, true
	}
	m, ok := sm.Functions[fnName]
	if !ok {
		c.errorf(call.Pos, "module '%s' has no function '%s'", sm.Name, fnName)
		return TypeInvalid, true
	}
	c.verifySysArgs(call.Pos, sm.Name+"."+fnName, m.Params, argTypes)
	c.setCallTarget(call, &CallTarget{Kind: CallSysStatic, SysMethod: m})
	return m.ReturnType, true
}

func (c *Checker) checkUserModuleCall(call *ast.CallExpr, alias string, rm *ast.ResolvedModule, sym string, argTypes []*Type) (*Type, bool) {
	if rm.PrivateNames[sym] || strings.HasPrefix(sym, "_") {
		c.errorf(call.Pos, "cannot access private symbol '%s' of module '%s'", sym, rm.ModulePath)
		return TypeInvalid, true
	}
	if clsName, ok := rm.ExportsClass[sym]; ok {
		if genCls, isGen := c.res.GenericClasses[clsName]; isGen {
			var resolvedArgs []*Type
			if len(call.TypeArgs) > 0 {
				resolvedArgs = make([]*Type, len(call.TypeArgs))
				for i, ta := range call.TypeArgs {
					resolvedArgs[i] = c.resolveTypeRef(ta)
				}
			} else {
				inferred, ok := c.inferGenericClassArgs(genCls, call.Args, argTypes, call.Pos)
				if !ok {
					return TypeInvalid, true
				}
				resolvedArgs = inferred
			}
			cls := c.instantiateGenericClass(clsName, resolvedArgs, call.Pos)
			if cls == nil {
				return TypeInvalid, true
			}
			return c.checkClassConstructorCall(call, cls, argTypes), true
		}
		if cls, ok := c.res.Classes[clsName]; ok {
			return c.checkClassConstructorCall(call, cls, argTypes), true
		}
	}
	if fnName, ok := rm.ExportsFuncs[sym]; ok {
		if cands := c.topFuncOverloads[fnName]; len(cands) > 0 {
			fn := c.resolveOverload(cands, call.Args, argTypes)
			if fn.ReturnType == nil && !fn.Checked {
				c.checkFuncBody(fn)
			}
			vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, alias+"."+sym, fn.Params, call.Args, argTypes)
			c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: fn, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
			return fn.ReturnType, true
		}
		if _, isTmpl := c.templates[fnName]; isTmpl {
			spec, vs, ve, hs := c.specializeTemplate(fnName, call.TypeArgs, call.Args, argTypes, call.Pos)
			if spec == nil {
				return TypeInvalid, true
			}
			c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: spec, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
			return spec.ReturnType, true
		}
	}
	c.errorf(call.Pos, "module '%s' has no exported symbol '%s'", rm.ModulePath, sym)
	return TypeInvalid, true
}

// Track unsettled upflow handles for compile-time structured concurrency (Must-Down).
func (c *Checker) recordUnsettledFlow(s *scope, name string, pos token.Pos) {
	if name == "" || name == "_" {
		return
	}
	if s.unsettledFlows == nil {
		s.unsettledFlows = make(map[string]token.Pos)
	}
	s.unsettledFlows[name] = pos
}

func (c *Checker) markFlowSettled(expr ast.Expr) {
	if id, ok := expr.(*ast.IdentExpr); ok {
		for cur := c.curScope; cur != nil; cur = cur.parent {
			if cur.unsettledFlows != nil {
				if _, exists := cur.unsettledFlows[id.Name]; exists {
					delete(cur.unsettledFlows, id.Name)
					return
				}
			}
		}
	}
}

func (c *Checker) checkUnsettledFlowsOnExit(s *scope) {
	if s == nil || len(s.unsettledFlows) == 0 {
		return
	}
	for name, pos := range s.unsettledFlows {
		c.errorDiag("E_FLOW_UNHANDLED", pos, fmt.Sprintf("unsettled upflow '%s' goes out of scope without .down(), 'down', FlowGroup.add(), or .detach()", name), "settle the upflow with `down` or `.wait()` before leaving scope", token.Pos{}, "")
	}
}

func (c *Checker) checkWithStmt(s *ast.WithStmt) {
	prev := c.curScope
	c.curScope = newScope(prev)

	infos := make([]WithItemInfo, len(s.Items))
	for i, item := range s.Items {
		// Unwrap any chained `.add_init(lam)` / `.add_deinit(lam)` lifecycle hooks on `item.Expr`.
		type rawHook struct {
			call     *ast.CallExpr
			lam      *ast.LambdaExpr
			isDeinit bool
		}
		var revHooks []rawHook
		baseExpr := item.Expr
		for {
			call, isCall := baseExpr.(*ast.CallExpr)
			if !isCall {
				break
			}
			fa, isFA := call.Callee.(*ast.FieldAccessExpr)
			if !isFA || (fa.Field != "add_init" && fa.Field != "add_deinit") {
				break
			}
			var lam *ast.LambdaExpr
			if len(call.Args) == 1 {
				lam, _ = call.Args[0].(*ast.LambdaExpr)
			}
			revHooks = append(revHooks, rawHook{call: call, lam: lam, isDeinit: fa.Field == "add_deinit"})
			baseExpr = fa.Object
		}

		t := c.checkExpr(baseExpr)
		info := WithItemInfo{
			CleanupKind: WithCleanupScopeOnly,
			Type:        t,
			BaseExpr:    baseExpr,
		}
		// Check hooks in source order (innermost to outermost)
		for k := len(revHooks) - 1; k >= 0; k-- {
			hk := revHooks[k]
			c.setExprType(hk.call, t)
			if hk.lam == nil {
				methodName := "add_init"
				if hk.isDeinit {
					methodName = "add_deinit"
				}
				c.errorf(hk.call.Pos, ".%s() expects 1 lambda argument", methodName)
				continue
			}
			var paramTypes []*Type
			if len(hk.lam.Params) == 1 || (hk.lam.ImplicitIt && lambdaUsesIt(hk.lam)) {
				paramTypes = []*Type{t}
			} else if len(hk.lam.Params) > 1 {
				c.errorf(hk.lam.Pos, "with hook lambda takes 0 or 1 parameter, got %d", len(hk.lam.Params))
				continue
			}
			linfo, _ := c.checkLambda(hk.lam, paramTypes, nil, true)
			whc := WithHookCall{Lambda: hk.lam, Info: linfo, IsDeinit: hk.isDeinit}
			if hk.isDeinit {
				info.DeinitHooks = append(info.DeinitHooks, whc)
			} else {
				info.InitHooks = append(info.InitHooks, whc)
			}
		}

		if t != nil && t.Kind != KindInvalid {
			clsName := t.BaseClassName()
			if clsName == "Lock" {
				info.CleanupKind = WithCleanupLock
			} else if clsName == "RwLock" {
				info.CleanupKind = WithCleanupRwLock
			} else if clsName != "" && IsBuiltinSysClass(clsName) {
				if sc := BuiltinSysClasses[clsName]; sc != nil {
					if cm, ok := sc.MethodMap["close"]; ok && len(cm.Params) == 0 {
						info.CleanupKind = WithCleanupSysClose
						info.SysCloseLLVM = cm.LLVMFunc
					}
				}
			} else if clsName != "" {
				if cls, ok := c.res.Classes[clsName]; ok {
					if cm, hasClose := cls.Methods["close"]; hasClose && len(cm.Params) == 0 {
						if cm.ReturnType == nil && !cm.Checked {
							c.checkFuncBody(cm)
						}
						info.CleanupKind = WithCleanupUserClose
						info.UserCloseMethod = cm
					} else if len(info.DeinitHooks) == 0 && len(info.InitHooks) == 0 {
						c.errorDiag("E_WITH_NO_CLOSE", item.Pos, fmt.Sprintf("class %s used in `with` statement has no close() method", clsName), "define `func close()` on the class or attach `.add_deinit { ... }`", token.Pos{}, "")
					}
				}
			}
		}

		// Bind `as` target(s) — single name or destructured tuple/list/object
		switch item.DestructureKind {
		case ast.WithDestrSingle:
			if item.Name != "" && item.Name != "_" {
				c.curScope.vars[item.Name] = &varEntry{typ: t, isConst: true, pos: item.Pos}
				c.setVarType(item.Expr, t)
				c.recordSymbol("var", item.Name, t, item.Pos)
			}
		case ast.WithDestrTuple:
			if t.Kind != KindTuple && t.Kind != KindInvalid {
				c.errorf(item.Pos, "with tuple destructuring requires a tuple resource, got %s", t)
			} else if t.Kind == KindTuple {
				if len(item.Names) != len(t.Params) {
					c.errorf(item.Pos, "with tuple destructuring expects %d binding(s), got %d", len(t.Params), len(item.Names))
				}
				for idx, nm := range item.Names {
					var et *Type = TypeInvalid
					if idx < len(t.Params) {
						et = t.Params[idx]
					}
					info.BindTypes = append(info.BindTypes, et)
					if nm != "" && nm != "_" {
						c.curScope.vars[nm] = &varEntry{typ: et, isConst: true, pos: item.Pos}
						c.recordSymbol("var", nm, et, item.Pos)
					}
				}
			}
		case ast.WithDestrList:
			elem := t.BaseListElem()
			if elem == nil && t.Kind != KindInvalid {
				c.errorf(item.Pos, "with list destructuring requires a list resource, got %s", t)
			} else if elem != nil {
				for _, nm := range item.Names {
					info.BindTypes = append(info.BindTypes, elem)
					if nm != "" && nm != "_" {
						c.curScope.vars[nm] = &varEntry{typ: elem, isConst: true, pos: item.Pos}
						c.recordSymbol("var", nm, elem, item.Pos)
					}
				}
				if item.RestName != "" && item.RestName != "_" {
					c.curScope.vars[item.RestName] = &varEntry{typ: ListOf(elem), isConst: true, pos: item.Pos}
					c.recordSymbol("var", item.RestName, ListOf(elem), item.Pos)
				}
			}
		case ast.WithDestrObject:
			if t.Kind == KindTuple {
				// Positional unpack: `with pair() as { _, f } { ... }`
				if len(item.DestructureFields) != len(t.Params) {
					c.errorf(item.Pos, "with unpack destructuring expects %d slot(s), got %d", len(t.Params), len(item.DestructureFields))
				}
				for idx, df := range item.DestructureFields {
					var et *Type = TypeInvalid
					if idx < len(t.Params) {
						et = t.Params[idx]
					}
					info.BindTypes = append(info.BindTypes, et)
					if df.Bind != "" && df.Bind != "_" && df.Key != "_" {
						c.curScope.vars[df.Bind] = &varEntry{typ: et, isConst: true, pos: df.Pos}
						c.recordSymbol("var", df.Bind, et, df.Pos)
					}
				}
			} else if clsName := t.BaseClassName(); clsName != "" {
				cls := c.res.Classes[clsName]
				if cls == nil {
					c.errorf(item.Pos, "cannot object-destructure built-in class %s", clsName)
				} else {
					for _, df := range item.DestructureFields {
						if df.Key == "_" {
							info.BindTypes = append(info.BindTypes, TypeInvalid)
							continue
						}
						fi, ok := cls.FieldMap[df.Key]
						if !ok {
							c.errorf(df.Pos, "class %s has no field %s", cls.Name, df.Key)
							info.BindTypes = append(info.BindTypes, TypeInvalid)
							continue
						}
						info.BindTypes = append(info.BindTypes, fi.Type)
						if df.Bind != "" && df.Bind != "_" {
							c.curScope.vars[df.Bind] = &varEntry{typ: fi.Type, isConst: true, pos: df.Pos}
							c.recordSymbol("var", df.Bind, fi.Type, df.Pos)
						}
					}
				}
			} else if mk, mv := t.BaseMapTypes(); mk != nil && mk.Kind == KindString {
				for _, df := range item.DestructureFields {
					info.BindTypes = append(info.BindTypes, mv)
					if df.Bind != "" && df.Bind != "_" && df.Key != "_" {
						c.curScope.vars[df.Bind] = &varEntry{typ: mv, isConst: true, pos: df.Pos}
						c.recordSymbol("var", df.Bind, mv, df.Pos)
					}
				}
			} else if t.Kind != KindInvalid {
				c.errorf(item.Pos, "with '{ ... }' destructuring requires a tuple, class, or Map<string, V>, got %s", t)
			}
		}
		infos[i] = info
	}
	c.res.WithCleanups[s] = infos
	c.checkBlockStatements(s.Body)
	c.checkUnsettledFlowsOnExit(c.curScope)
	c.curScope = prev
}
