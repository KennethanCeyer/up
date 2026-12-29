; UpGMapEntry: { i64 key_bits, i64 val_bits, i64 hash, i8 state, i8 val_tag } (0=empty,1=occ,2=tomb)
%UpGMapEntry = type { i64, i64, i64, i8, i8 }
; UpGMap: { ptr entries, i64 cap, i64 len, i64 used, i8 key_kind, i8 val_kind, i8 frozen, i64 cached_hash, ptr key_hash_fn, ptr key_eq_fn, ptr val_tag_kinds }
; key_kind: 0=prim, 1=string_ptr, 2=heap_handle_custom (tuple)
; val_kind: 0=prim, 1=heap_handle, 2=string_ptr, 4=tagged_union
%UpGMap = type { ptr, i64, i64, i64, i8, i8, i8, i64, ptr, ptr, ptr }

@.gmap_type_name  = private unnamed_addr constant [4 x i8] c"Map\00", align 1
@.gmap_err_frozen = private unnamed_addr constant [25 x i8] c"cannot mutate frozen map\00", align 1

define internal ptr @up_gmap_str_dup(ptr %src, i64 %n) inlinehint {
entry:
  %p = call ptr @up_str_dup_c(ptr %src, i64 %n)
  %hn = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %has_nul = icmp ne i8 %hn, 0
  br i1 %has_nul, label %reg_len, label %done
reg_len:
  call void @up_strmap_put_len(ptr %p, i32 0, i32 0, i64 %n)
  br label %done
done:
  ret ptr %p
}

define internal void @up_gmap_str_free(ptr %p) inlinehint {
entry:
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %chk
chk:
  %hn = load atomic i8, ptr @up_g_has_nul_str monotonic, align 1
  %has_nul = icmp ne i8 %hn, 0
  br i1 %has_nul, label %del_ent, label %do_free
del_ent:
  call void @up_strmap_del(ptr %p)
  br label %do_free
do_free:
  call void @free(ptr %p)
  br label %done
done:
  ret void
}

define internal i64 @up_gmap_hash_key(ptr %m, i64 %kbits, i8 %key_kind) alwaysinline {
entry:
  %is_s = icmp eq i8 %key_kind, 1
  br i1 %is_s, label %h_str, label %chk_h
chk_h:
  %is_h = icmp eq i8 %key_kind, 2
  br i1 %is_h, label %h_custom, label %h_int
h_str:
  %sp = inttoptr i64 %kbits to ptr
  %hs = call i64 @up_fnv1a(ptr %sp)
  ret i64 %hs
h_custom:
  %hfp = getelementptr %UpGMap, ptr %m, i32 0, i32 8
  %hfn = load ptr, ptr %hfp
  %hc = call i64 %hfn(i64 %kbits)
  ret i64 %hc
h_int:
  ; SplitMix64 avalanche hash for integer/byte/bool keys
  %x1 = lshr i64 %kbits, 30
  %x2 = xor i64 %kbits, %x1
  %x3 = mul i64 %x2, -4658895280553007687
  %x4 = lshr i64 %x3, 27
  %x5 = xor i64 %x3, %x4
  %x6 = mul i64 %x5, -7723592293110705685
  %x7 = lshr i64 %x6, 31
  %hi = xor i64 %x6, %x7
  ret i64 %hi
}

define internal i1 @up_gmap_key_eq(ptr %m, i64 %a, i64 %b, i8 %key_kind) alwaysinline {
entry:
  %is_s = icmp eq i8 %key_kind, 1
  br i1 %is_s, label %eq_str, label %chk_h
chk_h:
  %is_h = icmp eq i8 %key_kind, 2
  br i1 %is_h, label %eq_custom, label %eq_int
eq_str:
  %same_p = icmp eq i64 %a, %b
  br i1 %same_p, label %eq_str_t, label %eq_str_cmp
eq_str_t:
  ret i1 true
eq_str_cmp:
  %pa = inttoptr i64 %a to ptr
  %pb = inttoptr i64 %b to ptr
  %c = call i32 @up_str_cmp(ptr %pa, ptr %pb)
  %r = icmp eq i32 %c, 0
  ret i1 %r
eq_custom:
  %efp = getelementptr %UpGMap, ptr %m, i32 0, i32 9
  %efn = load ptr, ptr %efp
  %ec = call i1 %efn(i64 %a, i64 %b)
  ret i1 %ec
eq_int:
  %ri = icmp eq i64 %a, %b
  ret i1 %ri
}

