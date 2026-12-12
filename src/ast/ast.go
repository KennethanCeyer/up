package ast

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/token"
)

type Node interface {
	NodePos() token.Pos
	String() string
}

type Stmt interface {
	Node
	stmtNode()
}

type Expr interface {
	Node
	exprNode()
}

type TypeRef struct {
	Name       string
	LiteralStr string     // non-empty for string literal type keys in Pick/Omit (e.g. "name")
	TypeArgs   []*TypeRef // non-empty for generic types, e.g. Box<int>, Map<string, int>, Pick<User, "name">
	Union      []*TypeRef // non-empty for union types: int | float
	Intersect  []*TypeRef // non-empty for intersection types: A & B
	Elem       *TypeRef   // non-nil when IsList is true, e.g. [int], [Node?]
	FuncParams []*TypeRef // non-nil when IsFunc is true, e.g. (int, int) -> int
	FuncReturn *TypeRef   // non-nil when IsFunc is true
	TupleElems []*TypeRef // non-nil when IsTuple is true, e.g. (int, bool)
	IsList     bool
	IsArray    bool
	ArrayLen   int64      // fixed length constraint N for array[T|N]
	IsFunc     bool
	IsTuple    bool
	Optional   bool
	Pos        token.Pos
}

func (t *TypeRef) String() string {
	if t == nil {
		return ""
	}
	if len(t.Union) > 0 {
		var ps []string
		for _, u := range t.Union {
			ps = append(ps, u.String())
		}
		return strings.Join(ps, " | ")
	}
	if len(t.Intersect) > 0 {
		var ps []string
		for _, u := range t.Intersect {
			ps = append(ps, u.String())
		}
		return strings.Join(ps, " & ")
	}
	if t.LiteralStr != "" {
		return strconv.Quote(t.LiteralStr)
	}
	base := t.Name
	if t.IsFunc {
		var ps []string
		for _, p := range t.FuncParams {
			ps = append(ps, p.String())
		}
		ret := "nil"
		if t.FuncReturn != nil {
			ret = t.FuncReturn.String()
		}
		base = "(" + strings.Join(ps, ", ") + ") -> " + ret
	} else if t.IsTuple {
		var es []string
		for _, e := range t.TupleElems {
			es = append(es, e.String())
		}
		base = "(" + strings.Join(es, ", ") + ")"
	} else if t.IsArray {
		base = fmt.Sprintf("array[%s|%d]", t.Elem.String(), t.ArrayLen)
	} else if t.IsList {
		base = "list<" + t.Elem.String() + ">"
	} else if len(t.TypeArgs) > 0 {
		var args []string
		for _, a := range t.TypeArgs {
			args = append(args, a.String())
		}
		base += "<" + strings.Join(args, ", ") + ">"
	}
	if t.Optional {
		return base + "?"
	}
	return base
}

type WhereClause struct {
	TypeParam   string
	Constraints []string // e.g. ["Numeric", "Comparable"] or ["Animal"]
	Pos         token.Pos
}

type ImportItem struct {
	Name  string
	Alias string // optional (`import open as fopen from file`)
	Pos   token.Pos
}

type ImportDecl struct {
	ModulePath string       // e.g. "file", "utils/math_ext", "github.com/owner/repo/pkg"
	Alias      string       // local module binding name (defaults to last segment)
	Items      []ImportItem // non-empty for symbol imports (`import open from file`, `import { a, b } from mod`)
	IsRemote   bool         // true for quoted package paths like "github.com/..."
	Pos        token.Pos
}

func (i *ImportDecl) NodePos() token.Pos { return i.Pos }
func (i *ImportDecl) String() string {
	return "import " + i.ModulePath
}

// ResolvedModule holds exported symbol mappings from a loaded user .up module.
type ResolvedModule struct {
	ModulePath   string
	ExportsFuncs map[string]string // exported name -> prefixed mangled AST func name
	ExportsClass map[string]string // exported name -> prefixed AST class name
	ExportsEnums map[string]string // exported enum name -> prefixed AST enum name
	PrivateNames map[string]bool   // _-prefixed unexported declarations
}

