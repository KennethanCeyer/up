; Pure LLVM 18 IR iOS / Swift / Objective-C C-ABI Bridge for `up build --target *ios* --shared`
; Exports zero-leak C functions (`up_ios_init`, `up_ios_render`, `up_ios_dispatch`,
; `up_ios_mem_live`, `up_ios_free_str`) directly callable from SwiftUI, UIKit, and Objective-C.
; Every call wraps execution in `@up_scope_enter` / `@up_scope_exit` so temporary `up` allocations
; are reclaimed immediately (`up_ios_mem_live() == 0` after every frame).

@.up_ios_empty = private unnamed_addr constant [1 x i8] c"\00", align 1

declare ptr @strdup(ptr)

define internal ptr @up_ios_dup_cstr(ptr %s) {
entry:
  %is_null = icmp eq ptr %s, null
  %safe = select i1 %is_null, ptr @.up_ios_empty, ptr %s
  %dup = call ptr @strdup(ptr %safe)
  ret ptr %dup
}

define ptr @up_ios_init() {
entry:
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upIosInit()
  %out = call ptr @up_ios_dup_cstr(ptr %res)
  call void @up_scope_exit(i32 %sc)
  ret ptr %out
}

define ptr @up_ios_render() {
entry:
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upIosRender()
  %out = call ptr @up_ios_dup_cstr(ptr %res)
  call void @up_scope_exit(i32 %sc)
  ret ptr %out
}

define ptr @up_ios_dispatch(ptr %act, ptr %pay) {
entry:
  %a_null = icmp eq ptr %act, null
  %safe_a = select i1 %a_null, ptr @.up_ios_empty, ptr %act
  %p_null = icmp eq ptr %pay, null
  %safe_p = select i1 %p_null, ptr @.up_ios_empty, ptr %pay
  %sc = call i32 @up_scope_enter()
  %res = call ptr @u_upIosDispatch(ptr %safe_a, ptr %safe_p)
  %out = call ptr @up_ios_dup_cstr(ptr %res)
  call void @up_scope_exit(i32 %sc)
  ret ptr %out
}

define i64 @up_ios_mem_live() {
entry:
  %live = call i64 @up_mem_live()
  ret i64 %live
}

define void @up_ios_free_str(ptr %p) {
entry:
  %is_null = icmp eq ptr %p, null
  br i1 %is_null, label %done, label %do_free
do_free:
  call void @free(ptr %p)
  br label %done
done:
  ret void
}