define internal void @up_gmap_deinit(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %has = icmp ne ptr %entries, null
  br i1 %has, label %chk_loop, label %done
chk_loop:
  %k_is_s = icmp eq i8 %ks, 1
  %v_is_s = icmp eq i8 %vk, 2
  %need_free = or i1 %k_is_s, %v_is_s
  br i1 %need_free, label %loop, label %free_arr
loop:
  %i = phi i64 [ 0, %chk_loop ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %free_arr, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %do_fk, label %latch
do_fk:
  br i1 %k_is_s, label %fk, label %do_fv
fk:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %kb = load i64, ptr %kp
  %kptr = inttoptr i64 %kb to ptr
  call void @up_gmap_str_free(ptr %kptr)
  br label %do_fv
do_fv:
  br i1 %v_is_s, label %fv, label %latch
fv:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vb = load i64, ptr %vp
  %vptr = inttoptr i64 %vb to ptr
  call void @up_gmap_str_free(ptr %vptr)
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

define internal void @up_gmap_visit(ptr %pay, ptr %hcb, ptr %scb, ptr %ctx) {
entry:
  %ksp = getelementptr %UpGMap, ptr %pay, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %pay, i32 0, i32 5
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_h = icmp eq i8 %vk, 1
  %v_is_t = icmp eq i8 %vk, 4
  %any_h0 = or i1 %k_is_h, %v_is_h
  %any_h = or i1 %any_h0, %v_is_t
  br i1 %any_h, label %setup, label %done
setup:
  %ep = getelementptr %UpGMap, ptr %pay, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %pay, i32 0, i32 1
  %tkp_p = getelementptr %UpGMap, ptr %pay, i32 0, i32 10
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %tkp = load ptr, ptr %tkp_p
  %has_tk = icmp ne ptr %tkp, null
  %do_vt = and i1 %v_is_t, %has_tk
  br label %loop
loop:
  %i = phi i64 [ 0, %setup ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %done, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %chk_k, label %latch
chk_k:
  br i1 %k_is_h, label %visit_k, label %chk_v
visit_k:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %kh = load i64, ptr %kp
  call void %hcb(i64 %kh, ptr %ctx)
  br label %chk_v
chk_v:
  br i1 %v_is_h, label %visit_h, label %chk_vt
visit_h:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vh = load i64, ptr %vp
  call void %hcb(i64 %vh, ptr %ctx)
  br label %latch
chk_vt:
  br i1 %do_vt, label %visit_t, label %latch
visit_t:
  %vtp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg = load i8, ptr %vtp
  %vt_neg = icmp slt i8 %vtg, 0
  br i1 %vt_neg, label %latch, label %vt_chk
vt_chk:
  %vtg64 = zext i8 %vtg to i64
  %tkbp = getelementptr i8, ptr %tkp, i64 %vtg64
  %tkb = load i8, ptr %tkbp
  %tk_h1 = icmp eq i8 %tkb, 49
  %tk_h4 = icmp uge i8 %tkb, 52
  %tk_h = or i1 %tk_h1, %tk_h4
  br i1 %tk_h, label %vt_h, label %vt_cs
vt_h:
  %vph = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vth = load i64, ptr %vph
  %vth_nz = icmp ne i64 %vth, 0
  br i1 %vth_nz, label %vt_h_do, label %latch
vt_h_do:
  call void %hcb(i64 %vth, ptr %ctx)
  br label %latch
vt_cs:
  %tk_s = icmp eq i8 %tkb, 50
  br i1 %tk_s, label %vt_s, label %latch
vt_s:
  %vps = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vts64 = load i64, ptr %vps
  %vts_nz = icmp ne i64 %vts64, 0
  br i1 %vts_nz, label %vt_s_do, label %latch
vt_s_do:
  %vtsp = inttoptr i64 %vts64 to ptr
  call void %scb(ptr %vtsp, ptr %ctx)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal i64 @up_gmap_new_custom(i8 %key_kind, i8 %val_kind, ptr %khash, ptr %keq) {
entry:
  store ptr @up_gmap_hash, ptr @up_g_gmap_hash_fn
  %sc = call i32 @up_scope_current()
  %sz_p = getelementptr %UpGMap, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %has_kh = icmp eq i8 %key_kind, 2
  %has_vh = icmp eq i8 %val_kind, 1
  %has_vt = icmp eq i8 %val_kind, 4
  %has_v0 = or i1 %has_kh, %has_vh
  %has_v = or i1 %has_v0, %has_vt
  %vis = select i1 %has_v, ptr @up_gmap_visit, ptr null
  %h = call i64 @up_alloc(i32 %sc, i32 2147483624, ptr @.gmap_type_name, i64 %sz, ptr @up_gmap_deinit, ptr %vis, i32 0, i32 0)
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %p0 = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %p1 = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %p2 = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %p3 = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %p4 = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %p5 = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %p6 = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %p7 = getelementptr %UpGMap, ptr %m, i32 0, i32 7
  %p8 = getelementptr %UpGMap, ptr %m, i32 0, i32 8
  %p9 = getelementptr %UpGMap, ptr %m, i32 0, i32 9
  %p10 = getelementptr %UpGMap, ptr %m, i32 0, i32 10
  store ptr null, ptr %p0
  store i64 0, ptr %p1
  store i64 0, ptr %p2
  store i64 0, ptr %p3
  store i8 %key_kind, ptr %p4
  store i8 %val_kind, ptr %p5
  store i8 0, ptr %p6
  store i64 0, ptr %p7
  store ptr %khash, ptr %p8
  store ptr %keq, ptr %p9
  store ptr null, ptr %p10
  ret i64 %h
}

define internal void @up_gmap_set_tag_kinds(i64 %h, ptr %tk) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %p10 = getelementptr %UpGMap, ptr %m, i32 0, i32 10
  store ptr %tk, ptr %p10
  ret void
}

define internal i64 @up_gmap_new(i8 %key_is_str, i8 %val_kind) {
entry:
  %h = call i64 @up_gmap_new_custom(i8 %key_is_str, i8 %val_kind, ptr null, ptr null)
  ret i64 %h
}

define internal void @up_gmap_rehash(ptr %m, i64 %new_cap) {
entry:
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %up = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %old_entries = load ptr, ptr %ep
  %old_cap = load i64, ptr %cp
  %esz_p = getelementptr %UpGMapEntry, ptr null, i32 1
  %esz = ptrtoint ptr %esz_p to i64
  %new_entries = call ptr @calloc(i64 %new_cap, i64 %esz)
  %ne_null = icmp eq ptr %new_entries, null
  br i1 %ne_null, label %rehash_oom, label %rehash_ok
rehash_oom:
  call void @up_oom()
  unreachable
rehash_ok:
  %mask = sub i64 %new_cap, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %rehash_ok ], [ %i_n, %latch ]
  %nused = phi i64 [ 0, %rehash_ok ], [ %nused_n, %latch ]
  %end = icmp uge i64 %i, %old_cap
  br i1 %end, label %finish, label %body
body:
  %oe = getelementptr %UpGMapEntry, ptr %old_entries, i64 %i
  %ostp = getelementptr %UpGMapEntry, ptr %oe, i32 0, i32 3
  %ost = load i8, ptr %ostp
  %occ = icmp eq i8 %ost, 1
  br i1 %occ, label %reins, label %skip
reins:
  %okp = getelementptr %UpGMapEntry, ptr %oe, i32 0, i32 0
  %ovp = getelementptr %UpGMapEntry, ptr %oe, i32 0, i32 1
  %ohp = getelementptr %UpGMapEntry, ptr %oe, i32 0, i32 2
  %ovtp = getelementptr %UpGMapEntry, ptr %oe, i32 0, i32 4
  %ok = load i64, ptr %okp
  %ov = load i64, ptr %ovp
  %oh = load i64, ptr %ohp
  %ovt = load i8, ptr %ovtp
  %idx0 = and i64 %oh, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %reins ], [ %idx_n, %probe_next ]
  %ne = getelementptr %UpGMapEntry, ptr %new_entries, i64 %idx
  %nstp = getelementptr %UpGMapEntry, ptr %ne, i32 0, i32 3
  %nst = load i8, ptr %nstp
  %emp = icmp eq i8 %nst, 0
  br i1 %emp, label %place, label %probe_next
probe_next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
place:
  %nkp = getelementptr %UpGMapEntry, ptr %ne, i32 0, i32 0
  %nvp = getelementptr %UpGMapEntry, ptr %ne, i32 0, i32 1
  %nhp = getelementptr %UpGMapEntry, ptr %ne, i32 0, i32 2
  %nvtp = getelementptr %UpGMapEntry, ptr %ne, i32 0, i32 4
  store i64 %ok, ptr %nkp
  store i64 %ov, ptr %nvp
  store i64 %oh, ptr %nhp
  store i8 1, ptr %nstp
  store i8 %ovt, ptr %nvtp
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

define internal i64 @up_gmap_set(i64 %h, i64 %kbits, i64 %vbits_in) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
cont:
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %up = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %cap0 = load i64, ptr %cp
  %used0 = load i64, ptr %up
  %u1 = add i64 %used0, 1
  %lhs = mul i64 %u1, 10
  %rhs = mul i64 %cap0, 7
  %grow = icmp uge i64 %lhs, %rhs
  br i1 %grow, label %do_rehash, label %ready
do_rehash:
  %c_is0 = icmp eq i64 %cap0, 0
  br i1 %c_is0, label %init_cap, label %calc_cap
init_cap:
  call void @up_gmap_rehash(ptr %m, i64 8)
  br label %ready
calc_cap:
  %lp0 = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %len0_r = load i64, ptr %lp0
  %len2_r = shl i64 %len0_r, 1
  %keep_cap = icmp ult i64 %len2_r, %cap0
  %dbl_cap = shl i64 %cap0, 1
  %ncap = select i1 %keep_cap, i64 %cap0, i64 %dbl_cap
  call void @up_gmap_rehash(ptr %m, i64 %ncap)
  br label %ready
ready:
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %v_is_h = icmp eq i8 %vk, 1
  %v_is_s = icmp eq i8 %vk, 2
  br i1 %v_is_s, label %dup_v, label %hash_k
dup_v:
  %v_is_null = icmp eq i64 %vbits_in, 0
  br i1 %v_is_null, label %hash_k, label %dup_v_nonnull
dup_v_nonnull:
  %vsp = inttoptr i64 %vbits_in to ptr
  %vl = call i64 @up_str_len_fast(ptr %vsp)
  %vd = call ptr @up_gmap_str_dup(ptr %vsp, i64 %vl)
  %vd_b = ptrtoint ptr %vd to i64
  br label %hash_k
hash_k:
  %vbits = phi i64 [ %vbits_in, %ready ], [ 0, %dup_v ], [ %vd_b, %dup_v_nonnull ]
  %mask = sub i64 %cap, 1
  %hash = call i64 @up_gmap_hash_key(ptr %m, i64 %kbits, i8 %ks)
  %idx0 = and i64 %hash, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %hash_k ], [ %idx_n, %probe_next ]
  %tomb = phi i64 [ -1, %hash_k ], [ %tomb_n, %probe_next ]
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %idx
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %is_emp = icmp eq i8 %st, 0
  br i1 %is_emp, label %ins_new, label %not_emp
not_emp:
  %is_tomb = icmp eq i8 %st, 2
  br i1 %is_tomb, label %on_tomb, label %chk_h
on_tomb:
  %no_t = icmp eq i64 %tomb, -1
  %t_upd = select i1 %no_t, i64 %idx, i64 %tomb
  br label %probe_next
chk_h:
  %hp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 2
  %eh = load i64, ptr %hp
  %heq = icmp eq i64 %eh, %hash
  br i1 %heq, label %chk_k, label %probe_next
chk_k:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %ek = load i64, ptr %kp
  %keq = call i1 @up_gmap_key_eq(ptr %m, i64 %ek, i64 %kbits, i8 %ks)
  br i1 %keq, label %upd_exist, label %probe_next
probe_next:
  %tomb_n = phi i64 [ %t_upd, %on_tomb ], [ %tomb, %chk_h ], [ %tomb, %chk_k ]
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
upd_exist:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  br i1 %v_is_s, label %free_old_v, label %chk_old_h
free_old_v:
  %oldvb = load i64, ptr %vp
  %oldvp = inttoptr i64 %oldvb to ptr
  call void @up_gmap_str_free(ptr %oldvp)
  br label %store_upd
chk_old_h:
  br i1 %v_is_h, label %free_old_h, label %store_upd
free_old_h:
  %old_h = load i64, ptr %vp
  %mow_u = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %old_h, i64 %vbits, i32 %mow_u)
  br label %store_upd
