package diag

import (
	"fmt"
	"strings"
	"unicode/utf8"

	"github.com/KennethanCeyer/up/src/token"
)

// Diagnostic represents a structured compiler or LSP diagnostic with exact source spans.
type Diagnostic struct {
	Code       string
	Message    string
	Help       string
	Pos        token.Pos
	RelatedPos token.Pos
	RelatedMsg string
}

// ErrorList wraps one or more Diagnostics and implements the Go error interface.
type ErrorList struct {
	Items   []Diagnostic
	Sources map[string]string
}

func (e *ErrorList) Error() string {
	if e == nil || len(e.Items) == 0 {
		return ""
	}
	var sb strings.Builder
	for i, d := range e.Items {
		if i > 0 {
			sb.WriteString("\n\n")
		}
		sb.WriteString(RenderCLI(d, e.Sources))
	}
	return sb.String()
}

// SingleError wraps a single Diagnostic as an error.
type SingleError struct {
	Diag Diagnostic
}

func (e *SingleError) Error() string {
	if e.Diag.Pos.Line > 0 {
		return fmt.Sprintf("%s: %s", e.Diag.Pos, e.Diag.Message)
	}
	return e.Diag.Message
}

// ComputeLineCol converts a 0-based byte offset in src into:
// - line1: 1-based line number
// - col1: 1-based Unicode code point column
// - utf16Col0: 0-based UTF-16 code unit column (for LSP)
func ComputeLineCol(src string, byteOff int) (line1, col1, utf16Col0 int) {
	if byteOff < 0 {
		byteOff = 0
	}
	if byteOff > len(src) {
		byteOff = len(src)
	}
	line1 = 1
	col1 = 1
	utf16Col0 = 0
	i := 0
	for i < byteOff {
		if src[i] == '\n' {
			line1++
			col1 = 1
			utf16Col0 = 0
			i++
			continue
		}
		if src[i] == '\r' {
			i++
			continue
		}
		r, sz := utf8.DecodeRuneInString(src[i:])
		if sz <= 0 {
			sz = 1
		}
		if i+sz > byteOff {
			break
		}
		col1++
		if r > 0xFFFF {
			utf16Col0 += 2
		} else {
			utf16Col0++
		}
		i += sz
	}
	return line1, col1, utf16Col0
}

// LSPRange returns 0-based UTF-16 (startLine, startChar, endLine, endChar) for pos in src.
func LSPRange(src string, pos token.Pos) (sLine, sChar, eLine, eChar int) {
	if src != "" && (pos.Offset > 0 || pos.EndOffset > 0 || pos.Line <= 1) {
		startOff := pos.Offset
		if startOff < 0 {
			startOff = 0
		}
		if startOff > len(src) {
			startOff = len(src)
		}
		endOff := pos.EndOffset
		if endOff <= startOff {
			endOff = inferTokenEnd(src, startOff)
		}
		if endOff > len(src) {
			endOff = len(src)
		}
		l1, _, c0 := ComputeLineCol(src, startOff)
		l2, _, e0 := ComputeLineCol(src, endOff)
		if l1 == l2 && e0 <= c0 {
			e0 = c0 + 1
		}
		return l1 - 1, c0, l2 - 1, e0
	}
	l0 := pos.Line - 1
	if l0 < 0 {
		l0 = 0
	}
	c0 := pos.Col - 1
	if c0 < 0 {
		c0 = 0
	}
	return l0, c0, l0, c0 + 1
}

func inferTokenEnd(src string, start int) int {
	if start >= len(src) {
		return start
	}
	b := src[start]
	if (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z') || b == '_' || (b >= '0' && b <= '9') {
		j := start + 1
		for j < len(src) {
			c := src[j]
			if (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' {
				j++
			} else {
				break
			}
		}
		return j
	}
	_, sz := utf8.DecodeRuneInString(src[start:])
	if sz <= 0 {
		sz = 1
	}
	return start + sz
}

func lineSlice(src string, targetLine1 int) (string, int) {
	if targetLine1 < 1 {
		return "", 0
	}
	cur := 1
	start := 0
	for i := 0; i < len(src); i++ {
		if cur == targetLine1 {
			start = i
			end := i
			for end < len(src) && src[end] != '\n' {
				end++
			}
			line := src[start:end]
			line = strings.TrimSuffix(line, "\r")
			return line, start
		}
		if src[i] == '\n' {
			cur++
		}
	}
	if cur == targetLine1 {
		return strings.TrimSuffix(src[start:], "\r"), start
	}
	return "", 0
}

