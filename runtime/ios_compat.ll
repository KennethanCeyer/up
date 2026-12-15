; Pure LLVM 18 IR iOS (Darwin / libSystem) compatibility layer for `up build --target *ios*`
; Zero C runtime files; bridges Linux glibc/syscall symbols cleanly to Darwin libSystem.

declare ptr @__error()
declare ptr @pthread_self()

define internal ptr @__errno_location() {
entry:
  %p = call ptr @__error()
  ret ptr %p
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
