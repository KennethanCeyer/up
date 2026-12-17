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

; === CLI argc/argv global storage ===
@up_g_argc = internal global i32 0, align 4
@up_g_argv = internal global ptr null, align 8

; === Stdlib struct layouts ===
; UpCancelToken: { atomic i64 cancelled, atomic i64 deadline_ms }
%UpCancelToken = type { i64, i64 }
; UpFlowGroup: { ptr flows, i64 len, i64 cap, ptr token }
%UpFlowGroup = type { ptr, i64, i64, ptr }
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

; === Shared raw byte buffer helpers (used by StrBuf, replace, capture, Json, Regex) ===
define internal void @up_rawbuf_ensure(ptr %buf, i64 %need_cap) {
entry:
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
  br label %dbl_loop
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
  %z = icmp eq i64 %n, 0
  br i1 %z, label %done, label %work
work:
  %lp = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %len = load i64, ptr %lp
  %nlen = add i64 %len, %n
  %need = add i64 %nlen, 1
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

define internal i1 @up_str_starts_with(ptr %s, ptr %pre) inlinehint {
entry:
  %sl = call i64 @strlen(ptr %s)
  %pl = call i64 @strlen(ptr %pre)
  %too_long = icmp ugt i64 %pl, %sl
  br i1 %too_long, label %ret_f, label %cmp
cmp:
  %c = call i32 @memcmp(ptr %s, ptr %pre, i64 %pl)
  %eq = icmp eq i32 %c, 0
  ret i1 %eq
ret_f:
  ret i1 false
}

define internal i1 @up_str_ends_with(ptr %s, ptr %suf) inlinehint {
entry:
  %sl = call i64 @strlen(ptr %s)
  %pl = call i64 @strlen(ptr %suf)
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
  %sl = call i64 @strlen(ptr %s)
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
  br i1 %null, label %fail, label %parse
parse:
  %ep = alloca ptr, align 8
  store ptr null, ptr %ep, align 8
  %v = call i64 @strtoll(ptr %s, ptr %ep, i32 10)
  %end = load ptr, ptr %ep, align 8
  %no_adv = icmp eq ptr %end, %s
  br i1 %no_adv, label %fail, label %ws_loop
ws_loop:
  %p = phi ptr [ %end, %parse ], [ %pn, %ws_step ]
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
  ret i64 %v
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
  br i1 %no_adv, label %fail, label %ws_loop
ws_loop:
  %p = phi ptr [ %end, %parse ], [ %pn, %ws_step ]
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
define internal ptr @up_cancel_new() {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483631, ptr @.std_type_cancel, i64 16, ptr null, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483631, i32 0, i32 0)
  %p0 = getelementptr %UpCancelToken, ptr %p, i32 0, i32 0
  %p1 = getelementptr %UpCancelToken, ptr %p, i32 0, i32 1
  store atomic i64 0, ptr %p0 seq_cst, align 8
  store atomic i64 0, ptr %p1 seq_cst, align 8
  ret ptr %p
}

define internal ptr @up_cancel_trigger(ptr %tok) alwaysinline nounwind {
entry:
  %p0 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 0
  store atomic i64 1, ptr %p0 seq_cst, align 8
  ret ptr %tok
}

define internal ptr @up_cancel_after_ms(ptr %tok, i64 %ms) {
entry:
  %now = call i64 @up_clock_ms()
  %dl = add i64 %now, %ms
  %p1 = getelementptr %UpCancelToken, ptr %tok, i32 0, i32 1
  store atomic i64 %dl, ptr %p1 seq_cst, align 8
  ret ptr %tok
}

define internal i1 @up_cancel_is_cancelled(ptr %tok) {
entry:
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
  %tok = call ptr @up_cancel_new()
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483630, ptr @.std_type_fgroup, i64 32, ptr @up_fgroup_deinit, ptr null, i32 0, i32 0)
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %p0 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 0
  %p1 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 1
  %p2 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 2
  %p3 = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 3
  store ptr null, ptr %p0
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store ptr %tok, ptr %p3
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
  br i1 %done, label %ret, label %body
body:
  %tp = getelementptr ptr, ptr %arr, i64 %i
  %t = load ptr, ptr %tp
  call void @up_task_join_group(ptr %t)
  %i_n = add i64 %i, 1
  br label %loop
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
  %unjoined = icmp eq i8 %j, 0
  br i1 %unjoined, label %chk_done, label %scan_skip
chk_done:
  %is_d = call i1 @up_task_is_done(ptr %t)
  br i1 %is_d, label %found, label %still_run
found:
  call void @up_task_join_group(ptr %t)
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
  %tok = load ptr, ptr %tkp
  %r = call ptr @up_cancel_trigger(ptr %tok)
  ret i64 %h
}

