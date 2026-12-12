package ast

import (
	"reflect"
	"testing"

	"github.com/KennethanCeyer/up/src/token"
)

func walkAndExerciseNode(t *testing.T, v reflect.Value, seen map[uintptr]bool) {
	t.Helper()
	if !v.IsValid() {
		return
	}
	if v.Kind() == reflect.Interface && !v.IsNil() {
		v = v.Elem()
	}
	if v.Kind() == reflect.Pointer {
		if v.IsNil() {
			return
		}
		ptr := v.Pointer()
		if seen[ptr] {
			return
		}
		seen[ptr] = true
		if node, ok := v.Interface().(Node); ok {
			_ = node.NodePos()
			_ = node.String()
		}
		if s, ok := v.Interface().(Stmt); ok {
			s.stmtNode()
		}
		if e, ok := v.Interface().(Expr); ok {
			e.exprNode()
		}
		v = v.Elem()
	}
	switch v.Kind() {
	case reflect.Struct:
		for i := 0; i < v.NumField(); i++ {
			walkAndExerciseNode(t, v.Field(i), seen)
		}
	case reflect.Slice:
		for i := 0; i < v.Len(); i++ {
			walkAndExerciseNode(t, v.Index(i), seen)
		}
	}
}

func TestAllASTNodesStringAndPos(t *testing.T) {
	pos := token.Pos{Line: 1, Col: 1}
	tInt := &TypeRef{Name: "int", Pos: pos}
	tOpt := &TypeRef{Name: "int", Optional: true, Pos: pos}
	tList := &TypeRef{IsList: true, Elem: tInt, Pos: pos}
	tMap := &TypeRef{Name: "Map", TypeArgs: []*TypeRef{{Name: "str"}, tInt}, Pos: pos}
	tTuple := &TypeRef{IsTuple: true, TupleElems: []*TypeRef{tInt, tOpt}, Pos: pos}
	tFn := &TypeRef{IsFunc: true, FuncParams: []*TypeRef{tInt}, FuncReturn: tInt, Pos: pos}
	tUnion := &TypeRef{Union: []*TypeRef{tInt, {Name: "float"}}, Pos: pos}
	tInter := &TypeRef{Intersect: []*TypeRef{{Name: "A"}, {Name: "B"}}, Pos: pos}
	tLit := &TypeRef{LiteralStr: "name", Pos: pos}
	var nilTR *TypeRef
	_ = nilTR.String()
	for _, tr := range []*TypeRef{tInt, tOpt, tList, tMap, tTuple, tFn, tUnion, tInter, tLit} {
		if tr.String() == "" {
			t.Fatalf("empty TypeRef.String() for %#v", tr)
		}
	}

	id := &IdentExpr{Name: "x", Pos: pos}
	intLit := &IntLit{Value: 42, Pos: pos}
	fltLit := &FloatLit{Value: 3.5, Raw: "3.5", Pos: pos}
	strLit := &StringLit{Value: "hi", Pos: pos}
	byteLit := &ByteLit{Value: 'a', Pos: pos}
	boolLit := &BoolLit{Value: true, Pos: pos}
	nilLit := &NilLit{Pos: pos}
	blk := &BlockStmt{Stmts: []Stmt{&PassStmt{Pos: pos}}, Pos: pos}

	prog := &Program{
		Imports: []*ImportDecl{
			{ModulePath: "math", Alias: "m", Pos: pos},
			{ModulePath: "file", Items: []ImportItem{{Name: "open", Alias: "o"}}, Pos: pos},
		},
		TypeDecls: []*TypeDecl{{Name: "Num", Expr: tUnion, Pos: pos}},
		Interfaces: []*InterfaceDecl{
			{Name: "I", Supers: []*TypeRef{{Name: "BaseI"}}, Methods: []*InterfaceMethod{{Name: "m", Params: []*Param{{Name: "a", Type: tInt, Pos: pos}}, ReturnType: tInt, Pos: pos}}, Pos: pos},
		},
		Classes: []*ClassDecl{
			{
				Name: "C", BaseType: &TypeRef{Name: "P"}, Supers: []*TypeRef{{Name: "P"}, {Name: "I"}}, TypeParams: []string{"T"},
				Where:      []*WhereClause{{TypeParam: "T", Constraints: []string{"Numeric"}, Pos: pos}},
				IsAbstract: true,
				Fields:     []*FieldDecl{{Name: "f", Type: tInt, Default: intLit, IsConst: true, Visibility: VisPublic, Pos: pos}},
				Methods: []*FuncDecl{{
					Name: "foo", IsVirtual: true, IsAbstract: false, Visibility: VisPublic,
					ReceiverType: &TypeRef{Name: "C"},
					Decorators:   []*Decorator{{Name: "log", Args: []Expr{strLit}, Pos: pos}},
					Params:       []*Param{{Name: "a", Type: tInt, IsVariadic: true, Pos: pos}},
					ReturnType:   tInt, Body: blk, Pos: pos,
				}},
				Pos: pos,
			},
		},
		Functions: []*FuncDecl{
			{
				Name: "main", IsSide: true, TypeParams: []string{"T"},
				Where:      []*WhereClause{{TypeParam: "T", Constraints: []string{"Comparable"}, Pos: pos}},
				ReturnType: tTuple,
				Body: &BlockStmt{
					Stmts: []Stmt{
						&VarDeclStmt{Name: "v", Type: tInt, Value: intLit, IsConst: true, IsAtomic: true, IsWatch: true, Pos: pos},
						&AssignStmt{Target: id, Op: token.ASSIGN, Value: fltLit, Pos: pos},
						&DestructureTupleStmt{Names: []string{"a", "b"}, Value: &TupleExpr{Elements: []Expr{intLit, boolLit}, Pos: pos}, IsConst: true, Pos: pos},
						&DestructureListStmt{Names: []string{"h"}, RestName: "r", Value: &ListLit{Elements: []Expr{intLit}, Pos: pos}, Pos: pos},
						&DestructureObjectStmt{Fields: []DestructureField{{Key: "k", Bind: "v", Pos: pos}}, Value: &MapLit{Entries: []MapEntry{{Key: strLit, Value: intLit}}, Pos: pos}, Pos: pos},
						&UnpackFromStmt{TargetName: "u", Slots: []UnpackSlot{{FieldName: "ok", Kind: UnpackCapture, Pos: pos}, {Kind: UnpackDiscard, Pos: pos}, {Kind: UnpackMatch, MatchExpr: intLit, Pos: pos}}, Value: id, Pos: pos},
						&ExprStmt{Expr: &BinaryExpr{Left: id, Op: token.ADD, Right: &UnaryExpr{Op: token.SUB, Operand: intLit, Pos: pos}, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &CallExpr{Callee: &FieldAccessExpr{Object: &ThisExpr{Pos: pos}, Field: "m", Pos: pos}, TypeArgs: []*TypeRef{tInt}, Args: []Expr{&SpreadExpr{Expr: id, Pos: pos}, &SuperExpr{Pos: pos}, byteLit, nilLit}, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &IndexExpr{Object: id, Index: intLit, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &FreezeExpr{Expr: id, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &UpExpr{Target: id, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &DownExpr{Target: id, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &SideExpr{Call: &CallExpr{Callee: id, Pos: pos}, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &PipeLitExpr{Capacity: intLit, InitValues: []Expr{intLit}, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &LambdaExpr{Params: []*Param{{Name: "p", Type: tInt, Pos: pos}}, BodyExpr: id, BodyBlock: blk, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &FStringExpr{Parts: []FStringPart{{IsExpr: false, Literal: "a"}, {IsExpr: true, Expr: id, FormatSpec: ".2f", Filters: []FStringFilter{{Name: "upper", Args: []string{"x"}}}}}, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &QueryExpr{VarName: "x", Source: id, Wheres: []Expr{boolLit}, OrderBy: id, OrderDesc: true, Skip: intLit, Take: intLit, Select: id, Pos: pos}, Pos: pos},
						&ExprStmt{Expr: &IsExpr{Expr: id, Type: tInt, Pos: pos}, Pos: pos},
						&ReturnStmt{Value: intLit, Pos: pos},
						&IfStmt{Cond: boolLit, Then: blk, Else: blk, Pos: pos},
						&WhileStmt{Label: "w", Cond: boolLit, Body: blk, Pos: pos},
						&ForRangeStmt{Label: "fr", VarName: "i", Start: intLit, End: intLit, Step: intLit, Body: blk, Pos: pos},
						&ForEachStmt{Label: "fe", IndexName: "k", ValueName: "v", Iterable: id, Body: blk, Pos: pos},
						&BreakStmt{Label: "w", Pos: pos},
						&ContinueStmt{Label: "w", Pos: pos},
						&AssertStmt{Cond: boolLit, Message: strLit, Pos: pos},
						&NoErrorStmt{ErrorNames: []string{"DivideByZeroError"}, Cond: boolLit, Message: strLit, Pos: pos},
						&OutStmt{Body: blk, Expr: id, Pos: pos},
						&OutStmt{Expr: id, Pos: pos},
						&WithStmt{Items: []WithItem{{Expr: id, Name: "f", Pos: pos}}, Body: blk, Pos: pos},
						&ThrowStmt{Value: strLit, Pos: pos},
						&TryStmt{Body: blk, CatchVar: "e", CatchBody: blk, CatchArms: []*MatchArm{{Patterns: []Expr{&RangeExpr{Start: intLit, End: intLit, Pos: pos}}, Guard: boolLit, Body: blk, Pos: pos}}, Finally: blk, Pos: pos},
						&MatchStmt{Subject: id, Arms: []*MatchArm{{IsWildcard: true, BindName: "v", BindType: tInt, Body: blk, Pos: pos}}, Pos: pos},
					},
					Pos: pos,
				},
				Pos: pos,
			},
		},
	}

	walkAndExerciseNode(t, reflect.ValueOf(prog), map[uintptr]bool{})
}
