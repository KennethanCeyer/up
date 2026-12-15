; Pure LLVM 18 IR Android (Bionic libc) compatibility layer for `up build --target *android*`
; Zero C runtime files; bridges glibc-specific symbols to Android Bionic libc & liblog.

declare ptr @__errno()
declare i32 @__android_log_write(i32, ptr, ptr)

define ptr @__errno_location() {
entry:
  %p = call ptr @__errno()
  ret ptr %p
}

@.up_android_log_tag = private unnamed_addr constant [6 x i8] c"UpApp\00", align 1

define i32 @up_android_log_info(ptr %msg) {
entry:
  %rc = call i32 @__android_log_write(i32 4, ptr @.up_android_log_tag, ptr %msg)
  ret i32 %rc
}