store_upd:
  store i64 %vbits, ptr %vp
  %uvtp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  store i8 0, ptr %uvtp
  ret i64 %h
ins_new:
  br i1 %v_is_h, label %prom_new_h, label %ins_new_cont
prom_new_h:
  %msc = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 0, i64 %vbits, i32 %msc)
  br label %ins_new_cont
ins_new_cont:
  %use_t = icmp ne i64 %tomb, -1
  %sidx = select i1 %use_t, i64 %tomb, i64 %idx
  %dst = getelementptr %UpGMapEntry, ptr %entries, i64 %sidx
  %k_is_s = icmp eq i8 %ks, 1
  br i1 %k_is_s, label %dup_k, label %chk_kh_new
chk_kh_new:
  %k_is_h = icmp eq i8 %ks, 2
  br i1 %k_is_h, label %prom_new_k, label %place_new
prom_new_k:
  %msc_k = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 0, i64 %kbits, i32 %msc_k)
  br label %place_new
dup_k:
  %ksp2 = inttoptr i64 %kbits to ptr
  %kl = call i64 @up_str_len_fast(ptr %ksp2)
  %kd = call ptr @up_gmap_str_dup(ptr %ksp2, i64 %kl)
  %kd_b = ptrtoint ptr %kd to i64
  br label %place_new
place_new:
  %final_k = phi i64 [ %kbits, %chk_kh_new ], [ %kbits, %prom_new_k ], [ %kd_b, %dup_k ]
  %dkp = getelementptr %UpGMapEntry, ptr %dst, i32 0, i32 0
  %dvp = getelementptr %UpGMapEntry, ptr %dst, i32 0, i32 1
  %dhp = getelementptr %UpGMapEntry, ptr %dst, i32 0, i32 2
  %dstp = getelementptr %UpGMapEntry, ptr %dst, i32 0, i32 3
  %dvtp = getelementptr %UpGMapEntry, ptr %dst, i32 0, i32 4
  store i64 %final_k, ptr %dkp
  store i64 %vbits, ptr %dvp
  store i64 %hash, ptr %dhp
  store i8 1, ptr %dstp
  store i8 0, ptr %dvtp
  %len0 = load i64, ptr %lp
  %len1 = add i64 %len0, 1
  store i64 %len1, ptr %lp
  br i1 %use_t, label %ret, label %inc_u
inc_u:
  %uu = load i64, ptr %up
  %uu1 = add i64 %uu, 1
  store i64 %uu1, ptr %up
  br label %ret
ret:
  ret i64 %h
}

define internal ptr @up_gmap_find(ptr %m, i64 %kbits) {
entry:
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %z = icmp eq ptr %entries, null
  br i1 %z, label %miss, label %go
go:
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %ks = load i8, ptr %ksp
  %mask = sub i64 %cap, 1
  %hash = call i64 @up_gmap_hash_key(ptr %m, i64 %kbits, i8 %ks)
  %idx0 = and i64 %hash, %mask
  br label %probe
probe:
  %idx = phi i64 [ %idx0, %go ], [ %idx_n, %next ]
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %idx
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %emp = icmp eq i8 %st, 0
  br i1 %emp, label %miss, label %chk_occ
chk_occ:
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %chk_h, label %next
chk_h:
  %hp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 2
  %eh = load i64, ptr %hp
  %heq = icmp eq i64 %eh, %hash
  br i1 %heq, label %chk_k, label %next
chk_k:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %ek = load i64, ptr %kp
  %keq = call i1 @up_gmap_key_eq(ptr %m, i64 %ek, i64 %kbits, i8 %ks)
  br i1 %keq, label %hit, label %next
next:
  %idx1 = add i64 %idx, 1
  %idx_n = and i64 %idx1, %mask
  br label %probe
hit:
  ret ptr %ent
miss:
  ret ptr null
}

define internal i64 @up_gmap_get(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %vk = load i8, ptr %vkp
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_def, label %found
ret_def:
  %v_is_s0 = icmp eq i8 %vk, 2
  br i1 %v_is_s0, label %ret_empty_str, label %ret_zero
ret_empty_str:
  %es = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  %esb = ptrtoint ptr %es to i64
  ret i64 %esb
ret_zero:
  ret i64 0
found:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vb = load i64, ptr %vp
  %v_is_s = icmp eq i8 %vk, 2
  br i1 %v_is_s, label %copy_str, label %ret_raw
copy_str:
  %vb_null = icmp eq i64 %vb, 0
  br i1 %vb_null, label %ret_raw, label %copy_str_nn
copy_str_nn:
  %sp = inttoptr i64 %vb to ptr
  %sl = call i64 @up_str_len_fast(ptr %sp)
  %sc = call ptr @up_str_copy_scope(ptr %sp, i64 %sl)
  %scb = ptrtoint ptr %sc to i64
  ret i64 %scb
ret_raw:
  ret i64 %vb
}

define internal i1 @up_gmap_has(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %ok = icmp ne ptr %ent, null
  ret i1 %ok
}

define internal i1 @up_gmap_delete(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
cont:
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_f, label %del
del:
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %k_is_s = icmp eq i8 %ks, 1
  br i1 %k_is_s, label %fk, label %chk_fkh
fk:
  %kb = load i64, ptr %kp
  %kptr = inttoptr i64 %kb to ptr
  call void @up_gmap_str_free(ptr %kptr)
  br label %chk_fv
chk_fkh:
  %k_is_h = icmp eq i8 %ks, 2
  br i1 %k_is_h, label %fkh, label %chk_fv
fkh:
  %kh = load i64, ptr %kp
  %mow_k = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %kh, i64 0, i32 %mow_k)
  br label %chk_fv
chk_fv:
  %v_is_s = icmp eq i8 %vk, 2
  br i1 %v_is_s, label %fv, label %chk_fh
fv:
  %vb = load i64, ptr %vp
  %vptr = inttoptr i64 %vb to ptr
  call void @up_gmap_str_free(ptr %vptr)
  br label %finish_del
chk_fh:
  %v_is_h = icmp eq i8 %vk, 1
  br i1 %v_is_h, label %fh, label %finish_del
fh:
  %vh = load i64, ptr %vp
  %mow = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %vh, i64 0, i32 %mow)
  br label %finish_del
finish_del:
  store i64 0, ptr %kp
  store i64 0, ptr %vp
  %ep_d = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp_d = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %up_d = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %entries_d = load ptr, ptr %ep_d
  %cap_d = load i64, ptr %cp_d
  %e_int = ptrtoint ptr %ent to i64
  %b_int = ptrtoint ptr %entries_d to i64
  %diff_b = sub i64 %e_int, %b_int
  %esz_p_d = getelementptr %UpGMapEntry, ptr null, i32 1
  %esz_d = ptrtoint ptr %esz_p_d to i64
  %eidx = udiv i64 %diff_b, %esz_d
  %mask_d = sub i64 %cap_d, 1
  %nidx0 = add i64 %eidx, 1
  %nidx = and i64 %nidx0, %mask_d
  %nent = getelementptr %UpGMapEntry, ptr %entries_d, i64 %nidx
  %nstp = getelementptr %UpGMapEntry, ptr %nent, i32 0, i32 3
  %nst = load i8, ptr %nstp
  %next_emp = icmp eq i8 %nst, 0
  br i1 %next_emp, label %del_clear, label %del_tomb
