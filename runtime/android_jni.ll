; Pure LLVM 18 IR Android JNI Bridge for `up build --target *android* --shared`
; Connects `dev.uplang.android.UpBridge` directly to pure `.up` app entry points
; (`upAndroidInit`, `upAndroidRender`, `upAndroidDispatch`) with deterministic
; scope enter/exit so every JNI call reclaims 100% of temporary allocations (0 leaks).

@.up_jni_empty = private unnamed_addr constant [1 x i8] c"\00", align 1

define internal ptr @up_jni_new_str(ptr %env, ptr %cstr) {
entry:
  %is_null = icmp eq ptr %cstr, null
  %safe = select i1 %is_null, ptr @.up_jni_empty, ptr %cstr
  %vtab = load ptr, ptr %env
  %slot = getelementptr ptr, ptr %vtab, i64 167
  %fn = load ptr, ptr %slot
  %jstr = call ptr %fn(ptr %env, ptr %safe)
  ret ptr %jstr
}

define internal ptr @up_jni_get_utf(ptr %env, ptr %jstr) {
entry:
  %is_null = icmp eq ptr %jstr, null
  br i1 %is_null, label %ret_empty, label %do_get
ret_empty:
  ret ptr @.up_jni_empty
do_get:
  %vtab = load ptr, ptr %env
  %slot = getelementptr ptr, ptr %vtab, i64 169
  %fn = load ptr, ptr %slot
  %cstr = call ptr %fn(ptr %env, ptr %jstr, ptr null)
  ret ptr %cstr
}

define internal void @up_jni_rel_utf(ptr %env, ptr %jstr, ptr %cstr) {
entry:
  %is_null = icmp eq ptr %jstr, null
  br i1 %is_null, label %done, label %do_rel
do_rel:
  %vtab = load ptr, ptr %env
  %slot = getelementptr ptr, ptr %vtab, i64 170
  %fn = load ptr, ptr %slot
  call void %fn(ptr %env, ptr %jstr, ptr %cstr)
  br label %done
done:
  ret void
}

define ptr @Java_dev_uplang_android_UpBridge_nativeInit(ptr %env, ptr %cls) {
entry:
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upAndroidInit()
  %jstr = call ptr @up_jni_new_str(ptr %env, ptr %res)
  call void @up_scope_exit(i32 %sc)
  ret ptr %jstr
}

define ptr @Java_dev_uplang_android_UpBridge_nativeRender(ptr %env, ptr %cls) {
entry:
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upAndroidRender()
  %jstr = call ptr @up_jni_new_str(ptr %env, ptr %res)
  call void @up_scope_exit(i32 %sc)
  ret ptr %jstr
}

define ptr @Java_dev_uplang_android_UpBridge_nativeDispatch(ptr %env, ptr %cls, ptr %jact, ptr %jpay) {
entry:
  %act = call ptr @up_jni_get_utf(ptr %env, ptr %jact)
  %pay = call ptr @up_jni_get_utf(ptr %env, ptr %jpay)
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upAndroidDispatch(ptr %act, ptr %pay)
  %jstr = call ptr @up_jni_new_str(ptr %env, ptr %res)
  call void @up_scope_exit(i32 %sc)
  call void @up_jni_rel_utf(ptr %env, ptr %jact, ptr %act)
  call void @up_jni_rel_utf(ptr %env, ptr %jpay, ptr %pay)
  ret ptr %jstr
}

define i64 @Java_dev_uplang_android_UpBridge_nativeMemLive(ptr %env, ptr %cls) {
entry:
  %live = call i64 @up_mem_live()
  ret i64 %live
}
