; === Json & Regex struct layouts ===
; UpJsonNode: { i8 kind (0=inv,1=null,2=bool,3=int,4=float,5=str,6=arr,7=obj), i8 bval, i64 ival, double fval, ptr sval, ptr keys, ptr vals, i64 len, i64 cap, i32 refcnt }
%UpJsonNode = type { i8, i8, i64, double, ptr, ptr, ptr, i64, i64, i32 }
; UpJsonHandle: { ptr node, i8 owns }
%UpJsonHandle = type { ptr, i8 }
; UpRegex: { [64 x i8] regex_t, i8 valid }
%UpRegex = type { [64 x i8], i8 }
; UpRegMatch: 16-byte buffer fits both 32-bit regoff_t (glibc) and 64-bit regoff_t (musl, Darwin)
%UpRegMatch = type { i64, i64 }

@.std_type_json   = private unnamed_addr constant [5 x i8] c"Json\00", align 1
@.std_type_regex  = private unnamed_addr constant [6 x i8] c"Regex\00", align 1
@.std_jk_invalid  = private unnamed_addr constant [8 x i8] c"invalid\00", align 1
@.std_jk_null     = private unnamed_addr constant [5 x i8] c"null\00", align 1
@.std_jk_bool     = private unnamed_addr constant [5 x i8] c"bool\00", align 1
@.std_jk_int      = private unnamed_addr constant [4 x i8] c"int\00", align 1
@.std_jk_float    = private unnamed_addr constant [6 x i8] c"float\00", align 1
@.std_jk_string   = private unnamed_addr constant [7 x i8] c"string\00", align 1
@.std_jk_array    = private unnamed_addr constant [6 x i8] c"array\00", align 1
@.std_jk_object   = private unnamed_addr constant [7 x i8] c"object\00", align 1
@.std_j_true      = private unnamed_addr constant [5 x i8] c"true\00", align 1
@.std_j_false     = private unnamed_addr constant [6 x i8] c"false\00", align 1
@.std_j_esc_q     = private unnamed_addr constant [3 x i8] c"\5C\22\00", align 1
@.std_j_esc_bs    = private unnamed_addr constant [3 x i8] c"\5C\5C\00", align 1
@.std_j_esc_n     = private unnamed_addr constant [3 x i8] c"\5Cn\00", align 1
@.std_j_esc_r     = private unnamed_addr constant [3 x i8] c"\5Cr\00", align 1
@.std_j_esc_t     = private unnamed_addr constant [3 x i8] c"\5Ct\00", align 1

; =====================================================================
; 7. Json (C-speed single-pass recursive-descent parser & serializer)
; =====================================================================
define internal ptr @up_json_alloc_node(i8 %kind) inlinehint {
entry:
  %sz_p = getelementptr %UpJsonNode, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %n = call ptr @calloc(i64 1, i64 %sz)
  %ok = icmp ne ptr %n, null
  br i1 %ok, label %init, label %oom
oom:
  call void @up_oom()
  unreachable
init:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  store i8 %kind, ptr %kp
  %rcp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 9
  store i32 1, ptr %rcp
  ret ptr %n
}

define internal void @up_json_retain(ptr %n) inlinehint {
entry:
  %null = icmp eq ptr %n, null
  br i1 %null, label %done, label %inc
inc:
  %rcp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 9
  %rc = load i32, ptr %rcp
  %rc1 = add i32 %rc, 1
  store i32 %rc1, ptr %rcp
  br label %done
done:
  ret void
}

define internal void @up_json_free_node(ptr %root) {
entry:
  %null = icmp eq ptr %root, null
  br i1 %null, label %done, label %init
init:
  %stk_p = alloca ptr, align 8
  %cap_p = alloca i64, align 8
  %top_p = alloca i64, align 8
  %s0 = call ptr @malloc(i64 512)
  %s0_null = icmp eq ptr %s0, null
  br i1 %s0_null, label %done, label %push_root
push_root:
  store ptr %root, ptr %s0
  store ptr %s0, ptr %stk_p
  store i64 64, ptr %cap_p
  store i64 1, ptr %top_p
  br label %wloop
wloop:
  %top = load i64, ptr %top_p
  %empty = icmp eq i64 %top, 0
  br i1 %empty, label %cleanup, label %pop
pop:
  %ntop = sub i64 %top, 1
  store i64 %ntop, ptr %top_p
  %stk = load ptr, ptr %stk_p
  %np = getelementptr ptr, ptr %stk, i64 %ntop
  %n = load ptr, ptr %np
  %n_null = icmp eq ptr %n, null
  br i1 %n_null, label %wloop, label %dec_rc
dec_rc:
  %rcp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 9
  %rc0 = load i32, ptr %rcp
  %rc1 = sub i32 %rc0, 1
  store i32 %rc1, ptr %rcp
  %still_alive = icmp sgt i32 %rc1, 0
  br i1 %still_alive, label %wloop, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_str = icmp eq i8 %k, 5
  br i1 %is_str, label %free_str, label %chk_arr
free_str:
  %sp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 4
  %sv = load ptr, ptr %sp
  call void @free(ptr %sv)
  br label %free_self
chk_arr:
  %is_arr = icmp eq i8 %k, 6
  %is_obj = icmp eq i8 %k, 7
  %is_cont = or i1 %is_arr, %is_obj
  br i1 %is_cont, label %free_cont, label %free_self
free_cont:
  %lp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %len = load i64, ptr %lp
  %ksp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 5
  %vsp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %keys = load ptr, ptr %ksp
  %vals = load ptr, ptr %vsp
  br label %floop
floop:
  %i = phi i64 [ 0, %free_cont ], [ %i_n, %flatch ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %free_arrs, label %fbody
fbody:
  br i1 %is_obj, label %fk, label %fv
fk:
  %k_i_p = getelementptr ptr, ptr %keys, i64 %i
  %k_i = load ptr, ptr %k_i_p
  call void @free(ptr %k_i)
  br label %fv
fv:
  %v_i_p = getelementptr ptr, ptr %vals, i64 %i
  %v_i = load ptr, ptr %v_i_p
  %v_null = icmp eq ptr %v_i, null
  br i1 %v_null, label %flatch, label %push_child
push_child:
  %ct = load i64, ptr %top_p
  %cc = load i64, ptr %cap_p
  %need_g = icmp uge i64 %ct, %cc
  br i1 %need_g, label %grow_stk, label %do_push
grow_stk:
  %ncap = mul i64 %cc, 2
  %nbytes = mul i64 %ncap, 8
  %ostk = load ptr, ptr %stk_p
  %nstk = call ptr @realloc(ptr %ostk, i64 %nbytes)
  %ng_null = icmp eq ptr %nstk, null
  br i1 %ng_null, label %flatch, label %save_grow
save_grow:
  store ptr %nstk, ptr %stk_p
  store i64 %ncap, ptr %cap_p
  br label %do_push
do_push:
  %pstk = load ptr, ptr %stk_p
  %pp = getelementptr ptr, ptr %pstk, i64 %ct
  store ptr %v_i, ptr %pp
  %ct1 = add i64 %ct, 1
  store i64 %ct1, ptr %top_p
  br label %flatch
flatch:
  %i_n = add i64 %i, 1
  br label %floop
free_arrs:
  call void @free(ptr %keys)
  call void @free(ptr %vals)
  br label %free_self
free_self:
  call void @free(ptr %n)
  br label %wloop
cleanup:
  %fstk = load ptr, ptr %stk_p
  call void @free(ptr %fstk)
  br label %done
done:
  ret void
}

define internal void @up_json_deinit(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483626, i32 0, i32 0)
  %op = getelementptr %UpJsonHandle, ptr %box, i32 0, i32 1
  %owns = load i8, ptr %op
  %do_free = icmp ne i8 %owns, 0
  br i1 %do_free, label %free_it, label %done
free_it:
  %np = getelementptr %UpJsonHandle, ptr %box, i32 0, i32 0
  %node = load ptr, ptr %np
  call void @up_json_free_node(ptr %node)
  store ptr null, ptr %np
  store i8 0, ptr %op
  br label %done
done:
  ret void
}

define internal i64 @up_json_wrap(ptr %node, i8 %owns) inlinehint {
entry:
  %need_ret = icmp eq i8 %owns, 0
  br i1 %need_ret, label %do_ret, label %alloc_h
do_ret:
  call void @up_json_retain(ptr %node)
  br label %alloc_h
alloc_h:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483626, ptr @.std_type_json, i64 16, ptr @up_json_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483626, i32 0, i32 0)
  %np = getelementptr %UpJsonHandle, ptr %box, i32 0, i32 0
  %op = getelementptr %UpJsonHandle, ptr %box, i32 0, i32 1
  store ptr %node, ptr %np
  store i8 1, ptr %op
  ret i64 %h
}

define internal void @up_json_arr_append(ptr %arr, ptr %child) {
entry:
  %vsp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 6
  %lp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 7
  %cp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 8
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %put
grow:
  %z = icmp eq i64 %cap, 0
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 8, i64 %d
  %bytes = mul i64 %ncap, 8
  %old = load ptr, ptr %vsp
  %nb = call ptr @realloc(ptr %old, i64 %bytes)
  store ptr %nb, ptr %vsp
  store i64 %ncap, ptr %cp
  br label %put
put:
  %vals = load ptr, ptr %vsp
  %ep = getelementptr ptr, ptr %vals, i64 %len
  store ptr %child, ptr %ep
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %lp
  ret void
}

define internal void @up_json_obj_put_owned(ptr %obj, ptr %owned_key, ptr %child) {
entry:
  %ksp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 5
  %vsp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 6
  %lp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 7
  %cp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 8
  %len = load i64, ptr %lp
  %cap = load i64, ptr %cp
  %need = icmp uge i64 %len, %cap
  br i1 %need, label %grow, label %put
grow:
  %z = icmp eq i64 %cap, 0
  %d = shl i64 %cap, 1
  %ncap = select i1 %z, i64 8, i64 %d
  %bytes = mul i64 %ncap, 8
  %ok = load ptr, ptr %ksp
  %ov = load ptr, ptr %vsp
  %nk = call ptr @realloc(ptr %ok, i64 %bytes)
  %nv = call ptr @realloc(ptr %ov, i64 %bytes)
  store ptr %nk, ptr %ksp
  store ptr %nv, ptr %vsp
  store i64 %ncap, ptr %cp
  br label %put
put:
  %keys = load ptr, ptr %ksp
  %vals = load ptr, ptr %vsp
  %kp = getelementptr ptr, ptr %keys, i64 %len
  %vp = getelementptr ptr, ptr %vals, i64 %len
  store ptr %owned_key, ptr %kp
  store ptr %child, ptr %vp
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %lp
  ret void
}

define internal void @up_json_skip_ws(ptr %cur_p) alwaysinline nounwind {
entry:
  %p0 = load ptr, ptr %cur_p
  br label %loop
loop:
  %p = phi ptr [ %p0, %entry ], [ %pn, %step ]
  %c = load i8, ptr %p
  %s1 = icmp eq i8 %c, 32
  %s2 = icmp eq i8 %c, 9
  %s3 = icmp eq i8 %c, 10
  %s4 = icmp eq i8 %c, 13
  %a = or i1 %s1, %s2
  %b = or i1 %s3, %s4
  %ws = or i1 %a, %b
  br i1 %ws, label %step, label %done
step:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %loop
done:
  store ptr %p, ptr %cur_p
  ret void
}

