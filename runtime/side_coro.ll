; === Stackful User-Space Side Routine Engine ===
; UpSide: { caller_ctx[32], side_ctx[32], stack_base, yield_bits, done, started, arg_box, saved_try_cnt, saved_try_buf, resume_try_base, yield_boxed }
%UpSide = type { [32 x i64], [32 x i64], ptr, i64, i8, i8, ptr, i32, ptr, i32, i8 }

@up_g_active_side = internal thread_local global ptr null, align 8
@up_g_side_stk_pool = internal thread_local global [16 x ptr] zeroinitializer, align 8
@up_g_side_stk_cnt  = internal thread_local global i32 0, align 4
@.side_type_name  = private unnamed_addr constant [5 x i8] c"side\00", align 1
@.side_err_done   = private unnamed_addr constant [37 x i8] c"cannot resume completed side routine\00", align 1
@.side_err_reent  = private unnamed_addr constant [42 x i8] c"cannot re-entrantly resume active side\00\00\00\00", align 1

define internal ptr @up_side_stk_acquire() inlinehint {
entry:
  %cnt = load i32, ptr @up_g_side_stk_cnt
  %has = icmp sgt i32 %cnt, 0
  br i1 %has, label %pop, label %alloc
pop:
  %n1 = sub i32 %cnt, 1
  store i32 %n1, ptr @up_g_side_stk_cnt
  %idx = sext i32 %n1 to i64
  %slot = getelementptr [16 x ptr], ptr @up_g_side_stk_pool, i64 0, i64 %idx
  %p = load ptr, ptr %slot
  store ptr null, ptr %slot
  ret ptr %p
alloc:
  %fresh = call ptr @malloc(i64 65536)
  ret ptr %fresh
}

define internal void @up_side_stk_drain() {
entry:
  %cnt = load i32, ptr @up_g_side_stk_cnt
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %body ]
  %done = icmp sge i32 %i, %cnt
  br i1 %done, label %fin, label %body
body:
  %i64 = sext i32 %i to i64
  %slot = getelementptr [16 x ptr], ptr @up_g_side_stk_pool, i64 0, i64 %i64
  %p = load ptr, ptr %slot
  call void @free(ptr %p)
  store ptr null, ptr %slot
  %in = add i32 %i, 1
  br label %loop
fin:
  store i32 0, ptr @up_g_side_stk_cnt
  ret void
}

define internal void @up_side_stk_release(ptr %stk) inlinehint {
entry:
  %is_null = icmp eq ptr %stk, null
  br i1 %is_null, label %done, label %chk
chk:
  %cnt = load i32, ptr @up_g_side_stk_cnt
  %room = icmp slt i32 %cnt, 16
  br i1 %room, label %push, label %do_free
push:
  store atomic ptr @up_side_stk_drain, ptr @up_g_side_cleanup_fn release, align 8
  %idx = sext i32 %cnt to i64
  %slot = getelementptr [16 x ptr], ptr @up_g_side_stk_pool, i64 0, i64 %idx
  store ptr %stk, ptr %slot
  %n1 = add i32 %cnt, 1
  store i32 %n1, ptr @up_g_side_stk_cnt
  ret void
do_free:
  call void @free(ptr %stk)
  ret void
done:
  ret void
}

define internal void @up_side_swap(ptr %from, ptr %to) noinline naked {
  call void asm sideeffect "
    movq %rbx, 0(%rdi)
    movq %rbp, 8(%rdi)
    movq %r12, 16(%rdi)
    movq %r13, 24(%rdi)
    movq %r14, 32(%rdi)
    movq %r15, 40(%rdi)
    movq (%rsp), %rax
    movq %rax, 56(%rdi)
    leaq 8(%rsp), %rax
    movq %rax, 48(%rdi)

    movq 0(%rsi), %rbx
    movq 8(%rsi), %rbp
    movq 16(%rsi), %r12
    movq 24(%rsi), %r13
    movq 32(%rsi), %r14
    movq 40(%rsi), %r15
    movq 48(%rsi), %rsp
    jmpq *56(%rsi)
  ", ""()
  unreachable
}

