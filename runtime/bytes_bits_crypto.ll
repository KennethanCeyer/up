declare i64 @llvm.ctpop.i64(i64)
declare i64 @llvm.ctlz.i64(i64, i1)
declare i64 @llvm.cttz.i64(i64, i1)
declare i64 @llvm.fshl.i64(i64, i64, i64)
declare i64 @llvm.fshr.i64(i64, i64, i64)
declare i64 @llvm.bswap.i64(i64)
declare i32 @llvm.bswap.i32(i32)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg)
declare ptr @fopen(ptr, ptr)
declare i64 @fwrite(ptr, i64, i64, ptr)
declare i32 @fclose(ptr)

@.ext_assert_def  = private unnamed_addr constant [17 x i8] c"assertion failed\00", align 1
@.ext_bytes_name  = private unnamed_addr constant [6 x i8] c"Bytes\00", align 1
@.ext_bytes_oob   = private unnamed_addr constant [25 x i8] c"Bytes index out of range\00", align 1
@.ext_hex_digits  = private unnamed_addr constant [17 x i8] c"0123456789abcdef\00", align 1
@.ext_b64_table   = private unnamed_addr constant [65 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/\00", align 1
@.ext_urandom     = private unnamed_addr constant [13 x i8] c"/dev/urandom\00", align 1

; === Assert helper ===
define internal void @up_assert_fail(ptr %msg, i32 %line, i32 %col) noreturn {
entry:
  %is_null = icmp eq ptr %msg, null
  %use = select i1 %is_null, ptr @.ext_assert_def, ptr %msg
  call void @up_throw_code_msg(i64 -1, ptr %use, i32 %line, i32 %col)
  unreachable
}

; === Hardware bit operations (bits.*) ===
; Migrated to self-hosted `up` in `runtime/up/bits.up` -> `runtime/selfhost_up.ll` (v0.3.0).

; === Binary Bytes buffer (typeID 2147483620) ===
%UpBytes = type { ptr, i64 }

define internal void @up_bytes_deinit(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  call void @free(ptr %d)
  store ptr null, ptr %dp
  ret void
}

define internal i64 @up_bytes_alloc(i64 %n) {
entry:
  %neg = icmp slt i64 %n, 0
  %len = select i1 %neg, i64 0, i64 %n
  %too_big = icmp ugt i64 %len, 2147483648
  br i1 %too_big, label %err_big, label %do_alloc
err_big:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
do_alloc:
  %alloc_n = add i64 %len, 1
  %buf = call ptr @calloc(i64 %alloc_n, i64 1)
  %isnull = icmp eq ptr %buf, null
  br i1 %isnull, label %err_oom, label %ok_alloc
err_oom:
  call void @up_oom()
  unreachable
ok_alloc:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpBytes, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483620, ptr @.ext_bytes_name, i64 %sz, ptr @up_bytes_deinit, ptr null, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  store ptr %buf, ptr %dp
  store i64 %len, ptr %lp
  ret i64 %h
}

define internal i64 @up_bytes_from_str(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %h = call i64 @up_bytes_alloc(i64 %n)
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %cp, label %done
cp:
  %mc = call ptr @memcpy(ptr %d, ptr %s, i64 %n)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_bytes_from_static(ptr %s, i64 %n) {
entry:
  %h = call i64 @up_bytes_alloc(i64 %n)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %cp, label %done
cp:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  %mc = call ptr @memcpy(ptr %d, ptr %s, i64 %n)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_bytes_from_ptr(i64 %p_addr, i64 %n) {
entry:
  %isnull = icmp eq i64 %p_addr, 0
  %le0 = icmp sle i64 %n, 0
  %emp = or i1 %isnull, %le0
  br i1 %emp, label %ret_emp, label %do_cp
ret_emp:
  %eh = call i64 @up_bytes_alloc(i64 0)
  ret i64 %eh
do_cp:
  %p = inttoptr i64 %p_addr to ptr
  %h = call i64 @up_bytes_from_static(ptr %p, i64 %n)
  ret i64 %h
}

define internal ptr @up_bytes_export_raw(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %tot = add i64 %n, 8
  %raw = call ptr @malloc(i64 %tot)
  store i64 %n, ptr %raw
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %cp, label %done
cp:
  %dst = getelementptr i8, ptr %raw, i64 8
  %mc = call ptr @memcpy(ptr %dst, ptr %d, i64 %n)
  br label %done
done:
  ret ptr %raw
}

define internal i64 @up_bytes_copy_from_raw(ptr %raw) {
entry:
  %z = icmp eq ptr %raw, null
  br i1 %z, label %empty, label %ok
empty:
  %h0 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %h0
ok:
  %n = load i64, ptr %raw
  %src = getelementptr i8, ptr %raw, i64 8
  %h = call i64 @up_bytes_from_static(ptr %src, i64 %n)
  ret i64 %h
}

define internal i64 @up_bytes_import_raw(ptr %raw) {
entry:
  %h = call i64 @up_bytes_copy_from_raw(ptr %raw)
  %nz = icmp ne ptr %raw, null
  br i1 %nz, label %dofree, label %done
dofree:
  call void @free(ptr %raw)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_bytes_len(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  ret i64 %n
}

define internal i64 @up_bytes_get(i64 %h, i64 %i) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  %oob = icmp uge i64 %i, %n
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %d = load ptr, ptr %dp
  %p = getelementptr i8, ptr %d, i64 %i
  %v = load i8, ptr %p
  %v64 = zext i8 %v to i64
  ret i64 %v64
}

define internal i64 @up_bytes_set(i64 %h, i64 %i, i64 %v) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  %oob = icmp uge i64 %i, %n
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %d = load ptr, ptr %dp
  %p = getelementptr i8, ptr %d, i64 %i
  %v8 = trunc i64 %v to i8
  store i8 %v8, ptr %p
  ret i64 %h
}

define internal void @up_bytes_check_range(i64 %h, i64 %off, i64 %width) inlinehint {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %off, 0
  %too_small = icmp ult i64 %n, %width
  %bad0 = or i1 %neg, %too_small
  br i1 %bad0, label %err, label %chk_hi
chk_hi:
  %max_off = sub i64 %n, %width
  %oob = icmp ugt i64 %off, %max_off
  br i1 %oob, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  ret void
}

define internal i64 @up_bytes_read_u16_le(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 2)
  %b0 = call i64 @up_bytes_get(i64 %h, i64 %off)
  %o1 = add i64 %off, 1
  %b1 = call i64 @up_bytes_get(i64 %h, i64 %o1)
  %hi = shl i64 %b1, 8
  %r = or i64 %b0, %hi
  ret i64 %r
}

define internal i64 @up_bytes_write_u16_le(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 2)
  %lo = and i64 %v, 255
  %hi0 = lshr i64 %v, 8
  %hi = and i64 %hi0, 255
  %r0 = call i64 @up_bytes_set(i64 %h, i64 %off, i64 %lo)
  %o1 = add i64 %off, 1
  %r1 = call i64 @up_bytes_set(i64 %h, i64 %o1, i64 %hi)
  ret i64 %h
}

define internal i64 @up_bytes_read_i16_le(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u16_le(i64 %h, i64 %off)
  %t16 = trunc i64 %u to i16
  %s64 = sext i16 %t16 to i64
  ret i64 %s64
}

define internal i64 @up_bytes_write_i16_le(i64 %h, i64 %off, i64 %v) {
entry:
  %r = call i64 @up_bytes_write_u16_le(i64 %h, i64 %off, i64 %v)
  ret i64 %r
}

define internal i64 @up_bytes_read_u32_le(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 4)
  %b0 = call i64 @up_bytes_get(i64 %h, i64 %off)
  %o1 = add i64 %off, 1
  %b1 = call i64 @up_bytes_get(i64 %h, i64 %o1)
  %o2 = add i64 %off, 2
  %b2 = call i64 @up_bytes_get(i64 %h, i64 %o2)
  %o3 = add i64 %off, 3
  %b3 = call i64 @up_bytes_get(i64 %h, i64 %o3)
  %s1 = shl i64 %b1, 8
  %s2 = shl i64 %b2, 16
  %s3 = shl i64 %b3, 24
  %r0 = or i64 %b0, %s1
  %r1 = or i64 %r0, %s2
  %r2 = or i64 %r1, %s3
  ret i64 %r2
}

define internal i64 @up_bytes_write_u32_le(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 4)
  %v1 = lshr i64 %v, 8
  %v2 = lshr i64 %v, 16
  %v3 = lshr i64 %v, 24
  %r0 = call i64 @up_bytes_set(i64 %h, i64 %off, i64 %v)
  %o1 = add i64 %off, 1
  %r1 = call i64 @up_bytes_set(i64 %h, i64 %o1, i64 %v1)
  %o2 = add i64 %off, 2
  %r2 = call i64 @up_bytes_set(i64 %h, i64 %o2, i64 %v2)
  %o3 = add i64 %off, 3
  %r3 = call i64 @up_bytes_set(i64 %h, i64 %o3, i64 %v3)
  ret i64 %h
}

define internal i64 @up_bytes_read_u32_be(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 4)
  %b0 = call i64 @up_bytes_get(i64 %h, i64 %off)
  %o1 = add i64 %off, 1
  %b1 = call i64 @up_bytes_get(i64 %h, i64 %o1)
  %o2 = add i64 %off, 2
  %b2 = call i64 @up_bytes_get(i64 %h, i64 %o2)
  %o3 = add i64 %off, 3
  %b3 = call i64 @up_bytes_get(i64 %h, i64 %o3)
  %s0 = shl i64 %b0, 24
  %s1 = shl i64 %b1, 16
  %s2 = shl i64 %b2, 8
  %r0 = or i64 %s0, %s1
  %r1 = or i64 %r0, %s2
  %r2 = or i64 %r1, %b3
  ret i64 %r2
}

define internal i64 @up_bytes_write_u32_be(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 4)
  %v0 = lshr i64 %v, 24
  %v1 = lshr i64 %v, 16
  %v2 = lshr i64 %v, 8
  %r0 = call i64 @up_bytes_set(i64 %h, i64 %off, i64 %v0)
  %o1 = add i64 %off, 1
  %r1 = call i64 @up_bytes_set(i64 %h, i64 %o1, i64 %v1)
  %o2 = add i64 %off, 2
  %r2 = call i64 @up_bytes_set(i64 %h, i64 %o2, i64 %v2)
  %o3 = add i64 %off, 3
  %r3 = call i64 @up_bytes_set(i64 %h, i64 %o3, i64 %v)
  ret i64 %h
}

define internal i64 @up_bytes_slice(i64 %h, i64 %start, i64 %end) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %n = load i64, ptr %lp
  %s0 = icmp slt i64 %start, 0
  %s1 = select i1 %s0, i64 0, i64 %start
  %e0 = icmp sgt i64 %end, %n
  %e1 = select i1 %e0, i64 %n, i64 %end
  %bad = icmp sle i64 %e1, %s1
  %slen = sub i64 %e1, %s1
  %out_n = select i1 %bad, i64 0, i64 %slen
  %out = call i64 @up_bytes_alloc(i64 %out_n)
  %z = icmp eq i64 %out_n, 0
  br i1 %z, label %done, label %copy
copy:
  %ob = call ptr @up_deref(i64 %out, i32 2147483620, i32 0, i32 0)
  %odp = getelementptr %UpBytes, ptr %ob, i32 0, i32 0
  %od = load ptr, ptr %odp
  %sd = load ptr, ptr %dp
  %sp = getelementptr i8, ptr %sd, i64 %s1
  %mc = call ptr @memcpy(ptr %od, ptr %sp, i64 %out_n)
  br label %done
done:
  ret i64 %out
}

define internal i64 @up_bytes_copy_from(i64 %dst, i64 %doff, i64 %src, i64 %soff, i64 %n) {
entry:
  %neg_d = icmp slt i64 %doff, 0
  %neg_s = icmp slt i64 %soff, 0
  %neg_n = icmp slt i64 %n, 0
  %bad0 = or i1 %neg_d, %neg_s
  %bad1 = or i1 %bad0, %neg_n
  br i1 %bad1, label %err, label %chk_bounds
chk_bounds:
  %db = call ptr @up_deref(i64 %dst, i32 2147483620, i32 0, i32 0)
  %sb = call ptr @up_deref(i64 %src, i32 2147483620, i32 0, i32 0)
  %dlp = getelementptr %UpBytes, ptr %db, i32 0, i32 1
  %slp = getelementptr %UpBytes, ptr %sb, i32 0, i32 1
  %dlen = load i64, ptr %dlp
  %slen = load i64, ptr %slp
  %do_oob = icmp ugt i64 %doff, %dlen
  %so_oob = icmp ugt i64 %soff, %slen
  %oob0 = or i1 %do_oob, %so_oob
  br i1 %oob0, label %err, label %chk_rem
chk_rem:
  %drem = sub i64 %dlen, %doff
  %srem = sub i64 %slen, %soff
  %d_short = icmp ugt i64 %n, %drem
  %s_short = icmp ugt i64 %n, %srem
  %oob1 = or i1 %d_short, %s_short
  br i1 %oob1, label %err, label %do_copy
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
do_copy:
  %zero = icmp eq i64 %n, 0
  br i1 %zero, label %done, label %move_it
move_it:
  %dd = load ptr, ptr %db
  %sd = load ptr, ptr %sb
  %dp = getelementptr i8, ptr %dd, i64 %doff
  %sp = getelementptr i8, ptr %sd, i64 %soff
  %mc = call ptr @memmove(ptr %dp, ptr %sp, i64 %n)
  br label %done
done:
  ret i64 %n
}

define internal i64 @up_bytes_xor(i64 %ha, i64 %hb) {
entry:
  %ba = call ptr @up_deref(i64 %ha, i32 2147483620, i32 0, i32 0)
  %bb = call ptr @up_deref(i64 %hb, i32 2147483620, i32 0, i32 0)
  %da = load ptr, ptr %ba
  br label %prep
prep:
  %lap = getelementptr %UpBytes, ptr %ba, i32 0, i32 1
  %lbp = getelementptr %UpBytes, ptr %bb, i32 0, i32 1
  %na = load i64, ptr %lap
  %nb = load i64, ptr %lbp
  %db = load ptr, ptr %bb
  %out = call i64 @up_bytes_alloc(i64 %na)
  %ob = call ptr @up_deref(i64 %out, i32 2147483620, i32 0, i32 0)
  %do = load ptr, ptr %ob
  %zb = icmp eq i64 %nb, 0
  br i1 %zb, label %done, label %loop
loop:
  %i = phi i64 [ 0, %prep ], [ %i_n, %body ]
  %end = icmp uge i64 %i, %na
  br i1 %end, label %done, label %body
body:
  %pa = getelementptr i8, ptr %da, i64 %i
  %ib = urem i64 %i, %nb
  %pb = getelementptr i8, ptr %db, i64 %ib
  %po = getelementptr i8, ptr %do, i64 %i
  %va = load i8, ptr %pa
  %vb = load i8, ptr %pb
  %vx = xor i8 %va, %vb
  store i8 %vx, ptr %po
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

define internal ptr @up_bytes_to_str(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %s = call ptr @up_str_alloc(i64 %n)
  %mc = call ptr @memcpy(ptr %s, ptr %d, i64 %n)
  %z = getelementptr i8, ptr %s, i64 %n
  store i8 0, ptr %z
  %sl = call i64 @strlen(ptr %s)
  %has_nul = icmp ult i64 %sl, %n
  br i1 %has_nul, label %mark_nul, label %done
mark_nul:
  store atomic i8 1, ptr @up_g_has_nul_str monotonic, align 1
  br label %done
done:
  ret ptr %s
}

define internal ptr @up_bytes_read_str(i64 %h, i64 %off, i64 %slen) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %s0 = icmp slt i64 %off, 0
  %s1 = select i1 %s0, i64 0, i64 %off
  %past = icmp sge i64 %s1, %n
  %le0 = icmp sle i64 %slen, 0
  %empty = or i1 %past, %le0
  br i1 %empty, label %ret_empty, label %copy
ret_empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
copy:
  %rem = sub i64 %n, %s1
  %over = icmp sgt i64 %slen, %rem
  %cnt = select i1 %over, i64 %rem, i64 %slen
  %src = getelementptr i8, ptr %d, i64 %s1
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %cnt)
  %sl = call i64 @strlen(ptr %out)
  %has_nul = icmp ult i64 %sl, %cnt
  br i1 %has_nul, label %mark_nul, label %done
mark_nul:
  store atomic i8 1, ptr @up_g_has_nul_str monotonic, align 1
  br label %done
done:
  ret ptr %out
}

define internal ptr @up_raw_to_hex(ptr %d, i64 %n) {
entry:
  %n2 = shl i64 %n, 1
  %s = call ptr @up_str_alloc(i64 %n2)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %end = icmp uge i64 %i, %n
  br i1 %end, label %done, label %body
body:
  %bp = getelementptr i8, ptr %d, i64 %i
  %b = load i8, ptr %bp
  %b64 = zext i8 %b to i64
  %hi = lshr i64 %b64, 4
  %lo = and i64 %b64, 15
  %hp = getelementptr i8, ptr @.ext_hex_digits, i64 %hi
  %lp = getelementptr i8, ptr @.ext_hex_digits, i64 %lo
  %hc = load i8, ptr %hp
  %lc = load i8, ptr %lp
  %o0 = shl i64 %i, 1
  %o1 = add i64 %o0, 1
  %p0 = getelementptr i8, ptr %s, i64 %o0
  %p1 = getelementptr i8, ptr %s, i64 %o1
  store i8 %hc, ptr %p0
  store i8 %lc, ptr %p1
  %i_n = add i64 %i, 1
  br label %loop
done:
  %z = getelementptr i8, ptr %s, i64 %n2
  store i8 0, ptr %z
  ret ptr %s
}

