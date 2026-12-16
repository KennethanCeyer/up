; Pure LLVM 18 IR Windows (Win32 kernel32.dll) compatibility layer for `up build --target *windows*`
; Zero C runtime files; maps POSIX thread, clock, and dynamic-loader symbols to Win32 SRWLOCK/CV/LoadLibraryA.

declare dllimport ptr @LoadLibraryA(ptr)
declare dllimport ptr @GetProcAddress(ptr, ptr)
declare dllimport i32 @FreeLibrary(ptr)
declare dllimport void @AcquireSRWLockExclusive(ptr)
declare dllimport void @ReleaseSRWLockExclusive(ptr)
declare dllimport i32 @SleepConditionVariableSRW(ptr, ptr, i32, i32)
declare dllimport void @WakeConditionVariable(ptr)
declare dllimport void @WakeAllConditionVariable(ptr)
declare dllimport ptr @CreateThread(ptr, i64, ptr, ptr, i32, ptr)
declare dllimport i32 @WaitForSingleObject(ptr, i32)
declare dllimport i32 @CloseHandle(ptr)
declare dllimport i32 @SwitchToThread()
declare dllimport void @GetSystemTimeAsFileTime(ptr)
declare dllimport i32 @SetEnvironmentVariableA(ptr, ptr)
declare dllimport void @Sleep(i32)
declare dllimport i32 @GetComputerNameA(ptr, ptr)
declare dllimport i32 @GetCurrentProcessId()
declare dllimport ptr @GetCurrentProcess()
declare dllimport i32 @K32GetProcessMemoryInfo(ptr, ptr, i32)
declare ptr @signal(i32, ptr)
declare i32 @raise(i32)
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare void @free(ptr)
declare i32 @_open(ptr, i32, i32)
declare i32 @_close(i32)
declare i32 @_read(i32, ptr, i32)
declare i32 @_write(i32, ptr, i32)
declare i64 @_lseeki64(i32, i64, i32)
declare i32 @_putenv_s(ptr, ptr)
declare dllimport i32 @WSAStartup(i16, ptr)
declare dllimport i32 @closesocket(i64)
declare dllimport i32 @setsockopt(i64, i32, i32, ptr, i32)
declare dllimport i32 @recv(i64, ptr, i32, i32)
declare dllimport i32 @send(i64, ptr, i32, i32)
declare dllimport i32 @recvfrom(i64, ptr, i32, i32, ptr, ptr)
declare dllimport i32 @sendto(i64, ptr, i32, i32, ptr, i32)

%WinPollEntry = type { i64, i16, i16 }
%WinEpollReg  = type { i32, i32, i64 }
%WinEpollBox  = type { i32, [256 x %WinEpollReg] }
%WinEpollEv   = type <{ i32, i64 }>

@up_win_ep_table = internal global [16 x ptr] zeroinitializer, align 8
@up_win_sig_handlers = internal global [64 x ptr] zeroinitializer, align 8

define i64 @up_win_rss_bytes() {
entry:
  %pmc = alloca [9 x i64], align 8
  store i32 72, ptr %pmc
  %proc = call ptr @GetCurrentProcess()
  %ok = call i32 @K32GetProcessMemoryInfo(ptr %proc, ptr %pmc, i32 72)
  %good = icmp ne i32 %ok, 0
  br i1 %good, label %got, label %ret0
got:
  %wsp = getelementptr [9 x i64], ptr %pmc, i64 0, i64 2
  %ws = load i64, ptr %wsp
  ret i64 %ws
ret0:
  ret i64 0
}

define ptr @up_win_signal(i32 %sig, ptr %handler) {
entry:
  %is_hup = icmp eq i32 %sig, 1
  %is_u1 = icmp eq i32 %sig, 10
  %is_u2 = icmp eq i32 %sig, 12
  %s1 = or i1 %is_hup, %is_u1
  %is_soft = or i1 %s1, %is_u2
  br i1 %is_soft, label %soft, label %crt
soft:
  %idx = zext i32 %sig to i64
  %slot = getelementptr [64 x ptr], ptr @up_win_sig_handlers, i64 0, i64 %idx
  %prev = load ptr, ptr %slot
  store ptr %handler, ptr %slot
  ret ptr %prev
crt:
  %r = call ptr @signal(i32 %sig, ptr %handler)
  ret ptr %r
}

define i32 @up_win_raise(i32 %sig) {
entry:
  %is_hup = icmp eq i32 %sig, 1
  %is_u1 = icmp eq i32 %sig, 10
  %is_u2 = icmp eq i32 %sig, 12
  %s1 = or i1 %is_hup, %is_u1
  %is_soft = or i1 %s1, %is_u2
  br i1 %is_soft, label %soft, label %crt
soft:
  %idx = zext i32 %sig to i64
  %slot = getelementptr [64 x ptr], ptr @up_win_sig_handlers, i64 0, i64 %idx
  %fn = load ptr, ptr %slot
  %has = icmp ne ptr %fn, null
  br i1 %has, label %call_fn, label %ret0
call_fn:
  call void %fn(i32 %sig)
  br label %ret0
ret0:
  ret i32 0
crt:
  %r = call i32 @raise(i32 %sig)
  ret i32 %r
}

