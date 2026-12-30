; === High-Performance Cross-Platform Async Networking, Zero-Copy I/O, Cancellation, Atomics, Pipe & WebSocket SHA-1 ===
; Pure LLVM 18 IR (zero C runtime files)

; @recv and @send declared in systems_io_net.ll
declare i32 @fcntl(i32, i32, ...)
declare i32 @shutdown(i32, i32)
declare i64 @writev(i32, ptr, i32)
declare i32 @eventfd(i32, i32)
declare ptr @__errno_location()
declare ptr @memchr(ptr, i32, i64)
declare i32 @chdir(ptr)
declare i32 @getpeername(i32, ptr, ptr)
declare ptr @inet_ntop(i32, ptr, ptr, i32)
declare i32 @getsockopt(i32, i32, i32, ptr, ptr)
declare i32 @accept4(i32, ptr, ptr, i32)
declare i32 @getaddrinfo(ptr, ptr, ptr, ptr)
declare void @freeaddrinfo(ptr)
declare i64 @clock()

@.net_sh_bin  = private unnamed_addr constant [8 x i8] c"/bin/sh\00", align 1
@.net_sh_arg0 = private unnamed_addr constant [3 x i8] c"sh\00", align 1
@.net_sh_arg1 = private unnamed_addr constant [3 x i8] c"-c\00", align 1
@.net_devnull = private unnamed_addr constant [10 x i8] c"/dev/null\00", align 1

%UpIovec = type { ptr, i64 }
%UpTimeval = type { i64, i64 }
%UpAioLoop = type { i32, i32, i32, ptr }
%UpFdQueue = type { i32, i32, i32, i32, ptr }
%UpCancelCtx = type { i64, i64, ptr, ptr }
%UpRawPipe = type { [64 x i8], [64 x i8], [64 x i8], ptr, i64, i64, i64, i64, i8 }

@up_g_net_last_rc = internal thread_local global i64 0, align 8
@up_g_net_rx_buf = internal thread_local global [131072 x i8] zeroinitializer, align 16
@up_g_net_tx_buf = internal thread_local global [16416 x i8] zeroinitializer, align 16
@up_g_aio_evbuf  = internal thread_local global [512 x <{ i32, i64 }>] zeroinitializer, align 16
@up_g_udp_peer_host = internal thread_local global [64 x i8] zeroinitializer, align 16
@up_g_udp_peer_port = internal thread_local global i64 0, align 8
; @up_g_sigpipe_ign and @up_net_ignore_sigpipe defined in stdlib.ll
@.net_udp_type = private unnamed_addr constant [10 x i8] c"UdpSocket\00", align 1
@.net_probe_ip = private unnamed_addr constant [8 x i8] c"1.1.1.1\00", align 1
@.net_loopback_ip = private unnamed_addr constant [10 x i8] c"127.0.0.1\00", align 1

@.net_cancel_default = private unnamed_addr constant [10 x i8] c"cancelled\00", align 1
@.net_cancel_timeout = private unnamed_addr constant [18 x i8] c"deadline_exceeded\00", align 1
@.net_proc_statm     = private unnamed_addr constant [17 x i8] c"/proc/self/statm\00", align 1
@.net_b64_alpha      = private unnamed_addr constant [65 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/\00", align 1

; @up_net_ignore_sigpipe defined in stdlib.ll so process/http/net always resolve it

define internal i32 @up_net_safe_fd32(i64 %fd64) alwaysinline nounwind {
entry:
  %bad_lo = icmp slt i64 %fd64, 0
  %bad_hi = icmp sgt i64 %fd64, 2147483647
  %bad = or i1 %bad_lo, %bad_hi
  %t = trunc i64 %fd64 to i32
  %res = select i1 %bad, i32 -1, i32 %t
  ret i32 %res
}

define internal i32 @up_net_get_errno() inlinehint {
entry:
  %ep = call ptr @__errno_location()
  %e = load i32, ptr %ep
  ret i32 %e
}

define internal i1 @up_net_set_nonblocking(i64 %fd64, i1 %enable) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %fl = call i32 (i32, i32, ...) @fcntl(i32 %fd, i32 3)
  %bad = icmp slt i32 %fl, 0
  br i1 %bad, label %fail, label %apply
apply:
  %setv = or i32 %fl, 2048
  %clrv = and i32 %fl, -2049
  %nfl = select i1 %enable, i32 %setv, i32 %clrv
  %rc = call i32 (i32, i32, ...) @fcntl(i32 %fd, i32 4, i32 %nfl)
  %ok = icmp sge i32 %rc, 0
  ret i1 %ok
fail:
  ret i1 false
}

define internal i1 @up_net_set_nodelay(i64 %fd64, i1 %enable) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %val = alloca i32, align 4
  %v = select i1 %enable, i32 1, i32 0
  store i32 %v, ptr %val
  %rc = call i32 @setsockopt(i32 %fd, i32 6, i32 1, ptr %val, i32 4)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_net_set_keepalive(i64 %fd64, i1 %enable) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %val = alloca i32, align 4
  %v = select i1 %enable, i32 1, i32 0
  store i32 %v, ptr %val
  %rc = call i32 @setsockopt(i32 %fd, i32 1, i32 9, ptr %val, i32 4)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_net_set_timeout(i64 %fd64, i64 %read_ms, i64 %write_ms) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %bad_fd = icmp slt i32 %fd, 0
  br i1 %bad_fd, label %fail, label %init
init:
  %tv = alloca %UpTimeval, align 8
  %sp = getelementptr %UpTimeval, ptr %tv, i32 0, i32 0
  %up = getelementptr %UpTimeval, ptr %tv, i32 0, i32 1
  %has_r = icmp sge i64 %read_ms, 0
  br i1 %has_r, label %set_r, label %chk_w
set_r:
  %rs = sdiv i64 %read_ms, 1000
  %rrem = srem i64 %read_ms, 1000
  %rus = mul i64 %rrem, 1000
  store i64 %rs, ptr %sp
  store i64 %rus, ptr %up
  %rc1 = call i32 @setsockopt(i32 %fd, i32 1, i32 20, ptr %tv, i32 16)
  %r_ok = icmp eq i32 %rc1, 0
  br i1 %r_ok, label %chk_w, label %fail
chk_w:
  %has_w = icmp sge i64 %write_ms, 0
  br i1 %has_w, label %set_w, label %done
set_w:
  %ws = sdiv i64 %write_ms, 1000
  %wrem = srem i64 %write_ms, 1000
  %wus = mul i64 %wrem, 1000
  store i64 %ws, ptr %sp
  store i64 %wus, ptr %up
  %rc2 = call i32 @setsockopt(i32 %fd, i32 1, i32 21, ptr %tv, i32 16)
  %w_ok = icmp eq i32 %rc2, 0
  br i1 %w_ok, label %done, label %fail
fail:
  ret i1 false
done:
  ret i1 true
}

define internal i64 @up_net_listen_impl(ptr %host, i64 %port, i64 %backlog_in, i1 %nonblock) {
entry:
  call void @up_net_ignore_sigpipe()
  %p_neg = icmp slt i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_neg, %p_hi
  br i1 %p_bad, label %err_ret, label %do_sock
do_sock:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sbad = icmp slt i32 %fd, 0
  br i1 %sbad, label %err_ret, label %opts
opts:
  %one = alloca i32, align 4
  store i32 1, ptr %one
  %so1 = call i32 @setsockopt(i32 %fd, i32 1, i32 2, ptr %one, i32 4)
  %so2 = call i32 @setsockopt(i32 %fd, i32 1, i32 15, ptr %one, i32 4)
  %so3 = call i32 @setsockopt(i32 %fd, i32 6, i32 1, ptr %one, i32 4)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %h0 = load i8, ptr %host
  %h_empty = icmp eq i8 %h0, 0
  br i1 %h_empty, label %do_bind, label %parse_ip
parse_ip:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %adr_p)
  %ip_bad = icmp ne i32 %ip, 1
  br i1 %ip_bad, label %err_close, label %do_bind
do_bind:
  %brc = call i32 @bind(i32 %fd, ptr %sa, i32 16)
  %bbad = icmp slt i32 %brc, 0
  br i1 %bbad, label %err_close, label %do_listen
do_listen:
  %le0 = icmp sle i64 %backlog_in, 0
  %bl64 = select i1 %le0, i64 4096, i64 %backlog_in
  %bl32 = trunc i64 %bl64 to i32
  %lrc = call i32 @listen(i32 %fd, i32 %bl32)
  %lbad = icmp slt i32 %lrc, 0
  br i1 %lbad, label %err_close, label %maybe_nb
maybe_nb:
  %fd64 = sext i32 %fd to i64
  br i1 %nonblock, label %set_nb, label %ok_ret
set_nb:
  %nbok = call i1 @up_net_set_nonblocking(i64 %fd64, i1 true)
  br label %ok_ret
ok_ret:
  ret i64 %fd64
err_close:
  %cl = call i32 @close(i32 %fd)
  br label %err_ret
err_ret:
  ret i64 -1
}

define internal i64 @up_net_listen_reuse(ptr %host, i64 %port, i64 %backlog) {
entry:
  %r = call i64 @up_net_listen_impl(ptr %host, i64 %port, i64 %backlog, i1 true)
  ret i64 %r
}

define internal i64 @up_net_listen_blocking(ptr %host, i64 %port, i64 %backlog) {
entry:
  %r = call i64 @up_net_listen_impl(ptr %host, i64 %port, i64 %backlog, i1 false)
  ret i64 %r
}

define internal i64 @up_net_accept_nb(i64 %lfd64) {
entry:
  %lfd = call i32 @up_net_safe_fd32(i64 %lfd64)
  ; SOCK_NONBLOCK (2048) | SOCK_CLOEXEC (524288) = 526336
  %cfd = call i32 @accept4(i32 %lfd, ptr null, ptr null, i32 526336)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %ret_neg, label %setup
setup:
  %cfd64 = sext i32 %cfd to i64
  %nd = call i1 @up_net_set_nodelay(i64 %cfd64, i1 true)
  ret i64 %cfd64
ret_neg:
  ret i64 -1
}

define internal i64 @up_net_accept(i64 %lfd64) {
entry:
  %lfd = call i32 @up_net_safe_fd32(i64 %lfd64)
  %cfd = call i32 @accept(i32 %lfd, ptr null, ptr null)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %ret_neg, label %setup
setup:
  %cfd64 = sext i32 %cfd to i64
  %nd = call i1 @up_net_set_nodelay(i64 %cfd64, i1 true)
  ret i64 %cfd64
ret_neg:
  ret i64 -1
}

define internal i1 @up_net_resolve_ipv4(ptr %host, ptr %out_addr) {
entry:
  %isnull = icmp eq ptr %host, null
  br i1 %isnull, label %fail, label %try_pton
try_pton:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %out_addr)
  %is_ip = icmp eq i32 %ip, 1
  br i1 %is_ip, label %ok, label %try_dns
try_dns:
  %hints = alloca [64 x i8], align 8
  call void @llvm.memset.p0.i64(ptr %hints, i8 0, i64 64, i1 false)
  %fam_p = getelementptr i8, ptr %hints, i64 4
  store i32 2, ptr %fam_p, align 4
  %sock_p = getelementptr i8, ptr %hints, i64 8
  store i32 1, ptr %sock_p, align 4
  %res_p = alloca ptr, align 8
  store ptr null, ptr %res_p, align 8
  %rc = call i32 @getaddrinfo(ptr %host, ptr null, ptr %hints, ptr %res_p)
  %bad = icmp ne i32 %rc, 0
  br i1 %bad, label %fail, label %got_res
got_res:
  %res = load ptr, ptr %res_p, align 8
  %rnull = icmp eq ptr %res, null
  br i1 %rnull, label %fail, label %pick_sa
pick_sa:
  ; With ai_flags == 0 (no AI_CANONNAME): Linux places ai_addr at +24 (ai_canonname=null at +32);
  ; macOS/iOS/Windows place ai_canonname=null at +24 and ai_addr at +32.
  %p24p = getelementptr i8, ptr %res, i64 24
  %p24 = load ptr, ptr %p24p, align 8
  %p32p = getelementptr i8, ptr %res, i64 32
  %p32 = load ptr, ptr %p32p, align 8
  %use24 = icmp ne ptr %p24, null
  %sa = select i1 %use24, ptr %p24, ptr %p32
  %sanull = icmp eq ptr %sa, null
  br i1 %sanull, label %free_fail, label %copy_addr
copy_addr:
  %sin_addr_p = getelementptr i8, ptr %sa, i64 4
  %v4 = load i32, ptr %sin_addr_p, align 4
  store i32 %v4, ptr %out_addr, align 4
  call void @freeaddrinfo(ptr %res)
  br label %ok
free_fail:
  call void @freeaddrinfo(ptr %res)
  br label %fail
ok:
  ret i1 true
fail:
  ret i1 false
}

define internal ptr @up_net_resolve(ptr %host) {
entry:
  %addr = alloca i32, align 4
  store i32 0, ptr %addr, align 4
  %ok = call i1 @up_net_resolve_ipv4(ptr %host, ptr %addr)
  br i1 %ok, label %fmt, label %emp
fmt:
  %buf = alloca [64 x i8], align 1
  %p = call ptr @inet_ntop(i32 2, ptr %addr, ptr %buf, i32 64)
  %pnull = icmp eq ptr %p, null
  br i1 %pnull, label %emp, label %mk
mk:
  %n = call i64 @strlen(ptr %p)
  %s = call ptr @up_str_copy_scope(ptr %p, i64 %n)
  ret ptr %s
emp:
  ret ptr @.rt_str_empty
}

define internal i64 @up_net_connect(ptr %host, i64 %port) {
entry:
  call void @up_net_ignore_sigpipe()
  %p_lo = icmp sle i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_lo, %p_hi
  br i1 %p_bad, label %err_ret, label %mk_sock
mk_sock:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sbad = icmp slt i32 %fd, 0
  br i1 %sbad, label %err_ret, label %do_conn
do_conn:
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %rok = call i1 @up_net_resolve_ipv4(ptr %host, ptr %adr_p)
  br i1 %rok, label %try_conn, label %err_close
try_conn:
  %crc = call i32 @connect(i32 %fd, ptr %sa, i32 16)
  %cbad = icmp slt i32 %crc, 0
  br i1 %cbad, label %err_close, label %ok
ok:
  %fd64 = sext i32 %fd to i64
  %nd = call i1 @up_net_set_nodelay(i64 %fd64, i1 true)
  ret i64 %fd64
err_close:
  %cl = call i32 @close(i32 %fd)
  br label %err_ret
err_ret:
  ret i64 -1
}

define internal i64 @up_net_port(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %p = call i64 @up_raw_sock_port(i32 %fd)
  ret i64 %p
}

define internal i64 @up_net_last_status() alwaysinline nounwind {
entry:
  %v = load i64, ptr @up_g_net_last_rc
  ret i64 %v
}

define internal ptr @up_net_read_fd(i64 %fd64, i64 %max_in) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %bad_fd, label %go_fd
bad_fd:
  store i64 -1, ptr @up_g_net_last_rc
  ret ptr @.rt_str_empty
go_fd:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %le0 = icmp sle i64 %max_in, 0
  %m1 = select i1 %le0, i64 4096, i64 %max_in
  %big = icmp ugt i64 %m1, 131072
  %cap = select i1 %big, i64 131072, i64 %m1
  %n = call i64 @recv(i32 %fd, ptr @up_g_net_rx_buf, i64 %cap, i32 0)
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %got_bytes, label %no_bytes
got_bytes:
  store i64 %n, ptr @up_g_net_last_rc
  %s = call ptr @up_str_alloc(i64 %n)
  %cp = call ptr @memcpy(ptr %s, ptr @up_g_net_rx_buf, i64 %n)
  ret ptr %s
no_bytes:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %eof_blk, label %err_blk
eof_blk:
  store i64 0, ptr @up_g_net_last_rc
  ret ptr @.rt_str_empty
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret ptr @.rt_str_empty
}

define internal i64 @up_net_write_fd(i64 %fd64, ptr %data) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %bad_fd, label %go_fd
bad_fd:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
go_fd:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %len = call i64 @up_str_len(ptr %data)
  %is0 = icmp eq i64 %len, 0
  br i1 %is0, label %ret0, label %do_send
ret0:
  store i64 0, ptr @up_g_net_last_rc
  ret i64 0
do_send:
  %w = call i64 @send(i32 %fd, ptr %data, i64 %len, i32 16384)
  %ok = icmp sge i64 %w, 0
  br i1 %ok, label %ok_blk, label %err_blk
ok_blk:
  store i64 %w, ptr @up_g_net_last_rc
  ret i64 %w
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret i64 %rc
}

define internal i64 @up_net_write_slice_fd(i64 %fd64, ptr %data, i64 %off, i64 %n_in) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %bad_fd, label %go_fd
bad_fd:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
go_fd:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %len = call i64 @up_str_len(ptr %data)
  %bad_off = icmp slt i64 %off, 0
  %past = icmp sge i64 %off, %len
  %le0 = icmp sle i64 %n_in, 0
  %skip0 = or i1 %bad_off, %past
  %skip = or i1 %skip0, %le0
  br i1 %skip, label %ret0, label %clamp
