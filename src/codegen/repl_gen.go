package codegen

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/optimizer"
	"github.com/KennethanCeyer/up/src/types"
)

// ReplVarBinding describes a live REPL session variable persisted in the host slot table.
type ReplVarBinding struct {
	Name    string
	Type    *types.Type
	SlotID  int
	IsConst bool
}

// ReplCellSpec describes a single REPL turn to lower into a tiny hot-loadable .so unit.
type ReplCellSpec struct {
	EntryName       string           // e.g. "up_repl_entry_3"
	ExistingVars    []ReplVarBinding // live variables loaded at cell start
	NewVars         []ReplVarBinding // newly declared variables saved at cell end
	PrevFuncs       map[string]bool  // already-loaded mangled func names (emitted as extern declare)
	PrevClasses     map[string]bool  // already-loaded class names (ctors emitted as extern declare)
	PrintLastExpr   bool             // true if cell ends with a bare non-nil expression
	LastResultSlot  int              // slot ID for `_` when >= 0
	LastResultType  *types.Type
	CellFuncMangled string           // mangled name of synthetic cell wrapper func (e.g. "__repl_cell_3")
}

const replHostIR = `
declare i32 @dprintf(i32, ptr, ...)

@.repl_ok      = private unnamed_addr constant [4 x i8] c"OK\0A\00", align 1
@.repl_err     = private unnamed_addr constant [5 x i8] c"ERR\0A\00", align 1
@.repl_mark    = private unnamed_addr constant [2 x i8] c"\1E\00", align 1
@.repl_exc_fmt = private unnamed_addr constant [25 x i8] c"RuntimeError (%lld): %s\0A\00", align 1
@.repl_dl_err  = private unnamed_addr constant [24 x i8] c"REPL dlopen failed: %s\0A\00", align 1
@.repl_sym_err = private unnamed_addr constant [23 x i8] c"REPL dlsym failed: %s\0A\00", align 1

; Persistent REPL slot table: 4096 slots x 16 bytes (holds primitives, handles, strings, unions, 2-tuples)
@up_repl_slots = global [4096 x [2 x i64]] zeroinitializer, align 16
@up_repl_root_scope = global i32 0, align 4

define ptr @up_repl_slot(i32 %id) {
entry:
  %id64 = sext i32 %id to i64
  %p = getelementptr [4096 x [2 x i64]], ptr @up_repl_slots, i64 0, i64 %id64, i64 0
  ret ptr %p
}

define i32 @up_repl_get_root_scope() {
entry:
  %sc = load i32, ptr @up_repl_root_scope
  ret i32 %sc
}

; Read one newline-terminated line from fd 0 into buf (max cap-1 bytes). Returns length, or -1 on EOF.
define internal i64 @up_repl_readline(ptr %buf, i64 %cap) {
entry:
  %ch = alloca i8, align 1
  %n = alloca i64, align 8
  store i64 0, ptr %n
  %lim = sub i64 %cap, 1
  br label %loop
loop:
  %r = call i64 @read(i32 0, ptr %ch, i64 1)
  %eof = icmp sle i64 %r, 0
  br i1 %eof, label %on_eof, label %got
on_eof:
  %cur = load i64, ptr %n
  %is0 = icmp eq i64 %cur, 0
  br i1 %is0, label %ret_eof, label %finish
ret_eof:
  ret i64 -1
got:
  %c = load i8, ptr %ch
  %is_nl = icmp eq i8 %c, 10
  br i1 %is_nl, label %finish, label %chk_cr
chk_cr:
  %is_cr = icmp eq i8 %c, 13
  br i1 %is_cr, label %loop, label %store_c
store_c:
  %cn = load i64, ptr %n
  %room = icmp slt i64 %cn, %lim
  br i1 %room, label %do_st, label %loop
do_st:
  %dst = getelementptr i8, ptr %buf, i64 %cn
  store i8 %c, ptr %dst
  %nn = add i64 %cn, 1
  store i64 %nn, ptr %n
  br label %loop
finish:
  %fn = load i64, ptr %n
  %nul = getelementptr i8, ptr %buf, i64 %fn
  store i8 0, ptr %nul
  ret i64 %fn
}

define i32 @main() {
entry:
  %line = alloca [1024 x i8], align 1
  %sp_pos = alloca i64, align 8
  %root0 = call i32 @up_scope_enter()
  store i32 %root0, ptr @up_repl_root_scope
  br label %cmd_loop
cmd_loop:
  %n = call i64 @up_repl_readline(ptr %line, i64 1024)
  %eof = icmp slt i64 %n, 0
  br i1 %eof, label %quit, label %dispatch
dispatch:
  %c0 = load i8, ptr %line
  ; 'Q' = 81 (QUIT)
  %is_q = icmp eq i8 %c0, 81
  br i1 %is_q, label %quit, label %chk_reset
chk_reset:
  ; 'R' = 82 (RESET)
  %is_r = icmp eq i8 %c0, 82
  br i1 %is_r, label %do_reset, label %chk_load
do_reset:
  %old_sc = load i32, ptr @up_repl_root_scope
  call void @up_scope_exit(i32 %old_sc)
  %new_sc = call i32 @up_scope_enter()
  store i32 %new_sc, ptr @up_repl_root_scope
  call i32 (i32, ptr, ...) @dprintf(i32 3, ptr @.repl_ok)
  br label %cmd_loop
chk_load:
  ; 'L' = 76 ("LOAD <path> <sym>")
  %is_l = icmp eq i8 %c0, 76
  br i1 %is_l, label %parse_load, label %cmd_loop
parse_load:
  ; Path starts at offset 5
  %path_ptr = getelementptr [1024 x i8], ptr %line, i64 0, i64 5
  store i64 5, ptr %sp_pos
  br label %find_sp
find_sp:
  %pi = load i64, ptr %sp_pos
  %pp = getelementptr [1024 x i8], ptr %line, i64 0, i64 %pi
  %pc = load i8, ptr %pp
  %is_z = icmp eq i8 %pc, 0
  %is_s = icmp eq i8 %pc, 32
  %stop = or i1 %is_z, %is_s
  br i1 %stop, label %got_sp, label %next_sp
next_sp:
  %npi = add i64 %pi, 1
  store i64 %npi, ptr %sp_pos
  br label %find_sp
got_sp:
  %si = load i64, ptr %sp_pos
  %spp = getelementptr [1024 x i8], ptr %line, i64 0, i64 %si
  store i8 0, ptr %spp
  %sym_off = add i64 %si, 1
  %sym_ptr = getelementptr [1024 x i8], ptr %line, i64 0, i64 %sym_off
  ; RTLD_NOW(2) | RTLD_GLOBAL(256) = 258
  %h = call ptr @dlopen(ptr %path_ptr, i32 258)
  %h_null = icmp eq ptr %h, null
  br i1 %h_null, label %dl_fail, label %do_sym
dl_fail:
  call i32 (i32, ptr, ...) @dprintf(i32 2, ptr @.repl_dl_err, ptr %path_ptr)
  call i32 (i32, ptr, ...) @dprintf(i32 3, ptr @.repl_err)
  br label %cmd_loop
do_sym:
  %fn = call ptr @dlsym(ptr %h, ptr %sym_ptr)
  %fn_null = icmp eq ptr %fn, null
  br i1 %fn_null, label %sym_fail, label %run_cell
sym_fail:
  call i32 (i32, ptr, ...) @dprintf(i32 2, ptr @.repl_sym_err, ptr %sym_ptr)
  call i32 (i32, ptr, ...) @dprintf(i32 3, ptr @.repl_err)
  br label %cmd_loop
run_cell:
  %jb = call ptr @up_try_push()
  %jrc = call i32 @_setjmp(ptr %jb)
  %caught = icmp ne i32 %jrc, 0
  br i1 %caught, label %on_exc, label %do_call
do_call:
  call void %fn()
  call void @up_try_pop()
  call i32 @fflush(ptr null)
  call i64 @write(i32 1, ptr @.repl_mark, i64 1)
  call i64 @write(i32 2, ptr @.repl_mark, i64 1)
  call i32 (i32, ptr, ...) @dprintf(i32 3, ptr @.repl_ok)
  br label %cmd_loop
on_exc:
  %esc = call i32 @up_scope_enter()
  %eh = call i64 @up_exc_take_error()
  %ec = call i64 @up_err_code(i64 %eh)
  %em = call ptr @up_err_msg(i64 %eh)
  call i32 (i32, ptr, ...) @dprintf(i32 2, ptr @.repl_exc_fmt, i64 %ec, ptr %em)
  call void @up_scope_exit(i32 %esc)
  call i32 @fflush(ptr null)
  call i64 @write(i32 1, ptr @.repl_mark, i64 1)
  call i64 @write(i32 2, ptr @.repl_mark, i64 1)
  call i32 (i32, ptr, ...) @dprintf(i32 3, ptr @.repl_err)
  br label %cmd_loop
quit:
  %fin_sc = load i32, ptr @up_repl_root_scope
  call void @up_scope_exit(i32 %fin_sc)
  call void @up_thread_cleanup()
  ret i32 0
}
`

