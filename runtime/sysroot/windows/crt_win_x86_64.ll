; Pure LLVM 18 IR Windows x86_64 CRT startup & standalone POSIX/UCRT shim for embedded LLD COFF linking.
; Zero MinGW or Visual Studio runtime dependencies: links directly against kernel32.dll, ws2_32.dll, and ucrtbase.dll.

target triple = "x86_64-w64-windows-gnu"

declare i32 @_configure_narrow_argv(i32)
declare ptr @__p___argc()
declare ptr @__p___argv()
declare ptr @__acrt_iob_func(i32)
declare i32 @__stdio_common_vfprintf(i64, ptr, ptr, ptr, ptr)
declare i32 @__stdio_common_vsprintf(i64, ptr, i64, ptr, ptr, ptr)
declare void @llvm.va_start(ptr)
declare void @llvm.va_end(ptr)

declare i32 @main(i32, ptr)
declare void @ExitProcess(i32)
declare i32 @WSAStartup(i16, ptr)
declare i32 @fflush(ptr)
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare void @free(ptr)
declare ptr @memcpy(ptr, ptr, i64)
declare i64 @strlen(ptr)

declare i32 @_access(ptr, i32)
declare i32 @_chdir(ptr)
declare ptr @_getcwd(ptr, i32)
declare i32 @_mkdir(ptr)
declare i32 @_rmdir(ptr)
declare i32 @_unlink(ptr)
declare i32 @_isatty(i32)
declare i64 @_lseeki64(i32, i64, i32)
declare i32 @_close(i32)
declare i32 @_read(i32, ptr, i32)
declare i32 @_write(i32, ptr, i32)
declare ptr @_popen(ptr, ptr)
declare i32 @_pclose(ptr)
declare i32 @_getpid()
declare i32 @_chsize_s(i32, i64)
declare i32 @_pipe(ptr, i32, i32)
declare i32 @_dup2(i32, i32)
declare ptr @_strdup(ptr)
declare i64 @_time64(ptr)
declare i32 @_gmtime64_s(ptr, ptr)
declare i32 @_localtime64_s(ptr, ptr)
declare i64 @_mkgmtime64(ptr)
declare i32 @GetFileAttributesA(ptr)
declare ptr @FindFirstFileA(ptr, ptr)
declare i32 @FindNextFileA(ptr, ptr)
declare i32 @FindClose(ptr)
declare void @AcquireSRWLockShared(ptr)
declare void @ReleaseSRWLockShared(ptr)
declare void @AcquireSRWLockExclusive(ptr)
declare void @ReleaseSRWLockExclusive(ptr)

; === Windows x64 floating-point ABI marker ===
@_fltused   = global i32 1, align 4

; === Windows PE64 TLS Directory (enables thread_local across threads natively) ===
@_tls_index = global i32 0, align 4
@_tls_start = global i8 0, section ".tls", align 1
@_tls_end   = global i8 0, section ".tls$ZZZ", align 1
@__xl_a     = constant ptr null, section ".CRT$XLA", align 8
@__xl_z     = constant ptr null, section ".CRT$XLZ", align 8
@_tls_used  = constant { ptr, ptr, ptr, ptr, i32, i32 } { ptr @_tls_start, ptr @_tls_end, ptr @_tls_index, ptr @__xl_a, i32 0, i32 0 }, section ".rdata$T", align 8
@llvm.used  = appending global [4 x ptr] [ ptr @_tls_used, ptr @_tls_start, ptr @_tls_end, ptr @_fltused ], section "llvm.metadata"

; === MinGW main() hook ===
define void @__main() {
entry:
  ret void
}

; === Windows x64 entry point (Universal CRT: ucrtbase.dll) ===
define void @mainCRTStartup() {
entry:
  %wsa = alloca [512 x i8], align 8
  %wrc = call i32 @WSAStartup(i16 514, ptr %wsa)
  %r0 = call i32 @_configure_narrow_argv(i32 1)
  %acp = call ptr @__p___argc()
  %avp = call ptr @__p___argv()
  %ac = load i32, ptr %acp
  %av = load ptr, ptr %avp
  %rc = call i32 @main(i32 %ac, ptr %av)
  %fl = call i32 @fflush(ptr null)
  call void @ExitProcess(i32 %rc)
  unreachable
}

