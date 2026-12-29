; === Additional POSIX / Linux OS declarations ===
declare i64 @syscall(i64, ...)
declare i32 @open(ptr, i32, ...)
declare i64 @read(i32, ptr, i64)
declare i64 @lseek(i32, i64, i32)
declare i32 @close(i32)
declare i32 @unlink(ptr)
declare i64 @sendfile(i32, i32, ptr, i64)
declare ptr @mmap(ptr, i64, i32, i32, i32, i64)
declare i32 @munmap(ptr, i64)
declare i32 @pthread_mutex_init(ptr, ptr)
declare i32 @pthread_mutex_trylock(ptr)
declare i32 @pthread_mutex_destroy(ptr)
declare i32 @pthread_cond_init(ptr, ptr)
declare i32 @pthread_cond_destroy(ptr)
declare i32 @usleep(i32)
declare i64 @sysconf(i32)
declare i32 @socket(i32, i32, i32)
declare i32 @setsockopt(i32, i32, i32, ptr, i32)
declare i32 @bind(i32, ptr, i32)
declare i32 @listen(i32, i32)
declare i32 @accept(i32, ptr, ptr)
declare i32 @connect(i32, ptr, i32)
declare i64 @recv(i32, ptr, i64, i32)
declare i64 @send(i32, ptr, i64, i32)
declare i32 @getsockname(i32, ptr, ptr)
declare i32 @inet_pton(i32, ptr, ptr)
declare i16 @htons(i16)
declare i16 @ntohs(i16)
declare ptr @strstr(ptr, ptr)
declare ptr @strchr(ptr, i32)
declare i32 @atoi(ptr)

; === Systems struct layouts ===
%UpFdBox = type { i32 }
; UpIoRing: { fd, sq_ring, sq_sz, cq_ring, cq_sz, sqes, sqes_sz, sq_tail_off, sq_mask_off, sq_array_off, cq_head_off, cq_tail_off, cq_mask_off, cq_cqes_off, pending, last_res, read_buf, read_buf_cap }
%UpIoRing = type { i32, ptr, i64, ptr, i64, ptr, i64, i32, i32, i32, i32, i32, i32, i32, i32, i64, ptr, i64 }
; UpSockAddrIn: { sin_family, sin_port, sin_addr, zero }
%UpSockAddrIn = type { i16, i16, i32, i64 }
; UpHttpReq: { fd, method, path, body, status, headers }
%UpHttpReq = type { i32, ptr, ptr, ptr, i64, ptr }
; UpHttpRes: { status, body }
%UpHttpRes = type { i64, ptr, i64, ptr }
; UpChan: { mutex[64], not_empty[64], not_full[64], buf, cap, head, tail, count, closed, refcnt }
%UpChan = type { [64 x i8], [64 x i8], [64 x i8], ptr, i64, i64, i64, i64, i8, i64 }
; UpTypeMeta: { type_id, name, kind, size, field_count, field_names, field_types, method_count, method_names }
%UpTypeMeta = type { i32, ptr, ptr, i64, i64, ptr, ptr, i64, ptr }

@.sys_type_chan     = private unnamed_addr constant [5 x i8] c"Pipe\00", align 1
@.sys_type_atomic   = private unnamed_addr constant [7 x i8] c"Atomic\00", align 1
@.sys_type_lock     = private unnamed_addr constant [5 x i8] c"Lock\00", align 1
@.sys_type_file     = private unnamed_addr constant [5 x i8] c"File\00", align 1
@.sys_type_uring    = private unnamed_addr constant [7 x i8] c"IoRing\00", align 1
@.sys_type_tcpl     = private unnamed_addr constant [12 x i8] c"TcpListener\00", align 1
@.sys_type_tcps     = private unnamed_addr constant [10 x i8] c"TcpStream\00", align 1
@.sys_type_httpsrv  = private unnamed_addr constant [11 x i8] c"HttpServer\00", align 1
@.sys_type_httpreq  = private unnamed_addr constant [12 x i8] c"HttpRequest\00", align 1
@.sys_type_httpres  = private unnamed_addr constant [13 x i8] c"HttpResponse\00", align 1

@.sys_err_open      = private unnamed_addr constant [20 x i8] c"failed to open file\00", align 1
@.sys_err_uring     = private unnamed_addr constant [22 x i8] c"io_uring_setup failed\00", align 1
@.sys_err_uring_closed = private unnamed_addr constant [16 x i8] c"io_uring closed\00", align 1
@.sys_err_uring_full   = private unnamed_addr constant [17 x i8] c"io_uring SQ full\00", align 1
@.sys_err_uring_busy   = private unnamed_addr constant [26 x i8] c"io_uring read buffer busy\00", align 1
@.sys_err_nul_path     = private unnamed_addr constant [32 x i8] c"invalid path: embedded NUL byte\00", align 1
@.sys_err_sock      = private unnamed_addr constant [23 x i8] c"socket creation failed\00", align 1
@.sys_err_bind      = private unnamed_addr constant [19 x i8] c"socket bind failed\00", align 1
@.sys_err_conn      = private unnamed_addr constant [22 x i8] c"socket connect failed\00", align 1
@.sys_err_accept    = private unnamed_addr constant [21 x i8] c"socket accept failed\00", align 1
@.sys_err_simd_lane = private unnamed_addr constant [29 x i8] c"Simd lane index must be 0..3\00", align 1

@.http_crlf2        = private unnamed_addr constant [5 x i8] c"\0D\0A\0D\0A\00", align 1
@.http_fmt_get      = private unnamed_addr constant [49 x i8] c"GET %s HTTP/1.1\0D\0AHost: %s\0D\0AConnection: close\0D\0A\0D\0A\00", align 1
@.http_fmt_post     = private unnamed_addr constant [74 x i8] c"POST %s HTTP/1.1\0D\0AHost: %s\0D\0AContent-Length: %lld\0D\0AConnection: close\0D\0A\0D\0A%s\00", align 1
@.http_fmt_resp     = private unnamed_addr constant [64 x i8] c"HTTP/1.1 %lld OK\0D\0A%sContent-Length: %lld\0D\0AConnection: close\0D\0A\0D\0A\00", align 1
@.http_fmt_hdr      = private unnamed_addr constant [11 x i8] c"%s%s: %s\0D\0A\00", align 1

; =====================================================================
; 1. Simd (<4 x double> hardware AVX/SSE vector operations)
; =====================================================================
define internal <4 x double> @up_simd_make(double %a, double %b, double %c, double %d) alwaysinline nounwind {
entry:
  %v0 = insertelement <4 x double> undef, double %a, i32 0
  %v1 = insertelement <4 x double> %v0, double %b, i32 1
  %v2 = insertelement <4 x double> %v1, double %c, i32 2
  %v3 = insertelement <4 x double> %v2, double %d, i32 3
  ret <4 x double> %v3
}

define internal <4 x double> @up_simd_splat(double %x) alwaysinline nounwind {
entry:
  %v0 = insertelement <4 x double> undef, double %x, i32 0
  %v = shufflevector <4 x double> %v0, <4 x double> undef, <4 x i32> zeroinitializer
  ret <4 x double> %v
}

define internal <4 x double> @up_simd_add(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %r = fadd <4 x double> %a, %b
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_sub(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %r = fsub <4 x double> %a, %b
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_mul(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %r = fmul <4 x double> %a, %b
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_div(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %r = fdiv <4 x double> %a, %b
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_scale(<4 x double> %a, double %s) alwaysinline nounwind {
entry:
  %sv = call <4 x double> @up_simd_splat(double %s)
  %r = fmul <4 x double> %a, %sv
  ret <4 x double> %r
}

define internal double @up_simd_sum(<4 x double> %v) alwaysinline nounwind {
entry:
  %e0 = extractelement <4 x double> %v, i32 0
  %e1 = extractelement <4 x double> %v, i32 1
  %e2 = extractelement <4 x double> %v, i32 2
  %e3 = extractelement <4 x double> %v, i32 3
  %s0 = fadd double %e0, %e1
  %s1 = fadd double %e2, %e3
  %r = fadd double %s0, %s1
  ret double %r
}

define internal double @up_simd_dot(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %p = fmul <4 x double> %a, %b
  %r = call double @up_simd_sum(<4 x double> %p)
  ret double %r
}

define internal double @up_simd_lane(<4 x double> %v, i64 %idx) inlinehint {
entry:
  %oob = icmp uge i64 %idx, 4
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.sys_err_simd_lane, i32 0, i32 0)
  unreachable
ok:
  %i32 = trunc i64 %idx to i32
  %r = extractelement <4 x double> %v, i32 %i32
  ret double %r
}

; =====================================================================
; 2. Atomic (process-shared lock-free i64 using native LLVM atomicrmw/cmpxchg)
; =====================================================================
define internal ptr @up_atomic_new(i64 %init_val) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483638, ptr @.sys_type_atomic, i64 8, ptr null, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483638, i32 0, i32 0)
  store atomic i64 %init_val, ptr %p seq_cst, align 8
  ret ptr %p
}

define internal i64 @up_atomic_load(ptr %p) alwaysinline nounwind {
entry:
  %v = load atomic i64, ptr %p seq_cst, align 8
  ret i64 %v
}

define internal ptr @up_atomic_store(ptr %p, i64 %v) alwaysinline nounwind {
entry:
  store atomic i64 %v, ptr %p seq_cst, align 8
  ret ptr %p
}

define internal ptr @up_atomic_add(ptr %p, i64 %delta) alwaysinline nounwind {
entry:
  %old = atomicrmw add ptr %p, i64 %delta seq_cst, align 8
  ret ptr %p
}

define internal ptr @up_atomic_sub(ptr %p, i64 %delta) alwaysinline nounwind {
entry:
  %old = atomicrmw sub ptr %p, i64 %delta seq_cst, align 8
  ret ptr %p
}

define internal i64 @up_atomic_swap(ptr %p, i64 %v) alwaysinline nounwind {
entry:
  %old = atomicrmw xchg ptr %p, i64 %v seq_cst, align 8
  ret i64 %old
}

define internal i1 @up_atomic_cas(ptr %p, i64 %expected, i64 %desired) alwaysinline nounwind {
entry:
  %res = cmpxchg ptr %p, i64 %expected, i64 %desired seq_cst seq_cst, align 8
  %ok = extractvalue { i64, i1 } %res, 1
  ret i1 %ok
}

define internal i64 @up_atomic_inc(ptr %p) alwaysinline nounwind {
entry:
  %old = atomicrmw add ptr %p, i64 1 seq_cst, align 8
  %nv = add i64 %old, 1
  ret i64 %nv
}

define internal i64 @up_atomic_dec(ptr %p) alwaysinline nounwind {
entry:
  %old = atomicrmw sub ptr %p, i64 1 seq_cst, align 8
  %nv = sub i64 %old, 1
  ret i64 %nv
}

define internal ptr @up_atomic_and(ptr %p, i64 %mask) alwaysinline nounwind {
entry:
  %old = atomicrmw and ptr %p, i64 %mask seq_cst, align 8
  ret ptr %p
}

define internal ptr @up_atomic_or(ptr %p, i64 %mask) alwaysinline nounwind {
entry:
  %old = atomicrmw or ptr %p, i64 %mask seq_cst, align 8
  ret ptr %p
}

define internal ptr @up_atomic_xor(ptr %p, i64 %mask) alwaysinline nounwind {
entry:
  %old = atomicrmw xor ptr %p, i64 %mask seq_cst, align 8
  ret ptr %p
}

define internal i64 @up_atomic_min(ptr %p, i64 %v) alwaysinline nounwind {
entry:
  %old = atomicrmw min ptr %p, i64 %v seq_cst, align 8
  ret i64 %old
}

define internal i64 @up_atomic_max(ptr %p, i64 %v) alwaysinline nounwind {
entry:
  %old = atomicrmw max ptr %p, i64 %v seq_cst, align 8
  ret i64 %old
}

; =====================================================================
; 3. Lock (process-shared pthread_mutex_t, auto-destroyed on scope exit)
; =====================================================================
define internal void @up_lock_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483639, i32 0, i32 0)
  %rc = call i32 @pthread_mutex_destroy(ptr %p)
  ret void
}

