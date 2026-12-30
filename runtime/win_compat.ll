; Pure LLVM 18 IR Windows (Win32 kernel32.dll) compatibility layer for `up build --target *windows*`
; Zero C runtime files; maps POSIX thread, clock, and dynamic-loader symbols to Win32 SRWLOCK/CV/LoadLibraryA.

declare dllimport ptr @LoadLibraryA(ptr)
declare dllimport ptr @GetModuleHandleA(ptr)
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
declare dllimport i32 @CreatePipe(ptr, ptr, ptr, i32)
declare dllimport i32 @SetHandleInformation(ptr, i32, i32)
declare dllimport i32 @CreateProcessA(ptr, ptr, ptr, ptr, i32, i32, ptr, ptr, ptr, ptr)
declare dllimport i32 @GetExitCodeProcess(ptr, ptr)
declare dllimport i32 @TerminateProcess(ptr, i32)
declare dllimport i32 @PeekNamedPipe(ptr, ptr, i32, ptr, ptr, ptr)
declare i32 @_open_osfhandle(i64, i32)
declare i64 @_get_osfhandle(i32)
declare i32 @_setmode(i32, i32)
declare dllimport i32 @SwitchToThread()
declare dllimport void @GetSystemTimeAsFileTime(ptr)
declare dllimport i32 @SetEnvironmentVariableA(ptr, ptr)
declare dllimport void @Sleep(i32)
declare dllimport i32 @GetComputerNameA(ptr, ptr)
declare dllimport i32 @GetCurrentProcessId()
declare dllimport ptr @GetCurrentProcess()
declare dllimport i32 @GetFileAttributesA(ptr)
declare dllimport i32 @K32GetProcessMemoryInfo(ptr, ptr, i32)
declare dllimport i32 @GetProcessTimes(ptr, ptr, ptr, ptr, ptr)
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

@up_win_ep_table = internal global [64 x ptr] zeroinitializer, align 8
@up_win_sig_handlers = internal global [64 x ptr] zeroinitializer, align 8
@up_win_inv_init = internal global i32 0, align 4
@.win_ucrt_name = private unnamed_addr constant [13 x i8] c"ucrtbase.dll\00", align 1
@.win_msvcrt_name = private unnamed_addr constant [11 x i8] c"msvcrt.dll\00", align 1
@.win_invp_name = private unnamed_addr constant [31 x i8] c"_set_invalid_parameter_handler\00", align 1

define internal void @up_win_noop_inv_param(ptr %e, ptr %f, ptr %fl, i32 %ln, i64 %r) {
entry:
  ret void
}

define internal void @up_win_install_inv_param_once() {
entry:
  %st0 = load atomic i32, ptr @up_win_inv_init acquire, align 4
  %is2 = icmp eq i32 %st0, 2
  br i1 %is2, label %done, label %try_claim
try_claim:
  %cmpx = cmpxchg ptr @up_win_inv_init, i32 0, i32 1 seq_cst seq_cst
  %won = extractvalue { i32, i1 } %cmpx, 1
  br i1 %won, label %init, label %spin
spin:
  %st1 = load atomic i32, ptr @up_win_inv_init acquire, align 4
  %ready = icmp eq i32 %st1, 2
  br i1 %ready, label %done, label %spin
init:
  %hm0 = call ptr @GetModuleHandleA(ptr @.win_ucrt_name)
  %hm0_null = icmp eq ptr %hm0, null
  br i1 %hm0_null, label %try_msvcrt, label %sym
try_msvcrt:
  %hm1 = call ptr @GetModuleHandleA(ptr @.win_msvcrt_name)
  %hm1_null = icmp eq ptr %hm1, null
  br i1 %hm1_null, label %finish, label %sym
sym:
  %hm = phi ptr [ %hm0, %init ], [ %hm1, %try_msvcrt ]
  %fp = call ptr @GetProcAddress(ptr %hm, ptr @.win_invp_name)
  %fp_null = icmp eq ptr %fp, null
  br i1 %fp_null, label %finish, label %call_it
call_it:
  %ign = call ptr %fp(ptr @up_win_noop_inv_param)
  br label %finish
finish:
  store atomic i32 2, ptr @up_win_inv_init release, align 4
  br label %done
done:
  ret void
}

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

define i64 @up_win_cpu_time_us() {
entry:
  %ct = alloca i64, align 8
  %et = alloca i64, align 8
  %kt = alloca i64, align 8
  %ut = alloca i64, align 8
  store i64 0, ptr %kt
  store i64 0, ptr %ut
  %proc = call ptr @GetCurrentProcess()
  %ok = call i32 @GetProcessTimes(ptr %proc, ptr %ct, ptr %et, ptr %kt, ptr %ut)
  %good = icmp ne i32 %ok, 0
  br i1 %good, label %got, label %ret0
got:
  %kv = load i64, ptr %kt
  %uv = load i64, ptr %ut
  %tot = add i64 %kv, %uv
  %us = udiv i64 %tot, 10
  ret i64 %us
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
  call void @up_win_install_inv_param_once()
  %wsa = alloca [512 x i8], align 8
  %rc = call i32 @WSAStartup(i16 514, ptr %wsa)
  ret void
}