@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @up_win_wsa_init, ptr null }]

define internal void @up_win_wsa_init() {
entry:
  %wsa = alloca [512 x i8], align 8
  %rc = call i32 @WSAStartup(i16 514, ptr %wsa)
  ret void
}

define i32 @up_win_close_sock(i32 %fd) {
entry:
  %is_ep = icmp sge i32 %fd, 100001
  br i1 %is_ep, label %ep_close, label %do_cs
ep_close:
  %idx = sub i32 %fd, 100001
  %valid = icmp ult i32 %idx, 16
  br i1 %valid, label %clr_ep, label %ret0
clr_ep:
  %i64 = zext i32 %idx to i64
  %p = getelementptr [16 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load ptr, ptr %p
  store ptr null, ptr %p
  %nonnull = icmp ne ptr %box, null
  br i1 %nonnull, label %do_free, label %ret0
do_free:
  call void @free(ptr %box)
  br label %ret0
ret0:
  ret i32 0
do_cs:
  %s64 = zext i32 %fd to i64
  %rc = call i32 @closesocket(i64 %s64)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %ret0, label %try_crt
try_crt:
  %crc = call i32 @_close(i32 %fd)
  ret i32 %crc
}

define i32 @up_win_set_timeout_opt(i32 %fd, i32 %opt, ptr %tv) {
entry:
  %sp = getelementptr i64, ptr %tv, i64 0
  %up = getelementptr i64, ptr %tv, i64 1
  %sec = load i64, ptr %sp
  %usec = load i64, ptr %up
  %ms_s = mul i64 %sec, 1000
  %ms_u = sdiv i64 %usec, 1000
  %ms64 = add i64 %ms_s, %ms_u
  %ms32 = trunc i64 %ms64 to i32
  %val = alloca i32, align 4
  store i32 %ms32, ptr %val
  %s64 = zext i32 %fd to i64
  %rc = call i32 @setsockopt(i64 %s64, i32 65535, i32 %opt, ptr %val, i32 4)
  ret i32 %rc
}

; Sign-extending Win64 ABI wrappers for 32-bit int returning Winsock2 / CRT I/O functions.
; Without sext i32->i64, SOCKET_ERROR (-1 = 0xFFFFFFFF in eax) zero-extends to +4294967295 in rax.

define i64 @up_win_recv(i32 %fd, ptr %buf, i64 %len, i32 %flags) {
entry:
  %s64 = sext i32 %fd to i64
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  %r32 = call i32 @recv(i64 %s64, ptr %buf, i32 %l32, i32 %flags)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_send(i32 %fd, ptr %buf, i64 %len, i32 %flags) {
entry:
  %s64 = sext i32 %fd to i64
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  ; Mask Linux-only MSG_NOSIGNAL (0x4000) and MSG_MORE (0x8000) which Winsock rejects with WSAEOPNOTSUPP
  %wflags = and i32 %flags, -49153
  %r32 = call i32 @send(i64 %s64, ptr %buf, i32 %l32, i32 %wflags)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_recvfrom(i32 %fd, ptr %buf, i64 %len, i32 %flags, ptr %src, ptr %srclen) {
entry:
  %s64 = sext i32 %fd to i64
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  %wflags = and i32 %flags, -49153
  %r32 = call i32 @recvfrom(i64 %s64, ptr %buf, i32 %l32, i32 %wflags, ptr %src, ptr %srclen)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_sendto(i32 %fd, ptr %buf, i64 %len, i32 %flags, ptr %dst, i32 %dstlen) {
entry:
  %s64 = sext i32 %fd to i64
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  %wflags = and i32 %flags, -49153
  %r32 = call i32 @sendto(i64 %s64, ptr %buf, i32 %l32, i32 %wflags, ptr %dst, i32 %dstlen)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_read(i32 %fd, ptr %buf, i64 %len) {
entry:
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  %r32 = call i32 @_read(i32 %fd, ptr %buf, i32 %l32)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_write(i32 %fd, ptr %buf, i64 %len) {
entry:
  %neg = icmp slt i64 %len, 0
  %cl0 = select i1 %neg, i64 0, i64 %len
  %big = icmp sgt i64 %cl0, 2147483647
  %cl = select i1 %big, i64 2147483647, i64 %cl0
  %l32 = trunc i64 %cl to i32
  %r32 = call i32 @_write(i32 %fd, ptr %buf, i32 %l32)
  %r64 = sext i32 %r32 to i64
  ret i64 %r64
}

define i64 @up_win_peek_nb(i32 %fd, ptr %buf) {
entry:
  %wp = alloca %WinPollEntry, align 8
  %w0 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 0
  %w1 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 1
  %w2 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 2
  %s64 = zext i32 %fd to i64
  store i64 %s64, ptr %w0
  store i16 256, ptr %w1
  store i16 0, ptr %w2
  %prc = call i32 @WSAPoll(ptr %wp, i32 1, i32 0)
  %ready = icmp sgt i32 %prc, 0
  br i1 %ready, label %do_peek, label %not_ready
do_peek:
  ; MSG_PEEK = 2
  %n = call i64 @up_win_recv(i32 %fd, ptr %buf, i64 1, i32 2)
  ret i64 %n
not_ready:
  ; Socket still open with no unread data -> return 1 so peer_closed returns false
  ret i64 1
}

; Translate Linux O_RDONLY/O_WRONLY|O_CREAT|O_TRUNC/O_APPEND/O_RDWR flags to Win32 CRT _open flags (with _O_BINARY)
define i32 @open(ptr %path, i32 %flags, i32 %mode) {
entry:
  %is_w = icmp eq i32 %flags, 577
  %is_a = icmp eq i32 %flags, 1089
  %is_rwc = icmp eq i32 %flags, 66
  %is_rw = icmp eq i32 %flags, 2
  %f0 = select i1 %is_w, i32 33537, i32 32768
  %f1 = select i1 %is_a, i32 33033, i32 %f0
  %f2 = select i1 %is_rwc, i32 33026, i32 %f1
  %wflags = select i1 %is_rw, i32 32770, i32 %f2
  %need_mode = or i1 %is_w, %is_a
  %need_mode2 = or i1 %need_mode, %is_rwc
  %pmode = select i1 %need_mode2, i32 384, i32 0
  %fd = call i32 @_open(ptr %path, i32 %wflags, i32 %pmode)
  ret i32 %fd
}

; Dynamic library loading
define ptr @dlopen(ptr %path, i32 %flags) {
entry:
  %h = call ptr @LoadLibraryA(ptr %path)
  ret ptr %h
}

define ptr @dlsym(ptr %handle, ptr %name) {
entry:
  %p = call ptr @GetProcAddress(ptr %handle, ptr %name)
  ret ptr %p
}

define i32 @dlclose(ptr %handle) {
entry:
  %ok = call i32 @FreeLibrary(ptr %handle)
  %res = select i1 true, i32 0, i32 -1
  %is0 = icmp eq i32 %ok, 0
  %r = select i1 %is0, i32 -1, i32 0
  ret i32 %r
}

; Mutex & Condition Variable via zero-initialized Win32 SRWLOCK & CONDITION_VARIABLE
define i32 @pthread_mutex_lock(ptr %mtx) {
entry:
  call void @AcquireSRWLockExclusive(ptr %mtx)
  ret i32 0
}

define i32 @pthread_mutex_unlock(ptr %mtx) {
entry:
  call void @ReleaseSRWLockExclusive(ptr %mtx)
  ret i32 0
}

define i32 @pthread_cond_wait(ptr %cv, ptr %mtx) {
entry:
  %ok = call i32 @SleepConditionVariableSRW(ptr %cv, ptr %mtx, i32 -1, i32 0)
  ret i32 0
}

define i32 @pthread_cond_signal(ptr %cv) {
entry:
  call void @WakeConditionVariable(ptr %cv)
  ret i32 0
}

define i32 @pthread_cond_broadcast(ptr %cv) {
entry:
  call void @WakeAllConditionVariable(ptr %cv)
  ret i32 0
}

; Thread trampoline: { ptr start_fn, ptr arg }
%WinThreadArg = type { ptr, ptr }

define i32 @up_win_thread_entry(ptr %raw) {
entry:
  %fnp = getelementptr %WinThreadArg, ptr %raw, i32 0, i32 0
  %argp = getelementptr %WinThreadArg, ptr %raw, i32 0, i32 1
  %fn = load ptr, ptr %fnp
  %arg = load ptr, ptr %argp
  call void @free(ptr %raw)
  %res = call ptr %fn(ptr %arg)
  ret i32 0
}

define i32 @pthread_attr_init(ptr %attr) {
entry:
  ret i32 0
}

define i32 @pthread_attr_setstacksize(ptr %attr, i64 %sz) {
entry:
  ret i32 0
}

define i32 @pthread_attr_destroy(ptr %attr) {
entry:
  ret i32 0
}

define i32 @pthread_create(ptr %out_tid, ptr %attr, ptr %start_fn, ptr %arg) {
entry:
  %box = call ptr @malloc(i64 16)
  %fnp = getelementptr %WinThreadArg, ptr %box, i32 0, i32 0
  %argp = getelementptr %WinThreadArg, ptr %box, i32 0, i32 1
  store ptr %start_fn, ptr %fnp
  store ptr %arg, ptr %argp
  %h = call ptr @CreateThread(ptr null, i64 8388608, ptr @up_win_thread_entry, ptr %box, i32 0, ptr null)
  %hi = ptrtoint ptr %h to i64
  store i64 %hi, ptr %out_tid
  %ok = icmp ne ptr %h, null
  %rc = select i1 %ok, i32 0, i32 -1
  ret i32 %rc
}

define i32 @pthread_join(i64 %tid, ptr %retval) {
entry:
  %h = inttoptr i64 %tid to ptr
  %w = call i32 @WaitForSingleObject(ptr %h, i32 -1)
  %c = call i32 @CloseHandle(ptr %h)
  ret i32 0
}

define i32 @sched_yield() {
entry:
  %r = call i32 @SwitchToThread()
  ret i32 0
}

; High-resolution wall clock (FILETIME 100ns ticks since 1601 -> Unix epoch 1970)
define i32 @clock_gettime(i32 %clk_id, ptr %ts) {
entry:
  %ft = alloca i64, align 8
  call void @GetSystemTimeAsFileTime(ptr %ft)
  %raw = load i64, ptr %ft
  %unix100ns = sub i64 %raw, 116444736000000000
  %sec = sdiv i64 %unix100ns, 10000000
  %rem = srem i64 %unix100ns, 10000000
  %nsec = mul i64 %rem, 100
  %sp = getelementptr i64, ptr %ts, i64 0
  %np = getelementptr i64, ptr %ts, i64 1
  store i64 %sec, ptr %sp
  store i64 %nsec, ptr %np
  ret i32 0
}

define i32 @setenv(ptr %key, ptr %val, i32 %overwrite) {
entry:
  %ok = call i32 @SetEnvironmentVariableA(ptr %key, ptr %val)
  %pr = call i32 @_putenv_s(ptr %key, ptr %val)
  %is0 = icmp eq i32 %ok, 0
  %rc = select i1 %is0, i32 -1, i32 0
  ret i32 %rc
}

define i32 @usleep(i32 %usec) {
entry:
  %ms0 = udiv i32 %usec, 1000
  %is0 = icmp eq i32 %ms0, 0
  %ms = select i1 %is0, i32 1, i32 %ms0
  call void @Sleep(i32 %ms)
  ret i32 0
}

define i32 @gethostname(ptr %buf, i64 %len) {
entry:
  %sz = alloca i32, align 4
  %l32 = trunc i64 %len to i32
  store i32 %l32, ptr %sz
  %ok = call i32 @GetComputerNameA(ptr %buf, ptr %sz)
  %is0 = icmp eq i32 %ok, 0
  %rc = select i1 %is0, i32 -1, i32 0
  ret i32 %rc
}

define i32 @getppid() {
entry:
  ret i32 0
}

define i64 @syscall(i64 %num, ...) {
entry:
  ret i64 -1
}

; Additional POSIX sync / socket / async compatibility shims for Windows builds
declare dllimport i32 @ioctlsocket(i64, i32, ptr)
declare i32 @accept(i32, ptr, ptr)
declare dllimport i32 @WSAGetLastError()
declare dllimport i32 @WSAPoll(ptr, i32, i32)
declare dllimport void @GetSystemInfo(ptr)

@up_win_errno_tls = internal thread_local global i32 0, align 4

define ptr @__errno_location() {
entry:
  %e = call i32 @WSAGetLastError()
  %is_wb = icmp eq i32 %e, 10035
  %is_inp = icmp eq i32 %e, 10036
  %m1 = select i1 %is_wb, i32 11, i32 %e
  %mapped = select i1 %is_inp, i32 115, i32 %m1
  store i32 %mapped, ptr @up_win_errno_tls
  ret ptr @up_win_errno_tls
}

define i32 @pthread_mutex_init(ptr %mtx, ptr %attr) {
entry:
  store i64 0, ptr %mtx
  ret i32 0
}

define i32 @pthread_mutex_destroy(ptr %mtx) {
entry:
  ret i32 0
}

define i32 @pthread_cond_init(ptr %cv, ptr %attr) {
entry:
  store i64 0, ptr %cv
  ret i32 0
}

define i32 @pthread_cond_destroy(ptr %cv) {
entry:
  ret i32 0
}

define i64 @sysconf(i32 %name) {
entry:
  %si = alloca [64 x i8], align 8
  call void @GetSystemInfo(ptr %si)
  %np = getelementptr i8, ptr %si, i64 32
  %n32 = load i32, ptr %np
  %ok = icmp sgt i32 %n32, 0
  %n64 = sext i32 %n32 to i64
  %res = select i1 %ok, i64 %n64, i64 1
  ret i64 %res
}

define i32 @fcntl(i32 %fd, i32 %cmd, i32 %arg) {
entry:
  %is_set = icmp eq i32 %cmd, 4
  br i1 %is_set, label %do_nb, label %ret0
do_nb:
  %nb_bit = and i32 %arg, 2048
  %want_nb = icmp ne i32 %nb_bit, 0
  %mval = select i1 %want_nb, i32 1, i32 0
  %mode = alloca i32, align 4
  store i32 %mval, ptr %mode
  %fd64 = zext i32 %fd to i64
  %rc = call i32 @ioctlsocket(i64 %fd64, i32 -2147195266, ptr %mode)
  ret i32 %rc
ret0:
  ret i32 0
}

%WinIovec = type { ptr, i64 }

define i64 @writev(i32 %fd, ptr %iov, i32 %cnt) {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %cont ]
  %tot = phi i64 [ 0, %entry ], [ %tot2, %cont ]
  %done = icmp sge i32 %i, %cnt
  br i1 %done, label %ret_tot, label %body
body:
  %i64 = sext i32 %i to i64
  %bp = getelementptr %WinIovec, ptr %iov, i64 %i64, i32 0
  %lp = getelementptr %WinIovec, ptr %iov, i64 %i64, i32 1
  %base = load ptr, ptr %bp
  %len = load i64, ptr %lp
  %z = icmp sle i64 %len, 0
  br i1 %z, label %skip, label %do_s
do_s:
  %w = call i64 @up_win_send(i32 %fd, ptr %base, i64 %len, i32 0)
  %bad = icmp slt i64 %w, 0
  br i1 %bad, label %ret_err, label %add_w
skip:
  br label %cont
add_w:
  %t_new = add i64 %tot, %w
  br label %cont
cont:
  %tot2 = phi i64 [ %tot, %skip ], [ %t_new, %add_w ]
  %in = add i32 %i, 1
  br label %loop
ret_tot:
  ret i64 %tot
ret_err:
  ret i64 -1
}

define i64 @sendfile(i32 %sfd, i32 %ffd, ptr %off_ptr, i64 %count) {
entry:
  %buf = call ptr @malloc(i64 65536)
  %has_off = icmp ne ptr %off_ptr, null
  br i1 %has_off, label %seek_off, label %loop_init
seek_off:
  %off_loaded = load i64, ptr %off_ptr
  %sk = call i64 @_lseeki64(i32 %ffd, i64 %off_loaded, i32 0)
  br label %loop_init
loop_init:
  %off0 = phi i64 [ 0, %entry ], [ %off_loaded, %seek_off ]
  br label %loop
loop:
  %sent = phi i64 [ 0, %loop_init ], [ %sent2, %cont ]
  %rem = sub i64 %count, %sent
  %done = icmp sle i64 %rem, 0
  br i1 %done, label %fin, label %step
step:
  %gt = icmp sgt i64 %rem, 65536
  %chunk = select i1 %gt, i64 65536, i64 %rem
  %rn = call i64 @up_win_read(i32 %ffd, ptr %buf, i64 %chunk)
  %eof = icmp sle i64 %rn, 0
  br i1 %eof, label %fin, label %wr
wr:
  %wn0 = call i64 @up_win_send(i32 %sfd, ptr %buf, i64 %rn, i32 0)
  %sfail = icmp slt i64 %wn0, 0
  br i1 %sfail, label %wr_file, label %wr_chk
wr_file:
  %wn1 = call i64 @up_win_write(i32 %sfd, ptr %buf, i64 %rn)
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

; Cross-platform epoll shim over WSAPoll on Windows

define i32 @epoll_create1(i32 %flags) {
entry:
  br label %find
find:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %done = icmp uge i64 %i, 16
  br i1 %done, label %fail, label %chk
chk:
  %slot = getelementptr [16 x ptr], ptr @up_win_ep_table, i64 0, i64 %i
  %cur = load ptr, ptr %slot
  %free = icmp eq ptr %cur, null
  br i1 %free, label %alloc, label %next
next:
  %ni = add i64 %i, 1
  br label %find
alloc:
  %szp = getelementptr %WinEpollBox, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  store ptr %box, ptr %slot
  %i32 = trunc i64 %i to i32
  %id = add i32 %i32, 100001
  ret i32 %id
fail:
  ret i32 -1
}

define i32 @epoll_ctl(i32 %epfd, i32 %op, i32 %fd, ptr %ev) {
entry:
  %idx = sub i32 %epfd, 100001
  %ok = icmp ult i32 %idx, 16
  br i1 %ok, label %load_box, label %fail
load_box:
  %i64 = zext i32 %idx to i64
  %slot = getelementptr [16 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load ptr, ptr %slot
  %nonnull = icmp ne ptr %box, null
  br i1 %nonnull, label %go, label %fail
go:
  %cntp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 0
  %cnt = load i32, ptr %cntp
  %is_del = icmp eq i32 %op, 2
  br i1 %is_del, label %del_loop, label %upsert_scan
del_loop:
  %di = phi i32 [ 0, %go ], [ %dni, %del_next ]
  %ddone = icmp sge i32 %di, %cnt
  br i1 %ddone, label %ret0, label %del_chk
del_chk:
  %di64 = sext i32 %di to i64
  %drp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %di64, i32 0
  %dfd = load i32, ptr %drp
  %dmatch = icmp eq i32 %dfd, %fd
  br i1 %dmatch, label %do_del, label %del_next
do_del:
  %last = sub i32 %cnt, 1
  %last64 = sext i32 %last to i64
  %src_reg = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %last64
  %dst_reg = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %di64
  %lv = load %WinEpollReg, ptr %src_reg
  store %WinEpollReg %lv, ptr %dst_reg
  store i32 %last, ptr %cntp
  ret i32 0
del_next:
  %dni = add i32 %di, 1
  br label %del_loop
upsert_scan:
  %ev_null = icmp eq ptr %ev, null
  br i1 %ev_null, label %fail, label %read_ev
read_ev:
  %ev_mp = getelementptr %WinEpollEv, ptr %ev, i32 0, i32 0
  %ev_tp = getelementptr %WinEpollEv, ptr %ev, i32 0, i32 1
  %emask = load i32, ptr %ev_mp, align 4
  %tag = load i64, ptr %ev_tp, align 4
  br label %scan_loop
scan_loop:
  %si = phi i32 [ 0, %read_ev ], [ %sni, %scan_next ]
  %sdone = icmp sge i32 %si, %cnt
  br i1 %sdone, label %append_new, label %scan_chk
scan_chk:
  %si64 = sext i32 %si to i64
  %srp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %si64, i32 0
  %sfd = load i32, ptr %srp
  %smatch = icmp eq i32 %sfd, %fd
  br i1 %smatch, label %update_slot, label %scan_next
update_slot:
  %um = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %si64, i32 1
  %ut = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %si64, i32 2
  store i32 %emask, ptr %um
  store i64 %tag, ptr %ut
  ret i32 0
scan_next:
  %sni = add i32 %si, 1
  br label %scan_loop
append_new:
  %full = icmp sge i32 %cnt, 256
  br i1 %full, label %fail, label %do_append
do_append:
  %c64 = sext i32 %cnt to i64
  %nf = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %c64, i32 0
  %nm = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %c64, i32 1
  %nt = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %c64, i32 2
  store i32 %fd, ptr %nf
  store i32 %emask, ptr %nm
  store i64 %tag, ptr %nt
  %ncnt = add i32 %cnt, 1
  store i32 %ncnt, ptr %cntp
  ret i32 0
ret0:
  ret i32 0
fail:
  ret i32 -1
}

define i32 @epoll_wait(i32 %epfd, ptr %events, i32 %maxev, i32 %timeout_ms) {
entry:
  %idx = sub i32 %epfd, 100001
  %ok = icmp ult i32 %idx, 16
  br i1 %ok, label %load_box, label %nap_ret0
load_box:
  %i64 = zext i32 %idx to i64
  %slot = getelementptr [16 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load ptr, ptr %slot
  %nonnull = icmp ne ptr %box, null
  br i1 %nonnull, label %chk_cnt, label %nap_ret0
chk_cnt:
  %cntp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 0
  %cnt = load i32, ptr %cntp
  %has_fds = icmp sgt i32 %cnt, 0
  br i1 %has_fds, label %prep, label %nap_ret0
prep:
  %pbuf = alloca [256 x %WinPollEntry], align 8
  br label %fill_loop
fill_loop:
  %fi = phi i32 [ 0, %prep ], [ %fni, %fill_body ]
  %fdone = icmp sge i32 %fi, %cnt
  br i1 %fdone, label %do_poll, label %fill_body
fill_body:
  %fi64 = sext i32 %fi to i64
  %rfdp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %fi64, i32 0
  %rmp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %fi64, i32 1
  %rfd = load i32, ptr %rfdp
  %rm = load i32, ptr %rmp
  %rfd64 = zext i32 %rfd to i64
  %hin_b = and i32 %rm, 1
  %hin = icmp ne i32 %hin_b, 0
  %hout_b = and i32 %rm, 4
  %hout = icmp ne i32 %hout_b, 0
  %wm1 = select i1 %hin, i16 256, i16 0
  %wm2 = select i1 %hout, i16 16, i16 0
  %wmask = or i16 %wm1, %wm2
  %pe = getelementptr [256 x %WinPollEntry], ptr %pbuf, i64 0, i64 %fi64
  %pe0 = getelementptr %WinPollEntry, ptr %pe, i32 0, i32 0
  %pe1 = getelementptr %WinPollEntry, ptr %pe, i32 0, i32 1
  %pe2 = getelementptr %WinPollEntry, ptr %pe, i32 0, i32 2
  store i64 %rfd64, ptr %pe0
  store i16 %wmask, ptr %pe1
  store i16 0, ptr %pe2
  %fni = add i32 %fi, 1
  br label %fill_loop
do_poll:
  %p0 = getelementptr [256 x %WinPollEntry], ptr %pbuf, i64 0, i64 0
  %prc = call i32 @WSAPoll(ptr %p0, i32 %cnt, i32 %timeout_ms)
  %any = icmp sgt i32 %prc, 0
  br i1 %any, label %collect_loop, label %ret_zero
collect_loop:
  %ci = phi i32 [ 0, %do_poll ], [ %cni, %collect_next ]
  %outn = phi i32 [ 0, %do_poll ], [ %outn2, %collect_next ]
  %cdone1 = icmp sge i32 %ci, %cnt
  %cdone2 = icmp sge i32 %outn, %maxev
  %cdone = or i1 %cdone1, %cdone2
  br i1 %cdone, label %ret_out, label %collect_chk
collect_chk:
  %ci64 = sext i32 %ci to i64
  %cpe = getelementptr [256 x %WinPollEntry], ptr %pbuf, i64 0, i64 %ci64
  %crevp = getelementptr %WinPollEntry, ptr %cpe, i32 0, i32 2
  %crev = load i16, ptr %crevp
  %got = icmp ne i16 %crev, 0
  br i1 %got, label %emit_ev, label %skip_ev
emit_ev:
  ; Map WSAPoll revents: POLLRDNORM(0x0100)->EPOLLIN(1), POLLWRNORM(0x0010)->EPOLLOUT(4), POLLERR(1)->8, POLLHUP(2)->16
  %r_in_b = and i16 %crev, 256
  %r_in = icmp ne i16 %r_in_b, 0
  %r_out_b = and i16 %crev, 16
  %r_out = icmp ne i16 %r_out_b, 0
  %r_err_b = and i16 %crev, 1
  %r_err = icmp ne i16 %r_err_b, 0
  %r_hup_b = and i16 %crev, 2
  %r_hup = icmp ne i16 %r_hup_b, 0
  %e1 = select i1 %r_in, i32 1, i32 0
  %e2 = select i1 %r_out, i32 4, i32 0
  %e3 = select i1 %r_err, i32 8, i32 0
  %e4 = select i1 %r_hup, i32 16, i32 0
  %e12 = or i32 %e1, %e2
  %e34 = or i32 %e3, %e4
  %efin = or i32 %e12, %e34
  %tagp = getelementptr %WinEpollBox, ptr %box, i32 0, i32 1, i64 %ci64, i32 2
  %tag = load i64, ptr %tagp
  %o64 = sext i32 %outn to i64
  %dst = getelementptr %WinEpollEv, ptr %events, i64 %o64
  %d0 = getelementptr %WinEpollEv, ptr %dst, i32 0, i32 0
  %d1 = getelementptr %WinEpollEv, ptr %dst, i32 0, i32 1
  store i32 %efin, ptr %d0, align 4
  store i64 %tag, ptr %d1, align 4
  %outn_inc = add i32 %outn, 1
  br label %collect_next
skip_ev:
  br label %collect_next
collect_next:
  %outn2 = phi i32 [ %outn_inc, %emit_ev ], [ %outn, %skip_ev ]
  %cni = add i32 %ci, 1
  br label %collect_loop
ret_out:
  ret i32 %outn
ret_zero:
  ret i32 0
nap_ret0:
  %has_to = icmp sgt i32 %timeout_ms, 0
  br i1 %has_to, label %nap, label %ret_zero
nap:
  call void @Sleep(i32 %timeout_ms)
  ret i32 0
}

define i32 @eventfd(i32 %initval, i32 %flags) {
entry:
  ret i32 -1
}

; POSIX poll(2) shim over WSAPoll for single-fd timeout connects & probes
%WinPosixPollFd = type { i32, i16, i16 }

define i32 @poll(ptr %fds, i64 %nfds, i32 %timeout_ms) {
entry:
  %empty = icmp eq i64 %nfds, 0
  br i1 %empty, label %ret0, label %do_one
do_one:
  %fdp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 0
  %evp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 1
  %revp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 2
  %fd32 = load i32, ptr %fdp
  %ev16 = load i16, ptr %evp
  %wp = alloca %WinPollEntry, align 8
  %w0 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 0
  %w1 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 1
  %w2 = getelementptr %WinPollEntry, ptr %wp, i32 0, i32 2
  %fd64 = zext i32 %fd32 to i64
  store i64 %fd64, ptr %w0
  ; Map POSIX POLLIN(1)->0x0100, POLLOUT(4)->0x0010
  %has_in = and i16 %ev16, 1
  %is_in = icmp ne i16 %has_in, 0
  %has_out = and i16 %ev16, 4
  %is_out = icmp ne i16 %has_out, 0
  %m1 = select i1 %is_in, i16 256, i16 0
  %m2 = select i1 %is_out, i16 16, i16 0
  %wev = or i16 %m1, %m2
  store i16 %wev, ptr %w1
  store i16 0, ptr %w2
  %rc = call i32 @WSAPoll(ptr %wp, i32 1, i32 %timeout_ms)
  %wrev = load i16, ptr %w2
  store i16 %wrev, ptr %revp
  ret i32 %rc
ret0:
  ret i32 0
}

; POSIX nanosleep + _setjmp/_longjmp wrappers for MinGW/Windows CRT
declare void @longjmp(ptr, i32) noreturn

define i32 @nanosleep(ptr %req, ptr %rem) {
entry:
  %sp = getelementptr i64, ptr %req, i64 0
  %np = getelementptr i64, ptr %req, i64 1
  %sec = load i64, ptr %sp
  %nsec = load i64, ptr %np
  %s_ms = mul i64 %sec, 1000
  %n_ms = sdiv i64 %nsec, 1000000
  %tot = add i64 %s_ms, %n_ms
  %ms32 = trunc i64 %tot to i32
  call void @Sleep(i32 %ms32)
  ret i32 0
}

define i32 @_setjmp(ptr %buf) noinline naked returns_twice {
  call void asm sideeffect "
    movq %rbx, 0(%rcx)
    movq %rbp, 8(%rcx)
    movq %rdi, 16(%rcx)
    movq %rsi, 24(%rcx)
    movq %r12, 32(%rcx)
    movq %r13, 40(%rcx)
    movq %r14, 48(%rcx)
    movq %r15, 56(%rcx)
    leaq 8(%rsp), %rax
    movq %rax, 64(%rcx)
    movq (%rsp), %rax
    movq %rax, 72(%rcx)
    movups %xmm6, 80(%rcx)
    movups %xmm7, 96(%rcx)
    movups %xmm8, 112(%rcx)
    movups %xmm9, 128(%rcx)
    movups %xmm10, 144(%rcx)
    movups %xmm11, 160(%rcx)
    movups %xmm12, 176(%rcx)
    movups %xmm13, 192(%rcx)
    movups %xmm14, 208(%rcx)
    movups %xmm15, 224(%rcx)
    xorl %eax, %eax
    retq
  ", ""()
  unreachable
}

define void @_longjmp(ptr %buf, i32 %val) noinline naked noreturn {
  call void asm sideeffect "
    movl %edx, %eax
    testl %eax, %eax
    jnz 1f
    movl $$1, %eax
  1:
    movq 0(%rcx), %rbx
    movq 8(%rcx), %rbp
    movq 16(%rcx), %rdi
    movq 24(%rcx), %rsi
    movq 32(%rcx), %r12
    movq 40(%rcx), %r13
    movq 48(%rcx), %r14
    movq 56(%rcx), %r15
    movups 80(%rcx), %xmm6
    movups 96(%rcx), %xmm7
    movups 112(%rcx), %xmm8
    movups 128(%rcx), %xmm9
    movups 144(%rcx), %xmm10
    movups 160(%rcx), %xmm11
    movups 176(%rcx), %xmm12
    movups 192(%rcx), %xmm13
    movups 208(%rcx), %xmm14
    movups 224(%rcx), %xmm15
    movq 64(%rcx), %rsp
    jmpq *72(%rcx)
  ", ""()
  unreachable
}

; POSIX termios / ioctl shims for Windows terminal CLI cross-compilation
define i32 @tcgetattr(i32 %fd, ptr %termios_p) {
entry:
  ret i32 -1
}

define i32 @tcsetattr(i32 %fd, i32 %opt, ptr %termios_p) {
entry:
  ret i32 -1
}

define i32 @ioctl(i32 %fd, i64 %req, ...) {
entry:
  ret i32 -1
}

define i32 @accept4(i32 %fd, ptr %addr, ptr %addrlen, i32 %flags) {
entry:
  %cfd = call i32 @accept(i32 %fd, ptr %addr, ptr %addrlen)
  %bad = icmp slt i32 %cfd, 0
  br i1 %bad, label %done, label %set_nb
set_nb:
  %nb_bit = and i32 %flags, 2048
  %want_nb = icmp ne i32 %nb_bit, 0
  br i1 %want_nb, label %do_nb, label %done
do_nb:
  %mode = alloca i32, align 4
  store i32 1, ptr %mode
  %cfd64 = sext i32 %cfd to i64
  %ir = call i32 @ioctlsocket(i64 %cfd64, i32 -2147195266, ptr %mode)
  br label %done
done:
  ret i32 %cfd
}

; Additional POSIX process, memory-mapping, fsync, regex, and PTY shims for self-hosted Windows builds
declare i32 @_commit(i32)

define i32 @pthread_detach(i64 %tid) {
entry:
  %h = inttoptr i64 %tid to ptr
  %is_null = icmp eq ptr %h, null
  br i1 %is_null, label %done, label %do_close
do_close:
  %c = call i32 @CloseHandle(ptr %h)
  br label %done
done:
  ret i32 0
}

define i32 @fsync(i32 %fd) {
entry:
  %rc = call i32 @_commit(i32 %fd)
  ret i32 %rc
}

define ptr @mmap(ptr %addr, i64 %len, i32 %prot, i32 %flags, i32 %fd, i64 %off) {
entry:
  %p = call ptr @calloc(i64 1, i64 %len)
  ret ptr %p
}

define i32 @munmap(ptr %addr, i64 %len) {
entry:
  call void @free(ptr %addr)
  ret i32 0
}

define i32 @regcomp(ptr %preg, ptr %regex, i32 %cflags) {
entry:
  ret i32 -1
}

define i32 @regexec(ptr %preg, ptr %str, i64 %nmatch, ptr %pmatch, i32 %eflags) {
entry:
  ret i32 1
}

define void @regfree(ptr %preg) {
entry:
  ret void
}

define i32 @posix_openpt(i32 %flags) {
entry:
  ret i32 -1
}

define i32 @grantpt(i32 %fd) {
entry:
  ret i32 -1
}

define i32 @unlockpt(i32 %fd) {
entry:
  ret i32 -1
}

define ptr @ptsname(i32 %fd) {
entry:
  ret ptr null
}

define i32 @fork() {
entry:
  ret i32 -1
}

define i32 @setsid() {
entry:
  ret i32 -1
}

define i32 @kill(i32 %pid, i32 %sig) {
entry:
  ret i32 -1
}

define i32 @waitpid(i32 %pid, ptr %status, i32 %opts) {
entry:
  ret i32 -1
}
