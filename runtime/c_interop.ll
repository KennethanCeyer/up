; Pure LLVM 18 IR native C interop runtime for `import c`, `Ptr`, `CMem`, `@c.extern`, `@c.callback`, and `@c.struct`.
; Zero C runtime files; cross-platform across Linux (POSIX dlopen/pthread) and Windows (via win_compat.ll).

%UpCMem = type { ptr, i64 }
%UpCLibEnt = type { ptr, ptr }
%UpCThreadBox = type { ptr, ptr }

@.up_c_cmem_name = private unnamed_addr constant [5 x i8] c"CMem\00", align 1
@.up_c_err_oom  = private unnamed_addr constant [30 x i8] c"c.alloc: allocation too large\00", align 1
@.up_c_err_sym = private unnamed_addr constant [37 x i8] c"c.resolve: failed to load C symbol\0A\00\00", align 1
@.up_c_err_fmt = private unnamed_addr constant [41 x i8] c"up: @c.extern failed to resolve %s (%s)\0A\00", align 1

@up_c_lib_mtx = internal global [64 x i8] zeroinitializer, align 8
@up_c_lib_cnt = internal global i64 0, align 8
@up_c_lib_ents = internal global [128 x %UpCLibEnt] zeroinitializer, align 8
@up_c_lib_names = internal global [128 x [512 x i8]] zeroinitializer, align 1
@up_c_globals = internal global [256 x i64] zeroinitializer, align 8

; === Thread-safe dynamic library cache with `|`-separated fallback chain and `@reg:<alias>=<path>` registration ===