define i32 @up_win_close_sock(i32 %fd) {
entry:
  %is_neg = icmp slt i32 %fd, 0
  br i1 %is_neg, label %ret_err, label %chk_ep
ret_err:
  ret i32 -1
chk_ep:
  %is_ep = icmp sge i32 %fd, 100001
  br i1 %is_ep, label %ep_close, label %do_cs
ep_close:
  %idx = sub i32 %fd, 100001
  %valid = icmp ult i32 %idx, 64
  br i1 %valid, label %clr_ep, label %ret0
clr_ep:
  %i64 = zext i32 %idx to i64
  %p = getelementptr [64 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load atomic ptr, ptr %p seq_cst, align 8
  %nonnull = icmp ne ptr %box, null
  br i1 %nonnull, label %try_xchg, label %ret0
try_xchg:
  %cmpr = cmpxchg ptr %p, ptr %box, ptr null seq_cst seq_cst
  %won = extractvalue { ptr, i1 } %cmpr, 1
  br i1 %won, label %do_free, label %ret0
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
  call void @up_win_install_inv_param_once()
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
  %fneg = icmp slt i32 %fd, 0
  br i1 %fneg, label %ret_err, label %go
ret_err:
  ret i64 -1
go:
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
  %fneg = icmp slt i32 %fd, 0
  br i1 %fneg, label %ret_err, label %go
ret_err:
  ret i64 -1
go:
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
  %is_wp = icmp eq i32 %flags, 578
  %is_a = icmp eq i32 %flags, 1089
  %is_ap = icmp eq i32 %flags, 1090
  %is_rwc = icmp eq i32 %flags, 66
  %is_rw = icmp eq i32 %flags, 2
  %f0 = select i1 %is_w, i32 33537, i32 32768
  %f0p = select i1 %is_wp, i32 33538, i32 %f0
  %f1 = select i1 %is_a, i32 33033, i32 %f0p
  %f1p = select i1 %is_ap, i32 33034, i32 %f1
  %f2 = select i1 %is_rwc, i32 33026, i32 %f1p
  %wflags = select i1 %is_rw, i32 32770, i32 %f2
  %nm0 = or i1 %is_w, %is_wp
  %nm1 = or i1 %is_a, %is_ap
  %need_mode = or i1 %nm0, %nm1
  %need_mode2 = or i1 %need_mode, %is_rwc
  %pmode = select i1 %need_mode2, i32 384, i32 0
  %fd = call i32 @_open(ptr %path, i32 %wflags, i32 %pmode)
  ret i32 %fd
}

; Dynamic library loading (normalizes '/' to '\\' for Win32 LoadLibraryA and handles NULL via GetModuleHandleA)
define ptr @dlopen(ptr %path, i32 %flags) {
entry:
  %isnull = icmp eq ptr %path, null
  br i1 %isnull, label %open_self, label %copy_init
open_self:
  %hself = call ptr @GetModuleHandleA(ptr null)
  ret ptr %hself
copy_init:
  %buf = alloca [4096 x i8], align 1
  br label %copy_loop
copy_loop:
  %i = phi i64 [ 0, %copy_init ], [ %inext, %copy_store ]
  %at_end = icmp sge i64 %i, 4095
  br i1 %at_end, label %term, label %copy_load
copy_load:
  %sp = getelementptr i8, ptr %path, i64 %i
  %ch = load i8, ptr %sp
  %is_nul = icmp eq i8 %ch, 0
  br i1 %is_nul, label %term, label %copy_store
copy_store:
  %is_sl = icmp eq i8 %ch, 47
  %out_ch = select i1 %is_sl, i8 92, i8 %ch
  %dp = getelementptr [4096 x i8], ptr %buf, i64 0, i64 %i
  store i8 %out_ch, ptr %dp
  %inext = add i64 %i, 1
  br label %copy_loop
term:
  %tp = getelementptr [4096 x i8], ptr %buf, i64 0, i64 %i
  store i8 0, ptr %tp
  %h = call ptr @LoadLibraryA(ptr %buf)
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
  %szp = getelementptr %WinEpollBox, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %bn = icmp eq ptr %box, null
  br i1 %bn, label %fail_oom, label %find
fail_oom:
  ret i32 -1
find:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %done = icmp uge i64 %i, 64
  br i1 %done, label %fail, label %chk
chk:
  %slot = getelementptr [64 x ptr], ptr @up_win_ep_table, i64 0, i64 %i
  %cmpr = cmpxchg ptr %slot, ptr null, ptr %box seq_cst seq_cst
  %won = extractvalue { ptr, i1 } %cmpr, 1
  br i1 %won, label %claimed, label %next
next:
  %ni = add i64 %i, 1
  br label %find
claimed:
  %i32 = trunc i64 %i to i32
  %id = add i32 %i32, 100001
  ret i32 %id
fail:
  call void @free(ptr %box)
  ret i32 -1
}

define i32 @epoll_ctl(i32 %epfd, i32 %op, i32 %fd, ptr %ev) {
entry:
  %idx = sub i32 %epfd, 100001
  %ok = icmp ult i32 %idx, 64
  br i1 %ok, label %load_box, label %fail
load_box:
  %i64 = zext i32 %idx to i64
  %slot = getelementptr [64 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load atomic ptr, ptr %slot acquire, align 8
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
  %ok = icmp ult i32 %idx, 64
  br i1 %ok, label %load_box, label %nap_ret0
load_box:
  %i64 = zext i32 %idx to i64
  %slot = getelementptr [64 x ptr], ptr @up_win_ep_table, i64 0, i64 %i64
  %box = load atomic ptr, ptr %slot acquire, align 8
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

; POSIX poll(2) shim: single-fd uses WSAPoll (sockets); multi-fd polls CRT pipes via PeekNamedPipe
%WinPosixPollFd = type { i32, i16, i16 }

define i32 @poll(ptr %fds, i64 %nfds, i32 %timeout_ms) {
entry:
  %empty = icmp eq i64 %nfds, 0
  br i1 %empty, label %ret0, label %chk_multi
chk_multi:
  %is_one = icmp eq i64 %nfds, 1
  br i1 %is_one, label %do_one, label %do_pipes
do_one:
  %fdp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 0
  %evp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 1
  %revp = getelementptr %WinPosixPollFd, ptr %fds, i64 0, i32 2
  %fd32 = load i32, ptr %fdp
  %is_stdio = icmp sle i32 %fd32, 2
  br i1 %is_stdio, label %do_pipes, label %do_wsa_one
do_wsa_one:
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
  %wsa_err = icmp slt i32 %rc, 0
  br i1 %wsa_err, label %do_pipes, label %wsa_ok
wsa_ok:
  %wrev = load i16, ptr %w2
  store i16 %wrev, ptr %revp
  ret i32 %rc
do_pipes:
  %avail_p = alloca i32, align 4
  %elapsed_p = alloca i32, align 4
  store i32 0, ptr %elapsed_p
  br label %pipe_round
pipe_round:
  br label %pipe_loop
pipe_loop:
  %i = phi i64 [ 0, %pipe_round ], [ %ni, %pipe_next ]
  %ready = phi i32 [ 0, %pipe_round ], [ %ready_n, %pipe_next ]
  %done = icmp uge i64 %i, %nfds
  br i1 %done, label %pipe_round_end, label %pipe_chk
pipe_chk:
  %ep = getelementptr %WinPosixPollFd, ptr %fds, i64 %i
  %pfd_p = getelementptr %WinPosixPollFd, ptr %ep, i32 0, i32 0
  %pev_p = getelementptr %WinPosixPollFd, ptr %ep, i32 0, i32 1
  %prv_p = getelementptr %WinPosixPollFd, ptr %ep, i32 0, i32 2
  store i16 0, ptr %prv_p
  %pfd = load i32, ptr %pfd_p
  %neg_fd = icmp slt i32 %pfd, 0
  br i1 %neg_fd, label %pipe_skip, label %pipe_ev
pipe_ev:
  %pev = load i16, ptr %pev_p
  %want_out = and i16 %pev, 4
  %is_wout = icmp ne i16 %want_out, 0
  br i1 %is_wout, label %pipe_mark_out, label %pipe_peek
pipe_mark_out:
  store i16 4, ptr %prv_p
  %r_out = add i32 %ready, 1
  br label %pipe_next
pipe_peek:
  %osf = call i64 @_get_osfhandle(i32 %pfd)
  %bad_h = icmp eq i64 %osf, -1
  br i1 %bad_h, label %pipe_mark_hup, label %pipe_do_peek
pipe_do_peek:
  %hptr = inttoptr i64 %osf to ptr
  store i32 0, ptr %avail_p
  %pk = call i32 @PeekNamedPipe(ptr %hptr, ptr null, i32 0, ptr null, ptr %avail_p, ptr null)
  %pk_ok = icmp ne i32 %pk, 0
  br i1 %pk_ok, label %pipe_chk_av, label %pipe_chk_con
pipe_chk_con:
  %is_con = call i1 @up_win_is_console(ptr %hptr)
  br i1 %is_con, label %pipe_con_wait, label %pipe_mark_hup
pipe_con_wait:
  %cwr = call i32 @WaitForSingleObject(ptr %hptr, i32 0)
  %c_rdy = icmp eq i32 %cwr, 0
  br i1 %c_rdy, label %pipe_mark_in, label %pipe_skip
pipe_chk_av:
  %av = load i32, ptr %avail_p
  %has_d = icmp ugt i32 %av, 0
  br i1 %has_d, label %pipe_mark_in, label %pipe_skip
pipe_mark_in:
  store i16 1, ptr %prv_p
  %r_in = add i32 %ready, 1
  br label %pipe_next
pipe_mark_hup:
  store i16 16, ptr %prv_p
  %r_hup = add i32 %ready, 1
  br label %pipe_next
pipe_skip:
  br label %pipe_next
pipe_next:
  %ready_n = phi i32 [ %r_out, %pipe_mark_out ], [ %r_in, %pipe_mark_in ], [ %r_hup, %pipe_mark_hup ], [ %ready, %pipe_skip ]
  %ni = add i64 %i, 1
  br label %pipe_loop
pipe_round_end:
  %any_r = icmp sgt i32 %ready, 0
  br i1 %any_r, label %ret_ready, label %pipe_wait_chk
ret_ready:
  ret i32 %ready
pipe_wait_chk:
  %el = load i32, ptr %elapsed_p
  %no_to = icmp slt i32 %timeout_ms, 0
  br i1 %no_to, label %pipe_nap, label %pipe_to_chk
pipe_to_chk:
  %timed = icmp sge i32 %el, %timeout_ms
  br i1 %timed, label %ret0, label %pipe_nap
pipe_nap:
  call void @Sleep(i32 2)
  %el2 = add i32 %el, 2
  store i32 %el2, ptr %elapsed_p
  br label %pipe_round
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

; === Pure LLVM 18 IR POSIX Extended Regular Expression (ERE) Thompson NFA Engine ===
; Zero external dependencies, O(N*M) linear-time matching, thread-safe, 0-leak on @regfree.
; Opcodes: 0=MATCH, 1=CHAR, 2=ANY, 3=CSET, 4=BOL, 5=EOL, 6=JMP, 7=SPLIT
%WinReInst   = type { i8, i8, i8, i8, i32, i32, [32 x i8] }
%WinReProg   = type { ptr, i32, i32 }
%WinReParser = type { ptr, i64, ptr, i32, i32, i32, i32 }

define internal i1 @win_re_ensure_cap(ptr %p, i32 %need) {
entry:
  %capp = getelementptr %WinReParser, ptr %p, i32 0, i32 4
  %cap = load i32, ptr %capp
  %ok = icmp sle i32 %need, %cap
  br i1 %ok, label %ret_ok, label %grow
grow:
  %z = icmp eq i32 %cap, 0
  %init_cap = select i1 %z, i32 32, i32 %cap
  br label %calc_loop
calc_loop:
  %nc = phi i32 [ %init_cap, %grow ], [ %nc2, %calc_step ]
  %enough = icmp sge i32 %nc, %need
  br i1 %enough, label %alloc_buf, label %calc_step
calc_step:
  %nc2 = shl i32 %nc, 1
  br label %calc_loop
alloc_buf:
  %nc64 = sext i32 %nc to i64
  %szp = getelementptr %WinReInst, ptr null, i64 1
  %esz = ptrtoint ptr %szp to i64
  %newp = call ptr @calloc(i64 %nc64, i64 %esz)
  %isnull = icmp eq ptr %newp, null
  br i1 %isnull, label %oom, label %copy_old
oom:
  %errp = getelementptr %WinReParser, ptr %p, i32 0, i32 5
  store i32 1, ptr %errp
  ret i1 false
copy_old:
  %ip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %oldp = load ptr, ptr %ip
  %lp = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %len = load i32, ptr %lp
  %has_old = icmp ne ptr %oldp, null
  br i1 %has_old, label %copy_loop_init, label %finish
copy_loop_init:
  br label %copy_loop
copy_loop:
  %i = phi i32 [ 0, %copy_loop_init ], [ %inext, %copy_body ]
  %more = icmp slt i32 %i, %len
  br i1 %more, label %copy_body, label %free_old
copy_body:
  %i64 = sext i32 %i to i64
  %src = getelementptr %WinReInst, ptr %oldp, i64 %i64
  %dst = getelementptr %WinReInst, ptr %newp, i64 %i64
  %val = load %WinReInst, ptr %src
  store %WinReInst %val, ptr %dst
  %inext = add i32 %i, 1
  br label %copy_loop
free_old:
  call void @free(ptr %oldp)
  br label %finish
finish:
  store ptr %newp, ptr %ip
  store i32 %nc, ptr %capp
  ret i1 true
ret_ok:
  ret i1 true
}

define internal i32 @win_re_emit(ptr %p, i8 %op, i8 %ch, i32 %x, i32 %y) {
entry:
  %lp = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %len = load i32, ptr %lp
  %need = add i32 %len, 1
  %ok = call i1 @win_re_ensure_cap(ptr %p, i32 %need)
  br i1 %ok, label %write, label %fail
write:
  %ip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %arr = load ptr, ptr %ip
  %idx64 = sext i32 %len to i64
  %slot = getelementptr %WinReInst, ptr %arr, i64 %idx64
  store %WinReInst zeroinitializer, ptr %slot
  %opp = getelementptr %WinReInst, ptr %slot, i32 0, i32 0
  %chp = getelementptr %WinReInst, ptr %slot, i32 0, i32 1
  %xp  = getelementptr %WinReInst, ptr %slot, i32 0, i32 4
  %yp  = getelementptr %WinReInst, ptr %slot, i32 0, i32 5
  store i8 %op, ptr %opp
  store i8 %ch, ptr %chp
  store i32 %x, ptr %xp
  store i32 %y, ptr %yp
  store i32 %need, ptr %lp
  ret i32 %len
fail:
  ret i32 0
}

define internal void @win_re_insert_at(ptr %p, i32 %at, i8 %op, i32 %x, i32 %y) {
entry:
  %lp = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %len = load i32, ptr %lp
  %need = add i32 %len, 1
  %ok = call i1 @win_re_ensure_cap(ptr %p, i32 %need)
  br i1 %ok, label %shift_init, label %done
shift_init:
  %ip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %arr = load ptr, ptr %ip
  %i0 = sub i32 %len, 1
  br label %shift_loop
shift_loop:
  %i = phi i32 [ %i0, %shift_init ], [ %iprev, %shift_next ]
  %cont = icmp sge i32 %i, %at
  br i1 %cont, label %shift_body, label %place
shift_body:
  %i64 = sext i32 %i to i64
  %dsti = add i64 %i64, 1
  %src = getelementptr %WinReInst, ptr %arr, i64 %i64
  %dst = getelementptr %WinReInst, ptr %arr, i64 %dsti
  %v = load %WinReInst, ptr %src
  store %WinReInst %v, ptr %dst
  %dopp = getelementptr %WinReInst, ptr %dst, i32 0, i32 0
  %dop = load i8, ptr %dopp
  %is_jmp = icmp eq i8 %dop, 6
  %is_spl = icmp eq i8 %dop, 7
  %has_x = or i1 %is_jmp, %is_spl
  br i1 %has_x, label %adj_x, label %shift_next
adj_x:
  %dxp = getelementptr %WinReInst, ptr %dst, i32 0, i32 4
  %dx = load i32, ptr %dxp
  %ge_x = icmp sge i32 %dx, %at
  %dx_n = add i32 %dx, 1
  %dx_f = select i1 %ge_x, i32 %dx_n, i32 %dx
  store i32 %dx_f, ptr %dxp
  br i1 %is_spl, label %adj_y, label %shift_next
adj_y:
  %dyp = getelementptr %WinReInst, ptr %dst, i32 0, i32 5
  %dy = load i32, ptr %dyp
  %ge_y = icmp sge i32 %dy, %at
  %dy_n = add i32 %dy, 1
  %dy_f = select i1 %ge_y, i32 %dy_n, i32 %dy
  store i32 %dy_f, ptr %dyp
  br label %shift_next
shift_next:
  %iprev = sub i32 %i, 1
  br label %shift_loop
place:
  %at64 = sext i32 %at to i64
  %slot = getelementptr %WinReInst, ptr %arr, i64 %at64
  store %WinReInst zeroinitializer, ptr %slot
  %opp = getelementptr %WinReInst, ptr %slot, i32 0, i32 0
  %xp  = getelementptr %WinReInst, ptr %slot, i32 0, i32 4
  %yp  = getelementptr %WinReInst, ptr %slot, i32 0, i32 5
  store i8 %op, ptr %opp
  store i32 %x, ptr %xp
  store i32 %y, ptr %yp
  store i32 %need, ptr %lp
  br label %done
done:
  ret void
}

define internal i32 @win_re_clone_range(ptr %p, i32 %from, i32 %to) {
entry:
  %lp = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %ns = load i32, ptr %lp
  %cnt = sub i32 %to, %from
  %pos = icmp sgt i32 %cnt, 0
  br i1 %pos, label %grow, label %ret_ns
grow:
  %need = add i32 %ns, %cnt
  %ok = call i1 @win_re_ensure_cap(ptr %p, i32 %need)
  br i1 %ok, label %copy_init, label %ret_ns
copy_init:
  %ip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %arr = load ptr, ptr %ip
  %delta = sub i32 %ns, %from
  br label %loop
loop:
  %k = phi i32 [ 0, %copy_init ], [ %kn, %next ]
  %more = icmp slt i32 %k, %cnt
  br i1 %more, label %body, label %finish
body:
  %si = add i32 %from, %k
  %di = add i32 %ns, %k
  %si64 = sext i32 %si to i64
  %di64 = sext i32 %di to i64
  %src = getelementptr %WinReInst, ptr %arr, i64 %si64
  %dst = getelementptr %WinReInst, ptr %arr, i64 %di64
  %v = load %WinReInst, ptr %src
  store %WinReInst %v, ptr %dst
  %dopp = getelementptr %WinReInst, ptr %dst, i32 0, i32 0
  %dop = load i8, ptr %dopp
  %is_jmp = icmp eq i8 %dop, 6
  %is_spl = icmp eq i8 %dop, 7
  %has_x = or i1 %is_jmp, %is_spl
  br i1 %has_x, label %adj_x, label %next
adj_x:
  %dxp = getelementptr %WinReInst, ptr %dst, i32 0, i32 4
  %dx = load i32, ptr %dxp
  %dx_n = add i32 %dx, %delta
  store i32 %dx_n, ptr %dxp
  br i1 %is_spl, label %adj_y, label %next
adj_y:
  %dyp = getelementptr %WinReInst, ptr %dst, i32 0, i32 5
  %dy = load i32, ptr %dyp
  %dy_n = add i32 %dy, %delta
  store i32 %dy_n, ptr %dyp
  br label %next
next:
  %kn = add i32 %k, 1
  br label %loop
finish:
  store i32 %need, ptr %lp
  ret i32 %ns
ret_ns:
  ret i32 %ns
}

define internal void @win_re_cset_set(ptr %inst, i32 %b) {
entry:
  %lo_ok = icmp sge i32 %b, 0
  %hi_ok = icmp sle i32 %b, 255
  %ok = and i1 %lo_ok, %hi_ok
  br i1 %ok, label %do_set, label %done
do_set:
  %bidx = lshr i32 %b, 3
  %bidx64 = zext i32 %bidx to i64
  %bit = and i32 %b, 7
  %bit8 = trunc i32 %bit to i8
  %mask = shl i8 1, %bit8
  %cp = getelementptr %WinReInst, ptr %inst, i32 0, i32 6, i64 %bidx64
  %old = load i8, ptr %cp
  %nv = or i8 %old, %mask
  store i8 %nv, ptr %cp
  br label %done
done:
  ret void
}

define internal void @win_re_cset_range(ptr %inst, i32 %lo, i32 %hi) {
entry:
  br label %loop
loop:
  %c = phi i32 [ %lo, %entry ], [ %cn, %body ]
  %more = icmp sle i32 %c, %hi
  br i1 %more, label %body, label %done
body:
  call void @win_re_cset_set(ptr %inst, i32 %c)
  %cn = add i32 %c, 1
  br label %loop
done:
  ret void
}

define internal void @win_re_cset_invert(ptr %inst) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %in, %body ]
  %more = icmp slt i64 %i, 32
  br i1 %more, label %body, label %clear_nul
body:
  %cp = getelementptr %WinReInst, ptr %inst, i32 0, i32 6, i64 %i
  %v = load i8, ptr %cp
  %nv = xor i8 %v, -1
  store i8 %nv, ptr %cp
  %in = add i64 %i, 1
  br label %loop
clear_nul:
  %c0 = getelementptr %WinReInst, ptr %inst, i32 0, i32 6, i64 0
  %v0 = load i8, ptr %c0
  %v0c = and i8 %v0, -2
  store i8 %v0c, ptr %c0
  ret void
}

define internal i1 @win_re_cset_shorthand(ptr %inst, i8 %ec) {
entry:
  %is_d = icmp eq i8 %ec, 100
  br i1 %is_d, label %do_d, label %chk_w
do_d:
  call void @win_re_cset_range(ptr %inst, i32 48, i32 57)
  ret i1 true
chk_w:
  %is_w = icmp eq i8 %ec, 119
  br i1 %is_w, label %do_w, label %chk_s
do_w:
  call void @win_re_cset_range(ptr %inst, i32 48, i32 57)
  call void @win_re_cset_range(ptr %inst, i32 65, i32 90)
  call void @win_re_cset_range(ptr %inst, i32 97, i32 122)
  call void @win_re_cset_set(ptr %inst, i32 95)
  ret i1 true
chk_s:
  %is_s = icmp eq i8 %ec, 115
  br i1 %is_s, label %do_s, label %no
do_s:
  call void @win_re_cset_set(ptr %inst, i32 32)
  call void @win_re_cset_set(ptr %inst, i32 9)
  call void @win_re_cset_set(ptr %inst, i32 10)
  call void @win_re_cset_set(ptr %inst, i32 13)
  call void @win_re_cset_set(ptr %inst, i32 12)
  call void @win_re_cset_set(ptr %inst, i32 11)
  ret i1 true
no:
  ret i1 false
}

define internal i8 @win_re_esc_char(i8 %ec) {
entry:
  %is_n = icmp eq i8 %ec, 110
  br i1 %is_n, label %rn, label %chk_t
rn:
  ret i8 10
chk_t:
  %is_t = icmp eq i8 %ec, 116
  br i1 %is_t, label %rt, label %chk_r
rt:
  ret i8 9
chk_r:
  %is_r = icmp eq i8 %ec, 114
  br i1 %is_r, label %rr, label %lit
rr:
  ret i8 13
lit:
  ret i8 %ec
}

define internal void @win_re_parse_class(ptr %p) {
entry:
  %patp = getelementptr %WinReParser, ptr %p, i32 0, i32 0
  %posp = getelementptr %WinReParser, ptr %p, i32 0, i32 1
  %errp = getelementptr %WinReParser, ptr %p, i32 0, i32 5
  %pat = load ptr, ptr %patp
  %pos0 = load i64, ptr %posp
  %pos1 = add i64 %pos0, 1
  store i64 %pos1, ptr %posp
  %cnegp = getelementptr i8, ptr %pat, i64 %pos1
  %cneg = load i8, ptr %cnegp
  %is_neg = icmp eq i8 %cneg, 94
  %pos2 = select i1 %is_neg, i64 1, i64 0
  %pos3 = add i64 %pos1, %pos2
  store i64 %pos3, ptr %posp
  %idx = call i32 @win_re_emit(ptr %p, i8 3, i8 0, i32 0, i32 0)
  %err0 = load i32, ptr %errp
  %ok0 = icmp eq i32 %err0, 0
  br i1 %ok0, label %loop_init, label %done
loop_init:
  %ip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %arr = load ptr, ptr %ip
  %idx64 = sext i32 %idx to i64
  %inst = getelementptr %WinReInst, ptr %arr, i64 %idx64
  br label %loop
loop:
  %first = phi i1 [ true, %loop_init ], [ false, %next_iter ]
  %curpos = load i64, ptr %posp
  %cp = getelementptr i8, ptr %pat, i64 %curpos
  %ch = load i8, ptr %cp
  %is_nul = icmp eq i8 %ch, 0
  br i1 %is_nul, label %unclosed, label %chk_close
chk_close:
  %is_rb = icmp eq i8 %ch, 93
  %not_first = xor i1 %first, true
  %can_close = and i1 %is_rb, %not_first
  br i1 %can_close, label %closed, label %parse_c1
closed:
  %npos = add i64 %curpos, 1
  store i64 %npos, ptr %posp
  br i1 %is_neg, label %do_inv, label %done
do_inv:
  call void @win_re_cset_invert(ptr %inst)
  br label %done
parse_c1:
  %is_bs = icmp eq i8 %ch, 92
  br i1 %is_bs, label %c1_esc, label %c1_lit
c1_esc:
  %epos = add i64 %curpos, 1
  %ecp = getelementptr i8, ptr %pat, i64 %epos
  %ec = load i8, ptr %ecp
  %ec_nul = icmp eq i8 %ec, 0
  br i1 %ec_nul, label %unclosed, label %c1_esc_ok
c1_esc_ok:
  %epos2 = add i64 %epos, 1
  store i64 %epos2, ptr %posp
  %was_sh = call i1 @win_re_cset_shorthand(ptr %inst, i8 %ec)
  br i1 %was_sh, label %next_iter, label %c1_esc_char
c1_esc_char:
  %mc1 = call i8 @win_re_esc_char(i8 %ec)
  %c1_e32 = zext i8 %mc1 to i32
  br label %chk_range
c1_lit:
  %lpos = add i64 %curpos, 1
  store i64 %lpos, ptr %posp
  %c1_l32 = zext i8 %ch to i32
  br label %chk_range
chk_range:
  %c1 = phi i32 [ %c1_e32, %c1_esc_char ], [ %c1_l32, %c1_lit ]
  %rpos = load i64, ptr %posp
  %rp1 = getelementptr i8, ptr %pat, i64 %rpos
  %rc1 = load i8, ptr %rp1
  %is_dash = icmp eq i8 %rc1, 45
  br i1 %is_dash, label %chk_range_next, label %single_c1
chk_range_next:
  %rpos2 = add i64 %rpos, 1
  %rp2 = getelementptr i8, ptr %pat, i64 %rpos2
  %rc2 = load i8, ptr %rp2
  %end_or_rb = icmp eq i8 %rc2, 0
  %is_rb2 = icmp eq i8 %rc2, 93
  %not_range = or i1 %end_or_rb, %is_rb2
  br i1 %not_range, label %single_c1, label %parse_c2
parse_c2:
  %is_bs2 = icmp eq i8 %rc2, 92
  br i1 %is_bs2, label %c2_esc, label %c2_lit
c2_esc:
  %e2pos = add i64 %rpos2, 1
  %e2cp = getelementptr i8, ptr %pat, i64 %e2pos
  %e2c = load i8, ptr %e2cp
  %e2_nul = icmp eq i8 %e2c, 0
  br i1 %e2_nul, label %unclosed, label %c2_esc_ok
c2_esc_ok:
  %e2pos2 = add i64 %e2pos, 1
  store i64 %e2pos2, ptr %posp
  %mc2 = call i8 @win_re_esc_char(i8 %e2c)
  %c2_e32 = zext i8 %mc2 to i32
  br label %apply_range
c2_lit:
  %l2pos = add i64 %rpos2, 1
  store i64 %l2pos, ptr %posp
  %c2_l32 = zext i8 %rc2 to i32
  br label %apply_range
apply_range:
  %c2 = phi i32 [ %c2_e32, %c2_esc_ok ], [ %c2_l32, %c2_lit ]
  %bad_rng = icmp slt i32 %c2, %c1
  br i1 %bad_rng, label %unclosed, label %do_range
do_range:
  call void @win_re_cset_range(ptr %inst, i32 %c1, i32 %c2)
  br label %next_iter
single_c1:
  call void @win_re_cset_set(ptr %inst, i32 %c1)
  br label %next_iter
next_iter:
  br label %loop
unclosed:
  store i32 1, ptr %errp
  br label %done
done:
  ret void
}

define internal i1 @win_re_parse_atom(ptr %p) {
entry:
  %patp = getelementptr %WinReParser, ptr %p, i32 0, i32 0
  %posp = getelementptr %WinReParser, ptr %p, i32 0, i32 1
  %errp = getelementptr %WinReParser, ptr %p, i32 0, i32 5
  %pat = load ptr, ptr %patp
  %pos = load i64, ptr %posp
  %cp = getelementptr i8, ptr %pat, i64 %pos
  %ch = load i8, ptr %cp
  %is_end = icmp eq i8 %ch, 0
  %is_rp  = icmp eq i8 %ch, 41
  %is_bar = icmp eq i8 %ch, 124
  %s1 = or i1 %is_end, %is_rp
  %stop = or i1 %s1, %is_bar
  br i1 %stop, label %ret_false, label %chk_bad_quant
chk_bad_quant:
  %is_st = icmp eq i8 %ch, 42
  %is_pl = icmp eq i8 %ch, 43
  %is_qm = icmp eq i8 %ch, 63
  %q1 = or i1 %is_st, %is_pl
  %badq = or i1 %q1, %is_qm
  br i1 %badq, label %syntax_err, label %chk_lp
chk_lp:
  %is_lp = icmp eq i8 %ch, 40
  br i1 %is_lp, label %do_group, label %chk_lb
do_group:
  %pos_g1 = add i64 %pos, 1
  store i64 %pos_g1, ptr %posp
  call void @win_re_parse_alt(ptr %p)
  %eg = load i32, ptr %errp
  %eg_ok = icmp eq i32 %eg, 0
  br i1 %eg_ok, label %chk_close_rp, label %ret_false
chk_close_rp:
  %pos_g2 = load i64, ptr %posp
  %gcp = getelementptr i8, ptr %pat, i64 %pos_g2
  %gch = load i8, ptr %gcp
  %has_rp = icmp eq i8 %gch, 41
  br i1 %has_rp, label %close_rp_ok, label %syntax_err
close_rp_ok:
  %pos_g3 = add i64 %pos_g2, 1
  store i64 %pos_g3, ptr %posp
  ret i1 true
chk_lb:
  %is_lb = icmp eq i8 %ch, 91
  br i1 %is_lb, label %do_class, label %chk_dot
do_class:
  call void @win_re_parse_class(ptr %p)
  %ec = load i32, ptr %errp
  %ec_ok = icmp eq i32 %ec, 0
  ret i1 %ec_ok
chk_dot:
  %is_dot = icmp eq i8 %ch, 46
  br i1 %is_dot, label %do_dot, label %chk_bol
do_dot:
  %pos_d = add i64 %pos, 1
  store i64 %pos_d, ptr %posp
  %unused_d = call i32 @win_re_emit(ptr %p, i8 2, i8 0, i32 0, i32 0)
  ret i1 true
chk_bol:
  %is_bol = icmp eq i8 %ch, 94
  br i1 %is_bol, label %do_bol, label %chk_eol
do_bol:
  %pos_b = add i64 %pos, 1
  store i64 %pos_b, ptr %posp
  %unused_b = call i32 @win_re_emit(ptr %p, i8 4, i8 0, i32 0, i32 0)
  ret i1 true
chk_eol:
  %is_eol = icmp eq i8 %ch, 36
  br i1 %is_eol, label %do_eol, label %chk_bs
do_eol:
  %pos_e = add i64 %pos, 1
  store i64 %pos_e, ptr %posp
  %unused_e = call i32 @win_re_emit(ptr %p, i8 5, i8 0, i32 0, i32 0)
  ret i1 true
chk_bs:
  %is_bs = icmp eq i8 %ch, 92
  br i1 %is_bs, label %do_bs, label %do_lit
do_bs:
  %pos_bs1 = add i64 %pos, 1
  %bcp = getelementptr i8, ptr %pat, i64 %pos_bs1
  %bc = load i8, ptr %bcp
  %bc_nul = icmp eq i8 %bc, 0
  br i1 %bc_nul, label %syntax_err, label %do_bs_ok
do_bs_ok:
  %pos_bs2 = add i64 %pos_bs1, 1
  store i64 %pos_bs2, ptr %posp
  %is_ld = icmp eq i8 %bc, 100
  %is_ud = icmp eq i8 %bc, 68
  %is_lw = icmp eq i8 %bc, 119
  %is_uw = icmp eq i8 %bc, 87
  %is_ls = icmp eq i8 %bc, 115
  %is_us = icmp eq i8 %bc, 83
  %sh1 = or i1 %is_ld, %is_ud
  %sh2 = or i1 %is_lw, %is_uw
  %sh3 = or i1 %is_ls, %is_us
  %sh12 = or i1 %sh1, %sh2
  %is_sh = or i1 %sh12, %sh3
  br i1 %is_sh, label %do_bs_sh, label %do_bs_char
do_bs_sh:
  %inv1 = or i1 %is_ud, %is_uw
  %inv = or i1 %inv1, %is_us
  %low_bc = or i8 %bc, 32
  %sidx = call i32 @win_re_emit(ptr %p, i8 3, i8 0, i32 0, i32 0)
  %sip = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %sarr = load ptr, ptr %sip
  %sidx64 = sext i32 %sidx to i64
  %sinst = getelementptr %WinReInst, ptr %sarr, i64 %sidx64
  %unused_sh = call i1 @win_re_cset_shorthand(ptr %sinst, i8 %low_bc)
  br i1 %inv, label %do_bs_inv, label %ret_true
do_bs_inv:
  call void @win_re_cset_invert(ptr %sinst)
  ret i1 true
do_bs_char:
  %mbc = call i8 @win_re_esc_char(i8 %bc)
  %unused_bc = call i32 @win_re_emit(ptr %p, i8 1, i8 %mbc, i32 0, i32 0)
  ret i1 true
do_lit:
  %pos_l = add i64 %pos, 1
  store i64 %pos_l, ptr %posp
  %unused_l = call i32 @win_re_emit(ptr %p, i8 1, i8 %ch, i32 0, i32 0)
  ret i1 true
syntax_err:
  store i32 1, ptr %errp
  ret i1 false
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

define internal void @win_re_parse_seq(ptr %p) {
entry:
  %patp = getelementptr %WinReParser, ptr %p, i32 0, i32 0
  %posp = getelementptr %WinReParser, ptr %p, i32 0, i32 1
  %lp   = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %errp = getelementptr %WinReParser, ptr %p, i32 0, i32 5
  %pat = load ptr, ptr %patp
  br label %loop
loop:
  %err = load i32, ptr %errp
  %ok = icmp eq i32 %err, 0
  br i1 %ok, label %parse_one, label %done
parse_one:
  %astart = load i32, ptr %lp
  %got = call i1 @win_re_parse_atom(ptr %p)
  %err2 = load i32, ptr %errp
  %ok2 = icmp eq i32 %err2, 0
  %cont = and i1 %got, %ok2
  br i1 %cont, label %chk_quant, label %done
chk_quant:
  %aend = load i32, ptr %lp
  %pos = load i64, ptr %posp
  %qp = getelementptr i8, ptr %pat, i64 %pos
  %q = load i8, ptr %qp
  %is_star = icmp eq i8 %q, 42
  br i1 %is_star, label %do_star, label %chk_plus
do_star:
  %pos_s = add i64 %pos, 1
  store i64 %pos_s, ptr %posp
  %s_b1 = add i32 %astart, 1
  %s_out = add i32 %aend, 2
  call void @win_re_insert_at(ptr %p, i32 %astart, i8 7, i32 %s_b1, i32 %s_out)
  %unused_sj = call i32 @win_re_emit(ptr %p, i8 6, i8 0, i32 %astart, i32 0)
  br label %loop
chk_plus:
  %is_plus = icmp eq i8 %q, 43
  br i1 %is_plus, label %do_plus, label %chk_qmark
do_plus:
  %pos_p = add i64 %pos, 1
  store i64 %pos_p, ptr %posp
  %p_out = add i32 %aend, 1
  %unused_ps = call i32 @win_re_emit(ptr %p, i8 7, i8 0, i32 %astart, i32 %p_out)
  br label %loop
chk_qmark:
  %is_qm = icmp eq i8 %q, 63
  br i1 %is_qm, label %do_qmark, label %chk_brace
do_qmark:
  %pos_q = add i64 %pos, 1
  store i64 %pos_q, ptr %posp
  %q_b1 = add i32 %astart, 1
  %q_out = add i32 %aend, 1
  call void @win_re_insert_at(ptr %p, i32 %astart, i8 7, i32 %q_b1, i32 %q_out)
  br label %loop
chk_brace:
  %is_br = icmp eq i8 %q, 123
  br i1 %is_br, label %try_brace, label %loop
try_brace:
  %bpos0 = add i64 %pos, 1
  %bc0p = getelementptr i8, ptr %pat, i64 %bpos0
  %bc0 = load i8, ptr %bc0p
  %d0_lo = icmp uge i8 %bc0, 48
  %d0_hi = icmp ule i8 %bc0, 57
  %is_dig0 = and i1 %d0_lo, %d0_hi
  br i1 %is_dig0, label %parse_m_loop, label %loop
parse_m_loop:
  %mp = phi i64 [ %bpos0, %try_brace ], [ %mpn, %parse_m_step ]
  %mv = phi i32 [ 0, %try_brace ], [ %mvn, %parse_m_step ]
  %mcp = getelementptr i8, ptr %pat, i64 %mp
  %mc = load i8, ptr %mcp
  %md_lo = icmp uge i8 %mc, 48
  %md_hi = icmp ule i8 %mc, 57
  %md_ok = and i1 %md_lo, %md_hi
  br i1 %md_ok, label %parse_m_step, label %after_m
parse_m_step:
  %mv10 = mul i32 %mv, 10
  %mdig = sub i8 %mc, 48
  %mdig32 = zext i8 %mdig to i32
  %mv_cap = icmp sgt i32 %mv, 1000
  %mvn0 = add i32 %mv10, %mdig32
  %mvn = select i1 %mv_cap, i32 1001, i32 %mvn0
  %mpn = add i64 %mp, 1
  br label %parse_m_loop
after_m:
  %is_rb_only = icmp eq i8 %mc, 125
  br i1 %is_rb_only, label %brace_exact, label %chk_comma
brace_exact:
  %b_end1 = add i64 %mp, 1
  store i64 %b_end1, ptr %posp
  br label %apply_brace_m
chk_comma:
  %is_cm = icmp eq i8 %mc, 44
  br i1 %is_cm, label %parse_n_init, label %loop
parse_n_init:
  %np0 = add i64 %mp, 1
  %nc0p = getelementptr i8, ptr %pat, i64 %np0
  %nc0 = load i8, ptr %nc0p
  %is_unb = icmp eq i8 %nc0, 125
  br i1 %is_unb, label %brace_unbounded, label %parse_n_loop
brace_unbounded:
  %b_end2 = add i64 %np0, 1
  store i64 %b_end2, ptr %posp
  br label %apply_brace_m
parse_n_loop:
  %np = phi i64 [ %np0, %parse_n_init ], [ %npn, %parse_n_step ]
  %nv = phi i32 [ 0, %parse_n_init ], [ %nvn, %parse_n_step ]
  %ncp = getelementptr i8, ptr %pat, i64 %np
  %nc = load i8, ptr %ncp
  %nd_lo = icmp uge i8 %nc, 48
  %nd_hi = icmp ule i8 %nc, 57
  %nd_ok = and i1 %nd_lo, %nd_hi
  br i1 %nd_ok, label %parse_n_step, label %after_n
parse_n_step:
  %nv10 = mul i32 %nv, 10
  %ndig = sub i8 %nc, 48
  %ndig32 = zext i8 %ndig to i32
  %nv_cap = icmp sgt i32 %nv, 1000
  %nvn0 = add i32 %nv10, %ndig32
  %nvn = select i1 %nv_cap, i32 1001, i32 %nvn0
  %npn = add i64 %np, 1
  br label %parse_n_loop
after_n:
  %has_close = icmp eq i8 %nc, 125
  br i1 %has_close, label %brace_bounded, label %loop
brace_bounded:
  %b_end3 = add i64 %np, 1
  store i64 %b_end3, ptr %posp
  br label %apply_brace_m
apply_brace_m:
  %b_unb = phi i1 [ false, %brace_exact ], [ true, %brace_unbounded ], [ false, %brace_bounded ]
  %b_max = phi i32 [ %mv, %brace_exact ], [ %mv, %brace_unbounded ], [ %nv, %brace_bounded ]
  %bad_mn = icmp slt i32 %b_max, %mv
  %not_unb = xor i1 %b_unb, true
  %inv_mn = and i1 %bad_mn, %not_unb
  %too_big_m = icmp sgt i32 %mv, 64
  %too_big_n = icmp sgt i32 %b_max, 64
  %tb1 = or i1 %too_big_m, %too_big_n
  %bad_b = or i1 %inv_mn, %tb1
  br i1 %bad_b, label %brace_err, label %brace_emit
brace_err:
  store i32 1, ptr %errp
  br label %done
brace_emit:
  %m_is_0 = icmp eq i32 %mv, 0
  br i1 %m_is_0, label %brace_m0, label %brace_mpos
brace_m0:
  br i1 %b_unb, label %brace_m0_star, label %brace_m0_fin
brace_m0_star:
  %bs_b1 = add i32 %astart, 1
  %bs_out = add i32 %aend, 2
  call void @win_re_insert_at(ptr %p, i32 %astart, i8 7, i32 %bs_b1, i32 %bs_out)
  %unused_bsj = call i32 @win_re_emit(ptr %p, i8 6, i8 0, i32 %astart, i32 0)
  br label %loop
brace_m0_fin:
  %n_is_0 = icmp eq i32 %b_max, 0
  br i1 %n_is_0, label %brace_drop0, label %brace_m0_opt
brace_drop0:
  store i32 %astart, ptr %lp
  br label %loop
brace_m0_opt:
  %bo_rem = sub i32 %b_max, 1
  br label %brace_m0_clone
brace_m0_clone:
  %bo_k = phi i32 [ 0, %brace_m0_opt ], [ %bo_kn, %brace_m0_body ]
  %bo_more = icmp slt i32 %bo_k, %bo_rem
  br i1 %bo_more, label %brace_m0_body, label %brace_m0_wrap_first
brace_m0_body:
  %bo_cs = call i32 @win_re_clone_range(ptr %p, i32 %astart, i32 %aend)
  %bo_ce = load i32, ptr %lp
  %bo_b1 = add i32 %bo_cs, 1
  %bo_out = add i32 %bo_ce, 1
  call void @win_re_insert_at(ptr %p, i32 %bo_cs, i8 7, i32 %bo_b1, i32 %bo_out)
  %bo_kn = add i32 %bo_k, 1
  br label %brace_m0_clone
brace_m0_wrap_first:
  %bw_b1 = add i32 %astart, 1
  %bw_out = add i32 %aend, 1
  call void @win_re_insert_at(ptr %p, i32 %astart, i8 7, i32 %bw_b1, i32 %bw_out)
  br label %loop
brace_mpos:
  %req_extra = sub i32 %mv, 1
  br label %brace_req_loop
brace_req_loop:
  %rk = phi i32 [ 0, %brace_mpos ], [ %rkn, %brace_req_body ]
  %last_st = phi i32 [ %astart, %brace_mpos ], [ %rcs, %brace_req_body ]
  %rmore = icmp slt i32 %rk, %req_extra
  br i1 %rmore, label %brace_req_body, label %brace_after_req
brace_req_body:
  %rcs = call i32 @win_re_clone_range(ptr %p, i32 %astart, i32 %aend)
  %rkn = add i32 %rk, 1
  br label %brace_req_loop
brace_after_req:
  br i1 %b_unb, label %brace_plus_tail, label %brace_opt_tail
brace_plus_tail:
  %pl_end = load i32, ptr %lp
  %pl_out = add i32 %pl_end, 1
  %unused_bpl = call i32 @win_re_emit(ptr %p, i8 7, i8 0, i32 %last_st, i32 %pl_out)
  br label %loop
brace_opt_tail:
  %opt_cnt = sub i32 %b_max, %mv
  br label %brace_opt_loop
brace_opt_loop:
  %ok_i = phi i32 [ 0, %brace_opt_tail ], [ %ok_in, %brace_opt_body ]
  %omore = icmp slt i32 %ok_i, %opt_cnt
  br i1 %omore, label %brace_opt_body, label %loop
brace_opt_body:
  %ocs = call i32 @win_re_clone_range(ptr %p, i32 %astart, i32 %aend)
  %oce = load i32, ptr %lp
  %ob1 = add i32 %ocs, 1
  %oout = add i32 %oce, 1
  call void @win_re_insert_at(ptr %p, i32 %ocs, i8 7, i32 %ob1, i32 %oout)
  %ok_in = add i32 %ok_i, 1
  br label %brace_opt_loop
done:
  ret void
}

define internal void @win_re_parse_alt(ptr %p) {
entry:
  %patp = getelementptr %WinReParser, ptr %p, i32 0, i32 0
  %posp = getelementptr %WinReParser, ptr %p, i32 0, i32 1
  %ip   = getelementptr %WinReParser, ptr %p, i32 0, i32 2
  %lp   = getelementptr %WinReParser, ptr %p, i32 0, i32 3
  %errp = getelementptr %WinReParser, ptr %p, i32 0, i32 5
  %depp = getelementptr %WinReParser, ptr %p, i32 0, i32 6
  %dep = load i32, ptr %depp
  %too_deep = icmp sge i32 %dep, 64
  br i1 %too_deep, label %depth_err, label %depth_ok
depth_err:
  store i32 1, ptr %errp
  ret void
depth_ok:
  %dep_inc = add i32 %dep, 1
  store i32 %dep_inc, ptr %depp
  %pat = load ptr, ptr %patp
  %alt_start = load i32, ptr %lp
  call void @win_re_parse_seq(ptr %p)
  br label %alt_loop
alt_loop:
  %err = load i32, ptr %errp
  %ok = icmp eq i32 %err, 0
  br i1 %ok, label %chk_bar, label %done
chk_bar:
  %pos = load i64, ptr %posp
  %cp = getelementptr i8, ptr %pat, i64 %pos
  %ch = load i8, ptr %cp
  %is_bar = icmp eq i8 %ch, 124
  br i1 %is_bar, label %do_bar, label %done
do_bar:
  %npos = add i64 %pos, 1
  store i64 %npos, ptr %posp
  %b1 = add i32 %alt_start, 1
  call void @win_re_insert_at(ptr %p, i32 %alt_start, i8 7, i32 %b1, i32 0)
  %jmp_idx = call i32 @win_re_emit(ptr %p, i8 6, i8 0, i32 0, i32 0)
  %b2_start = load i32, ptr %lp
  %arr1 = load ptr, ptr %ip
  %as64 = sext i32 %alt_start to i64
  %spl_slot = getelementptr %WinReInst, ptr %arr1, i64 %as64
  %spl_yp = getelementptr %WinReInst, ptr %spl_slot, i32 0, i32 5
  store i32 %b2_start, ptr %spl_yp
  call void @win_re_parse_seq(ptr %p)
  %end_pc = load i32, ptr %lp
  %arr2 = load ptr, ptr %ip
  %ji64 = sext i32 %jmp_idx to i64
  %jmp_slot = getelementptr %WinReInst, ptr %arr2, i64 %ji64
  %jmp_xp = getelementptr %WinReInst, ptr %jmp_slot, i32 0, i32 4
  store i32 %end_pc, ptr %jmp_xp
  br label %alt_loop
done:
  store i32 %dep, ptr %depp
  ret void
}

define internal void @win_re_add_state(ptr %insts, i32 %ninst, ptr %list, ptr %llenp, ptr %vis, i32 %gen, ptr %stk, i32 %start_pc, i64 %pos, i64 %tlen, i32 %eflags) {
entry:
  store i32 %start_pc, ptr %stk
  br label %loop
loop:
  %top = phi i32 [ 1, %entry ], [ %top_next, %next ]
  %has = icmp sgt i32 %top, 0
  br i1 %has, label %pop, label %done
pop:
  %t1 = sub i32 %top, 1
  %t1_64 = sext i32 %t1 to i64
  %sp = getelementptr i32, ptr %stk, i64 %t1_64
  %pc = load i32, ptr %sp
  %ge0 = icmp sge i32 %pc, 0
  %ltn = icmp slt i32 %pc, %ninst
  %inb = and i1 %ge0, %ltn
  br i1 %inb, label %chk_vis, label %skip
chk_vis:
  %pc64 = sext i32 %pc to i64
  %vp = getelementptr i32, ptr %vis, i64 %pc64
  %v = load i32, ptr %vp
  %seen = icmp eq i32 %v, %gen
  br i1 %seen, label %skip, label %mark
mark:
  store i32 %gen, ptr %vp
  %inst = getelementptr %WinReInst, ptr %insts, i64 %pc64
  %opp = getelementptr %WinReInst, ptr %inst, i32 0, i32 0
  %op = load i8, ptr %opp
  %is_jmp = icmp eq i8 %op, 6
  br i1 %is_jmp, label %do_jmp, label %chk_spl
do_jmp:
  %xp = getelementptr %WinReInst, ptr %inst, i32 0, i32 4
  %tx = load i32, ptr %xp
  store i32 %tx, ptr %sp
  %top_j = add i32 %t1, 1
  br label %next
chk_spl:
  %is_spl = icmp eq i8 %op, 7
  br i1 %is_spl, label %do_spl, label %chk_bol
do_spl:
  %sxp = getelementptr %WinReInst, ptr %inst, i32 0, i32 4
  %syp = getelementptr %WinReInst, ptr %inst, i32 0, i32 5
  %sx = load i32, ptr %sxp
  %sy = load i32, ptr %syp
  store i32 %sy, ptr %sp
  %t2 = add i32 %t1, 1
  %t2_64 = sext i32 %t2 to i64
  %sp2 = getelementptr i32, ptr %stk, i64 %t2_64
  store i32 %sx, ptr %sp2
  %top_s = add i32 %t1, 2
  br label %next
chk_bol:
  %is_bol = icmp eq i8 %op, 4
  br i1 %is_bol, label %do_bol, label %chk_eol
do_bol:
  %at0 = icmp eq i64 %pos, 0
  %nb = and i32 %eflags, 1
  %allow_bol = icmp eq i32 %nb, 0
  %bol_ok = and i1 %at0, %allow_bol
  br i1 %bol_ok, label %push_next, label %skip
chk_eol:
  %is_eol = icmp eq i8 %op, 5
  br i1 %is_eol, label %do_eol, label %append_state
do_eol:
  %ate = icmp eq i64 %pos, %tlen
  %ne = and i32 %eflags, 2
  %allow_eol = icmp eq i32 %ne, 0
  %eol_ok = and i1 %ate, %allow_eol
  br i1 %eol_ok, label %push_next, label %skip
push_next:
  %pc1 = add i32 %pc, 1
  store i32 %pc1, ptr %sp
  %top_p = add i32 %t1, 1
  br label %next
append_state:
  %ll = load i32, ptr %llenp
  %ll64 = sext i32 %ll to i64
  %lp = getelementptr i32, ptr %list, i64 %ll64
  store i32 %pc, ptr %lp
  %lln = add i32 %ll, 1
  store i32 %lln, ptr %llenp
  br label %skip
skip:
  br label %next
next:
  %top_next = phi i32 [ %top_j, %do_jmp ], [ %top_s, %do_spl ], [ %top_p, %push_next ], [ %t1, %skip ]
  br label %loop
done:
  ret void
}

define i32 @regcomp(ptr %preg, ptr %regex, i32 %cflags) {
entry:
  %pnull = icmp eq ptr %preg, null
  %rnull = icmp eq ptr %regex, null
  %bad = or i1 %pnull, %rnull
  br i1 %bad, label %ret_err, label %init
init:
  store ptr null, ptr %preg
  %parser = alloca %WinReParser, align 8
  store %WinReParser zeroinitializer, ptr %parser
  %patp = getelementptr %WinReParser, ptr %parser, i32 0, i32 0
  store ptr %regex, ptr %patp
  call void @win_re_parse_alt(ptr %parser)
  %errp = getelementptr %WinReParser, ptr %parser, i32 0, i32 5
  %err = load i32, ptr %errp
  %posp = getelementptr %WinReParser, ptr %parser, i32 0, i32 1
  %pos = load i64, ptr %posp
  %ep = getelementptr i8, ptr %regex, i64 %pos
  %ec = load i8, ptr %ep
  %no_err = icmp eq i32 %err, 0
  %at_end = icmp eq i8 %ec, 0
  %ok = and i1 %no_err, %at_end
  br i1 %ok, label %emit_match, label %fail_cleanup
emit_match:
  %unused_m = call i32 @win_re_emit(ptr %parser, i8 0, i8 0, i32 0, i32 0)
  %err2 = load i32, ptr %errp
  %ok2 = icmp eq i32 %err2, 0
  br i1 %ok2, label %alloc_prog, label %fail_cleanup
alloc_prog:
  %prog = call ptr @malloc(i64 16)
  %p_null = icmp eq ptr %prog, null
  br i1 %p_null, label %fail_cleanup, label %store_prog
store_prog:
  %ip = getelementptr %WinReParser, ptr %parser, i32 0, i32 2
  %lp = getelementptr %WinReParser, ptr %parser, i32 0, i32 3
  %cp = getelementptr %WinReParser, ptr %parser, i32 0, i32 4
  %insts = load ptr, ptr %ip
  %len = load i32, ptr %lp
  %cap = load i32, ptr %cp
  %pp0 = getelementptr %WinReProg, ptr %prog, i32 0, i32 0
  %pp1 = getelementptr %WinReProg, ptr %prog, i32 0, i32 1
  %pp2 = getelementptr %WinReProg, ptr %prog, i32 0, i32 2
  store ptr %insts, ptr %pp0
  store i32 %len, ptr %pp1
  store i32 %cap, ptr %pp2
  store ptr %prog, ptr %preg
  ret i32 0
fail_cleanup:
  %fip = getelementptr %WinReParser, ptr %parser, i32 0, i32 2
  %finsts = load ptr, ptr %fip
  %has_fi = icmp ne ptr %finsts, null
  br i1 %has_fi, label %free_fi, label %ret_err
free_fi:
  call void @free(ptr %finsts)
  br label %ret_err
ret_err:
  ret i32 -1
}

define i32 @regexec(ptr %preg, ptr %str, i64 %nmatch, ptr %pmatch, i32 %eflags) {
entry:
  %pnull = icmp eq ptr %preg, null
  %snull = icmp eq ptr %str, null
  %bad = or i1 %pnull, %snull
  br i1 %bad, label %ret_nomatch, label %load_prog
load_prog:
  %prog = load ptr, ptr %preg
  %pr_null = icmp eq ptr %prog, null
  br i1 %pr_null, label %ret_nomatch, label %get_insts
get_insts:
  %pp0 = getelementptr %WinReProg, ptr %prog, i32 0, i32 0
  %pp1 = getelementptr %WinReProg, ptr %prog, i32 0, i32 1
  %insts = load ptr, ptr %pp0
  %ninst = load i32, ptr %pp1
  %valid_n = icmp sgt i32 %ninst, 0
  br i1 %valid_n, label %len_loop, label %ret_nomatch
len_loop:
  %tlen = phi i64 [ 0, %get_insts ], [ %tlen_n, %len_step ]
  %tcp = getelementptr i8, ptr %str, i64 %tlen
  %tc = load i8, ptr %tcp
  %at_nul = icmp eq i8 %tc, 0
  br i1 %at_nul, label %alloc_scratch, label %len_step
len_step:
  %tlen_n = add i64 %tlen, 1
  br label %len_loop
alloc_scratch:
  %stk_curr = alloca [256 x i32], align 16
  %stk_next = alloca [256 x i32], align 16
  %stk_vis  = alloca [256 x i32], align 16
  %stk_dfs  = alloca [512 x i32], align 16
  %use_stk = icmp sle i32 %ninst, 256
  br i1 %use_stk, label %init_vis, label %alloc_heap
alloc_heap:
  %ni64 = sext i32 %ninst to i64
  %tot_i32 = mul i64 %ni64, 5
  %hbuf = call ptr @calloc(i64 %tot_i32, i64 4)
  %hnull = icmp eq ptr %hbuf, null
  br i1 %hnull, label %ret_nomatch, label %heap_ptrs
heap_ptrs:
  %h_curr = getelementptr i32, ptr %hbuf, i64 0
  %h_next = getelementptr i32, ptr %hbuf, i64 %ni64
  %off2 = mul i64 %ni64, 2
  %h_vis  = getelementptr i32, ptr %hbuf, i64 %off2
  %off3 = mul i64 %ni64, 3
  %h_dfs  = getelementptr i32, ptr %hbuf, i64 %off3
  br label %scratch_ready
init_vis:
  br label %zvis_loop
zvis_loop:
  %zi = phi i32 [ 0, %init_vis ], [ %zin, %zvis_body ]
  %zmore = icmp slt i32 %zi, %ninst
  br i1 %zmore, label %zvis_body, label %scratch_ready
zvis_body:
  %zi64 = sext i32 %zi to i64
  %zvp = getelementptr i32, ptr %stk_vis, i64 %zi64
  store i32 0, ptr %zvp
  %zin = add i32 %zi, 1
  br label %zvis_loop
scratch_ready:
  %heap_raw = phi ptr [ null, %zvis_loop ], [ %hbuf, %heap_ptrs ]
  %bufA = phi ptr [ %stk_curr, %zvis_loop ], [ %h_curr, %heap_ptrs ]
  %bufB = phi ptr [ %stk_next, %zvis_loop ], [ %h_next, %heap_ptrs ]
  %vis  = phi ptr [ %stk_vis,  %zvis_loop ], [ %h_vis,  %heap_ptrs ]
  %dfs  = phi ptr [ %stk_dfs,  %zvis_loop ], [ %h_dfs,  %heap_ptrs ]
  %clenp = alloca i32, align 4
  %nlenp = alloca i32, align 4
  %genp  = alloca i32, align 4
  store i32 1, ptr %genp
  br label %start_loop
start_loop:
  %start = phi i64 [ 0, %scratch_ready ], [ %start_n, %start_next ]
  %s_more = icmp sle i64 %start, %tlen
  br i1 %s_more, label %start_body, label %no_match_free
start_body:
  %g0 = load i32, ptr %genp
  %g0_ov = icmp sge i32 %g0, 2000000000
  br i1 %g0_ov, label %reset_vis, label %start_go
reset_vis:
  br label %rvis_loop
rvis_loop:
  %ri = phi i32 [ 0, %reset_vis ], [ %rin, %rvis_body ]
  %rmore = icmp slt i32 %ri, %ninst
  br i1 %rmore, label %rvis_body, label %reset_vis_done
rvis_body:
  %ri64 = sext i32 %ri to i64
  %rvp = getelementptr i32, ptr %vis, i64 %ri64
  store i32 0, ptr %rvp
  %rin = add i32 %ri, 1
  br label %rvis_loop
reset_vis_done:
  store i32 1, ptr %genp
  br label %start_go
start_go:
  %g1 = load i32, ptr %genp
  %g1n = add i32 %g1, 1
  store i32 %g1n, ptr %genp
  store i32 0, ptr %clenp
  call void @win_re_add_state(ptr %insts, i32 %ninst, ptr %bufA, ptr %clenp, ptr %vis, i32 %g1n, ptr %dfs, i32 0, i64 %start, i64 %tlen, i32 %eflags)
  br label %pos_loop
pos_loop:
  %pos = phi i64 [ %start, %start_go ], [ %pos_n, %pos_step_done ]
  %curL = phi ptr [ %bufA, %start_go ], [ %nxtL, %pos_step_done ]
  %nxtL = phi ptr [ %bufB, %start_go ], [ %curL, %pos_step_done ]
  %best = phi i64 [ -1, %start_go ], [ %best_n, %pos_step_done ]
  %clen = load i32, ptr %clenp
  %has_cur = icmp sgt i32 %clen, 0
  br i1 %has_cur, label %chk_match_loop, label %after_pos
chk_match_loop:
  %mi = phi i32 [ 0, %pos_loop ], [ %min, %chk_match_next ]
  %m_more = icmp slt i32 %mi, %clen
  br i1 %m_more, label %chk_match_body, label %match_done
chk_match_body:
  %mi64 = sext i32 %mi to i64
  %mpcp = getelementptr i32, ptr %curL, i64 %mi64
  %mpc = load i32, ptr %mpcp
  %mpc64 = sext i32 %mpc to i64
  %minst = getelementptr %WinReInst, ptr %insts, i64 %mpc64
  %mopp = getelementptr %WinReInst, ptr %minst, i32 0, i32 0
  %mop = load i8, ptr %mopp
  %is_acc = icmp eq i8 %mop, 0
  br i1 %is_acc, label %match_hit, label %chk_match_next
chk_match_next:
  %min = add i32 %mi, 1
  br label %chk_match_loop
match_hit:
  br label %match_done
match_done:
  %best_n = phi i64 [ %best, %chk_match_loop ], [ %pos, %match_hit ]
  %can_adv = icmp slt i64 %pos, %tlen
  br i1 %can_adv, label %step_char, label %after_pos_end
step_char:
  %chp = getelementptr i8, ptr %str, i64 %pos
  %ch = load i8, ptr %chp
  %ch32 = zext i8 %ch to i32
  %pos_n = add i64 %pos, 1
  store i32 0, ptr %nlenp
  %g2 = load i32, ptr %genp
  %g2n = add i32 %g2, 1
  store i32 %g2n, ptr %genp
  br label %trans_loop
trans_loop:
  %ki = phi i32 [ 0, %step_char ], [ %kin, %trans_next ]
  %kmore = icmp slt i32 %ki, %clen
  br i1 %kmore, label %trans_body, label %pos_step_done
trans_body:
  %ki64 = sext i32 %ki to i64
  %kpcp = getelementptr i32, ptr %curL, i64 %ki64
  %kpc = load i32, ptr %kpcp
  %kpc64 = sext i32 %kpc to i64
  %kinst = getelementptr %WinReInst, ptr %insts, i64 %kpc64
  %kopp = getelementptr %WinReInst, ptr %kinst, i32 0, i32 0
  %kop = load i8, ptr %kopp
  %is_char = icmp eq i8 %kop, 1
  br i1 %is_char, label %t_char, label %t_chk_any
t_char:
  %kchp = getelementptr %WinReInst, ptr %kinst, i32 0, i32 1
  %kch = load i8, ptr %kchp
  %cm = icmp eq i8 %ch, %kch
  br i1 %cm, label %t_push, label %trans_next
t_chk_any:
  %is_any = icmp eq i8 %kop, 2
  br i1 %is_any, label %t_any, label %t_chk_cset
t_any:
  %nz = icmp ne i8 %ch, 0
  br i1 %nz, label %t_push, label %trans_next
t_chk_cset:
  %is_cs = icmp eq i8 %kop, 3
  br i1 %is_cs, label %t_cset, label %trans_next
t_cset:
  %bidx = lshr i32 %ch32, 3
  %bidx64 = zext i32 %bidx to i64
  %bit = and i32 %ch32, 7
  %bit8 = trunc i32 %bit to i8
  %bp = getelementptr %WinReInst, ptr %kinst, i32 0, i32 6, i64 %bidx64
  %bv = load i8, ptr %bp
  %shv = lshr i8 %bv, %bit8
  %bset = and i8 %shv, 1
  %csm = icmp ne i8 %bset, 0
  br i1 %csm, label %t_push, label %trans_next
t_push:
  %kpc1 = add i32 %kpc, 1
  call void @win_re_add_state(ptr %insts, i32 %ninst, ptr %nxtL, ptr %nlenp, ptr %vis, i32 %g2n, ptr %dfs, i32 %kpc1, i64 %pos_n, i64 %tlen, i32 %eflags)
  br label %trans_next
trans_next:
  %kin = add i32 %ki, 1
  br label %trans_loop
pos_step_done:
  %nl_fin = load i32, ptr %nlenp
  store i32 %nl_fin, ptr %clenp
  br label %pos_loop
after_pos:
  br label %chk_best
after_pos_end:
  br label %chk_best
chk_best:
  %final_best = phi i64 [ %best, %after_pos ], [ %best_n, %after_pos_end ]
  %found = icmp sge i64 %final_best, 0
  br i1 %found, label %found_match, label %start_next
start_next:
  %start_n = add i64 %start, 1
  br label %start_loop
found_match:
  %has_nm = icmp sgt i64 %nmatch, 0
  %has_pm = icmp ne ptr %pmatch, null
  %wr_pm = and i1 %has_nm, %has_pm
  br i1 %wr_pm, label %write_pm, label %match_free
write_pm:
  %so32 = trunc i64 %start to i32
  %eo32 = trunc i64 %final_best to i32
  store i32 %so32, ptr %pmatch
  %eop = getelementptr i8, ptr %pmatch, i64 4
  store i32 %eo32, ptr %eop
  br label %match_free
match_free:
  %hf1 = icmp ne ptr %heap_raw, null
  br i1 %hf1, label %do_hf1, label %ret_ok
do_hf1:
  call void @free(ptr %heap_raw)
  br label %ret_ok
ret_ok:
  ret i32 0
no_match_free:
  %hf2 = icmp ne ptr %heap_raw, null
  br i1 %hf2, label %do_hf2, label %ret_nomatch
do_hf2:
  call void @free(ptr %heap_raw)
  br label %ret_nomatch
ret_nomatch:
  ret i32 1
}

define void @regfree(ptr %preg) {
entry:
  %pnull = icmp eq ptr %preg, null
  br i1 %pnull, label %done, label %load_p
load_p:
  %prog = load ptr, ptr %preg
  %pr_null = icmp eq ptr %prog, null
  br i1 %pr_null, label %done, label %free_all
free_all:
  %pp0 = getelementptr %WinReProg, ptr %prog, i32 0, i32 0
  %insts = load ptr, ptr %pp0
  %has_i = icmp ne ptr %insts, null
  br i1 %has_i, label %free_i, label %free_p
free_i:
  call void @free(ptr %insts)
  br label %free_p
free_p:
  call void @free(ptr %prog)
  store ptr null, ptr %preg
  br label %done
done:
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

%WinProcSlot = type { i32, ptr }
@up_win_proc_slots = internal global [64 x %WinProcSlot] zeroinitializer, align 8
@up_win_proc_spin  = internal global i32 0, align 4

define internal void @up_win_proc_lock() {
entry:
  br label %spin
spin:
  %r = cmpxchg ptr @up_win_proc_spin, i32 0, i32 1 acquire monotonic
  %ok = extractvalue { i32, i1 } %r, 1
  br i1 %ok, label %done, label %yield
yield:
  %yr = call i32 @SwitchToThread()
  br label %spin
done:
  ret void
}

define internal void @up_win_proc_unlock() {
entry:
  store atomic i32 0, ptr @up_win_proc_spin release, align 4
  ret void
}

define internal void @up_win_proc_reg(i32 %pid, ptr %hproc) {
entry:
  call void @up_win_proc_lock()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %end = icmp uge i64 %i, 64
  br i1 %end, label %done, label %chk
chk:
  %sp = getelementptr [64 x %WinProcSlot], ptr @up_win_proc_slots, i64 0, i64 %i
  %pp = getelementptr %WinProcSlot, ptr %sp, i32 0, i32 0
  %cur = load i32, ptr %pp
  %free = icmp eq i32 %cur, 0
  br i1 %free, label %put, label %next
put:
  %hp = getelementptr %WinProcSlot, ptr %sp, i32 0, i32 1
  store i32 %pid, ptr %pp
  store ptr %hproc, ptr %hp
  br label %done
next:
  %ni = add i64 %i, 1
  br label %loop
done:
  call void @up_win_proc_unlock()
  ret void
}

define internal ptr @up_win_proc_find(i32 %pid_in, i1 %clear_slot) {
entry:
  call void @up_win_proc_lock()
  %is_neg = icmp slt i32 %pid_in, 0
  %neg_p = sub i32 0, %pid_in
  %pid = select i1 %is_neg, i32 %neg_p, i32 %pid_in
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %end = icmp uge i64 %i, 64
  br i1 %end, label %not_found, label %chk
chk:
  %sp = getelementptr [64 x %WinProcSlot], ptr @up_win_proc_slots, i64 0, i64 %i
  %pp = getelementptr %WinProcSlot, ptr %sp, i32 0, i32 0
  %cur = load i32, ptr %pp
  %hit = icmp eq i32 %cur, %pid
  br i1 %hit, label %found, label %next
found:
  %hp = getelementptr %WinProcSlot, ptr %sp, i32 0, i32 1
  %h = load ptr, ptr %hp
  br i1 %clear_slot, label %do_clr, label %ret_h
do_clr:
  store i32 0, ptr %pp
  store ptr null, ptr %hp
  br label %ret_h
ret_h:
  call void @up_win_proc_unlock()
  ret ptr %h
next:
  %ni = add i64 %i, 1
  br label %loop
not_found:
  call void @up_win_proc_unlock()
  ret ptr null
}

define internal ptr @up_win_build_cmdline(ptr %argv_arr) {
entry:
  %cap_p = alloca i64, align 8
  %len_p = alloca i64, align 8
  %buf_p = alloca ptr, align 8
  store i64 256, ptr %cap_p
  store i64 0, ptr %len_p
  %b0 = call ptr @malloc(i64 256)
  store ptr %b0, ptr %buf_p
  br label %arg_loop
arg_loop:
  %ai = phi i64 [ 0, %entry ], [ %nai, %arg_next ]
  %ap = getelementptr ptr, ptr %argv_arr, i64 %ai
  %arg = load ptr, ptr %ap
  %isnull = icmp eq ptr %arg, null
  br i1 %isnull, label %fin, label %arg_body
arg_body:
  %has_prev = icmp ugt i64 %ai, 0
  br i1 %has_prev, label %emit_sp, label %chk_empty
emit_sp:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 32)
  br label %chk_empty
chk_empty:
  %c0 = load i8, ptr %arg
  %is_emp = icmp eq i8 %c0, 0
  br i1 %is_emp, label %emit_q1, label %scan_loop
scan_loop:
  %si = phi i64 [ 0, %chk_empty ], [ %nsi, %scan_next ]
  %sp = getelementptr i8, ptr %arg, i64 %si
  %sc = load i8, ptr %sp
  %send = icmp eq i8 %sc, 0
  br i1 %send, label %raw_loop, label %scan_chk
scan_chk:
  %sq_sp = icmp eq i8 %sc, 32
  %sq_tb = icmp eq i8 %sc, 9
  %sq_nl = icmp eq i8 %sc, 10
  %sq_vt = icmp eq i8 %sc, 11
  %sq_qt = icmp eq i8 %sc, 34
  %sq_a = or i1 %sq_sp, %sq_tb
  %sq_b = or i1 %sq_nl, %sq_vt
  %sq_ab = or i1 %sq_a, %sq_b
  %sq_all = or i1 %sq_ab, %sq_qt
  br i1 %sq_all, label %emit_q1, label %scan_next
scan_next:
  %nsi = add i64 %si, 1
  br label %scan_loop
raw_loop:
  %ri = phi i64 [ 0, %scan_loop ], [ %nri, %raw_step ]
  %rp = getelementptr i8, ptr %arg, i64 %ri
  %rc = load i8, ptr %rp
  %rend = icmp eq i8 %rc, 0
  br i1 %rend, label %arg_next, label %raw_step
raw_step:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 %rc)
  %nri = add i64 %ri, 1
  br label %raw_loop
emit_q1:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 34)
  br label %ch_loop
ch_loop:
  %ci = phi i64 [ 0, %emit_q1 ], [ %nci, %ch_next ]
  %bs = phi i64 [ 0, %emit_q1 ], [ %nbs, %ch_next ]
  %cp = getelementptr i8, ptr %arg, i64 %ci
  %ch = load i8, ptr %cp
  %cend = icmp eq i8 %ch, 0
  br i1 %cend, label %trail_bs_loop, label %ch_chk
ch_chk:
  %is_bs = icmp eq i8 %ch, 92
  br i1 %is_bs, label %got_bs, label %chk_q
got_bs:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 92)
  %bs_inc = add i64 %bs, 1
  br label %ch_next
chk_q:
  %is_q = icmp eq i8 %ch, 34
  br i1 %is_q, label %esc_bs_loop, label %emit_ch
esc_bs_loop:
  %ebi = phi i64 [ 0, %chk_q ], [ %ebi_n, %esc_bs_body ]
  %eb_done = icmp uge i64 %ebi, %bs
  br i1 %eb_done, label %esc_q, label %esc_bs_body
esc_bs_body:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 92)
  %ebi_n = add i64 %ebi, 1
  br label %esc_bs_loop