define internal void @up_side_deinit(i64 %h) {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 0, i32 0)
  %sp = getelementptr %UpSide, ptr %c, i32 0, i32 2
  %yp = getelementptr %UpSide, ptr %c, i32 0, i32 3
  %ap = getelementptr %UpSide, ptr %c, i32 0, i32 6
  %tbp = getelementptr %UpSide, ptr %c, i32 0, i32 8
  %ybp = getelementptr %UpSide, ptr %c, i32 0, i32 10
  %ybx = load i8, ptr %ybp
  %has_ybx = icmp ne i8 %ybx, 0
  br i1 %has_ybx, label %chk_yb, label %free_rest
chk_yb:
  %yb = load i64, ptr %yp
  %has_yb = icmp ne i64 %yb, 0
  br i1 %has_yb, label %free_yb, label %clr_yb
free_yb:
  %yptr = inttoptr i64 %yb to ptr
  call void @free(ptr %yptr)
  br label %clr_yb
clr_yb:
  store i64 0, ptr %yp
  store i8 0, ptr %ybp
  br label %free_rest
free_rest:
  %stk = load ptr, ptr %sp
  %ab = load ptr, ptr %ap
  %tb = load ptr, ptr %tbp
  call void @up_side_stk_release(ptr %stk)
  call void @free(ptr %ab)
  call void @free(ptr %tb)
  store ptr null, ptr %sp
  store ptr null, ptr %ap
  store ptr null, ptr %tbp
  ret void
}

define internal i64 @up_side_new(ptr %entry_fn, ptr %arg_box, i32 %line, i32 %col) {
entry:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpSide, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483637, ptr @.side_type_name, i64 %sz, ptr @up_side_deinit, ptr null, i32 %line, i32 %col)
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %stk = call ptr @up_side_stk_acquire()
  %stk_null = icmp eq ptr %stk, null
  br i1 %stk_null, label %oom_stk, label %stk_ok
oom_stk:
  call void @free(ptr %arg_box)
  call void @up_oom()
  unreachable
stk_ok:
  %sp_field = getelementptr %UpSide, ptr %c, i32 0, i32 2
  %ab_field = getelementptr %UpSide, ptr %c, i32 0, i32 6
  store ptr %stk, ptr %sp_field
  store ptr %arg_box, ptr %ab_field

  %base_i = ptrtoint ptr %stk to i64
  %end_i = add i64 %base_i, 65536
  %aligned = and i64 %end_i, -16
  %rsp_init = sub i64 %aligned, 8
  %rip_init = ptrtoint ptr %entry_fn to i64

  %rsp_p = getelementptr %UpSide, ptr %c, i32 0, i32 1, i64 6
  %rip_p = getelementptr %UpSide, ptr %c, i32 0, i32 1, i64 7
  store i64 %rsp_init, ptr %rsp_p
  store i64 %rip_init, ptr %rip_p
  ret i64 %h
}

define internal ptr @up_side_arg_box() alwaysinline nounwind {
entry:
  %c = load ptr, ptr @up_g_active_side
  %ap = getelementptr %UpSide, ptr %c, i32 0, i32 6
  %ab = load ptr, ptr %ap
  ret ptr %ab
}