define internal ptr @up_fgroup_token(i64 %h) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %tkp = getelementptr %UpFlowGroup, ptr %p, i32 0, i32 3
  %tok = load ptr, ptr %tkp
  ret ptr %tok
}

define internal ptr @up_fgroup_chan(i64 %h, i64 %cap) {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483630, i32 0, i32 0)
  %ch = call ptr @up_chan_new(i64 %cap)
  ret ptr %ch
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
  %is_j = icmp ne i8 %j, 0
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
  %n = call i64 @strlen(ptr %s)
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
  %n = call i64 @strlen(ptr %s)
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

define internal i64 @up_strbuf_append_byte(i64 %h, i8 %b) {
entry:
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
define internal i64 @up_fnv1a(ptr %s) alwaysinline nounwind memory(read) {
entry:
  br label %loop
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

define internal i64 @up_dynlib_call0(i64 %h, i64 %fn_addr) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn()
  ret i64 %r
}

define internal i64 @up_dynlib_call1(i64 %h, i64 %fn_addr, i64 %a1) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1)
  ret i64 %r
}

define internal i64 @up_dynlib_call2(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2)
  ret i64 %r
}

define internal i64 @up_dynlib_call3(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, i64 %a3) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2, i64 %a3)
  ret i64 %r
}

define internal i64 @up_dynlib_call_str1(i64 %h, i64 %fn_addr, ptr %s) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(ptr %s)
  ret i64 %r
}

define internal double @up_dynlib_call_f64_1(i64 %h, i64 %fn_addr, double %x) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call double %fn(double %x)
  ret double %r
}

define internal i64 @up_dynlib_call4(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, i64 %a3, i64 %a4) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, i64 %a2, i64 %a3, i64 %a4)
  ret i64 %r
}

define internal i64 @up_dynlib_call_str2(i64 %h, i64 %fn_addr, ptr %s1, ptr %s2) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(ptr %s1, ptr %s2)
  ret i64 %r
}

define internal i64 @up_dynlib_call_i64_str1(i64 %h, i64 %fn_addr, i64 %a1, ptr %s1) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %r = call i64 %fn(i64 %a1, ptr %s1)
  ret i64 %r
}

define internal i64 @up_dynlib_call_i64_2_str1(i64 %h, i64 %fn_addr, i64 %a1, i64 %a2, ptr %s1) alwaysinline {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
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
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn()
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call1_str(i64 %h, i64 %fn_addr, i64 %a1) {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(i64 %a1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_str1_str(i64 %h, i64 %fn_addr, ptr %s1) {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(ptr %s1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_str2_str(i64 %h, i64 %fn_addr, ptr %s1, ptr %s2) {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(ptr %s1, ptr %s2)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_dynlib_call_i64_str1_str(i64 %h, i64 %fn_addr, i64 %a1, ptr %s1) {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %err, label %do_call
err:
  call void @up_fail(ptr @.std_err_dlsym, i32 0, i32 0)
  unreachable
do_call:
  %fn = inttoptr i64 %fn_addr to ptr
  %raw = call ptr %fn(i64 %a1, ptr %s1)
  %out = call ptr @up_dynlib_copy_cstr(ptr %raw)
  ret ptr %out
}