define internal ptr @up_lock_new() {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483639, ptr @.sys_type_lock, i64 64, ptr @up_lock_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483639, i32 0, i32 0)
  %rc = call i32 @pthread_mutex_init(ptr %p, ptr null)
  ret ptr %p
}

define internal ptr @up_lock_acquire(ptr %p) inlinehint {
entry:
  %rc = call i32 @pthread_mutex_lock(ptr %p)
  ret ptr %p
}

define internal ptr @up_lock_release(ptr %p) inlinehint {
entry:
  %rc = call i32 @pthread_mutex_unlock(ptr %p)
  ret ptr %p
}

define internal i1 @up_lock_try(ptr %p) inlinehint {
entry:
  %rc = call i32 @pthread_mutex_trylock(ptr %p)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

; =====================================================================
; 4. File I/O + Kernel Zero-Copy sendfile(2)
; =====================================================================
define internal void @up_fd_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 0, i32 0, i32 0)
  %fdp = getelementptr %UpFdBox, ptr %p, i32 0, i32 0
  %fd = load i32, ptr %fdp
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %do_close, label %done
do_close:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  br label %done
done:
  ret void
}

@.sys_err_write = private unnamed_addr constant [18 x i8] c"file write failed\00", align 1

define internal i64 @up_file_open(ptr %path, ptr %mode) {
entry:
  %c0 = load i8, ptr %mode
  %m_empty = icmp eq i8 %c0, 0
  br i1 %m_empty, label %err, label %load_c1
load_c1:
  %p1 = getelementptr i8, ptr %mode, i64 1
  %c1 = load i8, ptr %p1
  %is_w = icmp eq i8 %c0, 119 ; 'w'
  %is_a = icmp eq i8 %c0, 97  ; 'a'
  %is_r = icmp eq i8 %c0, 114 ; 'r'
  %v0 = or i1 %is_r, %is_w
  %v_mode = or i1 %v0, %is_a
  br i1 %v_mode, label %chk_c1, label %err
chk_c1:
  %c1_0 = icmp eq i8 %c1, 0
  br i1 %c1_0, label %mode_ok, label %chk_c1_nz
chk_c1_nz:
  %p2 = getelementptr i8, ptr %mode, i64 2
  %c2 = load i8, ptr %p2
  %c1_b = icmp eq i8 %c1, 98   ; 'b'
  %c1_p = icmp eq i8 %c1, 43   ; '+'
  %c1_w = icmp eq i8 %c1, 119  ; 'w'
  %c1_rw_ok = and i1 %is_r, %c1_w
  %c1_v0 = or i1 %c1_b, %c1_p
  %c1_v = or i1 %c1_v0, %c1_rw_ok
  br i1 %c1_v, label %chk_c2, label %err
chk_c2:
  %c2_0 = icmp eq i8 %c2, 0
  br i1 %c2_0, label %mode_ok, label %chk_c2_b
chk_c2_b:
  %c2_is_b = icmp eq i8 %c2, 98
  %allow_c2 = and i1 %c1_p, %c2_is_b
  br i1 %allow_c2, label %chk_c3, label %err
chk_c3:
  %p3 = getelementptr i8, ptr %mode, i64 3
  %c3 = load i8, ptr %p3
  %c3_0 = icmp eq i8 %c3, 0
  br i1 %c3_0, label %mode_ok, label %err
mode_ok:
  %c1_w2 = icmp eq i8 %c1, 119
  %c1_plus2 = icmp eq i8 %c1, 43
  %is_r_rw = and i1 %is_r, %c1_w2
  %is_r_plus = and i1 %is_r, %c1_plus2
  %is_w_plus = and i1 %is_w, %c1_plus2
  %is_a_plus = and i1 %is_a, %c1_plus2
  ; O_RDONLY=0, O_RDWR=2, O_RDWR|O_CREAT=66, O_WRONLY|O_CREAT|O_TRUNC=577, O_RDWR|O_CREAT|O_TRUNC=578, O_WRONLY|O_CREAT|O_APPEND=1089, O_RDWR|O_CREAT|O_APPEND=1090
  %f0 = select i1 %is_w, i32 577, i32 0
  %f1 = select i1 %is_a, i32 1089, i32 %f0
  %f2 = select i1 %is_r_plus, i32 2, i32 %f1
  %f3 = select i1 %is_r_rw, i32 66, i32 %f2
  %f4 = select i1 %is_w_plus, i32 578, i32 %f3
  %flags = select i1 %is_a_plus, i32 1090, i32 %f4
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 %flags, i32 420)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_open, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483640, ptr @.sys_type_file, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fdp = getelementptr %UpFdBox, ptr %pay, i32 0, i32 0
  store i32 %fd, ptr %fdp
  ret i64 %h
}

define internal i64 @up_file_fd(i64 %h) inlinehint {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %pay
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i64 @up_file_write(i64 %h, ptr %data) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %pay
  %fd_bad = icmp slt i32 %fd, 0
  br i1 %fd_bad, label %w_err, label %do_w
do_w:
  %len = call i64 @up_str_len(ptr %data)
  %w = call i64 @write(i32 %fd, ptr %data, i64 %len)
  %w_bad = icmp slt i64 %w, 0
  br i1 %w_bad, label %w_err, label %w_ok
w_err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_write, i32 0, i32 0)
  unreachable
w_ok:
  ret i64 %h
}

define internal ptr @up_file_read(i64 %h, i64 %max_bytes) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %pay
  %le0 = icmp sle i64 %max_bytes, 0
  br i1 %le0, label %ret_empty, label %chk_cap
ret_empty:
  ret ptr @.rt_str_empty
chk_cap:
  %too_big = icmp sgt i64 %max_bytes, 268435456
  %req = select i1 %too_big, i64 268435456, i64 %max_bytes
  %buf = call ptr @up_str_alloc(i64 %req)
  %n = call i64 @read(i32 %fd, ptr %buf, i64 %req)
  %neg = icmp slt i64 %n, 0
  %cnt = select i1 %neg, i64 0, i64 %n
  %endp = getelementptr i8, ptr %buf, i64 %cnt
  store i8 0, ptr %endp
  %short = icmp ne i64 %cnt, %req
  br i1 %short, label %fix_len, label %done
fix_len:
  %ent = call ptr @up_strmap_find(ptr %buf)
  %has_ent = icmp ne ptr %ent, null
  br i1 %has_ent, label %set_len, label %done
set_len:
  %lnp = getelementptr %UpStrEnt, ptr %ent, i32 0, i32 1
  store i64 %cnt, ptr %lnp
  br label %done
done:
  ret ptr %buf
}

define internal i64 @up_file_seek(i64 %h, i64 %off) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %pay
  %r = call i64 @lseek(i32 %fd, i64 %off, i32 0)
  ret i64 %h
}

define internal i64 @up_file_size(i64 %h) {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %pay
  %cur = call i64 @lseek(i32 %fd, i64 0, i32 1)
  %end = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %rst = call i64 @lseek(i32 %fd, i64 %cur, i32 0)
  ret i64 %end
}

define internal i64 @up_file_copy_to(i64 %src_h, i64 %dst_h) {
entry:
  %sp = call ptr @up_deref(i64 %src_h, i32 2147483640, i32 0, i32 0)
  %dp = call ptr @up_deref(i64 %dst_h, i32 2147483640, i32 0, i32 0)
  %sfd = load i32, ptr %sp
  %dfd = load i32, ptr %dp
  %sz = call i64 @up_file_size(i64 %src_h)
  %sz_bad = icmp sle i64 %sz, 0
  br i1 %sz_bad, label %ret0, label %do_copy
ret0:
  ret i64 0
do_copy:
  %r0 = call i64 @lseek(i32 %sfd, i64 0, i32 0)
  %sent = call i64 @sendfile(i32 %dfd, i32 %sfd, ptr null, i64 %sz)
  ret i64 %sent
}

define internal ptr @up_file_read_all(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_open, i32 0, i32 0)
  unreachable
ok:
  %res = call ptr @up_file_read_all_fd(i32 %fd)
  ret ptr %res
}

define internal ptr @up_file_try_read_all(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_empty, label %ok
ret_empty:
  ret ptr @.rt_str_empty
ok:
  %res = call ptr @up_file_read_all_fd(i32 %fd)
  ret ptr %res
}

define internal ptr @up_file_read_all_fd(i32 %fd) {
entry:
  %sz = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %r0 = call i64 @lseek(i32 %fd, i64 0, i32 0)
  %pos_sz = icmp sgt i64 %sz, 0
  %sane_sz = icmp sle i64 %sz, 268435456
  %has_sz = and i1 %pos_sz, %sane_sz
  br i1 %has_sz, label %fast_path, label %stream_init
fast_path:
  %buf = call ptr @up_str_alloc(i64 %sz)
  %n = call i64 @read(i32 %fd, ptr %buf, i64 %sz)
  %neg = icmp slt i64 %n, 0
  %cnt = select i1 %neg, i64 0, i64 %n
  %endp = getelementptr i8, ptr %buf, i64 %cnt
  store i8 0, ptr %endp
  %c = call i32 @close(i32 %fd)
  %short = icmp ne i64 %cnt, %sz
  br i1 %short, label %fp_fix, label %fp_done
fp_fix:
  %fent = call ptr @up_strmap_find(ptr %buf)
  %fhas = icmp ne ptr %fent, null
  br i1 %fhas, label %fp_set, label %fp_done
fp_set:
  %flnp = getelementptr %UpStrEnt, ptr %fent, i32 0, i32 1
  store i64 %cnt, ptr %flnp
  br label %fp_done
fp_done:
  ret ptr %buf
stream_init:
  %init_cap = add i64 0, 4096
  %tmp0 = call ptr @malloc(i64 %init_cap)
  %tmp_ok = icmp ne ptr %tmp0, null
  br i1 %tmp_ok, label %stream_loop, label %stream_oom
stream_oom:
  %coom = call i32 @close(i32 %fd)
  call void @up_oom()
  unreachable
stream_loop:
  %ptr_cur = phi ptr [ %tmp0, %stream_init ], [ %ptr_next, %stream_step ]
  %cap_cur = phi i64 [ %init_cap, %stream_init ], [ %cap_next, %stream_step ]
  %len_cur = phi i64 [ 0, %stream_init ], [ %len_next, %stream_step ]
  %too_big = icmp sge i64 %len_cur, 268435456
  br i1 %too_big, label %stream_cap_hit, label %chk_avail
stream_cap_hit:
  br label %stream_done
chk_avail:
  %avail = sub i64 %cap_cur, %len_cur
  %need_grow = icmp slt i64 %avail, 1024
  br i1 %need_grow, label %stream_grow, label %stream_read
stream_grow:
  %new_cap0 = mul i64 %cap_cur, 2
  %cap_over = icmp sgt i64 %new_cap0, 268435456
  %new_cap = select i1 %cap_over, i64 268435456, i64 %new_cap0
  %grown = call ptr @realloc(ptr %ptr_cur, i64 %new_cap)
  %g_ok = icmp ne ptr %grown, null
  br i1 %g_ok, label %stream_read, label %stream_grow_fail
stream_grow_fail:
  call void @free(ptr %ptr_cur)
  %cfail = call i32 @close(i32 %fd)
  call void @up_oom()
  unreachable
stream_read:
  %p_rd = phi ptr [ %ptr_cur, %chk_avail ], [ %grown, %stream_grow ]
  %c_rd = phi i64 [ %cap_cur, %chk_avail ], [ %new_cap, %stream_grow ]
  %dst = getelementptr i8, ptr %p_rd, i64 %len_cur
  %room = sub i64 %c_rd, %len_cur
  %got = call i64 @read(i32 %fd, ptr %dst, i64 %room)
  %more = icmp sgt i64 %got, 0
  br i1 %more, label %stream_step, label %stream_done
stream_step:
  %len_next = add i64 %len_cur, %got
  %ptr_next = getelementptr i8, ptr %p_rd, i64 0
  %cap_next = add i64 %c_rd, 0
  br label %stream_loop
stream_done:
  %p_fin = phi ptr [ %ptr_cur, %stream_cap_hit ], [ %p_rd, %stream_read ]
  %c2 = call i32 @close(i32 %fd)
  %out = call ptr @up_str_alloc(i64 %len_cur)
  %has_bytes = icmp sgt i64 %len_cur, 0
  br i1 %has_bytes, label %stream_copy, label %stream_ret
stream_copy:
  %mc = call ptr @memcpy(ptr %out, ptr %p_fin, i64 %len_cur)
  br label %stream_ret
stream_ret:
  call void @free(ptr %p_fin)
  ret ptr %out
}

