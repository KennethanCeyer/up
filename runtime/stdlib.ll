; === Additional libc / POSIX / dynamic linker declarations ===
declare i64 @strtoll(ptr, ptr, i32)
declare double @strtod(ptr, ptr)
declare ptr @getenv(ptr)
declare i32 @setenv(ptr, ptr, i32)
declare ptr @getcwd(ptr, i64)
declare i32 @system(ptr)
declare ptr @popen(ptr, ptr)
declare i32 @pclose(ptr)
declare i64 @fread(ptr, i64, i64, ptr)
declare i32 @access(ptr, i32)
declare i32 @mkdir(ptr, i32)
declare ptr @dlopen(ptr, i32)
declare ptr @dlsym(ptr, ptr)
declare i32 @dlclose(ptr)
declare i32 @regcomp(ptr, ptr, i32)
declare i32 @regexec(ptr, ptr, i64, ptr, i32)
declare void @regfree(ptr)
declare ptr @signal(i32, ptr)

; === CLI argc/argv global storage ===
@up_g_argc = internal global i32 0, align 4
@up_g_argv = internal global ptr null, align 8
@up_g_sigpipe_ign = internal global i64 0, align 8

; Ensure SIGPIPE is ignored process-wide once (prevents crashes on closed pipe/socket writes)
define internal void @up_net_ignore_sigpipe() inlinehint {
entry:
  %done = load atomic i64, ptr @up_g_sigpipe_ign acquire, align 8
  %ok = icmp ne i64 %done, 0
  br i1 %ok, label %ret_blk, label %do_ign
do_ign:
  %ign = inttoptr i64 1 to ptr
  %prev = call ptr @signal(i32 13, ptr %ign)
  store atomic i64 1, ptr @up_g_sigpipe_ign release, align 8
  br label %ret_blk
ret_blk:
  ret void
}

; === Stdlib struct layouts ===
; UpCancelToken: { atomic i64 cancelled, atomic i64 deadline_ms }
%UpCancelToken = type { i64, i64, i64 }
; UpFlowGroup: { ptr flows, i64 len, i64 cap, ptr token }
%UpFlowGroup = type { ptr, i64, i64, i64 }
; UpStrBuf: { ptr data, i64 len, i64 cap }
%UpStrBuf = type { ptr, i64, i64 }
; UpMapEntry: { ptr key, ptr val, i64 hash, i8 state } (0=empty, 1=occupied, 2=tombstone)
%UpMapEntry = type { ptr, ptr, i64, i8 }
; UpMap: { ptr entries, i64 cap, i64 len, i64 used }
%UpMap = type { ptr, i64, i64, i64 }
; UpDynLib: { ptr handle }
%UpDynLib = type { ptr }

@.std_type_cancel  = private unnamed_addr constant [12 x i8] c"CancelToken\00", align 1
@.std_type_fgroup  = private unnamed_addr constant [10 x i8] c"FlowGroup\00", align 1
@.std_type_strbuf  = private unnamed_addr constant [7 x i8] c"StrBuf\00", align 1
@.std_type_map     = private unnamed_addr constant [4 x i8] c"Map\00", align 1
@.std_type_dynlib  = private unnamed_addr constant [7 x i8] c"DynLib\00", align 1
@.std_mode_r       = private unnamed_addr constant [2 x i8] c"r\00", align 1
@.std_env_tmpdir   = private unnamed_addr constant [7 x i8] c"TMPDIR\00", align 1
@.std_env_temp     = private unnamed_addr constant [5 x i8] c"TEMP\00", align 1
@.std_env_tmp      = private unnamed_addr constant [4 x i8] c"TMP\00", align 1
@.std_tmp_default  = private unnamed_addr constant [5 x i8] c"/tmp\00", align 1
@.std_err_dlopen   = private unnamed_addr constant [19 x i8] c"DynLib.open failed\00", align 1
@.std_err_dlsym    = private unnamed_addr constant [27 x i8] c"DynLib.call on null symbol\00", align 1

@.std_err_rawbuf_ovf = private unnamed_addr constant [32 x i8] c"StrBuf capacity limit exceeded\00\00", align 1

; === Shared raw byte buffer helpers (used by StrBuf, replace, capture, Json, Regex) ===
define internal void @up_rawbuf_ensure(ptr %buf, i64 %need_cap) {
entry:
  %too_big = icmp ugt i64 %need_cap, 268435456
  br i1 %too_big, label %cap_err, label %chk_cur
cap_err:
  call void @up_throw_code_msg(i64 -1, ptr @.std_err_rawbuf_ovf, i32 0, i32 0)
  unreachable
chk_cur:
  %dp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %cp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  %cap = load i64, ptr %cp
  %enough = icmp uge i64 %cap, %need_cap
  br i1 %enough, label %done, label %grow
grow:
  %z = icmp eq i64 %cap, 0
  %c0 = select i1 %z, i64 64, i64 %cap
  br label %dbl_loop
dbl_loop:
  %nc = phi i64 [ %c0, %grow ], [ %nc2, %dbl_step ]
  %ok_sz = icmp uge i64 %nc, %need_cap
  br i1 %ok_sz, label %do_realloc, label %dbl_step
dbl_step:
  %nc2 = shl i64 %nc, 1
  %nc_zero = icmp eq i64 %nc2, 0
  br i1 %nc_zero, label %cap_err, label %dbl_loop
do_realloc:
  %old = load ptr, ptr %dp
  %nb = call ptr @realloc(ptr %old, i64 %nc)
  %ok = icmp ne ptr %nb, null
  br i1 %ok, label %store_new, label %oom
oom:
  call void @up_oom()
  unreachable
store_new:
  store ptr %nb, ptr %dp
  store i64 %nc, ptr %cp
  br label %done
done:
  ret void
}

define internal void @up_rawbuf_append_bytes(ptr %buf, ptr %src, i64 %n) {
entry:
  %le0 = icmp sle i64 %n, 0
  br i1 %le0, label %done, label %work
work:
  %lp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %len = load i64, ptr %lp
  %nlen = add i64 %len, %n
  %ov1 = icmp ult i64 %nlen, %len
  %need = add i64 %nlen, 1
  %ov2 = icmp ult i64 %need, %nlen
  %ov = or i1 %ov1, %ov2
  br i1 %ov, label %ov_err, label %do_app
ov_err:
  call void @up_throw_code_msg(i64 -1, ptr @.std_err_rawbuf_ovf, i32 0, i32 0)
  unreachable
do_app:
  call void @up_rawbuf_ensure(ptr %buf, i64 %need)
  %dp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %data = load ptr, ptr %dp
  %dst = getelementptr i8, ptr %data, i64 %len
  %m = call ptr @memcpy(ptr %dst, ptr %src, i64 %n)
  %endp = getelementptr i8, ptr %data, i64 %nlen
  store i8 0, ptr %endp
  store i64 %nlen, ptr %lp
  br label %done
done:
  ret void
}

define internal void @up_rawbuf_append_byte(ptr %buf, i8 %b) {
entry:
  %lp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %len = load i64, ptr %lp
  %nlen = add i64 %len, 1
  %need = add i64 %nlen, 1
  call void @up_rawbuf_ensure(ptr %buf, i64 %need)
  %dp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %data = load ptr, ptr %dp
  %dst = getelementptr i8, ptr %data, i64 %len
  store i8 %b, ptr %dst
  %endp = getelementptr i8, ptr %data, i64 %nlen
  store i8 0, ptr %endp
  store i64 %nlen, ptr %lp
  ret void
}

define internal ptr @up_str_dup_c(ptr %src, i64 %n) {
entry:
  %sz = add i64 %n, 1
  %p = call ptr @malloc(i64 %sz)
  %ok = icmp ne ptr %p, null
  br i1 %ok, label %copy, label %oom
oom:
  call void @up_oom()
  unreachable
copy:
  %has = icmp ugt i64 %n, 0
  br i1 %has, label %do_cp, label %term
do_cp:
  %m = call ptr @memcpy(ptr %p, ptr %src, i64 %n)
  br label %term
term:
  %ep = getelementptr i8, ptr %p, i64 %n
  store i8 0, ptr %ep
  ret ptr %p
}

define internal ptr @up_str_copy_scope(ptr %src, i64 %n) {
entry:
  %p = call ptr @up_str_alloc(i64 %n)
  %has = icmp ugt i64 %n, 0
  br i1 %has, label %do_cp, label %term
do_cp:
  %m = call ptr @memcpy(ptr %p, ptr %src, i64 %n)
  br label %term
term:
  %ep = getelementptr i8, ptr %p, i64 %n
  store i8 0, ptr %ep
  ret ptr %p
}

; =====================================================================
; 1. Rich string methods
; =====================================================================
define internal i1 @up_str_contains(ptr %s, ptr %sub) inlinehint {
entry:
  %found = call ptr @strstr(ptr %s, ptr %sub)
  %ok = icmp ne ptr %found, null
  ret i1 %ok
}

define internal i1 @up_str_starts_with_nul_slow(ptr %s, ptr %pre) cold noinline nounwind {
entry:
  %sl = call i64 @up_str_len(ptr %s)
  %pl = call i64 @up_str_len(ptr %pre)
  %too_long = icmp ugt i64 %pl, %sl
  br i1 %too_long, label %ret_f, label %cmp
cmp:
  %c = call i32 @memcmp(ptr %s, ptr %pre, i64 %pl)
  %eq = icmp eq i32 %c, 0
  ret i1 %eq
ret_f:
  ret i1 false
}

define internal i1 @up_str_starts_with(ptr %s, ptr %pre) alwaysinline nounwind {
entry:
  %hn = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %has_nul = icmp ne i8 %hn, 0
  %slow = call i1 @llvm.expect.i1(i1 %has_nul, i1 false)
  br i1 %slow, label %nul_path, label %fast_loop
nul_path:
  %nr = call i1 @up_str_starts_with_nul_slow(ptr %s, ptr %pre)
  ret i1 %nr
fast_loop:
  %sp = phi ptr [ %s, %entry ], [ %sp_n, %step ]
  %pp = phi ptr [ %pre, %entry ], [ %pp_n, %step ]
  %pc = load i8, ptr %pp
  %pdone = icmp eq i8 %pc, 0
  br i1 %pdone, label %ret_t, label %cmp_c
cmp_c:
  %sc = load i8, ptr %sp
  %eq = icmp eq i8 %sc, %pc
  br i1 %eq, label %step, label %ret_f
step:
  %sp_n = getelementptr i8, ptr %sp, i64 1
  %pp_n = getelementptr i8, ptr %pp, i64 1
  br label %fast_loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_str_ends_with(ptr %s, ptr %suf) inlinehint {
entry:
  %sl = call i64 @up_str_len_fast(ptr %s)
  %pl = call i64 @up_str_len_fast(ptr %suf)
  %too_long = icmp ugt i64 %pl, %sl
  br i1 %too_long, label %ret_f, label %cmp
cmp:
  %off = sub i64 %sl, %pl
  %tail = getelementptr i8, ptr %s, i64 %off
  %c = call i32 @memcmp(ptr %tail, ptr %suf, i64 %pl)
  %eq = icmp eq i32 %c, 0
  ret i1 %eq
ret_f:
  ret i1 false
}

define internal i64 @up_str_index_of(ptr %s, ptr %sub) inlinehint {
entry:
  %found = call ptr @strstr(ptr %s, ptr %sub)
  %null = icmp eq ptr %found, null
  br i1 %null, label %not_found, label %calc
calc:
  %a = ptrtoint ptr %found to i64
  %b = ptrtoint ptr %s to i64
  %diff = sub i64 %a, %b
  ret i64 %diff
not_found:
  ret i64 -1
}

define internal ptr @up_str_slice(ptr %s, i64 %start_in, i64 %end_in) {
entry:
  %sl = call i64 @up_str_len(ptr %s)
  %s_neg = icmp slt i64 %start_in, 0
  %st0 = select i1 %s_neg, i64 0, i64 %start_in
  %s_gt = icmp sgt i64 %st0, %sl
  %st = select i1 %s_gt, i64 %sl, i64 %st0
  %e_neg = icmp slt i64 %end_in, 0
  %en0 = select i1 %e_neg, i64 0, i64 %end_in
  %e_gt = icmp sgt i64 %en0, %sl
  %en = select i1 %e_gt, i64 %sl, i64 %en0
  %empty = icmp sge i64 %st, %en
  br i1 %empty, label %ret_empty, label %copy
ret_empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
copy:
  %n = sub i64 %en, %st
  %src = getelementptr i8, ptr %s, i64 %st
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
}

define internal i1 @up_is_space(i8 %c) alwaysinline nounwind {
entry:
  %c1 = icmp eq i8 %c, 32
  %c2 = icmp eq i8 %c, 9
  %c3 = icmp eq i8 %c, 10
  %c4 = icmp eq i8 %c, 13
  %a = or i1 %c1, %c2
  %b = or i1 %c3, %c4
  %r = or i1 %a, %b
  ret i1 %r
}

define internal ptr @up_str_trim(ptr %s) {
entry:
  %sl = call i64 @up_str_len_fast(ptr %s)
  br label %l_loop
l_loop:
  %lo = phi i64 [ 0, %entry ], [ %lo_n, %l_step ]
  %l_done = icmp uge i64 %lo, %sl
  br i1 %l_done, label %r_init, label %l_chk
l_chk:
  %lp = getelementptr i8, ptr %s, i64 %lo
  %lc = load i8, ptr %lp
  %ls = call i1 @up_is_space(i8 %lc)
  br i1 %ls, label %l_step, label %r_init
l_step:
  %lo_n = add i64 %lo, 1
  br label %l_loop
r_init:
  br label %r_loop
r_loop:
  %hi = phi i64 [ %sl, %r_init ], [ %hi_n, %r_step ]
  %r_done = icmp ule i64 %hi, %lo
  br i1 %r_done, label %finish, label %r_chk
r_chk:
  %hi_m1 = sub i64 %hi, 1
  %rp = getelementptr i8, ptr %s, i64 %hi_m1
  %rc = load i8, ptr %rp
  %rs = call i1 @up_is_space(i8 %rc)
  br i1 %rs, label %r_step, label %finish
r_step:
  %hi_n = sub i64 %hi, 1
  br label %r_loop
finish:
  %n = sub i64 %hi, %lo
  %src = getelementptr i8, ptr %s, i64 %lo
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
}

define internal ptr @up_str_replace(ptr %s, ptr %old, ptr %new_s) {
entry:
  %ol = call i64 @strlen(ptr %old)
  %nl = call i64 @strlen(ptr %new_s)
  %oz = icmp eq i64 %ol, 0
  br i1 %oz, label %copy_all, label %init_buf
copy_all:
  %sl0 = call i64 @strlen(ptr %s)
  %c0 = call ptr @up_str_copy_scope(ptr %s, i64 %sl0)
  ret ptr %c0
init_buf:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  br label %loop
loop:
  %cur = phi ptr [ %s, %init_buf ], [ %next_cur, %matched ]
  %hit = call ptr @strstr(ptr %cur, ptr %old)
  %done = icmp eq ptr %hit, null
  br i1 %done, label %tail, label %matched
matched:
  %ha = ptrtoint ptr %hit to i64
  %ca = ptrtoint ptr %cur to i64
  %prefix_len = sub i64 %ha, %ca
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %cur, i64 %prefix_len)
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %new_s, i64 %nl)
  %next_cur = getelementptr i8, ptr %hit, i64 %ol
  br label %loop
tail:
  %rem = call i64 @strlen(ptr %cur)
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %cur, i64 %rem)
  %data = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has_d = icmp ne ptr %data, null
  %srcp = select i1 %has_d, ptr %data, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %srcp, i64 %len)
  call void @free(ptr %data)
  ret ptr %out
}

define internal i64 @up_str_split(ptr %s, ptr %sep) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %sepl = call i64 @strlen(ptr %sep)
  %sepz = icmp eq i64 %sepl, 0
  br i1 %sepz, label %push_whole, label %loop
push_whole:
  %sl0 = call i64 @strlen(ptr %s)
  %whole = call ptr @up_str_copy_scope(ptr %s, i64 %sl0)
  %slot0 = call ptr @up_list_push_slot(i64 %h, i32 0, i32 0)
  store ptr %whole, ptr %slot0
  ret i64 %h
loop:
  %cur = phi ptr [ %s, %entry ], [ %next_cur, %matched ]
  %hit = call ptr @strstr(ptr %cur, ptr %sep)
  %done = icmp eq ptr %hit, null
  br i1 %done, label %tail, label %matched
matched:
  %ha = ptrtoint ptr %hit to i64
  %ca = ptrtoint ptr %cur to i64
  %plen = sub i64 %ha, %ca
  %part = call ptr @up_str_copy_scope(ptr %cur, i64 %plen)
  %slot = call ptr @up_list_push_slot(i64 %h, i32 0, i32 0)
  store ptr %part, ptr %slot
  %next_cur = getelementptr i8, ptr %hit, i64 %sepl
  br label %loop
tail:
  %rlen = call i64 @strlen(ptr %cur)
  %last = call ptr @up_str_copy_scope(ptr %cur, i64 %rlen)
  %lslot = call ptr @up_list_push_slot(i64 %h, i32 0, i32 0)
  store ptr %last, ptr %lslot
  ret i64 %h
}