ret0:
  store i64 0, ptr @up_g_net_last_rc
  ret i64 0
clamp:
  %avail = sub i64 %len, %off
  %over = icmp sgt i64 %n_in, %avail
  %cnt = select i1 %over, i64 %avail, i64 %n_in
  %ptr_off = getelementptr i8, ptr %data, i64 %off
  %w = call i64 @send(i32 %fd, ptr %ptr_off, i64 %cnt, i32 16384)
  %ok = icmp sge i64 %w, 0
  br i1 %ok, label %ok_blk, label %err_blk
ok_blk:
  store i64 %w, ptr @up_g_net_last_rc
  ret i64 %w
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret i64 %rc
}

define internal i64 @up_net_write_all_fd(i64 %fd64, ptr %data) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_hi = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_hi
  br i1 %fd_bad, label %bad_fd, label %go_fd
bad_fd:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
go_fd:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %len = call i64 @up_str_len(ptr %data)
  br label %loop
loop:
  %off = phi i64 [ 0, %go_fd ], [ %off2, %cont ], [ %off, %retry_wait ]
  %done = icmp uge i64 %off, %len
  br i1 %done, label %ok_done, label %step
step:
  %rem = sub i64 %len, %off
  %p = getelementptr i8, ptr %data, i64 %off
  %w = call i64 @send(i32 %fd, ptr %p, i64 %rem, i32 16384)
  %pos = icmp sgt i64 %w, 0
  br i1 %pos, label %cont, label %chk_err
cont:
  %off2 = add i64 %off, %w
  br label %loop
chk_err:
  %en = call i32 @up_net_get_errno()
  %is_intr = icmp eq i32 %en, 4
  %is_again = icmp eq i32 %en, 11
  %retry = or i1 %is_intr, %is_again
  br i1 %retry, label %retry_wait, label %fail
retry_wait:
  %y = call i32 @sched_yield()
  br label %loop
ok_done:
  store i64 %len, ptr @up_g_net_last_rc
  ret i64 %len
fail:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
}

; Zero-copy scatter-gather writev(2) for HTTP response header + body (handles partial writes & EAGAIN)
define internal i64 @up_net_writev2_fd(i64 %fd64, ptr %head, ptr %body) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %hlen = call i64 @up_str_len(ptr %head)
  %blen = call i64 @up_str_len(ptr %body)
  %total = add i64 %hlen, %blen
  %is_zero = icmp sle i64 %total, 0
  br i1 %is_zero, label %ret_zero, label %chk_contig
ret_zero:
  store i64 0, ptr @up_g_net_last_rc
  ret i64 0
chk_contig:
  %fits_tx = icmp sle i64 %total, 16384
  br i1 %fits_tx, label %fast_contig, label %init_iov
fast_contig:
  %has_h = icmp sgt i64 %hlen, 0
  br i1 %has_h, label %cp_h, label %chk_b
cp_h:
  %cph = call ptr @memcpy(ptr @up_g_net_tx_buf, ptr %head, i64 %hlen)
  br label %chk_b
chk_b:
  %has_b = icmp sgt i64 %blen, 0
  br i1 %has_b, label %cp_b, label %send_contig
cp_b:
  %dst_b = getelementptr i8, ptr @up_g_net_tx_buf, i64 %hlen
  %cpb = call ptr @memcpy(ptr %dst_b, ptr %body, i64 %blen)
  br label %send_contig
send_contig:
  %wc = call i64 @up_net_send_raw_all(i32 %fd, ptr @up_g_net_tx_buf, i64 %total)
  store i64 %wc, ptr @up_g_net_last_rc
  ret i64 %wc
init_iov:
  %iov = alloca [2 x %UpIovec], align 8
  %p0 = getelementptr [2 x %UpIovec], ptr %iov, i64 0, i64 0, i32 0
  %l0 = getelementptr [2 x %UpIovec], ptr %iov, i64 0, i64 0, i32 1
  %p1 = getelementptr [2 x %UpIovec], ptr %iov, i64 0, i64 1, i32 0
  %l1 = getelementptr [2 x %UpIovec], ptr %iov, i64 0, i64 1, i32 1
  store ptr %head, ptr %p0
  store i64 %hlen, ptr %l0
  store ptr %body, ptr %p1
  store i64 %blen, ptr %l1
  %w0 = call i64 @writev(i32 %fd, ptr %iov, i32 2)
  %all_ok = icmp eq i64 %w0, %total
  br i1 %all_ok, label %ok_full, label %check_first
ok_full:
  store i64 %total, ptr @up_g_net_last_rc
  ret i64 %total
check_first:
  %gt0 = icmp sgt i64 %w0, 0
  br i1 %gt0, label %loop_init, label %first_err
first_err:
  %en0 = call i32 @up_net_get_errno()
  %ag0 = icmp eq i32 %en0, 11
  %in0 = icmp eq i32 %en0, 4
  %ret0 = or i1 %ag0, %in0
  br i1 %ret0, label %loop_zero, label %err_blk
loop_zero:
  %y0 = call i32 @sched_yield()
  br label %loop_hdr
loop_init:
  br label %loop_hdr
loop_hdr:
  %sent = phi i64 [ %w0, %loop_init ], [ 0, %loop_zero ], [ %sent_n, %loop_adv ], [ %sent, %loop_yield ]
  %done = icmp sge i64 %sent, %total
  br i1 %done, label %ok_full, label %prep_rem
prep_rem:
  %in_head = icmp slt i64 %sent, %hlen
  br i1 %in_head, label %both_vecs, label %body_only
both_vecs:
  %hptr = getelementptr i8, ptr %head, i64 %sent
  %hrem = sub i64 %hlen, %sent
  store ptr %hptr, ptr %p0
  store i64 %hrem, ptr %l0
  store ptr %body, ptr %p1
  store i64 %blen, ptr %l1
  %w1 = call i64 @writev(i32 %fd, ptr %iov, i32 2)
  br label %chk_w
body_only:
  %boff = sub i64 %sent, %hlen
  %bptr = getelementptr i8, ptr %body, i64 %boff
  %brem = sub i64 %blen, %boff
  %w2 = call i64 @send(i32 %fd, ptr %bptr, i64 %brem, i32 16384)
  br label %chk_w
chk_w:
  %w = phi i64 [ %w1, %both_vecs ], [ %w2, %body_only ]
  %wok = icmp sgt i64 %w, 0
  br i1 %wok, label %loop_adv, label %loop_err
loop_adv:
  %sent_n = add i64 %sent, %w
  br label %loop_hdr
loop_err:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  br i1 %retry, label %loop_yield, label %err_blk
loop_yield:
  %y = call i32 @sched_yield()
  br label %loop_hdr
err_blk:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
}

; Kernel zero-copy sendfile(2) with explicit offset & byte count (supports Range and Keep-Alive)
define internal i64 @up_net_sendfile_fd(i64 %sock_fd64, i64 %file_fd64, i64 %offset, i64 %count) {
entry:
  %sfd = call i32 @up_net_safe_fd32(i64 %sock_fd64)
  %ffd = call i32 @up_net_safe_fd32(i64 %file_fd64)
  %off_box = alloca i64, align 8
  store i64 %offset, ptr %off_box
  %w = call i64 @sendfile(i32 %sfd, i32 %ffd, ptr %off_box, i64 %count)
  %ok = icmp sge i64 %w, 0
  br i1 %ok, label %ok_blk, label %err_blk
ok_blk:
  store i64 %w, ptr @up_g_net_last_rc
  ret i64 %w
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret i64 %rc
}

; Coalesced HTTP header (MSG_NOSIGNAL|MSG_MORE) + kernel zero-copy sendfile(2)
define internal i64 @up_net_sendfile_resp_fd(i64 %sock_fd64, ptr %hdr, i64 %file_fd64, i64 %offset, i64 %count) {
entry:
  %sfd = call i32 @up_net_safe_fd32(i64 %sock_fd64)
  %ffd = call i32 @up_net_safe_fd32(i64 %file_fd64)
  %hlen = call i64 @up_str_len(ptr %hdr)
  %has_body = icmp sgt i64 %count, 0
  ; MSG_NOSIGNAL (16384) | MSG_MORE (32768) = 49152 when body follows
  %flags = select i1 %has_body, i32 49152, i32 16384
  br label %hdr_loop
hdr_loop:
  %hdone = phi i64 [ 0, %entry ], [ %hdone_n, %hdr_adv ]
  %hrem = sub i64 %hlen, %hdone
  %hfin = icmp sle i64 %hrem, 0
  br i1 %hfin, label %body_init, label %hdr_send
hdr_send:
  %hptr = getelementptr i8, ptr %hdr, i64 %hdone
  %hw = call i64 @send(i32 %sfd, ptr %hptr, i64 %hrem, i32 %flags)
  %hok = icmp sgt i64 %hw, 0
  br i1 %hok, label %hdr_adv, label %hdr_err
hdr_adv:
  %hdone_n = add i64 %hdone, %hw
  br label %hdr_loop
hdr_err:
  %hen = call i32 @up_net_get_errno()
  %h_ag = icmp eq i32 %hen, 11
  %h_in = icmp eq i32 %hen, 4
  %h_ret = or i1 %h_ag, %h_in
  br i1 %h_ret, label %hdr_send, label %fail_ret
body_init:
  br i1 %has_body, label %sf_init, label %ret_zero
sf_init:
  %off_box = alloca i64, align 8
  store i64 %offset, ptr %off_box
  br label %sf_loop
sf_loop:
  %sent = phi i64 [ 0, %sf_init ], [ %sent_n, %sf_adv ]
  %rem = sub i64 %count, %sent
  %done = icmp sle i64 %rem, 0
  br i1 %done, label %sf_ok, label %sf_call
sf_call:
  %sw = call i64 @sendfile(i32 %sfd, i32 %ffd, ptr %off_box, i64 %rem)
  %sok = icmp sgt i64 %sw, 0
  br i1 %sok, label %sf_adv, label %sf_err
sf_adv:
  %sent_n = add i64 %sent, %sw
  br label %sf_loop
sf_err:
  %sz0 = icmp eq i64 %sw, 0
  br i1 %sz0, label %sf_ok, label %sf_errno
sf_errno:
  %sen = call i32 @up_net_get_errno()
  %s_ag = icmp eq i32 %sen, 11
  %s_in = icmp eq i32 %sen, 4
  %s_ret = or i1 %s_ag, %s_in
  br i1 %s_ret, label %sf_call, label %fail_ret
sf_ok:
  ret i64 %sent
ret_zero:
  ret i64 0
fail_ret:
  ret i64 -1
}

; Fast native RFC 6455 XOR unmask into a single exact-sized string allocation
define internal ptr @up_net_ws_unmask(ptr %raw, i64 %data_off, i64 %pay_len, i64 %mask_off) {
entry:
  %le0 = icmp sle i64 %pay_len, 0
  %neg_d = icmp slt i64 %data_off, 0
  %neg_m = icmp slt i64 %mask_off, 0
  %b0 = or i1 %le0, %neg_d
  %b1 = or i1 %b0, %neg_m
  br i1 %b1, label %ret_empty, label %chk_bounds
chk_bounds:
  %rlen = call i64 @up_str_len(ptr %raw)
  %d_oob = icmp ugt i64 %data_off, %rlen
  %m_oob = icmp ugt i64 %mask_off, %rlen
  %b2 = or i1 %d_oob, %m_oob
  br i1 %b2, label %ret_empty, label %chk_rem
chk_rem:
  %drem = sub i64 %rlen, %data_off
  %mrem = sub i64 %rlen, %mask_off
  %d_short = icmp ugt i64 %pay_len, %drem
  %m_short = icmp ult i64 %mrem, 4
  %b3 = or i1 %d_short, %m_short
  br i1 %b3, label %ret_empty, label %alloc
ret_empty:
  ret ptr @.rt_str_empty
alloc:
  %out = call ptr @up_str_alloc(i64 %pay_len)
  %mp = getelementptr i8, ptr %raw, i64 %mask_off
  %m0 = load i8, ptr %mp
  %mp1 = getelementptr i8, ptr %mp, i64 1
  %m1 = load i8, ptr %mp1
  %mp2 = getelementptr i8, ptr %mp, i64 2
  %m2 = load i8, ptr %mp2
  %mp3 = getelementptr i8, ptr %mp, i64 3
  %m3 = load i8, ptr %mp3
  %src = getelementptr i8, ptr %raw, i64 %data_off
  ; Build 4-byte mask word in i32 (little-endian) and 8-byte mask in i64
  %m32 = load i32, ptr %mp, align 1
  %m64_lo = zext i32 %m32 to i64
  %m64_hi = shl i64 %m64_lo, 32
  %m64 = or i64 %m64_lo, %m64_hi
  br label %loop8
loop8:
  %i8 = phi i64 [ 0, %alloc ], [ %i8_n, %step8 ]
  %rem8 = sub i64 %pay_len, %i8
  %can8 = icmp sge i64 %rem8, 8
  br i1 %can8, label %step8, label %tail_loop
step8:
  %sp8 = getelementptr i8, ptr %src, i64 %i8
  %dp8 = getelementptr i8, ptr %out, i64 %i8
  %v8 = load i64, ptr %sp8, align 1
  %x8 = xor i64 %v8, %m64
  store i64 %x8, ptr %dp8, align 1
  %i8_n = add i64 %i8, 8
  br label %loop8
tail_loop:
  %i = phi i64 [ %i8, %loop8 ], [ %i_n, %tail_body ]
  %done = icmp sge i64 %i, %pay_len
  br i1 %done, label %fin, label %tail_body
tail_body:
  %sp1 = getelementptr i8, ptr %src, i64 %i
  %dp1 = getelementptr i8, ptr %out, i64 %i
  %vb = load i8, ptr %sp1
  %r4 = and i64 %i, 3
  %is1 = icmp eq i64 %r4, 1
  %is2 = icmp eq i64 %r4, 2
  %is3 = icmp eq i64 %r4, 3
  %mk1 = select i1 %is1, i8 %m1, i8 %m0
  %mk2 = select i1 %is2, i8 %m2, i8 %mk1
  %mk3 = select i1 %is3, i8 %m3, i8 %mk2
  %xb = xor i8 %vb, %mk3
  store i8 %xb, ptr %dp1
  %i_n = add i64 %i, 1
  br label %tail_loop
fin:
  ret ptr %out
}

; Internal raw send-all helper with MSG_NOSIGNAL (16384) and EINTR/EAGAIN retry
define internal i64 @up_net_send_raw_all(i32 %fd, ptr %buf, i64 %len) inlinehint {
entry:
  br label %loop
loop:
  %off = phi i64 [ 0, %entry ], [ %off2, %cont ], [ %off, %retry_wait ]
  %tries = phi i32 [ 0, %entry ], [ 0, %cont ], [ %tries2, %retry_wait ]
  %done = icmp uge i64 %off, %len
  br i1 %done, label %ok_done, label %step
step:
  %rem = sub i64 %len, %off
  %p = getelementptr i8, ptr %buf, i64 %off
  %w = call i64 @send(i32 %fd, ptr %p, i64 %rem, i32 16384)
  %pos = icmp sgt i64 %w, 0
  br i1 %pos, label %cont, label %chk_err
cont:
  %off2 = add i64 %off, %w
  br label %loop
chk_err:
  %en = call i32 @up_net_get_errno()
  %is_intr = icmp eq i32 %en, 4
  %is_again_l = icmp eq i32 %en, 11
  %is_again_d = icmp eq i32 %en, 35
  %is_again = or i1 %is_again_l, %is_again_d
  %retry = or i1 %is_intr, %is_again
  %under = icmp slt i32 %tries, 4096
  %can_retry = and i1 %retry, %under
  br i1 %can_retry, label %retry_wait, label %fail
retry_wait:
  %tries2 = add i32 %tries, 1
  %y = call i32 @sched_yield()
  br label %loop
ok_done:
  ret i64 %len
fail:
  ret i64 -1
}

; Copy last raw rx buffer bytes (populated when ws_echo_fd returns -3 for fallback)
define internal ptr @up_net_last_read_buf() {
entry:
  %n0 = load i64, ptr @up_g_net_last_rc
  %pos = icmp sgt i64 %n0, 0
  br i1 %pos, label %cp_blk, label %ret_emp
cp_blk:
  %too_big = icmp ugt i64 %n0, 131072
  %n = select i1 %too_big, i64 131072, i64 %n0
  %s = call ptr @up_str_alloc(i64 %n)
  %cp = call ptr @memcpy(ptr %s, ptr @up_g_net_rx_buf, i64 %n)
  ret ptr %s
ret_emp:
  ret ptr @.rt_str_empty
}

