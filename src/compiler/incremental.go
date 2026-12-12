package compiler

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/optimizer"
)

type IncrementalOptions struct {
	OptLevel   string
	Target     string
	OutputPath string
	CacheDir   string
	BaseDir    string
}

type IncrementalStats struct {
	TotalUnits  int
	CacheHits   int
	CacheMisses int
	CompileMs   int64
	LinkMs      int64
}

func resolveDriver() (string, []string, error) {
	driverCmd := os.Getenv("UP_LLVM_DRIVER")
	if driverCmd == "" {
		driverCmd = "zig cc"
	}
	parts := strings.Fields(driverCmd)
	binPath, err := exec.LookPath(parts[0])
	if err != nil {
		return "", nil, fmt.Errorf("LLVM driver %q not found in PATH: %w", parts[0], err)
	}
	return binPath, parts[1:], nil
}

// BuildIncremental performs content-addressed partial compilation:
// unchanged runtime and unchanged functions/classes reuse cached .o files directly,
// compiling only modified units in parallel and linking them into the native binary.
func BuildIncremental(src string, opts IncrementalOptions) (*CompileResult, *IncrementalStats, error) {
	if opts.OptLevel == "" {
		opts.OptLevel = "2"
	}
	if opts.OutputPath == "" {
		return nil, nil, fmt.Errorf("output path is required")
	}
	if opts.CacheDir == "" {
		opts.CacheDir = filepath.Join(os.TempDir(), "up-inc-cache")
	}
	if err := os.MkdirAll(opts.CacheDir, 0755); err != nil {
		return nil, nil, err
	}

	prog, checkRes, err := CheckSourceWithDir(src, opts.BaseDir)
	if err != nil {
		return &CompileResult{Program: prog, Check: checkRes}, nil, err
	}
	if _, ok := checkRes.Functions["user_main"]; !ok {
		return &CompileResult{Program: prog, Check: checkRes}, nil, fmt.Errorf("compile error: missing entry point function 'main'")
	}

	optInfo := optimizer.Optimize(prog, checkRes)
	split, err := codegen.GenerateSplitUnits(prog, checkRes, optInfo)
	if err != nil {
		return nil, nil, err
	}

	binPath, baseArgs, err := resolveDriver()
	if err != nil {
		return nil, nil, err
	}

	allUnits := make([]codegen.CompilationUnit, 0, 1+len(split.Units))
	allUnits = append(allUnits, split.RuntimeUnit)
	allUnits = append(allUnits, split.Units...)

	targetKey := opts.Target
	if targetKey == "" {
		targetKey = "host"
	}

	objPaths := make([]string, len(allUnits))
	stats := &IncrementalStats{TotalUnits: len(allUnits)}

	compileStart := time.Now()
	var wg sync.WaitGroup
	var mu sync.Mutex
	var firstErr error

	for i, unit := range allUnits {
		cacheName := fmt.Sprintf("%s_%s_O%s_%s.o", unit.Name, unit.Hash, opts.OptLevel, targetKey)
		objPath := filepath.Join(opts.CacheDir, cacheName)
		objPaths[i] = objPath

		if st, err := os.Stat(objPath); err == nil && st.Size() > 0 {
			stats.CacheHits++
			continue
		}
		stats.CacheMisses++

		wg.Add(1)
		go func(u codegen.CompilationUnit, outObj string) {
			defer wg.Done()
			irPath := outObj + ".ll"
			if err := os.WriteFile(irPath, []byte(u.IR), 0644); err != nil {
				mu.Lock()
				if firstErr == nil {
					firstErr = err
				}
				mu.Unlock()
				return
			}
			defer os.Remove(irPath)

			args := append([]string{}, baseArgs...)
			args = append(args,
				"-c",
				"-O"+opts.OptLevel,
				"-Wno-override-module",
				"-Wno-unused-command-line-argument",
				"-Wno-pass-failed",
			)
			if opts.OptLevel != "0" {
				args = append(args, "-Xclang", "-O"+opts.OptLevel)
			}
			if opts.Target != "" {
				args = append(args, "-target", opts.Target)
			}
			args = append(args, irPath, "-o", outObj)

			cmd := exec.Command(binPath, args...)
			var stderr bytes.Buffer
			cmd.Stderr = &stderr
			if err := cmd.Run(); err != nil {
				mu.Lock()
				if firstErr == nil {
					firstErr = fmt.Errorf("compiling unit %s failed: %w\n%s", u.Name, err, stderr.String())
				}
				mu.Unlock()
			}
		}(unit, objPath)
	}
	wg.Wait()
	stats.CompileMs = time.Since(compileStart).Milliseconds()
	if firstErr != nil {
		return nil, stats, firstErr
	}

	linkStart := time.Now()
	linkArgs := append([]string{}, baseArgs...)
	linkArgs = append(linkArgs, "-Wno-unused-command-line-argument")
	if opts.Target != "" {
		linkArgs = append(linkArgs, "-target", opts.Target)
	}
	linkArgs = append(linkArgs, objPaths...)
	linkArgs = append(linkArgs, "-lpthread", "-lm", "-ldl", "-o", opts.OutputPath)

	cmd := exec.Command(binPath, linkArgs...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Run(); err != nil {
		return nil, stats, fmt.Errorf("linking incremental units failed: %w\n%s", err, stderr.String())
	}
	stats.LinkMs = time.Since(linkStart).Milliseconds()

	return &CompileResult{
		Program: prog,
		Check:   checkRes,
		Opt:     optInfo,
	}, stats, nil
}
