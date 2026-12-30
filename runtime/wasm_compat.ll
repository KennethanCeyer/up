; === up wasm32-wasi / wasm32 Compatibility & Optimization Layer ===
; Provides zero-overhead alwaysinline size_t/ssize_t (i64 -> i32) bridges,
; WASI native clock/random/memory-size intrinsics, cooperative single-threaded
; exceptions (zero-dependency MVP WASM), cooperative upflow & side coroutines,
; and single-threaded POSIX sync stubs.

declare noalias ptr @malloc(i32)
declare noalias ptr @calloc(i32, i32)
declare ptr @realloc(ptr, i32)
declare i32 @strlen(ptr)
declare i32 @memcmp(ptr, ptr, i32)
declare ptr @memchr(ptr, i32, i32)
declare i32 @write(i32, ptr, i32)
declare i32 @read(i32, ptr, i32)
declare i32 @fread(ptr, i32, i32, ptr)
declare ptr @getcwd(ptr, i32)
declare i32 @gethostname(ptr, i32)
declare i32 @regexec(ptr, ptr, i32, ptr, i32)
declare i32 @open(ptr, i32, ...)
declare i32 @stat(ptr, ptr)

declare void @llvm.memcpy.p0.p0.i32(ptr nocapture writeonly, ptr nocapture readonly, i32, i1 immarg)
declare void @llvm.memmove.p0.p0.i32(ptr nocapture, ptr nocapture readonly, i32, i1 immarg)
declare void @llvm.memset.p0.i32(ptr nocapture writeonly, i8, i32, i1 immarg)
declare i32 @llvm.wasm.memory.size.i32(i32)

declare i32 @__wasi_clock_time_get(i32, i64, ptr) #90
declare i32 @__wasi_random_get(ptr, i32) #91

attributes #90 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="clock_time_get" }
attributes #91 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="random_get" }

; === Zero-overhead i64 <-> i32 size_t / ssize_t bridges (inlined to 0 extra ops at -O2/-O3) ===

define internal noalias ptr @__up_w_malloc(i64 %n) alwaysinline {
entry:
  %ovf = icmp ugt i64 %n, 4294967295
  br i1 %ovf, label %oom, label %ok
oom:
  ret ptr null
ok:
  %n32 = trunc i64 %n to i32
  %p = call ptr @malloc(i32 %n32)
  ret ptr %p
}

define internal noalias ptr @__up_w_calloc(i64 %cnt, i64 %sz) alwaysinline {
entry:
  %o1 = icmp ugt i64 %cnt, 4294967295
  %o2 = icmp ugt i64 %sz, 4294967295
  %o12 = or i1 %o1, %o2
  br i1 %o12, label %oom, label %chk_mul
chk_mul:
  %prod = mul i64 %cnt, %sz
  %o3 = icmp ugt i64 %prod, 4294967295
  br i1 %o3, label %oom, label %ok
oom:
  ret ptr null
ok:
  %c32 = trunc i64 %cnt to i32
  %s32 = trunc i64 %sz to i32
  %p = call ptr @calloc(i32 %c32, i32 %s32)
  ret ptr %p
}

define internal ptr @__up_w_realloc(ptr %p, i64 %n) alwaysinline {
entry:
  %ovf = icmp ugt i64 %n, 4294967295
  br i1 %ovf, label %oom, label %ok
oom:
  ret ptr null
ok:
  %n32 = trunc i64 %n to i32
  %r = call ptr @realloc(ptr %p, i32 %n32)
  ret ptr %r
}

define internal ptr @__up_w_memcpy(ptr %dst, ptr %src, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  call void @llvm.memcpy.p0.p0.i32(ptr %dst, ptr %src, i32 %n32, i1 false)
  ret ptr %dst
}

define internal ptr @__up_w_memmove(ptr %dst, ptr %src, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  call void @llvm.memmove.p0.p0.i32(ptr %dst, ptr %src, i32 %n32, i1 false)
  ret ptr %dst
}

define internal ptr @__up_w_memset(ptr %dst, i32 %val, i64 %n) alwaysinline {
  %v8 = trunc i32 %val to i8
  %n32 = trunc i64 %n to i32
  call void @llvm.memset.p0.i32(ptr %dst, i8 %v8, i32 %n32, i1 false)
  ret ptr %dst
}

define internal i64 @__up_w_strlen(ptr %s) alwaysinline {
  %n32 = call i32 @strlen(ptr %s)
  %n64 = zext i32 %n32 to i64
  ret i64 %n64
}

define internal i32 @__up_w_memcmp(ptr %a, ptr %b, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r = call i32 @memcmp(ptr %a, ptr %b, i32 %n32)
  ret i32 %r
}

define internal ptr @__up_w_memchr(ptr %s, i32 %c, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r = call ptr @memchr(ptr %s, i32 %c, i32 %n32)
  ret ptr %r
}