// GenerateReplHostLLVM returns the pure LLVM 18 IR for the persistent REPL host binary.
func GenerateReplHostLLVM() (string, string) {
	allRT := runtimeLLVMIR + systemsLLVMIR + accelLLVMIR + stdlibLLVMIR + gmapLLVMIR +
		jsonRegexLLVMIR + corelibLLVMIR + iotimeLLVMIR + bytesBitsCryptoLLVMIR +
		schedPoolWatchLLVMIR + shmRandomIoLLVMIR + termLLVMIR
	exportedRT := strings.ReplaceAll(allRT, "define internal ", "define ")
	ir := "; up persistent native REPL host (pure LLVM 18 IR)\n" + exportedRT + "\n" + replHostIR + upTBAAMetadata
	sum := sha256.Sum256([]byte(ir))
	return ir, hex.EncodeToString(sum[:8])
}

// CompileReplHost compiles the persistent REPL host binary with -rdynamic so all runtime
// symbols are visible to hot-loaded cell .so libraries.
func CompileReplHost(llvmIR, outPath string) error {
	driverCmd := os.Getenv("UP_LLVM_DRIVER")
	if driverCmd == "" {
		driverCmd = "zig cc"
	}
	parts := strings.Fields(driverCmd)
	binPath, err := exec.LookPath(parts[0])
	if err != nil {
		return fmt.Errorf("LLVM driver %q not found: %w", parts[0], err)
	}
	tmpDir, err := os.MkdirTemp("", "up-repl-host-*")
	if err != nil {
		return err
	}
	defer os.RemoveAll(tmpDir)
	irPath := filepath.Join(tmpDir, "repl_host.ll")
	if err := os.WriteFile(irPath, []byte(llvmIR), 0644); err != nil {
		return err
	}
	args := append([]string{}, parts[1:]...)
	args = append(args, "-O2", "-rdynamic", "-Wno-override-module", "-Wno-unused-command-line-argument",
		irPath, "-lpthread", "-lm", "-ldl", "-o", outPath)
	cmd := exec.Command(binPath, args...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("REPL host build failed: %w\n%s", err, stderr.String())
	}
	return nil
}