define internal void @up_side_yield(i64 %bits) noinline {
entry:
  %c = load ptr, ptr @up_g_active_side
  %yp = getelementptr %UpSide, ptr %c, i32 0, i32 3
  store i64 %bits, ptr %yp
  ; Save any coroutine-owned try frames above resume_try_base so caller try stack stays intact
  %bp = getelementptr %UpSide, ptr %c, i32 0, i32 9
  %base_d = load i32, ptr %bp
  %cur_d = load i32, ptr @up_g_try_depth
  %has_tf = icmp sgt i32 %cur_d, %base_d
  br i1 %has_tf, label %save_tf, label %no_tf
save_tf:
  %cnt = sub i32 %cur_d, %base_d
  %cnt64 = sext i32 %cnt to i64
  %bszp = getelementptr %UpTryFrame, ptr null, i64 %cnt64
  %bsz = ptrtoint ptr %bszp to i64
  %tbp = getelementptr %UpSide, ptr %c, i32 0, i32 8
  %old_tb = load ptr, ptr %tbp
  %new_tb = call ptr @realloc(ptr %old_tb, i64 %bsz)
  %tb_ok = icmp ne ptr %new_tb, null
  br i1 %tb_ok, label %copy_tf, label %no_tf
copy_tf:
  store ptr %new_tb, ptr %tbp
  %tcp = getelementptr %UpSide, ptr %c, i32 0, i32 7
  store i32 %cnt, ptr %tcp
  %base64 = sext i32 %base_d to i64
  %src_tf = getelementptr [256 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %base64
  %mc_tf = call ptr @memcpy(ptr %new_tb, ptr %src_tf, i64 %bsz)
  store i32 %base_d, ptr @up_g_try_depth
  br label %do_sw
no_tf:
  %tcp0 = getelementptr %UpSide, ptr %c, i32 0, i32 7
  store i32 0, ptr %tcp0
  br label %do_sw
do_sw:
  %from = getelementptr %UpSide, ptr %c, i32 0, i32 1
  %to   = getelementptr %UpSide, ptr %c, i32 0, i32 0
  call void @up_side_swap(ptr %from, ptr %to)
  ret void
}

define internal void @up_side_yield_boxed(i64 %bits) noinline {
entry:
  %c = load ptr, ptr @up_g_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %mark, label %go
mark:
  %ybp = getelementptr %UpSide, ptr %c, i32 0, i32 10
  store i8 1, ptr %ybp
  br label %go
go:
  call void @up_side_yield(i64 %bits)
  ret void
}

define internal void @up_side_finish_boxed(i64 %bits) noreturn noinline {
entry:
  %c = load ptr, ptr @up_g_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %mark, label %go
mark:
  %ybp = getelementptr %UpSide, ptr %c, i32 0, i32 10
  store i8 1, ptr %ybp
  br label %go
go:
  call void @up_side_finish(i64 %bits)
  unreachable
}

define internal void @up_side_mark_empty() noinline {
entry:
  %c = load ptr, ptr @up_g_active_side
  %ok = icmp ne ptr %c, null
  br i1 %ok, label %mark, label %done
mark:
  %dp = getelementptr %UpSide, ptr %c, i32 0, i32 4
  store i8 3, ptr %dp
  br label %done
done:
  ret void
}

define internal void @up_side_finish(i64 %bits) noreturn noinline {
entry:
  %c = load ptr, ptr @up_g_active_side
  %yp = getelementptr %UpSide, ptr %c, i32 0, i32 3
  %dp = getelementptr %UpSide, ptr %c, i32 0, i32 4
  store i64 %bits, ptr %yp
  %old_d = load i8, ptr %dp
  %was_emp = icmp eq i8 %old_d, 3
  %new_d = select i1 %was_emp, i8 3, i8 1
  store i8 %new_d, ptr %dp
  %from = getelementptr %UpSide, ptr %c, i32 0, i32 1
  %to   = getelementptr %UpSide, ptr %c, i32 0, i32 0
  call void @up_side_swap(ptr %from, ptr %to)
  unreachable
}

define internal i64 @up_side_resume(i64 %h, i32 %line, i32 %col) noinline {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %dp = getelementptr %UpSide, ptr %c, i32 0, i32 4
  %is_done = load i8, ptr %dp
  %d_bit = and i8 %is_done, 1
  %bad_done = icmp ne i8 %d_bit, 0
  br i1 %bad_done, label %err, label %chk_reent
chk_reent:
  %is_act = icmp eq i8 %is_done, 2
  br i1 %is_act, label %err_reent, label %go
err:
  call void @up_throw_code_msg(i64 -1, ptr @.side_err_done, i32 %line, i32 %col)
  unreachable
err_reent:
  call void @up_throw_code_msg(i64 -1, ptr @.side_err_reent, i32 %line, i32 %col)
  unreachable
go:
  store i8 2, ptr %dp
  %prev = load ptr, ptr @up_g_active_side
  store ptr %c, ptr @up_g_active_side
  %from = getelementptr %UpSide, ptr %c, i32 0, i32 0
  %to   = getelementptr %UpSide, ptr %c, i32 0, i32 1
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %on_exc, label %do_swap
do_swap:
  %base_now = load i32, ptr @up_g_try_depth
  %bp_r = getelementptr %UpSide, ptr %c, i32 0, i32 9
  store i32 %base_now, ptr %bp_r
  %tcp_r = getelementptr %UpSide, ptr %c, i32 0, i32 7
  %sv_cnt = load i32, ptr %tcp_r
  %has_sv = icmp sgt i32 %sv_cnt, 0
  br i1 %has_sv, label %rest_tf, label %sw_go
rest_tf:
  %new_top = add i32 %base_now, %sv_cnt
  %fits_tf = icmp sle i32 %new_top, 256
  br i1 %fits_tf, label %rest_copy, label %sw_go
rest_copy:
  %tbp_r = getelementptr %UpSide, ptr %c, i32 0, i32 8
  %sv_buf = load ptr, ptr %tbp_r
  %sv_cnt64 = sext i32 %sv_cnt to i64
  %rbszp = getelementptr %UpTryFrame, ptr null, i64 %sv_cnt64
  %rbsz = ptrtoint ptr %rbszp to i64
  %b64_r = sext i32 %base_now to i64
  %dst_tf = getelementptr [256 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %b64_r
  %mc_r = call ptr @memcpy(ptr %dst_tf, ptr %sv_buf, i64 %rbsz)
  store i32 %new_top, ptr @up_g_try_depth
  store i32 0, ptr %tcp_r
  br label %sw_go
sw_go:
  call void @up_side_swap(ptr %from, ptr %to)
  call void @up_try_pop()
  %d_after = load i8, ptr %dp
  %still_act = icmp eq i8 %d_after, 2
  br i1 %still_act, label %clr_act, label %fin_ret
clr_act:
  store i8 0, ptr %dp
  br label %fin_ret
fin_ret:
  store ptr %prev, ptr @up_g_active_side
  %ybp_r = getelementptr %UpSide, ptr %c, i32 0, i32 10
  store i8 0, ptr %ybp_r
  %yp = getelementptr %UpSide, ptr %c, i32 0, i32 3
  %bits = load i64, ptr %yp
  ret i64 %bits
on_exc:
  store i8 1, ptr %dp
  store ptr %prev, ptr @up_g_active_side
  call void @up_exc_rethrow(i32 %line, i32 %col)
  unreachable
}

define internal i1 @up_side_done(i64 %h, i32 %line, i32 %col) inlinehint {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 %line, i32 %col)
  %dp = getelementptr %UpSide, ptr %c, i32 0, i32 4
  %d = load i8, ptr %dp
  %b = and i8 %d, 1
  %r = icmp ne i8 %b, 0
  ret i1 %r
}

define internal i1 @up_side_empty(i64 %h) inlinehint {
entry:
  %c = call ptr @up_deref(i64 %h, i32 2147483637, i32 0, i32 0)
  %dp = getelementptr %UpSide, ptr %c, i32 0, i32 4
  %d = load i8, ptr %dp
  %r = icmp eq i8 %d, 3
  ret i1 %r
}

