package lsp

import (
	"bufio"
	"encoding/json"
	"fmt"
	"io"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/compiler"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/token"
	"github.com/KennethanCeyer/up/src/types"
)

type rpcMessage struct {
	JSONRPC string          `json:"jsonrpc"`
	ID      json.RawMessage `json:"id,omitempty"`
	Method  string          `json:"method,omitempty"`
	Params  json.RawMessage `json:"params,omitempty"`
	Result  any             `json:"result,omitempty"`
	Error   *rpcError       `json:"error,omitempty"`
}

type rpcError struct {
	Code    int    `json:"code"`
	Message string `json:"message"`
}

type docState struct {
	URI      string
	Text     string
	Lines    []string
	Prog     *ast.Program
	CheckRes *types.CheckResult
	Index    *types.TypeIndex
}

type Server struct {
	in       *bufio.Reader
	out      io.Writer
	docs     map[string]*docState
	shutdown bool
}

func NewServer(in io.Reader, out io.Writer) *Server {
	return &Server{
		in:   bufio.NewReader(in),
		out:  out,
		docs: make(map[string]*docState),
	}
}

func (s *Server) Run() error {
	for {
		body, err := s.readMessage()
		if err != nil {
			if err == io.EOF {
				return nil
			}
			return err
		}
		var msg rpcMessage
		if err := json.Unmarshal(body, &msg); err != nil {
			continue
		}
		if s.handleMessage(&msg) {
			return nil
		}
	}
}

func (s *Server) readMessage() ([]byte, error) {
	contentLen := -1
	for {
		line, err := s.in.ReadString('\n')
		if err != nil {
			return nil, err
		}
		line = strings.TrimRight(line, "\r\n")
		if line == "" {
			break
		}
		if strings.HasPrefix(strings.ToLower(line), "content-length:") {
			val := strings.TrimSpace(line[len("content-length:"):])
			n, err := strconv.Atoi(val)
			if err == nil {
				contentLen = n
			}
		}
	}
	if contentLen < 0 {
		return nil, fmt.Errorf("missing Content-Length header")
	}
	buf := make([]byte, contentLen)
	if _, err := io.ReadFull(s.in, buf); err != nil {
		return nil, err
	}
	return buf, nil
}

func (s *Server) writeMessage(msg any) error {
	data, err := json.Marshal(msg)
	if err != nil {
		return err
	}
	header := fmt.Sprintf("Content-Length: %d\r\n\r\n", len(data))
	if _, err := io.WriteString(s.out, header); err != nil {
		return err
	}
	_, err = s.out.Write(data)
	return err
}

func (s *Server) reply(id json.RawMessage, result any) {
	_ = s.writeMessage(rpcMessage{
		JSONRPC: "2.0",
		ID:      id,
		Result:  result,
	})
}

func (s *Server) notify(method string, params any) {
	raw, _ := json.Marshal(params)
	_ = s.writeMessage(rpcMessage{
		JSONRPC: "2.0",
		Method:  method,
		Params:  raw,
	})
}

