package compiler

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/parser"
)

type TestOptions struct {
	Filter     string
	Workers    int
	OptLevel   string
	NoCache    bool
	CacheDir   string
	Coverage   bool
	CovProfile string
}

type FileCoverage struct {
	File    string
	Covered int
	Total   int
	Percent float64
	Lines   map[int]int64
}

type TestCaseResult struct {
	File       string
	Name       string
	Passed     bool
	DurationMs int64
	Error      string
}

type TestSuiteResult struct {
	Cases      []TestCaseResult
	Passed     int
	Failed     int
	CacheHits  int
	TotalMs    int64
	CovFiles   []FileCoverage
	CovCovered int
	CovTotal   int
	CovPercent float64
}

func DiscoverTestFiles(targets []string) ([]string, error) {
	if len(targets) == 0 {
		targets = []string{"."}
	}
	seen := make(map[string]bool)
	var files []string
	for _, t := range targets {
		st, err := os.Stat(t)
		if err != nil {
			return nil, err
		}
		if !st.IsDir() {
			abs, _ := filepath.Abs(t)
			if !seen[abs] {
				seen[abs] = true
				files = append(files, abs)
			}
			continue
		}
		err = filepath.Walk(t, func(p string, info os.FileInfo, walkErr error) error {
			if walkErr != nil {
				return walkErr
			}
			if info.IsDir() {
				base := filepath.Base(p)
				if base == ".git" || base == "node_modules" || base == ".up-cache" {
					return filepath.SkipDir
				}
				return nil
			}
			if strings.HasSuffix(p, "_test.up") {
				abs, _ := filepath.Abs(p)
				if !seen[abs] {
					seen[abs] = true
					files = append(files, abs)
				}
			}
			return nil
		})
		if err != nil {
			return nil, err
		}
	}
	sort.Strings(files)
	return files, nil
}

// RunTestSuite compiles and runs all discovered `test "..."` blocks across CPU cores
// with content-addressed binary caching and per-test deterministic memory leak checks.
func RunTestSuite(targets []string, opts TestOptions) (*TestSuiteResult, error) {
	start := time.Now()
	files, err := DiscoverTestFiles(targets)
	if err != nil {
		return nil, err
	}
	if opts.Workers <= 0 {
		opts.Workers = runtime.NumCPU()
		if opts.Workers < 1 {
			opts.Workers = 1
		}
	}
	if opts.OptLevel == "" {
		opts.OptLevel = "0"
	}
	cacheDir := opts.CacheDir
	if cacheDir == "" {
		home, _ := os.UserHomeDir()
		cacheDir = filepath.Join(home, ".cache", "up", "test-cache")
	}
	if !opts.NoCache {
		_ = os.MkdirAll(cacheDir, 0755)
	}

	type fileJob struct {
		path string
		idx  int
	}
	type fileOut struct {
		cases    []TestCaseResult
		covHits  map[string]map[int]int64
		cacheHit bool
		err      error
	}

	jobs := make(chan fileJob, len(files))
	results := make([]fileOut, len(files))
	for i, f := range files {
		jobs <- fileJob{path: f, idx: i}
	}
	close(jobs)

	var wg sync.WaitGroup
	workers := opts.Workers
	if workers > len(files) {
		workers = len(files)
	}
	for w := 0; w < workers; w++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for job := range jobs {
				cases, covHits, hit, rerr := runSingleTestFile(job.path, opts, cacheDir)
				results[job.idx] = fileOut{cases: cases, covHits: covHits, cacheHit: hit, err: rerr}
			}
		}()
	}
	wg.Wait()

	suite := &TestSuiteResult{}
	mergedCov := make(map[string]map[int]int64)
	for i, r := range results {
		if r.err != nil {
			suite.Cases = append(suite.Cases, TestCaseResult{
				File:   files[i],
				Name:   "<build>",
				Passed: false,
				Error:  r.err.Error(),
			})
			suite.Failed++
			continue
		}
		if r.cacheHit {
			suite.CacheHits++
		}
		for _, tc := range r.cases {
			suite.Cases = append(suite.Cases, tc)
			if tc.Passed {
				suite.Passed++
			} else {
				suite.Failed++
			}
		}
		for f, lineMap := range r.covHits {
			dst := mergedCov[f]
			if dst == nil {
				dst = make(map[int]int64)
				mergedCov[f] = dst
			}
			for ln, cnt := range lineMap {
				dst[ln] += cnt
			}
		}
	}
	if opts.Coverage && len(mergedCov) > 0 {
		var fnames []string
		for f := range mergedCov {
			fnames = append(fnames, f)
		}
		sort.Strings(fnames)
		var profBuf strings.Builder
		profBuf.WriteString("mode: count\n")
		for _, f := range fnames {
			lm := mergedCov[f]
			cov, tot := 0, len(lm)
			var lns []int
			for ln := range lm {
				lns = append(lns, ln)
			}
			sort.Ints(lns)
			for _, ln := range lns {
				hits := lm[ln]
				if hits > 0 {
					cov++
				}
				fmt.Fprintf(&profBuf, "%s:%d.1,%d.1 1 %d\n", f, ln, ln, hits)
			}
			pct := 0.0
			if tot > 0 {
				pct = float64(cov) * 100.0 / float64(tot)
			}
			suite.CovFiles = append(suite.CovFiles, FileCoverage{
				File:    f,
				Covered: cov,
				Total:   tot,
				Percent: pct,
				Lines:   lm,
			})
			suite.CovCovered += cov
			suite.CovTotal += tot
		}
		if suite.CovTotal > 0 {
			suite.CovPercent = float64(suite.CovCovered) * 100.0 / float64(suite.CovTotal)
		}
		if opts.CovProfile != "" {
			_ = os.WriteFile(opts.CovProfile, []byte(profBuf.String()), 0644)
		}
	}
	suite.TotalMs = time.Since(start).Milliseconds()
	return suite, nil
}