esc_q:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 92)
  br label %emit_ch
emit_ch:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 %ch)
  br label %ch_next
ch_next:
  %nbs = phi i64 [ %bs_inc, %got_bs ], [ 0, %emit_ch ]
  %nci = add i64 %ci, 1
  br label %ch_loop
trail_bs_loop:
  %tbi = phi i64 [ 0, %ch_loop ], [ %tbi_n, %trail_bs_body ]
  %tb_done = icmp uge i64 %tbi, %bs
  br i1 %tb_done, label %emit_q2, label %trail_bs_body
trail_bs_body:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 92)
  %tbi_n = add i64 %tbi, 1
  br label %trail_bs_loop
emit_q2:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 34)
  br label %arg_next
arg_next:
  %nai = add i64 %ai, 1
  br label %arg_loop
fin:
  call void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 0)
  %res = load ptr, ptr %buf_p
  ret ptr %res
}

define internal void @up_win_cmd_push(ptr %buf_p, ptr %len_p, ptr %cap_p, i8 %ch) {
entry:
  %l = load i64, ptr %len_p
  %c = load i64, ptr %cap_p
  %need = icmp uge i64 %l, %c
  br i1 %need, label %grow, label %put
grow:
  %nc = shl i64 %c, 1
  %old = load ptr, ptr %buf_p
  %nb = call ptr @malloc(i64 %nc)
  br label %cp_loop
cp_loop:
  %k = phi i64 [ 0, %grow ], [ %nk, %cp_step ]
  %cdone = icmp uge i64 %k, %l
  br i1 %cdone, label %cp_end, label %cp_step
cp_step:
  %sp = getelementptr i8, ptr %old, i64 %k
  %dp = getelementptr i8, ptr %nb, i64 %k
  %bv = load i8, ptr %sp
  store i8 %bv, ptr %dp
  %nk = add i64 %k, 1
  br label %cp_loop
cp_end:
  call void @free(ptr %old)
  store ptr %nb, ptr %buf_p
  store i64 %nc, ptr %cap_p
  br label %put
put:
  %b = load ptr, ptr %buf_p
  %p = getelementptr i8, ptr %b, i64 %l
  store i8 %ch, ptr %p
  %nl = add i64 %l, 1
  store i64 %nl, ptr %len_p
  ret void
}