define internal i64 @__up_w_write(i32 %fd, ptr %buf, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r32 = call i32 @write(i32 %fd, ptr %buf, i32 %n32)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define internal i64 @__up_w_read(i32 %fd, ptr %buf, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r32 = call i32 @read(i32 %fd, ptr %buf, i32 %n32)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define internal i64 @__up_w_fread(ptr %buf, i64 %sz, i64 %nmemb, ptr %fp) alwaysinline {
  %s32 = trunc i64 %sz to i32
  %m32 = trunc i64 %nmemb to i32
  %r32 = call i32 @fread(ptr %buf, i32 %s32, i32 %m32, ptr %fp)
  %r64 = zext i32 %r32 to i64
  ret i64 %r64
}

declare i32 @fwrite(ptr, i32, i32, ptr)

define internal i64 @__up_w_fwrite(ptr %buf, i64 %sz, i64 %nmemb, ptr %fp) alwaysinline {
  %s32 = trunc i64 %sz to i32
  %m32 = trunc i64 %nmemb to i32
  %r32 = call i32 @fwrite(ptr %buf, i32 %s32, i32 %m32, ptr %fp)
  %r64 = zext i32 %r32 to i64
  ret i64 %r64
}

define internal ptr @__up_w_getcwd(ptr %buf, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r = call ptr @getcwd(ptr %buf, i32 %n32)
  ret ptr %r
}

define internal i32 @__up_w_gethostname(ptr %buf, i64 %n) alwaysinline {
  %n32 = trunc i64 %n to i32
  %r = call i32 @gethostname(ptr %buf, i32 %n32)
  ret i32 %r
}

define internal i32 @__up_w_regexec(ptr %preg, ptr %strp, i64 %nmatch, ptr %pmatch, i32 %eflags) alwaysinline {
  %nm32 = trunc i64 %nmatch to i32
  %r = call i32 @regexec(ptr %preg, ptr %strp, i32 %nm32, ptr %pmatch, i32 %eflags)
  ret i32 %r
}

define internal i32 @__up_w_open(ptr %path, i32 %lf, ...) alwaysinline {
entry:
  %acc = and i32 %lf, 3
  %is_wr = icmp eq i32 %acc, 1
  %is_rw = icmp eq i32 %acc, 2
  %w0 = select i1 %is_wr, i32 268435456, i32 67108864
  %w1 = select i1 %is_rw, i32 335544320, i32 %w0
  %c_bit = and i32 %lf, 64
  %has_c = icmp ne i32 %c_bit, 0
  %wc = select i1 %has_c, i32 4096, i32 0
  %w2 = or i32 %w1, %wc
  %t_bit = and i32 %lf, 512
  %has_t = icmp ne i32 %t_bit, 0
  %wt = select i1 %has_t, i32 32768, i32 0
  %w3 = or i32 %w2, %wt
  %a_bit = and i32 %lf, 1024
  %has_a = icmp ne i32 %a_bit, 0
  %wa = select i1 %has_a, i32 1, i32 0
  %wf = or i32 %w3, %wa
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 %wf, i32 420)
  ret i32 %fd
}

; === WASM Cooperative Structured Exceptions (zero EH-proposal dependency, 100% MVP WASM) ===
@up_g_wasm_exc_active = internal global i1 false, align 1
@up_g_wasm_flow_active = internal global i1 false, align 1
@up_g_wasm_flow_err = internal global ptr null, align 4

define internal i1 @up_wasm_exc_check() alwaysinline nounwind {
  %v = load i1, ptr @up_g_wasm_exc_active
  ret i1 %v
}

define internal void @up_wasm_exc_clear() alwaysinline nounwind {
  store i1 false, ptr @up_g_wasm_exc_active
  ret void
}

define internal ptr @up_wasm_try_push() {
entry:
  store i1 false, ptr @up_g_wasm_exc_active
  %d = load i32, ptr @up_g_try_depth
  %ovf = icmp uge i32 %d, 256
  br i1 %ovf, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_try_ovf, i32 0, i32 0)
  unreachable
ok:
  %d64 = zext i32 %d to i64
  %fr = getelementptr [256 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %d64
  %sc_top = load i32, ptr @up_g_scope_top
  %fr_dep = load i32, ptr @up_g_frame_depth
  %p1 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 1
  %p2 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 2
  store i32 %sc_top, ptr %p1
  store i32 %fr_dep, ptr %p2
  %d2 = add i32 %d, 1
  store i32 %d2, ptr @up_g_try_depth
  %jb = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 0
  ret ptr %jb
}

define internal void @up_wasm_try_pop() nounwind {
entry:
  %d = load i32, ptr @up_g_try_depth
  %gt0 = icmp ugt i32 %d, 0
  %d2 = sub i32 %d, 1
  %nd = select i1 %gt0, i32 %d2, i32 0
  store i32 %nd, ptr @up_g_try_depth
  ret void
}

define internal void @up_wasm_throw_code_msg(i64 %code, ptr %msg, i32 %line, i32 %col) {
entry:
  %d = load i32, ptr @up_g_try_depth
  %has_try = icmp ugt i32 %d, 0
  br i1 %has_try, label %unwind, label %chk_flow
chk_flow:
  %in_fl = load i1, ptr @up_g_wasm_flow_active
  br i1 %in_fl, label %flow_fail, label %fatal
flow_fail:
  %fml = call i64 @__up_w_strlen(ptr %msg)
  %fml1 = add i64 %fml, 1
  %fdup = call ptr @__up_w_malloc(i64 %fml1)
  %fdup_ok = icmp ne ptr %fdup, null
  br i1 %fdup_ok, label %flow_copy, label %flow_oom
flow_copy:
  %fmc = call ptr @__up_w_memcpy(ptr %fdup, ptr %msg, i64 %fml1)
  br label %flow_store
flow_oom:
  br label %flow_store
flow_store:
  %fres = phi ptr [ %fdup, %flow_copy ], [ @.rt_str_empty, %flow_oom ]
  store ptr %fres, ptr @up_g_wasm_flow_err
  store i1 true, ptr @up_g_wasm_exc_active
  ret void
fatal:
  call void @up_fail(ptr %msg, i32 %line, i32 %col)
  unreachable
unwind:
  %ml = call i64 @up_str_len(ptr %msg)
  %ml1 = add i64 %ml, 1
  %dup = call ptr @__up_w_malloc(i64 %ml1)
  %dup_ok = icmp ne ptr %dup, null
  br i1 %dup_ok, label %unw_copy, label %unw_oom
unw_copy:
  %mc = call ptr @__up_w_memcpy(ptr %dup, ptr %msg, i64 %ml1)
  br label %unw_store
unw_oom:
  br label %unw_store
unw_store:
  %ures = phi ptr [ %dup, %unw_copy ], [ @.rt_str_empty, %unw_oom ]
  store i64 %code, ptr @up_g_exc_code
  store ptr %ures, ptr @up_g_exc_msg
  %top_i = sub i32 %d, 1
  store i32 %top_i, ptr @up_g_try_depth
  %t64 = zext i32 %top_i to i64
  %fr = getelementptr [256 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %t64
  %p1 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 1
  %p2 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 2
  %target_sc = load i32, ptr %p1
  %target_fd = load i32, ptr %p2
  store i32 %target_fd, ptr @up_g_frame_depth
  br label %sc_loop
sc_loop:
  %cur_sc = load i32, ptr @up_g_scope_top
  %need = icmp ugt i32 %cur_sc, %target_sc
  br i1 %need, label %sc_exit, label %done_unw
sc_exit:
  call void @up_scope_exit(i32 %cur_sc)
  br label %sc_loop
done_unw:
  store i1 true, ptr @up_g_wasm_exc_active
  ret void
}

define internal void @up_wasm_throw_error(i64 %err_h, i32 %line, i32 %col) {
entry:
  %code = call i64 @up_err_code(i64 %err_h)
  %msg = call ptr @up_err_msg(i64 %err_h)
  call void @up_wasm_throw_code_msg(i64 %code, ptr %msg, i32 %line, i32 %col)
  ret void
}

define internal void @up_wasm_exc_rethrow(i32 %line, i32 %col) {
entry:
  %code = load i64, ptr @up_g_exc_code
  %msg = load ptr, ptr @up_g_exc_msg
  store ptr null, ptr @up_g_exc_msg
  %is_null = icmp eq ptr %msg, null
  %use_msg = select i1 %is_null, ptr @.rt_str_empty, ptr %msg
  call void @up_wasm_throw_code_msg(i64 %code, ptr %use_msg, i32 %line, i32 %col)
  %not_null = icmp ne ptr %msg, null
  %not_emp = icmp ne ptr %msg, @.rt_str_empty
  %need_free = and i1 %not_null, %not_emp
  br i1 %need_free, label %free_old, label %done
free_old:
  call void @free(ptr %msg)
  br label %done
done:
  ret void
}

define internal void @up_wasm_flow_fail_throw(ptr %msg, i32 %line, i32 %col) {
entry:
  call void @up_wasm_throw_code_msg(i64 -1, ptr %msg, i32 %line, i32 %col)
  ret void
}

; === Single-Threaded Cooperative upflow (zero pthreads, zero 256 KiB queue!) ===
define internal void @up_wasm_flow_pool_init() alwaysinline nounwind {
  ret void
}

define internal void @up_wasm_flow_pool_shutdown() alwaysinline nounwind {
  ret void
}

define internal void @up_wasm_flow_spawn(ptr %thunk, ptr %task_base) {
entry:
  %prev_fl = load i1, ptr @up_g_wasm_flow_active
  %prev_err = load ptr, ptr @up_g_wasm_flow_err
  store i1 true, ptr @up_g_wasm_flow_active
  store ptr null, ptr @up_g_wasm_flow_err
  %r = call ptr %thunk(ptr %task_base)
  %ex = load i1, ptr @up_g_wasm_exc_active
  br i1 %ex, label %rec_err, label %done
rec_err:
  store i1 false, ptr @up_g_wasm_exc_active
  %em = load ptr, ptr @up_g_wasm_flow_err
  %has_em = icmp ne ptr %em, null
  br i1 %has_em, label %set_em, label %done
set_em:
  %ep = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 4
  %fp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 3
  store ptr %em, ptr %ep
  store i8 1, ptr %fp
  br label %done
done:
  store i1 %prev_fl, ptr @up_g_wasm_flow_active
  store ptr %prev_err, ptr @up_g_wasm_flow_err
  ret void
}

define internal void @up_wasm_flow_wait_pooled(ptr %task_base) alwaysinline nounwind {
  ret void
}
define internal ptr @up_flow_worker_loop(ptr %arg) nounwind {
  ret ptr null
}

; === Portable WASM Side Coroutines (yield-buffer collector, zero inline asm, 0-byte leaks) ===
%UpWasmSide = type { ptr, ptr, ptr, i64, i64, i64, i8, i8, i8, i8 }
@up_g_wasm_active_side = internal global ptr null, align 4
@.wside_name = private unnamed_addr constant [5 x i8] c"side\00", align 1
@.wside_done = private unnamed_addr constant [37 x i8] c"cannot resume completed side routine\00", align 1

define internal void @up_wasm_side_deinit(i64 %h) {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 0, i32 0)
  %ap = getelementptr %UpWasmSide, ptr %c, i32 0, i32 1
  %bp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 2
  %ab = load ptr, ptr %ap
  %yb = load ptr, ptr %bp
  %has_a = icmp ne ptr %ab, null
  br i1 %has_a, label %fa, label %chk_b
fa:
  call void @free(ptr %ab)
  store ptr null, ptr %ap
  br label %chk_b
chk_b:
  %has_b = icmp ne ptr %yb, null
  br i1 %has_b, label %chk_bx, label %done
chk_bx:
  %bxp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 8
  %bx = load i8, ptr %bxp
  %is_bx = icmp ne i8 %bx, 0
  br i1 %is_bx, label %bx_init, label %fb
bx_init:
  %curp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 5
  %lp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 3
  %cur0 = load i64, ptr %curp
  %len0 = load i64, ptr %lp
  br label %bx_loop
bx_loop:
  %bi = phi i64 [ %cur0, %bx_init ], [ %bi_n, %bx_latch ]
  %b_end = icmp uge i64 %bi, %len0
  br i1 %b_end, label %fb, label %bx_body
bx_body:
  %bslot = getelementptr i64, ptr %yb, i64 %bi
  %bval = load i64, ptr %bslot
  %bnz = icmp ne i64 %bval, 0
  br i1 %bnz, label %bx_free, label %bx_latch
bx_free:
  %bptr = inttoptr i64 %bval to ptr
  call void @free(ptr %bptr)
  br label %bx_latch
bx_latch:
  %bi_n = add i64 %bi, 1
  br label %bx_loop
fb:
  call void @free(ptr %yb)
  store ptr null, ptr %bp
  br label %done
done:
  ret void
}

define internal i64 @up_wasm_side_new(ptr %entry_fn, ptr %arg_box, i32 %line, i32 %col) {
entry:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpWasmSide, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483637, ptr @.wside_name, i64 %sz, ptr @up_wasm_side_deinit, ptr null, i32 %line, i32 %col)
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %ep = getelementptr %UpWasmSide, ptr %c, i32 0, i32 0
  %ap = getelementptr %UpWasmSide, ptr %c, i32 0, i32 1
  store ptr %entry_fn, ptr %ep
  store ptr %arg_box, ptr %ap
  ret i64 %h
}

