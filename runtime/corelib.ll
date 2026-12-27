; === Additional libm / POSIX declarations ===
declare double @sin(double)
declare double @cos(double)
declare double @tan(double)
declare double @tanh(double)
declare double @asin(double)
declare double @acos(double)
declare double @atan(double)
declare double @atan2(double, double)
declare double @log(double)
declare double @log2(double)
declare double @log10(double)
declare double @llvm.ceil.f64(double)
declare double @llvm.round.f64(double)
declare double @llvm.trunc.f64(double)
declare i32 @getpid()
declare i32 @getppid()
declare i32 @gethostname(ptr, i64)
declare i32 @rename(ptr, ptr)
declare i32 @pthread_rwlock_init(ptr, ptr)
declare i32 @pthread_rwlock_rdlock(ptr)
declare i32 @pthread_rwlock_wrlock(ptr)
declare i32 @pthread_rwlock_unlock(ptr)
declare i32 @pthread_rwlock_destroy(ptr)
declare i64 @sendto(i32, ptr, i64, i32, ptr, i32)
declare i64 @recvfrom(i32, ptr, i64, i32, ptr, ptr)
declare i32 @unsetenv(ptr)
declare i32 @umask(i32)

%UpErrorBox = type { i64, ptr }

@.cl_platform  = private unnamed_addr constant [6 x i8] c"linux\00", align 1
@.cl_arch      = private unnamed_addr constant [7 x i8] c"x86_64\00", align 1
@.cl_env_home  = private unnamed_addr constant [5 x i8] c"HOME\00", align 1
@.cl_env_uprof = private unnamed_addr constant [12 x i8] c"USERPROFILE\00", align 1
@.cl_sock_type = private unnamed_addr constant [7 x i8] c"Socket\00", align 1
@.cl_err_type  = private unnamed_addr constant [6 x i8] c"Error\00", align 1
@.cl_rwlock_type = private unnamed_addr constant [7 x i8] c"RwLock\00", align 1
@.cl_colon_sp  = private unnamed_addr constant [3 x i8] c": \00", align 1
@.cl_mode_r    = private unnamed_addr constant [2 x i8] c"r\00", align 1
@.cl_mode_w    = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.cl_log_dbg   = private unnamed_addr constant [12 x i8] c"[DEBUG] %s\0A\00", align 1
@.cl_log_inf   = private unnamed_addr constant [11 x i8] c"[INFO] %s\0A\00", align 1
@.cl_log_wrn   = private unnamed_addr constant [11 x i8] c"[WARN] %s\0A\00", align 1
@.cl_log_err   = private unnamed_addr constant [12 x i8] c"[ERROR] %s\0A\00", align 1
@.cl_slash     = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.cl_dot       = private unnamed_addr constant [2 x i8] c".\00", align 1

@up_g_log_level = internal global i64 1, align 8

; === Math module ===
; @up_math_pi and @up_math_e migrated to `runtime/up/math_core.up` -> `runtime/selfhost_up.ll` (v0.3.0).

define internal double @up_math_sin(double %x) alwaysinline nounwind {
entry:
  %r = call double @sin(double %x)
  ret double %r
}

define internal double @up_math_cos(double %x) alwaysinline nounwind {
entry:
  %r = call double @cos(double %x)
  ret double %r
}

define internal double @up_math_tan(double %x) alwaysinline nounwind {
entry:
  %r = call double @tan(double %x)
  ret double %r
}

define internal double @up_math_tanh(double %x) alwaysinline nounwind {
entry:
  %r = call double @tanh(double %x)
  ret double %r
}

define internal double @up_math_asin(double %x) alwaysinline nounwind {
entry:
  %r = call double @asin(double %x)
  ret double %r
}

define internal double @up_math_acos(double %x) alwaysinline nounwind {
entry:
  %r = call double @acos(double %x)
  ret double %r
}

define internal double @up_math_atan(double %x) alwaysinline nounwind {
entry:
  %r = call double @atan(double %x)
  ret double %r
}

define internal double @up_math_atan2(double %y, double %x) alwaysinline nounwind {
entry:
  %r = call double @atan2(double %y, double %x)
  ret double %r
}

define internal double @up_math_exp(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.exp.f64(double %x)
  ret double %r
}

define internal double @up_math_log(double %x) alwaysinline nounwind {
entry:
  %r = call double @log(double %x)
  ret double %r
}

define internal double @up_math_log2(double %x) alwaysinline nounwind {
entry:
  %r = call double @log2(double %x)
  ret double %r
}

define internal double @up_math_log10(double %x) alwaysinline nounwind {
entry:
  %r = call double @log10(double %x)
  ret double %r
}

define internal double @up_math_pow(double %a, double %b) alwaysinline nounwind {
entry:
  %r = call double @llvm.pow.f64(double %a, double %b)
  ret double %r
}

define internal double @up_math_fmod(double %a, double %b) alwaysinline nounwind {
entry:
  %r = frem double %a, %b
  ret double %r
}