define internal ptr @up_bytes_to_hex(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %s = call ptr @up_raw_to_hex(ptr %d, i64 %n)
  ret ptr %s
}

; === Native Cryptography (FIPS 180-4 SHA-256, HMAC-SHA256, ChaCha20, Base64, Hex, CSPRNG) ===
@.sha256_k = private unnamed_addr constant [64 x i32] [
  i32 1116352408, i32 1899447441, i32 -1245643825, i32 -373957723,
  i32 961987163, i32 1508970993, i32 -1841331548, i32 -1424204075,
  i32 -670586216, i32 310598401, i32 607225278, i32 1426881987,
  i32 1925078388, i32 -2132889090, i32 -1680079193, i32 -1046744716,
  i32 -459576895, i32 -272742522, i32 264347078, i32 604807628,
  i32 770255983, i32 1249150122, i32 1555081692, i32 1996064986,
  i32 -1740746414, i32 -1473132947, i32 -1341970488, i32 -1084653625,
  i32 -958395405, i32 -710438585, i32 113926993, i32 338241895,
  i32 666307205, i32 773529912, i32 1294757372, i32 1396182291,
  i32 1695183700, i32 1986661051, i32 -2117940946, i32 -1838011259,
  i32 -1564481375, i32 -1474664885, i32 -1035236496, i32 -949202525,
  i32 -778901479, i32 -694614492, i32 -200395387, i32 275423344,
  i32 430227734, i32 506948616, i32 659060556, i32 883997877,
  i32 958139571, i32 1322822218, i32 1537002063, i32 1747873779,
  i32 1955562222, i32 2024104815, i32 -2067236844, i32 -1933114872,
  i32 -1866530822, i32 -1538233109, i32 -1090935817, i32 -965641998
], align 4

define internal i32 @up_rotr32(i32 %x, i32 %n) alwaysinline nounwind {
entry:
  %r1 = lshr i32 %x, %n
  %m = sub i32 32, %n
  %r2 = shl i32 %x, %m
  %r = or i32 %r1, %r2
  ret i32 %r
}

define internal i32 @up_rotl32(i32 %x, i32 %n) alwaysinline nounwind {
entry:
  %r1 = shl i32 %x, %n
  %m = sub i32 32, %n
  %r2 = lshr i32 %x, %m
  %r = or i32 %r1, %r2
  ret i32 %r
}

define internal void @up_sha256_block(ptr %state, ptr %blk) {
entry:
  %w = alloca [64 x i32], align 4
  br label %load_loop
load_loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %load_body ]
  %ldone = icmp uge i64 %i, 16
  br i1 %ldone, label %exp_loop, label %load_body
load_body:
  %o = shl i64 %i, 2
  %p0 = getelementptr i8, ptr %blk, i64 %o
  %o1 = add i64 %o, 1
  %p1 = getelementptr i8, ptr %blk, i64 %o1
  %o2 = add i64 %o, 2
  %p2 = getelementptr i8, ptr %blk, i64 %o2
  %o3 = add i64 %o, 3
  %p3 = getelementptr i8, ptr %blk, i64 %o3
  %b0 = load i8, ptr %p0
  %b1 = load i8, ptr %p1
  %b2 = load i8, ptr %p2
  %b3 = load i8, ptr %p3
  %z0 = zext i8 %b0 to i32
  %z1 = zext i8 %b1 to i32
  %z2 = zext i8 %b2 to i32
  %z3 = zext i8 %b3 to i32
  %s0 = shl i32 %z0, 24
  %s1 = shl i32 %z1, 16
  %s2 = shl i32 %z2, 8
  %v0 = or i32 %s0, %s1
  %v1 = or i32 %v0, %s2
  %v2 = or i32 %v1, %z3
  %wp = getelementptr i32, ptr %w, i64 %i
  store i32 %v2, ptr %wp
  %i_n = add i64 %i, 1
  br label %load_loop
exp_loop:
  %j = phi i64 [ 16, %load_loop ], [ %j_n, %exp_body ]
  %edone = icmp uge i64 %j, 64
  br i1 %edone, label %init_vars, label %exp_body
exp_body:
  %jm15 = sub i64 %j, 15
  %jm2 = sub i64 %j, 2
  %jm16 = sub i64 %j, 16
  %jm7 = sub i64 %j, 7
  %wm15p = getelementptr i32, ptr %w, i64 %jm15
  %wm2p = getelementptr i32, ptr %w, i64 %jm2
  %wm16p = getelementptr i32, ptr %w, i64 %jm16
  %wm7p = getelementptr i32, ptr %w, i64 %jm7
  %wm15 = load i32, ptr %wm15p
  %wm2 = load i32, ptr %wm2p
  %wm16 = load i32, ptr %wm16p
  %wm7 = load i32, ptr %wm7p
  %s0a = call i32 @up_rotr32(i32 %wm15, i32 7)
  %s0b = call i32 @up_rotr32(i32 %wm15, i32 18)
  %s0c = lshr i32 %wm15, 3
  %s0x = xor i32 %s0a, %s0b
  %sig0 = xor i32 %s0x, %s0c
  %s1a = call i32 @up_rotr32(i32 %wm2, i32 17)
  %s1b = call i32 @up_rotr32(i32 %wm2, i32 19)
  %s1c = lshr i32 %wm2, 10
  %s1x = xor i32 %s1a, %s1b
  %sig1 = xor i32 %s1x, %s1c
  %sum0 = add i32 %wm16, %sig0
  %sum1 = add i32 %sum0, %wm7
  %sum2 = add i32 %sum1, %sig1
  %wjp = getelementptr i32, ptr %w, i64 %j
  store i32 %sum2, ptr %wjp
  %j_n = add i64 %j, 1
  br label %exp_loop
init_vars:
  %h0p = getelementptr i32, ptr %state, i64 0
  %h1p = getelementptr i32, ptr %state, i64 1
  %h2p = getelementptr i32, ptr %state, i64 2
  %h3p = getelementptr i32, ptr %state, i64 3
  %h4p = getelementptr i32, ptr %state, i64 4
  %h5p = getelementptr i32, ptr %state, i64 5
  %h6p = getelementptr i32, ptr %state, i64 6
  %h7p = getelementptr i32, ptr %state, i64 7
  %h0 = load i32, ptr %h0p
  %h1 = load i32, ptr %h1p
  %h2 = load i32, ptr %h2p
  %h3 = load i32, ptr %h3p
  %h4 = load i32, ptr %h4p
  %h5 = load i32, ptr %h5p
  %h6 = load i32, ptr %h6p
  %h7 = load i32, ptr %h7p
  br label %rounds
rounds:
  %r = phi i64 [ 0, %init_vars ], [ %r_n, %rbody ]
  %a = phi i32 [ %h0, %init_vars ], [ %a_n, %rbody ]
  %b = phi i32 [ %h1, %init_vars ], [ %a, %rbody ]
  %c = phi i32 [ %h2, %init_vars ], [ %b, %rbody ]
  %d = phi i32 [ %h3, %init_vars ], [ %c, %rbody ]
  %e = phi i32 [ %h4, %init_vars ], [ %e_n, %rbody ]
  %f = phi i32 [ %h5, %init_vars ], [ %e, %rbody ]
  %g = phi i32 [ %h6, %init_vars ], [ %f, %rbody ]
  %hh = phi i32 [ %h7, %init_vars ], [ %g, %rbody ]
  %rdone = icmp uge i64 %r, 64
  br i1 %rdone, label %finish, label %rbody
rbody:
  %e6 = call i32 @up_rotr32(i32 %e, i32 6)
  %e11 = call i32 @up_rotr32(i32 %e, i32 11)
  %e25 = call i32 @up_rotr32(i32 %e, i32 25)
  %S1x = xor i32 %e6, %e11
  %S1 = xor i32 %S1x, %e25
  %ef = and i32 %e, %f
  %ne = xor i32 %e, -1
  %neg = and i32 %ne, %g
  %ch = xor i32 %ef, %neg
  %krp = getelementptr i32, ptr @.sha256_k, i64 %r
  %kr = load i32, ptr %krp
  %wrp = getelementptr i32, ptr %w, i64 %r
  %wr = load i32, ptr %wrp
  %t1a = add i32 %hh, %S1
  %t1b = add i32 %t1a, %ch
  %t1c = add i32 %t1b, %kr
  %t1 = add i32 %t1c, %wr
  %a2 = call i32 @up_rotr32(i32 %a, i32 2)
  %a13 = call i32 @up_rotr32(i32 %a, i32 13)
  %a22 = call i32 @up_rotr32(i32 %a, i32 22)
  %S0x = xor i32 %a2, %a13
  %S0 = xor i32 %S0x, %a22
  %ab = and i32 %a, %b
  %ac = and i32 %a, %c
  %bc = and i32 %b, %c
  %m0 = xor i32 %ab, %ac
  %maj = xor i32 %m0, %bc
  %t2 = add i32 %S0, %maj
  %a_n = add i32 %t1, %t2
  %e_n = add i32 %d, %t1
  %r_n = add i64 %r, 1
  br label %rounds
finish:
  %nh0 = add i32 %h0, %a
  %nh1 = add i32 %h1, %b
  %nh2 = add i32 %h2, %c
  %nh3 = add i32 %h3, %d
  %nh4 = add i32 %h4, %e
  %nh5 = add i32 %h5, %f
  %nh6 = add i32 %h6, %g
  %nh7 = add i32 %h7, %hh
  store i32 %nh0, ptr %h0p
  store i32 %nh1, ptr %h1p
  store i32 %nh2, ptr %h2p
  store i32 %nh3, ptr %h3p
  store i32 %nh4, ptr %h4p
  store i32 %nh5, ptr %h5p
  store i32 %nh6, ptr %h6p
  store i32 %nh7, ptr %h7p
  ret void
}

define internal void @up_crypto_sha256_raw(ptr %data, i64 %len, ptr %out32) {
entry:
  %st = alloca [8 x i32], align 4
  store i32 1779033703, ptr %st
  %s1 = getelementptr i32, ptr %st, i64 1
  store i32 -1150833019, ptr %s1
  %s2 = getelementptr i32, ptr %st, i64 2
  store i32 1013904242, ptr %s2
  %s3 = getelementptr i32, ptr %st, i64 3
  store i32 -1521486534, ptr %s3
  %s4 = getelementptr i32, ptr %st, i64 4
  store i32 1359893119, ptr %s4
  %s5 = getelementptr i32, ptr %st, i64 5
  store i32 -1694144372, ptr %s5
  %s6 = getelementptr i32, ptr %st, i64 6
  store i32 528734635, ptr %s6
  %s7 = getelementptr i32, ptr %st, i64 7
  store i32 1541459225, ptr %s7
  ; Process full 64-byte chunks
  br label %full_loop
full_loop:
  %off = phi i64 [ 0, %entry ], [ %off_n, %full_body ]
  %rem = sub i64 %len, %off
  %has_blk = icmp uge i64 %rem, 64
  br i1 %has_blk, label %full_body, label %pad
full_body:
  %bp = getelementptr i8, ptr %data, i64 %off
  call void @up_sha256_block(ptr %st, ptr %bp)
  %off_n = add i64 %off, 64
  br label %full_loop
pad:
  %tail = call ptr @calloc(i64 128, i64 1)
  %has_rem = icmp ugt i64 %rem, 0
  br i1 %has_rem, label %cp_rem, label %set_bit
cp_rem:
  %sp = getelementptr i8, ptr %data, i64 %off
  %mc = call ptr @memcpy(ptr %tail, ptr %sp, i64 %rem)
  br label %set_bit
set_bit:
  %p80 = getelementptr i8, ptr %tail, i64 %rem
  store i8 -128, ptr %p80
  %two_blks = icmp uge i64 %rem, 56
  %len_off = select i1 %two_blks, i64 120, i64 56
  %bitlen = shl i64 %len, 3
  br label %len_loop
len_loop:
  %li = phi i64 [ 0, %set_bit ], [ %li_n, %len_body ]
  %ldone = icmp uge i64 %li, 8
  br i1 %ldone, label %fin_blks, label %len_body
len_body:
  %sh_amt = sub i64 7, %li
  %sh_bits = shl i64 %sh_amt, 3
  %bv = lshr i64 %bitlen, %sh_bits
  %b8 = trunc i64 %bv to i8
  %lo = add i64 %len_off, %li
  %lp = getelementptr i8, ptr %tail, i64 %lo
  store i8 %b8, ptr %lp
  %li_n = add i64 %li, 1
  br label %len_loop
fin_blks:
  call void @up_sha256_block(ptr %st, ptr %tail)
  br i1 %two_blks, label %blk2, label %emit_out
blk2:
  %t2 = getelementptr i8, ptr %tail, i64 64
  call void @up_sha256_block(ptr %st, ptr %t2)
  br label %emit_out
emit_out:
  call void @free(ptr %tail)
  br label %out_loop
out_loop:
  %oi = phi i64 [ 0, %emit_out ], [ %oi_n, %out_body ]
  %odone = icmp uge i64 %oi, 8
  br i1 %odone, label %ret_done, label %out_body
out_body:
  %stp = getelementptr i32, ptr %st, i64 %oi
  %sv = load i32, ptr %stp
  %oo = shl i64 %oi, 2
  %sv0 = lshr i32 %sv, 24
  %sv1 = lshr i32 %sv, 16
  %sv2 = lshr i32 %sv, 8
  %c0 = trunc i32 %sv0 to i8
  %c1 = trunc i32 %sv1 to i8
  %c2 = trunc i32 %sv2 to i8
  %c3 = trunc i32 %sv to i8
  %q0 = getelementptr i8, ptr %out32, i64 %oo
  %oo1 = add i64 %oo, 1
  %q1 = getelementptr i8, ptr %out32, i64 %oo1
  %oo2 = add i64 %oo, 2
  %q2 = getelementptr i8, ptr %out32, i64 %oo2
  %oo3 = add i64 %oo, 3
  %q3 = getelementptr i8, ptr %out32, i64 %oo3
  store i8 %c0, ptr %q0
  store i8 %c1, ptr %q1
  store i8 %c2, ptr %q2
  store i8 %c3, ptr %q3
  %oi_n = add i64 %oi, 1
  br label %out_loop
ret_done:
  ret void
}

define internal ptr @up_crypto_sha256(ptr %s) {
entry:
  %out = alloca [32 x i8], align 1
  %n = call i64 @up_str_len(ptr %s)
  call void @up_crypto_sha256_raw(ptr %s, i64 %n, ptr %out)
  %hex = call ptr @up_raw_to_hex(ptr %out, i64 32)
  ret ptr %hex
}

define internal ptr @up_crypto_hmac_sha256(ptr %key, ptr %msg) {
entry:
  %kblk = call ptr @calloc(i64 64, i64 1)
  %klen = call i64 @up_str_len(ptr %key)
  %long = icmp ugt i64 %klen, 64
  br i1 %long, label %hash_k, label %copy_k
hash_k:
  call void @up_crypto_sha256_raw(ptr %key, i64 %klen, ptr %kblk)
  br label %prep_pads
copy_k:
  %mc0 = call ptr @memcpy(ptr %kblk, ptr %key, i64 %klen)
  br label %prep_pads
prep_pads:
  %mlen = call i64 @up_str_len(ptr %msg)
  %in_sz = add i64 64, %mlen
  %inbuf = call ptr @malloc(i64 %in_sz)
  %outbuf = call ptr @malloc(i64 96)
  br label %pad_loop
pad_loop:
  %i = phi i64 [ 0, %prep_pads ], [ %i_n, %pad_body ]
  %pdone = icmp uge i64 %i, 64
  br i1 %pdone, label %do_hash, label %pad_body
pad_body:
  %kp = getelementptr i8, ptr %kblk, i64 %i
  %kb = load i8, ptr %kp
  %ib = xor i8 %kb, 54
  %ob = xor i8 %kb, 92
  %ip = getelementptr i8, ptr %inbuf, i64 %i
  %op = getelementptr i8, ptr %outbuf, i64 %i
  store i8 %ib, ptr %ip
  store i8 %ob, ptr %op
  %i_n = add i64 %i, 1
  br label %pad_loop
do_hash:
  %m_dst = getelementptr i8, ptr %inbuf, i64 64
  %mc1 = call ptr @memcpy(ptr %m_dst, ptr %msg, i64 %mlen)
  %ihash = getelementptr i8, ptr %outbuf, i64 64
  call void @up_crypto_sha256_raw(ptr %inbuf, i64 %in_sz, ptr %ihash)
  %fin = alloca [32 x i8], align 1
  call void @up_crypto_sha256_raw(ptr %outbuf, i64 96, ptr %fin)
  call void @free(ptr %kblk)
  call void @free(ptr %inbuf)
  call void @free(ptr %outbuf)
  %hex = call ptr @up_raw_to_hex(ptr %fin, i64 32)
  ret ptr %hex
}

define internal void @up_chacha_qr(ptr %s, i64 %ia, i64 %ib, i64 %ic, i64 %id) alwaysinline {
entry:
  %pa = getelementptr i32, ptr %s, i64 %ia
  %pb = getelementptr i32, ptr %s, i64 %ib
  %pc = getelementptr i32, ptr %s, i64 %ic
  %pd = getelementptr i32, ptr %s, i64 %id
  %a0 = load i32, ptr %pa
  %b0 = load i32, ptr %pb
  %c0 = load i32, ptr %pc
  %d0 = load i32, ptr %pd
  %a1 = add i32 %a0, %b0
  %dx1 = xor i32 %d0, %a1
  %d1 = call i32 @up_rotl32(i32 %dx1, i32 16)
  %c1 = add i32 %c0, %d1
  %bx1 = xor i32 %b0, %c1
  %b1 = call i32 @up_rotl32(i32 %bx1, i32 12)
  %a2 = add i32 %a1, %b1
  %dx2 = xor i32 %d1, %a2
  %d2 = call i32 @up_rotl32(i32 %dx2, i32 8)
  %c2 = add i32 %c1, %d2
  %bx2 = xor i32 %b1, %c2
  %b2 = call i32 @up_rotl32(i32 %bx2, i32 7)
  store i32 %a2, ptr %pa
  store i32 %b2, ptr %pb
  store i32 %c2, ptr %pc
  store i32 %d2, ptr %pd
  ret void
}