func (s *Server) handleMessage(msg *rpcMessage) bool {
	switch msg.Method {
	case "initialize":
		s.reply(msg.ID, map[string]any{
			"capabilities": map[string]any{
				"textDocumentSync":   1,
				"hoverProvider":      true,
				"inlayHintProvider":  true,
				"definitionProvider": true,
				"completionProvider": map[string]any{
					"triggerCharacters": []string{"."},
				},
			},
			"serverInfo": map[string]any{
				"name":    "up-lsp",
				"version": "0.1.0",
			},
		})
	case "initialized":
		// no-op
	case "shutdown":
		s.shutdown = true
		s.reply(msg.ID, nil)
	case "exit":
		return true
	case "textDocument/didOpen":
		var p struct {
			TextDocument struct {
				URI  string `json:"uri"`
				Text string `json:"text"`
			} `json:"textDocument"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			s.analyzeAndPublish(p.TextDocument.URI, p.TextDocument.Text)
		}
	case "textDocument/didChange":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
			ContentChanges []struct {
				Text string `json:"text"`
			} `json:"contentChanges"`
		}
		if json.Unmarshal(msg.Params, &p) == nil && len(p.ContentChanges) > 0 {
			s.analyzeAndPublish(p.TextDocument.URI, p.ContentChanges[len(p.ContentChanges)-1].Text)
		}
	case "textDocument/didClose":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			delete(s.docs, p.TextDocument.URI)
			s.notify("textDocument/publishDiagnostics", map[string]any{
				"uri":         p.TextDocument.URI,
				"diagnostics": []any{},
			})
		}
	case "textDocument/hover":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
			Position struct {
				Line      int `json:"line"`
				Character int `json:"character"`
			} `json:"position"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			s.reply(msg.ID, s.handleHover(p.TextDocument.URI, p.Position.Line, p.Position.Character))
		} else {
			s.reply(msg.ID, nil)
		}
	case "textDocument/inlayHint":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			s.reply(msg.ID, s.handleInlayHints(p.TextDocument.URI))
		} else {
			s.reply(msg.ID, []any{})
		}
	case "textDocument/completion":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
			Position struct {
				Line      int `json:"line"`
				Character int `json:"character"`
			} `json:"position"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			s.reply(msg.ID, s.handleCompletion(p.TextDocument.URI, p.Position.Line, p.Position.Character))
		} else {
			s.reply(msg.ID, []any{})
		}
	case "textDocument/definition":
		var p struct {
			TextDocument struct {
				URI string `json:"uri"`
			} `json:"textDocument"`
			Position struct {
				Line      int `json:"line"`
				Character int `json:"character"`
			} `json:"position"`
		}
		if json.Unmarshal(msg.Params, &p) == nil {
			s.reply(msg.ID, s.handleDefinition(p.TextDocument.URI, p.Position.Line, p.Position.Character))
		} else {
			s.reply(msg.ID, nil)
		}
	default:
		if len(msg.ID) > 0 {
			s.reply(msg.ID, nil)
		}
	}
	return false
}

var posRe = regexp.MustCompile(`(\d+):(\d+):?\s*(.*)`)

func makeDiag(line1, col1 int, msg string) map[string]any {
	if line1 < 1 {
		line1 = 1
	}
	if col1 < 1 {
		col1 = 1
	}
	l0 := line1 - 1
	c0 := col1 - 1
	return map[string]any{
		"range": map[string]any{
			"start": map[string]any{"line": l0, "character": c0},
			"end":   map[string]any{"line": l0, "character": c0 + 1},
		},
		"severity": 1,
		"source":   "up",
		"message":  msg,
	}
}

func pathToFileURI(p string) string {
	if p == "" {
		return ""
	}
	if strings.HasPrefix(p, "file://") {
		return p
	}
	if abs, err := filepath.Abs(p); err == nil {
		p = abs
	}
	return "file://" + filepath.ToSlash(p)
}

func makeLSPDiag(src string, d diag.Diagnostic) map[string]any {
	sl, sc, el, ec := diag.LSPRange(src, d.Pos)
	msg := d.Message
	if d.Help != "" {
		msg += "\nhelp: " + d.Help
	}
	m := map[string]any{
		"range": map[string]any{
			"start": map[string]any{"line": sl, "character": sc},
			"end":   map[string]any{"line": el, "character": ec},
		},
		"severity": 1,
		"source":   "up",
		"message":  msg,
	}
	if d.Code != "" {
		m["code"] = d.Code
	}
	return m
}

func (s *Server) analyzeAndPublish(uri, text string) {
	doc := &docState{
		URI:   uri,
		Text:  text,
		Lines: strings.Split(text, "\n"),
	}
	s.docs[uri] = doc

	docPath := ""
	baseDir := ""
	if strings.HasPrefix(uri, "file://") {
		if u, uerr := url.Parse(uri); uerr == nil && u.Path != "" {
			docPath = u.Path
			baseDir = filepath.Dir(u.Path)
		}
	}
	sources := map[string]string{docPath: text, "": text}
	byURI := map[string][]any{uri: make([]any, 0)}

	addDiag := func(d diag.Diagnostic) {
		targetURI := uri
		targetSrc := text
		if d.Pos.File != "" && d.Pos.File != docPath {
			targetURI = pathToFileURI(d.Pos.File)
			if s2, ok := sources[d.Pos.File]; ok {
				targetSrc = s2
			} else if b, err := os.ReadFile(d.Pos.File); err == nil {
				targetSrc = string(b)
				sources[d.Pos.File] = targetSrc
			}
		}
		byURI[targetURI] = append(byURI[targetURI], makeLSPDiag(targetSrc, d))
	}

	publishAll := func() {
		s.notify("textDocument/publishDiagnostics", map[string]any{
			"uri":         uri,
			"diagnostics": byURI[uri],
		})
		for u, ds := range byURI {
			if u == uri {
				continue
			}
			s.notify("textDocument/publishDiagnostics", map[string]any{
				"uri":         u,
				"diagnostics": ds,
			})
		}
	}

	toks, err := lexer.TokenizeFile(text, docPath)
	if err != nil {
		if se, ok := err.(*diag.SingleError); ok {
			addDiag(se.Diag)
		} else {
			line, col, msg := 1, 1, err.Error()
			if m := posRe.FindStringSubmatch(err.Error()); len(m) == 4 {
				line, _ = strconv.Atoi(m[1])
				col, _ = strconv.Atoi(m[2])
				msg = m[0]
			}
			addDiag(diag.Diagnostic{Code: "E_LEX", Message: msg, Pos: token.Pos{File: docPath, Line: line, Col: col}})
		}
		publishAll()
		return
	}

	prog, parseDiags := parser.ParseWithDiags(toks)
	doc.Prog = prog
	for _, pd := range parseDiags {
		addDiag(pd)
	}

	if impErr := compiler.ResolveImportsWithSources(prog, baseDir, sources); impErr != nil {
		if el, ok := impErr.(*diag.ErrorList); ok {
			for k, v := range el.Sources {
				sources[k] = v
			}
			for _, id := range el.Items {
				addDiag(id)
			}
		} else {
			line, col, msg := 1, 1, impErr.Error()
			if m := posRe.FindStringSubmatch(impErr.Error()); len(m) == 4 {
				line, _ = strconv.Atoi(m[1])
				col, _ = strconv.Atoi(m[2])
				msg = m[3]
			}
			addDiag(diag.Diagnostic{Code: "E_IMPORT", Message: msg, Pos: token.Pos{File: docPath, Line: line, Col: col}})
		}
	}

	idx, checkRes := types.BuildTypeIndex(prog)
	doc.Index = idx
	doc.CheckRes = checkRes
	var typeDiags []diag.Diagnostic
	for _, d := range checkRes.Diagnostics {
		typeDiags = append(typeDiags, diag.Diagnostic{
			Code:       d.Code,
			Message:    d.Message,
			Help:       d.Help,
			Pos:        d.Pos,
			RelatedPos: d.RelatedPos,
			RelatedMsg: d.RelatedMsg,
		})
	}
	for _, td := range diag.Deduplicate(typeDiags) {
		addDiag(td)
	}
	publishAll()
}

func wordAt(lines []string, line0, col0 int) (string, string) {
	if line0 < 0 || line0 >= len(lines) {
		return "", ""
	}
	line := lines[line0]
	if col0 < 0 {
		col0 = 0
	}
	if col0 > len(line) {
		col0 = len(line)
	}
	isIdent := func(b byte) bool {
		return (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z') || (b >= '0' && b <= '9') || b == '_'
	}
	start := col0
	for start > 0 && isIdent(line[start-1]) {
		start--
	}
	end := col0
	for end < len(line) && isIdent(line[end]) {
		end++
	}
	word := line[start:end]
	prefix := ""
	if start > 0 && line[start-1] == '.' {
		pEnd := start - 1
		pStart := pEnd
		for pStart > 0 && isIdent(line[pStart-1]) {
			pStart--
		}
		prefix = line[pStart:pEnd]
	}
	return word, prefix
}

func (s *Server) handleHover(uri string, line0, col0 int) any {
	doc, ok := s.docs[uri]
	if !ok || doc.CheckRes == nil {
		return nil
	}
	word, prefix := wordAt(doc.Lines, line0, col0)
	if word == "" {
		return nil
	}

	// 1. Built-in stdlib module or systems class/method hover
	if prefix != "" {
		if doc.Prog != nil {
			for _, imp := range doc.Prog.Imports {
				if len(imp.Items) == 0 && imp.Alias == prefix {
					if sm, ok := types.BuiltinStdModules[imp.ModulePath]; ok {
						if m, ok := sm.Functions[word]; ok {
							return makeHover(fmt.Sprintf("func %s.%s(%s) -> %s", sm.Name, word, joinTypes(m.Params), m.ReturnType))
						}
					}
				}
			}
		}
		if sm, ok := types.BuiltinStdModules[prefix]; ok {
			if m, ok := sm.Functions[word]; ok {
				return makeHover(fmt.Sprintf("func %s.%s(%s) -> %s", sm.Name, word, joinTypes(m.Params), m.ReturnType))
			}
		}
		if sc, ok := types.BuiltinSysClasses[prefix]; ok {
			if m, ok := sc.StaticMap[word]; ok {
				return makeHover(fmt.Sprintf("static func %s.%s(%s) -> %s", prefix, word, joinTypes(m.Params), m.ReturnType))
			}
		}
		// Check inferred type of prefix variable
		if varSym := s.findSymbolByName(doc, prefix); varSym != nil {
			base := strings.TrimSuffix(varSym.Type, "?")
			if base == "str" || base == "string" {
				if sm, ok := types.BuiltinStringMethods[word]; ok {
					return makeHover(fmt.Sprintf("func str.%s(%s) -> %s", word, joinTypes(sm.Params), sm.ReturnType))
				}
			}
			if base == "float" || base == "float32" || base == "float64" || base == "int" || base == "uint" || strings.HasPrefix(base, "int") || strings.HasPrefix(base, "uint") {
				switch word {
				case "to_float":
					return makeHover(fmt.Sprintf("func %s.to_float(precision?: int) -> float | str", base))
				case "to_int":
					return makeHover(fmt.Sprintf("func %s.to_int() -> int", base))
				case "to_str":
					return makeHover(fmt.Sprintf("func %s.to_str() -> str", base))
				}
			}
			if base == "FlowGroup" && word == "add" {
				return makeHover("func FlowGroup.add(flow: upflow<T>) -> FlowGroup")
			}
			if sc, ok := types.BuiltinSysClasses[base]; ok {
				if m, ok := sc.MethodMap[word]; ok {
					return makeHover(fmt.Sprintf("func %s.%s(%s) -> %s", base, word, joinTypes(m.Params), m.ReturnType))
				}
			}
			if cls := s.findClass(doc, base); cls != nil {
				if f, ok := cls.FieldMap[word]; ok {
					return makeHover(fmt.Sprintf("(field) %s.%s: %s", cls.DisplayName, f.Name, f.Type))
				}
				if m, ok := cls.Methods[word]; ok {
					return makeHover(fmt.Sprintf("(method) %s.%s -> %s", cls.DisplayName, m.Decl.Name, m.ReturnType))
				}
			}
		}
	}

	if sc, ok := types.BuiltinSysClasses[word]; ok {
		return makeHover(fmt.Sprintf("built-in systems class %s", sc.Name))
	}

	// 2. Exact position lookup in TypeIndex
	if doc.Index != nil {
		if sym, ok := doc.Index.HoverAt(line0+1, col0+1); ok && (sym.Name == word || strings.HasSuffix(sym.Name, "."+word)) {
			return makeHover(fmt.Sprintf("(%s) %s: %s", sym.Kind, sym.Name, sym.Type))
		}
	}

	// 3. Symbol name lookup (for references to variables, functions, classes)
	if sym := s.findSymbolByName(doc, word); sym != nil {
		return makeHover(fmt.Sprintf("(%s) %s: %s", sym.Kind, sym.Name, sym.Type))
	}

	return nil
}

func makeHover(sig string) map[string]any {
	return map[string]any{
		"contents": map[string]any{
			"kind":  "markdown",
			"value": "```up\n" + sig + "\n```",
		},
	}
}

func joinTypes(ts []*types.Type) string {
	var parts []string
	for _, t := range ts {
		parts = append(parts, t.String())
	}
	return strings.Join(parts, ", ")
}

func (s *Server) findClass(doc *docState, name string) *types.ClassInfo {
	if doc == nil || doc.CheckRes == nil {
		return nil
	}
	if cls, ok := doc.CheckRes.Classes[name]; ok {
		return cls
	}
	for _, cls := range doc.CheckRes.ClassOrder {
		if cls.DisplayName == name {
			return cls
		}
	}
	return nil
}

func (s *Server) findSymbolByName(doc *docState, name string) *types.SymbolInfo {
	if doc.CheckRes == nil {
		return nil
	}
	for i := len(doc.CheckRes.InferredSymbols) - 1; i >= 0; i-- {
		sym := doc.CheckRes.InferredSymbols[i]
		if sym.Name == name || strings.HasSuffix(sym.Name, "."+name) {
			cp := sym
			return &cp
		}
	}
	return nil
}

func (s *Server) handleInlayHints(uri string) []any {
	doc, ok := s.docs[uri]
	if !ok || doc.Prog == nil || doc.CheckRes == nil {
		return []any{}
	}
	hints := make([]any, 0)
	addHint := func(pos token.Pos, nameLen int, label string) {
		if pos.Line < 1 || pos.Col < 1 {
			return
		}
		hints = append(hints, map[string]any{
			"position": map[string]any{
				"line":      pos.Line - 1,
				"character": pos.Col - 1 + nameLen,
			},
			"label":        label,
			"kind":         1, // Type
			"paddingLeft":  false,
			"paddingRight": true,
		})
	}

	// Walk class fields with omitted type annotations
	for _, cls := range doc.Prog.Classes {
		ci := doc.CheckRes.Classes[cls.Name]
		if ci == nil {
			continue
		}
		for _, f := range cls.Fields {
			if f.Type == nil {
				if fi, ok := ci.FieldMap[f.Name]; ok && fi.Type != nil && fi.Type.Kind != types.KindInvalid {
					colOffset := len(f.Name)
					if f.IsConst {
						colOffset += len("const ")
					}
					addHint(f.Pos, colOffset, ": "+fi.Type.String())
				}
			}
		}
	}

	// Walk statements inside checked functions for variables with omitted type annotations
	var walkBlock func(blk *ast.BlockStmt)
	walkBlock = func(blk *ast.BlockStmt) {
		if blk == nil {
			return
		}
		for _, st := range blk.Stmts {
			switch n := st.(type) {
			case *ast.VarDeclStmt:
				if n.Type == nil {
					if vt, ok := doc.CheckRes.VarTypes[n]; ok && vt != nil && vt.Kind != types.KindInvalid {
						offset := len(n.Name)
						if n.IsConst {
							offset += len("const ")
						}
						addHint(n.Pos, offset, ": "+vt.String())
					}
				}
			case *ast.AssignStmt:
				if doc.CheckRes.VarDecls[n] {
					if id, ok := n.Target.(*ast.IdentExpr); ok {
						if vt, ok := doc.CheckRes.VarTypes[n]; ok && vt != nil && vt.Kind != types.KindInvalid {
							addHint(id.Pos, len(id.Name), ": "+vt.String())
						}
					}
				}
			case *ast.BlockStmt:
				walkBlock(n)
			case *ast.IfStmt:
				walkBlock(n.Then)
				if eb, ok := n.Else.(*ast.BlockStmt); ok {
					walkBlock(eb)
				} else if ei, ok := n.Else.(*ast.IfStmt); ok {
					walkBlock(&ast.BlockStmt{Stmts: []ast.Stmt{ei}})
				}
			case *ast.WhileStmt:
				walkBlock(n.Body)
			case *ast.ForRangeStmt:
				walkBlock(n.Body)
			}
		}
	}

	for _, fn := range doc.Prog.Functions {
		walkBlock(fn.Body)
	}
	for _, cls := range doc.Prog.Classes {
		for _, m := range cls.Methods {
			walkBlock(m.Body)
		}
	}

	return hints
}

func (s *Server) handleCompletion(uri string, line0, col0 int) []any {
	doc, ok := s.docs[uri]
	items := make([]any, 0)
	addItem := func(label string, kind int, detail string) {
		items = append(items, map[string]any{
			"label":  label,
			"kind":   kind,
			"detail": detail,
		})
	}

	// Check dot-trigger completion: e.g. `File.`, `ring.`, `v.`
	if ok && line0 >= 0 && line0 < len(doc.Lines) {
		line := doc.Lines[line0]
		if col0 > len(line) {
			col0 = len(line)
		}
		before := line[:col0]
		if dotIdx := strings.LastIndex(before, "."); dotIdx >= 0 {
			left := before[:dotIdx]
			// Extract identifier immediately before '.'
			end := len(left)
			start := end
			for start > 0 && ((left[start-1] >= 'a' && left[start-1] <= 'z') || (left[start-1] >= 'A' && left[start-1] <= 'Z') || (left[start-1] >= '0' && left[start-1] <= '9') || left[start-1] == '_') {
				start--
			}
			recvName := left[start:end]
			if doc.Prog != nil {
				for _, imp := range doc.Prog.Imports {
					if len(imp.Items) == 0 && imp.Alias == recvName {
						if sm, ok := types.BuiltinStdModules[imp.ModulePath]; ok {
							for _, m := range sm.Functions {
								addItem(m.Name, 3, fmt.Sprintf("(%s) -> %s", joinTypes(m.Params), m.ReturnType))
							}
							return items
						}
					}
				}
			}
			if sc, isStatic := types.BuiltinSysClasses[recvName]; isStatic {
				for _, m := range sc.StaticMap {
					addItem(m.Name, 2, fmt.Sprintf("(%s) -> %s", joinTypes(m.Params), m.ReturnType))
				}
				return items
			}
			if sym := s.findSymbolByName(doc, recvName); sym != nil {
				base := strings.TrimSuffix(sym.Type, "?")
				if base == "str" || base == "string" {
					for _, sm := range types.BuiltinStringMethods {
						addItem(sm.Name, 2, fmt.Sprintf("(%s) -> %s", joinTypes(sm.Params), sm.ReturnType))
					}
					return items
				}
				if base == "float" || base == "float32" || base == "float64" || base == "int" || base == "uint" || strings.HasPrefix(base, "int") || strings.HasPrefix(base, "uint") {
					addItem("to_float", 2, "(precision?: int) -> float | str")
					addItem("to_int", 2, "() -> int")
					addItem("to_str", 2, "() -> str")
					return items
				}
				if strings.HasPrefix(base, "upflow<") {
					addItem("then", 2, "{ it => U } -> upflow<U>")
					addItem("recover", 2, "{ err => T } -> upflow<T>")
					addItem("or_else", 2, "(default: T) -> T")
					addItem("down", 2, "() -> T")
					addItem("is_err", 2, "() -> bool")
					addItem("error", 2, "() -> string")
					addItem("pipe_to", 2, "(p: Pipe) -> upflow<T>")
					addItem("is_done", 2, "() -> bool")
					addItem("wait", 2, "() -> nil")
					addItem("detach", 2, "() -> nil")
					return items
				}
				if strings.HasPrefix(base, "side<") {
					addItem("next", 2, "() -> T")
					addItem("done", 2, "() -> bool")
					return items
				}
				if strings.HasPrefix(base, "Map<") {
					addItem("set", 2, "(k: K, v: V) -> Map<K, V>")
					addItem("get", 2, "(k: K) -> V")
					addItem("has", 2, "(k: K) -> bool")
					addItem("delete", 2, "(k: K) -> bool")
					addItem("len", 2, "() -> int")
					addItem("keys", 2, "() -> [K]")
					return items
				}
				if sc, isSys := types.BuiltinSysClasses[base]; isSys {
					if base == "FlowGroup" {
						addItem("add", 2, "(flow: upflow<T>) -> FlowGroup")
					}
					for _, m := range sc.MethodMap {
						addItem(m.Name, 2, fmt.Sprintf("(%s) -> %s", joinTypes(m.Params), m.ReturnType))
					}
					return items
				}
				if strings.HasPrefix(base, "[") && strings.HasSuffix(base, "]") {
					addItem("lazy", 2, "() -> Lazy<T> (zero-alloc fused pipeline)")
					addItem("push", 2, "append element to list")
					addItem("pop", 2, "remove and return last element")
					addItem("map", 2, "{ it => U } -> [U]")
					addItem("flat_map", 2, "{ it => [U] } -> [U]")
					addItem("filter", 2, "{ it => bool } -> [T]")
					addItem("reduce", 2, "(init) { acc, x => acc }")
					addItem("for_each", 2, "{ it => nil }")
					addItem("any", 2, "{ it => bool } -> bool")
					addItem("all", 2, "{ it => bool } -> bool")
					addItem("count_where", 2, "{ it => bool } -> int")
					if base == "[float]" {
						addItem("dot", 2, "([float]) -> float (16-wide superscalar FMA)")
						addItem("sum", 2, "() -> float (16-wide superscalar SIMD)")
						addItem("min_val", 2, "() -> float (4-wide SIMD)")
						addItem("max_val", 2, "() -> float (4-wide SIMD)")
						addItem("add", 2, "([float]) -> [float] (4-wide SIMD)")
						addItem("sub", 2, "([float]) -> [float] (4-wide SIMD)")
						addItem("mul", 2, "([float]) -> [float] (4-wide SIMD)")
						addItem("div", 2, "([float]) -> [float] (4-wide SIMD)")
						addItem("scale", 2, "(float) -> [float] (4-wide SIMD)")
						addItem("fma", 2, "([float], [float]) -> [float] (4-wide SIMD FMA)")
						addItem("abs", 2, "() -> [float] (4-wide SIMD)")
						addItem("sqrt", 2, "() -> [float] (4-wide SIMD)")
						addItem("clamp", 2, "(float, float) -> [float] (4-wide SIMD)")
						addItem("norm", 2, "() -> float")
						addItem("relu", 2, "() -> [float]")
						addItem("softmax", 2, "() -> [float]")
						addItem("sigmoid", 2, "() -> [float]")
					} else if base == "[int]" {
						addItem("dot", 2, "([int]) -> int (16-wide superscalar SIMD)")
						addItem("sum", 2, "() -> int (16-wide superscalar SIMD)")
						addItem("min_val", 2, "() -> int")
						addItem("max_val", 2, "() -> int")
						addItem("add", 2, "([int]) -> [int] (4-wide SIMD)")
						addItem("sub", 2, "([int]) -> [int] (4-wide SIMD)")
						addItem("mul", 2, "([int]) -> [int] (4-wide SIMD)")
						addItem("scale", 2, "(int) -> [int] (4-wide SIMD)")
					}
					return items
				}
				if doc.CheckRes != nil {
					if iface, ok := doc.CheckRes.Interfaces[base]; ok {
						for _, m := range iface.MethodOrder {
							addItem(m.Name, 2, "-> "+m.ReturnType.String())
						}
						return items
					}
					if cls := s.findClass(doc, base); cls != nil {
						for _, f := range cls.Fields {
							addItem(f.Name, 5, f.Type.String())
						}
						for mName, m := range cls.Methods {
							if mName == "init" || mName == "deinit" {
								continue
							}
							addItem(mName, 2, "-> "+m.ReturnType.String())
						}
						return items
					}
				}
			}
		}
	}

	// General completions: keywords, stdlib modules, built-in systems classes, constraints, builtins, document symbols
	for _, kw := range []string{"import", "as", "with", "out", "type", "interface", "abstract", "virtual", "is", "assert", "no", "atomic", "watch", "pub", "priv", "prot", "up", "down", "side", "match", "func", "class", "override", "where", "orderby", "select", "skip", "take", "scope", "const", "freeze", "from", "try", "catch", "finally", "throw", "pass", "this", "super", "it", "return", "if", "else", "for", "in", "range", "while", "break", "continue", "true", "false", "nil"} {
		addItem(kw, 14, "keyword")
	}
	for modName := range types.BuiltinStdModules {
		addItem(modName, 9, "stdlib module")
	}
	addItem("Map", 7, "built-in generic Map<K, V>")
	addItem("Set", 7, "built-in generic Set<T>")
	addItem("Frozen", 7, "static immutable wrapper Frozen<T>")
	addItem("Pick", 7, "structural type expression Pick<Class, \"k1\" | \"k2\">")
	addItem("Omit", 7, "structural type expression Omit<Class, \"k1\" | \"k2\">")
	for _, c := range []string{"Numeric", "Integer", "Comparable", "Equatable", "Printable"} {
		addItem(c, 8, "generic where constraint")
	}
	for _, pt := range []string{"int", "int4", "int8", "int16", "int32", "int64", "uint", "uint4", "uint8", "uint16", "uint32", "uint64", "float", "float32", "float64", "bool", "byte", "str", "nil"} {
		addItem(pt, 7, "primitive type")
	}
	for name := range types.BuiltinSysClasses {
		addItem(name, 7, "built-in systems class")
	}
	for _, bi := range []string{"print", "write", "eprint", "format", "input", "read_line", "sleep", "array", "list", "list_fill", "set", "pipe", "len", "hash", "is_frozen", "sqrt", "abs", "min", "max", "str", "int", "int4", "int8", "int16", "int32", "int64", "uint", "uint4", "uint8", "uint16", "uint32", "uint64", "float", "float32", "float64", "byte", "bool", "typeof", "reflect", "stacktrace", "panic", "fail", "drop", "format_float", "clock_ms", "syscall", "is_alive", "mem_live", "mem_freed"} {
		addItem(bi, 3, "builtin function")
	}
	if ok && doc.CheckRes != nil {
		seen := make(map[string]bool)
		for _, sym := range doc.CheckRes.InferredSymbols {
			if strings.Contains(sym.Name, ".") || seen[sym.Name] {
				continue
			}
			seen[sym.Name] = true
			kind := 6 // Variable
			if sym.Kind == "func" {
				kind = 3
			} else if sym.Kind == "class" || sym.Kind == "type" {
				kind = 7
			} else if sym.Kind == "interface" {
				kind = 8
			}
			addItem(sym.Name, kind, sym.Type)
		}
	}
	return items
}

func (s *Server) handleDefinition(uri string, line0, col0 int) any {
	doc, ok := s.docs[uri]
	if !ok || doc.CheckRes == nil {
		return nil
	}
	word, _ := wordAt(doc.Lines, line0, col0)
	if word == "" {
		return nil
	}
	if sym := s.findSymbolByName(doc, word); sym != nil && sym.Pos.Line > 0 {
		l0 := sym.Pos.Line - 1
		c0 := sym.Pos.Col - 1
		if c0 < 0 {
			c0 = 0
		}
		return map[string]any{
			"uri": uri,
			"range": map[string]any{
				"start": map[string]any{"line": l0, "character": c0},
				"end":   map[string]any{"line": l0, "character": c0 + len(word)},
			},
		}
	}
	return nil
}
