package types

import (
	"fmt"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

type Kind int

const (
	KindInvalid Kind = iota
	KindNil
	KindBool
	KindInt
	KindFloat
	KindByte
	KindString
	KindClass
	KindInterface
	KindList
	KindSet
	KindMap
	KindFunc
	KindFlow
	KindSide
	KindOptional
	KindTuple
	KindUnion
	KindFreeze
	KindWeak
	KindLazy
	KindStream
	KindWildcard
)

type Type struct {
	Kind     Kind
	Name     string
	Display  string  // optional pretty name (e.g. "Box<int>" for monomorphized class "Box__int")
	BitWidth int     // for KindInt (4,8,16,32,64) and KindFloat (32,64)
	Unsigned bool    // true for uint, uint4, uint8, uint16, uint32, uint64
	Key      *Type   // non-nil for KindMap
	Params   []*Type // non-nil for KindFunc, KindTuple, KindUnion
	Elem     *Type   // non-nil for KindOptional, KindList, KindMap (value), KindFunc (return), KindFlow, KindSide
	ArrayLen int64   // > 0 for fixed-length constrained array[T|N]
}

var (
	TypeInvalid  = &Type{Kind: KindInvalid, Name: "<invalid>"}
	TypeNil      = &Type{Kind: KindNil, Name: "nil"}
	TypeBool     = &Type{Kind: KindBool, Name: "bool"}
	TypeInt      = &Type{Kind: KindInt, Name: "int", BitWidth: 64}
	TypeInt4     = &Type{Kind: KindInt, Name: "int4", BitWidth: 4}
	TypeInt8     = &Type{Kind: KindInt, Name: "int8", BitWidth: 8}
	TypeInt16    = &Type{Kind: KindInt, Name: "int16", BitWidth: 16}
	TypeInt32    = &Type{Kind: KindInt, Name: "int32", BitWidth: 32}
	TypeInt64    = TypeInt
	TypeUint     = &Type{Kind: KindInt, Name: "uint", BitWidth: 64, Unsigned: true}
	TypeUint4    = &Type{Kind: KindInt, Name: "uint4", BitWidth: 4, Unsigned: true}
	TypeUint8    = &Type{Kind: KindInt, Name: "uint8", BitWidth: 8, Unsigned: true}
	TypeUint16   = &Type{Kind: KindInt, Name: "uint16", BitWidth: 16, Unsigned: true}
	TypeUint32   = &Type{Kind: KindInt, Name: "uint32", BitWidth: 32, Unsigned: true}
	TypeUint64   = TypeUint
	TypeFloat    = &Type{Kind: KindFloat, Name: "float", BitWidth: 64}
	TypeFloat32  = &Type{Kind: KindFloat, Name: "float32", BitWidth: 32}
	TypeFloat64  = TypeFloat
	TypeByte     = &Type{Kind: KindByte, Name: "byte"}
	TypeString   = &Type{Kind: KindString, Name: "str"}
	TypeWildcard = &Type{Kind: KindWildcard, Name: "_"}
)

func ClassOf(name string) *Type {
	return &Type{Kind: KindClass, Name: name}
}

func ClassOfDisplay(name, display string) *Type {
	return &Type{Kind: KindClass, Name: name, Display: display}
}

func ListOf(elem *Type) *Type {
	if elem == nil {
		return TypeInvalid
	}
	return &Type{Kind: KindList, Name: "list<" + elem.String() + ">", Elem: elem}
}

func ArrayOf(elem *Type, length int64) *Type {
	if elem == nil {
		return TypeInvalid
	}
	return &Type{Kind: KindList, Name: fmt.Sprintf("array[%s|%d]", elem.String(), length), Elem: elem, ArrayLen: length}
}

func (t *Type) IsFixedArray() bool {
	t = t.UnwrapFreeze()
	return t != nil && t.Kind == KindList && t.ArrayLen > 0
}

func SetOf(elem *Type) *Type {
	if elem == nil {
		return TypeInvalid
	}
	return &Type{Kind: KindSet, Name: "Set<" + elem.String() + ">", Elem: elem}
}

func MapOf(key, val *Type) *Type {
	if key == nil || val == nil {
		return TypeInvalid
	}
	return &Type{Kind: KindMap, Name: "Map<" + key.String() + ", " + val.String() + ">", Key: key, Elem: val}
}

func TupleOf(elems []*Type) *Type {
	if len(elems) == 0 {
		return TypeNil
	}
	parts := make([]string, len(elems))
	for i, e := range elems {
		if e == nil {
			return TypeInvalid
		}
		parts[i] = e.String()
	}
	name := "("
	for i, s := range parts {
		if i > 0 {
			name += ", "
		}
		name += s
	}
	name += ")"
	return &Type{Kind: KindTuple, Name: name, Params: elems}
}

func FuncOf(params []*Type, ret *Type) *Type {
	if ret == nil {
		ret = TypeNil
	}
	ps := make([]string, len(params))
	for i, p := range params {
		ps[i] = p.String()
	}
	name := "("
	for i, s := range ps {
		if i > 0 {
			name += ", "
		}
		name += s
	}
	name += ") -> " + ret.String()
	return &Type{Kind: KindFunc, Name: name, Params: params, Elem: ret}
}

func FlowOf(elem *Type) *Type {
	if elem == nil {
		elem = TypeNil
	}
	return &Type{Kind: KindFlow, Name: "upflow<" + elem.String() + ">", Elem: elem}
}

func SideOf(elem *Type) *Type {
	if elem == nil {
		elem = TypeNil
	}
	return &Type{Kind: KindSide, Name: "side<" + elem.String() + ">", Elem: elem}
}

func OptionalOf(elem *Type) *Type {
	if elem == nil {
		return TypeInvalid
	}
	if elem.Kind == KindOptional {
		return elem
	}
	return &Type{Kind: KindOptional, Name: elem.Name + "?", Elem: elem}
}

func FreezeOf(elem *Type) *Type {
	if elem == nil || elem.Kind == KindInvalid {
		return TypeInvalid
	}
	if elem.Kind == KindFreeze {
		return elem
	}
	return &Type{Kind: KindFreeze, Name: "Frozen<" + elem.String() + ">", Elem: elem}
}

func WeakOf(elem *Type) *Type {
	if elem == nil || elem.Kind == KindInvalid {
		return TypeInvalid
	}
	if elem.Kind == KindOptional && elem.Elem != nil {
		elem = elem.Elem
	}
	return &Type{Kind: KindWeak, Name: "Weak<" + elem.String() + ">", Elem: elem}
}

func LazyOf(elem *Type) *Type {
	if elem == nil || elem.Kind == KindInvalid {
		return TypeInvalid
	}
	return &Type{Kind: KindLazy, Name: "Lazy<" + elem.String() + ">", Elem: elem}
}

func StreamOf(elem *Type) *Type {
	if elem == nil || elem.Kind == KindInvalid {
		return TypeInvalid
	}
	return &Type{Kind: KindStream, Name: "Stream<" + elem.String() + ">", Elem: elem}
}

func (t *Type) IsFrozenType() bool {
	return t != nil && t.Kind == KindFreeze
}

func (t *Type) UnwrapFreeze() *Type {
	if t != nil && t.Kind == KindFreeze && t.Elem != nil {
		return t.Elem
	}
	return t
}

func UnionOf(members []*Type) *Type {
	var flat []*Type
	for _, m := range members {
		if m == nil || m.Kind == KindInvalid {
			return TypeInvalid
		}
		if m.Kind == KindUnion {
			for _, sub := range m.Params {
				dup := false
				for _, e := range flat {
					if e.Equal(sub) {
						dup = true
						break
					}
				}
				if !dup {
					flat = append(flat, sub)
				}
			}
			continue
		}
		dup := false
		for _, e := range flat {
			if e.Equal(m) {
				dup = true
				break
			}
		}
		if !dup {
			flat = append(flat, m)
		}
	}
	if len(flat) == 0 {
		return TypeInvalid
	}
	if len(flat) == 1 {
		return flat[0]
	}
	name := ""
	for i, m := range flat {
		if i > 0 {
			name += " | "
		}
		name += m.String()
	}
	return &Type{Kind: KindUnion, Name: name, Params: flat}
}

func (t *Type) IntBits() int {
	t = t.UnwrapFreeze()
	if t == nil {
		return 64
	}
	if t.Kind == KindInt {
		if t.BitWidth == 0 {
			return 64
		}
		return t.BitWidth
	}
	if t.Kind == KindByte {
		return 8
	}
	return 64
}

func (t *Type) IsUnsigned() bool {
	t = t.UnwrapFreeze()
	return t != nil && (t.Kind == KindByte || (t.Kind == KindInt && t.Unsigned))
}

func (t *Type) IsFloat32() bool {
	t = t.UnwrapFreeze()
	return t != nil && t.Kind == KindFloat && t.BitWidth == 32
}

func (t *Type) UnionMemberIndex(member *Type) int {
	if t == nil || t.Kind != KindUnion || member == nil {
		return -1
	}
	for i, m := range t.Params {
		if m.Equal(member) {
			return i
		}
	}
	return -1
}

func (t *Type) String() string {
	if t == nil {
		return "<unknown>"
	}
	if t.Display != "" {
		return t.Display
	}
	return t.Name
}

func (t *Type) Equal(other *Type) bool {
	if t == nil || other == nil {
		return t == other
	}
	if t.Kind != other.Kind {
		return false
	}
	switch t.Kind {
	case KindInt:
		return t.IntBits() == other.IntBits() && t.Unsigned == other.Unsigned
	case KindFloat:
		tb := t.BitWidth
		if tb == 0 {
			tb = 64
		}
		ob := other.BitWidth
		if ob == 0 {
			ob = 64
		}
		return tb == ob
	case KindClass, KindInterface:
		return t.Name == other.Name
	case KindOptional, KindList, KindSet, KindFlow, KindSide, KindFreeze, KindWeak, KindLazy, KindStream:
		if t.Kind == KindList && t.ArrayLen != other.ArrayLen {
			return false
		}
		return t.Elem.Equal(other.Elem)
	case KindMap:
		return t.Key.Equal(other.Key) && t.Elem.Equal(other.Elem)
	case KindFunc:
		if len(t.Params) != len(other.Params) || !t.Elem.Equal(other.Elem) {
			return false
		}
		for i := range t.Params {
			if !t.Params[i].Equal(other.Params[i]) {
				return false
			}
		}
		return true
	case KindTuple:
		if len(t.Params) != len(other.Params) {
			return false
		}
		for i := range t.Params {
			if !t.Params[i].Equal(other.Params[i]) {
				return false
			}
		}
		return true
	case KindUnion:
		if len(t.Params) != len(other.Params) {
			return false
		}
		for _, m := range t.Params {
			if other.UnionMemberIndex(m) < 0 {
				return false
			}
		}
		return true
	default:
		return true
	}
}

func (t *Type) IsNumeric() bool {
	t = t.UnwrapFreeze()
	if t == nil {
		return false
	}
	return t.Kind == KindInt || t.Kind == KindFloat || t.Kind == KindByte
}

func (t *Type) IsInteger() bool {
	t = t.UnwrapFreeze()
	if t == nil {
		return false
	}
	return t.Kind == KindInt || t.Kind == KindByte
}

func (t *Type) IsHeapHandle() bool {
	t = t.UnwrapFreeze()
	if t == nil {
		return false
	}
	if t.IsSimdValue() || t.IsSyncSharedHandle() || t.IsMetaPtr() {
		return false
	}
	if t.Kind == KindClass || t.Kind == KindInterface || t.Kind == KindList || t.Kind == KindSet || t.Kind == KindMap || t.Kind == KindSide {
		return true
	}
	return t.Kind == KindOptional && t.Elem != nil && (t.Elem.Kind == KindClass || t.Elem.Kind == KindInterface || t.Elem.Kind == KindList || t.Elem.Kind == KindSet || t.Elem.Kind == KindMap || t.Elem.Kind == KindSide) && !t.Elem.IsSimdValue() && !t.Elem.IsSyncSharedHandle() && !t.Elem.IsMetaPtr()
}

func (t *Type) IsClassHandle() bool {
	t = t.UnwrapFreeze()
	if t == nil {
		return false
	}
	if t.Kind == KindClass {
		return true
	}
	return t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindClass
}

func (t *Type) BaseClassName() string {
	t = t.UnwrapFreeze()
	if t == nil {
		return ""
	}
	if t.Kind == KindClass {
		return t.Name
	}
	if t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindClass {
		return t.Elem.Name
	}
	return ""
}

func (t *Type) BaseListElem() *Type {
	t = t.UnwrapFreeze()
	if t == nil {
		return nil
	}
	if t.Kind == KindList {
		return t.Elem
	}
	if t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindList {
		return t.Elem.Elem
	}
	return nil
}

func (t *Type) BaseSetElem() *Type {
	t = t.UnwrapFreeze()
	if t == nil {
		return nil
	}
	if t.Kind == KindSet {
		return t.Elem
	}
	if t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindSet {
		return t.Elem.Elem
	}
	return nil
}

func (t *Type) BaseMapTypes() (*Type, *Type) {
	t = t.UnwrapFreeze()
	if t == nil {
		return nil, nil
	}
	if t.Kind == KindMap {
		return t.Key, t.Elem
	}
	if t.Kind == KindOptional && t.Elem != nil && t.Elem.Kind == KindMap {
		return t.Elem.Key, t.Elem.Elem
	}
	return nil, nil
}

func IsAssignable(target, value *Type) bool {
	if target == nil || value == nil || target.Kind == KindInvalid || value.Kind == KindInvalid {
		return true
	}
	if target.Equal(value) {
		return true
	}
	if target.Kind == KindFreeze {
		if value.Kind == KindFreeze {
			return IsAssignable(target.Elem, value.Elem)
		}
		return false
	}
	// Frozen scalar/string value types can be read by value where T is expected,
	// while frozen heap handles (Frozen<[T]>, Frozen<Map>, Frozen<Class>) NEVER decay to mutable T.
	if value.Kind == KindFreeze && !value.Elem.IsHeapHandle() {
		return IsAssignable(target, value.Elem)
	}
	if target.Kind == KindOptional {
		if value.Kind == KindNil {
			return true
		}
		return target.Elem.Equal(value)
	}
	if target.Kind == KindUnion {
		if value.Kind == KindUnion {
			for _, vm := range value.Params {
				if !IsAssignable(target, vm) {
					return false
				}
			}
			return true
		}
		for _, tm := range target.Params {
			if IsAssignable(tm, value) {
				return true
			}
		}
		return false
	}
	if target.Kind == KindList && value.Kind == KindList {
		return target.Elem.Equal(value.Elem)
	}
	return false
}

type Diagnostic struct {
	Code       string
	Pos        token.Pos
	Message    string
	Help       string
	RelatedPos token.Pos
	RelatedMsg string
}

func (d Diagnostic) String() string {
	if d.Code != "" {
		return fmt.Sprintf("%s: [%s] %s", d.Pos, d.Code, d.Message)
	}
	return fmt.Sprintf("%s: %s", d.Pos, d.Message)
}

type SymbolInfo struct {
	Kind string
	Name string
	Type string
	Pos  token.Pos
}

type FieldInfo struct {
	Index      int
	Name       string
	Type       *Type
	IsConst    bool
	Visibility ast.Visibility
	OwnerClass string
	Default    ast.Expr
	Decl       *ast.FieldDecl
}

type ClassInfo struct {
	Name        string
	DisplayName string // e.g. "Box<int>" for generic instantiation, same as Name otherwise
	IsAbstract  bool
	GenericBase string
	GenericArgs []*Type
	TypeID      uint32
	Parent      *ClassInfo
	Subclasses  []*ClassInfo
	Interfaces  []*InterfaceInfo
	Decl        *ast.ClassDecl
	OwnFields   []*FieldInfo
	Fields      []*FieldInfo
	FieldMap    map[string]*FieldInfo
	OwnMethods         map[string]*CheckedFunc
	Methods            map[string]*CheckedFunc
	OwnMethodOverloads map[string][]*CheckedFunc
	MethodOverloads    map[string][]*CheckedFunc
	Getters            map[string]*CheckedFunc
	Setters            map[string]*CheckedFunc
	InitFunc           *CheckedFunc // primary constructor: func init(...)
	InitOverloads      []*CheckedFunc
	DeinitFunc         *CheckedFunc // destructor:  func deinit()
}

type CheckedParam struct {
	Name         string
	Type         *Type // [E] when IsVariadic is true
	IsVariadic   bool
	VariadicElem *Type
	Pos          token.Pos
}

type CheckedFunc struct {
	MangledName    string
	SourceName     string
	ReceiverType   *Type
	OwnerClass     *ClassInfo
	IsMethod       bool
	IsSide         bool
	IsAbstract     bool
	IsVirtual      bool
	Visibility     ast.Visibility
	IsGetter       bool
	IsSetter       bool
	PropName       string
	Params         []*CheckedParam
	ReturnType     *Type
	TypeParamSubst map[string]*Type
	Decl           *ast.FuncDecl
	Checked        bool
	Checking       bool
	ExprTypes      map[ast.Expr]*Type
	VarDecls       map[*ast.AssignStmt]bool
	VarTypes       map[ast.Node]*Type
	CallInfo       map[*ast.CallExpr]*CallTarget
}

type LambdaCheckInfo struct {
	Expr       *ast.LambdaExpr
	ParamNames []string
	ParamTypes []*Type
	ReturnType *Type
	InlineOnly bool // true for list/upflow chaining lambdas lowered inline
}

type CallKind int

const (
	CallBuiltin CallKind = iota
	CallFunc
	CallConstructor
	CallMethod
	CallSuperInit
	CallSuperMethod
	CallReceiver
	CallListMethod
	CallListChain
	CallMapCtor
	CallMapMethod
	CallFlowMethod
	CallFlowChain
	CallSideMethod
	CallLambda
	CallSysCtor
	CallSysStatic
	CallSysMethod
	CallStringMethod
	CallFlowGroupAdd
	CallFlowGroupCtor
	CallFlowAgg
	CallSetCtor
	CallSetMethod
	CallWeakMethod
	CallPoolChain
	CallAtomicPrimMethod
	CallWatchMethod
	CallWithHook
	CallWhenError
	CallInterfaceMethod
	CallLazyStage
	CallLazyTerm
	CallStreamStage
	CallStreamSub
	CallPrimMethod
	CallConvertTo
)

type CallTarget struct {
	Kind            CallKind
	BuiltinName     string
	Func            *CheckedFunc
	Class           *ClassInfo
	Interface       *InterfaceInfo
	InterfaceMethod *InterfaceMethodInfo
	ListElem      *Type
	TargetType    *Type
	MapKey        *Type
	MapVal        *Type
	Lambda        *LambdaCheckInfo
	SysClass      *BuiltinSysClass
	SysMethod     *BuiltinSysMethod
	VariadicStart int   // index of variadic parameter when VariadicElem != nil
	VariadicElem  *Type // non-nil when trailing args are packed into a variadic list
	HasSpread     bool  // true when variadic arg is passed as `...listExpr`
}

type WithCleanupKind int

const (
	WithCleanupScopeOnly WithCleanupKind = iota
	WithCleanupSysClose
	WithCleanupLock
	WithCleanupRwLock
	WithCleanupUserClose
)

type WithHookCall struct {
	Lambda   *ast.LambdaExpr
	Info     *LambdaCheckInfo
	IsDeinit bool
}

type WithItemInfo struct {
	CleanupKind     WithCleanupKind
	Type            *Type
	BaseExpr        ast.Expr // unwrapped base expression under any .add_init/.add_deinit chain
	SysCloseLLVM    string
	UserCloseMethod *CheckedFunc
	InitHooks       []WithHookCall
	DeinitHooks     []WithHookCall
	BindTypes       []*Type // resolved binding types for destructured `with ... as`
}

type NarrowedIfInfo struct {
	VarName    string
	TargetType *Type
}

type EnumInfo struct {
	Name     string
	IsString bool
	IntVals  map[string]int64
	StrVals  map[string]string
	Order    []string
}

type EnumValue struct {
	IsString bool
	IntVal   int64
	StrVal   string
}

type CheckResult struct {
	Diagnostics     []Diagnostic
	Enums           map[string]*EnumInfo
	EnumValues      map[*ast.FieldAccessExpr]*EnumValue
	Classes         map[string]*ClassInfo
	Interfaces      map[string]*InterfaceInfo
	InterfaceOrder  []*InterfaceInfo
	GenericClasses  map[string]*ast.ClassDecl
	ClassOrder      []*ClassInfo
	Functions       map[string]*CheckedFunc
	FuncOrder       []*CheckedFunc
	ReceiverFuncs   map[string]*CheckedFunc
	TypeAliases     map[string]*Type
	ExprTypes       map[ast.Expr]*Type
	VarDecls        map[*ast.AssignStmt]bool
	VarTypes        map[ast.Node]*Type
	CallTargets     map[*ast.CallExpr]*CallTarget
	Lambdas         map[*ast.LambdaExpr]*LambdaCheckInfo
	WithCleanups    map[*ast.WithStmt][]WithItemInfo
	PropGetters     map[*ast.FieldAccessExpr]*CheckedFunc
	PropSetters     map[*ast.AssignStmt]*CheckedFunc
	AtomicVars      map[ast.Node]bool
	WatchVars       map[ast.Node]*Type
	IsTargetTypes   map[*ast.IsExpr]*Type
	MatchArmTypes   map[*ast.MatchArm]*Type
	NarrowedIfVars  map[*ast.IfStmt]*NarrowedIfInfo
	FuncRefs        map[*ast.IdentExpr]*CheckedFunc
	InferredSymbols []SymbolInfo
}