type EnumMember struct {
	Name      string
	HasValue  bool
	IsString  bool
	IntVal    int64
	StrVal    string
	Pos       token.Pos
}

type EnumDecl struct {
	Name    string
	Members []*EnumMember
	Pos     token.Pos
}

func (e *EnumDecl) NodePos() token.Pos { return e.Pos }
func (e *EnumDecl) stmtNode()          {}
func (e *EnumDecl) String() string     { return "enum " + e.Name }

type TypeDecl struct {
	Name string
	Expr *TypeRef
	Pos  token.Pos
}

func (t *TypeDecl) NodePos() token.Pos { return t.Pos }
func (t *TypeDecl) stmtNode()          {}
func (t *TypeDecl) String() string     { return "type " + t.Name + " = " + t.Expr.String() }

type Decorator struct {
	Name string
	Args []Expr
	Pos  token.Pos
}

type InterfaceMethod struct {
	Name       string
	Params     []*Param
	ReturnType *TypeRef
	Pos        token.Pos
}

type InterfaceDecl struct {
	Name    string
	Supers  []*TypeRef // super-interfaces: `interface ReadWriter : Reader, Writer`
	Methods []*InterfaceMethod
	Pos     token.Pos
}

func (i *InterfaceDecl) NodePos() token.Pos { return i.Pos }
func (i *InterfaceDecl) String() string     { return "interface " + i.Name }

type Program struct {
	Imports         []*ImportDecl
	TypeDecls       []*TypeDecl
	Enums           []*EnumDecl
	Interfaces      []*InterfaceDecl
	Classes         []*ClassDecl
	Functions       []*FuncDecl
	ResolvedModules map[string]*ResolvedModule
}

func (p *Program) NodePos() token.Pos {
	return token.Pos{Line: 1, Col: 1}
}

func (p *Program) String() string {
	var parts []string
	for _, c := range p.Classes {
		parts = append(parts, c.String())
	}
	for _, f := range p.Functions {
		parts = append(parts, f.String())
	}
	return strings.Join(parts, "\n\n")
}

// Declarations

type Param struct {
	Name       string
	Type       *TypeRef // nil when omitted for type inference (element type when IsVariadic)
	IsVariadic bool     // true for `nums: ...int` or `nums: ...`
	Pos        token.Pos
}

func (p *Param) String() string {
	prefix := ""
	if p.IsVariadic {
		prefix = "..."
	}
	if p.Type == nil {
		if p.IsVariadic {
			return p.Name + ": ..."
		}
		return p.Name
	}
	return p.Name + ": " + prefix + p.Type.String()
}

type Visibility int

const (
	VisPublic Visibility = iota
	VisPrivate
	VisProtected
)

type FuncDecl struct {
	Name         string
	Decorators   []*Decorator // e.g. @trace, @retry(3)
	ReceiverType *TypeRef     // non-nil for type receiver methods
	TypeParams   []string // e.g. ["T", "U"]
	Where        []*WhereClause
	Visibility   Visibility
	IsSide       bool   // true for `side func name(...) -> T`
	IsOverride   bool   // true for `override func name(...)`
	IsAbstract   bool   // true for `abstract func name(...) -> T` (no body)
	IsVirtual    bool   // true for `virtual func name(...) -> T`
	IsGetter     bool   // true for `get prop() -> T`
	IsSetter     bool   // true for `set prop(v: T)`
	IsTest       bool   // true for `test "name" { ... }`
	TestName     string // human-readable test description for `test "..."`
	PropName     string // original property name for getter/setter
	Params       []*Param
	ReturnType   *TypeRef // nil when omitted for return type inference
	Body         *BlockStmt
	ModImports   []*ImportDecl // non-nil for functions loaded from an imported user module
	Pos          token.Pos
}

