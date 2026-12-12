package types

import (
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
)

func SameParamSignature(a, b []*CheckedParam) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i].IsVariadic != b[i].IsVariadic {
			return false
		}
		if !a[i].Type.Equal(b[i].Type) {
			return false
		}
	}
	return true
}

func mangleParamSuffix(params []*CheckedParam) string {
	if len(params) == 0 {
		return "0"
	}
	parts := make([]string, len(params))
	for i, p := range params {
		parts[i] = sanitizeTypeName(p.Type)
	}
	return strings.Join(parts, "_")
}

func (c *Checker) resolveOverload(cands []*CheckedFunc, args []ast.Expr, argTypes []*Type) *CheckedFunc {
	if len(cands) == 0 {
		return nil
	}
	if len(cands) == 1 {
		return cands[0]
	}

	// Pass 1: exact non-variadic parameter type match
	for _, fn := range cands {
		if len(fn.Params) != len(argTypes) {
			continue
		}
		hasVar := len(fn.Params) > 0 && fn.Params[len(fn.Params)-1].IsVariadic
		if hasVar {
			continue
		}
		allExact := true
		for i, p := range fn.Params {
			if !p.Type.Equal(argTypes[i]) {
				allExact = false
				break
			}
		}
		if allExact {
			return fn
		}
	}

	// Pass 2: subtype/assignable non-variadic match
	for _, fn := range cands {
		if len(fn.Params) != len(argTypes) {
			continue
		}
		hasVar := len(fn.Params) > 0 && fn.Params[len(fn.Params)-1].IsVariadic
		if hasVar {
			continue
		}
		allAssign := true
		for i, p := range fn.Params {
			if !c.isAssignable(p.Type, argTypes[i]) {
				allAssign = false
				break
			}
		}
		if allAssign {
			return fn
		}
	}

	// Pass 3: variadic match
	for _, fn := range cands {
		if len(fn.Params) == 0 || !fn.Params[len(fn.Params)-1].IsVariadic {
			continue
		}
		fixed := len(fn.Params) - 1
		if len(argTypes) < fixed {
			continue
		}
		ok := true
		for i := 0; i < fixed; i++ {
			if !c.isAssignable(fn.Params[i].Type, argTypes[i]) {
				ok = false
				break
			}
		}
		if !ok {
			continue
		}
		vElem := fn.Params[fixed].VariadicElem
		for i := fixed; i < len(argTypes); i++ {
			if _, isSpread := args[i].(*ast.SpreadExpr); isSpread {
				if !c.isAssignable(ListOf(vElem), argTypes[i]) {
					ok = false
					break
				}
			} else if !c.isAssignable(vElem, argTypes[i]) {
				ok = false
				break
			}
		}
		if ok {
			return fn
		}
	}

	return cands[0]
}