define internal i64 @up_file_write_all(ptr %path, ptr %data) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 577, i32 420)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_open, i32 0, i32 0)
  unreachable
ok:
  %len = call i64 @up_str_len(ptr %data)
  %w = call i64 @write(i32 %fd, ptr %data, i64 %len)
  %c = call i32 @close(i32 %fd)
  ret i64 %w
}

define internal i1 @up_file_remove(ptr %path) {
entry:
  %rc = call i32 @unlink(ptr %path)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

; =====================================================================
; 5. IoRing (Real Linux kernel io_uring via syscalls 425/426 + mmap rings)
; =====================================================================
define internal void @up_uring_cleanup(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %p0 = getelementptr %UpIoRing, ptr %r, i32 0, i32 0
  %fd = load i32, ptr %p0
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %do_close, label %done
do_close:
  %p1 = getelementptr %UpIoRing, ptr %r, i32 0, i32 1
  %p2 = getelementptr %UpIoRing, ptr %r, i32 0, i32 2
  %p3 = getelementptr %UpIoRing, ptr %r, i32 0, i32 3
  %p4 = getelementptr %UpIoRing, ptr %r, i32 0, i32 4
  %p5 = getelementptr %UpIoRing, ptr %r, i32 0, i32 5
  %p6 = getelementptr %UpIoRing, ptr %r, i32 0, i32 6
  %p14 = getelementptr %UpIoRing, ptr %r, i32 0, i32 14
  %p16 = getelementptr %UpIoRing, ptr %r, i32 0, i32 16
  %p17 = getelementptr %UpIoRing, ptr %r, i32 0, i32 17
  %sq = load ptr, ptr %p1
  %sqsz = load i64, ptr %p2
  %cq = load ptr, ptr %p3
  %cqsz = load i64, ptr %p4
  %sqes = load ptr, ptr %p5
  %sqesz = load i64, ptr %p6
  %rb = load ptr, ptr %p16
  store ptr null, ptr %p16
  store i64 0, ptr %p17
  store i32 0, ptr %p14
  %has_sqes = icmp ne ptr %sqes, null
  br i1 %has_sqes, label %u_sqes, label %chk_cq
u_sqes:
  %u1 = call i32 @munmap(ptr %sqes, i64 %sqesz)
  store ptr null, ptr %p5
  br label %chk_cq
chk_cq:
  %has_cq = icmp ne ptr %cq, null
  br i1 %has_cq, label %u_cq, label %chk_sq
u_cq:
  %u2 = call i32 @munmap(ptr %cq, i64 %cqsz)
  store ptr null, ptr %p3
  br label %chk_sq
chk_sq:
  %has_sq = icmp ne ptr %sq, null
  br i1 %has_sq, label %u_sq, label %cl_fd
u_sq:
  %u3 = call i32 @munmap(ptr %sq, i64 %sqsz)
  store ptr null, ptr %p1
  br label %cl_fd
cl_fd:
  %c = call i32 @close(i32 %fd)
  store i32 -1, ptr %p0
  call void @free(ptr %rb)
  br label %done
done:
  ret void
}

define internal i64 @up_uring_try_new(i64 %entries) {
entry:
  %params = alloca [120 x i8], align 8
  %z_ign = call ptr @memset(ptr %params, i32 0, i64 120)
  br label %setup
setup:
  %fd64 = call i64 (i64, ...) @syscall(i64 425, i64 %entries, ptr %params)
  %bad = icmp slt i64 %fd64, 0
  br i1 %bad, label %err, label %map_rings
err:
  ret i64 0
map_rings:
  %fd = trunc i64 %fd64 to i32
  ; Read offsets from io_uring_params (verified Linux x86_64 ABI)
  %sq_ent = load i32, ptr %params
  %cq_ent_p = getelementptr i8, ptr %params, i64 4
  %cq_ent = load i32, ptr %cq_ent_p
  %sq_tail_p = getelementptr i8, ptr %params, i64 44
  %sq_tail_off = load i32, ptr %sq_tail_p
  %sq_mask_p = getelementptr i8, ptr %params, i64 48
  %sq_mask_off = load i32, ptr %sq_mask_p
  %sq_arr_p = getelementptr i8, ptr %params, i64 64
  %sq_arr_off = load i32, ptr %sq_arr_p
  %cq_head_p = getelementptr i8, ptr %params, i64 80
  %cq_head_off = load i32, ptr %cq_head_p
  %cq_tail_p = getelementptr i8, ptr %params, i64 84
  %cq_tail_off = load i32, ptr %cq_tail_p
  %cq_mask_p = getelementptr i8, ptr %params, i64 88
  %cq_mask_off = load i32, ptr %cq_mask_p
  %cq_cqes_p = getelementptr i8, ptr %params, i64 100
  %cq_cqes_off = load i32, ptr %cq_cqes_p

  %sq_ent64 = zext i32 %sq_ent to i64
  %cq_ent64 = zext i32 %cq_ent to i64
  %sq_arr64 = zext i32 %sq_arr_off to i64
  %cq_cqes64 = zext i32 %cq_cqes_off to i64
  %sq_bytes = shl i64 %sq_ent64, 2
  %sq_sz = add i64 %sq_arr64, %sq_bytes
  %cq_bytes = shl i64 %cq_ent64, 4
  %cq_sz = add i64 %cq_cqes64, %cq_bytes
  %sqes_sz = shl i64 %sq_ent64, 6

  %sq_ring = call ptr @mmap(ptr null, i64 %sq_sz, i32 3, i32 32769, i32 %fd, i64 0)
  %sq_i = ptrtoint ptr %sq_ring to i64
  %sq_bad = icmp eq i64 %sq_i, -1
  br i1 %sq_bad, label %mmap_fail0, label %map_cq
map_cq:
  %cq_ring = call ptr @mmap(ptr null, i64 %cq_sz, i32 3, i32 32769, i32 %fd, i64 134217728)
  %cq_i = ptrtoint ptr %cq_ring to i64
  %cq_bad = icmp eq i64 %cq_i, -1
  br i1 %cq_bad, label %mmap_fail1, label %map_sqes
map_sqes:
  %sqes = call ptr @mmap(ptr null, i64 %sqes_sz, i32 3, i32 32769, i32 %fd, i64 268435456)
  %sqes_i = ptrtoint ptr %sqes to i64
  %sqes_bad = icmp eq i64 %sqes_i, -1
  br i1 %sqes_bad, label %mmap_fail2, label %mmap_ok
mmap_fail2:
  %um2 = call i32 @munmap(ptr %cq_ring, i64 %cq_sz)
  br label %mmap_fail1
mmap_fail1:
  %um1 = call i32 @munmap(ptr %sq_ring, i64 %sq_sz)
  br label %mmap_fail0
mmap_fail0:
  %cl0 = call i32 @close(i32 %fd)
  ret i64 0
mmap_ok:

  %sc = call i32 @up_scope_current()
  %rsz_p = getelementptr %UpIoRing, ptr null, i32 1
  %rsz = ptrtoint ptr %rsz_p to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483641, ptr @.sys_type_uring, i64 %rsz, ptr @up_uring_cleanup, ptr null, i32 0, i32 0)
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  store i32 %fd, ptr %r
  %f1  = getelementptr %UpIoRing, ptr %r, i32 0, i32 1
  %f2  = getelementptr %UpIoRing, ptr %r, i32 0, i32 2
  %f3  = getelementptr %UpIoRing, ptr %r, i32 0, i32 3
  %f4  = getelementptr %UpIoRing, ptr %r, i32 0, i32 4
  %f5  = getelementptr %UpIoRing, ptr %r, i32 0, i32 5
  %f6  = getelementptr %UpIoRing, ptr %r, i32 0, i32 6
  %f7  = getelementptr %UpIoRing, ptr %r, i32 0, i32 7
  %f8  = getelementptr %UpIoRing, ptr %r, i32 0, i32 8
  %f9  = getelementptr %UpIoRing, ptr %r, i32 0, i32 9
  %f10 = getelementptr %UpIoRing, ptr %r, i32 0, i32 10
  %f11 = getelementptr %UpIoRing, ptr %r, i32 0, i32 11
  %f12 = getelementptr %UpIoRing, ptr %r, i32 0, i32 12
  %f13 = getelementptr %UpIoRing, ptr %r, i32 0, i32 13
  %f14 = getelementptr %UpIoRing, ptr %r, i32 0, i32 14
  %f15 = getelementptr %UpIoRing, ptr %r, i32 0, i32 15
  %f16 = getelementptr %UpIoRing, ptr %r, i32 0, i32 16
  %f17 = getelementptr %UpIoRing, ptr %r, i32 0, i32 17
  store ptr %sq_ring, ptr %f1
  store i64 %sq_sz, ptr %f2
  store ptr %cq_ring, ptr %f3
  store i64 %cq_sz, ptr %f4
  store ptr %sqes, ptr %f5
  store i64 %sqes_sz, ptr %f6
  store i32 %sq_tail_off, ptr %f7
  store i32 %sq_mask_off, ptr %f8
  store i32 %sq_arr_off, ptr %f9
  store i32 %cq_head_off, ptr %f10
  store i32 %cq_tail_off, ptr %f11
  store i32 %cq_mask_off, ptr %f12
  store i32 %cq_cqes_off, ptr %f13
  store i32 0, ptr %f14
  store i64 0, ptr %f15
  store ptr null, ptr %f16
  store i64 0, ptr %f17
  ret i64 %h
}

define internal i64 @up_uring_new(i64 %entries) {
entry:
  %h = call i64 @up_uring_try_new(i64 %entries)
  %bad = icmp eq i64 %h, 0
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring, i32 0, i32 0)
  unreachable
ok:
  ret i64 %h
}

define internal ptr @up_uring_next_sqe(ptr %r) {
entry:
  %fd = load i32, ptr %r
  %fd_bad = icmp slt i32 %fd, 0
  %sqp = getelementptr %UpIoRing, ptr %r, i32 0, i32 1
  %sqesp = getelementptr %UpIoRing, ptr %r, i32 0, i32 5
  %sq = load ptr, ptr %sqp
  %sqes = load ptr, ptr %sqesp
  %sq_null = icmp eq ptr %sq, null
  %sqes_null = icmp eq ptr %sqes, null
  %c0 = or i1 %fd_bad, %sq_null
  %closed = or i1 %c0, %sqes_null
  br i1 %closed, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %toffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 7
  %moffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 8
  %aoffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 9
  %pendp = getelementptr %UpIoRing, ptr %r, i32 0, i32 14
  %t32 = load i32, ptr %toffp
  %m32 = load i32, ptr %moffp
  %a32 = load i32, ptr %aoffp
  %pend = load i32, ptr %pendp
  %t64 = zext i32 %t32 to i64
  %m64 = zext i32 %m32 to i64
  %a64 = zext i32 %a32 to i64
  %tail_ptr = getelementptr i8, ptr %sq, i64 %t64
  %mask_ptr = getelementptr i8, ptr %sq, i64 %m64
  %arr_ptr  = getelementptr i8, ptr %sq, i64 %a64
  %cur_tail = load i32, ptr %tail_ptr
  %mask = load i32, ptr %mask_ptr
  %ring_entries = add i32 %mask, 1
  %sq_full = icmp uge i32 %pend, %ring_entries
  br i1 %sq_full, label %err_full, label %alloc_sqe
err_full:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_full, i32 0, i32 0)
  unreachable