func (f *FuncDecl) NodePos() token.Pos { return f.Pos }
func (f *FuncDecl) stmtNode()          {}
func (f *FuncDecl) String() string {
	var params []string
	for _, p := range f.Params {
		params = append(params, p.String())
	}
	header := "func "
	if f.ReceiverType != nil {
		header += f.ReceiverType.String() + "."
	}
	header += f.Name + "(" + strings.Join(params, ", ") + ")"
	if f.ReturnType != nil {
		header += " -> " + f.ReturnType.String()
	}
	return header + " " + f.Body.String()
}

type FieldDecl struct {
	Name       string
	Type       *TypeRef // optional if Default is present
	Default    Expr     // optional
	IsConst    bool
	Visibility Visibility
	Pos        token.Pos
}

func (f *FieldDecl) NodePos() token.Pos { return f.Pos }
func (f *FieldDecl) String() string {
	var sb strings.Builder
	if f.IsConst {
		sb.WriteString("const ")
	}
	sb.WriteString(f.Name)
	if f.Type != nil {
		sb.WriteString(": ")
		sb.WriteString(f.Type.String())
	}
	if f.Default != nil {
		sb.WriteString(" = ")
		sb.WriteString(f.Default.String())
	}
	return sb.String()
}

type ClassDecl struct {
	Name       string
	IsAbstract bool       // true for `abstract class Shape { ... }`
	TypeParams []string
	BaseType   *TypeRef   // optional parent class, e.g. `class Dog : Animal`
	Supers     []*TypeRef // base class and/or implemented interfaces: `class Admin : User, Printable, Serializable`
	Where      []*WhereClause
	Fields     []*FieldDecl
	Methods    []*FuncDecl
	ModImports []*ImportDecl // non-nil for classes loaded from an imported user module
	Pos        token.Pos
}

func (c *ClassDecl) NodePos() token.Pos { return c.Pos }
func (c *ClassDecl) String() string {
	var lines []string
	for _, f := range c.Fields {
		lines = append(lines, "\t"+f.String())
	}
	for _, m := range c.Methods {
		lines = append(lines, "\t"+m.String())
	}
	return "class " + c.Name + " {\n" + strings.Join(lines, "\n") + "\n}"
}

// Statements

type BlockStmt struct {
	Stmts         []Stmt
	ExplicitScope bool
	Pos           token.Pos
}

func (b *BlockStmt) NodePos() token.Pos { return b.Pos }
func (b *BlockStmt) stmtNode()          {}
func (b *BlockStmt) String() string {
	var lines []string
	for _, s := range b.Stmts {
		lines = append(lines, "\t"+s.String())
	}
	prefix := ""
	if b.ExplicitScope {
		prefix = "scope "
	}
	return prefix + "{\n" + strings.Join(lines, "\n") + "\n}"
}

type VarDeclStmt struct {
	Name     string
	Type     *TypeRef // nil when inferred
	Value    Expr
	IsConst  bool
	IsAtomic bool // true for `atomic x = 0`
	IsWatch  bool // true for `watch x = 0`
	Pos      token.Pos
}

func (v *VarDeclStmt) NodePos() token.Pos { return v.Pos }
func (v *VarDeclStmt) stmtNode()          {}
func (v *VarDeclStmt) String() string {
	var sb strings.Builder
	if v.IsConst {
		sb.WriteString("const ")
	}
	sb.WriteString(v.Name)
	if v.Type != nil {
		sb.WriteString(": ")
		sb.WriteString(v.Type.String())
	}
	sb.WriteString(" = ")
	sb.WriteString(v.Value.String())
	return sb.String()
}

type AssignStmt struct {
	Target Expr // *IdentExpr, *FieldAccessExpr, or *IndexExpr
	Op     token.TokenType
	Value  Expr
	Pos    token.Pos
}

func (a *AssignStmt) NodePos() token.Pos { return a.Pos }
func (a *AssignStmt) stmtNode()          {}
func (a *AssignStmt) String() string {
	return fmt.Sprintf("%s %s %s", a.Target.String(), a.Op, a.Value.String())
}

type FreezeExpr struct {
	Expr Expr
	Pos  token.Pos
}

