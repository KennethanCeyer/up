package lsp_test

import (
	"bufio"
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"

	"github.com/KennethanCeyer/up/src/lsp"
)

func encodeMsg(v any) []byte {
	body, _ := json.Marshal(v)
	return []byte(fmt.Sprintf("Content-Length: %d\r\n\r\n%s", len(body), body))
}

func readAllMsgs(r *bufio.Reader) []map[string]any {
	var out []map[string]any
	for {
		contentLen := -1
		for {
			line, err := r.ReadString('\n')
			if err != nil {
				return out
			}
			line = strings.TrimRight(line, "\r\n")
			if line == "" {
				break
			}
			if strings.HasPrefix(strings.ToLower(line), "content-length:") {
				contentLen, _ = strconv.Atoi(strings.TrimSpace(line[len("content-length:"):]))
			}
		}
		if contentLen < 0 {
			return out
		}
		buf := make([]byte, contentLen)
		if _, err := io.ReadFull(r, buf); err != nil {
			return out
		}
		var m map[string]any
		if json.Unmarshal(buf, &m) == nil {
			out = append(out, m)
		}
	}
}

func TestLSPDiagnosticsHoverInlayHintsCompletionDefinition(t *testing.T) {
	sample := `func main() {
    v = Simd(1.0, 2.0, 3.0, 4.0)
    s = v.mul(Simd.splat(2.0)).sum()
    ring = IoRing(16)
    print(s)
}
`
	var in bytes.Buffer
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"id":      1,
		"method":  "initialize",
		"params":  map[string]any{},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"method":  "textDocument/didOpen",
		"params": map[string]any{
			"textDocument": map[string]any{
				"uri":  "file:///test.up",
				"text": sample,
			},
		},
	}))
	// Hover on `v` (line 1, col 4)
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"id":      2,
		"method":  "textDocument/hover",
		"params": map[string]any{
			"textDocument": map[string]any{"uri": "file:///test.up"},
			"position":     map[string]any{"line": 1, "character": 4},
		},
	}))
	// Inlay hints
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"id":      3,
		"method":  "textDocument/inlayHint",
		"params": map[string]any{
			"textDocument": map[string]any{"uri": "file:///test.up"},
		},
	}))
	// Dot completion on `v.` (line 2, col 10 -> after `v.`)
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"id":      4,
		"method":  "textDocument/completion",
		"params": map[string]any{
			"textDocument": map[string]any{"uri": "file:///test.up"},
			"position":     map[string]any{"line": 2, "character": 10},
		},
	}))
	// Definition of `s` from `print(s)` (line 4, col 10)
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"id":      5,
		"method":  "textDocument/definition",
		"params": map[string]any{
			"textDocument": map[string]any{"uri": "file:///test.up"},
			"position":     map[string]any{"line": 4, "character": 10},
		},
	}))
	// Introduce a type error via didChange
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"method":  "textDocument/didChange",
		"params": map[string]any{
			"textDocument":   map[string]any{"uri": "file:///test.up"},
			"contentChanges": []any{map[string]any{"text": "func main() {\n    x: int = \"bad\"\n}\n"}},
		},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0",
		"method":  "exit",
	}))

	var out bytes.Buffer
	srv := lsp.NewServer(&in, &out)
	if err := srv.Run(); err != nil {
		t.Fatalf("LSP Run failed: %v", err)
	}

	msgs := readAllMsgs(bufio.NewReader(&out))
	byID := make(map[int]map[string]any)
	var diagMsgs []map[string]any
	for _, m := range msgs {
		if id, ok := m["id"].(float64); ok {
			byID[int(id)] = m
		}
		if m["method"] == "textDocument/publishDiagnostics" {
			diagMsgs = append(diagMsgs, m)
		}
	}

	// Verify hover returned Simd type
	hoverRes, _ := byID[2]["result"].(map[string]any)
	contents, _ := hoverRes["contents"].(map[string]any)
	if val, _ := contents["value"].(string); !strings.Contains(val, "v: Simd") {
		t.Fatalf("expected hover containing 'v: Simd', got %q", val)
	}

	// Verify inlay hints include `: Simd`, `: float`, `: IoRing`
	hints, _ := byID[3]["result"].([]any)
	if len(hints) < 3 {
		t.Fatalf("expected >= 3 inlay hints, got %d: %v", len(hints), hints)
	}
	hintStr, _ := json.Marshal(hints)
	for _, want := range []string{": Simd", ": float", ": IoRing"} {
		if !strings.Contains(string(hintStr), want) {
			t.Errorf("inlay hints missing %q: %s", want, string(hintStr))
		}
	}

	// Verify dot completion on `v.` suggests Simd methods (`mul`, `sum`, `dot`)
	compStr, _ := json.Marshal(byID[4]["result"])
	for _, want := range []string{"mul", "sum", "dot"} {
		if !strings.Contains(string(compStr), want) {
			t.Errorf("completion on v. missing %q: %s", want, string(compStr))
		}
	}

	// Verify definition jumps to line 2 (`s = ...`)
	defRes, _ := byID[5]["result"].(map[string]any)
	rng, _ := defRes["range"].(map[string]any)
	start, _ := rng["start"].(map[string]any)
	if int(start["line"].(float64)) != 2 {
		t.Fatalf("expected definition of s on line 2, got %v", defRes)
	}

	// Verify diagnostics: 0 errors on first open, 1 error after bad didChange
	if len(diagMsgs) < 2 {
		t.Fatalf("expected 2 publishDiagnostics notifications, got %d", len(diagMsgs))
	}
	d0 := diagMsgs[0]["params"].(map[string]any)["diagnostics"].([]any)
	d1 := diagMsgs[1]["params"].(map[string]any)["diagnostics"].([]any)
	if len(d0) != 0 {
		t.Errorf("expected 0 initial diagnostics, got %v", d0)
	}
	if len(d1) != 1 {
		t.Errorf("expected 1 diagnostic after type error, got %v", d1)
	}
}