define internal ptr @up_str_to_upper(ptr %s) {
entry:
  %n = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_alloc(i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %finish, label %body
body:
  %sp = getelementptr i8, ptr %s, i64 %i
  %c = load i8, ptr %sp
  %ge_a = icmp uge i8 %c, 97
  %le_z = icmp ule i8 %c, 122
  %is_lo = and i1 %ge_a, %le_z
  %up = sub i8 %c, 32
  %nc = select i1 %is_lo, i8 %up, i8 %c
  %dp = getelementptr i8, ptr %out, i64 %i
  store i8 %nc, ptr %dp
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %ep = getelementptr i8, ptr %out, i64 %n
  store i8 0, ptr %ep
  ret ptr %out
}

define internal ptr @up_str_to_lower(ptr %s) {
entry:
  %n = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_alloc(i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %finish, label %body
body:
  %sp = getelementptr i8, ptr %s, i64 %i
  %c = load i8, ptr %sp
  %ge_a = icmp uge i8 %c, 65
  %le_z = icmp ule i8 %c, 90
  %is_up = and i1 %ge_a, %le_z
  %lo = add i8 %c, 32
  %nc = select i1 %is_up, i8 %lo, i8 %c
  %dp = getelementptr i8, ptr %out, i64 %i
  store i8 %nc, ptr %dp
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %ep = getelementptr i8, ptr %out, i64 %n
  store i8 0, ptr %ep
  ret ptr %out
}

define internal i64 @up_str_to_int(ptr %s) inlinehint {
entry:
  %v = call i64 @strtoll(ptr %s, ptr null, i32 10)
  ret i64 %v
}

define internal double @up_str_to_float(ptr %s) inlinehint {
entry:
  %v = call double @strtod(ptr %s, ptr null)
  ret double %v
}

define internal i64 @up_str_try_int(ptr %s, ptr %out_ok) {
entry:
  %null = icmp eq ptr %s, null
  br i1 %null, label %fail, label %skip_ws
skip_ws:
  %p0 = phi ptr [ %s, %entry ], [ %p0_n, %skip_ws_step ]
  %c0 = load i8, ptr %p0
  %sp0 = call i1 @up_is_space(i8 %c0)
  br i1 %sp0, label %skip_ws_step, label %chk_sign
skip_ws_step:
  %p0_n = getelementptr i8, ptr %p0, i64 1
  br label %skip_ws
chk_sign:
  %is_neg = icmp eq i8 %c0, 45
  %is_pos = icmp eq i8 %c0, 43
  %has_sign = or i1 %is_neg, %is_pos
  %p_after = getelementptr i8, ptr %p0, i64 1
  %p_dig0 = select i1 %has_sign, ptr %p_after, ptr %p0
  %c_first = load i8, ptr %p_dig0
  %fd_lo = icmp uge i8 %c_first, 48
  %fd_hi = icmp ule i8 %c_first, 57
  %is_fd = and i1 %fd_lo, %fd_hi
  br i1 %is_fd, label %dig_loop, label %fail
dig_loop:
  %pd = phi ptr [ %p_dig0, %chk_sign ], [ %pd_n, %dig_ok ]
  %acc = phi i64 [ 0, %chk_sign ], [ %acc_n, %dig_ok ]
  %cd = load i8, ptr %pd
  %d_lo = icmp uge i8 %cd, 48
  %d_hi = icmp ule i8 %cd, 57
  %is_d = and i1 %d_lo, %d_hi
  br i1 %is_d, label %dig_acc, label %ws_loop
dig_acc:
  %dv8 = sub i8 %cd, 48
  %dv = zext i8 %dv8 to i64
  %ov_m = icmp ugt i64 %acc, 922337203685477580
  br i1 %ov_m, label %fail, label %dig_mul
dig_mul:
  %acc10 = mul i64 %acc, 10
  %lim = select i1 %is_neg, i64 9223372036854775808, i64 9223372036854775807
  %rem = sub i64 %lim, %acc10
  %ov_a = icmp ugt i64 %dv, %rem
  br i1 %ov_a, label %fail, label %dig_ok
dig_ok:
  %acc_n = add i64 %acc10, %dv
  %pd_n = getelementptr i8, ptr %pd, i64 1
  br label %dig_loop
ws_loop:
  %p = phi ptr [ %pd, %dig_loop ], [ %pn, %ws_step ]
  %c = load i8, ptr %p
  %is0 = icmp eq i8 %c, 0
  br i1 %is0, label %ok, label %chk_sp
chk_sp:
  %sp = call i1 @up_is_space(i8 %c)
  br i1 %sp, label %ws_step, label %fail
ws_step:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %ws_loop
ok:
  %neg_v = sub i64 0, %acc
  %res = select i1 %is_neg, i64 %neg_v, i64 %acc
  store i1 true, ptr %out_ok
  ret i64 %res
fail:
  store i1 false, ptr %out_ok
  ret i64 0
}

define internal i64 @up_str_try_uint64(ptr %s, ptr %out_ok) {
entry:
  %null = icmp eq ptr %s, null
  br i1 %null, label %fail, label %skip_ws
skip_ws:
  %p0 = phi ptr [ %s, %entry ], [ %p0_n, %skip_ws_step ]
  %c0 = load i8, ptr %p0
  %sp0 = call i1 @up_is_space(i8 %c0)
  br i1 %sp0, label %skip_ws_step, label %chk_sign
skip_ws_step:
  %p0_n = getelementptr i8, ptr %p0, i64 1
  br label %skip_ws
chk_sign:
  %is_pos = icmp eq i8 %c0, 43
  %p_after = getelementptr i8, ptr %p0, i64 1
  %p_dig0 = select i1 %is_pos, ptr %p_after, ptr %p0
  %c_first = load i8, ptr %p_dig0
  %fd_lo = icmp uge i8 %c_first, 48
  %fd_hi = icmp ule i8 %c_first, 57
  %is_fd = and i1 %fd_lo, %fd_hi
  br i1 %is_fd, label %dig_loop, label %fail
dig_loop:
  %pd = phi ptr [ %p_dig0, %chk_sign ], [ %pd_n, %dig_ok ]
  %acc = phi i64 [ 0, %chk_sign ], [ %acc_n, %dig_ok ]
  %cd = load i8, ptr %pd
  %d_lo = icmp uge i8 %cd, 48
  %d_hi = icmp ule i8 %cd, 57
  %is_d = and i1 %d_lo, %d_hi
  br i1 %is_d, label %dig_acc, label %ws_loop
dig_acc:
  %dv8 = sub i8 %cd, 48
  %dv = zext i8 %dv8 to i64
  %ov_m = icmp ugt i64 %acc, 1844674407370955161
  br i1 %ov_m, label %fail, label %dig_mul
dig_mul:
  %acc10 = mul i64 %acc, 10
  %rem = sub i64 -1, %acc10
  %ov_a = icmp ugt i64 %dv, %rem
  br i1 %ov_a, label %fail, label %dig_ok
dig_ok:
  %acc_n = add i64 %acc10, %dv
  %pd_n = getelementptr i8, ptr %pd, i64 1
  br label %dig_loop
ws_loop:
  %p = phi ptr [ %pd, %dig_loop ], [ %pn, %ws_step ]
  %c = load i8, ptr %p
  %is0 = icmp eq i8 %c, 0
  br i1 %is0, label %ok, label %chk_sp
chk_sp:
  %sp = call i1 @up_is_space(i8 %c)
  br i1 %sp, label %ws_step, label %fail
ws_step:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %ws_loop
ok:
  store i1 true, ptr %out_ok
  ret i64 %acc
fail:
  store i1 false, ptr %out_ok
  ret i64 0
}

define internal double @up_str_try_float(ptr %s, ptr %out_ok) {
entry:
  %null = icmp eq ptr %s, null
  br i1 %null, label %fail, label %parse
parse:
  %ep = alloca ptr, align 8
  store ptr null, ptr %ep, align 8
  %v = call double @strtod(ptr %s, ptr %ep)
  %end = load ptr, ptr %ep, align 8
  %no_adv = icmp eq ptr %end, %s
  br i1 %no_adv, label %fail, label %chk_fin
chk_fin:
  %fdiff = fsub double %v, %v
  %isfin = fcmp oeq double %fdiff, 0.0
  br i1 %isfin, label %ws_loop, label %fail
ws_loop:
  %p = phi ptr [ %end, %chk_fin ], [ %pn, %ws_step ]
  %c = load i8, ptr %p
  %is0 = icmp eq i8 %c, 0
  br i1 %is0, label %ok, label %chk_sp
chk_sp:
  %sp = call i1 @up_is_space(i8 %c)
  br i1 %sp, label %ws_step, label %fail
ws_step:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %ws_loop
ok:
  store i1 true, ptr %out_ok
  ret double %v
fail:
  store i1 false, ptr %out_ok
  ret double 0.0
}

define internal ptr @up_str_trim_start(ptr %s) {
entry:
  %sl = call i64 @strlen(ptr %s)
  br label %l_loop
l_loop:
  %lo = phi i64 [ 0, %entry ], [ %lo_n, %l_step ]
  %l_done = icmp uge i64 %lo, %sl
  br i1 %l_done, label %finish, label %l_chk
l_chk:
  %lp = getelementptr i8, ptr %s, i64 %lo
  %lc = load i8, ptr %lp
  %ls = call i1 @up_is_space(i8 %lc)
  br i1 %ls, label %l_step, label %finish
l_step:
  %lo_n = add i64 %lo, 1
  br label %l_loop
finish:
  %n = sub i64 %sl, %lo
  %src = getelementptr i8, ptr %s, i64 %lo
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
}

define internal ptr @up_str_trim_end(ptr %s) {
entry:
  %sl = call i64 @strlen(ptr %s)
  br label %r_loop
r_loop:
  %hi = phi i64 [ %sl, %entry ], [ %hi_n, %r_step ]
  %r_done = icmp eq i64 %hi, 0
  br i1 %r_done, label %finish, label %r_chk
r_chk:
  %hi_m1 = sub i64 %hi, 1
  %rp = getelementptr i8, ptr %s, i64 %hi_m1
  %rc = load i8, ptr %rp
  %rs = call i1 @up_is_space(i8 %rc)
  br i1 %rs, label %r_step, label %finish
r_step:
  %hi_n = sub i64 %hi, 1
  br label %r_loop
finish:
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %hi)
  ret ptr %out
}

define internal i64 @up_str_last_index_of(ptr %s, ptr %sub) {
entry:
  %sl = call i64 @strlen(ptr %s)
  %nl = call i64 @strlen(ptr %sub)
  %nz = icmp eq i64 %nl, 0
  br i1 %nz, label %ret_sl, label %chk_len
ret_sl:
  ret i64 %sl
chk_len:
  %too_big = icmp ugt i64 %nl, %sl
  br i1 %too_big, label %not_found, label %init
init:
  %start = sub i64 %sl, %nl
  br label %loop
loop:
  %i = phi i64 [ %start, %init ], [ %i_dec, %dec ]
  %p = getelementptr i8, ptr %s, i64 %i
  %c = call i32 @memcmp(ptr %p, ptr %sub, i64 %nl)
  %eq = icmp eq i32 %c, 0
  br i1 %eq, label %found, label %step
step:
  %is0 = icmp eq i64 %i, 0
  br i1 %is0, label %not_found, label %dec
dec:
  %i_dec = sub i64 %i, 1
  br label %loop
found:
  ret i64 %i
not_found:
  ret i64 -1
}

define internal ptr @up_str_strip_prefix(ptr %s, ptr %pre) {
entry:
  %ok = call i1 @up_str_starts_with(ptr %s, ptr %pre)
  %sl = call i64 @strlen(ptr %s)
  br i1 %ok, label %strip, label %keep
strip:
  %pl = call i64 @strlen(ptr %pre)
  %rem = sub i64 %sl, %pl
  %p = getelementptr i8, ptr %s, i64 %pl
  %out = call ptr @up_str_copy_scope(ptr %p, i64 %rem)
  ret ptr %out
keep:
  %cp = call ptr @up_str_copy_scope(ptr %s, i64 %sl)
  ret ptr %cp
}

define internal ptr @up_str_strip_suffix(ptr %s, ptr %suf) {
entry:
  %ok = call i1 @up_str_ends_with(ptr %s, ptr %suf)
  %sl = call i64 @strlen(ptr %s)
  br i1 %ok, label %strip, label %keep
strip:
  %pl = call i64 @strlen(ptr %suf)
  %rem = sub i64 %sl, %pl
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %rem)
  ret ptr %out
keep:
  %cp = call ptr @up_str_copy_scope(ptr %s, i64 %sl)
  ret ptr %cp
}

define internal i64 @up_str_lines(ptr %s) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %sl = call i64 @strlen(ptr %s)
  %emp = icmp eq i64 %sl, 0
  br i1 %emp, label %done, label %loop
loop:
  %pos = phi i64 [ 0, %entry ], [ %next_pos, %next_line ]
  %at_end = icmp uge i64 %pos, %sl
  br i1 %at_end, label %done, label %scan
scan:
  %i = phi i64 [ %pos, %loop ], [ %i_n, %scan_step ]
  %s_end = icmp uge i64 %i, %sl
  br i1 %s_end, label %emit_line, label %chk_nl
chk_nl:
  %cp = getelementptr i8, ptr %s, i64 %i
  %ch = load i8, ptr %cp
  %is_nl = icmp eq i8 %ch, 10
  br i1 %is_nl, label %emit_line, label %scan_step
scan_step:
  %i_n = add i64 %i, 1
  br label %scan
emit_line:
  %has_cr_chk = icmp ugt i64 %i, %pos
  br i1 %has_cr_chk, label %chk_cr, label %push_line
chk_cr:
  %im1 = sub i64 %i, 1
  %crp = getelementptr i8, ptr %s, i64 %im1
  %crc = load i8, ptr %crp
  %is_cr = icmp eq i8 %crc, 13
  %end_adj = select i1 %is_cr, i64 %im1, i64 %i
  br label %push_line
push_line:
  %line_end = phi i64 [ %i, %emit_line ], [ %end_adj, %chk_cr ]
  %llen = sub i64 %line_end, %pos
  %lsrc = getelementptr i8, ptr %s, i64 %pos
  %lstr = call ptr @up_str_copy_scope(ptr %lsrc, i64 %llen)
  %slot = call ptr @up_list_push_slot(i64 %h, i32 0, i32 0)
  store ptr %lstr, ptr %slot
  br label %next_line
next_line:
  %next_pos = add i64 %i, 1
  br label %loop
done:
  ret i64 %h
}

define internal i64 @up_str_chars(ptr %s) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %sl = call i64 @strlen(ptr %s)
  br label %loop
loop:
  %pos = phi i64 [ 0, %entry ], [ %next_pos, %emit ]
  %done = icmp uge i64 %pos, %sl
  br i1 %done, label %ret, label %body
body:
  %p = getelementptr i8, ptr %s, i64 %pos
  %b0 = load i8, ptr %p
  %u0 = zext i8 %b0 to i64
  %is1 = icmp ult i64 %u0, 128
  %m2 = and i64 %u0, 224
  %is2 = icmp eq i64 %m2, 192
  %m3 = and i64 %u0, 240
  %is3 = icmp eq i64 %m3, 224
  %m4 = and i64 %u0, 248
  %is4 = icmp eq i64 %m4, 240
  %w4 = select i1 %is4, i64 4, i64 1
  %w3 = select i1 %is3, i64 3, i64 %w4
  %w2 = select i1 %is2, i64 2, i64 %w3
  %w0 = select i1 %is1, i64 1, i64 %w2
  %rem = sub i64 %sl, %pos
  %clamp = icmp ugt i64 %w0, %rem
  %w = select i1 %clamp, i64 %rem, i64 %w0
  br label %emit
emit:
  %cs = call ptr @up_str_copy_scope(ptr %p, i64 %w)
  %slot = call ptr @up_list_push_slot(i64 %h, i32 0, i32 0)
  store ptr %cs, ptr %slot
  %next_pos = add i64 %pos, %w
  br label %loop
ret:
  ret i64 %h
}

; =====================================================================
; 2. CancelToken & FlowGroup (channel-propagated multi-upflow orchestration)
; =====================================================================
define internal void @up_cancel_deinit(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %tok = load ptr, ptr %box
  %isnull = icmp eq ptr %tok, null
  br i1 %isnull, label %done, label %dec
dec:
  %rcp = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 2
  %old = atomicrmw sub ptr %rcp, i64 1 acq_rel
  %last = icmp eq i64 %old, 1
  br i1 %last, label %free_tok, label %done
free_tok:
  call void @free(ptr %tok)
  br label %done
done:
  ret void
}

define internal i64 @up_cancel_new() {
entry:
  %p = call ptr @calloc(i64 1, i64 24)
  %p0 = getelementptr %UpCancelToken, ptr %p, i32 0, i32 0
  %p1 = getelementptr %UpCancelToken, ptr %p, i32 0, i32 1
  %p2 = getelementptr %UpCancelToken, ptr %p, i32 0, i32 2
  store atomic i64 0, ptr %p0 seq_cst, align 8
  store atomic i64 0, ptr %p1 seq_cst, align 8
  store atomic i64 1, ptr %p2 release, align 8
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483631, ptr @.std_type_cancel, i64 8, ptr @up_cancel_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  store ptr %p, ptr %box
  ret i64 %h
}

define internal ptr @up_cancel_export_raw(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %tok = load ptr, ptr %box
  %rcp = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 2
  %old = atomicrmw add ptr %rcp, i64 1 monotonic
  ret ptr %tok
}

define internal i64 @up_cancel_import_raw(ptr %tok) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483631, ptr @.std_type_cancel, i64 8, ptr @up_cancel_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  store ptr %tok, ptr %box
  ret i64 %h
}

define internal i64 @up_cancel_trigger(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %tok = load ptr, ptr %box
  %p0 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 0
  store atomic i64 1, ptr %p0 seq_cst, align 8
  ret i64 %h
}

define internal i64 @up_cancel_after_ms(i64 %h, i64 %ms) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %tok = load ptr, ptr %box
  %now = call i64 @up_clock_ms()
  %neg = icmp sle i64 %ms, 0
  br i1 %neg, label %set_now, label %chk_ov
set_now:
  %p1z = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 1
  store atomic i64 %now, ptr %p1z seq_cst, align 8
  ret i64 %h
chk_ov:
  %rem = sub i64 9223372036854775807, %now
  %ov = icmp sgt i64 %ms, %rem
  %sum = add i64 %now, %ms
  %dl = select i1 %ov, i64 9223372036854775807, i64 %sum
  %p1 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 1
  store atomic i64 %dl, ptr %p1 seq_cst, align 8
  ret i64 %h
}

