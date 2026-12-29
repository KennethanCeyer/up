; === External OS / libc / POSIX declarations ===
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare ptr @realloc(ptr, i64)
declare void @free(ptr)
declare ptr @memcpy(ptr, ptr, i64)
declare ptr @memmove(ptr, ptr, i64)
declare ptr @memset(ptr, i32, i64)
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
declare i32 @pthread_attr_init(ptr)
declare i32 @pthread_attr_setstacksize(ptr, i64)
declare i32 @pthread_attr_destroy(ptr)
declare i32 @pthread_join(i64, ptr)
declare i32 @pthread_detach(i64)
declare i32 @pthread_mutex_lock(ptr)
declare i32 @pthread_mutex_unlock(ptr)
declare i32 @pthread_cond_wait(ptr, ptr)
declare i32 @pthread_cond_signal(ptr)
declare i32 @pthread_cond_broadcast(ptr)
declare i32 @sched_yield()
declare i32 @poll(ptr, i64, i32)
declare i32 @epoll_create1(i32)
declare i32 @epoll_ctl(i32, i32, i32, ptr)
declare i32 @epoll_wait(i32, ptr, i32, i32)
declare i32 @clock_gettime(i32, ptr)
declare i32 @_setjmp(ptr) returns_twice
declare void @_longjmp(ptr, i32) noreturn
declare double @llvm.sqrt.f64(double)
declare double @llvm.fabs.f64(double)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64)
declare i1 @llvm.expect.i1(i1, i1)

; === Runtime struct layouts ===
; UpTypeDesc: { type_name, deinit, visit_children }
%UpTypeDesc = type { ptr, ptr, ptr }
; UpSlot (exact 32 bytes, align 8):
;   0: i64 pay0 (heap/slab32 ptr, inline16[0..7], or dead intrusive next_free i32)
;   1: i64 pay1 (inline16[8..15])
;   2: i32 gen (bit 31 = alive, bits 0..30 = generation)
;   3: i32 owner_scope (>0 lexical scope, <0 micro-region)
;   4: i32 promote_mark (full 32-bit epoch)
;   5: i16 type_id (low 16 bits of type_id: user 1..32767, builtin 0xFFD0..0xFFFF)
;   6: i8  state (bit 0 = alive, bit 1 = destroying, bit 2 = unique, bit 3 = compact_mark)
;   7: i8  kind (bits 0..1 = alloc_kind 0:heap/1:slab32/2:inline16, bit 2 = has_visit, bit 3 = has_deinit)
%UpSlot = type { i64, i64, i32, i32, i32, i16, i8, i8 }
; UpScope: { slots, slot_len, slot_cap, strings, str_len, str_cap, tasks, task_len, task_cap, regions, reg_len, reg_cap }
%UpScope = type { ptr, i64, i64, ptr, i64, i64, ptr, i64, i64, ptr, i64, i64 }
; UpRegion: detached micro-region for container entries / cyclic subgraphs { slots, len, cap, depth, alive, strs, str_len, str_cap }
%UpRegion = type { ptr, i64, i64, i32, i8, ptr, i64, i64 }
; UpFlowJob: M:N lightweight scheduler queue entry { thunk_fn, task_box }
%UpFlowJob = type { ptr, ptr }
; UpFlowShard: cache-line-padded (64B) per-worker runqueue { lock, pad0, ring, cap, head, tail, len, pad1, pad2 }
%UpFlowShard = type { i32, i32, ptr, i64, i64, i64, i64, i64, i64 }
; UpList: { data, len, cap, elem_size, elem_kind (0=prim,1=handle,2=str,3=closure,4=tagged_union), frozen, cached_hash, meta_ptr (closure kinds_str / tagged union tag_kinds_str) }
%UpList = type { ptr, i64, i64, i64, i8, i8, i64, ptr }
; UpTaskBase: { pthread_t tid, i8 joined, i8 completed, i8 failed, ptr err_msg, i8 ret_kind (0=scalar,1=raw_str), i8 consumed, i8 is_slab }
%UpTaskBase = type { i64, i8, i8, i8, ptr, i8, i8, i8 }
; UpFlowBox: { %UpTaskBase base, i64 ret_bits }
%UpFlowBox = type { %UpTaskBase, i64 }
; UpFrame: { func_name, line, col }
%UpFrame = type { ptr, i32, i32 }
; UpTimespec: { tv_sec, tv_nsec }
%UpTimespec = type { i64, i64 }
; UpPromoteCtx: { target_scope, epoch, wl_ptr, wl_len, wl_cap, inl_ptr }
%UpPromoteCtx = type { i32, i32, ptr, i64, i64, ptr }
; UpDemoteCtx: { orig_owner, target_scope, epoch, wl_ptr, wl_len, wl_cap, inl_ptr }
%UpDemoteCtx = type { i32, i32, i32, ptr, i64, i64, ptr }
; UpCollectCtx: { items_ptr, len, cap, exclude_slot, owner_scope, s_inl[4], sitems, slen, scap }
%UpCollectCtx = type { ptr, i64, i64, i32, i32, [4 x ptr], ptr, i64, i64 }
; UpStrEnt: { str_ptr (0=empty, 1=tombstone), str_len (-1=lazy), owner_scope, scope_idx }
%UpStrEnt = type { ptr, i64, i32, i32 }
; UpSpan: zero-copy { data_ptr, len } register view returned by read_n(offset, n)
%UpSpan = type { ptr, i64 }
; UpAllocRes: { handle, payload_ptr } returned in registers by up_alloc_pay
%UpAllocRes = type { i64, ptr }

@up_g_stdout_buf   = internal thread_local global [4096 x i8] zeroinitializer, align 16
@up_g_stdout_pos   = internal thread_local global i64 0, align 8
@up_g_side_cleanup_fn = internal global ptr null, align 8
@up_g_chan_release_fn = internal global ptr null, align 8
@up_g_gmap_hash_fn = internal global ptr null, align 8
@up_g_scope_dirty  = internal thread_local global i64 0, align 8
@up_g_scope_dirty_last = internal thread_local global i64 0, align 8

; === Thread-local memory engine state (zero lock contention across parallel 'up' tasks) ===
@up_g_slot_pages   = internal thread_local global ptr null, align 8
@up_g_slot_count   = internal thread_local global i32 0, align 4
@up_g_slot_page_cnt = internal thread_local global i32 0, align 4
@up_g_slot_page_cap = internal thread_local global i32 0, align 4
@up_g_free_head    = internal thread_local global i32 0, align 4
@up_g_scopes       = internal thread_local global ptr null, align 8
@up_g_scope_top    = internal thread_local global i32 0, align 4
@up_g_scope_cap    = internal thread_local global i32 0, align 4
@up_g_regions      = internal thread_local global ptr null, align 8
@up_g_region_cnt   = internal thread_local global i32 0, align 4
@up_g_region_cap   = internal thread_local global i32 0, align 4
@up_g_free_regs    = internal thread_local global ptr null, align 8
@up_g_free_reg_len = internal thread_local global i64 0, align 8
@up_g_free_reg_cap = internal thread_local global i64 0, align 8
; Process-wide M:N sharded work-stealing upflow scheduler state (lock-free 4096-slot main runq + 8 worker shards)
@up_fp_mu          = internal global [48 x i8] zeroinitializer, align 64
@up_fp_cv          = internal global [48 x i8] zeroinitializer, align 64
@up_fp_inited      = internal global i8 0, align 1
@up_fp_mq_ring     = internal global ptr null, align 64
@up_fp_mq_tail     = internal global i64 0, align 64
@up_fp_mq_head_c   = internal global i64 0, align 64
@up_fp_mq_head     = internal global i64 0, align 64
@up_fp_shards      = internal global [8 x %UpFlowShard] zeroinitializer, align 64
@up_fp_spinning    = internal global i32 0, align 64
@up_fp_waiters     = internal global i32 0, align 64
@up_fp_notified    = internal global i32 0, align 4
@up_fp_nworkers    = internal global i32 0, align 64
@up_fp_busy        = internal global i32 0, align 64
@up_fp_stop        = internal global i8 0, align 4
@up_fp_tids        = internal global [32 x i64] zeroinitializer, align 8
@up_fp_help_depth  = internal thread_local global i32 0, align 4
@up_fp_worker_id   = internal thread_local global i32 -1, align 4
@up_fp_rr          = internal thread_local global i32 0, align 4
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
@up_g_slab32_sz    = internal thread_local global i64 2048, align 8
@up_g_fbox_free    = internal thread_local global ptr null, align 8
@up_g_fbox_cur     = internal thread_local global ptr null, align 8
@up_g_fbox_end     = internal thread_local global ptr null, align 8
@up_g_fbox_sz      = internal thread_local global i64 4096, align 8
@up_g_slab_chunks  = internal thread_local global ptr null, align 8
@up_g_descs        = internal global [2048 x %UpTypeDesc] zeroinitializer, align 8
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
@.rt_err_bounds    = private unnamed_addr constant [20 x i8] c"index out of bounds\00", align 1
@.rt_err_pop_empty = private unnamed_addr constant [23 x i8] c"pop() on an empty list\00", align 1
@.rt_err_empty_list = private unnamed_addr constant [24 x i8] c"operation on empty list\00", align 1
@.rt_err_todo      = private unnamed_addr constant [20 x i8] c"not yet implemented\00", align 1
@.rt_err_unreach   = private unnamed_addr constant [25 x i8] c"entered unreachable code\00", align 1
@.rt_err_frozen_list = private unnamed_addr constant [26 x i8] c"cannot mutate frozen list\00", align 1
@.rt_err_div0      = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@.rt_err_mod0      = private unnamed_addr constant [15 x i8] c"modulo by zero\00", align 1
@.rt_err_leak_fmt  = private unnamed_addr constant [76 x i8] c"runtime memory leak detected: %lld object(s), %lld string(s) alive at exit\0A\00", align 1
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
  %buf = alloca [4096 x i8], align 1
  %off0 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 4096, ptr @.rt_st_hdr)
  %off0_neg = icmp slt i32 %off0, 0
  %off0_c = select i1 %off0_neg, i32 0, i32 %off0
  %off0_64 = sext i32 %off0_c to i64
  %off0_hi = icmp ugt i64 %off0_64, 4095
  %off0_ok = select i1 %off0_hi, i64 4095, i64 %off0_64
  br label %loop
loop:
  %i = phi i32 [ %d, %entry ], [ %i_dec, %body ]
  %num = phi i32 [ 0, %entry ], [ %num_next, %body ]
  %off = phi i64 [ %off0_ok, %entry ], [ %off_next, %body ]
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
  %n_neg = icmp slt i32 %n, 0
  %n_c = select i1 %n_neg, i32 0, i32 %n
  %n64 = sext i32 %n_c to i64
  %off_raw = add i64 %off, %n64
  %off_ov = icmp ugt i64 %off_raw, 4095
  %off_next = select i1 %off_ov, i64 4095, i64 %off_raw
  %num_next = add i32 %num, 1
  br label %loop
done:
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %off)
  ret ptr %out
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

; === Scope & detached micro-region helpers ===
define internal i32 @up_scope_depth(i32 %sc) alwaysinline nounwind {
entry:
  %is_reg = icmp slt i32 %sc, 0
  br i1 %is_reg, label %reg_d, label %lex_d
lex_d:
  ret i32 %sc
reg_d:
  %ridx = and i32 %sc, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %dp = getelementptr %UpRegion, ptr %rp, i32 0, i32 3
  %d = load i32, ptr %dp
  ret i32 %d
}

define internal void @up_scope_add_region(i32 %depth, i32 %rid) {
entry:
  %z = icmp eq i32 %depth, 0
  br i1 %z, label %done, label %go
go:
  %scopes = load ptr, ptr @up_g_scopes
  %idx64 = zext i32 %depth to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %idx64
  %arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 9
  %len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 10
  %cap_p = getelementptr %UpScope, ptr %sc, i32 0, i32 11
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %try_compact, label %store
try_compact:
  %has_c = icmp ugt i64 %cap, 0
  br i1 %has_c, label %chk_dirty, label %grow
chk_dirty:
  %sd_cur = load i64, ptr @up_g_scope_dirty
  %sd_lst = load i64, ptr @up_g_scope_dirty_last
  %sd_chg = icmp ne i64 %sd_cur, %sd_lst
  br i1 %sd_chg, label %comp_init, label %grow
comp_init:
  store i64 %sd_cur, ptr @up_g_scope_dirty_last
  %carr = load ptr, ptr %arr_p
  %regs_c = load ptr, ptr @up_g_regions
  %rcnt_c = load i32, ptr @up_g_region_cnt
  br label %comp_bwd
comp_bwd:
  %bi = phi i64 [ %len, %comp_init ], [ %bi_dec, %comp_blatch ]
  %bdone = icmp eq i64 %bi, 0
  br i1 %bdone, label %comp_fwd, label %comp_bbody
comp_bbody:
  %bi_dec = sub i64 %bi, 1
  %bep = getelementptr i32, ptr %carr, i64 %bi_dec
  %brid = load i32, ptr %bep
  %b_same = icmp eq i32 %brid, %rid
  br i1 %b_same, label %comp_bzero, label %comp_bchk0
comp_bchk0:
  %bridx = and i32 %brid, 2147483647
  %br_ok0 = icmp ne i32 %bridx, 0
  %br_ok1 = icmp ule i32 %bridx, %rcnt_c
  %br_ok = and i1 %br_ok0, %br_ok1
  br i1 %br_ok, label %comp_bchk1, label %comp_bzero
comp_bchk1:
  %br64 = zext i32 %bridx to i64
  %brp = getelementptr %UpRegion, ptr %regs_c, i64 %br64
  %bap_f = getelementptr %UpRegion, ptr %brp, i32 0, i32 4
  %bdp_f = getelementptr %UpRegion, ptr %brp, i32 0, i32 3
  %bal = load i8, ptr %bap_f
  %bdp = load i32, ptr %bdp_f
  %bk1 = icmp eq i8 %bal, 1
  %bk2 = icmp eq i32 %bdp, %depth
  %bkeep = and i1 %bk1, %bk2
  br i1 %bkeep, label %comp_bmark, label %comp_bzero
comp_bmark:
  store i8 2, ptr %bap_f
  br label %comp_blatch
comp_bzero:
  store i32 0, ptr %bep
  br label %comp_blatch
comp_blatch:
  br label %comp_bwd
comp_fwd:
  br label %comp_loop
comp_loop:
  %ci = phi i64 [ 0, %comp_fwd ], [ %ci_n, %comp_latch ]
  %cw = phi i64 [ 0, %comp_fwd ], [ %cw_n, %comp_latch ]
  %cdone = icmp uge i64 %ci, %len
  br i1 %cdone, label %comp_done, label %comp_body
comp_body:
  %cep = getelementptr i32, ptr %carr, i64 %ci
  %crid = load i32, ptr %cep
  %c_nz = icmp ne i32 %crid, 0
  br i1 %c_nz, label %comp_keep, label %comp_latch
comp_keep:
  %cridx = and i32 %crid, 2147483647
  %cr64 = zext i32 %cridx to i64
  %crp = getelementptr %UpRegion, ptr %regs_c, i64 %cr64
  %cap_f = getelementptr %UpRegion, ptr %crp, i32 0, i32 4
  store i8 1, ptr %cap_f
  %cwep = getelementptr i32, ptr %carr, i64 %cw
  store i32 %crid, ptr %cwep
  %cw_inc = add i64 %cw, 1
  br label %comp_latch
comp_latch:
  %cw_n = phi i64 [ %cw, %comp_body ], [ %cw_inc, %comp_keep ]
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
  store i32 %rid, ptr %ep
  %nlen = add i64 %len_s, 1
  store i64 %nlen, ptr %len_p
  br label %done
done:
  ret void
}

define internal i32 @up_region_new(i32 %depth) {
entry:
  %flen = load i64, ptr @up_g_free_reg_len
  %has_f = icmp ugt i64 %flen, 0
  br i1 %has_f, label %pop_f, label %alloc_n
pop_f:
  %flen2 = sub i64 %flen, 1
  store i64 %flen2, ptr @up_g_free_reg_len
  %farr = load ptr, ptr @up_g_free_regs
  %fep = getelementptr i32, ptr %farr, i64 %flen2
  %fidx = load i32, ptr %fep
  br label %init_r
alloc_n:
  %cnt = load i32, ptr @up_g_region_cnt
  %nidx = add i32 %cnt, 1
  %cap = load i32, ptr @up_g_region_cap
  %need = icmp uge i32 %nidx, %cap
  br i1 %need, label %rgrow, label %rready
rgrow:
  %is0 = icmp eq i32 %cap, 0
  %dbl = shl i32 %cap, 1
  %ncap0 = select i1 %is0, i32 8, i32 %dbl
  %too_sm = icmp ule i32 %ncap0, %nidx
  %nidx16 = add i32 %nidx, 16
  %ncap = select i1 %too_sm, i32 %nidx16, i32 %ncap0
  %szp = getelementptr %UpRegion, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %ncap64 = zext i32 %ncap to i64
  %bytes = mul i64 %ncap64, %sz
  %old = load ptr, ptr @up_g_regions
  %nr = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %nr, null
  br i1 %ok, label %rgrow_init, label %room
room:
  call void @up_oom()
  unreachable
rgrow_init:
  store ptr %nr, ptr @up_g_regions
  store i32 %ncap, ptr @up_g_region_cap
  br label %zloop
zloop:
  %zi = phi i32 [ %cap, %rgrow_init ], [ %zi_n, %zbody ]
  %zdone = icmp uge i32 %zi, %ncap
  br i1 %zdone, label %rready, label %zbody
zbody:
  %zi64 = zext i32 %zi to i64
  %zep = getelementptr %UpRegion, ptr %nr, i64 %zi64
  store %UpRegion zeroinitializer, ptr %zep
  %zi_n = add i32 %zi, 1
  br label %zloop
rready:
  store i32 %nidx, ptr @up_g_region_cnt
  br label %init_r
init_r:
  %ridx = phi i32 [ %fidx, %pop_f ], [ %nidx, %rready ]
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %lp = getelementptr %UpRegion, ptr %rp, i32 0, i32 1
  %dp = getelementptr %UpRegion, ptr %rp, i32 0, i32 3
  %ap = getelementptr %UpRegion, ptr %rp, i32 0, i32 4
  %slp = getelementptr %UpRegion, ptr %rp, i32 0, i32 6
  store i64 0, ptr %lp
  store i32 %depth, ptr %dp
  store i8 1, ptr %ap
  store i64 0, ptr %slp
  %rid = or i32 %ridx, -2147483648
  call void @up_scope_add_region(i32 %depth, i32 %rid)
  ret i32 %rid
}

; === 2-level segmented slot page helpers (4096 slots/page = 128 KiB, zero-realloc stable addresses) ===
define internal ptr @up_slot_ptr(i32 %idx) alwaysinline {
entry:
  %pidx = lshr i32 %idx, 12
  %poff = and i32 %idx, 4095
  %pages = load ptr, ptr @up_g_slot_pages, !tbaa !14
  %pidx64 = zext i32 %pidx to i64
  %pp = getelementptr ptr, ptr %pages, i64 %pidx64
  %page = load ptr, ptr %pp, !tbaa !14
  %poff64 = zext i32 %poff to i64
  %sp = getelementptr %UpSlot, ptr %page, i64 %poff64
  ret ptr %sp
}

define internal ptr @up_slot_payload(ptr %s) alwaysinline {
entry:
  %kp = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %k = load i8, ptr %kp, !tbaa !14
  %ak = and i8 %k, 3
  %is_inl = icmp eq i8 %ak, 2
  %raw = load ptr, ptr %s, !tbaa !14
  %res = select i1 %is_inl, ptr %s, ptr %raw
  ret ptr %res
}

define internal i32 @up_slot_desc_idx(ptr %s) alwaysinline {
entry:
  %tp = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %t16 = load i16, ptr %tp, !tbaa !14
  %t32 = zext i16 %t16 to i32
  %is_hi = icmp uge i32 %t32, 960
  %hi_off = sub i32 65535, %t32
  %hi_map = sub i32 1023, %hi_off
  %base = select i1 %is_hi, i32 %hi_map, i32 %t32
  %kp = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %k = load i8, ptr %kp, !tbaa !14
  %v8 = lshr i8 %k, 2
  %v1 = and i8 %v8, 1
  %v32 = zext i8 %v1 to i32
  %bsh = shl i32 %base, 1
  %di0 = or i32 %bsh, %v32
  %di = and i32 %di0, 2047
  ret i32 %di
}

define internal void @up_region_destroy(i32 %rid) {
entry:
  %is_reg = icmp slt i32 %rid, 0
  br i1 %is_reg, label %check, label %done
check:
  %ridx = and i32 %rid, 2147483647
  %cnt = load i32, ptr @up_g_region_cnt
  %z = icmp eq i32 %ridx, 0
  %gt = icmp ugt i32 %ridx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %ap = getelementptr %UpRegion, ptr %rp, i32 0, i32 4
  %al = load i8, ptr %ap
  %live = icmp ne i8 %al, 0
  br i1 %live, label %teardown, label %done
teardown:
  store i8 0, ptr %ap
  %lp = getelementptr %UpRegion, ptr %rp, i32 0, i32 1
  %slen = load i64, ptr %lp
  br label %sloop
sloop:
  %si = phi i64 [ %slen, %teardown ], [ %si_dec, %slatch ]
  %sdone = icmp eq i64 %si, 0
  br i1 %sdone, label %rstrs_pre, label %sbody
sbody:
  %si_dec = sub i64 %si, 1
  %regs_s = load ptr, ptr @up_g_regions
  %rp_s = getelementptr %UpRegion, ptr %regs_s, i64 %r64
  %sarr_p = getelementptr %UpRegion, ptr %rp_s, i32 0, i32 0
  %sarr = load ptr, ptr %sarr_p
  %idx_p = getelementptr i32, ptr %sarr, i64 %si_dec
  %idx = load i32, ptr %idx_p
  %scnt = load i32, ptr @up_g_slot_count
  %ok0 = icmp ne i32 %idx, 0
  %ok1 = icmp ule i32 %idx, %scnt
  %ok = and i1 %ok0, %ok1
  br i1 %ok, label %scheck, label %slatch
scheck:
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %ow = load i32, ptr %ow_p
  %st_al = and i8 %st, 3
  %c1 = icmp eq i8 %st_al, 1
  %c2 = icmp eq i32 %ow, %rid
  %do_d = and i1 %c1, %c2
  br i1 %do_d, label %sdestroy, label %slatch
sdestroy:
  %sd_kd_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %sd_kd = load i8, ptr %sd_kd_p
  %sd_chk = and i8 %sd_kd, 11
  %sd_is_inl = icmp eq i8 %sd_chk, 2
  %sd_is_s32 = icmp eq i8 %sd_chk, 1
  %sd_fast = or i1 %sd_is_inl, %sd_is_s32
  br i1 %sd_fast, label %sdestroy_fast, label %sdestroy_slow
sdestroy_fast:
  store i8 0, ptr %st_p
  %sd_gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sd_gold = load i32, ptr %sd_gn_p
  %sd_glow = and i32 %sd_gold, 2147483647
  %sd_ginc = add i32 %sd_glow, 1
  %sd_gmsk = and i32 %sd_ginc, 2147483647
  %sd_gis0 = icmp eq i32 %sd_gmsk, 0
  %sd_gnew = select i1 %sd_gis0, i32 1, i32 %sd_gmsk
  store i32 %sd_gnew, ptr %sd_gn_p
  br i1 %sd_is_inl, label %sdf_fin, label %sdf_32
sdf_32:
  %sd_py = load ptr, ptr %s
  %sdf_hd32 = load ptr, ptr @up_g_slab_free
  store ptr %sdf_hd32, ptr %sd_py
  store ptr %sd_py, ptr @up_g_slab_free
  br label %sdf_fin
sdf_fin:
  store i8 0, ptr %sd_kd_p
  %sdf_fh = load i32, ptr @up_g_free_head
  %sdf_fh64 = zext i32 %sdf_fh to i64
  store i64 %sdf_fh64, ptr %s
  store i32 %idx, ptr @up_g_free_head
  %sdf_lv = load i64, ptr @up_g_live
  %sdf_lv2 = sub i64 %sdf_lv, 1
  store i64 %sdf_lv2, ptr @up_g_live
  %sdf_fr = load i64, ptr @up_g_freed
  %sdf_fr2 = add i64 %sdf_fr, 1
  store i64 %sdf_fr2, ptr @up_g_freed
  br label %slatch
sdestroy_slow:
  call void @up_destroy_slot(i32 %idx, i1 false, i32 0)
  br label %slatch
slatch:
  br label %sloop
rstrs_pre:
  %regs_rs0 = load ptr, ptr @up_g_regions
  %rp_rs0 = getelementptr %UpRegion, ptr %regs_rs0, i64 %r64
  %rslp0 = getelementptr %UpRegion, ptr %rp_rs0, i32 0, i32 6
  %rslen = load i64, ptr %rslp0
  br label %rstr_loop
rstr_loop:
  %rsi = phi i64 [ %rslen, %rstrs_pre ], [ %rsi_dec, %rstr_body ]
  %rsdone = icmp eq i64 %rsi, 0
  br i1 %rsdone, label %recycle, label %rstr_body
rstr_body:
  %rsi_dec = sub i64 %rsi, 1
  %regs_rs = load ptr, ptr @up_g_regions
  %rp_rs = getelementptr %UpRegion, ptr %regs_rs, i64 %r64
  %rsarr_p = getelementptr %UpRegion, ptr %rp_rs, i32 0, i32 5
  %rsarr = load ptr, ptr %rsarr_p
  %rsep = getelementptr ptr, ptr %rsarr, i64 %rsi_dec
  %rsp = load ptr, ptr %rsep
  call void @up_strmap_del(ptr %rsp)
  call void @free(ptr %rsp)
  br label %rstr_loop
recycle:
  %regs_r = load ptr, ptr @up_g_regions
  %rp_r = getelementptr %UpRegion, ptr %regs_r, i64 %r64
  %lp_r = getelementptr %UpRegion, ptr %rp_r, i32 0, i32 1
  %cp_r = getelementptr %UpRegion, ptr %rp_r, i32 0, i32 2
  %slp_r = getelementptr %UpRegion, ptr %rp_r, i32 0, i32 6
  store i64 0, ptr %lp_r
  store i64 0, ptr %slp_r
  %rcap_r = load i64, ptr %cp_r
  %rbig = icmp ugt i64 %rcap_r, 4096
  br i1 %rbig, label %rfree_big, label %rpush_free
rfree_big:
  %ap_r = getelementptr %UpRegion, ptr %rp_r, i32 0, i32 0
  %arr_r = load ptr, ptr %ap_r
  call void @free(ptr %arr_r)
  store ptr null, ptr %ap_r
  store i64 0, ptr %cp_r
  br label %rpush_free
rpush_free:
  %flen = load i64, ptr @up_g_free_reg_len
  %fcap = load i64, ptr @up_g_free_reg_cap
  %fneed = icmp uge i64 %flen, %fcap
  br i1 %fneed, label %fgrow, label %fpush
fgrow:
  %fz = icmp eq i64 %fcap, 0
  %fd = shl i64 %fcap, 1
  %fncap = select i1 %fz, i64 8, i64 %fd
  %fbytes = shl i64 %fncap, 2
  %fold = load ptr, ptr @up_g_free_regs
  %fnew = call ptr @realloc(ptr %fold, i64 %fbytes)
  %fok = icmp ne ptr %fnew, null
  br i1 %fok, label %fgrow_ok, label %foom
foom:
  call void @up_oom()
  unreachable
fgrow_ok:
  store ptr %fnew, ptr @up_g_free_regs
  store i64 %fncap, ptr @up_g_free_reg_cap
  br label %fpush
fpush:
  %farr = load ptr, ptr @up_g_free_regs
  %fep = getelementptr i32, ptr %farr, i64 %flen
  store i32 %ridx, ptr %fep
  %flen2 = add i64 %flen, 1
  store i64 %flen2, ptr @up_g_free_reg_len
  br label %done
done:
  ret void
}