func (f *FreezeExpr) NodePos() token.Pos { return f.Pos }
func (f *FreezeExpr) exprNode()          {}
func (f *FreezeExpr) String() string     { return "freeze(" + f.Expr.String() + ")" }

type TupleExpr struct {
	Elements []Expr
	Pos      token.Pos
}

func (t *TupleExpr) NodePos() token.Pos { return t.Pos }
func (t *TupleExpr) exprNode()          {}
func (t *TupleExpr) String() string {
	var parts []string
	for _, e := range t.Elements {
		parts = append(parts, e.String())
	}
	return "(" + strings.Join(parts, ", ") + ")"
}

type DestructureTupleStmt struct {
	Names   []string // "_" discards the slot (used when Targets is empty)
	Targets []Expr   // optional general LHS targets (e.g. a[i], a[j] = a[j], a[i])
	Value   Expr
	IsConst bool
	Pos     token.Pos
}

func (d *DestructureTupleStmt) NodePos() token.Pos { return d.Pos }
func (d *DestructureTupleStmt) stmtNode()          {}
func (d *DestructureTupleStmt) String() string {
	return strings.Join(d.Names, ", ") + " = " + d.Value.String()
}

type DestructureListStmt struct {
	Names    []string // "_" discards the slot
	RestName string   // optional ...rest
	Value    Expr
	IsConst  bool
	Pos      token.Pos
}

func (d *DestructureListStmt) NodePos() token.Pos { return d.Pos }
func (d *DestructureListStmt) stmtNode()          {}
func (d *DestructureListStmt) String() string {
	parts := append([]string(nil), d.Names...)
	if d.RestName != "" {
		parts = append(parts, "..."+d.RestName)
	}
	return "[" + strings.Join(parts, ", ") + "] = " + d.Value.String()
}

type DestructureField struct {
	Key  string
	Bind string
	Pos  token.Pos
}

type DestructureObjectStmt struct {
	Fields  []DestructureField
	Value   Expr
	IsConst bool
	Pos     token.Pos
}

func (d *DestructureObjectStmt) NodePos() token.Pos { return d.Pos }
func (d *DestructureObjectStmt) stmtNode()          {}
func (d *DestructureObjectStmt) String() string {
	var parts []string
	for _, f := range d.Fields {
		if f.Key == f.Bind {
			parts = append(parts, f.Key)
		} else {
			parts = append(parts, f.Key+": "+f.Bind)
		}
	}
	return "{ " + strings.Join(parts, ", ") + " } = " + d.Value.String()
}

type UnpackSlotKind int

const (
	UnpackDiscard UnpackSlotKind = iota
	UnpackCapture
	UnpackMatch
)

type UnpackSlot struct {
	FieldName string // optional named key/field (e.g. `ok: ?`)
	Kind      UnpackSlotKind
	MatchExpr Expr // non-nil when Kind == UnpackMatch
	Pos       token.Pos
}

type UnpackFromStmt struct {
	TargetName string
	Slots      []UnpackSlot
	Value      Expr
	IsConst    bool
	Pos        token.Pos
}

func (u *UnpackFromStmt) NodePos() token.Pos { return u.Pos }
func (u *UnpackFromStmt) stmtNode()          {}
func (u *UnpackFromStmt) String() string {
	return u.TargetName + " = { ... } from " + u.Value.String()
}

type ExprStmt struct {
	Expr Expr
	Pos  token.Pos
}

func (e *ExprStmt) NodePos() token.Pos { return e.Pos }
func (e *ExprStmt) stmtNode()          {}
func (e *ExprStmt) String() string     { return e.Expr.String() }

type ReturnStmt struct {
	Value Expr // may be nil
	Pos   token.Pos
}

func (r *ReturnStmt) NodePos() token.Pos { return r.Pos }
func (r *ReturnStmt) stmtNode()          {}
func (r *ReturnStmt) String() string {
	if r.Value == nil {
		return "return"
	}
	return "return " + r.Value.String()
}