// RenderCLI formats a Diagnostic with code, file:line:col, source excerpt, ^~~~ caret underline, and help.
func RenderCLI(d Diagnostic, sources map[string]string) string {
	var sb strings.Builder
	code := d.Code
	if code == "" {
		code = "E_COMPILER"
	}
	fmt.Fprintf(&sb, "error[%s]: %s\n", code, d.Message)

	src := ""
	if sources != nil {
		if s, ok := sources[d.Pos.File]; ok {
			src = s
		} else if s, ok := sources[""]; ok {
			src = s
		}
	}

	line := d.Pos.Line
	col := d.Pos.Col
	if src != "" && (d.Pos.Offset > 0 || d.Pos.EndOffset > 0) {
		l1, c1, _ := ComputeLineCol(src, d.Pos.Offset)
		if l1 > 0 {
			line = l1
			col = c1
		}
	}
	if line < 1 {
		line = 1
	}
	if col < 1 {
		col = 1
	}

	fileLabel := d.Pos.File
	if fileLabel == "" {
		fileLabel = "<source>"
	}
	fmt.Fprintf(&sb, "  --> %s:%d:%d", fileLabel, line, col)

	if src != "" {
		srcLine, lineStartOff := lineSlice(src, line)
		if srcLine != "" || line <= strings.Count(src, "\n")+1 {
			gutter := fmt.Sprintf("%d", line)
			pad := strings.Repeat(" ", len(gutter))
			fmt.Fprintf(&sb, "\n %s |", pad)
			fmt.Fprintf(&sb, "\n %s | %s", gutter, srcLine)

			// Compute caret start (visual chars before col) and underline length
			caretLead := buildCaretLead(srcLine, col-1)
			spanLen := 1
			if d.Pos.EndOffset > d.Pos.Offset {
				lineEndOff := lineStartOff + len(srcLine)
				endOff := d.Pos.EndOffset
				if endOff > lineEndOff {
					endOff = lineEndOff
				}
				if endOff > d.Pos.Offset && d.Pos.Offset >= lineStartOff {
					spanLen = utf8.RuneCountInString(src[d.Pos.Offset:endOff])
				}
			} else if d.Pos.Offset >= lineStartOff {
				inferred := inferTokenEnd(src, d.Pos.Offset)
				lineEndOff := lineStartOff + len(srcLine)
				if inferred > lineEndOff {
					inferred = lineEndOff
				}
				if inferred > d.Pos.Offset {
					spanLen = utf8.RuneCountInString(src[d.Pos.Offset:inferred])
				}
			}
			if spanLen < 1 {
				spanLen = 1
			}
			underline := "^"
			if spanLen > 1 {
				underline += strings.Repeat("~", spanLen-1)
			}
			fmt.Fprintf(&sb, "\n %s | %s%s", pad, caretLead, underline)
		}
	}

	if d.RelatedPos.Line > 0 && d.RelatedMsg != "" {
		rf := d.RelatedPos.File
		if rf == "" {
			rf = fileLabel
		}
		fmt.Fprintf(&sb, "\nnote: %s (%s:%d:%d)", d.RelatedMsg, rf, d.RelatedPos.Line, maxInt(1, d.RelatedPos.Col))
	}
	if d.Help != "" {
		fmt.Fprintf(&sb, "\nhelp: %s", d.Help)
	}
	return sb.String()
}

func isWideRune(r rune) bool {
	return (r >= 0x1100 && r <= 0x115F) ||
		(r >= 0x2E80 && r <= 0xA4CF) ||
		(r >= 0xAC00 && r <= 0xD7A3) ||
		(r >= 0xF900 && r <= 0xFAFF) ||
		(r >= 0xFE10 && r <= 0xFE6F) ||
		(r >= 0xFF00 && r <= 0xFF60) ||
		(r >= 0xFFE0 && r <= 0xFFE6) ||
		r >= 0x1F300
}

func buildCaretLead(srcLine string, charIdx int) string {
	var sb strings.Builder
	idx := 0
	for _, r := range srcLine {
		if idx >= charIdx {
			break
		}
		if r == '\t' {
			sb.WriteByte('\t')
		} else if isWideRune(r) {
			sb.WriteString("  ")
		} else {
			sb.WriteByte(' ')
		}
		idx++
	}
	for idx < charIdx {
		sb.WriteByte(' ')
		idx++
	}
	return sb.String()
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

// EditDistance computes Levenshtein distance between a and b.
func EditDistance(a, b string) int {
	ra := []rune(a)
	rb := []rune(b)
	la, lb := len(ra), len(rb)
	if la == 0 {
		return lb
	}
	if lb == 0 {
		return la
	}
	prev := make([]int, lb+1)
	cur := make([]int, lb+1)
	for j := 0; j <= lb; j++ {
		prev[j] = j
	}
	for i := 1; i <= la; i++ {
		cur[0] = i
		for j := 1; j <= lb; j++ {
			cost := 1
			if ra[i-1] == rb[j-1] {
				cost = 0
			}
			del := prev[j] + 1
			ins := cur[j-1] + 1
			sub := prev[j-1] + cost
			m := del
			if ins < m {
				m = ins
			}
			if sub < m {
				m = sub
			}
			cur[j] = m
		}
		prev, cur = cur, prev
	}
	return prev[lb]
}

// SuggestName returns the closest candidate within edit distance <= 2 (or 1 for very short names).
func SuggestName(target string, candidates []string) string {
	if len(target) == 0 {
		return ""
	}
	maxDist := 2
	if len(target) <= 3 {
		maxDist = 1
	}
	best := ""
	bestDist := maxDist + 1
	for _, c := range candidates {
		if c == target || strings.HasPrefix(c, "__") {
			continue
		}
		d := EditDistance(target, c)
		if d < bestDist || (d == bestDist && c < best) {
			bestDist = d
			best = c
		}
	}
	if bestDist <= maxDist {
		return best
	}
	return ""
}

// Deduplicate removes duplicate diagnostics at the same location/message and caps cascading noise.
func Deduplicate(items []Diagnostic) []Diagnostic {
	seen := make(map[string]bool, len(items))
	out := make([]Diagnostic, 0, len(items))
	for _, d := range items {
		key := fmt.Sprintf("%s:%d:%d:%s:%s", d.Pos.File, d.Pos.Line, d.Pos.Col, d.Code, d.Message)
		if seen[key] {
			continue
		}
		seen[key] = true
		out = append(out, d)
	}
	return out
}
