package repl

import (
	"bufio"
	"bytes"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/compiler"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

const recordSep byte = 0x1E

// EvalResult holds the captured output and status of a single REPL turn.
type EvalResult struct {
	Stdout string
	Stderr string
	Quit   bool
}

// Session maintains a live, persistent native LLVM 18 REPL session.
type Session struct {
	cacheDir string
	tmpDir   string
	baseDir  string

	hostCmd    *exec.Cmd
	hostIn     io.WriteCloser
	hostOut    *bufio.Reader
	hostErr    *bufio.Reader
	hostCtrl   *bufio.Reader
	hostCtrlFd *os.File

	cellCounter int
	nextSlot    int
	lastResSlot int

	imports     []string
	decls       []string // type, interface, class, func declarations
	declNames   map[string]string
	vars        []codegen.ReplVarBinding
	varMap      map[string]int // name -> index in vars
	loadedFuncs map[string]bool
	loadedClass map[string]bool
	lastTypeRes *types.CheckResult
}

// NewSession starts (and caches if needed) the persistent native LLVM REPL host.
func NewSession(baseDir string) (*Session, error) {
	if baseDir == "" {
		baseDir, _ = os.Getwd()
	}
	home, _ := os.UserHomeDir()
	cacheDir := filepath.Join(home, ".cache", "up", "repl")
	if err := os.MkdirAll(cacheDir, 0755); err != nil {
		return nil, err
	}
	tmpDir, err := os.MkdirTemp("", "up-repl-session-*")
	if err != nil {
		return nil, err
	}

	hostIR, hostHash := codegen.GenerateReplHostLLVM()
	hostBin := filepath.Join(cacheDir, "up_repl_host_"+hostHash)
	if _, err := os.Stat(hostBin); err != nil {
		tmpBin := hostBin + fmt.Sprintf(".tmp.%d", os.Getpid())
		if err := codegen.CompileReplHost(hostIR, tmpBin); err != nil {
			os.RemoveAll(tmpDir)
			return nil, err
		}
		_ = os.Rename(tmpBin, hostBin)
	}

	s := &Session{
		cacheDir:    cacheDir,
		tmpDir:      tmpDir,
		baseDir:     baseDir,
		lastResSlot: -1,
		declNames:   make(map[string]string),
		varMap:      make(map[string]int),
		loadedFuncs: make(map[string]bool),
		loadedClass: make(map[string]bool),
	}
	if err := s.startHost(hostBin); err != nil {
		os.RemoveAll(tmpDir)
		return nil, err
	}
	return s, nil
}

func (s *Session) startHost(hostBin string) error {
	ctrlR, ctrlW, err := os.Pipe()
	if err != nil {
		return err
	}
	cmd := exec.Command(hostBin)
	cmd.ExtraFiles = []*os.File{ctrlW} // fd 3 in child
	inPipe, err := cmd.StdinPipe()
	if err != nil {
		ctrlR.Close()
		ctrlW.Close()
		return err
	}
	outPipe, err := cmd.StdoutPipe()
	if err != nil {
		ctrlR.Close()
		ctrlW.Close()
		return err
	}
	errPipe, err := cmd.StderrPipe()
	if err != nil {
		ctrlR.Close()
		ctrlW.Close()
		return err
	}
	if err := cmd.Start(); err != nil {
		ctrlR.Close()
		ctrlW.Close()
		return err
	}
	ctrlW.Close()
	s.hostCmd = cmd
	s.hostIn = inPipe
	s.hostOut = bufio.NewReader(outPipe)
	s.hostErr = bufio.NewReader(errPipe)
	s.hostCtrl = bufio.NewReader(ctrlR)
	s.hostCtrlFd = ctrlR
	return nil
}

// Close shuts down the persistent host process and removes temporary cell libraries.
func (s *Session) Close() {
	if s.hostIn != nil {
		_, _ = io.WriteString(s.hostIn, "QUIT\n")
		_ = s.hostIn.Close()
	}
	if s.hostCmd != nil {
		_ = s.hostCmd.Wait()
	}
	if s.hostCtrlFd != nil {
		_ = s.hostCtrlFd.Close()
	}
	if s.tmpDir != "" {
		_ = os.RemoveAll(s.tmpDir)
	}
}

func (s *Session) resetState() error {
	s.imports = nil
	s.decls = nil
	s.declNames = make(map[string]string)
	s.vars = nil
	s.varMap = make(map[string]int)
	s.loadedFuncs = make(map[string]bool)
	s.loadedClass = make(map[string]bool)
	s.lastResSlot = -1
	s.nextSlot = 0
	s.lastTypeRes = nil
	if _, err := io.WriteString(s.hostIn, "RESET\n"); err != nil {
		return err
	}
	_, err := s.hostCtrl.ReadString('\n')
	return err
}

// Eval executes one REPL input (meta-command, declaration, statement(s), or expression).
func (s *Session) Eval(raw string) (*EvalResult, error) {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return &EvalResult{}, nil
	}

	// Meta commands starting with ':'
	if strings.HasPrefix(trimmed, ":") {
		return s.evalMetaCommand(trimmed)
	}

	// Classify top-level input
	kind := classifyInput(trimmed)
	switch kind {
	case inputImport:
		return s.evalImport(trimmed)
	case inputDecl:
		return s.evalDecl(trimmed)
	default:
		return s.evalStmtOrExpr(trimmed)
	}
}