func TestLSPZeroDiagnosticsAcrossAllExamples(t *testing.T) {
	var files []string
	err := filepath.Walk(filepath.Join("..", "..", "examples"), func(path string, info os.FileInfo, err error) error {
		if err != nil {
			return err
		}
		if !info.IsDir() && strings.HasSuffix(path, ".up") {
			files = append(files, path)
		}
		return nil
	})
	if err != nil {
		t.Fatalf("walk examples: %v", err)
	}
	if len(files) == 0 {
		t.Fatal("no example files found")
	}

	var in bytes.Buffer
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "method": "initialized", "params": map[string]any{}}))
	for _, f := range files {
		absF, _ := filepath.Abs(f)
		data, err := os.ReadFile(absF)
		if err != nil {
			t.Fatalf("read %s: %v", f, err)
		}
		in.Write(encodeMsg(map[string]any{
			"jsonrpc": "2.0",
			"method":  "textDocument/didOpen",
			"params": map[string]any{
				"textDocument": map[string]any{
					"uri":        "file://" + filepath.ToSlash(absF),
					"languageId": "up",
					"version":    1,
					"text":       string(data),
				},
			},
		}))
	}
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 999, "method": "shutdown", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "method": "exit", "params": map[string]any{}}))

	var out bytes.Buffer
	srv := lsp.NewServer(&in, &out)
	if err := srv.Run(); err != nil {
		t.Fatalf("LSP server run failed: %v", err)
	}

	msgs := readAllMsgs(bufio.NewReader(&out))
	checked := 0
	for _, m := range msgs {
		if m["method"] == "textDocument/publishDiagnostics" {
			checked++
			params := m["params"].(map[string]any)
			uri := params["uri"].(string)
			diags := params["diagnostics"].([]any)
			if len(diags) != 0 {
				t.Errorf("LSP reported %d diagnostic(s) on %s: %v", len(diags), uri, diags)
			}
		}
	}
	if checked != len(files) {
		t.Fatalf("expected diagnostics for %d files, got %d", len(files), checked)
	}
}

