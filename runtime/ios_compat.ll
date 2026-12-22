; Pure LLVM 18 IR iOS (Darwin / libSystem) compatibility layer for `up build --target *ios*`
; Zero C runtime files; bridges Linux glibc/syscall symbols cleanly to Darwin libSystem.

declare ptr @__error()
declare ptr @pthread_self()

@up_ios_errno_tls = internal thread_local global i32 0, align 4

define internal ptr @__errno_location() {
entry:
  %p = call ptr @__error()
  %e = load i32, ptr %p
  %is_again = icmp eq i32 %e, 35
  %is_inp = icmp eq i32 %e, 36
  %m1 = select i1 %is_again, i32 11, i32 %e
  %m2 = select i1 %is_inp, i32 115, i32 %m1
  store i32 %m2, ptr @up_ios_errno_tls
  ret ptr @up_ios_errno_tls
}

; App-Store-safe replacement for Linux SYS_gettid (186) without calling deprecated syscall(2).
define internal i64 @syscall(i64 %nr, ...) {
entry:
  %is_tid = icmp eq i64 %nr, 186
  br i1 %is_tid, label %do_tid, label %ret_enosys
do_tid:
  %self = call ptr @pthread_self()
  %tid = ptrtoint ptr %self to i64
  ret i64 %tid
ret_enosys:
  ret i64 -1
}