define internal ptr @up_wasm_side_arg_box() alwaysinline nounwind {
  %c = load ptr, ptr @up_g_wasm_active_side
  %ap = getelementptr %UpWasmSide, ptr %c, i32 0, i32 1
  %ab = load ptr, ptr %ap
  ret ptr %ab
}

define internal void @up_wasm_side_yield(i64 %bits) {
entry:
  %c = load ptr, ptr @up_g_wasm_active_side
  %c_null = icmp eq ptr %c, null
  br i1 %c_null, label %done_null, label %go
done_null:
  ret void
go:
  %bp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 2
  %lp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 3
  %cp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 4
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %store_v
grow:
  %is0 = icmp eq i64 %cap, 0
  %dbl = shl i64 %cap, 1
  %ncap = select i1 %is0, i64 8, i64 %dbl
  %nbytes = shl i64 %ncap, 3
  %old = load ptr, ptr %bp
  %nb = call ptr @__up_w_realloc(ptr %old, i64 %nbytes)
  %nb_null = icmp eq ptr %nb, null
  br i1 %nb_null, label %err_oom, label %grow_ok
err_oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %nb, ptr %bp
  store i64 %ncap, ptr %cp
  br label %store_v
store_v:
  %buf = load ptr, ptr %bp
  %slot = getelementptr i64, ptr %buf, i64 %len
  store i64 %bits, ptr %slot
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %lp
  ret void
}

