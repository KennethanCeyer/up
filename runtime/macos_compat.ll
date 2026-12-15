; Pure LLVM 18 IR macOS (Darwin / libSystem) compatibility layer for `up build --target *macos*`
; Zero C runtime files; bridges Linux-specific errno/accept4/epoll/eventfd symbols cleanly to Darwin libSystem & kqueue.

declare ptr @__error()
declare i32 @accept(i32, ptr, ptr)
declare i32 @fcntl(i32, i32, ...)
declare i32 @kqueue()
declare i32 @kevent(i32, ptr, i32, ptr, i32, ptr)
declare ptr @malloc(i64)
declare void @free(ptr)
declare i32 @getrusage(i32, ptr)
declare i64 @read(i32, ptr, i64)
declare i64 @pread(i32, ptr, i64, i64)
declare i64 @write(i32, ptr, i64)
declare i64 @send(i32, ptr, i64, i32)
declare i32 @tcgetattr(i32, ptr)
declare i32 @tcsetattr(i32, i32, ptr)
declare ptr @memcpy(ptr, ptr, i64)

@up_mac_term_saved = internal global [128 x i8] zeroinitializer, align 8
@up_mac_raw_active = internal global i1 false, align 1

define i1 @up_mac_set_raw_mode(i1 %enable) {
entry:
  %tmp = alloca [128 x i8], align 8
  br i1 %enable, label %do_en, label %do_dis
do_en:
  %rc = call i32 @tcgetattr(i32 0, ptr @up_mac_term_saved)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %apply_raw, label %ret_f
apply_raw:
  call ptr @memcpy(ptr %tmp, ptr @up_mac_term_saved, i64 128)
  ; Darwin 64-bit struct termios: c_lflag is unsigned long (i64) at byte offset 24.
  ; Clear ICANON (0x100) | ECHO (0x008) = 0x108 (264), mask = -265 (preserving ISIG).
  %lfp = getelementptr i8, ptr %tmp, i64 24
  %lf = load i64, ptr %lfp
  %nlf = and i64 %lf, -265
  store i64 %nlf, ptr %lfp
  ; Set c_cc[VMIN=16] = 1 (offset 48) and c_cc[VTIME=17] = 0 (offset 49)
  %vminp = getelementptr i8, ptr %tmp, i64 48
  store i8 1, ptr %vminp
  %vtimep = getelementptr i8, ptr %tmp, i64 49
  store i8 0, ptr %vtimep
  %sr = call i32 @tcsetattr(i32 0, i32 0, ptr %tmp)
  %sok = icmp eq i32 %sr, 0
  store i1 %sok, ptr @up_mac_raw_active
  ret i1 %sok
do_dis:
  %act = load i1, ptr @up_mac_raw_active
  br i1 %act, label %restore_term, label %ret_f
restore_term:
  call i32 @tcsetattr(i32 0, i32 0, ptr @up_mac_term_saved)
  store i1 false, ptr @up_mac_raw_active
  ret i1 true
ret_f:
  ret i1 false
}

define i64 @up_mac_sendfile(i32 %sfd, i32 %ffd, ptr %off_ptr, i64 %count) {
entry:
  %buf = call ptr @malloc(i64 65536)
  %has_off = icmp ne ptr %off_ptr, null
  br i1 %has_off, label %load_off, label %loop_init
load_off:
  %off_loaded = load i64, ptr %off_ptr
  br label %loop_init
loop_init:
  %off0 = phi i64 [ 0, %entry ], [ %off_loaded, %load_off ]
  br label %loop
loop:
  %sent = phi i64 [ 0, %loop_init ], [ %sent2, %cont ]
  %rem = sub i64 %count, %sent
  %done = icmp sle i64 %rem, 0
  br i1 %done, label %fin, label %step
step:
  %gt = icmp sgt i64 %rem, 65536
  %chunk = select i1 %gt, i64 65536, i64 %rem
  br i1 %has_off, label %do_pread, label %do_read
do_pread:
  %cur_off = add i64 %off0, %sent
  %rn_p = call i64 @pread(i32 %ffd, ptr %buf, i64 %chunk, i64 %cur_off)
  br label %rd_chk
do_read:
  %rn_r = call i64 @read(i32 %ffd, ptr %buf, i64 %chunk)
  br label %rd_chk
rd_chk:
  %rn = phi i64 [ %rn_p, %do_pread ], [ %rn_r, %do_read ]
  %eof = icmp sle i64 %rn, 0
  br i1 %eof, label %fin, label %wr
wr:
  %wn0 = call i64 @send(i32 %sfd, ptr %buf, i64 %rn, i32 0)
  %sfail = icmp slt i64 %wn0, 0
  br i1 %sfail, label %wr_file, label %wr_chk
wr_file:
  %wn1 = call i64 @write(i32 %sfd, ptr %buf, i64 %rn)
  br label %wr_chk
wr_chk:
  %wn = phi i64 [ %wn0, %wr ], [ %wn1, %wr_file ]
  %wbad = icmp sle i64 %wn, 0
  br i1 %wbad, label %fin, label %cont
cont:
  %sent2 = add i64 %sent, %wn
  br label %loop
fin:
  br i1 %has_off, label %store_off, label %cleanup
store_off:
  %off_end = add i64 %off0, %sent
  store i64 %off_end, ptr %off_ptr
  br label %cleanup
cleanup:
  call void @free(ptr %buf)
  ret i64 %sent
}