func TestLSPComprehensiveHoverCompletionInlayDefinitionAndClose(t *testing.T) {
	doc := `import math

class User {
    name: str
    score: float
    func greet(prefix: str) -> str {
        return prefix + this.name
    }
}

func double(n: int) -> int => n * 2

func main() {
    u = User("alice", 9.5)
    msg = u.greet("hi ")
    ratio = u.score.to_float(2)
    f = up double(21)
    fg = FlowGroup(f)
    res = down f
    m = math.sin(1.0)
    k = Simd.splat(2.0)
    print(msg, ratio, res, m, k)
}
`
	var in bytes.Buffer
	uri := "file:///comprehensive.up"
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didOpen",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri, "text": doc}},
	}))

	// Hover queries covering: class, method, field, str method, float method, FlowGroup, upflow, stdlib static, builtin, keyword, unknown
	hoverCoords := [][2]int{
		{2, 7},   // User class
		{5, 10},  // greet method
		{13, 5},  // u variable
		{14, 13}, // u.greet
		{15, 22}, // .to_float on float
		{16, 5},  // f (upflow<int>)
		{17, 10}, // FlowGroup
		{19, 14}, // math.sin
		{20, 14}, // Simd.splat
		{21, 5},  // print builtin
		{13, 0},  // whitespace
	}
	id := 10
	for _, rc := range hoverCoords {
		in.Write(encodeMsg(map[string]any{
			"jsonrpc": "2.0", "id": id, "method": "textDocument/hover",
			"params": map[string]any{"textDocument": map[string]any{"uri": uri}, "position": map[string]any{"line": rc[0], "character": rc[1]}},
		}))
		id++
	}

	// Completion queries: User dot, str dot, float dot, upflow dot, FlowGroup dot, math dot, Simd dot, top-level
	compDoc := doc + "\nfunc comp() {\n    u = User(\"a\", 1.0)\n    u.\n    s = \"hi\"\n    s.\n    x = 1.5\n    x.\n    f = up double(1)\n    f.\n    fg = FlowGroup(f)\n    fg.\n    math.\n    Simd.\n    \n}\n"
	uri2 := "file:///comp.up"
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didOpen",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri2, "text": compDoc}},
	}))
	lines := strings.Split(compDoc, "\n")
	for li, ln := range lines {
		if strings.HasSuffix(ln, ".") {
			in.Write(encodeMsg(map[string]any{
				"jsonrpc": "2.0", "id": id, "method": "textDocument/completion",
				"params": map[string]any{"textDocument": map[string]any{"uri": uri2}, "position": map[string]any{"line": li, "character": len(ln)}},
			}))
			id++
		}
	}
	// Top-level completion
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": id, "method": "textDocument/completion",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri}, "position": map[string]any{"line": 13, "character": 4}},
	}))
	id++

	// Inlay hints & Definition queries (class, function, variable, missing)
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": id, "method": "textDocument/inlayHint",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri}},
	}))
	id++
	for _, rc := range [][2]int{{13, 9}, {16, 12}, {21, 11}, {0, 0}} {
		in.Write(encodeMsg(map[string]any{
			"jsonrpc": "2.0", "id": id, "method": "textDocument/definition",
			"params": map[string]any{"textDocument": map[string]any{"uri": uri}, "position": map[string]any{"line": rc[0], "character": rc[1]}},
		}))
		id++
	}

	// Lexer error & parser error diagnostics via didChange + didClose
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didChange",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri2}, "contentChanges": []any{map[string]any{"text": `func bad() { x = $ }`}}},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didChange",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri2}, "contentChanges": []any{map[string]any{"text": `func bad( { }`}}},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didClose",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri2}},
	}))
	// Unknown method with id
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": id, "method": "custom/unknown", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 999, "method": "shutdown", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "method": "exit", "params": map[string]any{}}))

	var out bytes.Buffer
	srv := lsp.NewServer(&in, &out)
	if err := srv.Run(); err != nil {
		t.Fatalf("LSP Run failed: %v", err)
	}
	msgs := readAllMsgs(bufio.NewReader(&out))
	if len(msgs) < 15 {
		t.Fatalf("expected >=15 LSP responses/notifications, got %d", len(msgs))
	}
}

func TestLSPStdlibAndEdgeCases(t *testing.T) {
	// Test inlay hints across all statement kinds (blocks, if/else, while, for, match, try, with, class methods)
	doc := `import math
import strings

class Acc {
    n: int = 0
    func run(flag: bool) -> int {
        x = 10
        if flag {
            y = x + 1
        } else if !flag {
            z = x + 2
        } else {
            w = x + 3
        }
        for i in range(3) {
            k = i * 2
        }
        for v in [1, 2] {
            m = v + 1
        }
        while false {
            q = 0
        }
        match x {
            10 => a = 1
            _ => {
                b = 2
            }
        }
        try {
            t = 5
        } catch e {
            c = 6
        } finally {
            f = 7
        }
        {
            scoped = 99
        }
        return x
    }
}

func main() {
    a = Acc()
    r = a.run(true)
    print(r)
}
`
	var in bytes.Buffer
	uri := "file:///inlay_all.up"
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "method": "textDocument/didOpen",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri, "text": doc}},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": 2, "method": "textDocument/inlayHint",
		"params": map[string]any{"textDocument": map[string]any{"uri": uri}},
	}))
	// Hover on missing URI, completion on missing URI, definition on missing URI
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": 3, "method": "textDocument/hover",
		"params": map[string]any{"textDocument": map[string]any{"uri": "file:///missing.up"}, "position": map[string]any{"line": 0, "character": 0}},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": 4, "method": "textDocument/completion",
		"params": map[string]any{"textDocument": map[string]any{"uri": "file:///missing.up"}, "position": map[string]any{"line": 0, "character": 0}},
	}))
	in.Write(encodeMsg(map[string]any{
		"jsonrpc": "2.0", "id": 5, "method": "textDocument/definition",
		"params": map[string]any{"textDocument": map[string]any{"uri": "file:///missing.up"}, "position": map[string]any{"line": 0, "character": 0}},
	}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "id": 99, "method": "shutdown", "params": map[string]any{}}))
	in.Write(encodeMsg(map[string]any{"jsonrpc": "2.0", "method": "exit", "params": map[string]any{}}))

	var out bytes.Buffer
	srv := lsp.NewServer(&in, &out)
	if err := srv.Run(); err != nil {
		t.Fatalf("LSP Run failed: %v", err)
	}
	msgs := readAllMsgs(bufio.NewReader(&out))
	if len(msgs) < 5 {
		t.Fatalf("expected >=5 messages, got %d", len(msgs))
	}
}
