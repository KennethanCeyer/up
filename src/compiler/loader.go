package compiler

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/pkgmgr"
	"github.com/KennethanCeyer/up/src/types"
)

type moduleLoader struct {
	baseDir    string
	manifest   *pkgmgr.Manifest
	loaded     map[string]*ast.ResolvedModule // absPath -> resolved module
	inProgress map[string]bool
	stack      []string
	nextID     int
	outEnums   []*ast.EnumDecl
	outClasses []*ast.ClassDecl
	outFuncs   []*ast.FuncDecl
	byKey      map[string]*ast.ResolvedModule // module lookup key -> resolved module
	sources    map[string]string              // absPath -> source text
}

// ResolveImports recursively loads all non-stdlib local and github.com remote modules imported by prog.
func ResolveImports(prog *ast.Program, baseDir string) error {
	return ResolveImportsWithSources(prog, baseDir, nil)
}

// ResolveImportsWithSources resolves imports and populates sources[absPath] for diagnostic rendering.
func ResolveImportsWithSources(prog *ast.Program, baseDir string, sources map[string]string) error {
	if len(prog.Imports) == 0 {
		return nil
	}
	absBase := baseDir
	if absBase == "" {
		absBase, _ = os.Getwd()
	} else if a, err := filepath.Abs(absBase); err == nil {
		absBase = a
	}
	if sources == nil {
		sources = make(map[string]string)
	}

	manifest, _ := pkgmgr.FindManifest(absBase)
	ml := &moduleLoader{
		baseDir:    absBase,
		manifest:   manifest,
		loaded:     make(map[string]*ast.ResolvedModule),
		inProgress: make(map[string]bool),
		byKey:      make(map[string]*ast.ResolvedModule),
		sources:    sources,
	}
	if err := ml.resolveList(prog.Imports, absBase); err != nil {
		return err
	}
	if len(ml.byKey) > 0 {
		prog.ResolvedModules = ml.byKey
		// Prepend loaded module declarations before root program declarations
		prog.Enums = append(ml.outEnums, prog.Enums...)
		prog.Classes = append(ml.outClasses, prog.Classes...)
		prog.Functions = append(ml.outFuncs, prog.Functions...)
	}
	return nil
}

func (ml *moduleLoader) resolveList(imports []*ast.ImportDecl, curDir string) error {
	for _, imp := range imports {
		if !imp.IsRemote && types.IsStdlibModule(imp.ModulePath) {
			continue
		}
		targetFile, err := ml.locateModuleFile(imp, curDir)
		if err != nil {
			if _, isEL := err.(*diag.ErrorList); isEL {
				return err
			}
			return fmt.Errorf("%s: %w", imp.Pos, err)
		}
		rm, err := ml.loadModuleFile(targetFile, imp.ModulePath)
		if err != nil {
			return err
		}
		ml.byKey[imp.ModulePath] = rm
	}
	return nil
}