define i64 @up_mac_rss_bytes() {
entry:
  %ru = alloca [18 x i64], align 8
  %rc = call i32 @getrusage(i32 0, ptr %ru)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %got, label %ret0
got:
  %p = getelementptr [18 x i64], ptr %ru, i64 0, i64 4
  %rss = load i64, ptr %p
  ret i64 %rss
ret0:
  ret i64 0
}

@up_mac_errno_tls = internal thread_local global i32 0, align 4

define ptr @__errno_location() {
entry:
  %p = call ptr @__error()
  %e = load i32, ptr %p
  %is_again = icmp eq i32 %e, 35
  %is_inp = icmp eq i32 %e, 36
  %m1 = select i1 %is_again, i32 11, i32 %e
  %m2 = select i1 %is_inp, i32 115, i32 %m1
  store i32 %m2, ptr @up_mac_errno_tls
  ret ptr @up_mac_errno_tls
}

define i32 @accept4(i32 %fd, ptr %addr, ptr %addrlen, i32 %flags) {
entry:
  %cfd = call i32 @accept(i32 %fd, ptr %addr, ptr %addrlen)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %done, label %set_nb
set_nb:
  ; Linux SOCK_NONBLOCK = 2048; Darwin F_GETFL = 3, F_SETFL = 4, O_NONBLOCK = 4
  %nb_bit = and i32 %flags, 2048
  %want_nb = icmp ne i32 %nb_bit, 0
  br i1 %want_nb, label %do_nb, label %done
do_nb:
  %cur = call i32 (i32, i32, ...) @fcntl(i32 %cfd, i32 3)
  %next = or i32 %cur, 4
  %rc = call i32 (i32, i32, ...) @fcntl(i32 %cfd, i32 4, i32 %next)
  br label %done
done:
  ret i32 %cfd
}

define i32 @eventfd(i32 %initval, i32 %flags) {
entry:
  ret i32 -1
}

; Darwin 64-bit struct kevent (32 bytes): { uintptr_t ident, int16_t filter, uint16_t flags, uint32_t fflags, intptr_t data, void* udata }
%DarwinKevent = type { i64, i16, i16, i32, i64, ptr }
%DarwinTimespec = type { i64, i64 }
%LinuxEpollEv = type <{ i32, i64 }>

define i32 @epoll_create1(i32 %flags) {
entry:
  %kq = call i32 @kqueue()
  ret i32 %kq
}