define internal void @up_wasm_side_yield_boxed(i64 %bits) {
entry:
  %c = load ptr, ptr @up_g_wasm_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %mark, label %done_null
done_null:
  %nz = icmp ne i64 %bits, 0
  br i1 %nz, label %free_null, label %ret_null
free_null:
  %p0 = inttoptr i64 %bits to ptr
  call void @free(ptr %p0)
  br label %ret_null
ret_null:
  ret void
mark:
  %bxp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 8
  store i8 1, ptr %bxp
  call void @up_wasm_side_yield(i64 %bits)
  ret void
}

define internal void @up_wasm_side_finish_boxed(i64 %bits) {
entry:
  %c = load ptr, ptr @up_g_wasm_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %chk_emp, label %free_if
chk_emp:
  %mp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 9
  %m = load i8, ptr %mp
  %is_emp = icmp ne i8 %m, 0
  br i1 %is_emp, label %free_if, label %push_v
push_v:
  call void @up_wasm_side_yield_boxed(i64 %bits)
  ret void
free_if:
  %nz = icmp ne i64 %bits, 0
  br i1 %nz, label %do_f, label %done
do_f:
  %p = inttoptr i64 %bits to ptr
  call void @free(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_wasm_side_mark_empty() {
entry:
  %c = load ptr, ptr @up_g_wasm_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %mark, label %done
mark:
  %mp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 9
  store i8 1, ptr %mp
  br label %done
done:
  ret void
}

define internal i1 @up_wasm_side_empty(i64 %h) inlinehint {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 0, i32 0)
  %dp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 7
  %d = load i8, ptr %dp
  %r = icmp eq i8 %d, 2
  ret i1 %r
}

define internal void @up_wasm_side_finish(i64 %bits) {
entry:
  %c = load ptr, ptr @up_g_wasm_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %chk_emp, label %done
chk_emp:
  %mp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 9
  %m = load i8, ptr %mp
  %is_emp = icmp ne i8 %m, 0
  br i1 %is_emp, label %done, label %push_v
push_v:
  call void @up_wasm_side_yield(i64 %bits)
  br label %done
done:
  ret void
}

define internal i64 @up_wasm_side_resume(i64 %h, i32 %line, i32 %col) {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %dp0 = getelementptr %UpWasmSide, ptr %c, i32 0, i32 7
  %prev_d = load i8, ptr %dp0
  %already_done = icmp ne i8 %prev_d, 0
  br i1 %already_done, label %throw_done, label %chk_start
throw_done:
  call void @up_wasm_throw_code_msg(i64 -1, ptr @.wside_done, i32 %line, i32 %col)
  ret i64 0
chk_start:
  %sp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 6
  %started = load i8, ptr %sp
  %not_st = icmp eq i8 %started, 0
  br i1 %not_st, label %run_once, label %take
run_once:
  store i8 1, ptr %sp
  %prev = load ptr, ptr @up_g_wasm_active_side
  store ptr %c, ptr @up_g_wasm_active_side
  %ep = getelementptr %UpWasmSide, ptr %c, i32 0, i32 0
  %efn = load ptr, ptr %ep
  call void %efn()
  store ptr %prev, ptr @up_g_wasm_active_side
  br label %take
take:
  %curp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 5
  %lp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 3
  %dp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 7
  %cur = load i64, ptr %curp
  %len = load i64, ptr %lp
  %oob = icmp uge i64 %cur, %len
  br i1 %oob, label %done_empty, label %ret_v
done_empty:
  store i8 2, ptr %dp
  ret i64 0
ret_v:
  %bp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 2
  %buf = load ptr, ptr %bp
  %slot = getelementptr i64, ptr %buf, i64 %cur
  %val = load i64, ptr %slot
  %ncur = add i64 %cur, 1
  store i64 %ncur, ptr %curp
  %at_end = icmp uge i64 %ncur, %len
  %mp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 9
  %was_emp = load i8, ptr %mp
  %no_emp = icmp eq i8 %was_emp, 0
  %mark_fin = and i1 %at_end, %no_emp
  %d8 = zext i1 %mark_fin to i8
  store i8 %d8, ptr %dp
  ret i64 %val
}

define internal i1 @up_wasm_side_done(i64 %h, i32 %line, i32 %col) inlinehint {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %dp = getelementptr %UpWasmSide, ptr %c, i32 0, i32 7
  %d = load i8, ptr %dp
  %r = icmp ne i8 %d, 0
  ret i1 %r
}

; === WASI Native Clock, Random, OS, Memory Size, and Stat/Dirent ===

define internal i64 @up_wasm_time_now_ns() nounwind {
  %ts = alloca i64, align 8
  store i64 0, ptr %ts
  %rc = call i32 @__wasi_clock_time_get(i32 1, i64 1, ptr %ts)
  %ns = load i64, ptr %ts
  ret i64 %ns
}

define internal i64 @up_wasm_time_now_us() nounwind {
  %ns = call i64 @up_wasm_time_now_ns()
  %us = udiv i64 %ns, 1000
  ret i64 %us
}

define internal i64 @up_wasm_time_now_ms() nounwind {
  %ns = call i64 @up_wasm_time_now_ns()
  %ms = udiv i64 %ns, 1000000
  ret i64 %ms
}

define internal i64 @up_wasm_time_now_sec() nounwind {
  %ts = alloca i64, align 8
  store i64 0, ptr %ts
  %rc = call i32 @__wasi_clock_time_get(i32 0, i64 1000000, ptr %ts)
  %ns = load i64, ptr %ts
  %sec = udiv i64 %ns, 1000000000
  ret i64 %sec
}

define internal void @up_wasm_time_sleep_ns(i64 %ns) nounwind {
entry:
  %start = call i64 @up_wasm_time_now_ns()
  %target = add i64 %start, %ns
  br label %spin
spin:
  %now = call i64 @up_wasm_time_now_ns()
  %done = icmp uge i64 %now, %target
  br i1 %done, label %ret, label %spin
ret:
  ret void
}

define internal i64 @up_wasm_os_rss_bytes() nounwind {
  %pg = call i32 @llvm.wasm.memory.size.i32(i32 0)
  %pg64 = zext i32 %pg to i64
  %bytes = shl i64 %pg64, 16
  ret i64 %bytes
}

define internal i64 @up_wasm_os_cpu_count() nounwind {
  ret i64 1
}

define internal i64 @up_wasm_os_pid() nounwind {
  ret i64 1
}

define internal i64 @up_wasm_os_ppid() nounwind {
  ret i64 0
}

define internal void @up_wasm_rand_ensure_init() {
entry:
  %init = load i1, ptr @up_rng_init
  br i1 %init, label %ret, label %do_init
do_init:
  %buf = alloca [4 x i64], align 8
  %p0 = getelementptr [4 x i64], ptr %buf, i32 0, i32 0
  %p1 = getelementptr [4 x i64], ptr %buf, i32 0, i32 1
  %p2 = getelementptr [4 x i64], ptr %buf, i32 0, i32 2
  %p3 = getelementptr [4 x i64], ptr %buf, i32 0, i32 3
  store i64 0, ptr %p0
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  %rc = call i32 @__wasi_random_get(ptr %buf, i32 32)
  %s0 = load i64, ptr %p0
  %s1 = load i64, ptr %p1
  %s2 = load i64, ptr %p2
  %s3 = load i64, ptr %p3
  %o01 = or i64 %s0, %s1
  %o23 = or i64 %s2, %s3
  %all_or = or i64 %o01, %o23
  %rc_ok = icmp eq i32 %rc, 0
  %nz = icmp ne i64 %all_or, 0
  %good = and i1 %rc_ok, %nz
  br i1 %good, label %store_ok, label %fallback
store_ok:
  store i64 %s0, ptr @up_rng_s0
  store i64 %s1, ptr @up_rng_s1
  store i64 %s2, ptr @up_rng_s2
  store i64 %s3, ptr @up_rng_s3
  store i1 true, ptr @up_rng_init
  br label %ret
fallback:
  %ns = call i64 @up_wasm_time_now_ns()
  %seed = xor i64 %ns, 88172645463325252
  call void @up_rand_seed(i64 %seed)
  br label %ret
ret:
  ret void
}

define internal i64 @up_wasm_file_size_path(ptr %path) {
entry:
  %sb = alloca [144 x i8], align 8
  %rc = call i32 @stat(ptr %path, ptr %sb)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %got, label %fail
got:
  %sp = getelementptr i8, ptr %sb, i32 48
  %sz = load i64, ptr %sp
  ret i64 %sz
fail:
  ret i64 -1
}

define internal i1 @up_wasm_fs_is_dir(ptr %path) {
entry:
  %sb = alloca [144 x i8], align 8
  %rc = call i32 @stat(ptr %path, ptr %sb)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %got, label %fail
got:
  %mp = getelementptr i8, ptr %sb, i32 24
  %mode = load i32, ptr %mp
  %fmt = and i32 %mode, 61440
  %isd = icmp eq i32 %fmt, 16384
  ret i1 %isd
fail:
  ret i1 false
}

; === Single-Threaded POSIX Sync & Process Stubs for WASI ===
define internal i32 @__up_w_noop_i32_0() alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_1(ptr %a) alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_2(ptr %a, ptr %b) alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_4(ptr %a, ptr %b, ptr %c, ptr %d) alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_join(i64 %a, ptr %b) alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_detach(i64 %a) alwaysinline nounwind {
  ret i32 0
}
define internal i32 @__up_w_noop_i32_i32(i32 %a) alwaysinline nounwind {
  ret i32 0
}
define internal i64 @__up_w_noop_i64_i32(i32 %a) alwaysinline nounwind {
  ret i64 1
}
define internal ptr @__up_w_noop_ptr_2(ptr %a, i32 %b) alwaysinline nounwind {
  ret ptr null
}
define internal ptr @__up_w_noop_ptr_2p(ptr %a, ptr %b) alwaysinline nounwind {
  ret ptr null
}
define internal i32 @__up_w_noop_i32_s(ptr %a) alwaysinline nounwind {
  ret i32 -1
}
define internal i64 @syscall(i64 %nr, ...) nounwind {
  ret i64 -1
}

; === Scoped Bump Arena for Pure Value-Graph Classes on wasm32 ===
; Statically verified classes (no deinit, no inheritance, no Weak/drop/take, no cross-scope escape)
; allocate in 64 KiB slabs with 2-instruction bump pointer, 0-cost direct pointer deref,
; and O(1) bulk scope teardown with slab recycling.
%UpWasmArenaChunk = type { ptr, i32, i32 }
%UpWasmArenaMark  = type { ptr, ptr, ptr }

@up_g_warena_head  = internal global ptr null, align 4
@up_g_warena_chunk = internal global ptr null, align 4
@up_g_warena_cur   = internal global ptr null, align 4
@up_g_warena_end   = internal global ptr null, align 4
@up_g_warena_marks = internal global [256 x %UpWasmArenaMark] zeroinitializer, align 4

define internal ptr @up_wasm_arena_alloc_slow(i32 %sz) noinline nounwind {
entry:
  %c = load ptr, ptr @up_g_warena_chunk, align 4
  %has_c = icmp ne ptr %c, null
  br i1 %has_c, label %chk_next, label %chk_head
chk_head:
  %hd = load ptr, ptr @up_g_warena_head, align 4
  %has_hd = icmp ne ptr %hd, null
  br i1 %has_hd, label %try_reuse, label %alloc_new
chk_next:
  %nxt = load ptr, ptr %c, align 4
  %has_nxt = icmp ne ptr %nxt, null
  br i1 %has_nxt, label %try_reuse, label %alloc_new
try_reuse:
  %cand = phi ptr [ %hd, %chk_head ], [ %nxt, %chk_next ]
  %cp = getelementptr %UpWasmArenaChunk, ptr %cand, i32 0, i32 1
  %cap = load i32, ptr %cp, align 4
  %fits = icmp ule i32 %sz, %cap
  br i1 %fits, label %use_cand, label %alloc_new
use_cand:
  %base = getelementptr i8, ptr %cand, i32 16
  %end = getelementptr i8, ptr %base, i32 %cap
  %next_cur = getelementptr i8, ptr %base, i32 %sz
  store ptr %cand, ptr @up_g_warena_chunk, align 4
  store ptr %next_cur, ptr @up_g_warena_cur, align 4
  store ptr %end, ptr @up_g_warena_end, align 4
  ret ptr %base
alloc_new:
  ; First slab starts compact (4 KiB) so small programs stay in 2 WASM pages (128 KiB);
  ; subsequent slabs use 64 KiB (65488 payload + 16 hdr = 65504 -> fits cleanly in 1 WASM page).
  %hd_chk = load ptr, ptr @up_g_warena_head, align 4
  %is_first = icmp eq ptr %hd_chk, null
  %base_cap = select i1 %is_first, i32 4064, i32 65488
  %need_big = icmp ugt i32 %sz, %base_cap
  %pay_cap = select i1 %need_big, i32 %sz, i32 %base_cap
  %tot = add i32 %pay_cap, 16
  %nc = call ptr @malloc(i32 %tot)
  %ok = icmp ne ptr %nc, null
  br i1 %ok, label %link, label %oom
oom:
  call void @up_oom()
  unreachable
link:
  store ptr null, ptr %nc, align 4
  %ncp = getelementptr %UpWasmArenaChunk, ptr %nc, i32 0, i32 1
  store i32 %pay_cap, ptr %ncp, align 4
  %cur_c = load ptr, ptr @up_g_warena_chunk, align 4
  %c_null = icmp eq ptr %cur_c, null
  br i1 %c_null, label %set_head, label %append_c
set_head:
  %old_hd = load ptr, ptr @up_g_warena_head, align 4
  store ptr %old_hd, ptr %nc, align 4
  store ptr %nc, ptr @up_g_warena_head, align 4
  br label %finish
append_c:
  %old_nx = load ptr, ptr %cur_c, align 4
  store ptr %old_nx, ptr %nc, align 4
  store ptr %nc, ptr %cur_c, align 4
  br label %finish
finish:
  %nbase = getelementptr i8, ptr %nc, i32 16
  %nend = getelementptr i8, ptr %nbase, i32 %pay_cap
  %ncur = getelementptr i8, ptr %nbase, i32 %sz
  store ptr %nc, ptr @up_g_warena_chunk, align 4
  store ptr %ncur, ptr @up_g_warena_cur, align 4
  store ptr %nend, ptr @up_g_warena_end, align 4
  ret ptr %nbase
}

define internal ptr @up_wasm_arena_alloc(i32 %sz) alwaysinline nounwind {
entry:
  %cur = load ptr, ptr @up_g_warena_cur, align 4
  %end = load ptr, ptr @up_g_warena_end, align 4
  %next = getelementptr i8, ptr %cur, i32 %sz
  %ok = icmp ule ptr %next, %end
  br i1 %ok, label %fast, label %slow
fast:
  store ptr %next, ptr @up_g_warena_cur, align 4
  ret ptr %cur
slow:
  %p = call ptr @up_wasm_arena_alloc_slow(i32 %sz)
  ret ptr %p
}

define internal ptr @up_wasm_arena_deref(i64 %h, i32 %tid, i32 %line, i32 %col) alwaysinline {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_nil, i32 %line, i32 %col)
  unreachable
ok:
  %p32 = trunc i64 %h to i32
  %p = inttoptr i32 %p32 to ptr
  ret ptr %p
}