define internal ptr @up_c_open_lib(ptr %lib_spec) {
entry:
  %isnull = icmp eq ptr %lib_spec, null
  br i1 %isnull, label %open_self, label %check_empty
check_empty:
  %b0 = load i8, ptr %lib_spec
  %isempty = icmp eq i8 %b0, 0
  br i1 %isempty, label %open_self, label %check_reg
check_reg:
  %is_at = icmp eq i8 %b0, 64
  br i1 %is_at, label %check_reg_prefix, label %lock_cache
check_reg_prefix:
  %p1 = getelementptr i8, ptr %lib_spec, i64 1
  %b1 = load i8, ptr %p1
  %ok1 = icmp eq i8 %b1, 114
  br i1 %ok1, label %chk_r2, label %lock_cache
chk_r2:
  %p2 = getelementptr i8, ptr %lib_spec, i64 2
  %b2 = load i8, ptr %p2
  %ok2 = icmp eq i8 %b2, 101
  br i1 %ok2, label %chk_r3, label %lock_cache
chk_r3:
  %p3 = getelementptr i8, ptr %lib_spec, i64 3
  %b3 = load i8, ptr %p3
  %ok3 = icmp eq i8 %b3, 103
  br i1 %ok3, label %chk_r4, label %lock_cache
chk_r4:
  %p4 = getelementptr i8, ptr %lib_spec, i64 4
  %b4 = load i8, ptr %p4
  %ok4 = icmp eq i8 %b4, 58
  br i1 %ok4, label %reg_parse, label %lock_cache
reg_parse:
  %rlen = call i64 @strlen(ptr %lib_spec)
  br label %reg_eq_loop
reg_eq_loop:
  %ri = phi i64 [ 5, %reg_parse ], [ %ri_next, %reg_eq_step ]
  %rdone = icmp sge i64 %ri, %rlen
  br i1 %rdone, label %reg_fail, label %reg_eq_chk
reg_eq_chk:
  %rp = getelementptr i8, ptr %lib_spec, i64 %ri
  %rc = load i8, ptr %rp
  %is_eq = icmp eq i8 %rc, 61
  br i1 %is_eq, label %reg_found_eq, label %reg_eq_step
reg_eq_step:
  %ri_next = add i64 %ri, 1
  br label %reg_eq_loop
reg_fail:
  ret ptr null
reg_found_eq:
  %alen = sub i64 %ri, 5
  %alen_ok = icmp sgt i64 %alen, 0
  br i1 %alen_ok, label %reg_open, label %reg_fail
reg_open:
  %path_off = add i64 %ri, 1
  %path_p = getelementptr i8, ptr %lib_spec, i64 %path_off
  %pb0 = load i8, ptr %path_p
  %path_empty = icmp eq i8 %pb0, 0
  br i1 %path_empty, label %reg_open_self, label %reg_open_path
reg_open_self:
  %hreg_self = call ptr @dlopen(ptr null, i32 1)
  br label %reg_check_h
reg_open_path:
  %hreg_path = call ptr @dlopen(ptr %path_p, i32 1)
  br label %reg_check_h
reg_check_h:
  %hreg = phi ptr [ %hreg_self, %reg_open_self ], [ %hreg_path, %reg_open_path ]
  %hreg_ok = icmp ne ptr %hreg, null
  br i1 %hreg_ok, label %reg_store, label %reg_fail
reg_store:
  %abuf = alloca [512 x i8], align 1
  %a_too_big = icmp sgt i64 %alen, 511
  %acopy = select i1 %a_too_big, i64 511, i64 %alen
  %asrc = getelementptr i8, ptr %lib_spec, i64 5
  %amc = call ptr @memcpy(ptr %abuf, ptr %asrc, i64 %acopy)
  %anul = getelementptr i8, ptr %abuf, i64 %acopy
  store i8 0, ptr %anul
  %rlk = call i32 @pthread_mutex_lock(ptr @up_c_lib_mtx)
  %rcnt = load i64, ptr @up_c_lib_cnt
  br label %reg_scan
reg_scan:
  %rsi = phi i64 [ 0, %reg_store ], [ %rsi_next, %reg_scan_next ]
  %rs_done = icmp sge i64 %rsi, %rcnt
  br i1 %rs_done, label %reg_insert, label %reg_scan_body
reg_scan_body:
  %rkp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %rsi, i32 0
  %rk = load ptr, ptr %rkp
  %rcmp = call i32 @strcmp(ptr %rk, ptr %abuf)
  %rhit = icmp eq i32 %rcmp, 0
  br i1 %rhit, label %reg_update, label %reg_scan_next
reg_scan_next:
  %rsi_next = add i64 %rsi, 1
  br label %reg_scan
reg_update:
  %rhp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %rsi, i32 1
  store ptr %hreg, ptr %rhp
  %rul0 = call i32 @pthread_mutex_unlock(ptr @up_c_lib_mtx)
  ret ptr %hreg
reg_insert:
  %rroom = icmp slt i64 %rcnt, 128
  br i1 %rroom, label %reg_do_insert, label %reg_ret_done
reg_do_insert:
  %rkslot = getelementptr [128 x [512 x i8]], ptr @up_c_lib_names, i64 0, i64 %rcnt, i64 0
  %acopy1 = add i64 %acopy, 1
  %rkmc = call ptr @memcpy(ptr %rkslot, ptr %abuf, i64 %acopy1)
  %rekp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %rcnt, i32 0
  %rehp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %rcnt, i32 1
  store ptr %rkslot, ptr %rekp
  store ptr %hreg, ptr %rehp
  %rncnt = add i64 %rcnt, 1
  store i64 %rncnt, ptr @up_c_lib_cnt
  br label %reg_ret_done
reg_ret_done:
  %rul1 = call i32 @pthread_mutex_unlock(ptr @up_c_lib_mtx)
  ret ptr %hreg
open_self:
  %hs = call ptr @dlopen(ptr null, i32 1)
  ret ptr %hs
lock_cache:
  %lk = call i32 @pthread_mutex_lock(ptr @up_c_lib_mtx)
  %cnt = load i64, ptr @up_c_lib_cnt
  br label %scan_loop
scan_loop:
  %i = phi i64 [ 0, %lock_cache ], [ %inext, %scan_next ]
  %done = icmp sge i64 %i, %cnt
  br i1 %done, label %cache_miss, label %scan_body
scan_body:
  %kp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %i, i32 0
  %k = load ptr, ptr %kp
  %cmp = call i32 @strcmp(ptr %k, ptr %lib_spec)
  %hit = icmp eq i32 %cmp, 0
  br i1 %hit, label %cache_hit, label %scan_next
scan_next:
  %inext = add i64 %i, 1
  br label %scan_loop
cache_hit:
  %hp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %i, i32 1
  %hfound = load ptr, ptr %hp
  %ul0 = call i32 @pthread_mutex_unlock(ptr @up_c_lib_mtx)
  ret ptr %hfound
cache_miss:
  %cand = alloca [512 x i8], align 1
  %slen = call i64 @strlen(ptr %lib_spec)
  br label %split_loop
split_loop:
  %pos = phi i64 [ 0, %cache_miss ], [ %next_pos, %split_cont ]
  %at_end = icmp sge i64 %pos, %slen
  br i1 %at_end, label %store_null, label %find_bar
find_bar:
  br label %bar_loop
bar_loop:
  %j = phi i64 [ %pos, %find_bar ], [ %jnext, %bar_step ]
  %jend = icmp sge i64 %j, %slen
  br i1 %jend, label %try_cand, label %bar_check
bar_check:
  %cp = getelementptr i8, ptr %lib_spec, i64 %j
  %ch = load i8, ptr %cp
  %is_bar = icmp eq i8 %ch, 124
  br i1 %is_bar, label %try_cand, label %bar_step
bar_step:
  %jnext = add i64 %j, 1
  br label %bar_loop
try_cand:
  %clen0 = sub i64 %j, %pos
  %clen_ok = icmp sgt i64 %clen0, 0
  br i1 %clen_ok, label %do_open, label %split_cont
do_open:
  %too_big = icmp sgt i64 %clen0, 511
  %clen = select i1 %too_big, i64 511, i64 %clen0
  %srcp = getelementptr i8, ptr %lib_spec, i64 %pos
  %mc = call ptr @memcpy(ptr %cand, ptr %srcp, i64 %clen)
  %nul = getelementptr i8, ptr %cand, i64 %clen
  store i8 0, ptr %nul
  %htry = call ptr @dlopen(ptr %cand, i32 1)
  %opened = icmp ne ptr %htry, null
  br i1 %opened, label %store_found, label %split_cont
split_cont:
  %next_pos = add i64 %j, 1
  br label %split_loop
store_found:
  %has_room = icmp slt i64 %cnt, 128
  br i1 %has_room, label %do_store, label %ret_found
do_store:
  %k_too_big = icmp sgt i64 %slen, 511
  %klen = select i1 %k_too_big, i64 511, i64 %slen
  %kslot = getelementptr [128 x [512 x i8]], ptr @up_c_lib_names, i64 0, i64 %cnt, i64 0
  %kmc = call ptr @memcpy(ptr %kslot, ptr %lib_spec, i64 %klen)
  %knul = getelementptr i8, ptr %kslot, i64 %klen
  store i8 0, ptr %knul
  %ekp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %cnt, i32 0
  %ehp = getelementptr [128 x %UpCLibEnt], ptr @up_c_lib_ents, i64 0, i64 %cnt, i32 1
  store ptr %kslot, ptr %ekp
  store ptr %htry, ptr %ehp
  %ncnt = add i64 %cnt, 1
  store i64 %ncnt, ptr @up_c_lib_cnt
  br label %ret_found
ret_found:
  %ul1 = call i32 @pthread_mutex_unlock(ptr @up_c_lib_mtx)
  ret ptr %htry
store_null:
  %ul2 = call i32 @pthread_mutex_unlock(ptr @up_c_lib_mtx)
  ret ptr null
}