define i32 @epoll_ctl(i32 %epfd, i32 %op, i32 %fd, ptr %ev) {
entry:
  %chs = alloca [2 x %DarwinKevent], align 8
  %fd64 = sext i32 %fd to i64
  %is_del = icmp eq i32 %op, 2
  br i1 %is_del, label %do_del, label %do_add
do_del:
  ; Delete both EVFILT_READ (-1) and EVFILT_WRITE (-2)
  %d0 = getelementptr [2 x %DarwinKevent], ptr %chs, i64 0, i64 0
  %d0_id = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 0
  %d0_flt = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 1
  %d0_flg = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 2
  %d0_ff = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 3
  %d0_dat = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 4
  %d0_ud = getelementptr %DarwinKevent, ptr %d0, i32 0, i32 5
  store i64 %fd64, ptr %d0_id
  store i16 -1, ptr %d0_flt
  store i16 2, ptr %d0_flg
  store i32 0, ptr %d0_ff
  store i64 0, ptr %d0_dat
  store ptr null, ptr %d0_ud

  %d1 = getelementptr [2 x %DarwinKevent], ptr %chs, i64 0, i64 1
  %d1_id = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 0
  %d1_flt = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 1
  %d1_flg = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 2
  %d1_ff = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 3
  %d1_dat = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 4
  %d1_ud = getelementptr %DarwinKevent, ptr %d1, i32 0, i32 5
  store i64 %fd64, ptr %d1_id
  store i16 -2, ptr %d1_flt
  store i16 2, ptr %d1_flg
  store i32 0, ptr %d1_ff
  store i64 0, ptr %d1_dat
  store ptr null, ptr %d1_ud

  %dr0 = call i32 @kevent(i32 %epfd, ptr %d0, i32 1, ptr null, i32 0, ptr null)
  %dr1 = call i32 @kevent(i32 %epfd, ptr %d1, i32 1, ptr null, i32 0, ptr null)
  ret i32 0
do_add:
  %ev_null = icmp eq ptr %ev, null
  br i1 %ev_null, label %ret_err, label %read_ev
read_ev:
  %ep = getelementptr %LinuxEpollEv, ptr %ev, i32 0, i32 0
  %tp = getelementptr %LinuxEpollEv, ptr %ev, i32 0, i32 1
  %em = load i32, ptr %ep, align 4
  %tag = load i64, ptr %tp, align 4
  %ud = inttoptr i64 %tag to ptr
  ; Base flags: EV_ADD(1) | EV_ENABLE(4) = 5; add EV_CLEAR(32) for EPOLLET(-2147483648), EV_ONESHOT(16) for EPOLLONESHOT(1073741824)
  %is_et_b = and i32 %em, -2147483648
  %is_et = icmp ne i32 %is_et_b, 0
  %f_et = select i1 %is_et, i16 32, i16 0
  %is_os_b = and i32 %em, 1073741824
  %is_os = icmp ne i32 %is_os_b, 0
  %f_os = select i1 %is_os, i16 16, i16 0
  %f0 = or i16 5, %f_et
  %kflags = or i16 %f0, %f_os

  %want_rd_b = and i32 %em, 1
  %want_rd = icmp ne i32 %want_rd_b, 0
  %want_wr_b = and i32 %em, 4
  %want_wr = icmp ne i32 %want_wr_b, 0

  %rd_flg = select i1 %want_rd, i16 %kflags, i16 2
  %wr_flg = select i1 %want_wr, i16 %kflags, i16 2

  %k0 = getelementptr [2 x %DarwinKevent], ptr %chs, i64 0, i64 0
  %k0_id = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 0
  %k0_flt = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 1
  %k0_flg = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 2
  %k0_ff = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 3
  %k0_dat = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 4
  %k0_ud = getelementptr %DarwinKevent, ptr %k0, i32 0, i32 5
  store i64 %fd64, ptr %k0_id
  store i16 -1, ptr %k0_flt
  store i16 %rd_flg, ptr %k0_flg
  store i32 0, ptr %k0_ff
  store i64 0, ptr %k0_dat
  store ptr %ud, ptr %k0_ud

  %k1 = getelementptr [2 x %DarwinKevent], ptr %chs, i64 0, i64 1
  %k1_id = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 0
  %k1_flt = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 1
  %k1_flg = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 2
  %k1_ff = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 3
  %k1_dat = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 4
  %k1_ud = getelementptr %DarwinKevent, ptr %k1, i32 0, i32 5
  store i64 %fd64, ptr %k1_id
  store i16 -2, ptr %k1_flt
  store i16 %wr_flg, ptr %k1_flg
  store i32 0, ptr %k1_ff
  store i64 0, ptr %k1_dat
  store ptr %ud, ptr %k1_ud

  br i1 %want_rd, label %reg_rd, label %chk_wr
reg_rd:
  %rr = call i32 @kevent(i32 %epfd, ptr %k0, i32 1, ptr null, i32 0, ptr null)
  %rr_bad = icmp slt i32 %rr, 0
  br i1 %rr_bad, label %ret_err, label %chk_wr
chk_wr:
  br i1 %want_wr, label %reg_wr, label %maybe_del_wr
reg_wr:
  %rw = call i32 @kevent(i32 %epfd, ptr %k1, i32 1, ptr null, i32 0, ptr null)
  %rw_bad = icmp slt i32 %rw, 0
  br i1 %rw_bad, label %ret_err, label %ret_ok
maybe_del_wr:
  %is_mod = icmp eq i32 %op, 3
  br i1 %is_mod, label %del_unused, label %ret_ok
del_unused:
  br i1 %want_rd, label %del_wr_only, label %del_rd_only
del_wr_only:
  %dw = call i32 @kevent(i32 %epfd, ptr %k1, i32 1, ptr null, i32 0, ptr null)
  br label %ret_ok
del_rd_only:
  %dr = call i32 @kevent(i32 %epfd, ptr %k0, i32 1, ptr null, i32 0, ptr null)
  br label %ret_ok
ret_ok:
  ret i32 0
ret_err:
  ret i32 -1
}