func runSingleTestFile(filePath string, opts TestOptions, cacheDir string) ([]TestCaseResult, map[string]map[int]int64, bool, error) {
	rawBytes, err := os.ReadFile(filePath)
	if err != nil {
		return nil, nil, false, err
	}
	rawSrc := string(rawBytes)
	rawLineCount := strings.Count(rawSrc, "\n") + 1
	toks, err := lexer.Tokenize(rawSrc)
	if err != nil {
		return nil, nil, false, fmt.Errorf("lex error in %s: %w", filePath, err)
	}
	prog, errs := parser.Parse(toks)
	if len(errs) > 0 {
		return nil, nil, false, fmt.Errorf("parse error in %s:\n  %s", filePath, strings.Join(errs, "\n  "))
	}

	type testEntry struct {
		fnName   string
		testName string
	}
	var matched []testEntry
	for _, fn := range prog.Functions {
		if !fn.IsTest {
			continue
		}
		if opts.Filter != "" && !strings.Contains(strings.ToLower(fn.TestName), strings.ToLower(opts.Filter)) {
			continue
		}
		matched = append(matched, testEntry{fnName: fn.Name, testName: fn.TestName})
	}
	if len(matched) == 0 {
		return nil, nil, false, nil
	}

	// Synthesize isolated per-test harness main() with leak checks and timing
	var harness strings.Builder
	harness.WriteString(rawSrc)
	harness.WriteString("\n\nfunc main() {\n")
	harness.WriteString("    __failed = 0\n")
	for _, m := range matched {
		qName := strconv.Quote(m.testName)
		harness.WriteString("    {\n")
		harness.WriteString("        __t0 = clock_ms()\n")
		harness.WriteString("        __ok = true\n")
		harness.WriteString("        __err = \"\"\n")
		harness.WriteString("        try {\n")
		harness.WriteString("            {\n")
		harness.WriteString(fmt.Sprintf("                %s()\n", m.fnName))
		harness.WriteString("            }\n")
		harness.WriteString("            if mem_live() != 0 {\n")
		harness.WriteString("                __ok = false\n")
		harness.WriteString("                __err = \"memory leak detected: live=\" + str(mem_live())\n")
		harness.WriteString("            }\n")
		harness.WriteString("        } catch __e {\n")
		harness.WriteString("            __ok = false\n")
		harness.WriteString("            __err = __e.message()\n")
		harness.WriteString("        }\n")
		harness.WriteString("        __dt = clock_ms() - __t0\n")
		harness.WriteString("        if __ok {\n")
		harness.WriteString(fmt.Sprintf("            print(\"UP_TEST_PASS|\" + %s + \"|\" + str(__dt))\n", qName))
		harness.WriteString("        } else {\n")
		harness.WriteString("            __failed += 1\n")
		harness.WriteString(fmt.Sprintf("            print(\"UP_TEST_FAIL|\" + %s + \"|\" + str(__dt) + \"|\" + __err)\n", qName))
		harness.WriteString("        }\n")
		harness.WriteString("    }\n")
	}
	harness.WriteString("}\n")

	fullSrc := harness.String()
	covTag := "0"
	if opts.Coverage {
		covTag = "1"
	}
	h := sha256.New()
	h.Write([]byte("v3|" + opts.OptLevel + "|cov=" + covTag + "|" + fullSrc))
	baseDir := filepath.Dir(filePath)
	parentDir := filepath.Dir(baseDir)
	for _, imp := range prog.Imports {
		rel := filepath.FromSlash(imp.ModulePath)
		for _, cand := range []string{
			filepath.Join(baseDir, rel+".up"),
			filepath.Join(baseDir, rel, "mod.up"),
			filepath.Join(parentDir, rel+".up"),
			filepath.Join(parentDir, rel, "mod.up"),
		} {
			if b, err := os.ReadFile(cand); err == nil {
				h.Write([]byte("|dep:" + cand + "|"))
				h.Write(b)
				break
			}
		}
	}
	key := hex.EncodeToString(h.Sum(nil)[:12])

	var binPath string
	cacheHit := false
	if !opts.NoCache {
		binPath = filepath.Join(cacheDir, "uptest_"+key)
		if st, err := os.Stat(binPath); err == nil && st.Size() > 0 {
			cacheHit = true
		}
	} else {
		tmpDir, err := os.MkdirTemp("", "up-test-*")
		if err != nil {
			return nil, nil, false, err
		}
		defer os.RemoveAll(tmpDir)
		binPath = filepath.Join(tmpDir, "uptest")
	}

	if !cacheHit {
		tmpBin := binPath + fmt.Sprintf(".tmp.%d", time.Now().UnixNano())
		if _, err := BuildSourceWithDir(fullSrc, filepath.Dir(filePath), codegen.BuildOptions{
			OptLevel:        opts.OptLevel,
			OutputPath:      tmpBin,
			Coverage:        opts.Coverage,
			CoverageFile:    filePath,
			CoverageMaxLine: rawLineCount,
		}); err != nil {
			return nil, nil, false, err
		}
		if err := os.Rename(tmpBin, binPath); err != nil {
			binPath = tmpBin
		}
	}

	cmd := exec.Command(binPath)
	outBytes, runErr := cmd.CombinedOutput()
	outStr := string(outBytes)

	var cases []TestCaseResult
	covHits := make(map[string]map[int]int64)
	for _, line := range strings.Split(outStr, "\n") {
		line = strings.TrimSpace(line)
		if strings.HasPrefix(line, "UP_TEST_PASS|") {
			parts := strings.SplitN(line, "|", 3)
			ms, _ := strconv.ParseInt(parts[2], 10, 64)
			cases = append(cases, TestCaseResult{File: filePath, Name: parts[1], Passed: true, DurationMs: ms})
		} else if strings.HasPrefix(line, "UP_TEST_FAIL|") {
			parts := strings.SplitN(line, "|", 4)
			ms, _ := strconv.ParseInt(parts[2], 10, 64)
			errMsg := ""
			if len(parts) == 4 {
				errMsg = parts[3]
			}
			cases = append(cases, TestCaseResult{File: filePath, Name: parts[1], Passed: false, DurationMs: ms, Error: errMsg})
		} else if strings.HasPrefix(line, "UP_COV|") {
			parts := strings.SplitN(line, "|", 4)
			if len(parts) == 4 {
				ln, _ := strconv.Atoi(parts[2])
				hits, _ := strconv.ParseInt(parts[3], 10, 64)
				if covHits[parts[1]] == nil {
					covHits[parts[1]] = make(map[int]int64)
				}
				covHits[parts[1]][ln] += hits
			}
		}
	}
	if len(cases) == 0 && runErr != nil {
		return nil, nil, cacheHit, fmt.Errorf("test binary crashed: %v\n%s", runErr, outStr)
	}
	return cases, covHits, cacheHit, nil
}
