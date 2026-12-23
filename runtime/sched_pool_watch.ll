; epoll declarations live in core_runtime.ll for standalone asyncio pruning
declare ptr @signal(i32, ptr)
declare i32 @raise(i32)
declare i32 @fork()
declare i32 @pipe(ptr)
declare i32 @waitpid(i32, ptr, i32)
declare void @_exit(i32) noreturn

@.ext_sched_name  = private unnamed_addr constant [10 x i8] c"Scheduler\00", align 1
@.ext_tpool_name  = private unnamed_addr constant [9 x i8] c"FlowPool\00", align 1
@.ext_ppool_name  = private unnamed_addr constant [12 x i8] c"ProcessPool\00", align 1
@.ext_watch_name  = private unnamed_addr constant [6 x i8] c"Watch\00", align 1
@.ext_ppool_err   = private unnamed_addr constant [29 x i8] c"ProcessPool worker failed\00\00\00\00", align 1
@.ext_watch_err   = private unnamed_addr constant [38 x i8] c"Watch re-entrancy depth exceeded (64)\00", align 1
@up_g_watch_depth = internal thread_local global i32 0, align 4

; === OS Event Scheduler (Linux epoll, typeID 2147483619) ===
; Packed epoll_event on x86_64 Linux: { i32 events, i64 data } = 12 bytes
%UpEpollEvent = type <{ i32, i64 }>
%UpSched = type { i32, i32, ptr }

define internal void @up_sched_deinit(i64 %h) {
entry:
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %ep = getelementptr %UpSched, ptr %s, i32 0, i32 2
  %ev = load ptr, ptr %ep
  %has_ev = icmp ne ptr %ev, null
  br i1 %has_ev, label %free_ev, label %chk_fd
free_ev:
  call void @free(ptr %ev)
  store ptr null, ptr %ep
  br label %chk_fd
chk_fd:
  %fp = getelementptr %UpSched, ptr %s, i32 0, i32 0
  %fd = load i32, ptr %fp
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %cls, label %done
cls:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %fp
  br label %done
done:
  ret void
}

define internal i64 @up_sched_new() {
entry:
  %epfd = call i32 @epoll_create1(i32 0)
  %evbuf = call ptr @calloc(i64 64, i64 12)
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpSched, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483619, ptr @.ext_sched_name, i64 %sz, ptr @up_sched_deinit, ptr null, i32 0, i32 0)
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %p0 = getelementptr %UpSched, ptr %s, i32 0, i32 0
  %p1 = getelementptr %UpSched, ptr %s, i32 0, i32 1
  %p2 = getelementptr %UpSched, ptr %s, i32 0, i32 2
  store i32 %epfd, ptr %p0
  store i32 0, ptr %p1
  store ptr %evbuf, ptr %p2
  ret i64 %h
}