@up_win_proc_spawn_spin = internal global i32 0, align 4

define internal void @up_win_proc_spawn_lock() {
entry:
  br label %spin
spin:
  %cx = cmpxchg ptr @up_win_proc_spawn_spin, i32 0, i32 1 acquire monotonic
  %ok = extractvalue { i32, i1 } %cx, 1
  br i1 %ok, label %done, label %yield
yield:
  call void @Sleep(i32 0)
  br label %spin
done:
  ret void
}

define internal void @up_win_proc_spawn_unlock() {
entry:
  store atomic i32 0, ptr @up_win_proc_spawn_spin release, align 4
  ret void
}

define i32 @up_win_proc_spawn_raw(ptr %argv_arr, ptr %cwd, ptr %fds_out) {
entry:
  call void @up_win_proc_spawn_lock()
  %sa = alloca [24 x i8], align 8
  store i64 0, ptr %sa
  %sa8 = getelementptr i8, ptr %sa, i64 8
  store i64 0, ptr %sa8
  %sa16 = getelementptr i8, ptr %sa, i64 16
  store i64 0, ptr %sa16
  store i32 24, ptr %sa
  store i32 1, ptr %sa16
  %in_r_p = alloca ptr, align 8
  %in_w_p = alloca ptr, align 8
  %out_r_p = alloca ptr, align 8
  %out_w_p = alloca ptr, align 8
  %err_r_p = alloca ptr, align 8
  %err_w_p = alloca ptr, align 8
  %c1 = call i32 @CreatePipe(ptr %in_r_p, ptr %in_w_p, ptr %sa, i32 0)
  %ok1 = icmp ne i32 %c1, 0
  br i1 %ok1, label %mk2, label %fail0
mk2:
  %c2 = call i32 @CreatePipe(ptr %out_r_p, ptr %out_w_p, ptr %sa, i32 0)
  %ok2 = icmp ne i32 %c2, 0
  br i1 %ok2, label %mk3, label %fail1
mk3:
  %c3 = call i32 @CreatePipe(ptr %err_r_p, ptr %err_w_p, ptr %sa, i32 0)
  %ok3 = icmp ne i32 %c3, 0
  br i1 %ok3, label %launch, label %fail2
launch:
  %in_r = load ptr, ptr %in_r_p
  %in_w = load ptr, ptr %in_w_p
  %out_r = load ptr, ptr %out_r_p
  %out_w = load ptr, ptr %out_w_p
  %err_r = load ptr, ptr %err_r_p
  %err_w = load ptr, ptr %err_w_p
  %s1 = call i32 @SetHandleInformation(ptr %in_w, i32 1, i32 0)
  %s2 = call i32 @SetHandleInformation(ptr %out_r, i32 1, i32 0)
  %s3 = call i32 @SetHandleInformation(ptr %err_r, i32 1, i32 0)
  %si = alloca [104 x i8], align 8
  br label %z_si
z_si:
  %zi = phi i64 [ 0, %launch ], [ %nzi, %z_si_step ]
  %zd = icmp uge i64 %zi, 13
  br i1 %zd, label %si_init, label %z_si_step
z_si_step:
  %zp = getelementptr i64, ptr %si, i64 %zi
  store i64 0, ptr %zp
  %nzi = add i64 %zi, 1
  br label %z_si
si_init:
  store i32 104, ptr %si
  %flp = getelementptr i8, ptr %si, i64 60
  store i32 256, ptr %flp
  %hi_p = getelementptr i8, ptr %si, i64 80
  %ho_p = getelementptr i8, ptr %si, i64 88
  %he_p = getelementptr i8, ptr %si, i64 96
  store ptr %in_r, ptr %hi_p
  store ptr %out_w, ptr %ho_p
  store ptr %err_w, ptr %he_p
  %pi = alloca [24 x i8], align 8
  store i64 0, ptr %pi
  %pi8 = getelementptr i8, ptr %pi, i64 8
  store i64 0, ptr %pi8
  %pi16 = getelementptr i8, ptr %pi, i64 16
  store i64 0, ptr %pi16
  %cmd = call ptr @up_win_build_cmdline(ptr %argv_arr)
  %has_cw = icmp ne ptr %cwd, null
  br i1 %has_cw, label %chk_cw0, label %do_cp
chk_cw0:
  %cw0 = load i8, ptr %cwd
  %cwnz = icmp ne i8 %cw0, 0
  %cw_arg = select i1 %cwnz, ptr %cwd, ptr null
  br label %do_cp
do_cp:
  %cwd_use = phi ptr [ null, %si_init ], [ %cw_arg, %chk_cw0 ]
  %cp_ok = call i32 @CreateProcessA(ptr null, ptr %cmd, ptr null, ptr null, i32 1, i32 0, ptr null, ptr %cwd_use, ptr %si, ptr %pi)
  call void @free(ptr %cmd)
  %cl1 = call i32 @CloseHandle(ptr %in_r)
  %cl2 = call i32 @CloseHandle(ptr %out_w)
  %cl3 = call i32 @CloseHandle(ptr %err_w)
  call void @up_win_proc_spawn_unlock()
  %ok_p = icmp ne i32 %cp_ok, 0
  br i1 %ok_p, label %cp_good, label %cp_fail
cp_fail:
  %cf1 = call i32 @CloseHandle(ptr %in_w)
  %cf2 = call i32 @CloseHandle(ptr %out_r)
  %cf3 = call i32 @CloseHandle(ptr %err_r)
  ret i32 -1
cp_good:
  %hproc = load ptr, ptr %pi
  %hthr = load ptr, ptr %pi8
  %pid = load i32, ptr %pi16
  %clt = call i32 @CloseHandle(ptr %hthr)
  call void @up_win_proc_reg(i32 %pid, ptr %hproc)
  %iw_i = ptrtoint ptr %in_w to i64
  %or_i = ptrtoint ptr %out_r to i64
  %er_i = ptrtoint ptr %err_r to i64
  %fd_in = call i32 @_open_osfhandle(i64 %iw_i, i32 32768)
  %fd_out = call i32 @_open_osfhandle(i64 %or_i, i32 32768)
  %fd_err = call i32 @_open_osfhandle(i64 %er_i, i32 32768)
  %f0p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 0
  %f1p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 1
  %f2p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 2
  store i32 %fd_in, ptr %f0p
  store i32 %fd_out, ptr %f1p
  store i32 %fd_err, ptr %f2p
  ret i32 %pid
fail2:
  %f2a = load ptr, ptr %out_r_p
  %f2b = load ptr, ptr %out_w_p
  %f2c1 = call i32 @CloseHandle(ptr %f2a)
  %f2c2 = call i32 @CloseHandle(ptr %f2b)
  br label %fail1
fail1:
  %f1a = load ptr, ptr %in_r_p
  %f1b = load ptr, ptr %in_w_p
  %f1c1 = call i32 @CloseHandle(ptr %f1a)
  %f1c2 = call i32 @CloseHandle(ptr %f1b)
  br label %fail0
fail0:
  call void @up_win_proc_spawn_unlock()
  ret i32 -1
}