// CompileReplCellSO compiles a tiny REPL cell LLVM IR module into a hot-loadable .so (<35ms).
func CompileReplCellSO(llvmIR, outPath string) error {
	driverCmd := os.Getenv("UP_LLVM_DRIVER")
	if driverCmd == "" {
		driverCmd = "zig cc"
	}
	parts := strings.Fields(driverCmd)
	binPath, err := exec.LookPath(parts[0])
	if err != nil {
		return fmt.Errorf("LLVM driver %q not found: %w", parts[0], err)
	}
	tmpDir, err := os.MkdirTemp("", "up-repl-cell-*")
	if err != nil {
		return err
	}
	defer os.RemoveAll(tmpDir)
	irPath := filepath.Join(tmpDir, "cell.ll")
	if err := os.WriteFile(irPath, []byte(llvmIR), 0644); err != nil {
		return err
	}
	args := append([]string{}, parts[1:]...)
	args = append(args, "-O0", "-shared", "-fPIC", "-Wno-override-module", "-Wno-unused-command-line-argument",
		"-Wl,--allow-shlib-undefined", irPath, "-o", outPath)
	cmd := exec.Command(binPath, args...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("REPL cell compile failed: %w\n%s", err, stderr.String())
	}
	return nil
}

// GenerateReplCellLLVM emits a lightweight, self-contained LLVM 18 IR module for a single REPL turn.
// Runtime symbols are referenced externally (already resident in up_repl_host via -rdynamic).
func GenerateReplCellLLVM(prog *ast.Program, res *types.CheckResult, spec ReplCellSpec) (string, error) {
	opt := optimizer.Optimize(prog, res)
	g := &LLVMGenerator{
		prog:       prog,
		res:        res,
		opt:        opt,
		strPool:    make(map[string]string),
		taskThunks: make(map[string]*taskThunkSpec),
		sideThunks: make(map[string]*sideThunkSpec),
		typeMetas:  make(map[string]string),
	}

	var out strings.Builder
	out.WriteString("; up REPL cell (pure LLVM 18 IR)\n")
	out.WriteString(runtimeExternalDecls)
	out.WriteString("\ndeclare ptr @up_repl_slot(i32)\n")
	out.WriteString("declare i32 @up_repl_get_root_scope()\n\n")

	// 1. Struct definitions for all classes
	for _, cls := range res.ClassOrder {
		if len(cls.Fields) == 0 {
			fmt.Fprintf(&out, "%%struct.%s = type { i8 }\n", cls.Name)
		} else {
			var ftypes []string
			for _, f := range cls.Fields {
				ftypes = append(ftypes, llvmStorageType(f.Type))
			}
			fmt.Fprintf(&out, "%%struct.%s = type { %s }\n", cls.Name, strings.Join(ftypes, ", "))
		}
	}
	out.WriteString("\n")

	// 2. Declare all previously loaded functions & constructors as extern
	for _, cls := range res.ClassOrder {
		if spec.PrevClasses[cls.Name] {
			if len(cls.InitOverloads) > 0 {
				for _, initFn := range cls.InitOverloads {
					var ps []string
					for _, p := range initFn.Params {
						ps = append(ps, llvmType(p.Type))
					}
					fnName := "up_ctor_" + cls.Name
					if initFn != cls.InitFunc {
						fnName = "up_ctor_" + initFn.MangledName
					}
					fmt.Fprintf(&out, "declare i64 @%s(%s)\n", fnName, strings.Join(ps, ", "))
				}
			} else if cls.InitFunc != nil {
				var ps []string
				for _, p := range cls.InitFunc.Params {
					ps = append(ps, llvmType(p.Type))
				}
				fmt.Fprintf(&out, "declare i64 @up_ctor_%s(%s)\n", cls.Name, strings.Join(ps, ", "))
			} else {
				var ps []string
				for _, f := range cls.Fields {
					ps = append(ps, llvmType(f.Type))
				}
				fmt.Fprintf(&out, "declare i64 @up_ctor_%s(%s)\n", cls.Name, strings.Join(ps, ", "))
				fmt.Fprintf(&out, "declare i64 @up_ctor0_%s()\n", cls.Name)
			}
			continue
		}
		g.emitClassVisitor(cls)
		g.emitClassConstructor(cls)
	}

	var cellFunc *types.CheckedFunc
	for _, cf := range res.FuncOrder {
		if cf.MangledName == spec.CellFuncMangled {
			cellFunc = cf
			continue
		}
		if spec.PrevFuncs[cf.MangledName] {
			var ps []string
			if cf.ReceiverType != nil {
				ps = append(ps, llvmType(cf.ReceiverType))
			}
			for _, p := range cf.Params {
				ps = append(ps, llvmType(p.Type))
			}
			fmt.Fprintf(&out, "declare %s @up_%s(%s)\n", llvmType(cf.ReturnType), cf.MangledName, strings.Join(ps, ", "))
			continue
		}
		g.emitFunc(cf)
	}

	// Emit the REPL cell entry function: loads existing slots -> runs body -> promotes & saves slots
	g.emitReplEntryFunc(cellFunc, spec)

	out.WriteString("\n; === Cell String Constants ===\n")
	out.WriteString(g.globals.String())
	out.WriteString("\n; === Cell Functions ===\n")
	// Export all newly defined user functions/constructors so future cells resolve them via RTLD_GLOBAL!
	exportedFuncs := strings.ReplaceAll(g.funcs.String(), "define internal ", "define ")
	out.WriteString(exportedFuncs)
	out.WriteString(g.taskDefs.String())
	if g.hasSimdLoopMeta {
		out.WriteString("\n!1 = distinct !{!1, !2, !3}\n!2 = !{!\"llvm.loop.vectorize.enable\", i1 true}\n!3 = !{!\"llvm.loop.interleave.count\", i32 4}\n")
	}
	out.WriteString(upTBAAMetadata)
	return out.String(), nil
}