define internal i32 @up_load_u32_le_raw(ptr %p) alwaysinline nounwind {
entry:
  %p1 = getelementptr i8, ptr %p, i64 1
  %p2 = getelementptr i8, ptr %p, i64 2
  %p3 = getelementptr i8, ptr %p, i64 3
  %b0 = load i8, ptr %p
  %b1 = load i8, ptr %p1
  %b2 = load i8, ptr %p2
  %b3 = load i8, ptr %p3
  %z0 = zext i8 %b0 to i32
  %z1 = zext i8 %b1 to i32
  %z2 = zext i8 %b2 to i32
  %z3 = zext i8 %b3 to i32
  %s1 = shl i32 %z1, 8
  %s2 = shl i32 %z2, 16
  %s3 = shl i32 %z3, 24
  %r0 = or i32 %z0, %s1
  %r1 = or i32 %r0, %s2
  %r2 = or i32 %r1, %s3
  ret i32 %r2
}

define internal ptr @up_crypto_chacha20_xor(ptr %key, ptr %nonce, i64 %ctr, ptr %data) {
entry:
  %dlen = call i64 @up_str_len(ptr %data)
  %out = call ptr @up_str_alloc(i64 %dlen)
  ; Derive fixed 32-byte key via SHA-256 and 12-byte nonce via SHA-256 (accepts any key/nonce string safely!)
  %k32 = alloca [32 x i8], align 4
  %n32 = alloca [32 x i8], align 4
  %klen = call i64 @up_str_len(ptr %key)
  %nlen = call i64 @up_str_len(ptr %nonce)
  call void @up_crypto_sha256_raw(ptr %key, i64 %klen, ptr %k32)
  call void @up_crypto_sha256_raw(ptr %nonce, i64 %nlen, ptr %n32)
  %st = alloca [16 x i32], align 4
  %wk = alloca [16 x i32], align 4
  %ks = alloca [64 x i8], align 4
  ; ChaCha20 constants: "expand 32-byte k"
  store i32 1634760805, ptr %st
  %c1 = getelementptr i32, ptr %st, i64 1
  store i32 857760878, ptr %c1
  %c2 = getelementptr i32, ptr %st, i64 2
  store i32 2036477234, ptr %c2
  %c3 = getelementptr i32, ptr %st, i64 3
  store i32 1797285236, ptr %c3
  br label %kloop
kloop:
  %ki = phi i64 [ 0, %entry ], [ %ki_n, %kbody ]
  %kdone = icmp uge i64 %ki, 8
  br i1 %kdone, label %init_nonce, label %kbody
kbody:
  %ko = shl i64 %ki, 2
  %kp = getelementptr i8, ptr %k32, i64 %ko
  %kv = call i32 @up_load_u32_le_raw(ptr %kp)
  %si = add i64 %ki, 4
  %sp = getelementptr i32, ptr %st, i64 %si
  store i32 %kv, ptr %sp
  %ki_n = add i64 %ki, 1
  br label %kloop
init_nonce:
  %n0 = call i32 @up_load_u32_le_raw(ptr %n32)
  %np1 = getelementptr i8, ptr %n32, i64 4
  %n1 = call i32 @up_load_u32_le_raw(ptr %np1)
  %np2 = getelementptr i8, ptr %n32, i64 8
  %n2 = call i32 @up_load_u32_le_raw(ptr %np2)
  %s13 = getelementptr i32, ptr %st, i64 13
  %s14 = getelementptr i32, ptr %st, i64 14
  %s15 = getelementptr i32, ptr %st, i64 15
  store i32 %n0, ptr %s13
  store i32 %n1, ptr %s14
  store i32 %n2, ptr %s15
  %ctr32 = trunc i64 %ctr to i32
  br label %blk_loop
blk_loop:
  %off = phi i64 [ 0, %init_nonce ], [ %off_n, %blk_done ]
  %bc = phi i32 [ %ctr32, %init_nonce ], [ %bc_n, %blk_done ]
  %bdone = icmp uge i64 %off, %dlen
  br i1 %bdone, label %finish, label %blk_gen
blk_gen:
  %s12 = getelementptr i32, ptr %st, i64 12
  store i32 %bc, ptr %s12
  %mcw = call ptr @memcpy(ptr %wk, ptr %st, i64 64)
  br label %dr_loop
dr_loop:
  %dr = phi i64 [ 0, %blk_gen ], [ %dr_n, %dr_body ]
  %dr_end = icmp uge i64 %dr, 10
  br i1 %dr_end, label %add_st, label %dr_body
dr_body:
  call void @up_chacha_qr(ptr %wk, i64 0, i64 4, i64 8, i64 12)
  call void @up_chacha_qr(ptr %wk, i64 1, i64 5, i64 9, i64 13)
  call void @up_chacha_qr(ptr %wk, i64 2, i64 6, i64 10, i64 14)
  call void @up_chacha_qr(ptr %wk, i64 3, i64 7, i64 11, i64 15)
  call void @up_chacha_qr(ptr %wk, i64 0, i64 5, i64 10, i64 15)
  call void @up_chacha_qr(ptr %wk, i64 1, i64 6, i64 11, i64 12)
  call void @up_chacha_qr(ptr %wk, i64 2, i64 7, i64 8, i64 13)
  call void @up_chacha_qr(ptr %wk, i64 3, i64 4, i64 9, i64 14)
  %dr_n = add i64 %dr, 1
  br label %dr_loop
add_st:
  %ai = phi i64 [ 0, %dr_loop ], [ %ai_n, %add_body ]
  %adone = icmp uge i64 %ai, 16
  br i1 %adone, label %xor_loop, label %add_body
add_body:
  %wp = getelementptr i32, ptr %wk, i64 %ai
  %stp = getelementptr i32, ptr %st, i64 %ai
  %wv = load i32, ptr %wp
  %sv = load i32, ptr %stp
  %sum = add i32 %wv, %sv
  %kso = shl i64 %ai, 2
  %ks0 = getelementptr i8, ptr %ks, i64 %kso
  %kso1 = add i64 %kso, 1
  %ks1 = getelementptr i8, ptr %ks, i64 %kso1
  %kso2 = add i64 %kso, 2
  %ks2 = getelementptr i8, ptr %ks, i64 %kso2
  %kso3 = add i64 %kso, 3
  %ks3 = getelementptr i8, ptr %ks, i64 %kso3
  %sb0 = trunc i32 %sum to i8
  %sm1 = lshr i32 %sum, 8
  %sb1 = trunc i32 %sm1 to i8
  %sm2 = lshr i32 %sum, 16
  %sb2 = trunc i32 %sm2 to i8
  %sm3 = lshr i32 %sum, 24
  %sb3 = trunc i32 %sm3 to i8
  store i8 %sb0, ptr %ks0
  store i8 %sb1, ptr %ks1
  store i8 %sb2, ptr %ks2
  store i8 %sb3, ptr %ks3
  %ai_n = add i64 %ai, 1
  br label %add_st
xor_loop:
  %xi = phi i64 [ 0, %add_st ], [ %xi_n, %xor_body ]
  %pos = add i64 %off, %xi
  %xend1 = icmp uge i64 %xi, 64
  %xend2 = icmp uge i64 %pos, %dlen
  %xend = or i1 %xend1, %xend2
  br i1 %xend, label %blk_done, label %xor_body
xor_body:
  %dp = getelementptr i8, ptr %data, i64 %pos
  %kp2 = getelementptr i8, ptr %ks, i64 %xi
  %op = getelementptr i8, ptr %out, i64 %pos
  %dv = load i8, ptr %dp
  %kv2 = load i8, ptr %kp2
  %xv = xor i8 %dv, %kv2
  store i8 %xv, ptr %op
  %xi_n = add i64 %xi, 1
  br label %xor_loop
blk_done:
  %off_n = add i64 %off, 64
  %bc_n = add i32 %bc, 1
  br label %blk_loop
finish:
  %zp = getelementptr i8, ptr %out, i64 %dlen
  store i8 0, ptr %zp
  ret ptr %out
}

define internal i1 @up_os_csprng_fill(ptr %d, i64 %n) {
entry:
  %z = icmp sle i64 %n, 0
  br i1 %z, label %ret_ok, label %do_open
do_open:
  %fd = call i32 (ptr, i32, ...) @open(ptr @.ext_urandom, i32 0, i32 0)
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %rd_loop, label %ret_fail
rd_loop:
  %off = phi i64 [ 0, %do_open ], [ %off_n, %rd_cont ]
  %rd_done = icmp sge i64 %off, %n
  br i1 %rd_done, label %rd_close, label %rd_step
rd_step:
  %rem = sub i64 %n, %off
  %dst_p = getelementptr i8, ptr %d, i64 %off
  %got = call i64 @read(i32 %fd, ptr %dst_p, i64 %rem)
  %got_ok = icmp sgt i64 %got, 0
  br i1 %got_ok, label %rd_cont, label %rd_close
rd_cont:
  %off_n = add i64 %off, %got
  br label %rd_loop
rd_close:
  %cl = call i32 @close(i32 %fd)
  %got_all = icmp sge i64 %off, %n
  ret i1 %got_all
ret_ok:
  ret i1 true
ret_fail:
  ret i1 false
}

define internal i64 @up_crypto_random_bytes(i64 %n) {
entry:
  %h = call i64 @up_bytes_alloc(i64 %n)
  %z = icmp sle i64 %n, 0
  br i1 %z, label %done, label %fill
fill:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %d = load ptr, ptr %dp
  %cs_ok = call i1 @up_os_csprng_fill(ptr %d, i64 %n)
  br i1 %cs_ok, label %done, label %fb_init
fb_init:
  %ts = alloca %UpTimespec, align 8
  %seed = alloca [32 x i8], align 8
  %blk = alloca [32 x i8], align 8
  br label %fb_loop
fb_loop:
  %fo = phi i64 [ 0, %fb_init ], [ %fo_n, %fb_copy ]
  %fdone = icmp sge i64 %fo, %n
  br i1 %fdone, label %done, label %fb_gen
fb_gen:
  %ck = call i32 @clock_gettime(i32 0, ptr %ts)
  %ctr = atomicrmw add ptr @up_g_rng_ctr, i64 1 seq_cst, align 8
  %s0 = getelementptr i64, ptr %seed, i64 0
  %s1 = getelementptr i64, ptr %seed, i64 1
  %s2 = getelementptr i64, ptr %seed, i64 2
  %s3 = getelementptr i64, ptr %seed, i64 3
  %t0p = getelementptr i64, ptr %ts, i64 0
  %t1p = getelementptr i64, ptr %ts, i64 1
  %t0 = load i64, ptr %t0p
  %t1 = load i64, ptr %t1p
  store i64 %t0, ptr %s0
  store i64 %t1, ptr %s1
  store i64 %ctr, ptr %s2
  store i64 %fo, ptr %s3
  call void @up_crypto_sha256_raw(ptr %seed, i64 32, ptr %blk)
  %remf = sub i64 %n, %fo
  %gt32 = icmp ugt i64 %remf, 32
  %take = select i1 %gt32, i64 32, i64 %remf
  %fdst = getelementptr i8, ptr %d, i64 %fo
  %mc = call ptr @memcpy(ptr %fdst, ptr %blk, i64 %take)
  br label %fb_copy
fb_copy:
  %fo_n = add i64 %fo, 32
  br label %fb_loop
done:
  ret i64 %h
}

define internal ptr @up_crypto_hex_enc(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %hex = call ptr @up_raw_to_hex(ptr %s, i64 %n)
  ret ptr %hex
}

define internal i8 @up_hex_val(i8 %c) alwaysinline nounwind {
entry:
  %is_d = icmp uge i8 %c, 48
  %is_d2 = icmp ule i8 %c, 57
  %dig = and i1 %is_d, %is_d2
  br i1 %dig, label %r_d, label %chk_lo
r_d:
  %v0 = sub i8 %c, 48
  ret i8 %v0
chk_lo:
  %is_l = icmp uge i8 %c, 97
  %is_l2 = icmp ule i8 %c, 102
  %lo = and i1 %is_l, %is_l2
  br i1 %lo, label %r_l, label %chk_up
r_l:
  %v1 = sub i8 %c, 87
  ret i8 %v1
chk_up:
  %is_u = icmp uge i8 %c, 65
  %is_u2 = icmp ule i8 %c, 70
  %up = and i1 %is_u, %is_u2
  br i1 %up, label %r_u, label %r_z
r_u:
  %v2 = sub i8 %c, 55
  ret i8 %v2
r_z:
  ret i8 0
}

