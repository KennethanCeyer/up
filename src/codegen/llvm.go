package codegen

import (
	"fmt"
	"math"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/optimizer"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

type localVar struct {
	allocaReg  string
	typ        *types.Type
	scopeIDReg string
	isAtomic   bool
	isWatch    bool
	isParam    bool
}

type varScope struct {
	vars   map[string]*localVar
	parent *varScope
}

func newVarScope(parent *varScope) *varScope {
	return &varScope{vars: make(map[string]*localVar), parent: parent}
}

func (s *varScope) lookup(name string) (*localVar, bool) {
	for cur := s; cur != nil; cur = cur.parent {
		if v, ok := cur.vars[name]; ok {
			return v, true
		}
	}
	return nil, false
}

type loopCtx struct {
	label         string
	continueLabel string
	breakLabel    string
	iterScopeReg  string
}

type withResource struct {
	info   types.WithItemInfo
	valReg string
}

type withCleanupFrame struct {
	scopeReg  string
	loopDepth int
	resources []withResource
}

type taskThunkSpec struct {
	fn        *types.CheckedFunc
	structTyp string
	thunkName string
}

type sideThunkSpec struct {
	fn        *types.CheckedFunc
	argStruct string
	entryName string
}

type covPoint struct {
	file string
	line int
}

type LLVMGenerator struct {
	prog       *ast.Program
	res        *types.CheckResult
	opt        *optimizer.OptInfo
	globals    strings.Builder
	funcs      strings.Builder
	taskDefs   strings.Builder
	taskThunks map[string]*taskThunkSpec
	sideThunks map[string]*sideThunkSpec
	typeMetas  map[string]string
	strPool     map[string]string
	strCount    int
	lambdaCount int
	tmpCount        int
	lblCount        int
	hasSides        bool
	hasSimdLoopMeta bool
	fnScopeCache    map[*types.CheckedFunc]bool
	fnScopeVisiting map[*types.CheckedFunc]bool

	// Lightweight line coverage instrumentation
	covEnabled   bool
	covFile      string
	covMaxLine   int
	covKeyToIdx  map[covPoint]int
	covPoints    []covPoint

	// Per-function state
	curFunc      *types.CheckedFunc
	entryBuf     strings.Builder
	bodyBuf      strings.Builder
	curBlock     string
	terminated   bool
	fnScopeReg   string
	curScopeID   string
	funcScopeID  string
	hasFrame     bool
	vscope       *varScope
	thisReg      string
	loops         []loopCtx
	withFrames    []withCleanupFrame
	curBlockStmts []ast.Stmt
	curStmtIdx    int
	outFrames    []outBlockFrame
	paramAllocas []string
	tcoLoopLabel string
}

func GenerateLLVM(prog *ast.Program, res *types.CheckResult, opt *optimizer.OptInfo) (string, error) {
	return GenerateLLVMWithCoverage(prog, res, opt, "", 0)
}

func GenerateLLVMWithCoverage(prog *ast.Program, res *types.CheckResult, opt *optimizer.OptInfo, covFile string, covMaxLine int) (string, error) {
	if opt == nil {
		opt = optimizer.Optimize(prog, res)
	}
	hasSides := false
	for _, cf := range res.FuncOrder {
		if cf.IsSide {
			hasSides = true
			break
		}
	}
	g := &LLVMGenerator{
		covEnabled:  covFile != "",
		covFile:     covFile,
		covMaxLine:  covMaxLine,
		covKeyToIdx: make(map[covPoint]int),
		prog:       prog,
		res:        res,
		opt:        opt,
		strPool:    make(map[string]string),
		taskThunks: make(map[string]*taskThunkSpec),
		sideThunks: make(map[string]*sideThunkSpec),
		typeMetas:  make(map[string]string),
		hasSides:   hasSides,
	}
	return g.generate()
}

func (g *LLVMGenerator) nextTmp() string {
	g.tmpCount++
	return fmt.Sprintf("%%t%d", g.tmpCount)
}

func (g *LLVMGenerator) nextLabel(prefix string) string {
	g.lblCount++
	return fmt.Sprintf("%s_%d", prefix, g.lblCount)
}

func (g *LLVMGenerator) emitEntry(format string, args ...any) {
	fmt.Fprintf(&g.entryBuf, "  "+format+"\n", args...)
}

func (g *LLVMGenerator) emit(format string, args ...any) {
	if g.terminated {
		return
	}
	fmt.Fprintf(&g.bodyBuf, "  "+format+"\n", args...)
}

func (g *LLVMGenerator) emitLabel(label string) {
	fmt.Fprintf(&g.bodyBuf, "%s:\n", label)
	g.curBlock = label
	g.terminated = false
}

func (g *LLVMGenerator) emitBr(label string) {
	if g.terminated {
		return
	}
	fmt.Fprintf(&g.bodyBuf, "  br label %%%s\n", label)
	g.terminated = true
}

func (g *LLVMGenerator) emitCondBr(condReg, thenLbl, elseLbl string) {
	if g.terminated {
		return
	}
	fmt.Fprintf(&g.bodyBuf, "  br i1 %s, label %%%s, label %%%s\n", condReg, thenLbl, elseLbl)
	g.terminated = true
}

func (g *LLVMGenerator) internString(val string) string {
	if name, ok := g.strPool[val]; ok {
		return name
	}
	g.strCount++
	name := fmt.Sprintf("@.str.%d", g.strCount)
	g.strPool[val] = name
	encoded, n := encodeLLVMString(val)
	fmt.Fprintf(&g.globals, "%s = private unnamed_addr constant [%d x i8] c\"%s\", align 1\n", name, n, encoded)
	return name
}

func encodeLLVMString(s string) (string, int) {
	var sb strings.Builder
	for i := 0; i < len(s); i++ {
		b := s[i]
		if b >= 32 && b <= 126 && b != '"' && b != '\\' {
			sb.WriteByte(b)
		} else {
			fmt.Fprintf(&sb, "\\%02X", b)
		}
	}
	sb.WriteString("\\00")
	return sb.String(), len(s) + 1
}

func llvmType(t *types.Type) string {
	if t == nil {
		return "void"
	}
	t = t.UnwrapFreeze()
	if t.IsSimdValue() {
		return "<4 x double>"
	}
	if t.IsSyncSharedHandle() || t.IsMetaPtr() {
		return "ptr"
	}
	switch t.Kind {
	case types.KindNil:
		return "void"
	case types.KindBool:
		return "i1"
	case types.KindInt:
		return fmt.Sprintf("i%d", t.IntBits())
	case types.KindFloat:
		if t.IsFloat32() {
			return "float"
		}
		return "double"
	case types.KindByte:
		return "i8"
	case types.KindString, types.KindFlow, types.KindFunc:
		return "ptr"
	case types.KindOptional:
		if t.Elem != nil && t.Elem.Kind == types.KindString {
			return "ptr"
		}
		return "i64"
	case types.KindClass, types.KindInterface, types.KindList, types.KindSet, types.KindMap, types.KindSide, types.KindWeak:
		return "i64"
	case types.KindUnion:
		return "{ i32, i64 }"
	case types.KindTuple:
		elems := make([]string, len(t.Params))
		for i, e := range t.Params {
			elems[i] = llvmType(e)
		}
		return "{ " + strings.Join(elems, ", ") + " }"
	default:
		return "i64"
	}
}

func llvmStorageType(t *types.Type) string {
	if t != nil && t.Kind == types.KindBool {
		return "i8"
	}
	return llvmType(t)
}

func llvmElemSize(t *types.Type) int64 {
	if t == nil {
		return 8
	}
	t = t.UnwrapFreeze()
	if t.IsSimdValue() {
		return 32
	}
	switch t.Kind {
	case types.KindBool, types.KindByte:
		return 1
	case types.KindInt:
		bits := t.IntBits()
		if bits <= 8 {
			return 1
		}
		if bits <= 16 {
			return 2
		}
		if bits <= 32 {
			return 4
		}
		return 8
	case types.KindFloat:
		if t.IsFloat32() {
			return 4
		}
		return 8
	case types.KindUnion:
		return 16
	default:
		return 8
	}
}

func llvmElemKind(t *types.Type) int {
	if t == nil {
		return 0
	}
	t = t.UnwrapFreeze()
	if t.IsHeapHandle() {
		return 1
	}
	if t.Kind == types.KindString {
		return 2
	}
	return 0
}

func llvmZeroValue(t *types.Type) string {
	if t == nil {
		return "0"
	}
	t = t.UnwrapFreeze()
	if t.IsSimdValue() {
		return "zeroinitializer"
	}
	if t.IsSyncSharedHandle() || t.IsMetaPtr() {
		return "null"
	}
	switch t.Kind {
	case types.KindBool:
		return "false"
	case types.KindInt, types.KindByte, types.KindClass, types.KindInterface, types.KindList, types.KindMap, types.KindSide, types.KindOptional:
		return "0"
	case types.KindFloat:
		return "0.0"
	case types.KindString, types.KindFlow, types.KindFunc:
		return "null"
	case types.KindTuple, types.KindUnion:
		return "zeroinitializer"
	default:
		return "0"
	}
}

func isStrFreshExpr(e ast.Expr) bool {
	switch x := e.(type) {
	case *ast.StringLit:
		return true
	case *ast.BinaryExpr:
		return x.Op == token.ADD || x.Op == token.MUL
	case *ast.CallExpr:
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			switch id.Name {
			case "str", "format", "input", "read_line":
				return true
			}
		}
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			switch fa.Field {
			case "to_str", "toStr", "str", "trim", "to_upper", "to_lower", "replace", "slice", "join", "read_all", "readAll", "sha256", "read_line", "readLine":
				return true
			}
		}
	}
	return false
}

func exprRootIdent(e ast.Expr) string {
	for e != nil {
		switch x := e.(type) {
		case *ast.IdentExpr:
			return x.Name
		case *ast.IndexExpr:
			e = x.Object
		case *ast.FieldAccessExpr:
			e = x.Object
		default:
			return ""
		}
	}
	return ""
}

func isPrimType(t *types.Type) bool {
	if t == nil {
		return false
	}
	return t.Kind == types.KindInt || t.Kind == types.KindFloat || t.Kind == types.KindBool || t.Kind == types.KindByte
}

func containerHasPrimElemType(t *types.Type) bool {
	if t == nil {
		return false
	}
	if el := t.BaseListElem(); el != nil {
		return isPrimType(el)
	}
	if t.Kind == types.KindMap && len(t.Params) >= 2 {
		return isPrimType(t.Params[1])
	}
	return false
}

func stmtMentionsIdent(st ast.Stmt, name string) bool {
	if st == nil {
		return false
	}
	switch s := st.(type) {
	case *ast.BlockStmt:
		for _, sub := range s.Stmts {
			if stmtMentionsIdent(sub, name) {
				return true
			}
		}
	case *ast.VarDeclStmt:
		return s.Name == name || exprMentionsIdent(s.Value, name)
	case *ast.AssignStmt:
		return exprMentionsIdent(s.Target, name) || exprMentionsIdent(s.Value, name)
	case *ast.ExprStmt:
		return exprMentionsIdent(s.Expr, name)
	case *ast.AssertStmt:
		return exprMentionsIdent(s.Cond, name) || exprMentionsIdent(s.Message, name)
	case *ast.ReturnStmt:
		return exprMentionsIdent(s.Value, name)
	case *ast.IfStmt:
		return exprMentionsIdent(s.Cond, name) || stmtMentionsIdent(s.Then, name) || stmtMentionsIdent(s.Else, name)
	case *ast.WhileStmt:
		return exprMentionsIdent(s.Cond, name) || stmtMentionsIdent(s.Body, name)
	case *ast.ForRangeStmt:
		return exprMentionsIdent(s.Start, name) || exprMentionsIdent(s.End, name) || exprMentionsIdent(s.Step, name) || stmtMentionsIdent(s.Body, name)
	case *ast.ForEachStmt:
		return exprMentionsIdent(s.Iterable, name) || stmtMentionsIdent(s.Body, name)
	case *ast.OutStmt:
		return stmtMentionsIdent(s.Body, name) || exprMentionsIdent(s.Expr, name)
	default:
		return true
	}
	return false
}

func exprMentionsIdent(e ast.Expr, name string) bool {
	if e == nil {
		return false
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		return x.Name == name
	case *ast.FieldAccessExpr:
		return exprMentionsIdent(x.Object, name)
	case *ast.IndexExpr:
		return exprMentionsIdent(x.Object, name) || exprMentionsIdent(x.Index, name)
	case *ast.UnaryExpr:
		return exprMentionsIdent(x.Operand, name)
	case *ast.BinaryExpr:
		return exprMentionsIdent(x.Left, name) || exprMentionsIdent(x.Right, name)
	case *ast.CallExpr:
		if exprMentionsIdent(x.Callee, name) {
			return true
		}
		for _, a := range x.Args {
			if exprMentionsIdent(a, name) {
				return true
			}
		}
	case *ast.ListLit:
		for _, el := range x.Elements {
			if exprMentionsIdent(el, name) {
				return true
			}
		}
	case *ast.FStringExpr:
		for _, p := range x.Parts {
			if p.IsExpr && exprMentionsIdent(p.Expr, name) {
				return true
			}
		}
	case *ast.TupleExpr:
		for _, el := range x.Elements {
			if exprMentionsIdent(el, name) {
				return true
			}
		}
	case *ast.MapLit:
		for _, ent := range x.Entries {
			if exprMentionsIdent(ent.Key, name) || exprMentionsIdent(ent.Value, name) {
				return true
			}
		}
	case *ast.IntLit, *ast.FloatLit, *ast.StringLit, *ast.BoolLit, *ast.NilLit, *ast.ByteLit, *ast.ThisExpr:
		return false
	default:
		return true
	}
	return false
}

func (g *LLVMGenerator) exprSafeForBorrow(e ast.Expr, vname, ownerRoot string, directOk bool) bool {
	if e == nil {
		return true
	}
	switch x := e.(type) {
	case *ast.IntLit, *ast.FloatLit, *ast.StringLit, *ast.BoolLit, *ast.NilLit:
		return true
	case *ast.IdentExpr:
		if x.Name == vname {
			return directOk
		}
		return true
	case *ast.FieldAccessExpr:
		return g.exprSafeForBorrow(x.Object, vname, ownerRoot, true)
	case *ast.IndexExpr:
		return g.exprSafeForBorrow(x.Object, vname, ownerRoot, true) && g.exprSafeForBorrow(x.Index, vname, ownerRoot, true)
	case *ast.UnaryExpr:
		return g.exprSafeForBorrow(x.Operand, vname, ownerRoot, true)
	case *ast.BinaryExpr:
		return g.exprSafeForBorrow(x.Left, vname, ownerRoot, true) && g.exprSafeForBorrow(x.Right, vname, ownerRoot, true)
	case *ast.FStringExpr:
		for _, p := range x.Parts {
			if p.IsExpr && !g.exprSafeForBorrow(p.Expr, vname, ownerRoot, true) {
				return false
			}
		}
		return true
	case *ast.CallExpr:
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			switch id.Name {
			case "print", "len", "str", "int", "float", "bool", "is_alive", "isAlive", "mem_live", "memLive", "mem_str_live", "memStrLive", "mem_freed", "memFreed", "assert_eq", "assertEq", "assert_ne", "assertNe", "abs", "min", "max", "sqrt":
				for _, a := range x.Args {
					if !g.exprSafeForBorrow(a, vname, ownerRoot, true) {
						return false
					}
				}
				return true
			}
			// User function call: safe if every argument mentioning vname or ownerRoot is a primitive scalar (e.g. subtotal(x.price, x.qty))
			for _, a := range x.Args {
				usesV := exprMentionsIdent(a, vname)
				usesO := ownerRoot != "" && exprMentionsIdent(a, ownerRoot)
				if usesV || usesO {
					if !isPrimType(g.exprType(a)) {
						return false
					}
					if usesV && !g.exprSafeForBorrow(a, vname, ownerRoot, true) {
						return false
					}
				}
			}
			return true
		}
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			switch fa.Field {
			case "is_alive", "isAlive", "len", "has", "read_n", "readN", "to_str", "toStr", "to_int", "toInt", "to_float", "toFloat", "starts_with", "startsWith", "ends_with", "endsWith", "contains", "byte_at", "byteAt", "trim":
				if !g.exprSafeForBorrow(fa.Object, vname, ownerRoot, true) {
					return false
				}
				for _, a := range x.Args {
					if !g.exprSafeForBorrow(a, vname, ownerRoot, true) {
						return false
					}
				}
				return true
			}
			return false
		}
		return false
	default:
		return false
	}
}

func (g *LLVMGenerator) stmtSafeForBorrow(st ast.Stmt, vname, ownerRoot string, ownerTy *types.Type) bool {
	if st == nil {
		return true
	}
	switch s := st.(type) {
	case *ast.BlockStmt:
		for _, sub := range s.Stmts {
			if !g.stmtSafeForBorrow(sub, vname, ownerRoot, ownerTy) {
				return false
			}
		}
		return true
	case *ast.ExprStmt:
		return g.exprSafeForBorrow(s.Expr, vname, ownerRoot, true)
	case *ast.AssertStmt:
		return g.exprSafeForBorrow(s.Cond, vname, ownerRoot, true) && g.exprSafeForBorrow(s.Message, vname, ownerRoot, true)
	case *ast.IfStmt:
		return g.exprSafeForBorrow(s.Cond, vname, ownerRoot, true) && g.stmtSafeForBorrow(s.Then, vname, ownerRoot, ownerTy) && g.stmtSafeForBorrow(s.Else, vname, ownerRoot, ownerTy)
	case *ast.WhileStmt:
		return g.exprSafeForBorrow(s.Cond, vname, ownerRoot, true) && g.stmtSafeForBorrow(s.Body, vname, ownerRoot, ownerTy)
	case *ast.ForRangeStmt:
		if s.VarName == vname || s.VarName == ownerRoot {
			return false
		}
		return g.exprSafeForBorrow(s.Start, vname, ownerRoot, true) && g.exprSafeForBorrow(s.End, vname, ownerRoot, true) && g.exprSafeForBorrow(s.Step, vname, ownerRoot, true) && g.stmtSafeForBorrow(s.Body, vname, ownerRoot, ownerTy)
	case *ast.ForEachStmt:
		if s.ValueName == vname || s.ValueName == ownerRoot || s.IndexName == vname || s.IndexName == ownerRoot {
			return false
		}
		return g.exprSafeForBorrow(s.Iterable, vname, ownerRoot, true) && g.stmtSafeForBorrow(s.Body, vname, ownerRoot, ownerTy)
	case *ast.VarDeclStmt:
		if s.Name == vname || s.Name == ownerRoot {
			return false
		}
		vt := g.exprType(s.Value)
		if !isPrimType(vt) {
			return false
		}
		return g.exprSafeForBorrow(s.Value, vname, ownerRoot, false)
	case *ast.AssignStmt:
		switch tgt := s.Target.(type) {
		case *ast.IdentExpr:
			if tgt.Name == vname || tgt.Name == ownerRoot {
				return false
			}
			lv, ok := g.vscope.lookup(tgt.Name)
			if !ok || lv == nil || !isPrimType(lv.typ) {
				return false
			}
			return g.exprSafeForBorrow(s.Value, vname, ownerRoot, false)
		case *ast.IndexExpr:
			tRoot := exprRootIdent(tgt.Object)
			if tRoot == "" || tRoot == ownerRoot || tRoot == vname {
				return false
			}
			lv, ok := g.vscope.lookup(tRoot)
			if !ok || lv == nil || lv.typ.String() == ownerTy.String() || !containerHasPrimElemType(lv.typ) {
				return false
			}
			return g.exprSafeForBorrow(tgt.Index, vname, ownerRoot, false) && g.exprSafeForBorrow(s.Value, vname, ownerRoot, false)
		case *ast.FieldAccessExpr:
			tRoot := exprRootIdent(tgt.Object)
			if tRoot == "" || tRoot == ownerRoot || tRoot == vname {
				return false
			}
			lv, ok := g.vscope.lookup(tRoot)
			if !ok || lv == nil || lv.typ.String() == ownerTy.String() {
				return false
			}
			ft := g.exprType(tgt)
			if !isPrimType(ft) {
				return false
			}
			return g.exprSafeForBorrow(s.Value, vname, ownerRoot, false)
		}
		return false
	default:
		return false
	}
}

func (g *LLVMGenerator) isReadOnlyLocalBorrow(vname string, rhs ast.Expr) bool {
	if g.curBlockStmts == nil || g.curStmtIdx < 0 || g.curStmtIdx >= len(g.curBlockStmts) {
		return false
	}
	var base ast.Expr
	switch r := rhs.(type) {
	case *ast.IndexExpr:
		base = r.Object
	case *ast.FieldAccessExpr:
		base = r.Object
	default:
		return false
	}
	ownerRoot := exprRootIdent(base)
	if ownerRoot == "" {
		return false
	}
	ownerVar, ok := g.vscope.lookup(ownerRoot)
	if !ok || ownerVar == nil {
		return false
	}
	if len(g.outFrames) > 0 {
		return false
	}
	lastUse := -1
	for j := g.curStmtIdx + 1; j < len(g.curBlockStmts); j++ {
		if stmtMentionsIdent(g.curBlockStmts[j], vname) {
			lastUse = j
		}
	}
	if lastUse < 0 {
		return true
	}
	for k := g.curStmtIdx + 1; k <= lastUse; k++ {
		if !g.stmtSafeForBorrow(g.curBlockStmts[k], vname, ownerRoot, ownerVar.typ) {
			return false
		}
	}
	return true
}

func (g *LLVMGenerator) exprMayMutateOrEscapeForUnique(e ast.Expr) bool {
	if e == nil {
		return false
	}
	switch x := e.(type) {
	case *ast.IntLit, *ast.FloatLit, *ast.StringLit, *ast.BoolLit, *ast.NilLit, *ast.IdentExpr, *ast.ThisExpr:
		return false
	case *ast.UnaryExpr:
		return g.exprMayMutateOrEscapeForUnique(x.Operand)
	case *ast.BinaryExpr:
		return g.exprMayMutateOrEscapeForUnique(x.Left) || g.exprMayMutateOrEscapeForUnique(x.Right)
	case *ast.FieldAccessExpr:
		return g.exprMayMutateOrEscapeForUnique(x.Object)
	case *ast.IndexExpr:
		return g.exprMayMutateOrEscapeForUnique(x.Object) || g.exprMayMutateOrEscapeForUnique(x.Index)
	case *ast.CallExpr:
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			switch id.Name {
			case "weak", "len", "str", "int", "float", "bool", "isAlive", "is_alive", "memLive", "mem_live", "memStrLive", "mem_str_live", "abs", "min", "max":
				for _, a := range x.Args {
					if g.exprMayMutateOrEscapeForUnique(a) {
						return true
					}
				}
				return false
			}
		}
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			switch fa.Field {
			case "isAlive", "is_alive", "len", "cap", "isEmpty", "is_empty", "has", "isSome", "is_some", "isNil", "is_nil":
				if g.exprMayMutateOrEscapeForUnique(fa.Object) {
					return true
				}
				for _, a := range x.Args {
					if g.exprMayMutateOrEscapeForUnique(a) {
						return true
					}
				}
				return false
			}
		}
		return true
	default:
		return true
	}
}

func (g *LLVMGenerator) stmtSafeForUniqueLocal(st ast.Stmt, vname string) bool {
	if st == nil {
		return true
	}
	if !stmtMentionsIdent(st, vname) {
		switch s := st.(type) {
		case *ast.PassStmt:
			return true
		case *ast.AssertStmt:
			return !g.exprMayMutateOrEscapeForUnique(s.Cond)
		case *ast.VarDeclStmt:
			return isPrimType(g.exprType(s.Value)) && !g.exprMayMutateOrEscapeForUnique(s.Value)
		case *ast.AssignStmt:
			if id, ok := s.Target.(*ast.IdentExpr); ok && id.Name != vname {
				return isPrimType(g.exprType(s.Value)) && !g.exprMayMutateOrEscapeForUnique(s.Value)
			}
			return false
		default:
			return false
		}
	}
	// Statement mentions vname: allow ONLY direct field/index initialization on vname itself
	// (e.g. `b.observer = weak(a)` after `a.mate = b`) where RHS does not alias/escape vname.
	if as, ok := st.(*ast.AssignStmt); ok {
		switch tgt := as.Target.(type) {
		case *ast.FieldAccessExpr:
			if id, ok := tgt.Object.(*ast.IdentExpr); ok && id.Name == vname {
				vt := g.exprType(as.Value)
				if vt != nil && vt.IsHeapHandle() && isAliasExpr(as.Value) {
					return false
				}
				return !exprMentionsIdent(as.Value, vname) && !g.exprMayMutateOrEscapeForUnique(as.Value)
			}
		case *ast.IndexExpr:
			if id, ok := tgt.Object.(*ast.IdentExpr); ok && id.Name == vname {
				return !exprMentionsIdent(tgt.Index, vname) && !exprMentionsIdent(as.Value, vname) &&
					!g.exprMayMutateOrEscapeForUnique(tgt.Index) && !g.exprMayMutateOrEscapeForUnique(as.Value)
			}
		}
	}
	return false
}

func (g *LLVMGenerator) canMoveLocal(rhs ast.Expr, target ast.Expr) bool {
	id, ok := rhs.(*ast.IdentExpr)
	if !ok {
		return false
	}
	if g.curBlockStmts == nil || g.curStmtIdx < 0 || g.curStmtIdx >= len(g.curBlockStmts) {
		return false
	}
	if len(g.outFrames) > 0 {
		return false
	}
	if target != nil && exprMentionsIdent(target, id.Name) {
		return false
	}
	if g.vscope == nil {
		return false
	}
	// Only move variables declared in the CURRENT lexical varScope frame so stores
	// inside nested `if`/`while`/`for` blocks never move an outer variable still used
	// after the inner block exits.
	lv, found := g.vscope.vars[id.Name]
	if !found || lv == nil || lv.isParam || g.curScopeID == "" || lv.scopeIDReg == "" || lv.scopeIDReg != g.curScopeID {
		return false
	}
	lastUse := -1
	for j := g.curStmtIdx + 1; j < len(g.curBlockStmts); j++ {
		if stmtMentionsIdent(g.curBlockStmts[j], id.Name) {
			lastUse = j
		}
	}
	if lastUse < 0 {
		return true
	}
	// Mirror self-hosted localHandleCanStayUnique: for direct field/index stores
	// (e.g. `a.mate = b` followed by `b.observer = weak(a)`), preserve uniqueness
	// when every statement through the last mention of `b` only initializes fields
	// on `b` or performs pure scalar checks without escaping `b`.
	if target != nil {
		switch target.(type) {
		case *ast.FieldAccessExpr, *ast.IndexExpr:
			for k := g.curStmtIdx + 1; k <= lastUse; k++ {
				if !g.stmtSafeForUniqueLocal(g.curBlockStmts[k], id.Name) {
					return false
				}
			}
			return true
		}
	}
	return false
}