define internal i32 @up_json_hex_nibble(ptr %base, i64 %off) alwaysinline nounwind {
entry:
  %p = getelementptr i8, ptr %base, i64 %off
  %c = load i8, ptr %p
  %is0 = icmp uge i8 %c, 48
  %le9 = icmp ule i8 %c, 57
  %dig = and i1 %is0, %le9
  br i1 %dig, label %r_dig, label %chk_up
r_dig:
  %d = sub i8 %c, 48
  %dz = zext i8 %d to i32
  ret i32 %dz
chk_up:
  %geA = icmp uge i8 %c, 65
  %leF = icmp ule i8 %c, 70
  %up = and i1 %geA, %leF
  br i1 %up, label %r_up, label %chk_lo
r_up:
  %u = sub i8 %c, 55
  %uz = zext i8 %u to i32
  ret i32 %uz
chk_lo:
  %gea = icmp uge i8 %c, 97
  %lef = icmp ule i8 %c, 102
  %lo = and i1 %gea, %lef
  br i1 %lo, label %r_lo, label %bad
r_lo:
  %l = sub i8 %c, 87
  %lz = zext i8 %l to i32
  ret i32 %lz
bad:
  ret i32 -1
}

; Fast path scans for unescaped string (single malloc+memcpy); slow path decodes escapes
define internal ptr @up_json_parse_str_raw(ptr %cur_p) {
entry:
  %p0 = load ptr, ptr %cur_p
  %q = load i8, ptr %p0
  %is_q = icmp eq i8 %q, 34
  br i1 %is_q, label %scan_fast, label %fail
scan_fast:
  %start = getelementptr i8, ptr %p0, i64 1
  br label %floop
floop:
  %p = phi ptr [ %start, %scan_fast ], [ %pn, %fstep ]
  %c = load i8, ptr %p
  %is_end = icmp eq i8 %c, 34
  br i1 %is_end, label %fast_ok, label %fchk
fchk:
  %is_bs = icmp eq i8 %c, 92
  br i1 %is_bs, label %slow_path, label %fchk_nul
fchk_nul:
  %is_ctrl = icmp ult i8 %c, 32
  br i1 %is_ctrl, label %fail, label %fstep
fstep:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %floop
fast_ok:
  %pa = ptrtoint ptr %p to i64
  %sa = ptrtoint ptr %start to i64
  %n = sub i64 %pa, %sa
  %dup = call ptr @up_str_dup_c(ptr %start, i64 %n)
  %after = getelementptr i8, ptr %p, i64 1
  store ptr %after, ptr %cur_p
  ret ptr %dup
slow_path:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %pre_a = ptrtoint ptr %p to i64
  %pre_s = ptrtoint ptr %start to i64
  %pre_n = sub i64 %pre_a, %pre_s
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %start, i64 %pre_n)
  br label %sloop
sloop:
  %sp = phi ptr [ %p, %slow_path ], [ %sp_n, %slatch ]
  %sc = load i8, ptr %sp
  %s_end = icmp eq i8 %sc, 34
  br i1 %s_end, label %slow_ok, label %s_chk_nul
s_chk_nul:
  %s_ctrl = icmp ult i8 %sc, 32
  br i1 %s_ctrl, label %slow_fail, label %s_chk_bs
s_chk_bs:
  %s_bs = icmp eq i8 %sc, 92
  br i1 %s_bs, label %do_esc, label %plain_ch
plain_ch:
  call void @up_rawbuf_append_byte(ptr %buf, i8 %sc)
  %sp_p1 = getelementptr i8, ptr %sp, i64 1
  br label %slatch
do_esc:
  %ep = getelementptr i8, ptr %sp, i64 1
  %ec = load i8, ptr %ep
  %enul = icmp eq i8 %ec, 0
  br i1 %enul, label %slow_fail, label %esc_chk_u
esc_chk_u:
  %is_u = icmp eq i8 %ec, 117
  br i1 %is_u, label %esc_u, label %esc_sw
esc_u:
  %uh0 = call i32 @up_json_hex_nibble(ptr %sp, i64 2)
  %ub0 = icmp slt i32 %uh0, 0
  br i1 %ub0, label %slow_fail, label %esc_u1
esc_u1:
  %uh1 = call i32 @up_json_hex_nibble(ptr %sp, i64 3)
  %ub1 = icmp slt i32 %uh1, 0
  br i1 %ub1, label %slow_fail, label %esc_u2
esc_u2:
  %uh2 = call i32 @up_json_hex_nibble(ptr %sp, i64 4)
  %ub2 = icmp slt i32 %uh2, 0
  br i1 %ub2, label %slow_fail, label %esc_u3
esc_u3:
  %uh3 = call i32 @up_json_hex_nibble(ptr %sp, i64 5)
  %ub3 = icmp slt i32 %uh3, 0
  br i1 %ub3, label %slow_fail, label %esc_u_ok
esc_u_ok:
  %u0s = shl i32 %uh0, 12
  %u1s = shl i32 %uh1, 8
  %u2s = shl i32 %uh2, 4
  %uc0 = or i32 %u0s, %u1s
  %uc1 = or i32 %u2s, %uh3
  %ucp_raw = or i32 %uc0, %uc1
  ; Check for UTF-16 surrogates: 0xD800..0xDBFF (high) must be followed by \uDC00..\uDFFF (low); lone surrogates are rejected
  %is_hi_ge = icmp uge i32 %ucp_raw, 55296
  %is_hi_le = icmp ule i32 %ucp_raw, 56319
  %is_hi_sur = and i1 %is_hi_ge, %is_hi_le
  br i1 %is_hi_sur, label %esc_sur_pair, label %esc_chk_lo_sur
esc_chk_lo_sur:
  %is_lo_ge = icmp uge i32 %ucp_raw, 56320
  %is_lo_le = icmp ule i32 %ucp_raw, 57343
  %is_lo_sur = and i1 %is_lo_ge, %is_lo_le
  br i1 %is_lo_sur, label %slow_fail, label %esc_bmp
esc_sur_pair:
  %sp_nx0 = getelementptr i8, ptr %sp, i64 6
  %sc_nx0 = load i8, ptr %sp_nx0
  %nx_bs = icmp eq i8 %sc_nx0, 92
  br i1 %nx_bs, label %esc_sur_u, label %slow_fail
esc_sur_u:
  %sp_nx1 = getelementptr i8, ptr %sp, i64 7
  %sc_nx1 = load i8, ptr %sp_nx1
  %nx_u = icmp eq i8 %sc_nx1, 117
  br i1 %nx_u, label %esc_sur_h0, label %slow_fail
esc_sur_h0:
  %lh0 = call i32 @up_json_hex_nibble(ptr %sp_nx0, i64 2)
  %lb0 = icmp slt i32 %lh0, 0
  br i1 %lb0, label %slow_fail, label %esc_sur_h1
esc_sur_h1:
  %lh1 = call i32 @up_json_hex_nibble(ptr %sp_nx0, i64 3)
  %lb1 = icmp slt i32 %lh1, 0
  br i1 %lb1, label %slow_fail, label %esc_sur_h2
esc_sur_h2:
  %lh2 = call i32 @up_json_hex_nibble(ptr %sp_nx0, i64 4)
  %lb2 = icmp slt i32 %lh2, 0
  br i1 %lb2, label %slow_fail, label %esc_sur_h3
esc_sur_h3:
  %lh3 = call i32 @up_json_hex_nibble(ptr %sp_nx0, i64 5)
  %lb3 = icmp slt i32 %lh3, 0
  br i1 %lb3, label %slow_fail, label %esc_sur_comb
esc_sur_comb:
  %l0s = shl i32 %lh0, 12
  %l1s = shl i32 %lh1, 8
  %l2s = shl i32 %lh2, 4
  %lc0 = or i32 %l0s, %l1s
  %lc1 = or i32 %l2s, %lh3
  %lcp = or i32 %lc0, %lc1
  %l_ge = icmp uge i32 %lcp, 56320
  %l_le = icmp ule i32 %lcp, 57343
  %l_ok = and i1 %l_ge, %l_le
  br i1 %l_ok, label %u_b4, label %slow_fail
u_b4:
  %hi_off = sub i32 %ucp_raw, 55296
  %lo_off = sub i32 %lcp, 56320
  %hi_sh = shl i32 %hi_off, 10
  %sp_off = or i32 %hi_sh, %lo_off
  %cp4 = add i32 %sp_off, 65536
  %u4a = lshr i32 %cp4, 18
  %u4a2 = or i32 %u4a, 240
  %u4b0 = trunc i32 %u4a2 to i8
  %u4b = lshr i32 %cp4, 12
  %u4b_m = and i32 %u4b, 63
  %u4b_o = or i32 %u4b_m, 128
  %u4b1 = trunc i32 %u4b_o to i8
  %u4c = lshr i32 %cp4, 6
  %u4c_m = and i32 %u4c, 63
  %u4c_o = or i32 %u4c_m, 128
  %u4b2 = trunc i32 %u4c_o to i8
  %u4d_m = and i32 %cp4, 63
  %u4d_o = or i32 %u4d_m, 128
  %u4b3 = trunc i32 %u4d_o to i8
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u4b0)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u4b1)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u4b2)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u4b3)
  %sp_p12 = getelementptr i8, ptr %sp, i64 12
  br label %slatch
esc_bmp:
  %ucp = add i32 %ucp_raw, 0
  %u_ascii = icmp ult i32 %ucp, 128
  br i1 %u_ascii, label %u_b1, label %u_chk2
u_b1:
  %ub1v = trunc i32 %ucp to i8
  call void @up_rawbuf_append_byte(ptr %buf, i8 %ub1v)
  br label %esc_u_done
u_chk2:
  %u_2b = icmp ult i32 %ucp, 2048
  br i1 %u_2b, label %u_b2, label %u_b3
u_b2:
  %u2hi = lshr i32 %ucp, 6
  %u2hi2 = or i32 %u2hi, 192
  %u2b0 = trunc i32 %u2hi2 to i8
  %u2lo = and i32 %ucp, 63
  %u2lo2 = or i32 %u2lo, 128
  %u2b1 = trunc i32 %u2lo2 to i8
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u2b0)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u2b1)
  br label %esc_u_done
u_b3:
  %u3a = lshr i32 %ucp, 12
  %u3a2 = or i32 %u3a, 224
  %u3b0 = trunc i32 %u3a2 to i8
  %u3m = lshr i32 %ucp, 6
  %u3m2 = and i32 %u3m, 63
  %u3m3 = or i32 %u3m2, 128
  %u3b1 = trunc i32 %u3m3 to i8
  %u3l = and i32 %ucp, 63
  %u3l2 = or i32 %u3l, 128
  %u3b2 = trunc i32 %u3l2 to i8
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u3b0)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u3b1)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %u3b2)
  br label %esc_u_done
esc_u_done:
  %sp_p6 = getelementptr i8, ptr %sp, i64 6
  br label %slatch