define i32 @kill(i32 %pid, i32 %sig) {
entry:
  %is_zero = icmp eq i32 %sig, 0
  br i1 %is_zero, label %chk_alive, label %find_term
chk_alive:
  %self_pid = call i32 @GetCurrentProcessId()
  %is_self = icmp eq i32 %pid, %self_pid
  br i1 %is_self, label %ret_ok, label %chk_child
chk_child:
  %hc = call ptr @up_win_proc_find(i32 %pid, i1 false)
  %hc_null = icmp eq ptr %hc, null
  br i1 %hc_null, label %chk_ext_alive, label %chk_wait
chk_ext_alive:
  %he = call ptr @up_win_open_proc(i32 4096, i32 %pid)
  %he_null = icmp eq ptr %he, null
  br i1 %he_null, label %fail, label %ext_wait
ext_wait:
  %ecp = alloca i32, align 4
  store i32 0, ptr %ecp
  %ge = call i32 @GetExitCodeProcess(ptr %he, ptr %ecp)
  %cle = call i32 @CloseHandle(ptr %he)
  %ge_ok = icmp ne i32 %ge, 0
  %ec = load i32, ptr %ecp
  %still_ext = icmp eq i32 %ec, 259
  %alive_ext = and i1 %ge_ok, %still_ext
  %rc_ext = select i1 %alive_ext, i32 0, i32 -1
  ret i32 %rc_ext
chk_wait:
  %wr = call i32 @WaitForSingleObject(ptr %hc, i32 0)
  %still_alive = icmp eq i32 %wr, 258
  %rc0 = select i1 %still_alive, i32 0, i32 -1
  ret i32 %rc0
ret_ok:
  ret i32 0
find_term:
  %h = call ptr @up_win_proc_find(i32 %pid, i1 false)
  %isnull = icmp eq ptr %h, null
  br i1 %isnull, label %term_ext, label %do_k
term_ext:
  %ht = call ptr @up_win_open_proc(i32 1, i32 %pid)
  %ht_null = icmp eq ptr %ht, null
  br i1 %ht_null, label %fail, label %do_k_ext
do_k_ext:
  %ok_e = call i32 @TerminateProcess(ptr %ht, i32 137)
  %clt = call i32 @CloseHandle(ptr %ht)
  %good_e = icmp ne i32 %ok_e, 0
  %rc_e = select i1 %good_e, i32 0, i32 -1
  ret i32 %rc_e
do_k:
  %ok = call i32 @TerminateProcess(ptr %h, i32 137)
  %good = icmp ne i32 %ok, 0
  %rc = select i1 %good, i32 0, i32 -1
  ret i32 %rc
fail:
  ret i32 -1
}