func isAliasExpr(e ast.Expr) bool {
	switch x := e.(type) {
	case *ast.IdentExpr, *ast.FieldAccessExpr, *ast.IndexExpr, *ast.ThisExpr:
		return true
	case *ast.CallExpr:
		if fa, ok := x.Callee.(*ast.FieldAccessExpr); ok {
			switch fa.Field {
			case "expect", "unwrap", "unwrapOr", "unwrap_or":
				return isAliasExpr(fa.Object)
			}
		}
		if id, ok := x.Callee.(*ast.IdentExpr); ok {
			switch id.Name {
			case "expect", "unwrap", "unwrapOr", "unwrap_or":
				if len(x.Args) >= 1 {
					return isAliasExpr(x.Args[0])
				}
			}
		}
		return false
	default:
		return false
	}
}

func (g *LLVMGenerator) exprType(e ast.Expr) *types.Type {
	if g.curFunc != nil {
		if t, ok := g.curFunc.ExprTypes[e]; ok {
			return t
		}
	}
	if t, ok := g.res.ExprTypes[e]; ok {
		return t
	}
	return types.TypeInvalid
}

func (g *LLVMGenerator) callTarget(call *ast.CallExpr) *types.CallTarget {
	if g.curFunc != nil {
		if t, ok := g.curFunc.CallInfo[call]; ok {
			return t
		}
	}
	return g.res.CallTargets[call]
}

func (g *LLVMGenerator) isVarDeclAssign(a *ast.AssignStmt) bool {
	if g.curFunc != nil {
		if v, ok := g.curFunc.VarDecls[a]; ok {
			return v
		}
	}
	return g.res.VarDecls[a]
}

func (g *LLVMGenerator) varType(node ast.Node) *types.Type {
	if g.curFunc != nil {
		if t, ok := g.curFunc.VarTypes[node]; ok {
			return t
		}
	}
	return g.res.VarTypes[node]
}

func (g *LLVMGenerator) ensureTaskThunk(fn *types.CheckedFunc) *taskThunkSpec {
	if spec, ok := g.taskThunks[fn.MangledName]; ok {
		return spec
	}
	structTyp := "%UpTask_" + fn.MangledName
	thunkName := "@up_thunk_" + fn.MangledName
	spec := &taskThunkSpec{
		fn:        fn,
		structTyp: structTyp,
		thunkName: thunkName,
	}
	g.taskThunks[fn.MangledName] = spec

	// Fixed layout: { %UpTaskBase, i64 ret_bits, param0, param1, ... }
	// Keeping ret_bits at index 1 guarantees `down task` works uniformly for any task<R>.
	fields := []string{"%UpTaskBase", "i64"}
	for _, p := range fn.Params {
		fields = append(fields, llvmStorageType(p.Type))
	}
	hasRet := fn.ReturnType != nil && fn.ReturnType.Kind != types.KindNil
	fmt.Fprintf(&g.taskDefs, "%s = type { %s }\n", structTyp, strings.Join(fields, ", "))

	// Build pthread entry thunk with structured _setjmp error trapping for fail("...")
	fmt.Fprintf(&g.taskDefs, "define internal ptr %s(ptr %%box) {\nentry:\n", thunkName)
	fmt.Fprintf(&g.taskDefs, "  %%rs = call i32 @up_scope_enter()\n")
	fmt.Fprintf(&g.taskDefs, "  %%jb = call ptr @up_flow_err_jmp_ptr()\n")
	fmt.Fprintf(&g.taskDefs, "  call void @up_flow_err_set_active(i8 1)\n")
	fmt.Fprintf(&g.taskDefs, "  %%jrc = call i32 @_setjmp(ptr %%jb)\n")
	fmt.Fprintf(&g.taskDefs, "  %%jfail = icmp ne i32 %%jrc, 0\n")
	fmt.Fprintf(&g.taskDefs, "  br i1 %%jfail, label %%on_err, label %%run\nrun:\n")
	var callArgs []string
	for i, p := range fn.Params {
		gep := fmt.Sprintf("%%ap_%d", i)
		val := fmt.Sprintf("%%av_%d", i)
		fmt.Fprintf(&g.taskDefs, "  %s = getelementptr %s, ptr %%box, i32 0, i32 %d\n", gep, structTyp, i+2)
		if p.Type.Kind == types.KindBool {
			b8 := fmt.Sprintf("%%ab_%d", i)
			fmt.Fprintf(&g.taskDefs, "  %s = load i8, ptr %s\n", b8, gep)
			fmt.Fprintf(&g.taskDefs, "  %s = trunc i8 %s to i1\n", val, b8)
		} else {
			fmt.Fprintf(&g.taskDefs, "  %s = load %s, ptr %s\n", val, llvmStorageType(p.Type), gep)
		}
		callArgs = append(callArgs, fmt.Sprintf("%s %s", llvmType(p.Type), val))
	}
	if hasRet {
		fmt.Fprintf(&g.taskDefs, "  %%rv = call %s @up_%s(%s)\n", llvmType(fn.ReturnType), fn.MangledName, strings.Join(callArgs, ", "))
		fmt.Fprintf(&g.taskDefs, "  %%rp = getelementptr %s, ptr %%box, i32 0, i32 1\n", structTyp)
		switch fn.ReturnType.Kind {
		case types.KindInt:
			fmt.Fprintf(&g.taskDefs, "  store i64 %%rv, ptr %%rp\n")
		case types.KindFloat:
			fmt.Fprintf(&g.taskDefs, "  %%rb = bitcast double %%rv to i64\n")
			fmt.Fprintf(&g.taskDefs, "  store i64 %%rb, ptr %%rp\n")
		case types.KindBool:
			fmt.Fprintf(&g.taskDefs, "  %%rb = zext i1 %%rv to i64\n")
			fmt.Fprintf(&g.taskDefs, "  store i64 %%rb, ptr %%rp\n")
		case types.KindByte:
			fmt.Fprintf(&g.taskDefs, "  %%rb = zext i8 %%rv to i64\n")
			fmt.Fprintf(&g.taskDefs, "  store i64 %%rb, ptr %%rp\n")
		case types.KindString:
			fmt.Fprintf(&g.taskDefs, "  %%rs_raw = call ptr @up_str_clone_raw(ptr %%rv)\n")
			fmt.Fprintf(&g.taskDefs, "  %%rb = ptrtoint ptr %%rs_raw to i64\n")
			fmt.Fprintf(&g.taskDefs, "  store i64 %%rb, ptr %%rp\n")
			fmt.Fprintf(&g.taskDefs, "  %%rkp = getelementptr %%UpTaskBase, ptr %%box, i32 0, i32 5\n")
			fmt.Fprintf(&g.taskDefs, "  store i8 1, ptr %%rkp\n")
		}
	} else {
		fmt.Fprintf(&g.taskDefs, "  call void @up_%s(%s)\n", fn.MangledName, strings.Join(callArgs, ", "))
	}
	fmt.Fprintf(&g.taskDefs, "  call void @up_flow_err_set_active(i8 0)\n")
	fmt.Fprintf(&g.taskDefs, "  br label %%cleanup\non_err:\n")
	fmt.Fprintf(&g.taskDefs, "  %%emsg = call ptr @up_flow_err_take_msg()\n")
	fmt.Fprintf(&g.taskDefs, "  call void @up_flow_set_err(ptr %%box, ptr %%emsg)\n")
	fmt.Fprintf(&g.taskDefs, "  br label %%cleanup\ncleanup:\n")
	for i, p := range fn.Params {
		if p.Type.Kind == types.KindString {
			fmt.Fprintf(&g.taskDefs, "  %%fap_%d = getelementptr %s, ptr %%box, i32 0, i32 %d\n", i, structTyp, i+2)
			fmt.Fprintf(&g.taskDefs, "  %%fav_%d = load ptr, ptr %%fap_%d\n", i, i)
			fmt.Fprintf(&g.taskDefs, "  call void @free(ptr %%fav_%d)\n", i)
			fmt.Fprintf(&g.taskDefs, "  store ptr null, ptr %%fap_%d\n", i)
		}
	}
	fmt.Fprintf(&g.taskDefs, "  call void @up_scope_exit(i32 %%rs)\n")
	fmt.Fprintf(&g.taskDefs, "  call void @up_verify_no_leaks()\n")
	fmt.Fprintf(&g.taskDefs, "  call void @up_thread_cleanup()\n")
	fmt.Fprintf(&g.taskDefs, "  call void @up_task_mark_done(ptr %%box)\n")
	fmt.Fprintf(&g.taskDefs, "  ret ptr null\n}\n\n")

	return spec
}

func (g *LLVMGenerator) ensureSideThunk(fn *types.CheckedFunc) *sideThunkSpec {
	if spec, ok := g.sideThunks[fn.MangledName]; ok {
		return spec
	}
	argStruct := "%UpSideArg_" + fn.MangledName
	entryName := "@up_side_entry_" + fn.MangledName
	spec := &sideThunkSpec{
		fn:        fn,
		argStruct: argStruct,
		entryName: entryName,
	}
	g.sideThunks[fn.MangledName] = spec

	if len(fn.Params) == 0 {
		fmt.Fprintf(&g.taskDefs, "%s = type { i8 }\n", argStruct)
	} else {
		var fields []string
		for _, p := range fn.Params {
			fields = append(fields, llvmStorageType(p.Type))
		}
		fmt.Fprintf(&g.taskDefs, "%s = type { %s }\n", argStruct, strings.Join(fields, ", "))
	}

	fmt.Fprintf(&g.taskDefs, "define internal void %s() {\nentry:\n", entryName)
	fmt.Fprintf(&g.taskDefs, "  %%box = call ptr @up_side_arg_box()\n")
	var callArgs []string
	for i, p := range fn.Params {
		gep := fmt.Sprintf("%%cp_%d", i)
		val := fmt.Sprintf("%%cv_%d", i)
		fmt.Fprintf(&g.taskDefs, "  %s = getelementptr %s, ptr %%box, i32 0, i32 %d\n", gep, argStruct, i)
		if p.Type.Kind == types.KindBool {
			b8 := fmt.Sprintf("%%cb_%d", i)
			fmt.Fprintf(&g.taskDefs, "  %s = load i8, ptr %s\n", b8, gep)
			fmt.Fprintf(&g.taskDefs, "  %s = trunc i8 %s to i1\n", val, b8)
		} else {
			fmt.Fprintf(&g.taskDefs, "  %s = load %s, ptr %s\n", val, llvmStorageType(p.Type), gep)
		}
		callArgs = append(callArgs, fmt.Sprintf("%s %s", llvmType(p.Type), val))
	}
	if fn.ReturnType == nil || fn.ReturnType.Kind == types.KindNil {
		fmt.Fprintf(&g.taskDefs, "  call void @up_%s(%s)\n", fn.MangledName, strings.Join(callArgs, ", "))
		fmt.Fprintf(&g.taskDefs, "  call void @up_side_finish(i64 0)\n")
	} else {
		fmt.Fprintf(&g.taskDefs, "  %%rv = call %s @up_%s(%s)\n", llvmType(fn.ReturnType), fn.MangledName, strings.Join(callArgs, ", "))
		bits := "%rv"
		switch fn.ReturnType.Kind {
		case types.KindFloat:
			fmt.Fprintf(&g.taskDefs, "  %%rb = bitcast double %%rv to i64\n")
			bits = "%rb"
		case types.KindBool:
			fmt.Fprintf(&g.taskDefs, "  %%rb = zext i1 %%rv to i64\n")
			bits = "%rb"
		case types.KindByte:
			fmt.Fprintf(&g.taskDefs, "  %%rb = zext i8 %%rv to i64\n")
			bits = "%rb"
		case types.KindString, types.KindFlow:
			fmt.Fprintf(&g.taskDefs, "  %%rb = ptrtoint ptr %%rv to i64\n")
			bits = "%rb"
		}
		fmt.Fprintf(&g.taskDefs, "  call void @up_side_finish(i64 %s)\n", bits)
	}
	fmt.Fprintf(&g.taskDefs, "  unreachable\n}\n\n")
	return spec
}

func (g *LLVMGenerator) ensureTypeMeta(t *types.Type) string {
	key := t.String()
	if sym, ok := g.typeMetas[key]; ok {
		return sym
	}
	sym := fmt.Sprintf("@.up_meta_%d", len(g.typeMetas)+1)
	g.typeMetas[key] = sym

	nameGlobal := g.internString(t.String())
	kindStr := "primitive"
	var typeID uint32 = 0
	sizeExpr := fmt.Sprintf("i64 %d", llvmElemSize(t))
	var fieldNames, fieldTypes, methodNames []string

	switch {
	case t.Kind == types.KindNil:
		sizeExpr = "i64 0"
	case t.Kind == types.KindList:
		kindStr = "list"
		methodNames = []string{"push", "pop"}
	case t.Kind == types.KindSide:
		kindStr = "side"
		methodNames = []string{"next", "done"}
	case t.Kind == types.KindFlow:
		kindStr = "upflow"
		methodNames = []string{"is_done", "wait"}
	case t.Kind == types.KindOptional:
		kindStr = "optional"
	case t.Kind == types.KindClass:
		if cls, ok := g.res.Classes[t.Name]; ok {
			kindStr = "class"
			typeID = cls.TypeID
			sizeExpr = fmt.Sprintf("i64 ptrtoint (ptr getelementptr (%%struct.%s, ptr null, i32 1) to i64)", cls.Name)
			for _, f := range cls.Fields {
				fieldNames = append(fieldNames, f.Name)
				fieldTypes = append(fieldTypes, f.Type.String())
			}
			for _, m := range cls.Decl.Methods {
				methodNames = append(methodNames, m.Name)
			}
		} else if sc, ok := types.BuiltinSysClasses[t.Name]; ok {
			kindStr = "system"
			for mName := range sc.MethodMap {
				methodNames = append(methodNames, mName)
			}
		}
	}

	kindGlobal := g.internString(kindStr)

	emitPtrArray := func(suffix string, items []string) string {
		if len(items) == 0 {
			return "null"
		}
		arrSym := fmt.Sprintf("%s_%s", sym, suffix)
		var elems []string
		for _, item := range items {
			elems = append(elems, "ptr "+g.internString(item))
		}
		fmt.Fprintf(&g.globals, "%s = private unnamed_addr constant [%d x ptr] [ %s ], align 8\n",
			arrSym, len(items), strings.Join(elems, ", "))
		return arrSym
	}

	fnArr := emitPtrArray("fnames", fieldNames)
	ftArr := emitPtrArray("ftypes", fieldTypes)
	mnArr := emitPtrArray("mnames", methodNames)

	fmt.Fprintf(&g.globals, "%s = private unnamed_addr constant %%UpTypeMeta { i32 %d, ptr %s, ptr %s, %s, i64 %d, ptr %s, ptr %s, i64 %d, ptr %s }, align 8\n",
		sym, typeID, nameGlobal, kindGlobal, sizeExpr, len(fieldNames), fnArr, ftArr, len(methodNames), mnArr)
	return sym
}

func (g *LLVMGenerator) generate() (string, error) {
	var classLayouts strings.Builder
	classLayouts.WriteString("\n; === User class layouts ===\n")

	for _, cls := range g.res.ClassOrder {
		if len(cls.Fields) == 0 {
			fmt.Fprintf(&classLayouts, "%%struct.%s = type { i8 }\n", cls.Name)
		} else {
			var ftypes []string
			for _, f := range cls.Fields {
				ftypes = append(ftypes, llvmStorageType(f.Type))
			}
			fmt.Fprintf(&classLayouts, "%%struct.%s = type { %s }\n", cls.Name, strings.Join(ftypes, ", "))
		}
		g.emitClassVisitor(cls)
	}
	classLayouts.WriteString("\n")

	for _, cf := range g.res.FuncOrder {
		g.emitFunc(cf)
	}

	for _, cls := range g.res.ClassOrder {
		if cls.IsAbstract {
			continue
		}
		g.emitClassConstructor(cls)
	}

	if g.covEnabled && len(g.covPoints) > 0 {
		g.emitCoverageTables()
	}

	if mainFn, ok := g.res.Functions["user_main"]; ok {
		g.emitEntryMain(mainFn)
	}

	var userPart strings.Builder
	userPart.WriteString(classLayouts.String())
	userPart.WriteString(g.globals.String())
	userPart.WriteString("\n")
	userPart.WriteString(g.taskDefs.String())
	userPart.WriteString(g.funcs.String())
	userIR := userPart.String()

	var out strings.Builder
	out.WriteString("; Generated by up compiler (pure LLVM 18 IR, zero C runtime)\n")
	out.WriteString(PruneRuntimeIR(userIR, g.hasSides))
	out.WriteString(userIR)
	if g.hasSimdLoopMeta {
		out.WriteString("\n!1 = distinct !{!1, !2, !3}\n!2 = !{!\"llvm.loop.vectorize.enable\", i1 true}\n!3 = !{!\"llvm.loop.interleave.count\", i32 4}\n")
	}
	out.WriteString(upTBAAMetadata)
	return out.String(), nil
}

func (g *LLVMGenerator) classHasManagedFields(cls *types.ClassInfo) bool {
	for _, f := range cls.Fields {
		if f.Type.IsHeapHandle() || f.Type.Kind == types.KindString {
			return true
		}
	}
	return false
}

func (g *LLVMGenerator) emitClassVisitor(cls *types.ClassInfo) {
	if !g.classHasManagedFields(cls) {
		return
	}
	fmt.Fprintf(&g.funcs, "define internal void @up_visit_%s(ptr %%payload, ptr %%hcb, ptr %%scb, ptr %%ctx) {\nentry:\n", cls.Name)
	for _, f := range cls.Fields {
		if f.Type.IsHeapHandle() {
			gep := fmt.Sprintf("%%p_%d", f.Index)
			val := fmt.Sprintf("%%v_%d", f.Index)
			fmt.Fprintf(&g.funcs, "  %s = getelementptr %%struct.%s, ptr %%payload, i32 0, i32 %d\n", gep, cls.Name, f.Index)
			fmt.Fprintf(&g.funcs, "  %s = load i64, ptr %s\n", val, gep)
			fmt.Fprintf(&g.funcs, "  call void %%hcb(i64 %s, ptr %%ctx)\n", val)
		} else if f.Type.Kind == types.KindString {
			gep := fmt.Sprintf("%%p_%d", f.Index)
			val := fmt.Sprintf("%%v_%d", f.Index)
			fmt.Fprintf(&g.funcs, "  %s = getelementptr %%struct.%s, ptr %%payload, i32 0, i32 %d\n", gep, cls.Name, f.Index)
			fmt.Fprintf(&g.funcs, "  %s = load ptr, ptr %s\n", val, gep)
			fmt.Fprintf(&g.funcs, "  call void %%scb(ptr %s, ptr %%ctx)\n", val)
		}
	}
	fmt.Fprintf(&g.funcs, "  ret void\n}\n\n")
}

func (g *LLVMGenerator) emitClassConstructor(cls *types.ClassInfo) {
	g.curFunc = nil
	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.tmpCount = 0
	g.lblCount = 0
	g.terminated = false
	g.vscope = newVarScope(nil)
	g.loops = nil

	if len(cls.InitOverloads) > 0 {
		deinitRef := g.emitDeinitChainIfNeeded(cls)
		for idx, initFn := range cls.InitOverloads {
			g.entryBuf.Reset()
			g.bodyBuf.Reset()
			g.tmpCount = 0
			g.lblCount = 0
			g.terminated = false
			var params []string
			var paramTypes []*types.Type
			for i, p := range initFn.Params {
				params = append(params, fmt.Sprintf("%s %%arg_%d", llvmType(p.Type), i))
				paramTypes = append(paramTypes, p.Type)
			}
			ctorSym := "up_ctor_" + cls.Name
			if idx > 0 {
				ctorSym = "up_ctor_" + initFn.MangledName
			}
			g.emitConstructorBody(cls, ctorSym, params, paramTypes, initFn, deinitRef)
		}
		return
	}
	if cls.InitFunc != nil {
		var params []string
		var paramTypes []*types.Type
		for i, p := range cls.InitFunc.Params {
			params = append(params, fmt.Sprintf("%s %%arg_%d", llvmType(p.Type), i))
			paramTypes = append(paramTypes, p.Type)
		}
		deinitRef := g.emitDeinitChainIfNeeded(cls)
		g.emitConstructorBody(cls, "up_ctor_"+cls.Name, params, paramTypes, cls.InitFunc, deinitRef)
		return
	}

	deinitRef := g.emitDeinitChainIfNeeded(cls)
	allHaveDefaults := true
	for _, f := range cls.Fields {
		if f.Default == nil {
			allHaveDefaults = false
			break
		}
	}
	if allHaveDefaults {
		g.emitConstructorBody(cls, "up_ctor0_"+cls.Name, nil, nil, nil, deinitRef)
	}
	if len(cls.Fields) > 0 {
		g.entryBuf.Reset()
		g.bodyBuf.Reset()
		g.tmpCount = 0
		g.lblCount = 0
		g.terminated = false
		var fParams []string
		var fTypes []*types.Type
		for i, f := range cls.Fields {
			fParams = append(fParams, fmt.Sprintf("%s %%arg_%d", llvmType(f.Type), i))
			fTypes = append(fTypes, f.Type)
		}
		g.emitConstructorBody(cls, "up_ctor_"+cls.Name, fParams, fTypes, nil, deinitRef)
	}
}

func (g *LLVMGenerator) emitDeinitChainIfNeeded(cls *types.ClassInfo) string {
	var chain []*types.CheckedFunc
	for cur := cls; cur != nil; cur = cur.Parent {
		if cur.DeinitFunc != nil {
			chain = append(chain, cur.DeinitFunc)
		}
	}
	if len(chain) == 0 {
		return "null"
	}
	if len(chain) == 1 {
		return "@up_" + chain[0].MangledName
	}
	sym := "up_deinit_chain_" + cls.Name
	fmt.Fprintf(&g.funcs, "define internal void @%s(i64 %%h) {\nentry:\n", sym)
	for _, df := range chain {
		fmt.Fprintf(&g.funcs, "  call void @up_%s(i64 %%h)\n", df.MangledName)
	}
	fmt.Fprintf(&g.funcs, "  ret void\n}\n\n")
	return "@" + sym
}

func isZeroLiteralExpr(e ast.Expr) bool {
	switch v := e.(type) {
	case *ast.NilLit:
		return true
	case *ast.IntLit:
		return v.Value == 0
	case *ast.FloatLit:
		return v.Value == 0.0
	case *ast.BoolLit:
		return !v.Value
	}
	return false
}

func (g *LLVMGenerator) emitConstructorBody(cls *types.ClassInfo, fnName string, params []string, paramTypes []*types.Type, initFn *types.CheckedFunc, deinitRef string) {
	typeNameGlobal := g.internString(cls.Name)
	visitRef := "null"
	if g.classHasManagedFields(cls) {
		visitRef = "@up_visit_" + cls.Name
	}

	g.emitLabel("body")
	callerScope := g.nextTmp()
	g.emit("%s = call i32 @up_scope_current()", callerScope)
	g.curScopeID = callerScope
	g.funcScopeID = callerScope

	szPtr := g.nextTmp()
	szVal := g.nextTmp()
	g.emit("%s = getelementptr %%struct.%s, ptr null, i32 1", szPtr, cls.Name)
	g.emit("%s = ptrtoint ptr %s to i64", szVal, szPtr)

	handleReg := g.nextTmp()
	g.emit("%s = call i64 @up_alloc(i32 %s, i32 %d, ptr %s, i64 %s, ptr %s, ptr %s, i32 %d, i32 %d)",
		handleReg, callerScope, cls.TypeID, typeNameGlobal, szVal, deinitRef, visitRef, cls.Decl.Pos.Line, cls.Decl.Pos.Col)

	hasNonZeroDefault := false
	for _, f := range cls.Fields {
		if f.Default != nil && !isZeroLiteralExpr(f.Default) {
			hasNonZeroDefault = true
			break
		}
	}
	needsPayload := hasNonZeroDefault || (initFn == nil && len(params) == len(cls.Fields) && len(params) > 0)
	var payloadPtr string
	if needsPayload {
		payloadPtr = g.nextTmp()
		g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
			payloadPtr, handleReg, cls.TypeID, cls.Decl.Pos.Line, cls.Decl.Pos.Col)
	}

	for _, f := range cls.Fields {
		if f.Default != nil && !isZeroLiteralExpr(f.Default) {
			valReg := g.emitExpr(f.Default)
			g.storeField(cls, payloadPtr, f, valReg, callerScope)
		}
	}

	if initFn != nil {
		var callArgs []string
		callArgs = append(callArgs, fmt.Sprintf("i64 %s", handleReg))
		for i, pt := range paramTypes {
			callArgs = append(callArgs, fmt.Sprintf("%s %%arg_%d", llvmType(pt), i))
		}
		g.emit("call void @up_%s(%s)", initFn.MangledName, strings.Join(callArgs, ", "))
	} else if len(params) == len(cls.Fields) && len(params) > 0 {
		for i, f := range cls.Fields {
			argReg := fmt.Sprintf("%%arg_%d", i)
			g.storeField(cls, payloadPtr, f, argReg, callerScope)
		}
	}

	g.emit("ret i64 %s", handleReg)
	g.terminated = true

	fmt.Fprintf(&g.funcs, "define internal i64 @%s(%s) {\nentry:\n", fnName, strings.Join(params, ", "))
	g.funcs.WriteString(g.entryBuf.String())
	g.funcs.WriteString("  br label %body\n")
	g.funcs.WriteString(g.bodyBuf.String())
	g.funcs.WriteString("}\n\n")
}

func (g *LLVMGenerator) storeField(cls *types.ClassInfo, payloadPtr string, f *types.FieldInfo, valReg string, objScopeReg string) {
	gep := g.nextTmp()
	g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, payloadPtr, f.Index)
	if f.Type.IsHeapHandle() {
		g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, objScopeReg)
	} else if f.Type.Kind == types.KindString {
		owVal := g.nextTmp()
		g.emit("%s = call ptr @up_str_overwrite(ptr null, ptr %s, i32 %s, i1 1)", owVal, valReg, objScopeReg)
		valReg = owVal
	}
	if f.Type.Kind == types.KindBool {
		b8 := g.nextTmp()
		g.emit("%s = zext i1 %s to i8", b8, valReg)
		g.emit("store i8 %s, ptr %s", b8, gep)
	} else {
		g.emit("store %s %s, ptr %s", llvmStorageType(f.Type), valReg, gep)
	}
}

func blockEndsWithReturn(blk *ast.BlockStmt) bool {
	if blk == nil || len(blk.Stmts) == 0 {
		return false
	}
	_, ok := blk.Stmts[len(blk.Stmts)-1].(*ast.ReturnStmt)
	return ok
}

// blockNeedsOwnScope reports whether a nested block or loop body needs its own
// scope_enter/scope_exit frame. It ignores allocating branches that unconditionally
// return (their own branch scope handles cleanup before exit without slowing hot loops).
func (g *LLVMGenerator) blockNeedsOwnScope(blk *ast.BlockStmt) bool {
	if blk == nil {
		return false
	}
	for _, s := range blk.Stmts {
		if g.stmtNeedsOwnScope(s) {
			return true
		}
	}
	return false
}

