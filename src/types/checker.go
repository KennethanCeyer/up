package types

import (
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/token"
)

type varEntry struct {
	typ      *Type
	isConst  bool
	isAtomic bool
	isWatch  bool
	pos      token.Pos
}

type scope struct {
	vars           map[string]*varEntry
	unsettledFlows map[string]token.Pos
	noErrors       map[string]token.Pos
	nonZeroVars    map[string]bool
	parent         *scope
}

func newScope(parent *scope) *scope {
	return &scope{vars: make(map[string]*varEntry), parent: parent}
}

func (s *scope) lookup(name string) (*varEntry, bool) {
	for cur := s; cur != nil; cur = cur.parent {
		if v, ok := cur.vars[name]; ok {
			return v, true
		}
	}
	return nil, false
}

func (s *scope) lookupLocal(name string) (*varEntry, bool) {
	v, ok := s.vars[name]
	return v, ok
}

type Checker struct {
	prog             *ast.Program
	res              *CheckResult
	templates        map[string]*ast.FuncDecl
	topFuncs         map[string]*CheckedFunc
	topFuncOverloads map[string][]*CheckedFunc
	rootImports      *importEnv
	curImports       *importEnv
	curFunc          *CheckedFunc
	curScope         *scope
	typeParamSubst   map[string]*Type
	loopDepth        int
	returnSeen       []*Type
	nextTypeID       uint32
}

func newChecker(prog *ast.Program) *Checker {
	return &Checker{
		prog: prog,
		res: &CheckResult{
			Enums:          make(map[string]*EnumInfo),
			EnumValues:     make(map[*ast.FieldAccessExpr]*EnumValue),
			Classes:        make(map[string]*ClassInfo),
			Interfaces:     make(map[string]*InterfaceInfo),
			GenericClasses: make(map[string]*ast.ClassDecl),
			Functions:      make(map[string]*CheckedFunc),
			ReceiverFuncs:  make(map[string]*CheckedFunc),
			TypeAliases:    make(map[string]*Type),
			ExprTypes:      make(map[ast.Expr]*Type),
			VarDecls:       make(map[*ast.AssignStmt]bool),
			VarTypes:       make(map[ast.Node]*Type),
			CallTargets:    make(map[*ast.CallExpr]*CallTarget),
			Lambdas:        make(map[*ast.LambdaExpr]*LambdaCheckInfo),
			WithCleanups:   make(map[*ast.WithStmt][]WithItemInfo),
			PropGetters:    make(map[*ast.FieldAccessExpr]*CheckedFunc),
			PropSetters:    make(map[*ast.AssignStmt]*CheckedFunc),
			AtomicVars:     make(map[ast.Node]bool),
			WatchVars:      make(map[ast.Node]*Type),
			IsTargetTypes:  make(map[*ast.IsExpr]*Type),
			MatchArmTypes:  make(map[*ast.MatchArm]*Type),
			NarrowedIfVars: make(map[*ast.IfStmt]*NarrowedIfInfo),
			FuncRefs:       make(map[*ast.IdentExpr]*CheckedFunc),
		},
		templates:        make(map[string]*ast.FuncDecl),
		topFuncs:         make(map[string]*CheckedFunc),
		topFuncOverloads: make(map[string][]*CheckedFunc),
		nextTypeID:       1,
	}
}

func Check(prog *ast.Program) *CheckResult {
	c := newChecker(prog)
	c.run()
	return c.res
}

func (c *Checker) errorf(pos token.Pos, format string, args ...any) {
	c.res.Diagnostics = append(c.res.Diagnostics, Diagnostic{
		Code:    "E_TYPE",
		Pos:     pos,
		Message: fmt.Sprintf(format, args...),
	})
}

func (c *Checker) errorDiag(code string, pos token.Pos, msg, help string, relPos token.Pos, relMsg string) {
	c.res.Diagnostics = append(c.res.Diagnostics, Diagnostic{
		Code:       code,
		Pos:        pos,
		Message:    msg,
		Help:       help,
		RelatedPos: relPos,
		RelatedMsg: relMsg,
	})
}

func (c *Checker) collectVisibleVarNames() ([]string, map[string]token.Pos) {
	var names []string
	posMap := make(map[string]token.Pos)
	for sc := c.curScope; sc != nil; sc = sc.parent {
		for name, ve := range sc.vars {
			if _, ok := posMap[name]; !ok {
				names = append(names, name)
				posMap[name] = ve.pos
			}
		}
	}
	return names, posMap
}

func (c *Checker) collectVisibleFuncNames() []string {
	var names []string
	seen := make(map[string]bool)
	for name := range c.res.Functions {
		if !seen[name] {
			seen[name] = true
			names = append(names, name)
		}
	}
	for name := range c.res.Classes {
		if !seen[name] {
			seen[name] = true
			names = append(names, name)
		}
	}
	return names
}

func (c *Checker) recordSymbol(kind, name string, typ *Type, pos token.Pos) {
	if typ == nil || typ.Kind == KindInvalid {
		return
	}
	c.res.InferredSymbols = append(c.res.InferredSymbols, SymbolInfo{
		Kind: kind,
		Name: name,
		Type: typ.String(),
		Pos:  pos,
	})
}