alloc_sqe:
  %slot_tail = add i32 %cur_tail, %pend
  %idx = and i32 %slot_tail, %mask
  %idx64 = zext i32 %idx to i64
  %arr_ep = getelementptr i32, ptr %arr_ptr, i64 %idx64
  store i32 %idx, ptr %arr_ep
  %pend2 = add i32 %pend, 1
  store i32 %pend2, ptr %pendp
  %sqe_off = shl i64 %idx64, 6
  %sqe = getelementptr i8, ptr %sqes, i64 %sqe_off
  br label %zloop
zloop:
  %zi = phi i64 [ 0, %alloc_sqe ], [ %zi_n, %zbody ]
  %zd = icmp uge i64 %zi, 64
  br i1 %zd, label %done, label %zbody
zbody:
  %zp = getelementptr i8, ptr %sqe, i64 %zi
  store i8 0, ptr %zp
  %zi_n = add i64 %zi, 1
  br label %zloop
done:
  ret ptr %sqe
}

define internal i64 @up_uring_prep_nop(i64 %h, i64 %udata) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %rfd = load i32, ptr %r
  %rbad = icmp slt i32 %rfd, 0
  br i1 %rbad, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %sqe = call ptr @up_uring_next_sqe(ptr %r)
  store i8 0, ptr %sqe
  %up = getelementptr i8, ptr %sqe, i64 32
  store i64 %udata, ptr %up
  ret i64 %h
}

define internal i64 @up_uring_prep_write_bytes(i64 %h, i64 %file_h, i64 %bh, i64 %off) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %rfd = load i32, ptr %r
  %rbad = icmp slt i32 %rfd, 0
  br i1 %rbad, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %fp = call ptr @up_deref(i64 %file_h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %fp
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %data = load ptr, ptr %dp
  %len64 = load i64, ptr %lp
  %len32 = trunc i64 %len64 to i32
  %sqe = call ptr @up_uring_next_sqe(ptr %r)
  store i8 23, ptr %sqe ; IORING_OP_WRITE = 23
  %fdp = getelementptr i8, ptr %sqe, i64 4
  store i32 %fd, ptr %fdp
  %offp = getelementptr i8, ptr %sqe, i64 8
  store i64 %off, ptr %offp
  %addrp = getelementptr i8, ptr %sqe, i64 16
  %addr64 = ptrtoint ptr %data to i64
  store i64 %addr64, ptr %addrp
  %lenp = getelementptr i8, ptr %sqe, i64 24
  store i32 %len32, ptr %lenp
  ret i64 %h
}

define internal i64 @up_uring_prep_write(i64 %h, i64 %file_h, ptr %data, i64 %off) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %rfd = load i32, ptr %r
  %rbad = icmp slt i32 %rfd, 0
  br i1 %rbad, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %fp = call ptr @up_deref(i64 %file_h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %fp
  %len64 = call i64 @up_str_len(ptr %data)
  %len32 = trunc i64 %len64 to i32
  %sqe = call ptr @up_uring_next_sqe(ptr %r)
  store i8 23, ptr %sqe ; IORING_OP_WRITE = 23
  %fdp = getelementptr i8, ptr %sqe, i64 4
  store i32 %fd, ptr %fdp
  %offp = getelementptr i8, ptr %sqe, i64 8
  store i64 %off, ptr %offp
  %addrp = getelementptr i8, ptr %sqe, i64 16
  %addr64 = ptrtoint ptr %data to i64
  store i64 %addr64, ptr %addrp
  %lenp = getelementptr i8, ptr %sqe, i64 24
  store i32 %len32, ptr %lenp
  ret i64 %h
}

define internal i64 @up_uring_prep_read(i64 %h, i64 %file_h, i64 %max_bytes, i64 %off) {
entry:
  %le0 = icmp sle i64 %max_bytes, 0
  %gt_max = icmp sgt i64 %max_bytes, 67108864
  %m0 = select i1 %le0, i64 0, i64 %max_bytes
  %eff_max = select i1 %gt_max, i64 67108864, i64 %m0
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %rfd = load i32, ptr %r
  %rbad = icmp slt i32 %rfd, 0
  br i1 %rbad, label %err_closed, label %chk_pend
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
chk_pend:
  %pendp = getelementptr %UpIoRing, ptr %r, i32 0, i32 14
  %pend = load i32, ptr %pendp
  %rbp = getelementptr %UpIoRing, ptr %r, i32 0, i32 16
  %rbcp = getelementptr %UpIoRing, ptr %r, i32 0, i32 17
  %old_rb = load ptr, ptr %rbp
  %has_pend = icmp ne i32 %pend, 0
  %has_old = icmp ne ptr %old_rb, null
  %busy = and i1 %has_pend, %has_old
  br i1 %busy, label %err_busy, label %prep_buf
err_busy:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_busy, i32 0, i32 0)
  unreachable
prep_buf:
  %fp = call ptr @up_deref(i64 %file_h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %fp
  %sqe = call ptr @up_uring_next_sqe(ptr %r)
  call void @free(ptr %old_rb)
  store ptr null, ptr %rbp
  store i64 0, ptr %rbcp
  %alloc_sz = add i64 %eff_max, 1
  %rb = call ptr @calloc(i64 1, i64 %alloc_sz)
  %isnull = icmp eq ptr %rb, null
  br i1 %isnull, label %err_oom, label %ok_rb
err_oom:
  call void @up_oom()
  unreachable
ok_rb:
  store ptr %rb, ptr %rbp
  store i64 %eff_max, ptr %rbcp
  %len32 = trunc i64 %eff_max to i32
  store i8 22, ptr %sqe ; IORING_OP_READ = 22
  %fdp = getelementptr i8, ptr %sqe, i64 4
  store i32 %fd, ptr %fdp
  %offp = getelementptr i8, ptr %sqe, i64 8
  store i64 %off, ptr %offp
  %addrp = getelementptr i8, ptr %sqe, i64 16
  %addr64 = ptrtoint ptr %rb to i64
  store i64 %addr64, ptr %addrp
  %lenp = getelementptr i8, ptr %sqe, i64 24
  store i32 %len32, ptr %lenp
  ret i64 %h
}

define internal i64 @up_uring_submit(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %fd = load i32, ptr %r
  %fd_bad = icmp slt i32 %fd, 0
  %sqp = getelementptr %UpIoRing, ptr %r, i32 0, i32 1
  %sq = load ptr, ptr %sqp
  %sq_null = icmp eq ptr %sq, null
  %closed = or i1 %fd_bad, %sq_null
  br i1 %closed, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %toffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 7
  %pendp = getelementptr %UpIoRing, ptr %r, i32 0, i32 14
  %t32 = load i32, ptr %toffp
  %pend = load i32, ptr %pendp
  %t64 = zext i32 %t32 to i64
  %tail_ptr = getelementptr i8, ptr %sq, i64 %t64
  %cur_tail = load i32, ptr %tail_ptr
  %new_tail = add i32 %cur_tail, %pend
  store atomic i32 %new_tail, ptr %tail_ptr release, align 4
  store i32 0, ptr %pendp
  %fd64 = sext i32 %fd to i64
  %p64 = zext i32 %pend to i64
  %sub = call i64 (i64, ...) @syscall(i64 426, i64 %fd64, i64 %p64, i64 0, i64 0, ptr null, i64 0)
  ret i64 %sub
}

define internal i64 @up_uring_wait(i64 %h, i64 %min_complete) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %fd = load i32, ptr %r
  %fd_bad = icmp slt i32 %fd, 0
  %cqp = getelementptr %UpIoRing, ptr %r, i32 0, i32 3
  %cq = load ptr, ptr %cqp
  %cq_null = icmp eq ptr %cq, null
  %closed = or i1 %fd_bad, %cq_null
  br i1 %closed, label %err_closed, label %go
err_closed:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_uring_closed, i32 0, i32 0)
  unreachable
go:
  %fd64 = sext i32 %fd to i64
  %ec = call i64 (i64, ...) @syscall(i64 426, i64 %fd64, i64 0, i64 %min_complete, i64 1, ptr null, i64 0)
  %hoffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 10
  %toffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 11
  %moffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 12
  %coffp = getelementptr %UpIoRing, ptr %r, i32 0, i32 13
  %resp  = getelementptr %UpIoRing, ptr %r, i32 0, i32 15
  %ho = load i32, ptr %hoffp
  %to = load i32, ptr %toffp
  %mo = load i32, ptr %moffp
  %co = load i32, ptr %coffp
  %ho64 = zext i32 %ho to i64
  %to64 = zext i32 %to to i64
  %mo64 = zext i32 %mo to i64
  %co64 = zext i32 %co to i64
  %head_ptr = getelementptr i8, ptr %cq, i64 %ho64
  %tail_ptr = getelementptr i8, ptr %cq, i64 %to64
  %mask_ptr = getelementptr i8, ptr %cq, i64 %mo64
  %cqes_ptr = getelementptr i8, ptr %cq, i64 %co64
  %head0 = load i32, ptr %head_ptr
  %tail = load atomic i32, ptr %tail_ptr acquire, align 4
  %mask = load i32, ptr %mask_ptr
  br label %loop
loop:
  %head = phi i32 [ %head0, %go ], [ %head_next, %body ]
  %cnt = phi i64 [ 0, %go ], [ %cnt_next, %body ]
  %done = icmp eq i32 %head, %tail
  br i1 %done, label %finish, label %body
body:
  %idx = and i32 %head, %mask
  %idx64 = zext i32 %idx to i64
  %cqe_off = shl i64 %idx64, 4
  %cqe = getelementptr i8, ptr %cqes_ptr, i64 %cqe_off
  %r32p = getelementptr i8, ptr %cqe, i64 8
  %r32 = load i32, ptr %r32p
  %r64 = sext i32 %r32 to i64
  store i64 %r64, ptr %resp
  %head_next = add i32 %head, 1
  %cnt_next = add i64 %cnt, 1
  br label %loop
finish:
  store atomic i32 %head, ptr %head_ptr release, align 4
  ret i64 %cnt
}

define internal i64 @up_uring_last_res(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %resp = getelementptr %UpIoRing, ptr %r, i32 0, i32 15
  %v = load i64, ptr %resp
  ret i64 %v
}

define internal i64 @up_uring_read_bytes(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %fd = load i32, ptr %r
  %fd_bad = icmp slt i32 %fd, 0
  %resp = getelementptr %UpIoRing, ptr %r, i32 0, i32 15
  %rbp = getelementptr %UpIoRing, ptr %r, i32 0, i32 16
  %rbcp = getelementptr %UpIoRing, ptr %r, i32 0, i32 17
  %n0 = load i64, ptr %resp
  %rb = load ptr, ptr %rbp
  %rb_cap = load i64, ptr %rbcp
  %over = icmp sgt i64 %n0, %rb_cap
  %n = select i1 %over, i64 %rb_cap, i64 %n0
  %is0 = icmp eq ptr %rb, null
  %neg = icmp sle i64 %n, 0
  %e0 = or i1 %is0, %neg
  %empty = or i1 %e0, %fd_bad
  br i1 %empty, label %ret_empty, label %copy
ret_empty:
  %eb = call i64 @up_bytes_alloc(i64 0)
  ret i64 %eb
copy:
  %out = call i64 @up_bytes_from_static(ptr %rb, i64 %n)
  ret i64 %out
}

define internal ptr @up_uring_read_str(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483641, i32 0, i32 0)
  %fd = load i32, ptr %r
  %fd_bad = icmp slt i32 %fd, 0
  %resp = getelementptr %UpIoRing, ptr %r, i32 0, i32 15
  %rbp = getelementptr %UpIoRing, ptr %r, i32 0, i32 16
  %rbcp = getelementptr %UpIoRing, ptr %r, i32 0, i32 17
  %n0 = load i64, ptr %resp
  %rb = load ptr, ptr %rbp
  %rb_cap = load i64, ptr %rbcp
  %over = icmp sgt i64 %n0, %rb_cap
  %n = select i1 %over, i64 %rb_cap, i64 %n0
  %is0 = icmp eq ptr %rb, null
  %neg = icmp sle i64 %n, 0
  %e0 = or i1 %is0, %neg
  %empty = or i1 %e0, %fd_bad
  br i1 %empty, label %ret_empty, label %copy