func (g *LLVMGenerator) stmtNeedsOwnScope(stmt ast.Stmt) bool {
	if stmt == nil {
		return false
	}
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		return g.blockNeedsOwnScope(s)
	case *ast.IfStmt:
		if g.exprNeedsScope(s.Cond) {
			return true
		}
		if !blockEndsWithReturn(s.Then) && g.blockNeedsOwnScope(s.Then) {
			return true
		}
		if eb, ok := s.Else.(*ast.BlockStmt); ok {
			if !blockEndsWithReturn(eb) && g.blockNeedsOwnScope(eb) {
				return true
			}
			return false
		}
		return g.stmtNeedsOwnScope(s.Else)
	case *ast.WhileStmt:
		return g.exprNeedsScope(s.Cond) || g.blockNeedsOwnScope(s.Body)
	case *ast.ForRangeStmt:
		return g.exprNeedsScope(s.Start) || g.exprNeedsScope(s.End) || g.exprNeedsScope(s.Step) || g.blockNeedsOwnScope(s.Body)
	default:
		return g.stmtNeedsScope(stmt)
	}
}

func (g *LLVMGenerator) blockNeedsScope(blk *ast.BlockStmt) bool {
	if blk == nil {
		return false
	}
	for _, s := range blk.Stmts {
		if g.stmtNeedsScope(s) {
			return true
		}
	}
	return false
}

func (g *LLVMGenerator) stmtNeedsScope(stmt ast.Stmt) bool {
	if stmt == nil {
		return false
	}
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		return g.blockNeedsScope(s)
	case *ast.OutStmt:
		return g.blockNeedsScope(s.Body) || g.exprNeedsScope(s.Expr)
	case *ast.VarDeclStmt:
		return g.exprNeedsScope(s.Value)
	case *ast.DestructureTupleStmt:
		return g.exprNeedsScope(s.Value)
	case *ast.DestructureListStmt:
		return s.RestName != "" || g.exprNeedsScope(s.Value)
	case *ast.DestructureObjectStmt:
		return g.exprNeedsScope(s.Value)
	case *ast.UnpackFromStmt:
		return g.exprNeedsScope(s.Value)
	case *ast.AssignStmt:
		if s.Op == token.ADD_ASSIGN && g.exprType(s.Target).Kind == types.KindString {
			return true
		}
		return g.exprNeedsScope(s.Target) || g.exprNeedsScope(s.Value)
	case *ast.ExprStmt:
		return g.exprNeedsScope(s.Expr)
	case *ast.ReturnStmt:
		return g.exprNeedsScope(s.Value)
	case *ast.IfStmt:
		return g.exprNeedsScope(s.Cond) || g.blockNeedsScope(s.Then) || g.stmtNeedsScope(s.Else)
	case *ast.MatchStmt:
		if g.exprNeedsScope(s.Subject) {
			return true
		}
		for _, arm := range s.Arms {
			for _, pat := range arm.Patterns {
				if g.exprNeedsScope(pat) {
					return true
				}
			}
			if g.stmtNeedsScope(arm.Body) {
				return true
			}
		}
		return false
	case *ast.WhileStmt:
		return g.exprNeedsScope(s.Cond) || g.blockNeedsScope(s.Body)
	case *ast.ForRangeStmt:
		return g.exprNeedsScope(s.Start) || g.exprNeedsScope(s.End) || g.exprNeedsScope(s.Step) || g.blockNeedsScope(s.Body)
	case *ast.ForEachStmt:
		return true
	case *ast.TryStmt, *ast.ThrowStmt:
		return true
	case *ast.PassStmt:
		return false
	default:
		return false
	}
}

func (g *LLVMGenerator) exprNeedsScope(expr ast.Expr) bool {
	if expr == nil {
		return false
	}
	switch e := expr.(type) {
	case *ast.ListLit, *ast.MapLit, *ast.LambdaExpr, *ast.UpExpr, *ast.DownExpr, *ast.SideExpr, *ast.FStringExpr:
		return true
	case *ast.UnaryExpr:
		return g.exprNeedsScope(e.Operand)
	case *ast.FreezeExpr:
		return g.exprNeedsScope(e.Expr)
	case *ast.QueryExpr:
		return true
	case *ast.TupleExpr:
		for _, el := range e.Elements {
			if g.exprNeedsScope(el) {
				return true
			}
		}
		return false
	case *ast.BinaryExpr:
		if e.Op == token.ADD && g.exprType(e.Left).Kind == types.KindString {
			return true
		}
		return g.exprNeedsScope(e.Left) || g.exprNeedsScope(e.Right)
	case *ast.FieldAccessExpr:
		if g.res.EnumValues[e] != nil {
			return false
		}
		return g.exprNeedsScope(e.Object)
	case *ast.IndexExpr:
		return g.exprNeedsScope(e.Object) || g.exprNeedsScope(e.Index)
	case *ast.CallExpr:
		for _, a := range e.Args {
			if g.exprNeedsScope(a) {
				return true
			}
		}
		ct := g.callTarget(e)
		if ct == nil {
			return true
		}
		if ct.Kind == types.CallBuiltin {
			switch ct.BuiltinName {
			case "len", "sqrt", "abs", "min", "max", "int", "int4", "int8", "int16", "int32", "int64",
				"uint", "uint4", "uint8", "uint16", "uint32", "uint64", "float", "float32", "float64",
				"byte", "bool", "typeof", "is_alive", "weak", "mem_live", "mem_str_live", "mem_freed", "clock_ms":
				return false
			}
		}
		if ct.Kind == types.CallWeakMethod {
			return false
		}
		if ct.Kind == types.CallPrimMethod {
			switch ct.BuiltinName {
			case "to_float", "to_int":
				return false
			}
		}
		if ct.Kind == types.CallSysStatic && ct.SysMethod != nil && ct.SysMethod.Owner == "math" {
			return false
		}
		if ct.Kind == types.CallFunc && ct.Func != nil && !ct.Func.IsSide && !ct.Func.ReturnType.IsHeapHandle() && ct.Func.ReturnType.Kind != types.KindString {
			return g.funcNeedsScope(ct.Func)
		}
		return true
	default:
		return false
	}
}

func (g *LLVMGenerator) ensureFuncScopeFixedPoint() {
	if g.fnScopeCache != nil {
		return
	}
	g.fnScopeCache = make(map[*types.CheckedFunc]bool, len(g.res.FuncOrder))
	for _, cf := range g.res.FuncOrder {
		if cf == nil || cf.Decl == nil || cf.Decl.Body == nil || cf.IsSide {
			g.fnScopeCache[cf] = true
		} else {
			g.fnScopeCache[cf] = false
		}
	}
	prevFn := g.curFunc
	for changed := true; changed; {
		changed = false
		for _, cf := range g.res.FuncOrder {
			if g.fnScopeCache[cf] {
				continue
			}
			g.curFunc = cf
			if g.blockNeedsScope(cf.Decl.Body) {
				g.fnScopeCache[cf] = true
				changed = true
			}
		}
	}
	g.curFunc = prevFn
}

func (g *LLVMGenerator) funcNeedsScope(cf *types.CheckedFunc) bool {
	if cf == nil || cf.Decl == nil || cf.Decl.Body == nil || cf.IsSide {
		return true
	}
	g.ensureFuncScopeFixedPoint()
	return g.fnScopeCache[cf]
}

func (g *LLVMGenerator) emitFunc(cf *types.CheckedFunc) {
	if cf.IsAbstract {
		var paramDecls []string
		if cf.ReceiverType != nil {
			paramDecls = append(paramDecls, fmt.Sprintf("%s %%this_param", llvmType(cf.ReceiverType)))
		}
		for i, p := range cf.Params {
			paramDecls = append(paramDecls, fmt.Sprintf("%s %%param_%d", llvmType(p.Type), i))
		}
		retTy := llvmType(cf.ReturnType)
		fmt.Fprintf(&g.funcs, "define internal %s @up_%s(%s) {\nentry:\n", retTy, cf.MangledName, strings.Join(paramDecls, ", "))
		if retTy == "void" {
			g.funcs.WriteString("  ret void\n}\n\n")
		} else {
			fmt.Fprintf(&g.funcs, "  ret %s %s\n}\n\n", retTy, llvmZeroValue(cf.ReturnType))
		}
		return
	}
	g.curFunc = cf
	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.tmpCount = 0
	g.lblCount = 0
	g.terminated = false
	g.vscope = newVarScope(nil)
	g.thisReg = ""
	g.loops = nil
	g.withFrames = nil
	g.outFrames = nil
	g.paramAllocas = nil
	g.tcoLoopLabel = ""

	var paramDecls []string
	if cf.ReceiverType != nil {
		paramDecls = append(paramDecls, fmt.Sprintf("%s %%this_param", llvmType(cf.ReceiverType)))
		g.thisReg = "%this_param"
	}
	for i, p := range cf.Params {
		paramDecls = append(paramDecls, fmt.Sprintf("%s %%param_%d", llvmType(p.Type), i))
	}

	directEscape := g.opt != nil && g.opt.DirectAllocFuncs[cf]
	isSelfTCO := g.opt != nil && g.opt.SelfTailFuncs[cf]
	needsScope := !directEscape && g.blockNeedsScope(cf.Decl.Body)
	trackFrame := needsScope || cf.MangledName == "user_main"
	g.hasFrame = trackFrame

	g.emitLabel("body")
	if trackFrame {
		fnStr := g.internString(cf.SourceName)
		g.emit("call void @up_frame_push(ptr %s, i32 %d, i32 %d)", fnStr, cf.Decl.Pos.Line, cf.Decl.Pos.Col)
	}

	// Allocate parameter slots up front (updated in-place by tail-recursion elimination)
	for i, p := range cf.Params {
		alloca := g.nextTmp()
		pt := llvmType(p.Type)
		g.emitEntry("%s = alloca %s", alloca, pt)
		g.emit("store %s %%param_%d, ptr %s", pt, i, alloca)
		g.paramAllocas = append(g.paramAllocas, alloca)
		g.vscope.vars[p.Name] = &localVar{
			allocaReg:  alloca,
			typ:        p.Type,
			scopeIDReg: "",
			isParam:    true,
		}
	}

	if isSelfTCO {
		tcoLbl := g.nextLabel("tco_loop")
		g.tcoLoopLabel = tcoLbl
		g.emitBr(tcoLbl)
		g.emitLabel(tcoLbl)
	}

	fnScope := ""
	if needsScope {
		fnScope = g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", fnScope)
	}
	g.fnScopeReg = fnScope
	g.curScopeID = fnScope
	g.funcScopeID = fnScope
	for _, p := range cf.Params {
		g.vscope.vars[p.Name].scopeIDReg = fnScope
	}

	g.emitBlockStmts(cf.Decl.Body)

	if !g.terminated {
		if fnScope != "" {
			g.emit("call void @up_scope_exit(i32 %s)", fnScope)
		}
		if g.hasFrame {
			g.emit("call void @up_frame_pop()")
		}
		if cf.ReturnType == nil || cf.ReturnType.Kind == types.KindNil {
			g.emit("ret void")
		} else {
			g.emit("ret %s %s", llvmType(cf.ReturnType), llvmZeroValue(cf.ReturnType))
		}
		g.terminated = true
	}

	retTy := llvmType(cf.ReturnType)
	attrs := ""
	if !needsScope && !directEscape && !isSelfTCO {
		attrs = " nounwind inlinehint"
	}
	fmt.Fprintf(&g.funcs, "define internal %s @up_%s(%s)%s {\nentry:\n", retTy, cf.MangledName, strings.Join(paramDecls, ", "), attrs)
	g.funcs.WriteString(g.entryBuf.String())
	g.funcs.WriteString("  br label %body\n")
	g.funcs.WriteString(g.bodyBuf.String())
	g.funcs.WriteString("}\n\n")
}

func (g *LLVMGenerator) emitEntryMain(mainFn *types.CheckedFunc) {
	maxID := uint32(0)
	for _, cls := range g.res.ClassOrder {
		if cls.TypeID > maxID {
			maxID = cls.TypeID
		}
	}
	tblLen := int(maxID) + 1
	if tblLen > 1 {
		parents := make([]uint32, tblLen)
		for _, cls := range g.res.ClassOrder {
			if cls.Parent != nil {
				parents[cls.TypeID] = cls.Parent.TypeID
			}
		}
		elems := make([]string, tblLen)
		for i, pid := range parents {
			elems[i] = fmt.Sprintf("i32 %d", pid)
		}
		fmt.Fprintf(&g.globals, "@up_type_parents = private unnamed_addr constant [%d x i32] [ %s ], align 4\n",
			tblLen, strings.Join(elems, ", "))
	}

	g.funcs.WriteString("define i32 @main(i32 %argc, ptr %argv) {\nentry:\n")
	g.funcs.WriteString("  call void @up_env_init(i32 %argc, ptr %argv)\n")
	if tblLen > 1 {
		fmt.Fprintf(&g.funcs, "  call void @up_register_type_parents(ptr @up_type_parents, i32 %d)\n", tblLen)
	}
	g.funcs.WriteString("  %root_scope = call i32 @up_scope_enter()\n")
	if mainFn.ReturnType != nil && mainFn.ReturnType.Kind == types.KindInt {
		g.funcs.WriteString("  %code64 = call i64 @up_user_main()\n")
		g.funcs.WriteString("  call void @up_scope_exit(i32 %root_scope)\n")
		g.funcs.WriteString("  call void @up_verify_no_leaks()\n")
		g.funcs.WriteString("  call void @up_thread_cleanup()\n")
		if g.covEnabled && len(g.covPoints) > 0 {
			g.funcs.WriteString("  call void @up_cov_dump()\n")
		}
		g.funcs.WriteString("  %code32 = trunc i64 %code64 to i32\n")
		g.funcs.WriteString("  ret i32 %code32\n")
	} else {
		g.funcs.WriteString("  call void @up_user_main()\n")
		g.funcs.WriteString("  call void @up_scope_exit(i32 %root_scope)\n")
		g.funcs.WriteString("  call void @up_verify_no_leaks()\n")
		g.funcs.WriteString("  call void @up_thread_cleanup()\n")
		if g.covEnabled && len(g.covPoints) > 0 {
			g.funcs.WriteString("  call void @up_cov_dump()\n")
		}
		g.funcs.WriteString("  ret i32 0\n")
	}
	g.funcs.WriteString("}\n")
}

func (g *LLVMGenerator) emitBlockStmts(blk *ast.BlockStmt) {
	g.emitBlockStmtsWithOut(blk)
}

func (g *LLVMGenerator) emitScopedBlock(blk *ast.BlockStmt) {
	if g.terminated {
		return
	}
	prevVScope := g.vscope
	prevScopeID := g.curScopeID
	g.vscope = newVarScope(prevVScope)

	directEscape := g.curFunc != nil && g.opt != nil && g.opt.DirectAllocFuncs[g.curFunc]
	needsScope := blk.ExplicitScope || (!directEscape && g.blockNeedsOwnScope(blk))
	scReg := ""
	if needsScope {
		scReg = g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", scReg)
		g.curScopeID = scReg
	}

	g.emitBlockStmts(blk)

	if !g.terminated && scReg != "" {
		g.emit("call void @up_scope_exit(i32 %s)", scReg)
	}

	g.curScopeID = prevScopeID
	g.vscope = prevVScope
}

func (g *LLVMGenerator) emitCoverageHit(pos token.Pos) {
	if !g.covEnabled || pos.Line <= 0 {
		return
	}
	f := pos.File
	if f == "" {
		if g.covMaxLine > 0 && pos.Line > g.covMaxLine {
			return
		}
		f = g.covFile
	}
	key := covPoint{file: f, line: pos.Line}
	idx, ok := g.covKeyToIdx[key]
	if !ok {
		idx = len(g.covPoints)
		g.covKeyToIdx[key] = idx
		g.covPoints = append(g.covPoints, key)
	}
	p := g.nextTmp()
	v := g.nextTmp()
	n := g.nextTmp()
	g.emit("%s = getelementptr i64, ptr @up_cov_hits, i64 %d", p, idx)
	g.emit("%s = load i64, ptr %s", v, p)
	g.emit("%s = add i64 %s, 1", n, v)
	g.emit("store i64 %s, ptr %s", n, p)
}

func (g *LLVMGenerator) emitCoverageTables() {
	m := len(g.covPoints)
	if m == 0 {
		return
	}
	fmtSym := g.internString("UP_COV|%s|%d|%lld\n")
	lineElems := make([]string, m)
	fileElems := make([]string, m)
	for i, pt := range g.covPoints {
		lineElems[i] = fmt.Sprintf("i32 %d", pt.line)
		fileElems[i] = fmt.Sprintf("ptr %s", g.internString(pt.file))
	}
	fmt.Fprintf(&g.globals, "@up_cov_hits = internal global [%d x i64] zeroinitializer, align 8\n", m)
	fmt.Fprintf(&g.globals, "@up_cov_lines = private unnamed_addr constant [%d x i32] [ %s ], align 4\n", m, strings.Join(lineElems, ", "))
	fmt.Fprintf(&g.globals, "@up_cov_files = private unnamed_addr constant [%d x ptr] [ %s ], align 8\n", m, strings.Join(fileElems, ", "))
	fmt.Fprintf(&g.funcs, `define internal void @up_cov_dump() {
entry:
  br label %%loop
loop:
  %%i = phi i64 [ 0, %%entry ], [ %%ni, %%body ]
  %%done = icmp uge i64 %%i, %d
  br i1 %%done, label %%fin, label %%body
body:
  %%fp = getelementptr [%d x ptr], ptr @up_cov_files, i64 0, i64 %%i
  %%fn = load ptr, ptr %%fp
  %%lp = getelementptr [%d x i32], ptr @up_cov_lines, i64 0, i64 %%i
  %%ln = load i32, ptr %%lp
  %%hp = getelementptr [%d x i64], ptr @up_cov_hits, i64 0, i64 %%i
  %%hv = load i64, ptr %%hp
  call i32 (ptr, ...) @printf(ptr %s, ptr %%fn, i32 %%ln, i64 %%hv)
  %%ni = add i64 %%i, 1
  br label %%loop
fin:
  call i32 @fflush(ptr null)
  ret void
}

`, m, m, m, m, fmtSym)
}

func (g *LLVMGenerator) emitStmt(stmt ast.Stmt) {
	if g.terminated {
		return
	}
	if g.covEnabled {
		switch stmt.(type) {
		case *ast.BlockStmt, *ast.FuncDecl:
		default:
			g.emitCoverageHit(stmt.NodePos())
		}
	}
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		g.emitScopedBlock(s)

	case *ast.FuncDecl:
		// Receiver hoisted at top level

	case *ast.EnumDecl:
		// Enum members are compile-time constants

	case *ast.VarDeclStmt:
		vt := g.varType(s)
		valReg := g.emitExpr(s.Value)
		if s.IsAtomic {
			cell := g.nextTmp()
			g.emit("%s = call ptr @up_atomic_new(i64 %s)", cell, valReg)
			alloca := g.nextTmp()
			g.emitEntry("%s = alloca ptr", alloca)
			g.emit("store ptr %s, ptr %s", cell, alloca)
			g.vscope.vars[s.Name] = &localVar{
				allocaReg:  alloca,
				typ:        vt,
				scopeIDReg: g.curScopeID,
				isAtomic:   true,
			}
			return
		}
		if s.IsWatch {
			bits := g.packBits(valReg, vt)
			wh := g.nextTmp()
			g.emit("%s = call i64 @up_watch_new(i64 %s, i8 %d)", wh, bits, llvmElemKind(vt))
			alloca := g.nextTmp()
			g.emitEntry("%s = alloca i64", alloca)
			g.emit("store i64 %s, ptr %s", wh, alloca)
			g.vscope.vars[s.Name] = &localVar{
				allocaReg:  alloca,
				typ:        vt,
				scopeIDReg: g.curScopeID,
				isWatch:    true,
			}
			return
		}
		alloca := g.nextTmp()
		lt := llvmType(vt)
		g.emitEntry("%s = alloca %s", alloca, lt)
		valReg = g.emitCoerceToTarget(valReg, g.exprType(s.Value), vt)
		if vt.IsHeapHandle() {
			if !g.isReadOnlyLocalBorrow(s.Name, s.Value) {
				if isAliasExpr(s.Value) {
					g.emit("call void @up_mark_shared(i64 %s)", valReg)
				}
				if g.curScopeID != "" {
					g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, g.curScopeID)
				}
			}
		} else if vt.Kind == types.KindString && g.curScopeID != "" {
			if !g.isReadOnlyLocalBorrow(s.Name, s.Value) {
				if !isStrFreshExpr(s.Value) {
					g.emit("call void @up_str_mark_shared(ptr %s)", valReg)
				}
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, g.curScopeID)
			}
		}
		g.emit("store %s %s, ptr %s", lt, valReg, alloca)
		g.vscope.vars[s.Name] = &localVar{
			allocaReg:  alloca,
			typ:        vt,
			scopeIDReg: g.curScopeID,
		}

	case *ast.AssignStmt:
		g.emitAssign(s)

	case *ast.DestructureTupleStmt:
		g.emitDestructureTuple(s)

	case *ast.DestructureListStmt:
		g.emitDestructureList(s)

	case *ast.DestructureObjectStmt:
		g.emitDestructureObject(s)

	case *ast.UnpackFromStmt:
		g.emitUnpackFrom(s)

	case *ast.ExprStmt:
		if bin, ok := s.Expr.(*ast.BinaryExpr); ok && bin.Op == token.SHR {
			if id, isId := bin.Right.(*ast.IdentExpr); isId {
				lt := g.exprType(bin.Left)
				if lt != nil && lt.Kind == types.KindClass && lt.Name == "Pipe" {
					pipePtr := g.emitExpr(bin.Left)
					recvVal := g.nextTmp()
					g.emit("%s = call i64 @up_chan_recv(ptr %s)", recvVal, pipePtr)
					if lv, exists := g.vscope.lookup(id.Name); exists && lv.typ.Kind == types.KindClass && lv.typ.Name == "Atomic" {
						ap := g.nextTmp()
						g.emit("%s = load ptr, ptr %s", ap, lv.allocaReg)
						g.emit("call ptr @up_atomic_store(ptr %s, i64 %s)", ap, recvVal)
					} else {
						g.bindDestructureLocal(id.Name, types.TypeInt, recvVal, false)
					}
					return
				}
			}
		}
		g.emitExpr(s.Expr)

	case *ast.ReturnStmt:
		// 1. Self-tail-recursion elimination: evaluate new args, update param slots, loop back in O(1) stack!
		if g.opt != nil && g.opt.SelfTailReturns[s] && g.tcoLoopLabel != "" && len(g.outFrames) == 0 && len(g.withFrames) == 0 {
			call := s.Value.(*ast.CallExpr)
			nextVals := make([]string, len(call.Args))
			for i, a := range call.Args {
				nextVals[i] = g.emitExpr(a)
			}
			if g.fnScopeReg != "" {
				parentSc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", parentSc, g.fnScopeReg)
				for i, p := range g.curFunc.Params {
					if p.Type.IsHeapHandle() {
						g.emit("call void @up_promote(i64 %s, i32 %s)", nextVals[i], parentSc)
					} else if p.Type.Kind == types.KindString {
						g.emit("call void @up_str_promote(ptr %s, i32 %s)", nextVals[i], parentSc)
					}
				}
				g.emit("call void @up_scope_exit(i32 %s)", g.fnScopeReg)
			}
			for i, p := range g.curFunc.Params {
				g.emit("store %s %s, ptr %s", llvmType(p.Type), nextVals[i], g.paramAllocas[i])
			}
			g.emitBr(g.tcoLoopLabel)
			return
		}

		// 2. General tail call (sibling TCO) when no post-call scope exit or frame pop is needed
		if g.opt != nil && g.opt.TailCallReturns[s] && g.fnScopeReg == "" && !g.hasFrame && len(g.outFrames) == 0 && len(g.withFrames) == 0 {
			call := s.Value.(*ast.CallExpr)
			ct := g.callTarget(call)
			fn := ct.Func
			var argStrs []string
			for i, a := range call.Args {
				val := g.emitExpr(a)
				argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(fn.Params[i].Type), val))
			}
			retTy := llvmType(fn.ReturnType)
			if retTy == "void" {
				g.emit("tail call void @up_%s(%s)", fn.MangledName, strings.Join(argStrs, ", "))
				g.emit("ret void")
			} else {
				res := g.nextTmp()
				g.emit("%s = tail call %s @up_%s(%s)", res, retTy, fn.MangledName, strings.Join(argStrs, ", "))
				g.emit("ret %s %s", retTy, res)
			}
			g.terminated = true
			return
		}

		retTy := g.curFunc.ReturnType
		if retTy == nil || retTy.Kind == types.KindNil {
			if s.Value != nil {
				g.emitExpr(s.Value)
			}
			g.unwindOutFramesForReturn()
			for i := len(g.withFrames) - 1; i >= 0; i-- {
				g.emit("call void @up_try_pop()")
				g.emitWithFrameCleanup(g.withFrames[i])
				g.emit("call void @up_scope_exit(i32 %s)", g.withFrames[i].scopeReg)
			}
			if g.fnScopeReg != "" {
				g.emit("call void @up_scope_exit(i32 %s)", g.fnScopeReg)
			}
			if g.hasFrame {
				g.emit("call void @up_frame_pop()")
			}
			g.emit("ret void")
			g.terminated = true
			return
		}
		valReg := g.emitExpr(s.Value)
		valReg = g.emitCoerceToTarget(valReg, g.exprType(s.Value), retTy)
		if g.fnScopeReg != "" {
			if retTy.IsHeapHandle() {
				if isAliasExpr(s.Value) {
					g.emit("call void @up_mark_shared_if_outer(i64 %s, i32 %s)", valReg, g.fnScopeReg)
				}
				parentSc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", parentSc, g.fnScopeReg)
				g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, parentSc)
			} else if retTy.Kind == types.KindString {
				if !isStrFreshExpr(s.Value) {
					g.emit("call void @up_str_mark_shared(ptr %s)", valReg)
				}
				parentSc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", parentSc, g.fnScopeReg)
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, parentSc)
			} else if retTy.Kind == types.KindTuple {
				tupTy := llvmType(retTy)
				var parentSc string
				for i, et := range retTy.Params {
					if et.IsHeapHandle() || et.Kind == types.KindString {
						if parentSc == "" {
							parentSc = g.nextTmp()
							g.emit("%s = call i32 @up_scope_parent(i32 %s)", parentSc, g.fnScopeReg)
						}
						ev := g.nextTmp()
						g.emit("%s = extractvalue %s %s, %d", ev, tupTy, valReg, i)
						if et.IsHeapHandle() {
							g.emit("call void @up_promote(i64 %s, i32 %s)", ev, parentSc)
						} else {
							g.emit("call void @up_str_promote(ptr %s, i32 %s)", ev, parentSc)
						}
					}
				}
			}
			g.unwindOutFramesForReturn()
			for i := len(g.withFrames) - 1; i >= 0; i-- {
				g.emit("call void @up_try_pop()")
				g.emitWithFrameCleanup(g.withFrames[i])
				g.emit("call void @up_scope_exit(i32 %s)", g.withFrames[i].scopeReg)
			}
			g.emit("call void @up_scope_exit(i32 %s)", g.fnScopeReg)
		} else {
			if len(g.withFrames) > 0 {
				outerSc := g.nextTmp()
				g.emit("%s = call i32 @up_scope_parent(i32 %s)", outerSc, g.withFrames[0].scopeReg)
				if retTy.IsHeapHandle() {
					if isAliasExpr(s.Value) {
						g.emit("call void @up_mark_shared_if_outer(i64 %s, i32 %s)", valReg, g.withFrames[0].scopeReg)
					}
					g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, outerSc)
				} else if retTy.Kind == types.KindString {
					if !isStrFreshExpr(s.Value) {
						g.emit("call void @up_str_mark_shared(ptr %s)", valReg)
					}
					g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, outerSc)
				} else if retTy.Kind == types.KindTuple {
					tupTy := llvmType(retTy)
					for i, et := range retTy.Params {
						if et.IsHeapHandle() || et.Kind == types.KindString {
							ev := g.nextTmp()
							g.emit("%s = extractvalue %s %s, %d", ev, tupTy, valReg, i)
							if et.IsHeapHandle() {
								g.emit("call void @up_promote(i64 %s, i32 %s)", ev, outerSc)
							} else {
								g.emit("call void @up_str_promote(ptr %s, i32 %s)", ev, outerSc)
							}
						}
					}
				}
				g.unwindOutFramesForReturn()
				for i := len(g.withFrames) - 1; i >= 0; i-- {
					g.emit("call void @up_try_pop()")
					g.emitWithFrameCleanup(g.withFrames[i])
					g.emit("call void @up_scope_exit(i32 %s)", g.withFrames[i].scopeReg)
				}
			} else {
				g.unwindOutFramesForReturn()
				if retTy.IsHeapHandle() && isAliasExpr(s.Value) {
					g.emit("call void @up_mark_shared(i64 %s)", valReg)
				}
			}
		}
		if g.hasFrame {
			g.emit("call void @up_frame_pop()")
		}
		g.emit("ret %s %s", llvmType(retTy), valReg)
		g.terminated = true

	case *ast.IfStmt:
		g.emitIf(s)

	case *ast.MatchStmt:
		g.emitMatch(s)

	case *ast.WithStmt:
		g.emitWith(s)

	case *ast.AssertStmt:
		g.emitAssert(s)

	case *ast.NoErrorStmt:
		if s.Cond != nil {
			g.emitAssert(&ast.AssertStmt{Cond: s.Cond, Message: s.Message, Pos: s.Pos})
		}

	case *ast.TryStmt:
		g.emitTry(s)

	case *ast.ThrowStmt:
		g.emitThrow(s)

	case *ast.WhileStmt:
		g.emitWhile(s)

	case *ast.ForRangeStmt:
		g.emitForRange(s)

	case *ast.ForEachStmt:
		g.emitForEach(s)

	case *ast.PassStmt:
		// no-op

	case *ast.BreakStmt:
		targetIdx := len(g.loops) - 1
		if s.Label != "" {
			for i := len(g.loops) - 1; i >= 0; i-- {
				if g.loops[i].label == s.Label {
					targetIdx = i
					break
				}
			}
		}
		g.unwindOutFramesForLoop(targetIdx)
		for i := len(g.withFrames) - 1; i >= 0; i-- {
			if g.withFrames[i].loopDepth > targetIdx {
				g.emit("call void @up_try_pop()")
				g.emitWithFrameCleanup(g.withFrames[i])
				g.emit("call void @up_scope_exit(i32 %s)", g.withFrames[i].scopeReg)
			}
		}
		for i := len(g.loops) - 1; i >= targetIdx; i-- {
			if g.loops[i].iterScopeReg != "" {
				g.emit("call void @up_scope_exit(i32 %s)", g.loops[i].iterScopeReg)
			}
		}
		g.emitBr(g.loops[targetIdx].breakLabel)

	case *ast.ContinueStmt:
		targetIdx := len(g.loops) - 1
		if s.Label != "" {
			for i := len(g.loops) - 1; i >= 0; i-- {
				if g.loops[i].label == s.Label {
					targetIdx = i
					break
				}
			}
		}
		g.unwindOutFramesForLoop(targetIdx)
		for i := len(g.withFrames) - 1; i >= 0; i-- {
			if g.withFrames[i].loopDepth > targetIdx {
				g.emit("call void @up_try_pop()")
				g.emitWithFrameCleanup(g.withFrames[i])
				g.emit("call void @up_scope_exit(i32 %s)", g.withFrames[i].scopeReg)
			}
		}
		for i := len(g.loops) - 1; i >= targetIdx; i-- {
			if g.loops[i].iterScopeReg != "" {
				g.emit("call void @up_scope_exit(i32 %s)", g.loops[i].iterScopeReg)
			}
		}
		g.emitBr(g.loops[targetIdx].continueLabel)
	}
}