define internal ptr @up_wasm_arena_deref_nn(i64 %h, i32 %tid, i32 %line, i32 %col) alwaysinline nounwind {
entry:
  %p32 = trunc i64 %h to i32
  %p = inttoptr i32 %p32 to ptr
  ret ptr %p
}

define internal void @up_wasm_arena_free_all() noinline nounwind {
entry:
  %hd = load ptr, ptr @up_g_warena_head, align 4
  br label %loop
loop:
  %c = phi ptr [ %hd, %entry ], [ %nxt, %step ]
  %has = icmp ne ptr %c, null
  br i1 %has, label %step, label %done
step:
  %nxt = load ptr, ptr %c, align 4
  call void @free(ptr %c)
  br label %loop
done:
  store ptr null, ptr @up_g_warena_head, align 4
  store ptr null, ptr @up_g_warena_chunk, align 4
  store ptr null, ptr @up_g_warena_cur, align 4
  store ptr null, ptr @up_g_warena_end, align 4
  ret void
}

define internal void @up_wasm_arena_mark(i32 %sc) alwaysinline nounwind {
entry:
  %ok = icmp ult i32 %sc, 256
  br i1 %ok, label %save, label %done
save:
  %c = load ptr, ptr @up_g_warena_chunk, align 4
  %cur = load ptr, ptr @up_g_warena_cur, align 4
  %end = load ptr, ptr @up_g_warena_end, align 4
  %mp0 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 0
  %mp1 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 1
  %mp2 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 2
  store ptr %c, ptr %mp0, align 4
  store ptr %cur, ptr %mp1, align 4
  store ptr %end, ptr %mp2, align 4
  br label %done
done:
  ret void
}