ret_empty:
  ret ptr @.rt_str_empty
copy:
  %res = call ptr @up_str_alloc(i64 %n)
  %m = call ptr @memcpy(ptr %res, ptr %rb, i64 %n)
  %ep = getelementptr i8, ptr %res, i64 %n
  store i8 0, ptr %ep
  ret ptr %res
}

; =====================================================================
; 6. Net (POSIX TCP Sockets + Zero-Copy send_file)
; =====================================================================
define internal i32 @up_raw_tcp_bind(ptr %host, i64 %port) {
entry:
  %h_null = icmp eq ptr %host, null
  br i1 %h_null, label %err_hnull, label %mk_sock
err_hnull:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_bind, i32 0, i32 0)
  unreachable
mk_sock:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sbad = icmp slt i32 %fd, 0
  br i1 %sbad, label %err_s, label %opt
err_s:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_sock, i32 0, i32 0)
  unreachable
opt:
  %one = alloca i32, align 4
  store i32 1, ptr %one
  %so = call i32 @setsockopt(i32 %fd, i32 1, i32 2, ptr %one, i32 4)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %p_neg = icmp slt i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_neg, %p_hi
  br i1 %p_bad, label %err_b, label %chk_ip_b
chk_ip_b:
  %h0 = load i8, ptr %host
  %h_empty = icmp eq i8 %h0, 0
  br i1 %h_empty, label %do_bind_b, label %parse_ip_b
parse_ip_b:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %adr_p)
  %ip_bad = icmp ne i32 %ip, 1
  br i1 %ip_bad, label %err_b, label %do_bind_b
do_bind_b:
  %brc = call i32 @bind(i32 %fd, ptr %sa, i32 16)
  %bbad = icmp slt i32 %brc, 0
  br i1 %bbad, label %err_b, label %lst
err_b:
  %cl = call i32 @close(i32 %fd)
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_bind, i32 0, i32 0)
  unreachable
lst:
  %lrc = call i32 @listen(i32 %fd, i32 128)
  ret i32 %fd
}

define internal i64 @up_raw_sock_port(i32 %fd) {
entry:
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %slen = alloca i32, align 4
  store i32 16, ptr %slen
  %rc = call i32 @getsockname(i32 %fd, ptr %sa, ptr %slen)
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %np = load i16, ptr %prt_p
  %hp = call i16 @ntohs(i16 %np)
  %p64 = zext i16 %hp to i64
  ret i64 %p64
}

define internal i32 @up_raw_tcp_connect(ptr %host, i64 %port) {
entry:
  %h_null = icmp eq ptr %host, null
  br i1 %h_null, label %err_hnull, label %mk_sock
err_hnull:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_conn, i32 0, i32 0)
  unreachable
mk_sock:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sbad = icmp slt i32 %fd, 0
  br i1 %sbad, label %err_s, label %conn
err_s:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_sock, i32 0, i32 0)
  unreachable
conn:
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %p_neg = icmp sle i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_neg, %p_hi
  br i1 %p_bad, label %err_c, label %parse_ip_c
parse_ip_c:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %adr_p)
  %ip_bad = icmp ne i32 %ip, 1
  br i1 %ip_bad, label %err_c, label %do_conn_c
do_conn_c:
  %crc = call i32 @connect(i32 %fd, ptr %sa, i32 16)
  %cbad = icmp slt i32 %crc, 0
  br i1 %cbad, label %err_c, label %ok
err_c:
  %cl = call i32 @close(i32 %fd)
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_conn, i32 0, i32 0)
  unreachable
ok:
  ret i32 %fd
}

define internal i64 @up_tcp_bind(ptr %host, i64 %port) {
entry:
  %fd = call i32 @up_raw_tcp_bind(ptr %host, i64 %port)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483642, ptr @.sys_type_tcpl, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  store i32 %fd, ptr %p
  ret i64 %h
}

define internal i64 @up_tcp_port(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  %fd = load i32, ptr %p
  %port = call i64 @up_raw_sock_port(i32 %fd)
  ret i64 %port
}

define internal i64 @up_tcp_accept(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  %lfd = load i32, ptr %p
  %cfd = call i32 @accept(i32 %lfd, ptr null, ptr null)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_accept, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %sh = call i64 @up_alloc(i32 %sc, i32 2147483643, ptr @.sys_type_tcps, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %sp = call ptr @up_deref(i64 %sh, i32 2147483643, i32 0, i32 0)
  store i32 %cfd, ptr %sp
  ret i64 %sh
}

define internal i64 @up_tcp_connect(ptr %host, i64 %port) {
entry:
  %fd = call i32 @up_raw_tcp_connect(ptr %host, i64 %port)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483643, ptr @.sys_type_tcps, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  store i32 %fd, ptr %p
  ret i64 %h
}

define internal i64 @up_tcp_write(i64 %h, ptr %data) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd = load i32, ptr %p
  %bad_fd = icmp slt i32 %fd, 0
  %null_d = icmp eq ptr %data, null
  %skip = or i1 %bad_fd, %null_d
  br i1 %skip, label %done, label %go
go:
  call void @up_net_ignore_sigpipe()
  %len = call i64 @up_str_len(ptr %data)
  %w = call i64 @write(i32 %fd, ptr %data, i64 %len)
  br label %done
done:
  ret i64 %h
}

define internal ptr @up_tcp_read(i64 %h, i64 %max_bytes) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd = load i32, ptr %p
  %bad_fd = icmp slt i32 %fd, 0
  %bad_n = icmp sle i64 %max_bytes, 0
  %skip = or i1 %bad_fd, %bad_n
  br i1 %skip, label %ret_emp, label %do_alloc
ret_emp:
  ret ptr @.rt_str_empty
do_alloc:
  %too_big = icmp sgt i64 %max_bytes, 67108864
  %cap = select i1 %too_big, i64 67108864, i64 %max_bytes
  %raw = call ptr @malloc(i64 %cap)
  %raw_null = icmp eq ptr %raw, null
  br i1 %raw_null, label %ret_emp, label %do_read
do_read:
  %n = call i64 @read(i32 %fd, ptr %raw, i64 %cap)
  %neg = icmp sle i64 %n, 0
  br i1 %neg, label %fail_free, label %copy_out
fail_free:
  call void @free(ptr %raw)
  ret ptr @.rt_str_empty
copy_out:
  %out = call ptr @up_str_copy_scope(ptr %raw, i64 %n)
  call void @free(ptr %raw)
  ret ptr %out
}

define internal i64 @up_tcp_send_file(i64 %sock_h, i64 %file_h) {
entry:
  %sp = call ptr @up_deref(i64 %sock_h, i32 2147483643, i32 0, i32 0)
  %fp = call ptr @up_deref(i64 %file_h, i32 2147483640, i32 0, i32 0)
  %sfd = load i32, ptr %sp
  %ffd = load i32, ptr %fp
  %sz = call i64 @up_file_size(i64 %file_h)
  %bad_sz = icmp sle i64 %sz, 0
  %bad_s = icmp slt i32 %sfd, 0
  %bad_f = icmp slt i32 %ffd, 0
  %b0 = or i1 %bad_sz, %bad_s
  %skip = or i1 %b0, %bad_f
  br i1 %skip, label %ret0, label %go
ret0:
  ret i64 0
go:
  call void @up_net_ignore_sigpipe()
  %r0 = call i64 @lseek(i32 %ffd, i64 0, i32 0)
  %sent = call i64 @sendfile(i32 %sfd, i32 %ffd, ptr null, i64 %sz)
  ret i64 %sent
}

define internal i64 @up_tcp_fd(i64 %h) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd = load i32, ptr %p
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

; =====================================================================
; 7. HTTP/1.1 Server & Client (chainable builder + zero-copy send_file)
; =====================================================================
define internal void @up_http_req_deinit(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %fdp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 0
  %mp  = getelementptr %UpHttpReq, ptr %r, i32 0, i32 1
  %pp  = getelementptr %UpHttpReq, ptr %r, i32 0, i32 2
  %bp  = getelementptr %UpHttpReq, ptr %r, i32 0, i32 3
  %hp  = getelementptr %UpHttpReq, ptr %r, i32 0, i32 5
  %fd = load i32, ptr %fdp
  %m = load ptr, ptr %mp
  %p = load ptr, ptr %pp
  %b = load ptr, ptr %bp
  %hd = load ptr, ptr %hp
  call void @free(ptr %m)
  call void @free(ptr %p)
  call void @free(ptr %b)
  call void @free(ptr %hd)
  %open = icmp sge i32 %fd, 0
  br i1 %open, label %cl, label %done
cl:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  br label %done
done:
  ret void
}

define internal void @up_http_res_deinit(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483645, i32 0, i32 0)
  %bp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 1
  %b = load ptr, ptr %bp
  call void @free(ptr %b)
  %hp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 3
  %hdr = load ptr, ptr %hp
  call void @free(ptr %hdr)
  ret void
}

define internal ptr @up_dup_slice(ptr %src, i64 %len) {
entry:
  %sz = add i64 %len, 1
  %p = call ptr @malloc(i64 %sz)
  %m = call ptr @memcpy(ptr %p, ptr %src, i64 %len)
  %ep = getelementptr i8, ptr %p, i64 %len
  store i8 0, ptr %ep
  ret ptr %p
}

define internal i64 @up_http_bind(ptr %host, i64 %port) {
entry:
  %fd = call i32 @up_raw_tcp_bind(ptr %host, i64 %port)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483646, ptr @.sys_type_httpsrv, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483646, i32 0, i32 0)
  store i32 %fd, ptr %p
  ret i64 %h
}

define internal i64 @up_http_port(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483646, i32 0, i32 0)
  %fd = load i32, ptr %p
  %port = call i64 @up_raw_sock_port(i32 %fd)
  ret i64 %port
}

define internal i64 @up_http_accept(i64 %srv_h) {
entry:
  %p = call ptr @up_deref(i64 %srv_h, i32 2147483646, i32 0, i32 0)
  %lfd = load i32, ptr %p
  %cfd = call i32 @accept(i32 %lfd, ptr null, ptr null)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %err, label %parse
err:
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_accept, i32 0, i32 0)
  unreachable
parse:
  %fd = add i32 %cfd, 0
  %raw = call ptr @calloc(i64 1, i64 16385)
  %raw_null = icmp eq ptr %raw, null
  br i1 %raw_null, label %parse_oom, label %do_recv
parse_oom:
  %cl1 = call i32 @close(i32 %fd)
  call void @up_oom()
  unreachable
do_recv:
  %n = call i64 @recv(i32 %cfd, ptr %raw, i64 16384, i32 0)
  %n_bad = icmp sle i64 %n, 0
  br i1 %n_bad, label %recv_err, label %parse_req
recv_err:
  call void @free(ptr %raw)
  %cl2 = call i32 @close(i32 %fd)
  call void @up_throw_code_msg(i64 -1, ptr @.sys_err_accept, i32 0, i32 0)
  unreachable
parse_req:
  ; Parse METHOD SP PATH SP ...
  %sp1 = call ptr @strchr(ptr %raw, i32 32)
  %has_sp1 = icmp ne ptr %sp1, null
  br i1 %has_sp1, label %got_m, label %def_m
got_m:
  %r_i = ptrtoint ptr %raw to i64
  %s1_i = ptrtoint ptr %sp1 to i64
  %mlen = sub i64 %s1_i, %r_i
  %m_dup = call ptr @up_dup_slice(ptr %raw, i64 %mlen)
  %pstart = getelementptr i8, ptr %sp1, i64 1
  %sp2 = call ptr @strchr(ptr %pstart, i32 32)
  %has_sp2 = icmp ne ptr %sp2, null
  br i1 %has_sp2, label %got_p, label %def_p