define internal double @up_math_hypot(double %a, double %b) alwaysinline nounwind {
entry:
  %a2 = fmul double %a, %a
  %b2 = fmul double %b, %b
  %sum = fadd double %a2, %b2
  %r = call double @llvm.sqrt.f64(double %sum)
  ret double %r
}

define internal double @up_math_sqrt(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.sqrt.f64(double %x)
  ret double %r
}

define internal double @up_math_floor(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.floor.f64(double %x)
  ret double %r
}

define internal double @up_math_ceil(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.ceil.f64(double %x)
  ret double %r
}

define internal double @up_math_round(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.round.f64(double %x)
  ret double %r
}

define internal double @up_math_trunc(double %x) alwaysinline nounwind {
entry:
  %r = call double @llvm.trunc.f64(double %x)
  ret double %r
}

define internal double @up_math_sinh(double %x) inlinehint nounwind {
entry:
  %is_z = fcmp oeq double %x, 0.0
  br i1 %is_z, label %ret_x, label %calc
ret_x:
  ret double %x
calc:
  %ep = call double @llvm.exp.f64(double %x)
  %nx = fneg double %x
  %em = call double @llvm.exp.f64(double %nx)
  %diff = fsub double %ep, %em
  %res = fmul double %diff, 5.000000e-01
  ret double %res
}

define internal double @up_math_cosh(double %x) inlinehint nounwind {
entry:
  %ep = call double @llvm.exp.f64(double %x)
  %nx = fneg double %x
  %em = call double @llvm.exp.f64(double %nx)
  %sum = fadd double %ep, %em
  %res = fmul double %sum, 5.000000e-01
  ret double %res
}

define internal double @up_math_cbrt(double %x) inlinehint nounwind {
entry:
  %is_nan = fcmp uno double %x, %x
  br i1 %is_nan, label %ret_x, label %chk_z
chk_z:
  %is_z = fcmp oeq double %x, 0.0
  br i1 %is_z, label %ret_x, label %chk_neg
ret_x:
  ret double %x
chk_neg:
  %is_neg = fcmp olt double %x, 0.0
  br i1 %is_neg, label %do_neg, label %do_pos
do_neg:
  %ax = fneg double %x
  %p1 = call double @llvm.pow.f64(double %ax, double 0x3FD5555555555555)
  %r1 = fneg double %p1
  ret double %r1
do_pos:
  %r2 = call double @llvm.pow.f64(double %x, double 0x3FD5555555555555)
  ret double %r2
}

; @up_math_isnan, @up_math_isinf, @up_math_isfinite, @up_math_clamp migrated to `runtime/up/math_core.up` -> `runtime/selfhost_up.ll` (v0.3.0).

; === Strings module ===
define internal ptr @up_strings_join(i64 %list_h, ptr %sep) {
entry:
  %pay = call ptr @up_deref(i64 %list_h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %pay, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pay, i32 0, i32 1
  %data = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %ret_empty, label %calc
ret_empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
calc:
  %sep_len = call i64 @up_str_len(ptr %sep)
  br label %len_loop
len_loop:
  %i = phi i64 [ 0, %calc ], [ %i_n, %len_body ]
  %tot = phi i64 [ 0, %calc ], [ %tot_n, %len_body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %alloc_out, label %len_body
len_body:
  %sp = getelementptr ptr, ptr %data, i64 %i
  %s = load ptr, ptr %sp
  %sl = call i64 @up_str_len(ptr %s)
  %has_sep = icmp ugt i64 %i, 0
  %add_sep = select i1 %has_sep, i64 %sep_len, i64 0
  %t1 = add i64 %tot, %sl
  %tot_n = add i64 %t1, %add_sep
  %i_n = add i64 %i, 1
  br label %len_loop
alloc_out:
  %out = call ptr @up_str_alloc(i64 %tot)
  br label %copy_loop
copy_loop:
  %ci = phi i64 [ 0, %alloc_out ], [ %ci_n, %copy_latch ]
  %pos = phi i64 [ 0, %alloc_out ], [ %pos_n, %copy_latch ]
  %cdone = icmp uge i64 %ci, %n
  br i1 %cdone, label %finish, label %copy_body
copy_body:
  %need_s = icmp ugt i64 %ci, 0
  %has_sl = icmp ugt i64 %sep_len, 0
  %do_sep = and i1 %need_s, %has_sl
  br i1 %do_sep, label %put_sep, label %put_item
put_sep:
  %dst_s = getelementptr i8, ptr %out, i64 %pos
  %ms = call ptr @memcpy(ptr %dst_s, ptr %sep, i64 %sep_len)
  %pos_after_sep = add i64 %pos, %sep_len
  br label %put_item
put_item:
  %pos_cur = phi i64 [ %pos, %copy_body ], [ %pos_after_sep, %put_sep ]
  %csp = getelementptr ptr, ptr %data, i64 %ci
  %cs = load ptr, ptr %csp
  %csl = call i64 @up_str_len(ptr %cs)
  %dst_i = getelementptr i8, ptr %out, i64 %pos_cur
  %mi = call ptr @memcpy(ptr %dst_i, ptr %cs, i64 %csl)
  %pos_n = add i64 %pos_cur, %csl
  br label %copy_latch
copy_latch:
  %ci_n = add i64 %ci, 1
  br label %copy_loop
finish:
  %endp = getelementptr i8, ptr %out, i64 %tot
  store i8 0, ptr %endp
  ret ptr %out
}

define internal ptr @up_strings_repeat(ptr %s, i64 %count) {
entry:
  %le0 = icmp sle i64 %count, 0
  br i1 %le0, label %ret_empty, label %go
ret_empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
go:
  %sl = call i64 @up_str_len(ptr %s)
  %sl0 = icmp eq i64 %sl, 0
  br i1 %sl0, label %ret_empty, label %chk_mul
chk_mul:
  %mul_res = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %sl, i64 %count)
  %tot = extractvalue { i64, i1 } %mul_res, 0
  %ovf = extractvalue { i64, i1 } %mul_res, 1
  %too_big = icmp ugt i64 %tot, 268435456
  %bad = or i1 %ovf, %too_big
  br i1 %bad, label %err_ovf, label %do_alloc
err_ovf:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_oom, i32 0, i32 0)
  unreachable
do_alloc:
  %out = call ptr @up_str_alloc(i64 %tot)
  br label %loop
loop:
  %i = phi i64 [ 0, %do_alloc ], [ %i_n, %body ]
  %off = phi i64 [ 0, %do_alloc ], [ %off_n, %body ]
  %done = icmp uge i64 %i, %count
  br i1 %done, label %finish, label %body
body:
  %dst = getelementptr i8, ptr %out, i64 %off
  %m = call ptr @memcpy(ptr %dst, ptr %s, i64 %sl)
  %off_n = add i64 %off, %sl
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %endp = getelementptr i8, ptr %out, i64 %tot
  store i8 0, ptr %endp
  ret ptr %out
}