type IfStmt struct {
	Cond Expr
	Then *BlockStmt
	Else Stmt // *BlockStmt, *IfStmt, or nil
	Pos  token.Pos
}

func (i *IfStmt) NodePos() token.Pos { return i.Pos }
func (i *IfStmt) stmtNode()          {}
func (i *IfStmt) String() string {
	s := "if " + i.Cond.String() + " " + i.Then.String()
	if i.Else != nil {
		s += " else " + i.Else.String()
	}
	return s
}

type WhileStmt struct {
	Label string
	Cond  Expr
	Body  *BlockStmt
	Pos   token.Pos
}

func (w *WhileStmt) NodePos() token.Pos { return w.Pos }
func (w *WhileStmt) stmtNode()          {}
func (w *WhileStmt) String() string {
	return "while " + w.Cond.String() + " " + w.Body.String()
}

type ForRangeStmt struct {
	Label   string
	VarName string
	Start   Expr // nil means 0
	End     Expr
	Step    Expr // nil means 1
	Body    *BlockStmt
	Pos     token.Pos
}

func (f *ForRangeStmt) NodePos() token.Pos { return f.Pos }
func (f *ForRangeStmt) stmtNode()          {}
func (f *ForRangeStmt) String() string {
	var args []string
	if f.Start != nil {
		args = append(args, f.Start.String())
	}
	args = append(args, f.End.String())
	if f.Step != nil {
		args = append(args, f.Step.String())
	}
	return fmt.Sprintf("for %s in range(%s) %s", f.VarName, strings.Join(args, ", "), f.Body.String())
}

type ForEachStmt struct {
	Label     string
	IndexName string // optional (`for i, x in xs`)
	ValueName string
	Iterable  Expr
	Body      *BlockStmt
	Pos       token.Pos
}

func (f *ForEachStmt) NodePos() token.Pos { return f.Pos }
func (f *ForEachStmt) stmtNode()          {}
func (f *ForEachStmt) String() string {
	return "for " + f.ValueName + " in " + f.Iterable.String() + " " + f.Body.String()
}

type PassStmt struct {
	Pos token.Pos
}

func (p *PassStmt) NodePos() token.Pos { return p.Pos }
func (p *PassStmt) stmtNode()          {}
func (p *PassStmt) String() string     { return "pass" }

type BreakStmt struct {
	Label string
	Pos   token.Pos
}

func (b *BreakStmt) NodePos() token.Pos { return b.Pos }
func (b *BreakStmt) stmtNode()          {}
func (b *BreakStmt) String() string     { return "break" }

type ContinueStmt struct {
	Label string
	Pos   token.Pos
}

func (c *ContinueStmt) NodePos() token.Pos { return c.Pos }
func (c *ContinueStmt) stmtNode()          {}
func (c *ContinueStmt) String() string     { return "continue" }

type AssertStmt struct {
	Cond    Expr
	Message Expr // optional
	Pos     token.Pos
}

func (a *AssertStmt) NodePos() token.Pos { return a.Pos }
func (a *AssertStmt) stmtNode()          {}
func (a *AssertStmt) String() string     { return "assert " + a.Cond.String() }

type NoErrorStmt struct {
	ErrorNames []string // e.g. ["DivideByZeroError"] or ["DivideByZeroError", "ThrowError"]
	Cond       Expr     // optional bool guard condition (`no DivideByZeroError, b != 0`)
	Message    Expr     // optional string message (`no DivideByZeroError, "msg"` or `no Err, cond, "msg"`)
	Pos        token.Pos
}

func (n *NoErrorStmt) NodePos() token.Pos { return n.Pos }
func (n *NoErrorStmt) stmtNode()          {}
func (n *NoErrorStmt) String() string     { return "no " + strings.Join(n.ErrorNames, ", ") }

type PipeLitExpr struct {
	Capacity   Expr   // optional `<4>`
	InitValues []Expr // optional `<10, 20>`
	Pos        token.Pos
}

func (p *PipeLitExpr) NodePos() token.Pos { return p.Pos }
func (p *PipeLitExpr) exprNode()          {}
func (p *PipeLitExpr) String() string     { return "<>" }