define i32 @waitpid(i32 %pid, ptr %status, i32 %opts) {
entry:
  %h = call ptr @up_win_proc_find(i32 %pid, i1 false)
  %isnull = icmp eq ptr %h, null
  br i1 %isnull, label %fail, label %do_w
do_w:
  %nonblock = icmp ne i32 %opts, 0
  %ms = select i1 %nonblock, i32 0, i32 -1
  %wr = call i32 @WaitForSingleObject(ptr %h, i32 %ms)
  %done = icmp eq i32 %wr, 0
  br i1 %done, label %reaped, label %chk_to
chk_to:
  %is_to = icmp eq i32 %wr, 258
  %rc_w = select i1 %is_to, i32 0, i32 -1
  ret i32 %rc_w
reaped:
  %ec_p = alloca i32, align 4
  store i32 0, ptr %ec_p
  %ge = call i32 @GetExitCodeProcess(ptr %h, ptr %ec_p)
  %has_st = icmp ne ptr %status, null
  br i1 %has_st, label %st_wr, label %cleanup
st_wr:
  %ec = load i32, ptr %ec_p
  %ec8 = and i32 %ec, 255
  %st = shl i32 %ec8, 8
  store i32 %st, ptr %status
  br label %cleanup
cleanup:
  %h2 = call ptr @up_win_proc_find(i32 %pid, i1 true)
  %cl = call i32 @CloseHandle(ptr %h)
  ret i32 %pid
fail:
  ret i32 -1
}