func (ml *moduleLoader) locateModuleFile(imp *ast.ImportDecl, curDir string) (string, error) {
	if imp.IsRemote || strings.HasPrefix(imp.ModulePath, "github.com/") {
		return "", fmt.Errorf("do not write remote URLs directly in import (%q); declare a package name in upkg.toml ([dependencies] or [dev]) and import by package name", imp.ModulePath)
	}
	// 1. Check local relative paths first (`import utils.math_ext`, `import sub.mod`)
	rel := filepath.FromSlash(imp.ModulePath)
	candidates := []string{
		filepath.Join(curDir, rel+".up"),
		filepath.Join(curDir, rel, "mod.up"),
	}
	if curDir != ml.baseDir {
		candidates = append(candidates,
			filepath.Join(ml.baseDir, rel+".up"),
			filepath.Join(ml.baseDir, rel, "mod.up"),
		)
	}
	if parentDir := filepath.Dir(ml.baseDir); parentDir != ml.baseDir {
		candidates = append(candidates,
			filepath.Join(parentDir, rel+".up"),
			filepath.Join(parentDir, rel, "mod.up"),
		)
	}
	for _, cand := range candidates {
		if st, err := os.Stat(cand); err == nil && !st.IsDir() {
			abs, err := filepath.Abs(cand)
			if err != nil {
				return cand, nil
			}
			return abs, nil
		}
	}

	// 2. Check upkg.toml package mapping (`[dependencies]` and `[dev]`)
	if ml.manifest != nil {
		segs := strings.Split(imp.ModulePath, "/")
		pkgName := segs[0]
		if url, ok := ml.manifest.LookupPackage(pkgName); ok {
			repoDir, baseSub, err := pkgmgr.EnsureGitHubPackage(url, ml.manifest.Dir)
			if err != nil {
				return "", err
			}
			subParts := []string{}
			if baseSub != "" {
				subParts = append(subParts, strings.Split(baseSub, "/")...)
			}
			if len(segs) > 1 {
				subParts = append(subParts, segs[1:]...)
			}
			var pkgCands []string
			if len(subParts) == 0 {
				pkgCands = []string{
					filepath.Join(repoDir, "mod.up"),
					filepath.Join(repoDir, pkgName+".up"),
				}
			} else {
				sub := filepath.Join(subParts...)
				pkgCands = []string{
					filepath.Join(repoDir, sub+".up"),
					filepath.Join(repoDir, sub, "mod.up"),
				}
			}
			for _, cand := range pkgCands {
				if st, err := os.Stat(cand); err == nil && !st.IsDir() {
					abs, err := filepath.Abs(cand)
					if err != nil {
						return cand, nil
					}
					return abs, nil
				}
			}
			return "", fmt.Errorf("package %q mapped to %q, but entry file not found (searched %s)", imp.ModulePath, url, strings.Join(pkgCands, ", "))
		}
	}

	return "", &diag.ErrorList{
		Items: []diag.Diagnostic{{
			Code:    "E_UNKNOWN_MODULE",
			Message: fmt.Sprintf("cannot resolve module %q (searched local %s and upkg.toml)", imp.ModulePath, strings.Join(candidates, ", ")),
			Help:    fmt.Sprintf("check the module path or create %s.up", strings.ReplaceAll(imp.ModulePath, ".", "/")),
			Pos:     imp.Pos,
		}},
		Sources: ml.sources,
	}
}

func (ml *moduleLoader) loadModuleFile(absPath, modKey string) (*ast.ResolvedModule, error) {
	if rm, ok := ml.loaded[absPath]; ok {
		return rm, nil
	}
	if ml.inProgress[absPath] {
		chain := append(append([]string(nil), ml.stack...), filepath.Base(absPath))
		return nil, fmt.Errorf("cyclic import detected: %s", strings.Join(chain, " -> "))
	}

	ml.inProgress[absPath] = true
	ml.stack = append(ml.stack, filepath.Base(absPath))
	defer func() {
		delete(ml.inProgress, absPath)
		ml.stack = ml.stack[:len(ml.stack)-1]
	}()

	data, err := os.ReadFile(absPath)
	if err != nil {
		return nil, fmt.Errorf("failed to read module %s: %w", absPath, err)
	}
	modSrc := string(data)
	ml.sources[absPath] = modSrc
	toks, err := lexer.TokenizeFile(modSrc, absPath)
	if err != nil {
		if se, ok := err.(*diag.SingleError); ok {
			d := se.Diag
			d.Pos.File = absPath
			return nil, &diag.ErrorList{Items: []diag.Diagnostic{d}, Sources: ml.sources}
		}
		return nil, fmt.Errorf("lexer error in module %s: %w", absPath, err)
	}
	subProg, parseDiags := parser.ParseWithDiags(toks)
	if len(parseDiags) > 0 {
		for i := range parseDiags {
			if parseDiags[i].Pos.File == "" {
				parseDiags[i].Pos.File = absPath
			}
		}
		return nil, &diag.ErrorList{Items: parseDiags, Sources: ml.sources}
	}

	// Recursively resolve nested imports relative to this module's directory
	if err := ml.resolveList(subProg.Imports, filepath.Dir(absPath)); err != nil {
		return nil, err
	}

	modID := ml.nextID
	ml.nextID++
	prefix := fmt.Sprintf("__m%d_", modID)

	rm := &ast.ResolvedModule{
		ModulePath:   modKey,
		ExportsFuncs: make(map[string]string),
		ExportsClass: make(map[string]string),
		ExportsEnums: make(map[string]string),
		PrivateNames: make(map[string]bool),
	}

	fnRenames := make(map[string]string)
	clsRenames := make(map[string]string)

	for _, en := range subProg.Enums {
		orig := en.Name
		pref := prefix + orig
		clsRenames[orig] = pref
		if strings.HasPrefix(orig, "_") {
			rm.PrivateNames[orig] = true
		} else {
			rm.ExportsEnums[orig] = pref
		}
	}

	for _, cls := range subProg.Classes {
		orig := cls.Name
		pref := prefix + orig
		clsRenames[orig] = pref
		if strings.HasPrefix(orig, "_") {
			rm.PrivateNames[orig] = true
		} else {
			rm.ExportsClass[orig] = pref
		}
	}
	for _, fn := range subProg.Functions {
		if fn.ReceiverType != nil {
			continue
		}
		orig := fn.Name
		pref := prefix + orig
		fnRenames[orig] = pref
		if strings.HasPrefix(orig, "_") {
			rm.PrivateNames[orig] = true
		} else {
			rm.ExportsFuncs[orig] = pref
		}
	}

	// Rewrite internal module declarations & references so modules never collide globally
	for _, en := range subProg.Enums {
		en.Name = clsRenames[en.Name]
		ml.outEnums = append(ml.outEnums, en)
	}
	for _, cls := range subProg.Classes {
		cls.Name = clsRenames[cls.Name]
		cls.ModImports = subProg.Imports
		if cls.BaseType != nil {
			rewriteTypeRef(cls.BaseType, clsRenames)
		}
		for _, f := range cls.Fields {
			rewriteTypeRef(f.Type, clsRenames)
			rewriteExpr(f.Default, fnRenames, clsRenames)
		}
		for _, m := range cls.Methods {
			rewriteFuncBodyAndSigs(m, fnRenames, clsRenames)
		}
		ml.outClasses = append(ml.outClasses, cls)
	}
	for _, fn := range subProg.Functions {
		if fn.ReceiverType != nil {
			rewriteTypeRef(fn.ReceiverType, clsRenames)
		} else {
			fn.Name = fnRenames[fn.Name]
		}
		fn.ModImports = subProg.Imports
		rewriteFuncBodyAndSigs(fn, fnRenames, clsRenames)
		ml.outFuncs = append(ml.outFuncs, fn)
	}

	ml.loaded[absPath] = rm
	return rm, nil
}