esc_sw:
  %e_n = icmp eq i8 %ec, 110
  %e_r = icmp eq i8 %ec, 114
  %e_t = icmp eq i8 %ec, 116
  %e_b = icmp eq i8 %ec, 98
  %e_f = icmp eq i8 %ec, 102
  %e_q = icmp eq i8 %ec, 34
  %e_bs = icmp eq i8 %ec, 92
  %e_sl = icmp eq i8 %ec, 47
  %ok0 = or i1 %e_n, %e_r
  %ok1 = or i1 %e_t, %e_b
  %ok2 = or i1 %e_f, %e_q
  %ok3 = or i1 %e_bs, %e_sl
  %ok01 = or i1 %ok0, %ok1
  %ok23 = or i1 %ok2, %ok3
  %e_valid = or i1 %ok01, %ok23
  br i1 %e_valid, label %esc_emit, label %slow_fail
esc_emit:
  %v0 = select i1 %e_n, i8 10, i8 %ec
  %v1 = select i1 %e_r, i8 13, i8 %v0
  %v2 = select i1 %e_t, i8 9, i8 %v1
  %v3 = select i1 %e_b, i8 8, i8 %v2
  %v4 = select i1 %e_f, i8 12, i8 %v3
  call void @up_rawbuf_append_byte(ptr %buf, i8 %v4)
  %sp_p2 = getelementptr i8, ptr %sp, i64 2
  br label %slatch
slatch:
  %sp_n = phi ptr [ %sp_p1, %plain_ch ], [ %sp_p2, %esc_emit ], [ %sp_p6, %esc_u_done ], [ %sp_p12, %u_b4 ]
  br label %sloop
slow_ok:
  %after_s = getelementptr i8, ptr %sp, i64 1
  store ptr %after_s, ptr %cur_p
  %d = load ptr, ptr %bp0
  %has_d = icmp ne ptr %d, null
  br i1 %has_d, label %ret_d, label %ret_empty_d
ret_d:
  ret ptr %d
ret_empty_d:
  %emp = call ptr @up_str_dup_c(ptr @.rt_str_empty, i64 0)
  ret ptr %emp
slow_fail:
  %df = load ptr, ptr %bp0
  call void @free(ptr %df)
  br label %fail
fail:
  ret ptr null
}

define internal ptr @up_json_parse_num(ptr %cur_p) {
entry:
  %start = load ptr, ptr %cur_p
  %c0 = load i8, ptr %start
  %is_neg = icmp eq i8 %c0, 45
  %p1 = getelementptr i8, ptr %start, i64 1
  %p_digits = select i1 %is_neg, ptr %p1, ptr %start
  br label %int_loop
int_loop:
  %p = phi ptr [ %p_digits, %entry ], [ %pn, %int_step ]
  %acc = phi i64 [ 0, %entry ], [ %acc_n, %int_step ]
  %dcnt = phi i64 [ 0, %entry ], [ %dcnt_n, %int_step ]
  %ovf = phi i1 [ false, %entry ], [ %ovf_n, %int_step ]
  %c = load i8, ptr %p
  %ge0 = icmp uge i8 %c, 48
  %le9 = icmp ule i8 %c, 57
  %dig = and i1 %ge0, %le9
  br i1 %dig, label %int_step, label %after_int
int_step:
  %d8 = sub i8 %c, 48
  %d64 = zext i8 %d8 to i64
  %ov_m = icmp ugt i64 %acc, 922337203685477580
  %t10 = mul i64 %acc, 10
  %lim = select i1 %is_neg, i64 9223372036854775808, i64 9223372036854775807
  %rem = sub i64 %lim, %t10
  %ov_a = icmp ugt i64 %d64, %rem
  %step_ov = or i1 %ov_m, %ov_a
  %ovf_n = or i1 %ovf, %step_ov
  %acc_n = add i64 %t10, %d64
  %dcnt_n = add i64 %dcnt, 1
  %pn = getelementptr i8, ptr %p, i64 1
  br label %int_loop
after_int:
  %no_dig = icmp eq i64 %dcnt, 0
  br i1 %no_dig, label %fail, label %chk_float
chk_float:
  %is_dot = icmp eq i8 %c, 46
  br i1 %is_dot, label %chk_frac_dig, label %chk_exp_or_ovf
chk_frac_dig:
  %p_frac = getelementptr i8, ptr %p, i64 1
  %cf = load i8, ptr %p_frac
  %fge0 = icmp uge i8 %cf, 48
  %fle9 = icmp ule i8 %cf, 57
  %fdig = and i1 %fge0, %fle9
  br i1 %fdig, label %parse_flt, label %fail
chk_exp_or_ovf:
  %is_e = icmp eq i8 %c, 101
  %is_E = icmp eq i8 %c, 69
  %e_any = or i1 %is_e, %is_E
  %is_flt = or i1 %e_any, %ovf
  br i1 %is_flt, label %parse_flt, label %make_int
parse_flt:
  %endp = alloca ptr, align 8
  %fv = call double @strtod(ptr %start, ptr %endp)
  %ep = load ptr, ptr %endp
  store ptr %ep, ptr %cur_p
  %fn = call ptr @up_json_alloc_node(i8 4)
  %fvp = getelementptr %UpJsonNode, ptr %fn, i32 0, i32 3
  store double %fv, ptr %fvp
  ret ptr %fn
make_int:
  store ptr %p, ptr %cur_p
  %neg_acc = sub i64 0, %acc
  %final_i = select i1 %is_neg, i64 %neg_acc, i64 %acc
  %in = call ptr @up_json_alloc_node(i8 3)
  %ivp = getelementptr %UpJsonNode, ptr %in, i32 0, i32 2
  store i64 %final_i, ptr %ivp
  ret ptr %in
fail:
  ret ptr null
}

define internal i1 @up_json_match_lit(ptr %p, ptr %lit, i64 %n) alwaysinline nounwind {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %in, %next ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ok, label %cmp
cmp:
  %pp = getelementptr i8, ptr %p, i64 %i
  %lp = getelementptr i8, ptr %lit, i64 %i
  %pc = load i8, ptr %pp
  %lc = load i8, ptr %lp
  %eq = icmp eq i8 %pc, %lc
  br i1 %eq, label %next, label %no
next:
  %in = add i64 %i, 1
  br label %loop
ok:
  ret i1 true
no:
  ret i1 false
}

define internal ptr @up_json_parse_value(ptr %cur_p, i32 %depth) {
entry:
  %too_deep = icmp sgt i32 %depth, 512
  br i1 %too_deep, label %fail, label %go
go:
  call void @up_json_skip_ws(ptr %cur_p)
  %p = load ptr, ptr %cur_p
  %c = load i8, ptr %p
  switch i8 %c, label %chk_num [
    i8 123, label %parse_obj
    i8 91,  label %parse_arr
    i8 34,  label %parse_str
    i8 116, label %parse_true
    i8 102, label %parse_false
    i8 110, label %parse_null
  ]

parse_str:
  %sv = call ptr @up_json_parse_str_raw(ptr %cur_p)
  %s_ok = icmp ne ptr %sv, null
  br i1 %s_ok, label %s_node, label %fail
s_node:
  %sn = call ptr @up_json_alloc_node(i8 5)
  %sp = getelementptr %UpJsonNode, ptr %sn, i32 0, i32 4
  store ptr %sv, ptr %sp
  ret ptr %sn

parse_true:
  %tok = call i1 @up_json_match_lit(ptr %p, ptr @.std_j_true, i64 4)
  br i1 %tok, label %t_node, label %fail
t_node:
  %tp4 = getelementptr i8, ptr %p, i64 4
  store ptr %tp4, ptr %cur_p
  %tn = call ptr @up_json_alloc_node(i8 2)
  %tbp = getelementptr %UpJsonNode, ptr %tn, i32 0, i32 1
  store i8 1, ptr %tbp
  ret ptr %tn

parse_false:
  %fok = call i1 @up_json_match_lit(ptr %p, ptr @.std_j_false, i64 5)
  br i1 %fok, label %f_node, label %fail
f_node:
  %fp5 = getelementptr i8, ptr %p, i64 5
  store ptr %fp5, ptr %cur_p
  %fn = call ptr @up_json_alloc_node(i8 2)
  %fbp = getelementptr %UpJsonNode, ptr %fn, i32 0, i32 1
  store i8 0, ptr %fbp
  ret ptr %fn

parse_null:
  %nok = call i1 @up_json_match_lit(ptr %p, ptr @.std_jk_null, i64 4)
  br i1 %nok, label %n_node, label %fail
n_node:
  %np4 = getelementptr i8, ptr %p, i64 4
  store ptr %np4, ptr %cur_p
  %nn = call ptr @up_json_alloc_node(i8 1)
  ret ptr %nn

parse_arr:
  %ap1 = getelementptr i8, ptr %p, i64 1
  store ptr %ap1, ptr %cur_p
  %arr = call ptr @up_json_alloc_node(i8 6)
  call void @up_json_skip_ws(ptr %cur_p)
  %ap_chk = load ptr, ptr %cur_p
  %ac0 = load i8, ptr %ap_chk
  %a_empty = icmp eq i8 %ac0, 93
  br i1 %a_empty, label %arr_close, label %arr_loop
arr_loop:
  %ad1 = add i32 %depth, 1
  %elem = call ptr @up_json_parse_value(ptr %cur_p, i32 %ad1)
  %e_ok = icmp ne ptr %elem, null
  br i1 %e_ok, label %arr_push, label %arr_fail
arr_push:
  call void @up_json_arr_append(ptr %arr, ptr %elem)
  call void @up_json_skip_ws(ptr %cur_p)
  %ap_sep = load ptr, ptr %cur_p
  %asep = load i8, ptr %ap_sep
  %is_comma = icmp eq i8 %asep, 44
  br i1 %is_comma, label %arr_next, label %arr_end_chk
arr_next:
  %ap_n = getelementptr i8, ptr %ap_sep, i64 1
  store ptr %ap_n, ptr %cur_p
  br label %arr_loop
arr_end_chk:
  %is_rbr = icmp eq i8 %asep, 93
  br i1 %is_rbr, label %arr_close, label %arr_fail
arr_close:
  %ap_cl = load ptr, ptr %cur_p
  %ap_after = getelementptr i8, ptr %ap_cl, i64 1
  store ptr %ap_after, ptr %cur_p
  ret ptr %arr
arr_fail:
  call void @up_json_free_node(ptr %arr)
  ret ptr null

parse_obj:
  %op1 = getelementptr i8, ptr %p, i64 1
  store ptr %op1, ptr %cur_p
  %obj = call ptr @up_json_alloc_node(i8 7)
  call void @up_json_skip_ws(ptr %cur_p)
  %op_chk = load ptr, ptr %cur_p
  %oc0 = load i8, ptr %op_chk
  %o_empty = icmp eq i8 %oc0, 125
  br i1 %o_empty, label %obj_close, label %obj_loop
obj_loop:
  call void @up_json_skip_ws(ptr %cur_p)
  %kstr = call ptr @up_json_parse_str_raw(ptr %cur_p)
  %k_ok = icmp ne ptr %kstr, null
  br i1 %k_ok, label %obj_colon, label %obj_fail
obj_colon:
  call void @up_json_skip_ws(ptr %cur_p)
  %op_c = load ptr, ptr %cur_p
  %oc_c = load i8, ptr %op_c
  %is_col = icmp eq i8 %oc_c, 58
  br i1 %is_col, label %obj_val, label %obj_fail_k
obj_val:
  %op_v = getelementptr i8, ptr %op_c, i64 1
  store ptr %op_v, ptr %cur_p
  %od1 = add i32 %depth, 1
  %val = call ptr @up_json_parse_value(ptr %cur_p, i32 %od1)
  %v_ok = icmp ne ptr %val, null
  br i1 %v_ok, label %obj_put, label %obj_fail_k
obj_put:
  call void @up_json_obj_put_owned(ptr %obj, ptr %kstr, ptr %val)
  call void @up_json_skip_ws(ptr %cur_p)
  %op_sep = load ptr, ptr %cur_p
  %osep = load i8, ptr %op_sep
  %o_comma = icmp eq i8 %osep, 44
  br i1 %o_comma, label %obj_next, label %obj_end_chk
obj_next:
  %op_n = getelementptr i8, ptr %op_sep, i64 1
  store ptr %op_n, ptr %cur_p
  br label %obj_loop
obj_end_chk:
  %is_rbrc = icmp eq i8 %osep, 125
  br i1 %is_rbrc, label %obj_close, label %obj_fail
obj_close:
  %op_cl = load ptr, ptr %cur_p
  %op_after = getelementptr i8, ptr %op_cl, i64 1
  store ptr %op_after, ptr %cur_p
  ret ptr %obj
obj_fail_k:
  call void @free(ptr %kstr)
  br label %obj_fail
obj_fail:
  call void @up_json_free_node(ptr %obj)
  ret ptr null

chk_num:
  %is_m = icmp eq i8 %c, 45
  %ge0 = icmp uge i8 %c, 48
  %le9 = icmp ule i8 %c, 57
  %dig = and i1 %ge0, %le9
  %num_ok = or i1 %is_m, %dig
  br i1 %num_ok, label %do_num, label %fail
do_num:
  %num = call ptr @up_json_parse_num(ptr %cur_p)
  ret ptr %num
fail:
  ret ptr null
}