; Zero-alloc direct TCP echo: recv into TLS rx buffer and send straight back with MSG_NOSIGNAL
define internal i64 @up_net_echo_once_fd(i64 %fd64, i64 %max_in) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %le0 = icmp sle i64 %max_in, 0
  %m1 = select i1 %le0, i64 16384, i64 %max_in
  %big = icmp ugt i64 %m1, 131072
  %cap = select i1 %big, i64 131072, i64 %m1
  %n = call i64 @recv(i32 %fd, ptr @up_g_net_rx_buf, i64 %cap, i32 0)
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %do_send, label %no_bytes
do_send:
  %w = call i64 @up_net_send_raw_all(i32 %fd, ptr @up_g_net_rx_buf, i64 %n)
  store i64 %w, ptr @up_g_net_last_rc
  ret i64 %w
no_bytes:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %eof_blk, label %err_blk
eof_blk:
  store i64 0, ptr @up_g_net_last_rc
  ret i64 0
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret i64 %rc
}

; Fast RFC 6455 WebSocket single-syscall contiguous frame writer (MSG_NOSIGNAL + partial-write safe)
define internal i64 @up_net_write_ws_frame_fd(i64 %fd64, i64 %opcode, i1 %fin, ptr %payload) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %plen = call i64 @up_str_len(ptr %payload)
  %fits = icmp sle i64 %plen, 16384
  br i1 %fits, label %fast_contig, label %slow_iov
fast_contig:
  %op4 = and i64 %opcode, 15
  %fbit = select i1 %fin, i64 128, i64 0
  %b0_64 = or i64 %op4, %fbit
  %b0 = trunc i64 %b0_64 to i8
  store i8 %b0, ptr @up_g_net_tx_buf
  %is_sm = icmp slt i64 %plen, 126
  br i1 %is_sm, label %fc_sm, label %fc_med
fc_sm:
  %b1s = trunc i64 %plen to i8
  %p1s = getelementptr i8, ptr @up_g_net_tx_buf, i64 1
  store i8 %b1s, ptr %p1s
  br label %fc_copy
fc_med:
  %p1m = getelementptr i8, ptr @up_g_net_tx_buf, i64 1
  store i8 126, ptr %p1m
  %hi_m = lshr i64 %plen, 8
  %b2m = trunc i64 %hi_m to i8
  %b3m = trunc i64 %plen to i8
  %p2m = getelementptr i8, ptr @up_g_net_tx_buf, i64 2
  %p3m = getelementptr i8, ptr @up_g_net_tx_buf, i64 3
  store i8 %b2m, ptr %p2m
  store i8 %b3m, ptr %p3m
  br label %fc_copy
fc_copy:
  %hlen_fc = phi i64 [ 2, %fc_sm ], [ 4, %fc_med ]
  %has_pfc = icmp sgt i64 %plen, 0
  br i1 %has_pfc, label %fc_memcpy, label %fc_send
fc_memcpy:
  %dst_fc = getelementptr i8, ptr @up_g_net_tx_buf, i64 %hlen_fc
  %cp_fc = call ptr @memcpy(ptr %dst_fc, ptr %payload, i64 %plen)
  br label %fc_send
fc_send:
  %tot_fc = add i64 %hlen_fc, %plen
  %w_fc = call i64 @up_net_send_raw_all(i32 %fd, ptr @up_g_net_tx_buf, i64 %tot_fc)
  ret i64 %w_fc
slow_iov:
  %hdr = alloca [10 x i8], align 8
  %op4b = and i64 %opcode, 15
  %fbitb = select i1 %fin, i64 128, i64 0
  %b0b_64 = or i64 %op4b, %fbitb
  %b0b = trunc i64 %b0b_64 to i8
  store i8 %b0b, ptr %hdr
  %is_med2 = icmp sle i64 %plen, 65535
  br i1 %is_med2, label %h_med, label %h_big
h_med:
  %p1m2 = getelementptr i8, ptr %hdr, i64 1
  store i8 126, ptr %p1m2
  %hi_m2 = lshr i64 %plen, 8
  %b2m2 = trunc i64 %hi_m2 to i8
  %b3m2 = trunc i64 %plen to i8
  %p2m2 = getelementptr i8, ptr %hdr, i64 2
  %p3m2 = getelementptr i8, ptr %hdr, i64 3
  store i8 %b2m2, ptr %p2m2
  store i8 %b3m2, ptr %p3m2
  br label %do_write
h_big:
  %p1b = getelementptr i8, ptr %hdr, i64 1
  store i8 127, ptr %p1b
  %p2b = getelementptr i8, ptr %hdr, i64 2
  %p3b = getelementptr i8, ptr %hdr, i64 3
  %p4b = getelementptr i8, ptr %hdr, i64 4
  %p5b = getelementptr i8, ptr %hdr, i64 5
  store i8 0, ptr %p2b
  store i8 0, ptr %p3b
  store i8 0, ptr %p4b
  store i8 0, ptr %p5b
  %s24 = lshr i64 %plen, 24
  %s16 = lshr i64 %plen, 16
  %s8  = lshr i64 %plen, 8
  %b6 = trunc i64 %s24 to i8
  %b7 = trunc i64 %s16 to i8
  %b8 = trunc i64 %s8 to i8
  %b9 = trunc i64 %plen to i8
  %p6b = getelementptr i8, ptr %hdr, i64 6
  %p7b = getelementptr i8, ptr %hdr, i64 7
  %p8b = getelementptr i8, ptr %hdr, i64 8
  %p9b = getelementptr i8, ptr %hdr, i64 9
  store i8 %b6, ptr %p6b
  store i8 %b7, ptr %p7b
  store i8 %b8, ptr %p8b
  store i8 %b9, ptr %p9b
  br label %do_write
do_write:
  %hlen = phi i64 [ 4, %h_med ], [ 10, %h_big ]
  %wh = call i64 @up_net_send_raw_all(i32 %fd, ptr %hdr, i64 %hlen)
  %hbad = icmp slt i64 %wh, 0
  br i1 %hbad, label %fail_w, label %wp_go
wp_go:
  %wp = call i64 @up_net_send_raw_all(i32 %fd, ptr %payload, i64 %plen)
  ret i64 %wp
fail_w:
  ret i64 -1
}

; Zero-alloc RFC 6455 WebSocket fast echo directly from TLS rx -> TLS tx (handles coalesced multi-frames; returns -3 for lossless fallback on partial/control frames)
define internal i64 @up_net_ws_echo_fd(i64 %fd64, i64 %max_in) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %le0 = icmp sle i64 %max_in, 0
  %m1 = select i1 %le0, i64 16384, i64 %max_in
  %big = icmp ugt i64 %m1, 16384
  %cap = select i1 %big, i64 16384, i64 %m1
  %n = call i64 @recv(i32 %fd, ptr @up_g_net_rx_buf, i64 %cap, i32 0)
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %parse_init, label %no_bytes
no_bytes:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %eof_blk, label %err_blk
eof_blk:
  store i64 0, ptr @up_g_net_last_rc
  ret i64 0
err_blk:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %retry = or i1 %is_again, %is_intr
  %rc = select i1 %retry, i64 -2, i64 -1
  store i64 %rc, ptr @up_g_net_last_rc
  ret i64 %rc
parse_init:
  store i64 %n, ptr @up_g_net_last_rc
  br label %frame_loop
frame_loop:
  %off = phi i64 [ 0, %parse_init ], [ %off_next, %frame_next ]
  %tx_off = phi i64 [ 0, %parse_init ], [ %tx_next, %frame_next ]
  %frames = phi i64 [ 0, %parse_init ], [ %frames_next, %frame_next ]
  %done = icmp sge i64 %off, %n
  br i1 %done, label %flush_tx, label %chk_hdr
chk_hdr:
  %rem = sub i64 %n, %off
  %lt6 = icmp slt i64 %rem, 6
  br i1 %lt6, label %fallback, label %read_h2
read_h2:
  %p0 = getelementptr i8, ptr @up_g_net_rx_buf, i64 %off
  %b0 = load i8, ptr %p0
  %p1 = getelementptr i8, ptr %p0, i64 1
  %b1 = load i8, ptr %p1
  %fin_b = and i8 %b0, -128
  %is_fin = icmp ne i8 %fin_b, 0
  %opc = and i8 %b0, 15
  %is_txt = icmp eq i8 %opc, 1
  %is_bin = icmp eq i8 %opc, 2
  %is_data = or i1 %is_txt, %is_bin
  %msk_b = and i8 %b1, -128
  %is_msk = icmp ne i8 %msk_b, 0
  %ok0 = and i1 %is_fin, %is_data
  %ok1 = and i1 %ok0, %is_msk
  br i1 %ok1, label %dec_len, label %fallback
dec_len:
  %len7 = and i8 %b1, 127
  %is_sm = icmp ult i8 %len7, 126
  br i1 %is_sm, label %len_sm, label %chk_126
len_sm:
  %pl_sm = zext i8 %len7 to i64
  br label %have_len
chk_126:
  %is_126 = icmp eq i8 %len7, 126
  br i1 %is_126, label %len_126, label %fallback
len_126:
  %lt8 = icmp slt i64 %rem, 8
  br i1 %lt8, label %fallback, label %rd_126
rd_126:
  %p2 = getelementptr i8, ptr %p0, i64 2
  %p3 = getelementptr i8, ptr %p0, i64 3
  %b2 = load i8, ptr %p2
  %b3 = load i8, ptr %p3
  %b2_64 = zext i8 %b2 to i64
  %b3_64 = zext i8 %b3 to i64
  %hi = shl i64 %b2_64, 8
  %pl_126 = or i64 %hi, %b3_64
  %non_canon_126 = icmp slt i64 %pl_126, 126
  br i1 %non_canon_126, label %fallback, label %have_len
have_len:
  %plen = phi i64 [ %pl_sm, %len_sm ], [ %pl_126, %rd_126 ]
  %hdr_in = phi i64 [ 2, %len_sm ], [ 4, %rd_126 ]
  %mask_off = add i64 %off, %hdr_in
  %data_off = add i64 %mask_off, 4
  %need_in = add i64 %data_off, %plen
  %over_in = icmp sgt i64 %need_in, %n
  br i1 %over_in, label %fallback, label %chk_tx_cap
chk_tx_cap:
  %tx_need0 = add i64 %tx_off, %hdr_in
  %tx_need = add i64 %tx_need0, %plen
  %tx_over = icmp sgt i64 %tx_need, 16416
  br i1 %tx_over, label %fallback, label %emit_hdr
emit_hdr:
  %tp0 = getelementptr i8, ptr @up_g_net_tx_buf, i64 %tx_off
  store i8 %b0, ptr %tp0
  %tp1 = getelementptr i8, ptr %tp0, i64 1
  %out_sm = icmp slt i64 %plen, 126
  br i1 %out_sm, label %eh_sm, label %eh_126
eh_sm:
  %ob1 = trunc i64 %plen to i8
  store i8 %ob1, ptr %tp1
  br label %unmask_start
eh_126:
  store i8 126, ptr %tp1
  %ohi = lshr i64 %plen, 8
  %ob2 = trunc i64 %ohi to i8
  %ob3 = trunc i64 %plen to i8
  %tp2 = getelementptr i8, ptr %tp0, i64 2
  %tp3 = getelementptr i8, ptr %tp0, i64 3
  store i8 %ob2, ptr %tp2
  store i8 %ob3, ptr %tp3
  br label %unmask_start
unmask_start:
  %out_pay = getelementptr i8, ptr %tp0, i64 %hdr_in
  %src_pay = getelementptr i8, ptr @up_g_net_rx_buf, i64 %data_off
  %mp = getelementptr i8, ptr @up_g_net_rx_buf, i64 %mask_off
  %m32 = load i32, ptr %mp, align 1
  %m64_lo = zext i32 %m32 to i64
  %m64_hi = shl i64 %m64_lo, 32
  %m64 = or i64 %m64_lo, %m64_hi
  br label %u8_loop
u8_loop:
  %ui = phi i64 [ 0, %unmask_start ], [ %ui_n, %u8_step ]
  %urem = sub i64 %plen, %ui
  %ucan = icmp sge i64 %urem, 8
  br i1 %ucan, label %u8_step, label %u1_loop
u8_step:
  %sp8 = getelementptr i8, ptr %src_pay, i64 %ui
  %dp8 = getelementptr i8, ptr %out_pay, i64 %ui
  %v8 = load i64, ptr %sp8, align 1
  %x8 = xor i64 %v8, %m64
  store i64 %x8, ptr %dp8, align 1
  %ui_n = add i64 %ui, 8
  br label %u8_loop
u1_loop:
  %tj = phi i64 [ %ui, %u8_loop ], [ %tj_n, %u1_step ]
  %tdone = icmp sge i64 %tj, %plen
  br i1 %tdone, label %frame_next, label %u1_step
u1_step:
  %sp1 = getelementptr i8, ptr %src_pay, i64 %tj
  %dp1 = getelementptr i8, ptr %out_pay, i64 %tj
  %vb = load i8, ptr %sp1
  %r4 = and i64 %tj, 3
  %mkp = getelementptr i8, ptr %mp, i64 %r4
  %mk = load i8, ptr %mkp
  %xb = xor i8 %vb, %mk
  store i8 %xb, ptr %dp1
  %tj_n = add i64 %tj, 1
  br label %u1_loop
frame_next:
  %off_next = add i64 %need_in, 0
  %tx_next = add i64 %tx_need, 0
  %frames_next = add i64 %frames, 1
  br label %frame_loop
flush_tx:
  %w_tx = call i64 @up_net_send_raw_all(i32 %fd, ptr @up_g_net_tx_buf, i64 %tx_off)
  %w_bad = icmp slt i64 %w_tx, 0
  br i1 %w_bad, label %ret_err, label %ret_ok
ret_ok:
  ret i64 %frames
ret_err:
  store i64 -1, ptr @up_g_net_last_rc
  ret i64 -1
fallback:
  %has_flushed = icmp sgt i64 %frames, 0
  br i1 %has_flushed, label %flush_partial, label %ret_fb
flush_partial:
  %wp_tx = call i64 @up_net_send_raw_all(i32 %fd, ptr @up_g_net_tx_buf, i64 %tx_off)
  %wp_bad = icmp slt i64 %wp_tx, 0
  br i1 %wp_bad, label %ret_err, label %shift_rem
shift_rem:
  %rem_b = sub i64 %n, %off
  %src_rem = getelementptr i8, ptr @up_g_net_rx_buf, i64 %off
  %mv = call ptr @memmove(ptr @up_g_net_rx_buf, ptr %src_rem, i64 %rem_b)
  store i64 %rem_b, ptr @up_g_net_last_rc
  ret i64 -3
ret_fb:
  ret i64 -3
}