define internal i1 @up_cancel_is_cancelled(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %tok = load ptr, ptr %box
  %p0 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 0
  %v = load atomic i64, ptr %p0 seq_cst, align 8
  %c = icmp ne i64 %v, 0
  br i1 %c, label %ret_true, label %chk_dl
chk_dl:
  %p1 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 1
  %dl = load atomic i64, ptr %p1 seq_cst, align 8
  %has_dl = icmp sgt i64 %dl, 0
  br i1 %has_dl, label %chk_now, label %ret_false
chk_now:
  %now = call i64 @up_clock_ms()
  %expired = icmp sge i64 %now, %dl
  br i1 %expired, label %mark_exp, label %ret_false
mark_exp:
  store atomic i64 1, ptr %p0 seq_cst, align 8
  br label %ret_true
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

define internal void @up_fgroup_visit(ptr %pay, ptr %hcb, ptr %scb, ptr %ctx) {
entry:
  %tkp = getelementptr %UpFlowGroup, ptr %pay, i32 0, i32 3
  %tok = load i64, ptr %tkp
  call void %hcb(i64 %tok, ptr %ctx)
  ret void
}

define internal void @up_fgroup_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %tp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %arr = load ptr, ptr %tp
  call void @free(ptr %arr)
  store ptr null, ptr %tp
  ret void
}

define internal i64 @up_fgroup_new() {
entry:
  %tok = call i64 @up_cancel_new()
  call void @up_mark_shared(i64 %tok)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483630, ptr @.std_type_fgroup, i64 32, ptr @up_fgroup_deinit, ptr @up_fgroup_visit, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %p0 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %p1 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %p2 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 2
  %p3 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 3
  store ptr null, ptr %p0
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store i64 %tok, ptr %p3
  ret i64 %h
}

define internal i64 @up_fgroup_add(i64 %h, ptr %flow) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ap = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %cp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 2
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %ins
grow:
  %z = icmp eq i64 %cap, 0
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 8, i64 %d
  %bytes = mul i64 %ncap, 8
  %old = load ptr, ptr %ap
  %nb = call ptr @realloc(ptr %old, i64 %bytes)
  %ok = icmp ne ptr %nb, null
  br i1 %ok, label %grow_ok, label %oom
oom:
  call void @up_oom()
  unreachable
grow_ok:
  store ptr %nb, ptr %ap
  store i64 %ncap, ptr %cp
  br label %ins
ins:
  %arr = load ptr, ptr %ap
  %ep = getelementptr ptr, ptr %arr, i64 %len
  store ptr %flow, ptr %ep
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %lp
  ret i64 %h
}

define internal i64 @up_fgroup_wait_all(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ap = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %arr = load ptr, ptr %ap
  %len = load i64, ptr %lp
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %len
  br i1 %done, label %chk_loop, label %body
body:
  %tp = getelementptr ptr, ptr %arr, i64 %i
  %t = load ptr, ptr %tp
  call void @up_task_join_group(ptr %t)
  %i_n = add i64 %i, 1
  br label %loop
chk_loop:
  %j = phi i64 [ 0, %loop ], [ %j_n, %chk_body ]
  %jdone = icmp uge i64 %j, %len
  br i1 %jdone, label %ret, label %chk_body
chk_body:
  %tp2 = getelementptr ptr, ptr %arr, i64 %j
  %t2 = load ptr, ptr %tp2
  call void @up_flow_assert_ok(ptr %t2, i32 0, i32 0)
  %j_n = add i64 %j, 1
  br label %chk_loop
ret:
  ret i64 %h
}

define internal i64 @up_fgroup_wait_any(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ap = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %arr = load ptr, ptr %ap
  %len = load i64, ptr %lp
  %z = icmp eq i64 %len, 0
  br i1 %z, label %ret_none, label %scan_outer
scan_outer:
  br label %scan_loop
scan_loop:
  %i = phi i64 [ 0, %scan_outer ], [ %i_n, %scan_latch ]
  %pending = phi i64 [ 0, %scan_outer ], [ %pend_n, %scan_latch ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %after_scan, label %scan_body
scan_body:
  %tp = getelementptr ptr, ptr %arr, i64 %i
  %t = load ptr, ptr %tp
  %jp = getelementptr %UpTaskBase, ptr %t, i32 0, i32 1
  %j = load i8, ptr %jp
  %is_j1 = icmp eq i8 %j, 1
  %is_j2 = icmp eq i8 %j, 2
  %already = or i1 %is_j1, %is_j2
  %unjoined = xor i1 %already, true
  br i1 %unjoined, label %chk_done, label %scan_skip
chk_done:
  %is_d = call i1 @up_task_is_done(ptr %t)
  br i1 %is_d, label %found, label %still_run
found:
  call void @up_task_join_group(ptr %t)
  call void @up_flow_assert_ok(ptr %t, i32 0, i32 0)
  ret i64 %i
still_run:
  %pend_inc = add i64 %pending, 1
  br label %scan_latch
scan_skip:
  br label %scan_latch
scan_latch:
  %pend_n = phi i64 [ %pend_inc, %still_run ], [ %pending, %scan_skip ]
  %i_n = add i64 %i, 1
  br label %scan_loop
after_scan:
  %none_left = icmp eq i64 %pending, 0
  br i1 %none_left, label %ret_none, label %sleep
sleep:
  %u = call i32 @usleep(i32 200)
  br label %scan_outer
ret_none:
  ret i64 -1
}

define internal i64 @up_fgroup_cancel(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %tkp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 3
  %tok = load i64, ptr %tkp
  %r = call i64 @up_cancel_trigger(i64 %tok)
  ret i64 %h
}

define internal i64 @up_fgroup_token(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %tkp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 3
  %tok = load i64, ptr %tkp
  ret i64 %tok
}

define internal i64 @up_fgroup_chan(i64 %h, i64 %cap) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ch = call i64 @up_chan_new(i64 %cap)
  ret i64 %ch
}

define internal i64 @up_fgroup_count(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %lp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %len = load i64, ptr %lp
  ret i64 %len
}

define internal i64 @up_fgroup_done_count(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ap = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %arr = load ptr, ptr %ap
  %len = load i64, ptr %lp
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %cnt = phi i64 [ 0, %entry ], [ %cnt_n, %body ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %ret, label %body
body:
  %tp = getelementptr ptr, ptr %arr, i64 %i
  %t = load ptr, ptr %tp
  %jp = getelementptr %UpTaskBase, ptr %t, i32 0, i32 1
  %j = load i8, ptr %jp
  %is_j1 = icmp eq i8 %j, 1
  %is_j2 = icmp eq i8 %j, 2
  %is_j = or i1 %is_j1, %is_j2
  %is_d = call i1 @up_task_is_done(ptr %t)
  %fin = or i1 %is_j, %is_d
  %add = zext i1 %fin to i64
  %cnt_n = add i64 %cnt, %add
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %cnt
}

; =====================================================================
; 3. StrBuf (fast O(N) mutable string builder)
; =====================================================================
define internal void @up_strbuf_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %dp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  call void @free(ptr %d)
  store ptr null, ptr %dp
  ret void
}

define internal i64 @up_strbuf_new() {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483629, ptr @.std_type_strbuf, i64 24, ptr @up_strbuf_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %mem = call ptr @malloc(i64 64)
  store i8 0, ptr %mem
  %p0 = getelementptr %UpStrBuf, ptr %p, i32 0, i32 0
  %p1 = getelementptr %UpStrBuf, ptr %p, i32 0, i32 1
  %p2 = getelementptr %UpStrBuf, ptr %p, i32 0, i32 2
  store ptr %mem, ptr %p0
  store i64 0, ptr %p1
  store i64 64, ptr %p2
  ret i64 %h
}

define internal i64 @up_strbuf_append(i64 %h, ptr %s) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %n = call i64 @up_str_len_fast(ptr %s)
  call void @up_rawbuf_append_bytes(ptr %p, ptr %s, i64 %n)
  ret i64 %h
}

define internal i64 @up_strbuf_append_span(i64 %h, %UpSpan %sp) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %base = extractvalue %UpSpan %sp, 0
  %n = extractvalue %UpSpan %sp, 1
  call void @up_rawbuf_append_bytes(ptr %p, ptr %base, i64 %n)
  ret i64 %h
}

define internal i64 @up_strbuf_append_line(i64 %h, ptr %s) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %n = call i64 @up_str_len_fast(ptr %s)
  call void @up_rawbuf_append_bytes(ptr %p, ptr %s, i64 %n)
  call void @up_rawbuf_append_byte(ptr %p, i8 10)
  ret i64 %h
}

define internal i64 @up_strbuf_append_int(i64 %h, i64 %v) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %tmp = alloca [32 x i8], align 1
  %n32 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %tmp, i64 32, ptr @.rt_fmt_i64, i64 %v)
  %n = sext i32 %n32 to i64
  call void @up_rawbuf_append_bytes(ptr %p, ptr %tmp, i64 %n)
  ret i64 %h
}

define internal i64 @up_strbuf_append_float(i64 %h, double %v, i64 %prec_in) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %tmp = alloca [64 x i8], align 1
  %is_def = icmp slt i64 %prec_in, 0
  br i1 %is_def, label %fmt_def, label %fmt_prec
fmt_def:
  %nd = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %tmp, i64 64, ptr @.rt_fmt_f64, double %v)
  %okd = icmp sgt i32 %nd, 0
  br i1 %okd, label %app_def, label %done
app_def:
  %overd = icmp sgt i32 %nd, 63
  %cld = select i1 %overd, i32 63, i32 %nd
  %nd64 = sext i32 %cld to i64
  call void @up_rawbuf_append_bytes(ptr %p, ptr %tmp, i64 %nd64)
  br label %done
fmt_prec:
  %gt20 = icmp sgt i64 %prec_in, 20
  %p1 = select i1 %gt20, i64 20, i64 %prec_in
  %pr32 = trunc i64 %p1 to i32
  %n32 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %tmp, i64 64, ptr @.rt_fmt_fprec, i32 %pr32, double %v)
  %ok = icmp sgt i32 %n32, 0
  br i1 %ok, label %chk_fit, label %done
chk_fit:
  %fits = icmp slt i32 %n32, 64
  br i1 %fits, label %app_stack, label %app_heap
app_stack:
  %n = sext i32 %n32 to i64
  call void @up_rawbuf_append_bytes(ptr %p, ptr %tmp, i64 %n)
  br label %done
app_heap:
  %need = sext i32 %n32 to i64
  %cap = add i64 %need, 1
  %dyn = call ptr @malloc(i64 %cap)
  %dyn_null = icmp eq ptr %dyn, null
  br i1 %dyn_null, label %done, label %do_heap
do_heap:
  %n32b = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %dyn, i64 %cap, ptr @.rt_fmt_fprec, i32 %pr32, double %v)
  %okb = icmp sgt i32 %n32b, 0
  br i1 %okb, label %do_heap_app, label %do_heap_free
do_heap_app:
  %nb = sext i32 %n32b to i64
  %nb_ov = icmp sgt i64 %nb, %need
  %nb_cl = select i1 %nb_ov, i64 %need, i64 %nb
  call void @up_rawbuf_append_bytes(ptr %p, ptr %dyn, i64 %nb_cl)
  br label %do_heap_free
do_heap_free:
  call void @free(ptr %dyn)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_strbuf_append_byte(i64 %h, i8 %b) {
entry:
  %is0 = icmp eq i8 %b, 0
  br i1 %is0, label %mark_nul, label %do_app
mark_nul:
  store atomic i8 1, ptr @up_g_has_nul_str monotonic, align 1
  br label %do_app
do_app:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  call void @up_rawbuf_append_byte(ptr %p, i8 %b)
  ret i64 %h
}

define internal i64 @up_strbuf_len(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %lp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 1
  %len = load i64, ptr %lp
  ret i64 %len
}

define internal i64 @up_strbuf_clear(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %dp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 1
  store i64 0, ptr %lp
  %d = load ptr, ptr %dp
  %ok = icmp ne ptr %d, null
  br i1 %ok, label %z, label %ret
z:
  store i8 0, ptr %d
  br label %ret
ret:
  ret i64 %h
}

define internal ptr @up_strbuf_str(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483629, i32 0, i32 0)
  %dp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 0
  %lp = getelementptr %UpStrBuf, ptr %p, i32 0, i32 1
  %d = load ptr, ptr %dp
  %len = load i64, ptr %lp
  %out = call ptr @up_str_copy_scope(ptr %d, i64 %len)
  ret ptr %out
}

; =====================================================================
; 4. Map (fast FNV-1a open-addressed string->string hash table)
; =====================================================================
define internal i64 @up_fnv1a_nul_slow(ptr %s) cold noinline nounwind {
entry:
  %n = call i64 @up_str_len(ptr %s)
  br label %nloop
nloop:
  %ni = phi i64 [ 0, %entry ], [ %ni_n, %nstep ]
  %nh = phi i64 [ -3750763034362895579, %entry ], [ %nh_n, %nstep ]
  %ndone = icmp uge i64 %ni, %n
  br i1 %ndone, label %nret, label %nstep
nstep:
  %np = getelementptr i8, ptr %s, i64 %ni
  %nc = load i8, ptr %np
  %nc64 = zext i8 %nc to i64
  %nx = xor i64 %nh, %nc64
  %nh_n = mul i64 %nx, 1099511628211
  %ni_n = add i64 %ni, 1
  br label %nloop
nret:
  ret i64 %nh
}

define internal i64 @up_fnv1a(ptr %s) alwaysinline nounwind {
entry:
  %has_nul = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %is_nul = icmp ne i8 %has_nul, 0
  %slow = call i1 @llvm.expect.i1(i1 %is_nul, i1 false)
  br i1 %slow, label %nul_path, label %loop
nul_path:
  %nr = call i64 @up_fnv1a_nul_slow(ptr %s)
  ret i64 %nr
loop:
  %p = phi ptr [ %s, %entry ], [ %pn, %step ]
  %h = phi i64 [ -3750763034362895579, %entry ], [ %hn, %step ]
  %c = load i8, ptr %p
  %done = icmp eq i8 %c, 0
  br i1 %done, label %ret, label %step
step:
  %c64 = zext i8 %c to i64
  %x = xor i64 %h, %c64
  %hn = mul i64 %x, 1099511628211
  %pn = getelementptr i8, ptr %p, i64 1
  br label %loop
ret:
  ret i64 %h
}

define internal void @up_map_deinit(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %ep = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %has = icmp ne ptr %entries, null
  br i1 %has, label %loop, label %done
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %free_arr, label %body
body:
  %ent = getelementptr %UpMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %free_kv, label %latch
free_kv:
  %kp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 1
  %k = load ptr, ptr %kp
  %v = load ptr, ptr %vp
  call void @free(ptr %k)
  call void @free(ptr %v)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
free_arr:
  call void @free(ptr %entries)
  store ptr null, ptr %ep
  br label %done
done:
  ret void
}

define internal i64 @up_map_new() {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483628, ptr @.std_type_map, i64 32, ptr @up_map_deinit, ptr null, i32 0, i32 0)
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %esz_p = getelementptr %UpMapEntry, ptr null, i32 1
  %esz = ptrtoint ptr %esz_p to i64
  %entries = call ptr @calloc(i64 16, i64 %esz)
  %p0 = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %p1 = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %p2 = getelementptr %UpMap, ptr %m, i32 0, i32 2
  %p3 = getelementptr %UpMap, ptr %m, i32 0, i32 3
  store ptr %entries, ptr %p0
  store i64 16, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  ret i64 %h
}

define internal void @up_map_rehash(ptr %m, i64 %new_cap) {
entry:
  %ep = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %up = getelementptr %UpMap, ptr %m, i32 0, i32 3
  %old_entries = load ptr, ptr %ep
  %old_cap = load i64, ptr %cp
  %esz_p = getelementptr %UpMapEntry, ptr null, i32 1
  %esz = ptrtoint ptr %esz_p to i64
  %new_entries = call ptr @calloc(i64 %new_cap, i64 %esz)
  %mask = sub i64 %new_cap, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %nused = phi i64 [ 0, %entry ], [ %nused_n, %latch ]
  %end = icmp uge i64 %i, %old_cap
  br i1 %end, label %finish, label %body
body:
  %oe = getelementptr %UpMapEntry, ptr %old_entries, i64 %i
  %ostp = getelementptr %UpMapEntry, ptr %oe, i32 0, i32 3
  %ost = load i8, ptr %ostp
  %occ = icmp eq i8 %ost, 1
  br i1 %occ, label %reins_init, label %skip
reins_init:
  %okp = getelementptr %UpMapEntry, ptr %oe, i32 0, i32 0
  %ovp = getelementptr %UpMapEntry, ptr %oe, i32 0, i32 1
  %ohp = getelementptr %UpMapEntry, ptr %oe, i32 0, i32 2
  %ok = load ptr, ptr %okp
  %ov = load ptr, ptr %ovp
  %oh = load i64, ptr %ohp
  %idx0 = and i64 %oh, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %reins_init ], [ %idx_n, %probe_next ]
  %ne = getelementptr %UpMapEntry, ptr %new_entries, i64 %idx
  %nstp = getelementptr %UpMapEntry, ptr %ne, i32 0, i32 3
  %nst = load i8, ptr %nstp
  %empty = icmp eq i8 %nst, 0
  br i1 %empty, label %place, label %probe_next
probe_next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
place:
  %nkp = getelementptr %UpMapEntry, ptr %ne, i32 0, i32 0
  %nvp = getelementptr %UpMapEntry, ptr %ne, i32 0, i32 1
  %nhp = getelementptr %UpMapEntry, ptr %ne, i32 0, i32 2
  store ptr %ok, ptr %nkp
  store ptr %ov, ptr %nvp
  store i64 %oh, ptr %nhp
  store i8 1, ptr %nstp
  %nused_inc = add i64 %nused, 1
  br label %latch
skip:
  br label %latch
latch:
  %nused_n = phi i64 [ %nused_inc, %place ], [ %nused, %skip ]
  %i_n = add i64 %i, 1
  br label %loop