del_clear:
  store i8 0, ptr %stp
  %u0 = load i64, ptr %up_d
  %u1 = sub i64 %u0, 1
  store i64 %u1, ptr %up_d
  br label %dec_len
del_tomb:
  store i8 2, ptr %stp
  br label %dec_len
dec_len:
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %len = load i64, ptr %lp
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  ret i1 true
ret_f:
  ret i1 false
}

; Explicit ownership transfer out of Map: removes key and returns stored value bits without destroying the value
define internal i64 @up_gmap_take(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
cont:
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_z, label %do_take
do_take:
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %val_out = load i64, ptr %vp
  %k_is_s = icmp eq i8 %ks, 1
  br i1 %k_is_s, label %fk, label %chk_tkh
fk:
  %kb = load i64, ptr %kp
  %kptr = inttoptr i64 %kb to ptr
  call void @up_gmap_str_free(ptr %kptr)
  br label %chk_adopt
chk_tkh:
  %k_is_h = icmp eq i8 %ks, 2
  br i1 %k_is_h, label %tkh, label %chk_adopt
tkh:
  %kh_t = load i64, ptr %kp
  %mow_kt = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %kh_t, i64 0, i32 %mow_kt)
  br label %chk_adopt
chk_adopt:
  %v_is_s = icmp eq i8 %vk, 2
  br i1 %v_is_s, label %adopt_s, label %finish_take
adopt_s:
  %vo_null = icmp eq i64 %val_out, 0
  br i1 %vo_null, label %finish_take, label %adopt_s_nn
adopt_s_nn:
  %vptr = inttoptr i64 %val_out to ptr
  %vlen_t = call i64 @up_str_len_fast(ptr %vptr)
  %ad_s = call ptr @up_str_copy_scope(ptr %vptr, i64 %vlen_t)
  call void @up_gmap_str_free(ptr %vptr)
  %ad_i = ptrtoint ptr %ad_s to i64
  br label %finish_take
finish_take:
  %ret_v = phi i64 [ %val_out, %chk_adopt ], [ 0, %adopt_s ], [ %ad_i, %adopt_s_nn ]
  store i64 0, ptr %kp
  store i64 0, ptr %vp
  %ep_d = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp_d = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %up_d = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %entries_d = load ptr, ptr %ep_d
  %cap_d = load i64, ptr %cp_d
  %e_int = ptrtoint ptr %ent to i64
  %b_int = ptrtoint ptr %entries_d to i64
  %diff_b = sub i64 %e_int, %b_int
  %esz_p_d = getelementptr %UpGMapEntry, ptr null, i32 1
  %esz_d = ptrtoint ptr %esz_p_d to i64
  %eidx = udiv i64 %diff_b, %esz_d
  %mask_d = sub i64 %cap_d, 1
  %nidx0 = add i64 %eidx, 1
  %nidx = and i64 %nidx0, %mask_d
  %nent = getelementptr %UpGMapEntry, ptr %entries_d, i64 %nidx
  %nstp = getelementptr %UpGMapEntry, ptr %nent, i32 0, i32 3
  %nst = load i8, ptr %nstp
  %next_emp = icmp eq i8 %nst, 0
  br i1 %next_emp, label %del_clear, label %del_tomb
del_clear:
  store i8 0, ptr %stp
  %u0 = load i64, ptr %up_d
  %u1 = sub i64 %u0, 1
  store i64 %u1, ptr %up_d
  br label %dec_len
del_tomb:
  store i8 2, ptr %stp
  br label %dec_len
dec_len:
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %len = load i64, ptr %lp
  %nlen = sub i64 %len, 1
  store i64 %nlen, ptr %lp
  ret i64 %ret_v
ret_z:
  ret i64 0
}

define internal i64 @up_gmap_len(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %len = load i64, ptr %lp
  ret i64 %len
}

define internal i64 @up_gmap_cap(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %cap = load i64, ptr %cp
  ret i64 %cap
}

define internal i64 @up_gmap_keys(i64 %h, i64 %elem_size) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %k_is_s = icmp eq i8 %ks, 1
  %k_is_h = icmp eq i8 %ks, 2
  %ek0 = select i1 %k_is_h, i8 1, i8 0
  %ek = select i1 %k_is_s, i8 2, i8 %ek0
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 %elem_size, i8 %ek, i32 0, i32 0)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %push, label %latch
push:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %kb = load i64, ptr %kp
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  br i1 %k_is_s, label %push_s, label %chk_kh
push_s:
  %sp = inttoptr i64 %kb to ptr
  %sl = call i64 @up_str_len_fast(ptr %sp)
  %cp_s = call ptr @up_str_copy_scope(ptr %sp, i64 %sl)
  store ptr %cp_s, ptr %slot
  br label %latch
chk_kh:
  br i1 %k_is_h, label %push_h, label %push_i
push_h:
  call void @up_mark_shared(i64 %kb)
  call void @up_promote(i64 %kb, i32 %sc)
  store i64 %kb, ptr %slot
  br label %latch
push_i:
  %is1 = icmp eq i64 %elem_size, 1
  br i1 %is1, label %push_b, label %push_64
push_b:
  %b8 = trunc i64 %kb to i8
  store i8 %b8, ptr %slot
  br label %latch
push_64:
  store i64 %kb, ptr %slot
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %list
}

define internal void @up_gmap_clear(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
cont:
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %up = getelementptr %UpGMap, ptr %m, i32 0, i32 3
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %k_is_s = icmp eq i8 %ks, 1
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_s = icmp eq i8 %vk, 2
  %v_is_h = icmp eq i8 %vk, 1
  %no_ent = icmp eq ptr %entries, null
  br i1 %no_ent, label %reset, label %loop
loop:
  %i = phi i64 [ 0, %cont ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %zero_buf, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %free_ent, label %latch
free_ent:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  br i1 %k_is_s, label %fk, label %chk_fkh
fk:
  %kb = load i64, ptr %kp
  %kptr = inttoptr i64 %kb to ptr
  call void @up_gmap_str_free(ptr %kptr)
  br label %chk_v
chk_fkh:
  br i1 %k_is_h, label %fkh, label %chk_v
fkh:
  %kh_c = load i64, ptr %kp
  %mow_kc = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %kh_c, i64 0, i32 %mow_kc)
  br label %chk_v
chk_v:
  br i1 %v_is_s, label %fv_s, label %chk_vh
fv_s:
  %vb = load i64, ptr %vp
  %vptr = inttoptr i64 %vb to ptr
  call void @up_gmap_str_free(ptr %vptr)
  br label %latch
chk_vh:
  br i1 %v_is_h, label %fv_h, label %latch
fv_h:
  %vh = load i64, ptr %vp
  %mow_c = call i32 @up_handle_owner_scope(i64 %h)
  call void @up_overwrite(i64 %vh, i64 0, i32 %mow_c)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
zero_buf:
  %esz_p = getelementptr %UpGMapEntry, ptr null, i32 1
  %esz = ptrtoint ptr %esz_p to i64
  %zbytes = mul i64 %cap, %esz
  %ign = call ptr @memset(ptr %entries, i32 0, i64 %zbytes)
  br label %reset
reset:
  store i64 0, ptr %lp
  store i64 0, ptr %up
  ret void
}

define internal i64 @up_gmap_values(i64 %h, i64 %elem_size) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %vk = load i8, ptr %vkp
  %v_is_s = icmp eq i8 %vk, 2
  %v_is_h = icmp eq i8 %vk, 1
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 %elem_size, i8 %vk, i32 0, i32 0)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %push, label %latch
push:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vb = load i64, ptr %vp
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  br i1 %v_is_s, label %push_s, label %chk_h
push_s:
  %vb_s_null = icmp eq i64 %vb, 0
  br i1 %vb_s_null, label %push_s_null, label %push_s_nn
push_s_null:
  store ptr null, ptr %slot
  br label %latch
push_s_nn:
  %sp = inttoptr i64 %vb to ptr
  %sl = call i64 @up_str_len_fast(ptr %sp)
  %cp_s = call ptr @up_str_copy_scope(ptr %sp, i64 %sl)
  store ptr %cp_s, ptr %slot
  br label %latch