got_p:
  %ps_i = ptrtoint ptr %pstart to i64
  %s2_i = ptrtoint ptr %sp2 to i64
  %plen = sub i64 %s2_i, %ps_i
  %p_dup = call ptr @up_dup_slice(ptr %pstart, i64 %plen)
  br label %parse_body
def_m:
  %m_empty = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  br label %def_p
def_p:
  %m_phi0 = phi ptr [ %m_empty, %def_m ], [ %m_dup, %got_m ]
  %p_empty = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  br label %parse_body
parse_body:
  %method_s = phi ptr [ %m_dup, %got_p ], [ %m_phi0, %def_p ]
  %path_s   = phi ptr [ %p_dup, %got_p ], [ %p_empty, %def_p ]
  %sep = call ptr @strstr(ptr %raw, ptr @.http_crlf2)
  %has_sep = icmp ne ptr %sep, null
  br i1 %has_sep, label %got_b, label %def_b
got_b:
  %bstart = getelementptr i8, ptr %sep, i64 4
  %blen = call i64 @strlen(ptr %bstart)
  %b_dup = call ptr @up_dup_slice(ptr %bstart, i64 %blen)
  br label %alloc_req
def_b:
  %b_empty = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  br label %alloc_req
alloc_req:
  %body_s = phi ptr [ %b_dup, %got_b ], [ %b_empty, %def_b ]
  call void @free(ptr %raw)
  %hdr_empty = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpHttpReq, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %rh = call i64 @up_alloc(i32 %sc, i32 2147483644, ptr @.sys_type_httpreq, i64 %sz, ptr @up_http_req_deinit, ptr null, i32 0, i32 0)
  %req = call ptr @up_deref(i64 %rh, i32 2147483644, i32 0, i32 0)
  %f0 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 0
  %f1 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 1
  %f2 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 2
  %f3 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 3
  %f4 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 4
  %f5 = getelementptr %UpHttpReq, ptr %req, i32 0, i32 5
  store i32 %cfd, ptr %f0
  store ptr %method_s, ptr %f1
  store ptr %path_s, ptr %f2
  store ptr %body_s, ptr %f3
  store i64 200, ptr %f4
  store ptr %hdr_empty, ptr %f5
  ret i64 %rh
}

define internal i1 @up_http_has_crlf(ptr %s) inlinehint {
entry:
  %snull = icmp eq ptr %s, null
  br i1 %snull, label %ret_f, label %chk_cr
chk_cr:
  %cr = call ptr @strchr(ptr %s, i32 13)
  %has_cr = icmp ne ptr %cr, null
  br i1 %has_cr, label %ret_t, label %chk_lf
chk_lf:
  %lf = call ptr @strchr(ptr %s, i32 10)
  %has_lf = icmp ne ptr %lf, null
  ret i1 %has_lf
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal ptr @up_http_req_method(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %p = getelementptr %UpHttpReq, ptr %r, i32 0, i32 1
  %s = load ptr, ptr %p
  %sn = icmp eq ptr %s, null
  br i1 %sn, label %emp, label %cp
cp:
  %ln = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %ln)
  ret ptr %out
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal ptr @up_http_req_path(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %p = getelementptr %UpHttpReq, ptr %r, i32 0, i32 2
  %s = load ptr, ptr %p
  %sn = icmp eq ptr %s, null
  br i1 %sn, label %emp, label %cp
cp:
  %ln = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %ln)
  ret ptr %out
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal ptr @up_http_req_body(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %p = getelementptr %UpHttpReq, ptr %r, i32 0, i32 3
  %s = load ptr, ptr %p
  %sn = icmp eq ptr %s, null
  br i1 %sn, label %emp, label %cp
cp:
  %ln = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %ln)
  ret ptr %out
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal i64 @up_http_req_status(i64 %h, i64 %code) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %p = getelementptr %UpHttpReq, ptr %r, i32 0, i32 4
  store i64 %code, ptr %p
  ret i64 %h
}

define internal i64 @up_http_req_header(i64 %h, ptr %key, ptr %val) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %knull = icmp eq ptr %key, null
  %vnull = icmp eq ptr %val, null
  %any_null = or i1 %knull, %vnull
  br i1 %any_null, label %ret_same, label %chk_ctrl
chk_ctrl:
  %k0 = load i8, ptr %key
  %k_emp = icmp eq i8 %k0, 0
  br i1 %k_emp, label %ret_same, label %chk_chars
chk_chars:
  %kc = call i1 @up_http_has_crlf(ptr %key)
  %vc = call i1 @up_http_has_crlf(ptr %val)
  %kcol = call ptr @strchr(ptr %key, i32 58)
  %kspc = call ptr @strchr(ptr %key, i32 32)
  %ktab = call ptr @strchr(ptr %key, i32 9)
  %has_col = icmp ne ptr %kcol, null
  %has_spc = icmp ne ptr %kspc, null
  %has_tab = icmp ne ptr %ktab, null
  %b0 = or i1 %kc, %vc
  %b1 = or i1 %has_col, %has_spc
  %b2 = or i1 %b1, %has_tab
  %bad_h = or i1 %b0, %b2
  br i1 %bad_h, label %ret_same, label %do_hdr
do_hdr:
  %hp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 5
  %old = load ptr, ptr %hp
  %lo = call i64 @strlen(ptr %old)
  %lk = call i64 @strlen(ptr %key)
  %lv = call i64 @strlen(ptr %val)
  %t0 = add i64 %lo, %lk
  %t1 = add i64 %t0, %lv
  %tot = add i64 %t1, 8
  %nb = call ptr @malloc(i64 %tot)
  %nb_null = icmp eq ptr %nb, null
  br i1 %nb_null, label %ret_same, label %do_fmt
do_fmt:
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %nb, i64 %tot, ptr @.http_fmt_hdr, ptr %old, ptr %key, ptr %val)
  call void @free(ptr %old)
  store ptr %nb, ptr %hp
  br label %ret_same
ret_same:
  ret i64 %h
}

define internal i64 @up_http_write_all(i32 %fd, ptr %buf, i64 %len) {
entry:
  %fd_bad = icmp slt i32 %fd, 0
  br i1 %fd_bad, label %ret_bad, label %go
ret_bad:
  ret i64 -1
go:
  call void @up_net_ignore_sigpipe()
  %off_p = alloca i64
  store i64 0, ptr %off_p
  br label %loop
loop:
  %off = load i64, ptr %off_p
  %done = icmp sge i64 %off, %len
  br i1 %done, label %ret_ok, label %step
step:
  %rem = sub i64 %len, %off
  %ptr_cur = getelementptr i8, ptr %buf, i64 %off
  %w = call i64 @send(i32 %fd, ptr %ptr_cur, i64 %rem, i32 0)
  %bad = icmp sle i64 %w, 0
  br i1 %bad, label %ret_ok, label %adv
adv:
  %next = add i64 %off, %w
  store i64 %next, ptr %off_p
  br label %loop
ret_ok:
  %fin = load i64, ptr %off_p
  ret i64 %fin
}

define internal i64 @up_http_req_send(i64 %h, ptr %body) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %fdp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 0
  %stp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 4
  %hdp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 5
  %fd = load i32, ptr %fdp
  %fd_closed = icmp slt i32 %fd, 0
  br i1 %fd_closed, label %already_closed, label %do_send
already_closed:
  ret i64 0
do_send:
  %st = load i64, ptr %stp
  %hd = load ptr, ptr %hdp
  %blen = call i64 @up_str_len(ptr %body)
  %hlen = call i64 @strlen(ptr %hd)
  %hbuf_sz = add i64 %hlen, 128
  %hbuf = call ptr @malloc(i64 %hbuf_sz)
  %hbuf_null = icmp eq ptr %hbuf, null
  br i1 %hbuf_null, label %send_oom, label %send_ok
send_oom:
  %cl1 = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  ret i64 -1
send_ok:
  %hn = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %hbuf, i64 %hbuf_sz, ptr @.http_fmt_resp, i64 %st, ptr %hd, i64 %blen)
  %hn64_0 = sext i32 %hn to i64
  %hn_neg = icmp slt i64 %hn64_0, 0
  %hn64_1 = select i1 %hn_neg, i64 0, i64 %hn64_0
  %hbuf_max = sub i64 %hbuf_sz, 1
  %hn_ovf = icmp sgt i64 %hn64_1, %hbuf_max
  %hn64 = select i1 %hn_ovf, i64 %hbuf_max, i64 %hn64_1
  %w1 = call i64 @up_http_write_all(i32 %fd, ptr %hbuf, i64 %hn64)
  %w2 = call i64 @up_http_write_all(i32 %fd, ptr %body, i64 %blen)
  call void @free(ptr %hbuf)
  %cl = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  ret i64 %w2
}

define internal i64 @up_http_req_send_file(i64 %h, i64 %file_h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483644, i32 0, i32 0)
  %fp = call ptr @up_deref(i64 %file_h, i32 2147483640, i32 0, i32 0)
  %fdp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 0
  %stp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 4
  %hdp = getelementptr %UpHttpReq, ptr %r, i32 0, i32 5
  %fd = load i32, ptr %fdp
  %fd_closed = icmp slt i32 %fd, 0
  br i1 %fd_closed, label %already_closed, label %chk_file
already_closed:
  ret i64 0
chk_file:
  %ffd = load i32, ptr %fp
  %ffd_bad = icmp slt i32 %ffd, 0
  br i1 %ffd_bad, label %bad_file, label %chk_sz
chk_sz:
  %fsz = call i64 @up_file_size(i64 %file_h)
  %fsz_bad = icmp slt i64 %fsz, 0
  br i1 %fsz_bad, label %bad_file, label %do_sendf
bad_file:
  %cl1 = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  ret i64 -1
do_sendf:
  %st = load i64, ptr %stp
  %hd = load ptr, ptr %hdp
  %r0 = call i64 @lseek(i32 %ffd, i64 0, i32 0)
  %hlen = call i64 @strlen(ptr %hd)
  %hbuf_sz = add i64 %hlen, 128
  %hbuf = call ptr @malloc(i64 %hbuf_sz)
  %hbuf_null = icmp eq ptr %hbuf, null
  br i1 %hbuf_null, label %bad_file, label %do_writef
do_writef:
  %hn = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %hbuf, i64 %hbuf_sz, ptr @.http_fmt_resp, i64 %st, ptr %hd, i64 %fsz)
  %hn64_0 = sext i32 %hn to i64
  %hn_neg = icmp slt i64 %hn64_0, 0
  %hn64_1 = select i1 %hn_neg, i64 0, i64 %hn64_0
  %hbuf_max = sub i64 %hbuf_sz, 1
  %hn_ovf = icmp sgt i64 %hn64_1, %hbuf_max
  %hn64 = select i1 %hn_ovf, i64 %hbuf_max, i64 %hn64_1
  %w1 = call i64 @up_http_write_all(i32 %fd, ptr %hbuf, i64 %hn64)
  call void @free(ptr %hbuf)
  %sent = call i64 @sendfile(i32 %fd, i32 %ffd, ptr null, i64 %fsz)
  %cl = call i32 @close(i32 %fd)
  store i32 -1, ptr %fdp
  ret i64 %sent
}