define internal i64 @up_json_parse(ptr %text) {
entry:
  %is_null = icmp eq ptr %text, null
  br i1 %is_null, label %wrap_inv, label %go
go:
  %cur = alloca ptr, align 8
  store ptr %text, ptr %cur
  %node = call ptr @up_json_parse_value(ptr %cur, i32 0)
  %ok = icmp ne ptr %node, null
  br i1 %ok, label %chk_trail, label %wrap_inv
chk_trail:
  call void @up_json_skip_ws(ptr %cur)
  %endp = load ptr, ptr %cur
  %endc = load i8, ptr %endp
  %at_end = icmp eq i8 %endc, 0
  br i1 %at_end, label %wrap_ok, label %trail_fail
trail_fail:
  call void @up_json_free_node(ptr %node)
  br label %wrap_inv
wrap_ok:
  %h = call i64 @up_json_wrap(ptr %node, i8 1)
  ret i64 %h
wrap_inv:
  %hi = call i64 @up_json_wrap(ptr null, i8 0)
  ret i64 %hi
}

define internal i64 @up_json_object() {
entry:
  %n = call ptr @up_json_alloc_node(i8 7)
  %h = call i64 @up_json_wrap(ptr %n, i8 1)
  ret i64 %h
}

define internal i64 @up_json_array() {
entry:
  %n = call ptr @up_json_alloc_node(i8 6)
  %h = call i64 @up_json_wrap(ptr %n, i8 1)
  ret i64 %h
}

define internal ptr @up_json_node_of(i64 %h) inlinehint {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483626, i32 0, i32 0)
  %np = getelementptr %UpJsonHandle, ptr %box, i32 0, i32 0
  %n = load ptr, ptr %np
  ret ptr %n
}

define internal i1 @up_json_is_valid(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %ok = icmp ne ptr %n, null
  ret i1 %ok
}

define internal i8 @up_json_kind_id(i64 %h) inlinehint {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret0, label %ok
ok:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  ret i8 %k
ret0:
  ret i8 0
}

define internal ptr @up_json_kind(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret_inv, label %sw
sw:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  switch i8 %k, label %ret_inv [
    i8 1, label %k_null
    i8 2, label %k_bool
    i8 3, label %k_int
    i8 4, label %k_float
    i8 5, label %k_str
    i8 6, label %k_arr
    i8 7, label %k_obj
  ]
k_null:
  ret ptr @.std_jk_null
k_bool:
  ret ptr @.std_jk_bool
k_int:
  ret ptr @.std_jk_int
k_float:
  ret ptr @.std_jk_float
k_str:
  ret ptr @.std_jk_string
k_arr:
  ret ptr @.std_jk_array
k_obj:
  ret ptr @.std_jk_object
ret_inv:
  ret ptr @.std_jk_invalid
}

define internal ptr @up_json_obj_find(ptr %n, ptr %key) {
entry:
  %null = icmp eq ptr %n, null
  br i1 %null, label %miss, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_obj = icmp eq i8 %k, 7
  br i1 %is_obj, label %scan, label %miss
scan:
  %lp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %len = load i64, ptr %lp
  %ksp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 5
  %vsp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %keys = load ptr, ptr %ksp
  %vals = load ptr, ptr %vsp
  %k0 = load i8, ptr %key
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %next ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %miss, label %body
body:
  %kip = getelementptr ptr, ptr %keys, i64 %i
  %ki = load ptr, ptr %kip
  %c0 = load i8, ptr %ki
  %b_eq = icmp eq i8 %c0, %k0
  br i1 %b_eq, label %cmp_full, label %next
cmp_full:
  %c = call i32 @strcmp(ptr %ki, ptr %key)
  %eq = icmp eq i32 %c, 0
  br i1 %eq, label %hit, label %next
next:
  %i_n = add i64 %i, 1
  br label %loop
hit:
  %vip = getelementptr ptr, ptr %vals, i64 %i
  %vi = load ptr, ptr %vip
  ret ptr %vi
miss:
  ret ptr null
}

define internal i64 @up_json_get(i64 %h, ptr %key) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %child = call ptr @up_json_obj_find(ptr %n, ptr %key)
  %res = call i64 @up_json_wrap(ptr %child, i8 0)
  ret i64 %res
}

define internal i1 @up_json_has(i64 %h, ptr %key) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %child = call ptr @up_json_obj_find(ptr %n, ptr %key)
  %ok = icmp ne ptr %child, null
  ret i1 %ok
}

define internal i64 @up_json_at(i64 %h, i64 %idx) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %miss, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_arr = icmp eq i8 %k, 6
  br i1 %is_arr, label %bounds, label %miss
bounds:
  %lp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %len = load i64, ptr %lp
  %ok = icmp ult i64 %idx, %len
  br i1 %ok, label %hit, label %miss
hit:
  %vsp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %vals = load ptr, ptr %vsp
  %vp = getelementptr ptr, ptr %vals, i64 %idx
  %child = load ptr, ptr %vp
  %r = call i64 @up_json_wrap(ptr %child, i8 0)
  ret i64 %r
miss:
  %ri = call i64 @up_json_wrap(ptr null, i8 0)
  ret i64 %ri
}

define internal i64 @up_json_len(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret0, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_arr = icmp eq i8 %k, 6
  %is_obj = icmp eq i8 %k, 7
  %is_c = or i1 %is_arr, %is_obj
  br i1 %is_c, label %ret_len, label %chk_str
chk_str:
  %is_s = icmp eq i8 %k, 5
  br i1 %is_s, label %ret_slen, label %ret0
ret_slen:
  %sp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 4
  %s = load ptr, ptr %sp
  %sl = call i64 @strlen(ptr %s)
  ret i64 %sl
ret_len:
  %lp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %len = load i64, ptr %lp
  ret i64 %len
ret0:
  ret i64 0
}

define internal ptr @up_json_as_str(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %empty, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_s = icmp eq i8 %k, 5
  br i1 %is_s, label %copy, label %empty
copy:
  %sp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 4
  %s = load ptr, ptr %sp
  %sl = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %sl)
  ret ptr %out
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
}

define internal i64 @up_json_as_int(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret0, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_i = icmp eq i8 %k, 3
  br i1 %is_i, label %gi, label %chk_f
gi:
  %ip = getelementptr %UpJsonNode, ptr %n, i32 0, i32 2
  %iv = load i64, ptr %ip
  ret i64 %iv
chk_f:
  %is_f = icmp eq i8 %k, 4
  br i1 %is_f, label %gf, label %ret0
gf:
  %fp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 3
  %fv = load double, ptr %fp
  %is_nan = fcmp uno double %fv, %fv
  br i1 %is_nan, label %ret0, label %gf_hi
gf_hi:
  %too_hi = fcmp oge double %fv, 9.223372036854775808e+18
  br i1 %too_hi, label %ret_max, label %gf_lo
ret_max:
  %is_inf_hi = fcmp oeq double %fv, 0x7FF0000000000000
  %hi_val = select i1 %is_inf_hi, i64 0, i64 9223372036854775807
  ret i64 %hi_val
gf_lo:
  %too_lo = fcmp ole double %fv, -9.223372036854775808e+18
  br i1 %too_lo, label %ret_min, label %gf_ok
ret_min:
  %is_inf_lo = fcmp oeq double %fv, 0xFFF0000000000000
  %lo_val = select i1 %is_inf_lo, i64 0, i64 -9223372036854775808
  ret i64 %lo_val
gf_ok:
  %fi = fptosi double %fv to i64
  ret i64 %fi
ret0:
  ret i64 0
}

define internal double @up_json_as_float(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret0, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_f = icmp eq i8 %k, 4
  br i1 %is_f, label %gf, label %chk_i
gf:
  %fp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 3
  %fv = load double, ptr %fp
  ret double %fv
chk_i:
  %is_i = icmp eq i8 %k, 3
  br i1 %is_i, label %gi, label %ret0
gi:
  %ip = getelementptr %UpJsonNode, ptr %n, i32 0, i32 2
  %iv = load i64, ptr %ip
  %ifv = sitofp i64 %iv to double
  ret double %ifv
ret0:
  ret double 0.0
}

define internal i1 @up_json_as_bool(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret0, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_b = icmp eq i8 %k, 2
  br i1 %is_b, label %gb, label %ret0
gb:
  %bp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 1
  %bv = load i8, ptr %bp
  %r = icmp ne i8 %bv, 0
  ret i1 %r
ret0:
  ret i1 false
}

define internal i1 @up_json_is_null(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 1
  ret i1 %r
}

define internal i1 @up_json_is_bool(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 2
  ret i1 %r
}

define internal i1 @up_json_is_int(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 3
  ret i1 %r
}

define internal i1 @up_json_is_float(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 4
  ret i1 %r
}

define internal i1 @up_json_is_str(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 5
  ret i1 %r
}

define internal i1 @up_json_is_array(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 6
  ret i1 %r
}

define internal i1 @up_json_is_object(i64 %h) {
entry:
  %k = call i8 @up_json_kind_id(i64 %h)
  %r = icmp eq i8 %k, 7
  ret i1 %r
}

define internal ptr @up_json_get_str(i64 %h, ptr %key) {
entry:
  %c = call i64 @up_json_get(i64 %h, ptr %key)
  %r = call ptr @up_json_as_str(i64 %c)
  ret ptr %r
}