type WithDestructureKind int

const (
	WithDestrSingle WithDestructureKind = iota // `as f` or no `as`
	WithDestrTuple                             // `as f1, f2` or `as (f1, f2)`
	WithDestrList                              // `as [h, ...rest]`
	WithDestrObject                            // `as { _, f }` or `as { name, fd }` or `as { k: local }`
)

type WithItem struct {
	Expr              Expr
	Name              string // non-empty for single binding (`as f`)
	DestructureKind   WithDestructureKind
	Names             []string           // for WithDestrTuple and WithDestrList
	RestName          string             // for WithDestrList (`...rest`)
	DestructureFields []DestructureField // for WithDestrObject (`{ a, b: c }` or `{ _, f }`)
	Pos               token.Pos
}

type OutStmt struct {
	Body *BlockStmt // non-nil for `out { ... }`
	Expr Expr       // non-nil for `out expr`
	Pos  token.Pos
}

func (o *OutStmt) NodePos() token.Pos { return o.Pos }
func (o *OutStmt) stmtNode()          {}
func (o *OutStmt) String() string {
	if o.Body != nil {
		return "out " + o.Body.String()
	}
	return "out " + o.Expr.String()
}

type WithStmt struct {
	Items []WithItem
	Body  *BlockStmt
	Pos   token.Pos
}

func (w *WithStmt) NodePos() token.Pos { return w.Pos }
func (w *WithStmt) stmtNode()          {}
func (w *WithStmt) String() string     { return "with ... " + w.Body.String() }

type ThrowStmt struct {
	Value Expr
	Pos   token.Pos
}

func (t *ThrowStmt) NodePos() token.Pos { return t.Pos }
func (t *ThrowStmt) stmtNode()          {}
func (t *ThrowStmt) String() string     { return "throw " + t.Value.String() }

type TryStmt struct {
	Body      *BlockStmt
	CatchVar  string      // non-empty for `catch e { ... }`
	CatchBody *BlockStmt  // non-nil for `catch e { ... }`
	CatchArms []*MatchArm // non-empty for `catch { 404 => ...; "timeout" => ...; e => ... }`
	Finally   *BlockStmt  // optional `finally { ... }`
	Pos       token.Pos
}

func (t *TryStmt) NodePos() token.Pos { return t.Pos }
func (t *TryStmt) stmtNode()          {}
func (t *TryStmt) String() string     { return "try " + t.Body.String() }

type FStringFilter struct {
	Name string
	Args []string
}

type FStringPart struct {
	IsExpr     bool
	Literal    string
	Expr       Expr
	FormatSpec string          // optional e.g. ".2f", "x", "05d"
	Filters    []FStringFilter // optional template filters e.g. {name|trim|upper}, {v|default("N/A")}
}

type FStringExpr struct {
	Parts []FStringPart
	Pos   token.Pos
}

func (f *FStringExpr) NodePos() token.Pos { return f.Pos }
func (f *FStringExpr) exprNode()          {}
func (f *FStringExpr) String() string     { return "f\"...\"" }

type RangeExpr struct {
	Start Expr
	End   Expr
	Pos   token.Pos
}

func (r *RangeExpr) NodePos() token.Pos { return r.Pos }
func (r *RangeExpr) exprNode()          {}
func (r *RangeExpr) String() string     { return r.Start.String() + ".." + r.End.String() }

type MatchArm struct {
	Patterns   []Expr   // empty when IsWildcard is true (including binding pattern `x if ...`)
	BindName   string   // non-empty when binding subject to a local variable (e.g. `n if n > 10` or `x: int => ...`)
	BindType   *TypeRef // non-nil for union type-narrowing arms (`x: int => ...`)
	Guard      Expr     // optional `if <bool-expr>` guard
	IsWildcard bool
	Body       Stmt
	Pos        token.Pos
}

type MatchStmt struct {
	Subject Expr
	Arms    []*MatchArm
	Pos     token.Pos
}

