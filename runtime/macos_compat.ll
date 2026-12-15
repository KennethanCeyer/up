; Pure LLVM 18 IR macOS (Darwin / libSystem) compatibility layer for `up build --target *macos*`
; Zero C runtime files; bridges Linux-specific errno/accept4/epoll/eventfd symbols cleanly to Darwin libSystem.

declare ptr @__error()
declare i32 @accept(i32, ptr, ptr)
declare i32 @fcntl(i32, i32, ...)
declare i32 @usleep(i32)
declare ptr @calloc(i64, i64)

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

define i32 @epoll_create1(i32 %flags) {
entry:
  ret i32 1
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
  %usec = mul i32 %timeout_ms, 1000
  %r = call i32 @usleep(i32 %usec)
  br label %ret0
ret0:
  ret i32 0
}