define internal i64 @up_json_get_int(i64 %h, ptr %key) {
entry:
  %c = call i64 @up_json_get(i64 %h, ptr %key)
  %r = call i64 @up_json_as_int(i64 %c)
  ret i64 %r
}

define internal double @up_json_get_float(i64 %h, ptr %key) {
entry:
  %c = call i64 @up_json_get(i64 %h, ptr %key)
  %r = call double @up_json_as_float(i64 %c)
  ret double %r
}

define internal i1 @up_json_get_bool(i64 %h, ptr %key) {
entry:
  %c = call i64 @up_json_get(i64 %h, ptr %key)
  %r = call i1 @up_json_as_bool(i64 %c)
  ret i1 %r
}

define internal i1 @up_json_contains_node(ptr %root, ptr %target, i32 %depth) {
entry:
  %n0 = icmp eq ptr %root, null
  %n1 = icmp eq ptr %target, null
  %b0 = or i1 %n0, %n1
  br i1 %b0, label %ret_f, label %chk_d
chk_d:
  %over = icmp sge i32 %depth, 512
  br i1 %over, label %ret_t, label %chk_eq
chk_eq:
  %same = icmp eq ptr %root, %target
  br i1 %same, label %ret_t, label %chk_k
chk_k:
  %kp = getelementptr %UpJsonNode, ptr %root, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_arr = icmp eq i8 %k, 6
  %is_obj = icmp eq i8 %k, 7
  %is_cont = or i1 %is_arr, %is_obj
  br i1 %is_cont, label %scan, label %ret_f
scan:
  %lp = getelementptr %UpJsonNode, ptr %root, i32 0, i32 7
  %len = load i64, ptr %lp
  %vp = getelementptr %UpJsonNode, ptr %root, i32 0, i32 6
  %vals = load ptr, ptr %vp
  %d1 = add i32 %depth, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %ni, %next ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %ret_f, label %body
body:
  %ep = getelementptr ptr, ptr %vals, i64 %i
  %ch = load ptr, ptr %ep
  %found = call i1 @up_json_contains_node(ptr %ch, ptr %target, i32 %d1)
  br i1 %found, label %ret_t, label %next
next:
  %ni = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

@up_g_json_clone_rem = internal thread_local global i64 65536, align 8

define internal ptr @up_json_clone_node(ptr %n) {
entry:
  store i64 65536, ptr @up_g_json_clone_rem
  %r = call ptr @up_json_clone_node_d(ptr %n, i32 0)
  ret ptr %r
}

define internal ptr @up_json_clone_node_d(ptr %n, i32 %depth) {
entry:
  %null = icmp eq ptr %n, null
  br i1 %null, label %ret_null, label %chk_d
chk_d:
  %over = icmp sge i32 %depth, 512
  %rem0 = load i64, ptr @up_g_json_clone_rem
  %no_rem = icmp sle i64 %rem0, 0
  %stop = or i1 %over, %no_rem
  br i1 %stop, label %ret_null_node, label %dec_rem
dec_rem:
  %rem1 = sub i64 %rem0, 1
  store i64 %rem1, ptr @up_g_json_clone_rem
  br label %chk
ret_null:
  ret ptr null
ret_null_node:
  %nn = call ptr @up_json_alloc_node(i8 1)
  ret ptr %nn
chk:
  %d1 = add i32 %depth, 1
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %c = call ptr @up_json_alloc_node(i8 %k)
  %bp0 = getelementptr %UpJsonNode, ptr %n, i32 0, i32 1
  %bv = load i8, ptr %bp0
  %bp1 = getelementptr %UpJsonNode, ptr %c, i32 0, i32 1
  store i8 %bv, ptr %bp1
  %ip0 = getelementptr %UpJsonNode, ptr %n, i32 0, i32 2
  %iv = load i64, ptr %ip0
  %ip1 = getelementptr %UpJsonNode, ptr %c, i32 0, i32 2
  store i64 %iv, ptr %ip1
  %fp0 = getelementptr %UpJsonNode, ptr %n, i32 0, i32 3
  %fv = load double, ptr %fp0
  %fp1 = getelementptr %UpJsonNode, ptr %c, i32 0, i32 3
  store double %fv, ptr %fp1
  %is_str = icmp eq i8 %k, 5
  br i1 %is_str, label %cl_str, label %chk_arr
cl_str:
  %sp0 = getelementptr %UpJsonNode, ptr %n, i32 0, i32 4
  %sv = load ptr, ptr %sp0
  %sn = icmp ne ptr %sv, null
  br i1 %sn, label %cl_str_do, label %ret_c
cl_str_do:
  %sl = call i64 @strlen(ptr %sv)
  %sd = call ptr @up_str_dup_c(ptr %sv, i64 %sl)
  %sp1 = getelementptr %UpJsonNode, ptr %c, i32 0, i32 4
  store ptr %sd, ptr %sp1
  ret ptr %c
chk_arr:
  %is_arr = icmp eq i8 %k, 6
  br i1 %is_arr, label %cl_arr, label %chk_obj
cl_arr:
  %alp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %alen = load i64, ptr %alp
  %avsp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %avals = load ptr, ptr %avsp
  br label %aloop
aloop:
  %ai = phi i64 [ 0, %cl_arr ], [ %ai_n, %abody ]
  %aend = icmp uge i64 %ai, %alen
  br i1 %aend, label %ret_c, label %abody
abody:
  %avp = getelementptr ptr, ptr %avals, i64 %ai
  %avi = load ptr, ptr %avp
  %ac = call ptr @up_json_clone_node_d(ptr %avi, i32 %d1)
  call void @up_json_arr_append(ptr %c, ptr %ac)
  %ai_n = add i64 %ai, 1
  br label %aloop
chk_obj:
  %is_obj = icmp eq i8 %k, 7
  br i1 %is_obj, label %cl_obj, label %ret_c
cl_obj:
  %olp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %olen = load i64, ptr %olp
  %oksp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 5
  %ovsp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %okeys = load ptr, ptr %oksp
  %ovals = load ptr, ptr %ovsp
  br label %oloop
oloop:
  %oi = phi i64 [ 0, %cl_obj ], [ %oi_n, %obody ]
  %oend = icmp uge i64 %oi, %olen
  br i1 %oend, label %ret_c, label %obody
obody:
  %okp = getelementptr ptr, ptr %okeys, i64 %oi
  %ovp = getelementptr ptr, ptr %ovals, i64 %oi
  %oki = load ptr, ptr %okp
  %ovi = load ptr, ptr %ovp
  %okl = call i64 @strlen(ptr %oki)
  %okd = call ptr @up_str_dup_c(ptr %oki, i64 %okl)
  %ovc = call ptr @up_json_clone_node_d(ptr %ovi, i32 %d1)
  call void @up_json_obj_put_owned(ptr %c, ptr %okd, ptr %ovc)
  %oi_n = add i64 %oi, 1
  br label %oloop
ret_c:
  ret ptr %c
}

define internal void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %val) {
entry:
  %null = icmp eq ptr %obj, null
  br i1 %null, label %drop, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_obj = icmp eq i8 %k, 7
  br i1 %is_obj, label %scan, label %drop
scan:
  %lp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 7
  %len = load i64, ptr %lp
  %ksp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 5
  %vsp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 6
  %keys = load ptr, ptr %ksp
  %vals = load ptr, ptr %vsp
  br label %sloop
sloop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %snext ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %put, label %sbody
sbody:
  %kip = getelementptr ptr, ptr %keys, i64 %i
  %ki = load ptr, ptr %kip
  %cmp = call i32 @strcmp(ptr %ki, ptr %key)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %replace, label %snext
snext:
  %i_n = add i64 %i, 1
  br label %sloop
replace:
  %vip = getelementptr ptr, ptr %vals, i64 %i
  %old = load ptr, ptr %vip
  %same = icmp eq ptr %old, %val
  br i1 %same, label %ret_done, label %do_rep
do_rep:
  call void @up_json_free_node(ptr %old)
  store ptr %val, ptr %vip
  ret void
ret_done:
  ret void
put:
  %kl = call i64 @strlen(ptr %key)
  %kd = call ptr @up_str_dup_c(ptr %key, i64 %kl)
  call void @up_json_obj_put_owned(ptr %obj, ptr %kd, ptr %val)
  ret void
drop:
  call void @up_json_free_node(ptr %val)
  ret void
}

define internal i64 @up_json_set_str(i64 %h, ptr %key, ptr %v) {
entry:
  %obj = call ptr @up_json_node_of(i64 %h)
  %sn = call ptr @up_json_alloc_node(i8 5)
  %vl = call i64 @strlen(ptr %v)
  %vd = call ptr @up_str_dup_c(ptr %v, i64 %vl)
  %sp = getelementptr %UpJsonNode, ptr %sn, i32 0, i32 4
  store ptr %vd, ptr %sp
  call void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %sn)
  ret i64 %h
}

define internal i64 @up_json_set_int(i64 %h, ptr %key, i64 %v) {
entry:
  %obj = call ptr @up_json_node_of(i64 %h)
  %in = call ptr @up_json_alloc_node(i8 3)
  %ip = getelementptr %UpJsonNode, ptr %in, i32 0, i32 2
  store i64 %v, ptr %ip
  call void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %in)
  ret i64 %h
}

define internal i64 @up_json_set_float(i64 %h, ptr %key, double %v) {
entry:
  %obj = call ptr @up_json_node_of(i64 %h)
  %fn = call ptr @up_json_alloc_node(i8 4)
  %fp = getelementptr %UpJsonNode, ptr %fn, i32 0, i32 3
  store double %v, ptr %fp
  call void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %fn)
  ret i64 %h
}

define internal i64 @up_json_set_bool(i64 %h, ptr %key, i1 %v) {
entry:
  %obj = call ptr @up_json_node_of(i64 %h)
  %bn = call ptr @up_json_alloc_node(i8 2)
  %b8 = zext i1 %v to i8
  %bp = getelementptr %UpJsonNode, ptr %bn, i32 0, i32 1
  store i8 %b8, ptr %bp
  call void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %bn)
  ret i64 %h
}

define internal i64 @up_json_set(i64 %h, ptr %key, i64 %child_h) {
entry:
  %obj = call ptr @up_json_node_of(i64 %h)
  %cbox = call ptr @up_deref(i64 %child_h, i32 2147483626, i32 0, i32 0)
  %cnp = getelementptr %UpJsonHandle, ptr %cbox, i32 0, i32 0
  %cop = getelementptr %UpJsonHandle, ptr %cbox, i32 0, i32 1
  %cnode = load ptr, ptr %cnp
  %ok1 = icmp ne ptr %obj, null
  %ok2 = icmp ne ptr %cnode, null
  %not_self = icmp ne ptr %obj, %cnode
  %ok0 = and i1 %ok1, %ok2
  %ok = and i1 %ok0, %not_self
  br i1 %ok, label %chk_cyc, label %ret
chk_cyc:
  %orcp = getelementptr %UpJsonNode, ptr %obj, i32 0, i32 9
  %orc = load i32, ptr %orcp
  %can_cyc = icmp sgt i32 %orc, 1
  br i1 %can_cyc, label %do_cyc, label %attach_safe
do_cyc:
  %has_cyc = call i1 @up_json_contains_node(ptr %cnode, ptr %obj, i32 0)
  br i1 %has_cyc, label %ret, label %attach_safe
attach_safe:
  %ex = call ptr @up_json_obj_find(ptr %obj, ptr %key)
  %same = icmp eq ptr %ex, %cnode
  br i1 %same, label %ret, label %attach_retain
attach_retain:
  call void @up_json_retain(ptr %cnode)
  call void @up_json_obj_set_node(ptr %obj, ptr %key, ptr %cnode)
  br label %ret
ret:
  ret i64 %h
}

