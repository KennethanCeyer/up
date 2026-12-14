package codegen

// runtimeLLVMIR is the complete, self-contained, GC-free and refcount-free runtime for `up`,
// written directly in pure LLVM 18 IR (opaque pointers) with thread-local scope memory tables.
// Because it is emitted in the same LLVM module as user code, LLVM -O2/-O3 inlines hot-path
// dereference, list indexing, and scope checks directly into compiled native loops.
const runtimeLLVMIR = `
; === External OS / libc / POSIX declarations ===
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare ptr @realloc(ptr, i64)
declare void @free(ptr)
declare ptr @memcpy(ptr, ptr, i64)
declare ptr @memmove(ptr, ptr, i64)
declare ptr @memset(ptr, i32, i64)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64)
declare i32 @memcmp(ptr, ptr, i64)
declare i64 @strlen(ptr)
declare i32 @strcmp(ptr, ptr)
declare i32 @printf(ptr, ...)
declare i32 @snprintf(ptr, i64, ptr, ...)
declare i32 @putchar(i32)
declare i32 @fflush(ptr)
declare i64 @write(i32, ptr, i64)
declare void @exit(i32) noreturn
declare i32 @pthread_create(ptr, ptr, ptr, ptr)
declare i32 @pthread_join(i64, ptr)
declare i32 @pthread_detach(i64)
declare i32 @clock_gettime(i32, ptr)
declare i32 @_setjmp(ptr) returns_twice
declare void @_longjmp(ptr, i32) noreturn
declare double @llvm.sqrt.f64(double)
declare double @llvm.fabs.f64(double)

; === Runtime struct layouts ===
; UpTypeDesc: { type_name, deinit, visit_children }
%UpTypeDesc = type { ptr, ptr, ptr }
; UpSlot (exact 32 bytes, power-of-2 shl 5): { payload, gen, owner_scope, type_id, promote_mark, alive, destroying, unique, is_slab, desc_idx }
%UpSlot = type { ptr, i32, i32, i32, i32, i8, i8, i8, i8, i32 }
; UpScope: { slots, slot_len, slot_cap, strings, str_len, str_cap, tasks, task_len, task_cap }
%UpScope = type { ptr, i64, i64, ptr, i64, i64, ptr, i64, i64 }
; UpList: { data, len, cap, elem_size, elem_kind (0=prim,1=handle,2=str), frozen, cached_hash }
%UpList = type { ptr, i64, i64, i64, i8, i8, i64 }
; UpTaskBase: { pthread_t tid, i8 joined, i8 completed, i8 failed, ptr err_msg }
%UpTaskBase = type { i64, i8, i8, i8, ptr, i8 }
; UpFlowBox: { %UpTaskBase base, i64 ret_bits }
%UpFlowBox = type { %UpTaskBase, i64 }
; UpFrame: { func_name, line, col }
%UpFrame = type { ptr, i32, i32 }
; UpTimespec: { tv_sec, tv_nsec }
%UpTimespec = type { i64, i64 }
; UpPromoteCtx: { target_scope, epoch }
%UpPromoteCtx = type { i32, i32 }
; UpDemoteCtx: { orig_owner, target_scope, epoch }
%UpDemoteCtx = type { i32, i32, i32 }
; UpCollectCtx: { items_ptr, len, cap, exclude_slot, owner_scope, s_inl[4], sitems, slen, scap }
%UpCollectCtx = type { ptr, i64, i64, i32, i32, [4 x ptr], ptr, i64, i64 }
; UpStrEnt: { str_ptr (0=empty, 1=tombstone), str_len (-1=lazy), owner_scope, scope_idx }
%UpStrEnt = type { ptr, i64, i32, i32 }

; === Thread-local memory engine state (zero lock contention across parallel 'up' tasks) ===
@up_g_slots        = internal thread_local global ptr null, align 8
@up_g_slot_count   = internal thread_local global i32 0, align 4
@up_g_slot_cap     = internal thread_local global i32 0, align 4
@up_g_free_slots   = internal thread_local global ptr null, align 8
@up_g_free_len     = internal thread_local global i64 0, align 8
@up_g_free_cap     = internal thread_local global i64 0, align 8
@up_g_scopes       = internal thread_local global ptr null, align 8
@up_g_scope_top    = internal thread_local global i32 0, align 4
@up_g_scope_cap    = internal thread_local global i32 0, align 4
@up_g_strmap       = internal thread_local global ptr null, align 8
@up_g_strmap_cap   = internal thread_local global i64 0, align 8
@up_g_strmap_used  = internal thread_local global i64 0, align 8
@up_g_strmap_live  = internal thread_local global i64 0, align 8
@up_g_epoch        = internal thread_local global i32 0, align 4
@up_g_live         = internal thread_local global i64 0, align 8
@up_g_freed        = internal thread_local global i64 0, align 8
@up_g_slab_free    = internal thread_local global ptr null, align 8
@up_g_slab_cur     = internal thread_local global ptr null, align 8
@up_g_slab_end     = internal thread_local global ptr null, align 8
@up_g_slab16_free  = internal thread_local global ptr null, align 8
@up_g_slab16_cur   = internal thread_local global ptr null, align 8
@up_g_slab16_end   = internal thread_local global ptr null, align 8
@up_g_slab_chunks  = internal thread_local global ptr null, align 8
@up_g_descs        = internal thread_local global [2048 x %UpTypeDesc] zeroinitializer, align 8
@up_g_frames       = internal thread_local global [256 x %UpFrame] zeroinitializer, align 8
@up_g_frame_depth  = internal thread_local global i32 0, align 4
@up_g_type_parents = internal global ptr null, align 8
@up_g_type_count   = internal global i32 0, align 4
@up_g_err_jmp      = internal thread_local global [320 x i8] zeroinitializer, align 16
@up_g_err_active   = internal thread_local global i8 0, align 1
@up_g_err_msg      = internal thread_local global ptr null, align 8
@up_g_char_tbl     = internal global [512 x i8] zeroinitializer, align 16
@up_g_char_tbl_ok  = internal global i8 0, align 1

; === Runtime constant format strings ===
@.rt_fmt_err       = private unnamed_addr constant [28 x i8] c"runtime error at %d:%d: %s\0A\00", align 1
@.rt_err_oom       = private unnamed_addr constant [25 x i8] c"out of memory in runtime\00", align 1
@.rt_err_nil       = private unnamed_addr constant [23 x i8] c"nil handle dereference\00", align 1
@.rt_err_invalid   = private unnamed_addr constant [15 x i8] c"invalid handle\00", align 1
@.rt_err_uaf       = private unnamed_addr constant [54 x i8] c"use-after-free detected (object was already released)\00", align 1
@.rt_err_type      = private unnamed_addr constant [22 x i8] c"runtime type mismatch\00", align 1
@.rt_err_drop_nil  = private unnamed_addr constant [22 x i8] c"cannot down nil value\00", align 1
@.rt_err_dblfree   = private unnamed_addr constant [29 x i8] c"double-free detected in down\00", align 1
@.rt_err_task_dbl  = private unnamed_addr constant [33 x i8] c"upflow was already downed/joined\00", align 1
@.rt_err_empty_list = private unnamed_addr constant [24 x i8] c"operation on empty list\00", align 1
@.rt_err_todo      = private unnamed_addr constant [20 x i8] c"not yet implemented\00", align 1
@.rt_err_unreach   = private unnamed_addr constant [25 x i8] c"entered unreachable code\00", align 1
@.rt_err_bounds    = private unnamed_addr constant [20 x i8] c"index out of bounds\00", align 1
@.rt_err_pop_empty = private unnamed_addr constant [23 x i8] c"pop() on an empty list\00", align 1
@.rt_err_frozen_list = private unnamed_addr constant [26 x i8] c"cannot mutate frozen list\00", align 1
@.rt_err_div0      = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@.rt_err_mod0      = private unnamed_addr constant [15 x i8] c"modulo by zero\00", align 1
@.rt_err_leak_fmt  = private unnamed_addr constant [60 x i8] c"runtime memory leak detected: %lld object(s) alive at exit\0A\00", align 1
@.rt_type_list     = private unnamed_addr constant [5 x i8] c"list\00", align 1
@.rt_fmt_i64       = private unnamed_addr constant [5 x i8] c"%lld\00", align 1
@.rt_fmt_f64       = private unnamed_addr constant [3 x i8] c"%g\00", align 1
@.rt_fmt_fprec     = private unnamed_addr constant [5 x i8] c"%.*f\00", align 1
@.rt_fmt_str       = private unnamed_addr constant [3 x i8] c"%s\00", align 1
@.rt_fmt_handle    = private unnamed_addr constant [8 x i8] c"<%s#%u>\00", align 1
@.rt_str_true      = private unnamed_addr constant [5 x i8] c"true\00", align 1
@.rt_str_false     = private unnamed_addr constant [6 x i8] c"false\00", align 1
@.rt_str_nil       = private unnamed_addr constant [4 x i8] c"nil\00", align 1
@.rt_str_freed     = private unnamed_addr constant [8 x i8] c"<freed>\00", align 1
@.rt_str_empty     = private unnamed_addr constant [1 x i8] c"\00", align 1
@.rt_st_hdr        = private unnamed_addr constant [13 x i8] c"stacktrace:\0A\00", align 1
@.rt_st_frame      = private unnamed_addr constant [25 x i8] c"  #%d %s (line %d:%d)\0A\00\00\00", align 1

; === Shadow call stack & automatic stacktrace ===
define internal void @up_frame_push(ptr %fn_name, i32 %line, i32 %col) alwaysinline nounwind {
entry:
  %d = load i32, ptr @up_g_frame_depth
  %ok = icmp ult i32 %d, 256
  br i1 %ok, label %push, label %done
push:
  %d64 = zext i32 %d to i64
  %fp = getelementptr [256 x %UpFrame], ptr @up_g_frames, i64 0, i64 %d64
  %p0 = getelementptr %UpFrame, ptr %fp, i32 0, i32 0
  %p1 = getelementptr %UpFrame, ptr %fp, i32 0, i32 1
  %p2 = getelementptr %UpFrame, ptr %fp, i32 0, i32 2
  store ptr %fn_name, ptr %p0
  store i32 %line, ptr %p1
  store i32 %col, ptr %p2
  %d2 = add i32 %d, 1
  store i32 %d2, ptr @up_g_frame_depth
  br label %done
done:
  ret void
}

define internal void @up_frame_pop() alwaysinline nounwind {
entry:
  %d = load i32, ptr @up_g_frame_depth
  %gt = icmp ugt i32 %d, 0
  %d2 = sub i32 %d, 1
  %nd = select i1 %gt, i32 %d2, i32 0
  store i32 %nd, ptr @up_g_frame_depth
  ret void
}

define internal void @up_write_stacktrace_stderr() {
entry:
  %d = load i32, ptr @up_g_frame_depth
  %z = icmp eq i32 %d, 0
  br i1 %z, label %done, label %hdr
hdr:
  %w0 = call i64 @write(i32 2, ptr @.rt_st_hdr, i64 12)
  %buf = alloca [256 x i8], align 1
  br label %loop
loop:
  %i = phi i32 [ %d, %hdr ], [ %i_dec, %body ]
  %num = phi i32 [ 0, %hdr ], [ %num_next, %body ]
  %end = icmp eq i32 %i, 0
  br i1 %end, label %done, label %body
body:
  %i_dec = sub i32 %i, 1
  %idx64 = zext i32 %i_dec to i64
  %fp = getelementptr [256 x %UpFrame], ptr @up_g_frames, i64 0, i64 %idx64
  %p0 = getelementptr %UpFrame, ptr %fp, i32 0, i32 0
  %p1 = getelementptr %UpFrame, ptr %fp, i32 0, i32 1
  %p2 = getelementptr %UpFrame, ptr %fp, i32 0, i32 2
  %fn = load ptr, ptr %p0
  %ln = load i32, ptr %p1
  %cl = load i32, ptr %p2
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 256, ptr @.rt_st_frame, i32 %num, ptr %fn, i32 %ln, i32 %cl)
  %n64 = sext i32 %n to i64
  %clamped = icmp sgt i64 %n64, 255
  %len = select i1 %clamped, i64 255, i64 %n64
  %w1 = call i64 @write(i32 2, ptr %buf, i64 %len)
  %num_next = add i32 %num, 1
  br label %loop
done:
  ret void
}

define internal ptr @up_stacktrace() {
entry:
  %d = load i32, ptr @up_g_frame_depth
  %buf = call ptr @up_str_alloc(i64 4096)
  %off0 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 4096, ptr @.rt_st_hdr)
  %off0_64 = sext i32 %off0 to i64
  br label %loop
loop:
  %i = phi i32 [ %d, %entry ], [ %i_dec, %body ]
  %num = phi i32 [ 0, %entry ], [ %num_next, %body ]
  %off = phi i64 [ %off0_64, %entry ], [ %off_next, %body ]
  %end = icmp eq i32 %i, 0
  %full = icmp uge i64 %off, 3900
  %stop = or i1 %end, %full
  br i1 %stop, label %done, label %body
body:
  %i_dec = sub i32 %i, 1
  %idx64 = zext i32 %i_dec to i64
  %fp = getelementptr [256 x %UpFrame], ptr @up_g_frames, i64 0, i64 %idx64
  %p0 = getelementptr %UpFrame, ptr %fp, i32 0, i32 0
  %p1 = getelementptr %UpFrame, ptr %fp, i32 0, i32 1
  %p2 = getelementptr %UpFrame, ptr %fp, i32 0, i32 2
  %fn = load ptr, ptr %p0
  %ln = load i32, ptr %p1
  %cl = load i32, ptr %p2
  %dst = getelementptr i8, ptr %buf, i64 %off
  %rem = sub i64 4096, %off
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %dst, i64 %rem, ptr @.rt_st_frame, i32 %num, ptr %fn, i32 %ln, i32 %cl)
  %n64 = sext i32 %n to i64
  %off_next = add i64 %off, %n64
  %num_next = add i32 %num, 1
  br label %loop
done:
  ret ptr %buf
}

; === Error reporting (writes directly to fd 2 / stderr with automatic stacktrace) ===
define internal void @up_fail(ptr %msg, i32 %line, i32 %col) cold noreturn {
entry:
  %buf = alloca [256 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 256, ptr @.rt_fmt_err, i32 %line, i32 %col, ptr %msg)
  %n64 = sext i32 %n to i64
  %clamped = icmp sgt i64 %n64, 255
  %len = select i1 %clamped, i64 255, i64 %n64
  %w = call i64 @write(i32 2, ptr %buf, i64 %len)
  call void @up_write_stacktrace_stderr()
  call void @exit(i32 1)
  unreachable
}

define internal void @up_panic(ptr %msg, i32 %line, i32 %col) cold noreturn {
entry:
  call void @up_fail(ptr %msg, i32 %line, i32 %col)
  unreachable
}

define internal void @up_oom() cold noreturn {
entry:
  call void @up_fail(ptr @.rt_err_oom, i32 0, i32 0)
  unreachable
}

; === Scope helpers ===
define internal void @up_scope_add_slot(i32 %scope_id, i32 %slot_idx) {
entry:
  %scopes = load ptr, ptr @up_g_scopes
  %idx64 = zext i32 %scope_id to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %idx64
  %len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 1
  %cap_p = getelementptr %UpScope, ptr %sc, i32 0, i32 2
  %arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 0
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %try_compact, label %store
try_compact:
  %has_c = icmp ugt i64 %cap, 0
  br i1 %has_c, label %comp_init, label %grow
comp_init:
  %carr = load ptr, ptr %arr_p
  %cslots = load ptr, ptr @up_g_slots
  %ccnt = load i32, ptr @up_g_slot_count
  br label %comp_loop
comp_loop:
  %ci = phi i64 [ 0, %comp_init ], [ %ci_n, %comp_latch ]
  %cw = phi i64 [ 0, %comp_init ], [ %cw_n, %comp_latch ]
  %cdone = icmp uge i64 %ci, %len
  br i1 %cdone, label %comp_unmark_init, label %comp_body
comp_body:
  %cep = getelementptr i32, ptr %carr, i64 %ci
  %cidx = load i32, ptr %cep
  %cidx_m1 = sub i32 %cidx, 1
  %c_in = icmp ult i32 %cidx_m1, %ccnt
  br i1 %c_in, label %comp_chk, label %comp_drop
comp_chk:
  %c64 = zext i32 %cidx to i64
  %cs = getelementptr %UpSlot, ptr %cslots, i64 %c64
  %cal_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 5
  %cow_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 2
  %cal = load i8, ptr %cal_p
  %cow = load i32, ptr %cow_p
  %c_ok1 = icmp eq i8 %cal, 1
  %c_ok2 = icmp eq i32 %cow, %scope_id
  %c_keep = and i1 %c_ok1, %c_ok2
  br i1 %c_keep, label %comp_do_keep, label %comp_drop
comp_do_keep:
  store i8 3, ptr %cal_p
  %cwep = getelementptr i32, ptr %carr, i64 %cw
  store i32 %cidx, ptr %cwep
  %cw_inc = add i64 %cw, 1
  br label %comp_latch
comp_drop:
  br label %comp_latch
comp_latch:
  %cw_n = phi i64 [ %cw_inc, %comp_do_keep ], [ %cw, %comp_drop ]
  %ci_n = add i64 %ci, 1
  br label %comp_loop
comp_unmark_init:
  br label %comp_unmark
comp_unmark:
  %ui = phi i64 [ 0, %comp_unmark_init ], [ %ui_n, %comp_unmark_body ]
  %udone = icmp uge i64 %ui, %cw
  br i1 %udone, label %comp_done, label %comp_unmark_body
comp_unmark_body:
  %uep = getelementptr i32, ptr %carr, i64 %ui
  %uidx = load i32, ptr %uep
  %u64 = zext i32 %uidx to i64
  %us = getelementptr %UpSlot, ptr %cslots, i64 %u64
  %ual_p = getelementptr %UpSlot, ptr %us, i32 0, i32 5
  store i8 1, ptr %ual_p
  %ui_n = add i64 %ui, 1
  br label %comp_unmark
comp_done:
  store i64 %cw, ptr %len_p
  %cw2 = shl i64 %cw, 1
  %still_full = icmp uge i64 %cw2, %cap
  br i1 %still_full, label %grow, label %store
grow:
  %is0 = icmp eq i64 %cap, 0
  %dbl = shl i64 %cap, 1
  %ncap = select i1 %is0, i64 32, i64 %dbl
  %nbytes = shl i64 %ncap, 2
  %old_arr = load ptr, ptr %arr_p
  %new_arr = call ptr @realloc(ptr %old_arr, i64 %nbytes)
  %ok = icmp ne ptr %new_arr, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %new_arr, ptr %arr_p
  store i64 %ncap, ptr %cap_p
  br label %store
store:
  %arr = load ptr, ptr %arr_p
  %len_s = load i64, ptr %len_p
  %ep = getelementptr i32, ptr %arr, i64 %len_s
  store i32 %slot_idx, ptr %ep
  %nlen = add i64 %len_s, 1
  store i64 %nlen, ptr %len_p
  ret void
}

; === O(1) dynamic string ownership hash table ===
define internal i64 @up_ptr_hash(ptr %p) alwaysinline nounwind {
entry:
  %v0 = ptrtoint ptr %p to i64
  %s1 = lshr i64 %v0, 33
  %v1 = xor i64 %v0, %s1
  %v2 = mul i64 %v1, -49064778989728563
  %s2 = lshr i64 %v2, 33
  %v3 = xor i64 %v2, %s2
  ret i64 %v3
}

define internal void @up_strmap_rehash(i64 %new_cap) {
entry:
  %old = load ptr, ptr @up_g_strmap
  %ocap = load i64, ptr @up_g_strmap_cap
  %sz_p = getelementptr %UpStrEnt, ptr null, i32 1
  %esz = ptrtoint ptr %sz_p to i64
  %nt = call ptr @calloc(i64 %new_cap, i64 %esz)
  %ok = icmp ne ptr %nt, null
  br i1 %ok, label %ready, label %oom
oom:
  call void @up_oom()
  unreachable
ready:
  %mask = sub i64 %new_cap, 1
  %has_old = icmp ne ptr %old, null
  br i1 %has_old, label %loop, label %finish
loop:
  %i = phi i64 [ 0, %ready ], [ %i_n, %latch ]
  %live = phi i64 [ 0, %ready ], [ %live_n, %latch ]
  %done = icmp uge i64 %i, %ocap
  br i1 %done, label %free_old, label %body
body:
  %oe = getelementptr %UpStrEnt, ptr %old, i64 %i
  %kp = getelementptr %UpStrEnt, ptr %oe, i32 0, i32 0
  %k = load ptr, ptr %kp
  %ki = ptrtoint ptr %k to i64
  %is_live = icmp ugt i64 %ki, 1
  br i1 %is_live, label %ins, label %latch
ins:
  %lnp = getelementptr %UpStrEnt, ptr %oe, i32 0, i32 1
  %scp = getelementptr %UpStrEnt, ptr %oe, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %oe, i32 0, i32 3
  %ln = load i64, ptr %lnp
  %sc = load i32, ptr %scp
  %si = load i32, ptr %sip
  %h = call i64 @up_ptr_hash(ptr %k)
  %idx0 = and i64 %h, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %ins ], [ %idx_n, %probe_next ]
  %ne = getelementptr %UpStrEnt, ptr %nt, i64 %idx
  %nkp = getelementptr %UpStrEnt, ptr %ne, i32 0, i32 0
  %nk = load ptr, ptr %nkp
  %emp = icmp eq ptr %nk, null
  br i1 %emp, label %place, label %probe_next
probe_next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
place:
  %nlnp = getelementptr %UpStrEnt, ptr %ne, i32 0, i32 1
  %nscp = getelementptr %UpStrEnt, ptr %ne, i32 0, i32 2
  %nsip = getelementptr %UpStrEnt, ptr %ne, i32 0, i32 3
  store ptr %k, ptr %nkp
  store i64 %ln, ptr %nlnp
  store i32 %sc, ptr %nscp
  store i32 %si, ptr %nsip
  %live1 = add i64 %live, 1
  br label %latch
latch:
  %live_n = phi i64 [ %live, %body ], [ %live1, %place ]
  %i_n = add i64 %i, 1
  br label %loop
free_old:
  call void @free(ptr %old)
  br label %finish
finish:
  %final_live = phi i64 [ 0, %ready ], [ %live, %free_old ]
  store ptr %nt, ptr @up_g_strmap
  store i64 %new_cap, ptr @up_g_strmap_cap
  store i64 %final_live, ptr @up_g_strmap_used
  store i64 %final_live, ptr @up_g_strmap_live
  ret void
}

define internal void @up_strmap_put(ptr %p, i32 %sc, i32 %sidx) {
entry:
  %cap0 = load i64, ptr @up_g_strmap_cap
  %is0 = icmp eq i64 %cap0, 0
  br i1 %is0, label %init_tbl, label %chk_grow
init_tbl:
  call void @up_strmap_rehash(i64 512)
  br label %go
chk_grow:
  %used0 = load i64, ptr @up_g_strmap_used
  %u1 = add i64 %used0, 1
  %lhs = mul i64 %u1, 10
  %rhs = mul i64 %cap0, 7
  %need = icmp uge i64 %lhs, %rhs
  br i1 %need, label %do_grow, label %go
do_grow:
  %live0 = load i64, ptr @up_g_strmap_live
  %l2 = shl i64 %live0, 1
  %keep_cap = icmp ult i64 %l2, %cap0
  %dbl = shl i64 %cap0, 1
  %ncap = select i1 %keep_cap, i64 %cap0, i64 %dbl
  call void @up_strmap_rehash(i64 %ncap)
  br label %go
go:
  %tbl = load ptr, ptr @up_g_strmap
  %cap = load i64, ptr @up_g_strmap_cap
  %mask = sub i64 %cap, 1
  %h = call i64 @up_ptr_hash(ptr %p)
  %idx0 = and i64 %h, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %go ], [ %idx_n, %probe_next ]
  %tomb = phi i64 [ -1, %go ], [ %tomb_n, %probe_next ]
  %ent = getelementptr %UpStrEnt, ptr %tbl, i64 %idx
  %kp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 0
  %k = load ptr, ptr %kp
  %emp = icmp eq ptr %k, null
  br i1 %emp, label %ins_new, label %not_emp
not_emp:
  %eq = icmp eq ptr %k, %p
  br i1 %eq, label %upd, label %chk_tomb
chk_tomb:
  %ki = ptrtoint ptr %k to i64
  %is_t = icmp eq i64 %ki, 1
  %no_t = icmp eq i64 %tomb, -1
  %rec_t = and i1 %is_t, %no_t
  %t_upd = select i1 %rec_t, i64 %idx, i64 %tomb
  br label %probe_next
probe_next:
  %tomb_n = phi i64 [ %t_upd, %chk_tomb ]
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
upd:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  store i32 %sc, ptr %scp
  store i32 %sidx, ptr %sip
  ret void
ins_new:
  %use_t = icmp ne i64 %tomb, -1
  %didx = select i1 %use_t, i64 %tomb, i64 %idx
  %dent = getelementptr %UpStrEnt, ptr %tbl, i64 %didx
  %dkp = getelementptr %UpStrEnt, ptr %dent, i32 0, i32 0
  %dlnp = getelementptr %UpStrEnt, ptr %dent, i32 0, i32 1
  %dscp = getelementptr %UpStrEnt, ptr %dent, i32 0, i32 2
  %dsip = getelementptr %UpStrEnt, ptr %dent, i32 0, i32 3
  store ptr %p, ptr %dkp
  store i64 -1, ptr %dlnp
  store i32 %sc, ptr %dscp
  store i32 %sidx, ptr %dsip
  %lv = load i64, ptr @up_g_strmap_live
  %lv1 = add i64 %lv, 1
  store i64 %lv1, ptr @up_g_strmap_live
  br i1 %use_t, label %done, label %inc_u
inc_u:
  %us = load i64, ptr @up_g_strmap_used
  %us1 = add i64 %us, 1
  store i64 %us1, ptr @up_g_strmap_used
  br label %done
done:
  ret void
}

define internal ptr @up_strmap_find(ptr %p) inlinehint {
entry:
  %tbl = load ptr, ptr @up_g_strmap
  %cap = load i64, ptr @up_g_strmap_cap
  %z = icmp eq ptr %tbl, null
  br i1 %z, label %miss, label %go
go:
  %mask = sub i64 %cap, 1
  %h = call i64 @up_ptr_hash(ptr %p)
  %idx0 = and i64 %h, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %go ], [ %idx_n, %next ]
  %ent = getelementptr %UpStrEnt, ptr %tbl, i64 %idx
  %kp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 0
  %k = load ptr, ptr %kp
  %emp = icmp eq ptr %k, null
  br i1 %emp, label %miss, label %chk
chk:
  %eq = icmp eq ptr %k, %p
  br i1 %eq, label %hit, label %next
next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
hit:
  ret ptr %ent
miss:
  ret ptr null
}

define internal void @up_strmap_del(ptr %p) inlinehint {
entry:
  %ent = call ptr @up_strmap_find(ptr %p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %do_del
do_del:
  %kp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 0
  %tomb = inttoptr i64 1 to ptr
  store ptr %tomb, ptr %kp
  %lv = load i64, ptr @up_g_strmap_live
  %lv1 = sub i64 %lv, 1
  store i64 %lv1, ptr @up_g_strmap_live
  br label %done
done:
  ret void
}

define internal void @up_scope_add_str(i32 %scope_id, ptr %str_ptr) {
entry:
  %scopes = load ptr, ptr @up_g_scopes
  %idx64 = zext i32 %scope_id to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %idx64
  %arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  %len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %cap_p = getelementptr %UpScope, ptr %sc, i32 0, i32 5
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %store
grow:
  %is0 = icmp eq i64 %cap, 0
  %dbl = shl i64 %cap, 1
  %ncap = select i1 %is0, i64 16, i64 %dbl
  %nbytes = shl i64 %ncap, 3
  %old_arr = load ptr, ptr %arr_p
  %new_arr = call ptr @realloc(ptr %old_arr, i64 %nbytes)
  %ok = icmp ne ptr %new_arr, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %new_arr, ptr %arr_p
  store i64 %ncap, ptr %cap_p
  br label %store
store:
  %arr = load ptr, ptr %arr_p
  %ep = getelementptr ptr, ptr %arr, i64 %len
  store ptr %str_ptr, ptr %ep
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %len_p
  %len32 = trunc i64 %len to i32
  call void @up_strmap_put(ptr %str_ptr, i32 %scope_id, i32 %len32)
  ret void
}

define internal void @up_scope_add_task(i32 %scope_id, ptr %task_ptr) {
entry:
  %scopes = load ptr, ptr @up_g_scopes
  %idx64 = zext i32 %scope_id to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %idx64
  %arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 6
  %len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 7
  %cap_p = getelementptr %UpScope, ptr %sc, i32 0, i32 8
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %try_compact, label %store
try_compact:
  %has_c = icmp ugt i64 %cap, 0
  br i1 %has_c, label %comp_init, label %grow
comp_init:
  %carr = load ptr, ptr %arr_p
  br label %comp_loop
comp_loop:
  %ci = phi i64 [ 0, %comp_init ], [ %ci_n, %comp_latch ]
  %cw = phi i64 [ 0, %comp_init ], [ %cw_n, %comp_latch ]
  %cdone = icmp uge i64 %ci, %len
  br i1 %cdone, label %comp_done, label %comp_body
comp_body:
  %cep = getelementptr ptr, ptr %carr, i64 %ci
  %ctp = load ptr, ptr %cep
  %is_null = icmp eq ptr %ctp, null
  br i1 %is_null, label %comp_drop_null, label %comp_chk
comp_chk:
  %cjp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 1
  %cj = load i8, ptr %cjp
  %is_j1 = icmp eq i8 %cj, 1
  br i1 %is_j1, label %comp_reap, label %comp_keep
comp_reap:
  call void @up_flow_free_payload(ptr %ctp)
  call void @free(ptr %ctp)
  br label %comp_latch
comp_drop_null:
  br label %comp_latch
comp_keep:
  %cwep = getelementptr ptr, ptr %carr, i64 %cw
  store ptr %ctp, ptr %cwep
  %cw_inc = add i64 %cw, 1
  br label %comp_latch
comp_latch:
  %cw_n = phi i64 [ %cw, %comp_reap ], [ %cw, %comp_drop_null ], [ %cw_inc, %comp_keep ]
  %ci_n = add i64 %ci, 1
  br label %comp_loop
comp_done:
  store i64 %cw, ptr %len_p
  %still = icmp uge i64 %cw, %cap
  br i1 %still, label %grow, label %store
grow:
  %is0 = icmp eq i64 %cap, 0
  %dbl = shl i64 %cap, 1
  %ncap = select i1 %is0, i64 8, i64 %dbl
  %nbytes = shl i64 %ncap, 3
  %old_arr = load ptr, ptr %arr_p
  %new_arr = call ptr @realloc(ptr %old_arr, i64 %nbytes)
  %ok = icmp ne ptr %new_arr, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %new_arr, ptr %arr_p
  store i64 %ncap, ptr %cap_p
  br label %store
store:
  %arr = load ptr, ptr %arr_p
  %cur_len = load i64, ptr %len_p
  %ep = getelementptr ptr, ptr %arr, i64 %cur_len
  store ptr %task_ptr, ptr %ep
  %nlen = add i64 %cur_len, 1
  store i64 %nlen, ptr %len_p
  ret void
}

define internal i32 @up_scope_enter() alwaysinline {
entry:
  %top = load i32, ptr @up_g_scope_top
  %next = add i32 %top, 1
  %cap = load i32, ptr @up_g_scope_cap
  %need = icmp uge i32 %next, %cap
  br i1 %need, label %grow, label %ready
grow:
  %is0 = icmp eq i32 %cap, 0
  %dbl = shl i32 %cap, 1
  %ncap0 = select i1 %is0, i32 64, i32 %dbl
  %too_small = icmp ule i32 %ncap0, %next
  %next16 = add i32 %next, 16
  %ncap = select i1 %too_small, i32 %next16, i32 %ncap0
  %sz_ptr = getelementptr %UpScope, ptr null, i32 1
  %sz = ptrtoint ptr %sz_ptr to i64
  %ncap64 = zext i32 %ncap to i64
  %bytes = mul i64 %ncap64, %sz
  %old = load ptr, ptr @up_g_scopes
  %ns = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %ns, null
  br i1 %ok, label %init_loop_pre, label %oom
oom:
  call void @up_oom()
  unreachable
init_loop_pre:
  store ptr %ns, ptr @up_g_scopes
  store i32 %ncap, ptr @up_g_scope_cap
  br label %init_loop
init_loop:
  %i = phi i32 [ %cap, %init_loop_pre ], [ %i_next, %init_body ]
  %done = icmp uge i32 %i, %ncap
  br i1 %done, label %ready, label %init_body
init_body:
  %i64 = zext i32 %i to i64
  %ep = getelementptr %UpScope, ptr %ns, i64 %i64
  store %UpScope zeroinitializer, ptr %ep
  %i_next = add i32 %i, 1
  br label %init_loop
ready:
  store i32 %next, ptr @up_g_scope_top
  %scopes = load ptr, ptr @up_g_scopes
  %n64 = zext i32 %next to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %n64
  %sl = getelementptr %UpScope, ptr %sc, i32 0, i32 1
  %stl = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %tl = getelementptr %UpScope, ptr %sc, i32 0, i32 7
  store i64 0, ptr %sl
  store i64 0, ptr %stl
  store i64 0, ptr %tl
  ret i32 %next
}

define internal i32 @up_scope_current() alwaysinline {
entry:
  %top = load i32, ptr @up_g_scope_top
  ret i32 %top
}

define internal i32 @up_scope_parent(i32 %scope_id) alwaysinline {
entry:
  %le1 = icmp ule i32 %scope_id, 1
  %sub = sub i32 %scope_id, 1
  %res = select i1 %le1, i32 1, i32 %sub
  ret i32 %res
}

; === Destroy slot (runs deinit, bumps generation, recycles slot, cascades unique children) ===
define internal void @up_collect_unique_cb(i64 %h, ptr %ctx) {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %oob0 = icmp eq i32 %idx, 0
  %oob1 = icmp ugt i32 %idx, %cnt
  %excl_p = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 3
  %excl = load i32, ptr %excl_p
  %isexcl = icmp eq i32 %idx, %excl
  %bad0 = or i1 %oob0, %oob1
  %bad = or i1 %bad0, %isexcl
  br i1 %bad, label %done, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %alive_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %dest_p  = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %uniq_p  = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %gen_p   = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %alive_p
  %ds = load i8, ptr %dest_p
  %uq = load i8, ptr %uniq_p
  %sg = load i32, ptr %gen_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i8 %ds, 0
  %c3 = icmp ne i8 %uq, 0
  %c4 = icmp eq i32 %sg, %gen
  %a1 = and i1 %c1, %c2
  %a2 = and i1 %c3, %c4
  %ok = and i1 %a1, %a2
  br i1 %ok, label %append, label %done
append:
  %items_p = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 0
  %len_p   = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 1
  %cap_p   = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 2
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %store
grow:
  %z = icmp eq i64 %cap, 0
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 8, i64 %d
  %nbytes = shl i64 %ncap, 2
  %old = load ptr, ptr %items_p
  %ni = call ptr @realloc(ptr %old, i64 %nbytes)
  %mok = icmp ne ptr %ni, null
  br i1 %mok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %ni, ptr %items_p
  store i64 %ncap, ptr %cap_p
  br label %store
store:
  %items = load ptr, ptr %items_p
  %ep = getelementptr i32, ptr %items, i64 %len
  store i32 %idx, ptr %ep
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %len_p
  br label %done
done:
  ret void
}

define internal void @up_noop_str_cb(ptr %s, ptr %ctx) {
entry:
  ret void
}

define internal void @up_str_free_owned(ptr %old_p, i32 %target_scope) inlinehint {
entry:
  %o0 = icmp eq ptr %old_p, null
  %t0 = icmp eq i32 %target_scope, 0
  %skip = or i1 %o0, %t0
  br i1 %skip, label %done, label %lookup
lookup:
  %ent = call ptr @up_strmap_find(ptr %old_p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %inspect
inspect:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %osc = load i32, ptr %scp
  %oraw = load i32, ptr %sip
  %is_uniq = icmp sge i32 %oraw, 0
  %same_sc = icmp eq i32 %osc, %target_scope
  %ok = and i1 %is_uniq, %same_sc
  br i1 %ok, label %do_free, label %done
do_free:
  %oidx = zext i32 %oraw to i64
  %scopes = load ptr, ptr @up_g_scopes
  %osc64 = zext i32 %osc to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %osc64
  %rlen_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %rarr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  %rlen = load i64, ptr %rlen_p
  %rarr = load ptr, ptr %rarr_p
  %last = sub i64 %rlen, 1
  store i64 %last, ptr %rlen_p
  %need_swap = icmp ult i64 %oidx, %last
  br i1 %need_swap, label %do_swap, label %del_free
do_swap:
  %last_p = getelementptr ptr, ptr %rarr, i64 %last
  %last_v = load ptr, ptr %last_p
  %ep = getelementptr ptr, ptr %rarr, i64 %oidx
  store ptr %last_v, ptr %ep
  %lent = call ptr @up_strmap_find(ptr %last_v)
  %lhas = icmp ne ptr %lent, null
  br i1 %lhas, label %swap_upd, label %del_free
swap_upd:
  %lsip = getelementptr %UpStrEnt, ptr %lent, i32 0, i32 3
  %lraw = load i32, ptr %lsip
  %lsh = and i32 %lraw, -2147483648
  %lnew = or i32 %oraw, %lsh
  store i32 %lnew, ptr %lsip
  br label %del_free
del_free:
  call void @up_strmap_del(ptr %old_p)
  call void @free(ptr %old_p)
  br label %done
done:
  ret void
}

define internal void @up_collect_unique_str_cb(ptr %s, ptr %ctx) {
entry:
  %is0 = icmp eq ptr %s, null
  br i1 %is0, label %done, label %chk
chk:
  %ent = call ptr @up_strmap_find(ptr %s)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %inspect
inspect:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %osc = load i32, ptr %scp
  %oraw = load i32, ptr %sip
  %owp = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 4
  %ow = load i32, ptr %owp
  %is_uniq = icmp sge i32 %oraw, 0
  %same_ow = icmp eq i32 %osc, %ow
  %ok = and i1 %is_uniq, %same_ow
  br i1 %ok, label %append, label %done
append:
  %slen_p = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 7
  %slen = load i64, ptr %slen_p
  %use_inl = icmp ult i64 %slen, 4
  br i1 %use_inl, label %store_inl, label %store_heap
store_inl:
  %inlp = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 5, i64 %slen
  store ptr %s, ptr %inlp
  %slen_n1 = add i64 %slen, 1
  store i64 %slen_n1, ptr %slen_p
  ret void
store_heap:
  %hidx = sub i64 %slen, 4
  %sitems_p = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 6
  %scap_p = getelementptr %UpCollectCtx, ptr %ctx, i32 0, i32 8
  %scap = load i64, ptr %scap_p
  %need = icmp uge i64 %hidx, %scap
  br i1 %need, label %sgrow, label %sstore
sgrow:
  %sz0 = icmp eq i64 %scap, 0
  %sdbl = shl i64 %scap, 1
  %nscap = select i1 %sz0, i64 8, i64 %sdbl
  %nsbytes = shl i64 %nscap, 3
  %sold = load ptr, ptr %sitems_p
  %sni = call ptr @realloc(ptr %sold, i64 %nsbytes)
  %smok = icmp ne ptr %sni, null
  br i1 %smok, label %sgrow_ok, label %soom
soom:
  call void @up_oom()
  unreachable
sgrow_ok:
  store ptr %sni, ptr %sitems_p
  store i64 %nscap, ptr %scap_p
  br label %sstore
sstore:
  %sitems = load ptr, ptr %sitems_p
  %sep = getelementptr ptr, ptr %sitems, i64 %hidx
  store ptr %s, ptr %sep
  %slen_n2 = add i64 %slen, 1
  store i64 %slen_n2, ptr %slen_p
  br label %done
done:
  ret void
}

define internal void @up_destroy_slot(i32 %idx, i1 %cascade, i32 %exclude_slot) {
entry:
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %check
check:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %alive_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %dest_p  = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %al = load i8, ptr %alive_p
  %ds = load i8, ptr %dest_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i8 %ds, 0
  %live = and i1 %c1, %c2
  br i1 %live, label %run_deinit_check, label %done
run_deinit_check:
  store i8 1, ptr %dest_p
  %p_ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %p_ow = load i32, ptr %p_ow_p
  %cctx = alloca %UpCollectCtx, align 8
  %di_p = getelementptr %UpSlot, ptr %s, i32 0, i32 9
  %di = load i32, ptr %di_p
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  br i1 %cascade, label %check_visit, label %deinit_check
check_visit:
  %visit_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %visit = load ptr, ptr %visit_p
  %pay_p = getelementptr %UpSlot, ptr %s, i32 0, i32 0
  %pay = load ptr, ptr %pay_p
  %has_v = icmp ne ptr %visit, null
  %has_p = icmp ne ptr %pay, null
  %do_c_v = and i1 %has_v, %has_p
  br i1 %do_c_v, label %do_collect, label %deinit_check
do_collect:
  store %UpCollectCtx zeroinitializer, ptr %cctx
  %excl_p = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 3
  store i32 %exclude_slot, ptr %excl_p
  %ow_cp = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 4
  store i32 %p_ow, ptr %ow_cp
  call void %visit(ptr %pay, ptr @up_collect_unique_cb, ptr @up_collect_unique_str_cb, ptr %cctx)
  br label %deinit_check
deinit_check:
  %do_c = phi i1 [ false, %run_deinit_check ], [ false, %check_visit ], [ true, %do_collect ]
  ; Re-fetch slot pointer before calling deinit
  %slots2 = load ptr, ptr @up_g_slots
  %s2 = getelementptr %UpSlot, ptr %slots2, i64 %i64
  %deinit_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 1
  %deinit = load ptr, ptr %deinit_p
  %has_deinit = icmp ne ptr %deinit, null
  br i1 %has_deinit, label %call_deinit, label %teardown
call_deinit:
  %gen_p0 = getelementptr %UpSlot, ptr %s2, i32 0, i32 1
  %gen0 = load i32, ptr %gen_p0
  %gen0_64 = zext i32 %gen0 to i64
  %gen_hi = shl i64 %gen0_64, 32
  %h = or i64 %gen_hi, %i64
  call void %deinit(i64 %h)
  br label %teardown
teardown:
  %slots3 = load ptr, ptr @up_g_slots
  %s3 = getelementptr %UpSlot, ptr %slots3, i64 %i64
  %al3_p = getelementptr %UpSlot, ptr %s3, i32 0, i32 5
  %ds3_p = getelementptr %UpSlot, ptr %s3, i32 0, i32 6
  %gn3_p = getelementptr %UpSlot, ptr %s3, i32 0, i32 1
  %py3_p = getelementptr %UpSlot, ptr %s3, i32 0, i32 0
  %sb3_p = getelementptr %UpSlot, ptr %s3, i32 0, i32 8
  store i8 0, ptr %al3_p
  store i8 0, ptr %ds3_p
  %g_old = load i32, ptr %gn3_p
  %g_low = and i32 %g_old, 2147483647
  %g_inc = add i32 %g_low, 1
  %g_msk = and i32 %g_inc, 2147483647
  %g_is0 = icmp eq i32 %g_msk, 0
  %g_new = select i1 %g_is0, i32 1, i32 %g_msk
  store i32 %g_new, ptr %gn3_p
  %py3 = load ptr, ptr %py3_p
  %is_sb = load i8, ptr %sb3_p
  %is_sb16 = icmp eq i8 %is_sb, 2
  br i1 %is_sb16, label %free_slab16, label %check_sb32
free_slab16:
  %old_hd16 = load ptr, ptr @up_g_slab16_free
  store ptr %old_hd16, ptr %py3
  store ptr %py3, ptr @up_g_slab16_free
  br label %free_done
check_sb32:
  %use_sb = icmp ne i8 %is_sb, 0
  br i1 %use_sb, label %free_slab, label %free_heap
free_slab:
  %old_hd = load ptr, ptr @up_g_slab_free
  store ptr %old_hd, ptr %py3
  store ptr %py3, ptr @up_g_slab_free
  br label %free_done
free_heap:
  call void @free(ptr %py3)
  br label %free_done
free_done:
  store i8 0, ptr %sb3_p
  store ptr null, ptr %py3_p
  %lv = load i64, ptr @up_g_live
  %lv2 = sub i64 %lv, 1
  store i64 %lv2, ptr @up_g_live
  %fr = load i64, ptr @up_g_freed
  %fr2 = add i64 %fr, 1
  store i64 %fr2, ptr @up_g_freed
  ; Push idx to freelist
  %flen = load i64, ptr @up_g_free_len
  %fcap = load i64, ptr @up_g_free_cap
  %fneed = icmp uge i64 %flen, %fcap
  br i1 %fneed, label %fgrow, label %fpush
fgrow:
  %fz = icmp eq i64 %fcap, 0
  %fd = shl i64 %fcap, 1
  %fncap = select i1 %fz, i64 64, i64 %fd
  %fbytes = shl i64 %fncap, 2
  %fold = load ptr, ptr @up_g_free_slots
  %fnew = call ptr @realloc(ptr %fold, i64 %fbytes)
  %fok = icmp ne ptr %fnew, null
  br i1 %fok, label %fgrow_ok, label %foom
foom:
  call void @up_oom()
  unreachable
fgrow_ok:
  store ptr %fnew, ptr @up_g_free_slots
  store i64 %fncap, ptr @up_g_free_cap
  br label %fpush
fpush:
  %farr = load ptr, ptr @up_g_free_slots
  %fep = getelementptr i32, ptr %farr, i64 %flen
  store i32 %idx, ptr %fep
  %flen2 = add i64 %flen, 1
  store i64 %flen2, ptr @up_g_free_len
  ; Cascade unique children only when collected
  br i1 %do_c, label %cascade_start, label %done
cascade_start:
  %cslen_p = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 7
  %cslen = load i64, ptr %cslen_p
  %has_cs = icmp ugt i64 %cslen, 0
  br i1 %has_cs, label %cstr_init, label %chandle_init
cstr_init:
  %csitems_p = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 6
  %csitems = load ptr, ptr %csitems_p
  br label %cstr_loop
cstr_loop:
  %csi = phi i64 [ 0, %cstr_init ], [ %csi_next, %cstr_latch ]
  %csdone = icmp uge i64 %csi, %cslen
  br i1 %csdone, label %cstr_free, label %cstr_body
cstr_body:
  %cs_in = icmp ult i64 %csi, 4
  br i1 %cs_in, label %cstr_inl, label %cstr_heap
cstr_inl:
  %cs_ip = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 5, i64 %csi
  %cs_iv = load ptr, ptr %cs_ip
  br label %cstr_do
cstr_heap:
  %cs_hi = sub i64 %csi, 4
  %cs_hp = getelementptr ptr, ptr %csitems, i64 %cs_hi
  %cs_hv = load ptr, ptr %cs_hp
  br label %cstr_do
cstr_do:
  %cs_p = phi ptr [ %cs_iv, %cstr_inl ], [ %cs_hv, %cstr_heap ]
  call void @up_str_free_owned(ptr %cs_p, i32 %p_ow)
  br label %cstr_latch
cstr_latch:
  %csi_next = add i64 %csi, 1
  br label %cstr_loop
cstr_free:
  %has_csbuf = icmp ne ptr %csitems, null
  br i1 %has_csbuf, label %cstr_free_do, label %chandle_init
cstr_free_do:
  call void @free(ptr %csitems)
  br label %chandle_init
chandle_init:
  %clen_p = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 1
  %citems_p = getelementptr %UpCollectCtx, ptr %cctx, i32 0, i32 0
  %clen = load i64, ptr %clen_p
  %citems = load ptr, ptr %citems_p
  br label %cloop
cloop:
  %ci = phi i64 [ 0, %chandle_init ], [ %ci_next, %cloop_latch ]
  %cdone = icmp uge i64 %ci, %clen
  br i1 %cdone, label %cfree, label %cbody
cbody:
  %cip = getelementptr i32, ptr %citems, i64 %ci
  %cidx = load i32, ptr %cip
  %cskip = icmp eq i32 %cidx, %exclude_slot
  br i1 %cskip, label %cloop_latch, label %ccheck
ccheck:
  %cslots = load ptr, ptr @up_g_slots
  %cidx64 = zext i32 %cidx to i64
  %cs = getelementptr %UpSlot, ptr %cslots, i64 %cidx64
  %cal_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 5
  %cuq_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 7
  %cal = load i8, ptr %cal_p
  %cuq = load i8, ptr %cuq_p
  %c_ok1 = icmp ne i8 %cal, 0
  %c_ok2 = icmp ne i8 %cuq, 0
  %c_ok = and i1 %c_ok1, %c_ok2
  br i1 %c_ok, label %cdestroy, label %cloop_latch
cdestroy:
  call void @up_destroy_slot(i32 %cidx, i1 true, i32 %exclude_slot)
  br label %cloop_latch
cloop_latch:
  %ci_next = add i64 %ci, 1
  br label %cloop
cfree:
  call void @free(ptr %citems)
  br label %done
done:
  ret void
}

; === Task join & completion helpers ===
define internal void @up_flow_free_payload(ptr %box) {
entry:
  %rkp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 5
  %rk = load i8, ptr %rkp
  %is_str = icmp eq i8 %rk, 1
  br i1 %is_str, label %free_str, label %chk_em
free_str:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %r64 = load i64, ptr %rp
  %rawp = inttoptr i64 %r64 to ptr
  %nz = icmp ne ptr %rawp, null
  br i1 %nz, label %do_fstr, label %clr_str
do_fstr:
  call void @free(ptr %rawp)
  br label %clr_str
clr_str:
  store i64 0, ptr %rp
  store i8 0, ptr %rkp
  br label %chk_em
chk_em:
  %emp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 4
  %em = load ptr, ptr %emp
  %hem = icmp ne ptr %em, null
  br i1 %hem, label %do_fem, label %done
do_fem:
  call void @free(ptr %em)
  store ptr null, ptr %emp
  br label %done
done:
  ret void
}

define internal void @up_scope_untrack_task(ptr %task_ptr) {
entry:
  %top = load i32, ptr @up_g_scope_top
  %scopes = load ptr, ptr @up_g_scopes
  %z = icmp eq ptr %scopes, null
  br i1 %z, label %done, label %sloop
sloop:
  %si = phi i32 [ %top, %entry ], [ %si_dec, %snext ]
  %s0 = icmp eq i32 %si, 0
  br i1 %s0, label %done, label %sbody
sbody:
  %s64 = zext i32 %si to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %s64
  %arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 6
  %len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 7
  %len = load i64, ptr %len_p
  %has_t = icmp ugt i64 %len, 0
  br i1 %has_t, label %tinit, label %snext
tinit:
  %arr = load ptr, ptr %arr_p
  br label %tloop
tloop:
  %ti = phi i64 [ %len, %tinit ], [ %ti_dec, %tloop_cont ]
  %t0 = icmp eq i64 %ti, 0
  br i1 %t0, label %snext, label %tbody
tbody:
  %ti_dec = sub i64 %ti, 1
  %ep = getelementptr ptr, ptr %arr, i64 %ti_dec
  %tp = load ptr, ptr %ep
  %eq = icmp eq ptr %tp, %task_ptr
  br i1 %eq, label %found, label %tloop_cont
tloop_cont:
  br label %tloop
found:
  store ptr null, ptr %ep
  %last_idx = sub i64 %len, 1
  %is_tail = icmp eq i64 %ti_dec, %last_idx
  br i1 %is_tail, label %shrink_tail, label %done
shrink_tail:
  store i64 %ti_dec, ptr %len_p
  br label %done
snext:
  %si_dec = sub i32 %si, 1
  br label %sloop
done:
  ret void
}

define internal i1 @up_task_is_done(ptr %task_base) inlinehint {
entry:
  %cp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 2
  %c = load atomic i8, ptr %cp acquire, align 1
  %b0 = and i8 %c, 1
  %done = icmp ne i8 %b0, 0
  ret i1 %done
}

define internal void @up_task_mark_done(ptr %task_base) inlinehint {
entry:
  %cp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 2
  %prev = atomicrmw or ptr %cp, i8 1 acq_rel, align 1
  %det = and i8 %prev, 2
  %was_det = icmp ne i8 %det, 0
  br i1 %was_det, label %on_det, label %done
on_det:
  call void @up_flow_free_payload(ptr %task_base)
  call void @free(ptr %task_base)
  br label %done
done:
  ret void
}

define internal void @up_flow_fail_throw(ptr %msg, i32 %line, i32 %col) noreturn {
entry:
  %act = load i8, ptr @up_g_err_active
  %caught = icmp ne i8 %act, 0
  br i1 %caught, label %do_jmp, label %fatal
do_jmp:
  %n = call i64 @strlen(ptr %msg)
  %n1 = add i64 %n, 1
  %dup = call ptr @malloc(i64 %n1)
  %m = call ptr @memcpy(ptr %dup, ptr %msg, i64 %n1)
  store ptr %dup, ptr @up_g_err_msg
  store i8 0, ptr @up_g_err_active
  call void @_longjmp(ptr @up_g_err_jmp, i32 1)
  unreachable
fatal:
  call void @up_fail(ptr %msg, i32 %line, i32 %col)
  unreachable
}

define internal ptr @up_flow_err_jmp_ptr() alwaysinline nounwind {
entry:
  ret ptr @up_g_err_jmp
}

define internal void @up_flow_err_set_active(i8 %v) alwaysinline nounwind {
entry:
  store i8 %v, ptr @up_g_err_active
  ret void
}

define internal ptr @up_flow_err_take_msg() alwaysinline nounwind {
entry:
  %p = load ptr, ptr @up_g_err_msg
  store ptr null, ptr @up_g_err_msg
  ret ptr %p
}

define internal void @up_flow_set_err(ptr %task_base, ptr %err_msg) nounwind {
entry:
  %fp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 3
  %mp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 4
  store i8 1, ptr %fp
  store ptr %err_msg, ptr %mp
  ret void
}

define internal i1 @up_flow_is_err(ptr %task_base) {
entry:
  call void @up_task_join_group(ptr %task_base)
  %fp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 3
  %f = load i8, ptr %fp
  %r = icmp ne i8 %f, 0
  ret i1 %r
}

define internal ptr @up_flow_error_str(ptr %task_base) {
entry:
  call void @up_task_join_group(ptr %task_base)
  %mp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 4
  %m = load ptr, ptr %mp
  %null = icmp eq ptr %m, null
  br i1 %null, label %empty, label %copy
empty:
  ret ptr @.rt_str_empty
copy:
  %n = call i64 @strlen(ptr %m)
  %out = call ptr @up_str_alloc(i64 %n)
  %n1 = add i64 %n, 1
  %cp = call ptr @memcpy(ptr %out, ptr %m, i64 %n1)
  ret ptr %out
}

define internal void @up_flow_assert_ok(ptr %task_base, i32 %line, i32 %col) {
entry:
  %fp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 3
  %f = load i8, ptr %fp
  %is_err = icmp ne i8 %f, 0
  br i1 %is_err, label %fail, label %ok
fail:
  %mp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 4
  %m = load ptr, ptr %mp
  %null = icmp eq ptr %m, null
  %msg = select i1 %null, ptr @.rt_err_task_dbl, ptr %m
  call void @up_throw_code_msg(i64 -1, ptr %msg, i32 %line, i32 %col)
  unreachable
ok:
  ret void
}

define internal ptr @up_flow_make_ready(i32 %scope_id, i64 %ret_bits) {
entry:
  %sz_p = getelementptr %UpFlowBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 2
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  store i8 2, ptr %jp
  store i8 1, ptr %cp
  store i64 %ret_bits, ptr %rp
  call void @up_scope_add_task(i32 %scope_id, ptr %box)
  ret ptr %box
}

define internal ptr @up_flow_make_err(i32 %scope_id, ptr %err_msg) {
entry:
  %sz_p = getelementptr %UpFlowBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 2
  %fp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 3
  %mp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 4
  store i8 2, ptr %jp
  store i8 1, ptr %cp
  store i8 1, ptr %fp
  %has = icmp ne ptr %err_msg, null
  br i1 %has, label %dup, label %reg
dup:
  %n = call i64 @strlen(ptr %err_msg)
  %n1 = add i64 %n, 1
  %d = call ptr @malloc(i64 %n1)
  %m = call ptr @memcpy(ptr %d, ptr %err_msg, i64 %n1)
  store ptr %d, ptr %mp
  br label %reg
reg:
  call void @up_scope_add_task(i32 %scope_id, ptr %box)
  ret ptr %box
}

define internal void @up_flow_detach(ptr %task_base) {
entry:
  call void @up_scope_untrack_task(ptr %task_base)
  %jp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %j = load i8, ptr %jp
  %is_th = icmp eq i8 %j, 0
  br i1 %is_th, label %do_det, label %chk_aio
do_det:
  %tid_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 0
  %tid = load i64, ptr %tid_p
  %rc = call i32 @pthread_detach(i64 %tid)
  store i8 5, ptr %jp
  %cp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 2
  %prev = atomicrmw or ptr %cp, i8 2 acq_rel, align 1
  %b0 = and i8 %prev, 1
  %was_done = icmp ne i8 %b0, 0
  br i1 %was_done, label %caller_free, label %done
caller_free:
  call void @up_flow_free_payload(ptr %task_base)
  call void @free(ptr %task_base)
  br label %done
chk_aio:
  %is_w = icmp eq i8 %j, 3
  %is_r = icmp eq i8 %j, 4
  %is_aio = or i1 %is_w, %is_r
  br i1 %is_aio, label %do_aio, label %done
do_aio:
  call void @up_asyncio_complete(ptr %task_base)
  call void @up_flow_free_payload(ptr %task_base)
  call void @free(ptr %task_base)
  br label %done
done:
  ret void
}

define internal void @up_flow_discard(ptr %task_base) {
entry:
  call void @up_task_join_group(ptr %task_base)
  call void @up_flow_free_payload(ptr %task_base)
  %jp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  store i8 1, ptr %jp
  ret void
}

define internal void @up_task_join_group(ptr %task_base) {
entry:
  %joined_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %joined = load i8, ptr %joined_p
  %need = icmp eq i8 %joined, 0
  br i1 %need, label %do_join, label %chk_aio
do_join:
  %tid_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 0
  %tid = load i64, ptr %tid_p
  %rc = call i32 @pthread_join(i64 %tid, ptr null)
  store i8 2, ptr %joined_p
  br label %done
chk_aio:
  %is_w = icmp eq i8 %joined, 3
  %is_r = icmp eq i8 %joined, 4
  %is_aio = or i1 %is_w, %is_r
  br i1 %is_aio, label %do_aio, label %done
do_aio:
  call void @up_asyncio_complete(ptr %task_base)
  store i8 2, ptr %joined_p
  br label %done
done:
  ret void
}

define internal void @up_task_join_base(ptr %task_base, i32 %line, i32 %col) {
entry:
  %joined_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %joined = load i8, ptr %joined_p
  %is_consumed = icmp eq i8 %joined, 1
  br i1 %is_consumed, label %err, label %check_group
err:
  call void @up_fail(ptr @.rt_err_task_dbl, i32 %line, i32 %col)
  unreachable
check_group:
  %is_grp = icmp eq i8 %joined, 2
  %is_det = icmp eq i8 %joined, 5
  %skip = or i1 %is_grp, %is_det
  br i1 %skip, label %mark_consumed, label %check_aio
check_aio:
  %is_w = icmp eq i8 %joined, 3
  %is_r = icmp eq i8 %joined, 4
  %is_aio = or i1 %is_w, %is_r
  br i1 %is_aio, label %do_aio, label %do_join
do_aio:
  call void @up_asyncio_complete(ptr %task_base)
  br label %mark_consumed
do_join:
  %tid_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 0
  %tid = load i64, ptr %tid_p
  %rc = call i32 @pthread_join(i64 %tid, ptr null)
  br label %mark_consumed
mark_consumed:
  store i8 1, ptr %joined_p
  ret void
}

; === Scope exit (structured task join -> LIFO slot teardown -> string free) ===
define internal void @up_scope_exit(i32 %scope_id) {
entry:
  %z = icmp eq i32 %scope_id, 0
  br i1 %z, label %done, label %outer_cond
outer_cond:
  %top = load i32, ptr @up_g_scope_top
  %more = icmp uge i32 %top, %scope_id
  br i1 %more, label %outer_body, label %done
outer_body:
  %scopes = load ptr, ptr @up_g_scopes
  %top64 = zext i32 %top to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %top64
  ; 1. Join any bare structured tasks spawned in this scope
  %tlen_p = getelementptr %UpScope, ptr %sc, i32 0, i32 7
  %tlen = load i64, ptr %tlen_p
  br label %tloop
tloop:
  %ti = phi i64 [ 0, %outer_body ], [ %ti_next, %tlatch ]
  %tdone = icmp uge i64 %ti, %tlen
  br i1 %tdone, label %slots_pre, label %tbody
tbody:
  %scopes_t = load ptr, ptr @up_g_scopes
  %sc_t = getelementptr %UpScope, ptr %scopes_t, i64 %top64
  %tarr_p = getelementptr %UpScope, ptr %sc_t, i32 0, i32 6
  %tarr = load ptr, ptr %tarr_p
  %tp_p = getelementptr ptr, ptr %tarr, i64 %ti
  %tp = load ptr, ptr %tp_p
  %tp_null = icmp eq ptr %tp, null
  br i1 %tp_null, label %tlatch, label %tbody_nn
tbody_nn:
  %j_p = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 1
  %j = load i8, ptr %j_p
  %is_det = icmp eq i8 %j, 5
  br i1 %is_det, label %tlatch, label %chk_tj
chk_tj:
  %need_j0 = icmp eq i8 %j, 0
  %need_j3 = icmp eq i8 %j, 3
  %need_j4 = icmp eq i8 %j, 4
  %need_j34 = or i1 %need_j3, %need_j4
  %need_j = or i1 %need_j0, %need_j34
  br i1 %need_j, label %do_tj, label %tfree
do_tj:
  call void @up_task_join_base(ptr %tp, i32 0, i32 0)
  br label %tfree
tfree:
  %rkp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 5
  %rk = load i8, ptr %rkp
  %has_rs = icmp eq i8 %rk, 1
  br i1 %has_rs, label %tfree_str, label %tfree_err
tfree_str:
  %rrp = getelementptr %UpFlowBox, ptr %tp, i32 0, i32 1
  %rr64 = load i64, ptr %rrp
  %rrp2 = inttoptr i64 %rr64 to ptr
  %rrnz = icmp ne ptr %rrp2, null
  br i1 %rrnz, label %tfree_str_do, label %tfree_str_clr
tfree_str_do:
  call void @free(ptr %rrp2)
  br label %tfree_str_clr
tfree_str_clr:
  store i64 0, ptr %rrp
  store i8 0, ptr %rkp
  br label %tfree_err
tfree_err:
  %emp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 4
  %em = load ptr, ptr %emp
  call void @free(ptr %em)
  call void @free(ptr %tp)
  br label %tlatch
tlatch:
  %ti_next = add i64 %ti, 1
  br label %tloop

slots_pre:
  %scopes_s0 = load ptr, ptr @up_g_scopes
  %sc_s0 = getelementptr %UpScope, ptr %scopes_s0, i64 %top64
  %slen_p = getelementptr %UpScope, ptr %sc_s0, i32 0, i32 1
  %slen = load i64, ptr %slen_p
  br label %sloop
sloop:
  %si = phi i64 [ %slen, %slots_pre ], [ %si_dec, %slatch ]
  %sdone = icmp eq i64 %si, 0
  br i1 %sdone, label %strs_pre, label %sbody
sbody:
  %si_dec = sub i64 %si, 1
  %scopes_s = load ptr, ptr @up_g_scopes
  %sc_s = getelementptr %UpScope, ptr %scopes_s, i64 %top64
  %sarr_p = getelementptr %UpScope, ptr %sc_s, i32 0, i32 0
  %sarr = load ptr, ptr %sarr_p
  %idx_p = getelementptr i32, ptr %sarr, i64 %si_dec
  %idx = load i32, ptr %idx_p
  %cnt = load i32, ptr @up_g_slot_count
  %ok0 = icmp ne i32 %idx, 0
  %ok1 = icmp ule i32 %idx, %cnt
  %ok = and i1 %ok0, %ok1
  br i1 %ok, label %scheck, label %slatch
scheck:
  %slots = load ptr, ptr @up_g_slots
  %idx64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %idx64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %ow = load i32, ptr %ow_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %ow, %top
  %do_d = and i1 %c1, %c2
  br i1 %do_d, label %sdestroy, label %slatch
sdestroy:
  call void @up_destroy_slot(i32 %idx, i1 false, i32 0)
  br label %slatch
slatch:
  br label %sloop

strs_pre:
  %scopes_r0 = load ptr, ptr @up_g_scopes
  %sc_r0 = getelementptr %UpScope, ptr %scopes_r0, i64 %top64
  %rlen_p = getelementptr %UpScope, ptr %sc_r0, i32 0, i32 4
  %rlen = load i64, ptr %rlen_p
  %rarr_p = getelementptr %UpScope, ptr %sc_r0, i32 0, i32 3
  %rarr = load ptr, ptr %rarr_p
  br label %rloop
rloop:
  %ri = phi i64 [ 0, %strs_pre ], [ %ri_next, %rbody ]
  %rdone = icmp uge i64 %ri, %rlen
  br i1 %rdone, label %pop_scope, label %rbody
rbody:
  %rp_p = getelementptr ptr, ptr %rarr, i64 %ri
  %rp = load ptr, ptr %rp_p
  call void @up_strmap_del(ptr %rp)
  call void @free(ptr %rp)
  %ri_next = add i64 %ri, 1
  br label %rloop

pop_scope:
  %scopes_p = load ptr, ptr @up_g_scopes
  %sc_p = getelementptr %UpScope, ptr %scopes_p, i64 %top64
  %p1 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 1
  %p2 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 4
  %p3 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 7
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  %new_top = sub i32 %top, 1
  store i32 %new_top, ptr @up_g_scope_top
  br label %outer_cond
done:
  %sm_lv = load i64, ptr @up_g_strmap_live
  %sm_z = icmp eq i64 %sm_lv, 0
  br i1 %sm_z, label %chk_shrink_sm, label %ret_exit
chk_shrink_sm:
  %sm_cap = load i64, ptr @up_g_strmap_cap
  %sm_big = icmp ugt i64 %sm_cap, 65536
  br i1 %sm_big, label %do_shrink_sm, label %ret_exit
do_shrink_sm:
  call void @up_strmap_rehash(i64 32768)
  br label %ret_exit
ret_exit:
  ret void
}

; === Allocation ===
define internal i64 @up_alloc(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col) {
entry:
  %sc_is0 = icmp eq i32 %scope_in, 0
  %cur_sc = load i32, ptr @up_g_scope_top
  %scope_id = select i1 %sc_is0, i32 %cur_sc, i32 %scope_in
  %flen = load i64, ptr @up_g_free_len
  %has_free = icmp ugt i64 %flen, 0
  br i1 %has_free, label %pop_free, label %alloc_new
pop_free:
  %flen2 = sub i64 %flen, 1
  store i64 %flen2, ptr @up_g_free_len
  %farr = load ptr, ptr @up_g_free_slots
  %fep = getelementptr i32, ptr %farr, i64 %flen2
  %fidx = load i32, ptr %fep
  br label %init_slot
alloc_new:
  %cnt = load i32, ptr @up_g_slot_count
  %nidx = add i32 %cnt, 1
  %cap = load i32, ptr @up_g_slot_cap
  %need = icmp uge i32 %nidx, %cap
  br i1 %need, label %sgrow, label %sready
sgrow:
  %is0 = icmp eq i32 %cap, 0
  %dbl = shl i32 %cap, 1
  %half = lshr i32 %cap, 1
  %g15 = add i32 %cap, %half
  %big = icmp uge i32 %cap, 4096
  %grown = select i1 %big, i32 %g15, i32 %dbl
  %ncap0 = select i1 %is0, i32 256, i32 %grown
  %too_small = icmp ule i32 %ncap0, %nidx
  %nidx64 = add i32 %nidx, 64
  %ncap = select i1 %too_small, i32 %nidx64, i32 %ncap0
  %sz_p = getelementptr %UpSlot, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %ncap64 = zext i32 %ncap to i64
  %bytes = mul i64 %ncap64, %sz
  %old = load ptr, ptr @up_g_slots
  %ns = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %ns, null
  br i1 %ok, label %sgrow_init, label %soom
soom:
  call void @up_oom()
  unreachable
sgrow_init:
  store ptr %ns, ptr @up_g_slots
  store i32 %ncap, ptr @up_g_slot_cap
  br label %sloop
sloop:
  %i = phi i32 [ %cap, %sgrow_init ], [ %i_next, %sbody ]
  %done = icmp uge i32 %i, %ncap
  br i1 %done, label %sready, label %sbody
sbody:
  %i64 = zext i32 %i to i64
  %ep = getelementptr %UpSlot, ptr %ns, i64 %i64
  store %UpSlot zeroinitializer, ptr %ep
  %gp = getelementptr %UpSlot, ptr %ep, i32 0, i32 1
  store i32 1, ptr %gp
  %i_next = add i32 %i, 1
  br label %sloop
sready:
  store i32 %nidx, ptr @up_g_slot_count
  br label %init_slot
init_slot:
  %idx = phi i32 [ %fidx, %pop_free ], [ %nidx, %sready ]
  %slots = load ptr, ptr @up_g_slots
  %idx64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %idx64
  %is_tiny = icmp ule i64 %payload_size, 16
  br i1 %is_tiny, label %slab16_try_free, label %check_small32
slab16_try_free:
  %sf16_hd = load ptr, ptr @up_g_slab16_free
  %sf16_ok = icmp ne ptr %sf16_hd, null
  br i1 %sf16_ok, label %slab16_pop, label %slab16_bump_chk
slab16_pop:
  %sf16_nxt = load ptr, ptr %sf16_hd
  store ptr %sf16_nxt, ptr @up_g_slab16_free
  br label %slab16_zero
slab16_bump_chk:
  %s16cur = load ptr, ptr @up_g_slab16_cur
  %s16end = load ptr, ptr @up_g_slab16_end
  %s16has = icmp ult ptr %s16cur, %s16end
  br i1 %s16has, label %slab16_bump, label %slab16_refill
slab16_refill:
  %c16 = call ptr @malloc(i64 65536)
  %c16ok = icmp ne ptr %c16, null
  br i1 %c16ok, label %slab16_refill_ok, label %poom
slab16_refill_ok:
  %prev_ch16 = load ptr, ptr @up_g_slab_chunks
  store ptr %prev_ch16, ptr %c16
  store ptr %c16, ptr @up_g_slab_chunks
  %c16end = getelementptr i8, ptr %c16, i64 65536
  %c16obj = getelementptr i8, ptr %c16, i64 16
  %c16nxt = getelementptr i8, ptr %c16, i64 32
  store ptr %c16nxt, ptr @up_g_slab16_cur
  store ptr %c16end, ptr @up_g_slab16_end
  br label %slab16_zero
slab16_bump:
  %s16nxt = getelementptr i8, ptr %s16cur, i64 16
  store ptr %s16nxt, ptr @up_g_slab16_cur
  br label %slab16_zero
slab16_zero:
  %s16pay = phi ptr [ %sf16_hd, %slab16_pop ], [ %c16obj, %slab16_refill_ok ], [ %s16cur, %slab16_bump ]
  %s16z0 = getelementptr i64, ptr %s16pay, i64 0
  %s16z1 = getelementptr i64, ptr %s16pay, i64 1
  store i64 0, ptr %s16z0
  store i64 0, ptr %s16z1
  br label %fill
check_small32:
  %is_small = icmp ule i64 %payload_size, 32
  br i1 %is_small, label %slab_try_free, label %heap_alloc
slab_try_free:
  %sf_hd = load ptr, ptr @up_g_slab_free
  %sf_ok = icmp ne ptr %sf_hd, null
  br i1 %sf_ok, label %slab_pop, label %slab_bump_chk
slab_pop:
  %sf_nxt = load ptr, ptr %sf_hd
  store ptr %sf_nxt, ptr @up_g_slab_free
  br label %slab_zero
slab_bump_chk:
  %scur = load ptr, ptr @up_g_slab_cur
  %send = load ptr, ptr @up_g_slab_end
  %shas = icmp ult ptr %scur, %send
  br i1 %shas, label %slab_bump, label %slab_refill
slab_refill:
  %chunk = call ptr @malloc(i64 65536)
  %cok = icmp ne ptr %chunk, null
  br i1 %cok, label %slab_refill_ok, label %poom
slab_refill_ok:
  %prev_ch32 = load ptr, ptr @up_g_slab_chunks
  store ptr %prev_ch32, ptr %chunk
  store ptr %chunk, ptr @up_g_slab_chunks
  %cend = getelementptr i8, ptr %chunk, i64 65536
  %cobj = getelementptr i8, ptr %chunk, i64 32
  %cnxt = getelementptr i8, ptr %chunk, i64 64
  store ptr %cnxt, ptr @up_g_slab_cur
  store ptr %cend, ptr @up_g_slab_end
  br label %slab_zero
slab_bump:
  %snxt = getelementptr i8, ptr %scur, i64 32
  store ptr %snxt, ptr @up_g_slab_cur
  br label %slab_zero
slab_zero:
  %spay = phi ptr [ %sf_hd, %slab_pop ], [ %cobj, %slab_refill_ok ], [ %scur, %slab_bump ]
  %sz0p = getelementptr i64, ptr %spay, i64 0
  %sz1p = getelementptr i64, ptr %spay, i64 1
  %sz2p = getelementptr i64, ptr %spay, i64 2
  %sz3p = getelementptr i64, ptr %spay, i64 3
  store i64 0, ptr %sz0p
  store i64 0, ptr %sz1p
  store i64 0, ptr %sz2p
  store i64 0, ptr %sz3p
  br label %fill
heap_alloc:
  %hpay = call ptr @calloc(i64 1, i64 %payload_size)
  %pok = icmp ne ptr %hpay, null
  br i1 %pok, label %fill, label %poom
poom:
  call void @up_oom()
  unreachable
fill:
  %pay = phi ptr [ %s16pay, %slab16_zero ], [ %spay, %slab_zero ], [ %hpay, %heap_alloc ]
  %slab_flag = phi i8 [ 2, %slab16_zero ], [ 1, %slab_zero ], [ 0, %heap_alloc ]
  ; Map type_id + (visit!=null) -> dense desc_idx in [0..2047]
  %is_hi_tid = icmp uge i32 %type_id, 960
  %hi_off = sub i32 2147483647, %type_id
  %hi_map = sub i32 1023, %hi_off
  %base_tid = select i1 %is_hi_tid, i32 %hi_map, i32 %type_id
  %has_vis_b = icmp ne ptr %visit, null
  %vis_bit = zext i1 %has_vis_b to i32
  %base_shl = shl i32 %base_tid, 1
  %desc_idx0 = or i32 %base_shl, %vis_bit
  %desc_idx = and i32 %desc_idx0, 2047
  %di64 = zext i32 %desc_idx to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %desc_n_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 0
  %desc_n = load ptr, ptr %desc_n_p
  %desc_uninit = icmp eq ptr %desc_n, null
  br i1 %desc_uninit, label %init_desc, label %write_slot
init_desc:
  %desc_d_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 1
  %desc_v_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  store ptr %type_name, ptr %desc_n_p
  store ptr %deinit, ptr %desc_d_p
  store ptr %visit, ptr %desc_v_p
  br label %write_slot
write_slot:
  %p0 = getelementptr %UpSlot, ptr %s, i32 0, i32 0
  %p1 = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %p2 = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %p3 = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %p4 = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %p5 = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %p6 = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %p7 = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %p8 = getelementptr %UpSlot, ptr %s, i32 0, i32 8
  %p9 = getelementptr %UpSlot, ptr %s, i32 0, i32 9
  store ptr %pay, ptr %p0
  %gen0 = load i32, ptr %p1
  %gen_low = and i32 %gen0, 2147483647
  %g_z = icmp eq i32 %gen_low, 0
  %gen_base = select i1 %g_z, i32 1, i32 %gen_low
  %gen = or i32 %gen_base, -2147483648
  store i32 %gen, ptr %p1
  store i32 %scope_id, ptr %p2
  store i32 %type_id, ptr %p3
  store i32 0, ptr %p4
  store i8 1, ptr %p5
  store i8 0, ptr %p6
  store i8 1, ptr %p7
  store i8 %slab_flag, ptr %p8
  store i32 %desc_idx, ptr %p9
  call void @up_scope_add_slot(i32 %scope_id, i32 %idx)
  %lv = load i64, ptr @up_g_live
  %lv2 = add i64 %lv, 1
  store i64 %lv2, ptr @up_g_live
  %gen64 = zext i32 %gen to i64
  %hi = shl i64 %gen64, 32
  %handle = or i64 %hi, %idx64
  ret i64 %handle
}

; === Runtime inheritance type table & subtype check ===
define internal void @up_register_type_parents(ptr %tbl, i32 %cnt) nounwind {
entry:
  store ptr %tbl, ptr @up_g_type_parents
  store i32 %cnt, ptr @up_g_type_count
  ret void
}

define internal i1 @up_is_subtype(i32 %actual, i32 %expected) cold nounwind {
entry:
  %tbl = load ptr, ptr @up_g_type_parents
  %cnt = load i32, ptr @up_g_type_count
  %has = icmp ne ptr %tbl, null
  br i1 %has, label %loop, label %ret_f
loop:
  %cur = phi i32 [ %actual, %entry ], [ %par, %step ]
  %eq = icmp eq i32 %cur, %expected
  br i1 %eq, label %ret_t, label %chk
chk:
  %z = icmp eq i32 %cur, 0
  %oob = icmp uge i32 %cur, %cnt
  %stop = or i1 %z, %oob
  br i1 %stop, label %ret_f, label %step
step:
  %idx64 = zext i32 %cur to i64
  %pp = getelementptr i32, ptr %tbl, i64 %idx64
  %par = load i32, ptr %pp
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i32 @up_handle_type_id(i64 %h) inlinehint nounwind {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %ret0, label %ok
ok:
  %idx = trunc i64 %h to i32
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %tid = load i32, ptr %tid_p
  ret i32 %tid
ret0:
  ret i32 0
}

; === Runtime-verified handle dereference (inlineable 2-branch fast path; bit 31 of gen encodes alive) ===
define internal ptr @up_deref(i64 %h, i32 %expected_type_id, i32 %line, i32 %col) alwaysinline {
entry:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob = icmp uge i32 %idx_m1, %cnt
  br i1 %oob, label %err_oob, label %check_gen
err_oob:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %err_nil, label %err_inv
err_nil:
  call void @up_fail(ptr @.rt_err_nil, i32 %line, i32 %col)
  unreachable
err_inv:
  call void @up_fail(ptr @.rt_err_invalid, i32 %line, i32 %col)
  unreachable
check_gen:
  %slots = load ptr, ptr @up_g_slots, !tbaa !14
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %sg = load i32, ptr %gn_p, !tbaa !14
  %ok = icmp eq i32 %sg, %gen
  br i1 %ok, label %check_type, label %err_uaf
err_uaf:
  call void @up_fail(ptr @.rt_err_uaf, i32 %line, i32 %col)
  unreachable
check_type:
  %chk_t = icmp ne i32 %expected_type_id, 0
  br i1 %chk_t, label %do_type, label %ret_pay
do_type:
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %tid = load i32, ptr %tid_p, !tbaa !14
  %tok = icmp eq i32 %tid, %expected_type_id
  br i1 %tok, label %ret_pay, label %check_sub
check_sub:
  %is_sub = call i1 @up_is_subtype(i32 %tid, i32 %expected_type_id)
  br i1 %is_sub, label %ret_pay, label %err_type
err_type:
  call void @up_fail(ptr @.rt_err_type, i32 %line, i32 %col)
  unreachable
ret_pay:
  %pay_p = getelementptr %UpSlot, ptr %s, i32 0, i32 0
  %pay = load ptr, ptr %pay_p, !tbaa !14
  ret ptr %pay
}

define internal void @up_mark_shared(i64 %h) alwaysinline {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %set
set:
  %slots = load ptr, ptr @up_g_slots, !tbaa !14
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %al_p, !tbaa !14
  %sg = load i32, ptr %gn_p, !tbaa !14
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %flip, label %done
flip:
  %uq_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %uq = load i8, ptr %uq_p, !tbaa !18
  %nz = icmp ne i8 %uq, 0
  br i1 %nz, label %do_store, label %done
do_store:
  store i8 0, ptr %uq_p, !tbaa !18
  br label %done
done:
  ret void
}

define internal void @up_mark_shared_if_outer(i64 %h, i32 %fn_scope) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %set
set:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %c3 = icmp ult i32 %ow, %fn_scope
  %a1 = and i1 %c1, %c2
  %ok = and i1 %a1, %c3
  br i1 %ok, label %flip, label %done
flip:
  %uq_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  store i8 0, ptr %uq_p
  br label %done
done:
  ret void
}

define internal i32 @up_handle_owner_scope(i64 %h) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %ret_cur, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %ret_cur, label %load_ow
load_ow:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %ok = and i1 %c1, %c2
  br i1 %ok, label %ret_ow, label %ret_cur
ret_ow:
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow = load i32, ptr %ow_p
  ret i32 %ow
ret_cur:
  %cur = load i32, ptr @up_g_scope_top
  ret i32 %cur
}

; === O(1) dynamic string promotion ===
define internal void @up_str_promote(ptr %p, i32 %target_scope) inlinehint {
entry:
  %is0 = icmp eq ptr %p, null
  %tz = icmp eq i32 %target_scope, 0
  %skip = or i1 %is0, %tz
  br i1 %skip, label %done, label %lookup
lookup:
  %ent = call ptr @up_strmap_find(ptr %p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %chk_sc
chk_sc:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %old_sc = load i32, ptr %scp
  %deeper = icmp ugt i32 %old_sc, %target_scope
  br i1 %deeper, label %move, label %done
move:
  %old_raw = load i32, ptr %sip
  %old_sh = and i32 %old_raw, -2147483648
  %old_idx32 = and i32 %old_raw, 2147483647
  %old_idx = zext i32 %old_idx32 to i64
  %scopes = load ptr, ptr @up_g_scopes
  %osc64 = zext i32 %old_sc to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %osc64
  %rlen_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %rarr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  %rlen = load i64, ptr %rlen_p
  %rarr = load ptr, ptr %rarr_p
  %last = sub i64 %rlen, 1
  store i64 %last, ptr %rlen_p
  %need_swap = icmp ult i64 %old_idx, %last
  br i1 %need_swap, label %do_swap, label %add_target
do_swap:
  %last_p = getelementptr ptr, ptr %rarr, i64 %last
  %last_v = load ptr, ptr %last_p
  %ep = getelementptr ptr, ptr %rarr, i64 %old_idx
  store ptr %last_v, ptr %ep
  %lent = call ptr @up_strmap_find(ptr %last_v)
  %lhas = icmp ne ptr %lent, null
  br i1 %lhas, label %swap_upd, label %add_target
swap_upd:
  %lsip = getelementptr %UpStrEnt, ptr %lent, i32 0, i32 3
  %lraw = load i32, ptr %lsip
  %lsh = and i32 %lraw, -2147483648
  %lnew = or i32 %old_idx32, %lsh
  store i32 %lnew, ptr %lsip
  br label %add_target
add_target:
  call void @up_scope_add_str(i32 %target_scope, ptr %p)
  %was_sh = icmp ne i32 %old_sh, 0
  br i1 %was_sh, label %restore_sh, label %done
restore_sh:
  %nent2 = call ptr @up_strmap_find(ptr %p)
  %nhas2 = icmp ne ptr %nent2, null
  br i1 %nhas2, label %restore_sh_do, label %done
restore_sh_do:
  %nsip2 = getelementptr %UpStrEnt, ptr %nent2, i32 0, i32 3
  %nraw2 = load i32, ptr %nsip2
  %nraw2_sh = or i32 %nraw2, -2147483648
  store i32 %nraw2_sh, ptr %nsip2
  br label %done
done:
  ret void
}

define internal void @up_str_mark_shared(ptr %p) inlinehint {
entry:
  %is0 = icmp eq ptr %p, null
  br i1 %is0, label %done, label %lookup
lookup:
  %ent = call ptr @up_strmap_find(ptr %p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %mark
mark:
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %raw = load i32, ptr %sip
  %sh = or i32 %raw, -2147483648
  store i32 %sh, ptr %sip
  br label %done
done:
  ret void
}

define internal ptr @up_str_overwrite(ptr %old_p, ptr %new_p, i32 %target_scope, i1 %rhs_shared) inlinehint {
entry:
  %same_ptr = icmp eq ptr %old_p, %new_p
  %tbad = icmp eq i32 %target_scope, 0
  %early_skip = or i1 %same_ptr, %tbad
  br i1 %early_skip, label %ret_orig, label %chk_new
ret_orig:
  ret ptr %new_p
chk_new:
  %has_new = icmp ne ptr %new_p, null
  br i1 %has_new, label %find_new, label %chk_old
find_new:
  %nent = call ptr @up_strmap_find(ptr %new_p)
  %nmiss = icmp eq ptr %nent, null
  br i1 %nmiss, label %chk_old, label %inspect_new
inspect_new:
  %nscp = getelementptr %UpStrEnt, ptr %nent, i32 0, i32 2
  %nsip = getelementptr %UpStrEnt, ptr %nent, i32 0, i32 3
  %nsc = load i32, ptr %nscp
  %nraw = load i32, ptr %nsip
  %nis_sh = icmp slt i32 %nraw, 0
  %need_clone = or i1 %rhs_shared, %nis_sh
  br i1 %need_clone, label %do_clone, label %chk_keep_outer
chk_keep_outer:
  %nsc_outer = icmp ult i32 %nsc, %target_scope
  br i1 %nsc_outer, label %chk_old, label %prom_new
do_clone:
  %nlenp = getelementptr %UpStrEnt, ptr %nent, i32 0, i32 1
  %ncached = load i64, ptr %nlenp
  %has_clen = icmp sge i64 %ncached, 0
  br i1 %has_clen, label %clone_alloc, label %clone_strlen
clone_strlen:
  %csl = call i64 @strlen(ptr %new_p)
  br label %clone_alloc
clone_alloc:
  %clen = phi i64 [ %ncached, %do_clone ], [ %csl, %clone_strlen ]
  %csz = add i64 %clen, 1
  %cdst = call ptr @malloc(i64 %csz)
  %cok = icmp ne ptr %cdst, null
  br i1 %cok, label %clone_ok, label %clone_oom
clone_oom:
  call void @up_oom()
  unreachable
clone_ok:
  %cm = call ptr @memcpy(ptr %cdst, ptr %new_p, i64 %csz)
  call void @up_scope_add_str(i32 %target_scope, ptr %cdst)
  br label %chk_old
prom_new:
  call void @up_str_promote(ptr %new_p, i32 %target_scope)
  br label %chk_old
chk_old:
  %res_p = phi ptr [ %new_p, %chk_new ], [ %new_p, %find_new ], [ %new_p, %chk_keep_outer ], [ %cdst, %clone_ok ], [ %new_p, %prom_new ]
  call void @up_str_free_owned(ptr %old_p, i32 %target_scope)
  ret ptr %res_p
}

; === Demote a uniquely-owned dynamic string into current scope ===
define internal void @up_str_demote_if_unique(ptr %p) inlinehint {
entry:
  %is0 = icmp eq ptr %p, null
  br i1 %is0, label %done, label %lookup
lookup:
  %ent = call ptr @up_strmap_find(ptr %p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %chk
chk:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %old_sc = load i32, ptr %scp
  %old_raw = load i32, ptr %sip
  %cur = load i32, ptr @up_g_scope_top
  %is_sh = and i32 %old_raw, -2147483648
  %c1 = icmp eq i32 %is_sh, 0
  %c2 = icmp ne i32 %old_sc, %cur
  %c3 = icmp ne i32 %cur, 0
  %a1 = and i1 %c1, %c2
  %go = and i1 %a1, %c3
  br i1 %go, label %move, label %done
move:
  %old_idx32 = and i32 %old_raw, 2147483647
  %old_idx = zext i32 %old_idx32 to i64
  %scopes = load ptr, ptr @up_g_scopes
  %osc64 = zext i32 %old_sc to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %osc64
  %rlen_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %rarr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  %rlen = load i64, ptr %rlen_p
  %rarr = load ptr, ptr %rarr_p
  %last = sub i64 %rlen, 1
  store i64 %last, ptr %rlen_p
  %need_swap = icmp ult i64 %old_idx, %last
  br i1 %need_swap, label %do_swap, label %add_cur
do_swap:
  %last_p = getelementptr ptr, ptr %rarr, i64 %last
  %last_v = load ptr, ptr %last_p
  %ep = getelementptr ptr, ptr %rarr, i64 %old_idx
  store ptr %last_v, ptr %ep
  %lent = call ptr @up_strmap_find(ptr %last_v)
  %lhas = icmp ne ptr %lent, null
  br i1 %lhas, label %swap_upd, label %add_cur
swap_upd:
  %lsip = getelementptr %UpStrEnt, ptr %lent, i32 0, i32 3
  %lraw = load i32, ptr %lsip
  %lsh = and i32 %lraw, -2147483648
  %lnew = or i32 %old_idx32, %lsh
  store i32 %lnew, ptr %lsip
  br label %add_cur
add_cur:
  call void @up_scope_add_str(i32 %cur, ptr %p)
  br label %done
done:
  ret void
}

; === Demote a uniquely-owned handle (and its uniquely-owned children) into current scope ===
define internal void @up_demote_child_handle_cb(i64 %h, ptr %ctx) {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %sg = load i32, ptr %gn_p
  %gok = icmp eq i32 %sg, %gen
  br i1 %gok, label %go, label %done
go:
  %p0 = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 0
  %p1 = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 1
  %p2 = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 2
  %orig = load i32, ptr %p0
  %tgt = load i32, ptr %p1
  %ep = load i32, ptr %p2
  call void @up_demote_rec(i32 %idx, i32 %orig, i32 %tgt, i32 %ep)
  br label %done
done:
  ret void
}

define internal void @up_demote_child_str_cb(ptr %s, ptr %ctx) {
entry:
  call void @up_str_demote_if_unique(ptr %s)
  ret void
}

define internal void @up_demote_rec(i32 %idx, i32 %orig_owner, i32 %target_scope, i32 %epoch) {
entry:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %uq_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %pm_p = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %uq = load i8, ptr %uq_p
  %pm = load i32, ptr %pm_p
  %ow = load i32, ptr %ow_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp ne i8 %uq, 0
  %c3 = icmp ne i32 %pm, %epoch
  %c4 = icmp eq i32 %ow, %orig_owner
  %a1 = and i1 %c1, %c2
  %a2 = and i1 %c3, %c4
  %go = and i1 %a1, %a2
  br i1 %go, label %move, label %done
move:
  store i32 %epoch, ptr %pm_p
  store i32 %target_scope, ptr %ow_p
  call void @up_scope_add_slot(i32 %target_scope, i32 %idx)
  %slots2 = load ptr, ptr @up_g_slots
  %s2 = getelementptr %UpSlot, ptr %slots2, i64 %i64
  %di_p = getelementptr %UpSlot, ptr %s2, i32 0, i32 9
  %di = load i32, ptr %di_p
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %vis_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %pay_p = getelementptr %UpSlot, ptr %s2, i32 0, i32 0
  %vis = load ptr, ptr %vis_p
  %pay = load ptr, ptr %pay_p
  %hv = icmp ne ptr %vis, null
  %hp = icmp ne ptr %pay, null
  %do_v = and i1 %hv, %hp
  br i1 %do_v, label %visit_kids, label %done
visit_kids:
  %dctx = alloca %UpDemoteCtx, align 4
  %d0 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 0
  %d1 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 1
  %d2 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 2
  store i32 %orig_owner, ptr %d0
  store i32 %target_scope, ptr %d1
  store i32 %epoch, ptr %d2
  call void %vis(ptr %pay, ptr @up_demote_child_handle_cb, ptr @up_demote_child_str_cb, ptr %dctx)
  br label %done
done:
  ret void
}

define internal void @up_take_handle(i64 %h) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %cur = load i32, ptr @up_g_scope_top
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %c3 = icmp ne i32 %ow, %cur
  %a1 = and i1 %c1, %c2
  %ok = and i1 %a1, %c3
  br i1 %ok, label %do_take, label %done
do_take:
  %ep0 = load i32, ptr @up_g_epoch
  %ep1 = add i32 %ep0, 1
  %ep_z = icmp eq i32 %ep1, 0
  %ep = select i1 %ep_z, i32 1, i32 %ep1
  store i32 %ep, ptr @up_g_epoch
  call void @up_demote_rec(i32 %idx, i32 %ow, i32 %cur, i32 %ep)
  br label %done
done:
  ret void
}

; === Demote a uniquely-owned handle popped from an outer container into current scope ===
define internal void @up_demote_if_unique(i64 %h) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %uq_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %uq = load i8, ptr %uq_p
  %ow = load i32, ptr %ow_p
  %cur = load i32, ptr @up_g_scope_top
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %c3 = icmp ne i8 %uq, 0
  %c4 = icmp ult i32 %ow, %cur
  %a1 = and i1 %c1, %c2
  %a2 = and i1 %c3, %c4
  %ok = and i1 %a1, %a2
  br i1 %ok, label %do_demote, label %done
do_demote:
  store i32 %cur, ptr %ow_p
  call void @up_scope_add_slot(i32 %cur, i32 %idx)
  br label %done
done:
  ret void
}

; === Cycle-safe recursive handle promotion ===
define internal void @up_promote_child_handle_cb(i64 %h, ptr %ctx) {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %go
go:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %rec, label %done
rec:
  %ts_p = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 0
  %ep_p = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 1
  %ts = load i32, ptr %ts_p
  %ep = load i32, ptr %ep_p
  call void @up_promote_rec(i32 %idx, i32 %ts, i32 %ep)
  br label %done
done:
  ret void
}

define internal void @up_promote_child_str_cb(ptr %s, ptr %ctx) {
entry:
  %ts_p = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 0
  %ts = load i32, ptr %ts_p
  call void @up_str_promote(ptr %s, i32 %ts)
  ret void
}

define internal void @up_promote_rec(i32 %idx, i32 %target_scope, i32 %epoch) {
entry:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %pm_p = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %al = load i8, ptr %al_p
  %pm = load i32, ptr %pm_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp ne i32 %pm, %epoch
  %go = and i1 %c1, %c2
  br i1 %go, label %mark, label %done
mark:
  store i32 %epoch, ptr %pm_p
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow = load i32, ptr %ow_p
  %deeper = icmp ugt i32 %ow, %target_scope
  br i1 %deeper, label %move, label %done
move:
  store i32 %target_scope, ptr %ow_p
  call void @up_scope_add_slot(i32 %target_scope, i32 %idx)
  %slots2 = load ptr, ptr @up_g_slots
  %s2 = getelementptr %UpSlot, ptr %slots2, i64 %i64
  %di_p = getelementptr %UpSlot, ptr %s2, i32 0, i32 9
  %di = load i32, ptr %di_p
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %vis_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %pay_p = getelementptr %UpSlot, ptr %s2, i32 0, i32 0
  %vis = load ptr, ptr %vis_p
  %pay = load ptr, ptr %pay_p
  %hv = icmp ne ptr %vis, null
  %hp = icmp ne ptr %pay, null
  %do_v = and i1 %hv, %hp
  br i1 %do_v, label %visit_kids, label %done
visit_kids:
  %pctx = alloca %UpPromoteCtx, align 4
  %p0 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 0
  %p1 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 1
  store i32 %target_scope, ptr %p0
  store i32 %epoch, ptr %p1
  call void %vis(ptr %pay, ptr @up_promote_child_handle_cb, ptr @up_promote_child_str_cb, ptr %pctx)
  br label %done
done:
  ret void
}

define internal void @up_promote(i64 %h, i32 %target_scope) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  %tz = icmp eq i32 %target_scope, 0
  %skip = or i1 %is0, %tz
  br i1 %skip, label %done, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %c3 = icmp ugt i32 %ow, %target_scope
  %a1 = and i1 %c1, %c2
  %go = and i1 %a1, %c3
  br i1 %go, label %do_prom, label %done
do_prom:
  %ep0 = load i32, ptr @up_g_epoch
  %ep1 = add i32 %ep0, 1
  %ep_z = icmp eq i32 %ep1, 0
  %ep = select i1 %ep_z, i32 1, i32 %ep1
  store i32 %ep, ptr @up_g_epoch
  call void @up_promote_rec(i32 %idx, i32 %target_scope, i32 %ep)
  br label %done
done:
  ret void
}

; === 1-bit unique immediate free on overwrite ===
define internal void @up_overwrite(i64 %old_h, i64 %new_h, i32 %target_scope) inlinehint {
entry:
  %has_new = icmp ne i64 %new_h, 0
  br i1 %has_new, label %prom_new, label %check_old
prom_new:
  call void @up_promote(i64 %new_h, i32 %target_scope)
  br label %check_old
check_old:
  %o0 = icmp eq i64 %old_h, 0
  %eq = icmp eq i64 %old_h, %new_h
  %skip = or i1 %o0, %eq
  br i1 %skip, label %done, label %inspect_old
inspect_old:
  %oidx = trunc i64 %old_h to i32
  %ogen64 = lshr i64 %old_h, 32
  %ogen = trunc i64 %ogen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %oidx, 0
  %gt = icmp ugt i32 %oidx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %check_uniq
check_uniq:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %oidx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %uq_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %uq = load i8, ptr %uq_p
  %ow = load i32, ptr %ow_p
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %ogen
  %c3 = icmp ne i8 %uq, 0
  %c4 = icmp uge i32 %ow, %target_scope
  %a1 = and i1 %c1, %c2
  %a2 = and i1 %c3, %c4
  %free_now = and i1 %a1, %a2
  br i1 %free_now, label %do_free, label %done
do_free:
  %excl = trunc i64 %new_h to i32
  call void @up_destroy_slot(i32 %oidx, i1 true, i32 %excl)
  br label %done
done:
  ret void
}

; === Explicit 'down handle' ===
define internal void @up_down_handle(i64 %h, i32 %line, i32 %col) {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %err_nil, label %check
err_nil:
  call void @up_fail(ptr @.rt_err_drop_nil, i32 %line, i32 %col)
  unreachable
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %err_inv, label %inspect
err_inv:
  call void @up_fail(ptr @.rt_err_invalid, i32 %line, i32 %col)
  unreachable
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %destroy, label %err_dbl
err_dbl:
  call void @up_fail(ptr @.rt_err_dblfree, i32 %line, i32 %col)
  unreachable
destroy:
  call void @up_destroy_slot(i32 %idx, i1 true, i32 0)
  ret void
}

define internal i8 @up_is_alive(i64 %h) inlinehint {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %ret0, label %check
check:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %ret0, label %inspect
inspect:
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %al_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  %al = load i8, ptr %al_p
  %sg = load i32, ptr %gn_p
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %ok = and i1 %ok1, %ok2
  %res = zext i1 %ok to i8
  ret i8 %res
ret0:
  ret i8 0
}

define internal i64 @up_weak_lock(i64 %h) inlinehint {
entry:
  %al = call i8 @up_is_alive(i64 %h)
  %ok = icmp ne i8 %al, 0
  br i1 %ok, label %alive, label %dead
alive:
  %ow = call i32 @up_handle_owner_scope(i64 %h)
  %cur = load i32, ptr @up_g_scope_top
  %same_or_inner = icmp uge i32 %ow, %cur
  br i1 %same_or_inner, label %mark, label %ret_h
mark:
  call void @up_mark_shared(i64 %h)
  br label %ret_h
ret_h:
  ret i64 %h
dead:
  ret i64 0
}

define internal i64 @up_mem_live() alwaysinline {
entry:
  %v = load i64, ptr @up_g_live
  ret i64 %v
}

define internal i64 @up_mem_str_live() alwaysinline {
entry:
  %v = load i64, ptr @up_g_strmap_live
  ret i64 %v
}

define internal i64 @up_mem_freed() alwaysinline {
entry:
  %v = load i64, ptr @up_g_freed
  ret i64 %v
}

define internal void @up_thread_cleanup() {
entry:
  %scap = load i32, ptr @up_g_scope_cap
  %scopes = load ptr, ptr @up_g_scopes
  %has_sc = icmp ne ptr %scopes, null
  br i1 %has_sc, label %loop, label %free_rest
loop:
  %i = phi i32 [ 0, %entry ], [ %i_next, %body ]
  %done = icmp uge i32 %i, %scap
  br i1 %done, label %free_scopes, label %body
body:
  %i64 = zext i32 %i to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %i64
  %p0 = getelementptr %UpScope, ptr %sc, i32 0, i32 0
  %p3 = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  %p6 = getelementptr %UpScope, ptr %sc, i32 0, i32 6
  %a0 = load ptr, ptr %p0
  %a3 = load ptr, ptr %p3
  %a6 = load ptr, ptr %p6
  call void @free(ptr %a0)
  call void @free(ptr %a3)
  call void @free(ptr %a6)
  %i_next = add i32 %i, 1
  br label %loop
free_scopes:
  call void @free(ptr %scopes)
  store ptr null, ptr @up_g_scopes
  store i32 0, ptr @up_g_scope_cap
  br label %free_rest
free_rest:
  %slots = load ptr, ptr @up_g_slots
  call void @free(ptr %slots)
  store ptr null, ptr @up_g_slots
  store i32 0, ptr @up_g_slot_cap
  store i32 0, ptr @up_g_slot_count
  %fslots = load ptr, ptr @up_g_free_slots
  call void @free(ptr %fslots)
  store ptr null, ptr @up_g_free_slots
  store i64 0, ptr @up_g_free_cap
  store i64 0, ptr @up_g_free_len
  %sm = load ptr, ptr @up_g_strmap
  call void @free(ptr %sm)
  store ptr null, ptr @up_g_strmap
  store i64 0, ptr @up_g_strmap_cap
  store i64 0, ptr @up_g_strmap_used
  store i64 0, ptr @up_g_strmap_live
  %ch0 = load ptr, ptr @up_g_slab_chunks
  br label %free_slabs
free_slabs:
  %ch = phi ptr [ %ch0, %free_rest ], [ %ch_next, %free_slab_body ]
  %ch_ok = icmp ne ptr %ch, null
  br i1 %ch_ok, label %free_slab_body, label %slabs_done
free_slab_body:
  %ch_next = load ptr, ptr %ch
  call void @free(ptr %ch)
  br label %free_slabs
slabs_done:
  store ptr null, ptr @up_g_slab_chunks
  store ptr null, ptr @up_g_slab_free
  store ptr null, ptr @up_g_slab_cur
  store ptr null, ptr @up_g_slab_end
  store ptr null, ptr @up_g_slab16_free
  store ptr null, ptr @up_g_slab16_cur
  store ptr null, ptr @up_g_slab16_end
  ret void
}

define internal void @up_verify_no_leaks() {
entry:
  %lv = load i64, ptr @up_g_live
  %ok = icmp eq i64 %lv, 0
  br i1 %ok, label %done, label %leak
leak:
  %buf = alloca [128 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 128, ptr @.rt_err_leak_fmt, i64 %lv)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 2, ptr %buf, i64 %n64)
  call void @exit(i32 1)
  unreachable
done:
  ret void
}

; === Native contiguous List container ([T]) managed by scope memory ===
define internal void @up_list_deinit(i64 %h) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 0, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  call void @free(ptr %data)
  store ptr null, ptr %dp
  ret void
}

define internal void @up_list_visit(ptr %pay, ptr %hcb, ptr %scb, ptr %ctx) {
entry:
  %ek_p = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %ek = load i8, ptr %ek_p
  %is0 = icmp eq i8 %ek, 0
  br i1 %is0, label %done, label %setup
setup:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %dnull = icmp eq ptr %data, null
  br i1 %dnull, label %done, label %setup_go
setup_go:
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %hloop, label %sloop
hloop:
  %hi = phi i64 [ 0, %setup_go ], [ %hi_next, %hbody ]
  %hdone = icmp uge i64 %hi, %len
  br i1 %hdone, label %done, label %hbody
hbody:
  %hep = getelementptr i64, ptr %data, i64 %hi
  %hv = load i64, ptr %hep
  call void %hcb(i64 %hv, ptr %ctx)
  %hi_next = add i64 %hi, 1
  br label %hloop
sloop:
  %si = phi i64 [ 0, %setup_go ], [ %si_next, %sbody ]
  %sdone = icmp uge i64 %si, %len
  br i1 %sdone, label %done, label %sbody
sbody:
  %sep = getelementptr ptr, ptr %data, i64 %si
  %sv = load ptr, ptr %sep
  call void %scb(ptr %sv, ptr %ctx)
  %si_next = add i64 %si, 1
  br label %sloop
done:
  ret void
}

define internal i64 @up_list_new(i32 %scope_id, i64 %count, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col) {
entry:
  %neg = icmp slt i64 %count, 0
  br i1 %neg, label %err, label %alloc_hdr
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
alloc_hdr:
  %sz_p = getelementptr %UpList, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %has_vis = icmp ne i8 %elem_kind, 0
  %vis_fn = select i1 %has_vis, ptr @up_list_visit, ptr null
  %h = call i64 @up_alloc(i32 %scope_id, i32 2147483647, ptr @.rt_type_list, i64 %sz, ptr @up_list_deinit, ptr %vis_fn, i32 %line, i32 %col)
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lt8 = icmp ult i64 %count, 8
  %cap = select i1 %lt8, i64 8, i64 %count
  %bytes = mul i64 %cap, %elem_size
  %buf = call ptr @calloc(i64 1, i64 %bytes)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %fill, label %oom
oom:
  call void @up_oom()
  unreachable
fill:
  %p0 = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %p1 = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %p2 = getelementptr %UpList, ptr %pay, i32 0, i32 2
  %p3 = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %p4 = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %p5 = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %p6 = getelementptr %UpList, ptr %pay, i32 0, i32 6
  store ptr %buf, ptr %p0
  store i64 %count, ptr %p1
  store i64 %cap, ptr %p2
  store i64 %elem_size, ptr %p3
  store i8 %elem_kind, ptr %p4
  store i8 0, ptr %p5
  store i64 0, ptr %p6
  ret i64 %h
}

define internal ptr @up_list_elem_ptr(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp, !tbaa !15
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %data = load ptr, ptr %dp, !tbaa !15
  %esz = load i64, ptr %esp, !tbaa !15
  %off = mul i64 %idx, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  ret ptr %ep
}

define internal ptr @up_list_elem_ptr_8(i64 %h, i64 %idx, i32 %line, i32 %col) alwaysinline {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp, !tbaa !15
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp, !tbaa !15
  %ep = getelementptr inbounds i64, ptr %data, i64 %idx
  ret ptr %ep
}

define internal ptr @up_list_push_slot(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %cp = getelementptr %UpList, ptr %pay, i32 0, i32 2
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %esz = load i64, ptr %esp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %ret_slot
grow:
  %z = icmp eq i64 %cap, 0
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 8, i64 %d
  %bytes = mul i64 %ncap, %esz
  %old = load ptr, ptr %dp
  %nb = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %nb, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %nb, ptr %dp
  store i64 %ncap, ptr %cp
  br label %ret_slot
ret_slot:
  %data = load ptr, ptr %dp
  %off = mul i64 %len, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %lp
  ret ptr %ep
}

define internal ptr @up_list_pop_slot(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %empty = icmp eq i64 %len, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_pop_empty, i32 %line, i32 %col)
  unreachable
ok:
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %off = mul i64 %nlen, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %demote_h, label %ret_ep
demote_h:
  %pop_h = load i64, ptr %ep
  call void @up_demote_if_unique(i64 %pop_h)
  br label %ret_ep
ret_ep:
  ret ptr %ep
}

define internal i64 @up_list_len(i64 %h, i32 %line, i32 %col) alwaysinline {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp, !tbaa !15
  ret i64 %len
}

; Convert list<T> or array[T|M] into fixed-length array[T|N] (or growable list<T> copy when target_len < 0)
; Truncates when src.len > target_len, zero/empty-pads when src.len < target_len.
define internal i64 @up_list_fit_array(i64 %src_h, i64 %target_len, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col) {
entry:
  %src_p = call ptr @up_deref(i64 %src_h, i32 2147483647, i32 %line, i32 %col)
  %slp = getelementptr %UpList, ptr %src_p, i32 0, i32 1
  %sdp = getelementptr %UpList, ptr %src_p, i32 0, i32 0
  %slen = load i64, ptr %slp
  %sdata = load ptr, ptr %sdp
  %keep_len = icmp slt i64 %target_len, 0
  %out_len = select i1 %keep_len, i64 %slen, i64 %target_len
  %sc = call i32 @up_scope_current()
  %dst_h = call i64 @up_list_new(i32 %sc, i64 %out_len, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col)
  %dst_p = call ptr @up_deref(i64 %dst_h, i32 2147483647, i32 %line, i32 %col)
  %ddp = getelementptr %UpList, ptr %dst_p, i32 0, i32 0
  %ddata = load ptr, ptr %ddp
  %less = icmp ult i64 %slen, %out_len
  %copy_n = select i1 %less, i64 %slen, i64 %out_len
  %is_prim = icmp eq i8 %elem_kind, 0
  br i1 %is_prim, label %prim_copy, label %managed_loop_pre
prim_copy:
  %has_copy = icmp ugt i64 %copy_n, 0
  br i1 %has_copy, label %do_memcpy, label %done
do_memcpy:
  %bytes = mul i64 %copy_n, %elem_size
  %mc = call ptr @memcpy(ptr %ddata, ptr %sdata, i64 %bytes)
  br label %done
managed_loop_pre:
  %is_handle = icmp eq i8 %elem_kind, 1
  br label %mloop
mloop:
  %i = phi i64 [ 0, %managed_loop_pre ], [ %i_next, %mlatch ]
  %mdone = icmp uge i64 %i, %out_len
  br i1 %mdone, label %done, label %mbody
mbody:
  %in_src = icmp ult i64 %i, %copy_n
  br i1 %is_handle, label %m_handle, label %m_str
m_handle:
  br i1 %in_src, label %mh_copy, label %mlatch
mh_copy:
  %shp = getelementptr i64, ptr %sdata, i64 %i
  %dhp = getelementptr i64, ptr %ddata, i64 %i
  %hv = load i64, ptr %shp
  call void @up_mark_shared(i64 %hv)
  call void @up_promote(i64 %hv, i32 %sc)
  store i64 %hv, ptr %dhp
  br label %mlatch
m_str:
  %dsp = getelementptr ptr, ptr %ddata, i64 %i
  br i1 %in_src, label %ms_copy, label %ms_pad
ms_copy:
  %ssp = getelementptr ptr, ptr %sdata, i64 %i
  %sv = load ptr, ptr %ssp
  call void @up_str_promote(ptr %sv, i32 %sc)
  store ptr %sv, ptr %dsp
  br label %mlatch
ms_pad:
  store ptr @.rt_str_empty, ptr %dsp
  br label %mlatch
mlatch:
  %i_next = add i64 %i, 1
  br label %mloop
done:
  ret i64 %dst_h
}

define internal i64 @up_list_repeat(i64 %h, i64 %count, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %pos = icmp sgt i64 %count, 0
  %cnt = select i1 %pos, i64 %count, i64 0
  %tot = mul i64 %len, %cnt
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %tot, i64 %esz, i8 %ek, i32 %line, i32 %col)
  %empty = icmp eq i64 %tot, 0
  br i1 %empty, label %done, label %fill
fill:
  %op = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 %line, i32 %col)
  %odp = getelementptr %UpList, ptr %op, i32 0, i32 0
  %odata = load ptr, ptr %odp
  %chunk_bytes = mul i64 %len, %esz
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %mark_h_loop, label %copy_loop
mark_h_loop:
  %hi = phi i64 [ 0, %fill ], [ %hi_n, %mark_h_body ]
  %hd = icmp uge i64 %hi, %len
  br i1 %hd, label %copy_loop, label %mark_h_body
mark_h_body:
  %hp = getelementptr i64, ptr %data, i64 %hi
  %hv = load i64, ptr %hp
  call void @up_mark_shared(i64 %hv)
  %hi_n = add i64 %hi, 1
  br label %mark_h_loop
copy_loop:
  %ci = phi i64 [ 0, %fill ], [ 0, %mark_h_loop ], [ %ci_n, %copy_body ]
  %cd = icmp uge i64 %ci, %cnt
  br i1 %cd, label %done, label %copy_body
copy_body:
  %off = mul i64 %ci, %chunk_bytes
  %dst = getelementptr i8, ptr %odata, i64 %off
  %m = call ptr @memcpy(ptr %dst, ptr %data, i64 %chunk_bytes)
  %ci_n = add i64 %ci, 1
  br label %copy_loop
done:
  ret i64 %out_h
}

; === Structural Hashing, Freezing, & O(1) Fast-Path Comparison ===
define internal i64 @up_hash_i64(i64 %x) alwaysinline nounwind {
entry:
  %x1 = lshr i64 %x, 30
  %x2 = xor i64 %x, %x1
  %x3 = mul i64 %x2, -4658895280553007687
  %x4 = lshr i64 %x3, 27
  %x5 = xor i64 %x3, %x4
  %x6 = mul i64 %x5, -7723592293110705685
  %x7 = lshr i64 %x6, 31
  %r = xor i64 %x6, %x7
  ret i64 %r
}

define internal i64 @up_hash_f64(double %x) alwaysinline nounwind {
entry:
  %is0 = fcmp oeq double %x, 0.0
  %nx = select i1 %is0, double 0.0, double %x
  %bits = bitcast double %nx to i64
  %r = call i64 @up_hash_i64(i64 %bits)
  ret i64 %r
}

define internal i64 @up_hash_str(ptr %s) alwaysinline nounwind {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret0, label %go
ret0:
  ret i64 0
go:
  %h = call i64 @up_fnv1a(ptr %s)
  ret i64 %h
}

define internal i64 @up_list_hash(i64 %h) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 0, i32 0)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %ret_cached, label %compute
ret_cached:
  %chp = getelementptr %UpList, ptr %pay, i32 0, i32 6
  %ch = load i64, ptr %chp
  ret i64 %ch
compute:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %seed = call i64 @up_hash_i64(i64 %len)
  %is_str = icmp eq i8 %ek, 2
  br i1 %is_str, label %sloop, label %chk_sz
chk_sz:
  %is1 = icmp eq i64 %esz, 1
  br i1 %is1, label %bloop, label %iloop
sloop:
  %si = phi i64 [ 0, %compute ], [ %si_n, %sbody ]
  %sh = phi i64 [ %seed, %compute ], [ %sh_n, %sbody ]
  %sd = icmp uge i64 %si, %len
  br i1 %sd, label %ret_s, label %sbody
sbody:
  %sep = getelementptr ptr, ptr %data, i64 %si
  %sp = load ptr, ptr %sep
  %eh = call i64 @up_hash_str(ptr %sp)
  %sm = mul i64 %sh, 1099511628211
  %sh_n = xor i64 %sm, %eh
  %si_n = add i64 %si, 1
  br label %sloop
ret_s:
  ret i64 %sh
bloop:
  %bi = phi i64 [ 0, %chk_sz ], [ %bi_n, %bbody ]
  %bh = phi i64 [ %seed, %chk_sz ], [ %bh_n, %bbody ]
  %bd = icmp uge i64 %bi, %len
  br i1 %bd, label %ret_b, label %bbody
bbody:
  %bep = getelementptr i8, ptr %data, i64 %bi
  %bv = load i8, ptr %bep
  %bv64 = zext i8 %bv to i64
  %bm = mul i64 %bh, 1099511628211
  %bh_n = xor i64 %bm, %bv64
  %bi_n = add i64 %bi, 1
  br label %bloop
ret_b:
  ret i64 %bh
iloop:
  %ii = phi i64 [ 0, %chk_sz ], [ %ii_n, %ibody ]
  %ih = phi i64 [ %seed, %chk_sz ], [ %ih_n, %ibody ]
  %id = icmp uge i64 %ii, %len
  br i1 %id, label %ret_i, label %ibody
ibody:
  %iep = getelementptr i64, ptr %data, i64 %ii
  %iv = load i64, ptr %iep
  %iev = call i64 @up_hash_i64(i64 %iv)
  %im = mul i64 %ih, 1099511628211
  %ih_n = xor i64 %im, %iev
  %ii_n = add i64 %ii, 1
  br label %iloop
ret_i:
  ret i64 %ih
}

define internal i64 @up_list_freeze(i64 %h) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 0, i32 0)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %already = icmp ne i8 %frz, 0
  br i1 %already, label %done, label %do_freeze
do_freeze:
  %hv = call i64 @up_list_hash(i64 %h)
  %chp = getelementptr %UpList, ptr %pay, i32 0, i32 6
  store i64 %hv, ptr %chp
  store i8 1, ptr %fp
  br label %done
done:
  ret i64 %h
}

define internal i1 @up_list_is_frozen(i64 %h) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 0, i32 0)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %r = icmp ne i8 %frz, 0
  ret i1 %r
}

; O(1) fast-path structural list equality:
; 1) same handle -> O(1) true
; 2) different len -> O(1) false
; 3) both frozen & cached_hash differs -> O(1) false (zero element scan!)
; 4) elementwise memcmp / strcmp
define internal i1 @up_list_eq(i64 %ha, i64 %hb) {
entry:
  %same = icmp eq i64 %ha, %hb
  br i1 %same, label %ret_t, label %chk_nil
chk_nil:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %anyz = or i1 %za, %zb
  br i1 %anyz, label %ret_f, label %deref
deref:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %chk_hash, label %ret_f
chk_hash:
  %fap = getelementptr %UpList, ptr %pa, i32 0, i32 5
  %fbp = getelementptr %UpList, ptr %pb, i32 0, i32 5
  %fa = load i8, ptr %fap
  %fb = load i8, ptr %fbp
  %fa1 = icmp ne i8 %fa, 0
  %fb1 = icmp ne i8 %fb, 0
  %both_f = and i1 %fa1, %fb1
  br i1 %both_f, label %cmp_hash, label %scan
cmp_hash:
  %hap = getelementptr %UpList, ptr %pa, i32 0, i32 6
  %hbp = getelementptr %UpList, ptr %pb, i32 0, i32 6
  %hva = load i64, ptr %hap
  %hvb = load i64, ptr %hbp
  %heq = icmp eq i64 %hva, %hvb
  br i1 %heq, label %scan, label %ret_f
scan:
  %empty = icmp eq i64 %la, 0
  br i1 %empty, label %ret_t, label %do_scan
do_scan:
  %dap = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %dbp = getelementptr %UpList, ptr %pb, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pa, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pa, i32 0, i32 4
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %is_str = icmp eq i8 %ek, 2
  br i1 %is_str, label %sloop, label %raw_cmp
raw_cmp:
  %bytes = mul i64 %la, %esz
  %mc = call i32 @memcmp(ptr %da, ptr %db, i64 %bytes)
  %mr = icmp eq i32 %mc, 0
  ret i1 %mr
sloop:
  %i = phi i64 [ 0, %do_scan ], [ %i_n, %snext ]
  %done = icmp uge i64 %i, %la
  br i1 %done, label %ret_t, label %sbody
sbody:
  %sa_p = getelementptr ptr, ptr %da, i64 %i
  %sb_p = getelementptr ptr, ptr %db, i64 %i
  %sa = load ptr, ptr %sa_p
  %sb = load ptr, ptr %sb_p
  %sc = call i32 @up_str_cmp(ptr %sa, ptr %sb)
  %seq = icmp eq i32 %sc, 0
  br i1 %seq, label %snext, label %ret_f
snext:
  %i_n = add i64 %i, 1
  br label %sloop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_list_append_all(i64 %dst, i64 %src) {
entry:
  %zs = icmp eq i64 %src, 0
  br i1 %zs, label %done, label %prep
prep:
  %ps = call ptr @up_deref(i64 %src, i32 2147483647, i32 0, i32 0)
  %sdp = getelementptr %UpList, ptr %ps, i32 0, i32 0
  %slp = getelementptr %UpList, ptr %ps, i32 0, i32 1
  %sep = getelementptr %UpList, ptr %ps, i32 0, i32 3
  %skp = getelementptr %UpList, ptr %ps, i32 0, i32 4
  %sdata = load ptr, ptr %sdp
  %slen = load i64, ptr %slp
  %esz = load i64, ptr %sep
  %ek = load i8, ptr %skp
  %dsc = call i32 @up_handle_owner_scope(i64 %dst)
  br label %loop
loop:
  %i = phi i64 [ 0, %prep ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %slen
  br i1 %end, label %done, label %body
body:
  %off = mul i64 %i, %esz
  %src_p = getelementptr i8, ptr %sdata, i64 %off
  %dst_p = call ptr @up_list_push_slot(i64 %dst, i32 0, i32 0)
  %mc = call ptr @memcpy(ptr %dst_p, ptr %src_p, i64 %esz)
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %prom_h, label %chk_s
prom_h:
  %vh = load i64, ptr %dst_p
  call void @up_mark_shared(i64 %vh)
  call void @up_promote(i64 %vh, i32 %dsc)
  br label %latch
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %prom_s, label %latch
prom_s:
  %vs = load ptr, ptr %dst_p
  call void @up_str_promote(ptr %vs, i32 %dsc)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %dst
}

define internal void @up_list_union_scan(i64 %out, i64 %seen, i64 %src, i64 %esz, i8 %ek) {
entry:
  %ps = call ptr @up_deref(i64 %src, i32 2147483647, i32 0, i32 0)
  %sdp = getelementptr %UpList, ptr %ps, i32 0, i32 0
  %slp = getelementptr %UpList, ptr %ps, i32 0, i32 1
  %sdata = load ptr, ptr %sdp
  %slen = load i64, ptr %slp
  %osc = call i32 @up_handle_owner_scope(i64 %out)
  %is_b1 = icmp eq i64 %esz, 1
  %is_s = icmp eq i8 %ek, 2
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %slen
  br i1 %end, label %done, label %body
body:
  %off = mul i64 %i, %esz
  %ep = getelementptr i8, ptr %sdata, i64 %off
  br i1 %is_b1, label %ld1, label %ld8
ld1:
  %b1 = load i8, ptr %ep
  %k1 = zext i8 %b1 to i64
  br label %chk
ld8:
  %k8 = load i64, ptr %ep
  br label %chk
chk:
  %kbits = phi i64 [ %k1, %ld1 ], [ %k8, %ld8 ]
  %has = call i1 @up_gmap_has(i64 %seen, i64 %kbits)
  br i1 %has, label %latch, label %add_el
add_el:
  %ign = call i64 @up_gmap_set(i64 %seen, i64 %kbits, i64 1)
  %slot = call ptr @up_list_push_slot(i64 %out, i32 0, i32 0)
  br i1 %is_b1, label %st1, label %st8
st1:
  %tb = trunc i64 %kbits to i8
  store i8 %tb, ptr %slot
  br label %latch
st8:
  store i64 %kbits, ptr %slot
  br i1 %is_s, label %prom_s, label %latch
prom_s:
  %sp = inttoptr i64 %kbits to ptr
  call void @up_str_promote(ptr %sp, i32 %osc)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal i64 @up_list_union(i64 %ha, i64 %hb, i8 %key_is_str) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %esp = getelementptr %UpList, ptr %pa, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pa, i32 0, i32 4
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %sc = call i32 @up_scope_current()
  %out = call i64 @up_list_new(i32 %sc, i64 0, i64 %esz, i8 %ek, i32 0, i32 0)
  %seen = call i64 @up_gmap_new(i8 %key_is_str, i8 0)
  call void @up_list_union_scan(i64 %out, i64 %seen, i64 %ha, i64 %esz, i8 %ek)
  call void @up_list_union_scan(i64 %out, i64 %seen, i64 %hb, i64 %esz, i8 %ek)
  call void @up_down_handle(i64 %seen, i32 0, i32 0)
  ret i64 %out
}

define internal i64 @up_list_intersect(i64 %ha, i64 %hb, i8 %key_is_str) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %esp = getelementptr %UpList, ptr %pa, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pa, i32 0, i32 4
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %sc = call i32 @up_scope_current()
  %out = call i64 @up_list_new(i32 %sc, i64 0, i64 %esz, i8 %ek, i32 0, i32 0)
  %bset = call i64 @up_gmap_new(i8 %key_is_str, i8 0)
  %seen = call i64 @up_gmap_new(i8 %key_is_str, i8 0)
  %is_b1 = icmp eq i64 %esz, 1
  %is_s = icmp eq i8 %ek, 2
  ; Index all elements of hb into bset in O(|hb|)
  %bdp = getelementptr %UpList, ptr %pb, i32 0, i32 0
  %blp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %bdata = load ptr, ptr %bdp
  %blen = load i64, ptr %blp
  br label %bloop
bloop:
  %bi = phi i64 [ 0, %entry ], [ %bi_n, %blatch ]
  %bend = icmp uge i64 %bi, %blen
  br i1 %bend, label %scan_a, label %bbody
bbody:
  %boff = mul i64 %bi, %esz
  %bep = getelementptr i8, ptr %bdata, i64 %boff
  br i1 %is_b1, label %bld1, label %bld8
bld1:
  %bb1 = load i8, ptr %bep
  %bk1 = zext i8 %bb1 to i64
  br label %bins
bld8:
  %bk8 = load i64, ptr %bep
  br label %bins
bins:
  %bk = phi i64 [ %bk1, %bld1 ], [ %bk8, %bld8 ]
  %ignb = call i64 @up_gmap_set(i64 %bset, i64 %bk, i64 1)
  br label %blatch
blatch:
  %bi_n = add i64 %bi, 1
  br label %bloop
scan_a:
  %adp = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %alp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %adata = load ptr, ptr %adp
  %alen = load i64, ptr %alp
  br label %aloop
aloop:
  %ai = phi i64 [ 0, %scan_a ], [ %ai_n, %alatch ]
  %aend = icmp uge i64 %ai, %alen
  br i1 %aend, label %finish, label %abody
abody:
  %aoff = mul i64 %ai, %esz
  %aep = getelementptr i8, ptr %adata, i64 %aoff
  br i1 %is_b1, label %ald1, label %ald8
ald1:
  %ab1 = load i8, ptr %aep
  %ak1 = zext i8 %ab1 to i64
  br label %achk
ald8:
  %ak8 = load i64, ptr %aep
  br label %achk
achk:
  %ak = phi i64 [ %ak1, %ald1 ], [ %ak8, %ald8 ]
  %in_b = call i1 @up_gmap_has(i64 %bset, i64 %ak)
  br i1 %in_b, label %achk_seen, label %alatch
achk_seen:
  %already = call i1 @up_gmap_has(i64 %seen, i64 %ak)
  br i1 %already, label %alatch, label %apush
apush:
  %igna = call i64 @up_gmap_set(i64 %seen, i64 %ak, i64 1)
  %aslot = call ptr @up_list_push_slot(i64 %out, i32 0, i32 0)
  br i1 %is_b1, label %ast1, label %ast8
ast1:
  %atb = trunc i64 %ak to i8
  store i8 %atb, ptr %aslot
  br label %alatch
ast8:
  store i64 %ak, ptr %aslot
  br i1 %is_s, label %aprom_s, label %alatch
aprom_s:
  %asp = inttoptr i64 %ak to ptr
  call void @up_str_promote(ptr %asp, i32 %sc)
  br label %alatch
alatch:
  %ai_n = add i64 %ai, 1
  br label %aloop
finish:
  call void @up_down_handle(i64 %bset, i32 0, i32 0)
  call void @up_down_handle(i64 %seen, i32 0, i32 0)
  ret i64 %out
}

define internal ptr @up_str_clone_raw(ptr %s) {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret_z, label %copy
ret_z:
  ret ptr null
copy:
  %n = call i64 @strlen(ptr %s)
  %n1 = add i64 %n, 1
  %dst = call ptr @malloc(i64 %n1)
  %mc = call ptr @memcpy(ptr %dst, ptr %s, i64 %n1)
  ret ptr %dst
}

define internal ptr @up_str_adopt_raw(ptr %raw) {
entry:
  %z = icmp eq ptr %raw, null
  br i1 %z, label %ret_empty, label %copy
ret_empty:
  %e = call ptr @up_str_alloc(i64 0)
  store i8 0, ptr %e
  ret ptr %e
copy:
  %n = call i64 @strlen(ptr %raw)
  %dst = call ptr @up_str_alloc(i64 %n)
  %n1 = add i64 %n, 1
  %mc = call ptr @memcpy(ptr %dst, ptr %raw, i64 %n1)
  call void @free(ptr %raw)
  ret ptr %dst
}

; === String helpers (scope-owned dynamic strings) ===
define internal ptr @up_str_alloc(i64 %len) {
entry:
  %sz = add i64 %len, 1
  %p = call ptr @malloc(i64 %sz)
  %ok = icmp ne ptr %p, null
  br i1 %ok, label %reg, label %oom
oom:
  call void @up_oom()
  unreachable
reg:
  %zp = getelementptr i8, ptr %p, i64 %len
  store i8 0, ptr %zp
  %top = load i32, ptr @up_g_scope_top
  %z = icmp eq i32 %top, 0
  %sc = select i1 %z, i32 1, i32 %top
  call void @up_scope_add_str(i32 %sc, ptr %p)
  ret ptr %p
}

define internal ptr @up_str_concat(ptr %a_in, ptr %b_in) {
entry:
  %az = icmp eq ptr %a_in, null
  %bz = icmp eq ptr %b_in, null
  %a = select i1 %az, ptr @.rt_str_empty, ptr %a_in
  %b = select i1 %bz, ptr @.rt_str_empty, ptr %b_in
  %la = call i64 @strlen(ptr %a)
  %lb = call i64 @strlen(ptr %b)
  %tot = add i64 %la, %lb
  %res = call ptr @up_str_alloc(i64 %tot)
  %m1 = call ptr @memcpy(ptr %res, ptr %a, i64 %la)
  %dst2 = getelementptr i8, ptr %res, i64 %la
  %m2 = call ptr @memcpy(ptr %dst2, ptr %b, i64 %lb)
  %endp = getelementptr i8, ptr %res, i64 %tot
  store i8 0, ptr %endp
  ret ptr %res
}

define internal i64 @up_str_len(ptr %s) inlinehint {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret0, label %lookup
ret0:
  ret i64 0
lookup:
  %ent = call ptr @up_strmap_find(ptr %s)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %fallback_lit, label %has_ent
has_ent:
  %lnp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 1
  %ln = load i64, ptr %lnp
  %known = icmp sge i64 %ln, 0
  br i1 %known, label %ret_ln, label %compute_store
ret_ln:
  ret i64 %ln
compute_store:
  %n1 = call i64 @strlen(ptr %s)
  store i64 %n1, ptr %lnp
  ret i64 %n1
fallback_lit:
  %n2 = call i64 @strlen(ptr %s)
  ret i64 %n2
}

define internal i8 @up_str_byte_at(ptr %s, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %len = call i64 @up_str_len(ptr %s)
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %ep = getelementptr i8, ptr %s, i64 %idx
  %b = load i8, ptr %ep
  ret i8 %b
}

define internal i64 @up_str_byte_at_i64(ptr %s, i64 %idx) inlinehint {
entry:
  %b = call i8 @up_str_byte_at(ptr %s, i64 %idx, i32 0, i32 0)
  %r = zext i8 %b to i64
  ret i64 %r
}

define internal ptr @up_str_char_at(ptr %s, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %inited = load i8, ptr @up_g_char_tbl_ok
  %need = icmp eq i8 %inited, 0
  br i1 %need, label %init_loop, label %lookup
init_loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %init_body ]
  %done = icmp uge i64 %i, 256
  br i1 %done, label %init_fin, label %init_body
init_body:
  %off = shl i64 %i, 1
  %p = getelementptr [512 x i8], ptr @up_g_char_tbl, i64 0, i64 %off
  %b8 = trunc i64 %i to i8
  store i8 %b8, ptr %p
  %ni = add i64 %i, 1
  br label %init_loop
init_fin:
  store i8 1, ptr @up_g_char_tbl_ok
  br label %lookup
lookup:
  %b = call i8 @up_str_byte_at(ptr %s, i64 %idx, i32 %line, i32 %col)
  %bi = zext i8 %b to i64
  %boff = shl i64 %bi, 1
  %res = getelementptr [512 x i8], ptr @up_g_char_tbl, i64 0, i64 %boff
  ret ptr %res
}

define internal i32 @up_str_cmp(ptr %a_in, ptr %b_in) inlinehint {
entry:
  %az = icmp eq ptr %a_in, null
  %bz = icmp eq ptr %b_in, null
  %a = select i1 %az, ptr @.rt_str_empty, ptr %a_in
  %b = select i1 %bz, ptr @.rt_str_empty, ptr %b_in
  %r = call i32 @strcmp(ptr %a, ptr %b)
  ret i32 %r
}

define internal ptr @up_int_to_str(i64 %v) {
entry:
  %buf = alloca [64 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.rt_fmt_i64, i64 %v)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_alloc(i64 %n64)
  %n1 = add i64 %n64, 1
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n1)
  ret ptr %res
}

define internal ptr @up_float_to_str(double %v) {
entry:
  %buf = alloca [64 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.rt_fmt_f64, double %v)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_alloc(i64 %n64)
  %n1 = add i64 %n64, 1
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n1)
  ret ptr %res
}

define internal ptr @up_format_float(double %v, i64 %prec) {
entry:
  %buf = alloca [128 x i8], align 1
  %p32 = trunc i64 %prec to i32
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 128, ptr @.rt_fmt_fprec, i32 %p32, double %v)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_alloc(i64 %n64)
  %n1 = add i64 %n64, 1
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n1)
  ret ptr %res
}

define internal ptr @up_bool_to_str(i8 %v) inlinehint {
entry:
  %t = icmp ne i8 %v, 0
  %res = select i1 %t, ptr @.rt_str_true, ptr @.rt_str_false
  ret ptr %res
}

define internal ptr @up_byte_to_str(i8 %v) {
entry:
  %res = call ptr @up_str_alloc(i64 1)
  store i8 %v, ptr %res
  %p1 = getelementptr i8, ptr %res, i64 1
  store i8 0, ptr %p1
  ret ptr %res
}

define internal ptr @up_handle_to_str(i64 %h) {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %ret_nil, label %check
ret_nil:
  ret ptr @.rt_str_nil
check:
  %alive = call i8 @up_is_alive(i64 %h)
  %ok = icmp ne i8 %alive, 0
  br i1 %ok, label %fmt, label %ret_freed
ret_freed:
  ret ptr @.rt_str_freed
fmt:
  %idx = trunc i64 %h to i32
  %slots = load ptr, ptr @up_g_slots
  %i64 = zext i32 %idx to i64
  %s = getelementptr %UpSlot, ptr %slots, i64 %i64
  %di_p = getelementptr %UpSlot, ptr %s, i32 0, i32 9
  %di = load i32, ptr %di_p
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %tn_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 0
  %tn = load ptr, ptr %tn_p
  %buf = alloca [96 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 96, ptr @.rt_fmt_handle, ptr %tn, i32 %idx)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_alloc(i64 %n64)
  %n1 = add i64 %n64, 1
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n1)
  ret ptr %res
}

; === High-resolution monotonic timer (milliseconds) ===
define internal i64 @up_clock_ms() {
entry:
  %ts = alloca %UpTimespec, align 8
  %rc = call i32 @clock_gettime(i32 1, ptr %ts)
  %sp = getelementptr %UpTimespec, ptr %ts, i32 0, i32 0
  %np = getelementptr %UpTimespec, ptr %ts, i32 0, i32 1
  %sec = load i64, ptr %sp
  %nsec = load i64, ptr %np
  %ms1 = mul i64 %sec, 1000
  %ms2 = sdiv i64 %nsec, 1000000
  %res = add i64 %ms1, %ms2
  ret i64 %res
}

; === Safe integer division and modulo ===
define internal i64 @up_div_i64(i64 %a, i64 %b, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_div0, i32 %line, i32 %col)
  unreachable
ok:
  %r = sdiv i64 %a, %b
  ret i64 %r
}

define internal i64 @up_mod_i64(i64 %a, i64 %b, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_mod0, i32 %line, i32 %col)
  unreachable
ok:
  %r = srem i64 %a, %b
  ret i64 %r
}

define internal i64 @up_floordiv_i64(i64 %a, i64 %b, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_div0, i32 %line, i32 %col)
  unreachable
ok:
  %q = sdiv i64 %a, %b
  %r = srem i64 %a, %b
  %r_nz = icmp ne i64 %r, 0
  %x = xor i64 %a, %b
  %diff_sign = icmp slt i64 %x, 0
  %adj = and i1 %r_nz, %diff_sign
  %qm1 = sub i64 %q, 1
  %res = select i1 %adj, i64 %qm1, i64 %q
  ret i64 %res
}

define internal i64 @up_pow_i64(i64 %base_in, i64 %exp_in) nounwind {
entry:
  %neg = icmp slt i64 %exp_in, 0
  br i1 %neg, label %ret0, label %loop
ret0:
  ret i64 0
loop:
  %res = phi i64 [ 1, %entry ], [ %res_n, %step ]
  %b = phi i64 [ %base_in, %entry ], [ %b_n, %step ]
  %e = phi i64 [ %exp_in, %entry ], [ %e_n, %step ]
  %done = icmp eq i64 %e, 0
  br i1 %done, label %finish, label %step
step:
  %odd = and i64 %e, 1
  %is_odd = icmp ne i64 %odd, 0
  %mul_r = mul i64 %res, %b
  %res_n = select i1 %is_odd, i64 %mul_r, i64 %res
  %b_n = mul i64 %b, %b
  %e_n = lshr i64 %e, 1
  br label %loop
finish:
  ret i64 %res
}

; === Print helpers ===
define internal void @up_print_int(i64 %v) {
entry:
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_i64, i64 %v)
  ret void
}

define internal void @up_print_float(double %v) {
entry:
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_f64, double %v)
  ret void
}

define internal void @up_print_bool(i8 %v) {
entry:
  %s = call ptr @up_bool_to_str(i8 %v)
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_str, ptr %s)
  ret void
}

define internal void @up_print_byte(i8 %v) {
entry:
  %c = zext i8 %v to i32
  %r = call i32 @putchar(i32 %c)
  ret void
}

define internal void @up_print_str(ptr %s) {
entry:
  %z = icmp eq ptr %s, null
  %p = select i1 %z, ptr @.rt_str_empty, ptr %s
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_str, ptr %p)
  ret void
}

define internal void @up_print_nil() {
entry:
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_str, ptr @.rt_str_nil)
  ret void
}

define internal void @up_print_handle(i64 %h) {
entry:
  %s = call ptr @up_handle_to_str(i64 %h)
  %r = call i32 (ptr, ...) @printf(ptr @.rt_fmt_str, ptr %s)
  ret void
}

define internal void @up_print_space() {
entry:
  %r = call i32 @putchar(i32 32)
  ret void
}

define internal void @up_print_newline() {
entry:
  %r = call i32 @putchar(i32 10)
  %f = call i32 @fflush(ptr null)
  ret void
}

define internal i64 @up_list_cap(i64 %h, i32 %line, i32 %col) alwaysinline {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %cp = getelementptr %UpList, ptr %pay, i32 0, i32 2
  %cap = load i64, ptr %cp, !tbaa !15
  ret i64 %cap
}

define internal void @up_list_reserve(i64 %h, i64 %additional, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %neg = icmp sle i64 %additional, 0
  br i1 %neg, label %done, label %chk
chk:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %cp = getelementptr %UpList, ptr %pay, i32 0, i32 2
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %esz = load i64, ptr %esp
  %req = add i64 %len, %additional
  %ovf0 = icmp slt i64 %req, %len
  br i1 %ovf0, label %oom, label %cmp_cap
cmp_cap:
  %need = icmp sgt i64 %req, %cap
  br i1 %need, label %grow, label %done
grow:
  %dbl = shl i64 %cap, 1
  %use_req = icmp sgt i64 %req, %dbl
  %ncap = select i1 %use_req, i64 %req, i64 %dbl
  %gmul = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %ncap, i64 %esz)
  %bytes = extractvalue { i64, i1 } %gmul, 0
  %govf = extractvalue { i64, i1 } %gmul, 1
  br i1 %govf, label %oom, label %do_realloc
do_realloc:
  %old = load ptr, ptr %dp
  %nb = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %nb, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %nb, ptr %dp
  store i64 %ncap, ptr %cp
  br label %done
done:
  ret void
}

define internal void @up_list_clear(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %ek = load i8, ptr %ekp
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %free_h_loop, label %chk_s
free_h_loop:
  %hi = phi i64 [ %len, %cont ], [ %hi_dec, %free_h_body ]
  %h_done = icmp eq i64 %hi, 0
  br i1 %h_done, label %reset, label %free_h_body
free_h_body:
  %hi_dec = sub i64 %hi, 1
  %hp = getelementptr i64, ptr %data, i64 %hi_dec
  %hv = load i64, ptr %hp
  store i64 0, ptr %hp
  call void @up_overwrite(i64 %hv, i64 0, i32 0)
  br label %free_h_loop
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %free_s_prep, label %reset
free_s_prep:
  %ow = call i32 @up_handle_owner_scope(i64 %h)
  br label %free_s_loop
free_s_loop:
  %si = phi i64 [ %len, %free_s_prep ], [ %si_dec, %free_s_body ]
  %s_done = icmp eq i64 %si, 0
  br i1 %s_done, label %reset, label %free_s_body
free_s_body:
  %si_dec = sub i64 %si, 1
  %sp_p = getelementptr ptr, ptr %data, i64 %si_dec
  %sp = load ptr, ptr %sp_p
  store ptr null, ptr %sp_p
  call void @up_str_free_owned(ptr %sp, i32 %ow)
  br label %free_s_loop
reset:
  store i64 0, ptr %lp
  ret void
}

define internal void @up_list_reverse(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %small = icmp ule i64 %len, 1
  br i1 %small, label %done, label %init
init:
  %r0 = sub i64 %len, 1
  %is1 = icmp eq i64 %esz, 1
  br i1 %is1, label %loop1, label %loop8
loop1:
  %l1 = phi i64 [ 0, %init ], [ %l1_n, %body1 ]
  %r1 = phi i64 [ %r0, %init ], [ %r1_n, %body1 ]
  %c1 = icmp ult i64 %l1, %r1
  br i1 %c1, label %body1, label %done
body1:
  %pa1 = getelementptr i8, ptr %data, i64 %l1
  %pb1 = getelementptr i8, ptr %data, i64 %r1
  %va1 = load i8, ptr %pa1
  %vb1 = load i8, ptr %pb1
  store i8 %vb1, ptr %pa1
  store i8 %va1, ptr %pb1
  %l1_n = add i64 %l1, 1
  %r1_n = sub i64 %r1, 1
  br label %loop1
loop8:
  %l8 = phi i64 [ 0, %init ], [ %l8_n, %body8 ]
  %r8 = phi i64 [ %r0, %init ], [ %r8_n, %body8 ]
  %c8 = icmp ult i64 %l8, %r8
  br i1 %c8, label %body8, label %done
body8:
  %pa8 = getelementptr i64, ptr %data, i64 %l8
  %pb8 = getelementptr i64, ptr %data, i64 %r8
  %va8 = load i64, ptr %pa8
  %vb8 = load i64, ptr %pb8
  store i64 %vb8, ptr %pa8
  store i64 %va8, ptr %pb8
  %l8_n = add i64 %l8, 1
  %r8_n = sub i64 %r8, 1
  br label %loop8
done:
  ret void
}

define internal ptr @up_list_first_slot(i64 %h, i32 %line, i32 %col) inlinehint {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  ret ptr %data
}

define internal ptr @up_list_last_slot(i64 %h, i32 %line, i32 %col) inlinehint {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %data = load ptr, ptr %dp
  %esz = load i64, ptr %esp
  %last = sub i64 %len, 1
  %off = mul i64 %last, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  ret ptr %ep
}

define internal ptr @up_list_insert_slot(i64 %h, i64 %idx, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %chk_bounds
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %gt = icmp sgt i64 %idx, %len
  %oob = or i1 %neg, %gt
  br i1 %oob, label %err_oob, label %do_ins
err_oob:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
do_ins:
  %end_slot = call ptr @up_list_push_slot(i64 %h, i32 %line, i32 %col)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %data = load ptr, ptr %dp
  %esz = load i64, ptr %esp
  %off = mul i64 %idx, %esz
  %dst_p = getelementptr i8, ptr %data, i64 %off
  %tail_cnt = sub i64 %len, %idx
  %need_mv = icmp sgt i64 %tail_cnt, 0
  br i1 %need_mv, label %shift, label %ret_p
shift:
  %dst_next = getelementptr i8, ptr %dst_p, i64 %esz
  %mv_bytes = mul i64 %tail_cnt, %esz
  %ign = call ptr @memmove(ptr %dst_next, ptr %dst_p, i64 %mv_bytes)
  br label %ret_p
ret_p:
  ret ptr %dst_p
}

define internal i64 @up_list_remove(i64 %h, i64 %idx, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %chk_bounds
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %ge = icmp sge i64 %idx, %len
  %oob = or i1 %neg, %ge
  br i1 %oob, label %err_oob, label %do_rem
err_oob:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
do_rem:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %off = mul i64 %idx, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  %is1 = icmp eq i64 %esz, 1
  br i1 %is1, label %ld1, label %ld8
ld1:
  %b1 = load i8, ptr %ep
  %v1 = zext i8 %b1 to i64
  br label %shift_chk
ld8:
  %v8 = load i64, ptr %ep
  br label %shift_chk
shift_chk:
  %val = phi i64 [ %v1, %ld1 ], [ %v8, %ld8 ]
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  %tail = sub i64 %nlen, %idx
  %need_mv = icmp sgt i64 %tail, 0
  br i1 %need_mv, label %shift, label %demote_chk
shift:
  %src_p = getelementptr i8, ptr %ep, i64 %esz
  %mv_bytes = mul i64 %tail, %esz
  %ign = call ptr @memmove(ptr %ep, ptr %src_p, i64 %mv_bytes)
  br label %demote_chk
demote_chk:
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %dem_h, label %chk_s
dem_h:
  call void @up_demote_if_unique(i64 %val)
  ret i64 %val
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %dem_s, label %done
dem_s:
  %sp = inttoptr i64 %val to ptr
  call void @up_str_demote_if_unique(ptr %sp)
  ret i64 %val
done:
  ret i64 %val
}

define internal i64 @up_list_swap_remove(i64 %h, i64 %idx, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %chk_bounds
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %ge = icmp sge i64 %idx, %len
  %oob = or i1 %neg, %ge
  br i1 %oob, label %err_oob, label %do_rem
err_oob:
  call void @up_fail(ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
do_rem:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  %off = mul i64 %idx, %esz
  %ep = getelementptr i8, ptr %data, i64 %off
  %loff = mul i64 %nlen, %esz
  %lep = getelementptr i8, ptr %data, i64 %loff
  %is1 = icmp eq i64 %esz, 1
  br i1 %is1, label %sw1, label %sw8
sw1:
  %b1 = load i8, ptr %ep
  %lb1 = load i8, ptr %lep
  store i8 %lb1, ptr %ep
  %v1 = zext i8 %b1 to i64
  br label %demote_chk
sw8:
  %v8 = load i64, ptr %ep
  %lv8 = load i64, ptr %lep
  store i64 %lv8, ptr %ep
  br label %demote_chk
demote_chk:
  %val = phi i64 [ %v1, %sw1 ], [ %v8, %sw8 ]
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %dem_h, label %chk_s
dem_h:
  call void @up_demote_if_unique(i64 %val)
  ret i64 %val
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %dem_s, label %done
dem_s:
  %sp = inttoptr i64 %val to ptr
  call void @up_str_demote_if_unique(ptr %sp)
  ret i64 %val
done:
  ret i64 %val
}

define internal i64 @up_list_index_of(i64 %h, i64 %val_bits) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %is_s = icmp eq i8 %ek, 2
  %is1 = icmp eq i64 %esz, 1
  %target_sp = inttoptr i64 %val_bits to ptr
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %not_found, label %body
body:
  br i1 %is_s, label %cmp_s, label %chk1
cmp_s:
  %sp_p = getelementptr ptr, ptr %data, i64 %i
  %sp = load ptr, ptr %sp_p
  %scmp = call i32 @up_str_cmp(ptr %sp, ptr %target_sp)
  %seq = icmp eq i32 %scmp, 0
  br i1 %seq, label %found, label %latch
chk1:
  br i1 %is1, label %cmp1, label %cmp8
cmp1:
  %bp = getelementptr i8, ptr %data, i64 %i
  %bv = load i8, ptr %bp
  %bv64 = zext i8 %bv to i64
  %beq = icmp eq i64 %bv64, %val_bits
  br i1 %beq, label %found, label %latch
cmp8:
  %ip = getelementptr i64, ptr %data, i64 %i
  %iv = load i64, ptr %ip
  %ieq = icmp eq i64 %iv, %val_bits
  br i1 %ieq, label %found, label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
found:
  ret i64 %i
not_found:
  ret i64 -1
}

define internal i1 @up_list_contains(i64 %h, i64 %val_bits) inlinehint {
entry:
  %idx = call i64 @up_list_index_of(i64 %h, i64 %val_bits)
  %ok = icmp sge i64 %idx, 0
  ret i1 %ok
}

define internal i64 @up_list_slice(i64 %h, i64 %start_in, i64 %end_in, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %s_neg = icmp slt i64 %start_in, 0
  %st0 = select i1 %s_neg, i64 0, i64 %start_in
  %s_gt = icmp sgt i64 %st0, %len
  %st = select i1 %s_gt, i64 %len, i64 %st0
  %e_neg = icmp slt i64 %end_in, 0
  %en0 = select i1 %e_neg, i64 0, i64 %end_in
  %e_gt = icmp sgt i64 %en0, %len
  %en = select i1 %e_gt, i64 %len, i64 %en0
  %empty = icmp sge i64 %st, %en
  %cnt = select i1 %empty, i64 0, i64 1
  %diff = sub i64 %en, %st
  %n = select i1 %empty, i64 0, i64 %diff
  %sc = call i32 @up_scope_current()
  %out = call i64 @up_list_new(i32 %sc, i64 %n, i64 %esz, i8 %ek, i32 %line, i32 %col)
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %done, label %copy_data
copy_data:
  %opay = call ptr @up_deref(i64 %out, i32 2147483647, i32 %line, i32 %col)
  %odp = getelementptr %UpList, ptr %opay, i32 0, i32 0
  %odata = load ptr, ptr %odp
  %soff = mul i64 %st, %esz
  %src_p = getelementptr i8, ptr %data, i64 %soff
  %bytes = mul i64 %n, %esz
  %ign = call ptr @memcpy(ptr %odata, ptr %src_p, i64 %bytes)
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %mark_h_loop, label %chk_s
mark_h_loop:
  %hi = phi i64 [ 0, %copy_data ], [ %hi_n, %mark_h_body ]
  %hd = icmp uge i64 %hi, %n
  br i1 %hd, label %done, label %mark_h_body
mark_h_body:
  %hp = getelementptr i64, ptr %odata, i64 %hi
  %hv = load i64, ptr %hp
  call void @up_mark_shared(i64 %hv)
  call void @up_promote(i64 %hv, i32 %sc)
  %hi_n = add i64 %hi, 1
  br label %mark_h_loop
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %mark_s_loop, label %done
mark_s_loop:
  %si = phi i64 [ 0, %chk_s ], [ %si_n, %mark_s_body ]
  %sd = icmp uge i64 %si, %n
  br i1 %sd, label %done, label %mark_s_body
mark_s_body:
  %sp_p = getelementptr ptr, ptr %odata, i64 %si
  %sp = load ptr, ptr %sp_p
  call void @up_str_mark_shared(ptr %sp)
  call void @up_str_promote(ptr %sp, i32 %sc)
  %si_n = add i64 %si, 1
  br label %mark_s_loop
done:
  ret i64 %out
}

define internal i64 @up_list_clone(i64 %h, i32 %line, i32 %col) inlinehint {
entry:
  %len = call i64 @up_list_len(i64 %h, i32 %line, i32 %col)
  %out = call i64 @up_list_slice(i64 %h, i64 0, i64 %len, i32 %line, i32 %col)
  ret i64 %out
}

define internal i64 @up_list_copy(i64 %dst, i64 %src, i32 %line, i32 %col) {
entry:
  %dp_pay = call ptr @up_deref(i64 %dst, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %dp_pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %sp_pay = call ptr @up_deref(i64 %src, i32 2147483647, i32 %line, i32 %col)
  %dlp = getelementptr %UpList, ptr %dp_pay, i32 0, i32 1
  %slp = getelementptr %UpList, ptr %sp_pay, i32 0, i32 1
  %dlen = load i64, ptr %dlp
  %slen = load i64, ptr %slp
  %use_d = icmp ult i64 %dlen, %slen
  %n = select i1 %use_d, i64 %dlen, i64 %slen
  %z = icmp eq i64 %n, 0
  %same = icmp eq i64 %dst, %src
  %skip = or i1 %z, %same
  br i1 %skip, label %ret_n, label %prep
prep:
  %ddp = getelementptr %UpList, ptr %dp_pay, i32 0, i32 0
  %sdp = getelementptr %UpList, ptr %sp_pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %dp_pay, i32 0, i32 3
  %ekp = getelementptr %UpList, ptr %dp_pay, i32 0, i32 4
  %ddata = load ptr, ptr %ddp
  %sdata = load ptr, ptr %sdp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %copy_h_prep, label %chk_s
copy_h_prep:
  %dsc_h = call i32 @up_handle_owner_scope(i64 %dst)
  br label %copy_h_loop
copy_h_loop:
  %hi = phi i64 [ 0, %copy_h_prep ], [ %hi_n, %copy_h_body ]
  %hd = icmp uge i64 %hi, %n
  br i1 %hd, label %ret_n, label %copy_h_body
copy_h_body:
  %dhp = getelementptr i64, ptr %ddata, i64 %hi
  %shp = getelementptr i64, ptr %sdata, i64 %hi
  %old_h = load i64, ptr %dhp
  %new_h = load i64, ptr %shp
  call void @up_mark_shared(i64 %new_h)
  call void @up_overwrite(i64 %old_h, i64 %new_h, i32 %dsc_h)
  store i64 %new_h, ptr %dhp
  %hi_n = add i64 %hi, 1
  br label %copy_h_loop
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %copy_s_prep, label %copy_prim
copy_s_prep:
  %dsc_s = call i32 @up_handle_owner_scope(i64 %dst)
  br label %copy_s_loop
copy_s_loop:
  %si = phi i64 [ 0, %copy_s_prep ], [ %si_n, %copy_s_body ]
  %sd = icmp uge i64 %si, %n
  br i1 %sd, label %ret_n, label %copy_s_body
copy_s_body:
  %dsp_p = getelementptr ptr, ptr %ddata, i64 %si
  %ssp_p = getelementptr ptr, ptr %sdata, i64 %si
  %old_s = load ptr, ptr %dsp_p
  %new_s = load ptr, ptr %ssp_p
  %ow_s = call ptr @up_str_overwrite(ptr %old_s, ptr %new_s, i32 %dsc_s, i1 true)
  store ptr %ow_s, ptr %dsp_p
  %si_n = add i64 %si, 1
  br label %copy_s_loop
copy_prim:
  %bytes = mul i64 %n, %esz
  %ign = call ptr @memmove(ptr %ddata, ptr %sdata, i64 %bytes)
  br label %ret_n
ret_n:
  ret i64 %n
}

; In-place O(N log N) heapsort for list<int>, list<float>, list<str> (O(1) stack, zero alloc)
define internal void @up_sift_i64(ptr %data, i64 %start, i64 %end) {
entry:
  br label %loop
loop:
  %root = phi i64 [ %start, %entry ], [ %sw, %do_swap ]
  %c1 = shl i64 %root, 1
  %left = add i64 %c1, 1
  %has_l = icmp slt i64 %left, %end
  br i1 %has_l, label %chk_l, label %done
chk_l:
  %rp = getelementptr i64, ptr %data, i64 %root
  %lp = getelementptr i64, ptr %data, i64 %left
  %rv = load i64, ptr %rp
  %lv = load i64, ptr %lp
  %l_gt = icmp sgt i64 %lv, %rv
  %sw0 = select i1 %l_gt, i64 %left, i64 %root
  %swv0 = select i1 %l_gt, i64 %lv, i64 %rv
  %right = add i64 %left, 1
  %has_r = icmp slt i64 %right, %end
  br i1 %has_r, label %chk_r, label %decide
chk_r:
  %rgp = getelementptr i64, ptr %data, i64 %right
  %rgv = load i64, ptr %rgp
  %r_gt = icmp sgt i64 %rgv, %swv0
  %sw1 = select i1 %r_gt, i64 %right, i64 %sw0
  br label %decide
decide:
  %sw = phi i64 [ %sw0, %chk_l ], [ %sw1, %chk_r ]
  %same = icmp eq i64 %sw, %root
  br i1 %same, label %done, label %do_swap
do_swap:
  %swp = getelementptr i64, ptr %data, i64 %sw
  %sw_val = load i64, ptr %swp
  store i64 %sw_val, ptr %rp
  store i64 %rv, ptr %swp
  br label %loop
done:
  ret void
}

define internal void @up_list_sort_i64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %half = sdiv i64 %len, 2
  br label %heapify_loop
heapify_loop:
  %i = phi i64 [ %half, %heapify_init ], [ %i_dec, %heapify_body ]
  %h_done = icmp sle i64 %i, 0
  br i1 %h_done, label %sort_loop, label %heapify_body
heapify_body:
  %i_dec = sub i64 %i, 1
  call void @up_sift_i64(ptr %data, i64 %i_dec, i64 %len)
  br label %heapify_loop
sort_loop:
  %end = phi i64 [ %len, %heapify_loop ], [ %end_dec, %sort_body ]
  %s_done = icmp sle i64 %end, 1
  br i1 %s_done, label %done, label %sort_body
sort_body:
  %end_dec = sub i64 %end, 1
  %p0 = getelementptr i64, ptr %data, i64 0
  %pe = getelementptr i64, ptr %data, i64 %end_dec
  %v0 = load i64, ptr %p0
  %ve = load i64, ptr %pe
  store i64 %ve, ptr %p0
  store i64 %v0, ptr %pe
  call void @up_sift_i64(ptr %data, i64 0, i64 %end_dec)
  br label %sort_loop
done:
  ret void
}

define internal void @up_sift_f64(ptr %data, i64 %start, i64 %end) {
entry:
  br label %loop
loop:
  %root = phi i64 [ %start, %entry ], [ %sw, %do_swap ]
  %c1 = shl i64 %root, 1
  %left = add i64 %c1, 1
  %has_l = icmp slt i64 %left, %end
  br i1 %has_l, label %chk_l, label %done
chk_l:
  %rp = getelementptr double, ptr %data, i64 %root
  %lp = getelementptr double, ptr %data, i64 %left
  %rv = load double, ptr %rp
  %lv = load double, ptr %lp
  %l_gt = fcmp ogt double %lv, %rv
  %sw0 = select i1 %l_gt, i64 %left, i64 %root
  %swv0 = select i1 %l_gt, double %lv, double %rv
  %right = add i64 %left, 1
  %has_r = icmp slt i64 %right, %end
  br i1 %has_r, label %chk_r, label %decide
chk_r:
  %rgp = getelementptr double, ptr %data, i64 %right
  %rgv = load double, ptr %rgp
  %r_gt = fcmp ogt double %rgv, %swv0
  %sw1 = select i1 %r_gt, i64 %right, i64 %sw0
  br label %decide
decide:
  %sw = phi i64 [ %sw0, %chk_l ], [ %sw1, %chk_r ]
  %same = icmp eq i64 %sw, %root
  br i1 %same, label %done, label %do_swap
do_swap:
  %swp = getelementptr double, ptr %data, i64 %sw
  %sw_val = load double, ptr %swp
  store double %sw_val, ptr %rp
  store double %rv, ptr %swp
  br label %loop
done:
  ret void
}

define internal void @up_list_sort_f64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %half = sdiv i64 %len, 2
  br label %heapify_loop
heapify_loop:
  %i = phi i64 [ %half, %heapify_init ], [ %i_dec, %heapify_body ]
  %h_done = icmp sle i64 %i, 0
  br i1 %h_done, label %sort_loop, label %heapify_body
heapify_body:
  %i_dec = sub i64 %i, 1
  call void @up_sift_f64(ptr %data, i64 %i_dec, i64 %len)
  br label %heapify_loop
sort_loop:
  %end = phi i64 [ %len, %heapify_loop ], [ %end_dec, %sort_body ]
  %s_done = icmp sle i64 %end, 1
  br i1 %s_done, label %done, label %sort_body
sort_body:
  %end_dec = sub i64 %end, 1
  %p0 = getelementptr double, ptr %data, i64 0
  %pe = getelementptr double, ptr %data, i64 %end_dec
  %v0 = load double, ptr %p0
  %ve = load double, ptr %pe
  store double %ve, ptr %p0
  store double %v0, ptr %pe
  call void @up_sift_f64(ptr %data, i64 0, i64 %end_dec)
  br label %sort_loop
done:
  ret void
}

define internal void @up_sift_str(ptr %data, i64 %start, i64 %end) {
entry:
  br label %loop
loop:
  %root = phi i64 [ %start, %entry ], [ %sw, %do_swap ]
  %c1 = shl i64 %root, 1
  %left = add i64 %c1, 1
  %has_l = icmp slt i64 %left, %end
  br i1 %has_l, label %chk_l, label %done
chk_l:
  %rp = getelementptr ptr, ptr %data, i64 %root
  %lp = getelementptr ptr, ptr %data, i64 %left
  %rv = load ptr, ptr %rp
  %lv = load ptr, ptr %lp
  %cl = call i32 @up_str_cmp(ptr %lv, ptr %rv)
  %l_gt = icmp sgt i32 %cl, 0
  %sw0 = select i1 %l_gt, i64 %left, i64 %root
  %swv0 = select i1 %l_gt, ptr %lv, ptr %rv
  %right = add i64 %left, 1
  %has_r = icmp slt i64 %right, %end
  br i1 %has_r, label %chk_r, label %decide
chk_r:
  %rgp = getelementptr ptr, ptr %data, i64 %right
  %rgv = load ptr, ptr %rgp
  %cr = call i32 @up_str_cmp(ptr %rgv, ptr %swv0)
  %r_gt = icmp sgt i32 %cr, 0
  %sw1 = select i1 %r_gt, i64 %right, i64 %sw0
  br label %decide
decide:
  %sw = phi i64 [ %sw0, %chk_l ], [ %sw1, %chk_r ]
  %same = icmp eq i64 %sw, %root
  br i1 %same, label %done, label %do_swap
do_swap:
  %swp = getelementptr ptr, ptr %data, i64 %sw
  %sw_val = load ptr, ptr %swp
  store ptr %sw_val, ptr %rp
  store ptr %rv, ptr %swp
  br label %loop
done:
  ret void
}

define internal void @up_list_sort_str(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_fail(ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %half = sdiv i64 %len, 2
  br label %heapify_loop
heapify_loop:
  %i = phi i64 [ %half, %heapify_init ], [ %i_dec, %heapify_body ]
  %h_done = icmp sle i64 %i, 0
  br i1 %h_done, label %sort_loop, label %heapify_body
heapify_body:
  %i_dec = sub i64 %i, 1
  call void @up_sift_str(ptr %data, i64 %i_dec, i64 %len)
  br label %heapify_loop
sort_loop:
  %end = phi i64 [ %len, %heapify_loop ], [ %end_dec, %sort_body ]
  %s_done = icmp sle i64 %end, 1
  br i1 %s_done, label %done, label %sort_body
sort_body:
  %end_dec = sub i64 %end, 1
  %p0 = getelementptr ptr, ptr %data, i64 0
  %pe = getelementptr ptr, ptr %data, i64 %end_dec
  %v0 = load ptr, ptr %p0
  %ve = load ptr, ptr %pe
  store ptr %ve, ptr %p0
  store ptr %v0, ptr %pe
  call void @up_sift_str(ptr %data, i64 0, i64 %end_dec)
  br label %sort_loop
done:
  ret void
}

define internal i64 @up_list_min_i64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
init:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  %v0 = load i64, ptr %data
  br label %loop
loop:
  %i = phi i64 [ 1, %init ], [ %i_n, %body ]
  %best = phi i64 [ %v0, %init ], [ %nbest, %body ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %ret, label %body
body:
  %ep = getelementptr i64, ptr %data, i64 %i
  %v = load i64, ptr %ep
  %lt = icmp slt i64 %v, %best
  %nbest = select i1 %lt, i64 %v, i64 %best
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %best
}

define internal i64 @up_list_max_i64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
init:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  %v0 = load i64, ptr %data
  br label %loop
loop:
  %i = phi i64 [ 1, %init ], [ %i_n, %body ]
  %best = phi i64 [ %v0, %init ], [ %nbest, %body ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %ret, label %body
body:
  %ep = getelementptr i64, ptr %data, i64 %i
  %v = load i64, ptr %ep
  %gt = icmp sgt i64 %v, %best
  %nbest = select i1 %gt, i64 %v, i64 %best
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %best
}

define internal double @up_list_min_f64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
init:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  %v0 = load double, ptr %data
  br label %loop
loop:
  %i = phi i64 [ 1, %init ], [ %i_n, %body ]
  %best = phi double [ %v0, %init ], [ %nbest, %body ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %ret, label %body
body:
  %ep = getelementptr double, ptr %data, i64 %i
  %v = load double, ptr %ep
  %lt = fcmp olt double %v, %best
  %nbest = select i1 %lt, double %v, double %best
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret double %best
}

define internal double @up_list_max_f64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_fail(ptr @.rt_err_empty_list, i32 %line, i32 %col)
  unreachable
init:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp
  %v0 = load double, ptr %data
  br label %loop
loop:
  %i = phi i64 [ 1, %init ], [ %i_n, %body ]
  %best = phi double [ %v0, %init ], [ %nbest, %body ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %ret, label %body
body:
  %ep = getelementptr double, ptr %data, i64 %i
  %v = load double, ptr %ep
  %gt = fcmp ogt double %v, %best
  %nbest = select i1 %gt, double %v, double %best
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret double %best
}

; === UTF-8 chr() / ord() & Option expect() ===
define internal ptr @up_chr(i64 %cp) {
entry:
  %neg = icmp slt i64 %cp, 0
  %hi = icmp sgt i64 %cp, 1114111
  %bad = or i1 %neg, %hi
  br i1 %bad, label %ret_emp, label %chk1
ret_emp:
  %e = call ptr @up_str_alloc(i64 0)
  ret ptr %e
chk1:
  %is1 = icmp ule i64 %cp, 127
  br i1 %is1, label %b1, label %chk2
b1:
  %s1 = call ptr @up_str_alloc(i64 1)
  %c1 = trunc i64 %cp to i8
  store i8 %c1, ptr %s1
  ret ptr %s1
chk2:
  %is2 = icmp ule i64 %cp, 2047
  br i1 %is2, label %b2, label %chk3
b2:
  %s2 = call ptr @up_str_alloc(i64 2)
  %t20 = lshr i64 %cp, 6
  %t20o = or i64 %t20, 192
  %c20 = trunc i64 %t20o to i8
  %t21 = and i64 %cp, 63
  %t21o = or i64 %t21, 128
  %c21 = trunc i64 %t21o to i8
  store i8 %c20, ptr %s2
  %p21 = getelementptr i8, ptr %s2, i64 1
  store i8 %c21, ptr %p21
  ret ptr %s2
chk3:
  %is3 = icmp ule i64 %cp, 65535
  br i1 %is3, label %b3, label %b4
b3:
  %s3 = call ptr @up_str_alloc(i64 3)
  %t30 = lshr i64 %cp, 12
  %t30o = or i64 %t30, 224
  %c30 = trunc i64 %t30o to i8
  %t31a = lshr i64 %cp, 6
  %t31 = and i64 %t31a, 63
  %t31o = or i64 %t31, 128
  %c31 = trunc i64 %t31o to i8
  %t32 = and i64 %cp, 63
  %t32o = or i64 %t32, 128
  %c32 = trunc i64 %t32o to i8
  store i8 %c30, ptr %s3
  %p31 = getelementptr i8, ptr %s3, i64 1
  %p32 = getelementptr i8, ptr %s3, i64 2
  store i8 %c31, ptr %p31
  store i8 %c32, ptr %p32
  ret ptr %s3
b4:
  %s4 = call ptr @up_str_alloc(i64 4)
  %t40 = lshr i64 %cp, 18
  %t40o = or i64 %t40, 240
  %c40 = trunc i64 %t40o to i8
  %t41a = lshr i64 %cp, 12
  %t41 = and i64 %t41a, 63
  %t41o = or i64 %t41, 128
  %c41 = trunc i64 %t41o to i8
  %t42a = lshr i64 %cp, 6
  %t42 = and i64 %t42a, 63
  %t42o = or i64 %t42, 128
  %c42 = trunc i64 %t42o to i8
  %t43 = and i64 %cp, 63
  %t43o = or i64 %t43, 128
  %c43 = trunc i64 %t43o to i8
  store i8 %c40, ptr %s4
  %p41 = getelementptr i8, ptr %s4, i64 1
  %p42 = getelementptr i8, ptr %s4, i64 2
  %p43 = getelementptr i8, ptr %s4, i64 3
  store i8 %c41, ptr %p41
  store i8 %c42, ptr %p42
  store i8 %c43, ptr %p43
  ret ptr %s4
}

define internal i64 @up_ord(ptr %s) inlinehint {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret0, label %ld0
ret0:
  ret i64 0
ld0:
  %b0 = load i8, ptr %s
  %e0 = icmp eq i8 %b0, 0
  br i1 %e0, label %ret0, label %dec
dec:
  %u0 = zext i8 %b0 to i64
  %is1 = icmp ult i64 %u0, 128
  br i1 %is1, label %r1, label %chk2
r1:
  ret i64 %u0
chk2:
  %m2 = and i64 %u0, 224
  %is2 = icmp eq i64 %m2, 192
  br i1 %is2, label %d2, label %chk3
d2:
  %p1 = getelementptr i8, ptr %s, i64 1
  %b1 = load i8, ptr %p1
  %u1 = zext i8 %b1 to i64
  %x0 = and i64 %u0, 31
  %x1 = shl i64 %x0, 6
  %x2 = and i64 %u1, 63
  %r2 = or i64 %x1, %x2
  ret i64 %r2
chk3:
  %m3 = and i64 %u0, 240
  %is3 = icmp eq i64 %m3, 224
  br i1 %is3, label %d3, label %chk4
d3:
  %p31 = getelementptr i8, ptr %s, i64 1
  %p32 = getelementptr i8, ptr %s, i64 2
  %b31 = load i8, ptr %p31
  %b32 = load i8, ptr %p32
  %u31 = zext i8 %b31 to i64
  %u32 = zext i8 %b32 to i64
  %y0 = and i64 %u0, 15
  %y1 = shl i64 %y0, 12
  %y2a = and i64 %u31, 63
  %y2 = shl i64 %y2a, 6
  %y3 = and i64 %u32, 63
  %y12 = or i64 %y1, %y2
  %r3 = or i64 %y12, %y3
  ret i64 %r3
chk4:
  %m4 = and i64 %u0, 248
  %is4 = icmp eq i64 %m4, 240
  br i1 %is4, label %d4, label %r1
d4:
  %p41 = getelementptr i8, ptr %s, i64 1
  %p42 = getelementptr i8, ptr %s, i64 2
  %p43 = getelementptr i8, ptr %s, i64 3
  %b41 = load i8, ptr %p41
  %b42 = load i8, ptr %p42
  %b43 = load i8, ptr %p43
  %u41 = zext i8 %b41 to i64
  %u42 = zext i8 %b42 to i64
  %u43 = zext i8 %b43 to i64
  %z0 = and i64 %u0, 7
  %z1 = shl i64 %z0, 18
  %z2a = and i64 %u41, 63
  %z2 = shl i64 %z2a, 12
  %z3a = and i64 %u42, 63
  %z3 = shl i64 %z3a, 6
  %z4 = and i64 %u43, 63
  %z12 = or i64 %z1, %z2
  %z34 = or i64 %z3, %z4
  %r4 = or i64 %z12, %z34
  ret i64 %r4
}

define internal i64 @up_expect_handle(i64 %h, ptr %msg, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %h, 0
  br i1 %z, label %fail, label %ok
fail:
  call void @up_panic(ptr %msg, i32 %line, i32 %col)
  unreachable
ok:
  ret i64 %h
}

define internal ptr @up_expect_str(ptr %s, ptr %msg, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %fail, label %ok
fail:
  call void @up_panic(ptr %msg, i32 %line, i32 %col)
  unreachable
ok:
  ret ptr %s
}
`