finish:
  call void @free(ptr %old_entries)
  store ptr %new_entries, ptr %ep
  store i64 %new_cap, ptr %cp
  store i64 %nused, ptr %up
  ret void
}

define internal i64 @up_map_set(i64 %h, ptr %key, ptr %val) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %cp = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %up = getelementptr %UpMap, ptr %m, i32 0, i32 3
  %cap0 = load i64, ptr %cp
  %used0 = load i64, ptr %up
  %u1 = add i64 %used0, 1
  %lhs = mul i64 %u1, 10
  %rhs = mul i64 %cap0, 7
  %grow = icmp uge i64 %lhs, %rhs
  br i1 %grow, label %do_rehash, label %ready
do_rehash:
  %ncap = shl i64 %cap0, 1
  call void @up_map_rehash(ptr %m, i64 %ncap)
  br label %ready
ready:
  %ep = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %lp = getelementptr %UpMap, ptr %m, i32 0, i32 2
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %mask = sub i64 %cap, 1
  %hash = call i64 @up_fnv1a(ptr %key)
  %idx0 = and i64 %hash, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %ready ], [ %idx_n, %probe_next ]
  %tomb = phi i64 [ -1, %ready ], [ %tomb_n, %probe_next ]
  %ent = getelementptr %UpMapEntry, ptr %entries, i64 %idx
  %stp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %is_empty = icmp eq i8 %st, 0
  br i1 %is_empty, label %insert_new, label %not_empty
not_empty:
  %is_tomb = icmp eq i8 %st, 2
  br i1 %is_tomb, label %on_tomb, label %chk_key
on_tomb:
  %no_t = icmp eq i64 %tomb, -1
  %tomb_upd = select i1 %no_t, i64 %idx, i64 %tomb
  br label %probe_next
chk_key:
  %hp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 2
  %eh = load i64, ptr %hp
  %heq = icmp eq i64 %eh, %hash
  br i1 %heq, label %chk_str, label %probe_next
chk_str:
  %kp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 0
  %ek = load ptr, ptr %kp
  %scmp = call i32 @strcmp(ptr %ek, ptr %key)
  %seq = icmp eq i32 %scmp, 0
  br i1 %seq, label %update_existing, label %probe_next
probe_next:
  %tomb_n = phi i64 [ %tomb_upd, %on_tomb ], [ %tomb, %chk_key ], [ %tomb, %chk_str ]
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
update_existing:
  %vp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 1
  %oldv = load ptr, ptr %vp
  call void @free(ptr %oldv)
  %vl = call i64 @strlen(ptr %val)
  %nv = call ptr @up_str_dup_c(ptr %val, i64 %vl)
  store ptr %nv, ptr %vp
  ret i64 %h
insert_new:
  %use_tomb = icmp ne i64 %tomb, -1
  %slot_idx = select i1 %use_tomb, i64 %tomb, i64 %idx
  %dst = getelementptr %UpMapEntry, ptr %entries, i64 %slot_idx
  %kl = call i64 @strlen(ptr %key)
  %vl2 = call i64 @strlen(ptr %val)
  %nk = call ptr @up_str_dup_c(ptr %key, i64 %kl)
  %nv2 = call ptr @up_str_dup_c(ptr %val, i64 %vl2)
  %dkp = getelementptr %UpMapEntry, ptr %dst, i32 0, i32 0
  %dvp = getelementptr %UpMapEntry, ptr %dst, i32 0, i32 1
  %dhp = getelementptr %UpMapEntry, ptr %dst, i32 0, i32 2
  %dstp = getelementptr %UpMapEntry, ptr %dst, i32 0, i32 3
  store ptr %nk, ptr %dkp
  store ptr %nv2, ptr %dvp
  store i64 %hash, ptr %dhp
  store i8 1, ptr %dstp
  %len0 = load i64, ptr %lp
  %len1 = add i64 %len0, 1
  store i64 %len1, ptr %lp
  br i1 %use_tomb, label %ret, label %inc_used
inc_used:
  %uu = load i64, ptr %up
  %uu1 = add i64 %uu, 1
  store i64 %uu1, ptr %up
  br label %ret
ret:
  ret i64 %h
}

define internal ptr @up_map_find_entry(ptr %m, ptr %key) {
entry:
  %ep = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %mask = sub i64 %cap, 1
  %hash = call i64 @up_fnv1a(ptr %key)
  %idx0 = and i64 %hash, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %entry ], [ %idx_n, %next ]
  %ent = getelementptr %UpMapEntry, ptr %entries, i64 %idx
  %stp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %empty = icmp eq i8 %st, 0
  br i1 %empty, label %not_found, label %chk_occ
chk_occ:
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %chk_h, label %next
chk_h:
  %hp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 2
  %eh = load i64, ptr %hp
  %heq = icmp eq i64 %eh, %hash
  br i1 %heq, label %chk_k, label %next
chk_k:
  %kp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 0
  %ek = load ptr, ptr %kp
  %c = call i32 @strcmp(ptr %ek, ptr %key)
  %eq = icmp eq i32 %c, 0
  br i1 %eq, label %found, label %next
next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
found:
  ret ptr %ent
not_found:
  ret ptr null
}

define internal ptr @up_map_get(i64 %h, ptr %key) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %ent = call ptr @up_map_find_entry(ptr %m, ptr %key)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_empty, label %ret_val
ret_empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
ret_val:
  %vp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 1
  %v = load ptr, ptr %vp
  %vl = call i64 @strlen(ptr %v)
  %out = call ptr @up_str_copy_scope(ptr %v, i64 %vl)
  ret ptr %out
}

define internal i1 @up_map_has(i64 %h, ptr %key) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %ent = call ptr @up_map_find_entry(ptr %m, ptr %key)
  %ok = icmp ne ptr %ent, null
  ret i1 %ok
}

define internal i1 @up_map_delete(i64 %h, ptr %key) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %ent = call ptr @up_map_find_entry(ptr %m, ptr %key)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_f, label %del
del:
  %kp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 1
  %stp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 3
  %k = load ptr, ptr %kp
  %v = load ptr, ptr %vp
  call void @free(ptr %k)
  call void @free(ptr %v)
  store ptr null, ptr %kp
  store ptr null, ptr %vp
  store i8 2, ptr %stp
  %lp = getelementptr %UpMap, ptr %m, i32 0, i32 2
  %len = load i64, ptr %lp
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_map_len(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %lp = getelementptr %UpMap, ptr %m, i32 0, i32 2
  %len = load i64, ptr %lp
  ret i64 %len
}

define internal i64 @up_map_keys(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483628, i32 0, i32 0)
  %ep = getelementptr %UpMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpMap, ptr %m, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret, label %body
body:
  %ent = getelementptr %UpMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %push, label %latch
push:
  %kp = getelementptr %UpMapEntry, ptr %ent, i32 0, i32 0
  %k = load ptr, ptr %kp
  %kl = call i64 @strlen(ptr %k)
  %kcopy = call ptr @up_str_copy_scope(ptr %k, i64 %kl)
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  store ptr %kcopy, ptr %slot
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %list
}

; =====================================================================
; 5. Env, Process & Fs
; =====================================================================
define internal void @up_env_init(i32 %argc, ptr %argv) nounwind {
entry:
  store i32 %argc, ptr @up_g_argc
  store ptr %argv, ptr @up_g_argv
  ret void
}

define internal ptr @up_env_get(ptr %key) {
entry:
  %v = call ptr @getenv(ptr %key)
  %null = icmp eq ptr %v, null
  br i1 %null, label %empty, label %copy
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
copy:
  %n = call i64 @strlen(ptr %v)
  %out = call ptr @up_str_copy_scope(ptr %v, i64 %n)
  ret ptr %out
}

define internal i1 @up_env_has(ptr %key) {
entry:
  %v = call ptr @getenv(ptr %key)
  %ok = icmp ne ptr %v, null
  ret i1 %ok
}

define internal i1 @up_env_set(ptr %key, ptr %val) {
entry:
  %rc = call i32 @setenv(ptr %key, ptr %val, i32 1)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i64 @up_env_args() {
entry:
  %argc = load i32, ptr @up_g_argc
  %argv = load ptr, ptr @up_g_argv
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %cnt = sext i32 %argc to i64
  %has = icmp ne ptr %argv, null
  br i1 %has, label %loop, label %ret
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %end = icmp sge i64 %i, %cnt
  br i1 %end, label %ret, label %body
body:
  %ap = getelementptr ptr, ptr %argv, i64 %i
  %arg = load ptr, ptr %ap
  %al = call i64 @strlen(ptr %arg)
  %cp = call ptr @up_str_copy_scope(ptr %arg, i64 %al)
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  store ptr %cp, ptr %slot
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %list
}

define internal ptr @up_env_cwd() {
entry:
  %buf = alloca [4096 x i8], align 1
  %r = call ptr @getcwd(ptr %buf, i64 4096)
  %null = icmp eq ptr %r, null
  br i1 %null, label %empty, label %ok
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
ok:
  %n = call i64 @strlen(ptr %buf)
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %n)
  ret ptr %out
}

define internal void @up_env_exit(i64 %code) {
entry:
  call void @up_stdout_flush()
  %c32 = trunc i64 %code to i32
  call void @exit(i32 %c32)
  unreachable
}

define internal i64 @up_proc_exec(ptr %cmd) {
entry:
  %rc = call i32 @system(ptr %cmd)
  %neg = icmp slt i32 %rc, 0
  br i1 %neg, label %err, label %extract
err:
  ret i64 -1
extract:
  %sig = and i32 %rc, 127
  %was_sig = icmp ne i32 %sig, 0
  br i1 %was_sig, label %ret_sig, label %ret_exit
ret_sig:
  %sc = add i32 %sig, 128
  %sc64 = zext i32 %sc to i64
  ret i64 %sc64
ret_exit:
  %shifted = lshr i32 %rc, 8
  %code = and i32 %shifted, 255
  %c64 = zext i32 %code to i64
  ret i64 %c64
}

define internal ptr @up_proc_capture(ptr %cmd) {
entry:
  %fp = call ptr @popen(ptr %cmd, ptr @.std_mode_r)
  %null = icmp eq ptr %fp, null
  br i1 %null, label %empty, label %read_init
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
read_init:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %chunk = alloca [1024 x i8], align 1
  br label %rloop
rloop:
  %n = call i64 @fread(ptr %chunk, i64 1, i64 1024, ptr %fp)
  %got = icmp ugt i64 %n, 0
  br i1 %got, label %append, label %rdone
append:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %chunk, i64 %n)
  br label %rloop
rdone:
  %pc = call i32 @pclose(ptr %fp)
  %data = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %data, null
  %srcp = select i1 %has, ptr %data, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %srcp, i64 %len)
  call void @free(ptr %data)
  ret ptr %out
}

declare ptr @opendir(ptr)
declare ptr @readdir(ptr)
declare i32 @closedir(ptr)

define internal i1 @up_fs_exists(ptr %path) {
entry:
  %rc = call i32 @access(ptr %path, i32 0)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_fs_is_dir(ptr %path) {
entry:
  %d = call ptr @opendir(ptr %path)
  %ok = icmp ne ptr %d, null
  br i1 %ok, label %cls, label %ret_f
cls:
  call i32 @closedir(ptr %d)
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_fs_mkdir(ptr %path) {
entry:
  %rc = call i32 @mkdir(ptr %path, i32 493)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_fs_mkdir_all(ptr %path) {
entry:
  %n = call i64 @strlen(ptr %path)
  %emp = icmp eq i64 %n, 0
  br i1 %emp, label %ret_f, label %prep
ret_f:
  ret i1 false
prep:
  %alloc = add i64 %n, 1
  %buf = call ptr @malloc(i64 %alloc)
  call ptr @memcpy(ptr %buf, ptr %path, i64 %alloc)
  br label %loop
loop:
  %i = phi i64 [ 1, %prep ], [ %i_n, %step ]
  %end = icmp uge i64 %i, %n
  br i1 %end, label %final_mk, label %chk
chk:
  %p = getelementptr i8, ptr %buf, i64 %i
  %c = load i8, ptr %p
  %is_sl = icmp eq i8 %c, 47
  %is_bs = icmp eq i8 %c, 92
  %is_sep = or i1 %is_sl, %is_bs
  br i1 %is_sep, label %mk_sub, label %step
mk_sub:
  store i8 0, ptr %p
  call i32 @mkdir(ptr %buf, i32 493)
  store i8 %c, ptr %p
  br label %step
step:
  %i_n = add i64 %i, 1
  br label %loop
final_mk:
  call i32 @mkdir(ptr %buf, i32 493)
  call void @free(ptr %buf)
  %ok = call i1 @up_fs_is_dir(ptr %path)
  ret i1 %ok
}

define internal i64 @up_fs_list_dir(ptr %path) {
entry:
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %d = call ptr @opendir(ptr %path)
  %ok = icmp ne ptr %d, null
  br i1 %ok, label %loop, label %done
loop:
  %ent = call ptr @readdir(ptr %d)
  %eof = icmp eq ptr %ent, null
  br i1 %eof, label %cls, label %chk
chk:
  %np = getelementptr i8, ptr %ent, i64 19
  %c0 = load i8, ptr %np
  %is_dot = icmp eq i8 %c0, 46
  br i1 %is_dot, label %chk_dot, label %add
chk_dot:
  %np1 = getelementptr i8, ptr %np, i64 1
  %c1 = load i8, ptr %np1
  %is_cur = icmp eq i8 %c1, 0
  br i1 %is_cur, label %loop, label %chk_dot2
chk_dot2:
  %is_d2 = icmp eq i8 %c1, 46
  br i1 %is_d2, label %chk_dot2_end, label %add
chk_dot2_end:
  %np2 = getelementptr i8, ptr %np, i64 2
  %c2 = load i8, ptr %np2
  %is_par = icmp eq i8 %c2, 0
  br i1 %is_par, label %loop, label %add
add:
  %nl = call i64 @strlen(ptr %np)
  %cp = call ptr @up_str_copy_scope(ptr %np, i64 %nl)
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  store ptr %cp, ptr %slot
  br label %loop
cls:
  call i32 @closedir(ptr %d)
  br label %done
done:
  ret i64 %list
}

define internal i64 @up_file_write_byte_list(ptr %path, i64 %list_h) {
entry:
  %lp = call ptr @up_deref(i64 %list_h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %lp, i32 0, i32 0
  %lenp = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %data = load ptr, ptr %dp
  %n = load i64, ptr %lenp
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 577, i32 420)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_err, label %chk_emp
ret_err:
  ret i64 -1
chk_emp:
  %emp = icmp sle i64 %n, 0
  br i1 %emp, label %cls_zero, label %alloc_buf
cls_zero:
  call i32 @close(i32 %fd)
  ret i64 0
alloc_buf:
  %buf = call ptr @malloc(i64 %n)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %pack_loop, label %oom
oom:
  call i32 @close(i32 %fd)
  call void @up_oom()
  unreachable
pack_loop:
  %i = phi i64 [ 0, %alloc_buf ], [ %i_n, %pack_body ]
  %done = icmp sge i64 %i, %n
  br i1 %done, label %wr_loop_pre, label %pack_body
pack_body:
  %sp = getelementptr i64, ptr %data, i64 %i
  %v64 = load i64, ptr %sp
  %v8 = trunc i64 %v64 to i8
  %bp = getelementptr i8, ptr %buf, i64 %i
  store i8 %v8, ptr %bp
  %i_n = add i64 %i, 1
  br label %pack_loop
wr_loop_pre:
  br label %wr_loop
wr_loop:
  %off = phi i64 [ 0, %wr_loop_pre ], [ %off_n, %wr_ok ]
  %rem = sub i64 %n, %off
  %wdone = icmp sle i64 %rem, 0
  br i1 %wdone, label %fin, label %wr_step
wr_step:
  %wp = getelementptr i8, ptr %buf, i64 %off
  %w = call i64 @write(i32 %fd, ptr %wp, i64 %rem)
  %wbad = icmp sle i64 %w, 0
  br i1 %wbad, label %fin, label %wr_ok
wr_ok:
  %off_n = add i64 %off, %w
  br label %wr_loop
fin:
  %written = phi i64 [ %off, %wr_loop ], [ %off, %wr_step ]
  call void @free(ptr %buf)
  call i32 @close(i32 %fd)
  ret i64 %written
}

define internal ptr @up_fs_temp_dir() {
entry:
  %v0 = call ptr @getenv(ptr @.std_env_tmpdir)
  %h0 = icmp ne ptr %v0, null
  br i1 %h0, label %c0, label %try_temp
c0:
  %ch0 = load i8, ptr %v0
  %ne0 = icmp ne i8 %ch0, 0
  br i1 %ne0, label %use0, label %try_temp
use0:
  %n0 = call i64 @strlen(ptr %v0)
  %o0 = call ptr @up_str_copy_scope(ptr %v0, i64 %n0)
  ret ptr %o0
try_temp:
  %v1 = call ptr @getenv(ptr @.std_env_temp)
  %h1 = icmp ne ptr %v1, null
  br i1 %h1, label %c1, label %try_tmp
c1:
  %ch1 = load i8, ptr %v1
  %ne1 = icmp ne i8 %ch1, 0
  br i1 %ne1, label %use1, label %try_tmp
use1:
  %n1 = call i64 @strlen(ptr %v1)
  %o1 = call ptr @up_str_copy_scope(ptr %v1, i64 %n1)
  ret ptr %o1
try_tmp:
  %v2 = call ptr @getenv(ptr @.std_env_tmp)
  %h2 = icmp ne ptr %v2, null
  br i1 %h2, label %c2, label %def
c2:
  %ch2 = load i8, ptr %v2
  %ne2 = icmp ne i8 %ch2, 0
  br i1 %ne2, label %use2, label %def
use2:
  %n2 = call i64 @strlen(ptr %v2)
  %o2 = call ptr @up_str_copy_scope(ptr %v2, i64 %n2)
  ret ptr %o2
def:
  %d = call ptr @up_str_copy_scope(ptr @.std_tmp_default, i64 4)
  ret ptr %d
}

; =====================================================================
; 6. DynLib (.so / .dll / .dylib & libLLVM FFI bridging)
; =====================================================================
define internal void @up_dynlib_deinit(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483627, i32 0, i32 0)
  %hp = getelementptr %UpDynLib, ptr %p, i32 0, i32 0
  %dl = load ptr, ptr %hp
  %ok = icmp ne ptr %dl, null
  br i1 %ok, label %close, label %done
close:
  %rc = call i32 @dlclose(ptr %dl)
  store ptr null, ptr %hp
  br label %done
done:
  ret void
}

define internal i64 @up_dynlib_open(ptr %path) {
entry:
  %dl = call ptr @dlopen(ptr %path, i32 2)
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483627, ptr @.std_type_dynlib, i64 8, ptr @up_dynlib_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483627, i32 0, i32 0)
  %hp = getelementptr %UpDynLib, ptr %p, i32 0, i32 0
  store ptr %dl, ptr %hp
  ret i64 %h
}

define internal i1 @up_dynlib_is_valid(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483627, i32 0, i32 0)
  %hp = getelementptr %UpDynLib, ptr %p, i32 0, i32 0
  %dl = load ptr, ptr %hp
  %ok = icmp ne ptr %dl, null
  ret i1 %ok
}