define internal i64 @up_json_push_str(i64 %h, ptr %v) {
entry:
  %arr = call ptr @up_json_node_of(i64 %h)
  %ok = icmp ne ptr %arr, null
  br i1 %ok, label %chk_arr, label %ret
chk_arr:
  %akp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 0
  %ak = load i8, ptr %akp
  %is_arr = icmp eq i8 %ak, 6
  br i1 %is_arr, label %do_push, label %ret
do_push:
  %sn = call ptr @up_json_alloc_node(i8 5)
  %vl = call i64 @strlen(ptr %v)
  %vd = call ptr @up_str_dup_c(ptr %v, i64 %vl)
  %sp = getelementptr %UpJsonNode, ptr %sn, i32 0, i32 4
  store ptr %vd, ptr %sp
  call void @up_json_arr_append(ptr %arr, ptr %sn)
  br label %ret
ret:
  ret i64 %h
}

define internal i64 @up_json_push_int(i64 %h, i64 %v) {
entry:
  %arr = call ptr @up_json_node_of(i64 %h)
  %ok = icmp ne ptr %arr, null
  br i1 %ok, label %chk_arr, label %ret
chk_arr:
  %akp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 0
  %ak = load i8, ptr %akp
  %is_arr = icmp eq i8 %ak, 6
  br i1 %is_arr, label %do_push, label %ret
do_push:
  %in = call ptr @up_json_alloc_node(i8 3)
  %ip = getelementptr %UpJsonNode, ptr %in, i32 0, i32 2
  store i64 %v, ptr %ip
  call void @up_json_arr_append(ptr %arr, ptr %in)
  br label %ret
ret:
  ret i64 %h
}

define internal i64 @up_json_push_float(i64 %h, double %v) {
entry:
  %arr = call ptr @up_json_node_of(i64 %h)
  %ok = icmp ne ptr %arr, null
  br i1 %ok, label %chk_arr, label %ret
chk_arr:
  %akp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 0
  %ak = load i8, ptr %akp
  %is_arr = icmp eq i8 %ak, 6
  br i1 %is_arr, label %do_push, label %ret
do_push:
  %fn = call ptr @up_json_alloc_node(i8 4)
  %fp = getelementptr %UpJsonNode, ptr %fn, i32 0, i32 3
  store double %v, ptr %fp
  call void @up_json_arr_append(ptr %arr, ptr %fn)
  br label %ret
ret:
  ret i64 %h
}

define internal i64 @up_json_push_bool(i64 %h, i1 %v) {
entry:
  %arr = call ptr @up_json_node_of(i64 %h)
  %ok = icmp ne ptr %arr, null
  br i1 %ok, label %chk_arr, label %ret
chk_arr:
  %akp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 0
  %ak = load i8, ptr %akp
  %is_arr = icmp eq i8 %ak, 6
  br i1 %is_arr, label %do_push, label %ret
do_push:
  %bn = call ptr @up_json_alloc_node(i8 2)
  %bp = getelementptr %UpJsonNode, ptr %bn, i32 0, i32 1
  %b8 = zext i1 %v to i8
  store i8 %b8, ptr %bp
  call void @up_json_arr_append(ptr %arr, ptr %bn)
  br label %ret
ret:
  ret i64 %h
}

define internal i64 @up_json_push(i64 %h, i64 %child_h) {
entry:
  %arr = call ptr @up_json_node_of(i64 %h)
  %cbox = call ptr @up_deref(i64 %child_h, i32 2147483626, i32 0, i32 0)
  %cnp = getelementptr %UpJsonHandle, ptr %cbox, i32 0, i32 0
  %cop = getelementptr %UpJsonHandle, ptr %cbox, i32 0, i32 1
  %cnode = load ptr, ptr %cnp
  %ok1 = icmp ne ptr %arr, null
  %ok2 = icmp ne ptr %cnode, null
  %not_self = icmp ne ptr %arr, %cnode
  %ok0 = and i1 %ok1, %ok2
  %ok = and i1 %ok0, %not_self
  br i1 %ok, label %chk_arr, label %ret
chk_arr:
  %akp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 0
  %ak = load i8, ptr %akp
  %is_arr = icmp eq i8 %ak, 6
  br i1 %is_arr, label %chk_cyc, label %ret
chk_cyc:
  %arcp = getelementptr %UpJsonNode, ptr %arr, i32 0, i32 9
  %arc = load i32, ptr %arcp
  %can_cyc = icmp sgt i32 %arc, 1
  br i1 %can_cyc, label %do_cyc, label %attach_retain
do_cyc:
  %has_cyc = call i1 @up_json_contains_node(ptr %cnode, ptr %arr, i32 0)
  br i1 %has_cyc, label %ret, label %attach_retain
attach_retain:
  call void @up_json_retain(ptr %cnode)
  call void @up_json_arr_append(ptr %arr, ptr %cnode)
  br label %ret
ret:
  ret i64 %h
}

define internal void @up_json_write_escaped_str(ptr %buf, ptr %s) {
entry:
  call void @up_rawbuf_append_byte(ptr %buf, i8 34)
  %is_null = icmp eq ptr %s, null
  br i1 %is_null, label %finish, label %loop
loop:
  %p = phi ptr [ %s, %entry ], [ %pn, %latch ]
  %c = load i8, ptr %p
  %done = icmp eq i8 %c, 0
  br i1 %done, label %finish, label %sw
sw:
  switch i8 %c, label %chk_ctrl [
    i8 34, label %eq
    i8 92, label %ebs
    i8 10, label %en
    i8 13, label %er
    i8 9,  label %et
  ]
eq:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_esc_q, i64 2)
  br label %latch
ebs:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_esc_bs, i64 2)
  br label %latch
en:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_esc_n, i64 2)
  br label %latch
er:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_esc_r, i64 2)
  br label %latch
et:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_esc_t, i64 2)
  br label %latch
chk_ctrl:
  %is_ctrl = icmp ult i8 %c, 32
  br i1 %is_ctrl, label %ectrl, label %plain
ectrl:
  call void @up_rawbuf_append_byte(ptr %buf, i8 92)
  call void @up_rawbuf_append_byte(ptr %buf, i8 117)
  call void @up_rawbuf_append_byte(ptr %buf, i8 48)
  call void @up_rawbuf_append_byte(ptr %buf, i8 48)
  %hi = lshr i8 %c, 4
  %lo = and i8 %c, 15
  %hi_lt10 = icmp ult i8 %hi, 10
  %hi_d = add i8 %hi, 48
  %hi_a = add i8 %hi, 87
  %hi_ch = select i1 %hi_lt10, i8 %hi_d, i8 %hi_a
  %lo_lt10 = icmp ult i8 %lo, 10
  %lo_d = add i8 %lo, 48
  %lo_a = add i8 %lo, 87
  %lo_ch = select i1 %lo_lt10, i8 %lo_d, i8 %lo_a
  call void @up_rawbuf_append_byte(ptr %buf, i8 %hi_ch)
  call void @up_rawbuf_append_byte(ptr %buf, i8 %lo_ch)
  br label %latch
plain:
  call void @up_rawbuf_append_byte(ptr %buf, i8 %c)
  br label %latch
latch:
  %pn = getelementptr i8, ptr %p, i64 1
  br label %loop
finish:
  call void @up_rawbuf_append_byte(ptr %buf, i8 34)
  ret void
}

@up_g_json_str_depth = internal thread_local global i32 0, align 4

define internal void @up_json_stringify_node(ptr %buf, ptr %n) {
entry:
  %null = icmp eq ptr %n, null
  br i1 %null, label %w_null, label %chk_d
chk_d:
  %jd = load i32, ptr @up_g_json_str_depth, align 4
  %jover = icmp sge i32 %jd, 512
  br i1 %jover, label %w_null, label %enter_d
enter_d:
  %jd1 = add i32 %jd, 1
  store i32 %jd1, ptr @up_g_json_str_depth, align 4
  call void @up_json_stringify_node_inner(ptr %buf, ptr %n)
  store i32 %jd, ptr @up_g_json_str_depth, align 4
  ret void
w_null:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_jk_null, i64 4)
  ret void
}

define internal void @up_json_stringify_node_inner(ptr %buf, ptr %n) {
entry:
  %null = icmp eq ptr %n, null
  br i1 %null, label %w_null, label %sw
sw:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  switch i8 %k, label %w_null [
    i8 1, label %w_null
    i8 2, label %w_bool
    i8 3, label %w_int
    i8 4, label %w_flt
    i8 5, label %w_str
    i8 6, label %w_arr
    i8 7, label %w_obj
  ]
w_null:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_jk_null, i64 4)
  ret void
w_bool:
  %bp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 1
  %bv = load i8, ptr %bp
  %tr = icmp ne i8 %bv, 0
  br i1 %tr, label %wt, label %wf
wt:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_true, i64 4)
  ret void
wf:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr @.std_j_false, i64 5)
  ret void
w_int:
  %ip = getelementptr %UpJsonNode, ptr %n, i32 0, i32 2
  %iv = load i64, ptr %ip
  %ibuf = alloca [32 x i8], align 1
  %in32 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %ibuf, i64 32, ptr @.rt_fmt_i64, i64 %iv)
  %in64 = sext i32 %in32 to i64
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %ibuf, i64 %in64)
  ret void
w_flt:
  %fp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 3
  %fv = load double, ptr %fp
  %fdiff = fsub double %fv, %fv
  %isfin = fcmp oeq double %fdiff, 0.0
  br i1 %isfin, label %w_flt_ok, label %w_null
w_flt_ok:
  %fbuf = alloca [64 x i8], align 1
  %fn32 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %fbuf, i64 64, ptr @.rt_fmt_f64, double %fv)
  %fn_neg = icmp slt i32 %fn32, 0
  %fn_hi = icmp sgt i32 %fn32, 63
  %fn_c0 = select i1 %fn_neg, i32 0, i32 %fn32
  %fn_c1 = select i1 %fn_hi, i32 63, i32 %fn_c0
  %fn64 = sext i32 %fn_c1 to i64
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %fbuf, i64 %fn64)
  ret void
w_str:
  %sp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 4
  %s = load ptr, ptr %sp
  call void @up_json_write_escaped_str(ptr %buf, ptr %s)
  ret void
w_arr:
  call void @up_rawbuf_append_byte(ptr %buf, i8 91)
  %alp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %alen = load i64, ptr %alp
  %avp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %avals = load ptr, ptr %avp
  br label %aloop
aloop:
  %ai = phi i64 [ 0, %w_arr ], [ %ai_n, %alatch ]
  %aend = icmp uge i64 %ai, %alen
  br i1 %aend, label %adone, label %abody
abody:
  %ane = icmp ugt i64 %ai, 0
  br i1 %ane, label %acomma, label %aelem
