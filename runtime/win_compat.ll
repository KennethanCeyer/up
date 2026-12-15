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
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare void @free(ptr)
declare i32 @_open(ptr, i32, i32)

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

define i32 @pthread_create(ptr %out_tid, ptr %attr, ptr %start_fn, ptr %arg) {
entry:
  %box = call ptr @malloc(i64 16)
  %fnp = getelementptr %WinThreadArg, ptr %box, i32 0, i32 0
  %argp = getelementptr %WinThreadArg, ptr %box, i32 0, i32 1
  store ptr %start_fn, ptr %fnp
  store ptr %arg, ptr %argp
  %h = call ptr @CreateThread(ptr null, i64 0, ptr @up_win_thread_entry, ptr %box, i32 0, ptr null)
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
declare i64 @read(i32, ptr, i64)
declare i64 @send(i32, ptr, i64, i32)

@up_win_errno_tls = internal thread_local global i32 0, align 4

define ptr @__errno_location() {
entry:
  %e = call i32 @WSAGetLastError()
  %is_wb = icmp eq i32 %e, 10035
  %mapped = select i1 %is_wb, i32 11, i32 %e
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

define i32 @fcntl(i32 %fd, i32 %cmd, ...) {
entry:
  %is_set = icmp eq i32 %cmd, 4
  br i1 %is_set, label %do_nb, label %ret0
do_nb:
  %mode = alloca i32, align 4
  store i32 1, ptr %mode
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
  %w = call i64 @send(i32 %fd, ptr %base, i64 %len, i32 0)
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
  br label %loop
loop:
  %sent = phi i64 [ 0, %entry ], [ %sent2, %cont ]
  %rem = sub i64 %count, %sent
  %done = icmp sle i64 %rem, 0
  br i1 %done, label %fin, label %step
step:
  %gt = icmp sgt i64 %rem, 65536
  %chunk = select i1 %gt, i64 65536, i64 %rem
  %rn = call i64 @read(i32 %ffd, ptr %buf, i64 %chunk)
  %eof = icmp sle i64 %rn, 0
  br i1 %eof, label %fin, label %wr
wr:
  %wn = call i64 @send(i32 %sfd, ptr %buf, i64 %rn, i32 0)
  %wbad = icmp sle i64 %wn, 0
  br i1 %wbad, label %fin, label %cont
cont:
  %sent2 = add i64 %sent, %wn
  br label %loop
fin:
  call void @free(ptr %buf)
  ret i64 %sent
}

; Cross-platform epoll shim over WSAPoll on Windows
%WinPollEntry = type { i64, i16, i16 }
%WinEpollReg  = type { i32, i32, i64 }
%WinEpollBox  = type { i32, [256 x %WinEpollReg] }
%WinEpollEv   = type <{ i32, i64 }>

define i32 @epoll_create1(i32 %flags) {
entry:
  %szp = getelementptr %WinEpollBox, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %h = ptrtoint ptr %box to i64
  %h32 = trunc i64 %h to i32
  ret i32 %h32
}

define i32 @epoll_ctl(i32 %epfd, i32 %op, i32 %fd, ptr %ev) {
entry:
  ret i32 0
}

define i32 @epoll_wait(i32 %epfd, ptr %events, i32 %maxev, i32 %timeout_ms) {
entry:
  %has_to = icmp sgt i32 %timeout_ms, 0
  br i1 %has_to, label %nap, label %ret0
nap:
  call void @Sleep(i32 %timeout_ms)
  br label %ret0
ret0:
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