define internal void @up_scope_add_slot(i32 %scope_id, i32 %slot_idx) {
entry:
  %is_reg = icmp slt i32 %scope_id, 0
  br i1 %is_reg, label %add_reg, label %add_lex
add_reg:
  %ridx = and i32 %scope_id, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %r_arr_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 0
  %r_len_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 1
  %r_cap_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 2
  br label %common
add_lex:
  %scopes = load ptr, ptr @up_g_scopes
  %idx64 = zext i32 %scope_id to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %idx64
  %l_arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 0
  %l_len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 1
  %l_cap_p = getelementptr %UpScope, ptr %sc, i32 0, i32 2
  br label %common
common:
  %arr_p = phi ptr [ %r_arr_p, %add_reg ], [ %l_arr_p, %add_lex ]
  %len_p = phi ptr [ %r_len_p, %add_reg ], [ %l_len_p, %add_lex ]
  %cap_p = phi ptr [ %r_cap_p, %add_reg ], [ %l_cap_p, %add_lex ]
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %try_compact, label %store
try_compact:
  %has_c = icmp ugt i64 %cap, 0
  br i1 %has_c, label %comp_init, label %grow
comp_init:
  %carr = load ptr, ptr %arr_p
  %scnt_c = load i32, ptr @up_g_slot_count
  br label %comp_bwd
comp_bwd:
  %bi = phi i64 [ %len, %comp_init ], [ %bi_dec, %comp_blatch ]
  %bdone = icmp eq i64 %bi, 0
  br i1 %bdone, label %comp_fwd, label %comp_bbody
comp_bbody:
  %bi_dec = sub i64 %bi, 1
  %bep = getelementptr i32, ptr %carr, i64 %bi_dec
  %bidx = load i32, ptr %bep
  %b_same = icmp eq i32 %bidx, %slot_idx
  br i1 %b_same, label %comp_bzero, label %comp_bchk0
comp_bchk0:
  %b_ok0 = icmp ne i32 %bidx, 0
  %b_ok1 = icmp ule i32 %bidx, %scnt_c
  %b_ok = and i1 %b_ok0, %b_ok1
  br i1 %b_ok, label %comp_bchk1, label %comp_bzero
comp_bchk1:
  %bs = call ptr @up_slot_ptr(i32 %bidx)
  %bst_p = getelementptr %UpSlot, ptr %bs, i32 0, i32 6
  %bow_p = getelementptr %UpSlot, ptr %bs, i32 0, i32 3
  %bst = load i8, ptr %bst_p
  %bow = load i32, ptr %bow_p
  %bst_m = and i8 %bst, 9
  %bk1 = icmp eq i8 %bst_m, 1
  %bk2 = icmp eq i32 %bow, %scope_id
  %bkeep = and i1 %bk1, %bk2
  br i1 %bkeep, label %comp_bmark, label %comp_bzero
comp_bmark:
  %bst2 = or i8 %bst, 8
  store i8 %bst2, ptr %bst_p
  br label %comp_blatch
comp_bzero:
  store i32 0, ptr %bep
  br label %comp_blatch
comp_blatch:
  br label %comp_bwd
comp_fwd:
  br label %comp_loop
comp_loop:
  %ci = phi i64 [ 0, %comp_fwd ], [ %ci_n, %comp_latch ]
  %cw = phi i64 [ 0, %comp_fwd ], [ %cw_n, %comp_latch ]
  %cdone = icmp uge i64 %ci, %len
  br i1 %cdone, label %comp_done, label %comp_body
comp_body:
  %cep = getelementptr i32, ptr %carr, i64 %ci
  %cidx = load i32, ptr %cep
  %c_nz = icmp ne i32 %cidx, 0
  br i1 %c_nz, label %comp_keep, label %comp_latch
comp_keep:
  %cs = call ptr @up_slot_ptr(i32 %cidx)
  %cst_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 6
  %cst = load i8, ptr %cst_p
  %cst2 = and i8 %cst, 247
  store i8 %cst2, ptr %cst_p
  %cwep = getelementptr i32, ptr %carr, i64 %cw
  store i32 %cidx, ptr %cwep
  %cw_inc = add i64 %cw, 1
  br label %comp_latch
comp_latch:
  %cw_n = phi i64 [ %cw, %comp_body ], [ %cw_inc, %comp_keep ]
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

define internal void @up_strmap_put_len(ptr %p, i32 %sc, i32 %sidx, i64 %known_len) {
entry:
  %cap0 = load i64, ptr @up_g_strmap_cap
  %is0 = icmp eq i64 %cap0, 0
  br i1 %is0, label %init_tbl, label %chk_grow
init_tbl:
  call void @up_strmap_rehash(i64 64)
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
  %old_si = load i32, ptr %sip
  %sh_bit = and i32 %old_si, -2147483648
  %new_si = or i32 %sidx, %sh_bit
  store i32 %sc, ptr %scp
  store i32 %new_si, ptr %sip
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
  store i64 %known_len, ptr %dlnp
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

define internal void @up_strmap_put(ptr %p, i32 %sc, i32 %sidx) inlinehint {
entry:
  call void @up_strmap_put_len(ptr %p, i32 %sc, i32 %sidx, i64 -1)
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
  %tbl = load ptr, ptr @up_g_strmap
  %cap = load i64, ptr @up_g_strmap_cap
  %z = icmp eq ptr %tbl, null
  br i1 %z, label %done, label %go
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
  br i1 %emp, label %done, label %chk
chk:
  %eq = icmp eq ptr %k, %p
  br i1 %eq, label %do_del, label %next
next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
do_del:
  %nidx0 = add i64 %idx, 1
  %nidx = and i64 %nidx0, %mask
  %nent = getelementptr %UpStrEnt, ptr %tbl, i64 %nidx
  %nkp = getelementptr %UpStrEnt, ptr %nent, i32 0, i32 0
  %nk = load ptr, ptr %nkp
  %next_emp = icmp eq ptr %nk, null
  br i1 %next_emp, label %clear_slot, label %mark_tomb
clear_slot:
  store ptr null, ptr %kp
  %us = load i64, ptr @up_g_strmap_used
  %us1 = sub i64 %us, 1
  store i64 %us1, ptr @up_g_strmap_used
  br label %dec_live
mark_tomb:
  %tomb = inttoptr i64 1 to ptr
  store ptr %tomb, ptr %kp
  br label %dec_live
dec_live:
  %lv = load i64, ptr @up_g_strmap_live
  %lv1 = sub i64 %lv, 1
  store i64 %lv1, ptr @up_g_strmap_live
  br label %done
done:
  ret void
}

define internal void @up_scope_add_str_len(i32 %scope_id, ptr %str_ptr, i64 %known_len) {
entry:
  %is_reg = icmp slt i32 %scope_id, 0
  br i1 %is_reg, label %add_reg, label %add_lex
add_reg:
  %ridx = and i32 %scope_id, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %r_arr_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 5
  %r_len_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 6
  %r_cap_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 7
  %rlen = load i64, ptr %r_len_p
  %rcap = load i64, ptr %r_cap_p
  %rneed = icmp uge i64 %rlen, %rcap
  br i1 %rneed, label %rgrow, label %rstore
rgrow:
  %rz = icmp eq i64 %rcap, 0
  %rd = shl i64 %rcap, 1
  %rncap = select i1 %rz, i64 4, i64 %rd
  %rbytes = shl i64 %rncap, 3
  %rold = load ptr, ptr %r_arr_p
  %rnew = call ptr @realloc(ptr %rold, i64 %rbytes)
  %rok = icmp ne ptr %rnew, null
  br i1 %rok, label %rgrow_ok, label %oom
rgrow_ok:
  store ptr %rnew, ptr %r_arr_p
  store i64 %rncap, ptr %r_cap_p
  br label %rstore
rstore:
  %rarr = load ptr, ptr %r_arr_p
  %rep = getelementptr ptr, ptr %rarr, i64 %rlen
  store ptr %str_ptr, ptr %rep
  %rnlen = add i64 %rlen, 1
  store i64 %rnlen, ptr %r_len_p
  %rlen32 = trunc i64 %rlen to i32
  call void @up_strmap_put_len(ptr %str_ptr, i32 %scope_id, i32 %rlen32, i64 %known_len)
  ret void
add_lex:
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
  %ep = getelementptr ptr, ptr %arr, i64 %len
  store ptr %str_ptr, ptr %ep
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %len_p
  %len32 = trunc i64 %len to i32
  call void @up_strmap_put_len(ptr %str_ptr, i32 %scope_id, i32 %len32, i64 %known_len)
  ret void
}

define internal void @up_scope_add_str(i32 %scope_id, ptr %str_ptr) inlinehint {
entry:
  call void @up_scope_add_str_len(i32 %scope_id, ptr %str_ptr, i64 -1)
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
  %cjp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 1
  %ccp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 6
  %cj = load i8, ptr %cjp
  %cc = load i8, ptr %ccp
  %is_j1 = icmp eq i8 %cj, 1
  %is_c1 = icmp eq i8 %cc, 1
  %can_reap1 = and i1 %is_j1, %is_c1
  br i1 %can_reap1, label %comp_reap, label %comp_chk_det
comp_chk_det:
  %is_det5 = icmp eq i8 %cj, 5
  br i1 %is_det5, label %comp_chk_ret, label %comp_keep
comp_chk_ret:
  %cd_cp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 2
  %cd_st = load atomic i8, ptr %cd_cp acquire, align 1
  %cd_ret = and i8 %cd_st, 4
  %is_ret = icmp ne i8 %cd_ret, 0
  br i1 %is_ret, label %comp_reap, label %comp_keep
comp_reap:
  %cemp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 4
  %cem = load ptr, ptr %cemp
  %has_cem = icmp ne ptr %cem, null
  br i1 %has_cem, label %comp_reap_em, label %comp_reap_b
comp_reap_em:
  call void @free(ptr %cem)
  br label %comp_reap_b
comp_reap_b:
  %cisp = getelementptr %UpTaskBase, ptr %ctp, i32 0, i32 7
  %cis_sl = load i8, ptr %cisp
  %cuse_sl = icmp ne i8 %cis_sl, 0
  br i1 %cuse_sl, label %comp_reap_sl, label %comp_reap_hp
comp_reap_sl:
  %cfb_hd = load ptr, ptr @up_g_fbox_free
  store ptr %cfb_hd, ptr %ctp
  store ptr %ctp, ptr @up_g_fbox_free
  br label %comp_latch
comp_reap_hp:
  call void @free(ptr %ctp)
  br label %comp_latch
comp_keep:
  %cwep = getelementptr ptr, ptr %carr, i64 %cw
  store ptr %ctp, ptr %cwep
  %cw_inc = add i64 %cw, 1
  br label %comp_latch
comp_latch:
  %cw_n = phi i64 [ %cw, %comp_reap_sl ], [ %cw, %comp_reap_hp ], [ %cw_inc, %comp_keep ]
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
  %len_s = load i64, ptr %len_p
  %ep = getelementptr ptr, ptr %arr, i64 %len_s
  store ptr %task_ptr, ptr %ep
  %nlen = add i64 %len_s, 1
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
  %ncap0 = select i1 %is0, i32 16, i32 %dbl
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
  %rl = getelementptr %UpScope, ptr %sc, i32 0, i32 10
  store i64 0, ptr %sl
  store i64 0, ptr %stl
  store i64 0, ptr %tl
  store i64 0, ptr %rl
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p  = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %ow_p  = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %gen_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p
  %ow = load i32, ptr %ow_p
  %sg = load i32, ptr %gen_p
  %st_ld = and i8 %st, 3
  %c12 = icmp eq i8 %st_ld, 1
  %st_u = and i8 %st, 4
  %c3_u = icmp ne i8 %st_u, 0
  %c3_r = icmp slt i32 %ow, 0
  %c3 = or i1 %c3_u, %c3_r
  %c4 = icmp eq i32 %sg, %gen
  %a2 = and i1 %c3, %c4
  %ok = and i1 %c12, %a2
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
  %nbytes = shl i64 %ncap, 3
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
  %ep = getelementptr i64, ptr %items, i64 %len
  store i64 %h, ptr %ep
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
  %osc_is_reg = icmp slt i32 %osc, 0
  br i1 %osc_is_reg, label %free_reg, label %free_lex
free_reg:
  %ridx = and i32 %osc, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %rg_len_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 6
  %rg_arr_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 5
  br label %free_common
free_lex:
  %scopes = load ptr, ptr @up_g_scopes
  %osc64 = zext i32 %osc to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %osc64
  %lx_len_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %lx_arr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  br label %free_common
free_common:
  %rlen_p = phi ptr [ %rg_len_p, %free_reg ], [ %lx_len_p, %free_lex ]
  %rarr_p = phi ptr [ %rg_arr_p, %free_reg ], [ %lx_arr_p, %free_lex ]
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

define internal void @up_destroy_slot(i32 %idx, i1 %cascade, i32 %exclude_slot) inlinehint {
entry:
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %check
check:
  %i64 = zext i32 %idx to i64
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %st = load i8, ptr %st_p
  %st_ld = and i8 %st, 3
  %live = icmp eq i8 %st_ld, 1
  br i1 %live, label %run_deinit_check, label %done
run_deinit_check:
  %sd_d0 = load i64, ptr @up_g_scope_dirty
  %sd_d1 = add i64 %sd_d0, 1
  store i64 %sd_d1, ptr @up_g_scope_dirty
  %st_ds = or i8 %st, 2
  store i8 %st_ds, ptr %st_p
  %p_ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %p_ow = load i32, ptr %p_ow_p
  %p_is_lex = icmp sgt i32 %p_ow, 0
  %cctx = alloca %UpCollectCtx, align 8
  %di = call i32 @up_slot_desc_idx(ptr %s)
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  br i1 %cascade, label %check_visit, label %deinit_check
check_visit:
  %visit_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %visit = load ptr, ptr %visit_p
  %pay = call ptr @up_slot_payload(ptr %s)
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
  %deinit_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 1
  %deinit = load ptr, ptr %deinit_p
  %has_deinit = icmp ne ptr %deinit, null
  br i1 %has_deinit, label %call_deinit, label %teardown
call_deinit:
  %gen_p0 = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %gen0 = load i32, ptr %gen_p0
  %gen0_64 = zext i32 %gen0 to i64
  %gen_hi = shl i64 %gen0_64, 32
  %h = or i64 %gen_hi, %i64
  call void %deinit(i64 %h)
  br label %teardown
teardown:
  ; Slot address %s is permanently stable (2-level pages never realloc)
  %gn3_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %kd3_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  store i8 0, ptr %st_p
  %g_old = load i32, ptr %gn3_p
  %g_low = and i32 %g_old, 2147483647
  %g_inc = add i32 %g_low, 1
  %g_msk = and i32 %g_inc, 2147483647
  %g_is0 = icmp eq i32 %g_msk, 0
  %g_new = select i1 %g_is0, i32 1, i32 %g_msk
  store i32 %g_new, ptr %gn3_p
  %kd3 = load i8, ptr %kd3_p
  %ak3 = and i8 %kd3, 3
  %is_inl3 = icmp eq i8 %ak3, 2
  br i1 %is_inl3, label %free_done, label %check_sb32
check_sb32:
  %py3 = load ptr, ptr %s
  %use_sb = icmp eq i8 %ak3, 1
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
  store i8 0, ptr %kd3_p
  %fh = load i32, ptr @up_g_free_head
  %fh64 = zext i32 %fh to i64
  store i64 %fh64, ptr %s
  store i32 %idx, ptr @up_g_free_head
  %lv = load i64, ptr @up_g_live
  %lv2 = sub i64 %lv, 1
  store i64 %lv2, ptr @up_g_live
  %fr = load i64, ptr @up_g_freed
  %fr2 = add i64 %fr, 1
  store i64 %fr2, ptr @up_g_freed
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
  %cip = getelementptr i64, ptr %citems, i64 %ci
  %ch = load i64, ptr %cip
  %cidx = trunc i64 %ch to i32
  %cgen64 = lshr i64 %ch, 32
  %cgen = trunc i64 %cgen64 to i32
  %cskip = icmp eq i32 %cidx, %exclude_slot
  br i1 %cskip, label %cloop_latch, label %ccheck
ccheck:
  %cs = call ptr @up_slot_ptr(i32 %cidx)
  %cst_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 6
  %cgn_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 2
  %cow_p = getelementptr %UpSlot, ptr %cs, i32 0, i32 3
  %cst = load i8, ptr %cst_p
  %csg = load i32, ptr %cgn_p
  %cow = load i32, ptr %cow_p
  %cal = and i8 %cst, 1
  %c_ok1 = icmp ne i8 %cal, 0
  %c_ok3 = icmp eq i32 %csg, %cgen
  %c_alive = and i1 %c_ok1, %c_ok3
  br i1 %c_alive, label %cchk_kind, label %cloop_latch
cchk_kind:
  %c_is_reg0 = icmp slt i32 %cow, 0
  %c_is_reg = and i1 %c_is_reg0, %p_is_lex
  br i1 %c_is_reg, label %cdestroy_reg, label %cchk_uniq
cdestroy_reg:
  %c_has_ex = icmp ne i32 %exclude_slot, 0
  br i1 %c_has_ex, label %cdestroy_reg_chk_ex, label %cdestroy_reg_go
cdestroy_reg_chk_ex:
  %exs = call ptr @up_slot_ptr(i32 %exclude_slot)
  %exow_p = getelementptr %UpSlot, ptr %exs, i32 0, i32 3
  %exow = load i32, ptr %exow_p
  %ex_same = icmp eq i32 %exow, %cow
  br i1 %ex_same, label %cloop_latch, label %cdestroy_reg_go
cdestroy_reg_go:
  call void @up_region_destroy(i32 %cow)
  br label %cloop_latch
cchk_uniq:
  %cuq = and i8 %cst, 4
  %c_ok2 = icmp ne i8 %cuq, 0
  br i1 %c_ok2, label %cdestroy, label %cloop_latch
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
define internal void @up_flow_free_ret(ptr %box) {
entry:
  %rkp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 5
  %rk = load i8, ptr %rkp
  %has_rk = icmp ne i8 %rk, 0
  br i1 %has_rk, label %free_pl, label %done
free_pl:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %r64 = load i64, ptr %rp
  %rawp = inttoptr i64 %r64 to ptr
  %nz = icmp ne ptr %rawp, null
  br i1 %nz, label %chk_kind, label %clr_str
chk_kind:
  %is_cancel = icmp eq i8 %rk, 3
  br i1 %is_cancel, label %do_cancel, label %chk_chan
do_cancel:
  %crcp = getelementptr i64, ptr %rawp, i64 2
  %cold = atomicrmw sub ptr %crcp, i64 1 acq_rel
  %clast = icmp eq i64 %cold, 1
  br i1 %clast, label %do_fstr, label %clr_str
chk_chan:
  %is_chan = icmp eq i8 %rk, 4
  br i1 %is_chan, label %do_chan, label %do_fstr
do_chan:
  %cfn = load ptr, ptr @up_g_chan_release_fn
  %hcfn = icmp ne ptr %cfn, null
  br i1 %hcfn, label %call_chan, label %clr_str
call_chan:
  call void %cfn(ptr %rawp)
  br label %clr_str
do_fstr:
  call void @free(ptr %rawp)
  br label %clr_str
clr_str:
  store i64 0, ptr %rp
  store i8 0, ptr %rkp
  br label %done
done:
  ret void
}

define internal void @up_flow_free_payload(ptr %box) {
entry:
  call void @up_flow_free_ret(ptr %box)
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
  store atomic i8 7, ptr %cp release, align 1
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
  %jp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 6
  store i8 1, ptr %jp
  store i8 1, ptr %cp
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
  %jp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %j = load i8, ptr %jp
  %is_th = icmp eq i8 %j, 0
  br i1 %is_th, label %do_det_th, label %chk_pool
do_det_th:
  %tid_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 0
  %tid = load i64, ptr %tid_p
  %rc = call i32 @pthread_detach(i64 %tid)
  br label %do_atomic_det
chk_pool:
  %is_pool = icmp eq i8 %j, 6
  br i1 %is_pool, label %do_atomic_det, label %chk_aio
do_atomic_det:
  store i8 5, ptr %jp
  %cons_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 6
  store i8 1, ptr %cons_p
  %cp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 2
  %prev = atomicrmw or ptr %cp, i8 2 acq_rel, align 1
  %b0 = and i8 %prev, 1
  %was_done = icmp ne i8 %b0, 0
  br i1 %was_done, label %caller_reap, label %done
caller_reap:
  call void @up_flow_free_payload(ptr %task_base)
  store i8 1, ptr %jp
  br label %done
chk_aio:
  %is_w = icmp eq i8 %j, 3
  %is_r = icmp eq i8 %j, 4
  %is_aio = or i1 %is_w, %is_r
  br i1 %is_aio, label %do_aio, label %done
do_aio:
  call void @up_asyncio_complete(ptr %task_base)
  call void @up_flow_free_payload(ptr %task_base)
  store i8 1, ptr %jp
  %cons_a = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 6
  store i8 1, ptr %cons_a
  br label %done
done:
  ret void
}

; === Fast thread-local 64-byte UpFlowBox slab allocator ===
define internal ptr @up_flow_box_alloc(i64 %sz) inlinehint {
entry:
  %small = icmp ule i64 %sz, 64
  br i1 %small, label %try_free, label %heap_fb
try_free:
  %hd = load ptr, ptr @up_g_fbox_free
  %has_f = icmp ne ptr %hd, null
  br i1 %has_f, label %pop_f, label %try_bump
pop_f:
  %nxt = load ptr, ptr %hd
  store ptr %nxt, ptr @up_g_fbox_free
  br label %zero64
try_bump:
  %cur = load ptr, ptr @up_g_fbox_cur
  %end = load ptr, ptr @up_g_fbox_end
  %has_b = icmp ult ptr %cur, %end
  br i1 %has_b, label %do_bump, label %refill
do_bump:
  %cnxt = getelementptr i8, ptr %cur, i64 64
  store ptr %cnxt, ptr @up_g_fbox_cur
  br label %zero64
refill:
  %csz = load i64, ptr @up_g_fbox_sz
  %ch = call ptr @malloc(i64 %csz)
  %cok = icmp ne ptr %ch, null
  br i1 %cok, label %refill_ok, label %fb_oom
fb_oom:
  call void @up_oom()
  unreachable
refill_ok:
  %prev_ch = load ptr, ptr @up_g_slab_chunks
  store ptr %prev_ch, ptr %ch
  store ptr %ch, ptr @up_g_slab_chunks
  %c_obj = getelementptr i8, ptr %ch, i64 64
  %c_nxt = getelementptr i8, ptr %ch, i64 128
  %c_end = getelementptr i8, ptr %ch, i64 %csz
  store ptr %c_nxt, ptr @up_g_fbox_cur
  store ptr %c_end, ptr @up_g_fbox_end
  %c_lt = icmp ult i64 %csz, 65536
  %c_dbl = shl i64 %csz, 1
  %c_nsz = select i1 %c_lt, i64 %c_dbl, i64 65536
  store i64 %c_nsz, ptr @up_g_fbox_sz
  br label %zero64
zero64:
  %p = phi ptr [ %hd, %pop_f ], [ %cur, %do_bump ], [ %c_obj, %refill_ok ]
  %z0 = getelementptr i64, ptr %p, i64 0
  %z1 = getelementptr i64, ptr %p, i64 1
  %z2 = getelementptr i64, ptr %p, i64 2
  %z3 = getelementptr i64, ptr %p, i64 3
  %z4 = getelementptr i64, ptr %p, i64 4
  %z5 = getelementptr i64, ptr %p, i64 5
  %z6 = getelementptr i64, ptr %p, i64 6
  %z7 = getelementptr i64, ptr %p, i64 7
  store i64 0, ptr %z0
  store i64 0, ptr %z1
  store i64 0, ptr %z2
  store i64 0, ptr %z3
  store i64 0, ptr %z4
  store i64 0, ptr %z5
  store i64 0, ptr %z6
  store i64 0, ptr %z7
  %isp = getelementptr %UpTaskBase, ptr %p, i32 0, i32 7
  store i8 1, ptr %isp
  ret ptr %p
heap_fb:
  %hp = call ptr @calloc(i64 1, i64 %sz)
  %hok = icmp ne ptr %hp, null
  br i1 %hok, label %ret_hp, label %fb_oom
ret_hp:
  ret ptr %hp
}

; === M:N Sharded Work-Stealing Lightweight upflow Scheduler (8 shards, batch pop, spin-then-park) ===
define internal void @up_fp_shard_lock(ptr %sh) alwaysinline {
entry:
  br label %try_acq
try_acq:
  %res = cmpxchg weak ptr %sh, i32 0, i32 1 acquire monotonic
  %ok = extractvalue { i32, i1 } %res, 1
  br i1 %ok, label %done, label %spin
spin:
  %v = load atomic i32, ptr %sh monotonic, align 4
  %free = icmp eq i32 %v, 0
  br i1 %free, label %try_acq, label %spin
done:
  ret void
}

define internal void @up_fp_shard_unlock(ptr %sh) alwaysinline {
entry:
  store atomic i32 0, ptr %sh release, align 4
  ret void
}

define internal i64 @up_fp_shard_pop_batch(i32 %sid, ptr %batch, i64 %max_n, i1 %lifo) inlinehint {
entry:
  %s64 = zext i32 %sid to i64
  %sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %s64
  %len_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 6
  %len0 = load atomic i64, ptr %len_p monotonic, align 8
  %emp0 = icmp eq i64 %len0, 0
  br i1 %emp0, label %ret0, label %lock_it
lock_it:
  call void @up_fp_shard_lock(ptr %sh)
  %len = load i64, ptr %len_p
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %unlk0, label %do_pop
unlk0:
  call void @up_fp_shard_unlock(ptr %sh)
  ret i64 0
do_pop:
  %ring_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 2
  %cap_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 3
  %head_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 4
  %tail_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 5
  %ring = load ptr, ptr %ring_p
  %cap = load i64, ptr %cap_p
  %mask = sub i64 %cap, 1
  %lt = icmp ult i64 %len, %max_n
  %take = select i1 %lt, i64 %len, i64 %max_n
  br i1 %lifo, label %pop_lifo_init, label %pop_fifo_init
pop_lifo_init:
  %t0 = load i64, ptr %tail_p
  br label %pop_lifo
pop_lifo:
  %li = phi i64 [ 0, %pop_lifo_init ], [ %li_n, %pop_lifo_body ]
  %lt_cur = phi i64 [ %t0, %pop_lifo_init ], [ %lt_next, %pop_lifo_body ]
  %ldone = icmp uge i64 %li, %take
  br i1 %ldone, label %pop_lifo_fin, label %pop_lifo_body
pop_lifo_body:
  %lt_dec = sub i64 %lt_cur, 1
  %lt_next = and i64 %lt_dec, %mask
  %src_p = getelementptr %UpFlowJob, ptr %ring, i64 %lt_next
  %dst_p = getelementptr %UpFlowJob, ptr %batch, i64 %li
  %jv = load %UpFlowJob, ptr %src_p
  store %UpFlowJob %jv, ptr %dst_p
  %li_n = add i64 %li, 1
  br label %pop_lifo
pop_lifo_fin:
  store i64 %lt_cur, ptr %tail_p
  br label %pop_done
pop_fifo_init:
  %h0 = load i64, ptr %head_p
  br label %pop_fifo
pop_fifo:
  %fi = phi i64 [ 0, %pop_fifo_init ], [ %fi_n, %pop_fifo_body ]
  %fh_cur = phi i64 [ %h0, %pop_fifo_init ], [ %fh_next, %pop_fifo_body ]
  %fdone = icmp uge i64 %fi, %take
  br i1 %fdone, label %pop_fifo_fin, label %pop_fifo_body
pop_fifo_body:
  %fsrc_p = getelementptr %UpFlowJob, ptr %ring, i64 %fh_cur
  %fdst_p = getelementptr %UpFlowJob, ptr %batch, i64 %fi
  %fjv = load %UpFlowJob, ptr %fsrc_p
  store %UpFlowJob %fjv, ptr %fdst_p
  %fh_inc = add i64 %fh_cur, 1
  %fh_next = and i64 %fh_inc, %mask
  %fi_n = add i64 %fi, 1
  br label %pop_fifo
pop_fifo_fin:
  store i64 %fh_cur, ptr %head_p
  br label %pop_done
pop_done:
  %nlen = sub i64 %len, %take
  store atomic i64 %nlen, ptr %len_p release, align 8
  call void @up_fp_shard_unlock(ptr %sh)
  ret i64 %take
ret0:
  ret i64 0
}

define internal i64 @up_fp_mq_steal_batch(ptr %batch, i64 %max_n) inlinehint {
entry:
  %ring = load ptr, ptr @up_fp_mq_ring
  %has_r = icmp ne ptr %ring, null
  br i1 %has_r, label %retry, label %ret0
retry:
  %h = load atomic i64, ptr @up_fp_mq_head acquire, align 8
  %t = load atomic i64, ptr @up_fp_mq_tail acquire, align 8
  %avail = sub i64 %t, %h
  %has = icmp sgt i64 %avail, 0
  br i1 %has, label %calc, label %ret0
calc:
  ; Take avail / 8 (clamped to [1, max_n]) so coarse heavy tasks (e.g. 4-way mandelbrot)
  ; are never hogged by one worker, while large bursts (1K..16K) amortize CAS with full batches!
  %div8 = lshr i64 %avail, 3
  %is0 = icmp eq i64 %div8, 0
  %at1 = select i1 %is0, i64 1, i64 %div8
  %lt = icmp ult i64 %at1, %max_n
  %take = select i1 %lt, i64 %at1, i64 %max_n
  br label %copy_loop
copy_loop:
  %ci = phi i64 [ 0, %calc ], [ %ci_n, %copy_body ]
  %cdone = icmp uge i64 %ci, %take
  br i1 %cdone, label %commit, label %copy_body
copy_body:
  %pos0 = add i64 %h, %ci
  %pos = and i64 %pos0, 16383
  %sp = getelementptr %UpFlowJob, ptr %ring, i64 %pos
  %sp0 = getelementptr %UpFlowJob, ptr %sp, i32 0, i32 0
  %sp1 = getelementptr %UpFlowJob, ptr %sp, i32 0, i32 1
  %fn = load atomic ptr, ptr %sp0 monotonic, align 8
  %bx = load atomic ptr, ptr %sp1 monotonic, align 8
  %dp = getelementptr %UpFlowJob, ptr %batch, i64 %ci
  %dp0 = getelementptr %UpFlowJob, ptr %dp, i32 0, i32 0
  %dp1 = getelementptr %UpFlowJob, ptr %dp, i32 0, i32 1
  store ptr %fn, ptr %dp0
  store ptr %bx, ptr %dp1
  %ci_n = add i64 %ci, 1
  br label %copy_loop
commit:
  %nh = add i64 %h, %take
  %cx = cmpxchg weak ptr @up_fp_mq_head, i64 %h, i64 %nh seq_cst monotonic
  %ok = extractvalue { i64, i1 } %cx, 1
  br i1 %ok, label %ret_ok, label %retry
ret_ok:
  ret i64 %take
ret0:
  ret i64 0
}

define internal i1 @up_fp_any_pending() inlinehint {
entry:
  %mh = load atomic i64, ptr @up_fp_mq_head seq_cst, align 8
  %mt = load atomic i64, ptr @up_fp_mq_tail seq_cst, align 8
  %mhas = icmp ne i64 %mt, %mh
  br i1 %mhas, label %ret_t, label %chk
chk:
  %i = phi i64 [ 0, %entry ], [ %i_n, %next ]
  %done = icmp uge i64 %i, 8
  br i1 %done, label %ret_f, label %body
body:
  %sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %i
  %lp = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 6
  %lv = load atomic i64, ptr %lp seq_cst, align 8
  %pos = icmp sgt i64 %lv, 0
  br i1 %pos, label %ret_t, label %next
next:
  %i_n = add i64 %i, 1
  br label %chk
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal void @up_fp_wake_one() inlinehint {
entry:
  %sp = load atomic i32, ptr @up_fp_spinning monotonic, align 4
  %has_sp = icmp sgt i32 %sp, 0
  br i1 %has_sp, label %done, label %chk_w
chk_w:
  %wt = load atomic i32, ptr @up_fp_waiters monotonic, align 4
  %has_w = icmp sgt i32 %wt, 0
  br i1 %has_w, label %try_not, label %done
try_not:
  %cx = cmpxchg ptr @up_fp_notified, i32 0, i32 1 seq_cst monotonic
  %ok = extractvalue { i32, i1 } %cx, 1
  br i1 %ok, label %do_sig, label %done
do_sig:
  %ls = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %sg = call i32 @pthread_cond_signal(ptr @up_fp_cv)
  %us = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %done
done:
  ret void
}

define internal void @up_fp_spawn_one_worker() noinline {
entry:
  %lw = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %nw = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %can_sp = icmp ult i32 %nw, 8
  br i1 %can_sp, label %sp_go, label %sp_unlk
sp_go:
  %wtid = alloca i64, align 8
  %nw64 = zext i32 %nw to i64
  %warg = inttoptr i64 %nw64 to ptr
  %wcr = call i32 @up_pthread_spawn_worker(ptr %wtid, ptr @up_flow_worker_loop, ptr %warg)
  %wtv = load i64, ptr %wtid
  %wslot = getelementptr [32 x i64], ptr @up_fp_tids, i64 0, i64 %nw64
  store i64 %wtv, ptr %wslot
  %nw1 = add i32 %nw, 1
  store atomic i32 %nw1, ptr @up_fp_nworkers release, align 4
  br label %sp_unlk
sp_unlk:
  %uw = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  ret void
}

define internal ptr @up_flow_worker_loop(ptr %arg) {
entry:
  %wid64 = ptrtoint ptr %arg to i64
  %wid = trunc i64 %wid64 to i32
  store i32 %wid, ptr @up_fp_worker_id
  %my_sh = and i32 %wid, 7
  %my_s64 = zext i32 %my_sh to i64
  %own_sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %my_s64
  %own_lp = getelementptr %UpFlowShard, ptr %own_sh, i32 0, i32 6
  %batch = alloca [128 x %UpFlowJob], align 8
  br label %loop
loop:
  ; 1. Own shard (nested upflow locality)
  %got_own = call i64 @up_fp_shard_pop_batch(i32 %my_sh, ptr %batch, i64 64, i1 true)
  %has_own = icmp ugt i64 %got_own, 0
  br i1 %has_own, label %run_batch, label %try_mq
try_mq:
  ; 2. Lock-free main runqueue (1 CAS steals up to 128 tasks!)
  %got_mq = call i64 @up_fp_mq_steal_batch(ptr %batch, i64 128)
  %has_mq = icmp ugt i64 %got_mq, 0
  br i1 %has_mq, label %run_batch, label %try_steal
try_steal:
  br label %steal_loop
steal_loop:
  %sk = phi i32 [ 1, %try_steal ], [ %sk_n, %steal_next ]
  %sdone = icmp uge i32 %sk, 8
  br i1 %sdone, label %spin_init, label %steal_body
steal_body:
  %v0 = add i32 %my_sh, %sk
  %vid = and i32 %v0, 7
  %got_st = call i64 @up_fp_shard_pop_batch(i32 %vid, ptr %batch, i64 32, i1 false)
  %has_st = icmp ugt i64 %got_st, 0
  br i1 %has_st, label %run_batch, label %steal_next
steal_next:
  %sk_n = add i32 %sk, 1
  br label %steal_loop
run_batch:
  %nb = phi i64 [ %got_own, %loop ], [ %got_mq, %try_mq ], [ %got_st, %steal_body ]
  %busy_inc = atomicrmw add ptr @up_fp_busy, i32 1 seq_cst, align 4
  %wt_h = load atomic i32, ptr @up_fp_waiters monotonic, align 4
  %nw_h = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %need_w = icmp sgt i32 %wt_h, 0
  %can_sp_h = icmp ult i32 %nw_h, 8
  %want_h = or i1 %need_w, %can_sp_h
  br i1 %want_h, label %chk_handoff, label %run_loop
chk_handoff:
  %mh_h = load atomic i64, ptr @up_fp_mq_head monotonic, align 8
  %mt_h = load atomic i64, ptr @up_fp_mq_tail monotonic, align 8
  %rem_mq = sub i64 %mt_h, %mh_h
  %more_mq = icmp sgt i64 %rem_mq, 0
  br i1 %more_mq, label %do_handoff_sel, label %run_loop
do_handoff_sel:
  %busy_h = load atomic i32, ptr @up_fp_busy monotonic, align 4
  %not_awake = add i32 %busy_h, %wt_h
  %idle_h = sub i32 %nw_h, %not_awake
  %idle_h64 = sext i32 %idle_h to i64
  %short_h = icmp slt i64 %idle_h64, %rem_mq
  %sp_h = load atomic i32, ptr @up_fp_spinning monotonic, align 4
  %no_sp = icmp sle i32 %sp_h, 0
  %big_rem = icmp sge i64 %rem_mq, 64
  %ok_h0 = or i1 %no_sp, %big_rem
  %ok_h = and i1 %ok_h0, %short_h
  br i1 %ok_h, label %do_handoff_go, label %run_loop
do_handoff_go:
  br i1 %need_w, label %do_handoff, label %do_handoff_spawn
do_handoff:
  call void @up_fp_wake_one()
  br label %run_loop
do_handoff_spawn:
  call void @up_fp_spawn_one_worker()
  br label %run_loop
run_loop:
  %ri = phi i64 [ 0, %run_batch ], [ 0, %chk_handoff ], [ 0, %do_handoff_sel ], [ 0, %do_handoff ], [ 0, %do_handoff_spawn ], [ %ri_n, %run_body ]
  %rdone = icmp uge i64 %ri, %nb
  br i1 %rdone, label %run_done, label %run_body
run_done:
  %busy_dec = atomicrmw sub ptr @up_fp_busy, i32 1 seq_cst, align 4
  br label %loop
run_body:
  %jp = getelementptr %UpFlowJob, ptr %batch, i64 %ri
  %fnp = getelementptr %UpFlowJob, ptr %jp, i32 0, i32 0
  %bxp = getelementptr %UpFlowJob, ptr %jp, i32 0, i32 1
  %fn = load ptr, ptr %fnp
  %bx = load ptr, ptr %bxp
  %ign = call ptr %fn(ptr %bx)
  %ri_n = add i64 %ri, 1
  br label %run_loop
spin_init:
  %sp_inc = atomicrmw add ptr @up_fp_spinning, i32 1 seq_cst, align 4
  br label %spin_loop
spin_loop:
  %sp = phi i32 [ 0, %spin_init ], [ %sp_n, %spin_step ]
  %smh = load atomic i64, ptr @up_fp_mq_head monotonic, align 8
  %smt = load atomic i64, ptr @up_fp_mq_tail monotonic, align 8
  %sm_has = icmp ne i64 %smt, %smh
  br i1 %sm_has, label %spin_found_mq, label %spin_chk_own
spin_found_mq:
  %sp_dec_m = atomicrmw sub ptr @up_fp_spinning, i32 1 seq_cst, align 4
  br label %try_mq
spin_chk_own:
  %ol = load atomic i64, ptr %own_lp monotonic, align 8
  %ohas = icmp sgt i64 %ol, 0
  br i1 %ohas, label %spin_found_own, label %spin_chk_other
spin_found_own:
  %sp_dec_o = atomicrmw sub ptr @up_fp_spinning, i32 1 seq_cst, align 4
  br label %loop
spin_chk_other:
  %sp_m = and i32 %sp, 63
  %chk_all = icmp eq i32 %sp_m, 63
  br i1 %chk_all, label %spin_scan, label %spin_chk_stop
spin_scan:
  %any_o = call i1 @up_fp_any_pending()
  br i1 %any_o, label %spin_found_own, label %spin_chk_stop
spin_chk_stop:
  %sp_stp = load atomic i8, ptr @up_fp_stop monotonic, align 1
  %sp_is_stp = icmp ne i8 %sp_stp, 0
  br i1 %sp_is_stp, label %spin_exit, label %spin_backoff
spin_exit:
  %sp_dec_e = atomicrmw sub ptr @up_fp_spinning, i32 1 seq_cst, align 4
  br label %worker_exit
spin_backoff:
  %bi = phi i32 [ 0, %spin_chk_stop ], [ %bi_n, %spin_backoff ]
  call void asm sideeffect "", ""()
  %bi_n = add i32 %bi, 1
  %bi_done = icmp uge i32 %bi_n, 32
  br i1 %bi_done, label %spin_step, label %spin_backoff
spin_step:
  %sp_n = add i32 %sp, 1
  %sp_done = icmp uge i32 %sp_n, 4000
  br i1 %sp_done, label %do_park, label %spin_loop
do_park:
  %sp_dec_p = atomicrmw sub ptr @up_fp_spinning, i32 1 seq_cst, align 4
  %l1 = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %w_inc = atomicrmw add ptr @up_fp_waiters, i32 1 seq_cst, align 4
  br label %park_chk
park_chk:
  store atomic i32 0, ptr @up_fp_notified seq_cst, align 4
  %p_any = call i1 @up_fp_any_pending()
  br i1 %p_any, label %unpark, label %park_chk_stop
park_chk_stop:
  %p_stp = load atomic i8, ptr @up_fp_stop seq_cst, align 1
  %p_is_stp = icmp ne i8 %p_stp, 0
  br i1 %p_is_stp, label %unpark_exit, label %park_wait
park_wait:
  %w = call i32 @pthread_cond_wait(ptr @up_fp_cv, ptr @up_fp_mu)
  br label %park_chk
unpark:
  %w_dec = atomicrmw sub ptr @up_fp_waiters, i32 1 seq_cst, align 4
  %u1 = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %loop
unpark_exit:
  %w_dec2 = atomicrmw sub ptr @up_fp_waiters, i32 1 seq_cst, align 4
  %u_ex = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %worker_exit
worker_exit:
  call void @up_thread_cleanup()
  ret ptr null
}

define internal i32 @up_pthread_spawn_worker(ptr %tid, ptr %fn, ptr %arg) {
entry:
  %attr = alloca [128 x i8], align 8
  %rc0 = call i32 @pthread_attr_init(ptr %attr)
  %ok0 = icmp eq i32 %rc0, 0
  br i1 %ok0, label %with_attr, label %fallback
with_attr:
  %rc1 = call i32 @pthread_attr_setstacksize(ptr %attr, i64 8388608)
  %rc2 = call i32 @pthread_create(ptr %tid, ptr %attr, ptr %fn, ptr %arg)
  %rc3 = call i32 @pthread_attr_destroy(ptr %attr)
  ret i32 %rc2
fallback:
  %rcf = call i32 @pthread_create(ptr %tid, ptr null, ptr %fn, ptr %arg)
  ret i32 %rcf
}

define internal void @up_flow_pool_init() inlinehint {
entry:
  %in0 = load atomic i8, ptr @up_fp_inited acquire, align 1
  %ok0 = icmp ne i8 %in0, 0
  br i1 %ok0, label %done, label %slow
slow:
  %l1 = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %in1 = load i8, ptr @up_fp_inited
  %ok1 = icmp ne i8 %in1, 0
  br i1 %ok1, label %unlock, label %do_init
do_init:
  %mq = call ptr @calloc(i64 16384, i64 16)
  store ptr %mq, ptr @up_fp_mq_ring
  store atomic i64 0, ptr @up_fp_mq_tail release, align 8
  store i64 0, ptr @up_fp_mq_head_c
  store atomic i64 0, ptr @up_fp_mq_head release, align 8
  store atomic i32 0, ptr @up_fp_spinning release, align 4
  store atomic i32 0, ptr @up_fp_waiters release, align 4
  store atomic i32 0, ptr @up_fp_notified release, align 4
  store atomic i32 0, ptr @up_fp_nworkers release, align 4
  store atomic i32 0, ptr @up_fp_busy release, align 4
  store atomic i8 0, ptr @up_fp_stop release, align 1
  br label %init_sh
init_sh:
  %si = phi i64 [ 0, %do_init ], [ %si_n, %init_sh_body ]
  %sdone = icmp uge i64 %si, 8
  br i1 %sdone, label %init_fin, label %init_sh_body
init_sh_body:
  %sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %si
  store %UpFlowShard zeroinitializer, ptr %sh
  %si_n = add i64 %si, 1
  br label %init_sh
init_fin:
  store atomic i8 1, ptr @up_fp_inited release, align 1
  br label %unlock
unlock:
  %u1 = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %done
done:
  ret void
}

define internal void @up_flow_pool_shutdown() {
entry:
  %in0 = load atomic i8, ptr @up_fp_inited acquire, align 1
  %ok0 = icmp ne i8 %in0, 0
  br i1 %ok0, label %do_stop, label %done
do_stop:
  %l1 = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  store atomic i8 1, ptr @up_fp_stop seq_cst, align 1
  %bc = call i32 @pthread_cond_broadcast(ptr @up_fp_cv)
  %u1 = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %jloop
jloop:
  %ji = phi i32 [ 0, %do_stop ], [ %ji_n, %jnext ]
  %jdone = icmp uge i32 %ji, 32
  br i1 %jdone, label %free_shards, label %jbody
jbody:
  %j64 = zext i32 %ji to i64
  %tp = getelementptr [32 x i64], ptr @up_fp_tids, i64 0, i64 %j64
  %tv = load i64, ptr %tp
  %has_t = icmp ne i64 %tv, 0
  br i1 %has_t, label %do_join, label %jnext
do_join:
  %jr = call i32 @pthread_join(i64 %tv, ptr null)
  store i64 0, ptr %tp
  br label %jnext
jnext:
  %ji_n = add i32 %ji, 1
  br label %jloop
free_shards:
  %mq = load ptr, ptr @up_fp_mq_ring
  call void @free(ptr %mq)
  store ptr null, ptr @up_fp_mq_ring
  store atomic i64 0, ptr @up_fp_mq_tail release, align 8
  store i64 0, ptr @up_fp_mq_head_c
  store atomic i64 0, ptr @up_fp_mq_head release, align 8
  br label %fs_loop
fs_loop:
  %fi = phi i64 [ 0, %free_shards ], [ %fi_n, %fs_body ]
  %fdone = icmp uge i64 %fi, 8
  br i1 %fdone, label %reset_all, label %fs_body
fs_body:
  %sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %fi
  %rp = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 2
  %ring = load ptr, ptr %rp
  call void @free(ptr %ring)
  store %UpFlowShard zeroinitializer, ptr %sh
  %fi_n = add i64 %fi, 1
  br label %fs_loop
reset_all:
  store atomic i32 0, ptr @up_fp_spinning release, align 4
  store atomic i32 0, ptr @up_fp_waiters release, align 4
  store atomic i32 0, ptr @up_fp_notified release, align 4
  store atomic i8 0, ptr @up_fp_stop release, align 1
  store atomic i32 0, ptr @up_fp_nworkers release, align 4
  store atomic i32 0, ptr @up_fp_busy release, align 4
  store atomic i8 0, ptr @up_fp_inited release, align 1
  br label %done
done:
  ret void
}

define internal void @up_flow_spawn(ptr %thunk, ptr %task_base) {
entry:
  call void @up_flow_pool_init()
  %jp = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  store i8 6, ptr %jp
  %wid = load i32, ptr @up_fp_worker_id
  %is_w = icmp sge i32 %wid, 0
  br i1 %is_w, label %sh_own, label %mq_try
mq_try:
  ; Wait-free, lock-free SPMC push with producer-private head cache (ZERO cross-core reads on fast path!)
  %mt = load i64, ptr @up_fp_mq_tail
  %mhc = load i64, ptr @up_fp_mq_head_c
  %used0 = sub i64 %mt, %mhc
  %mfull0 = icmp uge i64 %used0, 16384
  br i1 %mfull0, label %mq_reload_h, label %mq_push
mq_reload_h:
  %mh = load atomic i64, ptr @up_fp_mq_head acquire, align 8
  store i64 %mh, ptr @up_fp_mq_head_c
  %used1 = sub i64 %mt, %mh
  %mfull1 = icmp uge i64 %used1, 16384
  br i1 %mfull1, label %sh_rr, label %mq_push
mq_push:
  %mring = load ptr, ptr @up_fp_mq_ring
  %midx = and i64 %mt, 16383
  %mdp = getelementptr %UpFlowJob, ptr %mring, i64 %midx
  %md0 = getelementptr %UpFlowJob, ptr %mdp, i32 0, i32 0
  %md1 = getelementptr %UpFlowJob, ptr %mdp, i32 0, i32 1
  store atomic ptr %thunk, ptr %md0 monotonic, align 8
  store atomic ptr %task_base, ptr %md1 monotonic, align 8
  %mt1 = add i64 %mt, 1
  store atomic i64 %mt1, ptr @up_fp_mq_tail seq_cst, align 8
  %wcnt_m = load atomic i32, ptr @up_fp_waiters seq_cst, align 4
  %has_wm = icmp sgt i32 %wcnt_m, 0
  br i1 %has_wm, label %mq_wake_chk, label %mq_nw_chk
mq_wake_chk:
  call void @up_fp_wake_one()
  ret void
mq_nw_chk:
  %nw_m = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %is_nw0 = icmp eq i32 %nw_m, 0
  br i1 %is_nw0, label %mq_spawn0, label %mq_sp_chk
mq_sp_chk:
  %under_cap = icmp ult i32 %nw_m, 8
  br i1 %under_cap, label %mq_need_chk, label %done
mq_need_chk:
  %busy_m = load atomic i32, ptr @up_fp_busy monotonic, align 4
  %idle_m = sub i32 %nw_m, %busy_m
  %idle_m64 = sext i32 %idle_m to i64
  %mh_m = load atomic i64, ptr @up_fp_mq_head monotonic, align 8
  %rem_m = sub i64 %mt1, %mh_m
  %need_sp_m = icmp slt i64 %idle_m64, %rem_m
  br i1 %need_sp_m, label %mq_spawn0, label %done
mq_spawn0:
  call void @up_fp_spawn_one_worker()
  ret void
sh_own:
  %sid_w = and i32 %wid, 7
  br label %sh_push
sh_rr:
  %rr = load i32, ptr @up_fp_rr
  %rr1 = add i32 %rr, 1
  store i32 %rr1, ptr @up_fp_rr
  %sid_r = and i32 %rr, 7
  br label %sh_push
sh_push:
  %sid = phi i32 [ %sid_w, %sh_own ], [ %sid_r, %sh_rr ]
  %s64 = zext i32 %sid to i64
  %sh = getelementptr [8 x %UpFlowShard], ptr @up_fp_shards, i64 0, i64 %s64
  call void @up_fp_shard_lock(ptr %sh)
  %ring_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 2
  %cap_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 3
  %head_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 4
  %tail_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 5
  %len_p = getelementptr %UpFlowShard, ptr %sh, i32 0, i32 6
  %len = load i64, ptr %len_p
  %cap = load i64, ptr %cap_p
  %full = icmp uge i64 %len, %cap
  br i1 %full, label %grow, label %push
grow:
  %is0 = icmp eq i64 %cap, 0
  %dbl = shl i64 %cap, 1
  %ncap = select i1 %is0, i64 128, i64 %dbl
  %szp = getelementptr %UpFlowJob, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %nring = call ptr @calloc(i64 %ncap, i64 %sz)
  %oring = load ptr, ptr %ring_p
  %oh = load i64, ptr %head_p
  %omask = sub i64 %cap, 1
  br label %gloop
gloop:
  %gi = phi i64 [ 0, %grow ], [ %gi_n, %gbody ]
  %gdone = icmp uge i64 %gi, %len
  br i1 %gdone, label %gfin, label %gbody
gbody:
  %src_i0 = add i64 %oh, %gi
  %src_i = and i64 %src_i0, %omask
  %src_p = getelementptr %UpFlowJob, ptr %oring, i64 %src_i
  %dst_p = getelementptr %UpFlowJob, ptr %nring, i64 %gi
  %jv = load %UpFlowJob, ptr %src_p
  store %UpFlowJob %jv, ptr %dst_p
  %gi_n = add i64 %gi, 1
  br label %gloop
gfin:
  call void @free(ptr %oring)
  store ptr %nring, ptr %ring_p
  store i64 %ncap, ptr %cap_p
  store i64 0, ptr %head_p
  store i64 %len, ptr %tail_p
  br label %push
push:
  %ring2 = load ptr, ptr %ring_p
  %cap2 = load i64, ptr %cap_p
  %tail = load i64, ptr %tail_p
  %dp = getelementptr %UpFlowJob, ptr %ring2, i64 %tail
  %dfp = getelementptr %UpFlowJob, ptr %dp, i32 0, i32 0
  %dbp = getelementptr %UpFlowJob, ptr %dp, i32 0, i32 1
  store ptr %thunk, ptr %dfp
  store ptr %task_base, ptr %dbp
  %t1 = add i64 %tail, 1
  %m2 = sub i64 %cap2, 1
  %nt = and i64 %t1, %m2
  store i64 %nt, ptr %tail_p
  %nlen = add i64 %len, 1
  store atomic i64 %nlen, ptr %len_p release, align 8
  call void @up_fp_shard_unlock(ptr %sh)
  %was_emp = icmp eq i64 %len, 0
  %len_m = and i64 %len, 31
  %chk_m = icmp eq i64 %len_m, 0
  %do_chk = or i1 %was_emp, %chk_m
  br i1 %do_chk, label %chk_wake_or_spawn, label %done
chk_wake_or_spawn:
  fence seq_cst
  %sp0 = load atomic i32, ptr @up_fp_spinning monotonic, align 4
  %has_sp0 = icmp sgt i32 %sp0, 0
  br i1 %has_sp0, label %done, label %chk_w2
chk_w2:
  %wcnt = load atomic i32, ptr @up_fp_waiters monotonic, align 4
  %has_w = icmp sgt i32 %wcnt, 0
  br i1 %has_w, label %do_wake, label %chk_spawn_w
do_wake:
  call void @up_fp_wake_one()
  ret void
chk_spawn_w:
  %nw0 = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %can_sp0 = icmp ult i32 %nw0, 8
  br i1 %can_sp0, label %do_spawn_w, label %done
do_spawn_w:
  %lw = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %nw = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %can_sp = icmp ult i32 %nw, 8
  br i1 %can_sp, label %sp_go, label %sp_unlk
sp_go:
  %wtid = alloca i64, align 8
  %nw64 = zext i32 %nw to i64
  %warg = inttoptr i64 %nw64 to ptr
  %wcr = call i32 @up_pthread_spawn_worker(ptr %wtid, ptr @up_flow_worker_loop, ptr %warg)
  %wtv = load i64, ptr %wtid
  %wslot = getelementptr [32 x i64], ptr @up_fp_tids, i64 0, i64 %nw64
  store i64 %wtv, ptr %wslot
  %nw1 = add i32 %nw, 1
  store atomic i32 %nw1, ptr @up_fp_nworkers release, align 4
  br label %sp_unlk
sp_unlk:
  %uw = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %done
done:
  ret void
}

define internal void @up_flow_wait_pooled(ptr %task_base) {
entry:
  %done0 = call i1 @up_task_is_done(ptr %task_base)
  br i1 %done0, label %fin, label %wait_init
wait_init:
  %jbuf = alloca %UpFlowJob, align 8
  %wid = load i32, ptr @up_fp_worker_id
  %w_nonneg = icmp sge i32 %wid, 0
  %w_sh = and i32 %wid, 7
  %base_sh = select i1 %w_nonneg, i32 %w_sh, i32 0
  br label %loop
loop:
  %done = call i1 @up_task_is_done(ptr %task_base)
  br i1 %done, label %fin, label %try_help
try_help:
  %hd = load i32, ptr @up_fp_help_depth
  %can_h = icmp ult i32 %hd, 32
  br i1 %can_h, label %help_scan, label %overflow_chk
help_scan:
  %hk = phi i32 [ 0, %try_help ], [ %hk_n, %help_next ]
  %hdone = icmp uge i32 %hk, 8
  br i1 %hdone, label %help_try_mq, label %help_try
help_try:
  %hs0 = add i32 %base_sh, %hk
  %hsid = and i32 %hs0, 7
  %got = call i64 @up_fp_shard_pop_batch(i32 %hsid, ptr %jbuf, i64 1, i1 true)
  %hgot = icmp ugt i64 %got, 0
  br i1 %hgot, label %help_run, label %help_next
help_next:
  %hk_n = add i32 %hk, 1
  br label %help_scan
help_try_mq:
  %got_m = call i64 @up_fp_mq_steal_batch(ptr %jbuf, i64 1)
  %hgot_m = icmp ugt i64 %got_m, 0
  br i1 %hgot_m, label %help_run, label %spin_wait
help_run:
  %fnp = getelementptr %UpFlowJob, ptr %jbuf, i32 0, i32 0
  %bxp = getelementptr %UpFlowJob, ptr %jbuf, i32 0, i32 1
  %fn = load ptr, ptr %fnp
  %bx = load ptr, ptr %bxp
  %hd1 = add i32 %hd, 1
  store i32 %hd1, ptr @up_fp_help_depth
  %ign = call ptr %fn(ptr %bx)
  store i32 %hd, ptr @up_fp_help_depth
  br label %loop
overflow_chk:
  %ohas = call i1 @up_fp_any_pending()
  %owt = load atomic i32, ptr @up_fp_waiters monotonic, align 4
  %onw0 = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %onow = icmp eq i32 %owt, 0
  %ocan0 = icmp ult i32 %onw0, 32
  %osp0 = and i1 %ohas, %onow
  %osp1 = and i1 %osp0, %ocan0
  br i1 %osp1, label %overflow_lock, label %yield_only
overflow_lock:
  %lo1 = call i32 @pthread_mutex_lock(ptr @up_fp_mu)
  %onw = load atomic i32, ptr @up_fp_nworkers monotonic, align 4
  %ocan = icmp ult i32 %onw, 32
  br i1 %ocan, label %overflow_spawn, label %overflow_unlk
overflow_spawn:
  %otid = alloca i64, align 8
  %onw64 = zext i32 %onw to i64
  %oarg = inttoptr i64 %onw64 to ptr
  %ocr = call i32 @up_pthread_spawn_worker(ptr %otid, ptr @up_flow_worker_loop, ptr %oarg)
  %otv = load i64, ptr %otid
  %oslot = getelementptr [32 x i64], ptr @up_fp_tids, i64 0, i64 %onw64
  store i64 %otv, ptr %oslot
  %onw1 = add i32 %onw, 1
  store atomic i32 %onw1, ptr @up_fp_nworkers release, align 4
  br label %overflow_unlk
overflow_unlk:
  %uo1 = call i32 @pthread_mutex_unlock(ptr @up_fp_mu)
  br label %yield_only
spin_wait:
  %sw = phi i32 [ 0, %help_try_mq ], [ %sw_n, %spin_wait_step ]
  %sw_d = call i1 @up_task_is_done(ptr %task_base)
  br i1 %sw_d, label %fin, label %spin_wait_step
spin_wait_step:
  %sw_n = add i32 %sw, 1
  %sw_lim = icmp uge i32 %sw_n, 256
  br i1 %sw_lim, label %yield_only, label %spin_wait
yield_only:
  %yd = call i32 @sched_yield()
  br label %loop
fin:
  ret void
}

define internal void @up_task_join_group(ptr %task_base) {
entry:
  %joined_p = getelementptr %UpTaskBase, ptr %task_base, i32 0, i32 1
  %joined = load i8, ptr %joined_p
  %is_pool = icmp eq i8 %joined, 6
  br i1 %is_pool, label %do_pool, label %chk_th
do_pool:
  call void @up_flow_wait_pooled(ptr %task_base)
  store i8 2, ptr %joined_p
  br label %done
chk_th:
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
  br i1 %skip, label %mark_consumed, label %check_pool
check_pool:
  %is_pool = icmp eq i8 %joined, 6
  br i1 %is_pool, label %do_pool, label %check_aio
do_pool:
  call void @up_flow_wait_pooled(ptr %task_base)
  br label %mark_consumed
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
  %j_p = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 1
  %j = load i8, ptr %j_p
  %is_det = icmp eq i8 %j, 5
  br i1 %is_det, label %det_wait, label %chk_tj
det_wait:
  %dcp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 2
  %dst = load atomic i8, ptr %dcp acquire, align 1
  %dret = and i8 %dst, 4
  %is_dret = icmp ne i8 %dret, 0
  br i1 %is_dret, label %tfree_box, label %det_spin
det_spin:
  call i32 @sched_yield()
  br label %det_wait
chk_tj:
  %need_j0 = icmp eq i8 %j, 0
  %need_j3 = icmp eq i8 %j, 3
  %need_j4 = icmp eq i8 %j, 4
  %need_j6 = icmp eq i8 %j, 6
  %need_j34 = or i1 %need_j3, %need_j4
  %need_j06 = or i1 %need_j0, %need_j6
  %need_j = or i1 %need_j06, %need_j34
  br i1 %need_j, label %do_tj, label %tfree
do_tj:
  call void @up_task_join_base(ptr %tp, i32 0, i32 0)
  br label %tfree
tfree:
  %rkp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 5
  %csp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 6
  %rk = load i8, ptr %rkp
  %cs = load i8, ptr %csp
  %is_raw_str = icmp ne i8 %rk, 0
  %not_cons = icmp eq i8 %cs, 0
  %free_rstr = and i1 %is_raw_str, %not_cons
  br i1 %free_rstr, label %tfree_rstr, label %tfree_box
tfree_rstr:
  call void @up_flow_free_ret(ptr %tp)
  br label %tfree_box
tfree_box:
  %emp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 4
  %em = load ptr, ptr %emp
  %has_em = icmp ne ptr %em, null
  br i1 %has_em, label %tfree_em, label %tfree_b2
tfree_em:
  call void @free(ptr %em)
  br label %tfree_b2
tfree_b2:
  %isp = getelementptr %UpTaskBase, ptr %tp, i32 0, i32 7
  %is_sl = load i8, ptr %isp
  %use_sl = icmp ne i8 %is_sl, 0
  br i1 %use_sl, label %tfree_slab, label %tfree_heap
tfree_slab:
  %fb_hd = load ptr, ptr @up_g_fbox_free
  store ptr %fb_hd, ptr %tp
  store ptr %tp, ptr @up_g_fbox_free
  br label %tlatch
tfree_heap:
  call void @free(ptr %tp)
  br label %tlatch
tlatch:
  %ti_next = add i64 %ti, 1
  br label %tloop

slots_pre:
  ; Destroy any detached micro-regions owned by this lexical scope
  %scopes_mr0 = load ptr, ptr @up_g_scopes
  %sc_mr0 = getelementptr %UpScope, ptr %scopes_mr0, i64 %top64
  %mrlen_p = getelementptr %UpScope, ptr %sc_mr0, i32 0, i32 10
  %mrlen = load i64, ptr %mrlen_p
  br label %mrloop
mrloop:
  %mri = phi i64 [ %mrlen, %slots_pre ], [ %mri_dec, %mrbody ], [ %mri_dec, %mr_do ]
  %mrdone = icmp eq i64 %mri, 0
  br i1 %mrdone, label %slots_go, label %mrbody
mrbody:
  %mri_dec = sub i64 %mri, 1
  %scopes_mr = load ptr, ptr @up_g_scopes
  %sc_mr = getelementptr %UpScope, ptr %scopes_mr, i64 %top64
  %mrarr_p = getelementptr %UpScope, ptr %sc_mr, i32 0, i32 9
  %mrarr = load ptr, ptr %mrarr_p
  %mrid_p = getelementptr i32, ptr %mrarr, i64 %mri_dec
  %mrid = load i32, ptr %mrid_p
  %mr_d = call i32 @up_scope_depth(i32 %mrid)
  %mr_eq = icmp eq i32 %mr_d, %top
  br i1 %mr_eq, label %mr_do, label %mrloop
mr_do:
  call void @up_region_destroy(i32 %mrid)
  br label %mrloop
slots_go:
  %scopes_s0 = load ptr, ptr @up_g_scopes
  %sc_s0 = getelementptr %UpScope, ptr %scopes_s0, i64 %top64
  %slen_p = getelementptr %UpScope, ptr %sc_s0, i32 0, i32 1
  %slen = load i64, ptr %slen_p
  %s_emp = icmp eq i64 %slen, 0
  br i1 %s_emp, label %strs_pre, label %slots_hoist
slots_hoist:
  %h_sarr_p = getelementptr %UpScope, ptr %sc_s0, i32 0, i32 0
  %h_sarr = load ptr, ptr %h_sarr_p
  %h_cnt = load i32, ptr @up_g_slot_count
  %h_pages = load ptr, ptr @up_g_slot_pages
  %h_fh = load i32, ptr @up_g_free_head
  %h_s32 = load ptr, ptr @up_g_slab_free
  br label %sloop
sloop:
  %si = phi i64 [ %slen, %slots_hoist ], [ %si_dec, %slatch ]
  %l_sarr = phi ptr [ %h_sarr, %slots_hoist ], [ %l_sarr_n, %slatch ]
  %l_cnt = phi i32 [ %h_cnt, %slots_hoist ], [ %l_cnt_n, %slatch ]
  %l_pages = phi ptr [ %h_pages, %slots_hoist ], [ %l_pages_n, %slatch ]
  %l_fh = phi i32 [ %h_fh, %slots_hoist ], [ %l_fh_n, %slatch ]
  %l_s32 = phi ptr [ %h_s32, %slots_hoist ], [ %l_s32_n, %slatch ]
  %l_nfr = phi i64 [ 0, %slots_hoist ], [ %l_nfr_n, %slatch ]
  %sdone = icmp eq i64 %si, 0
  br i1 %sdone, label %slots_flush, label %sbody
sbody:
  %si_dec = sub i64 %si, 1
  %idx_p = getelementptr i32, ptr %l_sarr, i64 %si_dec
  %idx = load i32, ptr %idx_p
  %idx_m1 = sub i32 %idx, 1
  %ok = icmp ult i32 %idx_m1, %l_cnt
  br i1 %ok, label %scheck, label %slatch_noop
scheck:
  %pidx = lshr i32 %idx, 12
  %poff = and i32 %idx, 4095
  %pidx64 = zext i32 %pidx to i64
  %pp = getelementptr ptr, ptr %l_pages, i64 %pidx64
  %page = load ptr, ptr %pp
  %poff64 = zext i32 %poff to i64
  %s = getelementptr %UpSlot, ptr %page, i64 %poff64
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %ow = load i32, ptr %ow_p
  %st_ld = and i8 %st, 3
  %c1 = icmp eq i8 %st_ld, 1
  %c2 = icmp eq i32 %ow, %top
  %do_d = and i1 %c1, %c2
  br i1 %do_d, label %sdestroy, label %slatch_noop
sdestroy:
  %sd_kd_p = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %sd_kd = load i8, ptr %sd_kd_p
  %sd_chk = and i8 %sd_kd, 11
  %sd_is_inl = icmp eq i8 %sd_chk, 2
  %sd_is_s32 = icmp eq i8 %sd_chk, 1
  %sd_fast = or i1 %sd_is_inl, %sd_is_s32
  br i1 %sd_fast, label %sdestroy_fast, label %sdestroy_slow
sdestroy_fast:
  store i8 0, ptr %st_p
  %sd_gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sd_gold = load i32, ptr %sd_gn_p
  %sd_glow = and i32 %sd_gold, 2147483647
  %sd_ginc = add i32 %sd_glow, 1
  %sd_gmsk = and i32 %sd_ginc, 2147483647
  %sd_gis0 = icmp eq i32 %sd_gmsk, 0
  %sd_gnew = select i1 %sd_gis0, i32 1, i32 %sd_gmsk
  store i32 %sd_gnew, ptr %sd_gn_p
  br i1 %sd_is_inl, label %sdf_fin, label %sdf_32
sdf_32:
  %sd_py = load ptr, ptr %s
  store ptr %l_s32, ptr %sd_py
  br label %sdf_fin
sdf_fin:
  %f_s32 = phi ptr [ %l_s32, %sdestroy_fast ], [ %sd_py, %sdf_32 ]
  store i8 0, ptr %sd_kd_p
  %fh64 = zext i32 %l_fh to i64
  store i64 %fh64, ptr %s
  %f_nfr = add i64 %l_nfr, 1
  br label %slatch
sdestroy_slow:
  ; Flush hoisted state to TLS before calling up_destroy_slot (which may run user deinit / realloc)
  store i32 %l_fh, ptr @up_g_free_head
  store ptr %l_s32, ptr @up_g_slab_free
  %sl_lv0 = load i64, ptr @up_g_live
  %sl_lv1 = sub i64 %sl_lv0, %l_nfr
  store i64 %sl_lv1, ptr @up_g_live
  %sl_fr0 = load i64, ptr @up_g_freed
  %sl_fr1 = add i64 %sl_fr0, %l_nfr
  store i64 %sl_fr1, ptr @up_g_freed
  call void @up_destroy_slot(i32 %idx, i1 false, i32 0)
  %rl_scopes = load ptr, ptr @up_g_scopes
  %rl_sc = getelementptr %UpScope, ptr %rl_scopes, i64 %top64
  %rl_sarr_p = getelementptr %UpScope, ptr %rl_sc, i32 0, i32 0
  %rl_sarr = load ptr, ptr %rl_sarr_p
  %rl_cnt = load i32, ptr @up_g_slot_count
  %rl_pages = load ptr, ptr @up_g_slot_pages
  %rl_fh = load i32, ptr @up_g_free_head
  %rl_s32 = load ptr, ptr @up_g_slab_free
  br label %slatch
slatch_noop:
  br label %slatch
slatch:
  %l_sarr_n = phi ptr [ %l_sarr, %sdf_fin ], [ %rl_sarr, %sdestroy_slow ], [ %l_sarr, %slatch_noop ]
  %l_cnt_n = phi i32 [ %l_cnt, %sdf_fin ], [ %rl_cnt, %sdestroy_slow ], [ %l_cnt, %slatch_noop ]
  %l_pages_n = phi ptr [ %l_pages, %sdf_fin ], [ %rl_pages, %sdestroy_slow ], [ %l_pages, %slatch_noop ]
  %l_fh_n = phi i32 [ %idx, %sdf_fin ], [ %rl_fh, %sdestroy_slow ], [ %l_fh, %slatch_noop ]
  %l_s32_n = phi ptr [ %f_s32, %sdf_fin ], [ %rl_s32, %sdestroy_slow ], [ %l_s32, %slatch_noop ]
  %l_nfr_n = phi i64 [ %f_nfr, %sdf_fin ], [ 0, %sdestroy_slow ], [ %l_nfr, %slatch_noop ]
  br label %sloop
slots_flush:
  store i32 %l_fh, ptr @up_g_free_head
  store ptr %l_s32, ptr @up_g_slab_free
  %fl_lv0 = load i64, ptr @up_g_live
  %fl_lv1 = sub i64 %fl_lv0, %l_nfr
  store i64 %fl_lv1, ptr @up_g_live
  %fl_fr0 = load i64, ptr @up_g_freed
  %fl_fr1 = add i64 %fl_fr0, %l_nfr
  store i64 %fl_fr1, ptr @up_g_freed
  br label %strs_pre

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
  %p1c = getelementptr %UpScope, ptr %sc_p, i32 0, i32 2
  %p2 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 4
  %p2c = getelementptr %UpScope, ptr %sc_p, i32 0, i32 5
  %p3 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 7
  %p3c = getelementptr %UpScope, ptr %sc_p, i32 0, i32 8
  %p4 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 10
  %p4c = getelementptr %UpScope, ptr %sc_p, i32 0, i32 11
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  store i64 0, ptr %p4
  %sc_cap_e = load i64, ptr %p1c
  %sc_big = icmp ugt i64 %sc_cap_e, 131072
  br i1 %sc_big, label %pop_free_slots, label %pop_chk_strs
pop_free_slots:
  %p0 = getelementptr %UpScope, ptr %sc_p, i32 0, i32 0
  %sa_e = load ptr, ptr %p0
  call void @free(ptr %sa_e)
  store ptr null, ptr %p0
  store i64 0, ptr %p1c
  br label %pop_chk_strs
pop_chk_strs:
  %sc_scap_e = load i64, ptr %p2c
  %sc_sbig = icmp ugt i64 %sc_scap_e, 4096
  br i1 %sc_sbig, label %pop_free_strs, label %pop_chk_tasks
pop_free_strs:
  %p0s = getelementptr %UpScope, ptr %sc_p, i32 0, i32 3
  %st_e = load ptr, ptr %p0s
  call void @free(ptr %st_e)
  store ptr null, ptr %p0s
  store i64 0, ptr %p2c
  br label %pop_chk_tasks
pop_chk_tasks:
  %sc_tcap_e = load i64, ptr %p3c
  %sc_tbig = icmp ugt i64 %sc_tcap_e, 1024
  br i1 %sc_tbig, label %pop_free_tasks, label %pop_chk_regs
pop_free_tasks:
  %p0t = getelementptr %UpScope, ptr %sc_p, i32 0, i32 6
  %ta_e = load ptr, ptr %p0t
  call void @free(ptr %ta_e)
  store ptr null, ptr %p0t
  store i64 0, ptr %p3c
  br label %pop_chk_regs
pop_chk_regs:
  %sc_rcap_e = load i64, ptr %p4c
  %sc_rbig = icmp ugt i64 %sc_rcap_e, 1024
  br i1 %sc_rbig, label %pop_free_regs, label %pop_dec
pop_free_regs:
  %p0r = getelementptr %UpScope, ptr %sc_p, i32 0, i32 9
  %ra_e = load ptr, ptr %p0r
  call void @free(ptr %ra_e)
  store ptr null, ptr %p0r
  store i64 0, ptr %p4c
  br label %pop_dec
pop_dec:
  %new_top = sub i32 %top, 1
  store i32 %new_top, ptr @up_g_scope_top
  br label %outer_cond
done:
  %sm_lv = load i64, ptr @up_g_strmap_live
  %sm_z = icmp eq i64 %sm_lv, 0
  br i1 %sm_z, label %chk_shrink_sm, label %ret_exit
chk_shrink_sm:
  %sm_cap = load i64, ptr @up_g_strmap_cap
  %sm_big = icmp ugt i64 %sm_cap, 16384
  br i1 %sm_big, label %do_shrink_sm, label %ret_exit
do_shrink_sm:
  call void @up_strmap_rehash(i64 8192)
  br label %ret_exit
ret_exit:
  ret void
}

; === Allocation (inline16 inside 32B %UpSlot + slab32 + heap fallback, 2-level slot pages) ===
define internal i64 @up_alloc_slow(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col) {
entry:
  %sc_is0 = icmp eq i32 %scope_in, 0
  %cur_sc = load i32, ptr @up_g_scope_top
  %scope_id = select i1 %sc_is0, i32 %cur_sc, i32 %scope_in
  %fh = load i32, ptr @up_g_free_head
  %has_free = icmp ne i32 %fh, 0
  br i1 %has_free, label %pop_free, label %alloc_new
pop_free:
  %fs = call ptr @up_slot_ptr(i32 %fh)
  %fnxt64 = load i64, ptr %fs
  %fnxt = trunc i64 %fnxt64 to i32
  store i32 %fnxt, ptr @up_g_free_head
  br label %init_slot
alloc_new:
  %cnt = load i32, ptr @up_g_slot_count
  %nidx = add i32 %cnt, 1
  %pidx = lshr i32 %nidx, 12
  %pcnt = load i32, ptr @up_g_slot_page_cnt
  %need_page = icmp uge i32 %pidx, %pcnt
  br i1 %need_page, label %pg_chk_dir, label %sready
pg_chk_dir:
  %pcap = load i32, ptr @up_g_slot_page_cap
  %need_dir = icmp uge i32 %pidx, %pcap
  br i1 %need_dir, label %pg_grow_dir, label %pg_alloc
pg_grow_dir:
  %pis0 = icmp eq i32 %pcap, 0
  %pdbl = shl i32 %pcap, 1
  %npcap = select i1 %pis0, i32 16, i32 %pdbl
  %npcap64 = zext i32 %npcap to i64
  %dbytes = shl i64 %npcap64, 3
  %old_dir = load ptr, ptr @up_g_slot_pages
  %ndir = call ptr @realloc(ptr %old_dir, i64 %dbytes)
  %dok = icmp ne ptr %ndir, null
  br i1 %dok, label %pg_dir_ok, label %soom
soom:
  call void @up_oom()
  unreachable
pg_dir_ok:
  store ptr %ndir, ptr @up_g_slot_pages
  store i32 %npcap, ptr @up_g_slot_page_cap
  br label %pg_alloc
pg_alloc:
  ; Demand-paged 4096 * 32B = 128 KiB zero-initialized page (physical pages faulted only as used)
  %npage = call ptr @calloc(i64 4096, i64 32)
  %pok0 = icmp ne ptr %npage, null
  br i1 %pok0, label %pg_store, label %soom
pg_store:
  %dir = load ptr, ptr @up_g_slot_pages
  %pcnt64 = zext i32 %pcnt to i64
  %dp = getelementptr ptr, ptr %dir, i64 %pcnt64
  store ptr %npage, ptr %dp
  %pcnt1 = add i32 %pcnt, 1
  store i32 %pcnt1, ptr @up_g_slot_page_cnt
  br label %sready
sready:
  store i32 %nidx, ptr @up_g_slot_count
  %ns_ptr = call ptr @up_slot_ptr(i32 %nidx)
  br label %init_slot
init_slot:
  %idx = phi i32 [ %fh, %pop_free ], [ %nidx, %sready ]
  %s = phi ptr [ %fs, %pop_free ], [ %ns_ptr, %sready ]
  %idx64 = zext i32 %idx to i64
  %is_tiny = icmp ule i64 %payload_size, 16
  br i1 %is_tiny, label %inline16_zero, label %check_small32
inline16_zero:
  %in0 = getelementptr %UpSlot, ptr %s, i32 0, i32 0
  %in1 = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  store i64 0, ptr %in0
  store i64 0, ptr %in1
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
  %csz32 = load i64, ptr @up_g_slab32_sz
  %chunk = call ptr @malloc(i64 %csz32)
  %cok = icmp ne ptr %chunk, null
  br i1 %cok, label %slab_refill_ok, label %poom
slab_refill_ok:
  %prev_ch32 = load ptr, ptr @up_g_slab_chunks
  store ptr %prev_ch32, ptr %chunk
  store ptr %chunk, ptr @up_g_slab_chunks
  %c32_obj = getelementptr i8, ptr %chunk, i64 32
  %cend = getelementptr i8, ptr %chunk, i64 %csz32
  %cnxt = getelementptr i8, ptr %chunk, i64 64
  store ptr %cnxt, ptr @up_g_slab_cur
  store ptr %cend, ptr @up_g_slab_end
  %c32_lt = icmp ult i64 %csz32, 65536
  %c32_dbl = shl i64 %csz32, 1
  %c32_nsz = select i1 %c32_lt, i64 %c32_dbl, i64 65536
  store i64 %c32_nsz, ptr @up_g_slab32_sz
  br label %slab_zero
slab_bump:
  %snxt = getelementptr i8, ptr %scur, i64 32
  store ptr %snxt, ptr @up_g_slab_cur
  br label %slab_zero
slab_zero:
  %spay = phi ptr [ %sf_hd, %slab_pop ], [ %c32_obj, %slab_refill_ok ], [ %scur, %slab_bump ]
  %sz0p = getelementptr i64, ptr %spay, i64 0
  %sz1p = getelementptr i64, ptr %spay, i64 1
  %sz2p = getelementptr i64, ptr %spay, i64 2
  %sz3p = getelementptr i64, ptr %spay, i64 3
  store i64 0, ptr %sz0p
  store i64 0, ptr %sz1p
  store i64 0, ptr %sz2p
  store i64 0, ptr %sz3p
  store ptr %spay, ptr %s
  br label %fill
heap_alloc:
  %hpay = call ptr @calloc(i64 1, i64 %payload_size)
  %pok = icmp ne ptr %hpay, null
  br i1 %pok, label %heap_store, label %poom
heap_store:
  store ptr %hpay, ptr %s
  br label %fill
poom:
  call void @up_oom()
  unreachable
fill:
  %slab_flag = phi i8 [ 2, %inline16_zero ], [ 1, %slab_zero ], [ 0, %heap_store ]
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
  store ptr %deinit, ptr %desc_d_p
  store ptr %visit, ptr %desc_v_p
  fence release
  store ptr %type_name, ptr %desc_n_p
  br label %write_slot
write_slot:
  %p2 = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %p3 = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %p4 = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %p5 = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %p6 = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %p7 = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %gen0 = load i32, ptr %p2
  %gen_low = and i32 %gen0, 2147483647
  %g_z = icmp eq i32 %gen_low, 0
  %gen_base = select i1 %g_z, i32 1, i32 %gen_low
  %gen = or i32 %gen_base, -2147483648
  store i32 %gen, ptr %p2
  store i32 %scope_id, ptr %p3
  store i32 0, ptr %p4
  %tid16 = trunc i32 %type_id to i16
  store i16 %tid16, ptr %p5
  store i8 5, ptr %p6
  %vb8 = select i1 %has_vis_b, i8 4, i8 0
  %has_dn_b = icmp ne ptr %deinit, null
  %db8 = select i1 %has_dn_b, i8 8, i8 0
  %kd0 = or i8 %slab_flag, %vb8
  %kd1 = or i8 %kd0, %db8
  store i8 %kd1, ptr %p7
  ; Inline fast-path scope slot push when scope_id > 0 and len < cap
  %is_lex_sc = icmp sgt i32 %scope_id, 0
  br i1 %is_lex_sc, label %sc_fast_chk, label %sc_slow
sc_fast_chk:
  %sc_arr0 = load ptr, ptr @up_g_scopes
  %sc_i64 = zext i32 %scope_id to i64
  %sc_e = getelementptr %UpScope, ptr %sc_arr0, i64 %sc_i64
  %sc_lp = getelementptr %UpScope, ptr %sc_e, i32 0, i32 1
  %sc_cp = getelementptr %UpScope, ptr %sc_e, i32 0, i32 2
  %sc_len = load i64, ptr %sc_lp
  %sc_cap = load i64, ptr %sc_cp
  %sc_has = icmp ult i64 %sc_len, %sc_cap
  br i1 %sc_has, label %sc_fast_put, label %sc_slow
sc_fast_put:
  %sc_ap = getelementptr %UpScope, ptr %sc_e, i32 0, i32 0
  %sc_a = load ptr, ptr %sc_ap
  %sc_ep = getelementptr i32, ptr %sc_a, i64 %sc_len
  store i32 %idx, ptr %sc_ep
  %sc_nl = add i64 %sc_len, 1
  store i64 %sc_nl, ptr %sc_lp
  br label %sc_done
sc_slow:
  call void @up_scope_add_slot(i32 %scope_id, i32 %idx)
  br label %sc_done
sc_done:
  %lv = load i64, ptr @up_g_live
  %lv2 = add i64 %lv, 1
  store i64 %lv2, ptr @up_g_live
  %gen64 = zext i32 %gen to i64
  %hi = shl i64 %gen64, 32
  %handle = or i64 %hi, %idx64
  ret i64 %handle
}

define internal %UpAllocRes @up_alloc_pay(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col) inlinehint {
entry:
  %sc_is0 = icmp eq i32 %scope_in, 0
  %cur_sc = load i32, ptr @up_g_scope_top
  %scope_id = select i1 %sc_is0, i32 %cur_sc, i32 %scope_in
  %sz_ok = icmp ule i64 %payload_size, 32
  %sc_pos = icmp sgt i32 %scope_id, 0
  %fh = load i32, ptr @up_g_free_head
  %has_fl = icmp ne i32 %fh, 0
  %fast0 = and i1 %sz_ok, %sc_pos
  %fast1 = and i1 %fast0, %has_fl
  br i1 %fast1, label %fast_slab, label %slow
fast_slab:
  %is16 = icmp ule i64 %payload_size, 16
  br i1 %is16, label %fast_desc, label %fs32
fs32:
  %sf32 = load ptr, ptr @up_g_slab_free
  %sf32_ok = icmp ne ptr %sf32, null
  br i1 %sf32_ok, label %fast_desc, label %slow
fast_desc:
  %fpay32 = phi ptr [ null, %fast_slab ], [ %sf32, %fs32 ]
  %fslab = phi i8 [ 2, %fast_slab ], [ 1, %fs32 ]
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
  %desc_ok = icmp ne ptr %desc_n, null
  br i1 %desc_ok, label %fast_sc, label %slow
fast_sc:
  %sc_arr = load ptr, ptr @up_g_scopes
  %sc_i64 = zext i32 %scope_id to i64
  %sc_e = getelementptr %UpScope, ptr %sc_arr, i64 %sc_i64
  %sc_lp = getelementptr %UpScope, ptr %sc_e, i32 0, i32 1
  %sc_cp = getelementptr %UpScope, ptr %sc_e, i32 0, i32 2
  %sc_len = load i64, ptr %sc_lp
  %sc_cap = load i64, ptr %sc_cp
  %sc_ok = icmp ult i64 %sc_len, %sc_cap
  br i1 %sc_ok, label %fast_commit, label %slow
fast_commit:
  %s = call ptr @up_slot_ptr(i32 %fh)
  %fnxt64 = load i64, ptr %s
  %fnxt = trunc i64 %fnxt64 to i32
  store i32 %fnxt, ptr @up_g_free_head
  br i1 %is16, label %fc16, label %fc32
fc16:
  %in0 = getelementptr %UpSlot, ptr %s, i32 0, i32 0
  %in1 = getelementptr %UpSlot, ptr %s, i32 0, i32 1
  store i64 0, ptr %in0
  store i64 0, ptr %in1
  br label %fc_slot
fc32:
  %nxt32 = load ptr, ptr %fpay32
  store ptr %nxt32, ptr @up_g_slab_free
  %z32_0 = getelementptr i64, ptr %fpay32, i64 0
  %z32_1 = getelementptr i64, ptr %fpay32, i64 1
  %z32_2 = getelementptr i64, ptr %fpay32, i64 2
  %z32_3 = getelementptr i64, ptr %fpay32, i64 3
  store i64 0, ptr %z32_0
  store i64 0, ptr %z32_1
  store i64 0, ptr %z32_2
  store i64 0, ptr %z32_3
  store ptr %fpay32, ptr %s
  br label %fc_slot
fc_slot:
  %ret_pay = phi ptr [ %s, %fc16 ], [ %fpay32, %fc32 ]
  %idx64 = zext i32 %fh to i64
  %p2 = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %p3 = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %p4 = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %p5 = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %p6 = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %p7 = getelementptr %UpSlot, ptr %s, i32 0, i32 7
  %gen0 = load i32, ptr %p2
  %gen_low = and i32 %gen0, 2147483647
  %g_z = icmp eq i32 %gen_low, 0
  %gen_base = select i1 %g_z, i32 1, i32 %gen_low
  %gen = or i32 %gen_base, -2147483648
  store i32 %gen, ptr %p2
  store i32 %scope_id, ptr %p3
  store i32 0, ptr %p4
  %tid16 = trunc i32 %type_id to i16
  store i16 %tid16, ptr %p5
  store i8 5, ptr %p6
  %vb8 = select i1 %has_vis_b, i8 4, i8 0
  %has_dn_b = icmp ne ptr %deinit, null
  %db8 = select i1 %has_dn_b, i8 8, i8 0
  %kd0 = or i8 %fslab, %vb8
  %kd1 = or i8 %kd0, %db8
  store i8 %kd1, ptr %p7
  %sc_ap = getelementptr %UpScope, ptr %sc_e, i32 0, i32 0
  %sc_a = load ptr, ptr %sc_ap
  %sc_ep = getelementptr i32, ptr %sc_a, i64 %sc_len
  store i32 %fh, ptr %sc_ep
  %sc_nlen = add i64 %sc_len, 1
  store i64 %sc_nlen, ptr %sc_lp
  %lv = load i64, ptr @up_g_live
  %lv1 = add i64 %lv, 1
  store i64 %lv1, ptr @up_g_live
  %g64 = zext i32 %gen to i64
  %gsh = shl i64 %g64, 32
  %h = or i64 %gsh, %idx64
  %r0 = insertvalue %UpAllocRes undef, i64 %h, 0
  %r1 = insertvalue %UpAllocRes %r0, ptr %ret_pay, 1
  ret %UpAllocRes %r1
slow:
  %hs = call i64 @up_alloc_slow(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col)
  %sidx = trunc i64 %hs to i32
  %ss = call ptr @up_slot_ptr(i32 %sidx)
  %spay = call ptr @up_slot_payload(ptr %ss)
  %sr0 = insertvalue %UpAllocRes undef, i64 %hs, 0
  %sr1 = insertvalue %UpAllocRes %sr0, ptr %spay, 1
  ret %UpAllocRes %sr1
}

define internal i64 @up_alloc(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col) alwaysinline {
entry:
  %res = call %UpAllocRes @up_alloc_pay(i32 %scope_in, i32 %type_id, ptr %type_name, i64 %payload_size, ptr %deinit, ptr %visit, i32 %line, i32 %col)
  %h = extractvalue %UpAllocRes %res, 0
  ret i64 %h
}

; === Runtime inheritance type table & subtype check ===
define internal void @up_register_type_parents(ptr %tbl, i32 %cnt) nounwind {
entry:
  store ptr %tbl, ptr @up_g_type_parents
  store i32 %cnt, ptr @up_g_type_count
  ret void
}

define internal i1 @up_is_subtype(i32 %actual, i32 %expected) cold nounwind memory(read) {
entry:
  %z0 = icmp eq i32 %actual, 0
  br i1 %z0, label %ret_f, label %chk_eq0
chk_eq0:
  %eq0 = icmp eq i32 %actual, %expected
  br i1 %eq0, label %ret_t, label %chk_tbl
chk_tbl:
  %tbl = load ptr, ptr @up_g_type_parents
  %cnt = load i32, ptr @up_g_type_count
  %has = icmp ne ptr %tbl, null
  br i1 %has, label %loop, label %ret_f
loop:
  %cur = phi i32 [ %actual, %chk_tbl ], [ %par, %step ]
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

define internal i1 @up_is_handle_type(i64 %h, i32 %expected) inlinehint nounwind {
entry:
  %z = icmp eq i64 %h, 0
  br i1 %z, label %ret_f, label %chk
chk:
  %tid = call i32 @up_handle_type_id(i64 %h)
  %ok = call i1 @up_is_subtype(i32 %tid, i32 %expected)
  ret i1 %ok
ret_f:
  ret i1 false
}

define internal i64 @up_safe_cast_handle(i64 %h, i32 %expected) inlinehint nounwind {
entry:
  %ok = call i1 @up_is_handle_type(i64 %h, i32 %expected)
  %res = select i1 %ok, i64 %h, i64 0
  ret i64 %res
}

define internal i64 @up_check_cast_handle(i64 %h, i32 %expected, ptr %msg, i32 %line, i32 %col) inlinehint {
entry:
  %ok = call i1 @up_is_handle_type(i64 %h, i32 %expected)
  br i1 %ok, label %pass, label %fail
pass:
  ret i64 %h
fail:
  call void @up_throw_code_msg(i64 -1, ptr %msg, i32 %line, i32 %col)
  unreachable
}

define internal i32 @up_handle_type_id(i64 %h) inlinehint nounwind {
entry:
  %is0 = icmp eq i64 %h, 0
  br i1 %is0, label %ret0, label %chk_bounds
chk_bounds:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob = icmp uge i32 %idx_m1, %cnt
  br i1 %oob, label %ret0, label %chk_gen
chk_gen:
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sg = load i32, ptr %gn_p, !tbaa !14
  %alive = icmp eq i32 %sg, %gen
  br i1 %alive, label %ok, label %ret0
ok:
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %tid16 = load i16, ptr %tid_p
  %tid = zext i16 %tid16 to i32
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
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
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %tid16 = load i16, ptr %tid_p, !tbaa !14
  %exp16 = trunc i32 %expected_type_id to i16
  %tok = icmp eq i16 %tid16, %exp16
  br i1 %tok, label %ret_pay, label %chk_builtin
chk_builtin:
  %is_bi = icmp uge i32 %expected_type_id, 2147483600
  br i1 %is_bi, label %err_type, label %check_sub
check_sub:
  %tid32 = zext i16 %tid16 to i32
  %is_sub = call i1 @up_is_subtype(i32 %tid32, i32 %expected_type_id)
  br i1 %is_sub, label %ret_pay, label %err_type
err_type:
  call void @up_fail(ptr @.rt_err_type, i32 %line, i32 %col)
  unreachable
ret_pay:
  %pay = call ptr @up_slot_payload(ptr %s)
  ret ptr %pay
}

define internal ptr @up_deref_exact(i64 %h, i32 %expected_type_id, i32 %line, i32 %col) alwaysinline {
entry:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob0 = icmp uge i32 %idx_m1, %cnt
  %oob = call i1 @llvm.expect.i1(i1 %oob0, i1 false)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sg = load i32, ptr %gn_p, !tbaa !14
  %ok0 = icmp eq i32 %sg, %gen
  %ok = call i1 @llvm.expect.i1(i1 %ok0, i1 true)
  br i1 %ok, label %do_type, label %err_uaf
err_uaf:
  call void @up_fail(ptr @.rt_err_uaf, i32 %line, i32 %col)
  unreachable
do_type:
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %tid16 = load i16, ptr %tid_p, !tbaa !14
  %exp16 = trunc i32 %expected_type_id to i16
  %tok0 = icmp eq i16 %tid16, %exp16
  %tok = call i1 @llvm.expect.i1(i1 %tok0, i1 true)
  br i1 %tok, label %ret_pay, label %err_type
err_type:
  call void @up_fail(ptr @.rt_err_type, i32 %line, i32 %col)
  unreachable
ret_pay:
  %pay = call ptr @up_slot_payload(ptr %s)
  ret ptr %pay
}

define internal ptr @up_deref_inline(i64 %h, i32 %expected_type_id, i32 %line, i32 %col) alwaysinline {
entry:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob0 = icmp uge i32 %idx_m1, %cnt
  %oob = call i1 @llvm.expect.i1(i1 %oob0, i1 false)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sg = load i32, ptr %gn_p, !tbaa !14
  %ok0 = icmp eq i32 %sg, %gen
  %ok = call i1 @llvm.expect.i1(i1 %ok0, i1 true)
  br i1 %ok, label %do_type, label %err_uaf
err_uaf:
  call void @up_fail(ptr @.rt_err_uaf, i32 %line, i32 %col)
  unreachable
do_type:
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %tid16 = load i16, ptr %tid_p, !tbaa !14
  %exp16 = trunc i32 %expected_type_id to i16
  %tok0 = icmp eq i16 %tid16, %exp16
  %tok = call i1 @llvm.expect.i1(i1 %tok0, i1 true)
  br i1 %tok, label %ret_pay, label %err_type
err_type:
  call void @up_fail(ptr @.rt_err_type, i32 %line, i32 %col)
  unreachable
ret_pay:
  ret ptr %s
}

define internal ptr @up_deref_heap(i64 %h, i32 %expected_type_id, i32 %line, i32 %col) alwaysinline {
entry:
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob0 = icmp uge i32 %idx_m1, %cnt
  %oob = call i1 @llvm.expect.i1(i1 %oob0, i1 false)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sg = load i32, ptr %gn_p, !tbaa !14
  %ok0 = icmp eq i32 %sg, %gen
  %ok = call i1 @llvm.expect.i1(i1 %ok0, i1 true)
  br i1 %ok, label %do_type, label %err_uaf
err_uaf:
  call void @up_fail(ptr @.rt_err_uaf, i32 %line, i32 %col)
  unreachable
do_type:
  %tid_p = getelementptr %UpSlot, ptr %s, i32 0, i32 5
  %tid16 = load i16, ptr %tid_p, !tbaa !14
  %exp16 = trunc i32 %expected_type_id to i16
  %tok0 = icmp eq i16 %tid16, %exp16
  %tok = call i1 @llvm.expect.i1(i1 %tok0, i1 true)
  br i1 %tok, label %ret_pay, label %err_type
err_type:
  call void @up_fail(ptr @.rt_err_type, i32 %line, i32 %col)
  unreachable
ret_pay:
  %pay = load ptr, ptr %s, !tbaa !14
  ret ptr %pay
}

define internal void @up_region_escape(i64 %h, i32 %ow) noinline cold {
entry:
  %rdepth = call i32 @up_scope_depth(i32 %ow)
  %valid = icmp sgt i32 %rdepth, 0
  br i1 %valid, label %do_esc, label %done
do_esc:
  call void @up_promote_slow(i64 %h, i32 %rdepth)
  br label %done
done:
  ret void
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p, !tbaa !18
  %sg = load i32, ptr %gn_p, !tbaa !14
  %al = and i8 %st, 1
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %alive = and i1 %ok1, %ok2
  br i1 %alive, label %chk_uq, label %done
chk_uq:
  %uq = and i8 %st, 4
  %has_uq = icmp ne i8 %uq, 0
  br i1 %has_uq, label %do_store, label %chk_reg
do_store:
  %st2 = and i8 %st, 251
  store i8 %st2, ptr %st_p, !tbaa !18
  br label %chk_reg
chk_reg:
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %ow = load i32, ptr %ow_p, !tbaa !14
  %is_reg = icmp slt i32 %ow, 0
  br i1 %is_reg, label %do_esc, label %done
do_esc:
  call void @up_region_escape(i64 %h, i32 %ow)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %alive = and i1 %c1, %c2
  br i1 %alive, label %chk_depth, label %done
chk_depth:
  %ow_d = call i32 @up_scope_depth(i32 %ow)
  %c3 = icmp ult i32 %ow_d, %fn_scope
  br i1 %c3, label %flip, label %done
flip:
  %st2 = and i8 %st, 251
  store i8 %st2, ptr %st_p
  %is_reg = icmp slt i32 %ow, 0
  br i1 %is_reg, label %do_esc, label %done
do_esc:
  call void @up_region_escape(i64 %h, i32 %ow)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %ok = and i1 %c1, %c2
  br i1 %ok, label %ret_ow, label %ret_cur
ret_ow:
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %ow = load i32, ptr %ow_p
  ret i32 %ow
ret_cur:
  %cur = load i32, ptr @up_g_scope_top
  ret i32 %cur
}

; === O(1) dynamic string sharing & promotion (lexical scopes & detached micro-regions) ===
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
  %marked = or i32 %raw, -2147483648
  store i32 %marked, ptr %sip
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %osc = load i32, ptr %scp
  %in_reg = icmp slt i32 %osc, 0
  br i1 %in_reg, label %esc, label %done
esc:
  %od = call i32 @up_scope_depth(i32 %osc)
  call void @up_str_promote(ptr %p, i32 %od)
  br label %done
done:
  ret void
}

define internal void @up_str_promote_impl(ptr %p, i32 %target_scope, i1 %allow_reg) inlinehint {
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
  %same = icmp eq i32 %old_sc, %target_scope
  br i1 %same, label %done, label %chk_depth
chk_depth:
  %old_raw = load i32, ptr %sip
  %is_sh = icmp slt i32 %old_raw, 0
  %old_idx32 = and i32 %old_raw, 2147483647
  %old_d = call i32 @up_scope_depth(i32 %old_sc)
  %tgt_d = call i32 @up_scope_depth(i32 %target_scope)
  %old_is_reg = icmp slt i32 %old_sc, 0
  br i1 %old_is_reg, label %esc_from_reg, label %chk_lex
esc_from_reg:
  ; When allow_reg=true (owning object moved via up_promote_rec), preserve uniqueness
  ; and transfer into target_scope if moving from a deeper region into an outer region.
  ; When allow_reg=false (direct string escape), mark shared and move to lexical min(old_d, tgt_d).
  %er_tgt_reg = icmp slt i32 %target_scope, 0
  %er_deeper = icmp ugt i32 %old_d, %tgt_d
  %er_r0 = and i1 %er_tgt_reg, %allow_reg
  %er_to_reg = and i1 %er_r0, %er_deeper
  %lt_d = icmp ult i32 %old_d, %tgt_d
  %esc_lex = select i1 %lt_d, i32 %old_d, i32 %tgt_d
  br i1 %allow_reg, label %er_remove_allow, label %er_mark_sh
er_remove_allow:
  %esc_allow = select i1 %er_to_reg, i32 %target_scope, i32 %esc_lex
  br label %er_remove
er_mark_sh:
  %esc_marked = or i32 %old_raw, -2147483648
  store i32 %esc_marked, ptr %sip
  br label %er_remove
er_remove:
  %esc_sc = phi i32 [ %esc_allow, %er_remove_allow ], [ %esc_lex, %er_mark_sh ]
  %r_old_idx = zext i32 %old_idx32 to i64
  %ridx = and i32 %old_sc, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %rr_arr_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 5
  %rr_len_p = getelementptr %UpRegion, ptr %rp, i32 0, i32 6
  %rr_len = load i64, ptr %rr_len_p
  %rr_arr = load ptr, ptr %rr_arr_p
  %rr_last = sub i64 %rr_len, 1
  store i64 %rr_last, ptr %rr_len_p
  %rr_swap = icmp ult i64 %r_old_idx, %rr_last
  br i1 %rr_swap, label %reg_do_swap, label %reg_add_dst
reg_do_swap:
  %rlast_p = getelementptr ptr, ptr %rr_arr, i64 %rr_last
  %rlast_v = load ptr, ptr %rlast_p
  %rep = getelementptr ptr, ptr %rr_arr, i64 %r_old_idx
  store ptr %rlast_v, ptr %rep
  call void @up_strmap_put(ptr %rlast_v, i32 %old_sc, i32 %old_idx32)
  br label %reg_add_dst
reg_add_dst:
  call void @up_scope_add_str(i32 %esc_sc, ptr %p)
  br label %done
chk_lex:
  %tgt_is_reg = icmp slt i32 %target_scope, 0
  %not_sh = xor i1 %is_sh, true
  %can_reg0 = and i1 %tgt_is_reg, %allow_reg
  %use_reg = and i1 %can_reg0, %not_sh
  %deeper = icmp ugt i32 %old_d, %tgt_d
  %ge_d = icmp uge i32 %old_d, %tgt_d
  %reg_move = and i1 %use_reg, %ge_d
  %should_move = or i1 %deeper, %reg_move
  br i1 %should_move, label %move, label %done
move:
  %dest_sc = select i1 %use_reg, i32 %target_scope, i32 %tgt_d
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
  call void @up_strmap_put(ptr %last_v, i32 %old_sc, i32 %old_idx32)
  br label %add_target
add_target:
  call void @up_scope_add_str(i32 %dest_sc, ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_str_promote(ptr %p, i32 %target_scope) inlinehint {
entry:
  call void @up_str_promote_impl(ptr %p, i32 %target_scope, i1 false)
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
  %nold_reg = icmp slt i32 %nsc, 0
  %ntgt_lex = icmp sgt i32 %target_scope, 0
  %nesc_reg = and i1 %nold_reg, %ntgt_lex
  ; If source is shared or escaping a micro-region, clone an independent unique copy owned by target_scope
  %nc0 = or i1 %rhs_shared, %nis_sh
  %need_clone = or i1 %nc0, %nesc_reg
  br i1 %need_clone, label %do_clone, label %chk_keep_outer
chk_keep_outer:
  ; Unique string already living in an outer lexical scope (nsc < target_scope) stays without clone/promote
  %nsc_lex = icmp sgt i32 %nsc, 0
  %both_lex = and i1 %nsc_lex, %ntgt_lex
  %nsc_outer = icmp ult i32 %nsc, %target_scope
  %keep_outer = and i1 %both_lex, %nsc_outer
  br i1 %keep_outer, label %chk_old, label %prom_new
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
  call void @up_scope_add_str_len(i32 %target_scope, ptr %cdst, i64 %clen)
  br label %chk_old
prom_new:
  call void @up_str_promote_impl(ptr %new_p, i32 %target_scope, i1 true)
  br label %chk_old
chk_old:
  %res_p = phi ptr [ %new_p, %chk_new ], [ %new_p, %find_new ], [ %new_p, %chk_keep_outer ], [ %cdst, %clone_ok ], [ %new_p, %prom_new ]
  call void @up_str_free_owned(ptr %old_p, i32 %target_scope)
  ret ptr %res_p
}

define internal void @up_str_demote_if_unique(ptr %p) inlinehint {
entry:
  %is0 = icmp eq ptr %p, null
  br i1 %is0, label %done, label %lookup
lookup:
  %ent = call ptr @up_strmap_find(ptr %p)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %done, label %inspect
inspect:
  %scp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 2
  %sip = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 3
  %osc = load i32, ptr %scp
  %oraw = load i32, ptr %sip
  %cur = load i32, ptr @up_g_scope_top
  %is_uniq = icmp sge i32 %oraw, 0
  br i1 %is_uniq, label %chk_owner, label %done
chk_owner:
  %is_reg = icmp slt i32 %osc, 0
  br i1 %is_reg, label %demote_reg, label %chk_lex
chk_lex:
  %is_lex = icmp sgt i32 %osc, 0
  %shallower = icmp ult i32 %osc, %cur
  %ok = and i1 %is_lex, %shallower
  br i1 %ok, label %demote_lex, label %done
demote_reg:
  %ridx = and i32 %osc, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rg = getelementptr %UpRegion, ptr %regs, i64 %r64
  %rrlen_p = getelementptr %UpRegion, ptr %rg, i32 0, i32 6
  %rrarr_p = getelementptr %UpRegion, ptr %rg, i32 0, i32 5
  br label %do_unlink
demote_lex:
  %scopes = load ptr, ptr @up_g_scopes
  %osc64 = zext i32 %osc to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %osc64
  %lrlen_p = getelementptr %UpScope, ptr %sc, i32 0, i32 4
  %lrarr_p = getelementptr %UpScope, ptr %sc, i32 0, i32 3
  br label %do_unlink
do_unlink:
  %rlen_p = phi ptr [ %rrlen_p, %demote_reg ], [ %lrlen_p, %demote_lex ]
  %rarr_p = phi ptr [ %rrarr_p, %demote_reg ], [ %lrarr_p, %demote_lex ]
  %oidx = zext i32 %oraw to i64
  %rlen = load i64, ptr %rlen_p
  %rarr = load ptr, ptr %rarr_p
  %in_b = icmp ult i64 %oidx, %rlen
  br i1 %in_b, label %do_pop, label %add_cur
do_pop:
  %last = sub i64 %rlen, 1
  store i64 %last, ptr %rlen_p
  %need_swap = icmp ult i64 %oidx, %last
  br i1 %need_swap, label %do_swap, label %add_cur
do_swap:
  %last_p = getelementptr ptr, ptr %rarr, i64 %last
  %last_v = load ptr, ptr %last_p
  %ep = getelementptr ptr, ptr %rarr, i64 %oidx
  store ptr %last_v, ptr %ep
  %lent = call ptr @up_strmap_find(ptr %last_v)
  %lmiss = icmp eq ptr %lent, null
  br i1 %lmiss, label %add_cur, label %upd_last
upd_last:
  %lsip = getelementptr %UpStrEnt, ptr %lent, i32 0, i32 3
  %lold = load i32, ptr %lsip
  %lsh = and i32 %lold, -2147483648
  %lnew = or i32 %oraw, %lsh
  store i32 %lnew, ptr %lsip
  br label %add_cur
add_cur:
  call void @up_scope_add_str(i32 %cur, ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_wl_push_i32(ptr %wl_p_ptr, ptr %wl_len_ptr, ptr %wl_cap_ptr, ptr %inl_buf, i32 %val) inlinehint {
entry:
  %len = load i64, ptr %wl_len_ptr
  %cap = load i64, ptr %wl_cap_ptr
  %full = icmp uge i64 %len, %cap
  br i1 %full, label %grow, label %ins
grow:
  %ncap = shl i64 %cap, 1
  %nbytes = mul i64 %ncap, 4
  %old = load ptr, ptr %wl_p_ptr
  %is_inl = icmp eq ptr %old, %inl_buf
  br i1 %is_inl, label %grow_inl, label %grow_heap
grow_inl:
  %nb1 = call ptr @malloc(i64 %nbytes)
  %ok1 = icmp ne ptr %nb1, null
  br i1 %ok1, label %cp_inl, label %oom
cp_inl:
  %cbytes = mul i64 %len, 4
  %m1 = call ptr @memcpy(ptr %nb1, ptr %inl_buf, i64 %cbytes)
  store ptr %nb1, ptr %wl_p_ptr
  store i64 %ncap, ptr %wl_cap_ptr
  br label %ins
grow_heap:
  %nb2 = call ptr @realloc(ptr %old, i64 %nbytes)
  %ok2 = icmp ne ptr %nb2, null
  br i1 %ok2, label %st_r, label %oom
st_r:
  store ptr %nb2, ptr %wl_p_ptr
  store i64 %ncap, ptr %wl_cap_ptr
  br label %ins
oom:
  call void @up_oom()
  unreachable
ins:
  %arr = load ptr, ptr %wl_p_ptr
  %dst = getelementptr i32, ptr %arr, i64 %len
  store i32 %val, ptr %dst
  %len1 = add i64 %len, 1
  store i64 %len1, ptr %wl_len_ptr
  ret void
}

; === Demote a uniquely-owned handle (and its uniquely-owned children) popped from an outer container into current scope ===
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %sg = load i32, ptr %gn_p
  %gok = icmp eq i32 %sg, %gen
  br i1 %gok, label %go, label %done
go:
  %wpp = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 3
  %wlp = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 4
  %wcp = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 5
  %wip = getelementptr %UpDemoteCtx, ptr %ctx, i32 0, i32 6
  %inl = load ptr, ptr %wip
  call void @up_wl_push_i32(ptr %wpp, ptr %wlp, ptr %wcp, ptr %inl, i32 %idx)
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
  %inl = alloca [64 x i32], align 4
  %dctx = alloca %UpDemoteCtx, align 8
  %d0 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 0
  %d1 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 1
  %d2 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 2
  %d3 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 3
  %d4 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 4
  %d5 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 5
  %d6 = getelementptr %UpDemoteCtx, ptr %dctx, i32 0, i32 6
  store i32 %orig_owner, ptr %d0
  store i32 %target_scope, ptr %d1
  store i32 %epoch, ptr %d2
  store ptr %inl, ptr %d3
  store i64 1, ptr %d4
  store i64 64, ptr %d5
  store ptr %inl, ptr %d6
  store i32 %idx, ptr %inl
  br label %wl_loop
wl_loop:
  %wlen = load i64, ptr %d4
  %has = icmp ugt i64 %wlen, 0
  br i1 %has, label %wl_pop, label %wl_done
wl_pop:
  %wlen1 = sub i64 %wlen, 1
  store i64 %wlen1, ptr %d4
  %warr = load ptr, ptr %d3
  %wp = getelementptr i32, ptr %warr, i64 %wlen1
  %cur_idx = load i32, ptr %wp
  %s = call ptr @up_slot_ptr(i32 %cur_idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %pm_p = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %pm = load i32, ptr %pm_p
  %ow = load i32, ptr %ow_p
  %st_au = and i8 %st, 5
  %c13 = icmp eq i8 %st_au, 5
  %c2 = icmp ne i32 %pm, %epoch
  %c4 = icmp eq i32 %ow, %orig_owner
  %a1 = and i1 %c13, %c2
  %go = and i1 %a1, %c4
  br i1 %go, label %move, label %wl_loop
move:
  store i32 %epoch, ptr %pm_p
  store i32 %target_scope, ptr %ow_p
  call void @up_scope_add_slot(i32 %target_scope, i32 %cur_idx)
  %di = call i32 @up_slot_desc_idx(ptr %s)
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %vis_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %vis = load ptr, ptr %vis_p
  %pay = call ptr @up_slot_payload(ptr %s)
  %hv = icmp ne ptr %vis, null
  %hp = icmp ne ptr %pay, null
  %do_v = and i1 %hv, %hp
  br i1 %do_v, label %visit_kids, label %wl_loop
visit_kids:
  call void %vis(ptr %pay, ptr @up_demote_child_handle_cb, ptr @up_demote_child_str_cb, ptr %dctx)
  br label %wl_loop
wl_done:
  %final_p = load ptr, ptr %d3
  %need_free = icmp ne ptr %final_p, %inl
  br i1 %need_free, label %do_free, label %done
do_free:
  call void @free(ptr %final_p)
  br label %done
done:
  ret void
}

; Explicit sole-ownership transfer: detaches handle (and unique children/strings) from parent scope or micro-region into current scope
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %cur = load i32, ptr @up_g_scope_top
  %al = and i8 %st, 1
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

define internal void @up_demote_from_container(i64 %h, i32 %container_ow) inlinehint {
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %cur = load i32, ptr @up_g_scope_top
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %a1 = and i1 %c1, %c2
  br i1 %a1, label %chk_kind, label %done
chk_kind:
  %is_reg = icmp slt i32 %ow, 0
  br i1 %is_reg, label %chk_dem_reg, label %chk_uniq
chk_dem_reg:
  %diff_reg = icmp ne i32 %ow, %container_ow
  br i1 %diff_reg, label %demote_reg, label %done
demote_reg:
  %ridx = and i32 %ow, 2147483647
  %regs = load ptr, ptr @up_g_regions
  %r64 = zext i32 %ridx to i64
  %rp = getelementptr %UpRegion, ptr %regs, i64 %r64
  %rap = getelementptr %UpRegion, ptr %rp, i32 0, i32 4
  %rdp = getelementptr %UpRegion, ptr %rp, i32 0, i32 3
  %ral = load i8, ptr %rap
  %rd = load i32, ptr %rdp
  %rok1 = icmp ne i8 %ral, 0
  %rok2 = icmp ult i32 %rd, %cur
  %rok = and i1 %rok1, %rok2
  br i1 %rok, label %do_demote_reg, label %done
do_demote_reg:
  store i32 %cur, ptr %rdp
  call void @up_scope_add_region(i32 %cur, i32 %ow)
  br label %done
chk_uniq:
  %uq = and i8 %st, 4
  %c3 = icmp ne i8 %uq, 0
  %ow_d = call i32 @up_scope_depth(i32 %ow)
  %c4 = icmp ult i32 %ow_d, %cur
  %ok = and i1 %c3, %c4
  br i1 %ok, label %do_demote, label %done
do_demote:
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

define internal void @up_demote_if_unique(i64 %h) inlinehint {
entry:
  call void @up_demote_from_container(i64 %h, i32 0)
  ret void
}

; === Cycle-safe iterative handle promotion (O(1) C stack even for deep object graphs) ===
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %al = and i8 %st, 1
  %ok1 = icmp ne i8 %al, 0
  %ok2 = icmp eq i32 %sg, %gen
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %rec, label %done
rec:
  %wpp = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 2
  %wlp = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 3
  %wcp = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 4
  %wip = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 5
  %inl = load ptr, ptr %wip
  call void @up_wl_push_i32(ptr %wpp, ptr %wlp, ptr %wcp, ptr %inl, i32 %idx)
  br label %done
done:
  ret void
}

define internal void @up_promote_child_str_cb(ptr %s, ptr %ctx) {
entry:
  %ts_p = getelementptr %UpPromoteCtx, ptr %ctx, i32 0, i32 0
  %ts = load i32, ptr %ts_p
  call void @up_str_promote_impl(ptr %s, i32 %ts, i1 true)
  ret void
}

define internal void @up_promote_rec(i32 %idx, i32 %target_scope, i32 %epoch) {
entry:
  %inl = alloca [64 x i32], align 4
  %pctx = alloca %UpPromoteCtx, align 8
  %p0 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 0
  %p1 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 1
  %p2 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 2
  %p3 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 3
  %p4 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 4
  %p5 = getelementptr %UpPromoteCtx, ptr %pctx, i32 0, i32 5
  store i32 %target_scope, ptr %p0
  store i32 %epoch, ptr %p1
  store ptr %inl, ptr %p2
  store i64 1, ptr %p3
  store i64 64, ptr %p4
  store ptr %inl, ptr %p5
  store i32 %idx, ptr %inl
  %tgt_d = call i32 @up_scope_depth(i32 %target_scope)
  br label %wl_loop
wl_loop:
  %wlen = load i64, ptr %p3
  %has = icmp ugt i64 %wlen, 0
  br i1 %has, label %wl_pop, label %wl_done
wl_pop:
  %wlen1 = sub i64 %wlen, 1
  store i64 %wlen1, ptr %p3
  %warr = load ptr, ptr %p2
  %wp = getelementptr i32, ptr %warr, i64 %wlen1
  %cur_idx = load i32, ptr %wp
  %s = call ptr @up_slot_ptr(i32 %cur_idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %pm_p = getelementptr %UpSlot, ptr %s, i32 0, i32 4
  %st = load i8, ptr %st_p
  %pm = load i32, ptr %pm_p
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp ne i32 %pm, %epoch
  %go = and i1 %c1, %c2
  br i1 %go, label %mark, label %wl_loop
mark:
  store i32 %epoch, ptr %pm_p
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %ow = load i32, ptr %ow_p
  %ow_d = call i32 @up_scope_depth(i32 %ow)
  %deeper = icmp ugt i32 %ow_d, %tgt_d
  %ow_is_reg = icmp slt i32 %ow, 0
  %ow_diff = icmp ne i32 %ow, %target_scope
  %tgt_le = icmp ule i32 %tgt_d, %ow_d
  %esc0 = and i1 %ow_is_reg, %ow_diff
  %esc = and i1 %esc0, %tgt_le
  %should_move = or i1 %deeper, %esc
  br i1 %should_move, label %move, label %wl_loop
move:
  store i32 %target_scope, ptr %ow_p
  call void @up_scope_add_slot(i32 %target_scope, i32 %cur_idx)
  %di = call i32 @up_slot_desc_idx(ptr %s)
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %vis_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 2
  %vis = load ptr, ptr %vis_p
  %pay = call ptr @up_slot_payload(ptr %s)
  %hv = icmp ne ptr %vis, null
  %hp = icmp ne ptr %pay, null
  %do_v = and i1 %hv, %hp
  br i1 %do_v, label %visit_kids, label %wl_loop
visit_kids:
  call void %vis(ptr %pay, ptr @up_promote_child_handle_cb, ptr @up_promote_child_str_cb, ptr %pctx)
  br label %wl_loop
wl_done:
  %final_p = load ptr, ptr %p2
  %need_free = icmp ne ptr %final_p, %inl
  br i1 %need_free, label %do_free, label %done
do_free:
  call void @free(ptr %final_p)
  br label %done
done:
  ret void
}

define internal void @up_promote_slow(i64 %h, i32 %target_scope) {
entry:
  %sd_p0 = load i64, ptr @up_g_scope_dirty
  %sd_p1 = add i64 %sd_p0, 1
  store i64 %sd_p1, ptr @up_g_scope_dirty
  %idx = trunc i64 %h to i32
  %gen64 = lshr i64 %h, 32
  %gen = trunc i64 %gen64 to i32
  %cnt = load i32, ptr @up_g_slot_count
  %z = icmp eq i32 %idx, 0
  %gt = icmp ugt i32 %idx, %cnt
  %bad = or i1 %z, %gt
  br i1 %bad, label %done, label %inspect
inspect:
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %same_sc = icmp eq i32 %ow, %target_scope
  br i1 %same_sc, label %done, label %inspect_d
inspect_d:
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %gen
  %ow_d = call i32 @up_scope_depth(i32 %ow)
  %tgt_d = call i32 @up_scope_depth(i32 %target_scope)
  %deeper = icmp ugt i32 %ow_d, %tgt_d
  %ow_is_reg = icmp slt i32 %ow, 0
  %ow_diff = icmp ne i32 %ow, %target_scope
  %tgt_le = icmp ule i32 %tgt_d, %ow_d
  %esc0 = and i1 %ow_is_reg, %ow_diff
  %esc = and i1 %esc0, %tgt_le
  %c3 = or i1 %deeper, %esc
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

define internal void @up_promote(i64 %h, i32 %target_scope) alwaysinline {
entry:
  %is0 = icmp eq i64 %h, 0
  %tz = icmp eq i32 %target_scope, 0
  %skip = or i1 %is0, %tz
  br i1 %skip, label %done, label %chk
chk:
  %idx = trunc i64 %h to i32
  %cnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %idx_m1 = sub i32 %idx, 1
  %oob = icmp uge i32 %idx_m1, %cnt
  br i1 %oob, label %done, label %chk_ow
chk_ow:
  %s = call ptr @up_slot_ptr(i32 %idx)
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %ow = load i32, ptr %ow_p, !tbaa !14
  %same = icmp eq i32 %ow, %target_scope
  br i1 %same, label %done, label %slow
slow:
  call void @up_promote_slow(i64 %h, i32 %target_scope)
  br label %done
done:
  ret void
}

; === 1-bit unique & detached-cycle-region immediate free on overwrite ===
define internal void @up_overwrite_slow(i64 %old_h, i64 %new_h, i32 %target_scope) {
entry:
  %sd_o0 = load i64, ptr @up_g_scope_dirty
  %sd_o1 = add i64 %sd_o0, 1
  store i64 %sd_o1, ptr @up_g_scope_dirty
  %has_new = icmp ne i64 %new_h, 0
  br i1 %has_new, label %prom_new, label %check_old
prom_new:
  ; If new_h is a non-unique (e.g. cyclic) subgraph coming from a deeper scope into a lexical target,
  ; isolate it inside a detached micro-region so future overwrites free the entire cycle immediately.
  %tz = icmp eq i32 %target_scope, 0
  br i1 %tz, label %check_old, label %prom_chk
prom_chk:
  %nidx = trunc i64 %new_h to i32
  %ncnt = load i32, ptr @up_g_slot_count
  %nok0 = icmp ne i32 %nidx, 0
  %nok1 = icmp ule i32 %nidx, %ncnt
  %nok = and i1 %nok0, %nok1
  br i1 %nok, label %prom_insp, label %prom_plain
prom_insp:
  %ns = call ptr @up_slot_ptr(i32 %nidx)
  %nst_p = getelementptr %UpSlot, ptr %ns, i32 0, i32 6
  %now_p = getelementptr %UpSlot, ptr %ns, i32 0, i32 3
  %nst = load i8, ptr %nst_p
  %now = load i32, ptr %now_p
  %nsame = icmp eq i32 %now, %target_scope
  br i1 %nsame, label %check_old, label %prom_insp2
prom_insp2:
  %now_d = call i32 @up_scope_depth(i32 %now)
  %tgt_d0 = call i32 @up_scope_depth(i32 %target_scope)
  %is_dp = icmp ugt i32 %now_d, %tgt_d0
  %tgt_lex = icmp sgt i32 %target_scope, 0
  %dp_lex = and i1 %is_dp, %tgt_lex
  br i1 %dp_lex, label %prom_chk_iso, label %prom_plain
prom_chk_iso:
  %now_is_reg = icmp slt i32 %now, 0
  br i1 %now_is_reg, label %prom_reg, label %prom_chk_sh_or_str
prom_chk_sh_or_str:
  %nuq = and i8 %nst, 4
  %is_sh = icmp eq i8 %nuq, 0
  br i1 %is_sh, label %prom_reg, label %prom_chk_str
prom_chk_str:
  ; Check List<Handle> first (even without dynamic strings) so cyclic list elements are isolated per-element.
  %di_ps = call i32 @up_slot_desc_idx(ptr %ns)
  %di_ps64 = zext i32 %di_ps to i64
  %desc_ps = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di_ps64
  %vis_ps_p = getelementptr %UpTypeDesc, ptr %desc_ps, i32 0, i32 2
  %vis_ps = load ptr, ptr %vis_ps_p
  %is_list_ps = icmp eq ptr %vis_ps, @up_list_visit
  br i1 %is_list_ps, label %prom_list_elems, label %prom_chk_nonlist_str
prom_chk_nonlist_str:
  ; Isolate unique objects coming from an inner scope that owns dynamic strings when type has a child visitor.
  %has_vis_ps0 = icmp ne ptr %vis_ps, null
  br i1 %has_vis_ps0, label %prom_chk_slen, label %prom_plain
prom_chk_slen:
  %scopes_ps = load ptr, ptr @up_g_scopes
  %now64_ps = zext i32 %now to i64
  %sc_ps = getelementptr %UpScope, ptr %scopes_ps, i64 %now64_ps
  %slen_ps_p = getelementptr %UpScope, ptr %sc_ps, i32 0, i32 4
  %slen_ps = load i64, ptr %slen_ps_p
  %has_str_ps = icmp ugt i64 %slen_ps, 0
  br i1 %has_str_ps, label %prom_reg, label %prom_plain
prom_list_elems:
  %lpay = call ptr @up_slot_payload(ptr %ns)
  %lek_p = getelementptr %UpList, ptr %lpay, i32 0, i32 4
  %lek = load i8, ptr %lek_p
  %lek_h = icmp eq i8 %lek, 1
  br i1 %lek_h, label %prom_list_h_loop_init, label %prom_plain
prom_list_h_loop_init:
  ; Move list header itself to target_scope first, then isolate/promote each handle element cleanly
  store i32 %target_scope, ptr %now_p
  call void @up_scope_add_slot(i32 %target_scope, i32 %nidx)
  %ld_p = getelementptr %UpList, ptr %lpay, i32 0, i32 0
  %ll_p = getelementptr %UpList, ptr %lpay, i32 0, i32 1
  %ldata = load ptr, ptr %ld_p
  %llen = load i64, ptr %ll_p
  br label %prom_list_h_loop
prom_list_h_loop:
  %li = phi i64 [ 0, %prom_list_h_loop_init ], [ %li_n, %prom_list_h_body ]
  %ldone = icmp uge i64 %li, %llen
  br i1 %ldone, label %check_old, label %prom_list_h_body
prom_list_h_body:
  %lep = getelementptr i64, ptr %ldata, i64 %li
  %leh = load i64, ptr %lep
  call void @up_overwrite_slow(i64 0, i64 %leh, i32 %target_scope)
  %li_n = add i64 %li, 1
  br label %prom_list_h_loop
prom_reg:
  %nrid = call i32 @up_region_new(i32 %tgt_d0)
  call void @up_promote(i64 %new_h, i32 %nrid)
  br label %check_old
prom_plain:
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
  %s = call ptr @up_slot_ptr(i32 %oidx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %ow_p = getelementptr %UpSlot, ptr %s, i32 0, i32 3
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %ow = load i32, ptr %ow_p
  %al = and i8 %st, 1
  %c1 = icmp ne i8 %al, 0
  %c2 = icmp eq i32 %sg, %ogen
  %live_ok = and i1 %c1, %c2
  br i1 %live_ok, label %chk_owner, label %done
chk_owner:
  %ow_d = call i32 @up_scope_depth(i32 %ow)
  %tgt_d = call i32 @up_scope_depth(i32 %target_scope)
  %c4 = icmp uge i32 %ow_d, %tgt_d
  br i1 %c4, label %chk_mode, label %done
chk_mode:
  %is_reg = icmp slt i32 %ow, 0
  %diff_reg = icmp ne i32 %ow, %target_scope
  %free_reg = and i1 %is_reg, %diff_reg
  br i1 %free_reg, label %do_free_reg, label %chk_u
do_free_reg:
  call void @up_region_destroy(i32 %ow)
  br label %done
chk_u:
  %uq = and i8 %st, 4
  %c3 = icmp ne i8 %uq, 0
  br i1 %c3, label %do_free, label %done
do_free:
  %excl = trunc i64 %new_h to i32
  call void @up_destroy_slot(i32 %oidx, i1 true, i32 %excl)
  br label %done
done:
  ret void
}

define internal void @up_overwrite(i64 %old_h, i64 %new_h, i32 %target_scope) alwaysinline {
entry:
  %both0_or = or i64 %old_h, %new_h
  %both0 = icmp eq i64 %both0_or, 0
  br i1 %both0, label %done, label %chk_fast
chk_fast:
  %o0 = icmp eq i64 %old_h, 0
  br i1 %o0, label %fast_new_only, label %slow
fast_new_only:
  %tz = icmp eq i32 %target_scope, 0
  br i1 %tz, label %done, label %fast_chk_ow
fast_chk_ow:
  %nidx = trunc i64 %new_h to i32
  %ncnt = load i32, ptr @up_g_slot_count, !tbaa !14
  %nidx_m1 = sub i32 %nidx, 1
  %noob = icmp uge i32 %nidx_m1, %ncnt
  br i1 %noob, label %done, label %fast_ld_ow
fast_ld_ow:
  %ns = call ptr @up_slot_ptr(i32 %nidx)
  %now_p = getelementptr %UpSlot, ptr %ns, i32 0, i32 3
  %now = load i32, ptr %now_p, !tbaa !14
  %same = icmp eq i32 %now, %target_scope
  br i1 %same, label %done, label %slow
slow:
  call void @up_overwrite_slow(i64 %old_h, i64 %new_h, i32 %target_scope)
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %al = and i8 %st, 1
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %st_p = getelementptr %UpSlot, ptr %s, i32 0, i32 6
  %gn_p = getelementptr %UpSlot, ptr %s, i32 0, i32 2
  %st = load i8, ptr %st_p
  %sg = load i32, ptr %gn_p
  %al = and i8 %st, 1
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
  %res = select i1 %ok, i64 %h, i64 0
  ret i64 %res
}

define internal i64 @up_mem_live() alwaysinline {
entry:
  %v = load i64, ptr @up_g_live
  ret i64 %v
}

define internal i64 @up_mem_freed() alwaysinline {
entry:
  %v = load i64, ptr @up_g_freed
  ret i64 %v
}

define internal i64 @up_dbg_scope_top() alwaysinline {
entry:
  %t32 = load i32, ptr @up_g_scope_top
  %t64 = zext i32 %t32 to i64
  ret i64 %t64
}

define internal i64 @up_dbg_scope_slots(i64 %sc) alwaysinline {
entry:
  %top32 = load i32, ptr @up_g_scope_top
  %top64 = zext i32 %top32 to i64
  %neg = icmp slt i64 %sc, 0
  %oob = icmp sgt i64 %sc, %top64
  %bad = or i1 %neg, %oob
  br i1 %bad, label %zero, label %ok
ok:
  %scopes = load ptr, ptr @up_g_scopes
  %isnull = icmp eq ptr %scopes, null
  br i1 %isnull, label %zero, label %rd
rd:
  %idx = trunc i64 %sc to i32
  %lp = getelementptr %UpScope, ptr %scopes, i32 %idx, i32 1
  %v = load i64, ptr %lp
  ret i64 %v
zero:
  ret i64 0
}

define internal i64 @up_dbg_scope_strs(i64 %sc) alwaysinline {
entry:
  %top32 = load i32, ptr @up_g_scope_top
  %top64 = zext i32 %top32 to i64
  %neg = icmp slt i64 %sc, 0
  %oob = icmp sgt i64 %sc, %top64
  %bad = or i1 %neg, %oob
  br i1 %bad, label %zero, label %ok
ok:
  %scopes = load ptr, ptr @up_g_scopes
  %isnull = icmp eq ptr %scopes, null
  br i1 %isnull, label %zero, label %rd
rd:
  %idx = trunc i64 %sc to i32
  %lp = getelementptr %UpScope, ptr %scopes, i32 %idx, i32 4
  %v = load i64, ptr %lp
  ret i64 %v
zero:
  ret i64 0
}

define internal i64 @up_checked_sdiv(i64 %a, i64 %b, i32 %line, i32 %col) alwaysinline {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err0, label %chk_ovf
err0:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 %line, i32 %col)
  unreachable
chk_ovf:
  %is_min = icmp eq i64 %a, -9223372036854775808
  %is_m1 = icmp eq i64 %b, -1
  %ovf = and i1 %is_min, %is_m1
  br i1 %ovf, label %ret_min, label %ok
ret_min:
  ret i64 -9223372036854775808
ok:
  %q = sdiv i64 %a, %b
  ret i64 %q
}

define internal i64 @up_checked_srem(i64 %a, i64 %b, i32 %line, i32 %col) alwaysinline {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err0, label %chk_ovf
err0:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_mod0, i32 %line, i32 %col)
  unreachable
chk_ovf:
  %is_min = icmp eq i64 %a, -9223372036854775808
  %is_m1 = icmp eq i64 %b, -1
  %ovf = and i1 %is_min, %is_m1
  br i1 %ovf, label %ret0, label %ok
ret0:
  ret i64 0
ok:
  %r = srem i64 %a, %b
  ret i64 %r
}

define internal i64 @up_mem_str_live() alwaysinline {
entry:
  %v = load i64, ptr @up_g_strmap_live
  ret i64 %v
}

define internal i64 @up_mem_scope_slots() {
entry:
  %top = load i32, ptr @up_g_scope_top
  %z = icmp eq i32 %top, 0
  br i1 %z, label %ret0, label %ok
ok:
  %scopes = load ptr, ptr @up_g_scopes
  %t64 = zext i32 %top to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %t64
  %lp = getelementptr %UpScope, ptr %sc, i32 0, i32 1
  %v = load i64, ptr %lp
  ret i64 %v
ret0:
  ret i64 0
}

define internal i64 @up_mem_scope_regions() {
entry:
  %top = load i32, ptr @up_g_scope_top
  %z = icmp eq i32 %top, 0
  br i1 %z, label %ret0, label %ok
ok:
  %scopes = load ptr, ptr @up_g_scopes
  %t64 = zext i32 %top to i64
  %sc = getelementptr %UpScope, ptr %scopes, i64 %t64
  %lp = getelementptr %UpScope, ptr %sc, i32 0, i32 10
  %v = load i64, ptr %lp
  ret i64 %v
ret0:
  ret i64 0
}

define internal void @up_thread_cleanup() {
entry:
  call void @up_stdout_flush()
  %scap = load i32, ptr @up_g_scope_cap
  %scopes = load ptr, ptr @up_g_scopes
  %has_sc = icmp ne ptr %scopes, null
  br i1 %has_sc, label %loop, label %free_regs_init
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
  %p9 = getelementptr %UpScope, ptr %sc, i32 0, i32 9
  %a0 = load ptr, ptr %p0
  %a3 = load ptr, ptr %p3
  %a6 = load ptr, ptr %p6
  %a9 = load ptr, ptr %p9
  call void @free(ptr %a0)
  call void @free(ptr %a3)
  call void @free(ptr %a6)
  call void @free(ptr %a9)
  %i_next = add i32 %i, 1
  br label %loop
free_scopes:
  call void @free(ptr %scopes)
  store ptr null, ptr @up_g_scopes
  store i32 0, ptr @up_g_scope_cap
  br label %free_regs_init
free_regs_init:
  %rcap = load i32, ptr @up_g_region_cap
  %regs = load ptr, ptr @up_g_regions
  %has_rg = icmp ne ptr %regs, null
  br i1 %has_rg, label %rloop, label %free_rest
rloop:
  %ri = phi i32 [ 0, %free_regs_init ], [ %ri_next, %rbody ]
  %rdone = icmp uge i32 %ri, %rcap
  br i1 %rdone, label %free_regs, label %rbody
rbody:
  %ri64 = zext i32 %ri to i64
  %rg = getelementptr %UpRegion, ptr %regs, i64 %ri64
  %rp0 = getelementptr %UpRegion, ptr %rg, i32 0, i32 0
  %rp5 = getelementptr %UpRegion, ptr %rg, i32 0, i32 5
  %ra0 = load ptr, ptr %rp0
  %ra5 = load ptr, ptr %rp5
  call void @free(ptr %ra0)
  call void @free(ptr %ra5)
  %ri_next = add i32 %ri, 1
  br label %rloop
free_regs:
  call void @free(ptr %regs)
  store ptr null, ptr @up_g_regions
  store i32 0, ptr @up_g_region_cap
  store i32 0, ptr @up_g_region_cnt
  br label %free_rest
free_rest:
  %fregs = load ptr, ptr @up_g_free_regs
  call void @free(ptr %fregs)
  store ptr null, ptr @up_g_free_regs
  store i64 0, ptr @up_g_free_reg_cap
  store i64 0, ptr @up_g_free_reg_len
  %smap = load ptr, ptr @up_g_strmap
  call void @free(ptr %smap)
  store ptr null, ptr @up_g_strmap
  store i64 0, ptr @up_g_strmap_cap
  store i64 0, ptr @up_g_strmap_used
  store i64 0, ptr @up_g_strmap_live
  %spages = load ptr, ptr @up_g_slot_pages
  %spcnt = load i32, ptr @up_g_slot_page_cnt
  br label %sp_loop
sp_loop:
  %spi = phi i32 [ 0, %free_rest ], [ %spi_n, %sp_body ]
  %sp_done = icmp uge i32 %spi, %spcnt
  br i1 %sp_done, label %sp_fin, label %sp_body
sp_body:
  %spi64 = zext i32 %spi to i64
  %spp = getelementptr ptr, ptr %spages, i64 %spi64
  %spg = load ptr, ptr %spp
  call void @free(ptr %spg)
  %spi_n = add i32 %spi, 1
  br label %sp_loop
sp_fin:
  call void @free(ptr %spages)
  store ptr null, ptr @up_g_slot_pages
  store i32 0, ptr @up_g_slot_page_cnt
  store i32 0, ptr @up_g_slot_page_cap
  store i32 0, ptr @up_g_slot_count
  store i32 0, ptr @up_g_free_head
  %ch0 = load ptr, ptr @up_g_slab_chunks
  br label %ch_loop
ch_loop:
  %ch = phi ptr [ %ch0, %sp_fin ], [ %ch_next, %ch_body ]
  %ch_done = icmp eq ptr %ch, null
  br i1 %ch_done, label %ch_fin, label %ch_body
ch_body:
  %ch_next = load ptr, ptr %ch
  call void @free(ptr %ch)
  br label %ch_loop
ch_fin:
  store ptr null, ptr @up_g_slab_chunks
  store ptr null, ptr @up_g_slab_free
  store ptr null, ptr @up_g_slab_cur
  store ptr null, ptr @up_g_slab_end
  store i64 2048, ptr @up_g_slab32_sz
  store ptr null, ptr @up_g_fbox_free
  store ptr null, ptr @up_g_fbox_cur
  store ptr null, ptr @up_g_fbox_end
  store i64 4096, ptr @up_g_fbox_sz
  %sc_fn = load atomic ptr, ptr @up_g_side_cleanup_fn acquire, align 8
  %has_sc_fn = icmp ne ptr %sc_fn, null
  br i1 %has_sc_fn, label %run_sc_fn, label %done_clean
run_sc_fn:
  call void %sc_fn()
  br label %done_clean
done_clean:
  ret void
}

define internal void @up_verify_no_leaks() {
entry:
  %lv = load i64, ptr @up_g_live
  %slv = load i64, ptr @up_g_strmap_live
  %ok1 = icmp eq i64 %lv, 0
  %ok2 = icmp eq i64 %slv, 0
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %done, label %leak
leak:
  %buf = alloca [128 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 128, ptr @.rt_err_leak_fmt, i64 %lv, i64 %slv)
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
  br i1 %is_h, label %hloop, label %chk_clos
chk_clos:
  %is_c = icmp eq i8 %ek, 3
  br i1 %is_c, label %cloop_init, label %chk_tag
chk_tag:
  %is_t = icmp eq i8 %ek, 4
  br i1 %is_t, label %tloop_init, label %sloop
tloop_init:
  %tkp_p = getelementptr %UpList, ptr %pay, i32 0, i32 7
  %tkp = load ptr, ptr %tkp_p
  %tknull = icmp eq ptr %tkp, null
  br i1 %tknull, label %done, label %tloop
tloop:
  %ti = phi i64 [ 0, %tloop_init ], [ %ti_next, %tnext ]
  %tdone = icmp uge i64 %ti, %len
  br i1 %tdone, label %done, label %tbody
tbody:
  %tbase = getelementptr { i8, i64 }, ptr %data, i64 %ti
  %ttag_p = getelementptr { i8, i64 }, ptr %tbase, i32 0, i32 0
  %ttag = load i8, ptr %ttag_p
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %tnext, label %t_check
t_check:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %tkp, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %t_handle, label %t_chk_s
t_handle:
  %thp = getelementptr { i8, i64 }, ptr %tbase, i32 0, i32 1
  %thv = load i64, ptr %thp
  call void %hcb(i64 %thv, ptr %ctx)
  br label %tnext
t_chk_s:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %t_str, label %tnext
t_str:
  %tsp = getelementptr { i8, i64 }, ptr %tbase, i32 0, i32 1
  %ts64 = load i64, ptr %tsp
  %tsv = inttoptr i64 %ts64 to ptr
  call void %scb(ptr %tsv, ptr %ctx)
  br label %tnext
tnext:
  %ti_next = add i64 %ti, 1
  br label %tloop
cloop_init:
  %kp_p = getelementptr %UpList, ptr %pay, i32 0, i32 7
  %kp = load ptr, ptr %kp_p
  %knull = icmp eq ptr %kp, null
  br i1 %knull, label %done, label %cloop
cloop:
  %ci = phi i64 [ 1, %cloop_init ], [ %ci_next, %cnext ]
  %cdone = icmp uge i64 %ci, %len
  br i1 %cdone, label %done, label %cbody
cbody:
  %kbp = getelementptr i8, ptr %kp, i64 %ci
  %kb = load i8, ptr %kbp
  %ck_h = icmp eq i8 %kb, 49
  br i1 %ck_h, label %c_handle, label %c_chk_s
c_handle:
  %chep = getelementptr i64, ptr %data, i64 %ci
  %chv = load i64, ptr %chep
  call void %hcb(i64 %chv, ptr %ctx)
  br label %cnext
c_chk_s:
  %ck_s = icmp eq i8 %kb, 50
  br i1 %ck_s, label %c_str, label %cnext
c_str:
  %csep = getelementptr i64, ptr %data, i64 %ci
  %cs64 = load i64, ptr %csep
  %csv = inttoptr i64 %cs64 to ptr
  call void %scb(ptr %csv, ptr %ctx)
  br label %cnext
cnext:
  %ci_next = add i64 %ci, 1
  br label %cloop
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
  %si = phi i64 [ 0, %chk_tag ], [ %si_next, %sbody ]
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
alloc_hdr:
  %sz_p = getelementptr %UpList, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %has_vis = icmp ne i8 %elem_kind, 0
  %vis_fn = select i1 %has_vis, ptr @up_list_visit, ptr null
  %h = call i64 @up_alloc(i32 %scope_id, i32 2147483647, ptr @.rt_type_list, i64 %sz, ptr @up_list_deinit, ptr %vis_fn, i32 %line, i32 %col)
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %is_emp = icmp eq i64 %count, 0
  br i1 %is_emp, label %fill_empty, label %alloc_nonempty
fill_empty:
  br label %fill
alloc_nonempty:
  %lt4 = icmp ult i64 %count, 4
  %cap_ne = select i1 %lt4, i64 4, i64 %count
  %mul_r = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %cap_ne, i64 %elem_size)
  %bytes = extractvalue { i64, i1 } %mul_r, 0
  %ovf = extractvalue { i64, i1 } %mul_r, 1
  br i1 %ovf, label %oom, label %alloc_buf
alloc_buf:
  %buf_ne = call ptr @calloc(i64 1, i64 %bytes)
  %ok = icmp ne ptr %buf_ne, null
  br i1 %ok, label %fill, label %oom
oom:
  call void @up_oom()
  unreachable
fill:
  %buf = phi ptr [ null, %fill_empty ], [ %buf_ne, %alloc_buf ]
  %cap = phi i64 [ 0, %fill_empty ], [ %cap_ne, %alloc_buf ]
  %p0 = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %p1 = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %p2 = getelementptr %UpList, ptr %pay, i32 0, i32 2
  %p3 = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %p4 = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %p5 = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %p6 = getelementptr %UpList, ptr %pay, i32 0, i32 6
  %p7 = getelementptr %UpList, ptr %pay, i32 0, i32 7
  store ptr %buf, ptr %p0
  store i64 %count, ptr %p1
  store i64 %cap, ptr %p2
  store i64 %elem_size, ptr %p3
  store i8 %elem_kind, ptr %p4
  store i8 0, ptr %p5
  store i64 0, ptr %p6
  store ptr null, ptr %p7
  ret i64 %h
}

define internal i64 @up_closure_new(i32 %scope_id, i64 %count, ptr %kinds_str, i32 %line, i32 %col) {
entry:
  %sz_p = getelementptr %UpList, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %h = call i64 @up_alloc(i32 %scope_id, i32 2147483647, ptr @.rt_type_list, i64 %sz, ptr @up_list_deinit, ptr @up_list_visit, i32 %line, i32 %col)
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lt4 = icmp ult i64 %count, 4
  %cap = select i1 %lt4, i64 4, i64 %count
  %bytes = shl i64 %cap, 3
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
  %p7 = getelementptr %UpList, ptr %pay, i32 0, i32 7
  store ptr %buf, ptr %p0
  store i64 %count, ptr %p1
  store i64 %cap, ptr %p2
  store i64 8, ptr %p3
  store i8 3, ptr %p4
  store i8 0, ptr %p5
  store i64 0, ptr %p6
  store ptr %kinds_str, ptr %p7
  ret i64 %h
}

define internal i64 @up_list_new_tagged(i32 %scope_id, i64 %count, ptr %tag_kinds_str, i32 %line, i32 %col) {
entry:
  %h = call i64 @up_list_new(i32 %scope_id, i64 %count, i64 16, i8 4, i32 %line, i32 %col)
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %p7 = getelementptr %UpList, ptr %pay, i32 0, i32 7
  store ptr %tag_kinds_str, ptr %p7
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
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

define internal ptr @up_raw_elem_ptr_8(ptr %data, i64 %len, i64 %idx, i32 %line, i32 %col) alwaysinline {
entry:
  %oob0 = icmp uge i64 %idx, %len
  %oob = call i1 @llvm.expect.i1(i1 %oob0, i1 false)
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %ep = getelementptr inbounds i64, ptr %data, i64 %idx
  ret ptr %ep
}

define internal ptr @up_list_elem_ptr_8(i64 %h, i64 %idx, i32 %line, i32 %col) alwaysinline {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp, !tbaa !15
  %oob0 = icmp uge i64 %idx, %len
  %oob = call i1 @llvm.expect.i1(i1 %oob0, i1 false)
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %data = load ptr, ptr %dp, !tbaa !15
  %ep = getelementptr inbounds i64, ptr %data, i64 %idx
  ret ptr %ep
}

@.rt_err_range_step0 = private unnamed_addr constant [39 x i8] c"range() step argument must not be zero\00", align 1

define internal i64 @up_range_list(i32 %sc, i64 %start, i64 %end, i64 %step, i32 %line) {
entry:
  %is_z = icmp eq i64 %step, 0
  br i1 %is_z, label %step0, label %ok_step
step0:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_range_step0, i32 %line, i32 1)
  unreachable
ok_step:
  %h = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 0, i32 %line, i32 1)
  %is_pos = icmp sgt i64 %step, 0
  br label %loop
loop:
  %cur = phi i64 [ %start, %ok_step ], [ %nxt, %step_ok ]
  %c_lt = icmp slt i64 %cur, %end
  %c_gt = icmp sgt i64 %cur, %end
  %keep = select i1 %is_pos, i1 %c_lt, i1 %c_gt
  br i1 %keep, label %body, label %done
body:
  %slot = call ptr @up_list_push_slot(i64 %h, i32 %line, i32 1)
  store i64 %cur, ptr %slot
  %ov = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %cur, i64 %step)
  %nxt = extractvalue { i64, i1 } %ov, 0
  %did_ov = extractvalue { i64, i1 } %ov, 1
  br i1 %did_ov, label %done, label %step_ok
step_ok:
  br label %loop
done:
  ret i64 %h
}

define internal ptr @up_list_push_slot(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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
  %hi_bit = icmp uge i64 %cap, 4611686018427387904
  br i1 %hi_bit, label %oom, label %grow_calc
grow_calc:
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 4, i64 %d
  %gmul = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %ncap, i64 %esz)
  %bytes = extractvalue { i64, i1 } %gmul, 0
  %govf = extractvalue { i64, i1 } %gmul, 1
  br i1 %govf, label %oom, label %grow_realloc
grow_realloc:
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
  %wide_slot = icmp ugt i64 %esz, 8
  br i1 %wide_slot, label %zero_slot, label %bump_len
zero_slot:
  %zm_s = call ptr @memset(ptr %ep, i32 0, i64 %esz)
  br label %bump_len
bump_len:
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %empty = icmp eq i64 %len, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_pop_empty, i32 %line, i32 %col)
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
  %cow_p = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_demote_from_container(i64 %pop_h, i32 %cow_p)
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

; Convert List<T> or Array[T|M] into fixed-length Array[T|N] (or growable List<T> copy when target_len < 0)
; Truncates when src.len > target_len, zero/empty-pads when src.len < target_len.
define internal i64 @up_list_fit_array(i64 %src_h, i64 %target_len, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col) {
entry:
  %src_p = call ptr @up_deref(i64 %src_h, i32 2147483647, i32 %line, i32 %col)
  %slp = getelementptr %UpList, ptr %src_p, i32 0, i32 1
  %sdp = getelementptr %UpList, ptr %src_p, i32 0, i32 0
  %sesp = getelementptr %UpList, ptr %src_p, i32 0, i32 3
  %sekp = getelementptr %UpList, ptr %src_p, i32 0, i32 4
  %stkp = getelementptr %UpList, ptr %src_p, i32 0, i32 7
  %slen = load i64, ptr %slp
  %sdata = load ptr, ptr %sdp
  %sesz = load i64, ptr %sesp
  %sek = load i8, ptr %sekp
  %stk = load ptr, ptr %stkp
  %src_is_tag = icmp eq i8 %sek, 4
  %eff_ek = select i1 %src_is_tag, i8 4, i8 %elem_kind
  %src_wider = icmp ugt i64 %sesz, %elem_size
  %eff_esz = select i1 %src_wider, i64 %sesz, i64 %elem_size
  %keep_len = icmp slt i64 %target_len, 0
  %out_len = select i1 %keep_len, i64 %slen, i64 %target_len
  %sc = call i32 @up_scope_current()
  %dst_h = call i64 @up_list_new(i32 %sc, i64 %out_len, i64 %eff_esz, i8 %eff_ek, i32 %line, i32 %col)
  %dst_p = call ptr @up_deref(i64 %dst_h, i32 2147483647, i32 %line, i32 %col)
  %ddp = getelementptr %UpList, ptr %dst_p, i32 0, i32 0
  %ddata = load ptr, ptr %ddp
  %is_tag = icmp eq i8 %eff_ek, 4
  br i1 %is_tag, label %set_dtk, label %chk_copy
set_dtk:
  %dtkp = getelementptr %UpList, ptr %dst_p, i32 0, i32 7
  store ptr %stk, ptr %dtkp
  br label %chk_copy
chk_copy:
  %less = icmp ult i64 %slen, %out_len
  %copy_n = select i1 %less, i64 %slen, i64 %out_len
  %is_prim = icmp eq i8 %eff_ek, 0
  br i1 %is_prim, label %prim_copy, label %chk_tag_copy
prim_copy:
  %has_copy = icmp ugt i64 %copy_n, 0
  br i1 %has_copy, label %do_memcpy, label %done
do_memcpy:
  %bytes = mul i64 %copy_n, %eff_esz
  %mc = call ptr @memcpy(ptr %ddata, ptr %sdata, i64 %bytes)
  br label %done
chk_tag_copy:
  br i1 %is_tag, label %tag_loop_pre, label %managed_loop_pre
tag_loop_pre:
  %has_stk = icmp ne ptr %stk, null
  br label %tloop
tloop:
  %ti = phi i64 [ 0, %tag_loop_pre ], [ %ti_n, %tlatch ]
  %tdone = icmp uge i64 %ti, %out_len
  br i1 %tdone, label %done, label %tbody
tbody:
  %tin = icmp ult i64 %ti, %copy_n
  %dtp = getelementptr { i8, i64 }, ptr %ddata, i64 %ti
  br i1 %tin, label %tcopy, label %tpad
tpad:
  store { i8, i64 } { i8 -1, i64 0 }, ptr %dtp
  br label %tlatch
tcopy:
  %stp = getelementptr { i8, i64 }, ptr %sdata, i64 %ti
  %tv = load { i8, i64 }, ptr %stp
  store { i8, i64 } %tv, ptr %dtp
  %ttag = extractvalue { i8, i64 } %tv, 0
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %tlatch, label %tchk_stk
tchk_stk:
  br i1 %has_stk, label %tchk_k, label %tlatch
tchk_k:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %stk, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %th_prom, label %tchk_s
th_prom:
  %thv = extractvalue { i8, i64 } %tv, 1
  %thnz = icmp ne i64 %thv, 0
  br i1 %thnz, label %th_do, label %tlatch
th_do:
  call void @up_mark_shared(i64 %thv)
  call void @up_promote(i64 %thv, i32 %sc)
  br label %tlatch
tchk_s:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %ts_prom, label %tlatch
ts_prom:
  %ts64 = extractvalue { i8, i64 } %tv, 1
  %tsnz = icmp ne i64 %ts64, 0
  br i1 %tsnz, label %ts_do, label %tlatch
ts_do:
  %tsv = inttoptr i64 %ts64 to ptr
  call void @up_str_mark_shared(ptr %tsv)
  call void @up_str_promote(ptr %tsv, i32 %sc)
  br label %tlatch
tlatch:
  %ti_n = add i64 %ti, 1
  br label %tloop
managed_loop_pre:
  %is_handle = icmp eq i8 %eff_ek, 1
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
  call void @up_str_mark_shared(ptr %sv)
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
  %stkp = getelementptr %UpList, ptr %pay, i32 0, i32 7
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %stk = load ptr, ptr %stkp
  %pos = icmp sgt i64 %count, 0
  %cnt = select i1 %pos, i64 %count, i64 0
  %mul_res = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %len, i64 %cnt)
  %tot = extractvalue { i64, i1 } %mul_res, 0
  %ovf = extractvalue { i64, i1 } %mul_res, 1
  %too_big = icmp ugt i64 %tot, 134217728
  %bad_rep = or i1 %ovf, %too_big
  br i1 %bad_rep, label %rep_ovf, label %rep_ok
rep_ovf:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_oom, i32 %line, i32 %col)
  unreachable
rep_ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %tot, i64 %esz, i8 %ek, i32 %line, i32 %col)
  %op0 = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 %line, i32 %col)
  %is_t0 = icmp eq i8 %ek, 4
  br i1 %is_t0, label %rep_set_tk, label %rep_chk_empty
rep_set_tk:
  %otkp = getelementptr %UpList, ptr %op0, i32 0, i32 7
  store ptr %stk, ptr %otkp
  br label %rep_chk_empty
rep_chk_empty:
  %empty = icmp eq i64 %tot, 0
  br i1 %empty, label %done, label %fill
fill:
  %odp = getelementptr %UpList, ptr %op0, i32 0, i32 0
  %odata = load ptr, ptr %odp
  %chunk_bytes = mul i64 %len, %esz
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %mark_h_loop, label %chk_s
mark_h_loop:
  %hi = phi i64 [ 0, %fill ], [ %hi_n, %mark_h_body ]
  %hd = icmp uge i64 %hi, %len
  br i1 %hd, label %copy_loop, label %mark_h_body
mark_h_body:
  %hp = getelementptr i64, ptr %data, i64 %hi
  %hv = load i64, ptr %hp
  call void @up_mark_shared(i64 %hv)
  call void @up_promote(i64 %hv, i32 %sc)
  %hi_n = add i64 %hi, 1
  br label %mark_h_loop
chk_s:
  %is_s = icmp eq i8 %ek, 2
  br i1 %is_s, label %mark_s_loop, label %chk_t
mark_s_loop:
  %si = phi i64 [ 0, %chk_s ], [ %si_n, %mark_s_body ]
  %sd = icmp uge i64 %si, %len
  br i1 %sd, label %copy_loop, label %mark_s_body
mark_s_body:
  %sp_p = getelementptr ptr, ptr %data, i64 %si
  %sp = load ptr, ptr %sp_p
  call void @up_str_mark_shared(ptr %sp)
  call void @up_str_promote(ptr %sp, i32 %sc)
  %si_n = add i64 %si, 1
  br label %mark_s_loop
chk_t:
  %has_tk = icmp ne ptr %stk, null
  %do_t = and i1 %is_t0, %has_tk
  br i1 %do_t, label %mark_t_loop, label %copy_loop
mark_t_loop:
  %ti = phi i64 [ 0, %chk_t ], [ %ti_n, %mark_t_next ]
  %td = icmp uge i64 %ti, %len
  br i1 %td, label %copy_loop, label %mark_t_body
mark_t_body:
  %tp_e = getelementptr { i8, i64 }, ptr %data, i64 %ti
  %tv = load { i8, i64 }, ptr %tp_e
  %ttag = extractvalue { i8, i64 } %tv, 0
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %mark_t_next, label %mark_t_chk
mark_t_chk:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %stk, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %mark_t_h, label %mark_t_cs
mark_t_h:
  %thv = extractvalue { i8, i64 } %tv, 1
  %thnz = icmp ne i64 %thv, 0
  br i1 %thnz, label %mark_t_h_do, label %mark_t_next
mark_t_h_do:
  call void @up_mark_shared(i64 %thv)
  call void @up_promote(i64 %thv, i32 %sc)
  br label %mark_t_next
mark_t_cs:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %mark_t_s, label %mark_t_next
mark_t_s:
  %ts64 = extractvalue { i8, i64 } %tv, 1
  %tsnz = icmp ne i64 %ts64, 0
  br i1 %tsnz, label %mark_t_s_do, label %mark_t_next
mark_t_s_do:
  %tsv = inttoptr i64 %ts64 to ptr
  call void @up_str_mark_shared(ptr %tsv)
  call void @up_str_promote(ptr %tsv, i32 %sc)
  br label %mark_t_next
mark_t_next:
  %ti_n = add i64 %ti, 1
  br label %mark_t_loop
copy_loop:
  %ci = phi i64 [ 0, %chk_t ], [ 0, %mark_h_loop ], [ 0, %mark_s_loop ], [ 0, %mark_t_loop ], [ %ci_n, %copy_body ]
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

define internal i64 @up_hash_tagged_val(i8 %tkb, i64 %pay) {
entry:
  %is_s = icmp eq i8 %tkb, 50
  br i1 %is_s, label %do_s, label %chk_f
do_s:
  %s_z = icmp eq i64 %pay, 0
  br i1 %s_z, label %do_i, label %do_snn
do_snn:
  %sp = inttoptr i64 %pay to ptr
  %sh = call i64 @up_hash_str(ptr %sp)
  ret i64 %sh
chk_f:
  %is_f = icmp eq i8 %tkb, 51
  br i1 %is_f, label %do_f, label %chk_l
do_f:
  %fv = bitcast i64 %pay to double
  %fh = call i64 @up_hash_f64(double %fv)
  ret i64 %fh
chk_l:
  %is_l = icmp eq i8 %tkb, 52
  br i1 %is_l, label %do_l, label %chk_m
do_l:
  %l_z = icmp eq i64 %pay, 0
  br i1 %l_z, label %do_i, label %do_lnn
do_lnn:
  %lh = call i64 @up_list_hash(i64 %pay)
  ret i64 %lh
chk_m:
  %is_m = icmp eq i8 %tkb, 53
  br i1 %is_m, label %do_m, label %chk_b
do_m:
  %m_z = icmp eq i64 %pay, 0
  br i1 %m_z, label %do_i, label %do_mnn
do_mnn:
  %mfn = load ptr, ptr @up_g_gmap_hash_fn
  %hmfn = icmp ne ptr %mfn, null
  br i1 %hmfn, label %do_mcall, label %do_i
do_mcall:
  %mh = call i64 %mfn(i64 %pay)
  ret i64 %mh
chk_b:
  %is_by = icmp eq i8 %tkb, 54
  %is_bb = icmp eq i8 %tkb, 55
  %is_buf = or i1 %is_by, %is_bb
  br i1 %is_buf, label %do_b, label %do_i
do_b:
  %b_z = icmp eq i64 %pay, 0
  br i1 %b_z, label %do_i, label %do_bnn
do_bnn:
  %tid = select i1 %is_by, i32 2147483620, i32 2147483612
  %bp = call ptr @up_deref(i64 %pay, i32 %tid, i32 0, i32 0)
  %dp_p = getelementptr { ptr, i64 }, ptr %bp, i32 0, i32 0
  %lp_p = getelementptr { ptr, i64 }, ptr %bp, i32 0, i32 1
  %bd = load ptr, ptr %dp_p
  %bn = load i64, ptr %lp_p
  br label %bloop
bloop:
  %bi = phi i64 [ 0, %do_bnn ], [ %bi_n, %bstep ]
  %bacc = phi i64 [ -3750763034362895579, %do_bnn ], [ %bacc_n, %bstep ]
  %bdone = icmp uge i64 %bi, %bn
  br i1 %bdone, label %bret, label %bstep
bstep:
  %bbp = getelementptr i8, ptr %bd, i64 %bi
  %bbv = load i8, ptr %bbp
  %bb64 = zext i8 %bbv to i64
  %bx = xor i64 %bacc, %bb64
  %bacc_n = mul i64 %bx, 1099511628211
  %bi_n = add i64 %bi, 1
  br label %bloop
bret:
  ret i64 %bacc
do_i:
  %ih = call i64 @up_hash_i64(i64 %pay)
  ret i64 %ih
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
  br i1 %is_str, label %sloop, label %chk_tag_h
chk_tag_h:
  %is_tag_h = icmp eq i8 %ek, 4
  br i1 %is_tag_h, label %tloop_pre, label %chk_sz
tloop_pre:
  %htkp_p = getelementptr %UpList, ptr %pay, i32 0, i32 7
  %htkp = load ptr, ptr %htkp_p
  %h_has_tk = icmp ne ptr %htkp, null
  br label %tloop_h
tloop_h:
  %ti = phi i64 [ 0, %tloop_pre ], [ %ti_n, %tlatch_h ]
  %th = phi i64 [ %seed, %tloop_pre ], [ %th_n, %tlatch_h ]
  %td = icmp uge i64 %ti, %len
  br i1 %td, label %ret_t_h, label %tbody_h
tbody_h:
  %tep = getelementptr { i8, i64 }, ptr %data, i64 %ti
  %tv = load { i8, i64 }, ptr %tep
  %ttg = extractvalue { i8, i64 } %tv, 0
  %tpy = extractvalue { i8, i64 } %tv, 1
  %ttg64 = sext i8 %ttg to i64
  %tneg = icmp slt i8 %ttg, 0
  br i1 %tneg, label %tpay_i, label %tchk_k_h
tchk_k_h:
  br i1 %h_has_tk, label %tload_k_h, label %tpay_i
tload_k_h:
  %tkidx = zext i8 %ttg to i64
  %tkbp_h = getelementptr i8, ptr %htkp, i64 %tkidx
  %tkb_h = load i8, ptr %tkbp_h
  %ts_h = call i64 @up_hash_tagged_val(i8 %tkb_h, i64 %tpy)
  br label %tlatch_h
tpay_i:
  %ti_h = call i64 @up_hash_i64(i64 %tpy)
  br label %tlatch_h
tlatch_h:
  %tp_h = phi i64 [ %ts_h, %tload_k_h ], [ %ti_h, %tpay_i ]
  %tm0 = mul i64 %th, 1099511628211
  %tm1 = xor i64 %tm0, %ttg64
  %tm2 = mul i64 %tm1, 1099511628211
  %th_n = xor i64 %tm2, %tp_h
  %ti_n = add i64 %ti, 1
  br label %tloop_h
ret_t_h:
  ret i64 %th
chk_sz:
  %is1 = icmp eq i64 %esz, 1
  br i1 %is1, label %bloop, label %chk_sz8
chk_sz8:
  %is8 = icmp eq i64 %esz, 8
  br i1 %is8, label %iloop, label %gloop
gloop:
  %tot_b = mul i64 %len, %esz
  br label %gloop_h
gloop_h:
  %gi = phi i64 [ 0, %gloop ], [ %gi_n, %gbody ]
  %gh = phi i64 [ %seed, %gloop ], [ %gh_n, %gbody ]
  %gd = icmp uge i64 %gi, %tot_b
  br i1 %gd, label %ret_g, label %gbody
gbody:
  %gep = getelementptr i8, ptr %data, i64 %gi
  %gbv = load i8, ptr %gep
  %gbv64 = zext i8 %gbv to i64
  %gm = mul i64 %gh, 1099511628211
  %gh_n = xor i64 %gm, %gbv64
  %gi_n = add i64 %gi, 1
  br label %gloop_h
ret_g:
  ret i64 %gh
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
  %ii = phi i64 [ 0, %chk_sz8 ], [ %ii_n, %ibody ]
  %ih = phi i64 [ %seed, %chk_sz8 ], [ %ih_n, %ibody ]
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
  %is16 = icmp eq i64 %esz, 16
  br i1 %is16, label %loop16, label %raw_memcmp
raw_memcmp:
  %bytes = mul i64 %la, %esz
  %mc = call i32 @memcmp(ptr %da, ptr %db, i64 %bytes)
  %mr = icmp eq i32 %mc, 0
  ret i1 %mr
loop16:
  %i16 = phi i64 [ 0, %raw_cmp ], [ %i16_n, %next16 ]
  %done16 = icmp uge i64 %i16, %la
  br i1 %done16, label %ret_t, label %body16
body16:
  %off16 = shl i64 %i16, 4
  %pa16 = getelementptr i8, ptr %da, i64 %off16
  %pb16 = getelementptr i8, ptr %db, i64 %off16
  %ta16 = load i8, ptr %pa16
  %tb16 = load i8, ptr %pb16
  %teq16 = icmp eq i8 %ta16, %tb16
  br i1 %teq16, label %chk_pay16, label %ret_f
chk_pay16:
  %va16_p = getelementptr i8, ptr %pa16, i64 8
  %vb16_p = getelementptr i8, ptr %pb16, i64 8
  %va16 = load i64, ptr %va16_p
  %vb16 = load i64, ptr %vb16_p
  %veq16 = icmp eq i64 %va16, %vb16
  br i1 %veq16, label %next16, label %ret_f
next16:
  %i16_n = add i64 %i16, 1
  br label %loop16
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

define internal i1 @up_list_eq_ptr_cb(i64 %ha, i64 %hb, ptr %elem_eq_fn) {
entry:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %bothz = and i1 %za, %zb
  br i1 %bothz, label %ret_t, label %chk_null
chk_null:
  %zany = or i1 %za, %zb
  br i1 %zany, label %ret_f, label %deref
deref:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %scan, label %ret_f
scan:
  %empty = icmp eq i64 %la, 0
  br i1 %empty, label %ret_t, label %do_scan
do_scan:
  %dap = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %dbp = getelementptr %UpList, ptr %pb, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pa, i32 0, i32 3
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  %esz = load i64, ptr %esp
  br label %loop
loop:
  %i = phi i64 [ 0, %do_scan ], [ %i_n, %next ]
  %done = icmp uge i64 %i, %la
  br i1 %done, label %ret_t, label %body
body:
  %off = mul i64 %i, %esz
  %ea = getelementptr i8, ptr %da, i64 %off
  %eb = getelementptr i8, ptr %db, i64 %off
  %eq = call i1 %elem_eq_fn(ptr %ea, ptr %eb)
  br i1 %eq, label %next, label %ret_f
next:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_list_eq_f64(i64 %ha, i64 %hb) {
entry:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %bothz = and i1 %za, %zb
  br i1 %bothz, label %ret_t, label %chk_one_z
chk_one_z:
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
  br i1 %leq, label %prep, label %ret_f
prep:
  %dap = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %dbp = getelementptr %UpList, ptr %pb, i32 0, i32 0
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  br label %floop
floop:
  %fi = phi i64 [ 0, %prep ], [ %fi_n, %fnext ]
  %fdone = icmp uge i64 %fi, %la
  br i1 %fdone, label %ret_t, label %fbody
fbody:
  %fa_p = getelementptr double, ptr %da, i64 %fi
  %fb_p = getelementptr double, ptr %db, i64 %fi
  %fa_v = load double, ptr %fa_p
  %fb_v = load double, ptr %fb_p
  %feq = fcmp oeq double %fa_v, %fb_v
  br i1 %feq, label %fnext, label %ret_f
fnext:
  %fi_n = add i64 %fi, 1
  br label %floop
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
  %stkp = getelementptr %UpList, ptr %ps, i32 0, i32 7
  %slen = load i64, ptr %slp
  %esz = load i64, ptr %sep
  %ek = load i8, ptr %skp
  %stkp_ptr = load ptr, ptr %stkp
  %dsc = call i32 @up_handle_owner_scope(i64 %dst)
  br label %loop
loop:
  %i = phi i64 [ 0, %prep ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %slen
  br i1 %end, label %done, label %body
body:
  %dst_p = call ptr @up_list_push_slot(i64 %dst, i32 0, i32 0)
  %sdata = load ptr, ptr %sdp
  %off = mul i64 %i, %esz
  %src_p = getelementptr i8, ptr %sdata, i64 %off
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
  br i1 %is_s, label %prom_s, label %chk_t
prom_s:
  %vs = load ptr, ptr %dst_p
  call void @up_str_mark_shared(ptr %vs)
  call void @up_str_promote(ptr %vs, i32 %dsc)
  br label %latch
chk_t:
  %is_t = icmp eq i8 %ek, 4
  %has_tk = icmp ne ptr %stkp_ptr, null
  %do_t = and i1 %is_t, %has_tk
  br i1 %do_t, label %prom_t, label %latch
prom_t:
  %tv = load { i8, i64 }, ptr %dst_p
  %ttag = extractvalue { i8, i64 } %tv, 0
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %latch, label %prom_t_chk
prom_t_chk:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %stkp_ptr, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %prom_t_h, label %prom_t_cs
prom_t_h:
  %thv = extractvalue { i8, i64 } %tv, 1
  %thnz = icmp ne i64 %thv, 0
  br i1 %thnz, label %prom_t_h_do, label %latch
prom_t_h_do:
  call void @up_mark_shared(i64 %thv)
  call void @up_promote(i64 %thv, i32 %dsc)
  br label %latch
prom_t_cs:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %prom_t_s, label %latch
prom_t_s:
  %ts64 = extractvalue { i8, i64 } %tv, 1
  %tsnz = icmp ne i64 %ts64, 0
  br i1 %tsnz, label %prom_t_s_do, label %latch
prom_t_s_do:
  %tsv = inttoptr i64 %ts64 to ptr
  call void @up_str_mark_shared(ptr %tsv)
  call void @up_str_promote(ptr %tsv, i32 %dsc)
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

; === Core List / Slice Builtins (Rust Vec / Go slices parity, GC-free & leak-free) ===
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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
  %too_big = icmp sgt i64 %req, 134217728
  %bad_req = or i1 %ovf0, %too_big
  br i1 %bad_req, label %oom, label %cmp_cap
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_oom, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %ekp = getelementptr %UpList, ptr %pay, i32 0, i32 4
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %ek = load i8, ptr %ekp
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %free_h_prep, label %chk_s
free_h_prep:
  %ow_h = call i32 @up_handle_owner_scope(i64 %h)
  br label %free_h_loop
free_h_loop:
  %hi = phi i64 [ %len, %free_h_prep ], [ %hi_dec, %free_h_body ]
  %h_done = icmp eq i64 %hi, 0
  br i1 %h_done, label %reset, label %free_h_body
free_h_body:
  %hi_dec = sub i64 %hi, 1
  %hp = getelementptr i64, ptr %data, i64 %hi_dec
  %hv = load i64, ptr %hp
  store i64 0, ptr %hp
  call void @up_overwrite(i64 %hv, i64 0, i32 %ow_h)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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
  br i1 %is1, label %loop1, label %chk_rev8
chk_rev8:
  %is8 = icmp eq i64 %esz, 8
  br i1 %is8, label %loop8, label %loopg
loopg:
  %lg = phi i64 [ 0, %chk_rev8 ], [ %lg_n, %bodyg_end ]
  %rg = phi i64 [ %r0, %chk_rev8 ], [ %rg_n, %bodyg_end ]
  %cg = icmp ult i64 %lg, %rg
  br i1 %cg, label %bodyg, label %done
bodyg:
  %off_lg = mul i64 %lg, %esz
  %off_rg = mul i64 %rg, %esz
  %pag = getelementptr i8, ptr %data, i64 %off_lg
  %pbg = getelementptr i8, ptr %data, i64 %off_rg
  br label %swap_bytes
swap_bytes:
  %bi = phi i64 [ 0, %bodyg ], [ %bi_n, %swap_step ]
  %bd = icmp uge i64 %bi, %esz
  br i1 %bd, label %bodyg_end, label %swap_step
swap_step:
  %sa = getelementptr i8, ptr %pag, i64 %bi
  %sb = getelementptr i8, ptr %pbg, i64 %bi
  %va = load i8, ptr %sa
  %vb = load i8, ptr %sb
  store i8 %vb, ptr %sa
  store i8 %va, ptr %sb
  %bi_n = add i64 %bi, 1
  br label %swap_bytes
bodyg_end:
  %lg_n = add i64 %lg, 1
  %rg_n = sub i64 %rg, 1
  br label %loopg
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
  %l8 = phi i64 [ 0, %chk_rev8 ], [ %l8_n, %body8 ]
  %r8 = phi i64 [ %r0, %chk_rev8 ], [ %r8_n, %body8 ]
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %gt = icmp sgt i64 %idx, %len
  %oob = or i1 %neg, %gt
  br i1 %oob, label %err_oob, label %do_ins
err_oob:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %ge = icmp sge i64 %idx, %len
  %oob = or i1 %neg, %ge
  br i1 %oob, label %err_oob, label %do_rem
err_oob:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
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
  %cow_r = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_demote_from_container(i64 %val, i32 %cow_r)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_bounds:
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %ge = icmp sge i64 %idx, %len
  %oob = or i1 %neg, %ge
  br i1 %oob, label %err_oob, label %do_rem
err_oob:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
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
  br i1 %is1, label %sw1, label %chk_sw8
chk_sw8:
  %is8 = icmp eq i64 %esz, 8
  br i1 %is8, label %sw8, label %swg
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
swg:
  %same_sw = icmp eq i64 %idx, %nlen
  br i1 %same_sw, label %swg_done, label %swg_cp
swg_cp:
  %ign_sw = call ptr @memmove(ptr %ep, ptr %lep, i64 %esz)
  br label %swg_done
swg_done:
  br label %demote_chk
demote_chk:
  %val = phi i64 [ %v1, %sw1 ], [ %v8, %sw8 ], [ 0, %swg_done ]
  %is_h = icmp eq i8 %ek, 1
  br i1 %is_h, label %dem_h, label %chk_s
dem_h:
  %cow_r = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_demote_from_container(i64 %val, i32 %cow_r)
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
  %stkp_p = getelementptr %UpList, ptr %pay, i32 0, i32 7
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %esz = load i64, ptr %esp
  %ek = load i8, ptr %ekp
  %stk_ptr = load ptr, ptr %stkp_p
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
  %opay0 = call ptr @up_deref(i64 %out, i32 2147483647, i32 %line, i32 %col)
  %is_t0 = icmp eq i8 %ek, 4
  br i1 %is_t0, label %copy_tk, label %chk_empty
copy_tk:
  %otkp = getelementptr %UpList, ptr %opay0, i32 0, i32 7
  store ptr %stk_ptr, ptr %otkp
  br label %chk_empty
chk_empty:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %done, label %copy_data
copy_data:
  %odp = getelementptr %UpList, ptr %opay0, i32 0, i32 0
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
  br i1 %is_s, label %mark_s_loop, label %chk_t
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
chk_t:
  %tkp = bitcast ptr %stk_ptr to ptr
  %has_tk = icmp ne ptr %tkp, null
  %do_t = and i1 %is_t0, %has_tk
  br i1 %do_t, label %mark_t_loop, label %done
mark_t_loop:
  %ti = phi i64 [ 0, %chk_t ], [ %ti_n, %mark_t_next ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %done, label %mark_t_body
mark_t_body:
  %tp_e = getelementptr { i8, i64 }, ptr %odata, i64 %ti
  %tv = load { i8, i64 }, ptr %tp_e
  %ttag = extractvalue { i8, i64 } %tv, 0
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %mark_t_next, label %mark_t_chk
mark_t_chk:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %tkp, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %mark_t_h, label %mark_t_cs
mark_t_h:
  %thv = extractvalue { i8, i64 } %tv, 1
  %thnz = icmp ne i64 %thv, 0
  br i1 %thnz, label %mark_t_h_do, label %mark_t_next
mark_t_h_do:
  call void @up_mark_shared(i64 %thv)
  call void @up_promote(i64 %thv, i32 %sc)
  br label %mark_t_next
mark_t_cs:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %mark_t_s, label %mark_t_next
mark_t_s:
  %ts64 = extractvalue { i8, i64 } %tv, 1
  %tsnz = icmp ne i64 %ts64, 0
  br i1 %tsnz, label %mark_t_s_do, label %mark_t_next
mark_t_s_do:
  %tsv = inttoptr i64 %ts64 to ptr
  call void @up_str_mark_shared(ptr %tsv)
  call void @up_str_promote(ptr %tsv, i32 %sc)
  br label %mark_t_next
mark_t_next:
  %ti_n = add i64 %ti, 1
  br label %mark_t_loop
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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

; In-place O(N log N) heapsort for List<int>, List<float>, List<str> (O(1) stack, zero alloc)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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

define internal void @up_sift_u64(ptr %data, i64 %start, i64 %end) {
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
  %l_gt = icmp ugt i64 %lv, %rv
  %sw0 = select i1 %l_gt, i64 %left, i64 %root
  %swv0 = select i1 %l_gt, i64 %lv, i64 %rv
  %right = add i64 %left, 1
  %has_r = icmp slt i64 %right, %end
  br i1 %has_r, label %chk_r, label %decide
chk_r:
  %rgp = getelementptr i64, ptr %data, i64 %right
  %rgv = load i64, ptr %rgp
  %r_gt = icmp ugt i64 %rgv, %swv0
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

define internal void @up_list_sort_u64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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
  call void @up_sift_u64(ptr %data, i64 %i_dec, i64 %len)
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
  call void @up_sift_u64(ptr %data, i64 0, i64 %end_dec)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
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

define internal void @up_list_sort_range_i64(i64 %h, i64 %lo0, i64 %hi0, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data0 = load ptr, ptr %dp
  %total = load i64, ptr %lp
  %lo_neg = icmp slt i64 %lo0, 0
  %lo1 = select i1 %lo_neg, i64 0, i64 %lo0
  %hi_big = icmp sgt i64 %hi0, %total
  %hi1 = select i1 %hi_big, i64 %total, i64 %hi0
  %len = sub i64 %hi1, %lo1
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %data = getelementptr i64, ptr %data0, i64 %lo1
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

define internal void @up_list_sort_range_u64(i64 %h, i64 %lo0, i64 %hi0, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data0 = load ptr, ptr %dp
  %total = load i64, ptr %lp
  %lo_neg = icmp slt i64 %lo0, 0
  %lo1 = select i1 %lo_neg, i64 0, i64 %lo0
  %hi_big = icmp sgt i64 %hi0, %total
  %hi1 = select i1 %hi_big, i64 %total, i64 %hi0
  %len = sub i64 %hi1, %lo1
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %data = getelementptr i64, ptr %data0, i64 %lo1
  %half = sdiv i64 %len, 2
  br label %heapify_loop
heapify_loop:
  %i = phi i64 [ %half, %heapify_init ], [ %i_dec, %heapify_body ]
  %h_done = icmp sle i64 %i, 0
  br i1 %h_done, label %sort_loop, label %heapify_body
heapify_body:
  %i_dec = sub i64 %i, 1
  call void @up_sift_u64(ptr %data, i64 %i_dec, i64 %len)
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
  call void @up_sift_u64(ptr %data, i64 0, i64 %end_dec)
  br label %sort_loop
done:
  ret void
}

define internal void @up_list_sort_range_f64(i64 %h, i64 %lo0, i64 %hi0, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data0 = load ptr, ptr %dp
  %total = load i64, ptr %lp
  %lo_neg = icmp slt i64 %lo0, 0
  %lo1 = select i1 %lo_neg, i64 0, i64 %lo0
  %hi_big = icmp sgt i64 %hi0, %total
  %hi1 = select i1 %hi_big, i64 %total, i64 %hi0
  %len = sub i64 %hi1, %lo1
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %data = getelementptr double, ptr %data0, i64 %lo1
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

define internal void @up_list_sort_range_str(i64 %h, i64 %lo0, i64 %hi0, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data0 = load ptr, ptr %dp
  %total = load i64, ptr %lp
  %lo_neg = icmp slt i64 %lo0, 0
  %lo1 = select i1 %lo_neg, i64 0, i64 %lo0
  %hi_big = icmp sgt i64 %hi0, %total
  %hi1 = select i1 %hi_big, i64 %total, i64 %hi0
  %len = sub i64 %hi1, %lo1
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %heapify_init
heapify_init:
  %data = getelementptr ptr, ptr %data0, i64 %lo1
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

define internal void @up_merge_cmp(ptr %src, ptr %dst, i64 %left, i64 %mid, i64 %right, i64 %clos_h, ptr %thunk) {
entry:
  br label %loop
loop:
  %i = phi i64 [ %left, %entry ], [ %i_next, %latch ]
  %j = phi i64 [ %mid, %entry ], [ %j_next, %latch ]
  %k = phi i64 [ %left, %entry ], [ %k_next, %latch ]
  %i_ok = icmp slt i64 %i, %mid
  %j_ok = icmp slt i64 %j, %right
  %both = and i1 %i_ok, %j_ok
  br i1 %both, label %cmp_both, label %drain
cmp_both:
  %pi = getelementptr i64, ptr %src, i64 %i
  %pj = getelementptr i64, ptr %src, i64 %j
  %vi = load i64, ptr %pi
  %vj = load i64, ptr %pj
  %c = call i64 %thunk(i64 %clos_h, i64 %vi, i64 %vj)
  %take_l = icmp sle i64 %c, 0
  %pk = getelementptr i64, ptr %dst, i64 %k
  %chosen = select i1 %take_l, i64 %vi, i64 %vj
  store i64 %chosen, ptr %pk
  %i1 = add i64 %i, 1
  %j1 = add i64 %j, 1
  %i_n1 = select i1 %take_l, i64 %i1, i64 %i
  %j_n1 = select i1 %take_l, i64 %j, i64 %j1
  br label %latch
drain:
  br i1 %i_ok, label %take_left, label %chk_right
take_left:
  %pil = getelementptr i64, ptr %src, i64 %i
  %vil = load i64, ptr %pil
  %pkl = getelementptr i64, ptr %dst, i64 %k
  store i64 %vil, ptr %pkl
  %il1 = add i64 %i, 1
  br label %latch
chk_right:
  br i1 %j_ok, label %take_right, label %done
take_right:
  %pjr = getelementptr i64, ptr %src, i64 %j
  %vjr = load i64, ptr %pjr
  %pkr = getelementptr i64, ptr %dst, i64 %k
  store i64 %vjr, ptr %pkr
  %jr1 = add i64 %j, 1
  br label %latch
latch:
  %i_next = phi i64 [ %i_n1, %cmp_both ], [ %il1, %take_left ], [ %i, %take_right ]
  %j_next = phi i64 [ %j_n1, %cmp_both ], [ %j, %take_left ], [ %jr1, %take_right ]
  %k_next = add i64 %k, 1
  br label %loop
done:
  ret void
}

define internal void @up_list_sort_cmp(i64 %h, i64 %clos_h, ptr %thunk, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %alloc_buf
alloc_buf:
  %nbytes = shl i64 %len, 3
  %tmp = call ptr @malloc(i64 %nbytes)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %done, label %try_sort
try_sort:
  %tmp_slot = alloca ptr, align 8
  %fp_slot = alloca ptr, align 8
  store ptr %tmp, ptr %tmp_slot
  store ptr %fp, ptr %fp_slot
  store i8 1, ptr %fp
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %on_exc, label %width_loop
width_loop:
  %w = phi i64 [ 1, %try_sort ], [ %w2, %width_next ]
  %src = phi ptr [ %data, %try_sort ], [ %dst, %width_next ]
  %dst = phi ptr [ %tmp, %try_sort ], [ %src, %width_next ]
  %w_done = icmp sge i64 %w, %len
  br i1 %w_done, label %finish_copy, label %run_loop
run_loop:
  %left = phi i64 [ 0, %width_loop ], [ %left_next, %run_body ]
  %r_done = icmp sge i64 %left, %len
  br i1 %r_done, label %width_next, label %run_body
run_body:
  %mid_raw = add i64 %left, %w
  %mid_over = icmp sgt i64 %mid_raw, %len
  %mid = select i1 %mid_over, i64 %len, i64 %mid_raw
  %w_twice = shl i64 %w, 1
  %right_raw = add i64 %left, %w_twice
  %right_over = icmp sgt i64 %right_raw, %len
  %right = select i1 %right_over, i64 %len, i64 %right_raw
  call void @up_merge_cmp(ptr %src, ptr %dst, i64 %left, i64 %mid, i64 %right, i64 %clos_h, ptr %thunk)
  %left_next = add i64 %left, %w_twice
  br label %run_loop
width_next:
  %w2 = shl i64 %w, 1
  br label %width_loop
finish_copy:
  call void @up_try_pop()
  store i8 0, ptr %fp
  %need_cp = icmp ne ptr %src, %data
  br i1 %need_cp, label %do_copy, label %free_buf
do_copy:
  call void @llvm.memcpy.p0.p0.i64(ptr %data, ptr %src, i64 %nbytes, i1 false)
  br label %free_buf
free_buf:
  call void @free(ptr %tmp)
  br label %done
on_exc:
  %fp_e = load ptr, ptr %fp_slot
  store i8 0, ptr %fp_e
  %tmp_e = load ptr, ptr %tmp_slot
  call void @free(ptr %tmp_e)
  call void @up_exc_rethrow(i32 %line, i32 %col)
  unreachable
done:
  ret void
}

define internal void @up_merge_cmp_gen(ptr %src, ptr %dst, i64 %left, i64 %mid, i64 %right, i64 %elem_sz, i64 %clos_h, ptr %thunk) {
entry:
  br label %loop
loop:
  %i = phi i64 [ %left, %entry ], [ %i_next, %latch ]
  %j = phi i64 [ %mid, %entry ], [ %j_next, %latch ]
  %k = phi i64 [ %left, %entry ], [ %k_next, %latch ]
  %i_ok = icmp slt i64 %i, %mid
  %j_ok = icmp slt i64 %j, %right
  %both = and i1 %i_ok, %j_ok
  br i1 %both, label %cmp_both, label %drain
cmp_both:
  %oi = mul i64 %i, %elem_sz
  %oj = mul i64 %j, %elem_sz
  %ok = mul i64 %k, %elem_sz
  %pi = getelementptr i8, ptr %src, i64 %oi
  %pj = getelementptr i8, ptr %src, i64 %oj
  %pk = getelementptr i8, ptr %dst, i64 %ok
  %c = call i64 %thunk(i64 %clos_h, ptr %pi, ptr %pj)
  %take_l = icmp sle i64 %c, 0
  %pchosen = select i1 %take_l, ptr %pi, ptr %pj
  call void @llvm.memcpy.p0.p0.i64(ptr %pk, ptr %pchosen, i64 %elem_sz, i1 false)
  %i1 = add i64 %i, 1
  %j1 = add i64 %j, 1
  %i_n1 = select i1 %take_l, i64 %i1, i64 %i
  %j_n1 = select i1 %take_l, i64 %j, i64 %j1
  br label %latch
drain:
  br i1 %i_ok, label %take_left, label %chk_right
take_left:
  %oil = mul i64 %i, %elem_sz
  %okl = mul i64 %k, %elem_sz
  %pil = getelementptr i8, ptr %src, i64 %oil
  %pkl = getelementptr i8, ptr %dst, i64 %okl
  call void @llvm.memcpy.p0.p0.i64(ptr %pkl, ptr %pil, i64 %elem_sz, i1 false)
  %il1 = add i64 %i, 1
  br label %latch
chk_right:
  br i1 %j_ok, label %take_right, label %done
take_right:
  %ojr = mul i64 %j, %elem_sz
  %okr = mul i64 %k, %elem_sz
  %pjr = getelementptr i8, ptr %src, i64 %ojr
  %pkr = getelementptr i8, ptr %dst, i64 %okr
  call void @llvm.memcpy.p0.p0.i64(ptr %pkr, ptr %pjr, i64 %elem_sz, i1 false)
  %jr1 = add i64 %j, 1
  br label %latch
latch:
  %i_next = phi i64 [ %i_n1, %cmp_both ], [ %il1, %take_left ], [ %i, %take_right ]
  %j_next = phi i64 [ %j_n1, %cmp_both ], [ %j, %take_left ], [ %jr1, %take_right ]
  %k_next = add i64 %k, 1
  br label %loop
done:
  ret void
}

define internal void @up_list_sort_cmp_gen(i64 %h, i64 %elem_sz, i64 %clos_h, ptr %thunk, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %pay, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
cont:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %small = icmp sle i64 %len, 1
  br i1 %small, label %done, label %alloc_buf
alloc_buf:
  %nbytes = mul i64 %len, %elem_sz
  %tmp = call ptr @malloc(i64 %nbytes)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %done, label %try_sort
try_sort:
  %tmp_slot = alloca ptr, align 8
  %fp_slot = alloca ptr, align 8
  store ptr %tmp, ptr %tmp_slot
  store ptr %fp, ptr %fp_slot
  store i8 1, ptr %fp
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %on_exc, label %width_loop
width_loop:
  %w = phi i64 [ 1, %try_sort ], [ %w2, %width_next ]
  %src = phi ptr [ %data, %try_sort ], [ %dst, %width_next ]
  %dst = phi ptr [ %tmp, %try_sort ], [ %src, %width_next ]
  %w_done = icmp sge i64 %w, %len
  br i1 %w_done, label %finish_copy, label %run_loop
run_loop:
  %left = phi i64 [ 0, %width_loop ], [ %left_next, %run_body ]
  %r_done = icmp sge i64 %left, %len
  br i1 %r_done, label %width_next, label %run_body
run_body:
  %mid_raw = add i64 %left, %w
  %mid_over = icmp sgt i64 %mid_raw, %len
  %mid = select i1 %mid_over, i64 %len, i64 %mid_raw
  %w_twice = shl i64 %w, 1
  %right_raw = add i64 %left, %w_twice
  %right_over = icmp sgt i64 %right_raw, %len
  %right = select i1 %right_over, i64 %len, i64 %right_raw
  call void @up_merge_cmp_gen(ptr %src, ptr %dst, i64 %left, i64 %mid, i64 %right, i64 %elem_sz, i64 %clos_h, ptr %thunk)
  %left_next = add i64 %left, %w_twice
  br label %run_loop
width_next:
  %w2 = shl i64 %w, 1
  br label %width_loop
finish_copy:
  call void @up_try_pop()
  store i8 0, ptr %fp
  %need_cp = icmp ne ptr %src, %data
  br i1 %need_cp, label %do_copy, label %free_buf
do_copy:
  call void @llvm.memcpy.p0.p0.i64(ptr %data, ptr %src, i64 %nbytes, i1 false)
  br label %free_buf
free_buf:
  call void @free(ptr %tmp)
  br label %done
on_exc:
  %fp_e = load ptr, ptr %fp_slot
  store i8 0, ptr %fp_e
  %tmp_e = load ptr, ptr %tmp_slot
  call void @free(ptr %tmp_e)
  call void @up_exc_rethrow(i32 %line, i32 %col)
  unreachable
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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

define internal i64 @up_list_min_u64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  %lt = icmp ult i64 %v, %best
  %nbest = select i1 %lt, i64 %v, i64 %best
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %best
}

define internal i64 @up_list_max_u64(i64 %h, i32 %line, i32 %col) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp
  %emp = icmp eq i64 %len, 0
  br i1 %emp, label %err, label %init
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  %gt = icmp ugt i64 %v, %best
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_empty_list, i32 %line, i32 %col)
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
  %is_nul_cp = icmp eq i8 %c1, 0
  br i1 %is_nul_cp, label %b1_nul, label %b1_ret
b1_nul:
  store atomic i8 1, ptr @up_g_has_nul_str monotonic, align 1
  br label %b1_ret
b1_ret:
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
  br i1 %z, label %ret0, label %ld_b0
ret0:
  ret i64 0
ld_b0:
  %b0 = load i8, ptr %s
  %e0 = icmp eq i8 %b0, 0
  br i1 %e0, label %ret0, label %dec
dec:
  %u0 = zext i8 %b0 to i64
  %is1 = icmp ult i64 %u0, 128
  br i1 %is1, label %r1, label %chk_utf8
r1:
  ret i64 %u0
chk_utf8:
  %slen = call i64 @up_str_len_fast(ptr %s)
  br label %chk2
chk2:
  %m2 = and i64 %u0, 224
  %is2 = icmp eq i64 %m2, 192
  %ok2 = icmp uge i64 %slen, 2
  %go2 = and i1 %is2, %ok2
  br i1 %go2, label %d2, label %chk3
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
  %ok3 = icmp uge i64 %slen, 3
  %go3 = and i1 %is3, %ok3
  br i1 %go3, label %d3, label %chk4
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
  %ok4 = icmp uge i64 %slen, 4
  %go4 = and i1 %is4, %ok4
  br i1 %go4, label %d4, label %r1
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

define internal ptr @up_str_export_raw(ptr %s) {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret_z, label %copy
ret_z:
  ret ptr null
copy:
  %n = call i64 @up_str_len(ptr %s)
  %tot = add i64 %n, 9
  %raw = call ptr @malloc(i64 %tot)
  %ok = icmp ne ptr %raw, null
  br i1 %ok, label %fill, label %oom
oom:
  call void @up_oom()
  unreachable
fill:
  store i64 %n, ptr %raw
  %dst = getelementptr i8, ptr %raw, i64 8
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %cp, label %term
cp:
  %mc = call ptr @memcpy(ptr %dst, ptr %s, i64 %n)
  br label %term
term:
  %ep = getelementptr i8, ptr %dst, i64 %n
  store i8 0, ptr %ep
  ret ptr %raw
}

define internal ptr @up_str_copy_from_raw(ptr %raw) {
entry:
  %z = icmp eq ptr %raw, null
  br i1 %z, label %ret_empty, label %copy
ret_empty:
  %e = call ptr @up_str_alloc(i64 0)
  store i8 0, ptr %e
  ret ptr %e
copy:
  %n = load i64, ptr %raw
  %src = getelementptr i8, ptr %raw, i64 8
  %dst = call ptr @up_str_copy_scope(ptr %src, i64 %n)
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
  %n = load i64, ptr %raw
  %src = getelementptr i8, ptr %raw, i64 8
  %dst = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  call void @free(ptr %raw)
  ret ptr %dst
}

define internal ptr @up_flow_take_str(ptr %box) {
entry:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 6
  %r64 = load i64, ptr %rp
  store i8 1, ptr %cp
  store i64 0, ptr %rp
  %is0 = icmp eq i64 %r64, 0
  br i1 %is0, label %ret_null, label %adopt
ret_null:
  ret ptr null
adopt:
  %rawp = inttoptr i64 %r64 to ptr
  %ad = call ptr @up_str_adopt_raw(ptr %rawp)
  ret ptr %ad
}

define internal i64 @up_flow_take_bytes(ptr %box) {
entry:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 6
  %r64 = load i64, ptr %rp
  store i8 1, ptr %cp
  store i64 0, ptr %rp
  %is0 = icmp eq i64 %r64, 0
  br i1 %is0, label %ret_z, label %imp
ret_z:
  ret i64 0
imp:
  %rawp = inttoptr i64 %r64 to ptr
  %h = call i64 @up_bytes_import_raw(ptr %rawp)
  ret i64 %h
}

define internal ptr @up_flow_take_raw_ptr(ptr %box) {
entry:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 6
  %r64 = load i64, ptr %rp
  store i8 1, ptr %cp
  store i64 0, ptr %rp
  %rawp = inttoptr i64 %r64 to ptr
  ret ptr %rawp
}

define internal i64 @up_flow_take_bits(ptr %box) inlinehint {
entry:
  %rp = getelementptr %UpFlowBox, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 6
  %r64 = load i64, ptr %rp
  store i8 1, ptr %cp
  ret i64 %r64
}

define internal void @up_flow_discard(ptr %box) {
entry:
  %z = icmp eq ptr %box, null
  br i1 %z, label %done, label %join
join:
  call void @up_task_join_group(ptr %box)
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %jv = load i8, ptr %jp
  %is_det = icmp eq i8 %jv, 5
  br i1 %is_det, label %chk_str, label %mark_j
mark_j:
  store i8 1, ptr %jp
  br label %chk_str
chk_str:
  call void @up_flow_free_ret(ptr %box)
  br label %mark_c
mark_c:
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 6
  store i8 1, ptr %cp
  br label %done
done:
  ret void
}

; === String helpers (scope-owned dynamic strings) ===
define internal ptr @up_str_alloc(i64 %len) {
entry:
  %neg = icmp slt i64 %len, 0
  %maxl = icmp uge i64 %len, 9223372036854775807
  %bad = or i1 %neg, %maxl
  br i1 %bad, label %oom, label %do_alloc
do_alloc:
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
  call void @up_scope_add_str_len(i32 %sc, ptr %p, i64 %len)
  ret ptr %p
}

define internal ptr @up_str_concat(ptr %a_in, ptr %b_in) {
entry:
  %az = icmp eq ptr %a_in, null
  %bz = icmp eq ptr %b_in, null
  %a = select i1 %az, ptr @.rt_str_empty, ptr %a_in
  %b = select i1 %bz, ptr @.rt_str_empty, ptr %b_in
  %la = call i64 @up_str_len_fast(ptr %a)
  %lb = call i64 @up_str_len_fast(ptr %b)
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

define internal i64 @up_str_len_nul_slow(ptr %s) cold noinline nounwind {
entry:
  %n = call i64 @up_str_len(ptr %s)
  ret i64 %n
}

define internal i64 @up_str_len_fast(ptr %s) alwaysinline nounwind {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %ret0, label %chk
ret0:
  ret i64 0
chk:
  %hn = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %has_nul = icmp ne i8 %hn, 0
  %slow = call i1 @llvm.expect.i1(i1 %has_nul, i1 false)
  br i1 %slow, label %nul_path, label %c_path
c_path:
  %n = call i64 @strlen(ptr %s)
  ret i64 %n
nul_path:
  %nl = call i64 @up_str_len_nul_slow(ptr %s)
  ret i64 %nl
}

define internal i8 @up_str_byte_at(ptr %s, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %len = call i64 @up_str_len(ptr %s)
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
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
  %inited = load atomic i8, ptr @up_g_char_tbl_ok acquire, align 1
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
  store atomic i8 1, ptr @up_g_char_tbl_ok release, align 1
  br label %lookup
lookup:
  %b = call i8 @up_str_byte_at(ptr %s, i64 %idx, i32 %line, i32 %col)
  %bi = zext i8 %b to i64
  %boff = shl i64 %bi, 1
  %res = getelementptr [512 x i8], ptr @up_g_char_tbl, i64 0, i64 %boff
  ret ptr %res
}

; === Zero-copy Span / read_n(offset, n) helpers (O(1), zero heap allocation) ===
define internal %UpSpan @up_list_read_n(i64 %h, i64 %off, i64 %n, i32 %line, i32 %col) inlinehint {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %len = load i64, ptr %lp, !tbaa !15
  %neg_off = icmp slt i64 %off, 0
  %neg_n = icmp slt i64 %n, 0
  %oob_off = icmp sgt i64 %off, %len
  %b0 = or i1 %neg_off, %neg_n
  %b1 = or i1 %b0, %oob_off
  br i1 %b1, label %err, label %chk_n
chk_n:
  %rem = sub i64 %len, %off
  %oob_n = icmp sgt i64 %n, %rem
  br i1 %oob_n, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %esp = getelementptr %UpList, ptr %pay, i32 0, i32 3
  %data = load ptr, ptr %dp, !tbaa !15
  %esz = load i64, ptr %esp, !tbaa !15
  %boff = mul i64 %off, %esz
  %ptr = getelementptr i8, ptr %data, i64 %boff
  %s0 = insertvalue %UpSpan undef, ptr %ptr, 0
  %s1 = insertvalue %UpSpan %s0, i64 %n, 1
  ret %UpSpan %s1
}

define internal %UpSpan @up_str_read_n(ptr %s, i64 %off, i64 %n, i32 %line, i32 %col) inlinehint {
entry:
  %len = call i64 @up_str_len(ptr %s)
  %neg_off = icmp slt i64 %off, 0
  %neg_n = icmp slt i64 %n, 0
  %oob_off = icmp sgt i64 %off, %len
  %b0 = or i1 %neg_off, %neg_n
  %b1 = or i1 %b0, %oob_off
  br i1 %b1, label %err, label %chk_n
chk_n:
  %rem = sub i64 %len, %off
  %oob_n = icmp sgt i64 %n, %rem
  br i1 %oob_n, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %ptr = getelementptr i8, ptr %s, i64 %off
  %s0 = insertvalue %UpSpan undef, ptr %ptr, 0
  %s1 = insertvalue %UpSpan %s0, i64 %n, 1
  ret %UpSpan %s1
}

define internal %UpSpan @up_span_read_n(%UpSpan %sp, i64 %off, i64 %n, i64 %esz, i32 %line, i32 %col) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %len = extractvalue %UpSpan %sp, 1
  %neg_off = icmp slt i64 %off, 0
  %neg_n = icmp slt i64 %n, 0
  %oob_off = icmp sgt i64 %off, %len
  %b0 = or i1 %neg_off, %neg_n
  %b1 = or i1 %b0, %oob_off
  br i1 %b1, label %err, label %chk_n
chk_n:
  %rem = sub i64 %len, %off
  %oob_n = icmp sgt i64 %n, %rem
  br i1 %oob_n, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %boff = mul i64 %off, %esz
  %ptr = getelementptr i8, ptr %base, i64 %boff
  %s0 = insertvalue %UpSpan undef, ptr %ptr, 0
  %s1 = insertvalue %UpSpan %s0, i64 %n, 1
  ret %UpSpan %s1
}

define internal ptr @up_span_elem_ptr_8(%UpSpan %sp, i64 %idx, i32 %line, i32 %col) alwaysinline {
entry:
  %len = extractvalue %UpSpan %sp, 1
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %base = extractvalue %UpSpan %sp, 0
  %ep = getelementptr i64, ptr %base, i64 %idx
  ret ptr %ep
}

define internal ptr @up_span_elem_ptr(%UpSpan %sp, i64 %idx, i64 %elem_sz, i32 %line, i32 %col) alwaysinline {
entry:
  %len = extractvalue %UpSpan %sp, 1
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %base = extractvalue %UpSpan %sp, 0
  %boff = mul i64 %idx, %elem_sz
  %ep = getelementptr i8, ptr %base, i64 %boff
  ret ptr %ep
}

define internal i64 @up_span_byte_at(%UpSpan %sp, i64 %idx, i32 %line, i32 %col) alwaysinline {
entry:
  %len = extractvalue %UpSpan %sp, 1
  %oob = icmp uge i64 %idx, %len
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %base = extractvalue %UpSpan %sp, 0
  %ep = getelementptr i8, ptr %base, i64 %idx
  %b = load i8, ptr %ep
  %r = zext i8 %b to i64
  ret i64 %r
}

define internal ptr @up_span_char_at(%UpSpan %sp, i64 %idx, i32 %line, i32 %col) inlinehint {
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
  %bi = call i64 @up_span_byte_at(%UpSpan %sp, i64 %idx, i32 %line, i32 %col)
  %boff = shl i64 %bi, 1
  %res = getelementptr [512 x i8], ptr @up_g_char_tbl, i64 0, i64 %boff
  ret ptr %res
}

define internal i1 @up_span_eq_str(%UpSpan %sp, ptr %s) inlinehint {
entry:
  %slen = call i64 @up_str_len_fast(ptr %s)
  %n = extractvalue %UpSpan %sp, 1
  %eq_len = icmp eq i64 %n, %slen
  br i1 %eq_len, label %cmp, label %ret_f
cmp:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %ret_t, label %do_cmp
do_cmp:
  %base = extractvalue %UpSpan %sp, 0
  %c = call i32 @memcmp(ptr %base, ptr %s, i64 %n)
  %ok = icmp eq i32 %c, 0
  ret i1 %ok
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_span_eq_span(%UpSpan %a, %UpSpan %b) inlinehint {
entry:
  %na = extractvalue %UpSpan %a, 1
  %nb = extractvalue %UpSpan %b, 1
  %eq_len = icmp eq i64 %na, %nb
  br i1 %eq_len, label %cmp, label %ret_f
cmp:
  %is0 = icmp eq i64 %na, 0
  br i1 %is0, label %ret_t, label %do_cmp
do_cmp:
  %ba = extractvalue %UpSpan %a, 0
  %bb = extractvalue %UpSpan %b, 0
  %c = call i32 @memcmp(ptr %ba, ptr %bb, i64 %na)
  %ok = icmp eq i32 %c, 0
  ret i1 %ok
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_span_ends_with(%UpSpan %sp, ptr %suffix) inlinehint {
entry:
  %slen = call i64 @up_str_len_fast(ptr %suffix)
  %n = extractvalue %UpSpan %sp, 1
  %ok_len = icmp uge i64 %n, %slen
  br i1 %ok_len, label %cmp, label %ret_f
cmp:
  %is0 = icmp eq i64 %slen, 0
  br i1 %is0, label %ret_t, label %do_cmp
do_cmp:
  %base = extractvalue %UpSpan %sp, 0
  %off = sub i64 %n, %slen
  %tail = getelementptr i8, ptr %base, i64 %off
  %c = call i32 @memcmp(ptr %tail, ptr %suffix, i64 %slen)
  %ok = icmp eq i32 %c, 0
  ret i1 %ok
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_span_starts_with(%UpSpan %sp, ptr %prefix) inlinehint {
entry:
  %plen = call i64 @up_str_len_fast(ptr %prefix)
  %n = extractvalue %UpSpan %sp, 1
  %ok_len = icmp uge i64 %n, %plen
  br i1 %ok_len, label %cmp, label %ret_f
cmp:
  %is0 = icmp eq i64 %plen, 0
  br i1 %is0, label %ret_t, label %do_cmp
do_cmp:
  %base = extractvalue %UpSpan %sp, 0
  %c = call i32 @memcmp(ptr %base, ptr %prefix, i64 %plen)
  %ok = icmp eq i32 %c, 0
  ret i1 %ok
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_is_ascii_ws(i8 %b) alwaysinline {
entry:
  %sp = icmp eq i8 %b, 32
  %tb = icmp eq i8 %b, 9
  %nl = icmp eq i8 %b, 10
  %cr = icmp eq i8 %b, 13
  %vt = icmp eq i8 %b, 11
  %ff = icmp eq i8 %b, 12
  %o1 = or i1 %sp, %tb
  %o2 = or i1 %nl, %cr
  %o3 = or i1 %vt, %ff
  %o12 = or i1 %o1, %o2
  %res = or i1 %o12, %o3
  ret i1 %res
}

define internal %UpSpan @up_span_trim_start(%UpSpan %sp) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %step ]
  %lt = icmp slt i64 %i, %n
  br i1 %lt, label %chk, label %done
chk:
  %p = getelementptr i8, ptr %base, i64 %i
  %b = load i8, ptr %p
  %ws = call i1 @up_is_ascii_ws(i8 %b)
  br i1 %ws, label %step, label %done
step:
  %ni = add i64 %i, 1
  br label %loop
done:
  %nb = getelementptr i8, ptr %base, i64 %i
  %nl = sub i64 %n, %i
  %r0 = insertvalue %UpSpan undef, ptr %nb, 0
  %r1 = insertvalue %UpSpan %r0, i64 %nl, 1
  ret %UpSpan %r1
}

define internal %UpSpan @up_span_trim_end(%UpSpan %sp) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  br label %loop
loop:
  %j = phi i64 [ %n, %entry ], [ %nj, %step ]
  %gt = icmp sgt i64 %j, 0
  br i1 %gt, label %chk, label %done
chk:
  %jm1 = sub i64 %j, 1
  %p = getelementptr i8, ptr %base, i64 %jm1
  %b = load i8, ptr %p
  %ws = call i1 @up_is_ascii_ws(i8 %b)
  br i1 %ws, label %step, label %done
step:
  %nj = sub i64 %j, 1
  br label %loop
done:
  %r0 = insertvalue %UpSpan undef, ptr %base, 0
  %r1 = insertvalue %UpSpan %r0, i64 %j, 1
  ret %UpSpan %r1
}

define internal %UpSpan @up_span_trim(%UpSpan %sp) inlinehint {
entry:
  %s1 = call %UpSpan @up_span_trim_start(%UpSpan %sp)
  %s2 = call %UpSpan @up_span_trim_end(%UpSpan %s1)
  ret %UpSpan %s2
}

define internal %UpSpan @up_span_strip_prefix(%UpSpan %sp, ptr %prefix) inlinehint {
entry:
  %ok = call i1 @up_span_starts_with(%UpSpan %sp, ptr %prefix)
  br i1 %ok, label %strip, label %keep
strip:
  %plen = call i64 @up_str_len_fast(ptr %prefix)
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  %nb = getelementptr i8, ptr %base, i64 %plen
  %nl = sub i64 %n, %plen
  %r0 = insertvalue %UpSpan undef, ptr %nb, 0
  %r1 = insertvalue %UpSpan %r0, i64 %nl, 1
  ret %UpSpan %r1
keep:
  ret %UpSpan %sp
}

define internal %UpSpan @up_span_strip_suffix(%UpSpan %sp, ptr %suffix) inlinehint {
entry:
  %ok = call i1 @up_span_ends_with(%UpSpan %sp, ptr %suffix)
  br i1 %ok, label %strip, label %keep
strip:
  %slen = call i64 @up_str_len_fast(ptr %suffix)
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  %nl = sub i64 %n, %slen
  %r0 = insertvalue %UpSpan undef, ptr %base, 0
  %r1 = insertvalue %UpSpan %r0, i64 %nl, 1
  ret %UpSpan %r1
keep:
  ret %UpSpan %sp
}

define internal ptr @up_span_to_str(%UpSpan %sp) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  %out = call ptr @up_str_alloc(i64 %n)
  %has = icmp ugt i64 %n, 0
  br i1 %has, label %cp, label %fin
cp:
  %m = call ptr @memcpy(ptr %out, ptr %base, i64 %n)
  br label %fin
fin:
  %ep = getelementptr i8, ptr %out, i64 %n
  store i8 0, ptr %ep
  ret ptr %out
}

define internal i64 @up_span_to_list(%UpSpan %sp, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col) {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %len = extractvalue %UpSpan %sp, 1
  %sc = call i32 @up_scope_current()
  %dst_h = call i64 @up_list_new(i32 %sc, i64 %len, i64 %elem_size, i8 %elem_kind, i32 %line, i32 %col)
  %has = icmp ugt i64 %len, 0
  br i1 %has, label %copy_init, label %done
copy_init:
  %dst_p = call ptr @up_deref(i64 %dst_h, i32 2147483647, i32 %line, i32 %col)
  %ddp = getelementptr %UpList, ptr %dst_p, i32 0, i32 0
  %ddata = load ptr, ptr %ddp
  %is_prim = icmp eq i8 %elem_kind, 0
  br i1 %is_prim, label %prim_copy, label %managed_init
prim_copy:
  %bytes = mul i64 %len, %elem_size
  %mc = call ptr @memcpy(ptr %ddata, ptr %base, i64 %bytes)
  br label %done
managed_init:
  %is_h = icmp eq i8 %elem_kind, 1
  br label %mloop
mloop:
  %i = phi i64 [ 0, %managed_init ], [ %i_n, %mlatch ]
  %mdone = icmp uge i64 %i, %len
  br i1 %mdone, label %done, label %mbody
mbody:
  br i1 %is_h, label %mh, label %ms
mh:
  %shp = getelementptr i64, ptr %base, i64 %i
  %dhp = getelementptr i64, ptr %ddata, i64 %i
  %hv = load i64, ptr %shp
  call void @up_mark_shared(i64 %hv)
  call void @up_promote(i64 %hv, i32 %sc)
  store i64 %hv, ptr %dhp
  br label %mlatch
ms:
  %ssp = getelementptr ptr, ptr %base, i64 %i
  %dsp = getelementptr ptr, ptr %ddata, i64 %i
  %sv = load ptr, ptr %ssp
  call void @up_str_promote(ptr %sv, i32 %sc)
  store ptr %sv, ptr %dsp
  br label %mlatch
mlatch:
  %i_n = add i64 %i, 1
  br label %mloop
done:
  ret i64 %dst_h
}

define internal i64 @up_span_to_list_tagged(%UpSpan %sp, ptr %tag_kinds_str, i32 %line, i32 %col) {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %len = extractvalue %UpSpan %sp, 1
  %sc = call i32 @up_scope_current()
  %dst_h = call i64 @up_list_new_tagged(i32 %sc, i64 %len, ptr %tag_kinds_str, i32 %line, i32 %col)
  %has = icmp ugt i64 %len, 0
  br i1 %has, label %copy_init, label %done
copy_init:
  %dst_p = call ptr @up_deref(i64 %dst_h, i32 2147483647, i32 %line, i32 %col)
  %ddp = getelementptr %UpList, ptr %dst_p, i32 0, i32 0
  %ddata = load ptr, ptr %ddp
  br label %tloop
tloop:
  %i = phi i64 [ 0, %copy_init ], [ %i_n, %tlatch ]
  %tdone = icmp uge i64 %i, %len
  br i1 %tdone, label %done, label %tbody
tbody:
  %sp_e = getelementptr { i8, i64 }, ptr %base, i64 %i
  %dp_e = getelementptr { i8, i64 }, ptr %ddata, i64 %i
  %tv = load { i8, i64 }, ptr %sp_e
  store { i8, i64 } %tv, ptr %dp_e
  %ttag = extractvalue { i8, i64 } %tv, 0
  %tneg = icmp slt i8 %ttag, 0
  br i1 %tneg, label %tlatch, label %tcheck
tcheck:
  %ttag64 = zext i8 %ttag to i64
  %tkbp = getelementptr i8, ptr %tag_kinds_str, i64 %ttag64
  %tkb = load i8, ptr %tkbp
  %is_h1 = icmp eq i8 %tkb, 49
  %is_h4 = icmp uge i8 %tkb, 52
  %is_h = or i1 %is_h1, %is_h4
  br i1 %is_h, label %th, label %tchk_s
th:
  %hv = extractvalue { i8, i64 } %tv, 1
  %hnz = icmp ne i64 %hv, 0
  br i1 %hnz, label %th_do, label %tlatch
th_do:
  call void @up_mark_shared(i64 %hv)
  call void @up_promote(i64 %hv, i32 %sc)
  br label %tlatch
tchk_s:
  %is_s = icmp eq i8 %tkb, 50
  br i1 %is_s, label %ts, label %tlatch
ts:
  %sv64 = extractvalue { i8, i64 } %tv, 1
  %snz = icmp ne i64 %sv64, 0
  br i1 %snz, label %ts_do, label %tlatch
ts_do:
  %sv = inttoptr i64 %sv64 to ptr
  call void @up_str_mark_shared(ptr %sv)
  call void @up_str_promote(ptr %sv, i32 %sc)
  br label %tlatch
tlatch:
  %i_n = add i64 %i, 1
  br label %tloop
done:
  ret i64 %dst_h
}

@up_g_has_nul_str = internal global i8 0

define internal i32 @up_str_cmp_nul_slow(ptr %a, ptr %b) cold noinline nounwind {
entry:
  %na = call i64 @up_str_len(ptr %a)
  %nb = call i64 @up_str_len(ptr %b)
  %a_lt = icmp ult i64 %na, %nb
  %mn = select i1 %a_lt, i64 %na, i64 %nb
  %z = icmp eq i64 %mn, 0
  br i1 %z, label %len_cmp, label %do_mem
do_mem:
  %mc = call i32 @memcmp(ptr %a, ptr %b, i64 %mn)
  %mne = icmp ne i32 %mc, 0
  br i1 %mne, label %ret_mc, label %len_cmp
ret_mc:
  ret i32 %mc
len_cmp:
  %eq = icmp eq i64 %na, %nb
  %lres = select i1 %a_lt, i32 -1, i32 1
  %fin = select i1 %eq, i32 0, i32 %lres
  ret i32 %fin
}

define internal i32 @up_str_cmp(ptr %a_in, ptr %b_in) alwaysinline nounwind {
entry:
  %az = icmp eq ptr %a_in, null
  %bz = icmp eq ptr %b_in, null
  %a = select i1 %az, ptr @.rt_str_empty, ptr %a_in
  %b = select i1 %bz, ptr @.rt_str_empty, ptr %b_in
  %same = icmp eq ptr %a, %b
  br i1 %same, label %ret0, label %fast_cmp
ret0:
  ret i32 0
fast_cmp:
  %r = call i32 @strcmp(ptr %a, ptr %b)
  %has_nul = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %has_nul_b = icmp ne i8 %has_nul, 0
  %eq0 = icmp eq i32 %r, 0
  %need_slow = and i1 %has_nul_b, %eq0
  %slow_exp = call i1 @llvm.expect.i1(i1 %need_slow, i1 false)
  br i1 %slow_exp, label %chk_nul_slow, label %ret_r
chk_nul_slow:
  %sr = call i32 @up_str_cmp_nul_slow(ptr %a, ptr %b)
  ret i32 %sr
ret_r:
  ret i32 %r
}

define internal ptr @up_int_to_str(i64 %v) {
entry:
  %buf = alloca [32 x i8], align 1
  %is_neg = icmp slt i64 %v, 0
  %neg_v = sub i64 0, %v
  %mag0 = select i1 %is_neg, i64 %neg_v, i64 %v
  br label %dloop
dloop:
  %mag = phi i64 [ %mag0, %entry ], [ %q, %dloop ]
  %pos = phi i64 [ 32, %entry ], [ %pos1, %dloop ]
  %pos1 = sub i64 %pos, 1
  %q = udiv i64 %mag, 10
  %r = urem i64 %mag, 10
  %ch64 = add i64 %r, 48
  %ch = trunc i64 %ch64 to i8
  %dp = getelementptr [32 x i8], ptr %buf, i64 0, i64 %pos1
  store i8 %ch, ptr %dp
  %more = icmp ne i64 %q, 0
  br i1 %more, label %dloop, label %chk_sign
chk_sign:
  br i1 %is_neg, label %add_sign, label %finish
add_sign:
  %pos_s = sub i64 %pos1, 1
  %sp = getelementptr [32 x i8], ptr %buf, i64 0, i64 %pos_s
  store i8 45, ptr %sp
  br label %finish
finish:
  %start = phi i64 [ %pos1, %chk_sign ], [ %pos_s, %add_sign ]
  %len = sub i64 32, %start
  %res = call ptr @up_str_alloc(i64 %len)
  %src = getelementptr [32 x i8], ptr %buf, i64 0, i64 %start
  %m = call ptr @memcpy(ptr %res, ptr %src, i64 %len)
  %endp = getelementptr i8, ptr %res, i64 %len
  store i8 0, ptr %endp
  ret ptr %res
}

define internal ptr @up_float_to_str(double %v) {
entry:
  %buf = alloca [64 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.rt_fmt_f64, double %v)
  %n64_raw = sext i32 %n to i64
  %n_neg = icmp slt i64 %n64_raw, 0
  %n64_0 = select i1 %n_neg, i64 0, i64 %n64_raw
  %n_hi = icmp sgt i64 %n64_0, 63
  %n64 = select i1 %n_hi, i64 63, i64 %n64_0
  %res = call ptr @up_str_alloc(i64 %n64)
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n64)
  %zp = getelementptr i8, ptr %res, i64 %n64
  store i8 0, ptr %zp
  ret ptr %res
}

define internal ptr @up_format_float(double %v, i64 %prec) {
entry:
  %buf = alloca [128 x i8], align 1
  %p_neg = icmp slt i64 %prec, 0
  %p0 = select i1 %p_neg, i64 0, i64 %prec
  %p_hi = icmp sgt i64 %p0, 64
  %p1 = select i1 %p_hi, i64 64, i64 %p0
  %p32 = trunc i64 %p1 to i32
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 128, ptr @.rt_fmt_fprec, i32 %p32, double %v)
  %n64_raw = sext i32 %n to i64
  %n_neg = icmp slt i64 %n64_raw, 0
  %n64_0 = select i1 %n_neg, i64 0, i64 %n64_raw
  %n_hi = icmp sgt i64 %n64_0, 127
  %n64 = select i1 %n_hi, i64 127, i64 %n64_0
  %res = call ptr @up_str_alloc(i64 %n64)
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n64)
  %zp = getelementptr i8, ptr %res, i64 %n64
  store i8 0, ptr %zp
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
  %s = call ptr @up_slot_ptr(i32 %idx)
  %di = call i32 @up_slot_desc_idx(ptr %s)
  %di64 = zext i32 %di to i64
  %desc_p = getelementptr [2048 x %UpTypeDesc], ptr @up_g_descs, i64 0, i64 %di64
  %tn_p = getelementptr %UpTypeDesc, ptr %desc_p, i32 0, i32 0
  %tn = load ptr, ptr %tn_p
  %buf = alloca [96 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 96, ptr @.rt_fmt_handle, ptr %tn, i32 %idx)
  %n64_raw = sext i32 %n to i64
  %n_neg = icmp slt i64 %n64_raw, 0
  %n64_0 = select i1 %n_neg, i64 0, i64 %n64_raw
  %n_hi = icmp sgt i64 %n64_0, 95
  %n64 = select i1 %n_hi, i64 95, i64 %n64_0
  %res = call ptr @up_str_alloc(i64 %n64)
  %m = call ptr @memcpy(ptr %res, ptr %buf, i64 %n64)
  %zp = getelementptr i8, ptr %res, i64 %n64
  store i8 0, ptr %zp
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
  br i1 %z, label %err, label %chk_ovf
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 %line, i32 %col)
  unreachable
chk_ovf:
  %is_min = icmp eq i64 %a, -9223372036854775808
  %is_m1 = icmp eq i64 %b, -1
  %ovf = and i1 %is_min, %is_m1
  br i1 %ovf, label %ret_min, label %ok
ret_min:
  ret i64 -9223372036854775808
ok:
  %r = sdiv i64 %a, %b
  ret i64 %r
}

define internal i64 @up_mod_i64(i64 %a, i64 %b, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err, label %chk_ovf
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_mod0, i32 %line, i32 %col)
  unreachable
chk_ovf:
  %is_min = icmp eq i64 %a, -9223372036854775808
  %is_m1 = icmp eq i64 %b, -1
  %ovf = and i1 %is_min, %is_m1
  br i1 %ovf, label %ret0, label %ok
ret0:
  ret i64 0
ok:
  %r = srem i64 %a, %b
  ret i64 %r
}

define internal i64 @up_floordiv_i64(i64 %a, i64 %b, i32 %line, i32 %col) inlinehint {
entry:
  %z = icmp eq i64 %b, 0
  br i1 %z, label %err, label %chk_ovf
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 %line, i32 %col)
  unreachable
chk_ovf:
  %is_min = icmp eq i64 %a, -9223372036854775808
  %is_m1 = icmp eq i64 %b, -1
  %ovf = and i1 %is_min, %is_m1
  br i1 %ovf, label %ret_min, label %ok
ret_min:
  ret i64 -9223372036854775808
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

; === Buffered fast stdout print helpers (thread-local 4 KiB buffer, zero printf overhead) ===
define internal void @up_stdout_flush() {
entry:
  %pos = load i64, ptr @up_g_stdout_pos
  %has = icmp ugt i64 %pos, 0
  br i1 %has, label %do_w, label %done
do_w:
  %w = call i64 @write(i32 1, ptr @up_g_stdout_buf, i64 %pos)
  store i64 0, ptr @up_g_stdout_pos
  br label %done
done:
  ret void
}

define internal void @up_stdout_put_byte(i8 %b) alwaysinline {
entry:
  %pos = load i64, ptr @up_g_stdout_pos
  %full = icmp uge i64 %pos, 4096
  br i1 %full, label %fl, label %st
fl:
  call void @up_stdout_flush()
  br label %st
st:
  %p2 = phi i64 [ %pos, %entry ], [ 0, %fl ]
  %dst = getelementptr [4096 x i8], ptr @up_g_stdout_buf, i64 0, i64 %p2
  store i8 %b, ptr %dst
  %p3 = add i64 %p2, 1
  store i64 %p3, ptr @up_g_stdout_pos
  ret void
}

define internal void @up_stdout_write_bytes(ptr %src, i64 %n) inlinehint {
entry:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %done, label %chk
chk:
  %pos = load i64, ptr @up_g_stdout_pos
  %end = add i64 %pos, %n
  %fits = icmp ule i64 %end, 4096
  br i1 %fits, label %copy_buf, label %overflow
overflow:
  call void @up_stdout_flush()
  %big = icmp uge i64 %n, 4096
  br i1 %big, label %direct, label %copy_zero
direct:
  %w = call i64 @write(i32 1, ptr %src, i64 %n)
  ret void
copy_zero:
  %cp0 = call ptr @memcpy(ptr @up_g_stdout_buf, ptr %src, i64 %n)
  store i64 %n, ptr @up_g_stdout_pos
  ret void
copy_buf:
  %dst = getelementptr [4096 x i8], ptr @up_g_stdout_buf, i64 0, i64 %pos
  %cp1 = call ptr @memcpy(ptr %dst, ptr %src, i64 %n)
  store i64 %end, ptr @up_g_stdout_pos
  br label %done
done:
  ret void
}

define internal void @up_print_int(i64 %v) inlinehint {
entry:
  %tmp = alloca [24 x i8], align 16
  %is_neg = icmp slt i64 %v, 0
  %neg_v = sub i64 0, %v
  %u0 = select i1 %is_neg, i64 %neg_v, i64 %v
  br label %dloop
dloop:
  %u = phi i64 [ %u0, %entry ], [ %q, %dloop ]
  %idx = phi i64 [ 24, %entry ], [ %idx1, %dloop ]
  %q = udiv i64 %u, 10
  %r = urem i64 %u, 10
  %d8 = trunc i64 %r to i8
  %ch = add i8 %d8, 48
  %idx1 = sub i64 %idx, 1
  %dp = getelementptr [24 x i8], ptr %tmp, i64 0, i64 %idx1
  store i8 %ch, ptr %dp
  %more = icmp ne i64 %q, 0
  br i1 %more, label %dloop, label %sign_chk
sign_chk:
  br i1 %is_neg, label %put_minus, label %emit
put_minus:
  %idx_m = sub i64 %idx1, 1
  %mp = getelementptr [24 x i8], ptr %tmp, i64 0, i64 %idx_m
  store i8 45, ptr %mp
  br label %emit
emit:
  %start = phi i64 [ %idx1, %sign_chk ], [ %idx_m, %put_minus ]
  %n = sub i64 24, %start
  %sp = getelementptr [24 x i8], ptr %tmp, i64 0, i64 %start
  call void @up_stdout_write_bytes(ptr %sp, i64 %n)
  ret void
}

define internal void @up_print_float(double %v) {
entry:
  %buf = alloca [64 x i8], align 16
  %n32 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.rt_fmt_f64, double %v)
  %ok = icmp sgt i32 %n32, 0
  br i1 %ok, label %do_w, label %done
do_w:
  %n64 = zext i32 %n32 to i64
  call void @up_stdout_write_bytes(ptr %buf, i64 %n64)
  br label %done
done:
  ret void
}

define internal void @up_print_bool(i8 %v) {
entry:
  %s = call ptr @up_bool_to_str(i8 %v)
  %n = call i64 @strlen(ptr %s)
  call void @up_stdout_write_bytes(ptr %s, i64 %n)
  ret void
}

define internal void @up_print_byte(i8 %v) alwaysinline {
entry:
  call void @up_stdout_put_byte(i8 %v)
  ret void
}

define internal void @up_print_str(ptr %s) inlinehint {
entry:
  %z = icmp eq ptr %s, null
  br i1 %z, label %done, label %go
go:
  %n = call i64 @up_str_len(ptr %s)
  call void @up_stdout_write_bytes(ptr %s, i64 %n)
  br label %done
done:
  ret void
}

define internal void @up_print_nil() {
entry:
  call void @up_stdout_write_bytes(ptr @.rt_str_nil, i64 3)
  ret void
}

define internal void @up_print_handle(i64 %h) {
entry:
  %s = call ptr @up_handle_to_str(i64 %h)
  %n = call i64 @strlen(ptr %s)
  call void @up_stdout_write_bytes(ptr %s, i64 %n)
  ret void
}

define internal void @up_print_space() alwaysinline {
entry:
  call void @up_stdout_put_byte(i8 32)
  ret void
}

define internal void @up_print_newline() alwaysinline {
entry:
  call void @up_stdout_put_byte(i8 10)
  %wid = load i32, ptr @up_fp_worker_id
  %is_w = icmp sge i32 %wid, 0
  br i1 %is_w, label %fl, label %done
fl:
  call void @up_stdout_flush()
  br label %done
done:
  ret void
}

