package compiler

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/diag"
	"github.com/KennethanCeyer/up/src/lexer"
	"github.com/KennethanCeyer/up/src/optimizer"
	"github.com/KennethanCeyer/up/src/parser"
	"github.com/KennethanCeyer/up/src/types"
)

type CompileResult struct {
	Program *ast.Program
	Check   *types.CheckResult
	Opt     *optimizer.OptInfo
	LLVMIR  string
}

type RunResult struct {
	Stdout   string
	Stderr   string
	ExitCode int
}

// CheckSource runs lexical analysis, parsing, import resolution, and static type checking.
func CheckSource(src string) (*ast.Program, *types.CheckResult, error) {
	return CheckSourceWithFile(src, "", "")
}

// CheckSourceWithDir resolves local imports relative to baseDir before static type checking.
func CheckSourceWithDir(src, baseDir string) (*ast.Program, *types.CheckResult, error) {
	return CheckSourceWithFile(src, "", baseDir)
}

// CheckSourceWithFile runs full static analysis and renders structured diagnostics with source excerpts.
func CheckSourceWithFile(src, filePath, baseDir string) (*ast.Program, *types.CheckResult, error) {
	sources := map[string]string{filePath: src}
	if filePath != "" {
		sources[""] = src
	}
	tokens, err := lexer.TokenizeFile(src, filePath)
	if err != nil {
		if se, ok := err.(*diag.SingleError); ok {
			return nil, nil, &diag.ErrorList{Items: []diag.Diagnostic{se.Diag}, Sources: sources}
		}
		return nil, nil, fmt.Errorf("lexer error: %w", err)
	}
	prog, parseDiags := parser.ParseWithDiags(tokens)
	if len(parseDiags) > 0 {
		return prog, nil, &diag.ErrorList{Items: parseDiags, Sources: sources}
	}
	if err := ResolveImportsWithSources(prog, baseDir, sources); err != nil {
		if el, ok := err.(*diag.ErrorList); ok {
			for k, v := range sources {
				if el.Sources == nil {
					el.Sources = make(map[string]string)
				}
				if _, exists := el.Sources[k]; !exists {
					el.Sources[k] = v
				}
			}
			return prog, nil, el
		}
		return prog, nil, fmt.Errorf("import error:\n  %v", err)
	}
	checkRes := types.Check(prog)
	if len(checkRes.Diagnostics) > 0 {
		items := make([]diag.Diagnostic, 0, len(checkRes.Diagnostics))
		for _, d := range checkRes.Diagnostics {
			items = append(items, diag.Diagnostic{
				Code:       d.Code,
				Message:    d.Message,
				Help:       d.Help,
				Pos:        d.Pos,
				RelatedPos: d.RelatedPos,
				RelatedMsg: d.RelatedMsg,
			})
		}
		return prog, checkRes, &diag.ErrorList{Items: diag.Deduplicate(items), Sources: sources}
	}
	return prog, checkRes, nil
}

// CompileSource compiles and optimizes .up source code to pure LLVM 18 IR.
func CompileSource(src string) (*CompileResult, error) {
	return CompileSourceWithDir(src, "")
}

func CompileSourceWithDir(src, baseDir string) (*CompileResult, error) {
	return CompileSourceWithOpts(src, baseDir, codegen.BuildOptions{})
}

func CompileSourceWithOpts(src, baseDir string, opts codegen.BuildOptions) (*CompileResult, error) {
	return CompileSourceWithFileOpts(src, "", baseDir, opts)
}