func (g *LLVMGenerator) emitAssign(s *ast.AssignStmt) {
	switch target := s.Target.(type) {
	case *ast.IdentExpr:
		if s.Op == token.SHL_ASSIGN && g.exprType(s.Value).BaseClassName() == "Pipe" {
			pipePtr := g.emitExpr(s.Value)
			recvVal := g.nextTmp()
			g.emit("%s = call i64 @up_chan_recv(ptr %s)", recvVal, pipePtr)
			if lv, exists := g.vscope.lookup(target.Name); exists && lv.typ.Kind == types.KindClass && lv.typ.Name == "Atomic" {
				ap := g.nextTmp()
				g.emit("%s = load ptr, ptr %s", ap, lv.allocaReg)
				g.emit("call ptr @up_atomic_store(ptr %s, i64 %s)", ap, recvVal)
			} else {
				g.bindDestructureLocal(target.Name, types.TypeInt, recvVal, false)
			}
			return
		}
		if g.isVarDeclAssign(s) {
			vt := g.varType(s)
			valReg := g.emitExpr(s.Value)
			alloca := g.nextTmp()
			lt := llvmType(vt)
			g.emitEntry("%s = alloca %s", alloca, lt)
			if vt.IsHeapHandle() {
				if !g.isReadOnlyLocalBorrow(target.Name, s.Value) {
					if isAliasExpr(s.Value) && g.curScopeID != "" {
						g.emit("call void @up_mark_shared(i64 %s)", valReg)
					}
					if g.curScopeID != "" {
						g.emit("call void @up_promote(i64 %s, i32 %s)", valReg, g.curScopeID)
					}
				}
			} else if vt.Kind == types.KindString && g.curScopeID != "" {
				if !g.isReadOnlyLocalBorrow(target.Name, s.Value) {
					if !isStrFreshExpr(s.Value) {
						g.emit("call void @up_str_mark_shared(ptr %s)", valReg)
					}
					g.emit("call void @up_str_promote(ptr %s, i32 %s)", valReg, g.curScopeID)
				}
			}
			g.emit("store %s %s, ptr %s", lt, valReg, alloca)
			g.vscope.vars[target.Name] = &localVar{
				allocaReg:  alloca,
				typ:        vt,
				scopeIDReg: g.curScopeID,
			}
			return
		}

		lv, _ := g.vscope.lookup(target.Name)
		lt := llvmType(lv.typ)
		if lv.isAtomic {
			rhsVal := g.emitExpr(s.Value)
			g.emitAtomicPrimAssign(lv, s.Op, rhsVal)
			return
		}
		if lv.isWatch {
			wh := g.nextTmp()
			g.emit("%s = load i64, ptr %s", wh, lv.allocaReg)
			var newVal string
			if s.Op == token.ASSIGN {
				newVal = g.emitExpr(s.Value)
			} else {
				curBits := g.nextTmp()
				g.emit("%s = call i64 @up_watch_get(i64 %s)", curBits, wh)
				curVal := g.unpackBits(curBits, lv.typ)
				rhsVal := g.emitExpr(s.Value)
				newVal = g.emitCompoundOp(s.Pos, s.Op, lv.typ, curVal, rhsVal)
			}
			if lv.typ.Kind == types.KindString && lv.scopeIDReg != "" {
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", newVal, lv.scopeIDReg)
			}
			nbits := g.packBits(newVal, lv.typ)
			g.emit("call void @up_watch_set(i64 %s, i64 %s)", wh, nbits)
			return
		}
		// Native ergonomic Atomic operations: counter += 1, counter = 42, counter |= mask, etc.
		if lv.typ.Kind == types.KindClass && lv.typ.Name == "Atomic" && g.exprType(s.Value).Kind == types.KindInt {
			ap := g.nextTmp()
			g.emit("%s = load ptr, ptr %s", ap, lv.allocaReg)
			rhsVal := g.emitExpr(s.Value)
			switch s.Op {
			case token.ASSIGN:
				g.emit("call ptr @up_atomic_store(ptr %s, i64 %s)", ap, rhsVal)
			case token.ADD_ASSIGN:
				g.emit("call ptr @up_atomic_add(ptr %s, i64 %s)", ap, rhsVal)
			case token.SUB_ASSIGN:
				g.emit("call ptr @up_atomic_sub(ptr %s, i64 %s)", ap, rhsVal)
			case token.BIT_AND_ASSIGN:
				g.emit("call ptr @up_atomic_and(ptr %s, i64 %s)", ap, rhsVal)
			case token.BIT_OR_ASSIGN:
				g.emit("call ptr @up_atomic_or(ptr %s, i64 %s)", ap, rhsVal)
			case token.BIT_XOR_ASSIGN:
				g.emit("call ptr @up_atomic_xor(ptr %s, i64 %s)", ap, rhsVal)
			}
			return
		}
		if s.Op == token.ASSIGN {
			newVal := g.emitExpr(s.Value)
			newVal = g.emitCoerceToTarget(newVal, g.exprType(s.Value), lv.typ)
			if lv.typ.IsHeapHandle() {
				if isAliasExpr(s.Value) {
					g.emit("call void @up_mark_shared(i64 %s)", newVal)
				}
				if lv.scopeIDReg != "" {
					oldVal := g.nextTmp()
					g.emit("%s = load i64, ptr %s", oldVal, lv.allocaReg)
					g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldVal, newVal, lv.scopeIDReg)
				}
			} else if lv.typ.Kind == types.KindString && lv.scopeIDReg != "" {
				rsh := "1"
				if isStrFreshExpr(s.Value) {
					rsh = "0"
				}
				oldStr := g.nextTmp()
				g.emit("%s = load ptr, ptr %s", oldStr, lv.allocaReg)
				owVal := g.nextTmp()
				g.emit("%s = call ptr @up_str_overwrite(ptr %s, ptr %s, i32 %s, i1 %s)", owVal, oldStr, newVal, lv.scopeIDReg, rsh)
				newVal = owVal
			}
			g.emit("store %s %s, ptr %s", lt, newVal, lv.allocaReg)
			return
		}
		curVal := g.nextTmp()
		g.emit("%s = load %s, ptr %s", curVal, lt, lv.allocaReg)
		rhsVal := g.emitExpr(s.Value)
		resVal := g.emitCompoundOp(s.Pos, s.Op, lv.typ, curVal, rhsVal)
		if lv.typ.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", resVal, lv.scopeIDReg)
		}
		g.emit("store %s %s, ptr %s", lt, resVal, lv.allocaReg)

	case *ast.FieldAccessExpr:
		if setter := g.res.PropSetters[s]; setter != nil {
			objHandle := g.emitExpr(target.Object)
			var valReg string
			if s.Op == token.ASSIGN {
				valReg = g.emitExpr(s.Value)
			} else {
				getter := g.res.PropGetters[target]
				curVal := g.nextTmp()
				g.emit("%s = call %s @up_%s(i64 %s)", curVal, llvmType(getter.ReturnType), getter.MangledName, objHandle)
				rhsVal := g.emitExpr(s.Value)
				valReg = g.emitCompoundOp(s.Pos, s.Op, getter.ReturnType, curVal, rhsVal)
			}
			pt := setter.Params[0].Type
			g.emit("call void @up_%s(i64 %s, %s %s)", setter.MangledName, objHandle, llvmType(pt), valReg)
			return
		}
		objType := g.exprType(target.Object)
		cls := g.res.Classes[objType.BaseClassName()]
		fi := cls.FieldMap[target.Field]

		objHandle := g.emitExpr(target.Object)
		payloadPtr := g.nextTmp()
		g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
			payloadPtr, objHandle, cls.TypeID, target.Pos.Line, target.Pos.Col)
		gep := g.nextTmp()
		g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, payloadPtr, fi.Index)
		objScope := ""
		if fi.Type.IsHeapHandle() || fi.Type.Kind == types.KindString {
			objScope = g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", objScope, objHandle)
		}

		if s.Op == token.ASSIGN {
			newVal := g.emitExpr(s.Value)
			newVal = g.emitCoerceToTarget(newVal, g.exprType(s.Value), fi.Type)
			if fi.Type.IsHeapHandle() {
				if isAliasExpr(s.Value) && !g.canMoveLocal(s.Value, target) {
					g.emit("call void @up_mark_shared(i64 %s)", newVal)
				}
				oldVal := g.nextTmp()
				g.emit("%s = load i64, ptr %s, !tbaa !16", oldVal, gep)
				g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldVal, newVal, objScope)
				g.emit("store i64 %s, ptr %s, !tbaa !16", newVal, gep)
			} else if fi.Type.Kind == types.KindString {
				rsh := "1"
				if isStrFreshExpr(s.Value) {
					rsh = "0"
				}
				oldStr := g.nextTmp()
				g.emit("%s = load ptr, ptr %s", oldStr, gep)
				owVal := g.nextTmp()
				g.emit("%s = call ptr @up_str_overwrite(ptr %s, ptr %s, i32 %s, i1 %s)", owVal, oldStr, newVal, objScope, rsh)
				g.emit("store ptr %s, ptr %s", owVal, gep)
			} else if fi.Type.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, newVal)
				g.emit("store i8 %s, ptr %s", b8, gep)
			} else {
				g.emit("store %s %s, ptr %s, !tbaa !16", llvmStorageType(fi.Type), newVal, gep)
			}
			return
		}
		ft := llvmStorageType(fi.Type)
		curVal := g.nextTmp()
		g.emit("%s = load %s, ptr %s, !tbaa !16", curVal, ft, gep)
		rhsVal := g.emitExpr(s.Value)
		resVal := g.emitCompoundOp(s.Pos, s.Op, fi.Type, curVal, rhsVal)
		if fi.Type.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", resVal, objScope)
		}
		g.emit("store %s %s, ptr %s, !tbaa !16", ft, resVal, gep)

	case *ast.IndexExpr:
		listType := g.exprType(target.Object)
		if mk, mv := listType.BaseMapTypes(); mk != nil {
			g.emitMapIndexAssign(s, target, mk, mv)
			return
		}
		elemType := listType.BaseListElem()
		listHandle := g.emitExpr(target.Object)
		idxVal := g.emitExpr(target.Index)
		elemPtr := g.nextTmp()
		elemFn := "up_list_elem_ptr"
		if llvmElemSize(elemType) == 8 {
			elemFn = "up_list_elem_ptr_8"
		}
		g.emit("%s = call ptr @%s(i64 %s, i64 %s, i32 %d, i32 %d)",
			elemPtr, elemFn, listHandle, idxVal, target.Pos.Line, target.Pos.Col)
		listScope := ""
		if elemType.IsHeapHandle() || elemType.Kind == types.KindString {
			listScope = g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", listScope, listHandle)
		}

		if s.Op == token.ASSIGN {
			newVal := g.emitExpr(s.Value)
			if elemType.IsHeapHandle() {
				if isAliasExpr(s.Value) {
					g.emit("call void @up_mark_shared(i64 %s)", newVal)
				}
				oldVal := g.nextTmp()
				g.emit("%s = load i64, ptr %s", oldVal, elemPtr)
				g.emit("call void @up_overwrite(i64 %s, i64 %s, i32 %s)", oldVal, newVal, listScope)
				g.emit("store i64 %s, ptr %s", newVal, elemPtr)
			} else if elemType.Kind == types.KindString {
				rsh := "1"
				if isStrFreshExpr(s.Value) {
					rsh = "0"
				}
				oldStr := g.nextTmp()
				g.emit("%s = load ptr, ptr %s", oldStr, elemPtr)
				owVal := g.nextTmp()
				g.emit("%s = call ptr @up_str_overwrite(ptr %s, ptr %s, i32 %s, i1 %s)", owVal, oldStr, newVal, listScope, rsh)
				g.emit("store ptr %s, ptr %s", owVal, elemPtr)
			} else if elemType.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, newVal)
				g.emit("store i8 %s, ptr %s", b8, elemPtr)
			} else {
				g.emit("store %s %s, ptr %s, !tbaa !20", llvmStorageType(elemType), newVal, elemPtr)
			}
			return
		}
		st := llvmStorageType(elemType)
		curVal := g.nextTmp()
		g.emit("%s = load %s, ptr %s, !tbaa !20", curVal, st, elemPtr)
		rhsVal := g.emitExpr(s.Value)
		resVal := g.emitCompoundOp(s.Pos, s.Op, elemType, curVal, rhsVal)
		if elemType.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", resVal, listScope)
		}
		g.emit("store %s %s, ptr %s, !tbaa !20", st, resVal, elemPtr)
	}
}

func (g *LLVMGenerator) emitCompoundOp(pos token.Pos, op token.TokenType, typ *types.Type, left, right string) string {
	var binOp token.TokenType
	switch op {
	case token.ADD_ASSIGN:
		binOp = token.ADD
	case token.SUB_ASSIGN:
		binOp = token.SUB
	case token.MUL_ASSIGN:
		binOp = token.MUL
	case token.DIV_ASSIGN:
		binOp = token.DIV
	case token.FLOOR_DIV_ASSIGN:
		binOp = token.FLOOR_DIV
	case token.POW_ASSIGN:
		binOp = token.POW
	case token.MOD_ASSIGN:
		binOp = token.MOD
	case token.BIT_AND_ASSIGN:
		binOp = token.BIT_AND
	case token.BIT_OR_ASSIGN:
		binOp = token.BIT_OR
	case token.BIT_XOR_ASSIGN:
		binOp = token.BIT_XOR
	case token.SHL_ASSIGN:
		binOp = token.SHL
	case token.SHR_ASSIGN:
		binOp = token.SHR
	}
	return g.emitBinaryOpValue(pos, binOp, typ, typ, left, right)
}

func (g *LLVMGenerator) emitIf(s *ast.IfStmt) {
	condReg := g.emitExpr(s.Cond)
	thenLbl := g.nextLabel("if_then")
	elseLbl := g.nextLabel("if_else")
	endLbl := g.nextLabel("if_end")

	emitThenWithNarrowing := func() {
		if nw := g.res.NarrowedIfVars[s]; nw != nil {
			if orig, ok := g.vscope.lookup(nw.VarName); ok && orig.typ.Kind == types.KindUnion {
				uVal := g.nextTmp()
				g.emit("%s = load { i32, i64 }, ptr %s", uVal, orig.allocaReg)
				unboxed := g.emitUnboxUnion(uVal, nw.TargetType)
				alloca := g.nextTmp()
				lt := llvmType(nw.TargetType)
				g.emitEntry("%s = alloca %s", alloca, lt)
				g.emit("store %s %s, ptr %s", lt, unboxed, alloca)
				prevV := g.vscope
				g.vscope = newVarScope(prevV)
				g.vscope.vars[nw.VarName] = &localVar{allocaReg: alloca, typ: nw.TargetType, scopeIDReg: g.curScopeID}
				g.emitScopedBlock(s.Then)
				g.vscope = prevV
				return
			}
		}
		g.emitScopedBlock(s.Then)
	}

	if s.Else == nil {
		g.emitCondBr(condReg, thenLbl, endLbl)
		g.emitLabel(thenLbl)
		emitThenWithNarrowing()
		g.emitBr(endLbl)
		g.emitLabel(endLbl)
		return
	}

	g.emitCondBr(condReg, thenLbl, elseLbl)
	g.emitLabel(thenLbl)
	emitThenWithNarrowing()
	thenTerm := g.terminated
	g.emitBr(endLbl)

	g.emitLabel(elseLbl)
	switch e := s.Else.(type) {
	case *ast.BlockStmt:
		g.emitScopedBlock(e)
	case *ast.IfStmt:
		g.emitIf(e)
	}
	elseTerm := g.terminated
	g.emitBr(endLbl)

	if thenTerm && elseTerm {
		g.terminated = true
	} else {
		g.emitLabel(endLbl)
	}
}

func (g *LLVMGenerator) emitMatch(s *ast.MatchStmt) {
	subjType := g.exprType(s.Subject)
	subjVal := g.emitExpr(s.Subject)
	if subjType != nil && subjType.Kind == types.KindClass && subjType.Name == "Error" {
		g.emitErrorMatchArms(subjVal, s.Arms, false, s.Pos)
		return
	}
	endLbl := g.nextLabel("match_end")
	allTerminated := true
	hasWildcard := false

	for i, arm := range s.Arms {
		bodyLbl := g.nextLabel(fmt.Sprintf("match_arm%d", i))
		nextLbl := endLbl
		if i+1 < len(s.Arms) {
			nextLbl = g.nextLabel(fmt.Sprintf("match_next%d", i))
		}

		prevVScope := g.vscope
		var bindAlloca string
		if arm.BindType != nil {
			armType := g.res.MatchArmTypes[arm]
			var condReg string
			if subjType.Kind == types.KindUnion {
				idx := subjType.UnionMemberIndex(armType)
				tag := g.nextTmp()
				condReg = g.nextTmp()
				g.emit("%s = extractvalue { i32, i64 } %s, 0", tag, subjVal)
				g.emit("%s = icmp eq i32 %s, %d", condReg, tag, idx)
			} else if subjType.Equal(armType) {
				condReg = "true"
			} else {
				condReg = "false"
			}
			var unboxLbl string
			if arm.Guard != nil {
				unboxLbl = g.nextLabel(fmt.Sprintf("match_tguard%d", i))
				g.emitCondBr(condReg, unboxLbl, nextLbl)
				g.emitLabel(unboxLbl)
			} else {
				g.emitCondBr(condReg, bodyLbl, nextLbl)
				g.emitLabel(bodyLbl)
			}
			if arm.BindName != "" && arm.BindName != "_" {
				g.vscope = newVarScope(prevVScope)
				var boundVal string
				if subjType.Kind == types.KindUnion {
					boundVal = g.emitUnboxUnion(subjVal, armType)
				} else {
					boundVal = subjVal
				}
				bindAlloca = g.nextTmp()
				g.emitEntry("%s = alloca %s", bindAlloca, llvmType(armType))
				g.emit("store %s %s, ptr %s", llvmType(armType), boundVal, bindAlloca)
				g.vscope.vars[arm.BindName] = &localVar{
					allocaReg:  bindAlloca,
					typ:        armType,
					scopeIDReg: g.curScopeID,
				}
			}
			if arm.Guard != nil {
				guardVal := g.emitExpr(arm.Guard)
				g.emitCondBr(guardVal, bodyLbl, nextLbl)
				g.emitLabel(bodyLbl)
			}
			if blk, ok := arm.Body.(*ast.BlockStmt); ok {
				g.emitScopedBlock(blk)
			} else {
				g.emitScopedBlock(&ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}, Pos: arm.Pos})
			}
			g.vscope = prevVScope
			if !g.terminated {
				allTerminated = false
				g.emitBr(endLbl)
			}
			if nextLbl != endLbl {
				g.emitLabel(nextLbl)
			}
			continue
		}
		if arm.BindName != "" {
			g.vscope = newVarScope(prevVScope)
			bindAlloca = g.nextTmp()
			g.emitEntry("%s = alloca %s", bindAlloca, llvmType(subjType))
			g.vscope.vars[arm.BindName] = &localVar{
				allocaReg:  bindAlloca,
				typ:        subjType,
				scopeIDReg: g.curScopeID,
			}
		}

		if arm.IsWildcard {
			if arm.Guard == nil {
				hasWildcard = true
				if bindAlloca != "" {
					g.emit("store %s %s, ptr %s", llvmType(subjType), subjVal, bindAlloca)
				}
				g.emitBr(bodyLbl)
			} else {
				if bindAlloca != "" {
					g.emit("store %s %s, ptr %s", llvmType(subjType), subjVal, bindAlloca)
				}
				guardVal := g.emitExpr(arm.Guard)
				g.emitCondBr(guardVal, bodyLbl, nextLbl)
			}
		} else {
			var condReg string
			for j, pat := range arm.Patterns {
				var patMatch string
				if rng, isRng := pat.(*ast.RangeExpr); isRng {
					loType := g.exprType(rng.Start)
					hiType := g.exprType(rng.End)
					loVal := g.emitExpr(rng.Start)
					hiVal := g.emitExpr(rng.End)
					ge := g.emitBinaryOpValue(rng.Pos, token.GTE, subjType, loType, subjVal, loVal)
					le := g.emitBinaryOpValue(rng.Pos, token.LTE, subjType, hiType, subjVal, hiVal)
					patMatch = g.nextTmp()
					g.emit("%s = and i1 %s, %s", patMatch, ge, le)
				} else {
					pt := g.exprType(pat)
					pv := g.emitExpr(pat)
					patMatch = g.emitBinaryOpValue(pat.NodePos(), token.EQ, subjType, pt, subjVal, pv)
				}
				if j == 0 {
					condReg = patMatch
				} else {
					orReg := g.nextTmp()
					g.emit("%s = or i1 %s, %s", orReg, condReg, patMatch)
					condReg = orReg
				}
			}
			if arm.Guard != nil {
				guardLbl := g.nextLabel(fmt.Sprintf("match_guard%d", i))
				g.emitCondBr(condReg, guardLbl, nextLbl)
				g.emitLabel(guardLbl)
				if bindAlloca != "" {
					g.emit("store %s %s, ptr %s", llvmType(subjType), subjVal, bindAlloca)
				}
				guardVal := g.emitExpr(arm.Guard)
				g.emitCondBr(guardVal, bodyLbl, nextLbl)
			} else {
				g.emitCondBr(condReg, bodyLbl, nextLbl)
			}
		}

		g.emitLabel(bodyLbl)
		if blk, ok := arm.Body.(*ast.BlockStmt); ok {
			g.emitScopedBlock(blk)
		} else {
			g.emitScopedBlock(&ast.BlockStmt{Stmts: []ast.Stmt{arm.Body}, Pos: arm.Pos})
		}
		g.vscope = prevVScope
		if !g.terminated {
			allTerminated = false
			g.emitBr(endLbl)
		}

		if nextLbl != endLbl {
			g.emitLabel(nextLbl)
		}
	}

	if hasWildcard && allTerminated {
		g.terminated = true
	} else {
		g.emitLabel(endLbl)
	}
}