define internal ptr @up_crypto_hex_dec(ptr %hex) {
entry:
  %hn = call i64 @up_str_len(ptr %hex)
  %n = lshr i64 %hn, 1
  %out = call ptr @up_str_alloc(i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %end = icmp uge i64 %i, %n
  br i1 %end, label %done, label %body
body:
  %o0 = shl i64 %i, 1
  %o1 = add i64 %o0, 1
  %p0 = getelementptr i8, ptr %hex, i64 %o0
  %p1 = getelementptr i8, ptr %hex, i64 %o1
  %c0 = load i8, ptr %p0
  %c1 = load i8, ptr %p1
  %h0 = call i8 @up_hex_val(i8 %c0)
  %h1 = call i8 @up_hex_val(i8 %c1)
  %hi = shl i8 %h0, 4
  %bv = or i8 %hi, %h1
  %op = getelementptr i8, ptr %out, i64 %i
  store i8 %bv, ptr %op
  %i_n = add i64 %i, 1
  br label %loop
done:
  %z = getelementptr i8, ptr %out, i64 %n
  store i8 0, ptr %z
  ret ptr %out
}

define internal ptr @up_crypto_b64_enc(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %n2 = add i64 %n, 2
  %grp = udiv i64 %n2, 3
  %olen = mul i64 %grp, 4
  %out = call ptr @up_str_alloc(i64 %olen)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %o = phi i64 [ 0, %entry ], [ %o_n, %latch ]
  %end = icmp uge i64 %i, %n
  br i1 %end, label %done, label %body
body:
  %p0 = getelementptr i8, ptr %s, i64 %i
  %b0 = load i8, ptr %p0
  %z0 = zext i8 %b0 to i64
  %i1 = add i64 %i, 1
  %has1 = icmp ult i64 %i1, %n
  br i1 %has1, label %ld1, label %n1
ld1:
  %p1 = getelementptr i8, ptr %s, i64 %i1
  %b1 = load i8, ptr %p1
  %z1a = zext i8 %b1 to i64
  br label %chk2
n1:
  br label %chk2
chk2:
  %z1 = phi i64 [ %z1a, %ld1 ], [ 0, %n1 ]
  %i2 = add i64 %i, 2
  %has2 = icmp ult i64 %i2, %n
  br i1 %has2, label %ld2, label %n2b
ld2:
  %p2 = getelementptr i8, ptr %s, i64 %i2
  %b2 = load i8, ptr %p2
  %z2a = zext i8 %b2 to i64
  br label %emit
n2b:
  br label %emit
emit:
  %z2 = phi i64 [ %z2a, %ld2 ], [ 0, %n2b ]
  %t0 = shl i64 %z0, 16
  %t1 = shl i64 %z1, 8
  %t01 = or i64 %t0, %t1
  %tr = or i64 %t01, %z2
  %idx0 = lshr i64 %tr, 18
  %idx1a = lshr i64 %tr, 12
  %idx1 = and i64 %idx1a, 63
  %idx2a = lshr i64 %tr, 6
  %idx2 = and i64 %idx2a, 63
  %idx3 = and i64 %tr, 63
  %tp0 = getelementptr i8, ptr @.ext_b64_table, i64 %idx0
  %tp1 = getelementptr i8, ptr @.ext_b64_table, i64 %idx1
  %tp2 = getelementptr i8, ptr @.ext_b64_table, i64 %idx2
  %tp3 = getelementptr i8, ptr @.ext_b64_table, i64 %idx3
  %ch0 = load i8, ptr %tp0
  %ch1 = load i8, ptr %tp1
  %ch2a = load i8, ptr %tp2
  %ch3a = load i8, ptr %tp3
  %ch2 = select i1 %has1, i8 %ch2a, i8 61
  %ch3 = select i1 %has2, i8 %ch3a, i8 61
  %op0 = getelementptr i8, ptr %out, i64 %o
  %o1 = add i64 %o, 1
  %op1 = getelementptr i8, ptr %out, i64 %o1
  %o2 = add i64 %o, 2
  %op2 = getelementptr i8, ptr %out, i64 %o2
  %o3 = add i64 %o, 3
  %op3 = getelementptr i8, ptr %out, i64 %o3
  store i8 %ch0, ptr %op0
  store i8 %ch1, ptr %op1
  store i8 %ch2, ptr %op2
  store i8 %ch3, ptr %op3
  br label %latch
latch:
  %i_n = add i64 %i, 3
  %o_n = add i64 %o, 4
  br label %loop
done:
  %zp = getelementptr i8, ptr %out, i64 %olen
  store i8 0, ptr %zp
  ret ptr %out
}

define internal i64 @up_b64_idx(i8 %c) alwaysinline nounwind {
entry:
  %u0 = icmp uge i8 %c, 65
  %u1 = icmp ule i8 %c, 90
  %is_u = and i1 %u0, %u1
  br i1 %is_u, label %ru, label %cl
ru:
  %vu = sub i8 %c, 65
  %vu64 = zext i8 %vu to i64
  ret i64 %vu64
cl:
  %l0 = icmp uge i8 %c, 97
  %l1 = icmp ule i8 %c, 122
  %is_l = and i1 %l0, %l1
  br i1 %is_l, label %rl, label %cd
rl:
  %vl = sub i8 %c, 71
  %vl64 = zext i8 %vl to i64
  ret i64 %vl64
cd:
  %d0 = icmp uge i8 %c, 48
  %d1 = icmp ule i8 %c, 57
  %is_d = and i1 %d0, %d1
  br i1 %is_d, label %rd, label %cp
rd:
  %vd = add i8 %c, 4
  %vd64 = zext i8 %vd to i64
  ret i64 %vd64
cp:
  %is_p = icmp eq i8 %c, 43
  br i1 %is_p, label %rp, label %cs
rp:
  ret i64 62
cs:
  %is_s = icmp eq i8 %c, 47
  br i1 %is_s, label %rs, label %rz
rs:
  ret i64 63
rz:
  ret i64 0
}

define internal ptr @up_crypto_b64_dec(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %grps = udiv i64 %n, 4
  %rem = urem i64 %n, 4
  %rem_bytes0 = icmp eq i64 %rem, 2
  %rem_bytes1 = icmp eq i64 %rem, 3
  %rb_a = select i1 %rem_bytes0, i64 1, i64 0
  %rem_extra = select i1 %rem_bytes1, i64 2, i64 %rb_a
  %raw_len = mul i64 %grps, 3
  %has_grp = icmp ugt i64 %grps, 0
  br i1 %has_grp, label %chk_pad, label %do_alloc
chk_pad:
  %last_base = shl i64 %grps, 2
  %p2_idx = sub i64 %last_base, 2
  %p3_idx = sub i64 %last_base, 1
  %pp2 = getelementptr i8, ptr %s, i64 %p2_idx
  %pp3 = getelementptr i8, ptr %s, i64 %p3_idx
  %pc2 = load i8, ptr %pp2
  %pc3 = load i8, ptr %pp3
  %is_p2 = icmp eq i8 %pc2, 61
  %is_p3 = icmp eq i8 %pc3, 61
  %sub_p3 = select i1 %is_p3, i64 1, i64 0
  %pad_sub = select i1 %is_p2, i64 2, i64 %sub_p3
  %adj_len = sub i64 %raw_len, %pad_sub
  br label %do_alloc
do_alloc:
  %base_len = phi i64 [ 0, %entry ], [ %adj_len, %chk_pad ]
  %exact_len = add i64 %base_len, %rem_extra
  %tmp_sz = add i64 %exact_len, 1
  %out = call ptr @calloc(i64 %tmp_sz, i64 1)
  %out_null = icmp eq ptr %out, null
  br i1 %out_null, label %ret_emp, label %loop
ret_emp:
  ret ptr @.rt_str_empty
loop:
  %i = phi i64 [ 0, %do_alloc ], [ %i_n, %latch ]
  %o = phi i64 [ 0, %do_alloc ], [ %o_n, %latch ]
  %i3 = add i64 %i, 3
  %end = icmp uge i64 %i3, %n
  br i1 %end, label %chk_tail, label %body
body:
  %p0 = getelementptr i8, ptr %s, i64 %i
  %i1 = add i64 %i, 1
  %p1 = getelementptr i8, ptr %s, i64 %i1
  %i2 = add i64 %i, 2
  %p2 = getelementptr i8, ptr %s, i64 %i2
  %p3 = getelementptr i8, ptr %s, i64 %i3
  %c0 = load i8, ptr %p0
  %c1 = load i8, ptr %p1
  %c2 = load i8, ptr %p2
  %c3 = load i8, ptr %p3
  %v0 = call i64 @up_b64_idx(i8 %c0)
  %v1 = call i64 @up_b64_idx(i8 %c1)
  %v2 = call i64 @up_b64_idx(i8 %c2)
  %v3 = call i64 @up_b64_idx(i8 %c3)
  %t0 = shl i64 %v0, 18
  %t1 = shl i64 %v1, 12
  %t2 = shl i64 %v2, 6
  %a0 = or i64 %t0, %t1
  %a1 = or i64 %a0, %t2
  %tr = or i64 %a1, %v3
  %b0a = lshr i64 %tr, 16
  %b0 = trunc i64 %b0a to i8
  %op0 = getelementptr i8, ptr %out, i64 %o
  store i8 %b0, ptr %op0
  %o1 = add i64 %o, 1
  %pad2 = icmp eq i8 %c2, 61
  br i1 %pad2, label %done_pad2, label %w2
done_pad2:
  br label %done
w2:
  %b1a = lshr i64 %tr, 8
  %b1 = trunc i64 %b1a to i8
  %op1 = getelementptr i8, ptr %out, i64 %o1
  store i8 %b1, ptr %op1
  %o2 = add i64 %o1, 1
  %pad3 = icmp eq i8 %c3, 61
  br i1 %pad3, label %done_pad3, label %w3
done_pad3:
  br label %done
w3:
  %b2 = trunc i64 %tr to i8
  %op2 = getelementptr i8, ptr %out, i64 %o2
  store i8 %b2, ptr %op2
  %o3 = add i64 %o2, 1
  br label %latch
latch:
  %o_n = phi i64 [ %o3, %w3 ]
  %i_n = add i64 %i, 4
  br label %loop
chk_tail:
  %tail_rem = sub i64 %n, %i
  %has_tail2 = icmp uge i64 %tail_rem, 2
  br i1 %has_tail2, label %tail_do, label %done
tail_do:
  %tp0 = getelementptr i8, ptr %s, i64 %i
  %ti1 = add i64 %i, 1
  %tp1 = getelementptr i8, ptr %s, i64 %ti1
  %tc0 = load i8, ptr %tp0
  %tc1 = load i8, ptr %tp1
  %tv0 = call i64 @up_b64_idx(i8 %tc0)
  %tv1 = call i64 @up_b64_idx(i8 %tc1)
  %tt0 = shl i64 %tv0, 18
  %tt1 = shl i64 %tv1, 12
  %has_tail3 = icmp eq i64 %tail_rem, 3
  br i1 %has_tail3, label %tail3, label %tail2
tail2:
  %ttr2 = or i64 %tt0, %tt1
  %tb0a = lshr i64 %ttr2, 16
  %tb0 = trunc i64 %tb0a to i8
  %top0 = getelementptr i8, ptr %out, i64 %o
  store i8 %tb0, ptr %top0
  %to1 = add i64 %o, 1
  br label %done
tail3:
  %ti2 = add i64 %i, 2
  %tp2 = getelementptr i8, ptr %s, i64 %ti2
  %tc2 = load i8, ptr %tp2
  %tv2 = call i64 @up_b64_idx(i8 %tc2)
  %tt2 = shl i64 %tv2, 6
  %tta = or i64 %tt0, %tt1
  %ttr3 = or i64 %tta, %tt2
  %tb0b = lshr i64 %ttr3, 16
  %tb0c = trunc i64 %tb0b to i8
  %top0b = getelementptr i8, ptr %out, i64 %o
  store i8 %tb0c, ptr %top0b
  %to1b = add i64 %o, 1
  %tb1a = lshr i64 %ttr3, 8
  %tb1 = trunc i64 %tb1a to i8
  %top1b = getelementptr i8, ptr %out, i64 %to1b
  store i8 %tb1, ptr %top1b
  %to2b = add i64 %to1b, 1
  br label %done
done:
  %o_fin = phi i64 [ %o, %chk_tail ], [ %o1, %done_pad2 ], [ %o2, %done_pad3 ], [ %to1, %tail2 ], [ %to2b, %tail3 ]
  %res = call ptr @up_str_copy_scope(ptr %out, i64 %o_fin)
  call void @free(ptr %out)
  ret ptr %res
}

; @up_crypto_const_eq migrated to `runtime/up/hash_core.up` -> `runtime/selfhost_up.ll` (v0.3.0).

@up_g_rng_ctr = internal global i64 1, align 8
@.ext_aead_enc_pre = private unnamed_addr constant [5 x i8] c"enc|\00", align 1
@.ext_aead_mac_pre = private unnamed_addr constant [5 x i8] c"mac|\00", align 1

; Binary-safe CSPRNG returning 2*n lowercase hex chars
define internal ptr @up_crypto_random_hex(i64 %n_in) {
entry:
  %le0 = icmp sle i64 %n_in, 0
  %gt_cap = icmp sgt i64 %n_in, 16777216
  %bad_n = or i1 %le0, %gt_cap
  br i1 %bad_n, label %ret_emp, label %alloc
ret_emp:
  ret ptr @.rt_str_empty
alloc:
  %buf = call ptr @calloc(i64 %n_in, i64 1)
  %buf_null = icmp eq ptr %buf, null
  br i1 %buf_null, label %ret_emp, label %open_urand
open_urand:
  %cs_ok = call i1 @up_os_csprng_fill(ptr %buf, i64 %n_in)
  br i1 %cs_ok, label %encode, label %fb_init
fb_init:
  ; Fallback entropy mixer (clock_gettime + atomic counter + SHA-256) when /dev/urandom unavailable
  %ts = alloca %UpTimespec, align 8
  %seed = alloca [32 x i8], align 8
  %blk = alloca [32 x i8], align 8
  br label %fb_loop
fb_loop:
  %fo = phi i64 [ 0, %fb_init ], [ %fo_n, %fb_copy ]
  %fdone = icmp uge i64 %fo, %n_in
  br i1 %fdone, label %encode, label %fb_gen
fb_gen:
  %ck = call i32 @clock_gettime(i32 0, ptr %ts)
  %ctr = atomicrmw add ptr @up_g_rng_ctr, i64 1 seq_cst, align 8
  %s0 = getelementptr i64, ptr %seed, i64 0
  %s1 = getelementptr i64, ptr %seed, i64 1
  %s2 = getelementptr i64, ptr %seed, i64 2
  %s3 = getelementptr i64, ptr %seed, i64 3
  %t0p = getelementptr i64, ptr %ts, i64 0
  %t1p = getelementptr i64, ptr %ts, i64 1
  %t0 = load i64, ptr %t0p
  %t1 = load i64, ptr %t1p
  store i64 %t0, ptr %s0
  store i64 %t1, ptr %s1
  store i64 %ctr, ptr %s2
  store i64 %fo, ptr %s3
  call void @up_crypto_sha256_raw(ptr %seed, i64 32, ptr %blk)
  %remf = sub i64 %n_in, %fo
  %gt32 = icmp ugt i64 %remf, 32
  %take = select i1 %gt32, i64 32, i64 %remf
  %fdst = getelementptr i8, ptr %buf, i64 %fo
  %mc = call ptr @memcpy(ptr %fdst, ptr %blk, i64 %take)
  br label %fb_copy
fb_copy:
  %fo_n = add i64 %fo, 32
  br label %fb_loop
encode:
  %hex = call ptr @up_raw_to_hex(ptr %buf, i64 %n_in)
  call void @free(ptr %buf)
  ret ptr %hex
}

; Internal raw ChaCha20 XOR over exact byte buffer (binary-safe, handles 0x00 bytes)
define internal void @up_chacha20_raw_buf(ptr %k32, ptr %n32, i64 %ctr, ptr %in_buf, ptr %out_buf, i64 %dlen) {
entry:
  %st = alloca [16 x i32], align 4
  %wk = alloca [16 x i32], align 4
  %ks = alloca [64 x i8], align 4
  store i32 1634760805, ptr %st
  %c1 = getelementptr i32, ptr %st, i64 1
  store i32 857760878, ptr %c1
  %c2 = getelementptr i32, ptr %st, i64 2
  store i32 2036477234, ptr %c2
  %c3 = getelementptr i32, ptr %st, i64 3
  store i32 1797285236, ptr %c3
  br label %kloop
kloop:
  %ki = phi i64 [ 0, %entry ], [ %ki_n, %kbody ]
  %kdone = icmp uge i64 %ki, 8
  br i1 %kdone, label %init_nonce, label %kbody
kbody:
  %ko = shl i64 %ki, 2
  %kp = getelementptr i8, ptr %k32, i64 %ko
  %kv = call i32 @up_load_u32_le_raw(ptr %kp)
  %si = add i64 %ki, 4
  %sp = getelementptr i32, ptr %st, i64 %si
  store i32 %kv, ptr %sp
  %ki_n = add i64 %ki, 1
  br label %kloop
init_nonce:
  %n0 = call i32 @up_load_u32_le_raw(ptr %n32)
  %np1 = getelementptr i8, ptr %n32, i64 4
  %n1 = call i32 @up_load_u32_le_raw(ptr %np1)
  %np2 = getelementptr i8, ptr %n32, i64 8
  %n2 = call i32 @up_load_u32_le_raw(ptr %np2)
  %s13 = getelementptr i32, ptr %st, i64 13
  %s14 = getelementptr i32, ptr %st, i64 14
  %s15 = getelementptr i32, ptr %st, i64 15
  store i32 %n0, ptr %s13
  store i32 %n1, ptr %s14
  store i32 %n2, ptr %s15
  %ctr32 = trunc i64 %ctr to i32
  br label %blk_loop
blk_loop:
  %off = phi i64 [ 0, %init_nonce ], [ %off_n, %blk_done ]
  %bc = phi i32 [ %ctr32, %init_nonce ], [ %bc_n, %blk_done ]
  %bdone = icmp uge i64 %off, %dlen
  br i1 %bdone, label %finish, label %blk_gen
blk_gen:
  %s12 = getelementptr i32, ptr %st, i64 12
  store i32 %bc, ptr %s12
  %mcw = call ptr @memcpy(ptr %wk, ptr %st, i64 64)
  br label %dr_loop
dr_loop:
  %dr = phi i64 [ 0, %blk_gen ], [ %dr_n, %dr_body ]
  %dr_end = icmp uge i64 %dr, 10
  br i1 %dr_end, label %add_st, label %dr_body
dr_body:
  call void @up_chacha_qr(ptr %wk, i64 0, i64 4, i64 8, i64 12)
  call void @up_chacha_qr(ptr %wk, i64 1, i64 5, i64 9, i64 13)
  call void @up_chacha_qr(ptr %wk, i64 2, i64 6, i64 10, i64 14)
  call void @up_chacha_qr(ptr %wk, i64 3, i64 7, i64 11, i64 15)
  call void @up_chacha_qr(ptr %wk, i64 0, i64 5, i64 10, i64 15)
  call void @up_chacha_qr(ptr %wk, i64 1, i64 6, i64 11, i64 12)
  call void @up_chacha_qr(ptr %wk, i64 2, i64 7, i64 8, i64 13)
  call void @up_chacha_qr(ptr %wk, i64 3, i64 4, i64 9, i64 14)
  %dr_n = add i64 %dr, 1
  br label %dr_loop
add_st:
  %ai = phi i64 [ 0, %dr_loop ], [ %ai_n, %add_body ]
  %adone = icmp uge i64 %ai, 16
  br i1 %adone, label %xor_loop, label %add_body
add_body:
  %wp = getelementptr i32, ptr %wk, i64 %ai
  %stp = getelementptr i32, ptr %st, i64 %ai
  %wv = load i32, ptr %wp
  %sv = load i32, ptr %stp
  %sum = add i32 %wv, %sv
  %kso = shl i64 %ai, 2
  %ks0 = getelementptr i8, ptr %ks, i64 %kso
  %kso1 = add i64 %kso, 1
  %ks1 = getelementptr i8, ptr %ks, i64 %kso1
  %kso2 = add i64 %kso, 2
  %ks2 = getelementptr i8, ptr %ks, i64 %kso2
  %kso3 = add i64 %kso, 3
  %ks3 = getelementptr i8, ptr %ks, i64 %kso3
  %sb0 = trunc i32 %sum to i8
  %sm1 = lshr i32 %sum, 8
  %sb1 = trunc i32 %sm1 to i8
  %sm2 = lshr i32 %sum, 16
  %sb2 = trunc i32 %sm2 to i8
  %sm3 = lshr i32 %sum, 24
  %sb3 = trunc i32 %sm3 to i8
  store i8 %sb0, ptr %ks0
  store i8 %sb1, ptr %ks1
  store i8 %sb2, ptr %ks2
  store i8 %sb3, ptr %ks3
  %ai_n = add i64 %ai, 1
  br label %add_st
xor_loop:
  %xi = phi i64 [ 0, %add_st ], [ %xi_n, %xor_body ]
  %pos = add i64 %off, %xi
  %xend1 = icmp uge i64 %xi, 64
  %xend2 = icmp uge i64 %pos, %dlen
  %xend = or i1 %xend1, %xend2
  br i1 %xend, label %blk_done, label %xor_body
xor_body:
  %dp = getelementptr i8, ptr %in_buf, i64 %pos
  %kp2 = getelementptr i8, ptr %ks, i64 %xi
  %op = getelementptr i8, ptr %out_buf, i64 %pos
  %dv = load i8, ptr %dp
  %kv2 = load i8, ptr %kp2
  %xv = xor i8 %dv, %kv2
  store i8 %xv, ptr %op
  %xi_n = add i64 %xi, 1
  br label %xor_loop
blk_done:
  %off_n = add i64 %off, 64
  %bc_n = add i32 %bc, 1
  br label %blk_loop
finish:
  ret void
}

; Binary-safe hex decode into caller-allocated buffer
define internal void @up_hex_decode_into(ptr %hex, ptr %dst, i64 %n_bytes) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %in, %body ]
  %done = icmp uge i64 %i, %n_bytes
  br i1 %done, label %ret_blk, label %body
body:
  %o0 = shl i64 %i, 1
  %o1 = add i64 %o0, 1
  %p0 = getelementptr i8, ptr %hex, i64 %o0
  %p1 = getelementptr i8, ptr %hex, i64 %o1
  %c0 = load i8, ptr %p0
  %c1 = load i8, ptr %p1
  %h0 = call i8 @up_hex_val(i8 %c0)
  %h1 = call i8 @up_hex_val(i8 %c1)
  %hi = shl i8 %h0, 4
  %bv = or i8 %hi, %h1
  %op = getelementptr i8, ptr %dst, i64 %i
  store i8 %bv, ptr %op
  %in = add i64 %i, 1
  br label %loop
