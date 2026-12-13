package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"

	"github.com/KennethanCeyer/up/src/codegen"
	"github.com/KennethanCeyer/up/src/compiler"
	"github.com/KennethanCeyer/up/src/lsp"
	"github.com/KennethanCeyer/up/src/pkgmgr"
	"github.com/KennethanCeyer/up/src/repl"
)

func printUsage() {
	fmt.Println("Usage:")
	fmt.Println("  up                                                      Start interactive native LLVM REPL")
	fmt.Println("  up repl                                                 Start interactive native LLVM REPL")
	fmt.Println("  up <file.up>                                            Compile (LLVM) and run")
	fmt.Println("  up run [-O0|-O2|-O3] <file.up>                          Compile (LLVM) and run")
	fmt.Println("  up build [-O0|-O2|-O3] [-o out] [--target t] <file.up>  Build native binary")
	fmt.Println("  up check <file.up>                                      Type-check and show inferred types")
	fmt.Println("  up test [paths...] [-f filter] [-j N] [--no-cache]      Run up test suites in parallel")
	fmt.Println("  up emit-llvm <file.up>                                  Print generated LLVM 18 IR")
	fmt.Println("  up pkg <init|add|remove|list|install>                   Package manager (alias: upkg)")
	fmt.Println("  up lsp                                                  Start Language Server Protocol (stdio)")
}