type inputKind int

const (
	inputStmtOrExpr inputKind = iota
	inputImport
	inputDecl
)

func classifyInput(src string) inputKind {
	toks, err := lexer.Tokenize(src)
	if err != nil || len(toks) == 0 {
		return inputStmtOrExpr
	}
	switch toks[0].Type {
	case token.IMPORT:
		return inputImport
	case token.FUNC, token.CLASS, token.INTERFACE, token.TYPE, token.AT:
		return inputDecl
	case token.SIDE:
		if len(toks) > 1 && toks[1].Type == token.FUNC {
			return inputDecl
		}
	}
	return inputStmtOrExpr
}

func (s *Session) buildBaseProgram(extraImports, extraDecls []string, cellFuncSrc string) string {
	var sb strings.Builder
	for _, imp := range s.imports {
		sb.WriteString(imp)
		sb.WriteString("\n")
	}
	for _, imp := range extraImports {
		sb.WriteString(imp)
		sb.WriteString("\n")
	}
	for _, d := range s.decls {
		sb.WriteString(d)
		sb.WriteString("\n")
	}
	for _, d := range extraDecls {
		sb.WriteString(d)
		sb.WriteString("\n")
	}
	if cellFuncSrc != "" {
		sb.WriteString(cellFuncSrc)
		sb.WriteString("\n")
	}
	return sb.String()
}

func (s *Session) buildParamHeader() string {
	var ps []string
	for _, v := range s.vars {
		ps = append(ps, fmt.Sprintf("%s: %s", v.Name, v.Type.String()))
	}
	return strings.Join(ps, ", ")
}

func (s *Session) evalImport(impSrc string) (*EvalResult, error) {
	// Validate import by type-checking against current program + empty dummy func
	full := s.buildBaseProgram([]string{impSrc}, nil, "func __repl_chk() {}")
	_, res, err := compiler.CheckSourceWithDir(full, s.baseDir)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}
	s.imports = append(s.imports, impSrc)
	s.lastTypeRes = res
	return &EvalResult{}, nil
}

func (s *Session) evalDecl(declSrc string) (*EvalResult, error) {
	s.cellCounter++
	cellName := fmt.Sprintf("__repl_cell_%d", s.cellCounter)
	entryName := fmt.Sprintf("up_repl_entry_%d", s.cellCounter)
	full := s.buildBaseProgram(nil, []string{declSrc}, fmt.Sprintf("func %s() {}", cellName))
	prog, res, err := compiler.CheckSourceWithDir(full, s.baseDir)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}

	// Compile & load the new declaration(s) into the persistent host immediately
	spec := codegen.ReplCellSpec{
		EntryName:       entryName,
		PrevFuncs:       s.loadedFuncs,
		PrevClasses:     s.loadedClass,
		CellFuncMangled: "fn_" + cellName,
		LastResultSlot:  -1,
	}
	ir, err := codegen.GenerateReplCellLLVM(prog, res, spec)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}
	soPath := filepath.Join(s.tmpDir, fmt.Sprintf("cell_%d.so", s.cellCounter))
	if err := codegen.CompileReplCellSO(ir, soPath); err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}
	stdout, stderr, err := s.runCellInHost(soPath, entryName)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}

	// Commit declaration & mark compiled symbols as resident in host
	s.decls = append(s.decls, declSrc)
	s.lastTypeRes = res
	for _, cls := range res.ClassOrder {
		s.loadedClass[cls.Name] = true
		s.declNames[cls.Name] = "class"
	}
	for _, iface := range res.InterfaceOrder {
		s.declNames[iface.Name] = "interface"
	}
	for name := range res.TypeAliases {
		s.declNames[name] = "type"
	}
	for _, cf := range res.FuncOrder {
		if cf.MangledName != spec.CellFuncMangled {
			s.loadedFuncs[cf.MangledName] = true
			if !cf.IsMethod {
				s.declNames[cf.SourceName] = fmt.Sprintf("func -> %s", cf.ReturnType)
			}
		}
	}
	return &EvalResult{Stdout: stdout, Stderr: stderr}, nil
}