func (m *MatchStmt) NodePos() token.Pos { return m.Pos }
func (m *MatchStmt) stmtNode()          {}
func (m *MatchStmt) String() string     { return "match " + m.Subject.String() + " { ... }" }

// Expressions

type NilLit struct {
	Pos token.Pos
}

func (n *NilLit) NodePos() token.Pos { return n.Pos }
func (n *NilLit) exprNode()          {}
func (n *NilLit) String() string     { return "nil" }

type BoolLit struct {
	Value bool
	Pos   token.Pos
}

func (b *BoolLit) NodePos() token.Pos { return b.Pos }
func (b *BoolLit) exprNode()          {}
func (b *BoolLit) String() string     { return strconv.FormatBool(b.Value) }

type IntLit struct {
	Value int64
	Pos   token.Pos
}

func (i *IntLit) NodePos() token.Pos { return i.Pos }
func (i *IntLit) exprNode()          {}
func (i *IntLit) String() string     { return strconv.FormatInt(i.Value, 10) }

type FloatLit struct {
	Value float64
	Raw   string
	Pos   token.Pos
}

func (f *FloatLit) NodePos() token.Pos { return f.Pos }
func (f *FloatLit) exprNode()          {}
func (f *FloatLit) String() string     { return f.Raw }

type ByteLit struct {
	Value byte
	Pos   token.Pos
}

func (b *ByteLit) NodePos() token.Pos { return b.Pos }
func (b *ByteLit) exprNode()          {}
func (b *ByteLit) String() string     { return fmt.Sprintf("%q", b.Value) }

type StringLit struct {
	Value string
	Pos   token.Pos
}

func (s *StringLit) NodePos() token.Pos { return s.Pos }
func (s *StringLit) exprNode()          {}
func (s *StringLit) String() string     { return strconv.Quote(s.Value) }

type ListLit struct {
	Elements []Expr
	Pos      token.Pos
}