func rewriteTypeRef(tr *ast.TypeRef, clsRenames map[string]string) {
	if tr == nil {
		return
	}
	if pref, ok := clsRenames[tr.Name]; ok {
		tr.Name = pref
	}
	rewriteTypeRef(tr.Elem, clsRenames)
	for _, ta := range tr.TypeArgs {
		rewriteTypeRef(ta, clsRenames)
	}
	for _, fp := range tr.FuncParams {
		rewriteTypeRef(fp, clsRenames)
	}
	rewriteTypeRef(tr.FuncReturn, clsRenames)
	for _, te := range tr.TupleElems {
		rewriteTypeRef(te, clsRenames)
	}
}

func rewriteFuncBodyAndSigs(fn *ast.FuncDecl, fnRenames, clsRenames map[string]string) {
	for _, p := range fn.Params {
		rewriteTypeRef(p.Type, clsRenames)
	}
	rewriteTypeRef(fn.ReturnType, clsRenames)
	if fn.Body != nil {
		rewriteBlock(fn.Body, fnRenames, clsRenames)
	}
}

func rewriteBlock(b *ast.BlockStmt, fnRenames, clsRenames map[string]string) {
	if b == nil {
		return
	}
	for _, s := range b.Stmts {
		rewriteStmt(s, fnRenames, clsRenames)
	}
}