func (g *LLVMGenerator) emitReplEntryFunc(cellFunc *types.CheckedFunc, spec ReplCellSpec) {
	g.curFunc = cellFunc
	g.entryBuf.Reset()
	g.bodyBuf.Reset()
	g.tmpCount = 0
	g.lblCount = 0
	g.terminated = false
	g.vscope = newVarScope(nil)
	g.thisReg = ""
	g.loops = nil
	g.withFrames = nil
	g.outFrames = nil
	g.paramAllocas = nil
	g.tcoLoopLabel = ""
	g.hasFrame = false

	g.emitLabel("body")
	rootSc := g.nextTmp()
	g.emit("%s = call i32 @up_repl_get_root_scope()", rootSc)
	cellSc := g.nextTmp()
	g.emit("%s = call i32 @up_scope_enter()", cellSc)
	g.fnScopeReg = cellSc
	g.curScopeID = cellSc

	// 1. Load all existing live session variables from host slot table into local allocas
	for _, ev := range spec.ExistingVars {
		lt := llvmType(ev.Type)
		alloca := g.nextTmp()
		g.emitEntry("%s = alloca %s", alloca, lt)
		slotPtr := g.nextTmp()
		g.emit("%s = call ptr @up_repl_slot(i32 %d)", slotPtr, ev.SlotID)
		val := g.nextTmp()
		g.emit("%s = load %s, ptr %s", val, lt, slotPtr)
		g.emit("store %s %s, ptr %s", lt, val, alloca)
		g.vscope.vars[ev.Name] = &localVar{
			allocaReg:  alloca,
			typ:        ev.Type,
			scopeIDReg: rootSc,
		}
	}

	// 2. Emit cell body statements (capturing last expression if PrintLastExpr is requested)
	if cellFunc != nil && cellFunc.Decl != nil && cellFunc.Decl.Body != nil {
		stmts := cellFunc.Decl.Body.Stmts
		limit := len(stmts)
		if spec.PrintLastExpr && limit > 0 {
			limit--
		}
		if limit > 0 {
			g.emitBlockStmts(&ast.BlockStmt{Stmts: stmts[:limit], Pos: cellFunc.Decl.Pos})
		}
		if spec.PrintLastExpr && len(stmts) > 0 && !g.terminated {
			if es, ok := stmts[len(stmts)-1].(*ast.ExprStmt); ok {
				et := g.exprType(es.Expr)
				val := g.emitExpr(es.Expr)
				if et != nil && et.Kind != types.KindNil && et.Kind != types.KindInvalid {
					if et.IsHeapHandle() {
						g.emit("call void @up_promote(i64 %s, i32 %s)", val, rootSc)
					} else if et.Kind == types.KindString {
						g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, rootSc)
					}
					if spec.LastResultSlot >= 0 {
						sp := g.nextTmp()
						g.emit("%s = call ptr @up_repl_slot(i32 %d)", sp, spec.LastResultSlot)
						g.emit("store %s %s, ptr %s", llvmType(et), val, sp)
					}
					g.emitPrintSingleVal(val, et)
					g.emit("call void @up_print_newline()")
				}
			}
		}
	}

	// 3. Persist all live variables (existing + newly declared) back to host slot table,
	//    promoting any escaping heap handles/strings to the persistent REPL root scope!
	if !g.terminated {
		allPersist := append([]ReplVarBinding{}, spec.ExistingVars...)
		allPersist = append(allPersist, spec.NewVars...)
		for _, pv := range allPersist {
			lv, ok := g.vscope.lookup(pv.Name)
			if !ok {
				continue
			}
			lt := llvmType(pv.Type)
			val := g.nextTmp()
			g.emit("%s = load %s, ptr %s", val, lt, lv.allocaReg)
			if pv.Type.IsHeapHandle() {
				g.emit("call void @up_promote(i64 %s, i32 %s)", val, rootSc)
			} else if pv.Type.Kind == types.KindString {
				g.emit("call void @up_str_promote(ptr %s, i32 %s)", val, rootSc)
			}
			sp := g.nextTmp()
			g.emit("%s = call ptr @up_repl_slot(i32 %d)", sp, pv.SlotID)
			g.emit("store %s %s, ptr %s", lt, val, sp)
		}
		g.emit("call void @up_scope_exit(i32 %s)", cellSc)
		g.emit("ret void")
	}

	fmt.Fprintf(&g.funcs, "define void @%s() {\nentry:\n", spec.EntryName)
	g.funcs.WriteString(g.entryBuf.String())
	g.funcs.WriteString("  br label %body\n")
	g.funcs.WriteString(g.bodyBuf.String())
	g.funcs.WriteString("}\n\n")
}