chk_h:
  br i1 %v_is_h, label %push_h, label %push_i
push_h:
  call void @up_mark_shared(i64 %vb)
  call void @up_promote(i64 %vb, i32 %sc)
  store i64 %vb, ptr %slot
  br label %latch
push_i:
  %is1 = icmp eq i64 %elem_size, 1
  br i1 %is1, label %push_b, label %push_64
push_b:
  %b8 = trunc i64 %vb to i8
  store i8 %b8, ptr %slot
  br label %latch
push_64:
  store i64 %vb, ptr %slot
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %list
}

define internal i64 @up_gmap_clone(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %m, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %hfp = getelementptr %UpGMap, ptr %m, i32 0, i32 8
  %efp = getelementptr %UpGMap, ptr %m, i32 0, i32 9
  %tkp_c = getelementptr %UpGMap, ptr %m, i32 0, i32 10
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %khash = load ptr, ptr %hfp
  %keq = load ptr, ptr %efp
  %tkc = load ptr, ptr %tkp_c
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_h = icmp eq i8 %vk, 1
  %v_is_t = icmp eq i8 %vk, 4
  %out = call i64 @up_gmap_new_custom(i8 %ks, i8 %vk, ptr %khash, ptr %keq)
  %has_tkc = icmp ne ptr %tkc, null
  br i1 %has_tkc, label %set_tkc, label %loop
set_tkc:
  call void @up_gmap_set_tag_kinds(i64 %out, ptr %tkc)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ 0, %set_tkc ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %ins, label %latch
ins:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %vb = load i64, ptr %vp
  br i1 %k_is_h, label %mark_kh, label %chk_vh
mark_kh:
  call void @up_mark_shared(i64 %kb)
  br label %chk_vh
chk_vh:
  br i1 %v_is_h, label %mark_h, label %chk_vt_c
mark_h:
  call void @up_mark_shared(i64 %vb)
  br label %do_set
chk_vt_c:
  br i1 %v_is_t, label %do_set_t, label %do_set
do_set_t:
  %vtp_c = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg_c = load i8, ptr %vtp_c
  %u0_c = insertvalue { i8, i64 } zeroinitializer, i8 %vtg_c, 0
  %u1_c = insertvalue { i8, i64 } %u0_c, i64 %vb, 1
  %ign_t = call i64 @up_gmap_set_tagged(i64 %out, i64 %kb, { i8, i64 } %u1_c)
  %vtg_nn = icmp sge i8 %vtg_c, 0
  %do_prom_c = and i1 %vtg_nn, %has_tkc
  br i1 %do_prom_c, label %prom_tc, label %latch
prom_tc:
  %osc_c = call i32 @up_handle_owner_scope(i64 %out)
  %vtg64_c = zext i8 %vtg_c to i64
  %tkbp_c = getelementptr i8, ptr %tkc, i64 %vtg64_c
  %tkb_c = load i8, ptr %tkbp_c
  %tkh_c1 = icmp eq i8 %tkb_c, 49
  %tkh_c4 = icmp uge i8 %tkb_c, 52
  %tkh_c = or i1 %tkh_c1, %tkh_c4
  br i1 %tkh_c, label %prom_tc_h, label %prom_tc_cs
prom_tc_h:
  %hnz_c = icmp ne i64 %vb, 0
  br i1 %hnz_c, label %prom_tc_h_do, label %latch
prom_tc_h_do:
  call void @up_mark_shared(i64 %vb)
  call void @up_promote(i64 %vb, i32 %osc_c)
  br label %latch
prom_tc_cs:
  %tks_c = icmp eq i8 %tkb_c, 50
  br i1 %tks_c, label %prom_tc_s, label %latch
prom_tc_s:
  %snz_c = icmp ne i64 %vb, 0
  br i1 %snz_c, label %prom_tc_s_do, label %latch
prom_tc_s_do:
  %sv_c = inttoptr i64 %vb to ptr
  call void @up_str_mark_shared(ptr %sv_c)
  call void @up_str_promote(ptr %sv_c, i32 %osc_c)
  br label %latch
do_set:
  %vtp_o = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg_o = load i8, ptr %vtp_o
  %ign = call i64 @up_gmap_set(i64 %out, i64 %kb, i64 %vb)
  %nz_vt_o = icmp ne i8 %vtg_o, 0
  br i1 %nz_vt_o, label %upd_vt_o, label %latch
upd_vt_o:
  %om_o = call ptr @up_deref(i64 %out, i32 2147483624, i32 0, i32 0)
  %oent_o = call ptr @up_gmap_find(ptr %om_o, i64 %kb)
  %ohit_o = icmp ne ptr %oent_o, null
  br i1 %ohit_o, label %set_vt_o, label %latch
set_vt_o:
  %ovtp_o = getelementptr %UpGMapEntry, ptr %oent_o, i32 0, i32 4
  store i8 %vtg_o, ptr %ovtp_o
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %out
}

define internal i64 @up_gmap_get_or(i64 %h, i64 %kbits, i64 %def_bits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_def, label %hit
hit:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %vk = load i8, ptr %vkp
  %vb = load i64, ptr %vp
  %is_s = icmp eq i8 %vk, 2
  br i1 %is_s, label %copy_s, label %ret_v
copy_s:
  %vb_go_null = icmp eq i64 %vb, 0
  br i1 %vb_go_null, label %ret_v, label %copy_s_nn
copy_s_nn:
  %sp = inttoptr i64 %vb to ptr
  %sl = call i64 @up_str_len_fast(ptr %sp)
  %cp = call ptr @up_str_copy_scope(ptr %sp, i64 %sl)
  %ci = ptrtoint ptr %cp to i64
  ret i64 %ci
ret_v:
  ret i64 %vb
ret_def:
  ret i64 %def_bits
}