acomma:
  call void @up_rawbuf_append_byte(ptr %buf, i8 44)
  br label %aelem
aelem:
  %aep = getelementptr ptr, ptr %avals, i64 %ai
  %ae = load ptr, ptr %aep
  call void @up_json_stringify_node(ptr %buf, ptr %ae)
  br label %alatch
alatch:
  %ai_n = add i64 %ai, 1
  br label %aloop
adone:
  call void @up_rawbuf_append_byte(ptr %buf, i8 93)
  ret void
w_obj:
  call void @up_rawbuf_append_byte(ptr %buf, i8 123)
  %olp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %olen = load i64, ptr %olp
  %okp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 5
  %ovp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 6
  %okeys = load ptr, ptr %okp
  %ovals = load ptr, ptr %ovp
  br label %oloop
oloop:
  %oi = phi i64 [ 0, %w_obj ], [ %oi_n, %olatch ]
  %oend = icmp uge i64 %oi, %olen
  br i1 %oend, label %odone, label %obody
obody:
  %one = icmp ugt i64 %oi, 0
  br i1 %one, label %ocomma, label %okv
ocomma:
  call void @up_rawbuf_append_byte(ptr %buf, i8 44)
  br label %okv
okv:
  %okip = getelementptr ptr, ptr %okeys, i64 %oi
  %oki = load ptr, ptr %okip
  call void @up_json_write_escaped_str(ptr %buf, ptr %oki)
  call void @up_rawbuf_append_byte(ptr %buf, i8 58)
  %ovip = getelementptr ptr, ptr %ovals, i64 %oi
  %ovi = load ptr, ptr %ovip
  call void @up_json_stringify_node(ptr %buf, ptr %ovi)
  br label %olatch
olatch:
  %oi_n = add i64 %oi, 1
  br label %oloop
odone:
  call void @up_rawbuf_append_byte(ptr %buf, i8 125)
  ret void
}

define internal i64 @up_json_keys(i64 %h) {
entry:
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %n = call ptr @up_json_node_of(i64 %h)
  %null = icmp eq ptr %n, null
  br i1 %null, label %done, label %chk
chk:
  %kp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 0
  %k = load i8, ptr %kp
  %is_obj = icmp eq i8 %k, 7
  br i1 %is_obj, label %scan, label %done
scan:
  %lp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 7
  %len = load i64, ptr %lp
  %ksp = getelementptr %UpJsonNode, ptr %n, i32 0, i32 5
  %keys = load ptr, ptr %ksp
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %body ]
  %end = icmp uge i64 %i, %len
  br i1 %end, label %done, label %body
body:
  %kip = getelementptr ptr, ptr %keys, i64 %i
  %ki = load ptr, ptr %kip
  %kl = call i64 @strlen(ptr %ki)
  %cp = call ptr @up_str_copy_scope(ptr %ki, i64 %kl)
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  store ptr %cp, ptr %slot
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %list
}

define internal ptr @up_json_stringify(i64 %h) {
entry:
  %n = call ptr @up_json_node_of(i64 %h)
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  store i32 0, ptr @up_g_json_str_depth, align 4
  %jb = call ptr @up_try_push()
  %sj = call i32 @_setjmp(ptr %jb) returns_twice
  %caught = icmp ne i32 %sj, 0
  br i1 %caught, label %on_exc, label %do_str
do_str:
  call void @up_json_stringify_node(ptr %buf, ptr %n)
  call void @up_try_pop()
  store i32 0, ptr @up_g_json_str_depth, align 4
  %d = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %len)
  call void @free(ptr %d)
  ret ptr %out
on_exc:
  store i32 0, ptr @up_g_json_str_depth, align 4
  %d_exc = load ptr, ptr %bp0
  call void @free(ptr %d_exc)
  call void @up_exc_rethrow(i32 0, i32 0)
  unreachable
}

define internal ptr @up_json_quote(ptr %s) {
entry:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  call void @up_json_write_escaped_str(ptr %buf, ptr %s)
  %d = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %len)
  call void @free(ptr %d)
  ret ptr %out
}

define internal ptr @up_json_escape(ptr %s) {
entry:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  call void @up_json_write_escaped_str(ptr %buf, ptr %s)
  %d = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %ge2 = icmp sge i64 %len, 2
  %ok = and i1 %has, %ge2
  br i1 %ok, label %inner, label %empty
inner:
  %p1 = getelementptr i8, ptr %d, i64 1
  %ilen = sub i64 %len, 2
  %out = call ptr @up_str_copy_scope(ptr %p1, i64 %ilen)
  call void @free(ptr %d)
  ret ptr %out
empty:
  call void @free(ptr %d)
  %eout = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %eout
}

; =====================================================================
; 8. Regex (C-speed compiled POSIX Extended Regular Expressions)
; =====================================================================
define internal void @up_regex_deinit(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok = icmp ne i8 %v, 0
  br i1 %ok, label %do_free, label %done
do_free:
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  call void @regfree(ptr %rp)
  store i8 0, ptr %vp
  br label %done
done:
  ret void
}

define internal i64 @up_regex_compile(ptr %pat) {
entry:
  %sc = call i32 @up_scope_current()
  %h = call i64 @up_alloc(i32 %sc, i32 2147483625, ptr @.std_type_regex, i64 72, ptr @up_regex_deinit, ptr null, i32 0, i32 0)
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %pat_null = icmp eq ptr %pat, null
  br i1 %pat_null, label %bad_pat, label %do_comp
bad_pat:
  store i8 0, ptr %vp
  ret i64 %h
do_comp:
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  %v8 = zext i1 %ok to i8
  store i8 %v8, ptr %vp
  ret i64 %h
}

define internal i1 @up_regex_is_valid(i64 %h) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok = icmp ne i8 %v, 0
  ret i1 %ok
}

define internal i1 @up_regex_is_match(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok0 = icmp ne i8 %v, 0
  %tnn = icmp ne ptr %text, null
  %ok = and i1 %ok0, %tnn
  br i1 %ok, label %run, label %ret_f
run:
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %text, i64 0, ptr null, i32 0)
  %m = icmp eq i32 %rc, 0
  ret i1 %m
ret_f:
  ret i1 false
}

define internal i64 @up_regmatch_so(ptr %pm) alwaysinline nounwind {
entry:
  %v32 = load i32, ptr %pm
  %v64 = sext i32 %v32 to i64
  ret i64 %v64
}

define internal i64 @up_regmatch_eo(ptr %pm) alwaysinline nounwind {
entry:
  %ep = getelementptr i8, ptr %pm, i64 4
  %v32 = load i32, ptr %ep
  %v64 = sext i32 %v32 to i64
  ret i64 %v64
}

define internal ptr @up_regex_find(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok0 = icmp ne i8 %v, 0
  %tnn = icmp ne ptr %text, null
  %ok = and i1 %ok0, %tnn
  br i1 %ok, label %run, label %empty
run:
  %pm = alloca %UpRegMatch, align 8
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %text, i64 1, ptr %pm, i32 0)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %slice, label %empty
slice:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_neg = icmp slt i64 %so, 0
  %eo_lt = icmp slt i64 %eo, %so
  %bad_rng = or i1 %so_neg, %eo_lt
  br i1 %bad_rng, label %empty, label %do_slice
do_slice:
  %n = sub i64 %eo, %so
  %src = getelementptr i8, ptr %text, i64 %so
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
}

define internal i64 @up_regex_find_index(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok0 = icmp ne i8 %v, 0
  %tnn = icmp ne ptr %text, null
  %ok = and i1 %ok0, %tnn
  br i1 %ok, label %run, label %miss
run:
  %pm = alloca %UpRegMatch, align 8
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %text, i64 1, ptr %pm, i32 0)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %found, label %miss
found:
  %so = call i64 @up_regmatch_so(ptr %pm)
  ret i64 %so
miss:
  ret i64 -1
}

define internal i64 @up_regex_count(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok0 = icmp ne i8 %v, 0
  %tnn = icmp ne ptr %text, null
  %ok = and i1 %ok0, %tnn
  br i1 %ok, label %init, label %ret0
init:
  %pm = alloca %UpRegMatch, align 8
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  br label %loop
loop:
  %cur = phi ptr [ %text, %init ], [ %next, %adv_nonempty ]
  %cnt = phi i64 [ 0, %init ], [ %cnt_n, %adv_nonempty ]
  %ch = load i8, ptr %cur
  %at_end = icmp eq i8 %ch, 0
  %not_start = icmp ne ptr %cur, %text
  %stop_end = and i1 %at_end, %not_start
  br i1 %stop_end, label %done, label %exec
exec:
  %eflags = select i1 %not_start, i32 1, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %cur, i64 1, ptr %pm, i32 %eflags)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %adv, label %done
adv:
  %cnt_n = add i64 %cnt, 1
  br i1 %at_end, label %done_hit, label %adv_nonempty
done_hit:
  ret i64 %cnt_n
adv_nonempty:
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %z = icmp sle i64 %eo, 0
  %step = select i1 %z, i64 1, i64 %eo
  %next = getelementptr i8, ptr %cur, i64 %step
  br label %loop
done:
  ret i64 %cnt
ret0:
  ret i64 0
}

define internal ptr @up_regex_replace_all(i64 %h, ptr %text, ptr %repl) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %r_null = icmp eq ptr %repl, null
  %r_safe = select i1 %r_null, ptr @.rt_str_empty, ptr %repl
  %ok = icmp ne i8 %v, 0
  br i1 %ok, label %init, label %copy_orig
copy_orig:
  %tl0 = call i64 @strlen(ptr %t_safe)
  %co = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl0)
  ret ptr %co
init:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %rl = call i64 @strlen(ptr %r_safe)
  %pm = alloca %UpRegMatch, align 8
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  br label %loop
loop:
  %cur = phi ptr [ %t_safe, %init ], [ %next, %adv_join ]
  %ch = load i8, ptr %cur
  %at_end = icmp eq i8 %ch, 0
  %not_start = icmp ne ptr %cur, %t_safe
  %stop_end = and i1 %at_end, %not_start
  br i1 %stop_end, label %finish, label %exec
exec:
  %eflags = select i1 %not_start, i32 1, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %cur, i64 1, ptr %pm, i32 %eflags)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %adv, label %tail
adv:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_ok = icmp sgt i64 %so, 0
  br i1 %so_ok, label %app_pre, label %app_repl
app_pre:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %cur, i64 %so)
  br label %app_repl
app_repl:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %r_safe, i64 %rl)
  br i1 %at_end, label %finish, label %chk_step
chk_step:
  %z = icmp sle i64 %eo, 0
  br i1 %z, label %zero_step, label %norm_step
zero_step:
  %zch = load i8, ptr %cur
  call void @up_rawbuf_append_byte(ptr %buf, i8 %zch)
  %next0 = getelementptr i8, ptr %cur, i64 1
  br label %adv_join
norm_step:
  %next1 = getelementptr i8, ptr %cur, i64 %eo
  br label %adv_join
adv_join:
  %next = phi ptr [ %next0, %zero_step ], [ %next1, %norm_step ]
  br label %loop
tail:
  %rem = call i64 @strlen(ptr %cur)
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %cur, i64 %rem)
  br label %finish
finish:
  %d = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %len)
  call void @free(ptr %d)
  ret ptr %out
}

