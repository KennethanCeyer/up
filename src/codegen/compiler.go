package codegen

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

type BuildOptions struct {
	OptLevel        string // "0", "2", "3" (default "2")
	Target          string // optional cross-compile target triple (e.g. "aarch64-linux-gnu")
	OutputPath      string
	Coverage        bool   // emit lightweight LLVM line-coverage counters
	CoverageFile    string // source path label for coverage report
	CoverageMaxLine int    // if > 0, ignore synthesized lines past this line number
}

// CompileLLVM lowers a single pure LLVM 18 IR module directly into a native executable binary.
// No C source files are involved; the runtime is emitted directly in LLVM 18 IR.
// The LLVM toolchain driver can be configured explicitly via UP_LLVM_DRIVER (default: "zig cc").
func CompileLLVM(llvmIR string, opts BuildOptions) error {
	if opts.OptLevel == "" {
		opts.OptLevel = "2"
	}
	if opts.OutputPath == "" {
		return fmt.Errorf("output path is required")
	}

	driverCmd := os.Getenv("UP_LLVM_DRIVER")
	if driverCmd == "" {
		driverCmd = "zig cc"
	}
	parts := strings.Fields(driverCmd)
	binPath, err := exec.LookPath(parts[0])
	if err != nil {
		return fmt.Errorf("LLVM driver %q not found in PATH (set UP_LLVM_DRIVER to your LLVM 18 driver): %w", parts[0], err)
	}

	tmpDir, err := os.MkdirTemp("", "up-llvm-*")
	if err != nil {
		return fmt.Errorf("failed to create build temp dir: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	irPath := filepath.Join(tmpDir, "module.ll")
	if err := os.WriteFile(irPath, []byte(llvmIR), 0644); err != nil {
		return fmt.Errorf("failed to write LLVM IR: %w", err)
	}

	args := append([]string{}, parts[1:]...)
	args = append(args,
		"-O"+opts.OptLevel,
		"-Wno-override-module",
		"-Wno-unused-command-line-argument",
		"-Wno-pass-failed",
	)
	if opts.OptLevel != "0" {
		args = append(args, "-Xclang", "-O"+opts.OptLevel, "-fvectorize", "-fslp-vectorize")
	}
	if opts.Target != "" {
		args = append(args, "-target", opts.Target)
	}
	args = append(args, irPath, "-lpthread", "-lm", "-ldl", "-o", opts.OutputPath)

	cmd := exec.Command(binPath, args...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("LLVM compilation failed: %w\n%s", err, stderr.String())
	}
	return nil
}