define internal ptr @up_strings_pad_left(ptr %s, i64 %width, ptr %ch) {
entry:
  %sl = call i64 @up_str_len(ptr %s)
  %need = icmp sgt i64 %width, %sl
  br i1 %need, label %pad, label %copy
copy:
  %cp = call ptr @up_str_copy_scope(ptr %s, i64 %sl)
  ret ptr %cp
pad:
  %diff = sub i64 %width, %sl
  %cl = call i64 @up_str_len(ptr %ch)
  %has_c = icmp ugt i64 %cl, 0
  br i1 %has_c, label %get_c, label %def_c
get_c:
  %c1 = load i8, ptr %ch
  br label %fill
def_c:
  br label %fill
fill:
  %pc = phi i8 [ %c1, %get_c ], [ 32, %def_c ]
  %out = call ptr @up_str_alloc(i64 %width)
  br label %loop
loop:
  %i = phi i64 [ 0, %fill ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %diff
  br i1 %done, label %after, label %body
body:
  %p = getelementptr i8, ptr %out, i64 %i
  store i8 %pc, ptr %p
  %i_n = add i64 %i, 1
  br label %loop
after:
  %dst = getelementptr i8, ptr %out, i64 %diff
  %m = call ptr @memcpy(ptr %dst, ptr %s, i64 %sl)
  %endp = getelementptr i8, ptr %out, i64 %width
  store i8 0, ptr %endp
  ret ptr %out
}

define internal ptr @up_strings_pad_right(ptr %s, i64 %width, ptr %ch) {
entry:
  %sl = call i64 @up_str_len(ptr %s)
  %need = icmp sgt i64 %width, %sl
  br i1 %need, label %pad, label %copy
copy:
  %cp = call ptr @up_str_copy_scope(ptr %s, i64 %sl)
  ret ptr %cp
pad:
  %cl = call i64 @up_str_len(ptr %ch)
  %has_c = icmp ugt i64 %cl, 0
  br i1 %has_c, label %get_c, label %def_c
get_c:
  %c1 = load i8, ptr %ch
  br label %fill
def_c:
  br label %fill
fill:
  %pc = phi i8 [ %c1, %get_c ], [ 32, %def_c ]
  %out = call ptr @up_str_alloc(i64 %width)
  %m = call ptr @memcpy(ptr %out, ptr %s, i64 %sl)
  br label %loop
loop:
  %i = phi i64 [ %sl, %fill ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %width
  br i1 %done, label %after, label %body
body:
  %p = getelementptr i8, ptr %out, i64 %i
  store i8 %pc, ptr %p
  %i_n = add i64 %i, 1
  br label %loop
after:
  %endp = getelementptr i8, ptr %out, i64 %width
  store i8 0, ptr %endp
  ret ptr %out
}

; === Os module ===
define internal i64 @up_os_pid() nounwind {
entry:
  %p = call i32 @getpid()
  %r = sext i32 %p to i64
  ret i64 %r
}

define internal i64 @up_os_umask(i64 %mask) nounwind {
entry:
  %m32 = trunc i64 %mask to i32
  %old = call i32 @umask(i32 %m32)
  %r = zext i32 %old to i64
  ret i64 %r
}

define internal i64 @up_os_ppid() nounwind {
entry:
  %p = call i32 @getppid()
  %r = sext i32 %p to i64
  ret i64 %r
}

define internal ptr @up_os_hostname() {
entry:
  %buf = alloca [256 x i8], align 1
  %rc = call i32 @gethostname(ptr %buf, i64 255)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %copy, label %empty
copy:
  %endp = getelementptr [256 x i8], ptr %buf, i64 0, i64 255
  store i8 0, ptr %endp
  %ln = call i64 @strlen(ptr %buf)
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %ln)
  ret ptr %res
empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal ptr @up_os_platform() {
entry:
  %res = call ptr @up_str_copy_scope(ptr @.cl_platform, i64 5)
  ret ptr %res
}

define internal ptr @up_os_arch() {
entry:
  %res = call ptr @up_str_copy_scope(ptr @.cl_arch, i64 6)
  ret ptr %res
}

define internal ptr @up_os_home_dir() {
entry:
  %h1 = call ptr @getenv(ptr @.cl_env_home)
  %ok1 = icmp ne ptr %h1, null
  br i1 %ok1, label %chk1, label %try2
chk1:
  %l1 = call i64 @strlen(ptr %h1)
  %nz1 = icmp ugt i64 %l1, 0
  br i1 %nz1, label %ret1, label %try2
ret1:
  %s1 = call ptr @up_str_copy_scope(ptr %h1, i64 %l1)
  ret ptr %s1
try2:
  %h2 = call ptr @getenv(ptr @.cl_env_uprof)
  %ok2 = icmp ne ptr %h2, null
  br i1 %ok2, label %ret2, label %ret_emp
ret2:
  %l2 = call i64 @strlen(ptr %h2)
  %s2 = call ptr @up_str_copy_scope(ptr %h2, i64 %l2)
  ret ptr %s2
ret_emp:
  %se = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %se
}

define internal i1 @up_os_unset_env(ptr %key) {
entry:
  %rc = call i32 @unsetenv(ptr %key)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

; === Path module ===
define internal ptr @up_path_join(ptr %a, ptr %b) {
entry:
  %la = call i64 @up_str_len(ptr %a)
  %lb = call i64 @up_str_len(ptr %b)
  %az = icmp eq i64 %la, 0
  br i1 %az, label %ret_b, label %chk_b
ret_b:
  %cb = call ptr @up_str_copy_scope(ptr %b, i64 %lb)
  ret ptr %cb
chk_b:
  %bz = icmp eq i64 %lb, 0
  br i1 %bz, label %ret_a, label %chk_slash
ret_a:
  %ca = call ptr @up_str_copy_scope(ptr %a, i64 %la)
  ret ptr %ca
chk_slash:
  %last_idx = sub i64 %la, 1
  %last_p = getelementptr i8, ptr %a, i64 %last_idx
  %last_c = load i8, ptr %last_p
  %b0 = load i8, ptr %b
  %a_sl = icmp eq i8 %last_c, 47
  %b_sl = icmp eq i8 %b0, 47
  %has_sl = or i1 %a_sl, %b_sl
  br i1 %has_sl, label %direct_cat, label %with_sl
direct_cat:
  %r1 = call ptr @up_str_concat(ptr %a, ptr %b)
  ret ptr %r1
with_sl:
  %t1 = call ptr @up_str_concat(ptr %a, ptr @.cl_slash)
  %r2 = call ptr @up_str_concat(ptr %t1, ptr %b)
  ret ptr %r2
}

define internal ptr @up_path_base(ptr %p) {
entry:
  %n = call i64 @up_str_len(ptr %p)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_dot, label %scan
ret_dot:
  %rd = call ptr @up_str_copy_scope(ptr @.cl_dot, i64 1)
  ret ptr %rd
scan:
  br label %loop
loop:
  %i = phi i64 [ %n, %scan ], [ %i_d, %body ]
  %done = icmp eq i64 %i, 0
  br i1 %done, label %ret_all, label %body
body:
  %i_d = sub i64 %i, 1
  %cp = getelementptr i8, ptr %p, i64 %i_d
  %ch = load i8, ptr %cp
  %is_sl = icmp eq i8 %ch, 47
  br i1 %is_sl, label %found, label %loop
found:
  %start = add i64 %i_d, 1
  %rem = sub i64 %n, %start
  %sp = getelementptr i8, ptr %p, i64 %start
  %res = call ptr @up_str_copy_scope(ptr %sp, i64 %rem)
  ret ptr %res
ret_all:
  %ra = call ptr @up_str_copy_scope(ptr %p, i64 %n)
  ret ptr %ra
}

define internal ptr @up_path_dir(ptr %p) {
entry:
  %n = call i64 @up_str_len(ptr %p)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_dot, label %scan
ret_dot:
  %rd = call ptr @up_str_copy_scope(ptr @.cl_dot, i64 1)
  ret ptr %rd
scan:
  br label %loop
loop:
  %i = phi i64 [ %n, %scan ], [ %i_d, %body ]
  %done = icmp eq i64 %i, 0
  br i1 %done, label %ret_dot, label %body
body:
  %i_d = sub i64 %i, 1
  %cp = getelementptr i8, ptr %p, i64 %i_d
  %ch = load i8, ptr %cp
  %is_sl = icmp eq i8 %ch, 47
  br i1 %is_sl, label %found, label %loop
found:
  %at0 = icmp eq i64 %i_d, 0
  br i1 %at0, label %ret_root, label %ret_sub
ret_root:
  %rr = call ptr @up_str_copy_scope(ptr @.cl_slash, i64 1)
  ret ptr %rr
ret_sub:
  %rs = call ptr @up_str_copy_scope(ptr %p, i64 %i_d)
  ret ptr %rs
}

define internal ptr @up_path_ext(ptr %p) {
entry:
  %n = call i64 @up_str_len(ptr %p)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_empty, label %scan
ret_empty:
  %re = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %re
scan:
  br label %loop
loop:
  %i = phi i64 [ %n, %scan ], [ %i_d, %chk_dot ]
  %done = icmp eq i64 %i, 0
  br i1 %done, label %ret_empty, label %body
body:
  %i_d = sub i64 %i, 1
  %cp = getelementptr i8, ptr %p, i64 %i_d
  %ch = load i8, ptr %cp
  %is_sl = icmp eq i8 %ch, 47
  br i1 %is_sl, label %ret_empty, label %chk_dot
chk_dot:
  %is_dot = icmp eq i8 %ch, 46
  br i1 %is_dot, label %found, label %loop
found:
  %rem = sub i64 %n, %i_d
  %sp = getelementptr i8, ptr %p, i64 %i_d
  %res = call ptr @up_str_copy_scope(ptr %sp, i64 %rem)
  ret ptr %res
}

define internal i1 @up_path_is_abs(ptr %p) nounwind {
entry:
  %n = call i64 @up_str_len(ptr %p)
  %z = icmp eq i64 %n, 0
  br i1 %z, label %ret_f, label %chk
chk:
  %c = load i8, ptr %p
  %r = icmp eq i8 %c, 47
  ret i1 %r
ret_f:
  ret i1 false
}

; === Fs extras ===
define internal i1 @up_fs_rename(ptr %oldp, ptr %newp) nounwind {
entry:
  %rc = call i32 @rename(ptr %oldp, ptr %newp)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

; === RwLock (pthread_rwlock_t — sync-shared multi-reader / single-writer lock) ===
define internal void @up_rwlock_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483635, i32 0, i32 0)
  %rc = call i32 @pthread_rwlock_destroy(ptr %p)
  ret void
}

define internal ptr @up_rwlock_new() {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483635, ptr @.cl_rwlock_type, i64 256, ptr @up_rwlock_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483635, i32 0, i32 0)
  %rc = call i32 @pthread_rwlock_init(ptr %p, ptr null)
  ret ptr %p
}

define internal ptr @up_rwlock_rdlock(ptr %p) {
entry:
  %rc = call i32 @pthread_rwlock_rdlock(ptr %p)
  ret ptr %p
}

define internal ptr @up_rwlock_wrlock(ptr %p) {
entry:
  %rc = call i32 @pthread_rwlock_wrlock(ptr %p)
  ret ptr %p
}

define internal ptr @up_rwlock_unlock(ptr %p) {
entry:
  %rc = call i32 @pthread_rwlock_unlock(ptr %p)
  ret ptr %p
}

; === Socket (UDP raw datagram sockets with deterministic scope teardown) ===
define internal void @up_sock_deinit(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  %fd = load i32, ptr %b
  %ge0 = icmp sge i32 %fd, 0
  br i1 %ge0, label %cls, label %done
cls:
  %rc = call i32 @close(i32 %fd)
  store i32 -1, ptr %b
  br label %done
done:
  ret void
}

define internal i64 @up_sock_udp_new() {
entry:
  %fd = call i32 @socket(i32 2, i32 2, i32 0)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483623, ptr @.cl_sock_type, i64 4, ptr @up_sock_deinit, ptr null, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  store i32 %fd, ptr %b
  ret i64 %h
}

define internal i64 @up_sock_udp_bind(ptr %host, i64 %port) {
entry:
  %p_lt0 = icmp slt i64 %port, 0
  %p_gt = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_lt0, %p_gt
  br i1 %p_bad, label %store_bad, label %do_sock
do_sock:
  %fd = call i32 @socket(i32 2, i32 2, i32 0)
  %fd_bad = icmp slt i32 %fd, 0
  br i1 %fd_bad, label %store_bad, label %do_bind
do_bind:
  %one = alloca i32, align 4
  store i32 1, ptr %one
  %so = call i32 @setsockopt(i32 %fd, i32 1, i32 2, ptr %one, i32 4)
  %sa = alloca %UpSockAddrIn, align 8
  %f0 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %f1 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %f2 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  %f3 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 3
  store i16 2, ptr %f0
  %p16 = trunc i64 %port to i16
  %pn = call i16 @htons(i16 %p16)
  store i16 %pn, ptr %f1
  store i32 0, ptr %f2
  store i64 0, ptr %f3
  %h0 = load i8, ptr %host
  %h_empty = icmp eq i8 %h0, 0
  br i1 %h_empty, label %call_bind, label %do_pton
do_pton:
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %f2)
  %ip_ok = icmp eq i32 %ip, 1
  br i1 %ip_ok, label %call_bind, label %fail_close
call_bind:
  %br = call i32 @bind(i32 %fd, ptr %sa, i32 16)
  %br_ok = icmp eq i32 %br, 0
  br i1 %br_ok, label %alloc_ok, label %fail_close
fail_close:
  %cl = call i32 @close(i32 %fd)
  br label %store_bad
store_bad:
  br label %alloc_final
alloc_ok:
  br label %alloc_final
alloc_final:
  %final_fd = phi i32 [ -1, %store_bad ], [ %fd, %alloc_ok ]
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483623, ptr @.cl_sock_type, i64 4, ptr @up_sock_deinit, ptr null, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  store i32 %final_fd, ptr %b
  ret i64 %h
}