func CompileSourceWithFileOpts(src, filePath, baseDir string, opts codegen.BuildOptions) (*CompileResult, error) {
	prog, checkRes, err := CheckSourceWithFile(src, filePath, baseDir)
	if err != nil {
		return &CompileResult{Program: prog, Check: checkRes}, err
	}
	optInfo := optimizer.Optimize(prog, checkRes)
	var ir string
	if opts.Coverage {
		covFile := opts.CoverageFile
		if covFile == "" {
			covFile = "<source>"
		}
		ir, err = codegen.GenerateLLVMWithCoverage(prog, checkRes, optInfo, covFile, opts.CoverageMaxLine)
	} else {
		ir, err = codegen.GenerateLLVM(prog, checkRes, optInfo)
	}
	if err != nil {
		return &CompileResult{Program: prog, Check: checkRes, Opt: optInfo}, err
	}
	return &CompileResult{
		Program: prog,
		Check:   checkRes,
		Opt:     optInfo,
		LLVMIR:  ir,
	}, nil
}

// BuildSource compiles .up source code into a single unified native binary via LLVM (peak inlining/LTO).
func BuildSource(src string, opts codegen.BuildOptions) (*CompileResult, error) {
	return BuildSourceWithDir(src, "", opts)
}

func BuildSourceWithDir(src, baseDir string, opts codegen.BuildOptions) (*CompileResult, error) {
	return BuildSourceWithFile(src, "", baseDir, opts)
}

func BuildSourceWithFile(src, filePath, baseDir string, opts codegen.BuildOptions) (*CompileResult, error) {
	res, err := CompileSourceWithFileOpts(src, filePath, baseDir, opts)
	if err != nil {
		return res, err
	}
	if _, ok := res.Check.Functions["user_main"]; !ok {
		return res, fmt.Errorf("compile error: missing entry point function 'main'")
	}
	if err := codegen.CompileLLVM(res.LLVMIR, opts); err != nil {
		return res, err
	}
	return res, nil
}

// RunSource compiles .up source via LLVM into a native binary and executes it directly.
func RunSource(src string, optLevel string) (*RunResult, error) {
	return RunSourceWithDir(src, "", optLevel)
}

func RunSourceWithDir(src, baseDir, optLevel string) (*RunResult, error) {
	return RunSourceWithStdin(src, baseDir, optLevel, "")
}

func RunSourceWithStdin(src, baseDir, optLevel, stdinStr string) (*RunResult, error) {
	tmpDir, err := os.MkdirTemp("", "up-run-*")
	if err != nil {
		return nil, err
	}
	defer os.RemoveAll(tmpDir)

	binPath := filepath.Join(tmpDir, "up_prog")
	if optLevel == "" {
		optLevel = "2"
	}
	if _, err := BuildSourceWithDir(src, baseDir, codegen.BuildOptions{
		OptLevel:   optLevel,
		OutputPath: binPath,
	}); err != nil {
		return nil, err
	}

	cmd := exec.Command(binPath)
	if stdinStr != "" {
		cmd.Stdin = strings.NewReader(stdinStr)
	}
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr
	runErr := cmd.Run()

	exitCode := 0
	if runErr != nil {
		if ee, ok := runErr.(*exec.ExitError); ok {
			exitCode = ee.ExitCode()
		} else {
			return nil, runErr
		}
	}
	return &RunResult{
		Stdout:   stdout.String(),
		Stderr:   stderr.String(),
		ExitCode: exitCode,
	}, nil
}

// RunSourceInteractive compiles and executes a .up program attached directly to os.Stdin/Stdout/Stderr.
func RunSourceInteractive(src, baseDir, optLevel string) (int, error) {
	tmpDir, err := os.MkdirTemp("", "up-run-*")
	if err != nil {
		return 1, err
	}
	defer os.RemoveAll(tmpDir)

	binPath := filepath.Join(tmpDir, "up_prog")
	if optLevel == "" {
		optLevel = "2"
	}
	if _, err := BuildSourceWithDir(src, baseDir, codegen.BuildOptions{
		OptLevel:   optLevel,
		OutputPath: binPath,
	}); err != nil {
		return 1, err
	}

	cmd := exec.Command(binPath)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	runErr := cmd.Run()
	if runErr != nil {
		if ee, ok := runErr.(*exec.ExitError); ok {
			return ee.ExitCode(), nil
		}
		return 1, runErr
	}
	return 0, nil
}