func (l *ListLit) NodePos() token.Pos { return l.Pos }
func (l *ListLit) exprNode()          {}
func (l *ListLit) String() string {
	var parts []string
	for _, e := range l.Elements {
		parts = append(parts, e.String())
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type MapEntry struct {
	Key      Expr
	Value    Expr
	IsSpread bool // true for `...other_map` inside map literal
}

type MapLit struct {
	Entries []MapEntry
	Pos     token.Pos
}

func (m *MapLit) NodePos() token.Pos { return m.Pos }
func (m *MapLit) exprNode()          {}
func (m *MapLit) String() string     { return "{...}" }

type LambdaExpr struct {
	Params     []*Param   // explicit params (empty when ImplicitIt is true)
	ImplicitIt bool       // Kotlin-style `{ it * 2 }`
	BodyExpr   Expr       // single expression body
	BodyBlock  *BlockStmt // optional multi-statement body
	Pos        token.Pos
}

func (l *LambdaExpr) NodePos() token.Pos { return l.Pos }
func (l *LambdaExpr) exprNode()          {}
func (l *LambdaExpr) String() string     { return "<lambda>" }

type IdentExpr struct {
	Name string
	Pos  token.Pos
}

func (i *IdentExpr) NodePos() token.Pos { return i.Pos }
func (i *IdentExpr) exprNode()          {}
func (i *IdentExpr) String() string     { return i.Name }

type ThisExpr struct {
	Pos token.Pos
}

func (t *ThisExpr) NodePos() token.Pos { return t.Pos }
func (t *ThisExpr) exprNode()          {}
func (t *ThisExpr) String() string     { return "this" }

type SuperExpr struct {
	Pos token.Pos
}

func (s *SuperExpr) NodePos() token.Pos { return s.Pos }
func (s *SuperExpr) exprNode()          {}
func (s *SuperExpr) String() string     { return "super" }

type SpreadExpr struct {
	Expr Expr
	Pos  token.Pos
}

func (s *SpreadExpr) NodePos() token.Pos { return s.Pos }
func (s *SpreadExpr) exprNode()          {}
func (s *SpreadExpr) String() string     { return "..." + s.Expr.String() }

type UpExpr struct {
	Target Expr // CallExpr (spawn concurrent task) or handle Expr (promote lifetime up)
	Pos    token.Pos
}

func (u *UpExpr) NodePos() token.Pos { return u.Pos }
func (u *UpExpr) exprNode()          {}
func (u *UpExpr) String() string     { return "up " + u.Target.String() }

type DownExpr struct {
	Target Expr // upflow handle, side handle, or yield value inside side func
	Pos    token.Pos
}

func (d *DownExpr) NodePos() token.Pos { return d.Pos }
func (d *DownExpr) exprNode()          {}
func (d *DownExpr) String() string     { return "down " + d.Target.String() }

type SideExpr struct {
	Call *CallExpr // `side gen(args...)` -> creates a user-space stackful side routine
	Pos  token.Pos
}

func (c *SideExpr) NodePos() token.Pos { return c.Pos }
func (c *SideExpr) exprNode()          {}
func (c *SideExpr) String() string     { return "side " + c.Call.String() }

type UnaryExpr struct {
	Op      token.TokenType
	Operand Expr
	Pos     token.Pos
}

func (u *UnaryExpr) NodePos() token.Pos { return u.Pos }
func (u *UnaryExpr) exprNode()          {}
func (u *UnaryExpr) String() string     { return fmt.Sprintf("(%s%s)", u.Op, u.Operand.String()) }

type BinaryExpr struct {
	Left  Expr
	Op    token.TokenType
	Right Expr
	Pos   token.Pos
}

func (b *BinaryExpr) NodePos() token.Pos { return b.Pos }
func (b *BinaryExpr) exprNode()          {}
func (b *BinaryExpr) String() string {
	return fmt.Sprintf("(%s %s %s)", b.Left.String(), b.Op, b.Right.String())
}

type CallExpr struct {
	Callee   Expr
	TypeArgs []*TypeRef // optional explicit generic type args, e.g. max_of<int>(3, 9)
	Args     []Expr
	Pos      token.Pos
}

func (c *CallExpr) NodePos() token.Pos { return c.Pos }
func (c *CallExpr) exprNode()          {}
func (c *CallExpr) String() string {
	var args []string
	for _, a := range c.Args {
		args = append(args, a.String())
	}
	return fmt.Sprintf("%s(%s)", c.Callee.String(), strings.Join(args, ", "))
}

type FieldAccessExpr struct {
	Object Expr
	Field  string
	Pos    token.Pos
}

func (f *FieldAccessExpr) NodePos() token.Pos { return f.Pos }
func (f *FieldAccessExpr) exprNode()          {}
func (f *FieldAccessExpr) String() string     { return f.Object.String() + "." + f.Field }

type QueryExpr struct {
	VarName   string
	Source    Expr
	Wheres    []Expr
	OrderBy   Expr // optional `orderby key [asc|desc]`
	OrderDesc bool
	Skip      Expr // optional `skip n`
	Take      Expr // optional `take n`
	Select    Expr
	Pos       token.Pos
}

func (q *QueryExpr) NodePos() token.Pos { return q.Pos }
func (q *QueryExpr) exprNode()          {}
func (q *QueryExpr) String() string     { return "from " + q.VarName + " in " + q.Source.String() + " select " + q.Select.String() }

type IsExpr struct {
	Expr Expr
	Type *TypeRef
	Pos  token.Pos
}

func (i *IsExpr) NodePos() token.Pos { return i.Pos }
func (i *IsExpr) exprNode()          {}
func (i *IsExpr) String() string     { return "(" + i.Expr.String() + " is " + i.Type.String() + ")" }

type IndexExpr struct {
	Object Expr
	Index  Expr
	Pos    token.Pos
}

func (i *IndexExpr) NodePos() token.Pos { return i.Pos }
func (i *IndexExpr) exprNode()          {}
func (i *IndexExpr) String() string     { return fmt.Sprintf("%s[%s]", i.Object.String(), i.Index.String()) }