define internal i64 @up_sock_fd(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  %fd = load i32, ptr %b
  %r = sext i32 %fd to i64
  ret i64 %r
}

define internal i64 @up_sock_port(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  %fd = load i32, ptr %b
  %fd_bad = icmp slt i32 %fd, 0
  br i1 %fd_bad, label %ret0, label %do_get
do_get:
  %sa = alloca %UpSockAddrIn, align 8
  store %UpSockAddrIn zeroinitializer, ptr %sa
  %alen = alloca i32, align 4
  store i32 16, ptr %alen
  %rc = call i32 @getsockname(i32 %fd, ptr %sa, ptr %alen)
  %rc_bad = icmp slt i32 %rc, 0
  br i1 %rc_bad, label %ret0, label %ok
ok:
  %f1 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %pn = load i16, ptr %f1
  %ph = call i16 @ntohs(i16 %pn)
  %r = zext i16 %ph to i64
  ret i64 %r
ret0:
  ret i64 0
}

define internal i64 @up_sock_send_to(i64 %h, ptr %host, i64 %port, ptr %data) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  %fd = load i32, ptr %b
  %fd_bad = icmp slt i32 %fd, 0
  %p_lt = icmp slt i64 %port, 1
  %p_gt = icmp sgt i64 %port, 65535
  %p_bad = or i1 %p_lt, %p_gt
  %bad0 = or i1 %fd_bad, %p_bad
  br i1 %bad0, label %ret_err, label %do_prep