define internal i64 @up_dynlib_sym(i64 %h, ptr %name) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483627, i32 0, i32 0)
  %hp = getelementptr %UpDynLib, ptr %p, i32 0, i32 0
  %dl = load ptr, ptr %hp
  %null = icmp eq ptr %dl, null
  br i1 %null, label %ret0, label %lookup
lookup:
  %sym = call ptr @dlsym(ptr %dl, ptr %name)
  %addr = ptrtoint ptr %sym to i64
  ret i64 %addr
ret0:
  ret i64 0
}

define internal void @up_dynlib_check_live(i64 %h, i64 %fn_addr) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %chk_h
chk_h:
  %p = call ptr @up_deref(i64 %h, i32 2147483627, i32 0, i32 0)
  %dl = load ptr, ptr %p
  %dln = icmp eq ptr %dl, null
  br i1 %dln, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
ok:
  ret void
}

define internal i64 @up_dynlib_call0(i64 %h, i64 %fn_addr) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn()
  ret i64 %r
}

define internal i64 @up_dynlib_call1(i64 %h, i64 %fn_addr, i64 %a1) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1)
  ret i64 %r
}

define internal i64 @up_dynlib_call2(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2)
  ret i64 %r
}

define internal i64 @up_dynlib_call3(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, i64 %a3) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2, i64 %a3)
  ret i64 %r
}

define internal i64 @up_dynlib_call_str1(i64 %h, i64 %fn_addr, ptr %s) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(ptr %s)
  ret i64 %r
}

define internal double @up_dynlib_call_f64_1(i64 %h, i64 %fn_addr, double %x) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call double %fn(double %x)
  ret double %r
}

define internal i64 @up_dynlib_call4(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, i64 %a3, i64 %a4) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2, i64 %a3, i64 %a4)
  ret i64 %r
}

define internal i64 @up_dynlib_call_str2(i64 %h, i64 %fn_addr, ptr %s1, ptr %s2) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(ptr %s1, ptr %s2)
  ret i64 %r
}

define internal i64 @up_dynlib_call_i64_str1(i64 %h, i64 %fn_addr, i64 %a1, ptr %s1) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, ptr %s1)
  ret i64 %r
}

define internal i64 @up_dynlib_call_i64_2_str1(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, ptr %s1) alwaysinline {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2, ptr %s1)
  ret i64 %r
}

define internal ptr @up_dynlib_copy_cstr(ptr %raw) {
entry:
  %isnull = icmp eq ptr %raw, null
  br i1 %isnull, label %empty, label %copy
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
copy:
  %n = call i64 @strlen(ptr %raw)
  %out = call ptr @up_str_copy_scope(ptr %raw, i64 %n)
  ret ptr %out
}