func (s *Session) evalStmtOrExpr(bodySrc string) (*EvalResult, error) {
	s.cellCounter++
	cellName := fmt.Sprintf("__repl_cell_%d", s.cellCounter)
	entryName := fmt.Sprintf("up_repl_entry_%d", s.cellCounter)

	cellFuncSrc := fmt.Sprintf("func %s(%s) {\n%s\n}", cellName, s.buildParamHeader(), bodySrc)
	full := s.buildBaseProgram(nil, nil, cellFuncSrc)
	prog, res, err := compiler.CheckSourceWithDir(full, s.baseDir)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}

	cellFunc := res.Functions["fn_"+cellName]
	if cellFunc == nil || cellFunc.Decl == nil || cellFunc.Decl.Body == nil {
		return &EvalResult{Stderr: "REPL internal error: cell function not found\n"}, nil
	}

	// Detect newly declared variables in this turn and whether last statement is a printable expression
	var newVars []codegen.ReplVarBinding
	seenNew := make(map[string]bool)
	recordNew := func(name string, t *types.Type, isConst bool) {
		if name == "" || name == "_" || t == nil || t.Kind == types.KindInvalid || t.Kind == types.KindNil {
			return
		}
		if _, exists := s.varMap[name]; exists {
			return
		}
		if seenNew[name] {
			return
		}
		seenNew[name] = true
		slot := s.nextSlot
		s.nextSlot++
		newVars = append(newVars, codegen.ReplVarBinding{
			Name:    name,
			Type:    t,
			SlotID:  slot,
			IsConst: isConst,
		})
	}

	stmts := cellFunc.Decl.Body.Stmts
	for _, st := range stmts {
		switch x := st.(type) {
		case *ast.VarDeclStmt:
			if vt := cellFunc.VarTypes[x]; vt != nil {
				recordNew(x.Name, vt, x.IsConst)
			}
		case *ast.AssignStmt:
			if cellFunc.VarDecls[x] {
				if id, ok := x.Target.(*ast.IdentExpr); ok {
					if vt := cellFunc.VarTypes[x]; vt != nil {
						recordNew(id.Name, vt, false)
					}
				}
			}
		}
	}

	printLast := false
	var lastExprType *types.Type
	lastSlot := -1
	if len(stmts) > 0 {
		if es, ok := stmts[len(stmts)-1].(*ast.ExprStmt); ok {
			if et := cellFunc.ExprTypes[es.Expr]; et != nil && et.Kind != types.KindNil && et.Kind != types.KindInvalid {
				printLast = true
				lastExprType = et
				if idx, ok := s.varMap["_"]; ok {
					lastSlot = s.vars[idx].SlotID
				} else {
					if s.lastResSlot < 0 {
						s.lastResSlot = s.nextSlot
						s.nextSlot++
					}
					lastSlot = s.lastResSlot
				}
			}
		}
	}

	spec := codegen.ReplCellSpec{
		EntryName:       entryName,
		ExistingVars:    s.vars,
		NewVars:         newVars,
		PrevFuncs:       s.loadedFuncs,
		PrevClasses:     s.loadedClass,
		PrintLastExpr:   printLast,
		LastResultSlot:  lastSlot,
		LastResultType:  lastExprType,
		CellFuncMangled: "fn_" + cellName,
	}

	ir, err := codegen.GenerateReplCellLLVM(prog, res, spec)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}
	soPath := filepath.Join(s.tmpDir, fmt.Sprintf("cell_%d.so", s.cellCounter))
	if err := codegen.CompileReplCellSO(ir, soPath); err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}

	stdout, stderr, err := s.runCellInHost(soPath, entryName)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}

	// Only commit newly declared variables if cell completed without runtime exception
	if !strings.Contains(stderr, "RuntimeError (") {
		for _, nv := range newVars {
			s.varMap[nv.Name] = len(s.vars)
			s.vars = append(s.vars, nv)
		}
		if printLast && lastSlot >= 0 && lastExprType != nil {
			if idx, ok := s.varMap["_"]; ok {
				s.vars[idx].Type = lastExprType
			} else {
				s.varMap["_"] = len(s.vars)
				s.vars = append(s.vars, codegen.ReplVarBinding{
					Name:   "_",
					Type:   lastExprType,
					SlotID: lastSlot,
				})
			}
		}
		// Mark any newly monomorphized generic functions/classes instantiated by this cell as loaded
		for _, cls := range res.ClassOrder {
			s.loadedClass[cls.Name] = true
		}
		for _, cf := range res.FuncOrder {
			if cf.MangledName != spec.CellFuncMangled {
				s.loadedFuncs[cf.MangledName] = true
			}
		}
		s.lastTypeRes = res
	}

	return &EvalResult{Stdout: stdout, Stderr: stderr}, nil
}