do_prep:
  %sa = alloca %UpSockAddrIn, align 8
  %f0 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 0
  %f1 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 1
  %f2 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 2
  %f3 = getelementptr %UpSockAddrIn, ptr %sa, i32 0, i32 3
  store i16 2, ptr %f0
  %p16 = trunc i64 %port to i16
  %pn = call i16 @htons(i16 %p16)
  store i16 %pn, ptr %f1
  store i32 0, ptr %f2
  store i64 0, ptr %f3
  %ip = call i32 @inet_pton(i32 2, ptr %host, ptr %f2)
  %ip_ok = icmp eq i32 %ip, 1
  br i1 %ip_ok, label %do_send, label %ret_err
do_send:
  %ln = call i64 @up_str_len(ptr %data)
  %n = call i64 @sendto(i32 %fd, ptr %data, i64 %ln, i32 0, ptr %sa, i32 16)
  ret i64 %n
ret_err:
  ret i64 -1
}

define internal ptr @up_sock_recv_from(i64 %h, i64 %max_bytes) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483623, i32 0, i32 0)
  %fd = load i32, ptr %b
  %fd_bad = icmp slt i32 %fd, 0
  %m_bad = icmp sle i64 %max_bytes, 0
  %skip = or i1 %fd_bad, %m_bad
  br i1 %skip, label %ret_empty, label %do_alloc