declare i32 @_chmod(ptr, i32)
declare i32 @_execvp(ptr, ptr)
declare dllimport ptr @FindFirstFileA(ptr, ptr)
declare dllimport i32 @FindClose(ptr)

@.win_k32_name = private unnamed_addr constant [13 x i8] c"kernel32.dll\00", align 1
@.win_cf_name  = private unnamed_addr constant [12 x i8] c"CreateFileA\00", align 1
@.win_sft_name = private unnamed_addr constant [12 x i8] c"SetFileTime\00", align 1
@.win_gcm_name = private unnamed_addr constant [15 x i8] c"GetConsoleMode\00", align 1
@.win_op_name  = private unnamed_addr constant [12 x i8] c"OpenProcess\00", align 1
@.win_csym_name = private unnamed_addr constant [20 x i8] c"CreateSymbolicLinkA\00", align 1
@.win_gfp_name  = private unnamed_addr constant [26 x i8] c"GetFinalPathNameByHandleA\00", align 1
@.win_bcrypt_dll = private unnamed_addr constant [11 x i8] c"bcrypt.dll\00", align 1
@.win_bcrypt_fn  = private unnamed_addr constant [16 x i8] c"BCryptGenRandom\00", align 1
@.win_advapi_dll = private unnamed_addr constant [13 x i8] c"advapi32.dll\00", align 1
@.win_rtlrand_fn = private unnamed_addr constant [18 x i8] c"SystemFunction036\00", align 1

@up_win_bcrypt_fn_ptr = internal global ptr null, align 8
@up_win_rtlrand_fn_ptr = internal global ptr null, align 8
@up_win_rng_inited = internal global i32 0, align 4

define internal i1 @up_win_is_console(ptr %h) {
entry:
  %k32 = call ptr @GetModuleHandleA(ptr @.win_k32_name)
  %knull = icmp eq ptr %k32, null
  br i1 %knull, label %ret_f, label %res
res:
  %fn = call ptr @GetProcAddress(ptr %k32, ptr @.win_gcm_name)
  %fnull = icmp eq ptr %fn, null
  br i1 %fnull, label %ret_f, label %do_call
do_call:
  %mode = alloca i32, align 4
  store i32 0, ptr %mode
  %ok = call i32 %fn(ptr %h, ptr %mode)
  %good = icmp ne i32 %ok, 0
  ret i1 %good
ret_f:
  ret i1 false
}

define internal ptr @up_win_open_proc(i32 %access, i32 %pid) {
entry:
  %k32 = call ptr @GetModuleHandleA(ptr @.win_k32_name)
  %knull = icmp eq ptr %k32, null
  br i1 %knull, label %ret_n, label %res
res:
  %fn = call ptr @GetProcAddress(ptr %k32, ptr @.win_op_name)
  %fnull = icmp eq ptr %fn, null
  br i1 %fnull, label %ret_n, label %do_call
do_call:
  %h = call ptr %fn(i32 %access, i32 0, i32 %pid)
  ret ptr %h
ret_n:
  ret ptr null
}