define internal void @up_wasm_arena_release(i32 %sc) alwaysinline nounwind {
entry:
  %is_root = icmp sle i32 %sc, 1
  br i1 %is_root, label %free_all, label %chk_idx
free_all:
  call void @up_wasm_arena_free_all()
  ret void
chk_idx:
  %ok = icmp ult i32 %sc, 256
  br i1 %ok, label %restore, label %done
restore:
  %mp0 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 0
  %mp1 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 1
  %mp2 = getelementptr [256 x %UpWasmArenaMark], ptr @up_g_warena_marks, i32 0, i32 %sc, i32 2
  %mc = load ptr, ptr %mp0, align 4
  %mcur = load ptr, ptr %mp1, align 4
  %mend = load ptr, ptr %mp2, align 4
  %mc_null = icmp eq ptr %mc, null
  br i1 %mc_null, label %reset_head, label %store_mark
reset_head:
  %hd = load ptr, ptr @up_g_warena_head, align 4
  %has_hd = icmp ne ptr %hd, null
  br i1 %has_hd, label %rewind_hd, label %done
rewind_hd:
  %hcp = getelementptr %UpWasmArenaChunk, ptr %hd, i32 0, i32 1
  %hcap = load i32, ptr %hcp, align 4
  %hbase = getelementptr i8, ptr %hd, i32 16
  %hend = getelementptr i8, ptr %hbase, i32 %hcap
  store ptr %hd, ptr @up_g_warena_chunk, align 4
  store ptr %hbase, ptr @up_g_warena_cur, align 4
  store ptr %hend, ptr @up_g_warena_end, align 4
  ret void
store_mark:
  store ptr %mc, ptr @up_g_warena_chunk, align 4
  store ptr %mcur, ptr @up_g_warena_cur, align 4
  store ptr %mend, ptr @up_g_warena_end, align 4
  br label %done
done:
  ret void
}