do_alloc:
  %gt_cap = icmp sgt i64 %max_bytes, 1048576
  %clamped = select i1 %gt_cap, i64 1048576, i64 %max_bytes
  %sz = add i64 %clamped, 1
  %buf = call ptr @malloc(i64 %sz)
  %bnull = icmp eq ptr %buf, null
  br i1 %bnull, label %ret_empty, label %do_recv
do_recv:
  %n = call i64 @recvfrom(i32 %fd, ptr %buf, i64 %clamped, i32 0, ptr null, ptr null)
  %gt0 = icmp sgt i64 %n, 0
  br i1 %gt0, label %copy, label %empty
copy:
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n)
  call void @free(ptr %buf)
  ret ptr %res
empty:
  call void @free(ptr %buf)
  br label %ret_empty
ret_empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

; === Errors / Error structured error values ===
define internal void @up_err_deinit(i64 %h) {
entry:
  %e = call ptr @up_deref(i64 %h, i32 2147483622, i32 0, i32 0)
  %mp = getelementptr %UpErrorBox, ptr %e, i32 0, i32 1
  %m = load ptr, ptr %mp
  call void @free(ptr %m)
  store ptr null, ptr %mp
  ret void
}

define internal i64 @up_err_new(i64 %code, ptr %msg) {
entry:
  %sc = call i32 @up_scope_current()
  %sz_p = getelementptr %UpErrorBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483622, ptr @.cl_err_type, i64 %sz, ptr @up_err_deinit, ptr null, i32 0, i32 0)
  %e = call ptr @up_deref(i64 %h, i32 2147483622, i32 0, i32 0)
  %cp = getelementptr %UpErrorBox, ptr %e, i32 0, i32 0
  %mp = getelementptr %UpErrorBox, ptr %e, i32 0, i32 1
  store i64 %code, ptr %cp
  %ml = call i64 @up_str_len(ptr %msg)
  %ml1 = add i64 %ml, 1
  %dup = call ptr @malloc(i64 %ml1)
  %mc = call ptr @memcpy(ptr %dup, ptr %msg, i64 %ml1)
  store ptr %dup, ptr %mp
  ret i64 %h
}