define internal ptr @up_dynlib_call0_str(i64 %h, i64 %fn_addr) {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn()
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call1_str(i64 %h, i64 %fn_addr, i64 %a1) {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(i64 %a1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_str1_str(i64 %h, i64 %fn_addr, ptr %s1) {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(ptr %s1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_str2_str(i64 %h, i64 %fn_addr, ptr %s1, ptr %s2) {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(ptr %s1, ptr %s2)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_i64_str1_str(i64 %h, i64 %fn_addr, i64 %a1, ptr %s1) {
entry:
  call void @up_dynlib_check_live(i64 %h, i64 %fn_addr)
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(i64 %a1, ptr %s1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

; =====================================================================
; 12. Extended File, IO, and Safe Subprocess APIs (v0.5.0)
; =====================================================================
declare i32 @chmod(ptr, i32)
declare i32 @stat(ptr, ptr)
declare i32 @utimes(ptr, ptr)
declare i32 @symlink(ptr, ptr)
declare i64 @readlink(ptr, ptr, i64)
declare i32 @rmdir(ptr)
declare i32 @execvp(ptr, ptr)
declare i32 @setpgid(i32, i32)
declare i32 @pipe(ptr)
declare i32 @dup2(i32, i32)
declare i32 @chdir(ptr)
declare i32 @fork()
declare i32 @kill(i32, i32)
declare i32 @waitpid(i32, ptr, i32)
declare i32 @poll(ptr, i64, i32)
declare void @_exit(i32) noreturn
declare i32 @unsetenv(ptr)
declare i32 @setsid()
declare i32 @fcntl(i32, i32, ...)
@.std_devnull = private unnamed_addr constant [10 x i8] c"/dev/null\00", align 1
@up_proc_env_spin = internal global i32 0, align 4
@up_proc_spawn_spin = internal global i32 0, align 4

define internal void @up_proc_spawn_lock() {
entry:
  br label %spin
spin:
  %cx = cmpxchg ptr @up_proc_spawn_spin, i32 0, i32 1 acquire monotonic
  %ok = extractvalue { i32, i1 } %cx, 1
  br i1 %ok, label %done, label %yield
yield:
  %yr = call i32 @sched_yield()
  br label %spin
done:
  ret void
}

define internal void @up_proc_spawn_unlock() {
entry:
  store atomic i32 0, ptr @up_proc_spawn_spin release, align 4
  ret void
}

define internal void @up_proc_env_lock() {
entry:
  br label %spin
spin:
  %cx = cmpxchg ptr @up_proc_env_spin, i32 0, i32 1 acquire monotonic
  %ok = extractvalue { i32, i1 } %cx, 1
  br i1 %ok, label %done, label %yield
yield:
  %yr = call i32 @sched_yield()
  br label %spin
done:
  ret void
}

define internal void @up_proc_env_unlock() {
entry:
  store atomic i32 0, ptr @up_proc_env_spin release, align 4
  ret void
}

@up_proc_tls_ekeys = internal thread_local global ptr null, align 8
@up_proc_tls_evals = internal thread_local global ptr null, align 8
@up_proc_tls_ecnt  = internal thread_local global i64 0, align 8

define internal void @up_proc_child_apply_env() {
entry:
  %n = load i64, ptr @up_proc_tls_ecnt
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %go, label %done
go:
  %kdata = load ptr, ptr @up_proc_tls_ekeys
  %vdata = load ptr, ptr @up_proc_tls_evals
  %kn = icmp eq ptr %kdata, null
  %vn = icmp eq ptr %vdata, null
  %bad = or i1 %kn, %vn
  br i1 %bad, label %done, label %loop
loop:
  %i = phi i64 [ 0, %go ], [ %ni, %next ]
  %end = icmp sge i64 %i, %n
  br i1 %end, label %done, label %body
body:
  %kp = getelementptr ptr, ptr %kdata, i64 %i
  %vp = getelementptr ptr, ptr %vdata, i64 %i
  %k = load ptr, ptr %kp
  %v = load ptr, ptr %vp
  %k_null = icmp eq ptr %k, null
  br i1 %k_null, label %next, label %do_set
do_set:
  %v_null = icmp eq ptr %v, null
  %v_safe = select i1 %v_null, ptr @.rt_str_empty, ptr %v
  %sr = call i32 @setenv(ptr %k, ptr %v_safe, i32 1)
  br label %next
next:
  %ni = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal ptr @up_proc_env_begin(i64 %keys_h, i64 %vals_h, ptr %cnt_out) {
entry:
  br i1 false, label %win_env_path, label %posix_env_path
win_env_path:
  %ws = call ptr @up_proc_env_save_apply(i64 %keys_h, i64 %vals_h, ptr %cnt_out)
  ret ptr %ws
posix_env_path:
  store i64 0, ptr %cnt_out
  store ptr null, ptr @up_proc_tls_ekeys
  store ptr null, ptr @up_proc_tls_evals
  store i64 0, ptr @up_proc_tls_ecnt
  %has_k = icmp ne i64 %keys_h, 0
  %has_v = icmp ne i64 %vals_h, 0
  %both = and i1 %has_k, %has_v
  br i1 %both, label %load_lists, label %ret_null
load_lists:
  %klp = call ptr @up_deref(i64 %keys_h, i32 2147483647, i32 0, i32 0)
  %kdp = getelementptr %UpList, ptr %klp, i32 0, i32 0
  %knp = getelementptr %UpList, ptr %klp, i32 0, i32 1
  %kdata = load ptr, ptr %kdp
  %kn = load i64, ptr %knp
  %vlp = call ptr @up_deref(i64 %vals_h, i32 2147483647, i32 0, i32 0)
  %vdp = getelementptr %UpList, ptr %vlp, i32 0, i32 0
  %vnp = getelementptr %UpList, ptr %vlp, i32 0, i32 1
  %vdata = load ptr, ptr %vdp
  %vn = load i64, ptr %vnp
  %klt = icmp slt i64 %kn, %vn
  %n = select i1 %klt, i64 %kn, i64 %vn
  %empty = icmp sle i64 %n, 0
  br i1 %empty, label %ret_null, label %store_tls
store_tls:
  store ptr %kdata, ptr @up_proc_tls_ekeys
  store ptr %vdata, ptr @up_proc_tls_evals
  store i64 %n, ptr @up_proc_tls_ecnt
  store i64 %n, ptr %cnt_out
  ret ptr null
ret_null:
  ret ptr null
}

define internal void @up_proc_env_end(i64 %keys_h, ptr %saved, i64 %cnt) {
entry:
  br i1 false, label %win_env_path, label %posix_env_path
win_env_path:
  call void @up_proc_env_restore(i64 %keys_h, ptr %saved, i64 %cnt)
  call void @up_proc_env_unlock()
  ret void
posix_env_path:
  store ptr null, ptr @up_proc_tls_ekeys
  store ptr null, ptr @up_proc_tls_evals
  store i64 0, ptr @up_proc_tls_ecnt
  ret void
}

define internal ptr @up_proc_env_save_apply(i64 %keys_h, i64 %vals_h, ptr %cnt_out) {
entry:
  store i64 0, ptr %cnt_out
  %has_k = icmp ne i64 %keys_h, 0
  %has_v = icmp ne i64 %vals_h, 0
  %both = and i1 %has_k, %has_v
  br i1 %both, label %load_lists, label %lock_ret_null
lock_ret_null:
  call void @up_proc_env_lock()
  ret ptr null
load_lists:
  ; Validate & deref both lists BEFORE acquiring the env spinlock so invalid handles never deadlock or touch _setjmp
  %klp = call ptr @up_deref(i64 %keys_h, i32 2147483647, i32 0, i32 0)
  %kdp = getelementptr %UpList, ptr %klp, i32 0, i32 0
  %knp = getelementptr %UpList, ptr %klp, i32 0, i32 1
  %kdata = load ptr, ptr %kdp
  %kn = load i64, ptr %knp
  %vlp = call ptr @up_deref(i64 %vals_h, i32 2147483647, i32 0, i32 0)
  %vdp = getelementptr %UpList, ptr %vlp, i32 0, i32 0
  %vnp = getelementptr %UpList, ptr %vlp, i32 0, i32 1
  %vdata = load ptr, ptr %vdp
  %vn = load i64, ptr %vnp
  %klt = icmp slt i64 %kn, %vn
  %n = select i1 %klt, i64 %kn, i64 %vn
  %empty = icmp sle i64 %n, 0
  br i1 %empty, label %lock_ret_null, label %alloc_save
alloc_save:
  %nbytes = shl i64 %n, 3
  %saved = call ptr @malloc(i64 %nbytes)
  %oom = icmp eq ptr %saved, null
  br i1 %oom, label %do_oom_unlocked, label %acquire_lock
do_oom_unlocked:
  call void @up_oom()
  unreachable
acquire_lock:
  call void @up_proc_env_lock()
  br label %loop
do_oom:
  call void @up_proc_env_restore(i64 %keys_h, ptr %saved, i64 %i)
  call void @up_proc_env_unlock()
  call void @up_oom()
  unreachable
loop:
  %i = phi i64 [ 0, %acquire_lock ], [ %ni, %next ]
  %done = icmp sge i64 %i, %n
  br i1 %done, label %fin, label %body
body:
  %kp = getelementptr ptr, ptr %kdata, i64 %i
  %vp = getelementptr ptr, ptr %vdata, i64 %i
  %k = load ptr, ptr %kp
  %v = load ptr, ptr %vp
  %sp = getelementptr ptr, ptr %saved, i64 %i
  %k_null = icmp eq ptr %k, null
  br i1 %k_null, label %skip_null_k, label %chk_prev
skip_null_k:
  store ptr null, ptr %sp
  br label %next
chk_prev:
  %prev = call ptr @getenv(ptr %k)
  %has_prev = icmp ne ptr %prev, null
  br i1 %has_prev, label %copy_prev, label %store_null
copy_prev:
  %plen = call i64 @strlen(ptr %prev)
  %p1 = add i64 %plen, 1
  %pcopy = call ptr @malloc(i64 %p1)
  %poom = icmp eq ptr %pcopy, null
  br i1 %poom, label %do_oom, label %do_cp
do_cp:
  %mc = call ptr @memcpy(ptr %pcopy, ptr %prev, i64 %p1)
  store ptr %pcopy, ptr %sp
  br label %do_set
store_null:
  store ptr null, ptr %sp
  br label %do_set
do_set:
  %v_null = icmp eq ptr %v, null
  %v_safe = select i1 %v_null, ptr @.rt_str_empty, ptr %v
  %sr = call i32 @setenv(ptr %k, ptr %v_safe, i32 1)
  br label %next
next:
  %ni = add i64 %i, 1
  br label %loop
fin:
  store i64 %n, ptr %cnt_out
  ret ptr %saved
}

define internal void @up_proc_env_restore(i64 %keys_h, ptr %saved, i64 %cnt) {
entry:
  %none = icmp eq ptr %saved, null
  %le0 = icmp sle i64 %cnt, 0
  %skip = or i1 %none, %le0
  br i1 %skip, label %done, label %load_k
load_k:
  %klp = call ptr @up_deref(i64 %keys_h, i32 2147483647, i32 0, i32 0)
  %kdp = getelementptr %UpList, ptr %klp, i32 0, i32 0
  %kdata = load ptr, ptr %kdp
  %start_i = sub i64 %cnt, 1
  br label %loop
loop:
  %i = phi i64 [ %start_i, %load_k ], [ %ni, %next ]
  %end = icmp slt i64 %i, 0
  br i1 %end, label %free_arr, label %body
body:
  %kp = getelementptr ptr, ptr %kdata, i64 %i
  %k = load ptr, ptr %kp
  %sp = getelementptr ptr, ptr %saved, i64 %i
  %prev = load ptr, ptr %sp
  %k_null = icmp eq ptr %k, null
  br i1 %k_null, label %free_only, label %chk_had
free_only:
  %had_fn = icmp ne ptr %prev, null
  br i1 %had_fn, label %free_prev_only, label %next
free_prev_only:
  call void @free(ptr %prev)
  br label %next
chk_had:
  %had = icmp ne ptr %prev, null
  br i1 %had, label %do_rest, label %do_unset
do_rest:
  %sr = call i32 @setenv(ptr %k, ptr %prev, i32 1)
  call void @free(ptr %prev)
  br label %next
do_unset:
  %ur = call i32 @unsetenv(ptr %k)
  br label %next
next:
  %ni = sub i64 %i, 1
  br label %loop
free_arr:
  call void @free(ptr %saved)
  br label %done
done:
  ret void
}

@.std_mode_rb2 = private unnamed_addr constant [3 x i8] c"rb\00", align 1
@.std_mode_wb2 = private unnamed_addr constant [3 x i8] c"wb\00", align 1
@.std_type_procres = private unnamed_addr constant [14 x i8] c"ProcessResult\00", align 1
@.std_type_childproc = private unnamed_addr constant [13 x i8] c"ChildProcess\00", align 1

%UpProcRes = type { i64, ptr, ptr, i8 }
%UpChildProc = type { i32, i32, i32, i32, i8, i64 }
%UpProcPollFd = type { i32, i16, i16 }

define internal i1 @up_fs_rmdir(ptr %path) {
entry:
  %rc = call i32 @rmdir(ptr %path)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_file_is_file(ptr %path) {
entry:
  %ex = call i1 @up_fs_exists(ptr %path)
  br i1 %ex, label %chk_dir, label %ret_f
chk_dir:
  %isdir = call i1 @up_fs_is_dir(ptr %path)
  %isfile = xor i1 %isdir, true
  ret i1 %isfile
ret_f:
  ret i1 false
}

define internal i1 @up_file_chmod(ptr %path, i64 %mode) {
entry:
  %m32 = trunc i64 %mode to i32
  %rc = call i32 @chmod(ptr %path, i32 %m32)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i64 @up_file_mode(ptr %path) {
entry:
  %sb = alloca [256 x i8], align 8
  %rc_m = call i32 @stat(ptr %path, ptr %sb)
  %bad = icmp ne i32 %rc_m, 0
  br i1 %bad, label %fail, label %ok
ok:
  %up_st_mode_p = getelementptr i8, ptr %sb, i64 24
  %up_st_m32 = load i32, ptr %up_st_mode_p
  %up_st_m64 = zext i32 %up_st_m32 to i64
  %perm = and i64 %up_st_m64, 4095
  ret i64 %perm
fail:
  ret i64 -1
}

define internal i64 @up_file_mtime(ptr %path) {
entry:
  %sb = alloca [256 x i8], align 8
  %rc_t = call i32 @stat(ptr %path, ptr %sb)
  %bad = icmp ne i32 %rc_t, 0
  br i1 %bad, label %fail, label %ok
ok:
  %up_st_mtime_p = getelementptr i8, ptr %sb, i64 88
  %up_st_mt = load i64, ptr %up_st_mtime_p
  ret i64 %up_st_mt
fail:
  ret i64 -1
}

define internal i1 @up_file_set_mtime(ptr %path, i64 %mtime) {
entry:
  %tv = alloca [32 x i8], align 8
  call void @llvm.memset.p0.i64(ptr %tv, i8 0, i64 32, i1 false)
  store i64 %mtime, ptr %tv
  %tp2 = getelementptr i8, ptr %tv, i64 16
  store i64 %mtime, ptr %tp2
  %rc = call i32 @utimes(ptr %path, ptr %tv)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i1 @up_file_symlink(ptr %target, ptr %linkp) {
entry:
  %rc = call i32 @symlink(ptr %target, ptr %linkp)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal ptr @up_file_read_link(ptr %path) {
entry:
  %buf = alloca [4096 x i8], align 1
  %n = call i64 @readlink(ptr %path, ptr %buf, i64 4095)
  %ok = icmp sge i64 %n, 0
  br i1 %ok, label %got, label %emp
got:
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n)
  ret ptr %res
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal i1 @up_file_is_symlink(ptr %path) {
entry:
  %buf = alloca [16 x i8], align 1
  %n = call i64 @readlink(ptr %path, ptr %buf, i64 15)
  %ok = icmp sge i64 %n, 0
  ret i1 %ok
}

define internal i1 @up_file_copy(ptr %src, ptr %dst) {
entry:
  %f1 = call ptr @fopen(ptr %src, ptr @.std_mode_rb2)
  %bad1 = icmp eq ptr %f1, null
  br i1 %bad1, label %ret_f, label %open_dst
open_dst:
  %f2 = call ptr @fopen(ptr %dst, ptr @.std_mode_wb2)
  %bad2 = icmp eq ptr %f2, null
  br i1 %bad2, label %close1_f, label %copy_init
close1_f:
  %c0 = call i32 @fclose(ptr %f1)
  ret i1 false
copy_init:
  %buf = alloca [16384 x i8], align 8
  br label %cloop
cloop:
  %got = call i64 @fread(ptr %buf, i64 1, i64 16384, ptr %f1)
  %has = icmp ugt i64 %got, 0
  br i1 %has, label %cwrite, label %cdone
cwrite:
  %wr = call i64 @fwrite(ptr %buf, i64 1, i64 %got, ptr %f2)
  %okw = icmp eq i64 %wr, %got
  br i1 %okw, label %cloop, label %cfail
cfail:
  %cf1 = call i32 @fclose(ptr %f1)
  %cf2 = call i32 @fclose(ptr %f2)
  ret i1 false
cdone:
  %cd1 = call i32 @fclose(ptr %f1)
  %cd2 = call i32 @fclose(ptr %f2)
  ret i1 true
ret_f:
  ret i1 false
}

define internal ptr @up_io_read_all() {
entry:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %chunk = alloca [4096 x i8], align 8
  br label %rloop
rloop:
  %n = call i64 @up_stdin_read_buf(ptr %chunk, i64 4096)
  %got = icmp sgt i64 %n, 0
  br i1 %got, label %radd, label %rdone
radd:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %chunk, i64 %n)
  br label %rloop
rdone:
  %d = load ptr, ptr %bp0
  %l = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %l)
  call void @free(ptr %d)
  ret ptr %out
}

define internal i64 @up_io_read_all_bytes() {
entry:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %chunk = alloca [4096 x i8], align 8
  br label %rloop
rloop:
  %n = call i64 @up_stdin_read_buf(ptr %chunk, i64 4096)
  %got = icmp sgt i64 %n, 0
  br i1 %got, label %radd, label %rdone
radd:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %chunk, i64 %n)
  br label %rloop
rdone:
  %d = load ptr, ptr %bp0
  %l = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call i64 @up_bytes_from_static(ptr %src, i64 %l)
  call void @free(ptr %d)
  ret i64 %out
}

define internal i64 @up_io_read_exact(i64 %want) {
entry:
  %pos = icmp sgt i64 %want, 0
  br i1 %pos, label %chk_cap, label %ret0
chk_cap:
  %too_big = icmp sgt i64 %want, 268435456
  br i1 %too_big, label %ret0, label %do_alloc
ret0:
  %h0 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %h0
do_alloc:
  %tmp = call ptr @malloc(i64 %want)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %oom, label %rloop
oom:
  call void @up_oom()
  unreachable
rloop:
  %off = phi i64 [ 0, %do_alloc ], [ %off2, %rcont ]
  %done = icmp sge i64 %off, %want
  br i1 %done, label %fin, label %rstep
rstep:
  %rem = sub i64 %want, %off
  %dst = getelementptr i8, ptr %tmp, i64 %off
  %got = call i64 @up_stdin_read_buf(ptr %dst, i64 %rem)
  %ok = icmp sgt i64 %got, 0
  br i1 %ok, label %rcont, label %fin
rcont:
  %off2 = add i64 %off, %got
  br label %rloop
fin:
  %bh = call i64 @up_bytes_from_static(ptr %tmp, i64 %off)
  call void @free(ptr %tmp)
  ret i64 %bh
}

define internal i64 @up_io_write_bytes(i64 %bh) {
entry:
  call void @up_stdout_flush()
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  br label %wloop
wloop:
  %off = phi i64 [ 0, %entry ], [ %off2, %wcont ]
  %done = icmp sge i64 %off, %n
  br i1 %done, label %fin, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %src = getelementptr i8, ptr %d, i64 %off
  %w = call i64 @write(i32 1, ptr %src, i64 %rem)
  %ok = icmp sgt i64 %w, 0
  br i1 %ok, label %wcont, label %fin
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
fin:
  ret i64 %off
}

define internal i64 @up_io_ewrite_bytes(i64 %bh) {
entry:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  br label %wloop
wloop:
  %off = phi i64 [ 0, %entry ], [ %off2, %wcont ]
  %done = icmp sge i64 %off, %n
  br i1 %done, label %fin, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %src = getelementptr i8, ptr %d, i64 %off
  %w = call i64 @write(i32 2, ptr %src, i64 %rem)
  %ok = icmp sgt i64 %w, 0
  br i1 %ok, label %wcont, label %fin
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
fin:
  ret i64 %off
}

define internal void @up_proc_res_deinit(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %p1 = getelementptr %UpProcRes, ptr %r, i32 0, i32 1
  %p2 = getelementptr %UpProcRes, ptr %r, i32 0, i32 2
  %s1 = load ptr, ptr %p1
  %s2 = load ptr, ptr %p2
  call void @free(ptr %s1)
  call void @free(ptr %s2)
  ret void
}

define internal i64 @up_proc_res_alloc(i64 %code, ptr %out_raw, i64 %out_len, ptr %err_raw, i64 %err_len, i8 %timed_out) {
entry:
  %has_o = icmp ne ptr %out_raw, null
  %src_o = select i1 %has_o, ptr %out_raw, ptr @.rt_str_empty
  %osz = add i64 %out_len, 1
  %obuf = call ptr @malloc(i64 %osz)
  %ho = icmp sgt i64 %out_len, 0
  br i1 %ho, label %cp_o, label %nul_o
cp_o:
  %mco = call ptr @memcpy(ptr %obuf, ptr %src_o, i64 %out_len)
  br label %nul_o
nul_o:
  %oz = getelementptr i8, ptr %obuf, i64 %out_len
  store i8 0, ptr %oz
  %has_e = icmp ne ptr %err_raw, null
  %src_e = select i1 %has_e, ptr %err_raw, ptr @.rt_str_empty
  %esz = add i64 %err_len, 1
  %ebuf = call ptr @malloc(i64 %esz)
  %he = icmp sgt i64 %err_len, 0
  br i1 %he, label %cp_e, label %nul_e
cp_e:
  %mce = call ptr @memcpy(ptr %ebuf, ptr %src_e, i64 %err_len)
  br label %nul_e
nul_e:
  %ez = getelementptr i8, ptr %ebuf, i64 %err_len
  store i8 0, ptr %ez
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpProcRes, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483611, ptr @.std_type_procres, i64 %sz, ptr @up_proc_res_deinit, ptr null, i32 0, i32 0)
  %pr = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %f0 = getelementptr %UpProcRes, ptr %pr, i32 0, i32 0
  %f1 = getelementptr %UpProcRes, ptr %pr, i32 0, i32 1
  %f2 = getelementptr %UpProcRes, ptr %pr, i32 0, i32 2
  %f3 = getelementptr %UpProcRes, ptr %pr, i32 0, i32 3
  store i64 %code, ptr %f0
  store ptr %obuf, ptr %f1
  store ptr %ebuf, ptr %f2
  store i8 %timed_out, ptr %f3
  ret i64 %h
}

define internal i64 @up_proc_res_code(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %p = getelementptr %UpProcRes, ptr %r, i32 0, i32 0
  %v = load i64, ptr %p
  ret i64 %v
}

define internal ptr @up_proc_res_stdout(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %p = getelementptr %UpProcRes, ptr %r, i32 0, i32 1
  %s = load ptr, ptr %p
  %n = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %n)
  ret ptr %out
}

define internal ptr @up_proc_res_stderr(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %p = getelementptr %UpProcRes, ptr %r, i32 0, i32 2
  %s = load ptr, ptr %p
  %n = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %n)
  ret ptr %out
}

define internal i1 @up_proc_res_timed_out(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483611, i32 0, i32 0)
  %p = getelementptr %UpProcRes, ptr %r, i32 0, i32 3
  %v = load i8, ptr %p
  %b = icmp ne i8 %v, 0
  ret i1 %b
}

define internal i1 @up_proc_res_ok(i64 %h) {
entry:
  %c = call i64 @up_proc_res_code(i64 %h)
  %to = call i1 @up_proc_res_timed_out(i64 %h)
  %c0 = icmp eq i64 %c, 0
  %nto = xor i1 %to, true
  %ok = and i1 %c0, %nto
  ret i1 %ok
}

define internal ptr @up_proc_build_argv(i64 %argv_list_h) {
entry:
  %lp = call ptr @up_deref(i64 %argv_list_h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %lp, i32 0, i32 0
  %np = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %data = load ptr, ptr %dp
  %n = load i64, ptr %np
  %sz = add i64 %n, 1
  %bytes = shl i64 %sz, 3
  %arr = call ptr @malloc(i64 %bytes)
  %arr_null = icmp eq ptr %arr, null
  br i1 %arr_null, label %oom_argv, label %loop
oom_argv:
  call void @up_oom()
  unreachable
loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %body ]
  %done = icmp sge i64 %i, %n
  br i1 %done, label %fin, label %body
body:
  %sp = getelementptr ptr, ptr %data, i64 %i
  %s = load ptr, ptr %sp
  %dst = getelementptr ptr, ptr %arr, i64 %i
  store ptr %s, ptr %dst
  %ni = add i64 %i, 1
  br label %loop
fin:
  %term = getelementptr ptr, ptr %arr, i64 %n
  store ptr null, ptr %term
  ret ptr %arr
}

define internal i32 @up_proc_spawn_raw(ptr %argv_arr, ptr %cwd, ptr %fds_out) {
entry:
  %in_p = alloca [2 x i32], align 4
  %out_p = alloca [2 x i32], align 4
  %err_p = alloca [2 x i32], align 4
  call void @up_proc_spawn_lock()
  %r1 = call i32 @pipe(ptr %in_p)
  %b1 = icmp ne i32 %r1, 0
  br i1 %b1, label %fail_ret, label %mk_p2
mk_p2:
  %r2 = call i32 @pipe(ptr %out_p)
  %b2 = icmp ne i32 %r2, 0
  br i1 %b2, label %fail_p1, label %mk_p3
mk_p3:
  %r3 = call i32 @pipe(ptr %err_p)
  %b3 = icmp ne i32 %r3, 0
  br i1 %b3, label %fail_p2, label %do_fork
fail_p2:
  %fo0 = load i32, ptr %out_p
  %fo1p = getelementptr [2 x i32], ptr %out_p, i64 0, i64 1
  %fo1 = load i32, ptr %fo1p
  %fco0 = call i32 @close(i32 %fo0)
  %fco1 = call i32 @close(i32 %fo1)
  br label %fail_p1
fail_p1:
  %fi0 = load i32, ptr %in_p
  %fi1p = getelementptr [2 x i32], ptr %in_p, i64 0, i64 1
  %fi1 = load i32, ptr %fi1p
  %fci0 = call i32 @close(i32 %fi0)
  %fci1 = call i32 @close(i32 %fi1)
  br label %fail_ret
fail_ret:
  call void @up_proc_spawn_unlock()
  ret i32 -1
do_fork:
  %in_r = load i32, ptr %in_p
  %in_w_p = getelementptr [2 x i32], ptr %in_p, i64 0, i64 1
  %in_w = load i32, ptr %in_w_p
  %out_r = load i32, ptr %out_p
  %out_w_p = getelementptr [2 x i32], ptr %out_p, i64 0, i64 1
  %out_w = load i32, ptr %out_w_p
  %err_r = load i32, ptr %err_p
  %err_w_p = getelementptr [2 x i32], ptr %err_p, i64 0, i64 1
  %err_w = load i32, ptr %err_w_p
  %fc_in_r = call i32 (i32, i32, ...) @fcntl(i32 %in_r, i32 2, i32 1)
  %fc_in_w = call i32 (i32, i32, ...) @fcntl(i32 %in_w, i32 2, i32 1)
  %fc_out_r = call i32 (i32, i32, ...) @fcntl(i32 %out_r, i32 2, i32 1)
  %fc_out_w = call i32 (i32, i32, ...) @fcntl(i32 %out_w, i32 2, i32 1)
  %fc_err_r = call i32 (i32, i32, ...) @fcntl(i32 %err_r, i32 2, i32 1)
  %fc_err_w = call i32 (i32, i32, ...) @fcntl(i32 %err_w, i32 2, i32 1)
  call void @up_stdout_flush()
  %pid = call i32 @fork()
  %is_child = icmp eq i32 %pid, 0
  br i1 %is_child, label %child, label %chk_fork
child:
  %pg = call i32 @setpgid(i32 0, i32 0)
  %d0 = call i32 @dup2(i32 %in_r, i32 0)
  %d1 = call i32 @dup2(i32 %out_w, i32 1)
  %d2 = call i32 @dup2(i32 %err_w, i32 2)
  %cl_in_r = icmp sgt i32 %in_r, 2
  br i1 %cl_in_r, label %do_cl1, label %chk_cl2
do_cl1:
  %c1 = call i32 @close(i32 %in_r)
  br label %chk_cl2
chk_cl2:
  %cl_in_w = icmp sgt i32 %in_w, 2
  br i1 %cl_in_w, label %do_cl2, label %chk_cl3
do_cl2:
  %c2 = call i32 @close(i32 %in_w)
  br label %chk_cl3
chk_cl3:
  %cl_out_r = icmp sgt i32 %out_r, 2
  br i1 %cl_out_r, label %do_cl3, label %chk_cl4
do_cl3:
  %c3 = call i32 @close(i32 %out_r)
  br label %chk_cl4
chk_cl4:
  %cl_out_w = icmp sgt i32 %out_w, 2
  br i1 %cl_out_w, label %do_cl4, label %chk_cl5
do_cl4:
  %c4 = call i32 @close(i32 %out_w)
  br label %chk_cl5
chk_cl5:
  %cl_err_r = icmp sgt i32 %err_r, 2
  br i1 %cl_err_r, label %do_cl5, label %chk_cl6
do_cl5:
  %c5 = call i32 @close(i32 %err_r)
  br label %chk_cl6
chk_cl6:
  %cl_err_w = icmp sgt i32 %err_w, 2
  br i1 %cl_err_w, label %do_cl6, label %after_cl
do_cl6:
  %c6 = call i32 @close(i32 %err_w)
  br label %after_cl
after_cl:
  %has_cwd = icmp ne ptr %cwd, null
  br i1 %has_cwd, label %chk_cwd_len, label %do_exec
chk_cwd_len:
  %cw0 = load i8, ptr %cwd
  %cw_nz = icmp ne i8 %cw0, 0
  br i1 %cw_nz, label %do_chdir, label %do_exec
do_chdir:
  %chrc = call i32 @chdir(ptr %cwd)
  %chbad = icmp ne i32 %chrc, 0
  br i1 %chbad, label %child_fail, label %do_exec
do_exec:
  call void @up_proc_child_apply_env()
  %cmd0 = load ptr, ptr %argv_arr
  %erc = call i32 @execvp(ptr %cmd0, ptr %argv_arr)
  br label %child_fail
child_fail:
  call void @_exit(i32 127)
  unreachable
chk_fork:
  %pc1 = call i32 @close(i32 %in_r)
  %pc2 = call i32 @close(i32 %out_w)
  %pc3 = call i32 @close(i32 %err_w)
  call void @up_proc_spawn_unlock()
  %fork_ok = icmp sgt i32 %pid, 0
  br i1 %fork_ok, label %save_fds, label %fork_err
fork_err:
  %fe1 = call i32 @close(i32 %in_w)
  %fe2 = call i32 @close(i32 %out_r)
  %fe3 = call i32 @close(i32 %err_r)
  ret i32 -1
save_fds:
  %fd0p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 0
  %fd1p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 1
  %fd2p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 2
  store i32 %in_w, ptr %fd0p
  store i32 %out_r, ptr %fd1p
  store i32 %err_r, ptr %fd2p
  ret i32 %pid
}

define internal i64 @up_proc_run(i64 %argv_h, ptr %cwd, ptr %stdin_s, i64 %timeout_ms) {
entry:
  %r = tail call i64 @up_proc_run_kv(i64 %argv_h, ptr %cwd, i64 0, i64 0, ptr %stdin_s, i64 %timeout_ms)
  ret i64 %r
}

define internal i64 @up_proc_run_kv(i64 %argv_h, ptr %cwd, i64 %keys_h, i64 %vals_h, ptr %stdin_s, i64 %timeout_ms) {
entry:
  %lp = call ptr @up_deref(i64 %argv_h, i32 2147483647, i32 0, i32 0)
  %np = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %argc = load i64, ptr %np
  %empty_a = icmp sle i64 %argc, 0
  br i1 %empty_a, label %fail_early, label %do_spawn
fail_early:
  %ef = call i64 @up_proc_res_alloc(i64 -1, ptr null, i64 0, ptr null, i64 0, i8 0)
  ret i64 %ef
do_spawn:
  %fds_out = alloca [3 x i32], align 4
  %argv_arr = call ptr @up_proc_build_argv(i64 %argv_h)
  %has_env = icmp ne i64 %keys_h, 0
  %cnt_p = alloca i64, align 8
  store i64 0, ptr %cnt_p
  br i1 %has_env, label %env_lock_blk, label %do_spawn_call
env_lock_blk:
  %saved_e = call ptr @up_proc_env_begin(i64 %keys_h, i64 %vals_h, ptr %cnt_p)
  br label %do_spawn_call
do_spawn_call:
  %saved_phi = phi ptr [ null, %do_spawn ], [ %saved_e, %env_lock_blk ]
  %pid = call i32 @up_proc_spawn_raw(ptr %argv_arr, ptr %cwd, ptr %fds_out)
  br i1 %has_env, label %env_unlock_blk, label %after_spawn
env_unlock_blk:
  %ecnt = load i64, ptr %cnt_p
  call void @up_proc_env_end(i64 %keys_h, ptr %saved_phi, i64 %ecnt)
  br label %after_spawn
after_spawn:
  call void @free(ptr %argv_arr)
  %fork_bad = icmp sle i32 %pid, 0
  br i1 %fork_bad, label %fail_early, label %parent
parent:
  %fd0p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 0
  %fd1p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 1
  %fd2p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 2
  %in_w = load i32, ptr %fd0p
  %out_r = load i32, ptr %fd1p
  %err_r = load i32, ptr %fd2p
  %obuf = alloca %UpStrBuf, align 8
  %ebuf = alloca %UpStrBuf, align 8
  %ob0 = getelementptr %UpStrBuf, ptr %obuf, i32 0, i32 0
  %ob1 = getelementptr %UpStrBuf, ptr %obuf, i32 0, i32 1
  %ob2 = getelementptr %UpStrBuf, ptr %obuf, i32 0, i32 2
  store ptr null, ptr %ob0
  store i64 0, ptr %ob1
  store i64 0, ptr %ob2
  %eb0 = getelementptr %UpStrBuf, ptr %ebuf, i32 0, i32 0
  %eb1 = getelementptr %UpStrBuf, ptr %ebuf, i32 0, i32 1
  %eb2 = getelementptr %UpStrBuf, ptr %ebuf, i32 0, i32 2
  store ptr null, ptr %eb0
  store i64 0, ptr %eb1
  store i64 0, ptr %eb2
  %chunk = alloca [4096 x i8], align 8
  %pfds = alloca [3 x %UpProcPollFd], align 4
  %has_to = icmp sgt i64 %timeout_ms, 0
  %to_huge = icmp sgt i64 %timeout_ms, 31536000000
  %to_clamped = select i1 %to_huge, i64 31536000000, i64 %timeout_ms
  %now0 = call i64 @up_time_now_ms()
  %deadline = add i64 %now0, %to_clamped
  %open_o_p = alloca i8, align 1
  %open_e_p = alloca i8, align 1
  %open_i_p = alloca i8, align 1
  %inoff_p = alloca i64, align 8
  %inlen_p = alloca i64, align 8
  %to_flag_p = alloca i8, align 1
  store i8 1, ptr %open_o_p
  store i8 1, ptr %open_e_p
  store i64 0, ptr %inoff_p
  store i8 0, ptr %to_flag_p
  %has_in = icmp ne ptr %stdin_s, null
  br i1 %has_in, label %chk_in_len, label %close_in_now
chk_in_len:
  %in_len0 = call i64 @up_str_len(ptr %stdin_s)
  store i64 %in_len0, ptr %inlen_p
  %in_pos = icmp sgt i64 %in_len0, 0
  br i1 %in_pos, label %keep_in_open, label %close_in_now
keep_in_open:
  store i8 1, ptr %open_i_p
  br label %ploop
close_in_now:
  store i64 0, ptr %inlen_p
  store i8 0, ptr %open_i_p
  %pc4 = call i32 @close(i32 %in_w)
  br label %ploop
ploop:
  %oo = load i8, ptr %open_o_p
  %oe = load i8, ptr %open_e_p
  %oi = load i8, ptr %open_i_p
  %any_oe = or i8 %oo, %oe
  %any_open = or i8 %any_oe, %oi
  %all_closed = icmp eq i8 %any_open, 0
  br i1 %all_closed, label %pdone, label %prep_poll
prep_poll:
  %pfd0 = getelementptr [3 x %UpProcPollFd], ptr %pfds, i64 0, i64 0
  %pfd1 = getelementptr [3 x %UpProcPollFd], ptr %pfds, i64 0, i64 1
  %pfd2 = getelementptr [3 x %UpProcPollFd], ptr %pfds, i64 0, i64 2
  %oo_b = icmp ne i8 %oo, 0
  %oe_b = icmp ne i8 %oe, 0
  %oi_b = icmp ne i8 %oi, 0
  %fd0_v = select i1 %oo_b, i32 %out_r, i32 -1
  %fd1_v = select i1 %oe_b, i32 %err_r, i32 -1
  %fd2_v = select i1 %oi_b, i32 %in_w, i32 -1
  %p0_fd = getelementptr %UpProcPollFd, ptr %pfd0, i32 0, i32 0
  %p0_ev = getelementptr %UpProcPollFd, ptr %pfd0, i32 0, i32 1
  %p0_rv = getelementptr %UpProcPollFd, ptr %pfd0, i32 0, i32 2
  store i32 %fd0_v, ptr %p0_fd
  store i16 1, ptr %p0_ev
  store i16 0, ptr %p0_rv
  %p1_fd = getelementptr %UpProcPollFd, ptr %pfd1, i32 0, i32 0
  %p1_ev = getelementptr %UpProcPollFd, ptr %pfd1, i32 0, i32 1
  %p1_rv = getelementptr %UpProcPollFd, ptr %pfd1, i32 0, i32 2
  store i32 %fd1_v, ptr %p1_fd
  store i16 1, ptr %p1_ev
  store i16 0, ptr %p1_rv
  %p2_fd = getelementptr %UpProcPollFd, ptr %pfd2, i32 0, i32 0
  %p2_ev = getelementptr %UpProcPollFd, ptr %pfd2, i32 0, i32 1
  %p2_rv = getelementptr %UpProcPollFd, ptr %pfd2, i32 0, i32 2
  store i32 %fd2_v, ptr %p2_fd
  store i16 4, ptr %p2_ev
  store i16 0, ptr %p2_rv
  br i1 %has_to, label %calc_to, label %do_poll_inf
calc_to:
  %now1 = call i64 @up_time_now_ms()
  %rem_ms = sub i64 %deadline, %now1
  %expired = icmp sle i64 %rem_ms, 0
  br i1 %expired, label %on_timeout, label %clamp_to
clamp_to:
  %gt_max = icmp sgt i64 %rem_ms, 1000
  %wait64 = select i1 %gt_max, i64 1000, i64 %rem_ms
  %wait32 = trunc i64 %wait64 to i32
  br label %call_poll
do_poll_inf:
  br label %call_poll
call_poll:
  %p_to = phi i32 [ %wait32, %clamp_to ], [ -1, %do_poll_inf ]
  %prc = call i32 @poll(ptr %pfds, i64 3, i32 %p_to)
  %p_err = icmp slt i32 %prc, 0
  br i1 %p_err, label %pdone, label %chk_p_zero
chk_p_zero:
  %p_zero = icmp eq i32 %prc, 0
  br i1 %p_zero, label %ploop, label %chk_in
chk_in:
  %rv2 = load i16, ptr %p2_rv
  %r2_ready = icmp ne i16 %rv2, 0
  br i1 %r2_ready, label %write_in, label %chk_out
write_in:
  %r2_bad = and i16 %rv2, 24
  %r2_err = icmp ne i16 %r2_bad, 0
  br i1 %r2_err, label %close_in_f, label %write_in_go
write_in_go:
  call void @up_net_ignore_sigpipe()
  %cur_io = load i64, ptr %inoff_p
  %tot_il = load i64, ptr %inlen_p
  %in_rem = sub i64 %tot_il, %cur_io
  %in_gt = icmp sgt i64 %in_rem, 512
  %in_step = select i1 %in_gt, i64 512, i64 %in_rem
  %in_src = getelementptr i8, ptr %stdin_s, i64 %cur_io
  %in_wr = call i64 @write(i32 %in_w, ptr %in_src, i64 %in_step)
  %in_ok = icmp sgt i64 %in_wr, 0
  br i1 %in_ok, label %adv_in, label %close_in_f
adv_in:
  %next_io = add i64 %cur_io, %in_wr
  store i64 %next_io, ptr %inoff_p
  %in_fin = icmp sge i64 %next_io, %tot_il
  br i1 %in_fin, label %close_in_f, label %chk_out
close_in_f:
  store i8 0, ptr %open_i_p
  %cli_f = call i32 @close(i32 %in_w)
  br label %chk_out
on_timeout:
  store i8 1, ptr %to_flag_p
  %neg_pid = sub i32 0, %pid
  %k1 = call i32 @kill(i32 %neg_pid, i32 9)
  %k2 = call i32 @kill(i32 %pid, i32 9)
  br label %pdone
chk_out:
  %rv0 = load i16, ptr %p0_rv
  %r0_ready = icmp ne i16 %rv0, 0
  br i1 %r0_ready, label %read_out, label %chk_err
read_out:
  %no = call i64 @read(i32 %out_r, ptr %chunk, i64 4096)
  %no_pos = icmp sgt i64 %no, 0
  br i1 %no_pos, label %add_out, label %close_out_f
add_out:
  call void @up_rawbuf_append_bytes(ptr %obuf, ptr %chunk, i64 %no)
  br label %chk_err
close_out_f:
  store i8 0, ptr %open_o_p
  br label %chk_err
chk_err:
  %rv1 = load i16, ptr %p1_rv
  %r1_ready = icmp ne i16 %rv1, 0
  br i1 %r1_ready, label %read_err, label %ploop
read_err:
  %ne = call i64 @read(i32 %err_r, ptr %chunk, i64 4096)
  %ne_pos = icmp sgt i64 %ne, 0
  br i1 %ne_pos, label %add_err, label %close_err_f
add_err:
  call void @up_rawbuf_append_bytes(ptr %ebuf, ptr %chunk, i64 %ne)
  br label %ploop
close_err_f:
  store i8 0, ptr %open_e_p
  br label %ploop
pdone:
  %oi_end = load i8, ptr %open_i_p
  %oi_still = icmp ne i8 %oi_end, 0
  br i1 %oi_still, label %close_in_end, label %close_oe
close_in_end:
  %cli_e = call i32 @close(i32 %in_w)
  br label %close_oe
close_oe:
  %clo = call i32 @close(i32 %out_r)
  %cle = call i32 @close(i32 %err_r)
  %st_p = alloca i32, align 4
  store i32 0, ptr %st_p
  %wrc = call i32 @waitpid(i32 %pid, ptr %st_p, i32 0)
  %st = load i32, ptr %st_p
  %sig = and i32 %st, 127
  %exited = icmp eq i32 %sig, 0
  %sh = lshr i32 %st, 8
  %ec32 = and i32 %sh, 255
  %sc32 = add i32 %sig, 128
  %code32 = select i1 %exited, i32 %ec32, i32 %sc32
  %to_v = load i8, ptr %to_flag_p
  %is_to = icmp ne i8 %to_v, 0
  %fcode32 = select i1 %is_to, i32 124, i32 %code32
  %code64 = sext i32 %fcode32 to i64
  %od = load ptr, ptr %ob0
  %ol = load i64, ptr %ob1
  %ed = load ptr, ptr %eb0
  %el = load i64, ptr %eb1
  %res = call i64 @up_proc_res_alloc(i64 %code64, ptr %od, i64 %ol, ptr %ed, i64 %el, i8 %to_v)
  call void @free(ptr %od)
  call void @free(ptr %ed)
  ret i64 %res
}

define internal void @up_child_proc_close_fds(ptr %cp) {
entry:
  %p1 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 1
  %p2 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 2
  %p3 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 3
  %f1 = load i32, ptr %p1
  %f2 = load i32, ptr %p2
  %f3 = load i32, ptr %p3
  %o1 = icmp sge i32 %f1, 0
  br i1 %o1, label %c1, label %k2
c1:
  %r1 = call i32 @close(i32 %f1)
  store i32 -1, ptr %p1
  br label %k2
k2:
  %o2 = icmp sge i32 %f2, 0
  br i1 %o2, label %c2, label %k3
c2:
  %r2 = call i32 @close(i32 %f2)
  store i32 -1, ptr %p2
  br label %k3
k3:
  %o3 = icmp sge i32 %f3, 0
  br i1 %o3, label %c3, label %done
c3:
  %r3 = call i32 @close(i32 %f3)
  store i32 -1, ptr %p3
  br label %done
done:
  ret void
}

define internal void @up_child_proc_deinit(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  call void @up_child_proc_close_fds(ptr %cp)
  %pp = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %wp = getelementptr %UpChildProc, ptr %cp, i32 0, i32 4
  %pid = load i32, ptr %pp
  %w = load i8, ptr %wp
  %need = icmp eq i8 %w, 0
  %valid = icmp sgt i32 %pid, 0
  %both = and i1 %need, %valid
  br i1 %both, label %reap, label %done
reap:
  %st = alloca i32, align 4
  %wr = call i32 @waitpid(i32 %pid, ptr %st, i32 1)
  %reaped = icmp ne i32 %wr, 0
  br i1 %reaped, label %mark_reaped, label %done
mark_reaped:
  store i8 1, ptr %wp
  br label %done
done:
  ret void
}

define internal i64 @up_proc_spawn(i64 %argv_h, ptr %cwd) {
entry:
  %r = tail call i64 @up_proc_spawn_kv(i64 %argv_h, ptr %cwd, i64 0, i64 0)
  ret i64 %r
}

define internal i64 @up_proc_spawn_kv(i64 %argv_h, ptr %cwd, i64 %keys_h, i64 %vals_h) {
entry:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpChildProc, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483610, ptr @.std_type_childproc, i64 %sz, ptr @up_child_proc_deinit, ptr null, i32 0, i32 0)
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p0 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %p1 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 1
  %p2 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 2
  %p3 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 3
  %p4 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 4
  %p5 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 5
  store i32 -1, ptr %p0
  store i32 -1, ptr %p1
  store i32 -1, ptr %p2
  store i32 -1, ptr %p3
  store i8 1, ptr %p4
  store i64 -1, ptr %p5
  %lp = call ptr @up_deref(i64 %argv_h, i32 2147483647, i32 0, i32 0)
  %np = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %argc = load i64, ptr %np
  %emp = icmp sle i64 %argc, 0
  br i1 %emp, label %done, label %do_spawn
do_spawn:
  %fds_out = alloca [3 x i32], align 4
  %argv_arr = call ptr @up_proc_build_argv(i64 %argv_h)
  %has_env = icmp ne i64 %keys_h, 0
  %cnt_p = alloca i64, align 8
  store i64 0, ptr %cnt_p
  br i1 %has_env, label %env_lock_blk, label %do_spawn_call
env_lock_blk:
  %saved_e = call ptr @up_proc_env_begin(i64 %keys_h, i64 %vals_h, ptr %cnt_p)
  br label %do_spawn_call
do_spawn_call:
  %saved_phi = phi ptr [ null, %do_spawn ], [ %saved_e, %env_lock_blk ]
  %pid = call i32 @up_proc_spawn_raw(ptr %argv_arr, ptr %cwd, ptr %fds_out)
  br i1 %has_env, label %env_unlock_blk, label %after_spawn
env_unlock_blk:
  %ecnt = load i64, ptr %cnt_p
  call void @up_proc_env_end(i64 %keys_h, ptr %saved_phi, i64 %ecnt)
  br label %after_spawn
after_spawn:
  call void @free(ptr %argv_arr)
  %okp = icmp sgt i32 %pid, 0
  br i1 %okp, label %store_ok, label %done
store_ok:
  %fd0p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 0
  %fd1p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 1
  %fd2p = getelementptr [3 x i32], ptr %fds_out, i64 0, i64 2
  %in_w = load i32, ptr %fd0p
  %out_r = load i32, ptr %fd1p
  %err_r = load i32, ptr %fd2p
  store i32 %pid, ptr %p0
  store i32 %in_w, ptr %p1
  store i32 %out_r, ptr %p2
  store i32 %err_r, ptr %p3
  store i8 0, ptr %p4
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_child_proc_pid(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p0 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %pid = load i32, ptr %p0
  %r = sext i32 %pid to i64
  ret i64 %r
}

define internal i64 @up_child_proc_write(i64 %h, ptr %s) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p1 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 1
  %fd = load i32, ptr %p1
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_neg, label %wr
ret_neg:
  ret i64 -1
wr:
  call void @up_net_ignore_sigpipe()
  %n = call i64 @up_str_len(ptr %s)
  br label %wloop
wloop:
  %off = phi i64 [ 0, %wr ], [ %off2, %wcont ]
  %done = icmp sge i64 %off, %n
  br i1 %done, label %fin, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %src = getelementptr i8, ptr %s, i64 %off
  %w = call i64 @write(i32 %fd, ptr %src, i64 %rem)
  %ok = icmp sgt i64 %w, 0
  br i1 %ok, label %wcont, label %fin
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
fin:
  ret i64 %off
}

define internal i64 @up_child_proc_write_bytes(i64 %h, i64 %bh) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p1 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 1
  %fd = load i32, ptr %p1
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_neg, label %wr
ret_neg:
  ret i64 -1
wr:
  call void @up_net_ignore_sigpipe()
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  br label %wloop
wloop:
  %off = phi i64 [ 0, %wr ], [ %off2, %wcont ]
  %done = icmp sge i64 %off, %n
  br i1 %done, label %fin, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %src = getelementptr i8, ptr %d, i64 %off
  %w = call i64 @write(i32 %fd, ptr %src, i64 %rem)
  %ok = icmp sgt i64 %w, 0
  br i1 %ok, label %wcont, label %fin
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
fin:
  ret i64 %off
}

define internal void @up_child_proc_close_stdin(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p1 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 1
  %fd = load i32, ptr %p1
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %cls, label %done
cls:
  %r = call i32 @close(i32 %fd)
  store i32 -1, ptr %p1
  br label %done
done:
  ret void
}

define internal ptr @up_child_proc_read_fd(i32 %fd, i64 %max_b) {
entry:
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %emp, label %do_r
do_r:
  %pos = icmp sgt i64 %max_b, 0
  %cap0 = select i1 %pos, i64 %max_b, i64 4096
  %hi_c = icmp sgt i64 %cap0, 67108864
  %cap = select i1 %hi_c, i64 67108864, i64 %cap0
  %tmp = call ptr @malloc(i64 %cap)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %emp, label %do_read
do_read:
  %got = call i64 @read(i32 %fd, ptr %tmp, i64 %cap)
  %ok = icmp sgt i64 %got, 0
  br i1 %ok, label %mk, label %free_emp
mk:
  %out = call ptr @up_str_copy_scope(ptr %tmp, i64 %got)
  call void @free(ptr %tmp)
  ret ptr %out
free_emp:
  call void @free(ptr %tmp)
  br label %emp
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
}

define internal ptr @up_child_proc_read(i64 %h, i64 %max_b) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p2 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 2
  %fd = load i32, ptr %p2
  %out = call ptr @up_child_proc_read_fd(i32 %fd, i64 %max_b)
  ret ptr %out
}

define internal ptr @up_child_proc_read_stderr(i64 %h, i64 %max_b) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p3 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 3
  %fd = load i32, ptr %p3
  %out = call ptr @up_child_proc_read_fd(i32 %fd, i64 %max_b)
  ret ptr %out
}

define internal i64 @up_child_proc_read_bytes_fd(i32 %fd, i64 %max_b) {
entry:
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %emp, label %do_r
do_r:
  %pos = icmp sgt i64 %max_b, 0
  %cap0 = select i1 %pos, i64 %max_b, i64 4096
  %hi_c = icmp sgt i64 %cap0, 67108864
  %cap = select i1 %hi_c, i64 67108864, i64 %cap0
  %tmp = call ptr @malloc(i64 %cap)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %emp, label %do_read
do_read:
  %got = call i64 @read(i32 %fd, ptr %tmp, i64 %cap)
  %ok = icmp sgt i64 %got, 0
  br i1 %ok, label %mk, label %free_emp
mk:
  %bh = call i64 @up_bytes_from_static(ptr %tmp, i64 %got)
  call void @free(ptr %tmp)
  ret i64 %bh
free_emp:
  call void @free(ptr %tmp)
  br label %emp
emp:
  %eb = call i64 @up_bytes_from_static(ptr @.rt_str_empty, i64 0)
  ret i64 %eb
}

define internal i64 @up_child_proc_read_bytes(i64 %h, i64 %max_b) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p2 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 2
  %fd = load i32, ptr %p2
  %out = call i64 @up_child_proc_read_bytes_fd(i32 %fd, i64 %max_b)
  ret i64 %out
}

define internal i64 @up_child_proc_read_stderr_bytes(i64 %h, i64 %max_b) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p3 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 3
  %fd = load i32, ptr %p3
  %out = call i64 @up_child_proc_read_bytes_fd(i32 %fd, i64 %max_b)
  ret i64 %out
}