func (g *LLVMGenerator) emitWhile(s *ast.WhileStmt) {
	condLbl := g.nextLabel("while_cond")
	bodyLbl := g.nextLabel("while_body")
	endLbl := g.nextLabel("while_end")

	g.emitBr(condLbl)
	g.emitLabel(condLbl)
	condReg := g.emitExpr(s.Cond)
	g.emitCondBr(condReg, bodyLbl, endLbl)

	g.emitLabel(bodyLbl)
	prevVScope := g.vscope
	prevScopeID := g.curScopeID
	g.vscope = newVarScope(prevVScope)
	iterScope := ""
	if g.blockNeedsOwnScope(s.Body) {
		iterScope = g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", iterScope)
		g.curScopeID = iterScope
	}

	g.loops = append(g.loops, loopCtx{
		label:         s.Label,
		continueLabel: condLbl,
		breakLabel:    endLbl,
		iterScopeReg:  iterScope,
	})
	g.emitBlockStmts(s.Body)
	g.loops = g.loops[:len(g.loops)-1]

	if !g.terminated {
		if iterScope != "" {
			g.emit("call void @up_scope_exit(i32 %s)", iterScope)
		}
		g.emitBr(condLbl)
	}
	g.curScopeID = prevScopeID
	g.vscope = prevVScope

	g.emitLabel(endLbl)
}

func (g *LLVMGenerator) emitForRange(s *ast.ForRangeStmt) {
	startReg := "0"
	if s.Start != nil {
		startReg = g.emitExpr(s.Start)
	}
	endReg := g.emitExpr(s.End)
	stepReg := "1"
	if s.Step != nil {
		stepReg = g.emitExpr(s.Step)
	}

	idxAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", idxAlloca)
	g.emit("store i64 %s, ptr %s", startReg, idxAlloca)

	condLbl := g.nextLabel("for_cond")
	bodyLbl := g.nextLabel("for_body")
	stepLbl := g.nextLabel("for_step")
	endLbl := g.nextLabel("for_end")

	g.emitBr(condLbl)
	g.emitLabel(condLbl)
	curIdx := g.nextTmp()
	g.emit("%s = load i64, ptr %s", curIdx, idxAlloca)
	posStep := g.nextTmp()
	ltCmp := g.nextTmp()
	gtCmp := g.nextTmp()
	condReg := g.nextTmp()
	g.emit("%s = icmp sge i64 %s, 0", posStep, stepReg)
	g.emit("%s = icmp slt i64 %s, %s", ltCmp, curIdx, endReg)
	g.emit("%s = icmp sgt i64 %s, %s", gtCmp, curIdx, endReg)
	g.emit("%s = select i1 %s, i1 %s, i1 %s", condReg, posStep, ltCmp, gtCmp)
	g.emitCondBr(condReg, bodyLbl, endLbl)

	g.emitLabel(bodyLbl)
	prevVScope := g.vscope
	prevScopeID := g.curScopeID
	g.vscope = newVarScope(prevVScope)

	iterScope := ""
	if g.blockNeedsOwnScope(s.Body) {
		iterScope = g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", iterScope)
		g.curScopeID = iterScope
	}

	varAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", varAlloca)
	g.emit("store i64 %s, ptr %s", curIdx, varAlloca)
	g.vscope.vars[s.VarName] = &localVar{
		allocaReg:  varAlloca,
		typ:        types.TypeInt,
		scopeIDReg: g.curScopeID,
	}

	g.loops = append(g.loops, loopCtx{
		label:         s.Label,
		continueLabel: stepLbl,
		breakLabel:    endLbl,
		iterScopeReg:  iterScope,
	})
	g.emitBlockStmts(s.Body)
	g.loops = g.loops[:len(g.loops)-1]

	if !g.terminated {
		if iterScope != "" {
			g.emit("call void @up_scope_exit(i32 %s)", iterScope)
		}
		g.emitBr(stepLbl)
	}
	g.curScopeID = prevScopeID
	g.vscope = prevVScope

	g.emitLabel(stepLbl)
	oldIdx := g.nextTmp()
	nextIdx := g.nextTmp()
	g.emit("%s = load i64, ptr %s", oldIdx, idxAlloca)
	g.emit("%s = add i64 %s, %s", nextIdx, oldIdx, stepReg)
	g.emit("store i64 %s, ptr %s", nextIdx, idxAlloca)
	if iterScope == "" {
		g.hasSimdLoopMeta = true
		g.emit("br label %%%s, !llvm.loop !1", condLbl)
		g.terminated = true
	} else {
		g.emitBr(condLbl)
	}

	g.emitLabel(endLbl)
}

func (g *LLVMGenerator) emitForEach(s *ast.ForEachStmt) {
	iterType := g.exprType(s.Iterable)
	iterVal := g.emitExpr(s.Iterable)

	var listH string
	var strPtr string
	var elemType *types.Type
	var mapH string
	var mapKeyT, mapValT *types.Type

	if elem := iterType.BaseListElem(); elem != nil {
		listH = iterVal
		elemType = elem
	} else if mk, mv := iterType.BaseMapTypes(); mk != nil {
		mapH = iterVal
		mapKeyT = mk
		mapValT = mv
		listH = g.nextTmp()
		g.emit("%s = call i64 @up_gmap_keys(i64 %s, i64 %d)", listH, mapH, llvmElemSize(mk))
		elemType = mk
	} else if iterType.Kind == types.KindString {
		strPtr = iterVal
		elemType = types.TypeString
	} else {
		return
	}

	nReg := g.nextTmp()
	if strPtr != "" {
		g.emit("%s = call i64 @up_str_len(ptr %s)", nReg, strPtr)
	} else {
		g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", nReg, listH, s.Pos.Line, s.Pos.Col)
	}
	idxAlloca := g.nextTmp()
	g.emitEntry("%s = alloca i64", idxAlloca)
	g.emit("store i64 0, ptr %s", idxAlloca)

	condLbl := g.nextLabel("foreach_cond")
	bodyLbl := g.nextLabel("foreach_body")
	stepLbl := g.nextLabel("foreach_step")
	endLbl := g.nextLabel("foreach_end")

	g.emitBr(condLbl)
	g.emitLabel(condLbl)
	curIdx := g.nextTmp()
	g.emit("%s = load i64, ptr %s", curIdx, idxAlloca)
	cmp := g.nextTmp()
	g.emit("%s = icmp slt i64 %s, %s", cmp, curIdx, nReg)
	g.emitCondBr(cmp, bodyLbl, endLbl)

	g.emitLabel(bodyLbl)
	prevVScope := g.vscope
	prevScopeID := g.curScopeID
	g.vscope = newVarScope(prevVScope)

	iterScope := ""
	if g.blockNeedsScope(s.Body) {
		iterScope = g.nextTmp()
		g.emit("%s = call i32 @up_scope_enter()", iterScope)
		g.curScopeID = iterScope
	}

	var elemVal string
	if strPtr != "" {
		elemVal = g.nextTmp()
		g.emit("%s = call ptr @up_str_char_at(ptr %s, i64 %s, i32 %d, i32 %d)", elemVal, strPtr, curIdx, s.Pos.Line, s.Pos.Col)
	} else {
		elemVal = g.emitListElemLoad(listH, curIdx, elemType, s.Pos)
	}
	if mapH != "" {
		if s.IndexName != "" {
			if s.IndexName != "_" {
				g.bindDestructureLocal(s.IndexName, mapKeyT, elemVal, true)
			}
			if s.ValueName != "_" {
				kb := g.packBits(elemVal, mapKeyT)
				vbits := g.nextTmp()
				g.emit("%s = call i64 @up_gmap_get(i64 %s, i64 %s)", vbits, mapH, kb)
				mvVal := g.unpackBits(vbits, mapValT)
				g.bindDestructureLocal(s.ValueName, mapValT, mvVal, true)
			}
		} else if s.ValueName != "_" {
			g.bindDestructureLocal(s.ValueName, mapKeyT, elemVal, true)
		}
	} else {
		if s.IndexName != "" && s.IndexName != "_" {
			g.bindDestructureLocal(s.IndexName, types.TypeInt, curIdx, false)
		}
		if s.ValueName != "_" {
			g.bindDestructureLocal(s.ValueName, elemType, elemVal, true)
		}
	}

	g.loops = append(g.loops, loopCtx{
		label:         s.Label,
		continueLabel: stepLbl,
		breakLabel:    endLbl,
		iterScopeReg:  iterScope,
	})
	g.emitBlockStmts(s.Body)
	g.loops = g.loops[:len(g.loops)-1]

	if !g.terminated {
		if iterScope != "" {
			g.emit("call void @up_scope_exit(i32 %s)", iterScope)
		}
		g.emitBr(stepLbl)
	}
	g.curScopeID = prevScopeID
	g.vscope = prevVScope

	g.emitLabel(stepLbl)
	oldIdx := g.nextTmp()
	nextIdx := g.nextTmp()
	g.emit("%s = load i64, ptr %s", oldIdx, idxAlloca)
	g.emit("%s = add i64 %s, 1", nextIdx, oldIdx)
	g.emit("store i64 %s, ptr %s", nextIdx, idxAlloca)
	g.emitBr(condLbl)

	g.emitLabel(endLbl)
}

func (g *LLVMGenerator) emitExpr(expr ast.Expr) string {
	switch e := expr.(type) {
	case *ast.NilLit:
		return "0"
	case *ast.BoolLit:
		if e.Value {
			return "true"
		}
		return "false"
	case *ast.IntLit:
		return strconv.FormatInt(e.Value, 10)
	case *ast.FloatLit:
		if g.exprType(e).IsFloat32() {
			r := g.nextTmp()
			g.emit("%s = fptrunc double %s to float", r, formatLLVMFloat(e.Value))
			return r
		}
		return formatLLVMFloat(e.Value)
	case *ast.ByteLit:
		return strconv.Itoa(int(e.Value))
	case *ast.StringLit:
		return g.internString(e.Value)
	case *ast.PipeLitExpr:
		return g.emitPipeLit(e)
	case *ast.FStringExpr:
		return g.emitFString(e)
	case *ast.ListLit:
		lt := g.exprType(e)
		elem := lt.BaseListElem()
		hasSpread := false
		for _, el := range e.Elements {
			if _, ok := el.(*ast.SpreadExpr); ok {
				hasSpread = true
				break
			}
		}
		if hasSpread {
			h := g.nextTmp()
			g.emit("%s = call i64 @up_list_new(i32 %s, i64 0, i64 %d, i8 %d, i32 %d, i32 %d)",
				h, g.curScopeID, llvmElemSize(elem), llvmElemKind(elem), e.Pos.Line, e.Pos.Col)
			for _, el := range e.Elements {
				if sp, ok := el.(*ast.SpreadExpr); ok {
					src := g.emitExpr(sp.Expr)
					g.emit("call i64 @up_list_append_all(i64 %s, i64 %s)", h, src)
					continue
				}
				val := g.emitExpr(el)
				ep := g.nextTmp()
				g.emit("%s = call ptr @up_list_push_slot(i64 %s, i32 %d, i32 %d)", ep, h, el.NodePos().Line, el.NodePos().Col)
				if elem.IsHeapHandle() {
					if isAliasExpr(el) {
						g.emit("call void @up_mark_shared(i64 %s)", val)
					}
					g.emit("call void @up_promote(i64 %s, i32 %s)", val, g.curScopeID)
					g.emit("store i64 %s, ptr %s", val, ep)
				} else if elem.Kind == types.KindString {
					g.emit("call void @up_str_mark_shared(ptr %s)", val)
					g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, g.curScopeID)
					g.emit("store ptr %s, ptr %s", val, ep)
				} else if elem.Kind == types.KindBool {
					b8 := g.nextTmp()
					g.emit("%s = zext i1 %s to i8", b8, val)
					g.emit("store i8 %s, ptr %s", b8, ep)
				} else {
					g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
				}
			}
			return h
		}
		n := int64(len(e.Elements))
		h := g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 %d, i64 %d, i8 %d, i32 %d, i32 %d)",
			h, g.curScopeID, n, llvmElemSize(elem), llvmElemKind(elem), e.Pos.Line, e.Pos.Col)
		for i, el := range e.Elements {
			val := g.emitExpr(el)
			val = g.emitCoerceToTarget(val, g.exprType(el), elem)
			ep := g.nextTmp()
			g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %d, i32 %d, i32 %d)", ep, h, i, el.NodePos().Line, el.NodePos().Col)
			if elem.IsHeapHandle() {
				if isAliasExpr(el) {
					g.emit("call void @up_mark_shared(i64 %s)", val)
				}
				g.emit("call void @up_promote(i64 %s, i32 %s)", val, g.curScopeID)
				g.emit("store i64 %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindString {
				g.emit("call void @up_str_mark_shared(ptr %s)", val)
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, g.curScopeID)
				g.emit("store ptr %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, val)
				g.emit("store i8 %s, ptr %s", b8, ep)
			} else {
				g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
			}
		}
		return h

	case *ast.ThisExpr:
		return g.thisReg

	case *ast.IdentExpr:
		if fn, ok := g.res.FuncRefs[e]; ok {
			return "@up_" + fn.MangledName
		}
		lv, _ := g.vscope.lookup(e.Name)
		if lv.isAtomic {
			cell := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = load ptr, ptr %s", cell, lv.allocaReg)
			g.emit("%s = call i64 @up_atomic_load(ptr %s)", res, cell)
			return res
		}
		if lv.isWatch {
			wh := g.nextTmp()
			bits := g.nextTmp()
			g.emit("%s = load i64, ptr %s", wh, lv.allocaReg)
			g.emit("%s = call i64 @up_watch_get(i64 %s)", bits, wh)
			return g.unpackBits(bits, lv.typ)
		}
		res := g.nextTmp()
		g.emit("%s = load %s, ptr %s", res, llvmType(lv.typ), lv.allocaReg)
		return res

	case *ast.UpExpr:
		return g.emitUpExpr(e)

	case *ast.DownExpr:
		return g.emitDownExpr(e)

	case *ast.SideExpr:
		return g.emitSideExpr(e)

	case *ast.IsExpr:
		return g.emitIsExpr(e)

	case *ast.QueryExpr:
		return g.emitQueryExpr(e)

	case *ast.UnaryExpr:
		ot := g.exprType(e.Operand)
		val := g.emitExpr(e.Operand)
		res := g.nextTmp()
		switch e.Op {
		case token.SUB:
			if ot.Kind == types.KindFloat {
				g.emit("%s = fneg %s %s", res, llvmType(ot), val)
			} else {
				g.emit("%s = sub %s 0, %s", res, llvmType(ot), val)
			}
		case token.NOT:
			g.emit("%s = xor i1 %s, true", res, val)
		case token.BIT_NOT:
			g.emit("%s = xor %s %s, -1", res, llvmType(ot), val)
		}
		return res

	case *ast.BinaryExpr:
		return g.emitBinaryExpr(e)

	case *ast.FreezeExpr:
		val := g.emitExpr(e.Expr)
		et := g.exprType(e.Expr)
		if et != nil {
			if et.BaseListElem() != nil {
				res := g.nextTmp()
				g.emit("%s = call i64 @up_list_freeze(i64 %s)", res, val)
				return res
			}
			if mk, _ := et.BaseMapTypes(); mk != nil {
				res := g.nextTmp()
				g.emit("%s = call i64 @up_gmap_freeze(i64 %s)", res, val)
				return res
			}
		}
		return val

	case *ast.TupleExpr:
		return g.emitTupleExpr(e)

	case *ast.FieldAccessExpr:
		if ev := g.res.EnumValues[e]; ev != nil {
			if ev.IsString {
				return g.internString(ev.StrVal)
			}
			return strconv.FormatInt(ev.IntVal, 10)
		}
		if getter := g.res.PropGetters[e]; getter != nil {
			objHandle := g.emitExpr(e.Object)
			res := g.nextTmp()
			g.emit("%s = call %s @up_%s(i64 %s)", res, llvmType(getter.ReturnType), getter.MangledName, objHandle)
			return res
		}
		objType := g.exprType(e.Object)
		cls := g.res.Classes[objType.BaseClassName()]
		fi := cls.FieldMap[e.Field]
		objHandle := g.emitExpr(e.Object)
		payloadPtr := g.nextTmp()
		g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
			payloadPtr, objHandle, cls.TypeID, e.Pos.Line, e.Pos.Col)
		gep := g.nextTmp()
		g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, payloadPtr, fi.Index)
		if fi.Type.Kind == types.KindBool {
			b8 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = load i8, ptr %s", b8, gep)
			g.emit("%s = trunc i8 %s to i1", res, b8)
			return res
		}
		res := g.nextTmp()
		g.emit("%s = load %s, ptr %s, !tbaa !16", res, llvmStorageType(fi.Type), gep)
		return res

	case *ast.IndexExpr:
		ot := g.exprType(e.Object)
		if mk, mv := ot.BaseMapTypes(); mk != nil {
			return g.emitMapIndexGet(e, mk, mv)
		}
		objVal := g.emitExpr(e.Object)
		idxVal := g.emitExpr(e.Index)
		if ot.Kind == types.KindString {
			res := g.nextTmp()
			g.emit("%s = call ptr @up_str_char_at(ptr %s, i64 %s, i32 %d, i32 %d)", res, objVal, idxVal, e.Pos.Line, e.Pos.Col)
			return res
		}
		elem := ot.BaseListElem()
		ep := g.nextTmp()
		elemFn := "up_list_elem_ptr"
		if llvmElemSize(elem) == 8 {
			elemFn = "up_list_elem_ptr_8"
		}
		g.emit("%s = call ptr @%s(i64 %s, i64 %s, i32 %d, i32 %d)", ep, elemFn, objVal, idxVal, e.Pos.Line, e.Pos.Col)
		if elem.Kind == types.KindBool {
			b8 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = load i8, ptr %s", b8, ep)
			g.emit("%s = trunc i8 %s to i1", res, b8)
			return res
		}
		res := g.nextTmp()
		g.emit("%s = load %s, ptr %s, !tbaa !20", res, llvmStorageType(elem), ep)
		return res

	case *ast.CallExpr:
		return g.emitCall(e)

	case *ast.MapLit:
		return g.emitMapLit(e)

	case *ast.LambdaExpr:
		return g.emitStandaloneLambda(e)

	case *ast.SuperExpr:
		return g.thisReg

	case *ast.SpreadExpr:
		return g.emitExpr(e.Expr)

	default:
		return "0"
	}
}

func (g *LLVMGenerator) emitPackedVariadic(args []ast.Expr, elem *types.Type, pos token.Pos) string {
	n := int64(len(args))
	h := g.nextTmp()
	g.emit("%s = call i64 @up_list_new(i32 %s, i64 %d, i64 %d, i8 %d, i32 %d, i32 %d)",
		h, g.curScopeID, n, llvmElemSize(elem), llvmElemKind(elem), pos.Line, pos.Col)
	for i, a := range args {
		val := g.emitExpr(a)
		ep := g.nextTmp()
		g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %d, i32 %d, i32 %d)", ep, h, i, pos.Line, pos.Col)
		if elem.IsHeapHandle() {
			if isAliasExpr(a) {
				g.emit("call void @up_mark_shared(i64 %s)", val)
			}
			g.emit("call void @up_promote(i64 %s, i32 %s)", val, g.curScopeID)
			g.emit("store i64 %s, ptr %s", val, ep)
		} else if elem.Kind == types.KindString {
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, g.curScopeID)
			g.emit("store ptr %s, ptr %s", val, ep)
		} else if elem.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, val)
			g.emit("store i8 %s, ptr %s", b8, ep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
		}
	}
	return h
}

func (g *LLVMGenerator) emitCallArgList(call *ast.CallExpr, params []*types.CheckedParam, target *types.CallTarget) []string {
	var argStrs []string
	if target.VariadicElem == nil {
		for i, a := range call.Args {
			val := g.emitExpr(a)
			val = g.emitCoerceToTarget(val, g.exprType(a), params[i].Type)
			argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(params[i].Type), val))
		}
		return argStrs
	}
	for i := 0; i < target.VariadicStart; i++ {
		val := g.emitExpr(call.Args[i])
		val = g.emitCoerceToTarget(val, g.exprType(call.Args[i]), params[i].Type)
		argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(params[i].Type), val))
	}
	if target.HasSpread {
		sp := call.Args[target.VariadicStart].(*ast.SpreadExpr)
		listVal := g.emitExpr(sp.Expr)
		argStrs = append(argStrs, fmt.Sprintf("i64 %s", listVal))
	} else {
		listVal := g.emitPackedVariadic(call.Args[target.VariadicStart:], target.VariadicElem, call.Pos)
		argStrs = append(argStrs, fmt.Sprintf("i64 %s", listVal))
	}
	return argStrs
}

func (g *LLVMGenerator) emitUpExpr(u *ast.UpExpr) string {
	// Form 1: `up fn(args...)` or `up asyncio.write_file(...)` -> concurrent upflow
	if call, isCall := u.Target.(*ast.CallExpr); isCall {
		ct := g.callTarget(call)
		// Non-blocking io_uring stdlib async start (zero OS threads)
		if ct != nil && ct.Kind == types.CallSysStatic && ct.SysMethod != nil && ct.SysMethod.AsyncStartLLVM != "" {
			var argStrs []string
			for i, a := range call.Args {
				val := g.emitExpr(a)
				argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(ct.SysMethod.Params[i]), val))
			}
			box := g.nextTmp()
			g.emit("%s = call ptr @%s(%s)", box, ct.SysMethod.AsyncStartLLVM, strings.Join(argStrs, ", "))
			return box
		}
		fn := ct.Func
		spec := g.ensureTaskThunk(fn)

		szPtr := g.nextTmp()
		szVal := g.nextTmp()
		g.emit("%s = getelementptr %s, ptr null, i32 1", szPtr, spec.structTyp)
		g.emit("%s = ptrtoint ptr %s to i64", szVal, szPtr)

		box := g.nextTmp()
		g.emit("%s = call ptr @calloc(i64 1, i64 %s)", box, szVal)

		for i, a := range call.Args {
			val := g.emitExpr(a)
			pt := fn.Params[i].Type
			gep := g.nextTmp()
			g.emit("%s = getelementptr %s, ptr %s, i32 0, i32 %d", gep, spec.structTyp, box, i+2)
			if pt.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, val)
				g.emit("store i8 %s, ptr %s", b8, gep)
			} else if pt.Kind == types.KindString {
				sdup := g.nextTmp()
				g.emit("%s = call ptr @up_str_clone_raw(ptr %s)", sdup, val)
				g.emit("store ptr %s, ptr %s", sdup, gep)
			} else {
				g.emit("store %s %s, ptr %s", llvmStorageType(pt), val, gep)
			}
		}

		// Register task with enclosing function scope (guarantees structured join before return while allowing loop-collected flows)
		taskScope := g.funcScopeID
		if taskScope == "" {
			taskScope = g.curScopeID
		}
		g.emit("call void @up_scope_add_task(i32 %s, ptr %s)", taskScope, box)
		rc := g.nextTmp()
		g.emit("%s = call i32 @pthread_create(ptr %s, ptr null, ptr %s, ptr %s)", rc, box, spec.thunkName, box)
		return box
	}

	// Form 2: `up handle` -> explicitly lift handle one scope level up
	val := g.emitExpr(u.Target)
	parentSc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_parent(i32 %s)", parentSc, g.curScopeID)
	g.emit("call void @up_promote(i64 %s, i32 %s)", val, parentSc)
	return "0"
}

func (g *LLVMGenerator) emitSideExpr(ce *ast.SideExpr) string {
	ct := g.callTarget(ce.Call)
	fn := ct.Func
	spec := g.ensureSideThunk(fn)

	szPtr := g.nextTmp()
	szVal := g.nextTmp()
	g.emit("%s = getelementptr %s, ptr null, i32 1", szPtr, spec.argStruct)
	g.emit("%s = ptrtoint ptr %s to i64", szVal, szPtr)

	box := g.nextTmp()
	g.emit("%s = call ptr @calloc(i64 1, i64 %s)", box, szVal)

	for i, a := range ce.Call.Args {
		val := g.emitExpr(a)
		pt := fn.Params[i].Type
		gep := g.nextTmp()
		g.emit("%s = getelementptr %s, ptr %s, i32 0, i32 %d", gep, spec.argStruct, box, i)
		if pt.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, val)
			g.emit("store i8 %s, ptr %s", b8, gep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(pt), val, gep)
		}
	}

	h := g.nextTmp()
	g.emit("%s = call i64 @up_side_new(ptr %s, ptr %s, i32 %d, i32 %d)", h, spec.entryName, box, ce.Pos.Line, ce.Pos.Col)
	return h
}

func (g *LLVMGenerator) packBits(val string, t *types.Type) string {
	t = t.UnwrapFreeze()
	if t == nil || t.Kind == types.KindNil {
		return "0"
	}
	switch t.Kind {
	case types.KindInt:
		return g.widenIntToI64(val, t)
	case types.KindFloat:
		if t.IsFloat32() {
			b32 := g.nextTmp()
			r := g.nextTmp()
			g.emit("%s = bitcast float %s to i32", b32, val)
			g.emit("%s = zext i32 %s to i64", r, b32)
			return r
		}
		r := g.nextTmp()
		g.emit("%s = bitcast double %s to i64", r, val)
		return r
	case types.KindBool:
		r := g.nextTmp()
		g.emit("%s = zext i1 %s to i64", r, val)
		return r
	case types.KindByte:
		r := g.nextTmp()
		g.emit("%s = zext i8 %s to i64", r, val)
		return r
	case types.KindString, types.KindFlow, types.KindFunc:
		r := g.nextTmp()
		g.emit("%s = ptrtoint ptr %s to i64", r, val)
		return r
	default:
		if t.IsSyncSharedHandle() || t.IsMetaPtr() {
			r := g.nextTmp()
			g.emit("%s = ptrtoint ptr %s to i64", r, val)
			return r
		}
		return val
	}
}

func (g *LLVMGenerator) unpackBits(bits string, t *types.Type) string {
	t = t.UnwrapFreeze()
	if t == nil || t.Kind == types.KindNil {
		return "0"
	}
	switch t.Kind {
	case types.KindInt:
		if t.IntBits() == 64 {
			return bits
		}
		r := g.nextTmp()
		g.emit("%s = trunc i64 %s to i%d", r, bits, t.IntBits())
		return r
	case types.KindFloat:
		if t.IsFloat32() {
			b32 := g.nextTmp()
			r := g.nextTmp()
			g.emit("%s = trunc i64 %s to i32", b32, bits)
			g.emit("%s = bitcast i32 %s to float", r, b32)
			return r
		}
		r := g.nextTmp()
		g.emit("%s = bitcast i64 %s to double", r, bits)
		return r
	case types.KindBool:
		r := g.nextTmp()
		g.emit("%s = trunc i64 %s to i1", r, bits)
		return r
	case types.KindByte:
		r := g.nextTmp()
		g.emit("%s = trunc i64 %s to i8", r, bits)
		return r
	case types.KindString, types.KindFlow, types.KindFunc:
		r := g.nextTmp()
		g.emit("%s = inttoptr i64 %s to ptr", r, bits)
		return r
	default:
		if t.IsSyncSharedHandle() || t.IsMetaPtr() {
			r := g.nextTmp()
			g.emit("%s = inttoptr i64 %s to ptr", r, bits)
			return r
		}
		return bits
	}
}