func (c *Checker) resolveTypeRef(ref *ast.TypeRef) *Type {
	if ref == nil {
		return nil
	}
	var base *Type
	if len(ref.Union) > 0 {
		members := make([]*Type, len(ref.Union))
		for i, u := range ref.Union {
			members[i] = c.resolveTypeRef(u)
		}
		base = UnionOf(members)
	} else if len(ref.Intersect) > 0 {
		base = c.resolveIntersectTypeRef(ref, "")
	} else if ref.IsFunc {
		ps := make([]*Type, len(ref.FuncParams))
		for i, fp := range ref.FuncParams {
			ps[i] = c.resolveTypeRef(fp)
		}
		ret := TypeNil
		if ref.FuncReturn != nil {
			ret = c.resolveTypeRef(ref.FuncReturn)
		}
		base = FuncOf(ps, ret)
	} else if ref.IsTuple {
		es := make([]*Type, len(ref.TupleElems))
		for i, te := range ref.TupleElems {
			es[i] = c.resolveTypeRef(te)
		}
		base = TupleOf(es)
	} else if ref.IsArray {
		elem := c.resolveTypeRef(ref.Elem)
		if elem == nil || elem.Kind == KindInvalid {
			return TypeInvalid
		}
		if elem.Kind == KindNil {
			c.errorf(ref.Pos, "array element type cannot be nil")
			return TypeInvalid
		}
		base = ArrayOf(elem, ref.ArrayLen)
	} else if ref.IsList {
		elem := c.resolveTypeRef(ref.Elem)
		if elem == nil || elem.Kind == KindInvalid {
			return TypeInvalid
		}
		if elem.Kind == KindNil {
			c.errorf(ref.Pos, "list element type cannot be nil")
			return TypeInvalid
		}
		base = ListOf(elem)
	} else {
		switch ref.Name {
		case "_":
			base = TypeWildcard
		case "nil":
			base = TypeNil
		case "bool":
			base = TypeBool
		case "int":
			base = TypeInt
		case "float":
			base = TypeFloat
		case "byte":
			base = TypeByte
		case "str":
			base = TypeString
		case "bytes":
			base = ClassOf("Bytes")
		case "list":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				if et == nil || et.Kind == KindInvalid {
					return TypeInvalid
				}
				base = ListOf(et)
			} else {
				c.errorf(ref.Pos, "list expects 1 type argument (list<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "Pick", "Omit":
			base = c.resolvePickOmitTypeRef(ref, "")
		case "Frozen":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				base = FreezeOf(et)
			} else {
				c.errorf(ref.Pos, "Frozen expects 1 type argument (Frozen<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "StrSpan":
			base = TypeString
		case "Span":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				base = ListOf(et)
			} else {
				c.errorf(ref.Pos, "Span expects 1 type argument (Span<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "Weak":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				base = WeakOf(et)
			} else {
				c.errorf(ref.Pos, "Weak expects 1 type argument (Weak<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "upflow":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				if et == nil || et.Kind == KindInvalid {
					return TypeInvalid
				}
				base = FlowOf(et)
			} else {
				c.errorf(ref.Pos, "upflow expects 1 type argument (upflow<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "Set":
			if len(ref.TypeArgs) == 1 {
				et := c.resolveTypeRef(ref.TypeArgs[0])
				base = SetOf(et)
			} else {
				c.errorf(ref.Pos, "Set expects 1 type argument (Set<T>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		case "Map":
			if len(ref.TypeArgs) == 0 {
				base = MapOf(TypeString, TypeString)
			} else if len(ref.TypeArgs) == 2 {
				kt := c.resolveTypeRef(ref.TypeArgs[0])
				vt := c.resolveTypeRef(ref.TypeArgs[1])
				if !isValidMapKeyType(kt) {
					c.errorf(ref.TypeArgs[0].Pos, "Map key type must be string, int, byte, or bool, got %s", kt)
				}
				base = MapOf(kt, vt)
			} else {
				c.errorf(ref.Pos, "Map expects 0 or 2 type arguments (Map<K, V>), got %d", len(ref.TypeArgs))
				return TypeInvalid
			}
		default:
			if fixed, isFixed := lookupFixedNumericType(ref.Name); isFixed {
				base = fixed
				break
			}
			if aliasT, isAlias := c.res.TypeAliases[ref.Name]; isAlias {
				base = aliasT
				break
			}
			if c.typeParamSubst != nil {
				if sub, ok := c.typeParamSubst[ref.Name]; ok {
					base = sub
					break
				}
			}
			if len(ref.TypeArgs) > 0 {
				if _, isGen := c.res.GenericClasses[ref.Name]; isGen {
					resolvedArgs := make([]*Type, len(ref.TypeArgs))
					for i, ta := range ref.TypeArgs {
						resolvedArgs[i] = c.resolveTypeRef(ta)
					}
					inst := c.instantiateGenericClass(ref.Name, resolvedArgs, ref.Pos)
					if inst == nil {
						return TypeInvalid
					}
					base = c.classType(inst)
					break
				}
			}
			if c.curImports != nil {
				if impCls, ok := c.curImports.userClasses[ref.Name]; ok {
					if cls, exists := c.res.Classes[impCls]; exists {
						base = c.classType(cls)
						break
					}
				}
				if impEn, ok := c.curImports.userEnums[ref.Name]; ok {
					if en, exists := c.res.Enums[impEn]; exists {
						if en.IsString {
							base = TypeString
						} else {
							base = TypeInt
						}
						break
					}
				}
			}
			if en, ok := c.res.Enums[ref.Name]; ok {
				if en.IsString {
					base = TypeString
				} else {
					base = TypeInt
				}
			} else if cls, ok := c.res.Classes[ref.Name]; ok {
				base = c.classType(cls)
			} else if iface, ok := c.res.Interfaces[ref.Name]; ok {
				base = InterfaceOf(iface.Name)
			} else if IsBuiltinSysClass(ref.Name) {
				base = ClassOf(ref.Name)
			} else if _, isGen := c.res.GenericClasses[ref.Name]; isGen {
				c.errorf(ref.Pos, "generic class %s requires type arguments (e.g. %s<int>)", ref.Name, ref.Name)
				return TypeInvalid
			} else {
				if ref.Name == "string" {
				c.errorDiag("E_UNKNOWN_TYPE", ref.Pos, "unknown type string", "use `str` for strings in up", token.Pos{}, "")
			} else {
				c.errorDiag("E_UNKNOWN_TYPE", ref.Pos, fmt.Sprintf("unknown type %s", ref.Name), "", token.Pos{}, "")
			}
				return TypeInvalid
			}
		}
	}
	if ref.Optional {
		if base.Kind != KindClass && base.Kind != KindInterface && base.Kind != KindList && base.Kind != KindMap && base.Kind != KindWeak && base.Kind != KindString {
			c.errorf(ref.Pos, "optional '?' is only supported on class, interface, list, map, str, and weak types, got %s", base)
			return TypeInvalid
		}
		return OptionalOf(base)
	}
	return base
}

func (c *Checker) registerEnumDecl(ed *ast.EnumDecl) {
	if ed == nil {
		return
	}
	info := &EnumInfo{
		Name:    ed.Name,
		IntVals: make(map[string]int64),
		StrVals: make(map[string]string),
	}
	hasStr := false
	hasInt := false
	var nextInt int64 = 0
	for _, m := range ed.Members {
		if m.HasValue && m.IsString {
			hasStr = true
			info.StrVals[m.Name] = m.StrVal
		} else {
			hasInt = true
			if m.HasValue {
				nextInt = m.IntVal
			}
			info.IntVals[m.Name] = nextInt
			nextInt++
		}
		info.Order = append(info.Order, m.Name)
	}
	if hasStr && hasInt {
		c.errorf(ed.Pos, "enum %s cannot mix string and integer member values", ed.Name)
	}
	info.IsString = hasStr && !hasInt
	c.res.Enums[ed.Name] = info
	if info.IsString {
		c.recordSymbol("enum", ed.Name, TypeString, ed.Pos)
	} else {
		c.recordSymbol("enum", ed.Name, TypeInt, ed.Pos)
	}
}

func (c *Checker) lookupEnum(name string) *EnumInfo {
	if c.curImports != nil {
		if impEn, ok := c.curImports.userEnums[name]; ok {
			if en, exists := c.res.Enums[impEn]; exists {
				return en
			}
		}
	}
	return c.res.Enums[name]
}

func (c *Checker) run() {
	c.rootImports = c.buildImportEnv(c.prog.Imports, true)
	c.curImports = c.rootImports

	for _, ed := range c.prog.Enums {
		c.registerEnumDecl(ed)
	}

	// Pass 1: Register all interfaces, concrete classes & generic class templates
	c.registerInterfacesPass1()
	for _, clsDecl := range c.prog.Classes {
		if len(clsDecl.TypeParams) > 0 {
			if _, exists := c.res.GenericClasses[clsDecl.Name]; exists {
				c.errorf(clsDecl.Pos, "duplicate class declaration %s", clsDecl.Name)
				continue
			}
			c.res.GenericClasses[clsDecl.Name] = clsDecl
			c.recordSymbol("class", clsDecl.Name, ClassOf(clsDecl.Name+"<"+strings.Join(clsDecl.TypeParams, ", ")+">"), clsDecl.Pos)
			continue
		}
		if _, exists := c.res.Classes[clsDecl.Name]; exists {
			c.errorf(clsDecl.Pos, "duplicate class declaration %s", clsDecl.Name)
			continue
		}
		info := &ClassInfo{
			Name:               clsDecl.Name,
			DisplayName:        clsDecl.Name,
			IsAbstract:         clsDecl.IsAbstract,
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
		c.res.Classes[clsDecl.Name] = info
		c.res.ClassOrder = append(c.res.ClassOrder, info)
		c.recordSymbol("class", clsDecl.Name, ClassOf(clsDecl.Name), clsDecl.Pos)
	}

	// Pass 1.5: Register simple/union `type` aliases before class fields
	c.registerSimpleTypeDecls()

	// Pass 2.0: Resolve interface method signatures & super-interfaces
	c.resolveInterfacesPass2()

	// Pass 2: Register own class fields and method signatures (for concrete classes)
	concreteClasses := append([]*ClassInfo(nil), c.res.ClassOrder...)
	for _, cls := range concreteClasses {
		prevImp := c.curImports
		if cls.Decl.ModImports != nil {
			c.curImports = c.buildImportEnv(cls.Decl.ModImports, false)
		} else {
			c.curImports = c.rootImports
		}
		for idx, f := range cls.Decl.Fields {
			if _, exists := cls.FieldMap[f.Name]; exists {
				c.errorf(f.Pos, "duplicate field %s in class %s", f.Name, cls.Name)
				continue
			}
			var fType *Type
			if f.Type != nil {
				fType = c.resolveTypeRef(f.Type)
			}
			fi := &FieldInfo{
				Index:      idx,
				Name:       f.Name,
				Type:       fType,
				IsConst:    f.IsConst,
				Visibility: f.Visibility,
				OwnerClass: cls.Name,
				Default:    f.Default,
				Decl:       f,
			}
			cls.OwnFields = append(cls.OwnFields, fi)
			cls.Fields = append(cls.Fields, fi)
			cls.FieldMap[f.Name] = fi
		}
		for _, m := range cls.Decl.Methods {
			if m.Name == "deinit" {
				if cls.DeinitFunc != nil {
					c.errorf(m.Pos, "duplicate deinit in class %s", cls.Name)
					continue
				}
				if len(m.Params) != 0 {
					c.errorf(m.Pos, "destructor func deinit() in class %s cannot take parameters", cls.Name)
				}
				if m.ReturnType != nil && m.ReturnType.Name != "nil" {
					c.errorf(m.Pos, "destructor func deinit() in class %s must return nil", cls.Name)
				}
				cf := c.registerMethod(cls, m)
				cls.OwnMethods[m.Name] = cf
				cls.Methods[m.Name] = cf
				cls.OwnMethodOverloads[m.Name] = []*CheckedFunc{cf}
				cls.MethodOverloads[m.Name] = []*CheckedFunc{cf}
				cls.DeinitFunc = cf
				continue
			}

			existingList := cls.OwnMethodOverloads[m.Name]
			params := c.buildCheckedParams(cls.Name+"."+m.Name, m.Params, false)
			dupSig := false
			for _, ex := range existingList {
				if SameParamSignature(ex.Params, params) {
					dupSig = true
					break
				}
			}
			if dupSig {
				c.errorf(m.Pos, "duplicate method %s with identical signature in class %s", m.Name, cls.Name)
				continue
			}
			isOverload := len(existingList) > 0
			cf := c.registerMethodOverload(cls, m, params, nil, isOverload)
			if !isOverload {
				cls.OwnMethods[m.Name] = cf
				cls.Methods[m.Name] = cf
			}
			cls.OwnMethodOverloads[m.Name] = append(cls.OwnMethodOverloads[m.Name], cf)
			cls.MethodOverloads[m.Name] = append(cls.MethodOverloads[m.Name], cf)
			if m.IsGetter {
				cls.Getters[m.PropName] = cf
			}
			if m.IsSetter {
				cls.Setters[m.PropName] = cf
			}
			if m.Name == "init" {
				if m.ReturnType != nil && m.ReturnType.Name != "nil" {
					c.errorf(m.Pos, "constructor func init() in class %s must return nil", cls.Name)
				}
				if cls.InitFunc == nil {
					cls.InitFunc = cf
				}
				cls.InitOverloads = append(cls.InitOverloads, cf)
			}
			if cls.Decl.ModImports != nil && cf.Decl.ModImports == nil {
				cf.Decl.ModImports = cls.Decl.ModImports
			}
		}
		c.curImports = prevImp
	}

	// Pass 2.2: Resolve inheritance chains, flatten fields & methods, validate overrides
	visiting := make(map[string]bool)
	doneInherit := make(map[string]bool)
	for _, cls := range concreteClasses {
		c.resolveClassInheritance(cls, visiting, doneInherit)
	}

	// Pass 2.25: Verify interface conformance and populate interface implementor tables
	c.verifyClassInterfacesPass225()

	// Pass 2.3: Register structural type expressions (`Pick`, `Omit`, `A & B`)
	c.registerStructuralTypeDecls()

	// Pass 2.4: Desugar `@decorator` functions into zero-GC wrappers
	c.desugarDecorators()

	// Pass 2.5: Register top-level functions and receiver functions (including nested receivers)
	for _, fn := range c.prog.Functions {
		prevImp := c.curImports
		if fn.ModImports != nil {
			c.curImports = c.buildImportEnv(fn.ModImports, false)
		} else {
			c.curImports = c.rootImports
		}
		c.registerTopFunc(fn)
		c.hoistNestedReceivers(fn.Body)
		c.curImports = prevImp
	}

	// Pass 3: Check class field default expressions
	for _, cls := range concreteClasses {
		prevImp := c.curImports
		if cls.Decl.ModImports != nil {
			c.curImports = c.buildImportEnv(cls.Decl.ModImports, false)
		} else {
			c.curImports = c.rootImports
		}
		for _, fi := range cls.OwnFields {
			if fi.Default != nil {
				c.curScope = newScope(nil)
				defType := c.checkExprWithExpected(fi.Default, fi.Type)
				if fi.Type == nil {
					if defType.Kind == KindNil {
						c.errorf(fi.Decl.Pos, "cannot infer type of field %s.%s from nil; add an explicit type annotation", cls.Name, fi.Name)
						fi.Type = TypeInvalid
					} else {
						fi.Type = defType
					}
				} else if !c.isAssignable(fi.Type, defType) {
					c.errorf(fi.Decl.Pos, "cannot assign %s to field %s.%s of type %s", defType, cls.Name, fi.Name, fi.Type)
				}
			}
			c.res.VarTypes[fi.Decl] = fi.Type
			c.recordSymbol("field", cls.Name+"."+fi.Name, fi.Type, fi.Decl.Pos)
		}
		c.curImports = prevImp
	}
	// Propagate inferred default field types to subclasses that inherited them
	for _, cls := range concreteClasses {
		if cls.Parent != nil {
			for _, f := range cls.Fields {
				if pf, ok := cls.Parent.FieldMap[f.Name]; ok && f.Type == nil {
					f.Type = pf.Type
				}
			}
		}
	}

	// Pass 4: Check all concrete methods and functions
	for _, cls := range concreteClasses {
		for _, ovList := range cls.OwnMethodOverloads {
			for _, cf := range ovList {
				c.checkFuncBody(cf)
			}
		}
	}

	initialFuncs := append([]*CheckedFunc(nil), c.res.FuncOrder...)
	for _, cf := range initialFuncs {
		c.checkFuncBody(cf)
	}

	// Pass 5: Static borrow & view lifetime safety checks (E_BORROW_MUT / E_BORROW_ESCAPE)
	c.checkBorrows()
}

func (c *Checker) hoistNestedReceivers(blk *ast.BlockStmt) {
	if blk == nil {
		return
	}
	for _, s := range blk.Stmts {
		switch st := s.(type) {
		case *ast.FuncDecl:
			if st.ReceiverType != nil {
				c.registerTopFunc(st)
			}
			c.hoistNestedReceivers(st.Body)
		case *ast.BlockStmt:
			c.hoistNestedReceivers(st)
		case *ast.IfStmt:
			c.hoistNestedReceivers(st.Then)
			if b, ok := st.Else.(*ast.BlockStmt); ok {
				c.hoistNestedReceivers(b)
			}
		case *ast.WhileStmt:
			c.hoistNestedReceivers(st.Body)
		case *ast.ForRangeStmt:
			c.hoistNestedReceivers(st.Body)
		}
	}
}

func (c *Checker) buildCheckedParams(owner string, rawParams []*ast.Param, allowUnannotated bool) []*CheckedParam {
	var params []*CheckedParam
	for i, p := range rawParams {
		if p.IsVariadic && i != len(rawParams)-1 {
			c.errorf(p.Pos, "variadic parameter %s in %s must be the last parameter", p.Name, owner)
		}
		if p.Type == nil {
			if !allowUnannotated {
				c.errorf(p.Pos, "parameter %s in %s requires a type annotation", p.Name, owner)
			}
			params = append(params, &CheckedParam{Name: p.Name, Type: TypeInvalid, IsVariadic: p.IsVariadic, Pos: p.Pos})
			continue
		}
		pt := c.resolveTypeRef(p.Type)
		if p.IsVariadic {
			params = append(params, &CheckedParam{
				Name:         p.Name,
				Type:         ListOf(pt),
				IsVariadic:   true,
				VariadicElem: pt,
				Pos:          p.Pos,
			})
		} else {
			params = append(params, &CheckedParam{Name: p.Name, Type: pt, Pos: p.Pos})
		}
	}
	return params
}

func (c *Checker) registerMethod(cls *ClassInfo, m *ast.FuncDecl) *CheckedFunc {
	return c.registerMethodWithSubst(cls, m, nil)
}

func (c *Checker) registerMethodWithSubst(cls *ClassInfo, m *ast.FuncDecl, subst map[string]*Type) *CheckedFunc {
	params := c.buildCheckedParams(cls.Name+"."+m.Name, m.Params, false)
	return c.registerMethodOverload(cls, m, params, subst, false)
}

func (c *Checker) registerMethodOverload(cls *ClassInfo, m *ast.FuncDecl, params []*CheckedParam, subst map[string]*Type, isOverload bool) *CheckedFunc {
	var retType *Type
	if m.ReturnType != nil {
		retType = c.resolveTypeRef(m.ReturnType)
	} else if m.Name == "init" || m.Name == "deinit" {
		retType = TypeNil
	}
	var substCopy map[string]*Type
	if len(subst) > 0 {
		substCopy = make(map[string]*Type, len(subst))
		for k, v := range subst {
			substCopy[k] = v
		}
	}
	mangled := fmt.Sprintf("cls_%s_%s", cls.Name, m.Name)
	if isOverload {
		mangled = fmt.Sprintf("cls_%s_%s__ov_%s", cls.Name, m.Name, mangleParamSuffix(params))
	}
	cf := &CheckedFunc{
		MangledName:    mangled,
		SourceName:     cls.Name + "." + m.Name,
		ReceiverType:   c.classType(cls),
		OwnerClass:     cls,
		IsMethod:       true,
		IsAbstract:     m.IsAbstract,
		IsVirtual:      m.IsVirtual || m.IsAbstract,
		Visibility:     m.Visibility,
		IsGetter:       m.IsGetter,
		IsSetter:       m.IsSetter,
		PropName:       m.PropName,
		Params:         params,
		ReturnType:     retType,
		TypeParamSubst: substCopy,
		Decl:           m,
		ExprTypes:      make(map[ast.Expr]*Type),
		VarDecls:       make(map[*ast.AssignStmt]bool),
		VarTypes:       make(map[ast.Node]*Type),
		CallInfo:       make(map[*ast.CallExpr]*CallTarget),
	}
	c.res.Functions[mangled] = cf
	c.res.FuncOrder = append(c.res.FuncOrder, cf)
	return cf
}

func (c *Checker) registerTopFunc(fn *ast.FuncDecl) {
	if fn.ReceiverType != nil {
		recvType := c.resolveTypeRef(fn.ReceiverType)
		key := recvType.String() + "." + fn.Name
		if _, exists := c.res.ReceiverFuncs[key]; exists {
			c.errorf(fn.Pos, "duplicate receiver function %s", key)
			return
		}
		params := c.buildCheckedParams(key, fn.Params, false)
		var retType *Type
		if fn.ReturnType != nil {
			retType = c.resolveTypeRef(fn.ReturnType)
		}
		mangled := fmt.Sprintf("recv_%s_%s", sanitizeTypeName(recvType), fn.Name)
		cf := &CheckedFunc{
			MangledName:  mangled,
			SourceName:   key,
			ReceiverType: recvType,
			IsMethod:     false,
			Params:       params,
			ReturnType:   retType,
			Decl:         fn,
			ExprTypes:    make(map[ast.Expr]*Type),
			VarDecls:     make(map[*ast.AssignStmt]bool),
			VarTypes:     make(map[ast.Node]*Type),
			CallInfo:     make(map[*ast.CallExpr]*CallTarget),
		}
		c.res.ReceiverFuncs[key] = cf
		c.res.Functions[mangled] = cf
		c.res.FuncOrder = append(c.res.FuncOrder, cf)
		return
	}

	hasUnannotated := false
	for i, p := range fn.Params {
		if p.IsVariadic && i != len(fn.Params)-1 {
			c.errorf(p.Pos, "variadic parameter %s in %s must be the last parameter", p.Name, fn.Name)
		}
		if p.Type == nil {
			hasUnannotated = true
		}
	}
	if len(fn.TypeParams) > 0 || hasUnannotated {
		if _, exists := c.templates[fn.Name]; exists {
			c.errorf(fn.Pos, "duplicate function declaration %s", fn.Name)
			return
		}
		c.templates[fn.Name] = fn
		return
	}

	params := c.buildCheckedParams(fn.Name, fn.Params, false)
	existingList := c.topFuncOverloads[fn.Name]
	for _, ex := range existingList {
		if SameParamSignature(ex.Params, params) {
			c.errorf(fn.Pos, "duplicate function declaration %s", fn.Name)
			return
		}
	}
	var retType *Type
	if fn.ReturnType != nil {
		retType = c.resolveTypeRef(fn.ReturnType)
	}
	mangled := "fn_" + fn.Name
	if fn.Name == "main" {
		mangled = "user_main"
	} else if len(existingList) > 0 {
		mangled = fmt.Sprintf("fn_%s__ov_%s", fn.Name, mangleParamSuffix(params))
	}
	cf := &CheckedFunc{
		MangledName: mangled,
		SourceName:  fn.Name,
		IsSide:      fn.IsSide,
		Params:      params,
		ReturnType:  retType,
		Decl:        fn,
		ExprTypes:   make(map[ast.Expr]*Type),
		VarDecls:    make(map[*ast.AssignStmt]bool),
		VarTypes:    make(map[ast.Node]*Type),
		CallInfo:    make(map[*ast.CallExpr]*CallTarget),
	}
	if len(existingList) == 0 {
		c.topFuncs[fn.Name] = cf
	}
	c.topFuncOverloads[fn.Name] = append(c.topFuncOverloads[fn.Name], cf)
	c.res.Functions[mangled] = cf
	c.res.FuncOrder = append(c.res.FuncOrder, cf)
}

func sanitizeTypeName(t *Type) string {
	s := t.String()
	s = strings.ReplaceAll(s, "?", "_opt")
	s = strings.ReplaceAll(s, "[", "list_")
	s = strings.ReplaceAll(s, "]", "")
	s = strings.ReplaceAll(s, "<", "_")
	s = strings.ReplaceAll(s, ">", "")
	return s
}

func (c *Checker) checkFuncBody(cf *CheckedFunc) {
	if cf.Checked {
		return
	}
	if cf.IsAbstract || cf.Decl == nil || cf.Decl.Body == nil {
		if cf.ReturnType == nil {
			cf.ReturnType = TypeNil
		}
		cf.Checked = true
		return
	}
	if cf.Checking {
		if cf.ReturnType == nil {
			c.errorf(cf.Decl.Pos, "recursive function %s requires an explicit return type annotation", cf.SourceName)
			cf.ReturnType = TypeInvalid
		}
		return
	}
	cf.Checking = true

	prevFunc := c.curFunc
	prevScope := c.curScope
	prevSubst := c.typeParamSubst
	prevLoop := c.loopDepth
	prevReturns := c.returnSeen
	prevImports := c.curImports

	c.curFunc = cf
	c.curScope = newScope(nil)
	c.typeParamSubst = cf.TypeParamSubst
	c.loopDepth = 0
	c.returnSeen = nil
	if cf.Decl != nil && cf.Decl.ModImports != nil {
		c.curImports = c.buildImportEnv(cf.Decl.ModImports, true)
	} else if cf.OwnerClass != nil && cf.OwnerClass.Decl != nil && cf.OwnerClass.Decl.ModImports != nil {
		c.curImports = c.buildImportEnv(cf.OwnerClass.Decl.ModImports, true)
	} else {
		c.curImports = c.rootImports
	}

	for _, p := range cf.Params {
		c.curScope.vars[p.Name] = &varEntry{typ: p.Type, isConst: false, pos: p.Pos}
		c.recordSymbol("param", cf.SourceName+"."+p.Name, p.Type, p.Pos)
	}

	c.checkBlockStatements(cf.Decl.Body)
	c.checkUnsettledFlowsOnExit(c.curScope)

	if cf.ReturnType == nil {
		if len(c.returnSeen) == 0 {
			cf.ReturnType = TypeNil
		} else {
			inferred := c.returnSeen[0]
			for _, rt := range c.returnSeen[1:] {
				if inferred.Equal(rt) {
					continue
				}
				if lub := c.commonSupertype(inferred, rt); lub != nil {
					inferred = lub
				} else if inferred.Kind != KindInvalid && rt.Kind != KindInvalid {
					c.errorf(cf.Decl.Pos, "inconsistent return types in %s: %s and %s", cf.SourceName, inferred, rt)
					inferred = TypeInvalid
				}
			}
			cf.ReturnType = inferred
		}
	} else if cf.ReturnType.Kind != KindNil && cf.ReturnType.Kind != KindInvalid {
		if !blockAlwaysReturns(cf.Decl.Body) {
			c.errorf(cf.Decl.Pos, "function %s expects return type %s, but not all control paths return a value", cf.SourceName, cf.ReturnType)
		}
	}

	kind := "func"
	if cf.IsMethod {
		kind = "method"
	}
	c.res.InferredSymbols = append(c.res.InferredSymbols, SymbolInfo{
		Kind: kind,
		Name: cf.SourceName,
		Type: formatFuncSig(cf),
		Pos:  cf.Decl.Pos,
	})

	cf.Checked = true
	cf.Checking = false

	c.curFunc = prevFunc
	c.curScope = prevScope
	c.typeParamSubst = prevSubst
	c.loopDepth = prevLoop
	c.returnSeen = prevReturns
	c.curImports = prevImports
}

func formatFuncSig(cf *CheckedFunc) string {
	var ps []string
	for _, p := range cf.Params {
		ps = append(ps, p.Name+": "+p.Type.String())
	}
	return fmt.Sprintf("(%s) -> %s", strings.Join(ps, ", "), cf.ReturnType.String())
}

func blockAlwaysReturns(b *ast.BlockStmt) bool {
	if b == nil {
		return false
	}
	for _, s := range b.Stmts {
		switch st := s.(type) {
		case *ast.ReturnStmt:
			return true
		case *ast.BlockStmt:
			if blockAlwaysReturns(st) {
				return true
			}
		case *ast.WithStmt:
			if blockAlwaysReturns(st.Body) {
				return true
			}
		case *ast.IfStmt:
			if st.Else != nil {
				thenRet := blockAlwaysReturns(st.Then)
				var elseRet bool
				switch e := st.Else.(type) {
				case *ast.BlockStmt:
					elseRet = blockAlwaysReturns(e)
				case *ast.IfStmt:
					elseRet = blockAlwaysReturns(&ast.BlockStmt{Stmts: []ast.Stmt{e}})
				}
				if thenRet && elseRet {
					return true
				}
			}
		case *ast.MatchStmt:
			hasCatchAll := false
			allRet := len(st.Arms) > 0
			for _, arm := range st.Arms {
				if arm.IsWildcard && arm.Guard == nil {
					hasCatchAll = true
				}
				var armRet bool
				if blk, ok := arm.Body.(*ast.BlockStmt); ok {
					armRet = blockAlwaysReturns(blk)
				} else {
					armRet = blockAlwaysReturns(&ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}})
				}
				if !armRet {
					allRet = false
				}
			}
			if hasCatchAll && allRet {
				return true
			}
		}
	}
	return false
}

func (c *Checker) checkBlockStatements(b *ast.BlockStmt) {
	if b == nil {
		return
	}
	for _, stmt := range b.Stmts {
		c.checkStmt(stmt)
	}
}

func (c *Checker) checkScopedBlock(b *ast.BlockStmt) {
	prev := c.curScope
	c.curScope = newScope(prev)
	c.checkBlockStatements(b)
	c.checkUnsettledFlowsOnExit(c.curScope)
	c.curScope = prev
}

func (c *Checker) setVarType(node ast.Node, t *Type) {
	c.res.VarTypes[node] = t
	if c.curFunc != nil {
		c.curFunc.VarTypes[node] = t
	}
}

func (c *Checker) setExprType(expr ast.Expr, t *Type) *Type {
	c.res.ExprTypes[expr] = t
	if c.curFunc != nil {
		c.curFunc.ExprTypes[expr] = t
	}
	return t
}

func (c *Checker) setCallTarget(call *ast.CallExpr, target *CallTarget) {
	c.res.CallTargets[call] = target
	if c.curFunc != nil {
		c.curFunc.CallInfo[call] = target
	}
}

func (c *Checker) checkStmt(stmt ast.Stmt) {
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		c.checkScopedBlock(s)

	case *ast.FuncDecl:
		if s.ReceiverType == nil {
			c.errorf(s.Pos, "nested non-receiver function %s is not supported", s.Name)
		}

	case *ast.VarDeclStmt:
		var expected *Type
		if s.Type != nil {
			expected = c.resolveTypeRef(s.Type)
		}
		valType := c.checkExprWithExpected(s.Value, expected)
		var declType *Type
		if expected != nil {
			declType = c.resolvePartialType(expected, valType)
			if hasWildcard(declType) {
				c.errorf(s.Pos, "could not fully infer wildcard type %s for variable %s", expected, s.Name)
				declType = TypeInvalid
			} else if !c.isAssignable(declType, valType) {
				errPos := s.Pos
				if s.Value != nil {
					vp := s.Value.NodePos()
					if vp.Line > 0 {
						errPos = vp
					}
				}
				c.errorDiag(
					"E_TYPE_MISMATCH",
					errPos,
					fmt.Sprintf("cannot assign value of type %s to variable %s of type %s", valType, s.Name, declType),
					fmt.Sprintf("change the value to %s or update the annotation on `%s`", declType, s.Name),
					s.Pos,
					fmt.Sprintf("variable `%s` declared here with type %s", s.Name, declType),
				)
			}
		} else {
			if valType.Kind == KindNil {
				c.errorf(s.Pos, "cannot infer type of %s from nil; specify an explicit type such as ClassName?", s.Name)
				declType = TypeInvalid
			} else {
				declType = valType
			}
		}
		if _, exists := c.curScope.lookupLocal(s.Name); exists {
			c.errorf(s.Pos, "variable %s is already declared in this scope", s.Name)
		}
		if s.IsAtomic {
			if declType.Kind != KindInt && declType.Kind != KindInvalid {
				c.errorf(s.Pos, "'atomic' variable %s currently requires int type, got %s", s.Name, declType)
			}
			c.res.AtomicVars[s] = true
		}
		if s.IsWatch {
			if !declType.IsNumeric() && declType.Kind != KindBool && declType.Kind != KindString && declType.Kind != KindInvalid {
				c.errorf(s.Pos, "'watch' variable %s requires a primitive type (int, float, bool, byte, string), got %s", s.Name, declType)
			}
			c.res.WatchVars[s] = declType
		}
		c.curScope.vars[s.Name] = &varEntry{
			typ:      declType,
			isConst:  s.IsConst,
			isAtomic: s.IsAtomic,
			isWatch:  s.IsWatch,
			pos:      s.Pos,
		}
		if declType.Kind == KindFlow {
			if s.Value != nil {
				c.markFlowSettled(s.Value)
			}
			c.recordUnsettledFlow(c.curScope, s.Name, s.Pos)
		}
		c.setVarType(s, declType)
		kind := "var"
		if s.IsConst {
			kind = "const"
		}
		c.recordSymbol(kind, s.Name, declType, s.Pos)

	case *ast.DestructureTupleStmt:
		c.checkDestructureTuple(s)

	case *ast.DestructureListStmt:
		c.checkDestructureList(s)

	case *ast.DestructureObjectStmt:
		c.checkDestructureObject(s)

	case *ast.UnpackFromStmt:
		c.checkUnpackFrom(s)

	case *ast.AssignStmt:
		c.checkAssign(s)

	case *ast.ExprStmt:
		// Support pipe receive syntax: `p >> a`
		if bin, ok := s.Expr.(*ast.BinaryExpr); ok && bin.Op == token.SHR {
			if id, isId := bin.Right.(*ast.IdentExpr); isId {
				lt := c.checkExpr(bin.Left)
				if lt.Kind == KindClass && lt.Name == "Pipe" {
					c.setExprType(bin, TypeInt)
					c.bindDestructureVar(bin, id.Name, TypeInt, false, id.Pos)
					c.setExprType(id, TypeInt)
					return
				}
			}
		}
		et := c.checkExpr(s.Expr)
		if et != nil && et.Kind == KindFlow {
			c.errorDiag("E_FLOW_UNHANDLED", s.Pos, "unsettled upflow discarded; call .down(), 'down', FlowGroup.add(), or .detach()", "assign the upflow to a variable and settle it with down or .detach()", token.Pos{}, "")
		}

	case *ast.ReturnStmt:
		if c.curFunc == nil {
			c.errorf(s.Pos, "return statement outside function")
			return
		}
		var valType *Type
		if s.Value == nil {
			valType = TypeNil
		} else {
			valType = c.checkExprWithExpected(s.Value, c.curFunc.ReturnType)
			if valType != nil && valType.Kind == KindFlow {
				c.markFlowSettled(s.Value)
			}
		}
		if c.curFunc.ReturnType != nil {
			if !c.isAssignable(c.curFunc.ReturnType, valType) {
				rpos := s.Pos
				if s.Value != nil && s.Value.NodePos().Line > 0 {
					rpos = s.Value.NodePos()
				}
				c.errorDiag(
					"E_RETURN_TYPE",
					rpos,
					fmt.Sprintf("cannot return %s from function %s expecting %s", valType, c.curFunc.SourceName, c.curFunc.ReturnType),
					fmt.Sprintf("return a value of type %s or update the function return type", c.curFunc.ReturnType),
					c.curFunc.Decl.Pos,
					fmt.Sprintf("function `%s` return type declared here", c.curFunc.SourceName),
				)
			}
		} else {
			c.returnSeen = append(c.returnSeen, valType)
		}

	case *ast.IfStmt:
		condType := c.checkExpr(s.Cond)
		if condType.Kind != KindBool && condType.Kind != KindInvalid {
			c.errorf(s.Cond.NodePos(), "if condition must be bool, got %s", condType)
		}
		prevThen := c.curScope
		c.curScope = newScope(prevThen)
		c.recordNonZeroFromCond(s.Cond, c.curScope)
		if isE, ok := s.Cond.(*ast.IsExpr); ok {
			if id, isId := isE.Expr.(*ast.IdentExpr); isId {
				if tt := c.res.IsTargetTypes[isE]; tt != nil && tt.Kind != KindInvalid {
					if origEnt, exists := prevThen.lookup(id.Name); exists && origEnt.typ.Kind == KindUnion {
						c.curScope.vars[id.Name] = &varEntry{typ: tt, isConst: true, pos: isE.Pos}
						c.res.NarrowedIfVars[s] = &NarrowedIfInfo{VarName: id.Name, TargetType: tt}
					}
				}
			}
		}
		c.checkBlockStatements(s.Then)
		c.checkUnsettledFlowsOnExit(c.curScope)
		c.curScope = prevThen
		if s.Else != nil {
			switch e := s.Else.(type) {
			case *ast.BlockStmt:
				c.checkScopedBlock(e)
			case *ast.IfStmt:
				c.checkStmt(e)
			}
		} else {
			c.recordNonZeroFromEarlyExitIf(s)
		}

	case *ast.MatchStmt:
		subjType := c.checkExpr(s.Subject)
		isErrSubj := subjType.Kind == KindClass && subjType.Name == "Error"
		for _, arm := range s.Arms {
			var armBindType *Type = subjType
			if arm.BindType != nil {
				tt := c.resolveTypeRef(arm.BindType)
				c.res.MatchArmTypes[arm] = tt
				armBindType = tt
				if subjType.Kind == KindUnion && tt.Kind != KindInvalid && subjType.UnionMemberIndex(tt) < 0 {
					c.errorf(arm.Pos, "type %s is not a member of union type %s", tt, subjType)
				}
			} else if !arm.IsWildcard {
				for _, pat := range arm.Patterns {
					if rng, isRange := pat.(*ast.RangeExpr); isRange {
						lt := c.checkExpr(rng.Start)
						rt := c.checkExpr(rng.End)
						if isErrSubj {
							if lt.Kind != KindInt && lt.Kind != KindInvalid {
								c.errorf(rng.Start.NodePos(), "Error range pattern expects int code, got %s", lt)
							}
							if rt.Kind != KindInt && rt.Kind != KindInvalid {
								c.errorf(rng.End.NodePos(), "Error range pattern expects int code, got %s", rt)
							}
							c.setExprType(rng, TypeInt)
						} else {
							if subjType.Kind != KindInvalid && !subjType.IsNumeric() && subjType.Kind != KindString {
								c.errorf(rng.Pos, "range pattern requires ordered subject type (int, float, byte, string), got %s", subjType)
							}
							if lt.Kind != KindInvalid && subjType.Kind != KindInvalid && !lt.Equal(subjType) {
								c.errorf(rng.Start.NodePos(), "range start type %s does not match subject type %s", lt, subjType)
							}
							if rt.Kind != KindInvalid && subjType.Kind != KindInvalid && !rt.Equal(subjType) {
								c.errorf(rng.End.NodePos(), "range end type %s does not match subject type %s", rt, subjType)
							}
							c.setExprType(rng, subjType)
						}
					} else {
						pt := c.checkExpr(pat)
						if isErrSubj {
							if pt.Kind != KindInt && pt.Kind != KindString && pt.Kind != KindInvalid && !pt.Equal(subjType) {
								c.errorf(pat.NodePos(), "Error match pattern expects int code, string message, or Error, got %s", pt)
							}
						} else if subjType.Kind != KindInvalid && pt.Kind != KindInvalid && !IsAssignable(subjType, pt) && !(subjType.IsHeapHandle() && pt.Kind == KindNil) {
							c.errorf(pat.NodePos(), "match pattern type %s does not match subject type %s", pt, subjType)
						}
					}
				}
			}
			prev := c.curScope
			c.curScope = newScope(prev)
			if arm.BindName != "" && arm.BindName != "_" {
				c.curScope.vars[arm.BindName] = &varEntry{typ: armBindType, isConst: true, pos: arm.Pos}
				c.recordSymbol("var", arm.BindName, armBindType, arm.Pos)
			}
			if arm.Guard != nil {
				gt := c.checkExpr(arm.Guard)
				if gt.Kind != KindBool && gt.Kind != KindInvalid {
					c.errorf(arm.Guard.NodePos(), "match guard must be bool, got %s", gt)
				}
			}
			c.checkStmt(arm.Body)
			c.curScope = prev
		}

	case *ast.WithStmt:
		c.checkWithStmt(s)

	case *ast.OutStmt:
		c.checkOutStmt(s)

	case *ast.AssertStmt:
		c.checkAssertStmt(s)

	case *ast.NoErrorStmt:
		c.checkNoErrorStmt(s)

	case *ast.ThrowStmt:
		if c.isErrorForbidden("ThrowError") {
			c.errorf(s.Pos, "violates 'no ThrowError' guarantee: throw statement not allowed in this scope")
		}
		vt := c.checkExpr(s.Value)
		if vt.Kind != KindInvalid && vt.Kind != KindString && !(vt.Kind == KindClass && vt.Name == "Error") {
			c.errorf(s.Pos, "throw expects an Error or string message, got %s", vt)
		}

	case *ast.TryStmt:
		c.checkScopedBlock(s.Body)
		tErr := ClassOf("Error")
		if s.CatchBody != nil {
			prev := c.curScope
			c.curScope = newScope(prev)
			c.curScope.vars[s.CatchVar] = &varEntry{typ: tErr, isConst: true, pos: s.Pos}
			c.recordSymbol("var", s.CatchVar, tErr, s.Pos)
			c.checkBlockStatements(s.CatchBody)
			c.curScope = prev
		} else if len(s.CatchArms) > 0 {
			for _, arm := range s.CatchArms {
				if !arm.IsWildcard {
					for _, pat := range arm.Patterns {
						if rng, isRng := pat.(*ast.RangeExpr); isRng {
							lt := c.checkExpr(rng.Start)
							rt := c.checkExpr(rng.End)
							if lt.Kind != KindInt && lt.Kind != KindInvalid {
								c.errorf(rng.Start.NodePos(), "catch range pattern expects int error code, got %s", lt)
							}
							if rt.Kind != KindInt && rt.Kind != KindInvalid {
								c.errorf(rng.End.NodePos(), "catch range pattern expects int error code, got %s", rt)
							}
							c.setExprType(rng, TypeInt)
						} else {
							pt := c.checkExpr(pat)
							if pt.Kind != KindInt && pt.Kind != KindString && pt.Kind != KindInvalid {
								c.errorf(pat.NodePos(), "catch pattern expects int error code or string message, got %s", pt)
							}
						}
					}
				}
				prev := c.curScope
				c.curScope = newScope(prev)
				if arm.BindName != "" {
					c.curScope.vars[arm.BindName] = &varEntry{typ: tErr, isConst: true, pos: arm.Pos}
					c.recordSymbol("var", arm.BindName, tErr, arm.Pos)
				}
				if arm.Guard != nil {
					gt := c.checkExpr(arm.Guard)
					if gt.Kind != KindBool && gt.Kind != KindInvalid {
						c.errorf(arm.Guard.NodePos(), "catch guard must be bool, got %s", gt)
					}
				}
				c.checkStmt(arm.Body)
				c.curScope = prev
			}
		}
		if s.Finally != nil {
			c.checkScopedBlock(s.Finally)
		}

	case *ast.WhileStmt:
		condType := c.checkExpr(s.Cond)
		if condType.Kind != KindBool && condType.Kind != KindInvalid {
			c.errorf(s.Cond.NodePos(), "while condition must be bool, got %s", condType)
		}
		c.loopDepth++
		c.checkScopedBlock(s.Body)
		c.loopDepth--

	case *ast.ForRangeStmt:
		if s.Start != nil {
			st := c.checkExpr(s.Start)
			if st.Kind != KindInt && st.Kind != KindInvalid {
				c.errorf(s.Start.NodePos(), "range start must be int, got %s", st)
			}
		}
		et := c.checkExpr(s.End)
		if et.Kind != KindInt && et.Kind != KindInvalid {
			c.errorf(s.End.NodePos(), "range end must be int, got %s", et)
		}
		if s.Step != nil {
			sp := c.checkExpr(s.Step)
			if sp.Kind != KindInt && sp.Kind != KindInvalid {
				c.errorf(s.Step.NodePos(), "range step must be int, got %s", sp)
			}
		}
		prev := c.curScope
		c.curScope = newScope(prev)
		c.curScope.vars[s.VarName] = &varEntry{typ: TypeInt, isConst: false, pos: s.Pos}
		c.setVarType(s, TypeInt)
		c.recordSymbol("var", s.VarName, TypeInt, s.Pos)
		c.loopDepth++
		c.checkBlockStatements(s.Body)
		c.loopDepth--
		c.curScope = prev

	case *ast.ForEachStmt:
		iterType := c.checkExpr(s.Iterable)
		prev := c.curScope
		c.curScope = newScope(prev)
		if elem := iterType.BaseListElem(); elem != nil {
			if s.IndexName != "" && s.IndexName != "_" {
				c.curScope.vars[s.IndexName] = &varEntry{typ: TypeInt, isConst: false, pos: s.Pos}
				c.recordSymbol("var", s.IndexName, TypeInt, s.Pos)
			}
			if s.ValueName != "_" {
				c.curScope.vars[s.ValueName] = &varEntry{typ: elem, isConst: false, pos: s.Pos}
				c.recordSymbol("var", s.ValueName, elem, s.Pos)
			}
		} else if mk, mv := iterType.BaseMapTypes(); mk != nil {
			if s.IndexName != "" {
				if s.IndexName != "_" {
					c.curScope.vars[s.IndexName] = &varEntry{typ: mk, isConst: false, pos: s.Pos}
					c.recordSymbol("var", s.IndexName, mk, s.Pos)
				}
				if s.ValueName != "_" {
					c.curScope.vars[s.ValueName] = &varEntry{typ: mv, isConst: false, pos: s.Pos}
					c.recordSymbol("var", s.ValueName, mv, s.Pos)
				}
			} else if s.ValueName != "_" {
				c.curScope.vars[s.ValueName] = &varEntry{typ: mk, isConst: false, pos: s.Pos}
				c.recordSymbol("var", s.ValueName, mk, s.Pos)
			}
		} else if iterType.Kind == KindString {
			if s.IndexName != "" && s.IndexName != "_" {
				c.curScope.vars[s.IndexName] = &varEntry{typ: TypeInt, isConst: false, pos: s.Pos}
				c.recordSymbol("var", s.IndexName, TypeInt, s.Pos)
			}
			if s.ValueName != "_" {
				c.curScope.vars[s.ValueName] = &varEntry{typ: TypeString, isConst: false, pos: s.Pos}
				c.recordSymbol("var", s.ValueName, TypeString, s.Pos)
			}
		} else if iterType.Kind != KindInvalid {
			c.errorf(s.Iterable.NodePos(), "for-in loop requires a list, Map, or str, got %s", iterType)
		}
		c.loopDepth++
		c.checkBlockStatements(s.Body)
		c.loopDepth--
		c.curScope = prev

	case *ast.EnumDecl:
		c.registerEnumDecl(s)

	case *ast.PassStmt:
		// explicit no-op

	case *ast.BreakStmt:
		if c.loopDepth == 0 {
			c.errorf(s.Pos, "break statement outside of loop")
		}

	case *ast.ContinueStmt:
		if c.loopDepth == 0 {
			c.errorf(s.Pos, "continue statement outside of loop")
		}
	}
}

func (c *Checker) checkAssign(s *ast.AssignStmt) {
	switch target := s.Target.(type) {
	case *ast.IdentExpr:
		// Support pipe receive syntax: `a <<= p`
		if s.Op == token.SHL_ASSIGN {
			valType := c.checkExpr(s.Value)
			if valType.Kind == KindClass && valType.Name == "Pipe" {
				entry, exists := c.curScope.lookup(target.Name)
				if !exists {
					c.curScope.vars[target.Name] = &varEntry{typ: TypeInt, isConst: false, pos: s.Pos}
					c.res.VarDecls[s] = true
					if c.curFunc != nil {
						c.curFunc.VarDecls[s] = true
					}
					c.setVarType(s, TypeInt)
					c.setExprType(target, TypeInt)
					c.recordSymbol("var", target.Name, TypeInt, s.Pos)
					return
				}
				if entry.typ.IsFrozenType() {
					c.errorf(s.Pos, "cannot reassign frozen variable %s of type %s", target.Name, entry.typ)
				} else if entry.isConst {
					c.errorf(s.Pos, "cannot assign to constant %s", target.Name)
				} else if entry.typ.Kind != KindInt && !(entry.typ.Kind == KindClass && entry.typ.Name == "Atomic") {
					c.errorf(s.Pos, "cannot receive int from Pipe into %s of type %s", target.Name, entry.typ)
				}
				c.setExprType(target, entry.typ)
				return
			}
		}
		entry, exists := c.curScope.lookup(target.Name)
		if !exists {
			if s.Op != token.ASSIGN {
				c.errorf(s.Pos, "cannot use compound assignment %s on undeclared variable %s", s.Op, target.Name)
				return
			}
			valType := c.checkExpr(s.Value)
			if valType.Kind == KindNil {
				c.errorf(s.Pos, "cannot infer type of %s from nil; specify an explicit type annotation", target.Name)
				valType = TypeInvalid
			}
			c.curScope.vars[target.Name] = &varEntry{typ: valType, isConst: false, pos: s.Pos}
			if valType.Kind == KindFlow {
				c.markFlowSettled(s.Value)
				c.recordUnsettledFlow(c.curScope, target.Name, s.Pos)
			}
			c.res.VarDecls[s] = true
			if c.curFunc != nil {
				c.curFunc.VarDecls[s] = true
			}
			c.setVarType(s, valType)
			c.setExprType(target, valType)
			c.recordSymbol("var", target.Name, valType, s.Pos)
			return
		}
		if entry.typ.IsFrozenType() {
			c.errorf(s.Pos, "cannot reassign frozen variable %s of type %s", target.Name, entry.typ)
		} else if entry.isConst {
			c.errorf(s.Pos, "cannot assign to constant %s", target.Name)
		}
		c.setExprType(target, entry.typ)
		valType := c.checkExprWithExpected(s.Value, entry.typ)
		c.checkAssignOpTypes(s.Pos, s.Op, entry.typ, valType, target.Name)
		if entry.isAtomic {
			c.res.AtomicVars[s] = true
		}
		if entry.isWatch {
			c.res.WatchVars[s] = entry.typ
		}
		if entry.typ.Kind == KindFlow {
			for cur := c.curScope; cur != nil; cur = cur.parent {
				if cur.unsettledFlows != nil {
					if _, stillUnsettled := cur.unsettledFlows[target.Name]; stillUnsettled {
						c.errorf(s.Pos, "[E_FLOW_UNHANDLED] upflow '%s' overwritten before calling .down(), FlowGroup.add(), or .detach()", target.Name)
						break
					}
				}
			}
			c.markFlowSettled(s.Value)
			c.recordUnsettledFlow(c.curScope, target.Name, s.Pos)
		}

	case *ast.FieldAccessExpr:
		c.checkNotFrozenTarget(target.Object, s.Pos, "field mutation")
		objType := c.checkExpr(target.Object)
		clsName := objType.BaseClassName()
		if clsName == "" {
			if objType.Kind != KindInvalid {
				c.errorf(target.Pos, "cannot assign field %s on non-class type %s", target.Field, objType)
			}
			return
		}
		cls := c.res.Classes[clsName]
		if setter, hasSetter := cls.Setters[target.Field]; hasSetter {
			c.checkVisibility(target.Pos, setter.Visibility, setter.OwnerClass.Name, "property setter", target.Field)
			if len(setter.Params) != 1 {
				c.errorf(setter.Decl.Pos, "setter %s.%s must take 1 parameter", cls.Name, target.Field)
				return
			}
			propType := setter.Params[0].Type
			c.setExprType(target, propType)
			valType := c.checkExprWithExpected(s.Value, propType)
			c.checkAssignOpTypes(s.Pos, s.Op, propType, valType, cls.Name+"."+target.Field)
			c.res.PropSetters[s] = setter
			if s.Op != token.ASSIGN {
				if getter, hasGetter := cls.Getters[target.Field]; hasGetter {
					c.res.PropGetters[target] = getter
				} else {
					c.errorf(s.Pos, "compound assignment on write-only property %s.%s requires a getter", cls.Name, target.Field)
				}
			}
			return
		}
		if _, hasGetter := cls.Getters[target.Field]; hasGetter {
			c.errorf(s.Pos, "property %s.%s is read-only (no 'set' accessor defined)", cls.Name, target.Field)
			return
		}
		fi, ok := cls.FieldMap[target.Field]
		if !ok {
			c.errorf(target.Pos, "class %s has no field %s", cls.Name, target.Field)
			return
		}
		c.checkVisibility(target.Pos, fi.Visibility, fi.OwnerClass, "field", fi.Name)
		if fi.IsConst && !(c.curFunc != nil && c.curFunc.IsMethod && c.curFunc.Decl.Name == "init" && c.curFunc.ReceiverType.Equal(ClassOf(cls.Name))) {
			c.errorf(s.Pos, "cannot modify constant field %s.%s", cls.Name, fi.Name)
		}
		c.setExprType(target, fi.Type)
		valType := c.checkExprWithExpected(s.Value, fi.Type)
		c.checkAssignOpTypes(s.Pos, s.Op, fi.Type, valType, cls.Name+"."+fi.Name)

	case *ast.IndexExpr:
		c.checkNotFrozenTarget(target.Object, s.Pos, "index mutation")
		objType := c.checkExpr(target.Object)
		idxType := c.checkExpr(target.Index)
		if mk, mv := objType.BaseMapTypes(); mk != nil {
			if !c.isAssignable(mk, idxType) {
				c.errorf(target.Index.NodePos(), "map key must be %s, got %s", mk, idxType)
			}
			c.setExprType(target, mv)
			valType := c.checkExprWithExpected(s.Value, mv)
			c.checkAssignOpTypes(s.Pos, s.Op, mv, valType, objType.String()+"[]")
			return
		}
		if idxType.Kind != KindInt && idxType.Kind != KindInvalid {
			c.errorf(target.Index.NodePos(), "index must be int, got %s", idxType)
		}
		elemType := objType.BaseListElem()
		if elemType == nil {
			if objType.Kind != KindInvalid {
				c.errorf(target.Pos, "cannot assign into index of non-list type %s", objType)
			}
			return
		}
		c.setExprType(target, elemType)
		valType := c.checkExprWithExpected(s.Value, elemType)
		c.checkAssignOpTypes(s.Pos, s.Op, elemType, valType, objType.String()+"[]")

	default:
		c.errorf(s.Pos, "invalid assignment target")
	}
}

func (c *Checker) checkAssignOpTypes(pos token.Pos, op token.TokenType, targetType, valType *Type, label string) {
	if targetType.Kind == KindInvalid || valType.Kind == KindInvalid {
		return
	}
	if targetType.Kind == KindClass && targetType.Name == "Atomic" && valType.Kind == KindInt {
		switch op {
		case token.ASSIGN, token.ADD_ASSIGN, token.SUB_ASSIGN, token.BIT_AND_ASSIGN, token.BIT_OR_ASSIGN, token.BIT_XOR_ASSIGN:
			return
		}
	}
	if op == token.ASSIGN {
		if !c.isAssignable(targetType, valType) {
			c.errorf(pos, "type mismatch assigning %s to %s of type %s", valType, label, targetType)
		}
		return
	}
	if op == token.ADD_ASSIGN && targetType.Kind == KindString && valType.Kind == KindString {
		return
	}
	switch op {
	case token.BIT_AND_ASSIGN, token.BIT_OR_ASSIGN, token.BIT_XOR_ASSIGN, token.SHL_ASSIGN, token.SHR_ASSIGN, token.MOD_ASSIGN:
		if !targetType.IsInteger() || !targetType.Equal(valType) {
			c.errorf(pos, "operator %s requires matching int or byte operands, got %s and %s", op, targetType, valType)
		}
		return
	case token.FLOOR_DIV_ASSIGN, token.POW_ASSIGN:
		if (targetType.Kind != KindInt && targetType.Kind != KindFloat) || !targetType.Equal(valType) {
			c.errorf(pos, "operator %s requires matching int or float operands, got %s and %s", op, targetType, valType)
		}
		return
	}
	if !targetType.IsNumeric() || !targetType.Equal(valType) {
		c.errorf(pos, "operator %s is not valid for %s and %s", op, targetType, valType)
	}
}

func (c *Checker) checkExpr(expr ast.Expr) *Type {
	return c.checkExprWithExpected(expr, nil)
}

func (c *Checker) checkExprWithExpected(expr ast.Expr, expected *Type) *Type {
	if expr == nil {
		return TypeInvalid
	}
	switch e := expr.(type) {
	case *ast.NilLit:
		return c.setExprType(e, TypeNil)
	case *ast.BoolLit:
		return c.setExprType(e, TypeBool)
	case *ast.IntLit:
		if expected != nil && expected.Kind == KindInt {
			return c.setExprType(e, expected)
		}
		if expected != nil && expected.Kind == KindUnion {
			var intMatch *Type
			count := 0
			for _, m := range expected.Params {
				if m.Kind == KindInt {
					intMatch = m
					count++
				}
			}
			if count == 1 && intMatch != nil {
				return c.setExprType(e, intMatch)
			}
		}
		return c.setExprType(e, TypeInt)
	case *ast.FloatLit:
		if expected != nil && expected.Kind == KindFloat {
			return c.setExprType(e, expected)
		}
		return c.setExprType(e, TypeFloat)
	case *ast.ByteLit:
		return c.setExprType(e, TypeByte)
	case *ast.StringLit:
		return c.setExprType(e, TypeString)
	case *ast.PipeLitExpr:
		if e.Capacity != nil {
			ct := c.checkExpr(e.Capacity)
			if ct.Kind != KindInt && ct.Kind != KindInvalid {
				c.errorf(e.Capacity.NodePos(), "pipe literal capacity must be int, got %s", ct)
			}
		}
		for _, iv := range e.InitValues {
			it := c.checkExpr(iv)
			if it.Kind != KindInt && it.Kind != KindInvalid {
				c.errorf(iv.NodePos(), "pipe literal initial values must be int, got %s", it)
			}
		}
		return c.setExprType(e, ClassOf("Pipe"))

	case *ast.FStringExpr:
		for _, part := range e.Parts {
			if part.IsExpr {
				c.checkExpr(part.Expr)
			}
		}
		return c.setExprType(e, TypeString)
	case *ast.ListLit:
		if len(e.Elements) == 0 {
			if expected != nil {
				if elem := expected.BaseListElem(); elem != nil {
					return c.setExprType(e, ListOf(elem))
				}
			}
			c.errorf(e.Pos, "cannot infer element type of empty list literal '[]'; specify a list type annotation or use list(n, fill)")
			return c.setExprType(e, TypeInvalid)
		}
		var elemExpected *Type
		if expected != nil {
			elemExpected = expected.BaseListElem()
			if elemExpected != nil && elemExpected.Kind == KindWildcard {
				elemExpected = nil
			}
		}
		var firstType *Type
		for i, elemExpr := range e.Elements {
			var et *Type
			if sp, isSpread := elemExpr.(*ast.SpreadExpr); isSpread {
				st := c.checkExpr(sp.Expr)
				if le := st.BaseListElem(); le != nil {
					et = le
					c.setExprType(sp, st)
				} else {
					if st.Kind != KindInvalid {
						c.errorf(sp.Pos, "list spread '...' requires a list, got %s", st)
					}
					et = TypeInvalid
					c.setExprType(sp, TypeInvalid)
				}
			} else {
				et = c.checkExprWithExpected(elemExpr, elemExpected)
			}
			if i == 0 {
				firstType = et
				if elemExpected != nil && c.isAssignable(elemExpected, firstType) {
					firstType = elemExpected
				}
				continue
			}
			if !c.isAssignable(firstType, et) {
				if elemExpected == nil {
					if lub := c.commonSupertype(firstType, et); lub != nil {
						firstType = lub
						continue
					}
				}
				c.errorf(elemExpr.NodePos(), "list literal element %d has type %s, expected %s", i, et, firstType)
			}
		}
		if firstType == nil || firstType.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		return c.setExprType(e, ListOf(firstType))

	case *ast.MapLit:
		return c.checkMapLit(e, expected)

	case *ast.LambdaExpr:
		var expParams []*Type
		var expRet *Type
		if expected != nil && expected.Kind == KindFunc {
			expParams = expected.Params
			expRet = expected.Elem
		}
		_, ft := c.checkLambda(e, expParams, expRet, false)
		return ft

	case *ast.ThisExpr:
		if c.curFunc == nil || c.curFunc.ReceiverType == nil {
			c.errorf(e.Pos, "'this' can only be used inside a class method or receiver function")
			return c.setExprType(e, TypeInvalid)
		}
		return c.setExprType(e, c.curFunc.ReceiverType)

	case *ast.SuperExpr:
		if c.curFunc == nil || c.curFunc.OwnerClass == nil || c.curFunc.OwnerClass.Parent == nil {
			c.errorf(e.Pos, "'super' can only be used inside a method of a class that inherits from a base class")
			return c.setExprType(e, TypeInvalid)
		}
		return c.setExprType(e, c.classType(c.curFunc.OwnerClass.Parent))

	case *ast.FreezeExpr:
		var innerExp *Type
		if expected != nil && expected.Kind == KindFreeze {
			innerExp = expected.Elem
		}
		inner := c.checkExprWithExpected(e.Expr, innerExp)
		if inner.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		return c.setExprType(e, FreezeOf(inner))

	case *ast.TupleExpr:
		return c.checkTupleExpr(e, expected)

	case *ast.SpreadExpr:
		inner := c.checkExpr(e.Expr)
		if inner.BaseListElem() == nil && inner.Kind != KindInvalid {
			c.errorf(e.Pos, "spread operator '...' requires a list expression, got %s", inner)
			return c.setExprType(e, TypeInvalid)
		}
		return c.setExprType(e, inner)

	case *ast.IdentExpr:
		if entry, ok := c.curScope.lookup(e.Name); ok {
			return c.setExprType(e, entry.typ)
		}
		if fn, ok := c.topFuncs[e.Name]; ok && !fn.IsSide {
			var ps []*Type
			for _, p := range fn.Params {
				ps = append(ps, p.Type)
			}
			ret := fn.ReturnType
			if ret == nil {
				if !fn.Checked && !fn.Checking {
					c.checkFuncBody(fn)
				}
				ret = fn.ReturnType
			}
			if ret == nil {
				ret = TypeNil
			}
			c.res.FuncRefs[e] = fn
			return c.setExprType(e, FuncOf(ps, ret))
		}
		names, posMap := c.collectVisibleVarNames()
		help := ""
		var relPos token.Pos
		relMsg := ""
		if sug := diag.SuggestName(e.Name, names); sug != "" {
			if sp, ok := posMap[sug]; ok && sp.Line > 0 {
				help = fmt.Sprintf("did you mean `%s` (defined at line %d)?", sug, sp.Line)
				relPos = sp
				relMsg = fmt.Sprintf("`%s` defined here", sug)
			} else {
				help = fmt.Sprintf("did you mean `%s`?", sug)
			}
		}
		c.errorDiag("E_UNDEFINED_NAME", e.Pos, fmt.Sprintf("undefined variable %s", e.Name), help, relPos, relMsg)
		return c.setExprType(e, TypeInvalid)

	case *ast.IsExpr:
		return c.setExprType(e, c.checkIsExpr(e))

	case *ast.QueryExpr:
		return c.setExprType(e, c.checkQueryExpr(e))

	case *ast.UpExpr:
		return c.setExprType(e, c.checkUpExpr(e))

	case *ast.DownExpr:
		return c.setExprType(e, c.checkDownExpr(e))

	case *ast.SideExpr:
		return c.setExprType(e, c.checkSideExpr(e))

	case *ast.UnaryExpr:
		var opExpected *Type
		if e.Op == token.SUB {
			opExpected = expected
		}
		ot := c.checkExprWithExpected(e.Operand, opExpected)
		if ot.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		switch e.Op {
		case token.SUB:
			if ot.Kind != KindInt && ot.Kind != KindFloat {
				c.errorf(e.Pos, "unary '-' requires int or float, got %s", ot)
				return c.setExprType(e, TypeInvalid)
			}
			return c.setExprType(e, ot)
		case token.NOT:
			if ot.Kind != KindBool {
				c.errorf(e.Pos, "unary '!' requires bool, got %s", ot)
				return c.setExprType(e, TypeInvalid)
			}
			return c.setExprType(e, TypeBool)
		case token.BIT_NOT:
			if !ot.IsInteger() {
				c.errorf(e.Pos, "unary '~' requires int or byte, got %s", ot)
				return c.setExprType(e, TypeInvalid)
			}
			return c.setExprType(e, ot)
		default:
			c.errorf(e.Pos, "unknown unary operator %s", e.Op)
			return c.setExprType(e, TypeInvalid)
		}

	case *ast.BinaryExpr:
		lt := c.checkExpr(e.Left)
		rt := c.checkExpr(e.Right)
		c.checkDivByZeroGuarantee(e.Pos, e.Op, e.Right)
		if lt.Kind == KindInvalid || rt.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		lt, rt = lt.UnwrapFreeze(), rt.UnwrapFreeze()
		lt, rt = c.coerceNumericPair(e.Left, lt, e.Right, rt)
		return c.setExprType(e, c.checkBinaryOp(e.Pos, e.Op, lt, rt))

	case *ast.FieldAccessExpr:
		if id, ok := e.Object.(*ast.IdentExpr); ok {
			if _, isVar := c.curScope.lookup(id.Name); !isVar {
				if en := c.lookupEnum(id.Name); en != nil {
					if en.IsString {
						if sv, has := en.StrVals[e.Field]; has {
							c.res.EnumValues[e] = &EnumValue{IsString: true, StrVal: sv}
							return c.setExprType(e, TypeString)
						}
					} else {
						if iv, has := en.IntVals[e.Field]; has {
							c.res.EnumValues[e] = &EnumValue{IsString: false, IntVal: iv}
							return c.setExprType(e, TypeInt)
						}
					}
					var ems []string
					for k := range en.IntVals {
						ems = append(ems, k)
					}
					for k := range en.StrVals {
						ems = append(ems, k)
					}
					help := ""
					if sug := diag.SuggestName(e.Field, ems); sug != "" {
						help = fmt.Sprintf("did you mean `%s.%s`?", en.Name, sug)
					}
					c.errorDiag("E_UNDEFINED_ENUM", e.Pos, fmt.Sprintf("enum %s has no member %s", en.Name, e.Field), help, token.Pos{}, "")
					return c.setExprType(e, TypeInvalid)
				}
			}
		}
		ot := c.checkExpr(e.Object)
		if ot.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		clsName := ot.BaseClassName()
		if clsName == "" {
			c.errorf(e.Pos, "type %s has no field %s", ot, e.Field)
			return c.setExprType(e, TypeInvalid)
		}
		cls := c.res.Classes[clsName]
		if getter, hasGetter := cls.Getters[e.Field]; hasGetter {
			c.checkVisibility(e.Pos, getter.Visibility, getter.OwnerClass.Name, "property getter", e.Field)
			if getter.ReturnType == nil && !getter.Checked {
				c.checkFuncBody(getter)
			}
			c.res.PropGetters[e] = getter
			return c.setExprType(e, getter.ReturnType)
		}
		fi, ok := cls.FieldMap[e.Field]
		if !ok {
			var fnames []string
			for _, fi := range cls.Fields {
				fnames = append(fnames, fi.Name)
			}
			help := ""
			if sug := diag.SuggestName(e.Field, fnames); sug != "" {
				help = fmt.Sprintf("did you mean `.%s`?", sug)
			}
			c.errorDiag("E_UNDEFINED_FIELD", e.Pos, fmt.Sprintf("class %s has no field %s", cls.Name, e.Field), help, token.Pos{}, "")
			return c.setExprType(e, TypeInvalid)
		}
		c.checkVisibility(e.Pos, fi.Visibility, fi.OwnerClass, "field", fi.Name)
		return c.setExprType(e, fi.Type)

	case *ast.IndexExpr:
		ot := c.checkExpr(e.Object)
		it := c.checkExpr(e.Index)
		if ot.Kind == KindInvalid {
			return c.setExprType(e, TypeInvalid)
		}
		if mk, mv := ot.BaseMapTypes(); mk != nil {
			if !c.isAssignable(mk, it) {
				c.errorf(e.Index.NodePos(), "map key must be %s, got %s", mk, it)
			}
			return c.setExprType(e, mv)
		}
		if it.Kind != KindInt && it.Kind != KindInvalid {
			c.errorf(e.Index.NodePos(), "index must be int, got %s", it)
		}
		if elem := ot.BaseListElem(); elem != nil {
			return c.setExprType(e, elem)
		}
		if ot.Kind == KindString {
			return c.setExprType(e, TypeString)
		}
		c.errorf(e.Pos, "type %s is not indexable", ot)
		return c.setExprType(e, TypeInvalid)

	case *ast.CallExpr:
		return c.setExprType(e, c.checkCall(e))

	default:
		return c.setExprType(expr, TypeInvalid)
	}
}

func (c *Checker) checkUpExpr(u *ast.UpExpr) *Type {
	// Form 1: `up fn(args...)` or `up asyncio.read_file(...)` -> launches concurrent flow returning upflow<ReturnType>
	if call, isCall := u.Target.(*ast.CallExpr); isCall {
		retType := c.checkExpr(call)
		if retType.Kind == KindInvalid {
			return TypeInvalid
		}
		ct := c.res.CallTargets[call]
		if ct != nil && ct.Kind == CallSysStatic && ct.SysMethod != nil && ct.SysMethod.AsyncStartLLVM != "" {
			return FlowOf(retType)
		}
		if ct == nil || ct.Kind != CallFunc {
			c.errorf(u.Pos, "'up' flow spawn requires a function or async stdlib call")
			return TypeInvalid
		}
		if ct.Func.IsSide {
			c.errorf(u.Pos, "use 'side %s(...)' to create a side routine; 'up' launches parallel upflows", ct.Func.SourceName)
			return TypeInvalid
		}
		isNonSendable := func(t *Type) bool {
			if t == nil || t.Kind == KindInvalid {
				return false
			}
			u := t.UnwrapFreeze()
			if u.Kind == KindOptional && u.Elem != nil {
				u = u.Elem.UnwrapFreeze()
			}
			if u.IsHeapHandle() || u.Kind == KindFlow || u.Kind == KindWeak || u.Kind == KindSide {
				return true
			}
			if u.Kind == KindTuple {
				for _, pt := range u.Params {
					if pt != nil && (pt.IsHeapHandle() || pt.Kind == KindFlow || pt.Kind == KindWeak || pt.Kind == KindSide) {
						return true
					}
				}
			}
			return false
		}
		for i, a := range call.Args {
			at := c.res.ExprTypes[a]
			if isNonSendable(at) {
				c.errorDiag("E_NOT_SENDABLE", a.NodePos(), fmt.Sprintf("argument %d of parallel 'up' flow cannot pass thread-local handle of type %s", i+1, at), "pass scalar/str values or communicate via Pipe", token.Pos{}, "")
			}
		}
		if isNonSendable(retType) {
			c.errorDiag("E_NOT_SENDABLE", u.Pos, fmt.Sprintf("parallel 'up' flow supports primitive, string, or nil return types, got %s", retType), "return a scalar, str, or enum value", token.Pos{}, "")
		}
		return FlowOf(retType)
	}

	// Form 2: `up handle` -> promotes a heap handle (class or list) one scope level up
	t := c.checkExpr(u.Target)
	if t.Kind == KindInvalid {
		return TypeInvalid
	}
	if !t.IsHeapHandle() {
		c.errorf(u.Pos, "'up' expects either a function call to launch a task or a class/list handle to lift, got %s", t)
		return TypeInvalid
	}
	return TypeNil
}

func (c *Checker) checkSideExpr(se *ast.SideExpr) *Type {
	retType := c.checkExpr(se.Call)
	if retType.Kind == KindInvalid {
		return TypeInvalid
	}
	ct := c.res.CallTargets[se.Call]
	if ct == nil || ct.Kind != CallFunc || !ct.Func.IsSide {
		c.errorf(se.Pos, "'side' requires a call to a 'side func'")
		return TypeInvalid
	}
	return SideOf(retType)
}

func (c *Checker) checkDownExpr(d *ast.DownExpr) *Type {
	t := c.checkExpr(d.Target)
	if t.Kind == KindInvalid {
		return TypeInvalid
	}
	// Form 1: `down flow` -> joins parallel upflow and returns its result
	if t.Kind == KindFlow {
		c.markFlowSettled(d.Target)
		return t.Elem
	}
	// Form 2: `down side` -> resumes stackful side routine and pulls next yielded/returned value
	if t.Kind == KindSide {
		return t.Elem
	}
	// Form 3: inside a `side func`, `down value` suspends the side routine and yields `value` down
	if c.curFunc != nil && c.curFunc.IsSide {
		if c.curFunc.ReturnType != nil {
			if !c.isAssignable(c.curFunc.ReturnType, t) {
				c.errorf(d.Pos, "side routine %s yields %s, expected %s", c.curFunc.SourceName, t, c.curFunc.ReturnType)
			}
		} else {
			c.returnSeen = append(c.returnSeen, t)
		}
		return TypeNil
	}
	c.errorf(d.Pos, "'down' expects an upflow or side handle, or an async call (or a yield value inside a side func); use drop() for explicit memory release")
	return TypeInvalid
}

func (c *Checker) checkBinaryOp(pos token.Pos, op token.TokenType, lt, rt *Type) *Type {
	switch op {
	case token.ADD:
		if lt.Kind == KindString && rt.Kind == KindString {
			return TypeString
		}
		if lt.IsNumeric() && lt.Equal(rt) {
			return lt
		}
		if lt.Kind == KindList && rt.Kind == KindList && lt.Elem.Equal(rt.Elem) && (lt.Elem.Kind == KindFloat || lt.Elem.Kind == KindInt) {
			return lt
		}
		c.errorf(pos, "operator '+' cannot be applied to %s and %s", lt, rt)
		return TypeInvalid
	case token.SUB, token.MUL, token.DIV:
		if lt.IsNumeric() && lt.Equal(rt) {
			return lt
		}
		if op == token.MUL {
			if lt.BaseListElem() != nil && rt.Kind == KindInt {
				return lt
			}
			if lt.Kind == KindInt && rt.BaseListElem() != nil {
				return rt
			}
			if lt.Kind == KindString && rt.Kind == KindInt {
				return TypeString
			}
			if lt.Kind == KindInt && rt.Kind == KindString {
				return TypeString
			}
			if lt.Kind == KindList && lt.Elem.Kind == KindFloat && rt.Kind == KindFloat {
				return lt
			}
			if lt.Kind == KindFloat && rt.Kind == KindList && rt.Elem.Kind == KindFloat {
				return rt
			}
		}
		if lt.Kind == KindList && rt.Kind == KindList && lt.Elem.Equal(rt.Elem) {
			if lt.Elem.Kind == KindFloat {
				return lt
			}
			if lt.Elem.Kind == KindInt && op != token.DIV {
				return lt
			}
		}
		c.errorf(pos, "operator %s cannot be applied to %s and %s", op, lt, rt)
		return TypeInvalid
	case token.FLOOR_DIV, token.POW:
		if (lt.Kind == KindInt || lt.Kind == KindFloat) && lt.Equal(rt) {
			return lt
		}
		c.errorf(pos, "operator %s requires matching int or float operands, got %s and %s", op, lt, rt)
		return TypeInvalid
	case token.AT:
		if lt.IsSimdValue() && rt.IsSimdValue() {
			return TypeFloat
		}
		if lt.Kind == KindList && rt.Kind == KindList {
			if lt.Elem.Kind == KindFloat && rt.Elem.Kind == KindFloat {
				return TypeFloat
			}
			if lt.Elem.Kind == KindInt && rt.Elem.Kind == KindInt {
				return TypeInt
			}
			if lt.Elem.Kind == KindList && lt.Elem.Elem.Kind == KindFloat && rt.Elem.Kind == KindList && rt.Elem.Elem.Kind == KindFloat {
				return ListOf(ListOf(TypeFloat))
			}
		}
		c.errorf(pos, "operator '@' requires Simd, [float], [int], or [[float]] operands, got %s and %s", lt, rt)
		return TypeInvalid
	case token.MOD, token.BIT_AND, token.BIT_OR, token.BIT_XOR, token.SHL, token.SHR:
		if op == token.SHR && rt.Kind == KindClass && rt.Name == "Pipe" {
			if lt.Kind == KindInt || (lt.Kind == KindClass && lt.Name == "Atomic") {
				return ClassOf("Pipe")
			}
			c.errorf(pos, "pipe send '>>' requires int or Atomic on left-hand side, got %s", lt)
			return TypeInvalid
		}
		// Collection union `|` and intersection `&` on Map<K, V> and [T]
		if op == token.BIT_OR || op == token.BIT_AND {
			if lk, lv := lt.BaseMapTypes(); lk != nil {
				if rk, rv := rt.BaseMapTypes(); rk != nil {
					if !lk.Equal(rk) {
						c.errorf(pos, "map operator %s requires matching key types, got %s and %s", op, lt, rt)
						return TypeInvalid
					}
					if lv.Equal(rv) {
						return MapOf(lk, lv)
					}
					if op == token.BIT_OR {
						if lub := c.commonSupertype(lv, rv); lub != nil {
							return MapOf(lk, lub)
						}
					}
					c.errorf(pos, "map operator %s requires matching value types, got %s and %s", op, lt, rt)
					return TypeInvalid
				}
			}
			if se := lt.BaseSetElem(); se != nil {
				if re := rt.BaseSetElem(); re != nil {
					if !se.Equal(re) {
						c.errorf(pos, "set operator %s requires matching element types, got %s and %s", op, lt, rt)
						return TypeInvalid
					}
					return SetOf(se)
				}
			}
			if le := lt.BaseListElem(); le != nil {
				if re := rt.BaseListElem(); re != nil {
					if !le.Equal(re) {
						c.errorf(pos, "list operator %s requires matching element types, got %s and %s", op, lt, rt)
						return TypeInvalid
					}
					if !isValidMapKeyType(le) {
						c.errorf(pos, "list operator %s supports string, int, byte, or bool elements, got %s", op, lt)
						return TypeInvalid
					}
					return ListOf(le)
				}
			}
		}
		if lt.IsInteger() && lt.Equal(rt) {
			return lt
		}
		c.errorf(pos, "operator %s requires matching int or byte operands, got %s and %s", op, lt, rt)
		return TypeInvalid
	case token.EQ, token.NEQ:
		if lt.Equal(rt) || (lt.IsHeapHandle() && rt.Kind == KindNil) || (lt.Kind == KindNil && rt.IsHeapHandle()) {
			return TypeBool
		}
		c.errorf(pos, "cannot compare %s and %s with %s", lt, rt, op)
		return TypeInvalid
	case token.LT, token.LTE, token.GT, token.GTE:
		if (lt.IsNumeric() || lt.Kind == KindString) && lt.Equal(rt) {
			return TypeBool
		}
		c.errorf(pos, "cannot compare %s and %s with %s", lt, rt, op)
		return TypeInvalid
	case token.AND, token.OR:
		if lt.Kind == KindBool && rt.Kind == KindBool {
			return TypeBool
		}
		c.errorf(pos, "logical operator %s requires bool operands, got %s and %s", op, lt, rt)
		return TypeInvalid
	default:
		c.errorf(pos, "unknown binary operator %s", op)
		return TypeInvalid
	}
}

func (c *Checker) checkCall(call *ast.CallExpr) *Type {
	// 0. `super(args...)` -> base class constructor delegation inside `func init`
	if sup, isSuper := call.Callee.(*ast.SuperExpr); isSuper {
		var argTypes []*Type
		for _, a := range call.Args {
			argTypes = append(argTypes, c.checkExpr(a))
		}
		if c.curFunc == nil || c.curFunc.OwnerClass == nil || !c.curFunc.IsMethod || c.curFunc.Decl.Name != "init" {
			c.errorf(sup.Pos, "super(...) can only be called inside a subclass constructor func init()")
			return TypeInvalid
		}
		parent := c.curFunc.OwnerClass.Parent
		if parent == nil {
			c.errorf(sup.Pos, "class %s has no base class for super(...)", c.curFunc.OwnerClass.Name)
			return TypeInvalid
		}
		if parent.InitFunc != nil {
			vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, parent.Name+".init", parent.InitFunc.Params, call.Args, argTypes)
			c.setCallTarget(call, &CallTarget{Kind: CallSuperInit, Func: parent.InitFunc, Class: parent, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
		} else {
			if len(argTypes) != len(parent.Fields) {
				c.errorf(call.Pos, "super(...) for %s expects %d field value(s), got %d", parent.Name, len(parent.Fields), len(argTypes))
			} else {
				for i, f := range parent.Fields {
					if !c.isAssignable(f.Type, argTypes[i]) {
						c.errorf(call.Pos, "super(...) field %s expects %s, got %s", f.Name, f.Type, argTypes[i])
					}
				}
			}
			c.setCallTarget(call, &CallTarget{Kind: CallSuperInit, Class: parent})
		}
		return TypeNil
	}

	if fa, ok := call.Callee.(*ast.FieldAccessExpr); ok {
		// 0a. `super.method(args...)` -> direct static call to parent class method
		if sup, isSuper := fa.Object.(*ast.SuperExpr); isSuper {
			var argTypes []*Type
			for _, a := range call.Args {
				argTypes = append(argTypes, c.checkExpr(a))
			}
			if c.curFunc == nil || c.curFunc.OwnerClass == nil || c.curFunc.OwnerClass.Parent == nil {
				c.errorf(sup.Pos, "'super.%s' requires a method inside a subclass", fa.Field)
				return TypeInvalid
			}
			parent := c.curFunc.OwnerClass.Parent
			m, exists := parent.Methods[fa.Field]
			if !exists {
				c.errorf(call.Pos, "base class %s has no method %s", parent.Name, fa.Field)
				return TypeInvalid
			}
			if m.ReturnType == nil && !m.Checked {
				c.checkFuncBody(m)
			}
			vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, m.SourceName, m.Params, call.Args, argTypes)
			c.setCallTarget(call, &CallTarget{Kind: CallSuperMethod, Func: m, Class: parent, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
			return m.ReturnType
		}

		// 0b. Imported module call (`file.open(...)`, `f.open(...)`, `my_mod.helper(...)`)
		if idObj, isIdent := fa.Object.(*ast.IdentExpr); isIdent {
			if _, existsAsVar := c.curScope.lookup(idObj.Name); !existsAsVar {
				if c.curImports != nil {
					if sm, ok := c.curImports.stdModules[idObj.Name]; ok {
						var argTypes []*Type
						for _, a := range call.Args {
							argTypes = append(argTypes, c.checkExpr(a))
						}
						if ret, handled := c.checkStdModuleCall(call, sm, fa.Field, argTypes); handled {
							return ret
						}
					}
					if rm, ok := c.curImports.userModules[idObj.Name]; ok {
						var argTypes []*Type
						for _, a := range call.Args {
							argTypes = append(argTypes, c.checkExpr(a))
						}
						if ret, handled := c.checkUserModuleCall(call, idObj.Name, rm, fa.Field, argTypes); handled {
							return ret
						}
					}
				}
				// Static call on a built-in value class (e.g. Simd.splat)
				if IsBuiltinSysClass(idObj.Name) {
					var argTypes []*Type
					for _, a := range call.Args {
						argTypes = append(argTypes, c.checkExpr(a))
					}
					if ret, handled := c.checkSysStaticCall(call, idObj.Name, fa.Field, argTypes); handled {
						return ret
					}
				}
			}
		}

		objType := c.checkExpr(fa.Object)
		if objType.Kind == KindInvalid {
			return TypeInvalid
		}
		if fa.Field == "add_init" || fa.Field == "add_deinit" {
			if ret, handled := c.checkWithHookMethod(call, objType, fa.Field); handled {
				return ret
			}
		}
		if fa.Field == "when_error" {
			if ret, handled := c.checkWhenErrorMethod(call, objType); handled {
				return ret
			}
		}
		// 0c. Chaining methods that take context-typed lambdas (checked BEFORE eager arg checking!)
		if idRecv, isId := fa.Object.(*ast.IdentExpr); isId {
			if ent, ok := c.curScope.lookup(idRecv.Name); ok {
				if ent.isWatch {
					if ret, handled := c.checkWatchMethod(call, ent.typ, fa.Field); handled {
						return ret
					}
				}
				if ent.isAtomic {
					var argTypes []*Type
					for _, a := range call.Args {
						argTypes = append(argTypes, c.checkExpr(a))
					}
					if ret, handled := c.checkAtomicPrimMethod(call, fa.Field, argTypes); handled {
						return ret
					}
				}
			}
		}
		if clsName := objType.BaseClassName(); clsName == "FlowPool" || clsName == "ProcessPool" {
			if ret, handled := c.checkPoolChainCall(call, clsName, fa.Field); handled {
				return ret
			}
		}
		if objType.Kind == KindFlow {
			if ret, handled := c.checkFlowChainCall(call, objType.Elem, fa.Field); handled {
				return ret
			}
		}
		if objType.Kind == KindLazy {
			if ret, handled := c.checkLazyMethod(call, objType.Elem, fa.Field); handled {
				return ret
			}
		}
		if objType.Kind == KindStream {
			if ret, handled := c.checkStreamMethod(call, objType.Elem, fa.Field); handled {
				return ret
			}
		}
		if elemType := objType.BaseListElem(); elemType != nil {
			if ret, handled := c.checkLazyEntryMethod(call, elemType, fa.Field); handled {
				return ret
			}
			if ret, handled := c.checkListChainCall(call, elemType, fa.Field); handled {
				return ret
			}
		}
		var argTypes []*Type
		for _, a := range call.Args {
			argTypes = append(argTypes, c.checkExpr(a))
		}
		if ret, handled := c.checkFlowAggCall(call, fa.Object, objType, fa.Field, argTypes); handled {
			return ret
		}
		if objType.Kind == KindWeak || (objType.Kind == KindOptional && objType.Elem != nil && objType.Elem.Kind == KindWeak) {
			wt := objType
			if wt.Kind == KindOptional {
				wt = wt.Elem
			}
			switch fa.Field {
			case "is_alive", "isAlive":
				c.setCallTarget(call, &CallTarget{Kind: CallWeakMethod, BuiltinName: "is_alive", ListElem: wt.Elem})
				return TypeBool
			case "lock":
				c.setCallTarget(call, &CallTarget{Kind: CallWeakMethod, BuiltinName: "lock", ListElem: wt.Elem})
				return OptionalOf(wt.Elem)
			default:
				c.errorf(call.Pos, "Weak type %s has no method %s", wt, fa.Field)
				return TypeInvalid
			}
		}
		if se := objType.BaseSetElem(); se != nil {
			return c.checkSetMethod(call, objType, fa.Field, argTypes)
		}
		if mk, _ := objType.BaseMapTypes(); mk != nil {
			return c.checkMapMethod(call, objType, fa.Field, argTypes)
		}

		// 0.8 Optional helper methods (isNil, isSome, unwrapOr, expect)
		if objType.Kind == KindOptional || objType.Kind == KindNil {
			elem := objType.Elem
			if elem == nil {
				elem = TypeNil
			}
			switch fa.Field {
			case "isNil", "is_nil":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.isNil() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "opt_is_nil"})
				return TypeBool
			case "isSome", "is_some":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.isSome() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "opt_is_some"})
				return TypeBool
			case "unwrapOr", "unwrap_or":
				if len(argTypes) != 1 {
					c.errorf(call.Pos, "%s.unwrapOr(default) expects 1 argument", objType)
					return elem
				}
				if elem == TypeNil {
					elem = argTypes[0]
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "opt_unwrap_or", TargetType: elem})
				return elem
			case "expect":
				if len(argTypes) != 1 || (argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
					c.errorf(call.Pos, "%s.expect(msg) expects 1 string argument", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "opt_expect", TargetType: elem})
				return elem
			}
		}

		// 0.9 Universal conversion chaining: `x.to<TargetType>([args...])`
		if fa.Field == "to" && len(call.TypeArgs) == 1 {
			dst := c.resolveTypeRef(call.TypeArgs[0])
			if dst == nil || dst.Kind == KindInvalid {
				return TypeInvalid
			}
			src := objType.UnwrapFreeze()
			if c.validateConvertTo(call.Pos, src, dst, argTypes) {
				c.setCallTarget(call, &CallTarget{Kind: CallConvertTo, TargetType: dst})
				return dst
			}
			return TypeInvalid
		}

		// 1. Built-in systems class instance method (Simd, Atomic, Lock, File, IoRing, Tcp*, Http*, FlowGroup, ...)
		if ifaceName := objType.BaseInterfaceName(); ifaceName != "" {
			if ret, handled := c.checkInterfaceMethodCall(call, ifaceName, fa.Field, argTypes); handled {
				return ret
			}
		}
		if clsName := objType.BaseClassName(); clsName != "" && IsBuiltinSysClass(clsName) {
			if clsName == "FlowGroup" && fa.Field == "add" {
				if len(argTypes) != 1 || argTypes[0].Kind != KindFlow {
					c.errorf(call.Pos, "FlowGroup.add() expects 1 upflow argument (created via 'up fn(...)')")
				} else {
					c.markFlowSettled(call.Args[0])
				}
				c.setCallTarget(call, &CallTarget{Kind: CallFlowGroupAdd})
				return ClassOf("FlowGroup")
			}
			if ret, handled := c.checkSysMethodCall(call, clsName, fa.Field, argTypes); handled {
				return ret
			}
		}

		// 1.2 Built-in string instance methods (contains, starts_with, slice, split, replace, trim, ...)
		unwrappedObj := objType.UnwrapFreeze()
		if unwrappedObj.Kind == KindString {
			if (fa.Field == "isEmpty" || fa.Field == "is_empty") && len(argTypes) == 0 {
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "str_is_empty"})
				return TypeBool
			}
			if (fa.Field == "readN" || fa.Field == "read_n") && len(argTypes) == 2 {
				if !argTypes[0].IsInteger() || !argTypes[1].IsInteger() {
					c.errorf(call.Pos, "str.%s(offset, n) expects two integer arguments", fa.Field)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "str_read_n"})
				return TypeString
			}
			if (fa.Field == "toStr" || fa.Field == "to_str") && len(argTypes) == 0 {
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "str_to_str"})
				return TypeString
			}
			if (fa.Field == "to_float" || fa.Field == "toFloat") && len(argTypes) == 1 {
				if !argTypes[0].IsInteger() {
					c.errorf(call.Pos, "str.to_float(precision) expects an integer precision, got %s", argTypes[0])
				}
				c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "str_to_float_prec"})
				return TypeString
			}
			if sm, ok := BuiltinStringMethods[fa.Field]; ok {
				c.verifySysArgs(call.Pos, "str."+fa.Field, sm.Params, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallStringMethod, SysMethod: sm})
				return sm.ReturnType
			}
		}

		// 1.3 Built-in primitive chaining methods (e.g. val.to_float(2), val.to_float(), val.to_int(), val.to_str())
		if unwrappedObj.IsNumeric() || unwrappedObj.Kind == KindBool {
			switch fa.Field {
			case "to_float", "toFloat":
				if len(argTypes) == 0 && unwrappedObj.IsNumeric() {
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "to_float"})
					return TypeFloat
				}
				if len(argTypes) == 1 && unwrappedObj.IsNumeric() {
					if !argTypes[0].IsInteger() {
						c.errorf(call.Pos, "%s.to_float(precision) expects an integer precision, got %s", unwrappedObj, argTypes[0])
					}
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "to_float_prec"})
					return TypeString
				}
				c.errorf(call.Pos, "%s.to_float() expects 0 arguments (returns float) or 1 integer precision argument (returns formatted str)", unwrappedObj)
				return TypeInvalid
			case "to_int", "toInt":
				if len(argTypes) == 0 {
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "to_int"})
					return TypeInt
				}
				c.errorf(call.Pos, "%s.to_int() takes no arguments", unwrappedObj)
				return TypeInvalid
			case "to_str", "toStr":
				if len(argTypes) == 0 {
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: "to_str"})
					return TypeString
				}
				c.errorf(call.Pos, "%s.to_str() takes no arguments", unwrappedObj)
				return TypeInvalid
			case "countOnes", "count_ones", "leadingZeros", "leading_zeros", "trailingZeros", "trailing_zeros", "swapBytes", "swap_bytes":
				if unwrappedObj.IsInteger() && len(argTypes) == 0 {
					bn := fa.Field
					switch bn {
					case "countOnes":
						bn = "count_ones"
					case "leadingZeros":
						bn = "leading_zeros"
					case "trailingZeros":
						bn = "trailing_zeros"
					case "swapBytes":
						bn = "swap_bytes"
					}
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: bn})
					return TypeInt
				}
			case "rotateLeft", "rotate_left", "rotateRight", "rotate_right":
				if unwrappedObj.IsInteger() && len(argTypes) == 1 && argTypes[0].IsInteger() {
					bn := "rotate_left"
					if fa.Field == "rotateRight" || fa.Field == "rotate_right" {
						bn = "rotate_right"
					}
					c.setCallTarget(call, &CallTarget{Kind: CallPrimMethod, BuiltinName: bn})
					return TypeInt
				}
			}
		}

		// 1.5 UpFlow & Side routine control methods
		if objType.Kind == KindFlow {
			switch fa.Field {
			case "is_done":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "upflow.is_done() takes no arguments")
				}
				c.setCallTarget(call, &CallTarget{Kind: CallFlowMethod, BuiltinName: "is_done"})
				return TypeBool
			case "wait":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "upflow.wait() takes no arguments")
				}
				c.markFlowSettled(fa.Object)
				c.setCallTarget(call, &CallTarget{Kind: CallFlowMethod, BuiltinName: "wait"})
				return TypeNil
			case "detach":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "upflow.detach() takes no arguments")
				}
				c.markFlowSettled(fa.Object)
				c.setCallTarget(call, &CallTarget{Kind: CallFlowMethod, BuiltinName: "detach"})
				return TypeNil
			}
			c.errorf(call.Pos, "upflow type %s has no method %s", objType, fa.Field)
			return TypeInvalid
		}
		if objType.Kind == KindSide {
			switch fa.Field {
			case "done":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "side.done() takes no arguments")
				}
				c.setCallTarget(call, &CallTarget{Kind: CallSideMethod, BuiltinName: "done"})
				return TypeBool
			case "next":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "side.next() takes no arguments")
				}
				c.setCallTarget(call, &CallTarget{Kind: CallSideMethod, BuiltinName: "next"})
				return objType.Elem
			}
			c.errorf(call.Pos, "side type %s has no method %s", objType, fa.Field)
			return TypeInvalid
		}

		// 1.6 Built-in list & fixed-array methods: push(v), pop(), to_list(), to_array(N)
		if elemType := objType.BaseListElem(); elemType != nil {
			switch fa.Field {
			case "to_list":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.to_list() takes no arguments", objType)
				}
				dst := ListOf(elemType)
				c.setCallTarget(call, &CallTarget{Kind: CallConvertTo, TargetType: dst})
				return dst
			case "to_array", "toArray":
				if len(call.Args) != 1 {
					c.errorf(call.Pos, "%s.to_array(N) expects 1 constant positive integer length argument", objType)
					return TypeInvalid
				}
				lit, isLit := call.Args[0].(*ast.IntLit)
				if !isLit || lit.Value <= 0 {
					c.errorf(call.Args[0].NodePos(), "%s.to_array(N) length must be a positive integer literal", objType)
					return TypeInvalid
				}
				dst := ArrayOf(elemType, lit.Value)
				c.setCallTarget(call, &CallTarget{Kind: CallConvertTo, TargetType: dst})
				return dst
			case "len":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.len() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "len", ListElem: elemType})
				return TypeInt
			case "cap":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.cap() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "cap", ListElem: elemType})
				return TypeInt
			case "isEmpty", "is_empty":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.isEmpty() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "is_empty", ListElem: elemType})
				return TypeBool
			case "clear":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "clear()")
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.clear() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "clear", ListElem: elemType})
				return TypeNil
			case "reserve":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "reserve()")
				if len(argTypes) != 1 || !argTypes[0].IsInteger() {
					c.errorf(call.Pos, "%s.reserve(n) expects 1 int argument", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "reserve", ListElem: elemType})
				return TypeNil
			case "first":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.first() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "first", ListElem: elemType})
				return elemType
			case "last":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.last() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "last", ListElem: elemType})
				return elemType
			case "contains":
				if len(argTypes) != 1 || !IsAssignable(elemType, argTypes[0]) {
					c.errorf(call.Pos, "%s.contains(v) expects 1 argument of type %s", objType, elemType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "contains", ListElem: elemType})
				return TypeBool
			case "indexOf", "index_of":
				if len(argTypes) != 1 || !IsAssignable(elemType, argTypes[0]) {
					c.errorf(call.Pos, "%s.indexOf(v) expects 1 argument of type %s", objType, elemType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "index_of", ListElem: elemType})
				return TypeInt
			case "reverse":
				c.checkNotFrozenTarget(fa.Object, call.Pos, "reverse()")
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.reverse() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "reverse", ListElem: elemType})
				return TypeNil
			case "sort":
				c.checkNotFrozenTarget(fa.Object, call.Pos, "sort()")
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.sort() takes no arguments", objType)
				}
				if elemType.Kind != KindInt && elemType.Kind != KindFloat && elemType.Kind != KindString {
					c.errorf(call.Pos, "%s.sort() requires int, float, or str elements", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "sort", ListElem: elemType})
				return TypeNil
			case "insert":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "insert()")
				if len(argTypes) != 2 || !argTypes[0].IsInteger() || !IsAssignable(elemType, argTypes[1]) {
					c.errorf(call.Pos, "%s.insert(idx, val) expects (int, %s)", objType, elemType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "insert", ListElem: elemType})
				return TypeNil
			case "remove":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "remove()")
				if len(argTypes) != 1 || !argTypes[0].IsInteger() {
					c.errorf(call.Pos, "%s.remove(idx) expects 1 int index", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "remove", ListElem: elemType})
				return elemType
			case "swapRemove", "swap_remove":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "swapRemove()")
				if len(argTypes) != 1 || !argTypes[0].IsInteger() {
					c.errorf(call.Pos, "%s.swapRemove(idx) expects 1 int index", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "swap_remove", ListElem: elemType})
				return elemType
			case "slice":
				if len(argTypes) != 2 || !argTypes[0].IsInteger() || !argTypes[1].IsInteger() {
					c.errorf(call.Pos, "%s.slice(start, end) expects 2 int arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "slice", ListElem: elemType})
				return ListOf(elemType)
			case "clone":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.clone() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "clone", ListElem: elemType})
				return ListOf(elemType)
			case "extend":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "extend()")
				if len(argTypes) != 1 || argTypes[0].BaseListElem() == nil {
					c.errorf(call.Pos, "%s.extend(other) expects 1 list argument", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "extend", ListElem: elemType})
				return TypeNil
			case "join":
				if elemType.Kind != KindString || len(argTypes) != 1 || argTypes[0].Kind != KindString {
					c.errorf(call.Pos, "list<str>.join(sep) expects a list<str> receiver and 1 str separator")
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "join", ListElem: elemType})
				return TypeString
			case "minVal":
				if elemType.Kind == KindInt {
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "min_val_i64", ListElem: elemType})
					return TypeInt
				}
				if elemType.Kind == KindFloat {
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "min_val", ListElem: elemType})
					return TypeFloat
				}
			case "maxVal":
				if elemType.Kind == KindInt {
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "max_val_i64", ListElem: elemType})
					return TypeInt
				}
				if elemType.Kind == KindFloat {
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "max_val", ListElem: elemType})
					return TypeFloat
				}
			case "push":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "push()")
				if len(argTypes) != 1 || !IsAssignable(elemType, argTypes[0]) {
					c.errorf(call.Pos, "%s.push() expects 1 argument of type %s", objType, elemType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "push", ListElem: elemType})
				return TypeNil
			case "pop":
				if objType.IsFixedArray() {
					c.errorf(call.Pos, "cannot mutate length of fixed-size %s (convert via .to<list<%s>>() first)", objType, elemType)
				}
				c.checkNotFrozenTarget(fa.Object, call.Pos, "pop()")
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.pop() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "pop", ListElem: elemType})
				return elemType
			case "readN", "read_n":
				if len(argTypes) != 2 || !argTypes[0].IsInteger() || !argTypes[1].IsInteger() {
					c.errorf(call.Pos, "%s.%s(offset, n) expects two integer arguments", objType, fa.Field)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "read_n", ListElem: elemType})
				return ListOf(elemType)
			case "toList":
				if len(argTypes) != 0 {
					c.errorf(call.Pos, "%s.toList() takes no arguments", objType)
				}
				c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "to_list", ListElem: elemType})
				return ListOf(elemType)
			}
			// Built-in SIMD + Superscalar ILP accelerated methods directly on [float]
			if elemType.Kind == KindFloat {
				tFloatList := ListOf(TypeFloat)
				switch fa.Field {
				case "dot":
					if len(argTypes) != 1 || !c.isAssignable(tFloatList, argTypes[0]) {
						c.errorf(call.Pos, "[float].dot() expects 1 [float] argument")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "dot", ListElem: elemType})
					return TypeFloat
				case "sum", "min_val", "max_val", "norm":
					if len(argTypes) != 0 {
						c.errorf(call.Pos, "[float].%s() takes no arguments", fa.Field)
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: fa.Field, ListElem: elemType})
					return TypeFloat
				case "abs", "sqrt", "relu", "softmax", "sigmoid":
					if len(argTypes) != 0 {
						c.errorf(call.Pos, "[float].%s() takes no arguments", fa.Field)
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: fa.Field, ListElem: elemType})
					return tFloatList
				case "scale":
					if len(argTypes) != 1 || argTypes[0].Kind != KindFloat {
						c.errorf(call.Pos, "[float].scale() expects 1 float argument")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "scale", ListElem: elemType})
					return tFloatList
				case "clamp":
					if len(argTypes) != 2 || argTypes[0].Kind != KindFloat || argTypes[1].Kind != KindFloat {
						c.errorf(call.Pos, "[float].clamp() expects 2 float arguments (lo, hi)")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "clamp", ListElem: elemType})
					return tFloatList
				case "add", "sub", "mul", "div":
					if len(argTypes) != 1 || !c.isAssignable(tFloatList, argTypes[0]) {
						c.errorf(call.Pos, "[float].%s() expects 1 [float] argument", fa.Field)
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: fa.Field, ListElem: elemType})
					return tFloatList
				case "fma":
					if len(argTypes) != 2 || !c.isAssignable(tFloatList, argTypes[0]) || !c.isAssignable(tFloatList, argTypes[1]) {
						c.errorf(call.Pos, "[float].fma() expects 2 [float] arguments (b, c)")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "fma", ListElem: elemType})
					return tFloatList
				}
			}
			// Built-in SIMD + Superscalar ILP accelerated methods directly on [int]
			if elemType.Kind == KindInt {
				tIntList := ListOf(TypeInt)
				switch fa.Field {
				case "dot":
					if len(argTypes) != 1 || !c.isAssignable(tIntList, argTypes[0]) {
						c.errorf(call.Pos, "[int].dot() expects 1 [int] argument")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "dot_i64", ListElem: elemType})
					return TypeInt
				case "sum", "min_val", "max_val":
					if len(argTypes) != 0 {
						c.errorf(call.Pos, "[int].%s() takes no arguments", fa.Field)
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: fa.Field + "_i64", ListElem: elemType})
					return TypeInt
				case "scale":
					if len(argTypes) != 1 || argTypes[0].Kind != KindInt {
						c.errorf(call.Pos, "[int].scale() expects 1 int argument")
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: "scale_i64", ListElem: elemType})
					return tIntList
				case "add", "sub", "mul":
					if len(argTypes) != 1 || !c.isAssignable(tIntList, argTypes[0]) {
						c.errorf(call.Pos, "[int].%s() expects 1 [int] argument", fa.Field)
					}
					c.setCallTarget(call, &CallTarget{Kind: CallListMethod, BuiltinName: fa.Field + "_i64", ListElem: elemType})
					return tIntList
				}
			}
			// Check user receiver function on list type, e.g. func [float].sum()
			key := objType.String() + "." + fa.Field
			if rf, exists := c.res.ReceiverFuncs[key]; exists {
				if rf.ReturnType == nil && !rf.Checked {
					c.checkFuncBody(rf)
				}
				vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, rf.SourceName, rf.Params, call.Args, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallReceiver, Func: rf, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return rf.ReturnType
			}
			c.errorf(call.Pos, "list type %s has no method %s", objType, fa.Field)
			return TypeInvalid
		}

		// 2. Class method or receiver
		if clsName := objType.BaseClassName(); clsName != "" {
			cls := c.res.Classes[clsName]
			if cands := cls.MethodOverloads[fa.Field]; len(cands) > 0 {
				m := c.resolveOverload(cands, call.Args, argTypes)
				c.checkVisibility(call.Pos, m.Visibility, m.OwnerClass.Name, "method", fa.Field)
				if m.ReturnType == nil && !m.Checked {
					c.checkFuncBody(m)
				}
				vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, m.SourceName, m.Params, call.Args, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallMethod, Func: m, Class: cls, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return m.ReturnType
			}
			if m, exists := cls.Methods[fa.Field]; exists {
				c.checkVisibility(call.Pos, m.Visibility, m.OwnerClass.Name, "method", fa.Field)
				if m.ReturnType == nil && !m.Checked {
					c.checkFuncBody(m)
				}
				vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, m.SourceName, m.Params, call.Args, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallMethod, Func: m, Class: cls, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return m.ReturnType
			}
			if rf, exists := c.res.ReceiverFuncs[clsName+"."+fa.Field]; exists {
				if rf.ReturnType == nil && !rf.Checked {
					c.checkFuncBody(rf)
				}
				vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, rf.SourceName, rf.Params, call.Args, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallReceiver, Func: rf, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return rf.ReturnType
			}
			var mnames []string
			for mn := range cls.Methods {
				mnames = append(mnames, mn)
			}
			help := ""
			if sug := diag.SuggestName(fa.Field, mnames); sug != "" {
				help = fmt.Sprintf("did you mean `.%s(...)`?", sug)
			}
			c.errorDiag("E_UNDEFINED_METHOD", fa.Pos, fmt.Sprintf("class %s has no method %s", clsName, fa.Field), help, token.Pos{}, "")
			return TypeInvalid
		}

		// 3. Primitive receiver function
		key := objType.Name + "." + fa.Field
		if rf, exists := c.res.ReceiverFuncs[key]; exists {
			if rf.ReturnType == nil && !rf.Checked {
				c.checkFuncBody(rf)
			}
			vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, rf.SourceName, rf.Params, call.Args, argTypes)
			c.setCallTarget(call, &CallTarget{Kind: CallReceiver, Func: rf, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
			return rf.ReturnType
		}
		c.errorf(call.Pos, "type %s has no method %s", objType, fa.Field)
		return TypeInvalid
	}

	ident, ok := call.Callee.(*ast.IdentExpr)
	if !ok {
		c.errorf(call.Pos, "callee expression is not callable")
		return TypeInvalid
	}

	// 0.2 Variadic FlowGroup(f1, f2, ...) constructor
	if ident.Name == "FlowGroup" && len(call.Args) > 0 {
		for i, a := range call.Args {
			at := c.checkExpr(a)
			if at.Kind != KindFlow && at.Kind != KindInvalid {
				c.errorf(a.NodePos(), "FlowGroup() argument %d expects upflow, got %s", i+1, at)
			} else {
				c.markFlowSettled(a)
			}
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowGroupCtor})
		return ClassOf("FlowGroup")
	}

	// 0.3 Set<T>() / set(e1, e2, ...) constructor
	if ident.Name == "set" || ident.Name == "Set" {
		var argTypes []*Type
		for _, a := range call.Args {
			at := c.checkExpr(a)
			if at.Kind == KindFlow {
				c.markFlowSettled(a)
			}
			argTypes = append(argTypes, at)
		}
		var elemType *Type
		if len(call.TypeArgs) == 1 {
			elemType = c.resolveTypeRef(call.TypeArgs[0])
		} else if len(argTypes) > 0 {
			elemType = argTypes[0]
			for i := 1; i < len(argTypes); i++ {
				if !c.isAssignable(elemType, argTypes[i]) {
					if lub := c.commonSupertype(elemType, argTypes[i]); lub != nil {
						elemType = lub
						continue
					}
					c.errorf(call.Args[i].NodePos(), "set() element %d has type %s, expected %s", i, argTypes[i], elemType)
				}
			}
		} else {
			c.errorf(call.Pos, "cannot infer element type of empty set(); use set<int>() or provide elements")
			return TypeInvalid
		}
		c.setCallTarget(call, &CallTarget{Kind: CallSetCtor, ListElem: elemType})
		return SetOf(elemType)
	}

	// 0. First-class Map<K, V>() or Map() constructor
	if ident.Name == "Map" {
		if len(call.Args) != 0 {
			c.errorf(call.Pos, "Map() constructor takes no arguments")
		}
		kType, vType := TypeString, TypeString
		if len(call.TypeArgs) == 2 {
			kType = c.resolveTypeRef(call.TypeArgs[0])
			vType = c.resolveTypeRef(call.TypeArgs[1])
			if !isValidMapKeyType(kType) {
				c.errorf(call.TypeArgs[0].Pos, "Map key type must be string, int, byte, or bool, got %s", kType)
			}
		} else if len(call.TypeArgs) != 0 {
			c.errorf(call.Pos, "Map expects 0 or 2 type arguments (Map<K, V>()), got %d", len(call.TypeArgs))
		}
		c.setCallTarget(call, &CallTarget{Kind: CallMapCtor, MapKey: kType, MapVal: vType})
		return MapOf(kType, vType)
	}

	// 0.5 Calling a first-class lambda/function variable `f(args...)`
	if entry, ok := c.curScope.lookup(ident.Name); ok && entry.typ.Kind == KindFunc {
		ft := entry.typ
		var argTypes []*Type
		for i, a := range call.Args {
			var exp *Type
			if i < len(ft.Params) {
				exp = ft.Params[i]
			}
			argTypes = append(argTypes, c.checkExprWithExpected(a, exp))
		}
		if len(argTypes) != len(ft.Params) {
			c.errorf(call.Pos, "lambda %s expects %d argument(s), got %d", ident.Name, len(ft.Params), len(argTypes))
		} else {
			for i, pt := range ft.Params {
				if !c.isAssignable(pt, argTypes[i]) {
					c.errorf(call.Args[i].NodePos(), "argument %d of %s expects %s, got %s", i+1, ident.Name, pt, argTypes[i])
				}
			}
		}
		c.setExprType(ident, ft)
		c.setCallTarget(call, &CallTarget{Kind: CallLambda})
		return ft.Elem
	}

	var argTypes []*Type
	// If calling a unique concrete function (not overloaded), propagate expected param types (enables unannotated lambdas!)
	if cands := c.topFuncOverloads[ident.Name]; len(cands) == 1 {
		fn := cands[0]
		for i, a := range call.Args {
			var exp *Type
			if i < len(fn.Params) {
				exp = fn.Params[i].Type
			}
			argTypes = append(argTypes, c.checkExprWithExpected(a, exp))
		}
	} else {
		for _, a := range call.Args {
			argTypes = append(argTypes, c.checkExpr(a))
		}
	}

	// 1. Built-ins
	if ret, isBuiltin := c.checkBuiltinCall(call, ident.Name, argTypes); isBuiltin {
		return ret
	}

	// 1.2 Directly imported stdlib or user module symbol (`import open from file`, `import helper from utils/math`)
	if c.curImports != nil {
		if sm, ok := c.curImports.stdFuncs[ident.Name]; ok {
			c.verifySysArgs(call.Pos, ident.Name, sm.Params, argTypes)
			c.setCallTarget(call, &CallTarget{Kind: CallSysStatic, SysMethod: sm})
			return sm.ReturnType
		}
		if clsName, ok := c.curImports.userClasses[ident.Name]; ok {
			if cls, exists := c.res.Classes[clsName]; exists {
				return c.checkClassConstructorCall(call, cls, argTypes)
			}
		}
		if fnName, ok := c.curImports.userFuncs[ident.Name]; ok {
			if cands := c.topFuncOverloads[fnName]; len(cands) > 0 {
				fn := c.resolveOverload(cands, call.Args, argTypes)
				if fn.ReturnType == nil && !fn.Checked {
					c.checkFuncBody(fn)
				}
				vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, ident.Name, fn.Params, call.Args, argTypes)
				c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: fn, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return fn.ReturnType
			}
			if _, isTmpl := c.templates[fnName]; isTmpl {
				spec, vs, ve, hs := c.specializeTemplate(fnName, call.TypeArgs, call.Args, argTypes, call.Pos)
				if spec == nil {
					return TypeInvalid
				}
				c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: spec, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
				return spec.ReturnType
			}
		}
	}

	// 1.5 Built-in systems class constructor (Simd, Atomic, Lock, IoRing, FlowGroup, ...)
	if ret, handled := c.checkSysCtorCall(call, ident.Name, argTypes); handled {
		return ret
	}

	// 2. Generic class constructor (explicit `Box<int>(42)` OR auto-inferred `Box(42)`)
	if genCls, isGen := c.res.GenericClasses[ident.Name]; isGen {
		var resolvedArgs []*Type
		if len(call.TypeArgs) > 0 {
			resolvedArgs = make([]*Type, len(call.TypeArgs))
			for i, ta := range call.TypeArgs {
				resolvedArgs[i] = c.resolveTypeRef(ta)
			}
		} else {
			inferred, ok := c.inferGenericClassArgs(genCls, call.Args, argTypes, call.Pos)
			if !ok {
				return TypeInvalid
			}
			resolvedArgs = inferred
		}
		cls := c.instantiateGenericClass(ident.Name, resolvedArgs, call.Pos)
		if cls == nil {
			return TypeInvalid
		}
		return c.checkClassConstructorCall(call, cls, argTypes)
	}

	// 2.5 Concrete class constructor
	if cls, ok := c.res.Classes[ident.Name]; ok {
		return c.checkClassConstructorCall(call, cls, argTypes)
	}

	// 3. Concrete top-level function (supports static overload resolution)
	if cands := c.topFuncOverloads[ident.Name]; len(cands) > 0 {
		fn := c.resolveOverload(cands, call.Args, argTypes)
		for i, a := range call.Args {
			if i < len(argTypes) && argTypes[i] != nil && argTypes[i].Kind == KindFlow {
				c.markFlowSettled(a)
			}
		}
		if fn.ReturnType == nil && !fn.Checked {
			c.checkFuncBody(fn)
		}
		vs, ve, hs := c.verifyCallArgsWithVariadic(ident.Pos, fn.SourceName, fn.Params, call.Args, argTypes)
		c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: fn, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
		return fn.ReturnType
	}

	// 4. Generic / inferred-parameter template function
	if _, ok := c.templates[ident.Name]; ok {
		spec, vs, ve, hs := c.specializeTemplate(ident.Name, call.TypeArgs, call.Args, argTypes, call.Pos)
		if spec == nil {
			return TypeInvalid
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFunc, Func: spec, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
		return spec.ReturnType
	}

	help := ""
	if sug := diag.SuggestName(ident.Name, c.collectVisibleFuncNames()); sug != "" {
		help = fmt.Sprintf("did you mean `%s`?", sug)
	}
	c.errorDiag("E_UNDEFINED_FUNC", ident.Pos, fmt.Sprintf("undefined function or class %s", ident.Name), help, token.Pos{}, "")
	return TypeInvalid
}