func main() {
	if filepath.Base(os.Args[0]) == "upkg" {
		if err := pkgmgr.RunCLI(os.Args[1:]); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}
	if len(os.Args) < 2 {
		if err := repl.RunInteractive(""); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}

	cmd := os.Args[1]
	args := os.Args[2:]

	if cmd != "run" && cmd != "build" && cmd != "check" && cmd != "test" && cmd != "emit-llvm" && cmd != "lsp" && cmd != "pkg" && cmd != "repl" && cmd != "-h" && cmd != "--help" {
		args = os.Args[1:]
		cmd = "run"
	}

	switch cmd {
	case "repl":
		if err := repl.RunInteractive(""); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	case "pkg":
		if err := pkgmgr.RunCLI(args); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	case "-h", "--help":
		printUsage()
		return

	case "run":
		optLevel := "2"
		var file string
		for i := 0; i < len(args); i++ {
			a := args[i]
			if strings.HasPrefix(a, "-O") && len(a) == 3 {
				optLevel = a[2:]
			} else if file == "" {
				file = a
			}
		}
		if file == "" {
			printUsage()
			os.Exit(1)
		}
		data, err := os.ReadFile(file)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		exitCode, err := compiler.RunSourceInteractive(string(data), filepath.Dir(file), optLevel)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		if exitCode != 0 {
			os.Exit(exitCode)
		}

	case "build":
		opts := codegen.BuildOptions{OptLevel: "2"}
		incremental := false
		var file string
		for i := 0; i < len(args); i++ {
			a := args[i]
			switch {
			case strings.HasPrefix(a, "-O") && len(a) == 3:
				opts.OptLevel = a[2:]
			case a == "--incremental" || a == "-i":
				incremental = true
			case a == "-o" && i+1 < len(args):
				i++
				opts.OutputPath = args[i]
			case a == "--target" && i+1 < len(args):
				i++
				opts.Target = args[i]
			case file == "":
				file = a
			}
		}
		if file == "" {
			printUsage()
			os.Exit(1)
		}
		if opts.OutputPath == "" {
			base := strings.TrimSuffix(filepath.Base(file), filepath.Ext(file))
			opts.OutputPath = base
		}
		data, err := os.ReadFile(file)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		if incremental {
			_, stats, err := compiler.BuildIncremental(string(data), compiler.IncrementalOptions{
				OptLevel:   opts.OptLevel,
				Target:     opts.Target,
				OutputPath: opts.OutputPath,
				BaseDir:    filepath.Dir(file),
			})
			if err != nil {
				fmt.Fprintln(os.Stderr, err)
				os.Exit(1)
			}
			fmt.Printf("built %s (incremental LLVM -O%s | units=%d hits=%d misses=%d compile=%dms link=%dms)\n",
				opts.OutputPath, opts.OptLevel, stats.TotalUnits, stats.CacheHits, stats.CacheMisses, stats.CompileMs, stats.LinkMs)
		} else {
			if _, err := compiler.BuildSourceWithFile(string(data), file, filepath.Dir(file), opts); err != nil {
				fmt.Fprintln(os.Stderr, err)
				os.Exit(1)
			}
			fmt.Printf("built %s (LLVM -O%s)\n", opts.OutputPath, opts.OptLevel)
		}

	case "check":
		if len(args) < 1 {
			printUsage()
			os.Exit(1)
		}
		data, err := os.ReadFile(args[0])
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		_, checkRes, err := compiler.CheckSourceWithFile(string(data), args[0], filepath.Dir(args[0]))
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		fmt.Println("type check passed")
		for _, sym := range checkRes.InferredSymbols {
			fmt.Printf("  %-6s %-24s : %-24s (%s)\n", sym.Kind, sym.Name, sym.Type, sym.Pos)
		}

	case "test":
		opts := compiler.TestOptions{OptLevel: "0"}
		var targets []string
		for i := 0; i < len(args); i++ {
			a := args[i]
			switch {
			case (a == "-f" || a == "--filter") && i+1 < len(args):
				i++
				opts.Filter = args[i]
			case (a == "-j" || a == "--workers") && i+1 < len(args):
				i++
				if n, err := strconv.Atoi(args[i]); err == nil && n > 0 {
					opts.Workers = n
				}
			case a == "--no-cache":
				opts.NoCache = true
			case a == "--coverage" || a == "-cov":
				opts.Coverage = true
			case a == "--cov-profile" && i+1 < len(args):
				i++
				opts.Coverage = true
				opts.CovProfile = args[i]
			case strings.HasPrefix(a, "-O") && len(a) == 3:
				opts.OptLevel = a[2:]
			default:
				targets = append(targets, a)
			}
		}
		suite, err := compiler.RunTestSuite(targets, opts)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		for _, tc := range suite.Cases {
			rel, _ := filepath.Rel(".", tc.File)
			if rel == "" {
				rel = tc.File
			}
			if tc.Passed {
				fmt.Printf("PASS  %-34s  %4dms  (%s)\n", tc.Name, tc.DurationMs, rel)
			} else {
				fmt.Printf("FAIL  %-34s  %4dms  (%s): %s\n", tc.Name, tc.DurationMs, rel, tc.Error)
			}
		}
		if opts.Coverage && suite.CovTotal > 0 {
			fmt.Println("\ncoverage:")
			for _, fc := range suite.CovFiles {
				rel, _ := filepath.Rel(".", fc.File)
				if rel == "" {
					rel = fc.File
				}
				fmt.Printf("  %-44s  %4d/%-4d  %5.1f%%\n", rel, fc.Covered, fc.Total, fc.Percent)
			}
			fmt.Printf("  %-44s  %4d/%-4d  %5.1f%%\n", "TOTAL", suite.CovCovered, suite.CovTotal, suite.CovPercent)
		}
		fmt.Printf("\nup test: %d passed, %d failed (cache hits: %d, total: %dms)\n",
			suite.Passed, suite.Failed, suite.CacheHits, suite.TotalMs)
		if suite.Failed > 0 {
			os.Exit(1)
		}

	case "lsp":
		srv := lsp.NewServer(os.Stdin, os.Stdout)
		if err := srv.Run(); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}

	case "emit-llvm":
		if len(args) < 1 {
			printUsage()
			os.Exit(1)
		}
		data, err := os.ReadFile(args[0])
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		res, err := compiler.CompileSourceWithDir(string(data), filepath.Dir(args[0]))
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		fmt.Print(res.LLVMIR)
	}
}