define internal i1 @up_net_set_quickack(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %one = alloca i32, align 4
  store i32 1, ptr %one
  %rc = call i32 @setsockopt(i32 %fd, i32 6, i32 12, ptr %one, i32 4)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i64 @up_net_open_read_fd(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i64 @up_net_file_size_fd(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %sz = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %r0 = call i64 @lseek(i32 %fd, i64 0, i32 0)
  ret i64 %sz
}

define internal i64 @up_net_close_fd(i64 %fd64) {
entry:
  %neg = icmp slt i64 %fd64, 0
  %hi = icmp sgt i64 %fd64, 2147483647
  %skip_c = or i1 %neg, %hi
  br i1 %skip_c, label %skip, label %do_cl
skip:
  ret i64 0
do_cl:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %rc = call i32 @close(i32 %fd)
  %rc64 = sext i32 %rc to i64
  ret i64 %rc64
}

define internal i64 @up_net_shutdown_write(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %rc = call i32 @shutdown(i32 %fd, i32 1)
  %rc64 = sext i32 %rc to i64
  ret i64 %rc64
}

; Non-blocking peer disconnect probe via MSG_PEEK | MSG_DONTWAIT
define internal i1 @up_net_peer_closed(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %b = alloca i8, align 1
  %n = call i64 @recv(i32 %fd, ptr %b, i64 1, i32 66)
  %eof = icmp eq i64 %n, 0
  br i1 %eof, label %ret_true, label %chk_neg
chk_neg:
  %neg = icmp slt i64 %n, 0
  br i1 %neg, label %chk_eagain, label %ret_false
chk_eagain:
  %en = call i32 @up_net_get_errno()
  %is_again = icmp eq i32 %en, 11
  %is_intr = icmp eq i32 %en, 4
  %alive = or i1 %is_again, %is_intr
  %dead = xor i1 %alive, true
  ret i1 %dead
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

; Raw UDP fd helpers
define internal i64 @up_net_udp_new() {
entry:
  %fd = call i32 @socket(i32 2, i32 2, i32 0)
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i64 @up_net_udp_bind(ptr %host, i64 %port) {
entry:
  %p_neg = icmp slt i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_neg, %p_hi
  br i1 %p_bad, label %err_ret, label %do_sock
do_sock:
  %fd = call i32 @socket(i32 2, i32 2, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %err_ret, label %do_bind
do_bind:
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
  %h0 = load i8, ptr %host
  %h_empty = icmp eq i8 %h0, 0
  br i1 %h_empty, label %call_bind, label %parse_ip
parse_ip:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %adr_p)
  %ip_bad = icmp ne i32 %ip, 1
  br i1 %ip_bad, label %err_cl, label %call_bind
call_bind:
  %brc = call i32 @bind(i32 %fd, ptr %sa, i32 16)
  %bbad = icmp slt i32 %brc, 0
  br i1 %bbad, label %err_cl, label %ok
ok:
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
err_cl:
  %cl = call i32 @close(i32 %fd)
  br label %err_ret
err_ret:
  ret i64 -1
}

define internal i64 @up_net_udp_send_to(i64 %fd64, ptr %host, i64 %port, ptr %data) {
entry:
  %fd_bad = icmp slt i64 %fd64, 0
  %p_neg = icmp sle i64 %port, 0
  %p_hi = icmp sgt i64 %port, 65535
  %b0 = or i1 %fd_bad, %p_neg
  %b1 = or i1 %b0, %p_hi
  br i1 %b1, label %err_ret, label %do_send
do_send:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %adr_p)
  %ip_bad = icmp ne i32 %ip, 1
  br i1 %ip_bad, label %err_ret, label %send_ok
send_ok:
  %len = call i64 @up_str_len(ptr %data)
  %n = call i64 @sendto(i32 %fd, ptr %data, i64 %len, i32 0, ptr %sa, i32 16)
  ret i64 %n
err_ret:
  ret i64 -1
}

define internal ptr @up_net_udp_recv_from(i64 %fd64, i64 %max_in) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %le0 = icmp sle i64 %max_in, 0
  %m1 = select i1 %le0, i64 4096, i64 %max_in
  %big = icmp ugt i64 %m1, 131072
  %cap = select i1 %big, i64 131072, i64 %m1
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %slen = alloca i32, align 4
  store i32 16, ptr %slen
  %n = call i64 @recvfrom(i32 %fd, ptr @up_g_net_rx_buf, i64 %cap, i32 0, ptr %sa, ptr %slen)
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %got, label %empty
got:
  store i64 %n, ptr @up_g_net_last_rc
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %np = load i16, ptr %prt_p
  %hp = call i16 @ntohs(i16 %np)
  %hp64 = zext i16 %hp to i64
  store i64 %hp64, ptr @up_g_udp_peer_port
  store i8 0, ptr @up_g_udp_peer_host
  %ntop = call ptr @inet_ntop(i32 2, ptr %adr_p, ptr @up_g_udp_peer_host, i32 64)
  %s = call ptr @up_str_alloc(i64 %n)
  %cp = call ptr @memcpy(ptr %s, ptr @up_g_net_rx_buf, i64 %n)
  ret ptr %s
empty:
  store i64 %n, ptr @up_g_net_last_rc
  ret ptr @.rt_str_empty
}

define internal ptr @up_net_udp_last_peer_host() {
entry:
  %n = call i64 @strlen(ptr @up_g_udp_peer_host)
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %emp, label %cp
emp:
  ret ptr @.rt_str_empty
cp:
  %s = call ptr @up_str_alloc(i64 %n)
  %m = call ptr @memcpy(ptr %s, ptr @up_g_udp_peer_host, i64 %n)
  ret ptr %s
}

define internal i64 @up_net_udp_last_peer_port() alwaysinline nounwind {
entry:
  %p = load i64, ptr @up_g_udp_peer_port
  ret i64 %p
}

define internal i1 @up_net_udp_set_broadcast(i64 %fd64, i1 %enable) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %val = alloca i32, align 4
  %v = select i1 %enable, i32 1, i32 0
  store i32 %v, ptr %val
  %rc = call i32 @setsockopt(i32 %fd, i32 1, i32 6, ptr %val, i32 4)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal ptr @up_net_peer_host(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %slen = alloca i32, align 4
  store i32 16, ptr %slen
  %rc = call i32 @getpeername(i32 %fd, ptr %sa, ptr %slen)
  %bad = icmp slt i32 %rc, 0
  br i1 %bad, label %emp, label %fmt
fmt:
  %buf = alloca [64 x i8], align 16
  store i8 0, ptr %buf
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  %p = call ptr @inet_ntop(i32 2, ptr %adr_p, ptr %buf, i32 64)
  %ok = icmp ne ptr %p, null
  br i1 %ok, label %cp, label %emp
cp:
  %n = call i64 @strlen(ptr %buf)
  %s = call ptr @up_str_alloc(i64 %n)
  %m = call ptr @memcpy(ptr %s, ptr %buf, i64 %n)
  ret ptr %s
emp:
  ret ptr @.rt_str_empty
}

define internal i64 @up_net_peer_port(i64 %fd64) {
entry:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %slen = alloca i32, align 4
  store i32 16, ptr %slen
  %rc = call i32 @getpeername(i32 %fd, ptr %sa, ptr %slen)
  %bad = icmp slt i32 %rc, 0
  br i1 %bad, label %ret0, label %ok
ok:
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %np = load i16, ptr %prt_p
  %hp = call i16 @ntohs(i16 %np)
  %p64 = zext i16 %hp to i64
  ret i64 %p64
ret0:
  ret i64 0
}

define internal i64 @up_net_connect_timeout(ptr %host, i64 %port, i64 %timeout_ms) {
entry:
  call void @up_net_ignore_sigpipe()
  %p_lo = icmp slt i64 %port, 1
  %p_hi = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_lo, %p_hi
  br i1 %p_bad, label %err_ret, label %do_sock
do_sock:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sbad = icmp slt i32 %fd, 0
  br i1 %sbad, label %err_ret, label %prep
prep:
  %fd64 = sext i32 %fd to i64
  %nb1 = call i1 @up_net_set_nonblocking(i64 %fd64, i1 true)
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %p16 = trunc i64 %port to i16
  %np = call i16 @htons(i16 %p16)
  store i16 %np, ptr %prt_p
  %rok = call i1 @up_net_resolve_ipv4(ptr %host, ptr %adr_p)
  br i1 %rok, label %do_conn, label %err_close
do_conn:
  %crc = call i32 @connect(i32 %fd, ptr %sa, i32 16)
  %imm_ok = icmp eq i32 %crc, 0
  br i1 %imm_ok, label %connected, label %chk_inprog
chk_inprog:
  %en = call i32 @up_net_get_errno()
  %is_inp = icmp eq i32 %en, 115
  %is_wb = icmp eq i32 %en, 11
  %waitable = or i1 %is_inp, %is_wb
  br i1 %waitable, label %do_poll, label %err_close
do_poll:
  %pfd = alloca { i32, i16, i16 }, align 4
  %p0 = getelementptr { i32, i16, i16 }, ptr %pfd, i32 0, i32 0
  %p1 = getelementptr { i32, i16, i16 }, ptr %pfd, i32 0, i32 1
  %p2 = getelementptr { i32, i16, i16 }, ptr %pfd, i32 0, i32 2
  store i32 %fd, ptr %p0
  store i16 4, ptr %p1
  store i16 0, ptr %p2
  %to_le = icmp sle i64 %timeout_ms, 0
  %to_cl0 = select i1 %to_le, i64 1000, i64 %timeout_ms
  %to_gt = icmp sgt i64 %to_cl0, 2147483647
  %to_cl = select i1 %to_gt, i64 2147483647, i64 %to_cl0
  %to32 = trunc i64 %to_cl to i32
  %prc = call i32 @poll(ptr %pfd, i64 1, i32 %to32)
  %pok = icmp sgt i32 %prc, 0
  br i1 %pok, label %chk_soerr, label %err_close
chk_soerr:
  %soerr = alloca i32, align 4
  %solen = alloca i32, align 4
  store i32 0, ptr %soerr
  store i32 4, ptr %solen
  %grc = call i32 @getsockopt(i32 %fd, i32 1, i32 4, ptr %soerr, ptr %solen)
  %gbad = icmp slt i32 %grc, 0
  br i1 %gbad, label %err_close, label %chk_errval
chk_errval:
  %ev = load i32, ptr %soerr
  %evok = icmp eq i32 %ev, 0
  br i1 %evok, label %connected, label %err_close
connected:
  %nb0 = call i1 @up_net_set_nonblocking(i64 %fd64, i1 false)
  %nd = call i1 @up_net_set_nodelay(i64 %fd64, i1 true)
  ret i64 %fd64
err_close:
  %cl = call i32 @close(i32 %fd)
  br label %err_ret
err_ret:
  ret i64 -1
}

define internal ptr @up_net_local_ipv4() {
entry:
  %fd = call i32 @socket(i32 2, i32 2, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %fallback, label %probe
probe:
  %sa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %fam_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %prt_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %adr_p = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  store i16 2, ptr %fam_p
  %np = call i16 @htons(i16 53)
  store i16 %np, ptr %prt_p
  %ip = call i32 @inet_pton(i32 2, ptr @.net_probe_ip, ptr %adr_p)
  %crc = call i32 @connect(i32 %fd, ptr %sa, i32 16)
  %cbad = icmp slt i32 %crc, 0
  br i1 %cbad, label %close_fb, label %get_local
get_local:
  %lsa = alloca %UpSockAddrIn, align 4
  store %UpSockAddrIn zeroinitializer, ptr %lsa
  %slen = alloca i32, align 4
  store i32 16, ptr %slen
  %grc = call i32 @getsockname(i32 %fd, ptr %lsa, ptr %slen)
  %cl1 = call i32 @close(i32 %fd)
  %gbad = icmp slt i32 %grc, 0
  br i1 %gbad, label %fallback, label %fmt
fmt:
  %buf = alloca [64 x i8], align 16
  store i8 0, ptr %buf
  %ladr = getelementptr %UpSockAddrIn, ptr %lsa, i32 0, i32 2
  %p = call ptr @inet_ntop(i32 2, ptr %ladr, ptr %buf, i32 64)
  %ok = icmp ne ptr %p, null
  br i1 %ok, label %cp, label %fallback
cp:
  %n = call i64 @strlen(ptr %buf)
  %s = call ptr @up_str_alloc(i64 %n)
  %m = call ptr @memcpy(ptr %s, ptr %buf, i64 %n)
  ret ptr %s
close_fb:
  %cl2 = call i32 @close(i32 %fd)
  br label %fallback
fallback:
  %fb = call ptr @up_str_alloc(i64 9)
  %mf = call ptr @memcpy(ptr %fb, ptr @.net_loopback_ip, i64 9)
  ret ptr %fb
}

; =====================================================================
; First-Class Scope-Owned TcpListener, TcpStream, and UdpSocket Handles
; =====================================================================
define internal i64 @up_tcp_wrap_listener(i64 %fd64) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483642, ptr @.sys_type_tcpl, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  %fd32 = call i32 @up_net_safe_fd32(i64 %fd64)
  store i32 %fd32, ptr %p
  ret i64 %h
}

define internal i64 @up_tcp_wrap_stream(i64 %fd64) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483643, ptr @.sys_type_tcps, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd32 = call i32 @up_net_safe_fd32(i64 %fd64)
  store i32 %fd32, ptr %p
  ret i64 %h
}

define internal i64 @up_udp_wrap_socket(i64 %fd64) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483614, ptr @.net_udp_type, i64 4, ptr @up_fd_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483614, i32 0, i32 0)
  %fd32 = call i32 @up_net_safe_fd32(i64 %fd64)
  store i32 %fd32, ptr %p
  ret i64 %h
}

define internal i64 @up_tcp_listen_safe(ptr %host, i64 %port, i64 %backlog) {
entry:
  %fd = call i64 @up_net_listen_blocking(ptr %host, i64 %port, i64 %backlog)
  %h = call i64 @up_tcp_wrap_listener(i64 %fd)
  ret i64 %h
}

define internal i64 @up_tcp_listen_nb_safe(ptr %host, i64 %port, i64 %backlog) {
entry:
  %fd = call i64 @up_net_listen_reuse(ptr %host, i64 %port, i64 %backlog)
  %h = call i64 @up_tcp_wrap_listener(i64 %fd)
  ret i64 %h
}

define internal i64 @up_tcp_listener_fd(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  %fd = load i32, ptr %p
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i1 @up_tcp_listener_is_valid(i64 %h) {
entry:
  %fd = call i64 @up_tcp_listener_fd(i64 %h)
  %ok = icmp sge i64 %fd, 0
  ret i1 %ok
}

define internal i64 @up_tcp_listener_port(i64 %h) {
entry:
  %fd = call i64 @up_tcp_listener_fd(i64 %h)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %ret0, label %ok
ok:
  %pt = call i64 @up_net_port(i64 %fd)
  ret i64 %pt
ret0:
  ret i64 0
}

define internal i64 @up_tcp_listener_accept(i64 %h) {
entry:
  %lfd = call i64 @up_tcp_listener_fd(i64 %h)
  %cfd = call i64 @up_net_accept(i64 %lfd)
  %sh = call i64 @up_tcp_wrap_stream(i64 %cfd)
  ret i64 %sh
}

define internal i64 @up_tcp_listener_accept_nb(i64 %h) {
entry:
  %lfd = call i64 @up_tcp_listener_fd(i64 %h)
  %cfd = call i64 @up_net_accept_nb(i64 %lfd)
  %sh = call i64 @up_tcp_wrap_stream(i64 %cfd)
  ret i64 %sh
}

define internal i1 @up_tcp_listener_set_nb(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_tcp_listener_fd(i64 %h)
  %r = call i1 @up_net_set_nonblocking(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i64 @up_tcp_listener_close(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483642, i32 0, i32 0)
  %fd = load i32, ptr %p
  %open = icmp sge i32 %fd, 0
  br i1 %open, label %cl, label %done
cl:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %p
  %rc64 = sext i32 %rc to i64
  ret i64 %rc64
done:
  ret i64 0
}

define internal i64 @up_tcp_dial_safe(ptr %host, i64 %port, i64 %timeout_ms) {
entry:
  %has_to = icmp sgt i64 %timeout_ms, 0
  br i1 %has_to, label %do_to, label %do_plain
do_to:
  %fd1 = call i64 @up_net_connect_timeout(ptr %host, i64 %port, i64 %timeout_ms)
  %h1 = call i64 @up_tcp_wrap_stream(i64 %fd1)
  ret i64 %h1
do_plain:
  %fd2 = call i64 @up_net_connect(ptr %host, i64 %port)
  %h2 = call i64 @up_tcp_wrap_stream(i64 %fd2)
  ret i64 %h2
}

define internal i64 @up_tcp_stream_fd(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd = load i32, ptr %p
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i1 @up_tcp_stream_is_valid(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %ok = icmp sge i64 %fd, 0
  ret i1 %ok
}

define internal ptr @up_tcp_stream_read(i64 %h, i64 %max_b) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %s = call ptr @up_net_read_fd(i64 %fd, i64 %max_b)
  ret ptr %s
}

define internal i64 @up_tcp_stream_write(i64 %h, ptr %data) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %n = call i64 @up_net_write_fd(i64 %fd, ptr %data)
  ret i64 %n
}

define internal i64 @up_tcp_stream_write_all(i64 %h, ptr %data) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %n = call i64 @up_net_write_all_fd(i64 %fd, ptr %data)
  ret i64 %n
}

define internal ptr @up_tcp_stream_peer_host(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %s = call ptr @up_net_peer_host(i64 %fd)
  ret ptr %s
}

define internal i64 @up_tcp_stream_peer_port(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %pt = call i64 @up_net_peer_port(i64 %fd)
  ret i64 %pt
}

define internal i64 @up_tcp_stream_local_port(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %pt = call i64 @up_net_port(i64 %fd)
  ret i64 %pt
}

define internal i1 @up_tcp_stream_set_nodelay(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i1 @up_net_set_nodelay(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i1 @up_tcp_stream_set_keepalive(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i1 @up_net_set_keepalive(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i1 @up_tcp_stream_set_timeout(i64 %h, i64 %rm, i64 %wm) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i1 @up_net_set_timeout(i64 %fd, i64 %rm, i64 %wm)
  ret i1 %r
}

define internal i1 @up_tcp_stream_set_nb(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i1 @up_net_set_nonblocking(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i64 @up_tcp_stream_shutdown_write(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i64 @up_net_shutdown_write(i64 %fd)
  ret i64 %r
}

define internal i1 @up_tcp_stream_peer_closed(i64 %h) {
entry:
  %fd = call i64 @up_tcp_stream_fd(i64 %h)
  %r = call i1 @up_net_peer_closed(i64 %fd)
  ret i1 %r
}

define internal i64 @up_tcp_stream_close(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483643, i32 0, i32 0)
  %fd = load i32, ptr %p
  %open = icmp sge i32 %fd, 0
  br i1 %open, label %cl, label %done
cl:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %p
  %rc64 = sext i32 %rc to i64
  ret i64 %rc64
done:
  ret i64 0
}

define internal i64 @up_udp_sock_bind(ptr %host, i64 %port) {
entry:
  %fd = call i64 @up_net_udp_bind(ptr %host, i64 %port)
  %h = call i64 @up_udp_wrap_socket(i64 %fd)
  ret i64 %h
}

define internal i64 @up_udp_sock_new() {
entry:
  %fd = call i64 @up_net_udp_new()
  %h = call i64 @up_udp_wrap_socket(i64 %fd)
  ret i64 %h
}

define internal i64 @up_udp_sock_fd(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483614, i32 0, i32 0)
  %fd = load i32, ptr %p
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal i1 @up_udp_sock_is_valid(i64 %h) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %ok = icmp sge i64 %fd, 0
  ret i1 %ok
}

define internal i64 @up_udp_sock_port(i64 %h) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %ret0, label %ok
ok:
  %pt = call i64 @up_net_port(i64 %fd)
  ret i64 %pt
ret0:
  ret i64 0
}

define internal i64 @up_udp_sock_send_to(i64 %h, ptr %host, i64 %port, ptr %data) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %n = call i64 @up_net_udp_send_to(i64 %fd, ptr %host, i64 %port, ptr %data)
  ret i64 %n
}

define internal ptr @up_udp_sock_recv(i64 %h, i64 %max_b) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %s = call ptr @up_net_udp_recv_from(i64 %fd, i64 %max_b)
  ret ptr %s
}