define internal i64 @up_sched_watch_ev(i64 %h, i64 %fd64, i64 %tag, i32 %mask) {
entry:
  %bad_lo = icmp slt i64 %fd64, 0
  %bad_hi = icmp sgt i64 %fd64, 2147483647
  %bad_fd = or i1 %bad_lo, %bad_hi
  br i1 %bad_fd, label %done, label %go
go:
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %epfd = load i32, ptr %s
  %ev = alloca %UpEpollEvent, align 4
  %e0 = getelementptr %UpEpollEvent, ptr %ev, i32 0, i32 0
  %e1 = getelementptr %UpEpollEvent, ptr %ev, i32 0, i32 1
  store i32 %mask, ptr %e0
  store i64 %tag, ptr %e1
  %fd = trunc i64 %fd64 to i32
  ; EPOLL_CTL_ADD = 1
  %rc = call i32 @epoll_ctl(i32 %epfd, i32 1, i32 %fd, ptr %ev)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_sched_watch_read(i64 %h, i64 %fd, i64 %tag) {
entry:
  ; EPOLLIN = 1
  %r = call i64 @up_sched_watch_ev(i64 %h, i64 %fd, i64 %tag, i32 1)
  ret i64 %r
}

define internal i64 @up_sched_watch_write(i64 %h, i64 %fd, i64 %tag) {
entry:
  ; EPOLLOUT = 4
  %r = call i64 @up_sched_watch_ev(i64 %h, i64 %fd, i64 %tag, i32 4)
  ret i64 %r
}

define internal i64 @up_sched_unwatch(i64 %h, i64 %fd64) {
entry:
  %bad_lo = icmp slt i64 %fd64, 0
  %bad_hi = icmp sgt i64 %fd64, 2147483647
  %bad_fd = or i1 %bad_lo, %bad_hi
  br i1 %bad_fd, label %done, label %go
go:
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %epfd = load i32, ptr %s
  %fd = trunc i64 %fd64 to i32
  ; EPOLL_CTL_DEL = 2
  %rc = call i32 @epoll_ctl(i32 %epfd, i32 2, i32 %fd, ptr null)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_sched_poll(i64 %h, i64 %timeout_ms) {
entry:
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %epfd = load i32, ptr %s
  %np = getelementptr %UpSched, ptr %s, i32 0, i32 1
  %ep = getelementptr %UpSched, ptr %s, i32 0, i32 2
  %evbuf = load ptr, ptr %ep
  %t_neg = icmp slt i64 %timeout_ms, -1
  %t_big = icmp sgt i64 %timeout_ms, 2147483647
  %t0 = select i1 %t_neg, i64 -1, i64 %timeout_ms
  %t1 = select i1 %t_big, i64 2147483647, i64 %t0
  %tms = trunc i64 %t1 to i32
  %n = call i32 @epoll_wait(i32 %epfd, ptr %evbuf, i32 64, i32 %tms)
  store i32 %n, ptr %np
  %n64 = sext i32 %n to i64
  ret i64 %n64
}

define internal i64 @up_sched_ready_tag(i64 %h, i64 %idx) {
entry:
  %s = call ptr @up_deref(i64 %h, i32 2147483619, i32 0, i32 0)
  %np = getelementptr %UpSched, ptr %s, i32 0, i32 1
  %n32 = load i32, ptr %np
  %n64 = sext i32 %n32 to i64
  %cap_hi = icmp sgt i64 %n64, 64
  %lim = select i1 %cap_hi, i64 64, i64 %n64
  %ok0 = icmp sge i64 %idx, 0
  %ok1 = icmp slt i64 %idx, %lim
  %ok = and i1 %ok0, %ok1
  br i1 %ok, label %do_rd, label %oob
oob:
  ret i64 0
do_rd:
  %ep = getelementptr %UpSched, ptr %s, i32 0, i32 2
  %evbuf = load ptr, ptr %ep
  %ev = getelementptr %UpEpollEvent, ptr %evbuf, i64 %idx
  %dp = getelementptr %UpEpollEvent, ptr %ev, i32 0, i32 1
  %tag = load i64, ptr %dp
  ret i64 %tag
}

; === POSIX Signals (lock-free atomic flag table) ===
@up_g_sig_flags = internal global [64 x i64] zeroinitializer, align 8

define internal void @up_sig_handler(i32 %sig) {
entry:
  %ok0 = icmp sge i32 %sig, 0
  %ok1 = icmp slt i32 %sig, 64
  %ok = and i1 %ok0, %ok1
  br i1 %ok, label %set_it, label %done
set_it:
  %s64 = zext i32 %sig to i64
  %p = getelementptr [64 x i64], ptr @up_g_sig_flags, i64 0, i64 %s64
  store atomic i64 1, ptr %p release, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_sig_hup() alwaysinline nounwind {
  ret i64 1
}
define internal i64 @up_sig_int() alwaysinline nounwind {
  ret i64 2
}
define internal i64 @up_sig_usr1() alwaysinline nounwind {
  ret i64 10
}
define internal i64 @up_sig_usr2() alwaysinline nounwind {
  ret i64 12
}
define internal i64 @up_sig_term() alwaysinline nounwind {
  ret i64 15
}

define internal i1 @up_sig_watch(i64 %sig) {
entry:
  %ok0 = icmp sgt i64 %sig, 0
  %ok1 = icmp slt i64 %sig, 64
  %in_rng = and i1 %ok0, %ok1
  br i1 %in_rng, label %do_watch, label %bad
bad:
  ret i1 false
do_watch:
  %s32 = trunc i64 %sig to i32
  %p = getelementptr [64 x i64], ptr @up_g_sig_flags, i64 0, i64 %sig
  store atomic i64 0, ptr %p release, align 8
  %prev = call ptr @signal(i32 %s32, ptr @up_sig_handler)
  %err = inttoptr i64 -1 to ptr
  %ok = icmp ne ptr %prev, %err
  ret i1 %ok
}

define internal i1 @up_sig_received(i64 %sig) {
entry:
  %ok0 = icmp sge i64 %sig, 0
  %ok1 = icmp slt i64 %sig, 64
  %in_rng = and i1 %ok0, %ok1
  br i1 %in_rng, label %do_rd, label %bad
bad:
  ret i1 false
do_rd:
  %p = getelementptr [64 x i64], ptr @up_g_sig_flags, i64 0, i64 %sig
  %v = load atomic i64, ptr %p acquire, align 8
  %r = icmp ne i64 %v, 0
  ret i1 %r
}

define internal void @up_sig_clear(i64 %sig) {
entry:
  %ok0 = icmp sge i64 %sig, 0
  %ok1 = icmp slt i64 %sig, 64
  %in_rng = and i1 %ok0, %ok1
  br i1 %in_rng, label %do_clr, label %done
do_clr:
  %p = getelementptr [64 x i64], ptr @up_g_sig_flags, i64 0, i64 %sig
  store atomic i64 0, ptr %p release, align 8
  br label %done
done:
  ret void
}

define internal i1 @up_sig_raise(i64 %sig) {
entry:
  %ok0 = icmp sgt i64 %sig, 0
  %ok1 = icmp slt i64 %sig, 64
  %in_rng = and i1 %ok0, %ok1
  br i1 %in_rng, label %do_raise, label %bad
bad:
  ret i1 false
do_raise:
  %s32 = trunc i64 %sig to i32
  %rc = call i32 @raise(i32 %s32)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_sig_wait(i64 %sig, i64 %timeout_ms) {
entry:
  %t0 = call i64 @up_time_now_ms()
  br label %loop
loop:
  %got = call i1 @up_sig_received(i64 %sig)
  br i1 %got, label %ret_t, label %chk
chk:
  %el = call i64 @up_time_since_ms(i64 %t0)
  %done = icmp sge i64 %el, %timeout_ms
  br i1 %done, label %ret_f, label %nap
nap:
  call void @up_time_sleep_ms(i64 1)
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

; === FlowPool (fixed-worker upflow pool with atomic work-stealing, typeID 2147483618) ===
%UpFlowPool = type { i64 }
; %UpTPoolJob = { ptr in_data, ptr out_data, i64 len, i64 in_esz, i64 out_esz, ptr fn_ptr, i64 next_idx, i8 is_foreach, i32 err_flag, i64 err_code, ptr err_msg, i8 out_ek }
%UpTPoolJob = type { ptr, ptr, i64, i64, i64, ptr, i64, i8, i32, i64, ptr, i8 }

define internal i64 @up_tpool_new(i64 %workers) {
entry:
  %le0 = icmp sle i64 %workers, 0
  %w0 = select i1 %le0, i64 1, i64 %workers
  %gt_max = icmp sgt i64 %w0, 256
  %w = select i1 %gt_max, i64 256, i64 %w0
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483618, ptr @.ext_tpool_name, i64 8, ptr null, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483618, i32 0, i32 0)
  store i64 %w, ptr %p
  ret i64 %h
}

define internal i64 @up_tpool_workers(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483618, i32 0, i32 0)
  %w = load i64, ptr %p
  ret i64 %w
}

define internal void @up_tpool_close(i64 %h) {
entry:
  ret void
}

define internal ptr @up_tpool_worker_fn(ptr %job) {
entry:
  %rs = call i32 @up_scope_enter()
  %idp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 0
  %odp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 1
  %lp  = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 2
  %iep = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 3
  %oep = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 4
  %fnp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 5
  %nip = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 6
  %fep = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 7
  %oekp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 11
  %in_d = load ptr, ptr %idp
  %out_d = load ptr, ptr %odp
  %n = load i64, ptr %lp
  %in_esz = load i64, ptr %iep
  %out_esz = load i64, ptr %oep
  %fn = load ptr, ptr %fnp
  %is_fe = load i8, ptr %fep
  %out_ek = load i8, ptr %oekp
  %in_b1 = icmp eq i64 %in_esz, 1
  %out_b1 = icmp eq i64 %out_esz, 1
  %out_str = icmp eq i8 %out_ek, 2
  %fe_bool = icmp ne i8 %is_fe, 0
  br label %loop
loop:
  %idx = atomicrmw add ptr %nip, i64 1 monotonic, align 8
  %done = icmp uge i64 %idx, %n
  br i1 %done, label %finish, label %body
body:
  %ioff = mul i64 %idx, %in_esz
  %ip = getelementptr i8, ptr %in_d, i64 %ioff
  br i1 %in_b1, label %ld1, label %ld8
ld1:
  %v1 = load i8, ptr %ip
  %a1 = zext i8 %v1 to i64
  br label %invoke
ld8:
  %a8 = load i64, ptr %ip
  br label %invoke
invoke:
  %arg = phi i64 [ %a1, %ld1 ], [ %a8, %ld8 ]
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %on_err, label %do_call
do_call:
  %res = call i64 %fn(i64 %arg)
  call void @up_try_pop()
  br i1 %fe_bool, label %loop, label %store_out
on_err:
  %efp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 8
  %prev_ef = atomicrmw xchg ptr %efp, i32 1 seq_cst, align 4
  %first_err = icmp eq i32 %prev_ef, 0
  %ec = load i64, ptr @up_g_exc_code
  %em = load ptr, ptr @up_g_exc_msg
  store ptr null, ptr @up_g_exc_msg
  br i1 %first_err, label %save_err, label %drop_err
save_err:
  %ecp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 9
  %emp = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 10
  store i64 %ec, ptr %ecp
  store ptr %em, ptr %emp
  br label %finish
drop_err:
  %em_nz = icmp ne ptr %em, null
  br i1 %em_nz, label %free_em, label %finish
free_em:
  call void @free(ptr %em)
  br label %finish
store_out:
  %ooff = mul i64 %idx, %out_esz
  %op = getelementptr i8, ptr %out_d, i64 %ooff
  br i1 %out_b1, label %st1, label %chk_st_str
chk_st_str:
  br i1 %out_str, label %st_str, label %st8
st_str:
  %sp_raw = inttoptr i64 %res to ptr
  %sp_null = icmp eq ptr %sp_raw, null
  br i1 %sp_null, label %st_str_null, label %st_str_dup
st_str_null:
  store i64 0, ptr %op
  br label %loop
st_str_dup:
  %slen = call i64 @up_str_len(ptr %sp_raw)
  %alloc_sz = add i64 %slen, 9
  %box = call ptr @malloc(i64 %alloc_sz)
  %box_null = icmp eq ptr %box, null
  br i1 %box_null, label %st_str_null, label %st_str_cp
st_str_cp:
  store i64 %slen, ptr %box
  %box_dat = getelementptr i8, ptr %box, i64 8
  %has_sl = icmp ugt i64 %slen, 0
  br i1 %has_sl, label %st_str_mc, label %st_str_z
st_str_mc:
  %mc_s = call ptr @memcpy(ptr %box_dat, ptr %sp_raw, i64 %slen)
  br label %st_str_z
st_str_z:
  %box_end = getelementptr i8, ptr %box_dat, i64 %slen
  store i8 0, ptr %box_end
  %box_i = ptrtoint ptr %box to i64
  store i64 %box_i, ptr %op
  br label %loop
st1:
  %t1 = trunc i64 %res to i8
  store i8 %t1, ptr %op
  br label %loop
st8:
  store i64 %res, ptr %op
  br label %loop
finish:
  call void @up_scope_exit(i32 %rs)
  call void @up_thread_cleanup()
  ret ptr null
}

define internal i64 @up_tpool_map_exec(i64 %pool_h, i64 %list_h, ptr %fn, i64 %out_esz, i8 %out_ek, i8 %is_fe) {
entry:
  %w = call i64 @up_tpool_workers(i64 %pool_h)
  %pl = call ptr @up_deref(i64 %list_h, i32 2147483647, i32 0, i32 0)
  %idp = getelementptr %UpList, ptr %pl, i32 0, i32 0
  %lp  = getelementptr %UpList, ptr %pl, i32 0, i32 1
  %iep = getelementptr %UpList, ptr %pl, i32 0, i32 3
  %in_d = load ptr, ptr %idp
  %n = load i64, ptr %lp
  %in_esz = load i64, ptr %iep
  %sc = call i32 @up_scope_current()
  %fe_b = icmp ne i8 %is_fe, 0
  %out_cnt = select i1 %fe_b, i64 0, i64 %n
  %out_h = call i64 @up_list_new(i32 %sc, i64 %out_cnt, i64 %out_esz, i8 %out_ek, i32 0, i32 0)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_out, label %run
run:
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %out_d = load ptr, ptr %po
  %job = alloca %UpTPoolJob, align 8
  %j0 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 0
  %j1 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 1
  %j2 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 2
  %j3 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 3
  %j4 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 4
  %j5 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 5
  %j6 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 6
  %j7 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 7
  %j8 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 8
  %j9 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 9
  %j10 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 10
  %j11 = getelementptr %UpTPoolJob, ptr %job, i32 0, i32 11
  store ptr %in_d, ptr %j0
  store ptr %out_d, ptr %j1
  store i64 %n, ptr %j2
  store i64 %in_esz, ptr %j3
  store i64 %out_esz, ptr %j4
  store ptr %fn, ptr %j5
  store i64 0, ptr %j6
  store i8 %is_fe, ptr %j7
  store i32 0, ptr %j8
  store i64 0, ptr %j9
  store ptr null, ptr %j10
  store i8 %out_ek, ptr %j11
  %lt = icmp ult i64 %w, %n
  %nw = select i1 %lt, i64 %w, i64 %n
  %tids = call ptr @calloc(i64 %nw, i64 8)
  br label %spawn_loop
spawn_loop:
  %si = phi i64 [ 0, %run ], [ %si_n, %spawn_next ]
  %sdone = icmp uge i64 %si, %nw
  br i1 %sdone, label %join_loop, label %spawn_body
spawn_body:
  %tp = getelementptr i64, ptr %tids, i64 %si
  %rc = call i32 @pthread_create(ptr %tp, ptr null, ptr @up_tpool_worker_fn, ptr %job)
  %cr_fail = icmp ne i32 %rc, 0
  br i1 %cr_fail, label %spawn_zero, label %spawn_next
spawn_zero:
  store i64 0, ptr %tp
  br label %spawn_next
spawn_next:
  %si_n = add i64 %si, 1
  br label %spawn_loop
join_loop:
  %ji = phi i64 [ 0, %spawn_loop ], [ %ji_n, %join_next ]
  %jdone = icmp uge i64 %ji, %nw
  br i1 %jdone, label %cleanup, label %join_body
join_body:
  %jp = getelementptr i64, ptr %tids, i64 %ji
  %tid = load i64, ptr %jp
  %tid_ok = icmp ne i64 %tid, 0
  br i1 %tid_ok, label %do_join, label %join_next
do_join:
  %jrc = call i32 @pthread_join(i64 %tid, ptr null)
  br label %join_next
join_next:
  %ji_n = add i64 %ji, 1
  br label %join_loop
cleanup:
  call void @free(ptr %tids)
  %need_adopt_str = icmp eq i8 %out_ek, 2
  %not_fe = icmp eq i8 %is_fe, 0
  %do_adopt = and i1 %need_adopt_str, %not_fe
  br i1 %do_adopt, label %adopt_loop, label %chk_err
adopt_loop:
  %ai = phi i64 [ 0, %cleanup ], [ %ai_n, %adopt_next ]
  %adone = icmp uge i64 %ai, %n
  br i1 %adone, label %chk_err, label %adopt_body
adopt_body:
  %ap = getelementptr i64, ptr %out_d, i64 %ai
  %raw_box_i = load i64, ptr %ap
  %has_box = icmp ne i64 %raw_box_i, 0
  br i1 %has_box, label %adopt_copy, label %adopt_emp
adopt_copy:
  %raw_box = inttoptr i64 %raw_box_i to ptr
  %blen = load i64, ptr %raw_box
  %bdat = getelementptr i8, ptr %raw_box, i64 8
  %adopted = call ptr @up_str_copy_scope(ptr %bdat, i64 %blen)
  call void @free(ptr %raw_box)
  %ad_i = ptrtoint ptr %adopted to i64
  store i64 %ad_i, ptr %ap
  br label %adopt_next
adopt_emp:
  %emp_s = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  %emp_i = ptrtoint ptr %emp_s to i64
  store i64 %emp_i, ptr %ap
  br label %adopt_next
adopt_next:
  %ai_n = add i64 %ai, 1
  br label %adopt_loop
chk_err:
  %had_ef = load i32, ptr %j8
  %has_err = icmp ne i32 %had_ef, 0
  br i1 %has_err, label %rethrow_worker, label %ret_out
rethrow_worker:
  %wec = load i64, ptr %j9
  %wem = load ptr, ptr %j10
  %wem_null = icmp eq ptr %wem, null
  %wmsg_src = select i1 %wem_null, ptr @.rt_str_empty, ptr %wem
  %wmsg_len = call i64 @strlen(ptr %wmsg_src)
  %wmsg_cp = call ptr @up_str_copy_scope(ptr %wmsg_src, i64 %wmsg_len)
  br i1 %wem_null, label %do_wthrow, label %free_wem
free_wem:
  call void @free(ptr %wem)
  br label %do_wthrow
do_wthrow:
  call void @up_throw_code_msg(i64 %wec, ptr %wmsg_cp, i32 0, i32 0)
  unreachable
ret_out:
  ret i64 %out_h
}

; === ProcessPool (real OS multi-processing via fork + pipe + waitpid, typeID 2147483617) ===
define internal i64 @up_ppool_new(i64 %workers) {
entry:
  %le0 = icmp sle i64 %workers, 0
  %w0 = select i1 %le0, i64 1, i64 %workers
  %gt_max = icmp sgt i64 %w0, 64
  %w = select i1 %gt_max, i64 64, i64 %w0
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483617, ptr @.ext_ppool_name, i64 8, ptr null, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483617, i32 0, i32 0)
  store i64 %w, ptr %p
  ret i64 %h
}

define internal i64 @up_ppool_workers(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483617, i32 0, i32 0)
  %w = load i64, ptr %p
  ret i64 %w
}

define internal void @up_ppool_close(i64 %h) {
entry:
  ret void
}

define internal i64 @up_ppool_map_exec(i64 %pool_h, i64 %list_h, ptr %fn, i64 %out_esz, i8 %out_ek) {
entry:
  %w = call i64 @up_ppool_workers(i64 %pool_h)
  %pl = call ptr @up_deref(i64 %list_h, i32 2147483647, i32 0, i32 0)
  %idp = getelementptr %UpList, ptr %pl, i32 0, i32 0
  %lp  = getelementptr %UpList, ptr %pl, i32 0, i32 1
  %iep = getelementptr %UpList, ptr %pl, i32 0, i32 3
  %in_d = load ptr, ptr %idp
  %n = load i64, ptr %lp
  %in_esz = load i64, ptr %iep
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 %out_esz, i8 %out_ek, i32 0, i32 0)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_out, label %run
run:
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %out_d = load ptr, ptr %po
  %lt = icmp ult i64 %w, %n
  %nw = select i1 %lt, i64 %w, i64 %n
  %pids = call ptr @calloc(i64 %nw, i64 4)
  %rfds = call ptr @calloc(i64 %nw, i64 4)
  %pfd = alloca [2 x i32], align 4
  %slot = alloca i64, align 8
  %rbuf = alloca i64, align 8
  %in_b1 = icmp eq i64 %in_esz, 1
  %out_b1 = icmp eq i64 %out_esz, 1
  %fl = call i32 @fflush(ptr null)
  br label %fork_loop
fork_loop:
  %wi = phi i64 [ 0, %run ], [ %wi_n, %parent_next ]
  %fdone = icmp uge i64 %wi, %nw
  br i1 %fdone, label %collect_loop, label %fork_body
fork_body:
  %prc = call i32 @pipe(ptr %pfd)
  %pbad = icmp slt i32 %prc, 0
  br i1 %pbad, label %parent_fail, label %do_fork
do_fork:
  %rfd_p = getelementptr [2 x i32], ptr %pfd, i64 0, i64 0
  %wfd_p = getelementptr [2 x i32], ptr %pfd, i64 0, i64 1
  %rfd = load i32, ptr %rfd_p
  %wfd = load i32, ptr %wfd_p
  %pid = call i32 @fork()
  %fbad = icmp slt i32 %pid, 0
  br i1 %fbad, label %fork_fail, label %fork_ok
fork_fail:
  %cfr = call i32 @close(i32 %rfd)
  %cfw = call i32 @close(i32 %wfd)
  br label %parent_fail
parent_fail:
  %pp_f = getelementptr i32, ptr %pids, i64 %wi
  %rp_f = getelementptr i32, ptr %rfds, i64 %wi
  store i32 -1, ptr %pp_f
  store i32 -1, ptr %rp_f
  br label %parent_next
fork_ok:
  %is_child = icmp eq i32 %pid, 0
  br i1 %is_child, label %child_run, label %parent_rec
child_run:
  %cr = call i32 @close(i32 %rfd)
  br label %close_prev_rfds
close_prev_rfds:
  %pi_c = phi i64 [ 0, %child_run ], [ %pi_cn, %close_prev_step ]
  %pi_done = icmp uge i64 %pi_c, %wi
  br i1 %pi_done, label %child_calc, label %close_prev_step
close_prev_step:
  %prp = getelementptr i32, ptr %rfds, i64 %pi_c
  %prfd = load i32, ptr %prp
  %pr_ok = icmp sge i32 %prfd, 0
  br i1 %pr_ok, label %close_prev_do, label %close_prev_next
close_prev_do:
  %cprev = call i32 @close(i32 %prfd)
  br label %close_prev_next
close_prev_next:
  %pi_cn = add i64 %pi_c, 1
  br label %close_prev_rfds
child_calc:
  %s0 = mul i64 %wi, %n
  %start = udiv i64 %s0, %nw
  %wi1 = add i64 %wi, 1
  %e0 = mul i64 %wi1, %n
  %end_i = udiv i64 %e0, %nw
  br label %cloop
cloop:
  %ci = phi i64 [ %start, %child_calc ], [ %ci_n, %cwrite ]
  %cdone = icmp uge i64 %ci, %end_i
  br i1 %cdone, label %cexit, label %cbody
cbody:
  %ioff = mul i64 %ci, %in_esz
  %ip = getelementptr i8, ptr %in_d, i64 %ioff
  br i1 %in_b1, label %cld1, label %cld8
cld1:
  %cv1 = load i8, ptr %ip
  %ca1 = zext i8 %cv1 to i64
  br label %cwrite
cld8:
  %ca8 = load i64, ptr %ip
  br label %cwrite
cwrite:
  %carg = phi i64 [ %ca1, %cld1 ], [ %ca8, %cld8 ]
  %cres = call i64 %fn(i64 %carg)
  store i64 %cres, ptr %slot
  %wn = call i64 @write(i32 %wfd, ptr %slot, i64 8)
  %ci_n = add i64 %ci, 1
  br label %cloop
cexit:
  %cw = call i32 @close(i32 %wfd)
  call void @_exit(i32 0)
  unreachable
parent_rec:
  %cw2 = call i32 @close(i32 %wfd)
  %pp = getelementptr i32, ptr %pids, i64 %wi
  %rp = getelementptr i32, ptr %rfds, i64 %wi
  store i32 %pid, ptr %pp
  store i32 %rfd, ptr %rp
  br label %parent_next
parent_next:
  %wi_n = add i64 %wi, 1
  br label %fork_loop
collect_loop:
  %ki = phi i64 [ 0, %fork_loop ], [ %ki_n, %collect_done ]
  %kerr = phi i1 [ false, %fork_loop ], [ %kerr_n, %collect_done ]
  %kdone = icmp uge i64 %ki, %nw
  br i1 %kdone, label %cleanup, label %collect_body
collect_body:
  %ks0 = mul i64 %ki, %n
  %kstart = udiv i64 %ks0, %nw
  %ki1 = add i64 %ki, 1
  %ke0 = mul i64 %ki1, %n
  %kend = udiv i64 %ke0, %nw
  %krp = getelementptr i32, ptr %rfds, i64 %ki
  %krfd = load i32, ptr %krp
  %krfd_bad = icmp slt i32 %krfd, 0
  br i1 %krfd_bad, label %collect_skip_err, label %rloop
collect_skip_err:
  br label %collect_done
rloop:
  %ri = phi i64 [ %kstart, %collect_body ], [ %ri_n, %rlatch ]
  %rerr = phi i1 [ %kerr, %collect_body ], [ %rerr_n, %rlatch ]
  %rdone = icmp uge i64 %ri, %kend
  br i1 %rdone, label %collect_done, label %rbody
rbody:
  store i64 0, ptr %rbuf
  br label %rfill
rfill:
  %roff = phi i64 [ 0, %rbody ], [ %roff_n, %rfill_adv ]
  %rdone8 = icmp uge i64 %roff, 8
  br i1 %rdone8, label %rfill_ok, label %rfill_step
rfill_step:
  %rp_cur = getelementptr i8, ptr %rbuf, i64 %roff
  %rrem = sub i64 8, %roff
  %rn = call i64 @read(i32 %krfd, ptr %rp_cur, i64 %rrem)
  %rn_pos = icmp sgt i64 %rn, 0
  br i1 %rn_pos, label %rfill_adv, label %rfill_fail
rfill_adv:
  %roff_n = add i64 %roff, %rn
  br label %rfill
rfill_ok:
  br label %rfill_merge
rfill_fail:
  br label %rfill_merge
rfill_merge:
  %short_r = phi i1 [ false, %rfill_ok ], [ true, %rfill_fail ]
  %rerr_n = or i1 %rerr, %short_r
  %val = load i64, ptr %rbuf
  %ooff = mul i64 %ri, %out_esz
  %op = getelementptr i8, ptr %out_d, i64 %ooff
  br i1 %out_b1, label %rst1, label %rst8
rst1:
  %tb = trunc i64 %val to i8
  store i8 %tb, ptr %op
  br label %rlatch
rst8:
  store i64 %val, ptr %op
  br label %rlatch
rlatch:
  %ri_n = add i64 %ri, 1
  br label %rloop
collect_done:
  %kerr_n = phi i1 [ true, %collect_skip_err ], [ %rerr, %rloop ]
  %krfd_ok = icmp sge i32 %krfd, 0
  br i1 %krfd_ok, label %close_krfd, label %chk_wait
close_krfd:
  %cr2 = call i32 @close(i32 %krfd)
  br label %chk_wait
chk_wait:
  %kpp = getelementptr i32, ptr %pids, i64 %ki
  %kpid = load i32, ptr %kpp
  %kpid_ok = icmp sgt i32 %kpid, 0
  br i1 %kpid_ok, label %do_wait, label %collect_next
do_wait:
  %wp = call i32 @waitpid(i32 %kpid, ptr null, i32 0)
  br label %collect_next
collect_next:
  %ki_n = add i64 %ki, 1
  br label %collect_loop
cleanup:
  call void @free(ptr %pids)
  call void @free(ptr %rfds)
  br i1 %kerr, label %ppool_throw, label %ret_out
ppool_throw:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_ppool_err, i32 0, i32 0)
  unreachable