; Order-independent structural hash for Map<K, V> (O(1) cached when frozen)
define internal i64 @up_gmap_hash(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %ret_cached, label %compute
ret_cached:
  %chp = getelementptr %UpGMap, ptr %m, i32 0, i32 7
  %ch = load i64, ptr %chp
  ret i64 %ch
compute:
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %lp = getelementptr %UpGMap, ptr %m, i32 0, i32 2
  %vkp = getelementptr %UpGMap, ptr %m, i32 0, i32 5
  %tkp_h = getelementptr %UpGMap, ptr %m, i32 0, i32 10
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %len = load i64, ptr %lp
  %vk = load i8, ptr %vkp
  %tk_h = load ptr, ptr %tkp_h
  %has_tk_h = icmp ne ptr %tk_h, null
  %v_is_s = icmp eq i8 %vk, 2
  %v_is_t = icmp eq i8 %vk, 4
  br label %loop
loop:
  %i = phi i64 [ 0, %compute ], [ %i_n, %latch ]
  %xsum = phi i64 [ 0, %compute ], [ %xsum_n, %latch ]
  %asum = phi i64 [ 0, %compute ], [ %asum_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %finish, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %mix, label %skip
mix:
  %hp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 2
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kh = load i64, ptr %hp
  %vb = load i64, ptr %vp
  br i1 %v_is_s, label %vh_s, label %vh_chk_t
vh_chk_t:
  br i1 %v_is_t, label %vh_t, label %vh_i
vh_t:
  %vtp_h = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg_h = load i8, ptr %vtp_h
  %vtg64_h = sext i8 %vtg_h to i64
  %vtg_neg_h = icmp slt i8 %vtg_h, 0
  br i1 %vtg_neg_h, label %vh_t_i, label %vh_t_ck
vh_t_ck:
  br i1 %has_tk_h, label %vh_t_lk, label %vh_t_i
vh_t_lk:
  %tkidx_h = zext i8 %vtg_h to i64
  %tkbp_h = getelementptr i8, ptr %tk_h, i64 %tkidx_h
  %tkb_h = load i8, ptr %tkbp_h
  %vths = call i64 @up_hash_tagged_val(i8 %tkb_h, i64 %vb)
  br label %vh_t_mix
vh_t_i:
  %vthi = call i64 @up_hash_i64(i64 %vb)
  br label %vh_t_mix
vh_t_mix:
  %vtp_pay = phi i64 [ %vths, %vh_t_lk ], [ %vthi, %vh_t_i ]
  %vtm0 = mul i64 %vtg64_h, 1099511628211
  %vht = xor i64 %vtm0, %vtp_pay
  br label %combine
vh_s:
  %vb_h_null = icmp eq i64 %vb, 0
  br i1 %vb_h_null, label %vh_s_null, label %vh_s_nn
vh_s_null:
  br label %combine
vh_s_nn:
  %vsp = inttoptr i64 %vb to ptr
  %vhs = call i64 @up_hash_str(ptr %vsp)
  br label %combine
vh_i:
  %vhi = call i64 @up_hash_i64(i64 %vb)
  br label %combine
combine:
  %vh = phi i64 [ 0, %vh_s_null ], [ %vhs, %vh_s_nn ], [ %vhi, %vh_i ], [ %vht, %vh_t_mix ]
  %km = mul i64 %kh, -7046029254386353131
  %px = xor i64 %km, %vh
  %pair_h = call i64 @up_hash_i64(i64 %px)
  %x_u = xor i64 %xsum, %pair_h
  %a_u = add i64 %asum, %pair_h
  br label %latch
skip:
  br label %latch
latch:
  %xsum_n = phi i64 [ %x_u, %combine ], [ %xsum, %skip ]
  %asum_n = phi i64 [ %a_u, %combine ], [ %asum, %skip ]
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %lh = call i64 @up_hash_i64(i64 %len)
  %m1 = xor i64 %xsum, %asum
  %m2 = xor i64 %m1, %lh
  %final = call i64 @up_hash_i64(i64 %m2)
  ret i64 %final
}

define internal i64 @up_gmap_freeze(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %already = icmp ne i8 %frz, 0
  br i1 %already, label %done, label %do_freeze
do_freeze:
  %hv = call i64 @up_gmap_hash(i64 %h)
  %chp = getelementptr %UpGMap, ptr %m, i32 0, i32 7
  store i64 %hv, ptr %chp
  store i8 1, ptr %fp
  br label %done
done:
  ret i64 %h
}

define internal i1 @up_gmap_is_frozen(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %r = icmp ne i8 %frz, 0
  ret i1 %r
}

; O(1) fast-path structural map equality:
; 1) same handle -> O(1) true
; 2) len differs -> O(1) false
; 3) both frozen & cached_hash differs -> O(1) false (zero bucket scan!)
; 4) lookup every entry from A in B and compare values
define internal i1 @up_gmap_eq(i64 %ha, i64 %hb) {
entry:
  %same = icmp eq i64 %ha, %hb
  br i1 %same, label %ret_t, label %chk_nil
chk_nil:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %anyz = or i1 %za, %zb
  br i1 %anyz, label %ret_f, label %deref
deref:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %lap = getelementptr %UpGMap, ptr %ma, i32 0, i32 2
  %lbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 2
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %chk_hash, label %ret_f
chk_hash:
  %fap = getelementptr %UpGMap, ptr %ma, i32 0, i32 6
  %fbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 6
  %fa = load i8, ptr %fap
  %fb = load i8, ptr %fbp
  %fa1 = icmp ne i8 %fa, 0
  %fb1 = icmp ne i8 %fb, 0
  %both_f = and i1 %fa1, %fb1
  br i1 %both_f, label %cmp_hash, label %scan
cmp_hash:
  %hap = getelementptr %UpGMap, ptr %ma, i32 0, i32 7
  %hbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 7
  %hva = load i64, ptr %hap
  %hvb = load i64, ptr %hbp
  %heq = icmp eq i64 %hva, %hvb
  br i1 %heq, label %scan, label %ret_f
scan:
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %vkp = getelementptr %UpGMap, ptr %ma, i32 0, i32 5
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %vk = load i8, ptr %vkp
  %v_is_s = icmp eq i8 %vk, 2
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret_t, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %lookup, label %latch
lookup:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %va = load i64, ptr %vp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %miss = icmp eq ptr %bent, null
  br i1 %miss, label %ret_f, label %cmp_v
cmp_v:
  %bvp = getelementptr %UpGMapEntry, ptr %bent, i32 0, i32 1
  %vb = load i64, ptr %bvp
  br i1 %v_is_s, label %cmp_s, label %cmp_i
cmp_s:
  %va_z = icmp eq i64 %va, 0
  %vb_z = icmp eq i64 %vb, 0
  %any_z = or i1 %va_z, %vb_z
  br i1 %any_z, label %cmp_s_null, label %cmp_s_nn
cmp_s_null:
  %both_z = icmp eq i64 %va, %vb
  br i1 %both_z, label %latch, label %ret_f
cmp_s_nn:
  %psa = inttoptr i64 %va to ptr
  %psb = inttoptr i64 %vb to ptr
  %sc = call i32 @up_str_cmp(ptr %psa, ptr %psb)
  %seq = icmp eq i32 %sc, 0
  br i1 %seq, label %latch, label %ret_f
cmp_i:
  %ieq = icmp eq i64 %va, %vb
  br i1 %ieq, label %latch, label %ret_f
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_gmap_merge_into(i64 %dst, i64 %src) {
entry:
  %md = call ptr @up_deref(i64 %dst, i32 2147483624, i32 0, i32 0)
  %dfp = getelementptr %UpGMap, ptr %md, i32 0, i32 6
  %dfrz = load i8, ptr %dfp
  %is_dfrz = icmp ne i8 %dfrz, 0
  br i1 %is_dfrz, label %frz_err, label %chk_src
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
chk_src:
  %zs = icmp eq i64 %src, 0
  %same = icmp eq i64 %dst, %src
  %skip = or i1 %zs, %same
  br i1 %skip, label %done, label %prep
prep:
  %ms = call ptr @up_deref(i64 %src, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %ms, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ms, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %ms, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %ms, i32 0, i32 5
  %stkp_m = getelementptr %UpGMap, ptr %ms, i32 0, i32 10
  %dtkp_m = getelementptr %UpGMap, ptr %md, i32 0, i32 10
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %stk_m0 = load ptr, ptr %stkp_m
  %dtk_m0 = load ptr, ptr %dtkp_m
  %stk_m_null = icmp eq ptr %stk_m0, null
  %tk_m = select i1 %stk_m_null, ptr %dtk_m0, ptr %stk_m0
  %has_tk_m = icmp ne ptr %tk_m, null
  %dsc_m = call i32 @up_handle_owner_scope(i64 %dst)
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_h = icmp eq i8 %vk, 1
  br label %loop
loop:
  %i = phi i64 [ 0, %prep ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %done, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %ins, label %latch
ins:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %vb = load i64, ptr %vp
  br i1 %k_is_h, label %mk_kh, label %chk_vh
mk_kh:
  call void @up_mark_shared(i64 %kb)
  br label %chk_vh
chk_vh:
  br i1 %v_is_h, label %mk_sh, label %do_set
mk_sh:
  call void @up_mark_shared(i64 %vb)
  br label %do_set
do_set:
  %vtp_m = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vt_m = load i8, ptr %vtp_m
  %ign = call i64 @up_gmap_set(i64 %dst, i64 %kb, i64 %vb)
  %is_vt_m = icmp eq i8 %vk, 4
  %nz_vt_m = icmp ne i8 %vt_m, 0
  %need_vt_m = or i1 %is_vt_m, %nz_vt_m
  br i1 %need_vt_m, label %upd_vt_m, label %latch
upd_vt_m:
  %dm_m = call ptr @up_deref(i64 %dst, i32 2147483624, i32 0, i32 0)
  %dent_m = call ptr @up_gmap_find(ptr %dm_m, i64 %kb)
  %dhit_m = icmp ne ptr %dent_m, null
  br i1 %dhit_m, label %set_vt_m, label %latch
set_vt_m:
  %dvtp_m = getelementptr %UpGMapEntry, ptr %dent_m, i32 0, i32 4
  store i8 %vt_m, ptr %dvtp_m
  %vt_nn_m = icmp sge i8 %vt_m, 0
  %prom_m0 = and i1 %is_vt_m, %has_tk_m
  %prom_m = and i1 %prom_m0, %vt_nn_m
  br i1 %prom_m, label %prom_tm, label %latch
prom_tm:
  %vt64_m = zext i8 %vt_m to i64
  %tkbp_m = getelementptr i8, ptr %tk_m, i64 %vt64_m
  %tkb_m = load i8, ptr %tkbp_m
  %tkh_m1 = icmp eq i8 %tkb_m, 49
  %tkh_m4 = icmp uge i8 %tkb_m, 52
  %tkh_m = or i1 %tkh_m1, %tkh_m4
  br i1 %tkh_m, label %prom_tm_h, label %prom_tm_cs
prom_tm_h:
  %hnz_m = icmp ne i64 %vb, 0
  br i1 %hnz_m, label %prom_tm_h_do, label %latch
prom_tm_h_do:
  call void @up_mark_shared(i64 %vb)
  call void @up_promote(i64 %vb, i32 %dsc_m)
  br label %latch
prom_tm_cs:
  %tks_m = icmp eq i8 %tkb_m, 50
  br i1 %tks_m, label %prom_tm_s, label %latch
prom_tm_s:
  %snz_m = icmp ne i64 %vb, 0
  br i1 %snz_m, label %prom_tm_s_do, label %latch
prom_tm_s_do:
  %sv_m = inttoptr i64 %vb to ptr
  call void @up_str_mark_shared(ptr %sv_m)
  call void @up_str_promote(ptr %sv_m, i32 %dsc_m)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %dst
}

define internal i64 @up_gmap_union(i64 %ha, i64 %hb) {
entry:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %ksp = getelementptr %UpGMap, ptr %ma, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %ma, i32 0, i32 5
  %hfp = getelementptr %UpGMap, ptr %ma, i32 0, i32 8
  %efp = getelementptr %UpGMap, ptr %ma, i32 0, i32 9
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %khash = load ptr, ptr %hfp
  %keq = load ptr, ptr %efp
  %out = call i64 @up_gmap_new_custom(i8 %ks, i8 %vk, ptr %khash, ptr %keq)
  %r1 = call i64 @up_gmap_merge_into(i64 %out, i64 %ha)
  %r2 = call i64 @up_gmap_merge_into(i64 %out, i64 %hb)
  ret i64 %out
}

define internal i64 @up_gmap_intersect(i64 %ha, i64 %hb) {
entry:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %ma, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %ma, i32 0, i32 5
  %hfp = getelementptr %UpGMap, ptr %ma, i32 0, i32 8
  %efp = getelementptr %UpGMap, ptr %ma, i32 0, i32 9
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %khash = load ptr, ptr %hfp
  %keq = load ptr, ptr %efp
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_h = icmp eq i8 %vk, 1
  %out = call i64 @up_gmap_new_custom(i8 %ks, i8 %vk, ptr %khash, ptr %keq)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %done, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %chk_b, label %latch
chk_b:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %vb = load i64, ptr %vp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %found = icmp ne ptr %bent, null
  br i1 %found, label %add_it, label %latch
add_it:
  br i1 %k_is_h, label %mk_kh, label %chk_vh
mk_kh:
  call void @up_mark_shared(i64 %kb)
  br label %chk_vh
chk_vh:
  br i1 %v_is_h, label %mk_sh, label %do_set
mk_sh:
  call void @up_mark_shared(i64 %vb)
  br label %do_set
do_set:
  %vtp_o = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg_o = load i8, ptr %vtp_o
  %ign = call i64 @up_gmap_set(i64 %out, i64 %kb, i64 %vb)
  %nz_vt_o = icmp ne i8 %vtg_o, 0
  br i1 %nz_vt_o, label %upd_vt_o, label %latch
upd_vt_o:
  %om_o = call ptr @up_deref(i64 %out, i32 2147483624, i32 0, i32 0)
  %oent_o = call ptr @up_gmap_find(ptr %om_o, i64 %kb)
  %ohit_o = icmp ne ptr %oent_o, null
  br i1 %ohit_o, label %set_vt_o, label %latch
set_vt_o:
  %ovtp_o = getelementptr %UpGMapEntry, ptr %oent_o, i32 0, i32 4
  store i8 %vtg_o, ptr %ovtp_o
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

define internal i64 @up_gmap_diff(i64 %ha, i64 %hb) {
entry:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %ksp = getelementptr %UpGMap, ptr %ma, i32 0, i32 4
  %vkp = getelementptr %UpGMap, ptr %ma, i32 0, i32 5
  %hfp = getelementptr %UpGMap, ptr %ma, i32 0, i32 8
  %efp = getelementptr %UpGMap, ptr %ma, i32 0, i32 9
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %ks = load i8, ptr %ksp
  %vk = load i8, ptr %vkp
  %khash = load ptr, ptr %hfp
  %keq = load ptr, ptr %efp
  %k_is_h = icmp eq i8 %ks, 2
  %v_is_h = icmp eq i8 %vk, 1
  %out = call i64 @up_gmap_new_custom(i8 %ks, i8 %vk, ptr %khash, ptr %keq)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %done, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %chk_b, label %latch
chk_b:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %vb = load i64, ptr %vp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %miss = icmp eq ptr %bent, null
  br i1 %miss, label %add_it, label %latch
add_it:
  br i1 %k_is_h, label %mk_kh, label %chk_vh
mk_kh:
  call void @up_mark_shared(i64 %kb)
  br label %chk_vh
chk_vh:
  br i1 %v_is_h, label %mk_sh, label %do_set
mk_sh:
  call void @up_mark_shared(i64 %vb)
  br label %do_set
do_set:
  %vtp_o = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vtg_o = load i8, ptr %vtp_o
  %ign = call i64 @up_gmap_set(i64 %out, i64 %kb, i64 %vb)
  %nz_vt_o = icmp ne i8 %vtg_o, 0
  br i1 %nz_vt_o, label %upd_vt_o, label %latch
upd_vt_o:
  %om_o = call ptr @up_deref(i64 %out, i32 2147483624, i32 0, i32 0)
  %oent_o = call ptr @up_gmap_find(ptr %om_o, i64 %kb)
  %ohit_o = icmp ne ptr %oent_o, null
  br i1 %ohit_o, label %set_vt_o, label %latch
set_vt_o:
  %ovtp_o = getelementptr %UpGMapEntry, ptr %oent_o, i32 0, i32 4
  store i8 %vtg_o, ptr %ovtp_o
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}


define internal i64 @up_gmap_set_tagged(i64 %h, i64 %kbits, { i8, i64 } %val) {
entry:
  %tg = extractvalue { i8, i64 } %val, 0
  %pay = extractvalue { i8, i64 } %val, 1
  %rh = call i64 @up_gmap_set(i64 %h, i64 %kbits, i64 %pay)
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %ok = icmp ne ptr %ent, null
  br i1 %ok, label %st, label %done
st:
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  store i8 %tg, ptr %tp
  br label %done
done:
  ret i64 %rh
}

define internal { i8, i64 } @up_gmap_get_tagged(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_nil, label %found
ret_nil:
  ret { i8, i64 } { i8 -1, i64 0 }
found:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vb = load i64, ptr %vp
  %tg = load i8, ptr %tp
  %u0 = insertvalue { i8, i64 } zeroinitializer, i8 %tg, 0
  %u1 = insertvalue { i8, i64 } %u0, i64 %vb, 1
  ret { i8, i64 } %u1
}

define internal { i8, i64 } @up_gmap_get_or_tagged(i64 %h, i64 %kbits, { i8, i64 } %def) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_def, label %found
ret_def:
  ret { i8, i64 } %def
found:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vb = load i64, ptr %vp
  %tg = load i8, ptr %tp
  %u0 = insertvalue { i8, i64 } zeroinitializer, i8 %tg, 0
  %u1 = insertvalue { i8, i64 } %u0, i64 %vb, 1
  ret { i8, i64 } %u1
}

define internal { i8, i64 } @up_gmap_take_tagged(i64 %h, i64 %kbits) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %fp = getelementptr %UpGMap, ptr %m, i32 0, i32 6
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %frz_err, label %cont
frz_err:
  call void @up_throw_code_msg(i64 -1, ptr @.gmap_err_frozen, i32 0, i32 0)
  unreachable
cont:
  %ent = call ptr @up_gmap_find(ptr %m, i64 %kbits)
  %miss = icmp eq ptr %ent, null
  br i1 %miss, label %ret_nil, label %found
ret_nil:
  ret { i8, i64 } { i8 -1, i64 0 }
found:
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %tg = load i8, ptr %tp
  %vb = call i64 @up_gmap_take(i64 %h, i64 %kbits)
  %u0 = insertvalue { i8, i64 } zeroinitializer, i8 %tg, 0
  %u1 = insertvalue { i8, i64 } %u0, i64 %vb, 1
  ret { i8, i64 } %u1
}

define internal i1 @up_gmap_is_subset(i64 %ha, i64 %hb) {
entry:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %lap = getelementptr %UpGMap, ptr %ma, i32 0, i32 2
  %lbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 2
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %too_big = icmp ugt i64 %la, %lb
  br i1 %too_big, label %ret_f, label %scan
scan:
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret_t, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %lookup, label %latch
lookup:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %kb = load i64, ptr %kp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %miss = icmp eq ptr %bent, null
  br i1 %miss, label %ret_f, label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_gmap_is_disjoint(i64 %ha, i64 %hb) {
entry:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret_t, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %lookup, label %latch
lookup:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %kb = load i64, ptr %kp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %hit = icmp ne ptr %bent, null
  br i1 %hit, label %ret_f, label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_gmap_values_tagged(i64 %h) {
entry:
  %m = call ptr @up_deref(i64 %h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %tkp_v = getelementptr %UpGMap, ptr %m, i32 0, i32 10
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %tkv = load ptr, ptr %tkp_v
  %has_tkv = icmp ne ptr %tkv, null
  %sc = call i32 @up_scope_current()
  br i1 %has_tkv, label %mk_tagged, label %mk_plain
mk_tagged:
  %out_t = call i64 @up_list_new_tagged(i32 %sc, i64 0, ptr %tkv, i32 0, i32 0)
  br label %loop_pre
mk_plain:
  %out_p = call i64 @up_list_new(i32 %sc, i64 0, i64 16, i8 0, i32 0, i32 0)
  br label %loop_pre
loop_pre:
  %out = phi i64 [ %out_t, %mk_tagged ], [ %out_p, %mk_plain ]
  br label %loop
loop:
  %i = phi i64 [ 0, %loop_pre ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %done, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %push_v, label %latch
push_v:
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %vb = load i64, ptr %vp
  %tg = load i8, ptr %tp
  %u0 = insertvalue { i8, i64 } zeroinitializer, i8 %tg, 0
  %u1 = insertvalue { i8, i64 } %u0, i64 %vb, 1
  %slot = call ptr @up_list_push_slot(i64 %out, i32 0, i32 0)
  %zm = call ptr @memset(ptr %slot, i32 0, i64 16)
  store { i8, i64 } %u1, ptr %slot
  %tg_nn = icmp sge i8 %tg, 0
  %do_pv = and i1 %has_tkv, %tg_nn
  br i1 %do_pv, label %prom_v, label %latch
prom_v:
  %tg64 = zext i8 %tg to i64
  %tkbp_v = getelementptr i8, ptr %tkv, i64 %tg64
  %tkb_v = load i8, ptr %tkbp_v
  %tkh_v1 = icmp eq i8 %tkb_v, 49
  %tkh_v4 = icmp uge i8 %tkb_v, 52
  %tkh_v = or i1 %tkh_v1, %tkh_v4
  br i1 %tkh_v, label %prom_v_h, label %prom_v_cs
prom_v_h:
  %hnz_v = icmp ne i64 %vb, 0
  br i1 %hnz_v, label %prom_v_h_do, label %latch
prom_v_h_do:
  call void @up_mark_shared(i64 %vb)
  call void @up_promote(i64 %vb, i32 %sc)
  br label %latch
prom_v_cs:
  %tks_v = icmp eq i8 %tkb_v, 50
  br i1 %tks_v, label %prom_v_s, label %latch
prom_v_s:
  %snz_v = icmp ne i64 %vb, 0
  br i1 %snz_v, label %prom_v_s_do, label %latch
prom_v_s_do:
  %sv_v = inttoptr i64 %vb to ptr
  call void @up_str_mark_shared(ptr %sv_v)
  call void @up_str_promote(ptr %sv_v, i32 %sc)
  br label %latch
latch:
  %i_n = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

define internal i1 @up_gmap_eq_cb(i64 %ha, i64 %hb, ptr %val_eq_fn) {
entry:
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %bothz = and i1 %za, %zb
  br i1 %bothz, label %ret_t, label %chk_null
chk_null:
  %zany = or i1 %za, %zb
  br i1 %zany, label %ret_f, label %deref
deref:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %lap = getelementptr %UpGMap, ptr %ma, i32 0, i32 2
  %lbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 2
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %scan, label %ret_f
scan:
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret_t, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %lookup, label %latch
lookup:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %va = load i64, ptr %vp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %miss = icmp eq ptr %bent, null
  br i1 %miss, label %ret_f, label %cmp_v
cmp_v:
  %bvp = getelementptr %UpGMapEntry, ptr %bent, i32 0, i32 1
  %vb = load i64, ptr %bvp
  %veq = call i1 %val_eq_fn(i64 %va, i64 %vb)
  br i1 %veq, label %latch, label %ret_f
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_gmap_eq_tagged_cb(i64 %ha, i64 %hb, ptr %val_eq_fn) {
entry:
  %pa = alloca { i8, i64 }, align 8
  %pb = alloca { i8, i64 }, align 8
  %za = icmp eq i64 %ha, 0
  %zb = icmp eq i64 %hb, 0
  %bothz = and i1 %za, %zb
  br i1 %bothz, label %ret_t, label %chk_null
chk_null:
  %zany = or i1 %za, %zb
  br i1 %zany, label %ret_f, label %deref
deref:
  %ma = call ptr @up_deref(i64 %ha, i32 2147483624, i32 0, i32 0)
  %mb = call ptr @up_deref(i64 %hb, i32 2147483624, i32 0, i32 0)
  %lap = getelementptr %UpGMap, ptr %ma, i32 0, i32 2
  %lbp = getelementptr %UpGMap, ptr %mb, i32 0, i32 2
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %scan, label %ret_f
scan:
  %ep = getelementptr %UpGMap, ptr %ma, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %ma, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  br label %loop
loop:
  %i = phi i64 [ 0, %scan ], [ %i_n, %latch ]
  %end = icmp uge i64 %i, %cap
  br i1 %end, label %ret_t, label %body
body:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %i
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %lookup, label %latch
lookup:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %tp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 4
  %kb = load i64, ptr %kp
  %va = load i64, ptr %vp
  %ta = load i8, ptr %tp
  %bent = call ptr @up_gmap_find(ptr %mb, i64 %kb)
  %miss = icmp eq ptr %bent, null
  br i1 %miss, label %ret_f, label %cmp_v
cmp_v:
  %bvp = getelementptr %UpGMapEntry, ptr %bent, i32 0, i32 1
  %btp = getelementptr %UpGMapEntry, ptr %bent, i32 0, i32 4
  %vb = load i64, ptr %bvp
  %tb = load i8, ptr %btp
  %ua0 = insertvalue { i8, i64 } zeroinitializer, i8 %ta, 0
  %ua1 = insertvalue { i8, i64 } %ua0, i64 %va, 1
  %ub0 = insertvalue { i8, i64 } zeroinitializer, i8 %tb, 0
  %ub1 = insertvalue { i8, i64 } %ub0, i64 %vb, 1
  store { i8, i64 } %ua1, ptr %pa
  store { i8, i64 } %ub1, ptr %pb
  %veq = call i1 %val_eq_fn(ptr %pa, ptr %pb)
  br i1 %veq, label %latch, label %ret_f
latch:
  %i_n = add i64 %i, 1
  br label %loop
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_val_eq_f64(i64 %a, i64 %b) {
entry:
  %fa = bitcast i64 %a to double
  %fb = bitcast i64 %b to double
  %eq = fcmp oeq double %fa, %fb
  ret i1 %eq
}
