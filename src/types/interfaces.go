package types

import (
	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

type InterfaceMethodInfo struct {
	Name       string
	Params     []*CheckedParam
	ReturnType *Type
	Pos        token.Pos
}

type InterfaceInfo struct {
	Name         string
	Decl         *ast.InterfaceDecl
	Supers       []*InterfaceInfo
	Methods      map[string]*InterfaceMethodInfo
	MethodOrder  []*InterfaceMethodInfo
	Implementors []*ClassInfo
}

func InterfaceOf(name string) *Type {
	return &Type{Kind: KindInterface, Name: name}
}

func (t *Type) BaseInterfaceName() string {
	t = t.UnwrapFreeze()
	if t == nil {
		return ""
	}
	if t.Kind == KindInterface {
		return t.Name
	}
	if t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindInterface {
		return t.Elem.Name
	}
	return ""
}

func (c *Checker) registerInterfacesPass1() {
	for _, decl := range c.prog.Interfaces {
		if _, exists := c.res.Interfaces[decl.Name]; exists {
			c.errorf(decl.Pos, "duplicate interface declaration %s", decl.Name)
			continue
		}
		if _, exists := c.res.Classes[decl.Name]; exists {
			c.errorf(decl.Pos, "interface %s conflicts with class of the same name", decl.Name)
			continue
		}
		info := &InterfaceInfo{
			Name:    decl.Name,
			Decl:    decl,
			Methods: make(map[string]*InterfaceMethodInfo),
		}
		c.res.Interfaces[decl.Name] = info
		c.res.InterfaceOrder = append(c.res.InterfaceOrder, info)
		c.recordSymbol("interface", decl.Name, InterfaceOf(decl.Name), decl.Pos)
	}
}

func (c *Checker) resolveInterfacesPass2() {
	// Resolve own method signatures first
	for _, iface := range c.res.InterfaceOrder {
		for _, m := range iface.Decl.Methods {
			if _, dup := iface.Methods[m.Name]; dup {
				c.errorf(m.Pos, "duplicate method %s in interface %s", m.Name, iface.Name)
				continue
			}
			params := c.buildCheckedParams(iface.Name+"."+m.Name, m.Params, false)
			ret := TypeNil
			if m.ReturnType != nil {
				ret = c.resolveTypeRef(m.ReturnType)
			}
			mi := &InterfaceMethodInfo{
				Name:       m.Name,
				Params:     params,
				ReturnType: ret,
				Pos:        m.Pos,
			}
			iface.Methods[m.Name] = mi
			iface.MethodOrder = append(iface.MethodOrder, mi)
		}
	}
	// Resolve super-interface inheritance & flatten methods
	visiting := make(map[string]bool)
	done := make(map[string]bool)
	for _, iface := range c.res.InterfaceOrder {
		c.flattenInterface(iface, visiting, done)
	}
}

func (c *Checker) flattenInterface(iface *InterfaceInfo, visiting, done map[string]bool) {
	if iface == nil || done[iface.Name] {
		return
	}
	if visiting[iface.Name] {
		c.errorf(iface.Decl.Pos, "interface inheritance cycle detected involving %s", iface.Name)
		return
	}
	visiting[iface.Name] = true
	defer func() {
		delete(visiting, iface.Name)
		done[iface.Name] = true
	}()
	for _, supRef := range iface.Decl.Supers {
		sup, ok := c.res.Interfaces[supRef.Name]
		if !ok {
			c.errorf(supRef.Pos, "interface %s cannot extend unknown or non-interface type %s", iface.Name, supRef.Name)
			continue
		}
		c.flattenInterface(sup, visiting, done)
		iface.Supers = append(iface.Supers, sup)
		for _, sm := range sup.MethodOrder {
			if existing, dup := iface.Methods[sm.Name]; dup {
				if !SameParamSignature(existing.Params, sm.Params) || !existing.ReturnType.Equal(sm.ReturnType) {
					c.errorf(iface.Decl.Pos, "interface %s has conflicting inherited method %s from %s", iface.Name, sm.Name, sup.Name)
				}
				continue
			}
			iface.Methods[sm.Name] = sm
			iface.MethodOrder = append(iface.MethodOrder, sm)
		}
	}
}

func (c *Checker) interfaceExtends(sub, sup string) bool {
	if sub == sup {
		return true
	}
	info, ok := c.res.Interfaces[sub]
	if !ok {
		return false
	}
	for _, s := range info.Supers {
		if c.interfaceExtends(s.Name, sup) {
			return true
		}
	}
	return false
}

func (c *Checker) classImplementsInterface(clsName, ifaceName string) bool {
	cls, ok := c.res.Classes[clsName]
	if !ok {
		return false
	}
	for cur := cls; cur != nil; cur = cur.Parent {
		for _, iface := range cur.Interfaces {
			if c.interfaceExtends(iface.Name, ifaceName) {
				return true
			}
		}
	}
	return false
}

func (c *Checker) verifyClassInterfacesPass225() {
	for _, cls := range c.res.ClassOrder {
		// Collect all transitive interfaces (direct + parent's + super-interfaces)
		seen := make(map[string]bool)
		var all []*InterfaceInfo
		var collect func(ifaces []*InterfaceInfo)
		collect = func(ifaces []*InterfaceInfo) {
			for _, iface := range ifaces {
				if iface == nil || seen[iface.Name] {
					continue
				}
				seen[iface.Name] = true
				all = append(all, iface)
				collect(iface.Supers)
			}
		}
		for cur := cls; cur != nil; cur = cur.Parent {
			collect(cur.Interfaces)
		}
		cls.Interfaces = all

		// Verify every required method of every implemented interface
		for _, iface := range all {
			for _, req := range iface.MethodOrder {
				matched := c.findClassMethodForInterface(cls, req)
				if matched == nil {
					c.errorf(cls.Decl.Pos, "class %s does not implement interface %s: missing method %s", cls.Name, iface.Name, req.Name)
					continue
				}
				// Ensure return type is checked/resolved if inferred
				if matched.ReturnType == nil && !matched.Checked && !matched.Checking {
					c.checkFuncBody(matched)
				}
				ret := matched.ReturnType
				if ret == nil {
					ret = TypeNil
				}
				if !c.isAssignable(req.ReturnType, ret) {
					c.errorf(matched.Decl.Pos, "method %s.%s returns %s, but interface %s requires %s", cls.Name, req.Name, ret, iface.Name, req.ReturnType)
				}
			}
			// Register concrete implementor on interface for LLVM switch dispatch
			iface.Implementors = append(iface.Implementors, cls)
		}
	}
}

func (c *Checker) findClassMethodForInterface(cls *ClassInfo, req *InterfaceMethodInfo) *CheckedFunc {
	if overloads := cls.MethodOverloads[req.Name]; len(overloads) > 0 {
		for _, m := range overloads {
			if SameParamSignature(m.Params, req.Params) {
				return m
			}
		}
	}
	if m, ok := cls.Methods[req.Name]; ok && SameParamSignature(m.Params, req.Params) {
		return m
	}
	return nil
}

func (c *Checker) checkInterfaceMethodCall(call *ast.CallExpr, ifaceName, methodName string, argTypes []*Type) (*Type, bool) {
	iface, ok := c.res.Interfaces[ifaceName]
	if !ok {
		return nil, false
	}
	mi, ok := iface.Methods[methodName]
	if !ok {
		c.errorf(call.Pos, "interface %s has no method %s", iface.Name, methodName)
		return TypeInvalid, true
	}
	vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, iface.Name+"."+methodName, mi.Params, call.Args, argTypes)
	c.setCallTarget(call, &CallTarget{
		Kind:            CallInterfaceMethod,
		Interface:       iface,
		InterfaceMethod: mi,
		VariadicStart:   vs,
		VariadicElem:    ve,
		HasSpread:       hs,
	})
	return mi.ReturnType, true
}