define internal i32 @up_wasm_scope_enter() alwaysinline {
entry:
  %sc = call i32 @up_scope_enter()
  call void @up_wasm_arena_mark(i32 %sc)
  ret i32 %sc
}

define internal void @up_wasm_scope_exit(i32 %sc) alwaysinline {
entry:
  call void @up_wasm_arena_release(i32 %sc)
  call void @up_scope_exit(i32 %sc)
  ret void
}

; === Freestanding WASM POSIX stubs for v0.5.0 stdlib modules ===
define internal i32 @chmod(ptr %path, i32 %mode) nounwind {
  ret i32 -1
}
define internal i32 @utimes(ptr %path, ptr %tv) nounwind {
  ret i32 -1
}
define internal i32 @symlink(ptr %target, ptr %linkp) nounwind {
  ret i32 -1
}
define internal i64 @readlink(ptr %path, ptr %buf, i64 %sz) nounwind {
  ret i64 -1
}
define internal i32 @rmdir(ptr %path) nounwind {
  ret i32 -1
}
define internal i32 @unsetenv(ptr %key) nounwind {
  ret i32 -1
}
define internal i32 @pipe(ptr %fds) nounwind {
  ret i32 -1
}
define internal i32 @dup2(i32 %a, i32 %b) nounwind {
  ret i32 -1
}
define internal i32 @chdir(ptr %path) nounwind {
  ret i32 -1
}
define internal i32 @fork() nounwind {
  ret i32 -1
}
define internal i32 @kill(i32 %pid, i32 %sig) nounwind {
  ret i32 -1
}
define internal i32 @waitpid(i32 %pid, ptr %st, i32 %opts) nounwind {
  ret i32 -1
}
define internal i32 @poll(ptr %fds, i64 %nfds, i32 %timeout_ms) nounwind {
  ret i32 -1
}
define internal i32 @execvp(ptr %file, ptr %argv) nounwind {
  ret i32 -1
}
define internal i32 @setpgid(i32 %pid, i32 %pgid) nounwind {
  ret i32 0
}
define internal ptr @localtime_r(ptr %tp, ptr %res) nounwind {
entry:
  %null_a = icmp eq ptr %tp, null
  %null_b = icmp eq ptr %res, null
  %bad = or i1 %null_a, %null_b
  br i1 %bad, label %ret_null, label %calc
ret_null:
  ret ptr null
calc:
  %t = load i64, ptr %tp
  %q0 = sdiv i64 %t, 86400
  %r0 = srem i64 %t, 86400
  %r_neg = icmp slt i64 %r0, 0
  %days = select i1 %r_neg, i64 -1, i64 0
  %z0 = add i64 %q0, %days
  %rem_adj = select i1 %r_neg, i64 86400, i64 0
  %tod = add i64 %r0, %rem_adj
  %hr = udiv i64 %tod, 3600
  %rem_h = urem i64 %tod, 3600
  %min = udiv i64 %rem_h, 60
  %sec = urem i64 %rem_h, 60
  ; Howard Hinnant civil_from_days (UTC)
  %z = add i64 %z0, 719468
  %z_neg = icmp slt i64 %z, 0
  %z_num = select i1 %z_neg, i64 -146096, i64 0
  %z_adj = add i64 %z, %z_num
  %era = sdiv i64 %z_adj, 146097
  %era_d = mul i64 %era, 146097
  %doe = sub i64 %z, %era_d
  %d1 = udiv i64 %doe, 1460
  %d2 = udiv i64 %doe, 36524
  %d3 = udiv i64 %doe, 146096
  %yoe_a = sub i64 %doe, %d1
  %yoe_b = add i64 %yoe_a, %d2
  %yoe_c = sub i64 %yoe_b, %d3
  %yoe = udiv i64 %yoe_c, 365
  %era_y = mul i64 %era, 400
  %y0 = add i64 %yoe, %era_y
  %yoe365 = mul i64 %yoe, 365
  %yoe4 = udiv i64 %yoe, 4
  %yoe100 = udiv i64 %yoe, 100
  %y_days = add i64 %yoe365, %yoe4
  %y_days2 = sub i64 %y_days, %yoe100
  %doy = sub i64 %doe, %y_days2
  %mp_a = mul i64 %doy, 5
  %mp_b = add i64 %mp_a, 2
  %mp = udiv i64 %mp_b, 153
  %md_a = mul i64 %mp, 153
  %md_b = add i64 %md_a, 2
  %md_c = udiv i64 %md_b, 5
  %md_d = sub i64 %doy, %md_c
  %mday = add i64 %md_d, 1
  %mp_lt10 = icmp ult i64 %mp, 10
  %m_off = select i1 %mp_lt10, i64 3, i64 -9
  %mon1 = add i64 %mp, %m_off
  %y_inc = icmp ule i64 %mon1, 2
  %y_add = zext i1 %y_inc to i64
  %year = add i64 %y0, %y_add
  %tm_mon = sub i64 %mon1, 1
  %tm_year = sub i64 %year, 1900
  %wd0 = add i64 %z0, 4
  %wd1 = srem i64 %wd0, 7
  %wd_neg = icmp slt i64 %wd1, 0
  %wd_add = select i1 %wd_neg, i64 7, i64 0
  %wday = add i64 %wd1, %wd_add
  %sec32 = trunc i64 %sec to i32
  %min32 = trunc i64 %min to i32
  %hr32 = trunc i64 %hr to i32
  %mday32 = trunc i64 %mday to i32
  %mon32 = trunc i64 %tm_mon to i32
  %yr32 = trunc i64 %tm_year to i32
  %wd32 = trunc i64 %wday to i32
  %yd32 = trunc i64 %doy to i32
  %f0 = getelementptr i32, ptr %res, i32 0
  %f1 = getelementptr i32, ptr %res, i32 1
  %f2 = getelementptr i32, ptr %res, i32 2
  %f3 = getelementptr i32, ptr %res, i32 3
  %f4 = getelementptr i32, ptr %res, i32 4
  %f5 = getelementptr i32, ptr %res, i32 5
  %f6 = getelementptr i32, ptr %res, i32 6
  %f7 = getelementptr i32, ptr %res, i32 7
  %f8 = getelementptr i32, ptr %res, i32 8
  store i32 %sec32, ptr %f0
  store i32 %min32, ptr %f1
  store i32 %hr32, ptr %f2
  store i32 %mday32, ptr %f3
  store i32 %mon32, ptr %f4
  store i32 %yr32, ptr %f5
  store i32 %wd32, ptr %f6
  store i32 %yd32, ptr %f7
  store i32 0, ptr %f8
  ret ptr %res
}
define internal i32 @getaddrinfo(ptr %node, ptr %svc, ptr %hints, ptr %res) nounwind {
  ret i32 -1
}
define internal void @freeaddrinfo(ptr %res) nounwind {
  ret void
}