; === Windows x64 stack probe for frames >= 4 KiB ===
define void @___chkstk_ms() naked nounwind {
entry:
  call void asm sideeffect "pushq %rcx\0Apushq %rax\0Acmpq $$0x1000, %rax\0Aleaq 24(%rsp), %rcx\0Ajb 2f\0A1:\0Asubq $$0x1000, %rcx\0Aorq $$0, (%rcx)\0Asubq $$0x1000, %rax\0Acmpq $$0x1000, %rax\0Aja 1b\0A2:\0Asubq %rax, %rcx\0Aorq $$0, (%rcx)\0Apopq %rax\0Apopq %rcx\0Aret", ""()
  unreachable
}

define void @__chkstk() naked nounwind {
entry:
  call void asm sideeffect "jmp ___chkstk_ms", ""()
  unreachable
}

; === UCRT stdio wrappers (printf / fprintf / snprintf) ===
define i32 @printf(ptr %fmt, ...) {
entry:
  %ap = alloca ptr, align 8
  call void @llvm.va_start(ptr %ap)
  %va = load ptr, ptr %ap
  %out = call ptr @__acrt_iob_func(i32 1)
  %r = call i32 @__stdio_common_vfprintf(i64 0, ptr %out, ptr %fmt, ptr null, ptr %va)
  call void @llvm.va_end(ptr %ap)
  ret i32 %r
}

define i32 @fprintf(ptr %stream, ptr %fmt, ...) {
entry:
  %ap = alloca ptr, align 8
  call void @llvm.va_start(ptr %ap)
  %va = load ptr, ptr %ap
  %r = call i32 @__stdio_common_vfprintf(i64 0, ptr %stream, ptr %fmt, ptr null, ptr %va)
  call void @llvm.va_end(ptr %ap)
  ret i32 %r
}

define i32 @snprintf(ptr %buf, i64 %sz, ptr %fmt, ...) {
entry:
  %ap = alloca ptr, align 8
  call void @llvm.va_start(ptr %ap)
  %va = load ptr, ptr %ap
  ; _CRT_INTERNAL_PRINTF_STANDARD_SNPRINTF_BEHAVIOR (2)
  %r = call i32 @__stdio_common_vsprintf(i64 2, ptr %buf, i64 %sz, ptr %fmt, ptr null, ptr %va)
  call void @llvm.va_end(ptr %ap)
  ret i32 %r
}

define i32 @sprintf(ptr %buf, ptr %fmt, ...) {
entry:
  %ap = alloca ptr, align 8
  call void @llvm.va_start(ptr %ap)
  %va = load ptr, ptr %ap
  %r = call i32 @__stdio_common_vsprintf(i64 0, ptr %buf, i64 -1, ptr %fmt, ptr null, ptr %va)
  call void @llvm.va_end(ptr %ap)
  ret i32 %r
}

; === POSIX CRT forwarding shims to ucrtbase.dll ===
define i32 @access(ptr %p, i32 %m) {
entry:
  %r = call i32 @_access(ptr %p, i32 %m)
  ret i32 %r
}

define i32 @chdir(ptr %p) {
entry:
  %r = call i32 @_chdir(ptr %p)
  ret i32 %r
}

define ptr @getcwd(ptr %buf, i64 %sz) {
entry:
  %sz32 = trunc i64 %sz to i32
  %r = call ptr @_getcwd(ptr %buf, i32 %sz32)
  ret ptr %r
}

define i32 @mkdir(ptr %p, i32 %mode) {
entry:
  %r = call i32 @_mkdir(ptr %p)
  ret i32 %r
}

define i32 @rmdir(ptr %p) {
entry:
  %r = call i32 @_rmdir(ptr %p)
  ret i32 %r
}

define i32 @unlink(ptr %p) {
entry:
  %r = call i32 @_unlink(ptr %p)
  ret i32 %r
}

define i32 @isatty(i32 %fd) {
entry:
  %r = call i32 @_isatty(i32 %fd)
  ret i32 %r
}

define i64 @lseek(i32 %fd, i64 %off, i32 %whence) {
entry:
  %r = call i64 @_lseeki64(i32 %fd, i64 %off, i32 %whence)
  ret i64 %r
}

define i32 @close(i32 %fd) {
entry:
  %neg = icmp slt i32 %fd, 0
  br i1 %neg, label %err, label %go
err:
  ret i32 -1
go:
  %r = call i32 @_close(i32 %fd)
  ret i32 %r
}