define internal i64 @up_err_ok() {
entry:
  %h = call i64 @up_err_new(i64 0, ptr @.rt_str_empty)
  ret i64 %h
}

define internal i64 @up_err_wrap(i64 %orig_h, ptr %ctx) {
entry:
  %orig = call ptr @up_deref(i64 %orig_h, i32 2147483622, i32 0, i32 0)
  %cp = getelementptr %UpErrorBox, ptr %orig, i32 0, i32 0
  %mp = getelementptr %UpErrorBox, ptr %orig, i32 0, i32 1
  %code = load i64, ptr %cp
  %om = load ptr, ptr %mp
  %t1 = call ptr @up_str_concat(ptr %ctx, ptr @.cl_colon_sp)
  %full = call ptr @up_str_concat(ptr %t1, ptr %om)
  %h = call i64 @up_err_new(i64 %code, ptr %full)
  ret i64 %h
}

define internal i64 @up_err_code(i64 %h) {
entry:
  %e = call ptr @up_deref(i64 %h, i32 2147483622, i32 0, i32 0)
  %cp = getelementptr %UpErrorBox, ptr %e, i32 0, i32 0
  %code = load i64, ptr %cp
  ret i64 %code
}

define internal ptr @up_err_msg(i64 %h) {
entry:
  %e = call ptr @up_deref(i64 %h, i32 2147483622, i32 0, i32 0)
  %mp = getelementptr %UpErrorBox, ptr %e, i32 0, i32 1
  %m = load ptr, ptr %mp
  %ml = call i64 @up_str_len(ptr %m)
  %res = call ptr @up_str_copy_scope(ptr %m, i64 %ml)
  ret ptr %res
}

define internal i1 @up_err_is_ok(i64 %h) {
entry:
  %c = call i64 @up_err_code(i64 %h)
  %r = icmp eq i64 %c, 0
  ret i1 %r
}

define internal i1 @up_err_is_err(i64 %h) {
entry:
  %c = call i64 @up_err_code(i64 %h)
  %r = icmp ne i64 %c, 0
  ret i1 %r
}

; === Log structured logging module ===
define internal void @up_log_set_level(i64 %lvl) nounwind {
entry:
  store i64 %lvl, ptr @up_g_log_level
  ret void
}

define internal i64 @up_log_get_level() nounwind {
entry:
  %v = load i64, ptr @up_g_log_level
  ret i64 %v
}

define internal void @up_log_emit(i64 %lvl, ptr %fmt, ptr %msg) {
entry:
  %cur = load i64, ptr @up_g_log_level
  %show = icmp sge i64 %lvl, %cur
  br i1 %show, label %do_log, label %done
do_log:
  %rc = call i32 (ptr, ...) @printf(ptr %fmt, ptr %msg)
  br label %done
done:
  ret void
}

define internal void @up_log_debug(ptr %msg) {
entry:
  call void @up_log_emit(i64 0, ptr @.cl_log_dbg, ptr %msg)
  ret void
}

define internal void @up_log_info(ptr %msg) {
entry:
  call void @up_log_emit(i64 1, ptr @.cl_log_inf, ptr %msg)
  ret void
}

define internal void @up_log_warn(ptr %msg) {
entry:
  call void @up_log_emit(i64 2, ptr @.cl_log_wrn, ptr %msg)
  ret void
}

define internal void @up_log_error(ptr %msg) {
entry:
  call void @up_log_emit(i64 3, ptr @.cl_log_err, ptr %msg)
  ret void
}

; === AsyncIo high-level io_uring & zero-copy file I/O facade ===
define internal i64 @up_asyncio_write_file(ptr %path, ptr %data) {
entry:
  %f = call i64 @up_file_open(ptr %path, ptr @.cl_mode_w)
  %ring = call i64 @up_uring_new(i64 8)
  %r1 = call i64 @up_uring_prep_write(i64 %ring, i64 %f, ptr %data, i64 0)
  %sub = call i64 @up_uring_submit(i64 %ring)
  %w = call i64 @up_uring_wait(i64 %ring, i64 1)
  %res = call i64 @up_uring_last_res(i64 %ring)
  call void @up_down_handle(i64 %ring, i32 0, i32 0)
  call void @up_down_handle(i64 %f, i32 0, i32 0)
  ret i64 %res
}