define i1 @up_win_csprng(ptr %buf, i64 %len) {
entry:
  %z = icmp sle i64 %len, 0
  br i1 %z, label %ret_t, label %chk_init
chk_init:
  %st0 = load atomic i32, ptr @up_win_rng_inited acquire, align 4
  %is2 = icmp eq i32 %st0, 2
  br i1 %is2, label %do_fill, label %try_init
try_init:
  %cx = cmpxchg ptr @up_win_rng_inited, i32 0, i32 1 seq_cst seq_cst
  %won = extractvalue { i32, i1 } %cx, 1
  br i1 %won, label %init_do, label %init_spin
init_spin:
  %st1 = load atomic i32, ptr @up_win_rng_inited acquire, align 4
  %rdy = icmp eq i32 %st1, 2
  br i1 %rdy, label %do_fill, label %init_spin
init_do:
  %hb = call ptr @LoadLibraryA(ptr @.win_bcrypt_dll)
  %hb_ok = icmp ne ptr %hb, null
  br i1 %hb_ok, label %res_bc, label %try_adv
res_bc:
  %fbc = call ptr @GetProcAddress(ptr %hb, ptr @.win_bcrypt_fn)
  store ptr %fbc, ptr @up_win_bcrypt_fn_ptr
  %fbc_ok = icmp ne ptr %fbc, null
  br i1 %fbc_ok, label %init_done, label %try_adv
try_adv:
  %ha = call ptr @LoadLibraryA(ptr @.win_advapi_dll)
  %ha_ok = icmp ne ptr %ha, null
  br i1 %ha_ok, label %res_adv, label %init_done
res_adv:
  %fadv = call ptr @GetProcAddress(ptr %ha, ptr @.win_rtlrand_fn)
  store ptr %fadv, ptr @up_win_rtlrand_fn_ptr
  br label %init_done
init_done:
  store atomic i32 2, ptr @up_win_rng_inited release, align 4
  br label %do_fill
do_fill:
  %pbc = load ptr, ptr @up_win_bcrypt_fn_ptr
  %has_bc = icmp ne ptr %pbc, null
  br i1 %has_bc, label %bc_loop, label %chk_adv
bc_loop:
  %off_b = phi i64 [ 0, %do_fill ], [ %off_bn, %bc_step ]
  %done_b = icmp uge i64 %off_b, %len
  br i1 %done_b, label %ret_t, label %bc_step
bc_step:
  %rem_b = sub i64 %len, %off_b
  %gt_b = icmp ugt i64 %rem_b, 1073741824
  %take_b = select i1 %gt_b, i64 1073741824, i64 %rem_b
  %take_b32 = trunc i64 %take_b to i32
  %dst_b = getelementptr i8, ptr %buf, i64 %off_b
  %brc = call i32 %pbc(ptr null, ptr %dst_b, i32 %take_b32, i32 2)
  %b_ok = icmp sge i32 %brc, 0
  %off_bn = add i64 %off_b, %take_b
  br i1 %b_ok, label %bc_loop, label %ret_f
chk_adv:
  %padv = load ptr, ptr @up_win_rtlrand_fn_ptr
  %has_adv = icmp ne ptr %padv, null
  br i1 %has_adv, label %adv_loop, label %ret_f
adv_loop:
  %off_a = phi i64 [ 0, %chk_adv ], [ %off_an, %adv_step ]
  %done_a = icmp uge i64 %off_a, %len
  br i1 %done_a, label %ret_t, label %adv_step
adv_step:
  %rem_a = sub i64 %len, %off_a
  %gt_a = icmp ugt i64 %rem_a, 1073741824
  %take_a = select i1 %gt_a, i64 1073741824, i64 %rem_a
  %take_a32 = trunc i64 %take_a to i32
  %dst_a = getelementptr i8, ptr %buf, i64 %off_a
  %arc = call i8 %padv(ptr %dst_a, i32 %take_a32)
  %a_ok = icmp ne i8 %arc, 0
  %off_an = add i64 %off_a, %take_a
  br i1 %a_ok, label %adv_loop, label %ret_f
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_win_has_wildcard(ptr %path) {
entry:
  %pnull = icmp eq ptr %path, null
  br i1 %pnull, label %ret_t, label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %cp = getelementptr i8, ptr %path, i64 %i
  %ch = load i8, ptr %cp
  %end = icmp eq i8 %ch, 0
  br i1 %end, label %ret_f, label %chk
chk:
  %is_star = icmp eq i8 %ch, 42
  %is_q = icmp eq i8 %ch, 63
  %wild = or i1 %is_star, %is_q
  br i1 %wild, label %ret_t, label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define i64 @up_win_file_mode(ptr %path) {
entry:
  %wild = call i1 @up_win_has_wildcard(ptr %path)
  br i1 %wild, label %fail, label %do_find
do_find:
  %fd = alloca [320 x i8], align 8
  %h = call ptr @FindFirstFileA(ptr %path, ptr %fd)
  %inv = inttoptr i64 -1 to ptr
  %bad = icmp eq ptr %h, %inv
  br i1 %bad, label %fail, label %got
got:
  %attr = load i32, ptr %fd
  %cl = call i32 @FindClose(ptr %h)
  %is_dir_b = and i32 %attr, 16
  %is_dir = icmp ne i32 %is_dir_b, 0
  br i1 %is_dir, label %ret_dir, label %chk_ro
ret_dir:
  ret i64 493
chk_ro:
  %is_ro_b = and i32 %attr, 1
  %is_ro = icmp ne i32 %is_ro_b, 0
  %m = select i1 %is_ro, i64 292, i64 420
  ret i64 %m
fail:
  ret i64 -1
}

define i64 @up_win_file_mtime(ptr %path) {
entry:
  %wild = call i1 @up_win_has_wildcard(ptr %path)
  br i1 %wild, label %fail, label %do_find
do_find:
  %fd = alloca [320 x i8], align 8
  %h = call ptr @FindFirstFileA(ptr %path, ptr %fd)
  %inv = inttoptr i64 -1 to ptr
  %bad = icmp eq ptr %h, %inv
  br i1 %bad, label %fail, label %got
got:
  %lop = getelementptr i8, ptr %fd, i64 20
  %hip = getelementptr i8, ptr %fd, i64 24
  %lo32 = load i32, ptr %lop
  %hi32 = load i32, ptr %hip
  %cl = call i32 @FindClose(ptr %h)
  %lo64 = zext i32 %lo32 to i64
  %hi64 = zext i32 %hi32 to i64
  %hi_sh = shl i64 %hi64, 32
  %ft = or i64 %hi_sh, %lo64
  %secs = udiv i64 %ft, 10000000
  %unix = sub i64 %secs, 11644473600
  ret i64 %unix
fail:
  ret i64 -1
}

define i32 @up_win_utimes(ptr %path, ptr %tv) {
entry:
  %pnull = icmp eq ptr %path, null
  %tnull = icmp eq ptr %tv, null
  %bad_arg = or i1 %pnull, %tnull
  br i1 %bad_arg, label %fail, label %load_k32
load_k32:
  %k32 = call ptr @GetModuleHandleA(ptr @.win_k32_name)
  %kbad = icmp eq ptr %k32, null
  br i1 %kbad, label %fail, label %res
res:
  %p_cf = call ptr @GetProcAddress(ptr %k32, ptr @.win_cf_name)
  %p_sft = call ptr @GetProcAddress(ptr %k32, ptr @.win_sft_name)
  %c_null = icmp eq ptr %p_cf, null
  %s_null = icmp eq ptr %p_sft, null
  %any_null = or i1 %c_null, %s_null
  br i1 %any_null, label %fail, label %do_open
do_open:
  %sec = load i64, ptr %tv
  %lo_oob = icmp slt i64 %sec, -11644473600
  %hi_oob = icmp sgt i64 %sec, 910692730085
  %sec_oob = or i1 %lo_oob, %hi_oob
  br i1 %sec_oob, label %fail, label %do_time
do_time:
  %wsec = add i64 %sec, 11644473600
  %ft = mul i64 %wsec, 10000000
  %ft_p = alloca i64, align 8
  store i64 %ft, ptr %ft_p
  %h = call ptr %p_cf(ptr %path, i32 256, i32 3, ptr null, i32 3, i32 33554432, ptr null)
  %inv = inttoptr i64 -1 to ptr
  %bad = icmp eq ptr %h, %inv
  br i1 %bad, label %fail, label %ok
ok:
  %st = call i32 %p_sft(ptr %h, ptr null, ptr %ft_p, ptr %ft_p)
  %cl = call i32 @CloseHandle(ptr %h)
  %good = icmp ne i32 %st, 0
  %rc = select i1 %good, i32 0, i32 -1
  ret i32 %rc
fail:
  ret i32 -1
}

define i32 @chmod(ptr %path, i32 %mode) {
entry:
  %rc = call i32 @_chmod(ptr %path, i32 %mode)
  ret i32 %rc
}

define i32 @execvp(ptr %file, ptr %argv) {
entry:
  %rc = call i32 @_execvp(ptr %file, ptr %argv)
  ret i32 %rc
}

define i32 @symlink(ptr %target, ptr %linkp) {
entry:
  %t_null = icmp eq ptr %target, null
  %l_null = icmp eq ptr %linkp, null
  %bad = or i1 %t_null, %l_null
  br i1 %bad, label %fail, label %load_k
load_k:
  %k32 = call ptr @GetModuleHandleA(ptr @.win_k32_name)
  %knull = icmp eq ptr %k32, null
  br i1 %knull, label %fail, label %res
res:
  %fn = call ptr @GetProcAddress(ptr %k32, ptr @.win_csym_name)
  %fnull = icmp eq ptr %fn, null
  br i1 %fnull, label %fail, label %chk_dir
chk_dir:
  %attr = call i32 @GetFileAttributesA(ptr %target)
  %inv = icmp eq i32 %attr, -1
  %dir_b = and i32 %attr, 16
  %is_dir = icmp ne i32 %dir_b, 0
  %not_inv = icmp ne i1 %inv, true
  %dflag = and i1 %not_inv, %is_dir
  %fl0 = select i1 %dflag, i32 3, i32 2
  %ok0 = call i8 %fn(ptr %linkp, ptr %target, i32 %fl0)
  %good0 = icmp ne i8 %ok0, 0
  br i1 %good0, label %ret_ok, label %retry_priv
retry_priv:
  %fl1 = select i1 %dflag, i32 1, i32 0
  %ok1 = call i8 %fn(ptr %linkp, ptr %target, i32 %fl1)
  %good1 = icmp ne i8 %ok1, 0
  br i1 %good1, label %ret_ok, label %fail
ret_ok:
  ret i32 0
fail:
  ret i32 -1
}

define i64 @readlink(ptr %path, ptr %buf, i64 %sz) {
entry:
  %p_null = icmp eq ptr %path, null
  %b_null = icmp eq ptr %buf, null
  %s_le0 = icmp sle i64 %sz, 0
  %b0 = or i1 %p_null, %b_null
  %bad = or i1 %b0, %s_le0
  br i1 %bad, label %fail, label %chk_sym
chk_sym:
  %is_s = call i1 @up_win_file_is_symlink(ptr %path)
  br i1 %is_s, label %load_k, label %fail
load_k:
  %k32 = call ptr @GetModuleHandleA(ptr @.win_k32_name)
  %knull = icmp eq ptr %k32, null
  br i1 %knull, label %fail, label %res
res:
  %pcf = call ptr @GetProcAddress(ptr %k32, ptr @.win_cf_name)
  %pgfp = call ptr @GetProcAddress(ptr %k32, ptr @.win_gfp_name)
  %c_null = icmp eq ptr %pcf, null
  %g_null = icmp eq ptr %pgfp, null
  %any_n = or i1 %c_null, %g_null
  br i1 %any_n, label %fail, label %do_open
do_open:
  %h = call ptr %pcf(ptr %path, i32 0, i32 7, ptr null, i32 3, i32 33554432, ptr null)
  %inv = inttoptr i64 -1 to ptr
  %hbad = icmp eq ptr %h, %inv
  br i1 %hbad, label %fail, label %do_gfp
do_gfp:
  %tmp = alloca [1024 x i8], align 8
  %gl = call i32 %pgfp(ptr %h, ptr %tmp, i32 1024, i32 0)
  %cl = call i32 @CloseHandle(ptr %h)
  %ok_l = icmp ugt i32 %gl, 0
  %lt_cap = icmp ult i32 %gl, 1024
  %good = and i1 %ok_l, %lt_cap
  br i1 %good, label %strip_pfx, label %fail
strip_pfx:
  %gl64 = zext i32 %gl to i64
  %has4 = icmp uge i64 %gl64, 4
  br i1 %has4, label %chk_unc, label %copy_out
chk_unc:
  %p0 = load i8, ptr %tmp
  %p1p = getelementptr i8, ptr %tmp, i64 1
  %p1 = load i8, ptr %p1p
  %p2p = getelementptr i8, ptr %tmp, i64 2
  %p2 = load i8, ptr %p2p
  %p3p = getelementptr i8, ptr %tmp, i64 3
  %p3 = load i8, ptr %p3p
  %e0 = icmp eq i8 %p0, 92
  %e1 = icmp eq i8 %p1, 92
  %e2 = icmp eq i8 %p2, 63
  %e3 = icmp eq i8 %p3, 92
  %m01 = and i1 %e0, %e1
  %m23 = and i1 %e2, %e3
  %is_ext = and i1 %m01, %m23
  br label %copy_out
copy_out:
  %skip4 = phi i1 [ false, %strip_pfx ], [ %is_ext, %chk_unc ]
  %src_off = select i1 %skip4, i64 4, i64 0
  %out_len = sub i64 %gl64, %src_off
  %cap_lt = icmp ult i64 %sz, %out_len
  %take = select i1 %cap_lt, i64 %sz, i64 %out_len
  %src_p = getelementptr i8, ptr %tmp, i64 %src_off
  br label %cp_loop
cp_loop:
  %ci = phi i64 [ 0, %copy_out ], [ %ci_n, %cp_step ]
  %cd = icmp uge i64 %ci, %take
  br i1 %cd, label %ret_len, label %cp_step
cp_step:
  %sp = getelementptr i8, ptr %src_p, i64 %ci
  %dp = getelementptr i8, ptr %buf, i64 %ci
  %bv = load i8, ptr %sp
  store i8 %bv, ptr %dp
  %ci_n = add i64 %ci, 1
  br label %cp_loop
ret_len:
  ret i64 %take
fail:
  ret i64 -1
}

define i1 @up_win_file_is_symlink(ptr %path) {
entry:
  %attr = call i32 @GetFileAttributesA(ptr %path)
  %inv = icmp eq i32 %attr, -1
  br i1 %inv, label %ret_f, label %chk_rp
chk_rp:
  %rp = and i32 %attr, 1024
  %is_s = icmp ne i32 %rp, 0
  ret i1 %is_s
ret_f:
  ret i1 false
}

define i32 @umask(i32 %m) {
entry:
  ret i32 0
}

define i32 @unsetenv(ptr %key) {
entry:
  %emp = alloca [1 x i8], align 1
  store i8 0, ptr %emp
  %_ = call i32 @SetEnvironmentVariableA(ptr %key, ptr null)
  %rc = call i32 @_putenv_s(ptr %key, ptr %emp)
  ret i32 %rc
}

define i32 @setpgid(i32 %pid, i32 %pgid) {
entry:
  ret i32 0
}

define i32 @up_win_proc_spawn_inherit_raw(ptr %argv_arr, ptr %cwd) {
entry:
  %si = alloca [104 x i8], align 8
  br label %z_si
z_si:
  %zi = phi i64 [ 0, %entry ], [ %nzi, %z_step ]
  %zd = icmp uge i64 %zi, 13
  br i1 %zd, label %si_done, label %z_step
z_step:
  %zp = getelementptr i64, ptr %si, i64 %zi
  store i64 0, ptr %zp
  %nzi = add i64 %zi, 1
  br label %z_si
si_done:
  store i32 104, ptr %si
  %pi = alloca [24 x i8], align 8
  store i64 0, ptr %pi
  %pi8 = getelementptr i8, ptr %pi, i64 8
  store i64 0, ptr %pi8
  %pi16 = getelementptr i8, ptr %pi, i64 16
  store i64 0, ptr %pi16
  %cmd = call ptr @up_win_build_cmdline(ptr %argv_arr)
  %has_cw = icmp ne ptr %cwd, null
  br i1 %has_cw, label %chk_cw, label %do_cp
chk_cw:
  %cw0 = load i8, ptr %cwd
  %cwnz = icmp ne i8 %cw0, 0
  %cw_arg = select i1 %cwnz, ptr %cwd, ptr null
  br label %do_cp
do_cp:
  %cwd_use = phi ptr [ null, %si_done ], [ %cw_arg, %chk_cw ]
  %ok = call i32 @CreateProcessA(ptr null, ptr %cmd, ptr null, ptr null, i32 1, i32 0, ptr null, ptr %cwd_use, ptr %si, ptr %pi)
  call void @free(ptr %cmd)
  %good = icmp ne i32 %ok, 0
  br i1 %good, label %cp_ok, label %cp_fail
cp_ok:
  %hproc = load ptr, ptr %pi
  %hthr = load ptr, ptr %pi8
  %pid = load i32, ptr %pi16
  %clt = call i32 @CloseHandle(ptr %hthr)
  call void @up_win_proc_reg(i32 %pid, ptr %hproc)
  ret i32 %pid
cp_fail:
  ret i32 -1
}

define i64 @up_win_proc_spawn_detached_raw(ptr %argv_arr, ptr %cwd) {
entry:
  %si = alloca [104 x i8], align 8
  br label %z_si
z_si:
  %zi = phi i64 [ 0, %entry ], [ %nzi, %z_step ]
  %zd = icmp uge i64 %zi, 13
  br i1 %zd, label %si_done, label %z_step
z_step:
  %zp = getelementptr i64, ptr %si, i64 %zi
  store i64 0, ptr %zp
  %nzi = add i64 %zi, 1
  br label %z_si
si_done:
  store i32 104, ptr %si
  %pi = alloca [24 x i8], align 8
  store i64 0, ptr %pi
  %pi8 = getelementptr i8, ptr %pi, i64 8
  store i64 0, ptr %pi8
  %pi16 = getelementptr i8, ptr %pi, i64 16
  store i64 0, ptr %pi16
  %cmd = call ptr @up_win_build_cmdline(ptr %argv_arr)
  %has_cw = icmp ne ptr %cwd, null
  br i1 %has_cw, label %chk_cw, label %do_cp
chk_cw:
  %cw0 = load i8, ptr %cwd
  %cwnz = icmp ne i8 %cw0, 0
  %cw_arg = select i1 %cwnz, ptr %cwd, ptr null
  br label %do_cp
do_cp:
  %cwd_use = phi ptr [ null, %si_done ], [ %cw_arg, %chk_cw ]
  ; 520 = DETACHED_PROCESS (0x08) | CREATE_NEW_PROCESS_GROUP (0x200)
  %ok = call i32 @CreateProcessA(ptr null, ptr %cmd, ptr null, ptr null, i32 0, i32 520, ptr null, ptr %cwd_use, ptr %si, ptr %pi)
  call void @free(ptr %cmd)
  %good = icmp ne i32 %ok, 0
  br i1 %good, label %cp_ok, label %cp_fail
cp_ok:
  %hproc = load ptr, ptr %pi
  %hthr = load ptr, ptr %pi8
  %pid = load i32, ptr %pi16
  %clt = call i32 @CloseHandle(ptr %hthr)
  %clp = call i32 @CloseHandle(ptr %hproc)
  %pid64 = zext i32 %pid to i64
  ret i64 %pid64
cp_fail:
  ret i64 -1
}
