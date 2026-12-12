package types

import (
	"fmt"
	"sort"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// InlayHint represents an IDE inline type hint for a symbol whose type was inferred.
type InlayHint struct {
	Pos   token.Pos
	Name  string
	Label string // e.g. ": int" or "-> int"
}

// TypeIndex provides fast O(log N) IDE queries (hover, inlay hints) and incremental single-function re-checking.
type TypeIndex struct {
	prog    *ast.Program
	res     *CheckResult
	checker *Checker
	symbols []SymbolInfo
}

func BuildTypeIndex(prog *ast.Program) (*TypeIndex, *CheckResult) {
	c := newChecker(prog)
	c.run()
	idx := &TypeIndex{
		prog:    prog,
		res:     c.res,
		checker: c,
	}
	idx.rebuildSymbolIndex()
	return idx, c.res
}

func (idx *TypeIndex) rebuildSymbolIndex() {
	syms := make([]SymbolInfo, len(idx.res.InferredSymbols))
	copy(syms, idx.res.InferredSymbols)
	sort.Slice(syms, func(i, j int) bool {
		if syms[i].Pos.Line != syms[j].Pos.Line {
			return syms[i].Pos.Line < syms[j].Pos.Line
		}
		return syms[i].Pos.Col < syms[j].Pos.Col
	})
	idx.symbols = syms
}

// HoverAt returns the symbol and inferred type at or immediately covering (line, col) in O(log N).
func (idx *TypeIndex) HoverAt(line, col int) (*SymbolInfo, bool) {
	i := sort.Search(len(idx.symbols), func(k int) bool {
		if idx.symbols[k].Pos.Line != line {
			return idx.symbols[k].Pos.Line > line
		}
		return idx.symbols[k].Pos.Col > col
	})
	if i > 0 {
		cand := idx.symbols[i-1]
		if cand.Pos.Line == line && col >= cand.Pos.Col && col <= cand.Pos.Col+len(cand.Name)+16 {
			return &cand, true
		}
	}
	if i < len(idx.symbols) && idx.symbols[i].Pos.Line == line && idx.symbols[i].Pos.Col == col {
		cand := idx.symbols[i]
		return &cand, true
	}
	return nil, false
}

// InlayHints returns IDE inlay hints for all variables, fields, and functions with inferred types.
func (idx *TypeIndex) InlayHints() []InlayHint {
	var hints []InlayHint
	for _, s := range idx.symbols {
		switch s.Kind {
		case "var", "const", "field":
			hints = append(hints, InlayHint{
				Pos:   s.Pos,
				Name:  s.Name,
				Label: ": " + s.Type,
			})
		case "func", "method":
			hints = append(hints, InlayHint{
				Pos:   s.Pos,
				Name:  s.Name,
				Label: s.Type,
			})
		}
	}
	return hints
}

// RecheckFunction incrementally re-infers and re-validates ONLY the specified function's body
// against the cached program symbol table, avoiding full-file re-checking during IDE edits.
func (idx *TypeIndex) RecheckFunction(funcName string, newBody *ast.BlockStmt) ([]Diagnostic, error) {
	cf, ok := idx.checker.topFuncs[funcName]
	if !ok {
		return nil, fmt.Errorf("function %s not found in incremental index", funcName)
	}

	// Reset only this function's local state
	cf.Decl.Body = newBody
	cf.Checked = false
	cf.Checking = false
	if cf.Decl.ReturnType == nil {
		cf.ReturnType = nil
	}
	cf.ExprTypes = make(map[ast.Expr]*Type)
	cf.VarDecls = make(map[*ast.AssignStmt]bool)
	cf.VarTypes = make(map[ast.Node]*Type)
	cf.CallInfo = make(map[*ast.CallExpr]*CallTarget)

	prevDiagLen := len(idx.res.Diagnostics)
	idx.checker.checkFuncBody(cf)
	newDiags := append([]Diagnostic(nil), idx.res.Diagnostics[prevDiagLen:]...)
	idx.res.Diagnostics = idx.res.Diagnostics[:prevDiagLen]
	idx.rebuildSymbolIndex()
	return newDiags, nil
}
