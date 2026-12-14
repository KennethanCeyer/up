package codegen

import (
	"regexp"
	"strings"
	"sync"
)

// upTBAAMetadata defines non-aliasing Type-Based Alias Analysis metadata nodes:
//   !14 = up runtime slot table (@up_g_slots, @up_g_slot_count, %UpSlot fields)
//   !15 = up list header (%UpList metadata: data, len, cap, elem_size)
//   !16 = user heap fields and list element buffers
// Because user struct fields and list buffers never alias runtime tables or list headers,
// LLVM -O2/-O3 safely hoists redundant deref/header loads out of inner loops.
const upTBAAMetadata = `
!10 = !{!"up TBAA root"}
!11 = !{!"up.rt.slot", !10, i64 0}
!12 = !{!"up.rt.list", !10, i64 0}
!13 = !{!"up.user.data", !10, i64 0}
!14 = !{!11, !11, i64 0}
!15 = !{!12, !12, i64 0}
!16 = !{!13, !13, i64 0}
!17 = !{!"up.rt.uniq", !10, i64 0}
!18 = !{!17, !17, i64 0}
!19 = !{!"up.list.elem", !10, i64 0}
!20 = !{!19, !19, i64 0}
`

type rtFuncBlock struct {
	name string
	body string
	refs []string
}

type parsedRuntimeIR struct {
	preamble string
	preRefs  []string
	funcs    []rtFuncBlock
	byName   map[string]int
}

var (
	rtSymRe        = regexp.MustCompile(`@[A-Za-z0-9_.]+`)
	rtDefRe        = regexp.MustCompile(`^define\s+[^@]+(@[A-Za-z0-9_.]+)\(`)
	rtBaseOnce     sync.Once
	rtBaseParsed   *parsedRuntimeIR
	rtSideOnce     sync.Once
	rtSideParsed   *parsedRuntimeIR
)

func parseRuntimeIRBlob(ir string) *parsedRuntimeIR {
	p := &parsedRuntimeIR{
		byName: make(map[string]int),
	}
	var pre strings.Builder
	lines := strings.Split(ir, "\n")
	i := 0
	for i < len(lines) {
		ln := lines[i]
		if strings.HasPrefix(ln, "define ") {
			m := rtDefRe.FindStringSubmatch(ln)
			if len(m) == 2 {
				name := m[1]
				var fb strings.Builder
				fb.WriteString(ln)
				fb.WriteByte('\n')
				// Handle single-line or multi-line define ending with '}' on column 0
				if !strings.HasSuffix(strings.TrimSpace(ln), "}") {
					i++
					for i < len(lines) {
						fb.WriteString(lines[i])
						fb.WriteByte('\n')
						if lines[i] == "}" {
							break
						}
						i++
					}
				}
				body := fb.String()
				rawRefs := rtSymRe.FindAllString(body, -1)
				seen := make(map[string]bool, len(rawRefs))
				var refs []string
				for _, r := range rawRefs {
					if r != name && !seen[r] {
						seen[r] = true
						refs = append(refs, r)
					}
				}
				p.byName[name] = len(p.funcs)
				p.funcs = append(p.funcs, rtFuncBlock{name: name, body: body, refs: refs})
				i++
				continue
			}
		}
		pre.WriteString(ln)
		pre.WriteByte('\n')
		i++
	}
	p.preamble = pre.String()
	p.preRefs = rtSymRe.FindAllString(p.preamble, -1)
	return p
}

func getBaseRuntimeParsed() *parsedRuntimeIR {
	rtBaseOnce.Do(func() {
		var all strings.Builder
		all.WriteString(runtimeLLVMIR)
		all.WriteString(systemsLLVMIR)
		all.WriteString(accelLLVMIR)
		all.WriteString(stdlibLLVMIR)
		all.WriteString(gmapLLVMIR)
		all.WriteString(jsonRegexLLVMIR)
		all.WriteString(corelibLLVMIR)
		all.WriteString(iotimeLLVMIR)
		all.WriteString(bytesBitsCryptoLLVMIR)
		all.WriteString(schedPoolWatchLLVMIR)
		all.WriteString(shmRandomIoLLVMIR)
		all.WriteString(termLLVMIR)
		rtBaseParsed = parseRuntimeIRBlob(all.String())
	})
	return rtBaseParsed
}

func getSideRuntimeParsed() *parsedRuntimeIR {
	rtSideOnce.Do(func() {
		rtSideParsed = parseRuntimeIRBlob(sideLLVMIR)
	})
	return rtSideParsed
}

// PruneRuntimeIR emits only the runtime preamble plus the transitively reachable
// `define internal` runtime functions referenced by userIR, cutting ~85-90% of
// unused runtime LLVM IR before invoking Clang.
func PruneRuntimeIR(userIR string, hasSides bool) string {
	base := getBaseRuntimeParsed()
	var side *parsedRuntimeIR
	if hasSides {
		side = getSideRuntimeParsed()
	}

	neededBase := make([]bool, len(base.funcs))
	var neededSide []bool
	if side != nil {
		neededSide = make([]bool, len(side.funcs))
	}

	queue := rtSymRe.FindAllString(userIR, -1)
	queue = append(queue, base.preRefs...)
	if side != nil {
		queue = append(queue, side.preRefs...)
	}

	for head := 0; head < len(queue); head++ {
		sym := queue[head]
		if idx, ok := base.byName[sym]; ok && !neededBase[idx] {
			neededBase[idx] = true
			queue = append(queue, base.funcs[idx].refs...)
		}
		if side != nil {
			if idx, ok := side.byName[sym]; ok && !neededSide[idx] {
				neededSide[idx] = true
				queue = append(queue, side.funcs[idx].refs...)
			}
		}
	}

	var out strings.Builder
	out.WriteString(base.preamble)
	if side != nil {
		out.WriteString(side.preamble)
	}
	for i, fn := range base.funcs {
		if neededBase[i] {
			out.WriteString(fn.body)
		}
	}
	if side != nil {
		for i, fn := range side.funcs {
			if neededSide[i] {
				out.WriteString(fn.body)
			}
		}
	}
	return out.String()
}

func isPositiveConstInt(s string) bool {
	if len(s) == 0 {
		return false
	}
	nonZero := false
	for i := 0; i < len(s); i++ {
		c := s[i]
		if c < '0' || c > '9' {
			return false
		}
		if c != '0' {
			nonZero = true
		}
	}
	return nonZero
}