ret_blk:
  ret void
}

; Binary-safe ChaCha20 XOR on hex-encoded payload
define internal ptr @up_crypto_chacha20_hex(ptr %key, ptr %nonce, i64 %ctr, ptr %data_hex) {
entry:
  %hn = call i64 @strlen(ptr %data_hex)
  %n = lshr i64 %hn, 1
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %ret_emp, label %run
ret_emp:
  ret ptr @.rt_str_empty
run:
  %k32 = alloca [32 x i8], align 4
  %n32 = alloca [32 x i8], align 4
  %klen = call i64 @strlen(ptr %key)
  %nlen = call i64 @strlen(ptr %nonce)
  call void @up_crypto_sha256_raw(ptr %key, i64 %klen, ptr %k32)
  call void @up_crypto_sha256_raw(ptr %nonce, i64 %nlen, ptr %n32)
  %in_b = call ptr @malloc(i64 %n)
  %out_b = call ptr @malloc(i64 %n)
  call void @up_hex_decode_into(ptr %data_hex, ptr %in_b, i64 %n)
  call void @up_chacha20_raw_buf(ptr %k32, ptr %n32, i64 %ctr, ptr %in_b, ptr %out_b, i64 %n)
  %res = call ptr @up_raw_to_hex(ptr %out_b, i64 %n)
  call void @free(ptr %in_b)
  call void @free(ptr %out_b)
  ret ptr %res
}

; Internal domain-separated 32-byte subkey derivation: SHA256(prefix4 || key)
define internal void @up_aead_subkey(ptr %prefix4, ptr %key, ptr %out32) {
entry:
  %k_null = icmp eq ptr %key, null
  %k_ptr = select i1 %k_null, ptr @.rt_str_empty, ptr %key
  %klen = call i64 @up_str_len(ptr %k_ptr)
  %tot = add i64 4, %klen
  %buf = call ptr @malloc(i64 %tot)
  %m0 = call ptr @memcpy(ptr %buf, ptr %prefix4, i64 4)
  %dst = getelementptr i8, ptr %buf, i64 4
  %has_k = icmp ugt i64 %klen, 0
  br i1 %has_k, label %cp_k, label %do_h
cp_k:
  %m1 = call ptr @memcpy(ptr %dst, ptr %k_ptr, i64 %klen)
  br label %do_h
do_h:
  call void @up_crypto_sha256_raw(ptr %buf, i64 %tot, ptr %out32)
  call void @free(ptr %buf)
  ret void
}

; Internal raw HMAC-SHA256(k32[32], msg, msg_len) -> out32[32]
define internal void @up_aead_hmac_raw(ptr %k32, ptr %msg, i64 %mlen, ptr %out32) {
entry:
  %in_sz = add i64 64, %mlen
  %inbuf = call ptr @malloc(i64 %in_sz)
  %outbuf = call ptr @malloc(i64 96)
  br label %pad_loop
pad_loop:
  %i = phi i64 [ 0, %entry ], [ %in, %wr_p ]
  %done = icmp uge i64 %i, 64
  br i1 %done, label %hash_it, label %pad_body
pad_body:
  %in32 = icmp ult i64 %i, 32
  br i1 %in32, label %ld_k, label %zero_k
ld_k:
  %kp = getelementptr i8, ptr %k32, i64 %i
  %kb0 = load i8, ptr %kp
  br label %wr_p
zero_k:
  br label %wr_p
wr_p:
  %kb = phi i8 [ %kb0, %ld_k ], [ 0, %zero_k ]
  %ib = xor i8 %kb, 54
  %ob = xor i8 %kb, 92
  %ip = getelementptr i8, ptr %inbuf, i64 %i
  %op = getelementptr i8, ptr %outbuf, i64 %i
  store i8 %ib, ptr %ip
  store i8 %ob, ptr %op
  %in = add i64 %i, 1
  br label %pad_loop
hash_it:
  %mdst = getelementptr i8, ptr %inbuf, i64 64
  %mc = call ptr @memcpy(ptr %mdst, ptr %msg, i64 %mlen)
  %ih = getelementptr i8, ptr %outbuf, i64 64
  call void @up_crypto_sha256_raw(ptr %inbuf, i64 %in_sz, ptr %ih)
  call void @up_crypto_sha256_raw(ptr %outbuf, i64 96, ptr %out32)
  call void @free(ptr %inbuf)
  call void @free(ptr %outbuf)
  ret void
}

; Helper: verify that all %n bytes of %s are valid ASCII hex digits [0-9a-fA-F]
define internal i1 @up_is_valid_hex_str(ptr %s, i64 %n) {
entry:
  %is_null = icmp eq ptr %s, null
  br i1 %is_null, label %ret_f, label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %in, %next ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ret_t, label %chk
chk:
  %p = getelementptr i8, ptr %s, i64 %i
  %c = load i8, ptr %p
  %d0 = icmp uge i8 %c, 48
  %d1 = icmp ule i8 %c, 57
  %is_d = and i1 %d0, %d1
  %l0 = icmp uge i8 %c, 97
  %l1 = icmp ule i8 %c, 102
  %is_l = and i1 %l0, %l1
  %u0 = icmp uge i8 %c, 65
  %u1 = icmp ule i8 %c, 70
  %is_u = and i1 %u0, %u1
  %ok1 = or i1 %is_d, %is_l
  %ok = or i1 %ok1, %is_u
  br i1 %ok, label %next, label %ret_f
next:
  %in = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

; Internal AEAD MAC tag computation with unambiguous length-prefixed framing:
;   LE64(len(nonce)) || nonce || LE64(len(aad)) || aad || LE64(ct_len) || ct_raw
define internal void @up_aead_compute_tag(ptr %kmac32, ptr %nonce, ptr %aad, ptr %ct_buf, i64 %ct_len, ptr %out32) {
entry:
  %n_null = icmp eq ptr %nonce, null
  %n_ptr = select i1 %n_null, ptr @.rt_str_empty, ptr %nonce
  %a_null = icmp eq ptr %aad, null
  %a_ptr = select i1 %a_null, ptr @.rt_str_empty, ptr %aad
  %nl = call i64 @up_str_len(ptr %n_ptr)
  %al = call i64 @up_str_len(ptr %a_ptr)
  %s0 = add i64 8, %nl
  %s1 = add i64 %s0, 8
  %s2 = add i64 %s1, %al
  %s3 = add i64 %s2, 8
  %tot = add i64 %s3, %ct_len
  %m = call ptr @malloc(i64 %tot)
  store i64 %nl, ptr %m, align 1
  %p_n = getelementptr i8, ptr %m, i64 8
  %has_n = icmp ugt i64 %nl, 0
  br i1 %has_n, label %cp_n, label %wr_a
cp_n:
  %c0 = call ptr @memcpy(ptr %p_n, ptr %n_ptr, i64 %nl)
  br label %wr_a
wr_a:
  %p_al = getelementptr i8, ptr %m, i64 %s0
  store i64 %al, ptr %p_al, align 1
  %p_a = getelementptr i8, ptr %m, i64 %s1
  %has_a = icmp ugt i64 %al, 0
  br i1 %has_a, label %cp_a, label %wr_ct
cp_a:
  %c1 = call ptr @memcpy(ptr %p_a, ptr %a_ptr, i64 %al)
  br label %wr_ct
wr_ct:
  %p_cl = getelementptr i8, ptr %m, i64 %s2
  store i64 %ct_len, ptr %p_cl, align 1
  %has_ct = icmp ugt i64 %ct_len, 0
  br i1 %has_ct, label %cp_ct, label %do_mac
cp_ct:
  %p4 = getelementptr i8, ptr %m, i64 %s3
  %c2 = call ptr @memcpy(ptr %p4, ptr %ct_buf, i64 %ct_len)
  br label %do_mac
do_mac:
  call void @up_aead_hmac_raw(ptr %kmac32, ptr %m, i64 %tot, ptr %out32)
  call void @free(ptr %m)
  ret void
}

; Encrypt-then-MAC AEAD Seal: returns lowercase hex(tag[32] || ciphertext[n])
define internal ptr @up_crypto_aead_seal(ptr %key, ptr %nonce, ptr %aad, ptr %pt_hex) {
entry:
  %pt_null = icmp eq ptr %pt_hex, null
  %pt_ptr = select i1 %pt_null, ptr @.rt_str_empty, ptr %pt_hex
  %n_null = icmp eq ptr %nonce, null
  %n_ptr = select i1 %n_null, ptr @.rt_str_empty, ptr %nonce
  %hn = call i64 @strlen(ptr %pt_ptr)
  %n = lshr i64 %hn, 1
  %kenc = alloca [32 x i8], align 4
  %kmac = alloca [32 x i8], align 4
  %n32 = alloca [32 x i8], align 4
  call void @up_aead_subkey(ptr @.ext_aead_enc_pre, ptr %key, ptr %kenc)
  call void @up_aead_subkey(ptr @.ext_aead_mac_pre, ptr %key, ptr %kmac)
  %nlen = call i64 @up_str_len(ptr %n_ptr)
  call void @up_crypto_sha256_raw(ptr %n_ptr, i64 %nlen, ptr %n32)
  %tot = add i64 32, %n
  %out_raw = call ptr @malloc(i64 %tot)
  %out_null = icmp eq ptr %out_raw, null
  br i1 %out_null, label %oom_seal, label %seal_ok
oom_seal:
  call void @up_oom()
  unreachable
seal_ok:
  %ct_ptr = getelementptr i8, ptr %out_raw, i64 32
  %has_pt = icmp ugt i64 %n, 0
  br i1 %has_pt, label %do_enc, label %do_tag
do_enc:
  %in_raw = call ptr @malloc(i64 %n)
  %in_null = icmp eq ptr %in_raw, null
  br i1 %in_null, label %oom_in, label %do_enc_ok
oom_in:
  call void @free(ptr %out_raw)
  call void @up_oom()
  unreachable
do_enc_ok:
  call void @up_hex_decode_into(ptr %pt_ptr, ptr %in_raw, i64 %n)
  call void @up_chacha20_raw_buf(ptr %kenc, ptr %n32, i64 1, ptr %in_raw, ptr %ct_ptr, i64 %n)
  call void @free(ptr %in_raw)
  br label %do_tag
do_tag:
  call void @up_aead_compute_tag(ptr %kmac, ptr %nonce, ptr %aad, ptr %ct_ptr, i64 %n, ptr %out_raw)
  %res = call ptr @up_raw_to_hex(ptr %out_raw, i64 %tot)
  call void @free(ptr %out_raw)
  ret ptr %res
}

; Constant-time AEAD tag verification
define internal i1 @up_crypto_aead_verify(ptr %key, ptr %nonce, ptr %aad, ptr %sealed_hex) {
entry:
  %k_null = icmp eq ptr %key, null
  %n_null = icmp eq ptr %nonce, null
  %a_null = icmp eq ptr %aad, null
  %s_null = icmp eq ptr %sealed_hex, null
  %kn = or i1 %k_null, %n_null
  %as = or i1 %a_null, %s_null
  %any_null = or i1 %kn, %as
  br i1 %any_null, label %ret_f, label %chk_len
chk_len:
  %hn = call i64 @strlen(ptr %sealed_hex)
  %too_short = icmp ult i64 %hn, 64
  %odd = and i64 %hn, 1
  %is_odd = icmp ne i64 %odd, 0
  %bad = or i1 %too_short, %is_odd
  br i1 %bad, label %ret_f, label %chk_hex
chk_hex:
  %hex_ok = call i1 @up_is_valid_hex_str(ptr %sealed_hex, i64 %hn)
  br i1 %hex_ok, label %check, label %ret_f
ret_f:
  ret i1 false
check:
  %tot = lshr i64 %hn, 1
  %ct_len = sub i64 %tot, 32
  %kmac = alloca [32 x i8], align 4
  %exp_tag = alloca [32 x i8], align 4
  call void @up_aead_subkey(ptr @.ext_aead_mac_pre, ptr %key, ptr %kmac)
  %raw = call ptr @malloc(i64 %tot)
  call void @up_hex_decode_into(ptr %sealed_hex, ptr %raw, i64 %tot)
  %ct_ptr = getelementptr i8, ptr %raw, i64 32
  call void @up_aead_compute_tag(ptr %kmac, ptr %nonce, ptr %aad, ptr %ct_ptr, i64 %ct_len, ptr %exp_tag)
  br label %cmp_loop
cmp_loop:
  %i = phi i64 [ 0, %check ], [ %in, %cmp_body ]
  %acc = phi i64 [ 0, %check ], [ %acc_n, %cmp_body ]
  %done = icmp uge i64 %i, 32
  br i1 %done, label %fin, label %cmp_body
cmp_body:
  %p0 = getelementptr i8, ptr %raw, i64 %i
  %p1 = getelementptr i8, ptr %exp_tag, i64 %i
  %b0 = load i8, ptr %p0
  %b1 = load i8, ptr %p1
  %x = xor i8 %b0, %b1
  %x64 = zext i8 %x to i64
  %acc_n = or i64 %acc, %x64
  %in = add i64 %i, 1
  br label %cmp_loop
fin:
  call void @free(ptr %raw)
  %ok = icmp eq i64 %acc, 0
  ret i1 %ok
}

; Authenticated AEAD Open: verifies MAC in constant time, returns plaintext hex (or "" on auth failure)
define internal ptr @up_crypto_aead_open(ptr %key, ptr %nonce, ptr %aad, ptr %sealed_hex) {
entry:
  %valid = call i1 @up_crypto_aead_verify(ptr %key, ptr %nonce, ptr %aad, ptr %sealed_hex)
  br i1 %valid, label %decrypt, label %ret_emp
ret_emp:
  ret ptr @.rt_str_empty
decrypt:
  %hn = call i64 @strlen(ptr %sealed_hex)
  %tot = lshr i64 %hn, 1
  %ct_len = sub i64 %tot, 32
  %is0 = icmp eq i64 %ct_len, 0
  br i1 %is0, label %ret_emp, label %run
run:
  %kenc = alloca [32 x i8], align 4
  %n32 = alloca [32 x i8], align 4
  call void @up_aead_subkey(ptr @.ext_aead_enc_pre, ptr %key, ptr %kenc)
  %nlen = call i64 @up_str_len(ptr %nonce)
  call void @up_crypto_sha256_raw(ptr %nonce, i64 %nlen, ptr %n32)
  %ct_hex = getelementptr i8, ptr %sealed_hex, i64 64
  %in_b = call ptr @malloc(i64 %ct_len)
  %out_b = call ptr @malloc(i64 %ct_len)
  %in_null = icmp eq ptr %in_b, null
  %out_null = icmp eq ptr %out_b, null
  %any_null = or i1 %in_null, %out_null
  br i1 %any_null, label %alloc_fail, label %do_dec
alloc_fail:
  call void @free(ptr %in_b)
  call void @free(ptr %out_b)
  ret ptr @.rt_str_empty
do_dec:
  call void @up_hex_decode_into(ptr %ct_hex, ptr %in_b, i64 %ct_len)
  call void @up_chacha20_raw_buf(ptr %kenc, ptr %n32, i64 1, ptr %in_b, ptr %out_b, i64 %ct_len)
  %res = call ptr @up_raw_to_hex(ptr %out_b, i64 %ct_len)
  call void @free(ptr %in_b)
  call void @free(ptr %out_b)
  ret ptr %res
}

; Binary-safe file hex I/O (preserves arbitrary 0x00 bytes cleanly)
define internal i64 @up_file_size_path(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_neg, label %ok
ok:
  %sz = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %cl = call i32 @close(i32 %fd)
  ret i64 %sz
ret_neg:
  ret i64 -1
}

define internal ptr @up_file_read_hex(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_emp, label %rd_init
ret_emp:
  ret ptr @.rt_str_empty
rd_init:
  %buf0 = call ptr @malloc(i64 4096)
  %buf0_null = icmp eq ptr %buf0, null
  br i1 %buf0_null, label %rd_oom0, label %loop
rd_oom0:
  %cl0 = call i32 @close(i32 %fd)
  ret ptr @.rt_str_empty
loop:
  %buf = phi ptr [ %buf0, %rd_init ], [ %cbuf, %cont ]
  %cap = phi i64 [ 4096, %rd_init ], [ %ccap, %cont ]
  %len = phi i64 [ 0, %rd_init ], [ %len2, %cont ]
  %hit_cap = icmp uge i64 %len, 67108864
  br i1 %hit_cap, label %cap_done, label %chk_sp
cap_done:
  br label %done
chk_sp:
  %space = sub i64 %cap, %len
  %need = icmp ult i64 %space, 4096
  br i1 %need, label %grow, label %do_rd
grow:
  %ncap0 = shl i64 %cap, 1
  %ncap_gt = icmp ugt i64 %ncap0, 67108864
  %ncap = select i1 %ncap_gt, i64 67108864, i64 %ncap0
  %nbuf = call ptr @realloc(ptr %buf, i64 %ncap)
  %nb_null = icmp eq ptr %nbuf, null
  br i1 %nb_null, label %grow_oom, label %do_rd
grow_oom:
  call void @free(ptr %buf)
  %clg = call i32 @close(i32 %fd)
  ret ptr @.rt_str_empty
do_rd:
  %cbuf = phi ptr [ %buf, %chk_sp ], [ %nbuf, %grow ]
  %ccap = phi i64 [ %cap, %chk_sp ], [ %ncap, %grow ]
  %dst = getelementptr i8, ptr %cbuf, i64 %len
  %rm = sub i64 %ccap, %len
  %step_gt = icmp ugt i64 %rm, 4096
  %rd_sz = select i1 %step_gt, i64 4096, i64 %rm
  %n = call i64 @read(i32 %fd, ptr %dst, i64 %rd_sz)
  %pos = icmp sgt i64 %n, 0
  br i1 %pos, label %cont, label %done
cont:
  %len2 = add i64 %len, %n
  br label %loop
done:
  %fbuf = phi ptr [ %buf, %cap_done ], [ %cbuf, %do_rd ]
  %cl = call i32 @close(i32 %fd)
  %is0 = icmp eq i64 %len, 0
  br i1 %is0, label %free_emp, label %enc
free_emp:
  call void @free(ptr %fbuf)
  ret ptr @.rt_str_empty
enc:
  %hex = call ptr @up_raw_to_hex(ptr %fbuf, i64 %len)
  call void @free(ptr %fbuf)
  ret ptr %hex
}

define internal i64 @up_file_write_hex(ptr %path, ptr %hex) {
entry:
  %hn = call i64 @strlen(ptr %hex)
  %n = lshr i64 %hn, 1
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 577, i32 420)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_neg, label %chk_empty
ret_neg:
  ret i64 -1
chk_empty:
  %is0 = icmp eq i64 %n, 0
  br i1 %is0, label %close_zero, label %write_it
close_zero:
  %c0 = call i32 @close(i32 %fd)
  ret i64 0
write_it:
  %buf = call ptr @malloc(i64 %n)
  call void @up_hex_decode_into(ptr %hex, ptr %buf, i64 %n)
  br label %wloop
wloop:
  %off = phi i64 [ 0, %write_it ], [ %off2, %wcont ]
  %wdone = icmp uge i64 %off, %n
  br i1 %wdone, label %wok, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %p = getelementptr i8, ptr %buf, i64 %off
  %w = call i64 @write(i32 %fd, ptr %p, i64 %rem)
  %wbad = icmp sle i64 %w, 0
  br i1 %wbad, label %wfail, label %wcont
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
wok:
  call void @free(ptr %buf)
  %c1 = call i32 @close(i32 %fd)
  ret i64 %n
wfail:
  call void @free(ptr %buf)
  %c2 = call i32 @close(i32 %fd)
  ret i64 -1
}