define internal ptr @up_asyncio_read_file(ptr %path, i64 %max_bytes) {
entry:
  %f = call i64 @up_file_open(ptr %path, ptr @.cl_mode_r)
  %ring = call i64 @up_uring_new(i64 8)
  %r1 = call i64 @up_uring_prep_read(i64 %ring, i64 %f, i64 %max_bytes, i64 0)
  %sub = call i64 @up_uring_submit(i64 %ring)
  %w = call i64 @up_uring_wait(i64 %ring, i64 1)
  %str = call ptr @up_uring_read_str(i64 %ring)
  call void @up_down_handle(i64 %ring, i32 0, i32 0)
  call void @up_down_handle(i64 %f, i32 0, i32 0)
  ret ptr %str
}

define internal i64 @up_asyncio_copy_zero_copy(ptr %src_path, ptr %dst_path) {
entry:
  %src = call i64 @up_file_open(ptr %src_path, ptr @.cl_mode_r)
  %dst = call i64 @up_file_open(ptr %dst_path, ptr @.cl_mode_w)
  %n = call i64 @up_file_copy_to(i64 %src, i64 %dst)
  call void @up_down_handle(i64 %dst, i32 0, i32 0)
  call void @up_down_handle(i64 %src, i32 0, i32 0)
  ret i64 %n
}

; Non-blocking io_uring upflow box (zero OS threads spawned for up asyncio.*):
; %UpAsyncIoBox = { %UpTaskBase base, i64 ret_bits, i64 ring_handle, i64 file_handle }
%UpAsyncIoBox = type { %UpTaskBase, i64, i64, i64 }

define internal ptr @up_asyncio_start_write_file(ptr %path, ptr %data) {
entry:
  %sc = call i32 @up_scope_current()
  %f = call i64 @up_file_open(ptr %path, ptr @.cl_mode_w)
  %ring = call i64 @up_uring_new(i64 8)
  %r1 = call i64 @up_uring_prep_write(i64 %ring, i64 %f, ptr %data, i64 0)
  %sub = call i64 @up_uring_submit(i64 %ring)
  %sz_p = getelementptr %UpAsyncIoBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %rp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 2
  %fp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 3
  store i8 3, ptr %jp
  store i64 %ring, ptr %rp
  store i64 %f, ptr %fp
  call void @up_scope_add_task(i32 %sc, ptr %box)
  ret ptr %box
}

define internal ptr @up_asyncio_start_read_file(ptr %path, i64 %max_bytes) {
entry:
  %sc = call i32 @up_scope_current()
  %f = call i64 @up_file_open(ptr %path, ptr @.cl_mode_r)
  %ring = call i64 @up_uring_new(i64 8)
  %r1 = call i64 @up_uring_prep_read(i64 %ring, i64 %f, i64 %max_bytes, i64 0)
  %sub = call i64 @up_uring_submit(i64 %ring)
  %sz_p = getelementptr %UpAsyncIoBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %box = call ptr @calloc(i64 1, i64 %sz)
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %rp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 2
  %fp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 3
  store i8 4, ptr %jp
  store i64 %ring, ptr %rp
  store i64 %f, ptr %fp
  call void @up_scope_add_task(i32 %sc, ptr %box)
  ret ptr %box
}

define internal ptr @up_asyncio_start_copy_zero_copy(ptr %src_path, ptr %dst_path) {
entry:
  %sc = call i32 @up_scope_current()
  %n = call i64 @up_asyncio_copy_zero_copy(ptr %src_path, ptr %dst_path)
  %box = call ptr @up_flow_make_ready(i32 %sc, i64 %n)
  ret ptr %box
}

define internal void @up_asyncio_complete(ptr %box) {
entry:
  %jp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 1
  %cp = getelementptr %UpTaskBase, ptr %box, i32 0, i32 2
  %retp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 1
  %rp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 2
  %fp = getelementptr %UpAsyncIoBox, ptr %box, i32 0, i32 3
  %j = load i8, ptr %jp
  %ring = load i64, ptr %rp
  %f = load i64, ptr %fp
  %w = call i64 @up_uring_wait(i64 %ring, i64 1)
  %is_read = icmp eq i8 %j, 4
  br i1 %is_read, label %do_read, label %do_write
do_write:
  %res = call i64 @up_uring_last_res(i64 %ring)
  store i64 %res, ptr %retp
  br label %cleanup
do_read:
  %str = call ptr @up_uring_read_str(i64 %ring)
  %raw = call ptr @up_str_clone_raw(ptr %str)
  %sb = ptrtoint ptr %raw to i64
  store i64 %sb, ptr %retp
  br label %cleanup
cleanup:
  call void @up_down_handle(i64 %ring, i32 0, i32 0)
  call void @up_down_handle(i64 %f, i32 0, i32 0)
  store i64 0, ptr %rp
  store i64 0, ptr %fp
  store i8 1, ptr %cp
  ret void
}