ret_out:
  ret i64 %out_h
}

; === Reactive Primitive Watch Cell (typeID 2147483616) ===
; %UpWatchSub = { ptr fn_ptr, i8 arity }
; %UpWatch    = { i64 val_bits, ptr subs, i64 len, i64 cap, i8 val_kind }
%UpWatchSub = type { ptr, i8 }
%UpWatch    = type { i64, ptr, i64, i64, i8 }

define internal void @up_watch_deinit(i64 %h) {
entry:
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %sp = getelementptr %UpWatch, ptr %w, i32 0, i32 1
  %subs = load ptr, ptr %sp
  call void @free(ptr %subs)
  store ptr null, ptr %sp
  ret void
}

define internal i64 @up_watch_new(i64 %init_bits, i8 %val_kind) {
entry:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpWatch, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483616, ptr @.ext_watch_name, i64 %sz, ptr @up_watch_deinit, ptr null, i32 0, i32 0)
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %p0 = getelementptr %UpWatch, ptr %w, i32 0, i32 0
  %p1 = getelementptr %UpWatch, ptr %w, i32 0, i32 1
  %p2 = getelementptr %UpWatch, ptr %w, i32 0, i32 2
  %p3 = getelementptr %UpWatch, ptr %w, i32 0, i32 3
  %p4 = getelementptr %UpWatch, ptr %w, i32 0, i32 4
  store i64 %init_bits, ptr %p0
  store ptr null, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  store i8 %val_kind, ptr %p4
  ret i64 %h
}