define internal i64 @up_http_exchange(ptr %host, i64 %port, ptr %req_buf, i64 %req_len) {
entry:
  %fd = call i32 @up_raw_tcp_connect(ptr %host, i64 %port)
  %resp = call ptr @calloc(i64 1, i64 32769)
  %bad_fd = icmp slt i32 %fd, 0
  br i1 %bad_fd, label %def_st, label %do_send
do_send:
  %w = call i64 @up_http_write_all(i32 %fd, ptr %req_buf, i64 %req_len)
  br label %rloop
rloop:
  %tot = phi i64 [ 0, %do_send ], [ %tot2, %rcont ]
  %rem = sub i64 32768, %tot
  %full = icmp sle i64 %rem, 0
  br i1 %full, label %rdone, label %rread
rread:
  %dst = getelementptr i8, ptr %resp, i64 %tot
  %n = call i64 @recv(i32 %fd, ptr %dst, i64 %rem, i32 0)
  %eof = icmp sle i64 %n, 0
  br i1 %eof, label %rdone, label %rcont
rcont:
  %tot2 = add i64 %tot, %n
  br label %rloop
rdone:
  %cl = call i32 @close(i32 %fd)
  ; Parse HTTP/1.1 <status> ...
  %sp = call ptr @strchr(ptr %resp, i32 32)
  %has_sp = icmp ne ptr %sp, null
  br i1 %has_sp, label %p_st, label %def_st
p_st:
  %st_p = getelementptr i8, ptr %sp, i64 1
  %st32 = call i32 @atoi(ptr %st_p)
  %st64 = sext i32 %st32 to i64
  br label %p_body
def_st:
  br label %p_body
p_body:
  %status = phi i64 [ %st64, %p_st ], [ 0, %def_st ]
  %sep = call ptr @strstr(ptr %resp, ptr @.http_crlf2)
  %has_sep = icmp ne ptr %sep, null
  br i1 %has_sep, label %got_b, label %def_b
got_b:
  %bs = getelementptr i8, ptr %sep, i64 4
  %sep_i = ptrtoint ptr %sep to i64
  %resp_i = ptrtoint ptr %resp to i64
  %hdr_len = sub i64 %sep_i, %resp_i
  %hdup = call ptr @up_dup_slice(ptr %resp, i64 %hdr_len)
  %blen = call i64 @strlen(ptr %bs)
  %bdup = call ptr @up_dup_slice(ptr %bs, i64 %blen)
  br label %mk_res
def_b:
  %hemp = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  %bemp = call ptr @up_dup_slice(ptr @.rt_str_empty, i64 0)
  br label %mk_res
mk_res:
  %body_s = phi ptr [ %bdup, %got_b ], [ %bemp, %def_b ]
  %body_l = phi i64 [ %blen, %got_b ], [ 0, %def_b ]
  %hdrs_s = phi ptr [ %hdup, %got_b ], [ %hemp, %def_b ]
  call void @free(ptr %resp)
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpHttpRes, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %rh = call i64 @up_alloc(i32 %sc, i32 2147483645, ptr @.sys_type_httpres, i64 %sz, ptr @up_http_res_deinit, ptr null, i32 0, i32 0)
  %obj = call ptr @up_deref(i64 %rh, i32 2147483645, i32 0, i32 0)
  %f0 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 0
  %f1 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 1
  %f2 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 2
  %f3 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 3
  store i64 %status, ptr %f0
  store ptr %body_s, ptr %f1
  store i64 %body_l, ptr %f2
  store ptr %hdrs_s, ptr %f3
  ret i64 %rh
}

define internal i64 @up_http_res_make(i64 %status, i64 %body_bh, ptr %hdrs) {
entry:
  %b = call ptr @up_deref(i64 %body_bh, i32 2147483620, i32 0, i32 0)
  %bdp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %blp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %bd = load ptr, ptr %bdp
  %bl = load i64, ptr %blp
  %bdup = call ptr @up_dup_slice(ptr %bd, i64 %bl)
  %hl = call i64 @strlen(ptr %hdrs)
  %hdup = call ptr @up_dup_slice(ptr %hdrs, i64 %hl)
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpHttpRes, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %rh = call i64 @up_alloc(i32 %sc, i32 2147483645, ptr @.sys_type_httpres, i64 %sz, ptr @up_http_res_deinit, ptr null, i32 0, i32 0)
  %obj = call ptr @up_deref(i64 %rh, i32 2147483645, i32 0, i32 0)
  %f0 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 0
  %f1 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 1
  %f2 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 2
  %f3 = getelementptr %UpHttpRes, ptr %obj, i32 0, i32 3
  store i64 %status, ptr %f0
  store ptr %bdup, ptr %f1
  store i64 %bl, ptr %f2
  store ptr %hdup, ptr %f3
  ret i64 %rh
}

define internal i64 @up_http_get(ptr %host, i64 %port, ptr %path) {
entry:
  %hc = call i1 @up_http_has_crlf(ptr %host)
  %pc = call i1 @up_http_has_crlf(ptr %path)
  %bad_in = or i1 %hc, %pc
  br i1 %bad_in, label %bad_req, label %prep
bad_req:
  %eb = call i64 @up_bytes_alloc(i64 0)
  %er = call i64 @up_http_res_make(i64 0, i64 %eb, ptr @.rt_str_empty)
  ret i64 %er
prep:
  %lh = call i64 @strlen(ptr %host)
  %lp = call i64 @strlen(ptr %path)
  %t0 = add i64 %lh, %lp
  %sz = add i64 %t0, 128
  %buf = call ptr @up_str_alloc(i64 %sz)
  %bnull = icmp eq ptr %buf, null
  br i1 %bnull, label %bad_req, label %do_get
do_get:
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 %sz, ptr @.http_fmt_get, ptr %path, ptr %host)
  %n64_0 = sext i32 %n to i64
  %n_neg = icmp slt i64 %n64_0, 0
  %n64_1 = select i1 %n_neg, i64 0, i64 %n64_0
  %sz_max = sub i64 %sz, 1
  %n_ovf = icmp sgt i64 %n64_1, %sz_max
  %n64 = select i1 %n_ovf, i64 %sz_max, i64 %n64_1
  %res = call i64 @up_http_exchange(ptr %host, i64 %port, ptr %buf, i64 %n64)
  ret i64 %res
}

define internal i64 @up_http_post(ptr %host, i64 %port, ptr %path, ptr %body) {
entry:
  %hc = call i1 @up_http_has_crlf(ptr %host)
  %pc = call i1 @up_http_has_crlf(ptr %path)
  %bad_in = or i1 %hc, %pc
  br i1 %bad_in, label %bad_req, label %prep
bad_req:
  %eb = call i64 @up_bytes_alloc(i64 0)
  %er = call i64 @up_http_res_make(i64 0, i64 %eb, ptr @.rt_str_empty)
  ret i64 %er
prep:
  %lh = call i64 @strlen(ptr %host)
  %lp = call i64 @strlen(ptr %path)
  %lb = call i64 @strlen(ptr %body)
  %t0 = add i64 %lh, %lp
  %t1 = add i64 %t0, %lb
  %sz = add i64 %t1, 160
  %buf = call ptr @up_str_alloc(i64 %sz)
  %bnull = icmp eq ptr %buf, null
  br i1 %bnull, label %bad_req, label %do_post
do_post:
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 %sz, ptr @.http_fmt_post, ptr %path, ptr %host, i64 %lb, ptr %body)
  %n64_0 = sext i32 %n to i64
  %n_neg = icmp slt i64 %n64_0, 0
  %n64_1 = select i1 %n_neg, i64 0, i64 %n64_0
  %sz_max = sub i64 %sz, 1
  %n_ovf = icmp sgt i64 %n64_1, %sz_max
  %n64 = select i1 %n_ovf, i64 %sz_max, i64 %n64_1
  %res = call i64 @up_http_exchange(ptr %host, i64 %port, ptr %buf, i64 %n64)
  ret i64 %res
}

define internal i64 @up_http_res_status(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483645, i32 0, i32 0)
  %p = getelementptr %UpHttpRes, ptr %r, i32 0, i32 0
  %v = load i64, ptr %p
  ret i64 %v
}

define internal ptr @up_http_res_body(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483645, i32 0, i32 0)
  %p = getelementptr %UpHttpRes, ptr %r, i32 0, i32 1
  %lp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 2
  %v = load ptr, ptr %p
  %bl = load i64, ptr %lp
  %vn = icmp eq ptr %v, null
  br i1 %vn, label %emp, label %cp
cp:
  %out = call ptr @up_str_copy_scope(ptr %v, i64 %bl)
  ret ptr %out
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal i1 @up_http_res_ok(i64 %h) {
entry:
  %st = call i64 @up_http_res_status(i64 %h)
  %ge = icmp sge i64 %st, 200
  %lt = icmp slt i64 %st, 300
  %ok = and i1 %ge, %lt
  ret i1 %ok
}

define internal i64 @up_http_res_body_bytes(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483645, i32 0, i32 0)
  %bp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 1
  %lp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 2
  %b = load ptr, ptr %bp
  %l = load i64, ptr %lp
  %out = call i64 @up_bytes_from_static(ptr %b, i64 %l)
  ret i64 %out
}

define internal ptr @up_http_res_headers_raw(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483645, i32 0, i32 0)
  %hp = getelementptr %UpHttpRes, ptr %r, i32 0, i32 3
  %hdr = load ptr, ptr %hp
  %has = icmp ne ptr %hdr, null
  %src = select i1 %has, ptr %hdr, ptr @.rt_str_empty
  %n = call i64 @strlen(ptr %src)
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
}

define internal i64 @up_net_read_bytes_fd(i64 %fd64, i64 %max_bytes) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %emp_no_free, label %do_r
emp_no_free:
  %bh_z = call i64 @up_bytes_alloc(i64 0)
  ret i64 %bh_z
do_r:
  %pos = icmp sgt i64 %max_bytes, 0
  %cap0 = select i1 %pos, i64 %max_bytes, i64 4096
  %hi = icmp sgt i64 %cap0, 67108864
  %cap = select i1 %hi, i64 67108864, i64 %cap0
  %tmp = call ptr @malloc(i64 %cap)
  %isnull = icmp eq ptr %tmp, null
  br i1 %isnull, label %emp_no_free, label %do_recv
do_recv:
  %fd = trunc i64 %fd64 to i32
  %got = call i64 @recv(i32 %fd, ptr %tmp, i64 %cap, i32 0)
  %ok = icmp sgt i64 %got, 0
  br i1 %ok, label %mk, label %emp
mk:
  %bh = call i64 @up_bytes_from_static(ptr %tmp, i64 %got)
  call void @free(ptr %tmp)
  ret i64 %bh
emp:
  call void @free(ptr %tmp)
  %bh0 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %bh0
}

define internal i64 @up_net_write_bytes_fd(i64 %fd64, i64 %bh) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %ret_bad, label %do_w
ret_bad:
  ret i64 -1
do_w:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %fd = trunc i64 %fd64 to i32
  %w = call i64 @up_http_write_all(i32 %fd, ptr %d, i64 %n)
  ret i64 %w
}

define internal i64 @up_net_read_ptr_fd(i64 %fd64, i64 %buf_addr, i64 %max_len) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  %bad = icmp eq i64 %buf_addr, 0
  %le0 = icmp sle i64 %max_len, 0
  %s0 = or i1 %fd_bad, %bad
  %skip = or i1 %s0, %le0
  br i1 %skip, label %ret0, label %do_r
do_r:
  %buf = inttoptr i64 %buf_addr to ptr
  %fd = trunc i64 %fd64 to i32
  %got = call i64 @recv(i32 %fd, ptr %buf, i64 %max_len, i32 0)
  ret i64 %got
ret0:
  ret i64 0
}

define internal i64 @up_net_write_ptr_fd(i64 %fd64, i64 %buf_addr, i64 %n) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  %bad = icmp eq i64 %buf_addr, 0
  %le0 = icmp sle i64 %n, 0
  %s0 = or i1 %fd_bad, %bad
  %skip = or i1 %s0, %le0
  br i1 %skip, label %ret0, label %do_w
do_w:
  %buf = inttoptr i64 %buf_addr to ptr
  %fd = trunc i64 %fd64 to i32
  %w = call i64 @up_http_write_all(i32 %fd, ptr %buf, i64 %n)
  ret i64 %w
ret0:
  ret i64 0
}

; =====================================================================
; 8. Thread Control & Synchronized Chan
; =====================================================================
define internal void @up_thread_sleep_ms(i64 %ms) {
entry:
  %neg = icmp sle i64 %ms, 0
  br i1 %neg, label %done, label %slp
slp:
  %us64 = mul i64 %ms, 1000
  %us32 = trunc i64 %us64 to i32
  %rc = call i32 @usleep(i32 %us32)
  br label %done
done:
  ret void
}