func (g *LLVMGenerator) emitDownExpr(d *ast.DownExpr) string {
	tt := g.exprType(d.Target)
	val := g.emitExpr(d.Target)

	// Form 1: `down flow` -> join parallel upflow, check structured error, and extract return value
	if tt.Kind == types.KindFlow {
		g.emit("call void @up_task_join_base(ptr %s, i32 %d, i32 %d)", val, d.Pos.Line, d.Pos.Col)
		g.emit("call void @up_flow_assert_ok(ptr %s, i32 %d, i32 %d)", val, d.Pos.Line, d.Pos.Col)
		if tt.Elem == nil || tt.Elem.Kind == types.KindNil {
			return "0"
		}
		return g.emitTaskLoadResult(val, tt.Elem)
	}

	// Form 2: `down side` -> resume stackful side routine and unpack yielded/returned value
	if tt.Kind == types.KindSide {
		bits := g.nextTmp()
		g.emit("%s = call i64 @up_side_resume(i64 %s, i32 %d, i32 %d)", bits, val, d.Pos.Line, d.Pos.Col)
		return g.unpackBits(bits, tt.Elem)
	}

	// Form 3: inside `side func`, `down value` yields value up to caller and suspends
	bits := g.packBits(val, tt)
	g.emit("call void @up_side_yield(i64 %s)", bits)
	return "0"
}

func (g *LLVMGenerator) emitTaskLoadResult(boxReg string, retType *types.Type) string {
	// %UpTaskRetView = { %UpTaskBase (16 bytes), i64 ret_bits } -> index 1 is ALWAYS offset 16!
	rp := g.nextTmp()
	bits := g.nextTmp()
	g.emit("%s = getelementptr { %%UpTaskBase, i64 }, ptr %s, i32 0, i32 1", rp, boxReg)
	g.emit("%s = load i64, ptr %s", bits, rp)
	switch retType.Kind {
	case types.KindInt:
		return bits
	case types.KindFloat:
		res := g.nextTmp()
		g.emit("%s = bitcast i64 %s to double", res, bits)
		return res
	case types.KindBool:
		res := g.nextTmp()
		g.emit("%s = trunc i64 %s to i1", res, bits)
		return res
	case types.KindByte:
		res := g.nextTmp()
		g.emit("%s = trunc i64 %s to i8", res, bits)
		return res
	case types.KindString:
		rkp := g.nextTmp()
		g.emit("%s = getelementptr %%UpTaskBase, ptr %s, i32 0, i32 5", rkp, boxReg)
		g.emit("store i8 0, ptr %s", rkp)
		g.emit("store i64 0, ptr %s", rp)
		raw := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = inttoptr i64 %s to ptr", raw, bits)
		g.emit("%s = call ptr @up_str_adopt_raw(ptr %s)", res, raw)
		return res
	default:
		return bits
	}
}

func formatLLVMFloat(v float64) string {
	if math.IsNaN(v) || math.IsInf(v, 0) {
		return fmt.Sprintf("0x%016X", math.Float64bits(v))
	}
	return strconv.FormatFloat(v, 'e', 17, 64)
}

func (g *LLVMGenerator) emitBinaryExpr(e *ast.BinaryExpr) string {
	if e.Op == token.AND || e.Op == token.OR {
		lhs := g.emitExpr(e.Left)
		lhsBlk := g.curBlock
		rhsLbl := g.nextLabel("logic_rhs")
		endLbl := g.nextLabel("logic_end")

		if e.Op == token.AND {
			g.emitCondBr(lhs, rhsLbl, endLbl)
		} else {
			g.emitCondBr(lhs, endLbl, rhsLbl)
		}

		g.emitLabel(rhsLbl)
		rhs := g.emitExpr(e.Right)
		rhsEndBlk := g.curBlock
		g.emitBr(endLbl)

		g.emitLabel(endLbl)
		res := g.nextTmp()
		shortVal := "false"
		if e.Op == token.OR {
			shortVal = "true"
		}
		g.emit("%s = phi i1 [ %s, %%%s ], [ %s, %%%s ]", res, shortVal, lhsBlk, rhs, rhsEndBlk)
		return res
	}

	lt := g.exprType(e.Left)
	rt := g.exprType(e.Right)
	lval := g.emitExpr(e.Left)
	rval := g.emitExpr(e.Right)
	return g.emitBinaryOpValue(e.Pos, e.Op, lt, rt, lval, rval)
}