define internal i1 @up_c_has_lib(ptr %lib_spec) {
entry:
  %h = call ptr @up_c_open_lib(ptr %lib_spec)
  %ok = icmp ne ptr %h, null
  ret i1 %ok
}

define internal i64 @up_c_resolve(ptr %lib_spec, ptr %sym_name) {
entry:
  %h = call ptr @up_c_open_lib(ptr %lib_spec)
  %isnull = icmp eq ptr %h, null
  br i1 %isnull, label %ret0, label %lookup
lookup:
  %sym = call ptr @dlsym(ptr %h, ptr %sym_name)
  %addr = ptrtoint ptr %sym to i64
  ret i64 %addr
ret0:
  ret i64 0
}

define internal i1 @up_c_has_sym(ptr %lib_spec, ptr %sym_name) {
entry:
  %addr = call i64 @up_c_resolve(ptr %lib_spec, ptr %sym_name)
  %ok = icmp ne i64 %addr, 0
  ret i1 %ok
}

define internal ptr @up_c_resolve_or_fail(ptr %lib_spec, ptr %sym_name) {
entry:
  %addr = call i64 @up_c_resolve(ptr %lib_spec, ptr %sym_name)
  %z = icmp eq i64 %addr, 0
  br i1 %z, label %fail, label %ok
fail:
  %p0 = call i32 (ptr, ...) @printf(ptr @.up_c_err_fmt, ptr %sym_name, ptr %lib_spec)
  %fl = call i32 @fflush(ptr null)
  call void @up_fail(ptr @.up_c_err_sym, i32 0, i32 0)
  unreachable
ok:
  %fn = inttoptr i64 %addr to ptr
  ret ptr %fn
}

; === C string -> scope-owned up str ===

define internal ptr @up_c_copy_cstr(ptr %raw) {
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

; === Scope-managed CMem (typeID 2147483613) ===

define internal void @up_cmem_deinit(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483613, i32 0, i32 0)
  %dp = getelementptr %UpCMem, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  call void @free(ptr %d)
  store ptr null, ptr %dp
  ret void
}

define internal i64 @up_cmem_alloc(i64 %size) {
entry:
  %neg = icmp slt i64 %size, 0
  %len = select i1 %neg, i64 0, i64 %size
  %too_big = icmp ugt i64 %len, 1073741824
  br i1 %too_big, label %alloc_err, label %do_alloc
do_alloc:
  %alloc_n = add i64 %len, 1
  %buf = call ptr @calloc(i64 %alloc_n, i64 1)
  %isnull = icmp eq ptr %buf, null
  br i1 %isnull, label %alloc_err, label %ok
alloc_err:
  call void @up_throw_code_msg(i64 -1, ptr @.up_c_err_oom, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpCMem, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483613, ptr @.up_c_cmem_name, i64 %sz, ptr @up_cmem_deinit, ptr null, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %h, i32 2147483613, i32 0, i32 0)
  %dp = getelementptr %UpCMem, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpCMem, ptr %b, i32 0, i32 1
  store ptr %buf, ptr %dp
  store i64 %len, ptr %lp
  ret i64 %h
}

define internal i64 @up_cmem_ptr(i64 %h) alwaysinline {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483613, i32 0, i32 0)
  %dp = getelementptr %UpCMem, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  %a = ptrtoint ptr %d to i64
  ret i64 %a
}

define internal i64 @up_cmem_len(i64 %h) alwaysinline {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483613, i32 0, i32 0)
  %lp = getelementptr %UpCMem, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  ret i64 %n
}

define internal void @up_cmem_zero(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483613, i32 0, i32 0)
  %dp = getelementptr %UpCMem, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpCMem, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %dnull = icmp eq ptr %d, null
  %z = icmp sle i64 %n, 0
  %skip = or i1 %dnull, %z
  br i1 %skip, label %done, label %do_zero
do_zero:
  %ms = call ptr @memset(ptr %d, i32 0, i64 %n)
  br label %done
done:
  ret void
}

; === UTF-8 -> UTF-16LE encoding (supports 1/2/3/4-byte UTF-8 and surrogate pairs) ===

define internal i64 @up_ptr_write_utf16(i64 %dst_addr, i64 %off, ptr %utf8, i64 %max_units) {
entry:
  %bad_dst = icmp eq i64 %dst_addr, 0
  %bad_max = icmp sle i64 %max_units, 0
  %bad = or i1 %bad_dst, %bad_max
  br i1 %bad, label %ret0, label %start
ret0:
  ret i64 0
start:
  %base_i8 = inttoptr i64 %dst_addr to ptr
  %dst = getelementptr i8, ptr %base_i8, i64 %off
  %null_s = icmp eq ptr %utf8, null
  br i1 %null_s, label %term_empty, label %go
term_empty:
  store i16 0, ptr %dst
  ret i64 0
go:
  %slen = call i64 @strlen(ptr %utf8)
  %limit = sub i64 %max_units, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %go ], [ %i_next, %cont ]
  %o = phi i64 [ 0, %go ], [ %o_next, %cont ]
  %done_s = icmp sge i64 %i, %slen
  %done_o = icmp sge i64 %o, %limit
  %done = or i1 %done_s, %done_o
  br i1 %done, label %finish, label %decode
decode:
  %p0 = getelementptr i8, ptr %utf8, i64 %i
  %b0r = load i8, ptr %p0
  %b0 = zext i8 %b0r to i32
  %is1 = icmp ult i32 %b0, 128
  br i1 %is1, label %seq1, label %chk2