define internal ptr @up_udp_sock_last_peer_host(i64 %h) {
entry:
  %s = call ptr @up_net_udp_last_peer_host()
  ret ptr %s
}

define internal i64 @up_udp_sock_last_peer_port(i64 %h) {
entry:
  %p = call i64 @up_net_udp_last_peer_port()
  ret i64 %p
}

define internal i1 @up_udp_sock_set_broadcast(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %r = call i1 @up_net_udp_set_broadcast(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i1 @up_udp_sock_set_timeout(i64 %h, i64 %rm, i64 %wm) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %r = call i1 @up_net_set_timeout(i64 %fd, i64 %rm, i64 %wm)
  ret i1 %r
}

define internal i1 @up_udp_sock_set_nb(i64 %h, i1 %en) {
entry:
  %fd = call i64 @up_udp_sock_fd(i64 %h)
  %r = call i1 @up_net_set_nonblocking(i64 %fd, i1 %en)
  ret i1 %r
}

define internal i64 @up_udp_sock_close(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483614, i32 0, i32 0)
  %fd = load i32, ptr %p
  %open = icmp sge i32 %fd, 0
  br i1 %open, label %cl, label %done
cl:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %p
  %rc64 = sext i32 %rc to i64
  ret i64 %rc64
done:
  ret i64 0
}

; =====================================================================
; Async Multiplexed Event Loop (epoll / cross-platform compat)
; Portable event bits: 1=READ, 2=WRITE, 4=ET/ERR, 8=RDHUP, 16=ONESHOT, 32=EXCLUSIVE
; =====================================================================
define internal i32 @up_aio_to_epoll(i64 %mask) alwaysinline nounwind {
entry:
  %b_in = and i64 %mask, 1
  %h_in = icmp ne i64 %b_in, 0
  %e1 = select i1 %h_in, i32 1, i32 0
  %b_out = and i64 %mask, 2
  %h_out = icmp ne i64 %b_out, 0
  %e2 = select i1 %h_out, i32 4, i32 0
  %b_et = and i64 %mask, 4
  %h_et = icmp ne i64 %b_et, 0
  %e3 = select i1 %h_et, i32 -2147483648, i32 0
  %b_rh = and i64 %mask, 8
  %h_rh = icmp ne i64 %b_rh, 0
  %e4 = select i1 %h_rh, i32 8192, i32 0
  %b_os = and i64 %mask, 16
  %h_os = icmp ne i64 %b_os, 0
  %e5 = select i1 %h_os, i32 1073741824, i32 0
  %b_ex = and i64 %mask, 32
  %h_ex = icmp ne i64 %b_ex, 0
  %e6 = select i1 %h_ex, i32 268435456, i32 0
  %o1 = or i32 %e1, %e2
  %o2 = or i32 %e3, %e4
  %o3 = or i32 %e5, %e6
  %o12 = or i32 %o1, %o2
  %res = or i32 %o12, %o3
  ret i32 %res
}

; =====================================================================
; Generational Safe Handle Registry for Sendable Native Resources
; Kinds: 1=AioLoop, 2=Pipe, 3=Mtx, 4=Atom, 5=CancelToken
; =====================================================================
@up_nh_ptrs     = internal global [2048 x ptr] zeroinitializer, align 64
@up_nh_tags     = internal global [2048 x i64] zeroinitializer, align 64
@up_nh_spin     = internal global i32 0, align 64
@up_nh_next_gen = internal global i64 1, align 8

define internal void @up_nh_lock() inlinehint nounwind {
entry:
  br label %spin
spin:
  %old = atomicrmw xchg ptr @up_nh_spin, i32 1 acquire, align 4
  %got = icmp eq i32 %old, 0
  br i1 %got, label %done, label %spin
done:
  ret void
}

define internal void @up_nh_unlock() inlinehint nounwind {
entry:
  store atomic i32 0, ptr @up_nh_spin release, align 4
  ret void
}

define internal i64 @up_nh_alloc(ptr %p, i64 %kind) nounwind {
entry:
  call void @up_nh_lock()
  br label %scan
scan:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %done = icmp uge i64 %i, 2048
  br i1 %done, label %full, label %chk
chk:
  %tp = getelementptr [2048 x i64], ptr @up_nh_tags, i64 0, i64 %i
  %t = load i64, ptr %tp, align 8
  %empty = icmp eq i64 %t, 0
  br i1 %empty, label %take, label %next
next:
  %ni = add i64 %i, 1
  br label %scan
take:
  %g0 = load i64, ptr @up_nh_next_gen, align 8
  %g1 = add i64 %g0, 1
  %gz = icmp eq i64 %g1, 0
  %gn = select i1 %gz, i64 1, i64 %g1
  store i64 %gn, ptr @up_nh_next_gen, align 8
  %pp = getelementptr [2048 x ptr], ptr @up_nh_ptrs, i64 0, i64 %i
  store ptr %p, ptr %pp, align 8
  %gsh = shl i64 %gn, 8
  %tag = or i64 %gsh, %kind
  store atomic i64 %tag, ptr %tp release, align 8
  call void @up_nh_unlock()
  %hhi = shl i64 %gn, 16
  %slot = add i64 %i, 1
  %h = or i64 %hhi, %slot
  ret i64 %h
full:
  call void @up_nh_unlock()
  ret i64 0
}

define internal ptr @up_nh_lookup(i64 %h, i64 %kind) inlinehint nounwind {
entry:
  %z = icmp eq i64 %h, 0
  br i1 %z, label %ret_null, label %chk
chk:
  %slot = and i64 %h, 65535
  %idx = sub i64 %slot, 1
  %oob = icmp uge i64 %idx, 2048
  br i1 %oob, label %ret_null, label %chk_tag
chk_tag:
  %gen = lshr i64 %h, 16
  %g0 = icmp eq i64 %gen, 0
  br i1 %g0, label %ret_null, label %load_tag
load_tag:
  %tp = getelementptr [2048 x i64], ptr @up_nh_tags, i64 0, i64 %idx
  %tag = load atomic i64, ptr %tp acquire, align 8
  %gsh = shl i64 %gen, 8
  %want = or i64 %gsh, %kind
  %ok = icmp eq i64 %tag, %want
  br i1 %ok, label %ret_ptr, label %ret_null
ret_ptr:
  %pp = getelementptr [2048 x ptr], ptr @up_nh_ptrs, i64 0, i64 %idx
  %p = load ptr, ptr %pp, align 8
  ret ptr %p
ret_null:
  ret ptr null
}

define internal ptr @up_nh_take(i64 %h, i64 %kind) nounwind {
entry:
  %z = icmp eq i64 %h, 0
  br i1 %z, label %ret_null, label %chk
chk:
  %slot = and i64 %h, 65535
  %idx = sub i64 %slot, 1
  %oob = icmp uge i64 %idx, 2048
  br i1 %oob, label %ret_null, label %do_take
do_take:
  %gen = lshr i64 %h, 16
  %g0 = icmp eq i64 %gen, 0
  br i1 %g0, label %ret_null, label %locked
locked:
  call void @up_nh_lock()
  %tp = getelementptr [2048 x i64], ptr @up_nh_tags, i64 0, i64 %idx
  %tag = load i64, ptr %tp, align 8
  %gsh = shl i64 %gen, 8
  %want = or i64 %gsh, %kind
  %ok = icmp eq i64 %tag, %want
  br i1 %ok, label %clear, label %unlock_null
clear:
  %pp = getelementptr [2048 x ptr], ptr @up_nh_ptrs, i64 0, i64 %idx
  %p = load ptr, ptr %pp, align 8
  store atomic i64 0, ptr %tp release, align 8
  store ptr null, ptr %pp, align 8
  call void @up_nh_unlock()
  ret ptr %p
unlock_null:
  call void @up_nh_unlock()
  br label %ret_null
ret_null:
  ret ptr null
}

define internal i64 @up_aio_loop_new(i64 %max_ev_in) {
entry:
  %lt1 = icmp slt i64 %max_ev_in, 1
  %m1 = select i1 %lt1, i64 64, i64 %max_ev_in
  %gt512 = icmp sgt i64 %m1, 512
  %cap = select i1 %gt512, i64 512, i64 %m1
  %epfd = call i32 @epoll_create1(i32 0)
  %bad = icmp slt i32 %epfd, 0
  br i1 %bad, label %fail, label %alloc
alloc:
  %szp = getelementptr %UpAioLoop, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %lp = call ptr @calloc(i64 1, i64 %sz)
  %lp_null = icmp eq ptr %lp, null
  br i1 %lp_null, label %fail_cl, label %init_lp
fail_cl:
  %cl0 = call i32 @close(i32 %epfd)
  br label %fail
init_lp:
  %p0 = getelementptr %UpAioLoop, ptr %lp, i32 0, i32 0
  %p1 = getelementptr %UpAioLoop, ptr %lp, i32 0, i32 1
  %p2 = getelementptr %UpAioLoop, ptr %lp, i32 0, i32 2
  %p3 = getelementptr %UpAioLoop, ptr %lp, i32 0, i32 3
  %cap32 = trunc i64 %cap to i32
  store i32 %epfd, ptr %p0
  store i32 %cap32, ptr %p1
  store i32 0, ptr %p2
  store ptr null, ptr %p3
  %id = call i64 @up_nh_alloc(ptr %lp, i64 1)
  %id_ok = icmp ne i64 %id, 0
  br i1 %id_ok, label %ret_id, label %fail_free
fail_free:
  %cl1 = call i32 @close(i32 %epfd)
  call void @free(ptr %lp)
  br label %fail
ret_id:
  ret i64 %id
fail:
  ret i64 0
}

define internal i1 @up_aio_loop_add(i64 %lid, i64 %fd64, i64 %ev_mask, i64 %tag) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_big = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_big
  br i1 %fd_bad, label %fail, label %chk_h
chk_h:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  br i1 %z, label %fail, label %go
go:
  %epfd = load i32, ptr %lp
  %ev = alloca <{ i32, i64 }>, align 4
  %e0 = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 0
  %e1 = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 1
  %em = call i32 @up_aio_to_epoll(i64 %ev_mask)
  store i32 %em, ptr %e0
  store i64 %tag, ptr %e1
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %rc = call i32 @epoll_ctl(i32 %epfd, i32 1, i32 %fd, ptr %ev)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
fail:
  ret i1 false
}

define internal i1 @up_aio_loop_mod(i64 %lid, i64 %fd64, i64 %ev_mask, i64 %tag) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_big = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_big
  br i1 %fd_bad, label %fail, label %chk_h
chk_h:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  br i1 %z, label %fail, label %go
go:
  %epfd = load i32, ptr %lp
  %ev = alloca <{ i32, i64 }>, align 4
  %e0 = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 0
  %e1 = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 1
  %em = call i32 @up_aio_to_epoll(i64 %ev_mask)
  store i32 %em, ptr %e0
  store i64 %tag, ptr %e1
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %rc = call i32 @epoll_ctl(i32 %epfd, i32 3, i32 %fd, ptr %ev)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
fail:
  ret i1 false
}

define internal i1 @up_aio_loop_del(i64 %lid, i64 %fd64) {
entry:
  %fd_neg = icmp slt i64 %fd64, 0
  %fd_big = icmp sgt i64 %fd64, 2147483647
  %fd_bad = or i1 %fd_neg, %fd_big
  br i1 %fd_bad, label %fail, label %chk_h
chk_h:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  br i1 %z, label %fail, label %go
go:
  %epfd = load i32, ptr %lp
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %rc = call i32 @epoll_ctl(i32 %epfd, i32 2, i32 %fd, ptr null)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
fail:
  ret i1 false
}

define internal i64 @up_aio_loop_wait(i64 %lid, i64 %timeout_ms) {
entry:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  br i1 %z, label %fail, label %go
go:
  %epfd = load i32, ptr %lp
  %cp = getelementptr %UpAioLoop, ptr %lp, i32 0, i32 1
  %cap = load i32, ptr %cp
  %t_neg = icmp slt i64 %timeout_ms, -1
  %t_big = icmp sgt i64 %timeout_ms, 2147483647
  %t_c0 = select i1 %t_neg, i64 -1, i64 %timeout_ms
  %t_c1 = select i1 %t_big, i64 2147483647, i64 %t_c0
  %tms = trunc i64 %t_c1 to i32
  %n = call i32 @epoll_wait(i32 %epfd, ptr @up_g_aio_evbuf, i32 %cap, i32 %tms)
  %neg = icmp slt i32 %n, 0
  %cnt = select i1 %neg, i32 0, i32 %n
  %n64 = sext i32 %cnt to i64
  ret i64 %n64
fail:
  ret i64 0
}

define internal i64 @up_aio_loop_event_tag(i64 %lid, i64 %idx) inlinehint {
entry:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  %oob = icmp uge i64 %idx, 512
  %bad = or i1 %z, %oob
  br i1 %bad, label %ret0, label %ok
ret0:
  ret i64 0
ok:
  %ev = getelementptr <{ i32, i64 }>, ptr @up_g_aio_evbuf, i64 %idx
  %dp = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 1
  %tag = load i64, ptr %dp
  ret i64 %tag
}