define internal i64 @up_watch_get(i64 %h) inlinehint {
entry:
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %v = load i64, ptr %w
  ret i64 %v
}

define internal void @up_watch_set(i64 %h, i64 %new_bits) {
entry:
  %wd0 = load i32, ptr @up_g_watch_depth
  %wd_ov = icmp sge i32 %wd0, 64
  br i1 %wd_ov, label %wd_err, label %wd_ok
wd_err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_watch_err, i32 0, i32 0)
  unreachable
wd_ok:
  %wd1 = add i32 %wd0, 1
  store i32 %wd1, ptr @up_g_watch_depth
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %old = load i64, ptr %w
  store i64 %new_bits, ptr %w
  %sp = getelementptr %UpWatch, ptr %w, i32 0, i32 1
  %lp = getelementptr %UpWatch, ptr %w, i32 0, i32 2
  %n_init = load i64, ptr %lp
  br label %loop
loop:
  %i = phi i64 [ 0, %wd_ok ], [ %i_n, %latch ]
  %alive = call i1 @up_is_alive(i64 %h)
  br i1 %alive, label %recheck, label %done
recheck:
  %w_cur = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %sp_cur = getelementptr %UpWatch, ptr %w_cur, i32 0, i32 1
  %lp_cur = getelementptr %UpWatch, ptr %w_cur, i32 0, i32 2
  %cur_n = load i64, ptr %lp_cur
  %lim = select i1 false, i64 %n_init, i64 %cur_n
  %min_cond = icmp ult i64 %n_init, %cur_n
  %eff_n = select i1 %min_cond, i64 %n_init, i64 %lim
  %end = icmp uge i64 %i, %eff_n
  br i1 %end, label %done, label %body