seq1:
  %u1 = trunc i32 %b0 to i16
  %wp1 = getelementptr i16, ptr %dst, i64 %o
  store i16 %u1, ptr %wp1
  %i1 = add i64 %i, 1
  %o1 = add i64 %o, 1
  br label %cont
chk2:
  %m2 = and i32 %b0, 224
  %is2 = icmp eq i32 %m2, 192
  %rem2 = add i64 %i, 1
  %ok2 = icmp slt i64 %rem2, %slen
  %do2 = and i1 %is2, %ok2
  br i1 %do2, label %seq2, label %chk3
seq2:
  %p21 = getelementptr i8, ptr %utf8, i64 %rem2
  %b21r = load i8, ptr %p21
  %b21 = zext i8 %b21r to i32
  %hi2 = shl i32 %b0, 6
  %hi2m = and i32 %hi2, 1984
  %lo2 = and i32 %b21, 63
  %cp2 = or i32 %hi2m, %lo2
  %u2 = trunc i32 %cp2 to i16
  %wp2 = getelementptr i16, ptr %dst, i64 %o
  store i16 %u2, ptr %wp2
  %i2 = add i64 %i, 2
  %o2 = add i64 %o, 1
  br label %cont
chk3:
  %m3 = and i32 %b0, 240
  %is3 = icmp eq i32 %m3, 224
  %rem3 = add i64 %i, 2
  %ok3 = icmp slt i64 %rem3, %slen
  %do3 = and i1 %is3, %ok3
  br i1 %do3, label %seq3, label %chk4
seq3:
  %idx31 = add i64 %i, 1
  %p31 = getelementptr i8, ptr %utf8, i64 %idx31
  %p32 = getelementptr i8, ptr %utf8, i64 %rem3
  %b31r = load i8, ptr %p31
  %b32r = load i8, ptr %p32
  %b31 = zext i8 %b31r to i32
  %b32 = zext i8 %b32r to i32
  %t3a0 = and i32 %b0, 15
  %t3a = shl i32 %t3a0, 12
  %t3b0 = and i32 %b31, 63
  %t3b = shl i32 %t3b0, 6
  %t3c = and i32 %b32, 63
  %t3ab = or i32 %t3a, %t3b
  %cp3 = or i32 %t3ab, %t3c
  %u3 = trunc i32 %cp3 to i16
  %wp3 = getelementptr i16, ptr %dst, i64 %o
  store i16 %u3, ptr %wp3
  %i3 = add i64 %i, 3
  %o3 = add i64 %o, 1
  br label %cont
chk4:
  %m4 = and i32 %b0, 248
  %is4 = icmp eq i32 %m4, 240
  %rem4 = add i64 %i, 3
  %ok4 = icmp slt i64 %rem4, %slen
  %room4 = add i64 %o, 1
  %ok4o = icmp slt i64 %room4, %limit
  %do4a = and i1 %is4, %ok4
  %do4 = and i1 %do4a, %ok4o
  br i1 %do4, label %seq4, label %seq_fallback
seq4:
  %idx41 = add i64 %i, 1
  %idx42 = add i64 %i, 2
  %p41 = getelementptr i8, ptr %utf8, i64 %idx41
  %p42 = getelementptr i8, ptr %utf8, i64 %idx42
  %p43 = getelementptr i8, ptr %utf8, i64 %rem4
  %b41r = load i8, ptr %p41
  %b42r = load i8, ptr %p42
  %b43r = load i8, ptr %p43
  %b41 = zext i8 %b41r to i32
  %b42 = zext i8 %b42r to i32
  %b43 = zext i8 %b43r to i32
  %t4a0 = and i32 %b0, 7
  %t4a = shl i32 %t4a0, 18
  %t4b0 = and i32 %b41, 63
  %t4b = shl i32 %t4b0, 12
  %t4c0 = and i32 %b42, 63
  %t4c = shl i32 %t4c0, 6
  %t4d = and i32 %b43, 63
  %t4ab = or i32 %t4a, %t4b
  %t4cd = or i32 %t4c, %t4d
  %cp4 = or i32 %t4ab, %t4cd
  %sub4 = sub i32 %cp4, 65536
  %hs0 = lshr i32 %sub4, 10
  %hs = add i32 %hs0, 55296
  %ls0 = and i32 %sub4, 1023
  %ls = add i32 %ls0, 56320
  %uhs = trunc i32 %hs to i16
  %uls = trunc i32 %ls to i16
  %wp4a = getelementptr i16, ptr %dst, i64 %o
  %wp4b = getelementptr i16, ptr %dst, i64 %room4
  store i16 %uhs, ptr %wp4a
  store i16 %uls, ptr %wp4b
  %i4 = add i64 %i, 4
  %o4 = add i64 %o, 2
  br label %cont
seq_fallback:
  %wpf = getelementptr i16, ptr %dst, i64 %o
  store i16 65533, ptr %wpf
  %ifb = add i64 %i, 1
  %ofb = add i64 %o, 1
  br label %cont
cont:
  %i_next = phi i64 [ %i1, %seq1 ], [ %i2, %seq2 ], [ %i3, %seq3 ], [ %i4, %seq4 ], [ %ifb, %seq_fallback ]
  %o_next = phi i64 [ %o1, %seq1 ], [ %o2, %seq2 ], [ %o3, %seq3 ], [ %o4, %seq4 ], [ %ofb, %seq_fallback ]
  br label %loop
finish:
  %wterm = getelementptr i16, ptr %dst, i64 %o
  store i16 0, ptr %wterm
  ret i64 %o
}