define internal i64 @up_aio_loop_event_flags(i64 %lid, i64 %idx) inlinehint {
entry:
  %lp = call ptr @up_nh_lookup(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  %oob = icmp uge i64 %idx, 512
  %bad = or i1 %z, %oob
  br i1 %bad, label %ret0, label %ok
ret0:
  ret i64 0
ok:
  %ev = getelementptr <{ i32, i64 }>, ptr @up_g_aio_evbuf, i64 %idx
  %fp = getelementptr <{ i32, i64 }>, ptr %ev, i32 0, i32 0
  %raw = load i32, ptr %fp
  %r1 = and i32 %raw, 1
  %hr = icmp ne i32 %r1, 0
  %f1 = select i1 %hr, i64 1, i64 0
  %r2 = and i32 %raw, 4
  %hw = icmp ne i32 %r2, 0
  %f2 = select i1 %hw, i64 2, i64 0
  %r3 = and i32 %raw, 8216
  %he = icmp ne i32 %r3, 0
  %f3 = select i1 %he, i64 4, i64 0
  %o1 = or i64 %f1, %f2
  %res = or i64 %o1, %f3
  ret i64 %res
}

define internal void @up_aio_loop_close(i64 %lid) {
entry:
  %lp = call ptr @up_nh_take(i64 %lid, i64 1)
  %z = icmp eq ptr %lp, null
  br i1 %z, label %done, label %do_cl
do_cl:
  %epfd = load i32, ptr %lp
  %rc = call i32 @close(i32 %epfd)
  call void @free(ptr %lp)
  br label %done
done:
  ret void
}

define internal i64 @up_aio_wake_new() {
entry:
  %fd = call i32 @eventfd(i32 0, i32 526336)
  %fd64 = sext i32 %fd to i64
  ret i64 %fd64
}

define internal void @up_aio_wake_signal(i64 %fd64) {
entry:
  %neg = icmp slt i64 %fd64, 0
  br i1 %neg, label %done, label %go
go:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %v = alloca i64, align 8
  store i64 1, ptr %v
  %w = call i64 @write(i32 %fd, ptr %v, i64 8)
  br label %done
done:
  ret void
}

define internal void @up_aio_wake_drain(i64 %fd64) {
entry:
  %neg = icmp slt i64 %fd64, 0
  br i1 %neg, label %done, label %go
go:
  %fd = call i32 @up_net_safe_fd32(i64 %fd64)
  %v = alloca i64, align 8
  %r = call i64 @read(i32 %fd, ptr %v, i64 8)
  br label %done
done:
  ret void
}

; Thread-safe lock-free spin ring buffer for round-robin accepted fd handoff across workers
define internal i64 @up_aio_fdq_new(i64 %cap_in) {
entry:
  %lt16 = icmp slt i64 %cap_in, 16
  %c1 = select i1 %lt16, i64 1024, i64 %cap_in
  %gt64k = icmp sgt i64 %c1, 65536
  %cap = select i1 %gt64k, i64 65536, i64 %c1
  %szp = getelementptr %UpFdQueue, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %q = call ptr @calloc(i64 1, i64 %sz)
  %qnull = icmp eq ptr %q, null
  br i1 %qnull, label %fail_q, label %alloc_buf
alloc_buf:
  %buf = call ptr @calloc(i64 %cap, i64 4)
  %bnull = icmp eq ptr %buf, null
  br i1 %bnull, label %fail_buf, label %init_q
init_q:
  %p3 = getelementptr %UpFdQueue, ptr %q, i32 0, i32 3
  %p4 = getelementptr %UpFdQueue, ptr %q, i32 0, i32 4
  %cap32 = trunc i64 %cap to i32
  store i32 %cap32, ptr %p3
  store ptr %buf, ptr %p4
  %id = call i64 @up_nh_alloc(ptr %q, i64 6)
  %id_bad = icmp eq i64 %id, 0
  br i1 %id_bad, label %fail_nh, label %ret_ok
ret_ok:
  ret i64 %id
fail_nh:
  call void @free(ptr %buf)
  br label %fail_buf
fail_buf:
  call void @free(ptr %q)
  br label %fail_q
fail_q:
  ret i64 0
}

define internal i1 @up_aio_fdq_push(i64 %qid, i64 %fd64) {
entry:
  %q = call ptr @up_nh_lookup(i64 %qid, i64 6)
  %z = icmp eq ptr %q, null
  br i1 %z, label %fail, label %lock_loop
lock_loop:
  %prev = atomicrmw xchg ptr %q, i32 1 acquire
  %got = icmp eq i32 %prev, 0
  br i1 %got, label %locked, label %lock_loop
locked:
  %hp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 1
  %tp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 2
  %cp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 3
  %bp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 4
  %h = load i32, ptr %hp
  %t = load i32, ptr %tp
  %cap = load i32, ptr %cp
  %tn0 = add i32 %t, 1
  %wrap = icmp sge i32 %tn0, %cap
  %tn = select i1 %wrap, i32 0, i32 %tn0
  %full = icmp eq i32 %tn, %h
  br i1 %full, label %unlk_f, label %do_ins
do_ins:
  %buf = load ptr, ptr %bp
  %t64 = sext i32 %t to i64
  %slot = getelementptr i32, ptr %buf, i64 %t64
  %fd32 = call i32 @up_net_safe_fd32(i64 %fd64)
  store i32 %fd32, ptr %slot
  store i32 %tn, ptr %tp
  store atomic i32 0, ptr %q release, align 4
  ret i1 true
unlk_f:
  store atomic i32 0, ptr %q release, align 4
  ret i1 false
fail:
  ret i1 false
}

define internal i64 @up_aio_fdq_pop(i64 %qid) {
entry:
  %q = call ptr @up_nh_lookup(i64 %qid, i64 6)
  %z = icmp eq ptr %q, null
  br i1 %z, label %ret_neg, label %lock_loop
lock_loop:
  %prev = atomicrmw xchg ptr %q, i32 1 acquire
  %got = icmp eq i32 %prev, 0
  br i1 %got, label %locked, label %lock_loop
locked:
  %hp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 1
  %tp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 2
  %cp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 3
  %bp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 4
  %h = load i32, ptr %hp
  %t = load i32, ptr %tp
  %emp = icmp eq i32 %h, %t
  br i1 %emp, label %unlk_neg, label %do_pop
do_pop:
  %cap = load i32, ptr %cp
  %buf = load ptr, ptr %bp
  %h64 = sext i32 %h to i64
  %slot = getelementptr i32, ptr %buf, i64 %h64
  %fd32 = load i32, ptr %slot
  %hn0 = add i32 %h, 1
  %wrap = icmp sge i32 %hn0, %cap
  %hn = select i1 %wrap, i32 0, i32 %hn0
  store i32 %hn, ptr %hp
  store atomic i32 0, ptr %q release, align 4
  %fd64 = sext i32 %fd32 to i64
  ret i64 %fd64
unlk_neg:
  store atomic i32 0, ptr %q release, align 4
  br label %ret_neg
ret_neg:
  ret i64 -1
}

define internal void @up_aio_fdq_free(i64 %qid) {
entry:
  %q = call ptr @up_nh_take(i64 %qid, i64 6)
  %z = icmp eq ptr %q, null
  br i1 %z, label %done, label %do_free
do_free:
  %bp = getelementptr %UpFdQueue, ptr %q, i32 0, i32 4
  %buf = load ptr, ptr %bp
  call void @free(ptr %buf)
  call void @free(ptr %q)
  br label %done
done:
  ret void
}

; =====================================================================
; Hierarchical Cooperative Cancellation Spec (lock-free, Sendable)
; =====================================================================
define internal i64 @up_ctok_alloc_node(i64 %deadline_ms, i64 %parent_id) {
entry:
  %szp = getelementptr %UpCancelCtx, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %node = call ptr @calloc(i64 1, i64 %sz)
  %isnull = icmp eq ptr %node, null
  br i1 %isnull, label %fail, label %init_c
init_c:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  %p1 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 1
  %p2 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 2
  %p3 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 3
  store atomic i64 0, ptr %p0 release, align 8
  store atomic i64 %deadline_ms, ptr %p1 release, align 8
  %pp = inttoptr i64 %parent_id to ptr
  store ptr %pp, ptr %p2
  store ptr null, ptr %p3
  %id = call i64 @up_nh_alloc(ptr %node, i64 5)
  %ok = icmp ne i64 %id, 0
  br i1 %ok, label %ret_id, label %fail_free
fail_free:
  call void @free(ptr %node)
  br label %fail
ret_id:
  ret i64 %id
fail:
  ret i64 0
}

define internal i64 @up_ctok_new() {
entry:
  %r = call i64 @up_ctok_alloc_node(i64 0, i64 0)
  ret i64 %r
}

define internal i64 @up_ctok_with_timeout(i64 %timeout_ms) {
entry:
  %now = call i64 @up_time_now_ms()
  %t0 = icmp slt i64 %timeout_ms, 0
  %tc0 = select i1 %t0, i64 0, i64 %timeout_ms
  %max_add = sub i64 9223372036854775807, %now
  %ovf = icmp sgt i64 %tc0, %max_add
  %dl = select i1 %ovf, i64 9223372036854775807, i64 %tc0
  %dl_final = select i1 %ovf, i64 9223372036854775807, i64 0
  %sum = add i64 %now, %dl
  %dl_out = select i1 %ovf, i64 %dl_final, i64 %sum
  %r = call i64 @up_ctok_alloc_node(i64 %dl_out, i64 0)
  ret i64 %r
}

define internal i64 @up_ctok_child(i64 %parent_id) {
entry:
  %r = call i64 @up_ctok_alloc_node(i64 0, i64 %parent_id)
  ret i64 %r
}

define internal i64 @up_ctok_child_timeout(i64 %parent_id, i64 %timeout_ms) {
entry:
  %now = call i64 @up_time_now_ms()
  %t0 = icmp slt i64 %timeout_ms, 0
  %tc0 = select i1 %t0, i64 0, i64 %timeout_ms
  %max_add = sub i64 9223372036854775807, %now
  %ovf = icmp sgt i64 %tc0, %max_add
  %sum = add i64 %now, %tc0
  %dl_out = select i1 %ovf, i64 9223372036854775807, i64 %sum
  %r = call i64 @up_ctok_alloc_node(i64 %dl_out, i64 %parent_id)
  ret i64 %r
}

define internal void @up_ctok_trigger(i64 %tok_id) {
entry:
  %node = call ptr @up_nh_lookup(i64 %tok_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %done, label %go
go:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  store atomic i64 1, ptr %p0 release, align 8
  br label %done
done:
  ret void
}

define internal void @up_ctok_trigger_reason(i64 %tok_id, ptr %reason) {
entry:
  %node = call ptr @up_nh_lookup(i64 %tok_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %done, label %go
go:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  %p3 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 3
  %rlen = call i64 @up_str_len(ptr %reason)
  %rdup = call ptr @up_str_dup_c(ptr %reason, i64 %rlen)
  ; Write-once CAS prevents concurrent UAF while another thread reads reason
  %cas = cmpxchg ptr %p3, ptr null, ptr %rdup acq_rel acquire
  %won = extractvalue { ptr, i1 } %cas, 1
  br i1 %won, label %mark, label %free_dup
free_dup:
  call void @free(ptr %rdup)
  br label %mark
mark:
  store atomic i64 1, ptr %p0 release, align 8
  br label %done
done:
  ret void
}

define internal i1 @up_ctok_is_cancelled(i64 %tok_id) {
entry:
  br label %loop
loop:
  %cur_id = phi i64 [ %tok_id, %entry ], [ %par_id, %next_par ]
  %steps = phi i32 [ 0, %entry ], [ %nsteps, %next_par ]
  %too_deep = icmp sge i32 %steps, 64
  br i1 %too_deep, label %ret_false, label %lookup
lookup:
  %node = call ptr @up_nh_lookup(i64 %cur_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %ret_false, label %chk
chk:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  %c = load atomic i64, ptr %p0 acquire, align 8
  %is_c = icmp ne i64 %c, 0
  br i1 %is_c, label %ret_true, label %chk_dl
chk_dl:
  %p1 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 1
  %dl = load atomic i64, ptr %p1 acquire, align 8
  %has_dl = icmp sgt i64 %dl, 0
  br i1 %has_dl, label %cmp_dl, label %next_par
cmp_dl:
  %now = call i64 @up_time_now_ms()
  %exp = icmp sge i64 %now, %dl
  br i1 %exp, label %ret_true, label %next_par
next_par:
  %p2 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 2
  %par = load ptr, ptr %p2
  %par_id = ptrtoint ptr %par to i64
  %nsteps = add i32 %steps, 1
  br label %loop
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

define internal ptr @up_ctok_reason(i64 %tok_id) {
entry:
  br label %loop
loop:
  %cur_id = phi i64 [ %tok_id, %entry ], [ %par_id, %next_par ]
  %steps = phi i32 [ 0, %entry ], [ %nsteps, %next_par ]
  %too_deep = icmp sge i32 %steps, 64
  br i1 %too_deep, label %ret_empty, label %lookup
lookup:
  %node = call ptr @up_nh_lookup(i64 %cur_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %ret_empty, label %chk
chk:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  %c = load atomic i64, ptr %p0 acquire, align 8
  %is_c = icmp ne i64 %c, 0
  br i1 %is_c, label %got_cancel, label %chk_dl
got_cancel:
  %p3 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 3
  %rp = load atomic ptr, ptr %p3 acquire, align 8
  %has_r = icmp ne ptr %rp, null
  br i1 %has_r, label %dup_r, label %ret_def
dup_r:
  %rlen = call i64 @strlen(ptr %rp)
  %s = call ptr @up_str_alloc(i64 %rlen)
  %cp = call ptr @memcpy(ptr %s, ptr %rp, i64 %rlen)
  ret ptr %s
ret_def:
  ret ptr @.net_cancel_default
chk_dl:
  %p1 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 1
  %dl = load atomic i64, ptr %p1 acquire, align 8
  %has_dl = icmp sgt i64 %dl, 0
  br i1 %has_dl, label %cmp_dl, label %next_par
cmp_dl:
  %now = call i64 @up_time_now_ms()
  %exp = icmp sge i64 %now, %dl
  br i1 %exp, label %ret_to, label %next_par
ret_to:
  ret ptr @.net_cancel_timeout
next_par:
  %p2 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 2
  %par = load ptr, ptr %p2
  %par_id = ptrtoint ptr %par to i64
  %nsteps = add i32 %steps, 1
  br label %loop
ret_empty:
  ret ptr @.rt_str_empty
}

define internal i64 @up_ctok_remaining_ms(i64 %tok_id) {
entry:
  %now = call i64 @up_time_now_ms()
  br label %loop
loop:
  %cur_id = phi i64 [ %tok_id, %entry ], [ %par_id, %next_par ]
  %best = phi i64 [ -1, %entry ], [ %best2, %next_par ]
  %steps = phi i32 [ 0, %entry ], [ %nsteps, %next_par ]
  %too_deep = icmp sge i32 %steps, 64
  br i1 %too_deep, label %done, label %lookup
lookup:
  %node = call ptr @up_nh_lookup(i64 %cur_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %done, label %chk
chk:
  %p0 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 0
  %c = load atomic i64, ptr %p0 acquire, align 8
  %is_c = icmp ne i64 %c, 0
  br i1 %is_c, label %ret0, label %chk_dl
chk_dl:
  %p1 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 1
  %dl = load atomic i64, ptr %p1 acquire, align 8
  %has_dl = icmp sgt i64 %dl, 0
  br i1 %has_dl, label %calc, label %keep_best
calc:
  %diff = sub i64 %dl, %now
  %neg = icmp sle i64 %diff, 0
  br i1 %neg, label %ret0, label %min_best
min_best:
  %no_best = icmp slt i64 %best, 0
  %lt = icmp slt i64 %diff, %best
  %take = or i1 %no_best, %lt
  %b_new = select i1 %take, i64 %diff, i64 %best
  br label %next_par
keep_best:
  br label %next_par
next_par:
  %best2 = phi i64 [ %b_new, %min_best ], [ %best, %keep_best ]
  %p2 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 2
  %par = load ptr, ptr %p2
  %par_id = ptrtoint ptr %par to i64
  %nsteps = add i32 %steps, 1
  br label %loop
ret0:
  ret i64 0
done:
  ret i64 %best
}

define internal void @up_ctok_free(i64 %tok_id) {
entry:
  %node = call ptr @up_nh_take(i64 %tok_id, i64 5)
  %z = icmp eq ptr %node, null
  br i1 %z, label %done, label %do_free
do_free:
  %p3 = getelementptr %UpCancelCtx, ptr %node, i32 0, i32 3
  %rp = load ptr, ptr %p3
  %has_r = icmp ne ptr %rp, null
  br i1 %has_r, label %free_r, label %free_n
free_r:
  call void @free(ptr %rp)
  br label %free_n
free_n:
  call void @free(ptr %node)
  br label %done
done:
  ret void
}

; =====================================================================
; Sendable Atomic, Mutex, Bounded Pipe, OS RSS, StrSpan Fast Ops
; =====================================================================
define internal i64 @up_atom_new(i64 %init) {
entry:
  %p = call ptr @malloc(i64 8)
  %z = icmp eq ptr %p, null
  br i1 %z, label %fail, label %ok
ok:
  store atomic i64 %init, ptr %p seq_cst, align 8
  %h = call i64 @up_nh_alloc(ptr %p, i64 4)
  %hok = icmp ne i64 %h, 0
  br i1 %hok, label %ret_h, label %fail_f
fail_f:
  call void @free(ptr %p)
  br label %fail
ret_h:
  ret i64 %h
fail:
  ret i64 0
}

define internal i64 @up_atom_load(i64 %h) inlinehint nounwind {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %ret0, label %go
go:
  %v = load atomic i64, ptr %p acquire, align 8
  ret i64 %v
ret0:
  ret i64 0
}

define internal void @up_atom_store(i64 %h, i64 %v) inlinehint nounwind {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  store atomic i64 %v, ptr %p release, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_atom_add(i64 %h, i64 %d) inlinehint nounwind {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %ret0, label %go
go:
  %old = atomicrmw add ptr %p, i64 %d acq_rel, align 8
  %nv = add i64 %old, %d
  ret i64 %nv
ret0:
  ret i64 0
}

define internal i64 @up_atom_sub(i64 %h, i64 %d) inlinehint nounwind {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %ret0, label %go
go:
  %old = atomicrmw sub ptr %p, i64 %d acq_rel, align 8
  %nv = sub i64 %old, %d
  ret i64 %nv
ret0:
  ret i64 0
}

define internal i1 @up_atom_cas(i64 %h, i64 %exp, i64 %des) inlinehint nounwind {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %ret_f, label %go
go:
  %r = cmpxchg ptr %p, i64 %exp, i64 %des acq_rel acquire, align 8
  %ok = extractvalue { i64, i1 } %r, 1
  ret i1 %ok
ret_f:
  ret i1 false
}

define internal void @up_atom_free(i64 %h) {
entry:
  %p = call ptr @up_nh_take(i64 %h, i64 4)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %do_f
do_f:
  call void @free(ptr %p)
  br label %done
done:
  ret void
}

define internal i64 @up_mtx_new() {
entry:
  %p = call ptr @calloc(i64 1, i64 64)
  %z = icmp eq ptr %p, null
  br i1 %z, label %fail, label %ok
ok:
  %rc = call i32 @pthread_mutex_init(ptr %p, ptr null)
  %h = call i64 @up_nh_alloc(ptr %p, i64 3)
  %hok = icmp ne i64 %h, 0
  br i1 %hok, label %ret_h, label %fail_f
fail_f:
  %rd = call i32 @pthread_mutex_destroy(ptr %p)
  call void @free(ptr %p)
  br label %fail
ret_h:
  ret i64 %h
fail:
  ret i64 0
}

define internal void @up_mtx_lock(i64 %h) {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 3)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  %rc = call i32 @pthread_mutex_lock(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_mtx_unlock(i64 %h) {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 3)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  %rc = call i32 @pthread_mutex_unlock(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_mtx_free(i64 %h) {
entry:
  %p = call ptr @up_nh_take(i64 %h, i64 3)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %do_f
do_f:
  %rc = call i32 @pthread_mutex_destroy(ptr %p)
  call void @free(ptr %p)
  br label %done
done:
  ret void
}

; Sendable RwLock (opaque generational i64 handle, kind 7)
define internal i64 @up_rwlock_h_new() {
entry:
  %p = call ptr @calloc(i64 1, i64 256)
  %z = icmp eq ptr %p, null
  br i1 %z, label %fail, label %ok
ok:
  %rc = call i32 @pthread_rwlock_init(ptr %p, ptr null)
  %h = call i64 @up_nh_alloc(ptr %p, i64 7)
  %hok = icmp ne i64 %h, 0
  br i1 %hok, label %ret_h, label %fail_f
fail_f:
  %rd = call i32 @pthread_rwlock_destroy(ptr %p)
  call void @free(ptr %p)
  br label %fail
ret_h:
  ret i64 %h
fail:
  ret i64 0
}

define internal void @up_rwlock_h_rdlock(i64 %h) {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 7)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  %rc = call i32 @pthread_rwlock_rdlock(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_rwlock_h_wrlock(i64 %h) {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 7)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  %rc = call i32 @pthread_rwlock_wrlock(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_rwlock_h_unlock(i64 %h) {
entry:
  %p = call ptr @up_nh_lookup(i64 %h, i64 7)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %go
go:
  %rc = call i32 @pthread_rwlock_unlock(ptr %p)
  br label %done
done:
  ret void
}

define internal void @up_rwlock_h_free(i64 %h) {
entry:
  %p = call ptr @up_nh_take(i64 %h, i64 7)
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %do_f
do_f:
  %rc = call i32 @pthread_rwlock_destroy(ptr %p)
  call void @free(ptr %p)
  br label %done
done:
  ret void
}

; Sendable Bounded Thread-Safe Pipe (returns opaque generational i64 handle)
define internal i64 @up_pipe_new(i64 %cap_in) {
entry:
  %le0 = icmp sle i64 %cap_in, 0
  %cap0 = select i1 %le0, i64 64, i64 %cap_in
  %hi = icmp sgt i64 %cap0, 16777216
  %cap = select i1 %hi, i64 16777216, i64 %cap0
  %szp = getelementptr %UpRawPipe, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %ch = call ptr @calloc(i64 1, i64 %sz)
  %isnull1 = icmp eq ptr %ch, null
  br i1 %isnull1, label %err_oom, label %init_p
err_oom:
  call void @up_oom()
  unreachable
init_p:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %c1 = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 1
  %c2 = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 4
  %r0 = call i32 @pthread_mutex_init(ptr %m, ptr null)
  %r1 = call i32 @pthread_cond_init(ptr %c1, ptr null)
  %r2 = call i32 @pthread_cond_init(ptr %c2, ptr null)
  %bytes = shl i64 %cap, 3
  %buf = call ptr @calloc(i64 1, i64 %bytes)
  %isnull2 = icmp eq ptr %buf, null
  br i1 %isnull2, label %err_oom2, label %done_p
err_oom2:
  %dc1 = call i32 @pthread_cond_destroy(ptr %c1)
  %dc2 = call i32 @pthread_cond_destroy(ptr %c2)
  %dm0 = call i32 @pthread_mutex_destroy(ptr %m)
  call void @free(ptr %ch)
  call void @up_oom()
  unreachable
done_p:
  store ptr %buf, ptr %bp
  store i64 %cap, ptr %cp
  %h = call i64 @up_nh_alloc(ptr %ch, i64 2)
  %hok = icmp ne i64 %h, 0
  br i1 %hok, label %ret_h, label %fail_reg
fail_reg:
  call void @free(ptr %buf)
  %fc1 = call i32 @pthread_cond_destroy(ptr %c1)
  %fc2 = call i32 @pthread_cond_destroy(ptr %c2)
  %fm0 = call i32 @pthread_mutex_destroy(ptr %m)
  call void @free(ptr %ch)
  ret i64 0
ret_h:
  ret i64 %h
}

define internal i1 @up_pipe_send(i64 %h, i64 %val) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %ret_false, label %go
ret_false:
  ret i1 false
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 4
  %tp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 6
  %np = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 7
  %cl = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  br label %wloop
wloop:
  %cnt = load i64, ptr %np
  %cap = load i64, ptr %cp
  %is_cl = load i8, ptr %cl
  %full = icmp uge i64 %cnt, %cap
  %open = icmp eq i8 %is_cl, 0
  %wait = and i1 %full, %open
  br i1 %wait, label %do_w, label %chk
do_w:
  %w = call i32 @pthread_cond_wait(ptr %nf, ptr %m)
  br label %wloop
chk:
  %still = icmp eq i8 %is_cl, 0
  br i1 %still, label %push, label %fail_u
push:
  %buf = load ptr, ptr %bp
  %tail = load i64, ptr %tp
  %ep = getelementptr i64, ptr %buf, i64 %tail
  store i64 %val, ptr %ep
  %t1 = add i64 %tail, 1
  %tw = icmp uge i64 %t1, %cap
  %tn = select i1 %tw, i64 0, i64 %t1
  store i64 %tn, ptr %tp
  %c2 = add i64 %cnt, 1
  store i64 %c2, ptr %np
  %s = call i32 @pthread_cond_signal(ptr %ne)
  %u1 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i1 true
fail_u:
  %u2 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i1 false
}

define internal i64 @up_pipe_recv(i64 %h) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %ret_inv, label %go
ret_inv:
  ret i64 -1
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 4
  %hp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 5
  %np = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 7
  %cl = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  br label %wloop
wloop:
  %cnt = load i64, ptr %np
  %is_cl = load i8, ptr %cl
  %emp = icmp eq i64 %cnt, 0
  %open = icmp eq i8 %is_cl, 0
  %wait = and i1 %emp, %open
  br i1 %wait, label %do_w, label %chk
do_w:
  %w = call i32 @pthread_cond_wait(ptr %ne, ptr %m)
  br label %wloop
chk:
  %has = icmp ugt i64 %cnt, 0
  br i1 %has, label %pop, label %ret0
pop:
  %buf = load ptr, ptr %bp
  %cap = load i64, ptr %cp
  %head = load i64, ptr %hp
  %ep = getelementptr i64, ptr %buf, i64 %head
  %val = load i64, ptr %ep
  %h1 = add i64 %head, 1
  %hw = icmp uge i64 %h1, %cap
  %hn = select i1 %hw, i64 0, i64 %h1
  store i64 %hn, ptr %hp
  %c2 = sub i64 %cnt, 1
  store i64 %c2, ptr %np
  %s = call i32 @pthread_cond_signal(ptr %nf)
  %u1 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %val
ret0:
  %u2 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 -1
}

define internal i64 @up_pipe_try_recv(i64 %h) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %ret_inv, label %go
ret_inv:
  ret i64 -1
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %nf = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 3
  %cp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 4
  %hp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 5
  %np = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 7
  %l = call i32 @pthread_mutex_lock(ptr %m)
  %cnt = load i64, ptr %np
  %has = icmp ugt i64 %cnt, 0
  br i1 %has, label %pop, label %empty
pop:
  %buf = load ptr, ptr %bp
  %cap = load i64, ptr %cp
  %head = load i64, ptr %hp
  %ep = getelementptr i64, ptr %buf, i64 %head
  %val = load i64, ptr %ep
  %h1 = add i64 %head, 1
  %hw = icmp uge i64 %h1, %cap
  %hn = select i1 %hw, i64 0, i64 %h1
  store i64 %hn, ptr %hp
  %c2 = sub i64 %cnt, 1
  store i64 %c2, ptr %np
  %s = call i32 @pthread_cond_signal(ptr %nf)
  %u1 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %val
empty:
  %u2 = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 -1
}

define internal i64 @up_pipe_len(i64 %h) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %ret0, label %go
ret0:
  ret i64 0
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %np = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 7
  %l = call i32 @pthread_mutex_lock(ptr %m)
  %cnt = load i64, ptr %np
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  ret i64 %cnt
}

define internal void @up_pipe_close(i64 %h) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %done, label %go
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %ne = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 1
  %nf = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %cl = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  store i8 1, ptr %cl
  %b1 = call i32 @pthread_cond_broadcast(ptr %ne)
  %b2 = call i32 @pthread_cond_broadcast(ptr %nf)
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  br label %done
done:
  ret void
}

define internal i1 @up_pipe_is_closed(i64 %h) {
entry:
  %ch = call ptr @up_nh_lookup(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %ret_true, label %go
ret_true:
  ret i1 true
go:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %cl = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 8
  %l = call i32 @pthread_mutex_lock(ptr %m)
  %v = load i8, ptr %cl
  %u = call i32 @pthread_mutex_unlock(ptr %m)
  %r = icmp ne i8 %v, 0
  ret i1 %r
}

define internal void @up_pipe_free(i64 %h) {
entry:
  %ch = call ptr @up_nh_take(i64 %h, i64 2)
  %z = icmp eq ptr %ch, null
  br i1 %z, label %done, label %do_f
do_f:
  %m  = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 0
  %c1 = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 1
  %c2 = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 2
  %bp = getelementptr %UpRawPipe, ptr %ch, i32 0, i32 3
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

; Fast zero-copy StrSpan helpers for HTTP parsing
define internal i64 @up_span_index_of_byte(%UpSpan %sp, i64 %byte_val, i64 %start_in) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %slen = extractvalue %UpSpan %sp, 1
  %s0 = icmp slt i64 %start_in, 0
  %st = select i1 %s0, i64 0, i64 %start_in
  %oob = icmp sge i64 %st, %slen
  br i1 %oob, label %not_found, label %scan
scan:
  %p = getelementptr i8, ptr %base, i64 %st
  %rem = sub i64 %slen, %st
  %b32 = trunc i64 %byte_val to i32
  %hit = call ptr @memchr(ptr %p, i32 %b32, i64 %rem)
  %none = icmp eq ptr %hit, null
  br i1 %none, label %not_found, label %found
found:
  %bi = ptrtoint ptr %base to i64
  %hi = ptrtoint ptr %hit to i64
  %idx = sub i64 %hi, %bi
  ret i64 %idx
not_found:
  ret i64 -1
}

define internal i64 @up_span_to_int(%UpSpan %sp) inlinehint {
entry:
  %base = extractvalue %UpSpan %sp, 0
  %slen = extractvalue %UpSpan %sp, 1
  br label %skip_ws
skip_ws:
  %i0 = phi i64 [ 0, %entry ], [ %i0n, %ws_next ]
  %end0 = icmp sge i64 %i0, %slen
  br i1 %end0, label %ret0, label %chk_ws
chk_ws:
  %p0 = getelementptr i8, ptr %base, i64 %i0
  %c0 = load i8, ptr %p0
  %is_sp = icmp eq i8 %c0, 32
  %is_tb = icmp eq i8 %c0, 9
  %ws = or i1 %is_sp, %is_tb
  br i1 %ws, label %ws_next, label %chk_sign
ws_next:
  %i0n = add i64 %i0, 1
  br label %skip_ws
chk_sign:
  %is_neg = icmp eq i8 %c0, 45
  %is_pos = icmp eq i8 %c0, 43
  %has_s = or i1 %is_neg, %is_pos
  %i1 = add i64 %i0, 1
  %start = select i1 %has_s, i64 %i1, i64 %i0
  br label %loop
loop:
  %i = phi i64 [ %start, %chk_sign ], [ %inext, %digit ]
  %acc = phi i64 [ 0, %chk_sign ], [ %acc2, %digit ]
  %done = icmp sge i64 %i, %slen
  br i1 %done, label %fin, label %chk_d
chk_d:
  %pd = getelementptr i8, ptr %base, i64 %i
  %cd = load i8, ptr %pd
  %ge0 = icmp uge i8 %cd, 48
  %le9 = icmp ule i8 %cd, 57
  %isd = and i1 %ge0, %le9
  br i1 %isd, label %digit, label %fin
digit:
  %d8 = sub i8 %cd, 48
  %d64 = zext i8 %d8 to i64
  %a10 = mul i64 %acc, 10
  %acc2 = add i64 %a10, %d64
  %inext = add i64 %i, 1
  br label %loop
fin:
  %negv = sub i64 0, %acc
  %res = select i1 %is_neg, i64 %negv, i64 %acc
  ret i64 %res
ret0:
  ret i64 0
}

; Process RSS bytes via /proc/self/statm (Linux; returns 0 if unavailable)
define internal i64 @up_os_rss_bytes() {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr @.net_proc_statm, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret0, label %do_read
do_read:
  %buf = alloca [128 x i8], align 8
  %n = call i64 @read(i32 %fd, ptr %buf, i64 127)
  %cl = call i32 @close(i32 %fd)
  %ok = icmp sgt i64 %n, 0
  br i1 %ok, label %parse, label %ret0
parse:
  %ep = getelementptr [128 x i8], ptr %buf, i64 0, i64 %n
  store i8 0, ptr %ep
  %sp = call ptr @strchr(ptr %buf, i32 32)
  %has_sp = icmp ne ptr %sp, null
  br i1 %has_sp, label %got_rss, label %ret0
got_rss:
  %rp = getelementptr i8, ptr %sp, i64 1
  %pages32 = call i32 @atoi(ptr %rp)
  %pages = sext i32 %pages32 to i64
  %bytes = mul i64 %pages, 4096
  ret i64 %bytes
ret0:
  ret i64 0
}

define internal i64 @up_os_cpu_count() {
entry:
  %n = call i64 @up_thread_cpus()
  ret i64 %n
}

; Process CPU time (user + system) in microseconds (POSIX CLOCKS_PER_SEC = 1000000; Windows patched to @up_win_cpu_time_us)
define internal i64 @up_os_cpu_time_us() {
entry:
  %clk = call i64 @clock()
  %neg = icmp slt i64 %clk, 0
  %res = select i1 %neg, i64 0, i64 %clk
  ret i64 %res
}

; =====================================================================
; RFC 3174 SHA-1 + Base64 (for RFC 6455 WebSocket Sec-WebSocket-Accept)
; =====================================================================
define internal i32 @up_sha1_rol32(i32 %x, i32 %n) alwaysinline nounwind {
entry:
  %a = shl i32 %x, %n
  %rn = sub i32 32, %n
  %b = lshr i32 %x, %rn
  %r = or i32 %a, %b
  ret i32 %r
}

define internal void @up_sha1_block(ptr %state, ptr %blk) {
entry:
  %w = alloca [80 x i32], align 16
  br label %load_loop
load_loop:
  %i = phi i64 [ 0, %entry ], [ %in, %load_body ]
  %ldone = icmp uge i64 %i, 16
  br i1 %ldone, label %ext_loop, label %load_body
load_body:
  %off = shl i64 %i, 2
  %p0 = getelementptr i8, ptr %blk, i64 %off
  %o1 = add i64 %off, 1
  %o2 = add i64 %off, 2
  %o3 = add i64 %off, 3
  %p1 = getelementptr i8, ptr %blk, i64 %o1
  %p2 = getelementptr i8, ptr %blk, i64 %o2
  %p3 = getelementptr i8, ptr %blk, i64 %o3
  %b0 = load i8, ptr %p0
  %b1 = load i8, ptr %p1
  %b2 = load i8, ptr %p2
  %b3 = load i8, ptr %p3
  %z0 = zext i8 %b0 to i32
  %z1 = zext i8 %b1 to i32
  %z2 = zext i8 %b2 to i32
  %z3 = zext i8 %b3 to i32
  %s0 = shl i32 %z0, 24
  %s1 = shl i32 %z1, 16
  %s2 = shl i32 %z2, 8
  %v0 = or i32 %s0, %s1
  %v1 = or i32 %s2, %z3
  %word = or i32 %v0, %v1
  %wp = getelementptr [80 x i32], ptr %w, i64 0, i64 %i
  store i32 %word, ptr %wp
  %in = add i64 %i, 1
  br label %load_loop
ext_loop:
  %ei = phi i64 [ 16, %load_loop ], [ %ein, %ext_body ]
  %edone = icmp uge i64 %ei, 80
  br i1 %edone, label %init_abc, label %ext_body
ext_body:
  %i3 = sub i64 %ei, 3
  %i8 = sub i64 %ei, 8
  %i14 = sub i64 %ei, 14
  %i16 = sub i64 %ei, 16
  %w3p = getelementptr [80 x i32], ptr %w, i64 0, i64 %i3
  %w8p = getelementptr [80 x i32], ptr %w, i64 0, i64 %i8
  %w14p = getelementptr [80 x i32], ptr %w, i64 0, i64 %i14
  %w16p = getelementptr [80 x i32], ptr %w, i64 0, i64 %i16
  %w3 = load i32, ptr %w3p
  %w8 = load i32, ptr %w8p
  %w14 = load i32, ptr %w14p
  %w16 = load i32, ptr %w16p
  %x1 = xor i32 %w3, %w8
  %x2 = xor i32 %x1, %w14
  %x3 = xor i32 %x2, %w16
  %xr = call i32 @up_sha1_rol32(i32 %x3, i32 1)
  %wep = getelementptr [80 x i32], ptr %w, i64 0, i64 %ei
  store i32 %xr, ptr %wep
  %ein = add i64 %ei, 1
  br label %ext_loop
init_abc:
  %sp0 = getelementptr i32, ptr %state, i64 0
  %sp1 = getelementptr i32, ptr %state, i64 1
  %sp2 = getelementptr i32, ptr %state, i64 2
  %sp3 = getelementptr i32, ptr %state, i64 3
  %sp4 = getelementptr i32, ptr %state, i64 4
  %h0 = load i32, ptr %sp0
  %h1 = load i32, ptr %sp1
  %h2 = load i32, ptr %sp2
  %h3 = load i32, ptr %sp3
  %h4 = load i32, ptr %sp4
  br label %rloop
rloop:
  %ri = phi i64 [ 0, %init_abc ], [ %rin, %rstep ]
  %a = phi i32 [ %h0, %init_abc ], [ %temp, %rstep ]
  %b = phi i32 [ %h1, %init_abc ], [ %a, %rstep ]
  %c = phi i32 [ %h2, %init_abc ], [ %b_rot, %rstep ]
  %d = phi i32 [ %h3, %init_abc ], [ %c, %rstep ]
  %e = phi i32 [ %h4, %init_abc ], [ %d, %rstep ]
  %rdone = icmp uge i64 %ri, 80
  br i1 %rdone, label %fin, label %rbody
rbody:
  %lt20 = icmp ult i64 %ri, 20
  br i1 %lt20, label %r0, label %chk40
r0:
  %bc = and i32 %b, %c
  %nb = xor i32 %b, -1
  %nbd = and i32 %nb, %d
  %f0 = or i32 %bc, %nbd
  br label %rstep
chk40:
  %lt40 = icmp ult i64 %ri, 40
  br i1 %lt40, label %r1, label %chk60
r1:
  %x01 = xor i32 %b, %c
  %f1 = xor i32 %x01, %d
  br label %rstep
chk60:
  %lt60 = icmp ult i64 %ri, 60
  br i1 %lt60, label %r2, label %r3
r2:
  %bc2 = and i32 %b, %c
  %bd2 = and i32 %b, %d
  %cd2 = and i32 %c, %d
  %o21 = or i32 %bc2, %bd2
  %f2 = or i32 %o21, %cd2
  br label %rstep
r3:
  %x31 = xor i32 %b, %c
  %f3 = xor i32 %x31, %d
  br label %rstep
rstep:
  %f = phi i32 [ %f0, %r0 ], [ %f1, %r1 ], [ %f2, %r2 ], [ %f3, %r3 ]
  %k = phi i32 [ 1518500249, %r0 ], [ 1859775393, %r1 ], [ -1894007588, %r2 ], [ -899497514, %r3 ]
  %arol = call i32 @up_sha1_rol32(i32 %a, i32 5)
  %wrp = getelementptr [80 x i32], ptr %w, i64 0, i64 %ri
  %wval = load i32, ptr %wrp
  %t1 = add i32 %arol, %f
  %t2 = add i32 %t1, %e
  %t3 = add i32 %t2, %k
  %temp = add i32 %t3, %wval
  %b_rot = call i32 @up_sha1_rol32(i32 %b, i32 30)
  %rin = add i64 %ri, 1
  br label %rloop
fin:
  %nh0 = add i32 %h0, %a
  %nh1 = add i32 %h1, %b
  %nh2 = add i32 %h2, %c
  %nh3 = add i32 %h3, %d
  %nh4 = add i32 %h4, %e
  store i32 %nh0, ptr %sp0
  store i32 %nh1, ptr %sp1
  store i32 %nh2, ptr %sp2
  store i32 %nh3, ptr %sp3
  store i32 %nh4, ptr %sp4
  ret void
}

define internal ptr @up_crypto_sha1_b64(ptr %s) {
entry:
  %len = call i64 @up_str_len(ptr %s)
  %state = alloca [5 x i32], align 16
  %sp0 = getelementptr [5 x i32], ptr %state, i64 0, i64 0
  %sp1 = getelementptr [5 x i32], ptr %state, i64 0, i64 1
  %sp2 = getelementptr [5 x i32], ptr %state, i64 0, i64 2
  %sp3 = getelementptr [5 x i32], ptr %state, i64 0, i64 3
  %sp4 = getelementptr [5 x i32], ptr %state, i64 0, i64 4
  store i32 1732584193, ptr %sp0
  store i32 -271733879, ptr %sp1
  store i32 -1732584194, ptr %sp2
  store i32 271733878, ptr %sp3
  store i32 -1009589776, ptr %sp4

  ; Pad message into 64-byte blocks
  %p1 = add i64 %len, 9
  %rem = urem i64 %p1, 64
  %is0 = icmp eq i64 %rem, 0
  %pad0 = sub i64 64, %rem
  %pad = select i1 %is0, i64 0, i64 %pad0
  %tot = add i64 %p1, %pad
  %buf = call ptr @calloc(i64 1, i64 %tot)
  %cp = call ptr @memcpy(ptr %buf, ptr %s, i64 %len)
  %m80 = getelementptr i8, ptr %buf, i64 %len
  store i8 -128, ptr %m80
  %bitlen = shl i64 %len, 3
  %lo = sub i64 %tot, 8
  br label %len_loop
len_loop:
  %bi = phi i64 [ 0, %entry ], [ %bin, %len_body ]
  %ld = icmp uge i64 %bi, 8
  br i1 %ld, label %blk_loop, label %len_body
len_body:
  %sh0 = sub i64 7, %bi
  %sh = shl i64 %sh0, 3
  %bv64 = lshr i64 %bitlen, %sh
  %bv8 = trunc i64 %bv64 to i8
  %lp = add i64 %lo, %bi
  %lbp = getelementptr i8, ptr %buf, i64 %lp
  store i8 %bv8, ptr %lbp
  %bin = add i64 %bi, 1
  br label %len_loop
blk_loop:
  %off = phi i64 [ 0, %len_loop ], [ %offn, %blk_body ]
  %bd = icmp uge i64 %off, %tot
  br i1 %bd, label %encode, label %blk_body
blk_body:
  %bp = getelementptr i8, ptr %buf, i64 %off
  call void @up_sha1_block(ptr %state, ptr %bp)
  %offn = add i64 %off, 64
  br label %blk_loop
encode:
  call void @free(ptr %buf)
  %dig = alloca [21 x i8], align 8
  br label %dloop
dloop:
  %di = phi i64 [ 0, %encode ], [ %din, %dbody ]
  %dd = icmp uge i64 %di, 5
  br i1 %dd, label %b64_start, label %dbody
dbody:
  %wp = getelementptr [5 x i32], ptr %state, i64 0, i64 %di
  %wv = load i32, ptr %wp
  %doff = shl i64 %di, 2
  %d0 = lshr i32 %wv, 24
  %d1 = lshr i32 %wv, 16
  %d2 = lshr i32 %wv, 8
  %e0 = trunc i32 %d0 to i8
  %e1 = trunc i32 %d1 to i8
  %e2 = trunc i32 %d2 to i8
  %e3 = trunc i32 %wv to i8
  %q0 = getelementptr [21 x i8], ptr %dig, i64 0, i64 %doff
  %do1 = add i64 %doff, 1
  %do2 = add i64 %doff, 2
  %do3 = add i64 %doff, 3
  %q1 = getelementptr [21 x i8], ptr %dig, i64 0, i64 %do1
  %q2 = getelementptr [21 x i8], ptr %dig, i64 0, i64 %do2
  %q3 = getelementptr [21 x i8], ptr %dig, i64 0, i64 %do3
  store i8 %e0, ptr %q0
  store i8 %e1, ptr %q1
  store i8 %e2, ptr %q2
  store i8 %e3, ptr %q3
  %din = add i64 %di, 1
  br label %dloop
b64_start:
  ; Encode 20 bytes -> 28 Base64 chars (6 triplets + 2 remaining bytes + '=')
  %out = call ptr @up_str_alloc(i64 28)
  br label %bloop
bloop:
  %gi = phi i64 [ 0, %b64_start ], [ %gin, %bbody ]
  %gd = icmp uge i64 %gi, 6
  br i1 %gd, label %tail2, label %bbody
bbody:
  %si = mul i64 %gi, 3
  %oi = shl i64 %gi, 2
  %s1 = add i64 %si, 1
  %s2 = add i64 %si, 2
  %x0p = getelementptr [21 x i8], ptr %dig, i64 0, i64 %si
  %x1p = getelementptr [21 x i8], ptr %dig, i64 0, i64 %s1
  %x2p = getelementptr [21 x i8], ptr %dig, i64 0, i64 %s2
  %x0 = load i8, ptr %x0p
  %x1 = load i8, ptr %x1p
  %x2 = load i8, ptr %x2p
  %z0 = zext i8 %x0 to i32
  %z1 = zext i8 %x1 to i32
  %z2 = zext i8 %x2 to i32
  %t0 = shl i32 %z0, 16
  %t1 = shl i32 %z1, 8
  %t2 = or i32 %t0, %t1
  %tr = or i32 %t2, %z2
  %c0 = lshr i32 %tr, 18
  %c1a = lshr i32 %tr, 12
  %c1 = and i32 %c1a, 63
  %c2a = lshr i32 %tr, 6
  %c2 = and i32 %c2a, 63
  %c3 = and i32 %tr, 63
  %i0 = zext i32 %c0 to i64
  %i1 = zext i32 %c1 to i64
  %i2 = zext i32 %c2 to i64
  %i3 = zext i32 %c3 to i64
  %a0p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %i0
  %a1p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %i1
  %a2p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %i2
  %a3p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %i3
  %a0 = load i8, ptr %a0p
  %a1 = load i8, ptr %a1p
  %a2 = load i8, ptr %a2p
  %a3 = load i8, ptr %a3p
  %oo0 = getelementptr i8, ptr %out, i64 %oi
  %oi1 = add i64 %oi, 1
  %oi2 = add i64 %oi, 2
  %oi3 = add i64 %oi, 3
  %oo1 = getelementptr i8, ptr %out, i64 %oi1
  %oo2 = getelementptr i8, ptr %out, i64 %oi2
  %oo3 = getelementptr i8, ptr %out, i64 %oi3
  store i8 %a0, ptr %oo0
  store i8 %a1, ptr %oo1
  store i8 %a2, ptr %oo2
  store i8 %a3, ptr %oo3
  %gin = add i64 %gi, 1
  br label %bloop
tail2:
  %y0p = getelementptr [21 x i8], ptr %dig, i64 0, i64 18
  %y1p = getelementptr [21 x i8], ptr %dig, i64 0, i64 19
  %y0 = load i8, ptr %y0p
  %y1 = load i8, ptr %y1p
  %yz0 = zext i8 %y0 to i32
  %yz1 = zext i8 %y1 to i32
  %yt0 = shl i32 %yz0, 16
  %yt1 = shl i32 %yz1, 8
  %ytr = or i32 %yt0, %yt1
  %yc0 = lshr i32 %ytr, 18
  %yc1a = lshr i32 %ytr, 12
  %yc1 = and i32 %yc1a, 63
  %yc2a = lshr i32 %ytr, 6
  %yc2 = and i32 %yc2a, 63
  %yi0 = zext i32 %yc0 to i64
  %yi1 = zext i32 %yc1 to i64
  %yi2 = zext i32 %yc2 to i64
  %ya0p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %yi0
  %ya1p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %yi1
  %ya2p = getelementptr [65 x i8], ptr @.net_b64_alpha, i64 0, i64 %yi2
  %ya0 = load i8, ptr %ya0p
  %ya1 = load i8, ptr %ya1p
  %ya2 = load i8, ptr %ya2p
  %o24 = getelementptr i8, ptr %out, i64 24
  %o25 = getelementptr i8, ptr %out, i64 25
  %o26 = getelementptr i8, ptr %out, i64 26
  %o27 = getelementptr i8, ptr %out, i64 27
  store i8 %ya0, ptr %o24
  store i8 %ya1, ptr %o25
  store i8 %ya2, ptr %o26
  store i8 61, ptr %o27
  ret ptr %out
}

; =====================================================================
; Background Process Group Spawn & Clean Process-Group Termination
; =====================================================================
define internal i64 @up_proc_spawn_bg(ptr %cmd, ptr %cwd) {
entry:
  %fl = call i32 @fflush(ptr null)
  %pid = call i32 @fork()
  %neg = icmp slt i32 %pid, 0
  br i1 %neg, label %err, label %chk_child
err:
  ret i64 -1
chk_child:
  %is_ch = icmp eq i32 %pid, 0
  br i1 %is_ch, label %child, label %parent
child:
  %sid = call i32 @setsid()
  %has_cwd = icmp ne ptr %cwd, null
  br i1 %has_cwd, label %chk_cwd_len, label %redir
chk_cwd_len:
  %c0 = load i8, ptr %cwd
  %non_emp = icmp ne i8 %c0, 0
  br i1 %non_emp, label %do_cd, label %redir
do_cd:
  %cdrc = call i32 @chdir(ptr %cwd)
  br label %redir
redir:
  %dn = call i32 (ptr, i32, ...) @open(ptr @.net_devnull, i32 2, i32 0)
  %dn_ok = icmp sge i32 %dn, 0
  br i1 %dn_ok, label %do_dup, label %do_exec
do_dup:
  %d0 = call i32 @dup2(i32 %dn, i32 0)
  %d1 = call i32 @dup2(i32 %dn, i32 1)
  %d2 = call i32 @dup2(i32 %dn, i32 2)
  %gt2 = icmp sgt i32 %dn, 2
  br i1 %gt2, label %cl_dn, label %do_exec
cl_dn:
  %cd = call i32 @close(i32 %dn)
  br label %do_exec
do_exec:
  %erc = call i32 (ptr, ptr, ...) @execl(ptr @.net_sh_bin, ptr @.net_sh_arg0, ptr @.net_sh_arg1, ptr %cmd, ptr null)
  call void @_exit(i32 127)
  unreachable
parent:
  %p64 = sext i32 %pid to i64
  ret i64 %p64
}

define internal i64 @up_proc_kill_group(i64 %pid64) {
entry:
  %le1 = icmp sle i64 %pid64, 1
  %gt_max = icmp sgt i64 %pid64, 2147483647
  %bad = or i1 %le1, %gt_max
  br i1 %bad, label %done, label %send_term
send_term:
  %pid = trunc i64 %pid64 to i32
  %neg_pid = sub i32 0, %pid
  %k1 = call i32 @kill(i32 %neg_pid, i32 15)
  br label %wloop
wloop:
  %i = phi i64 [ 0, %send_term ], [ %in, %nap ]
  %wp = call i32 @waitpid(i32 %pid, ptr null, i32 1)
  %reaped = icmp ne i32 %wp, 0
  br i1 %reaped, label %done, label %chk_lim
chk_lim:
  %over = icmp sge i64 %i, 30
  br i1 %over, label %force_kill, label %nap
nap:
  call void @up_time_sleep_ms(i64 10)
  %in = add i64 %i, 1
  br label %wloop
force_kill:
  %k2 = call i32 @kill(i32 %neg_pid, i32 9)
  %wp2 = call i32 @waitpid(i32 %pid, ptr null, i32 0)
  br label %done
done:
  ret i64 0
}

define internal i64 @up_proc_kill(i64 %pid64, i64 %sig64) {
entry:
  %le1 = icmp sle i64 %pid64, 1
  %gt_max = icmp sgt i64 %pid64, 2147483647
  %bad = or i1 %le1, %gt_max
  br i1 %bad, label %ret_bad, label %do_kill
ret_bad:
  ret i64 -1
do_kill:
  %pid = trunc i64 %pid64 to i32
  %sig = trunc i64 %sig64 to i32
  %rc = call i32 @kill(i32 %pid, i32 %sig)
  %r64 = sext i32 %rc to i64
  ret i64 %r64
}

define internal i1 @up_proc_is_alive(i64 %pid64) {
entry:
  %le0 = icmp sle i64 %pid64, 0
  %gt_max = icmp sgt i64 %pid64, 2147483647
  %bad = or i1 %le0, %gt_max
  br i1 %bad, label %ret_false, label %do_chk
ret_false:
  ret i1 false
do_chk:
  %pid = trunc i64 %pid64 to i32
  %rc = call i32 @kill(i32 %pid, i32 0)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}