func (c *Checker) checkClassConstructorCall(call *ast.CallExpr, cls *ClassInfo, argTypes []*Type) *Type {
	if cls.IsAbstract {
		c.errorf(call.Pos, "cannot instantiate abstract class %s", cls.Name)
		return c.classType(cls)
	}
	if len(cls.InitOverloads) > 0 {
		chosen := c.resolveOverload(cls.InitOverloads, call.Args, argTypes)
		vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, cls.Name+".init", chosen.Params, call.Args, argTypes)
		c.setCallTarget(call, &CallTarget{Kind: CallConstructor, Class: cls, Func: chosen, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
		return c.classType(cls)
	}
	if cls.InitFunc != nil {
		vs, ve, hs := c.verifyCallArgsWithVariadic(call.Pos, cls.Name+".init", cls.InitFunc.Params, call.Args, argTypes)
		c.setCallTarget(call, &CallTarget{Kind: CallConstructor, Class: cls, Func: cls.InitFunc, VariadicStart: vs, VariadicElem: ve, HasSpread: hs})
		return c.classType(cls)
	}
	c.setCallTarget(call, &CallTarget{Kind: CallConstructor, Class: cls})
	if len(argTypes) == 0 {
		for _, f := range cls.Fields {
			if f.Default == nil {
				c.errorf(call.Pos, "constructor %s() requires value for field %s (no default or func init)", cls.Name, f.Name)
			}
		}
	} else if len(argTypes) == len(cls.Fields) {
		for i, f := range cls.Fields {
			if !c.isAssignable(f.Type, argTypes[i]) && !c.tryCoerceArgLiteral(f.Type, call.Args[i], argTypes[i]) {
				c.errorf(call.Pos, "constructor %s field %s expects %s, got %s", cls.Name, f.Name, f.Type, argTypes[i])
			}
		}
	} else {
		c.errorf(call.Pos, "constructor %s expects 0 or %d argument(s), got %d", cls.Name, len(cls.Fields), len(argTypes))
	}
	return c.classType(cls)
}

func (c *Checker) verifyCallArgs(pos token.Pos, name string, params []*CheckedParam, argTypes []*Type) {
	if len(argTypes) != len(params) {
		c.errorf(pos, "%s expects %d argument(s), got %d", name, len(params), len(argTypes))
		return
	}
	for i, p := range params {
		if !IsAssignable(p.Type, argTypes[i]) {
			c.errorf(pos, "argument %d (%s) of %s expects %s, got %s", i+1, p.Name, name, p.Type, argTypes[i])
		}
	}
}

func (c *Checker) checkBuiltinCall(call *ast.CallExpr, name string, argTypes []*Type) (*Type, bool) {
	switch name {
	case "drop":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "drop"})
		if len(argTypes) != 1 || (!argTypes[0].IsHeapHandle() && !argTypes[0].IsSyncSharedHandle() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "drop() expects 1 class, list, side, or sync handle argument")
		}
		return TypeNil, true

	case "reflect":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "reflect"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "reflect() expects 1 argument, got %d", len(argTypes))
		}
		return ClassOf("TypeInfo"), true

	case "stacktrace":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "stacktrace"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "stacktrace() takes no arguments")
		}
		return TypeString, true

	case "panic":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "panic"})
		if len(argTypes) != 1 || (argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "panic() expects 1 string argument")
		}
		return TypeNil, true

	case "fail":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "fail"})
		if len(argTypes) != 1 || (argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "fail() expects 1 string error message")
		}
		return TypeNil, true

	case "syscall":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "syscall"})
		if len(argTypes) < 1 || len(argTypes) > 7 {
			c.errorf(call.Pos, "syscall() expects 1 to 7 int arguments, got %d", len(argTypes))
		}
		for i, at := range argTypes {
			if at.Kind != KindInt && at.Kind != KindInvalid {
				c.errorf(call.Args[i].NodePos(), "syscall() argument %d must be int, got %s", i+1, at)
			}
		}
		return TypeInt, true

	case "print", "write", "eprint":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: name})
		return TypeNil, true

	case "format":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "format"})
		if len(argTypes) < 1 || (argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "format(fmt, ...) expects a string format as first argument")
		}
		return TypeString, true

	case "input":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "input"})
		if len(argTypes) > 1 || (len(argTypes) == 1 && argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "input() expects 0 or 1 string prompt argument")
		}
		return TypeString, true

	case "read_line", "readLine":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "read_line"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "readLine() takes no arguments")
		}
		return TypeString, true

	case "dbg":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "dbg(val) expects 1 argument, got %d", len(argTypes))
			return TypeInvalid, true
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "dbg"})
		return argTypes[0], true

	case "todo", "unreachable":
		if len(argTypes) > 1 || (len(argTypes) == 1 && argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "%s([msg]) expects 0 or 1 string argument", name)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: name})
		return TypeNil, true

	case "chr":
		if len(argTypes) != 1 || (!argTypes[0].IsInteger() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "chr(codepoint) expects 1 int argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "chr"})
		return TypeString, true

	case "ord":
		if len(argTypes) != 1 || (argTypes[0].Kind != KindString && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "ord(str) expects 1 string argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "ord"})
		return TypeInt, true

	case "cap":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "cap(x) expects 1 list or map argument")
			return TypeInt, true
		}
		mk, _ := argTypes[0].BaseMapTypes()
		if argTypes[0].BaseListElem() == nil && mk == nil && argTypes[0].Kind != KindInvalid {
			c.errorf(call.Pos, "cap() expects 1 list or map argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "cap"})
		return TypeInt, true

	case "clear":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "clear(x) expects 1 list or map argument")
			return TypeNil, true
		}
		c.checkNotFrozenTarget(call.Args[0], call.Pos, "clear()")
		if argTypes[0].IsFixedArray() {
			c.errorf(call.Pos, "cannot call clear() on fixed-size %s", argTypes[0])
		}
		mk, _ := argTypes[0].BaseMapTypes()
		if argTypes[0].BaseListElem() == nil && mk == nil && argTypes[0].Kind != KindInvalid {
			c.errorf(call.Pos, "clear() expects 1 list or map argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "clear"})
		return TypeNil, true

	case "copy":
		if len(argTypes) != 2 || argTypes[0].BaseListElem() == nil || argTypes[1].BaseListElem() == nil {
			c.errorf(call.Pos, "copy(dst, src) expects 2 list arguments")
		} else {
			c.checkNotFrozenTarget(call.Args[0], call.Pos, "copy()")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "copy"})
		return TypeInt, true

	case "mapCap", "map_cap":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "mapCap(m) expects 1 map argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "map_cap"})
		return TypeInt, true

	case "isNil", "is_nil":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "isNil(x) expects 1 argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "is_nil"})
		return TypeBool, true

	case "down_all", "downAll":
		if len(argTypes) == 0 {
			c.errorf(call.Pos, "down_all(...) expects at least 1 upflow argument")
			return TypeNil, true
		}
		resElems := make([]*Type, len(argTypes))
		for i, at := range argTypes {
			if at.Kind != KindFlow && at.Kind != KindInvalid {
				c.errorf(call.Args[i].NodePos(), "down_all() argument %d must be an upflow, got %s", i+1, at)
				resElems[i] = TypeInvalid
			} else if at.Kind == KindFlow {
				c.markFlowSettled(call.Args[i])
				resElems[i] = at.Elem
			} else {
				resElems[i] = TypeInvalid
			}
		}
		c.setCallTarget(call, &CallTarget{Kind: CallFlowAgg, BuiltinName: "call_down_all"})
		if len(resElems) == 1 {
			return resElems[0], true
		}
		return TupleOf(resElems), true

	case "isSome", "is_some":
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "isSome(x) expects 1 argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "is_some"})
		return TypeBool, true

	case "unwrapOr", "unwrap_or":
		if len(argTypes) != 2 {
			c.errorf(call.Pos, "unwrapOr(x, default) expects 2 arguments")
			return TypeInvalid, true
		}
		resT := argTypes[1]
		if argTypes[0].Kind == KindOptional && argTypes[0].Elem != nil {
			resT = argTypes[0].Elem
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "unwrap_or", TargetType: resT})
		return resT, true

	case "expect":
		if len(argTypes) != 2 || (argTypes[1].Kind != KindString && argTypes[1].Kind != KindInvalid) {
			c.errorf(call.Pos, "expect(x, msg) expects (optional, str)")
			return TypeInvalid, true
		}
		resT := argTypes[0]
		if resT.Kind == KindOptional && resT.Elem != nil {
			resT = resT.Elem
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "expect", TargetType: resT})
		return resT, true

	case "floor", "ceil", "round", "trunc":
		if len(argTypes) != 1 || (!argTypes[0].IsNumeric() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "%s(x) expects 1 numeric argument", name)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: name})
		return TypeFloat, true

	case "pow":
		if len(argTypes) != 2 || !argTypes[0].IsNumeric() || !argTypes[1].IsNumeric() {
			c.errorf(call.Pos, "pow(base, exp) expects 2 numeric arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "pow"})
		return TypeFloat, true

	case "sign":
		if len(argTypes) != 1 || (!argTypes[0].IsNumeric() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "sign(x) expects 1 numeric argument")
			return TypeInvalid, true
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "sign"})
		return argTypes[0], true

	case "isNaN", "is_nan", "isInf", "is_inf", "isFinite", "is_finite":
		bn := "is_nan"
		if name == "isInf" || name == "is_inf" {
			bn = "is_inf"
		} else if name == "isFinite" || name == "is_finite" {
			bn = "is_finite"
		}
		if len(argTypes) != 1 || (!argTypes[0].IsNumeric() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "%s(x) expects 1 numeric argument", name)
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: bn})
		return TypeBool, true

	case "clamp":
		if len(argTypes) != 3 || (!argTypes[0].IsNumeric() && argTypes[0].Kind != KindString) {
			c.errorf(call.Pos, "clamp(x, lo, hi) expects 3 matching numeric or str arguments")
			return TypeInvalid, true
		}
		resT := argTypes[0]
		if argTypes[1].Kind == KindFloat || argTypes[2].Kind == KindFloat {
			resT = TypeFloat
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "clamp", TargetType: resT})
		return resT, true

	case "sleep":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "sleep"})
		if len(argTypes) != 1 || (argTypes[0].Kind != KindInt && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "sleep(ms) expects 1 int milliseconds argument")
		}
		return TypeNil, true

	case "list", "array":
		if len(argTypes) == 0 {
			if len(call.TypeArgs) == 1 {
				et := c.resolveTypeRef(call.TypeArgs[0])
				c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "array", ListElem: et})
				return ListOf(et), true
			}
			c.errorf(call.Pos, "%s() with no arguments requires a type argument (e.g. %s<int>())", name, name)
			return TypeInvalid, true
		}
		elem := argTypes[0]
		if len(call.TypeArgs) == 1 {
			elem = c.resolveTypeRef(call.TypeArgs[0])
		}
		for i, at := range argTypes {
			if at.Kind == KindFlow {
				c.markFlowSettled(call.Args[i])
			}
			if !c.isAssignable(elem, at) {
				if len(call.TypeArgs) == 0 {
					if lub := c.commonSupertype(elem, at); lub != nil {
						elem = lub
						continue
					}
				}
				c.errorf(call.Args[i].NodePos(), "%s() element %d has type %s, expected %s", name, i, at, elem)
			}
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "array", ListElem: elem})
		if name == "array" {
			return ArrayOf(elem, int64(len(argTypes))), true
		}
		return ListOf(elem), true

	case "assert_eq", "assertEq", "assert_ne", "assertNe", "assert_lt", "assertLt", "assert_le", "assertLe", "assert_gt", "assertGt", "assert_ge", "assertGe":
		bn := name
		switch bn {
		case "assertEq":
			bn = "assert_eq"
		case "assertNe":
			bn = "assert_ne"
		case "assertLt":
			bn = "assert_lt"
		case "assertLe":
			bn = "assert_le"
		case "assertGt":
			bn = "assert_gt"
		case "assertGe":
			bn = "assert_ge"
		}
		if len(argTypes) < 2 || len(argTypes) > 3 {
			c.errorf(call.Pos, "%s(actual, expected [, message]) expects 2 or 3 arguments, got %d", name, len(argTypes))
			return TypeNil, true
		}
		if len(argTypes) == 3 && argTypes[2].Kind != KindString && argTypes[2].Kind != KindInvalid {
			c.errorf(call.Args[2].NodePos(), "%s() message must be str, got %s", name, argTypes[2])
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: bn})
		return TypeNil, true

	case "assert_true", "assertTrue", "assert_false", "assertFalse":
		bn := "assert_true"
		if name == "assert_false" || name == "assertFalse" {
			bn = "assert_false"
		}
		if len(argTypes) < 1 || len(argTypes) > 2 {
			c.errorf(call.Pos, "%s(cond [, message]) expects 1 or 2 arguments", name)
			return TypeNil, true
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: bn})
		return TypeNil, true

	case "assert_no_leak", "assertNoLeak":
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "assertNoLeak() takes no arguments")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "assert_no_leak"})
		return TypeNil, true

	case "list_fill", "listFill":
		if len(argTypes) != 2 {
			c.errorf(call.Pos, "list_fill(count, fill) expects 2 arguments, got %d", len(argTypes))
			return TypeInvalid, true
		}
		if argTypes[0].Kind != KindInt && argTypes[0].Kind != KindInvalid {
			c.errorf(call.Args[0].NodePos(), "list_fill() count must be int, got %s", argTypes[0])
		}
		if argTypes[1].Kind == KindNil || argTypes[1].Kind == KindInvalid {
			c.errorf(call.Args[1].NodePos(), "list_fill() fill value must have a concrete non-nil type, got %s", argTypes[1])
			return TypeInvalid, true
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "list", ListElem: argTypes[1]})
		return ListOf(argTypes[1]), true

	case "pipe":
		if len(argTypes) > 1 || (len(argTypes) == 1 && argTypes[0].Kind != KindInt && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "pipe([capacity]) expects 0 or 1 int argument")
		}
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "pipe"})
		return ClassOf("Pipe"), true

	case "len":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "len"})
		mk, _ := argTypes[0].BaseMapTypes()
		if len(argTypes) != 1 || (argTypes[0].Kind != KindString && argTypes[0].BaseListElem() == nil && argTypes[0].BaseSetElem() == nil && mk == nil && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "len() expects 1 string, list, set, or map argument")
		}
		return TypeInt, true

	case "sqrt":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "sqrt"})
		if len(argTypes) != 1 || (argTypes[0].Kind != KindFloat && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "sqrt() expects 1 float argument")
		}
		return TypeFloat, true

	case "abs":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "abs"})
		if len(argTypes) != 1 || (argTypes[0].Kind != KindInt && argTypes[0].Kind != KindFloat && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "abs() expects 1 int or float argument")
			return TypeInvalid, true
		}
		return argTypes[0], true

	case "min", "max":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: name})
		if len(argTypes) != 2 || (!(argTypes[0].IsNumeric() && argTypes[1].IsNumeric()) && !(argTypes[0].Kind == KindString && argTypes[1].Kind == KindString)) {
			c.errorf(call.Pos, "%s() expects 2 matching numeric or str arguments", name)
			return TypeInvalid, true
		}
		if argTypes[0].Kind == KindFloat || argTypes[1].Kind == KindFloat {
			return TypeFloat, true
		}
		return argTypes[0], true

	case "format_float", "formatFloat":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "format_float"})
		if len(argTypes) != 2 || (argTypes[0].Kind != KindFloat && argTypes[0].Kind != KindInvalid) || (argTypes[1].Kind != KindInt && argTypes[1].Kind != KindInvalid) {
			c.errorf(call.Pos, "format_float(val, precision) expects (float, int)")
		}
		return TypeString, true

	case "clock_ms", "clockMs":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "clock_ms"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "clock_ms() takes no arguments")
		}
		return TypeInt, true

	case "str":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "str"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "str() expects 1 argument, got %d", len(argTypes))
		}
		return TypeString, true

	case "int":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "int"})
		if len(argTypes) != 1 || !(argTypes[0].IsNumeric() || argTypes[0].Kind == KindBool || argTypes[0].Kind == KindInvalid) {
			c.errorf(call.Pos, "int() expects 1 numeric or bool argument")
		}
		return TypeInt, true

	case "float":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "float"})
		if len(argTypes) != 1 || !(argTypes[0].IsNumeric() || argTypes[0].Kind == KindInvalid) {
			c.errorf(call.Pos, "float() expects 1 numeric argument")
		}
		return TypeFloat, true

	case "byte":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "byte"})
		if len(argTypes) != 1 || !(argTypes[0].IsNumeric() || argTypes[0].Kind == KindInvalid) {
			c.errorf(call.Pos, "byte() expects 1 numeric argument")
		}
		return TypeByte, true

	case "bool":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "bool"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "bool() expects 1 argument, got %d", len(argTypes))
		}
		return TypeBool, true

	case "typeof":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "typeof"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "typeof() expects 1 argument, got %d", len(argTypes))
		}
		return TypeString, true

	case "is_alive", "isAlive":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "is_alive"})
		if len(argTypes) != 1 || (!argTypes[0].IsHeapHandle() && argTypes[0].Kind != KindWeak && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "is_alive() expects 1 class, list, or weak handle argument")
		}
		return TypeBool, true

	case "weak":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "weak"})
		if len(argTypes) != 1 || (!argTypes[0].IsHeapHandle() && argTypes[0].Kind != KindInvalid) {
			c.errorf(call.Pos, "weak() expects 1 class, list, or map handle argument")
			return TypeInvalid, true
		}
		return WeakOf(argTypes[0]), true

	case "mem_live", "memLive":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "mem_live"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "mem_live() takes no arguments")
		}
		return TypeInt, true

	case "mem_str_live", "memStrLive":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "mem_str_live"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "memStrLive() takes no arguments")
		}
		return TypeInt, true

	case "take":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "take"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "take() expects 1 argument, got %d", len(argTypes))
			return TypeInvalid, true
		}
		if fa, ok := call.Args[0].(*ast.FieldAccessExpr); ok {
			c.checkNotFrozenTarget(fa.Object, call.Pos, "take()")
		}
		return argTypes[0], true

	case "hash":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "hash"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "hash() expects 1 argument, got %d", len(argTypes))
		}
		return TypeInt, true

	case "is_frozen", "isFrozen":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "is_frozen"})
		if len(argTypes) != 1 {
			c.errorf(call.Pos, "is_frozen() expects 1 argument, got %d", len(argTypes))
		}
		return TypeBool, true

	case "mem_freed", "memFreed":
		c.setCallTarget(call, &CallTarget{Kind: CallBuiltin, BuiltinName: "mem_freed"})
		if len(argTypes) != 0 {
			c.errorf(call.Pos, "mem_freed() takes no arguments")
		}
		return TypeInt, true
	default:
		if ret, ok := c.checkFixedWidthCast(call, name, argTypes); ok {
			return ret, true
		}
	}
	return nil, false
}