define internal i64 @up_cmem_utf16(ptr %utf8) {
entry:
  %null_s = icmp eq ptr %utf8, null
  br i1 %null_s, label %empty, label %alloc
empty:
  %he = call i64 @up_cmem_alloc(i64 2)
  ret i64 %he
alloc:
  %slen = call i64 @strlen(ptr %utf8)
  %max_u = add i64 %slen, 2
  %bytes = shl i64 %max_u, 1
  %h = call i64 @up_cmem_alloc(i64 %bytes)
  %p = call i64 @up_cmem_ptr(i64 %h)
  %wu = call i64 @up_ptr_write_utf16(i64 %p, i64 0, ptr %utf8, i64 %max_u)
  ret i64 %h
}

; === UTF-16LE -> UTF-8 decoding (supports surrogate pairs) ===

define internal ptr @up_ptr_read_utf16_n(i64 %src_addr, i64 %units) {
entry:
  %z = icmp eq i64 %src_addr, 0
  %zl = icmp sle i64 %units, 0
  %zh = icmp sgt i64 %units, 67108864
  %bad0 = or i1 %z, %zl
  %bad = or i1 %bad0, %zh
  br i1 %bad, label %ret_empty, label %start
ret_empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
start:
  %src = inttoptr i64 %src_addr to ptr
  %cap0 = mul i64 %units, 4
  %cap = add i64 %cap0, 4
  %buf = call ptr @malloc(i64 %cap)
  %bn = icmp eq ptr %buf, null
  br i1 %bn, label %ret_empty, label %loop
loop:
  %i = phi i64 [ 0, %start ], [ %i_next, %cont ]
  %o = phi i64 [ 0, %start ], [ %o_next, %cont ]
  %done = icmp sge i64 %i, %units
  br i1 %done, label %finish, label %body
body:
  %up = getelementptr i16, ptr %src, i64 %i
  %ur = load i16, ptr %up
  %u = zext i16 %ur to i32
  %is_hi1 = icmp uge i32 %u, 55296
  %is_hi2 = icmp ule i32 %u, 56319
  %is_hi = and i1 %is_hi1, %is_hi2
  %next_i = add i64 %i, 1
  %has_next = icmp slt i64 %next_i, %units
  %chk_sur = and i1 %is_hi, %has_next
  br i1 %chk_sur, label %load_lo, label %single_cp
load_lo:
  %up2 = getelementptr i16, ptr %src, i64 %next_i
  %u2r = load i16, ptr %up2
  %u2 = zext i16 %u2r to i32
  %is_lo1 = icmp uge i32 %u2, 56320
  %is_lo2 = icmp ule i32 %u2, 57343
  %is_lo = and i1 %is_lo1, %is_lo2
  br i1 %is_lo, label %sur_pair, label %single_cp
sur_pair:
  %hs = sub i32 %u, 55296
  %ls = sub i32 %u2, 56320
  %hsh = shl i32 %hs, 10
  %comb = or i32 %hsh, %ls
  %cp_sur = add i32 %comb, 65536
  %i_sur = add i64 %i, 2
  br label %encode_cp
single_cp:
  %i_sgl = add i64 %i, 1
  br label %encode_cp
encode_cp:
  %cp = phi i32 [ %cp_sur, %sur_pair ], [ %u, %single_cp ]
  %i_next = phi i64 [ %i_sur, %sur_pair ], [ %i_sgl, %single_cp ]
  %e1 = icmp ult i32 %cp, 128
  br i1 %e1, label %w1, label %chk_w2
w1:
  %c1 = trunc i32 %cp to i8
  %bp1 = getelementptr i8, ptr %buf, i64 %o
  store i8 %c1, ptr %bp1
  %o1 = add i64 %o, 1
  br label %cont
chk_w2:
  %e2 = icmp ult i32 %cp, 2048
  br i1 %e2, label %w2, label %chk_w3
w2:
  %w2a0 = lshr i32 %cp, 6
  %w2a1 = or i32 %w2a0, 192
  %w2b0 = and i32 %cp, 63
  %w2b1 = or i32 %w2b0, 128
  %c2a = trunc i32 %w2a1 to i8
  %c2b = trunc i32 %w2b1 to i8
  %bp2a = getelementptr i8, ptr %buf, i64 %o
  %o2p1 = add i64 %o, 1
  %bp2b = getelementptr i8, ptr %buf, i64 %o2p1
  store i8 %c2a, ptr %bp2a
  store i8 %c2b, ptr %bp2b
  %o2 = add i64 %o, 2
  br label %cont
chk_w3:
  %e3 = icmp ult i32 %cp, 65536
  br i1 %e3, label %w3, label %w4
w3:
  %w3a0 = lshr i32 %cp, 12
  %w3a1 = or i32 %w3a0, 224
  %w3b0 = lshr i32 %cp, 6
  %w3b1 = and i32 %w3b0, 63
  %w3b2 = or i32 %w3b1, 128
  %w3c0 = and i32 %cp, 63
  %w3c1 = or i32 %w3c0, 128
  %o3p1 = add i64 %o, 1
  %o3p2 = add i64 %o, 2
  %bp3a = getelementptr i8, ptr %buf, i64 %o
  %bp3b = getelementptr i8, ptr %buf, i64 %o3p1
  %bp3c = getelementptr i8, ptr %buf, i64 %o3p2
  %c3a = trunc i32 %w3a1 to i8
  %c3b = trunc i32 %w3b2 to i8
  %c3c = trunc i32 %w3c1 to i8
  store i8 %c3a, ptr %bp3a
  store i8 %c3b, ptr %bp3b
  store i8 %c3c, ptr %bp3c
  %o3 = add i64 %o, 3
  br label %cont
w4:
  %w4a0 = lshr i32 %cp, 18
  %w4a1 = or i32 %w4a0, 240
  %w4b0 = lshr i32 %cp, 12
  %w4b1 = and i32 %w4b0, 63
  %w4b2 = or i32 %w4b1, 128
  %w4c0 = lshr i32 %cp, 6
  %w4c1 = and i32 %w4c0, 63
  %w4c2 = or i32 %w4c1, 128
  %w4d0 = and i32 %cp, 63
  %w4d1 = or i32 %w4d0, 128
  %o4p1 = add i64 %o, 1
  %o4p2 = add i64 %o, 2
  %o4p3 = add i64 %o, 3
  %bp4a = getelementptr i8, ptr %buf, i64 %o
  %bp4b = getelementptr i8, ptr %buf, i64 %o4p1
  %bp4c = getelementptr i8, ptr %buf, i64 %o4p2
  %bp4d = getelementptr i8, ptr %buf, i64 %o4p3
  %c4a = trunc i32 %w4a1 to i8
  %c4b = trunc i32 %w4b2 to i8
  %c4c = trunc i32 %w4c2 to i8
  %c4d = trunc i32 %w4d1 to i8
  store i8 %c4a, ptr %bp4a
  store i8 %c4b, ptr %bp4b
  store i8 %c4c, ptr %bp4c
  store i8 %c4d, ptr %bp4d
  %o4 = add i64 %o, 4
  br label %cont
cont:
  %o_next = phi i64 [ %o1, %w1 ], [ %o2, %w2 ], [ %o3, %w3 ], [ %o4, %w4 ]
  br label %loop
finish:
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %o)
  call void @free(ptr %buf)
  ret ptr %res
}