define i32 @epoll_wait(i32 %epfd, ptr %events, i32 %maxev, i32 %timeout_ms) {
entry:
  %bad = icmp sle i32 %maxev, 0
  br i1 %bad, label %ret0, label %alloc
alloc:
  %m64 = sext i32 %maxev to i64
  %bytes = mul i64 %m64, 32
  %kbuf = call ptr @malloc(i64 %bytes)
  %ts = alloca %DarwinTimespec, align 8
  %has_to = icmp sge i32 %timeout_ms, 0
  br i1 %has_to, label %set_ts, label %call_kv
set_ts:
  %ms64 = sext i32 %timeout_ms to i64
  %sec = sdiv i64 %ms64, 1000
  %rem = srem i64 %ms64, 1000
  %nsec = mul i64 %rem, 1000000
  %tp0 = getelementptr %DarwinTimespec, ptr %ts, i32 0, i32 0
  %tp1 = getelementptr %DarwinTimespec, ptr %ts, i32 0, i32 1
  store i64 %sec, ptr %tp0
  store i64 %nsec, ptr %tp1
  br label %call_kv
call_kv:
  %ts_arg = phi ptr [ null, %alloc ], [ %ts, %set_ts ]
  %n = call i32 @kevent(i32 %epfd, ptr null, i32 0, ptr %kbuf, i32 %maxev, ptr %ts_arg)
  %n_ok = icmp sgt i32 %n, 0
  br i1 %n_ok, label %loop, label %fin
loop:
  %i = phi i32 [ 0, %call_kv ], [ %ni, %body ]
  %done = icmp sge i32 %i, %n
  br i1 %done, label %fin, label %body
body:
  %i64 = sext i32 %i to i64
  %ke = getelementptr %DarwinKevent, ptr %kbuf, i64 %i64
  %fltp = getelementptr %DarwinKevent, ptr %ke, i32 0, i32 1
  %flgp = getelementptr %DarwinKevent, ptr %ke, i32 0, i32 2
  %udp = getelementptr %DarwinKevent, ptr %ke, i32 0, i32 5
  %flt = load i16, ptr %fltp
  %flg = load i16, ptr %flgp
  %ud = load ptr, ptr %udp
  %is_rd = icmp eq i16 %flt, -1
  %is_wr = icmp eq i16 %flt, -2
  %eof_b = and i16 %flg, -32768
  %is_eof = icmp ne i16 %eof_b, 0
  %e1 = select i1 %is_rd, i32 1, i32 0
  %e2 = select i1 %is_wr, i32 4, i32 0
  %e3 = select i1 %is_eof, i32 16, i32 0
  %e12 = or i32 %e1, %e2
  %emask = or i32 %e12, %e3
  %tag = ptrtoint ptr %ud to i64
  %dst = getelementptr %LinuxEpollEv, ptr %events, i64 %i64
  %dst_e = getelementptr %LinuxEpollEv, ptr %dst, i32 0, i32 0
  %dst_t = getelementptr %LinuxEpollEv, ptr %dst, i32 0, i32 1
  store i32 %emask, ptr %dst_e, align 4
  store i64 %tag, ptr %dst_t, align 4
  %ni = add i32 %i, 1
  br label %loop
fin:
  call void @free(ptr %kbuf)
  ret i32 %n
ret0:
  ret i32 0
}