; === Binary Bytes File I/O (file.readBytes / file.readBytesRange / file.writeBytes) ===
define internal i64 @up_file_read_bytes(ptr %path) {
entry:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %err, label %sized
err:
  %empty = call i64 @up_bytes_alloc(i64 0)
  ret i64 %empty
sized:
  %sz = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %r0 = call i64 @lseek(i32 %fd, i64 0, i32 0)
  %neg = icmp sle i64 %sz, 0
  %too_big = icmp sgt i64 %sz, 268435456
  %skip_rb = or i1 %neg, %too_big
  br i1 %skip_rb, label %close_empty, label %alloc_it
close_empty:
  %c0 = call i32 @close(i32 %fd)
  %e0 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %e0
alloc_it:
  %h = call i64 @up_bytes_alloc(i64 %sz)
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %buf = load ptr, ptr %dp
  br label %rloop
rloop:
  %off = phi i64 [ 0, %alloc_it ], [ %off2, %rcont ]
  %done = icmp uge i64 %off, %sz
  br i1 %done, label %rdone, label %rstep
rstep:
  %rem = sub i64 %sz, %off
  %p = getelementptr i8, ptr %buf, i64 %off
  %got = call i64 @read(i32 %fd, ptr %p, i64 %rem)
  %eof = icmp sle i64 %got, 0
  br i1 %eof, label %rdone, label %rcont
rcont:
  %off2 = add i64 %off, %got
  br label %rloop
rdone:
  store i64 %off, ptr %lp
  %zp = getelementptr i8, ptr %buf, i64 %off
  store i8 0, ptr %zp
  %c1 = call i32 @close(i32 %fd)
  ret i64 %h
}

define internal i64 @up_file_read_bytes_range(ptr %path, i64 %start, i64 %length) {
entry:
  %bad_arg = icmp slt i64 %start, 0
  %bad_len = icmp sle i64 %length, 0
  %skip = or i1 %bad_arg, %bad_len
  br i1 %skip, label %ret_empty, label %do_open
ret_empty:
  %e0 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %e0
do_open:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 0, i32 0)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_empty, label %do_seek
do_seek:
  %fend = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %ebad = icmp sle i64 %fend, %start
  %ef_big = icmp sgt i64 %fend, 268435456
  %ebad2 = or i1 %ebad, %ef_big
  br i1 %ebad2, label %close_empty, label %seek_pos
seek_pos:
  %rem_f = sub i64 %fend, %start
  %clamped_hi = icmp sgt i64 %length, %rem_f
  %eff_len = select i1 %clamped_hi, i64 %rem_f, i64 %length
  %sk = call i64 @lseek(i32 %fd, i64 %start, i32 0)
  %sbad = icmp slt i64 %sk, 0
  br i1 %sbad, label %close_empty, label %alloc_it
close_empty:
  %c0 = call i32 @close(i32 %fd)
  %e1 = call i64 @up_bytes_alloc(i64 0)
  ret i64 %e1
alloc_it:
  %h = call i64 @up_bytes_alloc(i64 %eff_len)
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %buf = load ptr, ptr %dp
  br label %rloop
rloop:
  %off = phi i64 [ 0, %alloc_it ], [ %off2, %rcont ]
  %done = icmp uge i64 %off, %eff_len
  br i1 %done, label %rdone, label %rstep
rstep:
  %rem = sub i64 %eff_len, %off
  %p = getelementptr i8, ptr %buf, i64 %off
  %got = call i64 @read(i32 %fd, ptr %p, i64 %rem)
  %eof = icmp sle i64 %got, 0
  br i1 %eof, label %rdone, label %rcont
rcont:
  %off2 = add i64 %off, %got
  br label %rloop
rdone:
  store i64 %off, ptr %lp
  %zp = getelementptr i8, ptr %buf, i64 %off
  store i8 0, ptr %zp
  %c1 = call i32 @close(i32 %fd)
  ret i64 %h
}

define internal i64 @up_file_write_bytes(ptr %path, i64 %bh) {
entry:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %buf = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %r = call i64 @up_file_write_raw_ptr(ptr %path, ptr %buf, i64 %n)
  ret i64 %r
}

define internal i64 @up_file_write_ptr(ptr %path, i64 %p_addr, i64 %n) {
entry:
  %buf = inttoptr i64 %p_addr to ptr
  %r = call i64 @up_file_write_raw_ptr(ptr %path, ptr %buf, i64 %n)
  ret i64 %r
}

define internal i64 @up_file_write_raw_ptr(ptr %path, ptr %buf, i64 %n) {
entry:
  %neg = icmp slt i64 %n, 0
  br i1 %neg, label %ret_neg, label %chk_null
chk_null:
  %pos = icmp sgt i64 %n, 0
  %isnull = icmp eq ptr %buf, null
  %bad_arg = and i1 %pos, %isnull
  br i1 %bad_arg, label %ret_neg, label %do_open
do_open:
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 577, i32 420)
  %bad = icmp slt i32 %fd, 0
  br i1 %bad, label %ret_neg, label %chk_empty
ret_neg:
  ret i64 -1
chk_empty:
  %is0 = icmp sle i64 %n, 0
  br i1 %is0, label %close_zero, label %wloop
close_zero:
  %c0 = call i32 @close(i32 %fd)
  ret i64 0
wloop:
  %off = phi i64 [ 0, %chk_empty ], [ %off2, %wcont ]
  %wdone = icmp uge i64 %off, %n
  br i1 %wdone, label %wok, label %wstep
wstep:
  %rem = sub i64 %n, %off
  %p = getelementptr i8, ptr %buf, i64 %off
  %w = call i64 @write(i32 %fd, ptr %p, i64 %rem)
  %wbad = icmp sle i64 %w, 0
  br i1 %wbad, label %wfail, label %wcont
wcont:
  %off2 = add i64 %off, %w
  br label %wloop
wok:
  %c1 = call i32 @close(i32 %fd)
  ret i64 %n
wfail:
  %c2 = call i32 @close(i32 %fd)
  ret i64 -1
}

; === Extended Bytes endianness, typed views, fill, equals (v0.5.0) ===
@.ext_bytebuf_name = private unnamed_addr constant [8 x i8] c"ByteBuf\00", align 1
@.ext_mode_ab = private unnamed_addr constant [3 x i8] c"ab\00", align 1
@.ext_mode_rb = private unnamed_addr constant [3 x i8] c"rb\00", align 1

define internal i64 @up_bytes_read_u16_be(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 2)
  %b0 = call i64 @up_bytes_get(i64 %h, i64 %off)
  %o1 = add i64 %off, 1
  %b1 = call i64 @up_bytes_get(i64 %h, i64 %o1)
  %s0 = shl i64 %b0, 8
  %v = or i64 %s0, %b1
  ret i64 %v
}

define internal i64 @up_bytes_write_u16_be(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 2)
  %v0 = lshr i64 %v, 8
  %b0 = and i64 %v0, 255
  %b1 = and i64 %v, 255
  %r0 = call i64 @up_bytes_set(i64 %h, i64 %off, i64 %b0)
  %o1 = add i64 %off, 1
  %r1 = call i64 @up_bytes_set(i64 %h, i64 %o1, i64 %b1)
  ret i64 %h
}

define internal i64 @up_bytes_read_i16_be(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u16_be(i64 %h, i64 %off)
  %u16 = trunc i64 %u to i16
  %s = sext i16 %u16 to i64
  ret i64 %s
}

define internal i64 @up_bytes_write_i16_be(i64 %h, i64 %off, i64 %v) {
entry:
  %r = call i64 @up_bytes_write_u16_be(i64 %h, i64 %off, i64 %v)
  ret i64 %r
}

define internal i64 @up_bytes_read_i32_le(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u32_le(i64 %h, i64 %off)
  %u32 = trunc i64 %u to i32
  %s = sext i32 %u32 to i64
  ret i64 %s
}

define internal i64 @up_bytes_write_i32_le(i64 %h, i64 %off, i64 %v) {
entry:
  %r = call i64 @up_bytes_write_u32_le(i64 %h, i64 %off, i64 %v)
  ret i64 %r
}

define internal i64 @up_bytes_read_i32_be(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u32_be(i64 %h, i64 %off)
  %u32 = trunc i64 %u to i32
  %s = sext i32 %u32 to i64
  ret i64 %s
}

define internal i64 @up_bytes_write_i32_be(i64 %h, i64 %off, i64 %v) {
entry:
  %r = call i64 @up_bytes_write_u32_be(i64 %h, i64 %off, i64 %v)
  ret i64 %r
}

define internal i64 @up_bytes_read_i64_le(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 8)
  %lo = call i64 @up_bytes_read_u32_le(i64 %h, i64 %off)
  %o4 = add i64 %off, 4
  %hi = call i64 @up_bytes_read_u32_le(i64 %h, i64 %o4)
  %his = shl i64 %hi, 32
  %v = or i64 %lo, %his
  ret i64 %v
}

define internal i64 @up_bytes_write_i64_le(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 8)
  %lo = and i64 %v, 4294967295
  %hi = lshr i64 %v, 32
  %r0 = call i64 @up_bytes_write_u32_le(i64 %h, i64 %off, i64 %lo)
  %o4 = add i64 %off, 4
  %r1 = call i64 @up_bytes_write_u32_le(i64 %h, i64 %o4, i64 %hi)
  ret i64 %h
}

define internal i64 @up_bytes_read_i64_be(i64 %h, i64 %off) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 8)
  %hi = call i64 @up_bytes_read_u32_be(i64 %h, i64 %off)
  %o4 = add i64 %off, 4
  %lo = call i64 @up_bytes_read_u32_be(i64 %h, i64 %o4)
  %his = shl i64 %hi, 32
  %v = or i64 %his, %lo
  ret i64 %v
}

define internal i64 @up_bytes_write_i64_be(i64 %h, i64 %off, i64 %v) {
entry:
  call void @up_bytes_check_range(i64 %h, i64 %off, i64 8)
  %hi = lshr i64 %v, 32
  %lo = and i64 %v, 4294967295
  %r0 = call i64 @up_bytes_write_u32_be(i64 %h, i64 %off, i64 %hi)
  %o4 = add i64 %off, 4
  %r1 = call i64 @up_bytes_write_u32_be(i64 %h, i64 %o4, i64 %lo)
  ret i64 %h
}

define internal double @up_bytes_read_f32_le(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u32_le(i64 %h, i64 %off)
  %u32 = trunc i64 %u to i32
  %f32 = bitcast i32 %u32 to float
  %d = fpext float %f32 to double
  ret double %d
}

define internal i64 @up_bytes_write_f32_le(i64 %h, i64 %off, double %val) {
entry:
  %f32 = fptrunc double %val to float
  %u32 = bitcast float %f32 to i32
  %u64 = zext i32 %u32 to i64
  %r = call i64 @up_bytes_write_u32_le(i64 %h, i64 %off, i64 %u64)
  ret i64 %r
}

define internal double @up_bytes_read_f32_be(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_u32_be(i64 %h, i64 %off)
  %u32 = trunc i64 %u to i32
  %f32 = bitcast i32 %u32 to float
  %d = fpext float %f32 to double
  ret double %d
}

define internal i64 @up_bytes_write_f32_be(i64 %h, i64 %off, double %val) {
entry:
  %f32 = fptrunc double %val to float
  %u32 = bitcast float %f32 to i32
  %u64 = zext i32 %u32 to i64
  %r = call i64 @up_bytes_write_u32_be(i64 %h, i64 %off, i64 %u64)
  ret i64 %r
}

define internal double @up_bytes_read_f64_le(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_i64_le(i64 %h, i64 %off)
  %d = bitcast i64 %u to double
  ret double %d
}

define internal i64 @up_bytes_write_f64_le(i64 %h, i64 %off, double %val) {
entry:
  %u = bitcast double %val to i64
  %r = call i64 @up_bytes_write_i64_le(i64 %h, i64 %off, i64 %u)
  ret i64 %r
}

define internal double @up_bytes_read_f64_be(i64 %h, i64 %off) {
entry:
  %u = call i64 @up_bytes_read_i64_be(i64 %h, i64 %off)
  %d = bitcast i64 %u to double
  ret double %d
}

define internal i64 @up_bytes_write_f64_be(i64 %h, i64 %off, double %val) {
entry:
  %u = bitcast double %val to i64
  %r = call i64 @up_bytes_write_i64_be(i64 %h, i64 %off, i64 %u)
  ret i64 %r
}

define internal i64 @up_bytes_idx4_off(i64 %idx) inlinehint {
entry:
  %bad = icmp ugt i64 %idx, 536870911
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %off = shl i64 %idx, 2
  ret i64 %off
}

define internal double @up_bytes_get_f32(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %d = call double @up_bytes_read_f32_le(i64 %h, i64 %off)
  ret double %d
}

define internal i64 @up_bytes_set_f32(i64 %h, i64 %idx, double %val) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %r = call i64 @up_bytes_write_f32_le(i64 %h, i64 %off, double %val)
  ret i64 %r
}

define internal i64 @up_bytes_get_u32(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %v = call i64 @up_bytes_read_u32_le(i64 %h, i64 %off)
  ret i64 %v
}

define internal i64 @up_bytes_set_u32(i64 %h, i64 %idx, i64 %val) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %r = call i64 @up_bytes_write_u32_le(i64 %h, i64 %off, i64 %val)
  ret i64 %r
}

define internal i64 @up_bytes_get_i32(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %v = call i64 @up_bytes_read_i32_le(i64 %h, i64 %off)
  ret i64 %v
}

define internal i64 @up_bytes_set_i32(i64 %h, i64 %idx, i64 %val) {
entry:
  %off = call i64 @up_bytes_idx4_off(i64 %idx)
  %r = call i64 @up_bytes_write_i32_le(i64 %h, i64 %off, i64 %val)
  ret i64 %r
}

define internal i64 @up_bytes_idx2_off(i64 %idx) inlinehint {
entry:
  %bad = icmp ugt i64 %idx, 1073741823
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %off = shl i64 %idx, 1
  ret i64 %off
}

define internal i64 @up_bytes_idx8_off(i64 %idx) inlinehint {
entry:
  %bad = icmp ugt i64 %idx, 268435455
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %off = shl i64 %idx, 3
  ret i64 %off
}

define internal i64 @up_bytes_get_u16(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx2_off(i64 %idx)
  %v = call i64 @up_bytes_read_u16_le(i64 %h, i64 %off)
  ret i64 %v
}

define internal i64 @up_bytes_set_u16(i64 %h, i64 %idx, i64 %val) {
entry:
  %off = call i64 @up_bytes_idx2_off(i64 %idx)
  %r = call i64 @up_bytes_write_u16_le(i64 %h, i64 %off, i64 %val)
  ret i64 %r
}

define internal i64 @up_bytes_get_i16(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx2_off(i64 %idx)
  %v = call i64 @up_bytes_read_i16_le(i64 %h, i64 %off)
  ret i64 %v
}

define internal i64 @up_bytes_set_i16(i64 %h, i64 %idx, i64 %val) {
entry:
  %off = call i64 @up_bytes_idx2_off(i64 %idx)
  %r = call i64 @up_bytes_write_i16_le(i64 %h, i64 %off, i64 %val)
  ret i64 %r
}

define internal double @up_bytes_get_f64(i64 %h, i64 %idx) {
entry:
  %off = call i64 @up_bytes_idx8_off(i64 %idx)
  %d = call double @up_bytes_read_f64_le(i64 %h, i64 %off)
  ret double %d
}

define internal i64 @up_bytes_set_f64(i64 %h, i64 %idx, double %val) {
entry:
  %off = call i64 @up_bytes_idx8_off(i64 %idx)
  %r = call i64 @up_bytes_write_f64_le(i64 %h, i64 %off, double %val)
  ret i64 %r
}