define internal void @up_thread_yield() {
entry:
  %rc = call i32 @sched_yield()
  ret void
}

define internal i64 @up_thread_id() {
entry:
  %tid = call i64 (i64, ...) @syscall(i64 186) ; SYS_gettid on Linux x86_64
  ret i64 %tid
}

define internal i64 @up_thread_cpus() {
entry:
  %n = call i64 @sysconf(i32 84) ; _SC_NPROCESSORS_ONLN
  %ok = icmp sgt i64 %n, 0
  %res = select i1 %ok, i64 %n, i64 1
  ret i64 %res
}

define internal void @up_chan_deinit(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %isnull = icmp eq ptr %ch, null
  br i1 %isnull, label %done, label %dec
dec:
  %rcp = getelementptr %UpChan, ptr %ch, i32 0, i32 9
  %old = atomicrmw sub ptr %rcp, i64 1 acq_rel
  %last = icmp eq i64 %old, 1
  br i1 %last, label %destroy, label %done
destroy:
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %c1 = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %c2 = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpChan, ptr %ch, i32 0, i32 3
  %buf = load ptr, ptr %bp
  call void @free(ptr %buf)
  %r1 = call i32 @pthread_cond_destroy(ptr %c1)
  %r2 = call i32 @pthread_cond_destroy(ptr %c2)
  %r3 = call i32 @pthread_mutex_destroy(ptr %m)
  call void @free(ptr %ch)
  br label %done
done:
  ret void
}

define internal i64 @up_chan_new(i64 %cap_in) {
entry:
  %le0 = icmp sle i64 %cap_in, 0
  %cap0 = select i1 %le0, i64 1, i64 %cap_in
  %hi = icmp sgt i64 %cap0, 16777216
  %cap = select i1 %hi, i64 16777216, i64 %cap0
  %szp = getelementptr %UpChan, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %ch = call ptr @calloc(i64 1, i64 %sz)
  %isnull1 = icmp eq ptr %ch, null
  br i1 %isnull1, label %err_oom, label %init_c
err_oom:
  call void @up_oom()
  unreachable
init_c:
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %c1 = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %c2 = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpChan, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpChan, ptr %ch, i32 0, i32 4
  %rcp = getelementptr %UpChan, ptr %ch, i32 0, i32 9
  %rm = call i32 @pthread_mutex_init(ptr %m, ptr null)
  %r1 = call i32 @pthread_cond_init(ptr %c1, ptr null)
  %r2 = call i32 @pthread_cond_init(ptr %c2, ptr null)
  %bytes = shl i64 %cap, 3
  %buf = call ptr @calloc(i64 1, i64 %bytes)
  %isnull2 = icmp eq ptr %buf, null
  br i1 %isnull2, label %err_oom, label %ok_c
ok_c:
  store ptr %buf, ptr %bp
  store i64 %cap, ptr %cp
  store atomic i64 1, ptr %rcp release, align 8
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483636, ptr @.sys_type_chan, i64 8, ptr @up_chan_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  store ptr %ch, ptr %box
  ret i64 %h
}

define internal void @up_chan_release_raw(ptr %ch) {
entry:
  %isnull = icmp eq ptr %ch, null
  br i1 %isnull, label %done, label %dec
dec:
  %rcp = getelementptr %UpChan, ptr %ch, i32 0, i32 9
  %old = atomicrmw sub ptr %rcp, i64 1 acq_rel
  %last = icmp eq i64 %old, 1
  br i1 %last, label %destroy, label %done
destroy:
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %c1 = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %c2 = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpChan, ptr %ch, i32 0, i32 3
  %buf = load ptr, ptr %bp
  call void @free(ptr %buf)
  %r1 = call i32 @pthread_cond_destroy(ptr %c1)
  %r2 = call i32 @pthread_cond_destroy(ptr %c2)
  %r3 = call i32 @pthread_mutex_destroy(ptr %m)
  call void @free(ptr %ch)
  br label %done
done:
  ret void
}

define internal ptr @up_chan_export_raw(i64 %h) {
entry:
  store ptr @up_chan_release_raw, ptr @up_g_chan_release_fn
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %rcp = getelementptr %UpChan, ptr %ch, i32 0, i32 9
  %old = atomicrmw add ptr %rcp, i64 1 monotonic
  ret ptr %ch
}

define internal i64 @up_chan_import_raw(ptr %ch) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483636, ptr @.sys_type_chan, i64 8, ptr @up_chan_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  store ptr %ch, ptr %box
  ret i64 %h
}

define internal i64 @up_chan_send(i64 %h, i64 %val) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpChan, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpChan, ptr %ch, i32 0, i32 4
  %tp = getelementptr %UpChan, ptr %ch, i32 0, i32 6
  %np = getelementptr %UpChan, ptr %ch, i32 0, i32 7
  %cl = getelementptr %UpChan, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  br label %wait_loop
wait_loop:
  %cnt = load i64, ptr %np
  %cap = load i64, ptr %cp
  %is_cl = load i8, ptr %cl
  %full = icmp uge i64 %cnt, %cap
  %open = icmp eq i8 %is_cl, 0
  %wait = and i1 %full, %open
  br i1 %wait, label %do_wait, label %push_check
do_wait:
  %w = call i32 @pthread_cond_wait(ptr %nf, ptr %m)
  br label %wait_loop
push_check:
  %still_open = icmp eq i8 %is_cl, 0
  br i1 %still_open, label %do_push, label %unlock
do_push:
  %buf = load ptr, ptr %bp
  %tail = load i64, ptr %tp
  %ep = getelementptr i64, ptr %buf, i64 %tail
  store i64 %val, ptr %ep
  %t1 = add i64 %tail, 1
  %t_wrap = icmp uge i64 %t1, %cap
  %t_new = select i1 %t_wrap, i64 0, i64 %t1
  store i64 %t_new, ptr %tp
  %cnt2 = add i64 %cnt, 1
  store i64 %cnt2, ptr %np
  %sig = call i32 @pthread_cond_signal(ptr %ne)
  br label %unlock
unlock:
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %h
}

define internal i64 @up_chan_recv(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpChan, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpChan, ptr %ch, i32 0, i32 4
  %hp = getelementptr %UpChan, ptr %ch, i32 0, i32 5
  %np = getelementptr %UpChan, ptr %ch, i32 0, i32 7
  %cl = getelementptr %UpChan, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  br label %wait_loop
wait_loop:
  %cnt = load i64, ptr %np
  %is_cl = load i8, ptr %cl
  %empty = icmp eq i64 %cnt, 0
  %open = icmp eq i8 %is_cl, 0
  %wait = and i1 %empty, %open
  br i1 %wait, label %do_wait, label %pop_check
do_wait:
  %w = call i32 @pthread_cond_wait(ptr %ne, ptr %m)
  br label %wait_loop
pop_check:
  %has_item = icmp ugt i64 %cnt, 0
  br i1 %has_item, label %do_pop, label %ret_zero
do_pop:
  %buf = load ptr, ptr %bp
  %cap = load i64, ptr %cp
  %head = load i64, ptr %hp
  %ep = getelementptr i64, ptr %buf, i64 %head
  %val = load i64, ptr %ep
  %h1 = add i64 %head, 1
  %h_wrap = icmp uge i64 %h1, %cap
  %h_new = select i1 %h_wrap, i64 0, i64 %h1
  store i64 %h_new, ptr %hp
  %cnt2 = sub i64 %cnt, 1
  store i64 %cnt2, ptr %np
  %sig = call i32 @pthread_cond_signal(ptr %nf)
  %u1 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %val
ret_zero:
  %u2 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 0
}

define internal i64 @up_chan_close(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpChan, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpChan, ptr %ch, i32 0, i32 2
  %cl = getelementptr %UpChan, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  store i8 1, ptr %cl
  %b1 = call i32 @pthread_cond_broadcast(ptr %ne)
  %b2 = call i32 @pthread_cond_broadcast(ptr %nf)
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %h
}

define internal i1 @up_chan_is_closed(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483636, i32 0, i32 0)
  %ch = load ptr, ptr %box
  %m  = getelementptr %UpChan, ptr %ch, i32 0, i32 0
  %cl = getelementptr %UpChan, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  %v = load i8, ptr %cl
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  %r = icmp ne i8 %v, 0
  ret i1 %r
}

; =====================================================================
; 9. Type Reflection (TypeInfo metadata accessors)
; =====================================================================
define internal ptr @up_typeinfo_name(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 1
  %v = load ptr, ptr %p
  ret ptr %v
}

define internal ptr @up_typeinfo_kind(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 2
  %v = load ptr, ptr %p
  ret ptr %v
}

define internal i64 @up_typeinfo_size(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 3
  %v = load i64, ptr %p
  ret i64 %v
}

define internal i64 @up_typeinfo_id(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 0
  %v32 = load i32, ptr %p
  %v64 = zext i32 %v32 to i64
  ret i64 %v64
}

define internal i64 @up_typeinfo_field_count(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 4
  %v = load i64, ptr %p
  ret i64 %v
}

define internal ptr @up_typeinfo_field_name(ptr %meta, i64 %idx) {
entry:
  %cp = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 4
  %cnt = load i64, ptr %cp
  %oob = icmp uge i64 %idx, %cnt
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 0, i32 0)
  unreachable
ok:
  %ap = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 5
  %arr = load ptr, ptr %ap
  %ep = getelementptr ptr, ptr %arr, i64 %idx
  %v = load ptr, ptr %ep
  ret ptr %v
}

define internal ptr @up_typeinfo_field_type(ptr %meta, i64 %idx) {
entry:
  %cp = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 4
  %cnt = load i64, ptr %cp
  %oob = icmp uge i64 %idx, %cnt
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 0, i32 0)
  unreachable
ok:
  %ap = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 6
  %arr = load ptr, ptr %ap
  %ep = getelementptr ptr, ptr %arr, i64 %idx
  %v = load ptr, ptr %ep
  ret ptr %v
}

define internal i1 @up_typeinfo_has_field(ptr %meta, ptr %name) {
entry:
  %cp = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 4
  %ap = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 5
  %cnt = load i64, ptr %cp
  %arr = load ptr, ptr %ap
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %inext, %latch ]
  %done = icmp uge i64 %i, %cnt
  br i1 %done, label %ret_false, label %body
body:
  %ep = getelementptr ptr, ptr %arr, i64 %i
  %fn = load ptr, ptr %ep
  %cmp = call i32 @strcmp(ptr %fn, ptr %name)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %ret_true, label %latch
latch:
  %inext = add i64 %i, 1
  br label %loop
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

define internal i64 @up_typeinfo_method_count(ptr %meta) alwaysinline nounwind {
entry:
  %p = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 7
  %v = load i64, ptr %p
  ret i64 %v
}

define internal ptr @up_typeinfo_method_name(ptr %meta, i64 %idx) {
entry:
  %cp = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 7
  %cnt = load i64, ptr %cp
  %oob = icmp uge i64 %idx, %cnt
  br i1 %oob, label %err, label %ok
err:
  call void @up_fail(ptr @.rt_err_bounds, i32 0, i32 0)
  unreachable
ok:
  %ap = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 8
  %arr = load ptr, ptr %ap
  %ep = getelementptr ptr, ptr %arr, i64 %idx
  %v = load ptr, ptr %ep
  ret ptr %v
}

define internal i1 @up_typeinfo_has_method(ptr %meta, ptr %name) {
entry:
  %cp = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 7
  %ap = getelementptr %UpTypeMeta, ptr %meta, i32 0, i32 8
  %cnt = load i64, ptr %cp
  %arr = load ptr, ptr %ap
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %inext, %latch ]
  %done = icmp uge i64 %i, %cnt
  br i1 %done, label %ret_false, label %body
body:
  %ep = getelementptr ptr, ptr %arr, i64 %i
  %mn = load ptr, ptr %ep
  %cmp = call i32 @strcmp(ptr %mn, ptr %name)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %ret_true, label %latch
latch:
  %inext = add i64 %i, 1
  br label %loop
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