func (g *LLVMGenerator) emitBinaryOpValue(pos token.Pos, op token.TokenType, lt, rt *types.Type, lval, rval string) string {
	lt = lt.UnwrapFreeze()
	rt = rt.UnwrapFreeze()
	res := g.nextTmp()

	if op == token.SHR && rt.Kind == types.KindClass && rt.Name == "Pipe" {
		sendVal := lval
		if lt.Kind == types.KindClass && lt.Name == "Atomic" {
			sendVal = g.nextTmp()
			g.emit("%s = call i64 @up_atomic_load(ptr %s)", sendVal, lval)
		}
		g.emit("%s = call ptr @up_chan_send(ptr %s, i64 %s)", res, rval, sendVal)
		return res
	}

	if op == token.MUL {
		if lt.BaseListElem() != nil && rt.Kind == types.KindInt {
			g.emit("%s = call i64 @up_list_repeat(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
			return res
		}
		if lt.Kind == types.KindInt && rt.BaseListElem() != nil {
			g.emit("%s = call i64 @up_list_repeat(i64 %s, i64 %s, i32 %d, i32 %d)", res, rval, lval, pos.Line, pos.Col)
			return res
		}
		if lt.Kind == types.KindString && rt.Kind == types.KindInt {
			g.emit("%s = call ptr @up_strings_repeat(ptr %s, i64 %s)", res, lval, rval)
			return res
		}
		if lt.Kind == types.KindInt && rt.Kind == types.KindString {
			g.emit("%s = call ptr @up_strings_repeat(ptr %s, i64 %s)", res, rval, lval)
			return res
		}
		if lt.Kind == types.KindList && lt.Elem.Kind == types.KindFloat && rt.Kind == types.KindFloat {
			g.emit("%s = call i64 @up_vec_scale_f64(i64 %s, double %s)", res, lval, rval)
			return res
		}
		if lt.Kind == types.KindFloat && rt.Kind == types.KindList && rt.Elem.Kind == types.KindFloat {
			g.emit("%s = call i64 @up_vec_scale_f64(i64 %s, double %s)", res, rval, lval)
			return res
		}
	}

	// Automatic 4-wide SIMD vectorization for elementwise list arithmetic operators
	if lt.Kind == types.KindList && rt.Kind == types.KindList && lt.Elem.Equal(rt.Elem) {
		if lt.Elem.Kind == types.KindFloat {
			switch op {
			case token.ADD:
				g.emit("%s = call i64 @up_vec_add_f64(i64 %s, i64 %s)", res, lval, rval)
				return res
			case token.SUB:
				g.emit("%s = call i64 @up_vec_sub_f64(i64 %s, i64 %s)", res, lval, rval)
				return res
			case token.MUL:
				g.emit("%s = call i64 @up_vec_mul_f64(i64 %s, i64 %s)", res, lval, rval)
				return res
			case token.DIV:
				g.emit("%s = call i64 @up_vec_div_f64(i64 %s, i64 %s)", res, lval, rval)
				return res
			}
		}
		if lt.Elem.Kind == types.KindInt {
			switch op {
			case token.ADD:
				g.emit("%s = call i64 @up_vec_add_i64(i64 %s, i64 %s)", res, lval, rval)
				return res
			case token.SUB:
				g.emit("%s = call i64 @up_vec_sub_i64(i64 %s, i64 %s)", res, lval, rval)
				return res
			case token.MUL:
				g.emit("%s = call i64 @up_vec_mul_i64(i64 %s, i64 %s)", res, lval, rval)
				return res
			}
		}
	}

	if op == token.AT {
		if lt.IsSimdValue() && rt.IsSimdValue() {
			g.emit("%s = call double @up_simd_dot(<4 x double> %s, <4 x double> %s)", res, lval, rval)
			return res
		}
		if lt.Kind == types.KindList && lt.Elem.Kind == types.KindFloat {
			g.emit("%s = call double @up_vec_dot_f64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
			return res
		}
		if lt.Kind == types.KindList && lt.Elem.Kind == types.KindInt {
			g.emit("%s = call i64 @up_vec_dot_i64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
			return res
		}
		if lt.Kind == types.KindList && lt.Elem.Kind == types.KindList {
			g.emit("%s = call i64 @up_matmul_f64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
			return res
		}
	}

	if lt.Kind == types.KindString && rt.Kind == types.KindString {
		if op == token.ADD {
			g.emit("%s = call ptr @up_str_concat(ptr %s, ptr %s)", res, lval, rval)
			return res
		}
		cmp := g.nextTmp()
		g.emit("%s = call i32 @up_str_cmp(ptr %s, ptr %s)", cmp, lval, rval)
		switch op {
		case token.EQ:
			g.emit("%s = icmp eq i32 %s, 0", res, cmp)
		case token.NEQ:
			g.emit("%s = icmp ne i32 %s, 0", res, cmp)
		case token.LT:
			g.emit("%s = icmp slt i32 %s, 0", res, cmp)
		case token.LTE:
			g.emit("%s = icmp sle i32 %s, 0", res, cmp)
		case token.GT:
			g.emit("%s = icmp sgt i32 %s, 0", res, cmp)
		case token.GTE:
			g.emit("%s = icmp sge i32 %s, 0", res, cmp)
		}
		return res
	}

	if lt.Kind == types.KindFloat {
		ft := llvmType(lt)
		switch op {
		case token.ADD:
			g.emit("%s = fadd %s %s, %s", res, ft, lval, rval)
		case token.SUB:
			g.emit("%s = fsub %s %s, %s", res, ft, lval, rval)
		case token.MUL:
			g.emit("%s = fmul %s %s, %s", res, ft, lval, rval)
		case token.DIV:
			g.emit("%s = fdiv %s %s, %s", res, ft, lval, rval)
		case token.FLOOR_DIV:
			q := g.nextTmp()
			g.emit("%s = fdiv %s %s, %s", q, ft, lval, rval)
			if lt.IsFloat32() {
				g.emit("%s = call float @llvm.floor.f32(float %s)", res, q)
			} else {
				g.emit("%s = call double @llvm.floor.f64(double %s)", res, q)
			}
		case token.POW:
			if lt.IsFloat32() {
				g.emit("%s = call float @llvm.pow.f32(float %s, float %s)", res, lval, rval)
			} else {
				g.emit("%s = call double @llvm.pow.f64(double %s, double %s)", res, lval, rval)
			}
		case token.EQ:
			g.emit("%s = fcmp oeq %s %s, %s", res, ft, lval, rval)
		case token.NEQ:
			g.emit("%s = fcmp one %s %s, %s", res, ft, lval, rval)
		case token.LT:
			g.emit("%s = fcmp olt %s %s, %s", res, ft, lval, rval)
		case token.LTE:
			g.emit("%s = fcmp ole %s %s, %s", res, ft, lval, rval)
		case token.GT:
			g.emit("%s = fcmp ogt %s %s, %s", res, ft, lval, rval)
		case token.GTE:
			g.emit("%s = fcmp oge %s %s, %s", res, ft, lval, rval)
		}
		return res
	}

	if lt.Kind == types.KindByte {
		switch op {
		case token.ADD:
			g.emit("%s = add i8 %s, %s", res, lval, rval)
		case token.SUB:
			g.emit("%s = sub i8 %s, %s", res, lval, rval)
		case token.MUL:
			g.emit("%s = mul i8 %s, %s", res, lval, rval)
		case token.DIV:
			g.emit("%s = udiv i8 %s, %s", res, lval, rval)
		case token.MOD:
			g.emit("%s = urem i8 %s, %s", res, lval, rval)
		case token.BIT_AND:
			g.emit("%s = and i8 %s, %s", res, lval, rval)
		case token.BIT_OR:
			g.emit("%s = or i8 %s, %s", res, lval, rval)
		case token.BIT_XOR:
			g.emit("%s = xor i8 %s, %s", res, lval, rval)
		case token.SHL:
			g.emit("%s = shl i8 %s, %s", res, lval, rval)
		case token.SHR:
			g.emit("%s = lshr i8 %s, %s", res, lval, rval)
		case token.EQ:
			g.emit("%s = icmp eq i8 %s, %s", res, lval, rval)
		case token.NEQ:
			g.emit("%s = icmp ne i8 %s, %s", res, lval, rval)
		case token.LT:
			g.emit("%s = icmp ult i8 %s, %s", res, lval, rval)
		case token.LTE:
			g.emit("%s = icmp ule i8 %s, %s", res, lval, rval)
		case token.GT:
			g.emit("%s = icmp ugt i8 %s, %s", res, lval, rval)
		case token.GTE:
			g.emit("%s = icmp uge i8 %s, %s", res, lval, rval)
		}
		return res
	}

	if lt.Kind == types.KindBool {
		if op == token.EQ {
			g.emit("%s = icmp eq i1 %s, %s", res, lval, rval)
		} else {
			g.emit("%s = icmp ne i1 %s, %s", res, lval, rval)
		}
		return res
	}

	if le := lt.BaseListElem(); le != nil && rt.BaseListElem() != nil {
		if op == token.EQ || op == token.NEQ {
			eq := g.nextTmp()
			g.emit("%s = call i1 @up_list_eq(i64 %s, i64 %s)", eq, lval, rval)
			if op == token.EQ {
				return eq
			}
			g.emit("%s = xor i1 %s, true", res, eq)
			return res
		}
		if op == token.BIT_OR {
			g.emit("%s = call i64 @up_list_union(i64 %s, i64 %s, i8 %d)", res, lval, rval, mapKeyIsStr(le))
			return res
		}
		if op == token.BIT_AND {
			g.emit("%s = call i64 @up_list_intersect(i64 %s, i64 %s, i8 %d)", res, lval, rval, mapKeyIsStr(le))
			return res
		}
	}

	if lse := lt.BaseSetElem(); lse != nil && rt.BaseSetElem() != nil {
		if op == token.EQ || op == token.NEQ {
			eq := g.nextTmp()
			g.emit("%s = call i1 @up_gmap_eq(i64 %s, i64 %s)", eq, lval, rval)
			if op == token.EQ {
				return eq
			}
			g.emit("%s = xor i1 %s, true", res, eq)
			return res
		}
		if op == token.BIT_OR {
			g.emit("%s = call i64 @up_gmap_union(i64 %s, i64 %s)", res, lval, rval)
			return res
		}
		if op == token.BIT_AND {
			g.emit("%s = call i64 @up_gmap_intersect(i64 %s, i64 %s)", res, lval, rval)
			return res
		}
	}

	if lmk, _ := lt.BaseMapTypes(); lmk != nil {
		if rmk, _ := rt.BaseMapTypes(); rmk != nil {
			if op == token.EQ || op == token.NEQ {
				eq := g.nextTmp()
				g.emit("%s = call i1 @up_gmap_eq(i64 %s, i64 %s)", eq, lval, rval)
				if op == token.EQ {
					return eq
				}
				g.emit("%s = xor i1 %s, true", res, eq)
				return res
			}
			if op == token.BIT_OR {
				g.emit("%s = call i64 @up_gmap_union(i64 %s, i64 %s)", res, lval, rval)
				return res
			}
			if op == token.BIT_AND {
				g.emit("%s = call i64 @up_gmap_intersect(i64 %s, i64 %s)", res, lval, rval)
				return res
			}
		}
	}

	if lt.Kind == types.KindUnion && rt.Kind == types.KindUnion {
		lt0 := g.nextTmp()
		lt1 := g.nextTmp()
		rt0 := g.nextTmp()
		rt1 := g.nextTmp()
		eq0 := g.nextTmp()
		eq1 := g.nextTmp()
		eq := g.nextTmp()
		g.emit("%s = extractvalue { i32, i64 } %s, 0", lt0, lval)
		g.emit("%s = extractvalue { i32, i64 } %s, 1", lt1, lval)
		g.emit("%s = extractvalue { i32, i64 } %s, 0", rt0, rval)
		g.emit("%s = extractvalue { i32, i64 } %s, 1", rt1, rval)
		g.emit("%s = icmp eq i32 %s, %s", eq0, lt0, rt0)
		g.emit("%s = icmp eq i64 %s, %s", eq1, lt1, rt1)
		g.emit("%s = and i1 %s, %s", eq, eq0, eq1)
		if op == token.EQ {
			return eq
		}
		g.emit("%s = xor i1 %s, true", res, eq)
		return res
	}

	if lt.IsHeapHandle() || rt.IsHeapHandle() || lt.Kind == types.KindNil || rt.Kind == types.KindNil {
		if op == token.EQ {
			g.emit("%s = icmp eq i64 %s, %s", res, lval, rval)
		} else {
			g.emit("%s = icmp ne i64 %s, %s", res, lval, rval)
		}
		return res
	}

	ity := llvmType(lt)
	isU := lt.IsUnsigned()
	switch op {
	case token.ADD:
		g.emit("%s = add %s %s, %s", res, ity, lval, rval)
	case token.SUB:
		g.emit("%s = sub %s %s, %s", res, ity, lval, rval)
	case token.MUL:
		g.emit("%s = mul %s %s, %s", res, ity, lval, rval)
	case token.DIV:
		if isU {
			g.emit("%s = udiv %s %s, %s", res, ity, lval, rval)
		} else if lt.IntBits() == 64 && !isPositiveConstInt(rval) {
			g.emit("%s = call i64 @up_div_i64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
		} else {
			g.emit("%s = sdiv %s %s, %s", res, ity, lval, rval)
		}
	case token.FLOOR_DIV:
		if isU {
			g.emit("%s = udiv %s %s, %s", res, ity, lval, rval)
		} else if lt.IntBits() == 64 {
			g.emit("%s = call i64 @up_floordiv_i64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
		} else {
			lw := g.widenIntToI64(lval, lt)
			rw := g.widenIntToI64(rval, rt)
			q := g.nextTmp()
			g.emit("%s = call i64 @up_floordiv_i64(i64 %s, i64 %s, i32 %d, i32 %d)", q, lw, rw, pos.Line, pos.Col)
			g.emit("%s = trunc i64 %s to %s", res, q, ity)
		}
	case token.POW:
		if lt.IntBits() == 64 {
			g.emit("%s = call i64 @up_pow_i64(i64 %s, i64 %s)", res, lval, rval)
		} else {
			lw := g.widenIntToI64(lval, lt)
			rw := g.widenIntToI64(rval, rt)
			p := g.nextTmp()
			g.emit("%s = call i64 @up_pow_i64(i64 %s, i64 %s)", p, lw, rw)
			g.emit("%s = trunc i64 %s to %s", res, p, ity)
		}
	case token.MOD:
		if isU {
			g.emit("%s = urem %s %s, %s", res, ity, lval, rval)
		} else if lt.IntBits() == 64 && !isPositiveConstInt(rval) {
			g.emit("%s = call i64 @up_mod_i64(i64 %s, i64 %s, i32 %d, i32 %d)", res, lval, rval, pos.Line, pos.Col)
		} else {
			g.emit("%s = srem %s %s, %s", res, ity, lval, rval)
		}
	case token.BIT_AND:
		g.emit("%s = and %s %s, %s", res, ity, lval, rval)
	case token.BIT_OR:
		g.emit("%s = or %s %s, %s", res, ity, lval, rval)
	case token.BIT_XOR:
		g.emit("%s = xor %s %s, %s", res, ity, lval, rval)
	case token.SHL:
		g.emit("%s = shl %s %s, %s", res, ity, lval, rval)
	case token.SHR:
		if isU {
			g.emit("%s = lshr %s %s, %s", res, ity, lval, rval)
		} else {
			g.emit("%s = ashr %s %s, %s", res, ity, lval, rval)
		}
	case token.EQ:
		g.emit("%s = icmp eq %s %s, %s", res, ity, lval, rval)
	case token.NEQ:
		g.emit("%s = icmp ne %s %s, %s", res, ity, lval, rval)
	case token.LT:
		if isU {
			g.emit("%s = icmp ult %s %s, %s", res, ity, lval, rval)
		} else {
			g.emit("%s = icmp slt %s %s, %s", res, ity, lval, rval)
		}
	case token.LTE:
		if isU {
			g.emit("%s = icmp ule %s %s, %s", res, ity, lval, rval)
		} else {
			g.emit("%s = icmp sle %s %s, %s", res, ity, lval, rval)
		}
	case token.GT:
		if isU {
			g.emit("%s = icmp ugt %s %s, %s", res, ity, lval, rval)
		} else {
			g.emit("%s = icmp sgt %s %s, %s", res, ity, lval, rval)
		}
	case token.GTE:
		if isU {
			g.emit("%s = icmp uge %s %s, %s", res, ity, lval, rval)
		} else {
			g.emit("%s = icmp sge %s %s, %s", res, ity, lval, rval)
		}
	}
	return res
}

func (g *LLVMGenerator) emitCall(call *ast.CallExpr) string {
	target := g.callTarget(call)
	if target == nil {
		return "0"
	}

	switch target.Kind {
	case types.CallSysCtor:
		sc := target.SysClass
		var argStrs []string
		if sc.Name == "Error" && len(call.Args) == 1 {
			msgVal := g.emitExpr(call.Args[0])
			argStrs = append(argStrs, "i64 -1", fmt.Sprintf("ptr %s", msgVal))
		} else {
			for i, a := range call.Args {
				val := g.emitExpr(a)
				argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(sc.CtorParams[i]), val))
			}
		}
		retTy := llvmType(types.ClassOf(sc.Name))
		res := g.nextTmp()
		g.emit("%s = call %s @%s(%s)", res, retTy, sc.CtorLLVM, strings.Join(argStrs, ", "))
		return res

	case types.CallSysStatic:
		m := target.SysMethod
		var argStrs []string
		for i, a := range call.Args {
			val := g.emitExpr(a)
			argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(m.Params[i]), val))
		}
		retTy := llvmType(m.ReturnType)
		if retTy == "void" {
			g.emit("call void @%s(%s)", m.LLVMFunc, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s @%s(%s)", res, retTy, m.LLVMFunc, strings.Join(argStrs, ", "))
		return res

	case types.CallSysMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		m := target.SysMethod
		recvVal := g.emitExpr(fa.Object)
		recvTy := llvmType(types.ClassOf(m.Owner))
		argStrs := []string{fmt.Sprintf("%s %s", recvTy, recvVal)}
		for i, a := range call.Args {
			val := g.emitExpr(a)
			argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(m.Params[i]), val))
		}
		retTy := llvmType(m.ReturnType)
		if retTy == "void" {
			g.emit("call void @%s(%s)", m.LLVMFunc, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s @%s(%s)", res, retTy, m.LLVMFunc, strings.Join(argStrs, ", "))
		return res

	case types.CallStringMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		m := target.SysMethod
		recvVal := g.emitExpr(fa.Object)
		argStrs := []string{fmt.Sprintf("ptr %s", recvVal)}
		for i, a := range call.Args {
			val := g.emitExpr(a)
			argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(m.Params[i]), val))
		}
		retTy := llvmType(m.ReturnType)
		res := g.nextTmp()
		g.emit("%s = call %s @%s(%s)", res, retTy, m.LLVMFunc, strings.Join(argStrs, ", "))
		return res

	case types.CallPrimMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		recvType := g.exprType(fa.Object).UnwrapFreeze()
		recvVal := g.emitExpr(fa.Object)
		switch target.BuiltinName {
		case "to_float":
			return g.emitNumericCast(recvVal, recvType, types.TypeFloat)
		case "to_float_prec":
			fVal := g.emitNumericCast(recvVal, recvType, types.TypeFloat)
			pVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			res := g.nextTmp()
			g.emit("%s = call ptr @up_format_float(double %s, i64 %s)", res, fVal, pVal)
			return res
		case "str_to_float_prec":
			fVal := g.nextTmp()
			g.emit("%s = call double @up_str_to_float(ptr %s)", fVal, recvVal)
			pVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			res := g.nextTmp()
			g.emit("%s = call ptr @up_format_float(double %s, i64 %s)", res, fVal, pVal)
			return res
		case "to_int":
			return g.emitNumericCast(recvVal, recvType, types.TypeInt)
		case "to_str":
			return g.emitStrSingleVal(recvVal, recvType)
		case "str_to_str":
			return recvVal
		case "str_read_n":
			offVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			nVal := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeInt)
			endVal := g.nextTmp()
			g.emit("%s = add i64 %s, %s", endVal, offVal, nVal)
			res := g.nextTmp()
			g.emit("%s = call ptr @up_str_slice(ptr %s, i64 %s, i64 %s)", res, recvVal, offVal, endVal)
			return res
		case "str_is_empty":
			ln := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = call i64 @up_str_len(ptr %s)", ln, recvVal)
			g.emit("%s = icmp eq i64 %s, 0", res, ln)
			return res
		case "count_ones":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_popcount(i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt))
			return res
		case "leading_zeros":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_clz(i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt))
			return res
		case "trailing_zeros":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_ctz(i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt))
			return res
		case "swap_bytes":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_bswap64(i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt))
			return res
		case "rotate_left":
			k := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_rotl(i64 %s, i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt), k)
			return res
		case "rotate_right":
			k := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bits_rotr(i64 %s, i64 %s)", res, g.emitNumericCast(recvVal, recvType, types.TypeInt), k)
			return res
		case "opt_is_nil", "opt_is_some":
			op := "eq"
			if target.BuiltinName == "opt_is_some" {
				op = "ne"
			}
			if recvType.Kind == types.KindNil {
				if target.BuiltinName == "opt_is_nil" {
					return "true"
				}
				return "false"
			}
			res := g.nextTmp()
			if recvType.Kind == types.KindOptional && recvType.Elem != nil && recvType.Elem.Kind == types.KindString {
				g.emit("%s = icmp %s ptr %s, null", res, op, recvVal)
			} else {
				g.emit("%s = icmp %s i64 %s, 0", res, op, recvVal)
			}
			return res
		case "opt_unwrap_or":
			defVal := g.emitExpr(call.Args[0])
			if recvType.Kind == types.KindNil {
				if target.TargetType != nil && target.TargetType.IsHeapHandle() && isAliasExpr(call.Args[0]) {
					g.emit("call void @up_mark_shared(i64 %s)", defVal)
				}
				return defVal
			}
			c := g.nextTmp()
			res := g.nextTmp()
			if target.TargetType != nil && target.TargetType.Kind == types.KindString {
				g.emit("%s = icmp eq ptr %s, null", c, recvVal)
				g.emit("%s = select i1 %s, ptr %s, ptr %s", res, c, defVal, recvVal)
			} else {
				g.emit("%s = icmp eq i64 %s, 0", c, recvVal)
				if target.TargetType != nil && target.TargetType.IsHeapHandle() && isAliasExpr(call.Args[0]) {
					lDef := g.nextLabel("uor_def")
					lEnd := g.nextLabel("uor_end")
					g.emit("br i1 %s, label %%%s, label %%%s", c, lDef, lEnd)
					g.emitLabel(lDef)
					g.emit("call void @up_mark_shared(i64 %s)", defVal)
					g.emit("br label %%%s", lEnd)
					g.emitLabel(lEnd)
				}
				g.emit("%s = select i1 %s, i64 %s, i64 %s", res, c, defVal, recvVal)
			}
			return res
		case "opt_expect":
			msgVal := g.emitExpr(call.Args[0])
			if recvType.Kind == types.KindNil {
				g.emit("call void @up_panic(ptr %s, i32 %d, i32 %d)", msgVal, call.Pos.Line, call.Pos.Col)
				g.emit("unreachable")
				g.terminated = true
				return "0"
			}
			res := g.nextTmp()
			if target.TargetType != nil && target.TargetType.Kind == types.KindString {
				g.emit("%s = call ptr @up_expect_str(ptr %s, ptr %s, i32 %d, i32 %d)", res, recvVal, msgVal, call.Pos.Line, call.Pos.Col)
			} else {
				g.emit("%s = call i64 @up_expect_handle(i64 %s, ptr %s, i32 %d, i32 %d)", res, recvVal, msgVal, call.Pos.Line, call.Pos.Col)
			}
			return res
		}
		return "0"

	case types.CallConvertTo:
		fa := call.Callee.(*ast.FieldAccessExpr)
		srcType := g.exprType(fa.Object).UnwrapFreeze()
		dstType := target.TargetType.UnwrapFreeze()
		recvVal := g.emitExpr(fa.Object)
		if srcType.Equal(dstType) && len(call.Args) == 0 {
			return recvVal
		}
		// str -> Bytes
		if srcType.Kind == types.KindString && dstType.BaseClassName() == "Bytes" {
			res := g.nextTmp()
			g.emit("%s = call i64 @up_bytes_from_str(ptr %s)", res, recvVal)
			return res
		}
		// Bytes -> str
		if srcType.BaseClassName() == "Bytes" && dstType.Kind == types.KindString {
			res := g.nextTmp()
			g.emit("%s = call ptr @up_bytes_to_str(i64 %s)", res, recvVal)
			return res
		}
		// str -> numeric
		if srcType.Kind == types.KindString && dstType.IsNumeric() {
			if dstType.Kind == types.KindFloat {
				f64 := g.nextTmp()
				g.emit("%s = call double @up_str_to_float(ptr %s)", f64, recvVal)
				return g.emitNumericCast(f64, types.TypeFloat, dstType)
			}
			i64 := g.nextTmp()
			g.emit("%s = call i64 @up_str_to_int(ptr %s)", i64, recvVal)
			return g.emitNumericCast(i64, types.TypeInt, dstType)
		}
		// numeric / bool / str -> str
		if dstType.Kind == types.KindString {
			if len(call.Args) == 1 {
				var fVal string
				if srcType.Kind == types.KindString {
					fVal = g.nextTmp()
					g.emit("%s = call double @up_str_to_float(ptr %s)", fVal, recvVal)
				} else {
					fVal = g.emitNumericCast(recvVal, srcType, types.TypeFloat)
				}
				pVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
				res := g.nextTmp()
				g.emit("%s = call ptr @up_format_float(double %s, i64 %s)", res, fVal, pVal)
				return res
			}
			return g.emitStrSingleVal(recvVal, srcType)
		}
		// numeric / bool -> bool
		if dstType.Kind == types.KindBool {
			res := g.nextTmp()
			if srcType.Kind == types.KindFloat {
				g.emit("%s = fcmp one %s %s, 0.0", res, llvmType(srcType), recvVal)
			} else {
				g.emit("%s = icmp ne %s %s, 0", res, llvmType(srcType), recvVal)
			}
			return res
		}
		// numeric / bool -> numeric
		if (srcType.IsNumeric() || srcType.Kind == types.KindBool) && dstType.IsNumeric() {
			return g.emitNumericCast(recvVal, srcType, dstType)
		}
		// list<T> / array[T|M] <-> array[T|N] / list<T> (cut/pad or clone)
		if srcType.Kind == types.KindList && dstType.Kind == types.KindList {
			elem := dstType.Elem
			targetLen := int64(-1)
			if dstType.ArrayLen > 0 {
				targetLen = dstType.ArrayLen
			}
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_fit_array(i64 %s, i64 %d, i64 %d, i8 %d, i32 %d, i32 %d)",
				res, recvVal, targetLen, llvmElemSize(elem), llvmElemKind(elem), call.Pos.Line, call.Pos.Col)
			return res
		}
		return recvVal

	case types.CallFlowGroupAdd:
		fa := call.Callee.(*ast.FieldAccessExpr)
		grpHandle := g.emitExpr(fa.Object)
		flowPtr := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		g.emit("%s = call i64 @up_fgroup_add(i64 %s, ptr %s)", res, grpHandle, flowPtr)
		return res

	case types.CallMapCtor:
		return g.emitMapCtor(target)

	case types.CallMapMethod:
		return g.emitMapMethod(call, target)

	case types.CallListChain:
		return g.emitListChainCall(call, target)

	case types.CallFlowChain:
		return g.emitFlowChainCall(call, target)

	case types.CallLambda:
		fnPtr := g.emitExpr(call.Callee)
		ft := g.exprType(call.Callee)
		var argStrs []string
		for i, a := range call.Args {
			val := g.emitExpr(a)
			val = g.emitCoerceToTarget(val, g.exprType(a), ft.Params[i])
			argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(ft.Params[i]), val))
		}
		retTy := llvmType(ft.Elem)
		if retTy == "void" {
			g.emit("call void %s(%s)", fnPtr, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s %s(%s)", res, retTy, fnPtr, strings.Join(argStrs, ", "))
		return res

	case types.CallBuiltin:
		return g.emitBuiltinCall(call, target)

	case types.CallFlowGroupCtor:
		return g.emitFlowGroupCtor(call)

	case types.CallFlowAgg:
		return g.emitFlowAgg(call, target)

	case types.CallSetCtor:
		return g.emitSetCtor(call, target)

	case types.CallSetMethod:
		return g.emitSetMethod(call, target)

	case types.CallWeakMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		wv := g.emitExpr(fa.Object)
		if target.BuiltinName == "is_alive" {
			b8 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = call i8 @up_is_alive(i64 %s)", b8, wv)
			g.emit("%s = trunc i8 %s to i1", res, b8)
			return res
		}
		res := g.nextTmp()
		g.emit("%s = call i64 @up_weak_lock(i64 %s)", res, wv)
		return res

	case types.CallPoolChain:
		return g.emitPoolChainCall(call, target)

	case types.CallAtomicPrimMethod:
		return g.emitAtomicPrimMethod(call, target)

	case types.CallWatchMethod:
		return g.emitWatchMethod(call, target)

	case types.CallWithHook:
		return g.emitWithHookCall(call, target)

	case types.CallWhenError:
		return g.emitWhenErrorCall(call, target)

	case types.CallInterfaceMethod:
		return g.emitInterfaceMethodCall(call, target)

	case types.CallLazyTerm:
		return g.emitLazyTerminal(call, target)

	case types.CallStreamSub:
		return g.emitStreamSubscribe(call, target)

	case types.CallFlowMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		taskPtr := g.emitExpr(fa.Object)
		switch target.BuiltinName {
		case "is_done":
			res := g.nextTmp()
			g.emit("%s = call i1 @up_task_is_done(ptr %s)", res, taskPtr)
			return res
		case "wait":
			g.emit("call void @up_flow_discard(ptr %s)", taskPtr)
			return "0"
		case "detach":
			g.emit("call void @up_flow_detach(ptr %s)", taskPtr)
			return "0"
		}

	case types.CallSideMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		sideType := g.exprType(fa.Object)
		sideHandle := g.emitExpr(fa.Object)
		switch target.BuiltinName {
		case "done":
			res := g.nextTmp()
			g.emit("%s = call i1 @up_side_done(i64 %s, i32 %d, i32 %d)", res, sideHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "next":
			bits := g.nextTmp()
			g.emit("%s = call i64 @up_side_resume(i64 %s, i32 %d, i32 %d)", bits, sideHandle, call.Pos.Line, call.Pos.Col)
			return g.unpackBits(bits, sideType.Elem)
		}

	case types.CallListMethod:
		fa := call.Callee.(*ast.FieldAccessExpr)
		listHandle := g.emitExpr(fa.Object)
		elem := target.ListElem
		switch target.BuiltinName {
		case "push":
			val := g.emitExpr(call.Args[0])
			ep := g.nextTmp()
			g.emit("%s = call ptr @up_list_push_slot(i64 %s, i32 %d, i32 %d)", ep, listHandle, call.Pos.Line, call.Pos.Col)
			if elem.IsHeapHandle() {
				if isAliasExpr(call.Args[0]) {
					g.emit("call void @up_mark_shared(i64 %s)", val)
				}
				sc := g.nextTmp()
				g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
				g.emit("call void @up_promote(i64 %s, i32 %s)", val, sc)
				g.emit("store i64 %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindString {
				sc := g.nextTmp()
				g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
				g.emit("call void @up_str_mark_shared(ptr %s)", val)
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, sc)
				g.emit("store ptr %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, val)
				g.emit("store i8 %s, ptr %s", b8, ep)
			} else {
				g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
			}
			return "0"

		case "pop":
			ep := g.nextTmp()
			g.emit("%s = call ptr @up_list_pop_slot(i64 %s, i32 %d, i32 %d)", ep, listHandle, call.Pos.Line, call.Pos.Col)
			if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				res := g.nextTmp()
				g.emit("%s = load i8, ptr %s", b8, ep)
				g.emit("%s = trunc i8 %s to i1", res, b8)
				return res
			}
			res := g.nextTmp()
			g.emit("%s = load %s, ptr %s", res, llvmStorageType(elem), ep)
			return res

		case "read_n":
			offVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			nVal := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeInt)
			endVal := g.nextTmp()
			g.emit("%s = add i64 %s, %s", endVal, offVal, nVal)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_slice(i64 %s, i64 %s, i64 %s, i32 %d, i32 %d)", res, listHandle, offVal, endVal, call.Pos.Line, call.Pos.Col)
			return res

		case "to_list":
			ln := g.nextTmp()
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", ln, listHandle, call.Pos.Line, call.Pos.Col)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_slice(i64 %s, i64 0, i64 %s, i32 %d, i32 %d)", res, listHandle, ln, call.Pos.Line, call.Pos.Col)
			return res

		case "len":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "cap":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_cap(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "is_empty":
			ln := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", ln, listHandle, call.Pos.Line, call.Pos.Col)
			g.emit("%s = icmp eq i64 %s, 0", res, ln)
			return res
		case "clear":
			g.emit("call void @up_list_clear(i64 %s, i32 %d, i32 %d)", listHandle, call.Pos.Line, call.Pos.Col)
			return "0"
		case "reserve":
			addVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			g.emit("call void @up_list_reserve(i64 %s, i64 %s, i32 %d, i32 %d)", listHandle, addVal, call.Pos.Line, call.Pos.Col)
			return "0"
		case "first", "last":
			ep := g.nextTmp()
			fn := "up_list_first_slot"
			if target.BuiltinName == "last" {
				fn = "up_list_last_slot"
			}
			g.emit("%s = call ptr @%s(i64 %s, i32 %d, i32 %d)", ep, fn, listHandle, call.Pos.Line, call.Pos.Col)
			if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				res := g.nextTmp()
				g.emit("%s = load i8, ptr %s", b8, ep)
				g.emit("%s = trunc i8 %s to i1", res, b8)
				return res
			}
			res := g.nextTmp()
			g.emit("%s = load %s, ptr %s", res, llvmStorageType(elem), ep)
			return res
		case "contains":
			val := g.emitExpr(call.Args[0])
			vb := g.packBits(val, elem)
			res := g.nextTmp()
			g.emit("%s = call i1 @up_list_contains(i64 %s, i64 %s)", res, listHandle, vb)
			return res
		case "index_of":
			val := g.emitExpr(call.Args[0])
			vb := g.packBits(val, elem)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_index_of(i64 %s, i64 %s)", res, listHandle, vb)
			return res
		case "reverse":
			g.emit("call void @up_list_reverse(i64 %s, i32 %d, i32 %d)", listHandle, call.Pos.Line, call.Pos.Col)
			return "0"
		case "sort":
			if elem.Kind == types.KindFloat {
				g.emit("call void @up_list_sort_f64(i64 %s, i32 %d, i32 %d)", listHandle, call.Pos.Line, call.Pos.Col)
			} else if elem.Kind == types.KindString {
				g.emit("call void @up_list_sort_str(i64 %s, i32 %d, i32 %d)", listHandle, call.Pos.Line, call.Pos.Col)
			} else {
				g.emit("call void @up_list_sort_i64(i64 %s, i32 %d, i32 %d)", listHandle, call.Pos.Line, call.Pos.Col)
			}
			return "0"
		case "insert":
			idxVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			val := g.emitExpr(call.Args[1])
			ep := g.nextTmp()
			g.emit("%s = call ptr @up_list_insert_slot(i64 %s, i64 %s, i32 %d, i32 %d)", ep, listHandle, idxVal, call.Pos.Line, call.Pos.Col)
			if elem.IsHeapHandle() {
				if isAliasExpr(call.Args[1]) {
					g.emit("call void @up_mark_shared(i64 %s)", val)
				}
				sc := g.nextTmp()
				g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
				g.emit("call void @up_promote(i64 %s, i32 %s)", val, sc)
				g.emit("store i64 %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindString {
				sc := g.nextTmp()
				g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", sc, listHandle)
				g.emit("call void @up_str_mark_shared(ptr %s)", val)
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, sc)
				g.emit("store ptr %s, ptr %s", val, ep)
			} else if elem.Kind == types.KindBool {
				b8 := g.nextTmp()
				g.emit("%s = zext i1 %s to i8", b8, val)
				g.emit("store i8 %s, ptr %s", b8, ep)
			} else {
				g.emit("store %s %s, ptr %s", llvmStorageType(elem), val, ep)
			}
			return "0"
		case "remove", "swap_remove":
			idxVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			raw := g.nextTmp()
			fn := "up_list_remove"
			if target.BuiltinName == "swap_remove" {
				fn = "up_list_swap_remove"
			}
			g.emit("%s = call i64 @%s(i64 %s, i64 %s, i32 %d, i32 %d)", raw, fn, listHandle, idxVal, call.Pos.Line, call.Pos.Col)
			return g.unpackBits(raw, elem)
		case "slice":
			sVal := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
			eVal := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeInt)
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_slice(i64 %s, i64 %s, i64 %s, i32 %d, i32 %d)", res, listHandle, sVal, eVal, call.Pos.Line, call.Pos.Col)
			return res
		case "clone":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_list_clone(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "extend":
			other := g.emitExpr(call.Args[0])
			g.emit("call void @up_list_append_all(i64 %s, i64 %s)", listHandle, other)
			return "0"
		case "join":
			sep := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call ptr @up_strings_join(i64 %s, ptr %s)", res, listHandle, sep)
			return res

		case "dot":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call double @up_vec_dot_f64(i64 %s, i64 %s, i32 %d, i32 %d)", res, listHandle, other, call.Pos.Line, call.Pos.Col)
			return res
		case "sum":
			res := g.nextTmp()
			g.emit("%s = call double @up_vec_sum_f64(i64 %s)", res, listHandle)
			return res
		case "min_val":
			res := g.nextTmp()
			g.emit("%s = call double @up_vec_min_f64(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "max_val":
			res := g.nextTmp()
			g.emit("%s = call double @up_vec_max_f64(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "abs":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_abs_f64(i64 %s)", res, listHandle)
			return res
		case "sqrt":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_sqrt_f64(i64 %s)", res, listHandle)
			return res
		case "clamp":
			loVal := g.emitExpr(call.Args[0])
			hiVal := g.emitExpr(call.Args[1])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_clamp_f64(i64 %s, double %s, double %s)", res, listHandle, loVal, hiVal)
			return res
		case "relu":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_relu_f64(i64 %s)", res, listHandle)
			return res
		case "softmax":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_softmax_f64(i64 %s)", res, listHandle)
			return res
		case "sigmoid":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_sigmoid_f64(i64 %s)", res, listHandle)
			return res
		case "norm":
			res := g.nextTmp()
			g.emit("%s = call double @up_vec_norm_f64(i64 %s)", res, listHandle)
			return res
		case "scale":
			sVal := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_scale_f64(i64 %s, double %s)", res, listHandle, sVal)
			return res
		case "add":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_add_f64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "sub":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_sub_f64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "mul":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_mul_f64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "div":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_div_f64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "fma":
			bVal := g.emitExpr(call.Args[0])
			cVal := g.emitExpr(call.Args[1])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_fma_f64(i64 %s, i64 %s, i64 %s)", res, listHandle, bVal, cVal)
			return res
		case "dot_i64":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_dot_i64(i64 %s, i64 %s, i32 %d, i32 %d)", res, listHandle, other, call.Pos.Line, call.Pos.Col)
			return res
		case "sum_i64":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_sum_i64(i64 %s)", res, listHandle)
			return res
		case "min_val_i64":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_min_i64(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "max_val_i64":
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_max_i64(i64 %s, i32 %d, i32 %d)", res, listHandle, call.Pos.Line, call.Pos.Col)
			return res
		case "scale_i64":
			sVal := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_scale_i64(i64 %s, i64 %s)", res, listHandle, sVal)
			return res
		case "add_i64":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_add_i64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "sub_i64":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_sub_i64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		case "mul_i64":
			other := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call i64 @up_vec_mul_i64(i64 %s, i64 %s)", res, listHandle, other)
			return res
		}

	case types.CallConstructor:
		cls := target.Class
		var argStrs []string
		initFn := target.Func
		if initFn == nil {
			initFn = cls.InitFunc
		}
		if initFn != nil {
			argStrs = g.emitCallArgList(call, initFn.Params, target)
		} else {
			for i, a := range call.Args {
				val := g.emitExpr(a)
				paramType := g.exprType(a)
				if i < len(cls.Fields) {
					paramType = cls.Fields[i].Type
					val = g.emitCoerceToTarget(val, g.exprType(a), paramType)
					if cls.Fields[i].Type.IsHeapHandle() && isAliasExpr(a) {
						g.emit("call void @up_mark_shared(i64 %s)", val)
					}
				}
				argStrs = append(argStrs, fmt.Sprintf("%s %s", llvmType(paramType), val))
			}
		}
		fnName := "up_ctor_" + cls.Name
		if initFn != nil && initFn != cls.InitFunc {
			fnName = "up_ctor_" + initFn.MangledName
		} else if initFn == nil && len(call.Args) == 0 {
			fnName = "up_ctor0_" + cls.Name
		}
		res := g.nextTmp()
		g.emit("%s = call i64 @%s(%s)", res, fnName, strings.Join(argStrs, ", "))
		return res

	case types.CallSuperInit:
		parent := target.Class
		if target.Func != nil {
			argStrs := []string{fmt.Sprintf("i64 %s", g.thisReg)}
			argStrs = append(argStrs, g.emitCallArgList(call, target.Func.Params, target)...)
			g.emit("call void @up_%s(%s)", target.Func.MangledName, strings.Join(argStrs, ", "))
		} else {
			payloadPtr := g.nextTmp()
			g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
				payloadPtr, g.thisReg, parent.TypeID, call.Pos.Line, call.Pos.Col)
			objSc := g.nextTmp()
			g.emit("%s = call i32 @up_handle_owner_scope(i64 %s)", objSc, g.thisReg)
			for i, a := range call.Args {
				if i < len(parent.Fields) {
					val := g.emitExpr(a)
					g.storeField(parent, payloadPtr, parent.Fields[i], val, objSc)
				}
			}
		}
		return "0"

	case types.CallSuperMethod:
		fn := target.Func
		argStrs := []string{fmt.Sprintf("i64 %s", g.thisReg)}
		argStrs = append(argStrs, g.emitCallArgList(call, fn.Params, target)...)
		retTy := llvmType(fn.ReturnType)
		if retTy == "void" {
			g.emit("call void @up_%s(%s)", fn.MangledName, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s @up_%s(%s)", res, retTy, fn.MangledName, strings.Join(argStrs, ", "))
		return res

	case types.CallFunc:
		fn := target.Func
		argStrs := g.emitCallArgList(call, fn.Params, target)
		retTy := llvmType(fn.ReturnType)
		if retTy == "void" {
			g.emit("call void @up_%s(%s)", fn.MangledName, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s @up_%s(%s)", res, retTy, fn.MangledName, strings.Join(argStrs, ", "))
		return res

	case types.CallMethod, types.CallReceiver:
		fa := call.Callee.(*ast.FieldAccessExpr)
		fn := target.Func
		recvVal := g.emitExpr(fa.Object)
		if target.Kind == types.CallMethod && target.Class != nil {
			g.emit("call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
				recvVal, target.Class.TypeID, call.Pos.Line, call.Pos.Col)
		}
		argStrs := []string{fmt.Sprintf("%s %s", llvmType(fn.ReceiverType), recvVal)}
		argStrs = append(argStrs, g.emitCallArgList(call, fn.Params, target)...)
		retTy := llvmType(fn.ReturnType)

		// Dynamic dispatch when a subclass overrides this method
		if target.Kind == types.CallMethod && target.Class != nil && len(target.Class.Subclasses) > 0 {
			type overrideEntry struct {
				tid uint32
				fn  *types.CheckedFunc
			}
			var overrides []overrideEntry
			for _, sub := range target.Class.Subclasses {
				var matched *types.CheckedFunc
				for _, sm := range sub.MethodOverloads[fa.Field] {
					if types.SameParamSignature(sm.Params, fn.Params) {
						matched = sm
						break
					}
				}
				if matched == nil {
					if sm, ok := sub.Methods[fa.Field]; ok && types.SameParamSignature(sm.Params, fn.Params) {
						matched = sm
					}
				}
				if matched != nil && matched.MangledName != fn.MangledName {
					overrides = append(overrides, overrideEntry{tid: sub.TypeID, fn: matched})
				}
			}
			if len(overrides) > 0 {
				tid := g.nextTmp()
				g.emit("%s = call i32 @up_handle_type_id(i64 %s)", tid, recvVal)
				defLbl := g.nextLabel("vcall_def")
				endLbl := g.nextLabel("vcall_end")
				subLbls := make([]string, len(overrides))
				var swCases []string
				for i, ov := range overrides {
					subLbls[i] = g.nextLabel(fmt.Sprintf("vcall_sub%d", i))
					swCases = append(swCases, fmt.Sprintf("i32 %d, label %%%s", ov.tid, subLbls[i]))
				}
				g.emit("switch i32 %s, label %%%s [ %s ]", tid, defLbl, strings.Join(swCases, " "))

				var phiEntries []string
				argJoined := strings.Join(argStrs, ", ")
				for i, ov := range overrides {
					g.emitLabel(subLbls[i])
					if retTy == "void" {
						g.emit("call void @up_%s(%s)", ov.fn.MangledName, argJoined)
					} else {
						r := g.nextTmp()
						g.emit("%s = call %s @up_%s(%s)", r, retTy, ov.fn.MangledName, argJoined)
						phiEntries = append(phiEntries, fmt.Sprintf("[ %s, %%%s ]", r, g.curBlock))
					}
					g.emitBr(endLbl)
				}
				g.emitLabel(defLbl)
				if retTy == "void" {
					g.emit("call void @up_%s(%s)", fn.MangledName, argJoined)
				} else {
					r := g.nextTmp()
					g.emit("%s = call %s @up_%s(%s)", r, retTy, fn.MangledName, argJoined)
					phiEntries = append(phiEntries, fmt.Sprintf("[ %s, %%%s ]", r, g.curBlock))
				}
				g.emitBr(endLbl)
				g.emitLabel(endLbl)
				if retTy == "void" {
					return "0"
				}
				res := g.nextTmp()
				g.emit("%s = phi %s %s", res, retTy, strings.Join(phiEntries, ", "))
				return res
			}
		}

		if retTy == "void" {
			g.emit("call void @up_%s(%s)", fn.MangledName, strings.Join(argStrs, ", "))
			return "0"
		}
		res := g.nextTmp()
		g.emit("%s = call %s @up_%s(%s)", res, retTy, fn.MangledName, strings.Join(argStrs, ", "))
		return res
	}
	return "0"
}

func (g *LLVMGenerator) emitBuiltinCall(call *ast.CallExpr, target *types.CallTarget) string {
	switch target.BuiltinName {
	case "drop":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		if at.IsSyncSharedHandle() {
			return "0"
		}
		g.emit("call void @up_down_handle(i64 %s, i32 %d, i32 %d)", val, call.Pos.Line, call.Pos.Col)
		return "0"

	case "reflect":
		at := g.exprType(call.Args[0])
		g.emitExpr(call.Args[0])
		return g.ensureTypeMeta(at)

	case "stacktrace":
		res := g.nextTmp()
		g.emit("%s = call ptr @up_stacktrace()", res)
		return res

	case "panic":
		msg := g.emitExpr(call.Args[0])
		g.emit("call void @up_panic(ptr %s, i32 %d, i32 %d)", msg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		return "0"

	case "fail":
		msg := g.emitExpr(call.Args[0])
		g.emit("call void @up_flow_fail_throw(ptr %s, i32 %d, i32 %d)", msg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		return "0"

	case "todo", "unreachable":
		msg := g.internString("not yet implemented")
		if target.BuiltinName == "unreachable" {
			msg = g.internString("entered unreachable code")
		}
		if len(call.Args) == 1 {
			msg = g.emitExpr(call.Args[0])
		}
		g.emit("call void @up_panic(ptr %s, i32 %d, i32 %d)", msg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		return "0"

	case "dbg":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		prefix := g.internString(fmt.Sprintf("[%s:%d] ", call.Pos.File, call.Pos.Line))
		sb := g.nextTmp()
		g.emit("%s = call i64 @up_strbuf_new()", sb)
		g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, prefix)
		fs := g.emitFormatValue(val, at, "")
		g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, fs)
		s := g.nextTmp()
		g.emit("%s = call ptr @up_strbuf_str(i64 %s)", s, sb)
		g.emit("call void @up_io_eprintln(ptr %s)", s)
		g.emit("call void @up_down_handle(i64 %s, i32 %d, i32 %d)", sb, call.Pos.Line, call.Pos.Col)
		return val

	case "chr":
		cp := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
		res := g.nextTmp()
		g.emit("%s = call ptr @up_chr(i64 %s)", res, cp)
		return res

	case "ord":
		sv := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		g.emit("%s = call i64 @up_ord(ptr %s)", res, sv)
		return res

	case "cap":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		if mk, _ := at.BaseMapTypes(); mk != nil {
			g.emit("%s = call i64 @up_gmap_cap(i64 %s)", res, val)
		} else {
			g.emit("%s = call i64 @up_list_cap(i64 %s, i32 %d, i32 %d)", res, val, call.Pos.Line, call.Pos.Col)
		}
		return res

	case "clear":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		if mk, _ := at.BaseMapTypes(); mk != nil {
			g.emit("call void @up_gmap_clear(i64 %s)", val)
		} else {
			g.emit("call void @up_list_clear(i64 %s, i32 %d, i32 %d)", val, call.Pos.Line, call.Pos.Col)
		}
		return "0"

	case "copy":
		dst := g.emitExpr(call.Args[0])
		src := g.emitExpr(call.Args[1])
		res := g.nextTmp()
		g.emit("%s = call i64 @up_list_copy(i64 %s, i64 %s, i32 %d, i32 %d)", res, dst, src, call.Pos.Line, call.Pos.Col)
		return res

	case "map_cap":
		mh := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		g.emit("%s = call i64 @up_gmap_cap(i64 %s)", res, mh)
		return res

	case "is_nil", "is_some":
		at := g.exprType(call.Args[0]).UnwrapFreeze()
		val := g.emitExpr(call.Args[0])
		if at.Kind == types.KindNil {
			if target.BuiltinName == "is_nil" {
				return "true"
			}
			return "false"
		}
		op := "eq"
		if target.BuiltinName == "is_some" {
			op = "ne"
		}
		res := g.nextTmp()
		if at.Kind == types.KindString || (at.Kind == types.KindOptional && at.Elem != nil && at.Elem.Kind == types.KindString) {
			g.emit("%s = icmp %s ptr %s, null", res, op, val)
		} else {
			g.emit("%s = icmp %s i64 %s, 0", res, op, val)
		}
		return res

	case "unwrap_or":
		at := g.exprType(call.Args[0]).UnwrapFreeze()
		val := g.emitExpr(call.Args[0])
		defVal := g.emitExpr(call.Args[1])
		if at.Kind == types.KindNil {
			if target.TargetType != nil && target.TargetType.IsHeapHandle() && isAliasExpr(call.Args[1]) {
				g.emit("call void @up_mark_shared(i64 %s)", defVal)
			}
			return defVal
		}
		c := g.nextTmp()
		res := g.nextTmp()
		if target.TargetType != nil && target.TargetType.Kind == types.KindString {
			g.emit("%s = icmp eq ptr %s, null", c, val)
			g.emit("%s = select i1 %s, ptr %s, ptr %s", res, c, defVal, val)
		} else {
			g.emit("%s = icmp eq i64 %s, 0", c, val)
			if target.TargetType != nil && target.TargetType.IsHeapHandle() && isAliasExpr(call.Args[1]) {
				lDef := g.nextLabel("uor_def")
				lEnd := g.nextLabel("uor_end")
				g.emit("br i1 %s, label %%%s, label %%%s", c, lDef, lEnd)
				g.emitLabel(lDef)
				g.emit("call void @up_mark_shared(i64 %s)", defVal)
				g.emit("br label %%%s", lEnd)
				g.emitLabel(lEnd)
			}
			g.emit("%s = select i1 %s, i64 %s, i64 %s", res, c, defVal, val)
		}
		return res

	case "expect":
		at := g.exprType(call.Args[0]).UnwrapFreeze()
		val := g.emitExpr(call.Args[0])
		msgVal := g.emitExpr(call.Args[1])
		if at.Kind == types.KindNil {
			g.emit("call void @up_panic(ptr %s, i32 %d, i32 %d)", msgVal, call.Pos.Line, call.Pos.Col)
			g.emit("unreachable")
			g.terminated = true
			return "0"
		}
		res := g.nextTmp()
		if target.TargetType != nil && target.TargetType.Kind == types.KindString {
			g.emit("%s = call ptr @up_expect_str(ptr %s, ptr %s, i32 %d, i32 %d)", res, val, msgVal, call.Pos.Line, call.Pos.Col)
		} else {
			g.emit("%s = call i64 @up_expect_handle(i64 %s, ptr %s, i32 %d, i32 %d)", res, val, msgVal, call.Pos.Line, call.Pos.Col)
		}
		return res

	case "floor", "ceil", "round", "trunc":
		fv := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeFloat)
		res := g.nextTmp()
		g.emit("%s = call double @up_math_%s(double %s)", res, target.BuiltinName, fv)
		return res

	case "pow":
		a := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeFloat)
		b := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeFloat)
		res := g.nextTmp()
		g.emit("%s = call double @up_math_pow(double %s, double %s)", res, a, b)
		return res

	case "sign":
		at := g.exprType(call.Args[0]).UnwrapFreeze()
		val := g.emitExpr(call.Args[0])
		if at.Kind == types.KindFloat {
			gt := g.nextTmp()
			lt := g.nextTmp()
			s1 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = fcmp ogt double %s, 0.0", gt, val)
			g.emit("%s = fcmp olt double %s, 0.0", lt, val)
			g.emit("%s = select i1 %s, double -1.0, double 0.0", s1, lt)
			g.emit("%s = select i1 %s, double 1.0, double %s", res, gt, s1)
			return res
		}
		iv := g.emitNumericCast(val, at, types.TypeInt)
		gt := g.nextTmp()
		lt := g.nextTmp()
		s1 := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = icmp sgt i64 %s, 0", gt, iv)
		g.emit("%s = icmp slt i64 %s, 0", lt, iv)
		g.emit("%s = select i1 %s, i64 -1, i64 0", s1, lt)
		g.emit("%s = select i1 %s, i64 1, i64 %s", res, gt, s1)
		return res

	case "is_nan", "is_inf", "is_finite":
		fv := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeFloat)
		fn := "up_math_isnan"
		if target.BuiltinName == "is_inf" {
			fn = "up_math_isinf"
		} else if target.BuiltinName == "is_finite" {
			fn = "up_math_isfinite"
		}
		res := g.nextTmp()
		g.emit("%s = call i1 @%s(double %s)", res, fn, fv)
		return res

	case "clamp":
		rt := target.TargetType
		if rt != nil && rt.Kind == types.KindString {
			x := g.emitExpr(call.Args[0])
			lo := g.emitExpr(call.Args[1])
			hi := g.emitExpr(call.Args[2])
			c1 := g.nextTmp()
			b1 := g.nextTmp()
			t1 := g.nextTmp()
			c2 := g.nextTmp()
			b2 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = call i32 @strcmp(ptr %s, ptr %s)", c1, x, lo)
			g.emit("%s = icmp slt i32 %s, 0", b1, c1)
			g.emit("%s = select i1 %s, ptr %s, ptr %s", t1, b1, lo, x)
			g.emit("%s = call i32 @strcmp(ptr %s, ptr %s)", c2, t1, hi)
			g.emit("%s = icmp sgt i32 %s, 0", b2, c2)
			g.emit("%s = select i1 %s, ptr %s, ptr %s", res, b2, hi, t1)
			return res
		}
		if rt != nil && rt.Kind == types.KindFloat {
			x := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeFloat)
			lo := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeFloat)
			hi := g.emitNumericCast(g.emitExpr(call.Args[2]), g.exprType(call.Args[2]).UnwrapFreeze(), types.TypeFloat)
			b1 := g.nextTmp()
			t1 := g.nextTmp()
			b2 := g.nextTmp()
			res := g.nextTmp()
			g.emit("%s = fcmp olt double %s, %s", b1, x, lo)
			g.emit("%s = select i1 %s, double %s, double %s", t1, b1, lo, x)
			g.emit("%s = fcmp ogt double %s, %s", b2, t1, hi)
			g.emit("%s = select i1 %s, double %s, double %s", res, b2, hi, t1)
			return res
		}
		x := g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]).UnwrapFreeze(), types.TypeInt)
		lo := g.emitNumericCast(g.emitExpr(call.Args[1]), g.exprType(call.Args[1]).UnwrapFreeze(), types.TypeInt)
		hi := g.emitNumericCast(g.emitExpr(call.Args[2]), g.exprType(call.Args[2]).UnwrapFreeze(), types.TypeInt)
		b1 := g.nextTmp()
		t1 := g.nextTmp()
		b2 := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = icmp slt i64 %s, %s", b1, x, lo)
		g.emit("%s = select i1 %s, i64 %s, i64 %s", t1, b1, lo, x)
		g.emit("%s = icmp sgt i64 %s, %s", b2, t1, hi)
		g.emit("%s = select i1 %s, i64 %s, i64 %s", res, b2, hi, t1)
		return res

	case "syscall":
		var argStrs []string
		for _, a := range call.Args {
			val := g.emitExpr(a)
			argStrs = append(argStrs, fmt.Sprintf("i64 %s", val))
		}
		res := g.nextTmp()
		g.emit("%s = call i64 (i64, ...) @syscall(%s)", res, strings.Join(argStrs, ", "))
		return res

	case "format":
		return g.emitFormatBuiltin(call)

	case "input":
		if len(call.Args) == 1 {
			p := g.emitExpr(call.Args[0])
			res := g.nextTmp()
			g.emit("%s = call ptr @up_io_input(ptr %s)", res, p)
			return res
		}
		res := g.nextTmp()
		g.emit("%s = call ptr @up_io_read_line()", res)
		return res

	case "read_line":
		res := g.nextTmp()
		g.emit("%s = call ptr @up_io_read_line()", res)
		return res

	case "sleep":
		ms := g.emitExpr(call.Args[0])
		g.emit("call void @up_time_sleep_ms(i64 %s)", ms)
		return "0"

	case "write", "eprint":
		sb := g.nextTmp()
		g.emit("%s = call i64 @up_strbuf_new()", sb)
		sp := g.internString(" ")
		for i, a := range call.Args {
			if i > 0 {
				g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, sp)
			}
			at := g.exprType(a)
			val := g.emitExpr(a)
			fs := g.emitFormatValue(val, at, "")
			g.emit("call i64 @up_strbuf_append(i64 %s, ptr %s)", sb, fs)
		}
		s := g.nextTmp()
		g.emit("%s = call ptr @up_strbuf_str(i64 %s)", s, sb)
		if target.BuiltinName == "write" {
			g.emit("call void @up_io_print(ptr %s)", s)
			g.emit("call void @up_io_flush()")
		} else {
			g.emit("call void @up_io_eprintln(ptr %s)", s)
		}
		g.emit("call void @up_down_handle(i64 %s, i32 %d, i32 %d)", sb, call.Pos.Line, call.Pos.Col)
		return "0"

	case "print":
		for i, a := range call.Args {
			if i > 0 {
				g.emit("call void @up_print_space()")
			}
			at := g.exprType(a)
			val := g.emitExpr(a)
			g.emitPrintSingleVal(val, at)
		}
		g.emit("call void @up_print_newline()")
		return "0"

	case "array":
		return g.emitArrayBuiltin(call, target.ListElem)

	case "pipe":
		capReg := "8"
		if len(call.Args) == 1 {
			capReg = g.emitExpr(call.Args[0])
		}
		p := g.nextTmp()
		g.emit("%s = call ptr @up_chan_new(i64 %s)", p, capReg)
		return p

	case "list":
		countVal := g.emitExpr(call.Args[0])
		fillVal := g.emitExpr(call.Args[1])
		elem := target.ListElem
		h := g.nextTmp()
		g.emit("%s = call i64 @up_list_new(i32 %s, i64 %s, i64 %d, i8 %d, i32 %d, i32 %d)",
			h, g.curScopeID, countVal, llvmElemSize(elem), llvmElemKind(elem), call.Pos.Line, call.Pos.Col)
		if elem.IsHeapHandle() {
			g.emit("call void @up_mark_shared(i64 %s)", fillVal)
			g.emit("call void @up_promote(i64 %s, i32 %s)", fillVal, g.curScopeID)
		} else if elem.Kind == types.KindString {
			g.emit("call void @up_str_mark_shared(ptr %s)", fillVal)
			g.emit("call void @up_str_promote(ptr %s, i32 %s)", fillVal, g.curScopeID)
		}
		// Fill loop
		idxAlloca := g.nextTmp()
		g.emitEntry("%s = alloca i64", idxAlloca)
		g.emit("store i64 0, ptr %s", idxAlloca)
		condLbl := g.nextLabel("lfill_cond")
		bodyLbl := g.nextLabel("lfill_body")
		endLbl := g.nextLabel("lfill_end")
		g.emitBr(condLbl)
		g.emitLabel(condLbl)
		ci := g.nextTmp()
		cmp := g.nextTmp()
		g.emit("%s = load i64, ptr %s", ci, idxAlloca)
		g.emit("%s = icmp slt i64 %s, %s", cmp, ci, countVal)
		g.emitCondBr(cmp, bodyLbl, endLbl)
		g.emitLabel(bodyLbl)
		ep := g.nextTmp()
		g.emit("%s = call ptr @up_list_elem_ptr(i64 %s, i64 %s, i32 %d, i32 %d)", ep, h, ci, call.Pos.Line, call.Pos.Col)
		if elem.Kind == types.KindBool {
			b8 := g.nextTmp()
			g.emit("%s = zext i1 %s to i8", b8, fillVal)
			g.emit("store i8 %s, ptr %s", b8, ep)
		} else {
			g.emit("store %s %s, ptr %s", llvmStorageType(elem), fillVal, ep)
		}
		ni := g.nextTmp()
		g.emit("%s = add i64 %s, 1", ni, ci)
		g.emit("store i64 %s, ptr %s", ni, idxAlloca)
		g.emitBr(condLbl)
		g.emitLabel(endLbl)
		return h

	case "len":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		if at.Kind == types.KindString {
			g.emit("%s = call i64 @up_str_len(ptr %s)", res, val)
		} else if mk, _ := at.BaseMapTypes(); mk != nil || at.BaseSetElem() != nil {
			g.emit("%s = call i64 @up_gmap_len(i64 %s)", res, val)
		} else {
			g.emit("%s = call i64 @up_list_len(i64 %s, i32 %d, i32 %d)", res, val, call.Pos.Line, call.Pos.Col)
		}
		return res

	case "assert_true", "assert_false":
		cond := g.emitExpr(call.Args[0])
		if target.BuiltinName == "assert_false" {
			inv := g.nextTmp()
			g.emit("%s = xor i1 %s, true", inv, cond)
			cond = inv
		}
		okLbl := g.nextLabel("abool_ok")
		failLbl := g.nextLabel("abool_fail")
		g.emitCondBr(cond, okLbl, failLbl)
		g.emitLabel(failLbl)
		msgReg := g.internString(target.BuiltinName + " failed")
		if len(call.Args) == 2 {
			msgReg = g.emitExpr(call.Args[1])
		}
		g.emit("call void @up_assert_fail(ptr %s, i32 %d, i32 %d)", msgReg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		g.emitLabel(okLbl)
		return "0"

	case "assert_eq", "assert_ne", "assert_lt", "assert_le", "assert_gt", "assert_ge":
		lt := g.exprType(call.Args[0]).UnwrapFreeze()
		rt := g.exprType(call.Args[1]).UnwrapFreeze()
		lv := g.emitExpr(call.Args[0])
		rv := g.emitExpr(call.Args[1])
		eqReg := g.nextTmp()
		if lt.Kind == types.KindString && rt.Kind == types.KindString {
			cmp := g.nextTmp()
			g.emit("%s = call i32 @strcmp(ptr %s, ptr %s)", cmp, lv, rv)
			spred := "eq"
			switch target.BuiltinName {
			case "assert_ne":
				spred = "ne"
			case "assert_lt":
				spred = "slt"
			case "assert_le":
				spred = "sle"
			case "assert_gt":
				spred = "sgt"
			case "assert_ge":
				spred = "sge"
			}
			g.emit("%s = icmp %s i32 %s, 0", eqReg, spred, cmp)
		} else if lt.Kind == types.KindFloat || rt.Kind == types.KindFloat {
			lf := g.emitNumericCast(lv, lt, types.TypeFloat)
			rf := g.emitNumericCast(rv, rt, types.TypeFloat)
			fpred := "oeq"
			switch target.BuiltinName {
			case "assert_ne":
				fpred = "one"
			case "assert_lt":
				fpred = "olt"
			case "assert_le":
				fpred = "ole"
			case "assert_gt":
				fpred = "ogt"
			case "assert_ge":
				fpred = "oge"
			}
			g.emit("%s = fcmp %s double %s, %s", eqReg, fpred, lf, rf)
		} else {
			li := g.emitNumericCast(lv, lt, types.TypeInt)
			ri := g.emitNumericCast(rv, rt, types.TypeInt)
			ipred := "eq"
			switch target.BuiltinName {
			case "assert_ne":
				ipred = "ne"
			case "assert_lt":
				ipred = "slt"
			case "assert_le":
				ipred = "sle"
			case "assert_gt":
				ipred = "sgt"
			case "assert_ge":
				ipred = "sge"
			}
			g.emit("%s = icmp %s i64 %s, %s", eqReg, ipred, li, ri)
		}
		okLbl := g.nextLabel("aeq_ok")
		failLbl := g.nextLabel("aeq_fail")
		g.emitCondBr(eqReg, okLbl, failLbl)
		g.emitLabel(failLbl)
		msgReg := g.internString(target.BuiltinName + " failed")
		if len(call.Args) == 3 {
			msgReg = g.emitExpr(call.Args[2])
		}
		g.emit("call void @up_assert_fail(ptr %s, i32 %d, i32 %d)", msgReg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		g.emitLabel(okLbl)
		return "0"

	case "assert_no_leak":
		live := g.nextTmp()
		g.emit("%s = call i64 @up_mem_live()", live)
		isZero := g.nextTmp()
		g.emit("%s = icmp eq i64 %s, 0", isZero, live)
		okLbl := g.nextLabel("noleak_ok")
		failLbl := g.nextLabel("noleak_fail")
		g.emitCondBr(isZero, okLbl, failLbl)
		g.emitLabel(failLbl)
		msgReg := g.internString("memory leak detected (mem_live() != 0)")
		g.emit("call void @up_assert_fail(ptr %s, i32 %d, i32 %d)", msgReg, call.Pos.Line, call.Pos.Col)
		g.emit("unreachable")
		g.terminated = true
		g.emitLabel(okLbl)
		return "0"

	case "sqrt":
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		g.emit("%s = call double @llvm.sqrt.f64(double %s)", res, val)
		return res

	case "abs":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		if at.Kind == types.KindFloat {
			g.emit("%s = call double @llvm.fabs.f64(double %s)", res, val)
		} else {
			neg := g.nextTmp()
			isNeg := g.nextTmp()
			g.emit("%s = icmp slt i64 %s, 0", isNeg, val)
			g.emit("%s = sub i64 0, %s", neg, val)
			g.emit("%s = select i1 %s, i64 %s, i64 %s", res, isNeg, neg, val)
		}
		return res

	case "min", "max":
		at := g.exprType(call.Args[0]).UnwrapFreeze()
		bt := g.exprType(call.Args[1]).UnwrapFreeze()
		a := g.emitExpr(call.Args[0])
		b := g.emitExpr(call.Args[1])
		cmp := g.nextTmp()
		res := g.nextTmp()
		if at.Kind == types.KindString {
			sc := g.nextTmp()
			pred := "slt"
			if target.BuiltinName == "max" {
				pred = "sgt"
			}
			g.emit("%s = call i32 @strcmp(ptr %s, ptr %s)", sc, a, b)
			g.emit("%s = icmp %s i32 %s, 0", cmp, pred, sc)
			g.emit("%s = select i1 %s, ptr %s, ptr %s", res, cmp, a, b)
		} else if at.Kind == types.KindFloat || bt.Kind == types.KindFloat {
			af := g.emitNumericCast(a, at, types.TypeFloat)
			bf := g.emitNumericCast(b, bt, types.TypeFloat)
			pred := "olt"
			if target.BuiltinName == "max" {
				pred = "ogt"
			}
			g.emit("%s = fcmp %s double %s, %s", cmp, pred, af, bf)
			g.emit("%s = select i1 %s, double %s, double %s", res, cmp, af, bf)
		} else {
			pred := "slt"
			if target.BuiltinName == "max" {
				pred = "sgt"
			}
			if at.Kind == types.KindByte {
				pred = "ult"
				if target.BuiltinName == "max" {
					pred = "ugt"
				}
			}
			g.emit("%s = icmp %s %s %s, %s", cmp, pred, llvmType(at), a, b)
			g.emit("%s = select i1 %s, %s %s, %s %s", res, cmp, llvmType(at), a, llvmType(at), b)
		}
		return res

	case "format_float":
		v := g.emitExpr(call.Args[0])
		p := g.emitExpr(call.Args[1])
		res := g.nextTmp()
		g.emit("%s = call ptr @up_format_float(double %s, i64 %s)", res, v, p)
		return res

	case "clock_ms":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_clock_ms()", res)
		return res

	case "str":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		return g.emitStrSingleVal(val, at)

	case "int":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt)

	case "int4":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt4)

	case "int8":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt8)

	case "int16":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt16)

	case "int32":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt32)

	case "int64":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeInt64)

	case "uint", "uint64":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeUint)

	case "uint4":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeUint4)

	case "uint8":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeUint8)

	case "uint16":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeUint16)

	case "uint32":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeUint32)

	case "float", "float64":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeFloat)

	case "float32":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeFloat32)

	case "byte":
		return g.emitNumericCast(g.emitExpr(call.Args[0]), g.exprType(call.Args[0]), types.TypeByte)

	case "bool":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		switch at.Kind {
		case types.KindBool:
			return val
		case types.KindInt:
			g.emit("%s = icmp ne i64 %s, 0", res, val)
			return res
		case types.KindFloat:
			g.emit("%s = fcmp one double %s, 0.0", res, val)
			return res
		case types.KindByte:
			g.emit("%s = icmp ne i8 %s, 0", res, val)
			return res
		case types.KindString:
			ln := g.nextTmp()
			g.emit("%s = call i64 @up_str_len(ptr %s)", ln, val)
			g.emit("%s = icmp ne i64 %s, 0", res, ln)
			return res
		case types.KindNil:
			return "false"
		default:
			g.emit("%s = icmp ne i64 %s, 0", res, val)
			return res
		}

	case "typeof":
		at := g.exprType(call.Args[0])
		g.emitExpr(call.Args[0])
		return g.internString(at.String())

	case "is_alive":
		val := g.emitExpr(call.Args[0])
		b8 := g.nextTmp()
		res := g.nextTmp()
		g.emit("%s = call i8 @up_is_alive(i64 %s)", b8, val)
		g.emit("%s = trunc i8 %s to i1", res, b8)
		return res

	case "weak":
		return g.emitExpr(call.Args[0])

	case "mem_live":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_mem_live()", res)
		return res

	case "mem_str_live":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_mem_str_live()", res)
		return res

	case "take":
		if fa, ok := call.Args[0].(*ast.FieldAccessExpr); ok {
			objType := g.exprType(fa.Object)
			cls := g.res.Classes[objType.BaseClassName()]
			if cls != nil {
				if fi := cls.FieldMap[fa.Field]; fi != nil {
					objHandle := g.emitExpr(fa.Object)
					payloadPtr := g.nextTmp()
					g.emit("%s = call ptr @up_deref(i64 %s, i32 %d, i32 %d, i32 %d)",
						payloadPtr, objHandle, cls.TypeID, fa.Pos.Line, fa.Pos.Col)
					gep := g.nextTmp()
					g.emit("%s = getelementptr %%struct.%s, ptr %s, i32 0, i32 %d", gep, cls.Name, payloadPtr, fi.Index)
					stTy := llvmStorageType(fi.Type)
					if fi.Type.Kind == types.KindBool {
						b8 := g.nextTmp()
						res := g.nextTmp()
						g.emit("%s = load i8, ptr %s", b8, gep)
						g.emit("store i8 0, ptr %s", gep)
						g.emit("%s = trunc i8 %s to i1", res, b8)
						return res
					}
					res := g.nextTmp()
					g.emit("%s = load %s, ptr %s, !tbaa !16", res, stTy, gep)
					zeroV := "0"
					if stTy == "ptr" {
						zeroV = "null"
					} else if stTy == "double" {
						zeroV = "0.0"
					}
					g.emit("store %s %s, ptr %s, !tbaa !16", stTy, zeroV, gep)
					ftUnwrapped := fi.Type
					if ftUnwrapped.Kind == types.KindOptional && ftUnwrapped.Elem != nil {
						ftUnwrapped = ftUnwrapped.Elem
					}
					if fi.Type.IsHeapHandle() || ftUnwrapped.IsHeapHandle() {
						g.emit("call void @up_take_handle(i64 %s)", res)
					} else if ftUnwrapped.Kind == types.KindString {
						g.emit("call void @up_str_demote_if_unique(ptr %s)", res)
					}
					return res
				}
			}
		}
		return g.emitExpr(call.Args[0])

	case "hash":
		at := g.exprType(call.Args[0])
		val := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		switch {
		case at.Kind == types.KindString:
			g.emit("%s = call i64 @up_hash_str(ptr %s)", res, val)
		case at.Kind == types.KindFloat:
			g.emit("%s = call i64 @up_hash_f64(double %s)", res, val)
		case at.Kind == types.KindInt:
			g.emit("%s = call i64 @up_hash_i64(i64 %s)", res, val)
		case at.Kind == types.KindByte:
			z := g.nextTmp()
			g.emit("%s = zext i8 %s to i64", z, val)
			g.emit("%s = call i64 @up_hash_i64(i64 %s)", res, z)
		case at.Kind == types.KindBool:
			z := g.nextTmp()
			g.emit("%s = zext i1 %s to i64", z, val)
			g.emit("%s = call i64 @up_hash_i64(i64 %s)", res, z)
		case at.BaseListElem() != nil:
			g.emit("%s = call i64 @up_list_hash(i64 %s)", res, val)
		case func() bool { mk, _ := at.BaseMapTypes(); return mk != nil }():
			g.emit("%s = call i64 @up_gmap_hash(i64 %s)", res, val)
		default:
			g.emit("%s = call i64 @up_hash_i64(i64 %s)", res, val)
		}
		return res

	case "is_frozen":
		at := g.exprType(call.Args[0])
		g.emitExpr(call.Args[0])
		if at != nil && at.IsFrozenType() {
			return "true"
		}
		return "false"

	case "mem_freed":
		res := g.nextTmp()
		g.emit("%s = call i64 @up_mem_freed()", res)
		return res

	case "json_from_map_map", "json_stringify_map":
		mv := target.MapVal
		vk := 0
		if mv != nil {
			switch mv.UnwrapFreeze().Kind {
			case types.KindFloat:
				vk = 1
			case types.KindString:
				vk = 2
			case types.KindBool:
				vk = 3
			}
		}
		mh := g.emitExpr(call.Args[0])
		res := g.nextTmp()
		if target.BuiltinName == "json_from_map_map" {
			g.emit("%s = call i64 @up_json_from_map(i64 %s, i8 %d)", res, mh, vk)
		} else {
			g.emit("%s = call ptr @up_json_stringify_map(i64 %s, i8 %d)", res, mh, vk)
		}
		return res
	}
	return "0"
}