define internal i64 @up_bytes_fill(i64 %h, i64 %v) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %do_fill, label %done
do_fill:
  %v8 = trunc i64 %v to i8
  call void @llvm.memset.p0.i64(ptr %d, i8 %v8, i64 %n, i1 false)
  br label %done
done:
  ret i64 %h
}

define internal i1 @up_bytes_equals(i64 %ha, i64 %hb) {
entry:
  %same = icmp eq i64 %ha, %hb
  br i1 %same, label %ret_t, label %chk_nil
chk_nil:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %anyz = or i1 %za, %zb
  br i1 %anyz, label %ret_f, label %deref
deref:
  %a = call ptr @up_deref(i64 %ha, i32 2147483620, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %hb, i32 2147483620, i32 0, i32 0)
  %lap = getelementptr %UpBytes, ptr %a, i32 0, i32 1
  %lbp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %same_len = icmp eq i64 %la, %lb
  br i1 %same_len, label %chk_empty, label %ret_f
chk_empty:
  %is0 = icmp sle i64 %la, 0
  br i1 %is0, label %ret_t, label %cmp_mem
cmp_mem:
  %dap = getelementptr %UpBytes, ptr %a, i32 0, i32 0
  %dbp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  %c = call i32 @memcmp(ptr %da, ptr %db, i64 %la)
  %eq = icmp eq i32 %c, 0
  ret i1 %eq
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

; === Growable ByteBuf (typeID 2147483612) ===
%UpByteBuf = type { ptr, i64, i64 }

define internal i1 @up_bytebuf_equals(i64 %ha, i64 %hb) {
entry:
  %same = icmp eq i64 %ha, %hb
  br i1 %same, label %ret_t, label %chk_nil
chk_nil:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %anyz = or i1 %za, %zb
  br i1 %anyz, label %ret_f, label %deref
deref:
  %a = call ptr @up_deref(i64 %ha, i32 2147483612, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %hb, i32 2147483612, i32 0, i32 0)
  %lap = getelementptr %UpByteBuf, ptr %a, i32 0, i32 1
  %lbp = getelementptr %UpByteBuf, ptr %b, i32 0, i32 1
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %same_len = icmp eq i64 %la, %lb
  br i1 %same_len, label %chk_empty, label %ret_f
chk_empty:
  %is0 = icmp sle i64 %la, 0
  br i1 %is0, label %ret_t, label %cmp_mem
cmp_mem:
  %dap = getelementptr %UpByteBuf, ptr %a, i32 0, i32 0
  %dbp = getelementptr %UpByteBuf, ptr %b, i32 0, i32 0
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  %c = call i32 @memcmp(ptr %da, ptr %db, i64 %la)
  %eq = icmp eq i32 %c, 0
  ret i1 %eq
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal void @up_bytebuf_deinit(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  call void @free(ptr %d)
  store ptr null, ptr %dp
  ret void
}

define internal i64 @up_bytebuf_new(i64 %cap_in) {
entry:
  %too_big = icmp sgt i64 %cap_in, 2147483648
  br i1 %too_big, label %err_big, label %do_new
err_big:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
do_new:
  %pos = icmp sgt i64 %cap_in, 16
  %cap = select i1 %pos, i64 %cap_in, i64 64
  %buf = call ptr @malloc(i64 %cap)
  %isnull = icmp eq ptr %buf, null
  br i1 %isnull, label %err_oom, label %ok_new
err_oom:
  call void @up_oom()
  unreachable
ok_new:
  %sc = call i32 @up_scope_current()
  %szp = getelementptr %UpByteBuf, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483612, ptr @.ext_bytebuf_name, i64 %sz, ptr @up_bytebuf_deinit, ptr null, i32 0, i32 0)
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %cp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 2
  store ptr %buf, ptr %dp
  store i64 0, ptr %lp
  store i64 %cap, ptr %cp
  ret i64 %h
}

define internal void @up_bytebuf_ensure(ptr %bb, i64 %need) {
entry:
  %too_big = icmp ugt i64 %need, 2147483648
  br i1 %too_big, label %err_big, label %chk
err_big:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
chk:
  %cp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 2
  %cap = load i64, ptr %cp
  %ok = icmp ule i64 %need, %cap
  br i1 %ok, label %done, label %grow
grow:
  %c2 = shl i64 %cap, 1
  %gt = icmp ugt i64 %c2, %need
  %nc0 = select i1 %gt, i64 %c2, i64 %need
  %cap_hi = icmp ugt i64 %nc0, 2147483648
  %nc = select i1 %cap_hi, i64 %need, i64 %nc0
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %old = load ptr, ptr %dp
  %nb = call ptr @realloc(ptr %old, i64 %nc)
  %isnull = icmp eq ptr %nb, null
  br i1 %isnull, label %err_oom, label %ok_grow
err_oom:
  call void @up_oom()
  unreachable
ok_grow:
  store ptr %nb, ptr %dp
  store i64 %nc, ptr %cp
  br label %done
done:
  ret void
}

define internal i64 @up_bytebuf_len(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  ret i64 %n
}

define internal i64 @up_bytebuf_cap(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %cp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 2
  %c = load i64, ptr %cp
  ret i64 %c
}

define internal i64 @up_bytebuf_clear(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  store i64 0, ptr %lp
  ret i64 %h
}

define internal i64 @up_bytebuf_reserve(i64 %h, i64 %extra) {
entry:
  %neg = icmp sle i64 %extra, 0
  br i1 %neg, label %done, label %do_res
do_res:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %need = add i64 %n, %extra
  %wrap = icmp ult i64 %need, %n
  br i1 %wrap, label %err_wrap, label %ok_res
err_wrap:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok_res:
  call void @up_bytebuf_ensure(ptr %bb, i64 %need)
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_bytebuf_truncate(i64 %h, i64 %new_len) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %new_len, 0
  %cl0 = select i1 %neg, i64 0, i64 %new_len
  %lt = icmp slt i64 %cl0, %n
  %final = select i1 %lt, i64 %cl0, i64 %n
  store i64 %final, ptr %lp
  ret i64 %h
}

define internal i64 @up_bytebuf_ptr(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  %pi = ptrtoint ptr %d to i64
  ret i64 %pi
}

define internal i64 @up_bytebuf_get(i64 %h, i64 %idx) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %oob1 = icmp slt i64 %idx, 0
  %oob2 = icmp sge i64 %idx, %n
  %oob = or i1 %oob1, %oob2
  br i1 %oob, label %fail, label %ok
fail:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  %p = getelementptr i8, ptr %d, i64 %idx
  %v8 = load i8, ptr %p
  %v64 = zext i8 %v8 to i64
  ret i64 %v64
}

define internal i64 @up_bytebuf_set(i64 %h, i64 %idx, i64 %v) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %oob1 = icmp slt i64 %idx, 0
  %oob2 = icmp sge i64 %idx, %n
  %oob = or i1 %oob1, %oob2
  br i1 %oob, label %fail, label %ok
fail:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok:
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  %p = getelementptr i8, ptr %d, i64 %idx
  %v8 = trunc i64 %v to i8
  store i8 %v8, ptr %p
  ret i64 %h
}

define internal i64 @up_bytebuf_push(i64 %h, i64 %b) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %n1 = add i64 %n, 1
  call void @up_bytebuf_ensure(ptr %bb, i64 %n1)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  %p = getelementptr i8, ptr %d, i64 %n
  %b8 = trunc i64 %b to i8
  store i8 %b8, ptr %p
  store i64 %n1, ptr %lp
  ret i64 %h
}

define internal i64 @up_bytebuf_push_raw(i64 %h, ptr %src, i64 %slen) {
entry:
  %has = icmp sgt i64 %slen, 0
  br i1 %has, label %do_push, label %done
do_push:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %n = load i64, ptr %lp
  %nn = add i64 %n, %slen
  %wrap = icmp ult i64 %nn, %n
  br i1 %wrap, label %err_wrap, label %ok_push
err_wrap:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
ok_push:
  call void @up_bytebuf_ensure(ptr %bb, i64 %nn)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %d = load ptr, ptr %dp
  %dst = getelementptr i8, ptr %d, i64 %n
  %mc = call ptr @memcpy(ptr %dst, ptr %src, i64 %slen)
  store i64 %nn, ptr %lp
  br label %done
done:
  ret i64 %h
}

define internal i64 @up_bytebuf_push_bytes(i64 %h, i64 %bh) {
entry:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %d, i64 %n)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_bytes_range(i64 %h, i64 %bh, i64 %off, i64 %slen) {
entry:
  %has = icmp sgt i64 %slen, 0
  br i1 %has, label %chk, label %done
chk:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %off, 0
  %end = add i64 %off, %slen
  %wrap = icmp slt i64 %end, %off
  %oob = icmp sgt i64 %end, %n
  %b1 = or i1 %neg, %wrap
  %bad = or i1 %b1, %oob
  br i1 %bad, label %err_oob, label %do_push
err_oob:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
do_push:
  %src = getelementptr i8, ptr %d, i64 %off
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %src, i64 %slen)
  ret i64 %r
done:
  ret i64 %h
}

define internal i64 @up_bytebuf_push_ptr(i64 %h, i64 %paddr, i64 %slen) {
entry:
  %has = icmp sgt i64 %slen, 0
  br i1 %has, label %chk, label %done
chk:
  %isnull = icmp eq i64 %paddr, 0
  br i1 %isnull, label %err_null, label %do_push
err_null:
  call void @up_throw_code_msg(i64 -1, ptr @.ext_bytes_oob, i32 0, i32 0)
  unreachable
do_push:
  %src = inttoptr i64 %paddr to ptr
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %src, i64 %slen)
  ret i64 %r
done:
  ret i64 %h
}

define internal i64 @up_bytebuf_push_bytebuf(i64 %h, i64 %other) {
entry:
  %ob = call ptr @up_deref(i64 %other, i32 2147483612, i32 0, i32 0)
  %odp = getelementptr %UpByteBuf, ptr %ob, i32 0, i32 0
  %olp = getelementptr %UpByteBuf, ptr %ob, i32 0, i32 1
  %od = load ptr, ptr %odp
  %on = load i64, ptr %olp
  %has = icmp sgt i64 %on, 0
  br i1 %has, label %chk_self, label %done
chk_self:
  %same = icmp eq i64 %h, %other
  br i1 %same, label %do_self, label %do_other
do_self:
  %tmp = call ptr @malloc(i64 %on)
  %tnull = icmp eq ptr %tmp, null
  br i1 %tnull, label %done, label %self_copy
self_copy:
  %mc = call ptr @memcpy(ptr %tmp, ptr %od, i64 %on)
  %r1 = call i64 @up_bytebuf_push_raw(i64 %h, ptr %tmp, i64 %on)
  call void @free(ptr %tmp)
  ret i64 %r1
do_other:
  %r2 = call i64 @up_bytebuf_push_raw(i64 %h, ptr %od, i64 %on)
  ret i64 %r2
done:
  ret i64 %h
}

define internal ptr @up_bytebuf_to_hex(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %has = icmp sgt i64 %n, 0
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %s = call ptr @up_raw_to_hex(ptr %src, i64 %n)
  ret ptr %s
}