define internal i64 @up_regex_find_all_ptr(ptr %rp, ptr %text) {
entry:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %tnn = icmp ne ptr %text, null
  br i1 %tnn, label %init, label %done
init:
  %pm = alloca %UpRegMatch, align 8
  br label %loop
loop:
  %cur = phi ptr [ %text, %init ], [ %next, %adv_nonempty ]
  %ch = load i8, ptr %cur
  %at_end = icmp eq i8 %ch, 0
  %not_start = icmp ne ptr %cur, %text
  %stop_end = and i1 %at_end, %not_start
  br i1 %stop_end, label %done, label %exec
exec:
  %eflags = select i1 %not_start, i32 1, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %cur, i64 1, ptr %pm, i32 %eflags)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %adv, label %done
adv:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_neg = icmp slt i64 %so, 0
  %eo_lt = icmp slt i64 %eo, %so
  %bad_rng = or i1 %so_neg, %eo_lt
  br i1 %bad_rng, label %done, label %push_m
push_m:
  %mlen = sub i64 %eo, %so
  %msrc = getelementptr i8, ptr %cur, i64 %so
  %mstr = call ptr @up_str_copy_scope(ptr %msrc, i64 %mlen)
  %mslot = call ptr @up_list_push_slot(i64 %lst, i32 0, i32 0)
  store ptr %mstr, ptr %mslot
  br i1 %at_end, label %done, label %adv_nonempty
adv_nonempty:
  %z = icmp sle i64 %eo, 0
  %step = select i1 %z, i64 1, i64 %eo
  %next = getelementptr i8, ptr %cur, i64 %step
  br label %loop
done:
  ret i64 %lst
}

define internal i64 @up_regex_find_all(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok = icmp ne i8 %v, 0
  br i1 %ok, label %run, label %empty
run:
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %res = call i64 @up_regex_find_all_ptr(ptr %rp, ptr %text)
  ret i64 %res
empty:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  ret i64 %lst
}

define internal i64 @up_regex_split_ptr(ptr %rp, ptr %text) {
entry:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %pm = alloca %UpRegMatch, align 8
  br label %loop
loop:
  %cur = phi ptr [ %t_safe, %entry ], [ %next, %adv_join ]
  %ch = load i8, ptr %cur
  %at_end = icmp eq i8 %ch, 0
  %not_start = icmp ne ptr %cur, %t_safe
  %stop_end = and i1 %at_end, %not_start
  br i1 %stop_end, label %push_tail, label %exec
exec:
  %eflags = select i1 %not_start, i32 1, i32 0
  %rc = call i32 @regexec(ptr %rp, ptr %cur, i64 1, ptr %pm, i32 %eflags)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %adv, label %push_tail
adv:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_neg = icmp slt i64 %so, 0
  %eo_lt = icmp slt i64 %eo, %so
  %bad_rng = or i1 %so_neg, %eo_lt
  br i1 %bad_rng, label %push_tail, label %push_pre
push_pre:
  %pstr = call ptr @up_str_copy_scope(ptr %cur, i64 %so)
  %pslot = call ptr @up_list_push_slot(i64 %lst, i32 0, i32 0)
  store ptr %pstr, ptr %pslot
  br i1 %at_end, label %done, label %chk_step
chk_step:
  %z = icmp sle i64 %eo, 0
  %step = select i1 %z, i64 1, i64 %eo
  %next = getelementptr i8, ptr %cur, i64 %step
  br label %adv_join
adv_join:
  br label %loop
push_tail:
  %tlen = call i64 @strlen(ptr %cur)
  %tstr = call ptr @up_str_copy_scope(ptr %cur, i64 %tlen)
  %tslot = call ptr @up_list_push_slot(i64 %lst, i32 0, i32 0)
  store ptr %tstr, ptr %tslot
  br label %done
done:
  ret i64 %lst
}

define internal i64 @up_regex_split(i64 %h, ptr %text) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok = icmp ne i8 %v, 0
  br i1 %ok, label %run, label %orig
run:
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %res = call i64 @up_regex_split_ptr(ptr %rp, ptr %text)
  ret i64 %res
orig:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %tl = call i64 @strlen(ptr %t_safe)
  %ts = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl)
  %sl = call ptr @up_list_push_slot(i64 %lst, i32 0, i32 0)
  store ptr %ts, ptr %sl
  ret i64 %lst
}

define internal ptr @up_regex_replace_first_ptr(ptr %rp, ptr %text, ptr %repl) {
entry:
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %r_null = icmp eq ptr %repl, null
  %r_safe = select i1 %r_null, ptr @.rt_str_empty, ptr %repl
  %pm = alloca %UpRegMatch, align 8
  %rc = call i32 @regexec(ptr %rp, ptr %t_safe, i64 1, ptr %pm, i32 0)
  %hit = icmp eq i32 %rc, 0
  br i1 %hit, label %matched, label %copy_orig
copy_orig:
  %tl0 = call i64 @strlen(ptr %t_safe)
  %co = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl0)
  ret ptr %co
matched:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_neg = icmp slt i64 %so, 0
  %eo_lt = icmp slt i64 %eo, %so
  %bad = or i1 %so_neg, %eo_lt
  br i1 %bad, label %copy_orig, label %build
build:
  %buf = alloca %UpStrBuf, align 8
  %bp0 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 0
  %bp1 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 1
  %bp2 = getelementptr %UpStrBuf, ptr %buf, i32 0, i32 2
  store ptr null, ptr %bp0
  store i64 0, ptr %bp1
  store i64 0, ptr %bp2
  %rl = call i64 @strlen(ptr %r_safe)
  %so_ok = icmp sgt i64 %so, 0
  br i1 %so_ok, label %app_pre, label %app_rep
app_pre:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %t_safe, i64 %so)
  br label %app_rep
app_rep:
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %r_safe, i64 %rl)
  %tailp = getelementptr i8, ptr %t_safe, i64 %eo
  %tlen = call i64 @strlen(ptr %tailp)
  call void @up_rawbuf_append_bytes(ptr %buf, ptr %tailp, i64 %tlen)
  %d = load ptr, ptr %bp0
  %len = load i64, ptr %bp1
  %has = icmp ne ptr %d, null
  %src = select i1 %has, ptr %d, ptr @.rt_str_empty
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %len)
  call void @free(ptr %d)
  ret ptr %out
}

define internal ptr @up_regex_replace_first(i64 %h, ptr %text, ptr %repl) {
entry:
  %r = call ptr @up_deref(i64 %h, i32 2147483625, i32 0, i32 0)
  %vp = getelementptr %UpRegex, ptr %r, i32 0, i32 1
  %v = load i8, ptr %vp
  %ok = icmp ne i8 %v, 0
  br i1 %ok, label %run, label %orig
run:
  %rp = getelementptr %UpRegex, ptr %r, i32 0, i32 0
  %res = call ptr @up_regex_replace_first_ptr(ptr %rp, ptr %text, ptr %repl)
  ret ptr %res
orig:
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %tl0 = call i64 @strlen(ptr %t_safe)
  %co = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl0)
  ret ptr %co
}

define internal i1 @up_regex_mod_is_match(ptr %pat, ptr %text) {
entry:
  %pn = icmp eq ptr %pat, null
  %tn = icmp eq ptr %text, null
  %bad = or i1 %pn, %tn
  br i1 %bad, label %ret_f, label %comp
comp:
  %rp = alloca [64 x i8], align 8
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %run, label %ret_f
run:
  %ec = call i32 @regexec(ptr %rp, ptr %text, i64 0, ptr null, i32 0)
  call void @regfree(ptr %rp)
  %m = icmp eq i32 %ec, 0
  ret i1 %m
ret_f:
  ret i1 false
}

define internal ptr @up_regex_mod_find(ptr %pat, ptr %text) {
entry:
  %pn = icmp eq ptr %pat, null
  %tn = icmp eq ptr %text, null
  %bad = or i1 %pn, %tn
  br i1 %bad, label %empty, label %comp
comp:
  %rp = alloca [64 x i8], align 8
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %run, label %empty
run:
  %pm = alloca %UpRegMatch, align 8
  %ec = call i32 @regexec(ptr %rp, ptr %text, i64 1, ptr %pm, i32 0)
  call void @regfree(ptr %rp)
  %hit = icmp eq i32 %ec, 0
  br i1 %hit, label %slice, label %empty
slice:
  %so = call i64 @up_regmatch_so(ptr %pm)
  %eo = call i64 @up_regmatch_eo(ptr %pm)
  %so_neg = icmp slt i64 %so, 0
  %eo_lt = icmp slt i64 %eo, %so
  %bad_rng = or i1 %so_neg, %eo_lt
  br i1 %bad_rng, label %empty, label %do_slice
do_slice:
  %n = sub i64 %eo, %so
  %src = getelementptr i8, ptr %text, i64 %so
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
empty:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
}

define internal i64 @up_regex_mod_find_all(ptr %pat, ptr %text) {
entry:
  %pn = icmp eq ptr %pat, null
  br i1 %pn, label %empty, label %comp
comp:
  %rp = alloca [64 x i8], align 8
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %run, label %empty
run:
  %res = call i64 @up_regex_find_all_ptr(ptr %rp, ptr %text)
  call void @regfree(ptr %rp)
  ret i64 %res
empty:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  ret i64 %lst
}

define internal i64 @up_regex_mod_split(ptr %pat, ptr %text) {
entry:
  %pn = icmp eq ptr %pat, null
  br i1 %pn, label %orig, label %comp
comp:
  %rp = alloca [64 x i8], align 8
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %run, label %orig
run:
  %res = call i64 @up_regex_split_ptr(ptr %rp, ptr %text)
  call void @regfree(ptr %rp)
  ret i64 %res
orig:
  %sc = call i32 @up_scope_current()
  %lst = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %tl = call i64 @strlen(ptr %t_safe)
  %ts = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl)
  %sl = call ptr @up_list_push_slot(i64 %lst, i32 0, i32 0)
  store ptr %ts, ptr %sl
  ret i64 %lst
}

define internal ptr @up_regex_mod_replace_first(ptr %pat, ptr %text, ptr %repl) {
entry:
  %pn = icmp eq ptr %pat, null
  br i1 %pn, label %orig, label %comp
comp:
  %rp = alloca [64 x i8], align 8
  %rc = call i32 @regcomp(ptr %rp, ptr %pat, i32 1)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %run, label %orig
run:
  %res = call ptr @up_regex_replace_first_ptr(ptr %rp, ptr %text, ptr %repl)
  call void @regfree(ptr %rp)
  ret ptr %res
orig:
  %t_null = icmp eq ptr %text, null
  %t_safe = select i1 %t_null, ptr @.rt_str_empty, ptr %text
  %tl = call i64 @strlen(ptr %t_safe)
  %co = call ptr @up_str_copy_scope(ptr %t_safe, i64 %tl)
  ret ptr %co
}

define internal ptr @up_regex_mod_replace_all(ptr %pat, ptr %text, ptr %repl) {
entry:
  %h = call i64 @up_regex_compile(ptr %pat)
  %res = call ptr @up_regex_replace_all(i64 %h, ptr %text, ptr %repl)
  call void @up_regex_deinit(i64 %h)
  ret ptr %res
}