func (s *Session) runCellInHost(soPath, entryName string) (string, string, error) {
	if _, err := fmt.Fprintf(s.hostIn, "LOAD %s %s\n", soPath, entryName); err != nil {
		return "", "", err
	}

	type readRes struct {
		data string
		err  error
	}
	outCh := make(chan readRes, 1)
	errCh := make(chan readRes, 1)

	go func() {
		raw, err := s.hostOut.ReadBytes(recordSep)
		if len(raw) > 0 && raw[len(raw)-1] == recordSep {
			raw = raw[:len(raw)-1]
		}
		outCh <- readRes{string(raw), err}
	}()
	go func() {
		raw, err := s.hostErr.ReadBytes(recordSep)
		if len(raw) > 0 && raw[len(raw)-1] == recordSep {
			raw = raw[:len(raw)-1]
		}
		errCh <- readRes{string(raw), err}
	}()

	_, ctrlErr := s.hostCtrl.ReadString('\n')
	if ctrlErr != nil {
		return "", "", ctrlErr
	}
	or := <-outCh
	er := <-errCh
	return or.data, er.data, nil
}

func (s *Session) evalMetaCommand(line string) (*EvalResult, error) {
	parts := strings.SplitN(line, " ", 2)
	cmd := parts[0]
	arg := ""
	if len(parts) > 1 {
		arg = strings.TrimSpace(parts[1])
	}
	switch cmd {
	case ":quit", ":q", ":exit":
		return &EvalResult{Quit: true}, nil
	case ":help", ":h":
		help := strings.Join([]string{
			"up interactive REPL commands:",
			"  :type <expr>    Show static inferred type without executing",
			"  :ir <expr>      Show generated LLVM 18 IR for an expression or statement",
			"  :vars           List live session variables and their types",
			"  :funcs          List defined functions, classes, interfaces, and type aliases",
			"  :load <file>    Load top-level definitions from a .up file",
			"  :reset          Clear session variables and definitions",
			"  :help           Show this help message",
			"  :quit           Exit REPL (or press Ctrl-D)",
		}, "\n") + "\n"
		return &EvalResult{Stdout: help}, nil
	case ":vars":
		if len(s.vars) == 0 {
			return &EvalResult{Stdout: "(no live variables)\n"}, nil
		}
		var sb strings.Builder
		for _, v := range s.vars {
			fmt.Fprintf(&sb, "  %-16s : %s\n", v.Name, v.Type.String())
		}
		return &EvalResult{Stdout: sb.String()}, nil
	case ":funcs", ":defs":
		if len(s.declNames) == 0 {
			return &EvalResult{Stdout: "(no definitions)\n"}, nil
		}
		var keys []string
		for k := range s.declNames {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		var sb strings.Builder
		for _, k := range keys {
			fmt.Fprintf(&sb, "  %-20s %s\n", k, s.declNames[k])
		}
		return &EvalResult{Stdout: sb.String()}, nil
	case ":reset":
		if err := s.resetState(); err != nil {
			return &EvalResult{Stderr: err.Error() + "\n"}, nil
		}
		return &EvalResult{Stdout: "session reset\n"}, nil
	case ":type", ":t":
		if arg == "" {
			return &EvalResult{Stderr: "usage: :type <expr>\n"}, nil
		}
		full := s.buildBaseProgram(nil, nil, fmt.Sprintf("func __repl_type(%s) {\n%s\n}", s.buildParamHeader(), arg))
		_, res, err := compiler.CheckSourceWithDir(full, s.baseDir)
		if err != nil {
			return &EvalResult{Stderr: err.Error() + "\n"}, nil
		}
		cf := res.Functions["fn___repl_type"]
		if cf != nil && cf.Decl != nil && cf.Decl.Body != nil && len(cf.Decl.Body.Stmts) > 0 {
			if es, ok := cf.Decl.Body.Stmts[len(cf.Decl.Body.Stmts)-1].(*ast.ExprStmt); ok {
				if et := cf.ExprTypes[es.Expr]; et != nil {
					return &EvalResult{Stdout: et.String() + "\n"}, nil
				}
			}
		}
		return &EvalResult{Stdout: "nil\n"}, nil
	case ":ir":
		if arg == "" {
			return &EvalResult{Stderr: "usage: :ir <expr>\n"}, nil
		}
		full := s.buildBaseProgram(nil, nil, fmt.Sprintf("func __repl_ir(%s) {\n%s\n}", s.buildParamHeader(), arg))
		prog, res, err := compiler.CheckSourceWithDir(full, s.baseDir)
		if err != nil {
			return &EvalResult{Stderr: err.Error() + "\n"}, nil
		}
		ir, err := codegen.GenerateReplCellLLVM(prog, res, codegen.ReplCellSpec{
			EntryName:       "up_repl_ir_preview",
			ExistingVars:    s.vars,
			PrevFuncs:       s.loadedFuncs,
			PrevClasses:     s.loadedClass,
			CellFuncMangled: "fn___repl_ir",
			LastResultSlot:  -1,
		})
		if err != nil {
			return &EvalResult{Stderr: err.Error() + "\n"}, nil
		}
		// Return only the generated entry function portion for concise display
		if idx := strings.Index(ir, "define void @up_repl_ir_preview()"); idx >= 0 {
			return &EvalResult{Stdout: ir[idx:]}, nil
		}
		return &EvalResult{Stdout: ir}, nil
	case ":load":
		if arg == "" {
			return &EvalResult{Stderr: "usage: :load <file.up>\n"}, nil
		}
		data, err := os.ReadFile(arg)
		if err != nil {
			return &EvalResult{Stderr: err.Error() + "\n"}, nil
		}
		return s.loadFile(string(data), arg)
	default:
		return &EvalResult{Stderr: fmt.Sprintf("unknown command %q (type :help for commands)\n", cmd)}, nil
	}
}

func (s *Session) loadFile(src, name string) (*EvalResult, error) {
	// Parse file and load its imports, type decls, interfaces, classes, and non-main functions
	toks, err := lexer.Tokenize(src)
	if err != nil {
		return &EvalResult{Stderr: err.Error() + "\n"}, nil
	}
	prog, errs := parser.Parse(toks)
	if len(errs) > 0 {
		return &EvalResult{Stderr: strings.Join(errs, "\n") + "\n"}, nil
	}
	var out bytes.Buffer
	for _, imp := range prog.Imports {
		res, err := s.evalImport(imp.String())
		if err != nil {
			return nil, err
		}
		if res.Stderr != "" {
			return res, nil
		}
	}
	// Load entire non-main source cleanly as a decl block by stripping `func main()` if present
	cleaned := stripMainFunc(src)
	if strings.TrimSpace(cleaned) != "" {
		res, err := s.evalDecl(cleaned)
		if err != nil {
			return nil, err
		}
		if res.Stderr != "" {
			return res, nil
		}
	}
	fmt.Fprintf(&out, "loaded %s\n", name)
	return &EvalResult{Stdout: out.String()}, nil
}

func stripMainFunc(src string) string {
	idx := strings.Index(src, "func main(")
	if idx < 0 {
		return src
	}
	depth := 0
	started := false
	end := len(src)
	for i := idx; i < len(src); i++ {
		if src[i] == '{' {
			depth++
			started = true
		} else if src[i] == '}' {
			depth--
			if started && depth == 0 {
				end = i + 1
				break
			}
		}
	}
	return src[:idx] + src[end:]
}

// NeedsMoreInput returns true when braces, parens, brackets, or strings are still unclosed.
func NeedsMoreInput(src string) bool {
	brace, paren, bracket := 0, 0, 0
	inStr := false
	inChar := false
	inComment := false
	for i := 0; i < len(src); i++ {
		c := src[i]
		if inComment {
			if c == '\n' {
				inComment = false
			}
			continue
		}
		if inStr {
			if c == '\\' && i+1 < len(src) {
				i++
				continue
			}
			if c == '"' {
				inStr = false
			}
			continue
		}
		if inChar {
			if c == '\\' && i+1 < len(src) {
				i++
				continue
			}
			if c == '\'' {
				inChar = false
			}
			continue
		}
		switch c {
		case '#':
			inComment = true
		case '"':
			inStr = true
		case '\'':
			inChar = true
		case '{':
			brace++
		case '}':
			brace--
		case '(':
			paren++
		case ')':
			paren--
		case '[':
			bracket++
		case ']':
			bracket--
		}
	}
	return brace > 0 || paren > 0 || bracket > 0 || inStr
}

// Complete returns Tab-completion candidates for the current input prefix.
func (s *Session) Complete(prefix string) []string {
	var cands []string
	seen := make(map[string]bool)
	add := func(w string) {
		if strings.HasPrefix(w, prefix) && !seen[w] {
			seen[w] = true
			cands = append(cands, w)
		}
	}
	// Member completion after '.'
	if dot := strings.LastIndex(prefix, "."); dot >= 0 {
		recv := prefix[:dot]
		memberPref := prefix[dot+1:]
		if sm, ok := types.BuiltinStdModules[recv]; ok {
			for m := range sm.Functions {
				if strings.HasPrefix(m, memberPref) {
					add(recv + "." + m)
				}
			}
		}
		if idx, ok := s.varMap[recv]; ok {
			vt := s.vars[idx].Type.UnwrapFreeze()
			if clsName := vt.BaseClassName(); clsName != "" {
				if sc, ok := types.BuiltinSysClasses[clsName]; ok {
					for m := range sc.MethodMap {
						if strings.HasPrefix(m, memberPref) {
							add(recv + "." + m)
						}
					}
				} else if s.lastTypeRes != nil {
					if cls, ok := s.lastTypeRes.Classes[clsName]; ok {
						for _, f := range cls.Fields {
							if strings.HasPrefix(f.Name, memberPref) {
								add(recv + "." + f.Name)
							}
						}
						for m := range cls.Methods {
							if m != "init" && m != "deinit" && strings.HasPrefix(m, memberPref) {
								add(recv + "." + m)
							}
						}
					}
				}
			}
		}
		sort.Strings(cands)
		return cands
	}
	for _, v := range s.vars {
		add(v.Name)
	}
	for name := range s.declNames {
		add(name)
	}
	for mod := range types.BuiltinStdModules {
		add(mod)
	}
	for _, kw := range []string{"import", "func", "class", "interface", "type", "if", "else", "for", "in", "while", "match", "with", "out", "try", "catch", "throw", "up", "down", "side", "freeze", "const", "assert", "no", "return", "print", "input", "len", "typeof", "is_frozen", ":help", ":type", ":ir", ":vars", ":funcs", ":load", ":reset", ":quit"} {
		add(kw)
	}
	sort.Strings(cands)
	return cands
}

// RunInteractive runs the interactive REPL loop on stdin/stdout/stderr.
func RunInteractive(baseDir string) error {
	sess, err := NewSession(baseDir)
	if err != nil {
		return err
	}
	defer sess.Close()

	isTTY := isTerminal(os.Stdin.Fd())
	if isTTY {
		fmt.Println("up native LLVM 18 REPL (type :help for commands, Ctrl-D or :quit to exit)")
		return runTTYLoop(sess)
	}
	return runPipedLoop(sess, os.Stdin, os.Stdout, os.Stderr)
}

func runPipedLoop(sess *Session, in io.Reader, out, errOut io.Writer) error {
	sc := bufio.NewScanner(in)
	var buf strings.Builder
	for sc.Scan() {
		line := sc.Text()
		if buf.Len() > 0 {
			buf.WriteByte('\n')
		}
		buf.WriteString(line)
		if NeedsMoreInput(buf.String()) {
			continue
		}
		src := buf.String()
		buf.Reset()
		res, err := sess.Eval(src)
		if err != nil {
			fmt.Fprintln(errOut, err)
			continue
		}
		if res.Stdout != "" {
			io.WriteString(out, res.Stdout)
		}
		if res.Stderr != "" {
			io.WriteString(errOut, res.Stderr)
		}
		if res.Quit {
			return nil
		}
	}
	if buf.Len() > 0 {
		res, err := sess.Eval(buf.String())
		if err != nil {
			fmt.Fprintln(errOut, err)
		} else {
			if res.Stdout != "" {
				io.WriteString(out, res.Stdout)
			}
			if res.Stderr != "" {
				io.WriteString(errOut, res.Stderr)
			}
		}
	}
	return sc.Err()
}