body:
  %subs = load ptr, ptr %sp_cur
  %snull = icmp eq ptr %subs, null
  br i1 %snull, label %done, label %dispatch
dispatch:
  %ent = getelementptr %UpWatchSub, ptr %subs, i64 %i
  %fp = getelementptr %UpWatchSub, ptr %ent, i32 0, i32 0
  %ap = getelementptr %UpWatchSub, ptr %ent, i32 0, i32 1
  %fn = load ptr, ptr %fp
  %ar = load i8, ptr %ap
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %sub_err, label %do_sub
do_sub:
  %is2 = icmp eq i8 %ar, 2
  br i1 %is2, label %call2, label %call1
call1:
  call void %fn(i64 %new_bits)
  call void @up_try_pop()
  br label %latch
call2:
  call void %fn(i64 %old, i64 %new_bits)
  call void @up_try_pop()
  br label %latch
sub_err:
  store i32 %wd0, ptr @up_g_watch_depth
  call void @up_exc_rethrow(i32 0, i32 0)
  unreachable
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  store i32 %wd0, ptr @up_g_watch_depth
  ret void
}

define internal void @up_watch_sub(i64 %h, ptr %fn, i8 %arity) {
entry:
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %sp = getelementptr %UpWatch, ptr %w, i32 0, i32 1
  %lp = getelementptr %UpWatch, ptr %w, i32 0, i32 2
  %cp = getelementptr %UpWatch, ptr %w, i32 0, i32 3
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %ins
grow:
  %zcap = icmp eq i64 %cap, 0
  %c2 = shl i64 %cap, 1
  %ncap = select i1 %zcap, i64 4, i64 %c2
  %eszp = getelementptr %UpWatchSub, ptr null, i32 1
  %esz = ptrtoint ptr %eszp to i64
  %nbytes = mul i64 %ncap, %esz
  %old_s = load ptr, ptr %sp
  %new_s = call ptr @realloc(ptr %old_s, i64 %nbytes)
  %alloc_fail = icmp eq ptr %new_s, null
  br i1 %alloc_fail, label %oom_ret, label %grow_ok
oom_ret:
  ret void
grow_ok:
  store ptr %new_s, ptr %sp
  store i64 %ncap, ptr %cp
  br label %ins
ins:
  %subs = load ptr, ptr %sp
  %ent = getelementptr %UpWatchSub, ptr %subs, i64 %len
  %fp = getelementptr %UpWatchSub, ptr %ent, i32 0, i32 0
  %ap = getelementptr %UpWatchSub, ptr %ent, i32 0, i32 1
  store ptr %fn, ptr %fp
  store i8 %arity, ptr %ap
  %len1 = add i64 %len, 1
  store i64 %len1, ptr %lp
  ret void
}

define internal void @up_watch_clear(i64 %h) {
entry:
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %lp = getelementptr %UpWatch, ptr %w, i32 0, i32 2
  store i64 0, ptr %lp
  ret void
}

define internal i64 @up_watch_count(i64 %h) {
entry:
  %w = call ptr @up_deref(i64 %h, i32 2147483616, i32 0, i32 0)
  %lp = getelementptr %UpWatch, ptr %w, i32 0, i32 2
  %n = load i64, ptr %lp
  ret i64 %n
}