func (c *Checker) validateConvertTo(pos token.Pos, src, dst *Type, argTypes []*Type) bool {
	if src == nil || dst == nil || src.Kind == KindInvalid || dst.Kind == KindInvalid {
		return true
	}
	if src.Equal(dst) && len(argTypes) == 0 {
		return true
	}
	// str -> Bytes (`"abc".to<bytes>()`, `"abc".to<Bytes>()`)
	if src.Kind == KindString && dst.BaseClassName() == "Bytes" {
		if len(argTypes) != 0 {
			c.errorf(pos, "str.to<Bytes>() takes no arguments")
			return false
		}
		return true
	}
	// Bytes -> str (`bs.to<str>()`)
	if src.BaseClassName() == "Bytes" && dst.Kind == KindString {
		if len(argTypes) != 0 {
			c.errorf(pos, "Bytes.to<str>() takes no arguments")
			return false
		}
		return true
	}
	// str -> numeric
	if src.Kind == KindString && dst.IsNumeric() {
		if len(argTypes) != 0 {
			c.errorf(pos, "str.to<%s>() takes no arguments", dst)
			return false
		}
		return true
	}
	// numeric / bool -> numeric / bool
	if (src.IsNumeric() || src.Kind == KindBool) && (dst.IsNumeric() || dst.Kind == KindBool) {
		if len(argTypes) != 0 {
			c.errorf(pos, "%s.to<%s>() takes no arguments", src, dst)
			return false
		}
		return true
	}
	// numeric / bool / str -> str (optional integer precision arg for numeric)
	if (src.IsNumeric() || src.Kind == KindBool || src.Kind == KindString) && dst.Kind == KindString {
		if len(argTypes) == 0 {
			return true
		}
		if len(argTypes) == 1 && (src.IsNumeric() || src.Kind == KindString) && argTypes[0].IsInteger() {
			return true
		}
		c.errorf(pos, "%s.to<str>() expects 0 arguments or 1 integer precision argument", src)
		return false
	}
	// list<T> / array[T|M] <-> array[T|N] / list<T>
	if src.Kind == KindList && dst.Kind == KindList && src.Elem.Equal(dst.Elem) {
		if len(argTypes) != 0 {
			c.errorf(pos, "%s.to<%s>() takes no arguments", src, dst)
			return false
		}
		return true
	}
	c.errorf(pos, "cannot convert %s to %s via .to<%s>()", src, dst, dst)
	return false
}