define i64 @read(i32 %fd, ptr %buf, i64 %n) {
entry:
  %neg = icmp slt i32 %fd, 0
  br i1 %neg, label %err, label %go
err:
  ret i64 -1
go:
  %n32 = trunc i64 %n to i32
  %r = call i32 @_read(i32 %fd, ptr %buf, i32 %n32)
  %r64 = sext i32 %r to i64
  ret i64 %r64
}

define i64 @write(i32 %fd, ptr %buf, i64 %n) {
entry:
  %neg = icmp slt i32 %fd, 0
  br i1 %neg, label %err, label %go
err:
  ret i64 -1
go:
  %n32 = trunc i64 %n to i32
  %r = call i32 @_write(i32 %fd, ptr %buf, i32 %n32)
  %r64 = sext i32 %r to i64
  ret i64 %r64
}

define ptr @popen(ptr %cmd, ptr %mode) {
entry:
  %r = call ptr @_popen(ptr %cmd, ptr %mode)
  ret ptr %r
}

define i32 @pclose(ptr %f) {
entry:
  %r = call i32 @_pclose(ptr %f)
  ret i32 %r
}

define i32 @getpid() {
entry:
  %r = call i32 @_getpid()
  ret i32 %r
}

define i32 @ftruncate(i32 %fd, i64 %len) {
entry:
  %r = call i32 @_chsize_s(i32 %fd, i64 %len)
  ret i32 %r
}

define i32 @pipe(ptr %fds) {
entry:
  %r = call i32 @_pipe(ptr %fds, i32 4096, i32 32768)
  ret i32 %r
}

define i32 @dup2(i32 %a, i32 %b) {
entry:
  %r = call i32 @_dup2(i32 %a, i32 %b)
  ret i32 %r
}

define ptr @strdup(ptr %s) {
entry:
  %r = call ptr @_strdup(ptr %s)
  ret ptr %r
}

define i32 @execl(ptr %p, ...) {
entry:
  ret i32 -1
}

define i32 @tcflush(i32 %fd, i32 %q) {
entry:
  ret i32 0
}

define i64 @time(ptr %tp) {
entry:
  %r = call i64 @_time64(ptr %tp)
  ret i64 %r
}

define ptr @gmtime_r(ptr %tp, ptr %out) {
entry:
  %r = call i32 @_gmtime64_s(ptr %out, ptr %tp)
  %ok = icmp eq i32 %r, 0
  %res = select i1 %ok, ptr %out, ptr null
  ret ptr %res
}

define ptr @localtime_r(ptr %tp, ptr %out) {
entry:
  %r = call i32 @_localtime64_s(ptr %out, ptr %tp)
  %ok = icmp eq i32 %r, 0
  %res = select i1 %ok, ptr %out, ptr null
  ret ptr %res
}

define i64 @timegm(ptr %tm) {
entry:
  %r = call i64 @_mkgmtime64(ptr %tm)
  ret i64 %r
}

; === pthread_rwlock backed by Windows SRWLOCK ===
define i32 @pthread_rwlock_init(ptr %rw, ptr %attr) {
entry:
  store i64 0, ptr %rw
  ret i32 0
}

define i32 @pthread_rwlock_destroy(ptr %rw) {
entry:
  ret i32 0
}

define i32 @pthread_rwlock_rdlock(ptr %rw) {
entry:
  call void @AcquireSRWLockShared(ptr %rw)
  ret i32 0
}

define i32 @pthread_rwlock_wrlock(ptr %rw) {
entry:
  call void @AcquireSRWLockExclusive(ptr %rw)
  %flagp = getelementptr i8, ptr %rw, i64 8
  store i8 1, ptr %flagp
  ret i32 0
}

define i32 @pthread_rwlock_unlock(ptr %rw) {
entry:
  %flagp = getelementptr i8, ptr %rw, i64 8
  %isw = load i8, ptr %flagp
  %w = icmp ne i8 %isw, 0
  br i1 %w, label %ul_w, label %ul_r
ul_w:
  store i8 0, ptr %flagp
  call void @ReleaseSRWLockExclusive(ptr %rw)
  ret i32 0
ul_r:
  call void @ReleaseSRWLockShared(ptr %rw)
  ret i32 0
}