define internal ptr @up_child_proc_read_line(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p2 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 2
  %fd = load i32, ptr %p2
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %emp, label %init
emp:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
init:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %ch = alloca i8, align 1
  br label %rloop
rloop:
  %got = call i64 @read(i32 %fd, ptr %ch, i64 1)
  %ok = icmp sgt i64 %got, 0
  br i1 %ok, label %gotc, label %rdone
gotc:
  %c = load i8, ptr %ch
  %isnl = icmp eq i8 %c, 10
  br i1 %isnl, label %rdone, label %addc
addc:
  %iscr = icmp eq i8 %c, 13
  br i1 %iscr, label %rloop, label %pushc
pushc:
  call void @up_rawbuf_append_byte(ptr %buf, i8 %c)
  br label %rloop
rdone:
  %d = load ptr, ptr %bp0
  %l = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %l)
  call void @free(ptr %d)
  ret ptr %out
}

define internal i1 @up_child_proc_alive(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p0 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %p4 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 4
  %p5 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 5
  %pid = load i32, ptr %p0
  %w = load i8, ptr %p4
  %inv = icmp sle i32 %pid, 0
  %done = icmp ne i8 %w, 0
  %not_a = or i1 %inv, %done
  br i1 %not_a, label %ret_f, label %chk
chk:
  %st_p = alloca i32, align 4
  store i32 0, ptr %st_p
  %wr = call i32 @waitpid(i32 %pid, ptr %st_p, i32 1)
  %still = icmp eq i32 %wr, 0
  br i1 %still, label %ret_t, label %mark_done
mark_done:
  %st = load i32, ptr %st_p
  %sig = and i32 %st, 127
  %exited = icmp eq i32 %sig, 0
  %sh = lshr i32 %st, 8
  %ec32 = and i32 %sh, 255
  %sc32 = add i32 %sig, 128
  %code32 = select i1 %exited, i32 %ec32, i32 %sc32
  %code64 = sext i32 %code32 to i64
  %reap_ok = icmp sgt i32 %wr, 0
  %saved = select i1 %reap_ok, i64 %code64, i64 -1
  store i64 %saved, ptr %p5
  store i8 1, ptr %p4
  ret i1 false
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_child_proc_wait(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p0 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %p4 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 4
  %p5 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 5
  %pid = load i32, ptr %p0
  %w = load i8, ptr %p4
  %inv = icmp sle i32 %pid, 0
  br i1 %inv, label %ret_neg, label %chk_already
chk_already:
  %already = icmp ne i8 %w, 0
  br i1 %already, label %ret_saved, label %do_wait
ret_saved:
  %sv = load i64, ptr %p5
  ret i64 %sv
ret_neg:
  ret i64 -1
do_wait:
  %st_p = alloca i32, align 4
  store i32 0, ptr %st_p
  %wr = call i32 @waitpid(i32 %pid, ptr %st_p, i32 0)
  store i8 1, ptr %p4
  %st = load i32, ptr %st_p
  %sig = and i32 %st, 127
  %exited = icmp eq i32 %sig, 0
  %sh = lshr i32 %st, 8
  %ec32 = and i32 %sh, 255
  %sc32 = add i32 %sig, 128
  %code32 = select i1 %exited, i32 %ec32, i32 %sc32
  %code64 = sext i32 %code32 to i64
  store i64 %code64, ptr %p5
  ret i64 %code64
}

define internal i1 @up_child_proc_kill(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  %p0 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 0
  %p4 = getelementptr %UpChildProc, ptr %cp, i32 0, i32 4
  %pid = load i32, ptr %p0
  %waited = load i8, ptr %p4
  %ok_pid = icmp sgt i32 %pid, 0
  %not_waited = icmp eq i8 %waited, 0
  %ok = and i1 %ok_pid, %not_waited
  br i1 %ok, label %do_k, label %ret_f
do_k:
  %np = sub i32 0, %pid
  %k1 = call i32 @kill(i32 %np, i32 9)
  %k2 = call i32 @kill(i32 %pid, i32 9)
  ret i1 true
ret_f:
  ret i1 false
}

define internal void @up_child_proc_close(i64 %h) {
entry:
  %cp = call ptr @up_deref(i64 %h, i32 2147483610, i32 0, i32 0)
  call void @up_child_proc_close_fds(ptr %cp)
  ret void
}

define internal i32 @up_proc_spawn_inherit_raw(ptr %argv_arr, ptr %cwd) {
entry:
  call void @up_stdout_flush()
  %pid = call i32 @fork()
  %is_child = icmp eq i32 %pid, 0
  br i1 %is_child, label %child, label %parent
child:
  %has_cwd = icmp ne ptr %cwd, null
  br i1 %has_cwd, label %chk_cwd, label %do_exec
chk_cwd:
  %c0 = load i8, ptr %cwd
  %cnz = icmp ne i8 %c0, 0
  br i1 %cnz, label %do_chdir, label %do_exec
do_chdir:
  %chrc = call i32 @chdir(ptr %cwd)
  %chbad = icmp ne i32 %chrc, 0
  br i1 %chbad, label %child_fail, label %do_exec
do_exec:
  call void @up_proc_child_apply_env()
  %cmd0 = load ptr, ptr %argv_arr
  %erc = call i32 @execvp(ptr %cmd0, ptr %argv_arr)
  br label %child_fail
child_fail:
  call void @_exit(i32 127)
  unreachable
parent:
  ret i32 %pid
}

define internal i64 @up_proc_run_inherit(i64 %argv_h, ptr %cwd) {
entry:
  %r = tail call i64 @up_proc_run_inherit_kv(i64 %argv_h, ptr %cwd, i64 0, i64 0)
  ret i64 %r
}

define internal i64 @up_proc_run_inherit_kv(i64 %argv_h, ptr %cwd, i64 %keys_h, i64 %vals_h) {
entry:
  %lp = call ptr @up_deref(i64 %argv_h, i32 2147483647, i32 0, i32 0)
  %np = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %argc = load i64, ptr %np
  %emp = icmp sle i64 %argc, 0
  br i1 %emp, label %ret_neg, label %do_spawn
ret_neg:
  ret i64 -1
do_spawn:
  %argv_arr = call ptr @up_proc_build_argv(i64 %argv_h)
  %has_env = icmp ne i64 %keys_h, 0
  %cnt_p = alloca i64, align 8
  store i64 0, ptr %cnt_p
  br i1 %has_env, label %env_lock_blk, label %do_spawn_call
env_lock_blk:
  %saved_e = call ptr @up_proc_env_begin(i64 %keys_h, i64 %vals_h, ptr %cnt_p)
  br label %do_spawn_call
do_spawn_call:
  %saved_phi = phi ptr [ null, %do_spawn ], [ %saved_e, %env_lock_blk ]
  %pid = call i32 @up_proc_spawn_inherit_raw(ptr %argv_arr, ptr %cwd)
  br i1 %has_env, label %env_unlock_blk, label %after_spawn
env_unlock_blk:
  %ecnt = load i64, ptr %cnt_p
  call void @up_proc_env_end(i64 %keys_h, ptr %saved_phi, i64 %ecnt)
  br label %after_spawn
after_spawn:
  call void @free(ptr %argv_arr)
  %bad = icmp sle i32 %pid, 0
  br i1 %bad, label %ret_neg, label %do_wait
do_wait:
  %st_p = alloca i32, align 4
  store i32 0, ptr %st_p
  %wr = call i32 @waitpid(i32 %pid, ptr %st_p, i32 0)
  %wbad = icmp slt i32 %wr, 0
  br i1 %wbad, label %ret_neg, label %decode
decode:
  %st = load i32, ptr %st_p
  %sig = and i32 %st, 127
  %exited = icmp eq i32 %sig, 0
  %sh = lshr i32 %st, 8
  %ec32 = and i32 %sh, 255
  %sc32 = add i32 %sig, 128
  %code32 = select i1 %exited, i32 %ec32, i32 %sc32
  %code64 = sext i32 %code32 to i64
  ret i64 %code64
}

define internal i64 @up_proc_spawn_detached_raw(ptr %argv_arr, ptr %cwd) {
entry:
  %pfd = alloca [2 x i32], align 4
  %pr = call i32 @pipe(ptr %pfd)
  %pbad = icmp ne i32 %pr, 0
  br i1 %pbad, label %ret_neg, label %do_fork1
ret_neg:
  ret i64 -1
do_fork1:
  %pr_fd = load i32, ptr %pfd
  %pw_p = getelementptr [2 x i32], ptr %pfd, i64 0, i64 1
  %pw_fd = load i32, ptr %pw_p
  call void @up_stdout_flush()
  %pid1 = call i32 @fork()
  %is_mid = icmp eq i32 %pid1, 0
  br i1 %is_mid, label %mid_child, label %parent
mid_child:
  %mc1 = call i32 @close(i32 %pr_fd)
  %ss = call i32 @setsid()
  %pid2 = call i32 @fork()
  %is_gc = icmp eq i32 %pid2, 0
  br i1 %is_gc, label %grandchild, label %mid_report
mid_report:
  %gp_p = alloca i32, align 4
  store i32 %pid2, ptr %gp_p
  %mw = call i64 @write(i32 %pw_fd, ptr %gp_p, i64 4)
  %mc2 = call i32 @close(i32 %pw_fd)
  call void @_exit(i32 0)
  unreachable
grandchild:
  %gc1 = call i32 @close(i32 %pw_fd)
  %dn = call i32 (ptr, i32, ...) @open(ptr @.std_devnull, i32 2, i32 0)
  %dn_ok = icmp sge i32 %dn, 0
  br i1 %dn_ok, label %redir_dn, label %chk_cwd
redir_dn:
  %d0 = call i32 @dup2(i32 %dn, i32 0)
  %d1 = call i32 @dup2(i32 %dn, i32 1)
  %d2 = call i32 @dup2(i32 %dn, i32 2)
  %dn_gt = icmp sgt i32 %dn, 2
  br i1 %dn_gt, label %close_dn, label %chk_cwd
close_dn:
  %cdn = call i32 @close(i32 %dn)
  br label %chk_cwd
chk_cwd:
  %has_cwd = icmp ne ptr %cwd, null
  br i1 %has_cwd, label %chk_cwd0, label %do_exec
chk_cwd0:
  %c0 = load i8, ptr %cwd
  %cnz = icmp ne i8 %c0, 0
  br i1 %cnz, label %do_chdir, label %do_exec
do_chdir:
  %chrc = call i32 @chdir(ptr %cwd)
  %chbad = icmp ne i32 %chrc, 0
  br i1 %chbad, label %gc_fail, label %do_exec
do_exec:
  call void @up_proc_child_apply_env()
  %cmd0 = load ptr, ptr %argv_arr
  %erc = call i32 @execvp(ptr %cmd0, ptr %argv_arr)
  br label %gc_fail
gc_fail:
  call void @_exit(i32 127)
  unreachable
parent:
  %pc1 = call i32 @close(i32 %pw_fd)
  %f1bad = icmp slt i32 %pid1, 0
  br i1 %f1bad, label %parent_fail, label %parent_read
parent_fail:
  %pc2 = call i32 @close(i32 %pr_fd)
  ret i64 -1
parent_read:
  %gpid_p = alloca i32, align 4
  store i32 -1, ptr %gpid_p
  %rd = call i64 @read(i32 %pr_fd, ptr %gpid_p, i64 4)
  %pc3 = call i32 @close(i32 %pr_fd)
  %st_p = alloca i32, align 4
  %wr = call i32 @waitpid(i32 %pid1, ptr %st_p, i32 0)
  %got4 = icmp eq i64 %rd, 4
  br i1 %got4, label %ret_gpid, label %ret_neg
ret_gpid:
  %gpid = load i32, ptr %gpid_p
  %gok = icmp sgt i32 %gpid, 0
  %g64 = sext i32 %gpid to i64
  %res = select i1 %gok, i64 %g64, i64 -1
  ret i64 %res
}

define internal i64 @up_proc_spawn_detached(i64 %argv_h, ptr %cwd) {
entry:
  %r = tail call i64 @up_proc_spawn_detached_kv(i64 %argv_h, ptr %cwd, i64 0, i64 0)
  ret i64 %r
}

define internal i64 @up_proc_spawn_detached_kv(i64 %argv_h, ptr %cwd, i64 %keys_h, i64 %vals_h) {
entry:
  %lp = call ptr @up_deref(i64 %argv_h, i32 2147483647, i32 0, i32 0)
  %np = getelementptr %UpList, ptr %lp, i32 0, i32 1
  %argc = load i64, ptr %np
  %emp = icmp sle i64 %argc, 0
  br i1 %emp, label %ret_neg, label %do_spawn
ret_neg:
  ret i64 -1
do_spawn:
  %argv_arr = call ptr @up_proc_build_argv(i64 %argv_h)
  %has_env = icmp ne i64 %keys_h, 0
  %cnt_p = alloca i64, align 8
  store i64 0, ptr %cnt_p
  br i1 %has_env, label %env_lock_blk, label %do_spawn_call
env_lock_blk:
  %saved_e = call ptr @up_proc_env_begin(i64 %keys_h, i64 %vals_h, ptr %cnt_p)
  br label %do_spawn_call
do_spawn_call:
  %saved_phi = phi ptr [ null, %do_spawn ], [ %saved_e, %env_lock_blk ]
  %dpid = call i64 @up_proc_spawn_detached_raw(ptr %argv_arr, ptr %cwd)
  br i1 %has_env, label %env_unlock_blk, label %after_spawn
env_unlock_blk:
  %ecnt = load i64, ptr %cnt_p
  call void @up_proc_env_end(i64 %keys_h, ptr %saved_phi, i64 %ecnt)
  br label %after_spawn
after_spawn:
  call void @free(ptr %argv_arr)
  ret i64 %dpid
}