define internal ptr @up_ptr_read_utf16(i64 %src_addr) {
entry:
  %z = icmp eq i64 %src_addr, 0
  br i1 %z, label %ret_empty, label %scan
ret_empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
scan:
  %src = inttoptr i64 %src_addr to ptr
  br label %len_loop
len_loop:
  %n = phi i64 [ 0, %scan ], [ %n1, %len_step ]
  %p = getelementptr i16, ptr %src, i64 %n
  %v = load i16, ptr %p
  %is0 = icmp eq i16 %v, 0
  br i1 %is0, label %decode, label %len_step
len_step:
  %n1 = add i64 %n, 1
  br label %len_loop
decode:
  %out = call ptr @up_ptr_read_utf16_n(i64 %src_addr, i64 %n)
  ret ptr %out
}

; === Ptr typed memory reads & writes ===

@.c_err_null_ptr = private unnamed_addr constant [33 x i8] c"E_NULL_PTR: null Ptr dereference\00", align 1

define internal void @up_ptr_check_nonnull(i64 %p) alwaysinline {
entry:
  %z = icmp eq i64 %p, 0
  br i1 %z, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.c_err_null_ptr, i32 0, i32 0)
  unreachable
ok:
  ret void
}

define internal i64 @up_ptr_read_i8(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i8, ptr %ep
  %r = sext i8 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_u8(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i8, ptr %ep
  %r = zext i8 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_i16(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i16, ptr %ep, align 1
  %r = sext i16 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_u16(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i16, ptr %ep, align 1
  %r = zext i16 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_u16_be(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %p0 = getelementptr i8, ptr %base, i64 %off
  %off1 = add i64 %off, 1
  %p1 = getelementptr i8, ptr %base, i64 %off1
  %b0 = load i8, ptr %p0
  %b1 = load i8, ptr %p1
  %z0 = zext i8 %b0 to i64
  %z1 = zext i8 %b1 to i64
  %s0 = shl i64 %z0, 8
  %r = or i64 %s0, %z1
  ret i64 %r
}

define internal i64 @up_ptr_read_i32(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i32, ptr %ep, align 1
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_u32(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i32, ptr %ep, align 1
  %r = zext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_ptr_read_u32_be(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %p0 = getelementptr i8, ptr %base, i64 %off
  %off1 = add i64 %off, 1
  %off2 = add i64 %off, 2
  %off3 = add i64 %off, 3
  %p1 = getelementptr i8, ptr %base, i64 %off1
  %p2 = getelementptr i8, ptr %base, i64 %off2
  %p3 = getelementptr i8, ptr %base, i64 %off3
  %b0 = load i8, ptr %p0
  %b1 = load i8, ptr %p1
  %b2 = load i8, ptr %p2
  %b3 = load i8, ptr %p3
  %z0 = zext i8 %b0 to i64
  %z1 = zext i8 %b1 to i64
  %z2 = zext i8 %b2 to i64
  %z3 = zext i8 %b3 to i64
  %s0 = shl i64 %z0, 24
  %s1 = shl i64 %z1, 16
  %s2 = shl i64 %z2, 8
  %a0 = or i64 %s0, %s1
  %a1 = or i64 %a0, %s2
  %r = or i64 %a1, %z3
  ret i64 %r
}

define internal i64 @up_ptr_read_i64(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load i64, ptr %ep, align 1
  ret i64 %v
}

define internal double @up_ptr_read_f32(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load float, ptr %ep, align 1
  %r = fpext float %v to double
  ret double %r
}

define internal double @up_ptr_read_f64(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load double, ptr %ep, align 1
  ret double %v
}

define internal i64 @up_ptr_read_ptr(i64 %p, i64 %off) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %v = load ptr, ptr %ep, align 1
  %r = ptrtoint ptr %v to i64
  ret i64 %r
}

define internal void @up_ptr_write_i8(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %t = trunc i64 %v to i8
  store i8 %t, ptr %ep
  ret void
}

define internal void @up_ptr_write_i16(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %t = trunc i64 %v to i16
  store i16 %t, ptr %ep, align 1
  ret void
}

define internal void @up_ptr_write_u16_be(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %p0 = getelementptr i8, ptr %base, i64 %off
  %off1 = add i64 %off, 1
  %p1 = getelementptr i8, ptr %base, i64 %off1
  %hi = lshr i64 %v, 8
  %b0 = trunc i64 %hi to i8
  %b1 = trunc i64 %v to i8
  store i8 %b0, ptr %p0
  store i8 %b1, ptr %p1
  ret void
}

define internal void @up_ptr_write_i32(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %t = trunc i64 %v to i32
  store i32 %t, ptr %ep, align 1
  ret void
}

define internal void @up_ptr_write_u32_be(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %p0 = getelementptr i8, ptr %base, i64 %off
  %off1 = add i64 %off, 1
  %off2 = add i64 %off, 2
  %off3 = add i64 %off, 3
  %p1 = getelementptr i8, ptr %base, i64 %off1
  %p2 = getelementptr i8, ptr %base, i64 %off2
  %p3 = getelementptr i8, ptr %base, i64 %off3
  %sh0 = lshr i64 %v, 24
  %sh1 = lshr i64 %v, 16
  %sh2 = lshr i64 %v, 8
  %b0 = trunc i64 %sh0 to i8
  %b1 = trunc i64 %sh1 to i8
  %b2 = trunc i64 %sh2 to i8
  %b3 = trunc i64 %v to i8
  store i8 %b0, ptr %p0
  store i8 %b1, ptr %p1
  store i8 %b2, ptr %p2
  store i8 %b3, ptr %p3
  ret void
}

define internal void @up_ptr_write_i64(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  store i64 %v, ptr %ep, align 1
  ret void
}

define internal void @up_ptr_write_f32(i64 %p, i64 %off, double %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %t = fptrunc double %v to float
  store float %t, ptr %ep, align 1
  ret void
}

define internal void @up_ptr_write_f64(i64 %p, i64 %off, double %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  store double %v, ptr %ep, align 1
  ret void
}

define internal void @up_ptr_write_ptr(i64 %p, i64 %off, i64 %v) alwaysinline {
entry:
  call void @up_ptr_check_nonnull(i64 %p)
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i8, ptr %base, i64 %off
  %vp = inttoptr i64 %v to ptr
  store ptr %vp, ptr %ep, align 1
  ret void
}

define internal ptr @up_ptr_read_str(i64 %p) {
entry:
  %raw = inttoptr i64 %p to ptr
  %out = call ptr @up_c_copy_cstr(ptr %raw)
  ret ptr %out
}

define internal ptr @up_ptr_read_str_n(i64 %p, i64 %n) {
entry:
  %z = icmp eq i64 %p, 0
  %zn = icmp sle i64 %n, 0
  %bad = or i1 %z, %zn
  br i1 %bad, label %empty, label %copy
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
copy:
  %raw = inttoptr i64 %p to ptr
  %out = call ptr @up_str_copy_scope(ptr %raw, i64 %n)
  ret ptr %out
}

define internal i64 @up_ptr_write_str(i64 %p, i64 %off, ptr %s) {
entry:
  %z = icmp eq i64 %p, 0
  br i1 %z, label %ret0, label %go
ret0:
  ret i64 0
go:
  %base = inttoptr i64 %p to ptr
  %dst = getelementptr i8, ptr %base, i64 %off
  %ns = icmp eq ptr %s, null
  br i1 %ns, label %empty, label %copy
empty:
  store i8 0, ptr %dst
  ret i64 0
copy:
  %n = call i64 @strlen(ptr %s)
  %n1 = add i64 %n, 1
  %mc = call ptr @memcpy(ptr %dst, ptr %s, i64 %n1)
  ret i64 %n
}

define internal void @up_ptr_copy_from(i64 %dst, i64 %src, i64 %n) {
entry:
  %zd = icmp eq i64 %dst, 0
  %zs = icmp eq i64 %src, 0
  %zn = icmp sle i64 %n, 0
  %b0 = or i1 %zd, %zs
  %b1 = or i1 %b0, %zn
  br i1 %b1, label %done, label %go
go:
  %dp = inttoptr i64 %dst to ptr
  %sp = inttoptr i64 %src to ptr
  %mv = call ptr @memmove(ptr %dp, ptr %sp, i64 %n)
  br label %done
done:
  ret void
}

define internal void @up_ptr_fill(i64 %dst, i64 %val, i64 %n) {
entry:
  %zd = icmp eq i64 %dst, 0
  %zn = icmp sle i64 %n, 0
  %bad = or i1 %zd, %zn
  br i1 %bad, label %done, label %go
go:
  %dp = inttoptr i64 %dst to ptr
  %v32 = trunc i64 %val to i32
  %ms = call ptr @memset(ptr %dp, i32 %v32, i64 %n)
  br label %done
done:
  ret void
}

; === Raw C heap helpers ===

define internal i64 @up_c_malloc(i64 %n) {
entry:
  %neg = icmp sle i64 %n, 0
  %sz = select i1 %neg, i64 1, i64 %n
  %p = call ptr @malloc(i64 %sz)
  %a = ptrtoint ptr %p to i64
  ret i64 %a
}

define internal i64 @up_c_calloc(i64 %cnt, i64 %sz) {
entry:
  %c0 = icmp sle i64 %cnt, 0
  %s0 = icmp sle i64 %sz, 0
  %cc = select i1 %c0, i64 1, i64 %cnt
  %ss = select i1 %s0, i64 1, i64 %sz
  %p = call ptr @calloc(i64 %cc, i64 %ss)
  %a = ptrtoint ptr %p to i64
  ret i64 %a
}

define internal i64 @up_c_realloc(i64 %p, i64 %n) {
entry:
  %neg = icmp slt i64 %n, 0
  br i1 %neg, label %ret0, label %go
ret0:
  ret i64 0
go:
  %op = inttoptr i64 %p to ptr
  %np = call ptr @realloc(ptr %op, i64 %n)
  %a = ptrtoint ptr %np to i64
  ret i64 %a
}

define internal void @up_c_free(i64 %p) {
entry:
  %z = icmp eq i64 %p, 0
  br i1 %z, label %done, label %go
go:
  %op = inttoptr i64 %p to ptr
  call void @free(ptr %op)
  br label %done
done:
  ret void
}

; === Atomic global pointer slots (0..255) for OS callbacks ===

define internal void @up_c_global_set(i64 %slot, i64 %val) {
entry:
  %ok1 = icmp sge i64 %slot, 0
  %ok2 = icmp slt i64 %slot, 256
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %do_set, label %done
do_set:
  %ep = getelementptr [256 x i64], ptr @up_c_globals, i64 0, i64 %slot
  store atomic i64 %val, ptr %ep release, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_c_global_get(i64 %slot) {
entry:
  %ok1 = icmp sge i64 %slot, 0
  %ok2 = icmp slt i64 %slot, 256
  %ok = and i1 %ok1, %ok2
  br i1 %ok, label %do_get, label %ret0
do_get:
  %ep = getelementptr [256 x i64], ptr @up_c_globals, i64 0, i64 %slot
  %v = load atomic i64, ptr %ep acquire, align 8
  ret i64 %v
ret0:
  ret i64 0
}

; === OS thread launch & join with clean up TLS teardown ===

define internal ptr @up_c_thread_trampoline(ptr %raw) {
entry:
  %fnp = getelementptr %UpCThreadBox, ptr %raw, i32 0, i32 0
  %argp = getelementptr %UpCThreadBox, ptr %raw, i32 0, i32 1
  %fn = load ptr, ptr %fnp
  %arg = load ptr, ptr %argp
  call void @free(ptr %raw)
  %res = call ptr %fn(ptr %arg)
  call void @up_thread_cleanup()
  ret ptr %res
}

define internal i64 @up_c_spawn_thread(i64 %fn_addr, i64 %arg) {
entry:
  %z = icmp eq i64 %fn_addr, 0
  br i1 %z, label %ret0, label %go
ret0:
  ret i64 0
go:
  %box = call ptr @malloc(i64 16)
  %fnp = getelementptr %UpCThreadBox, ptr %box, i32 0, i32 0
  %argp = getelementptr %UpCThreadBox, ptr %box, i32 0, i32 1
  %fn = inttoptr i64 %fn_addr to ptr
  %ap = inttoptr i64 %arg to ptr
  store ptr %fn, ptr %fnp
  store ptr %ap, ptr %argp
  %tid_slot = alloca i64, align 8
  store i64 0, ptr %tid_slot
  %rc = call i32 @pthread_create(ptr %tid_slot, ptr null, ptr @up_c_thread_trampoline, ptr %box)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %ret_tid, label %fail
fail:
  call void @free(ptr %box)
  ret i64 0
ret_tid:
  %tid = load i64, ptr %tid_slot
  ret i64 %tid
}

define internal i64 @up_c_join_thread(i64 %tid) {
entry:
  %z = icmp eq i64 %tid, 0
  br i1 %z, label %ret_err, label %go
ret_err:
  ret i64 -1
go:
  %rc = call i32 @pthread_join(i64 %tid, ptr null)
  %r = sext i32 %rc to i64
  ret i64 %r
}

; === Zero-copy Bytes and @cStruct payload pointer helpers ===

define internal i64 @up_c_bytes_ptr(i64 %h) alwaysinline {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpCMem, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  %a = ptrtoint ptr %d to i64
  ret i64 %a
}

define internal i64 @up_c_list_ptr(i64 %h) alwaysinline {
entry:
  %l = call ptr @up_deref(i64 %h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %l, i32 0, i32 0
  %d = load ptr, ptr %dp
  %a = ptrtoint ptr %d to i64
  ret i64 %a
}

define internal i64 @up_c_struct_ptr(i64 %h, i32 %tid) alwaysinline {
entry:
  %pay = call ptr @up_deref(i64 %h, i32 %tid, i32 0, i32 0)
  %a = ptrtoint ptr %pay to i64
  ret i64 %a
}

define internal void @up_c_load_struct(i64 %dst_h, i32 %tid, i64 %src_ptr, i64 %sz) {
entry:
  %z = icmp eq i64 %src_ptr, 0
  %zs = icmp sle i64 %sz, 0
  %bad = or i1 %z, %zs
  br i1 %bad, label %done, label %go
go:
  %pay = call ptr @up_deref(i64 %dst_h, i32 %tid, i32 0, i32 0)
  %sp = inttoptr i64 %src_ptr to ptr
  %mc = call ptr @memcpy(ptr %pay, ptr %sp, i64 %sz)
  br label %done
done:
  ret void
}

define internal void @up_c_store_struct(i64 %dst_ptr, i64 %src_h, i32 %tid, i64 %sz) {
entry:
  %z = icmp eq i64 %dst_ptr, 0
  %zs = icmp sle i64 %sz, 0
  %bad = or i1 %z, %zs
  br i1 %bad, label %done, label %go
go:
  %pay = call ptr @up_deref(i64 %src_h, i32 %tid, i32 0, i32 0)
  %dp = inttoptr i64 %dst_ptr to ptr
  %mc = call ptr @memcpy(ptr %dp, ptr %pay, i64 %sz)
  br label %done
done:
  ret void
}