; === opendir / readdir / closedir backed by Win32 FindFirstFileA / FindNextFileA ===
; Layout: %UpWinDir = { ptr find_handle, i32 has_first, i32 pad, [272 x i8] dirent_buf (name at +8 matching Windows dirent offset!), [320 x i8] find_data }
%UpWinDir = type { ptr, i32, i32, [272 x i8], [320 x i8] }

define ptr @opendir(ptr %path) {
entry:
  %nullp = icmp eq ptr %path, null
  br i1 %nullp, label %ret_null, label %chk_dir
chk_dir:
  %attr = call i32 @GetFileAttributesA(ptr %path)
  %bad_attr = icmp eq i32 %attr, -1
  br i1 %bad_attr, label %ret_null, label %chk_dir_bit
chk_dir_bit:
  %is_dir = and i32 %attr, 16
  %not_dir = icmp eq i32 %is_dir, 0
  br i1 %not_dir, label %ret_null, label %build_pat
build_pat:
  %len = call i64 @strlen(ptr %path)
  %pat = alloca [1024 x i8], align 1
  %too = icmp sgt i64 %len, 1018
  %clen = select i1 %too, i64 1018, i64 %len
  %mc = call ptr @memcpy(ptr %pat, ptr %path, i64 %clen)
  %p_sl = getelementptr i8, ptr %pat, i64 %clen
  store i8 92, ptr %p_sl
  %off1 = add i64 %clen, 1
  %p_st = getelementptr i8, ptr %pat, i64 %off1
  store i8 42, ptr %p_st
  %off2 = add i64 %clen, 2
  %p_nl = getelementptr i8, ptr %pat, i64 %off2
  store i8 0, ptr %p_nl
  %d = call ptr @calloc(i64 1, i64 608)
  %fdp = getelementptr %UpWinDir, ptr %d, i32 0, i32 4, i64 0
  %h = call ptr @FindFirstFileA(ptr %pat, ptr %fdp)
  %inv = inttoptr i64 -1 to ptr
  %fail = icmp eq ptr %h, %inv
  br i1 %fail, label %free_fail, label %ok
free_fail:
  call void @free(ptr %d)
  br label %ret_null
ok:
  %hp = getelementptr %UpWinDir, ptr %d, i32 0, i32 0
  %fp = getelementptr %UpWinDir, ptr %d, i32 0, i32 1
  store ptr %h, ptr %hp
  store i32 1, ptr %fp
  ret ptr %d
ret_null:
  ret ptr null
}

define ptr @readdir(ptr %d) {
entry:
  %nullp = icmp eq ptr %d, null
  br i1 %nullp, label %ret_null, label %chk_first
chk_first:
  %fp = getelementptr %UpWinDir, ptr %d, i32 0, i32 1
  %has = load i32, ptr %fp
  %is1 = icmp ne i32 %has, 0
  br i1 %is1, label %use_first, label %do_next
use_first:
  store i32 0, ptr %fp
  br label %copy_name
do_next:
  %hp = getelementptr %UpWinDir, ptr %d, i32 0, i32 0
  %h = load ptr, ptr %hp
  %fdp = getelementptr %UpWinDir, ptr %d, i32 0, i32 4, i64 0
  %ok = call i32 @FindNextFileA(ptr %h, ptr %fdp)
  %more = icmp ne i32 %ok, 0
  br i1 %more, label %copy_name, label %ret_null
copy_name:
  ; WIN32_FIND_DATAA.cFileName is at byte offset 44; copy into dirent_buf + 8 (matching compPatchTargetPlatform Windows dirent offset 8)
  %src = getelementptr %UpWinDir, ptr %d, i32 0, i32 4, i64 44
  %ent = getelementptr %UpWinDir, ptr %d, i32 0, i32 3, i64 0
  %dst = getelementptr i8, ptr %ent, i64 8
  %mc = call ptr @memcpy(ptr %dst, ptr %src, i64 260)
  ret ptr %ent
ret_null:
  ret ptr null
}

define i32 @closedir(ptr %d) {
entry:
  %nullp = icmp eq ptr %d, null
  br i1 %nullp, label %done, label %do_close
do_close:
  %hp = getelementptr %UpWinDir, ptr %d, i32 0, i32 0
  %h = load ptr, ptr %hp
  %c = call i32 @FindClose(ptr %h)
  call void @free(ptr %d)
  br label %done
done:
  ret i32 0
}