define internal i64 @up_bytebuf_push_str(i64 %h, ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %s, i64 %n)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_u16_le(i64 %h, i64 %v) {
entry:
  %tmp = alloca [2 x i8], align 1
  %v0 = trunc i64 %v to i8
  %s1 = lshr i64 %v, 8
  %v1 = trunc i64 %s1 to i8
  %p0 = getelementptr [2 x i8], ptr %tmp, i64 0, i64 0
  %p1 = getelementptr [2 x i8], ptr %tmp, i64 0, i64 1
  store i8 %v0, ptr %p0
  store i8 %v1, ptr %p1
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %tmp, i64 2)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_u16_be(i64 %h, i64 %v) {
entry:
  %tmp = alloca [2 x i8], align 1
  %s1 = lshr i64 %v, 8
  %v0 = trunc i64 %s1 to i8
  %v1 = trunc i64 %v to i8
  %p0 = getelementptr [2 x i8], ptr %tmp, i64 0, i64 0
  %p1 = getelementptr [2 x i8], ptr %tmp, i64 0, i64 1
  store i8 %v0, ptr %p0
  store i8 %v1, ptr %p1
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %tmp, i64 2)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_u32_le(i64 %h, i64 %v) {
entry:
  %tmp = alloca [4 x i8], align 1
  %v0 = trunc i64 %v to i8
  %s1 = lshr i64 %v, 8
  %v1 = trunc i64 %s1 to i8
  %s2 = lshr i64 %v, 16
  %v2 = trunc i64 %s2 to i8
  %s3 = lshr i64 %v, 24
  %v3 = trunc i64 %s3 to i8
  %p0 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 0
  %p1 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 1
  %p2 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 2
  %p3 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 3
  store i8 %v0, ptr %p0
  store i8 %v1, ptr %p1
  store i8 %v2, ptr %p2
  store i8 %v3, ptr %p3
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %tmp, i64 4)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_u32_be(i64 %h, i64 %v) {
entry:
  %tmp = alloca [4 x i8], align 1
  %s3 = lshr i64 %v, 24
  %v0 = trunc i64 %s3 to i8
  %s2 = lshr i64 %v, 16
  %v1 = trunc i64 %s2 to i8
  %s1 = lshr i64 %v, 8
  %v2 = trunc i64 %s1 to i8
  %v3 = trunc i64 %v to i8
  %p0 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 0
  %p1 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 1
  %p2 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 2
  %p3 = getelementptr [4 x i8], ptr %tmp, i64 0, i64 3
  store i8 %v0, ptr %p0
  store i8 %v1, ptr %p1
  store i8 %v2, ptr %p2
  store i8 %v3, ptr %p3
  %r = call i64 @up_bytebuf_push_raw(i64 %h, ptr %tmp, i64 4)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_i64_le(i64 %h, i64 %v) {
entry:
  %lo = and i64 %v, 4294967295
  %hi = lshr i64 %v, 32
  %r0 = call i64 @up_bytebuf_push_u32_le(i64 %h, i64 %lo)
  %r1 = call i64 @up_bytebuf_push_u32_le(i64 %h, i64 %hi)
  ret i64 %h
}

define internal i64 @up_bytebuf_push_i64_be(i64 %h, i64 %v) {
entry:
  %hi = lshr i64 %v, 32
  %lo = and i64 %v, 4294967295
  %r0 = call i64 @up_bytebuf_push_u32_be(i64 %h, i64 %hi)
  %r1 = call i64 @up_bytebuf_push_u32_be(i64 %h, i64 %lo)
  ret i64 %h
}

define internal i64 @up_bytebuf_push_f32_le(i64 %h, double %val) {
entry:
  %f32 = fptrunc double %val to float
  %u32 = bitcast float %f32 to i32
  %u64 = zext i32 %u32 to i64
  %r = call i64 @up_bytebuf_push_u32_le(i64 %h, i64 %u64)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_f32_be(i64 %h, double %val) {
entry:
  %f32 = fptrunc double %val to float
  %u32 = bitcast float %f32 to i32
  %u64 = zext i32 %u32 to i64
  %r = call i64 @up_bytebuf_push_u32_be(i64 %h, i64 %u64)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_f64_le(i64 %h, double %val) {
entry:
  %u = bitcast double %val to i64
  %r = call i64 @up_bytebuf_push_i64_le(i64 %h, i64 %u)
  ret i64 %r
}

define internal i64 @up_bytebuf_push_f64_be(i64 %h, double %val) {
entry:
  %u = bitcast double %val to i64
  %r = call i64 @up_bytebuf_push_i64_be(i64 %h, i64 %u)
  ret i64 %r
}

define internal i64 @up_bytebuf_to_bytes(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %out = call i64 @up_bytes_from_static(ptr %d, i64 %n)
  ret i64 %out
}

define internal ptr @up_bytebuf_to_str(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %has = icmp sgt i64 %n, 0
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  %sl = call i64 @strlen(ptr %out)
  %has_nul = icmp ult i64 %sl, %n
  br i1 %has_nul, label %mark_nul, label %done
mark_nul:
  store atomic i8 1, ptr @up_g_has_nul_str monotonic, align 1
  br label %done
done:
  ret ptr %out
}

define internal i64 @up_bytebuf_fnv1a64(i64 %h) {
entry:
  %bb = call ptr @up_deref(i64 %h, i32 2147483612, i32 0, i32 0)
  %dp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 0
  %lp = getelementptr %UpByteBuf, ptr %bb, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %step ]
  %acc = phi i64 [ -3750763034362895579, %entry ], [ %acc_n, %step ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ret, label %step
step:
  %bp = getelementptr i8, ptr %d, i64 %i
  %b = load i8, ptr %bp
  %b64 = zext i8 %b to i64
  %x = xor i64 %acc, %b64
  %acc_n = mul i64 %x, 1099511628211
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %acc
}

; === Bytes-first Crypto APIs (NUL-safe, v0.5.0) ===
define internal i64 @up_crypto_sha256_bytes(i64 %bh) {
entry:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %out = call i64 @up_bytes_alloc(i64 32)
  %ob = call ptr @up_deref(i64 %out, i32 2147483620, i32 0, i32 0)
  %odp = getelementptr %UpBytes, ptr %ob, i32 0, i32 0
  %od = load ptr, ptr %odp
  call void @up_crypto_sha256_raw(ptr %d, i64 %n, ptr %od)
  ret i64 %out
}

define internal ptr @up_crypto_sha256_hex_bytes(i64 %bh) {
entry:
  %dig = call i64 @up_crypto_sha256_bytes(i64 %bh)
  %hex = call ptr @up_bytes_to_hex(i64 %dig)
  ret ptr %hex
}

define internal ptr @up_crypto_sha256_file(ptr %path) {
entry:
  %fp = call ptr @fopen(ptr %path, ptr @.ext_mode_rb)
  %bad = icmp eq ptr %fp, null
  br i1 %bad, label %ret_empty, label %do_read
ret_empty:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %es
do_read:
  %st = alloca [8 x i32], align 4
  store i32 1779033703, ptr %st
  %s1 = getelementptr i32, ptr %st, i64 1
  store i32 -1150833019, ptr %s1
  %s2 = getelementptr i32, ptr %st, i64 2
  store i32 1013904242, ptr %s2
  %s3 = getelementptr i32, ptr %st, i64 3
  store i32 -1521486534, ptr %s3
  %s4 = getelementptr i32, ptr %st, i64 4
  store i32 1359893119, ptr %s4
  %s5 = getelementptr i32, ptr %st, i64 5
  store i32 -1694144372, ptr %s5
  %s6 = getelementptr i32, ptr %st, i64 6
  store i32 528734635, ptr %s6
  %s7 = getelementptr i32, ptr %st, i64 7
  store i32 1541459225, ptr %s7
  %blk = alloca [128 x i8], align 8
  %blen_p = alloca i64, align 8
  %tot_p = alloca i64, align 8
  store i64 0, ptr %blen_p
  store i64 0, ptr %tot_p
  %chunk = alloca [16384 x i8], align 8
  br label %rloop
rloop:
  %got = call i64 @fread(ptr %chunk, i64 1, i64 16384, ptr %fp)
  %more = icmp ugt i64 %got, 0
  br i1 %more, label %radd, label %rdone
radd:
  %t0 = load i64, ptr %tot_p
  %t1 = add i64 %t0, %got
  store i64 %t1, ptr %tot_p
  br label %floop
floop:
  %off = phi i64 [ 0, %radd ], [ %off_n, %fnext ]
  %rem_c = sub i64 %got, %off
  %has_c = icmp ugt i64 %rem_c, 0
  br i1 %has_c, label %fstep, label %rloop
fstep:
  %bl = load i64, ptr %blen_p
  %bl_zero = icmp eq i64 %bl, 0
  %ge64 = icmp uge i64 %rem_c, 64
  %direct = and i1 %bl_zero, %ge64
  br i1 %direct, label %fdirect, label %fcopy
fdirect:
  %cp_d = getelementptr [16384 x i8], ptr %chunk, i64 0, i64 %off
  call void @up_sha256_block(ptr %st, ptr %cp_d)
  %off_d = add i64 %off, 64
  br label %fnext
fcopy:
  %need = sub i64 64, %bl
  %lt_need = icmp ult i64 %rem_c, %need
  %take = select i1 %lt_need, i64 %rem_c, i64 %need
  %dst_b = getelementptr [128 x i8], ptr %blk, i64 0, i64 %bl
  %src_c = getelementptr [16384 x i8], ptr %chunk, i64 0, i64 %off
  %mc_f = call ptr @memcpy(ptr %dst_b, ptr %src_c, i64 %take)
  %nbl = add i64 %bl, %take
  %off_c = add i64 %off, %take
  %full = icmp eq i64 %nbl, 64
  br i1 %full, label %fflush, label %fstore
fflush:
  call void @up_sha256_block(ptr %st, ptr %blk)
  store i64 0, ptr %blen_p
  br label %fnext
fstore:
  store i64 %nbl, ptr %blen_p
  br label %fnext
fnext:
  %off_n = phi i64 [ %off_d, %fdirect ], [ %off_c, %fflush ], [ %off_c, %fstore ]
  br label %floop
rdone:
  %fc = call i32 @fclose(ptr %fp)
  %rem = load i64, ptr %blen_p
  %dlen = load i64, ptr %tot_p
  %z_start = getelementptr [128 x i8], ptr %blk, i64 0, i64 %rem
  %z_cnt = sub i64 128, %rem
  call void @llvm.memset.p0.i64(ptr %z_start, i8 0, i64 %z_cnt, i1 false)
  store i8 -128, ptr %z_start
  %two_blks = icmp uge i64 %rem, 56
  %len_off = select i1 %two_blks, i64 120, i64 56
  %bitlen = shl i64 %dlen, 3
  br label %lloop
lloop:
  %li = phi i64 [ 0, %rdone ], [ %li_n, %lbody ]
  %ldone = icmp uge i64 %li, 8
  br i1 %ldone, label %fin_blks, label %lbody
lbody:
  %sh_amt = sub i64 7, %li
  %sh_bits = shl i64 %sh_amt, 3
  %bv_l = lshr i64 %bitlen, %sh_bits
  %b8_l = trunc i64 %bv_l to i8
  %lo_l = add i64 %len_off, %li
  %lp_l = getelementptr [128 x i8], ptr %blk, i64 0, i64 %lo_l
  store i8 %b8_l, ptr %lp_l
  %li_n = add i64 %li, 1
  br label %lloop
fin_blks:
  call void @up_sha256_block(ptr %st, ptr %blk)
  br i1 %two_blks, label %blk2, label %emit_dig
blk2:
  %b2p = getelementptr [128 x i8], ptr %blk, i64 0, i64 64
  call void @up_sha256_block(ptr %st, ptr %b2p)
  br label %emit_dig
emit_dig:
  %dig = alloca [32 x i8], align 8
  br label %oloop
oloop:
  %oi = phi i64 [ 0, %emit_dig ], [ %oi_n, %obody ]
  %odone = icmp uge i64 %oi, 8
  br i1 %odone, label %hstart, label %obody
obody:
  %stp = getelementptr i32, ptr %st, i64 %oi
  %sv = load i32, ptr %stp
  %oo = shl i64 %oi, 2
  %sv0 = lshr i32 %sv, 24
  %sv1 = lshr i32 %sv, 16
  %sv2 = lshr i32 %sv, 8
  %c0 = trunc i32 %sv0 to i8
  %c1 = trunc i32 %sv1 to i8
  %c2 = trunc i32 %sv2 to i8
  %c3 = trunc i32 %sv to i8
  %q0 = getelementptr [32 x i8], ptr %dig, i64 0, i64 %oo
  %oo1 = add i64 %oo, 1
  %q1 = getelementptr [32 x i8], ptr %dig, i64 0, i64 %oo1
  %oo2 = add i64 %oo, 2
  %q2 = getelementptr [32 x i8], ptr %dig, i64 0, i64 %oo2
  %oo3 = add i64 %oo, 3
  %q3 = getelementptr [32 x i8], ptr %dig, i64 0, i64 %oo3
  store i8 %c0, ptr %q0
  store i8 %c1, ptr %q1
  store i8 %c2, ptr %q2
  store i8 %c3, ptr %q3
  %oi_n = add i64 %oi, 1
  br label %oloop
hstart:
  %hex = alloca [65 x i8], align 1
  br label %hloop
hloop:
  %i = phi i64 [ 0, %hstart ], [ %ni, %hbody ]
  %hd = icmp uge i64 %i, 32
  br i1 %hd, label %hdone, label %hbody
hbody:
  %dp = getelementptr [32 x i8], ptr %dig, i64 0, i64 %i
  %bv = load i8, ptr %dp
  %b64 = zext i8 %bv to i64
  %hi = lshr i64 %b64, 4
  %lo = and i64 %b64, 15
  %hp = getelementptr [17 x i8], ptr @.ext_hex_digits, i64 0, i64 %hi
  %lp = getelementptr [17 x i8], ptr @.ext_hex_digits, i64 0, i64 %lo
  %hc = load i8, ptr %hp
  %lc = load i8, ptr %lp
  %i2 = shl i64 %i, 1
  %i21 = or i64 %i2, 1
  %o0 = getelementptr [65 x i8], ptr %hex, i64 0, i64 %i2
  %o1 = getelementptr [65 x i8], ptr %hex, i64 0, i64 %i21
  store i8 %hc, ptr %o0
  store i8 %lc, ptr %o1
  %ni = add i64 %i, 1
  br label %hloop
hdone:
  %res = call ptr @up_str_copy_scope(ptr %hex, i64 64)
  ret ptr %res
}

define internal i64 @up_crypto_hmac_sha256_bytes(i64 %kh, i64 %dh) {
entry:
  %kb = call ptr @up_deref(i64 %kh, i32 2147483620, i32 0, i32 0)
  %kdp = getelementptr %UpBytes, ptr %kb, i32 0, i32 0
  %klp = getelementptr %UpBytes, ptr %kb, i32 0, i32 1
  %kd = load ptr, ptr %kdp
  %kn = load i64, ptr %klp
  %db = call ptr @up_deref(i64 %dh, i32 2147483620, i32 0, i32 0)
  %ddp = getelementptr %UpBytes, ptr %db, i32 0, i32 0
  %dlp = getelementptr %UpBytes, ptr %db, i32 0, i32 1
  %dd = load ptr, ptr %ddp
  %dn = load i64, ptr %dlp
  %kblk = alloca [64 x i8], align 8
  call void @llvm.memset.p0.i64(ptr %kblk, i8 0, i64 64, i1 false)
  %longk = icmp ugt i64 %kn, 64
  br i1 %longk, label %hashk, label %copyk
hashk:
  call void @up_crypto_sha256_raw(ptr %kd, i64 %kn, ptr %kblk)
  br label %mk_pads
copyk:
  %hask = icmp sgt i64 %kn, 0
  br i1 %hask, label %docpk, label %mk_pads
docpk:
  %mc0 = call ptr @memcpy(ptr %kblk, ptr %kd, i64 %kn)
  br label %mk_pads
mk_pads:
  %inlen = add i64 %dn, 64
  %inbuf = call ptr @malloc(i64 %inlen)
  %obuf = alloca [96 x i8], align 8
  br label %ploop
ploop:
  %pi = phi i64 [ 0, %mk_pads ], [ %pni, %pbody ]
  %pd = icmp uge i64 %pi, 64
  br i1 %pd, label %pdone, label %pbody
pbody:
  %kp = getelementptr [64 x i8], ptr %kblk, i64 0, i64 %pi
  %kv = load i8, ptr %kp
  %iv = xor i8 %kv, 54
  %ov = xor i8 %kv, 92
  %ip = getelementptr i8, ptr %inbuf, i64 %pi
  %op = getelementptr [96 x i8], ptr %obuf, i64 0, i64 %pi
  store i8 %iv, ptr %ip
  store i8 %ov, ptr %op
  %pni = add i64 %pi, 1
  br label %ploop
pdone:
  %hasd = icmp sgt i64 %dn, 0
  br i1 %hasd, label %cp_d, label %do_h
cp_d:
  %idst = getelementptr i8, ptr %inbuf, i64 64
  %mc1 = call ptr @memcpy(ptr %idst, ptr %dd, i64 %dn)
  br label %do_h
do_h:
  %idig = getelementptr [96 x i8], ptr %obuf, i64 0, i64 64
  call void @up_crypto_sha256_raw(ptr %inbuf, i64 %inlen, ptr %idig)
  call void @free(ptr %inbuf)
  %out = call i64 @up_bytes_alloc(i64 32)
  %outb = call ptr @up_deref(i64 %out, i32 2147483620, i32 0, i32 0)
  %outdp = getelementptr %UpBytes, ptr %outb, i32 0, i32 0
  %outd = load ptr, ptr %outdp
  call void @up_crypto_sha256_raw(ptr %obuf, i64 96, ptr %outd)
  ret i64 %out
}

define internal ptr @up_crypto_hmac_sha256_hex_bytes(i64 %kh, i64 %dh) {
entry:
  %dig = call i64 @up_crypto_hmac_sha256_bytes(i64 %kh, i64 %dh)
  %hex = call ptr @up_bytes_to_hex(i64 %dig)
  ret ptr %hex
}

define internal i1 @up_crypto_const_eq_bytes(i64 %ah, i64 %bh) {
entry:
  %a = call ptr @up_deref(i64 %ah, i32 2147483620, i32 0, i32 0)
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dap = getelementptr %UpBytes, ptr %a, i32 0, i32 0
  %lap = getelementptr %UpBytes, ptr %a, i32 0, i32 1
  %dbp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lbp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %da = load ptr, ptr %dap
  %la = load i64, ptr %lap
  %db = load ptr, ptr %dbp
  %lb = load i64, ptr %lbp
  %init_diff = xor i64 %la, %lb
  %lt = icmp slt i64 %la, %lb
  %n = select i1 %lt, i64 %la, i64 %lb
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %ni, %body ]
  %diff = phi i64 [ %init_diff, %entry ], [ %ndiff, %body ]
  %done = icmp sge i64 %i, %n
  br i1 %done, label %fin, label %body
body:
  %pa = getelementptr i8, ptr %da, i64 %i
  %pb = getelementptr i8, ptr %db, i64 %i
  %va = load i8, ptr %pa
  %vb = load i8, ptr %pb
  %vx = xor i8 %va, %vb
  %vx64 = zext i8 %vx to i64
  %ndiff = or i64 %diff, %vx64
  %ni = add i64 %i, 1
  br label %loop
fin:
  %eq = icmp eq i64 %diff, 0
  ret i1 %eq
}

define internal i64 @up_crypto_chacha20_xor_bytes(i64 %kh, i64 %nh, i64 %ctr, i64 %dh) {
entry:
  %kb = call ptr @up_deref(i64 %kh, i32 2147483620, i32 0, i32 0)
  %kdp = getelementptr %UpBytes, ptr %kb, i32 0, i32 0
  %klp = getelementptr %UpBytes, ptr %kb, i32 0, i32 1
  %kd = load ptr, ptr %kdp
  %kn = load i64, ptr %klp
  %nb = call ptr @up_deref(i64 %nh, i32 2147483620, i32 0, i32 0)
  %ndp = getelementptr %UpBytes, ptr %nb, i32 0, i32 0
  %nlp = getelementptr %UpBytes, ptr %nb, i32 0, i32 1
  %nd = load ptr, ptr %ndp
  %nn = load i64, ptr %nlp
  %db = call ptr @up_deref(i64 %dh, i32 2147483620, i32 0, i32 0)
  %ddp = getelementptr %UpBytes, ptr %db, i32 0, i32 0
  %dlp = getelementptr %UpBytes, ptr %db, i32 0, i32 1
  %dd = load ptr, ptr %ddp
  %dn = load i64, ptr %dlp
  %k32 = alloca [32 x i8], align 8
  %n32 = alloca [32 x i8], align 8
  call void @llvm.memset.p0.i64(ptr %k32, i8 0, i64 32, i1 false)
  call void @llvm.memset.p0.i64(ptr %n32, i8 0, i64 32, i1 false)
  %k_is32 = icmp eq i64 %kn, 32
  br i1 %k_is32, label %cp_k, label %hash_k
cp_k:
  %mck = call ptr @memcpy(ptr %k32, ptr %kd, i64 32)
  br label %prep_n
hash_k:
  call void @up_crypto_sha256_raw(ptr %kd, i64 %kn, ptr %k32)
  br label %prep_n
prep_n:
  %n_is12 = icmp eq i64 %nn, 12
  br i1 %n_is12, label %cp_n12, label %chk_n32
cp_n12:
  %mcn12 = call ptr @memcpy(ptr %n32, ptr %nd, i64 12)
  br label %run_cc
chk_n32:
  %n_gt12 = icmp ugt i64 %nn, 12
  br i1 %n_gt12, label %hash_n, label %cp_nsmall
cp_nsmall:
  %hasn = icmp sgt i64 %nn, 0
  br i1 %hasn, label %docpn, label %run_cc
docpn:
  %mcns = call ptr @memcpy(ptr %n32, ptr %nd, i64 %nn)
  br label %run_cc
hash_n:
  call void @up_crypto_sha256_raw(ptr %nd, i64 %nn, ptr %n32)
  br label %run_cc
run_cc:
  %out = call i64 @up_bytes_alloc(i64 %dn)
  %outb = call ptr @up_deref(i64 %out, i32 2147483620, i32 0, i32 0)
  %outdp = getelementptr %UpBytes, ptr %outb, i32 0, i32 0
  %outd = load ptr, ptr %outdp
  call void @up_chacha20_raw_buf(ptr %k32, ptr %n32, i64 %ctr, ptr %dd, ptr %outd, i64 %dn)
  ret i64 %out
}

define internal i64 @up_file_append(ptr %path, ptr %s) {
entry:
  %fp = call ptr @fopen(ptr %path, ptr @.ext_mode_ab)
  %bad = icmp eq ptr %fp, null
  br i1 %bad, label %ret_neg, label %wr
ret_neg:
  ret i64 -1
wr:
  %n = call i64 @up_str_len(ptr %s)
  %has = icmp ugt i64 %n, 0
  br i1 %has, label %do_wr, label %cls
do_wr:
  %w = call i64 @fwrite(ptr %s, i64 1, i64 %n, ptr %fp)
  br label %cls
cls:
  %res = phi i64 [ 0, %wr ], [ %w, %do_wr ]
  %c = call i32 @fclose(ptr %fp)
  ret i64 %res
}

define internal i64 @up_file_append_bytes(ptr %path, i64 %bh) {
entry:
  %b = call ptr @up_deref(i64 %bh, i32 2147483620, i32 0, i32 0)
  %dp = getelementptr %UpBytes, ptr %b, i32 0, i32 0
  %lp = getelementptr %UpBytes, ptr %b, i32 0, i32 1
  %d = load ptr, ptr %dp
  %n = load i64, ptr %lp
  %fp = call ptr @fopen(ptr %path, ptr @.ext_mode_ab)
  %bad = icmp eq ptr %fp, null
  br i1 %bad, label %ret_neg, label %wr
ret_neg:
  ret i64 -1
wr:
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %do_wr, label %cls
do_wr:
  %w = call i64 @fwrite(ptr %d, i64 1, i64 %n, ptr %fp)
  br label %cls
cls:
  %res = phi i64 [ 0, %wr ], [ %w, %do_wr ]
  %c = call i32 @fclose(ptr %fp)
  ret i64 %res
}