func rewriteStmt(s ast.Stmt, fnRenames, clsRenames map[string]string) {
	if s == nil {
		return
	}
	switch st := s.(type) {
	case *ast.BlockStmt:
		rewriteBlock(st, fnRenames, clsRenames)
	case *ast.VarDeclStmt:
		rewriteTypeRef(st.Type, clsRenames)
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.AssignStmt:
		rewriteExpr(st.Target, fnRenames, clsRenames)
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.ExprStmt:
		rewriteExpr(st.Expr, fnRenames, clsRenames)
	case *ast.ReturnStmt:
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.IfStmt:
		rewriteExpr(st.Cond, fnRenames, clsRenames)
		rewriteBlock(st.Then, fnRenames, clsRenames)
		rewriteStmt(st.Else, fnRenames, clsRenames)
	case *ast.WhileStmt:
		rewriteExpr(st.Cond, fnRenames, clsRenames)
		rewriteBlock(st.Body, fnRenames, clsRenames)
	case *ast.ForRangeStmt:
		rewriteExpr(st.Start, fnRenames, clsRenames)
		rewriteExpr(st.End, fnRenames, clsRenames)
		rewriteExpr(st.Step, fnRenames, clsRenames)
		rewriteBlock(st.Body, fnRenames, clsRenames)
	case *ast.ForEachStmt:
		rewriteExpr(st.Iterable, fnRenames, clsRenames)
		rewriteBlock(st.Body, fnRenames, clsRenames)
	case *ast.MatchStmt:
		rewriteExpr(st.Subject, fnRenames, clsRenames)
		for _, arm := range st.Arms {
			for _, p := range arm.Patterns {
				rewriteExpr(p, fnRenames, clsRenames)
			}
			rewriteExpr(arm.Guard, fnRenames, clsRenames)
			rewriteStmt(arm.Body, fnRenames, clsRenames)
		}
	case *ast.TryStmt:
		rewriteBlock(st.Body, fnRenames, clsRenames)
		rewriteBlock(st.CatchBody, fnRenames, clsRenames)
		for _, arm := range st.CatchArms {
			for _, p := range arm.Patterns {
				rewriteExpr(p, fnRenames, clsRenames)
			}
			rewriteExpr(arm.Guard, fnRenames, clsRenames)
			rewriteStmt(arm.Body, fnRenames, clsRenames)
		}
		rewriteBlock(st.Finally, fnRenames, clsRenames)
	case *ast.ThrowStmt:
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.WithStmt:
		for _, it := range st.Items {
			rewriteExpr(it.Expr, fnRenames, clsRenames)
		}
		rewriteBlock(st.Body, fnRenames, clsRenames)
	case *ast.DestructureTupleStmt:
		for _, t := range st.Targets {
			rewriteExpr(t, fnRenames, clsRenames)
		}
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.DestructureListStmt:
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.DestructureObjectStmt:
		rewriteExpr(st.Value, fnRenames, clsRenames)
	case *ast.UnpackFromStmt:
		rewriteExpr(st.Value, fnRenames, clsRenames)
		for _, sl := range st.Slots {
			rewriteExpr(sl.MatchExpr, fnRenames, clsRenames)
		}
	}
}

func rewriteExpr(e ast.Expr, fnRenames, clsRenames map[string]string) {
	if e == nil {
		return
	}
	switch ex := e.(type) {
	case *ast.IdentExpr:
		if pref, ok := fnRenames[ex.Name]; ok {
			ex.Name = pref
		} else if pref, ok := clsRenames[ex.Name]; ok {
			ex.Name = pref
		}
	case *ast.CallExpr:
		rewriteExpr(ex.Callee, fnRenames, clsRenames)
		for _, ta := range ex.TypeArgs {
			rewriteTypeRef(ta, clsRenames)
		}
		for _, a := range ex.Args {
			rewriteExpr(a, fnRenames, clsRenames)
		}
	case *ast.FieldAccessExpr:
		rewriteExpr(ex.Object, fnRenames, clsRenames)
	case *ast.IndexExpr:
		rewriteExpr(ex.Object, fnRenames, clsRenames)
		rewriteExpr(ex.Index, fnRenames, clsRenames)
	case *ast.BinaryExpr:
		rewriteExpr(ex.Left, fnRenames, clsRenames)
		rewriteExpr(ex.Right, fnRenames, clsRenames)
	case *ast.UnaryExpr:
		rewriteExpr(ex.Operand, fnRenames, clsRenames)
	case *ast.UpExpr:
		rewriteExpr(ex.Target, fnRenames, clsRenames)
	case *ast.DownExpr:
		rewriteExpr(ex.Target, fnRenames, clsRenames)
	case *ast.SideExpr:
		rewriteExpr(ex.Call, fnRenames, clsRenames)
	case *ast.ListLit:
		for _, el := range ex.Elements {
			rewriteExpr(el, fnRenames, clsRenames)
		}
	case *ast.MapLit:
		for _, ent := range ex.Entries {
			rewriteExpr(ent.Key, fnRenames, clsRenames)
			rewriteExpr(ent.Value, fnRenames, clsRenames)
		}
	case *ast.TupleExpr:
		for _, el := range ex.Elements {
			rewriteExpr(el, fnRenames, clsRenames)
		}
	case *ast.SpreadExpr:
		rewriteExpr(ex.Expr, fnRenames, clsRenames)
	case *ast.FreezeExpr:
		rewriteExpr(ex.Expr, fnRenames, clsRenames)
	case *ast.FStringExpr:
		for _, pt := range ex.Parts {
			if pt.IsExpr {
				rewriteExpr(pt.Expr, fnRenames, clsRenames)
			}
		}
	case *ast.LambdaExpr:
		for _, p := range ex.Params {
			rewriteTypeRef(p.Type, clsRenames)
		}
		rewriteExpr(ex.BodyExpr, fnRenames, clsRenames)
		rewriteBlock(ex.BodyBlock, fnRenames, clsRenames)
	case *ast.RangeExpr:
		rewriteExpr(ex.Start, fnRenames, clsRenames)
		rewriteExpr(ex.End, fnRenames, clsRenames)
	}
}
