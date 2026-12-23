declare double @llvm.pow.f64(double, double)
declare double @llvm.floor.f64(double)
declare double @llvm.exp.f64(double)
declare <4 x double> @llvm.fma.v4f64(<4 x double>, <4 x double>, <4 x double>)
declare <4 x double> @llvm.sqrt.v4f64(<4 x double>)
declare <4 x double> @llvm.fabs.v4f64(<4 x double>)

@.accel_err_dim   = private unnamed_addr constant [33 x i8] c"vector/matrix dimension mismatch\00", align 1
@.accel_err_empty = private unnamed_addr constant [24 x i8] c"reduction on empty list\00", align 1

; === Explicit Simd (<4 x double>) hardware register operations ===
define internal <4 x double> @up_simd_fma(<4 x double> %a, <4 x double> %b, <4 x double> %c) alwaysinline nounwind {
entry:
  %r = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %a, <4 x double> %b, <4 x double> %c)
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_load_ptr(i64 %p, i64 %elem_idx) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr double, ptr %base, i64 %elem_idx
  %v = load <4 x double>, ptr %ep, align 8
  ret <4 x double> %v
}

define internal void @up_simd_store_ptr(i64 %p, i64 %elem_idx, <4 x double> %v) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr double, ptr %base, i64 %elem_idx
  store <4 x double> %v, ptr %ep, align 8
  ret void
}

define internal <4 x double> @up_simd_load_list(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep = getelementptr double, ptr %d, i64 %idx
  %v = load <4 x double>, ptr %ep, align 8
  ret <4 x double> %v
}

define internal void @up_simd_store_list(i64 %h, i64 %idx, <4 x double> %v, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %p, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %err_frz, label %chk_b
err_frz:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_b:
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep = getelementptr double, ptr %d, i64 %idx
  store <4 x double> %v, ptr %ep, align 8
  ret void
}

define internal <4 x double> @up_simd_relu(<4 x double> %v) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <4 x double> %v, zeroinitializer
  %r = select <4 x i1> %cmp, <4 x double> %v, <4 x double> zeroinitializer
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_clamp(<4 x double> %v, double %lo, double %hi) alwaysinline nounwind {
entry:
  %vlo = call <4 x double> @up_simd_splat(double %lo)
  %vhi = call <4 x double> @up_simd_splat(double %hi)
  %c1 = fcmp olt <4 x double> %v, %vlo
  %t1 = select <4 x i1> %c1, <4 x double> %vlo, <4 x double> %v
  %c2 = fcmp ogt <4 x double> %t1, %vhi
  %r = select <4 x i1> %c2, <4 x double> %vhi, <4 x double> %t1
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_sqrt(<4 x double> %v) alwaysinline nounwind {
entry:
  %r = call <4 x double> @llvm.sqrt.v4f64(<4 x double> %v)
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_abs(<4 x double> %v) alwaysinline nounwind {
entry:
  %r = call <4 x double> @llvm.fabs.v4f64(<4 x double> %v)
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_max(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <4 x double> %a, %b
  %r = select <4 x i1> %cmp, <4 x double> %a, <4 x double> %b
  ret <4 x double> %r
}

define internal <4 x double> @up_simd_min(<4 x double> %a, <4 x double> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp olt <4 x double> %a, %b
  %r = select <4 x i1> %cmp, <4 x double> %a, <4 x double> %b
  ret <4 x double> %r
}

define internal double @up_simd_norm(<4 x double> %v) alwaysinline nounwind {
entry:
  %d = call double @up_simd_dot(<4 x double> %v, <4 x double> %v)
  %r = call double @llvm.sqrt.f64(double %d)
  ret double %r
}

define internal i64 @up_simd_sum_i64(<4 x i64> %v) alwaysinline nounwind {
entry:
  %e0 = extractelement <4 x i64> %v, i32 0
  %e1 = extractelement <4 x i64> %v, i32 1
  %e2 = extractelement <4 x i64> %v, i32 2
  %e3 = extractelement <4 x i64> %v, i32 3
  %s01 = add i64 %e0, %e1
  %s23 = add i64 %e2, %e3
  %r = add i64 %s01, %s23
  ret i64 %r
}

define internal <4 x i64> @up_simd_splat_i64(i64 %x) alwaysinline nounwind {
entry:
  %v0 = insertelement <4 x i64> undef, i64 %x, i32 0
  %v1 = insertelement <4 x i64> %v0, i64 %x, i32 1
  %v2 = insertelement <4 x i64> %v1, i64 %x, i32 2
  %v3 = insertelement <4 x i64> %v2, i64 %x, i32 3
  ret <4 x i64> %v3
}

; === 1D [float] 4-way Superscalar (16-wide) SIMD FMA dot product (u @ v and u.dot(v)) ===
; Uses 4 independent <4 x double> accumulators to break loop-carried FMA latency chains
; and saturate multiple superscalar execution ports in out-of-order CPUs.
define internal double @up_vec_dot_f64(i64 %ha, i64 %hb, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 %line, i32 %col)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %la = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %la, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 %line, i32 %col)
  unreachable
ok:
  %dap = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %dbp = getelementptr %UpList, ptr %pb, i32 0, i32 0
  %da = load ptr, ptr %dap
  %db = load ptr, ptr %dbp
  %v16_end = and i64 %la, -16
  %v4_end = and i64 %la, -4
  br label %ilp_loop
ilp_loop:
  %i16 = phi i64 [ 0, %ok ], [ %i16_n, %ilp_body ]
  %acc0 = phi <4 x double> [ zeroinitializer, %ok ], [ %acc0_n, %ilp_body ]
  %acc1 = phi <4 x double> [ zeroinitializer, %ok ], [ %acc1_n, %ilp_body ]
  %acc2 = phi <4 x double> [ zeroinitializer, %ok ], [ %acc2_n, %ilp_body ]
  %acc3 = phi <4 x double> [ zeroinitializer, %ok ], [ %acc3_n, %ilp_body ]
  %ilp_done = icmp uge i64 %i16, %v16_end
  br i1 %ilp_done, label %ilp_reduce, label %ilp_body
ilp_body:
  %i16_1 = add i64 %i16, 4
  %i16_2 = add i64 %i16, 8
  %i16_3 = add i64 %i16, 12
  %ap0 = getelementptr double, ptr %da, i64 %i16
  %bp0 = getelementptr double, ptr %db, i64 %i16
  %ap1 = getelementptr double, ptr %da, i64 %i16_1
  %bp1 = getelementptr double, ptr %db, i64 %i16_1
  %ap2 = getelementptr double, ptr %da, i64 %i16_2
  %bp2 = getelementptr double, ptr %db, i64 %i16_2
  %ap3 = getelementptr double, ptr %da, i64 %i16_3
  %bp3 = getelementptr double, ptr %db, i64 %i16_3
  %va0 = load <4 x double>, ptr %ap0, align 8
  %vb0 = load <4 x double>, ptr %bp0, align 8
  %va1 = load <4 x double>, ptr %ap1, align 8
  %vb1 = load <4 x double>, ptr %bp1, align 8
  %va2 = load <4 x double>, ptr %ap2, align 8
  %vb2 = load <4 x double>, ptr %bp2, align 8
  %va3 = load <4 x double>, ptr %ap3, align 8
  %vb3 = load <4 x double>, ptr %bp3, align 8
  %acc0_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va0, <4 x double> %vb0, <4 x double> %acc0)
  %acc1_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va1, <4 x double> %vb1, <4 x double> %acc1)
  %acc2_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va2, <4 x double> %vb2, <4 x double> %acc2)
  %acc3_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va3, <4 x double> %vb3, <4 x double> %acc3)
  %i16_n = add i64 %i16, 16
  br label %ilp_loop
ilp_reduce:
  %r01 = fadd fast <4 x double> %acc0, %acc1
  %r23 = fadd fast <4 x double> %acc2, %acc3
  %r0123 = fadd fast <4 x double> %r01, %r23
  br label %vloop
vloop:
  %vi = phi i64 [ %v16_end, %ilp_reduce ], [ %vi_n, %vbody ]
  %vacc = phi <4 x double> [ %r0123, %ilp_reduce ], [ %vacc_n, %vbody ]
  %vdone = icmp uge i64 %vi, %v4_end
  br i1 %vdone, label %hsum, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vacc_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va, <4 x double> %vb, <4 x double> %vacc)
  %vi_n = add i64 %vi, 4
  br label %vloop
hsum:
  %s0 = call double @up_simd_sum(<4 x double> %vacc)
  br label %tloop
tloop:
  %ti = phi i64 [ %v4_end, %hsum ], [ %ti_n, %tbody ]
  %acc = phi double [ %s0, %hsum ], [ %acc_n, %tbody ]
  %tdone = icmp uge i64 %ti, %la
  br i1 %tdone, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %p = fmul fast double %ta, %tb
  %acc_n = fadd fast double %acc, %p
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret double %acc
}

; === 1D [float] 4-way Superscalar (16-wide) SIMD sum ===
define internal double @up_vec_sum_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %dp = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %da = load ptr, ptr %dp
  %v16_end = and i64 %n, -16
  %v4_end = and i64 %n, -4
  br label %ilp_loop
ilp_loop:
  %i16 = phi i64 [ 0, %entry ], [ %i16_n, %ilp_body ]
  %a0 = phi <4 x double> [ zeroinitializer, %entry ], [ %a0_n, %ilp_body ]
  %a1 = phi <4 x double> [ zeroinitializer, %entry ], [ %a1_n, %ilp_body ]
  %a2 = phi <4 x double> [ zeroinitializer, %entry ], [ %a2_n, %ilp_body ]
  %a3 = phi <4 x double> [ zeroinitializer, %entry ], [ %a3_n, %ilp_body ]
  %d16 = icmp uge i64 %i16, %v16_end
  br i1 %d16, label %ilp_red, label %ilp_body
ilp_body:
  %o1 = add i64 %i16, 4
  %o2 = add i64 %i16, 8
  %o3 = add i64 %i16, 12
  %p0 = getelementptr double, ptr %da, i64 %i16
  %p1 = getelementptr double, ptr %da, i64 %o1
  %p2 = getelementptr double, ptr %da, i64 %o2
  %p3 = getelementptr double, ptr %da, i64 %o3
  %v0 = load <4 x double>, ptr %p0, align 8
  %v1 = load <4 x double>, ptr %p1, align 8
  %v2 = load <4 x double>, ptr %p2, align 8
  %v3 = load <4 x double>, ptr %p3, align 8
  %a0_n = fadd fast <4 x double> %a0, %v0
  %a1_n = fadd fast <4 x double> %a1, %v1
  %a2_n = fadd fast <4 x double> %a2, %v2
  %a3_n = fadd fast <4 x double> %a3, %v3
  %i16_n = add i64 %i16, 16
  br label %ilp_loop
ilp_red:
  %r01 = fadd fast <4 x double> %a0, %a1
  %r23 = fadd fast <4 x double> %a2, %a3
  %r0123 = fadd fast <4 x double> %r01, %r23
  br label %vloop
vloop:
  %vi = phi i64 [ %v16_end, %ilp_red ], [ %vi_n, %vbody ]
  %va = phi <4 x double> [ %r0123, %ilp_red ], [ %va_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4_end
  br i1 %vd, label %hsum, label %vbody
vbody:
  %vp = getelementptr double, ptr %da, i64 %vi
  %vv = load <4 x double>, ptr %vp, align 8
  %va_n = fadd fast <4 x double> %va, %vv
  %vi_n = add i64 %vi, 4
  br label %vloop
hsum:
  %s0 = call double @up_simd_sum(<4 x double> %va)
  br label %tloop
tloop:
  %ti = phi i64 [ %v4_end, %hsum ], [ %ti_n, %tbody ]
  %acc = phi double [ %s0, %hsum ], [ %acc_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tp = getelementptr double, ptr %da, i64 %ti
  %tv = load double, ptr %tp
  %acc_n = fadd fast double %acc, %tv
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret double %acc
}

define internal double @up_vec_min_f64(i64 %ha, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_fail(ptr @.accel_err_empty, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %da = load ptr, ptr %dp
  %first = load double, ptr %da
  %v4_end = and i64 %n, -4
  %vinit = call <4 x double> @up_simd_splat(double %first)
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vm = phi <4 x double> [ %vinit, %ok ], [ %vm_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4_end
  br i1 %vd, label %hred, label %vbody
vbody:
  %vp = getelementptr double, ptr %da, i64 %vi
  %vv = load <4 x double>, ptr %vp, align 8
  %cmp = fcmp olt <4 x double> %vv, %vm
  %vm_n = select <4 x i1> %cmp, <4 x double> %vv, <4 x double> %vm
  %vi_n = add i64 %vi, 4
  br label %vloop
hred:
  %e0 = extractelement <4 x double> %vm, i32 0
  %e1 = extractelement <4 x double> %vm, i32 1
  %e2 = extractelement <4 x double> %vm, i32 2
  %e3 = extractelement <4 x double> %vm, i32 3
  %c01 = fcmp olt double %e0, %e1
  %m01 = select i1 %c01, double %e0, double %e1
  %c23 = fcmp olt double %e2, %e3
  %m23 = select i1 %c23, double %e2, double %e3
  %c03 = fcmp olt double %m01, %m23
  %m0 = select i1 %c03, double %m01, double %m23
  br label %tloop
tloop:
  %ti = phi i64 [ %v4_end, %hred ], [ %ti_n, %tbody ]
  %cur = phi double [ %m0, %hred ], [ %cur_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tp = getelementptr double, ptr %da, i64 %ti
  %tv = load double, ptr %tp
  %lt = fcmp olt double %tv, %cur
  %cur_n = select i1 %lt, double %tv, double %cur
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret double %cur
}

define internal double @up_vec_max_f64(i64 %ha, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_fail(ptr @.accel_err_empty, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %da = load ptr, ptr %dp
  %first = load double, ptr %da
  %v4_end = and i64 %n, -4
  %vinit = call <4 x double> @up_simd_splat(double %first)
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vm = phi <4 x double> [ %vinit, %ok ], [ %vm_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4_end
  br i1 %vd, label %hred, label %vbody
vbody:
  %vp = getelementptr double, ptr %da, i64 %vi
  %vv = load <4 x double>, ptr %vp, align 8
  %cmp = fcmp ogt <4 x double> %vv, %vm
  %vm_n = select <4 x i1> %cmp, <4 x double> %vv, <4 x double> %vm
  %vi_n = add i64 %vi, 4
  br label %vloop
hred:
  %e0 = extractelement <4 x double> %vm, i32 0
  %e1 = extractelement <4 x double> %vm, i32 1
  %e2 = extractelement <4 x double> %vm, i32 2
  %e3 = extractelement <4 x double> %vm, i32 3
  %c01 = fcmp ogt double %e0, %e1
  %m01 = select i1 %c01, double %e0, double %e1
  %c23 = fcmp ogt double %e2, %e3
  %m23 = select i1 %c23, double %e2, double %e3
  %c03 = fcmp ogt double %m01, %m23
  %m0 = select i1 %c03, double %m01, double %m23
  br label %tloop
tloop:
  %ti = phi i64 [ %v4_end, %hred ], [ %ti_n, %tbody ]
  %cur = phi double [ %m0, %hred ], [ %cur_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tp = getelementptr double, ptr %da, i64 %ti
  %tv = load double, ptr %tp
  %gt = fcmp ogt double %tv, %cur
  %cur_n = select i1 %gt, double %tv, double %cur
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret double %cur
}

; === 1D [float] 4-wide SIMD elementwise arithmetic ===
define internal i64 @up_vec_add_f64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vr = fadd fast <4 x double> %va, %vb
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %tr = fadd fast double %ta, %tb
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_sub_f64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vr = fsub fast <4 x double> %va, %vb
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %tr = fsub fast double %ta, %tb
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_mul_f64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vr = fmul fast <4 x double> %va, %vb
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %tr = fmul fast double %ta, %tb
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_div_f64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vr = fdiv fast <4 x double> %va, %vb
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %tr = fdiv fast double %ta, %tb
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_scale_f64(i64 %ha, double %s) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %vs = call <4 x double> @up_simd_splat(double %s)
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr double, ptr %da, i64 %vi
  %dp = getelementptr double, ptr %do, i64 %vi
  %vv = load <4 x double>, ptr %sp, align 8
  %vr = fmul fast <4 x double> %vv, %vs
  store <4 x double> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr double, ptr %da, i64 %ti
  %tdp = getelementptr double, ptr %do, i64 %ti
  %tv = load double, ptr %tsp
  %tr = fmul fast double %tv, %s
  store double %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_fma_f64(i64 %ha, i64 %hb, i64 %hc) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %pc = call ptr @up_deref(i64 %hc, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %lcp = getelementptr %UpList, ptr %pc, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %lc = load i64, ptr %lcp
  %eq1 = icmp eq i64 %n, %lb
  %eq2 = icmp eq i64 %n, %lc
  %ok_d = and i1 %eq1, %eq2
  br i1 %ok_d, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %dc = load ptr, ptr %pc
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr double, ptr %da, i64 %vi
  %bp = getelementptr double, ptr %db, i64 %vi
  %cp = getelementptr double, ptr %dc, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %vc = load <4 x double>, ptr %cp, align 8
  %vr = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va, <4 x double> %vb, <4 x double> %vc)
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %tcp = getelementptr double, ptr %dc, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %tc = load double, ptr %tcp
  %tp = fmul fast double %ta, %tb
  %tr = fadd fast double %tp, %tc
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_abs_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr double, ptr %da, i64 %vi
  %dp = getelementptr double, ptr %do, i64 %vi
  %vv = load <4 x double>, ptr %sp, align 8
  %vr = call <4 x double> @llvm.fabs.v4f64(<4 x double> %vv)
  store <4 x double> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr double, ptr %da, i64 %ti
  %tdp = getelementptr double, ptr %do, i64 %ti
  %tv = load double, ptr %tsp
  %tr = call double @llvm.fabs.f64(double %tv)
  store double %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_sqrt_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr double, ptr %da, i64 %vi
  %dp = getelementptr double, ptr %do, i64 %vi
  %vv = load <4 x double>, ptr %sp, align 8
  %vr = call <4 x double> @llvm.sqrt.v4f64(<4 x double> %vv)
  store <4 x double> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr double, ptr %da, i64 %ti
  %tdp = getelementptr double, ptr %do, i64 %ti
  %tv = load double, ptr %tsp
  %tr = call double @llvm.sqrt.f64(double %tv)
  store double %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_clamp_f64(i64 %ha, double %lo, double %hi) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %vlo = call <4 x double> @up_simd_splat(double %lo)
  %vhi = call <4 x double> @up_simd_splat(double %hi)
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr double, ptr %da, i64 %vi
  %dp = getelementptr double, ptr %do, i64 %vi
  %vv = load <4 x double>, ptr %sp, align 8
  %c1 = fcmp olt <4 x double> %vv, %vlo
  %t1 = select <4 x i1> %c1, <4 x double> %vlo, <4 x double> %vv
  %c2 = fcmp ogt <4 x double> %t1, %vhi
  %vr = select <4 x i1> %c2, <4 x double> %vhi, <4 x double> %t1
  store <4 x double> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr double, ptr %da, i64 %ti
  %tdp = getelementptr double, ptr %do, i64 %ti
  %tv = load double, ptr %tsp
  %tc1 = fcmp olt double %tv, %lo
  %tt1 = select i1 %tc1, double %lo, double %tv
  %tc2 = fcmp ogt double %tt1, %hi
  %tr = select i1 %tc2, double %hi, double %tt1
  store double %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_relu_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr double, ptr %da, i64 %vi
  %dp = getelementptr double, ptr %do, i64 %vi
  %vv = load <4 x double>, ptr %sp, align 8
  %gt = fcmp ogt <4 x double> %vv, zeroinitializer
  %vr = select <4 x i1> %gt, <4 x double> %vv, <4 x double> zeroinitializer
  store <4 x double> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr double, ptr %da, i64 %ti
  %tdp = getelementptr double, ptr %do, i64 %ti
  %tv = load double, ptr %tsp
  %tgt = fcmp ogt double %tv, 0.0
  %tr = select i1 %tgt, double %tv, double 0.0
  store double %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_sigmoid_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ret, label %body
body:
  %sp = getelementptr double, ptr %da, i64 %i
  %dp = getelementptr double, ptr %do, i64 %i
  %v = load double, ptr %sp
  %nv = fneg double %v
  %e = call double @llvm.exp.f64(double %nv)
  %den = fadd double 1.0, %e
  %r = fdiv double 1.0, %den
  store double %r, ptr %dp
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_softmax_f64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %ret, label %find_max
find_max:
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %mx = call double @up_vec_max_f64(i64 %ha, i32 0, i32 0)
  br label %eloop
eloop:
  %ei = phi i64 [ 0, %find_max ], [ %ei_n, %ebody ]
  %sum = phi double [ 0.0, %find_max ], [ %sum_n, %ebody ]
  %edone = icmp uge i64 %ei, %n
  br i1 %edone, label %norm_init, label %ebody
ebody:
  %esp = getelementptr double, ptr %da, i64 %ei
  %edp = getelementptr double, ptr %do, i64 %ei
  %ev = load double, ptr %esp
  %sh = fsub double %ev, %mx
  %ex = call double @llvm.exp.f64(double %sh)
  store double %ex, ptr %edp
  %sum_n = fadd double %sum, %ex
  %ei_n = add i64 %ei, 1
  br label %eloop
norm_init:
  %inv = fdiv double 1.0, %sum
  br label %nloop
nloop:
  %ni = phi i64 [ 0, %norm_init ], [ %ni_n, %nbody ]
  %ndone = icmp uge i64 %ni, %n
  br i1 %ndone, label %ret, label %nbody
nbody:
  %ndp = getelementptr double, ptr %do, i64 %ni
  %nv = load double, ptr %ndp
  %nv2 = fmul double %nv, %inv
  store double %nv2, ptr %ndp
  %ni_n = add i64 %ni, 1
  br label %nloop
ret:
  ret i64 %out_h
}

define internal double @up_vec_norm_f64(i64 %ha) {
entry:
  %d = call double @up_vec_dot_f64(i64 %ha, i64 %ha, i32 0, i32 0)
  %r = call double @llvm.sqrt.f64(double %d)
  ret double %r
}

; === 1D [int] 4-way Superscalar (16-wide) SIMD kernels ===
define internal i64 @up_vec_sum_i64(i64 %ha) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %da = load ptr, ptr %pa
  %v16 = and i64 %n, -16
  %v4 = and i64 %n, -4
  br label %ilp_loop
ilp_loop:
  %i16 = phi i64 [ 0, %entry ], [ %i16_n, %ilp_body ]
  %a0 = phi <4 x i64> [ zeroinitializer, %entry ], [ %a0_n, %ilp_body ]
  %a1 = phi <4 x i64> [ zeroinitializer, %entry ], [ %a1_n, %ilp_body ]
  %a2 = phi <4 x i64> [ zeroinitializer, %entry ], [ %a2_n, %ilp_body ]
  %a3 = phi <4 x i64> [ zeroinitializer, %entry ], [ %a3_n, %ilp_body ]
  %d16 = icmp uge i64 %i16, %v16
  br i1 %d16, label %ilp_red, label %ilp_body
ilp_body:
  %o1 = add i64 %i16, 4
  %o2 = add i64 %i16, 8
  %o3 = add i64 %i16, 12
  %p0 = getelementptr i64, ptr %da, i64 %i16
  %p1 = getelementptr i64, ptr %da, i64 %o1
  %p2 = getelementptr i64, ptr %da, i64 %o2
  %p3 = getelementptr i64, ptr %da, i64 %o3
  %v0 = load <4 x i64>, ptr %p0, align 8
  %v1 = load <4 x i64>, ptr %p1, align 8
  %v2 = load <4 x i64>, ptr %p2, align 8
  %v3 = load <4 x i64>, ptr %p3, align 8
  %a0_n = add <4 x i64> %a0, %v0
  %a1_n = add <4 x i64> %a1, %v1
  %a2_n = add <4 x i64> %a2, %v2
  %a3_n = add <4 x i64> %a3, %v3
  %i16_n = add i64 %i16, 16
  br label %ilp_loop
ilp_red:
  %r01 = add <4 x i64> %a0, %a1
  %r23 = add <4 x i64> %a2, %a3
  %r0123 = add <4 x i64> %r01, %r23
  br label %vloop
vloop:
  %vi = phi i64 [ %v16, %ilp_red ], [ %vi_n, %vbody ]
  %va = phi <4 x i64> [ %r0123, %ilp_red ], [ %va_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %hsum, label %vbody
vbody:
  %vp = getelementptr i64, ptr %da, i64 %vi
  %vv = load <4 x i64>, ptr %vp, align 8
  %va_n = add <4 x i64> %va, %vv
  %vi_n = add i64 %vi, 4
  br label %vloop
hsum:
  %s0 = call i64 @up_simd_sum_i64(<4 x i64> %va)
  br label %tloop
tloop:
  %ti = phi i64 [ %v4, %hsum ], [ %ti_n, %tbody ]
  %acc = phi i64 [ %s0, %hsum ], [ %acc_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tp = getelementptr i64, ptr %da, i64 %ti
  %tv = load i64, ptr %tp
  %acc_n = add i64 %acc, %tv
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %acc
}

define internal i64 @up_vec_dot_i64(i64 %ha, i64 %hb, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 %line, i32 %col)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 %line, i32 %col)
  unreachable
ok:
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %v16 = and i64 %n, -16
  %v4 = and i64 %n, -4
  br label %ilp_loop
ilp_loop:
  %i16 = phi i64 [ 0, %ok ], [ %i16_n, %ilp_body ]
  %a0 = phi <4 x i64> [ zeroinitializer, %ok ], [ %a0_n, %ilp_body ]
  %a1 = phi <4 x i64> [ zeroinitializer, %ok ], [ %a1_n, %ilp_body ]
  %a2 = phi <4 x i64> [ zeroinitializer, %ok ], [ %a2_n, %ilp_body ]
  %a3 = phi <4 x i64> [ zeroinitializer, %ok ], [ %a3_n, %ilp_body ]
  %d16 = icmp uge i64 %i16, %v16
  br i1 %d16, label %ilp_red, label %ilp_body
ilp_body:
  %o1 = add i64 %i16, 4
  %o2 = add i64 %i16, 8
  %o3 = add i64 %i16, 12
  %ap0 = getelementptr i64, ptr %da, i64 %i16
  %bp0 = getelementptr i64, ptr %db, i64 %i16
  %ap1 = getelementptr i64, ptr %da, i64 %o1
  %bp1 = getelementptr i64, ptr %db, i64 %o1
  %ap2 = getelementptr i64, ptr %da, i64 %o2
  %bp2 = getelementptr i64, ptr %db, i64 %o2
  %ap3 = getelementptr i64, ptr %da, i64 %o3
  %bp3 = getelementptr i64, ptr %db, i64 %o3
  %va0 = load <4 x i64>, ptr %ap0, align 8
  %vb0 = load <4 x i64>, ptr %bp0, align 8
  %va1 = load <4 x i64>, ptr %ap1, align 8
  %vb1 = load <4 x i64>, ptr %bp1, align 8
  %va2 = load <4 x i64>, ptr %ap2, align 8
  %vb2 = load <4 x i64>, ptr %bp2, align 8
  %va3 = load <4 x i64>, ptr %ap3, align 8
  %vb3 = load <4 x i64>, ptr %bp3, align 8
  %m0 = mul <4 x i64> %va0, %vb0
  %m1 = mul <4 x i64> %va1, %vb1
  %m2 = mul <4 x i64> %va2, %vb2
  %m3 = mul <4 x i64> %va3, %vb3
  %a0_n = add <4 x i64> %a0, %m0
  %a1_n = add <4 x i64> %a1, %m1
  %a2_n = add <4 x i64> %a2, %m2
  %a3_n = add <4 x i64> %a3, %m3
  %i16_n = add i64 %i16, 16
  br label %ilp_loop
ilp_red:
  %r01 = add <4 x i64> %a0, %a1
  %r23 = add <4 x i64> %a2, %a3
  %r0123 = add <4 x i64> %r01, %r23
  br label %vloop
vloop:
  %vi = phi i64 [ %v16, %ilp_red ], [ %vi_n, %vbody ]
  %va = phi <4 x i64> [ %r0123, %ilp_red ], [ %va_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %hsum, label %vbody
vbody:
  %ap = getelementptr i64, ptr %da, i64 %vi
  %bp = getelementptr i64, ptr %db, i64 %vi
  %vva = load <4 x i64>, ptr %ap, align 8
  %vvb = load <4 x i64>, ptr %bp, align 8
  %vm = mul <4 x i64> %vva, %vvb
  %va_n = add <4 x i64> %va, %vm
  %vi_n = add i64 %vi, 4
  br label %vloop
hsum:
  %s0 = call i64 @up_simd_sum_i64(<4 x i64> %va)
  br label %tloop
tloop:
  %ti = phi i64 [ %v4, %hsum ], [ %ti_n, %tbody ]
  %acc = phi i64 [ %s0, %hsum ], [ %acc_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr i64, ptr %da, i64 %ti
  %tbp = getelementptr i64, ptr %db, i64 %ti
  %ta = load i64, ptr %tap
  %tb = load i64, ptr %tbp
  %tm = mul i64 %ta, %tb
  %acc_n = add i64 %acc, %tm
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %acc
}

define internal i64 @up_vec_add_i64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr i64, ptr %da, i64 %vi
  %bp = getelementptr i64, ptr %db, i64 %vi
  %op = getelementptr i64, ptr %do, i64 %vi
  %va = load <4 x i64>, ptr %ap, align 8
  %vb = load <4 x i64>, ptr %bp, align 8
  %vr = add <4 x i64> %va, %vb
  store <4 x i64> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr i64, ptr %da, i64 %ti
  %tbp = getelementptr i64, ptr %db, i64 %ti
  %top = getelementptr i64, ptr %do, i64 %ti
  %ta = load i64, ptr %tap
  %tb = load i64, ptr %tbp
  %tr = add i64 %ta, %tb
  store i64 %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_sub_i64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr i64, ptr %da, i64 %vi
  %bp = getelementptr i64, ptr %db, i64 %vi
  %op = getelementptr i64, ptr %do, i64 %vi
  %va = load <4 x i64>, ptr %ap, align 8
  %vb = load <4 x i64>, ptr %bp, align 8
  %vr = sub <4 x i64> %va, %vb
  store <4 x i64> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr i64, ptr %da, i64 %ti
  %tbp = getelementptr i64, ptr %db, i64 %ti
  %top = getelementptr i64, ptr %do, i64 %ti
  %ta = load i64, ptr %tap
  %tb = load i64, ptr %tbp
  %tr = sub i64 %ta, %tb
  store i64 %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_mul_i64(i64 %ha, i64 %hb) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %do = load ptr, ptr %po
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %ap = getelementptr i64, ptr %da, i64 %vi
  %bp = getelementptr i64, ptr %db, i64 %vi
  %op = getelementptr i64, ptr %do, i64 %vi
  %va = load <4 x i64>, ptr %ap, align 8
  %vb = load <4 x i64>, ptr %bp, align 8
  %vr = mul <4 x i64> %va, %vb
  store <4 x i64> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr i64, ptr %da, i64 %ti
  %tbp = getelementptr i64, ptr %db, i64 %ti
  %top = getelementptr i64, ptr %do, i64 %ti
  %ta = load i64, ptr %tap
  %tb = load i64, ptr %tbp
  %tr = mul i64 %ta, %tb
  store i64 %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_scale_i64(i64 %ha, i64 %s) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %da = load ptr, ptr %pa
  %do = load ptr, ptr %po
  %vs = call <4 x i64> @up_simd_splat_i64(i64 %s)
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %entry ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %sp = getelementptr i64, ptr %da, i64 %vi
  %dp = getelementptr i64, ptr %do, i64 %vi
  %vv = load <4 x i64>, ptr %sp, align 8
  %vr = mul <4 x i64> %vv, %vs
  store <4 x i64> %vr, ptr %dp, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tsp = getelementptr i64, ptr %da, i64 %ti
  %tdp = getelementptr i64, ptr %do, i64 %ti
  %tv = load i64, ptr %tsp
  %tr = mul i64 %tv, %s
  store i64 %tr, ptr %tdp
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}

define internal i64 @up_vec_min_i64(i64 %ha, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_fail(ptr @.accel_err_empty, i32 %line, i32 %col)
  unreachable
ok:
  %da = load ptr, ptr %pa
  %first = load i64, ptr %da
  br label %loop
loop:
  %i = phi i64 [ 1, %ok ], [ %i_n, %body ]
  %cur = phi i64 [ %first, %ok ], [ %cur_n, %body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ret, label %body
body:
  %p = getelementptr i64, ptr %da, i64 %i
  %v = load i64, ptr %p
  %lt = icmp slt i64 %v, %cur
  %cur_n = select i1 %lt, i64 %v, i64 %cur
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %cur
}

define internal i64 @up_vec_max_i64(i64 %ha, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %n = load i64, ptr %lp
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %err, label %ok
err:
  call void @up_fail(ptr @.accel_err_empty, i32 %line, i32 %col)
  unreachable
ok:
  %da = load ptr, ptr %pa
  %first = load i64, ptr %da
  br label %loop
loop:
  %i = phi i64 [ 1, %ok ], [ %i_n, %body ]
  %cur = phi i64 [ %first, %ok ], [ %cur_n, %body ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %ret, label %body
body:
  %p = getelementptr i64, ptr %da, i64 %i
  %v = load i64, ptr %p
  %gt = icmp sgt i64 %v, %cur
  %cur_n = select i1 %gt, i64 %v, i64 %cur
  %i_n = add i64 %i, 1
  br label %loop
ret:
  ret i64 %cur
}

; === 2D [[float]] SIMD-vectorized matrix multiplication (A @ B) ===
define internal i64 @up_matmul_f64(i64 %ha, i64 %hb, i32 %line, i32 %col) {
entry:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 %line, i32 %col)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 %line, i32 %col)
  %mp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %kp_b = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %m = load i64, ptr %mp
  %kb = load i64, ptr %kp_b
  %z1 = icmp eq i64 %m, 0
  %z2 = icmp eq i64 %kb, 0
  %z = or i1 %z1, %z2
  br i1 %z, label %dim_err, label %chk_dims
dim_err:
  call void @up_throw_code_msg(i64 -1, ptr @.accel_err_dim, i32 %line, i32 %col)
  unreachable
chk_dims:
  %a_rows = load ptr, ptr %pa
  %b_rows = load ptr, ptr %pb
  %a0_h = load i64, ptr %a_rows
  %b0_h = load i64, ptr %b_rows
  %a0 = call ptr @up_deref(i64 %a0_h, i32 2147483647, i32 %line, i32 %col)
  %b0 = call ptr @up_deref(i64 %b0_h, i32 2147483647, i32 %line, i32 %col)
  %ka_p = getelementptr %UpList, ptr %a0, i32 0, i32 1
  %n_p = getelementptr %UpList, ptr %b0, i32 0, i32 1
  %ka = load i64, ptr %ka_p
  %n = load i64, ptr %n_p
  %k_ok = icmp eq i64 %ka, %kb
  br i1 %k_ok, label %chk_a_rows, label %dim_err
chk_a_rows:
  %va_i = phi i64 [ 1, %chk_dims ], [ %va_next, %chk_a_next ]
  %va_done = icmp uge i64 %va_i, %m
  br i1 %va_done, label %chk_b_rows, label %chk_a_body
chk_a_body:
  %va_ep = getelementptr i64, ptr %a_rows, i64 %va_i
  %va_h = load i64, ptr %va_ep
  %va_p = call ptr @up_deref(i64 %va_h, i32 2147483647, i32 %line, i32 %col)
  %va_lp = getelementptr %UpList, ptr %va_p, i32 0, i32 1
  %va_len = load i64, ptr %va_lp
  %va_ok = icmp eq i64 %va_len, %ka
  br i1 %va_ok, label %chk_a_next, label %dim_err
chk_a_next:
  %va_next = add i64 %va_i, 1
  br label %chk_a_rows
chk_b_rows:
  %vb_i = phi i64 [ 1, %chk_a_rows ], [ %vb_next, %chk_b_next ]
  %vb_done = icmp uge i64 %vb_i, %kb
  br i1 %vb_done, label %alloc_out, label %chk_b_body
chk_b_body:
  %vbr_ep = getelementptr i64, ptr %b_rows, i64 %vb_i
  %vbr_h = load i64, ptr %vbr_ep
  %vbr_p = call ptr @up_deref(i64 %vbr_h, i32 2147483647, i32 %line, i32 %col)
  %vbr_lp = getelementptr %UpList, ptr %vbr_p, i32 0, i32 1
  %vbr_len = load i64, ptr %vbr_lp
  %vbr_ok = icmp eq i64 %vbr_len, %n
  br i1 %vbr_ok, label %chk_b_next, label %dim_err
chk_b_next:
  %vb_next = add i64 %vb_i, 1
  br label %chk_b_rows
alloc_out:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %m, i64 8, i8 1, i32 %line, i32 %col)
  %out_p = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 %line, i32 %col)
  %out_rows = load ptr, ptr %out_p
  %n4 = and i64 %n, -4
  br label %iloop
iloop:
  %i = phi i64 [ 0, %alloc_out ], [ %i_n, %ilatch ]
  %idone = icmp uge i64 %i, %m
  br i1 %idone, label %ret, label %ibody
ibody:
  %row_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 %line, i32 %col)
  %or_ep = getelementptr i64, ptr %out_rows, i64 %i
  store i64 %row_h, ptr %or_ep
  %row_p = call ptr @up_deref(i64 %row_h, i32 2147483647, i32 %line, i32 %col)
  %row_d = load ptr, ptr %row_p
  %ar_ep = getelementptr i64, ptr %a_rows, i64 %i
  %ar_h = load i64, ptr %ar_ep
  %ar_p = call ptr @up_deref(i64 %ar_h, i32 2147483647, i32 %line, i32 %col)
  %ar_d = load ptr, ptr %ar_p
  br label %kloop
kloop:
  %k = phi i64 [ 0, %ibody ], [ %k_n, %klatch ]
  %kdone = icmp uge i64 %k, %ka
  br i1 %kdone, label %ilatch, label %kbody
kbody:
  %aik_p = getelementptr double, ptr %ar_d, i64 %k
  %aik = load double, ptr %aik_p
  %vaik = call <4 x double> @up_simd_splat(double %aik)
  %br_ep = getelementptr i64, ptr %b_rows, i64 %k
  %br_h = load i64, ptr %br_ep
  %br_p = call ptr @up_deref(i64 %br_h, i32 2147483647, i32 %line, i32 %col)
  %br_d = load ptr, ptr %br_p
  br label %vjloop
vjloop:
  %vj = phi i64 [ 0, %kbody ], [ %vj_n, %vjbody ]
  %vjdone = icmp uge i64 %vj, %n4
  br i1 %vjdone, label %jloop, label %vjbody
vjbody:
  %vb_p = getelementptr double, ptr %br_d, i64 %vj
  %vc_p = getelementptr double, ptr %row_d, i64 %vj
  %vb = load <4 x double>, ptr %vb_p, align 8
  %vc = load <4 x double>, ptr %vc_p, align 8
  %vc_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %vaik, <4 x double> %vb, <4 x double> %vc)
  store <4 x double> %vc_n, ptr %vc_p, align 8
  %vj_n = add i64 %vj, 4
  br label %vjloop
jloop:
  %j = phi i64 [ %n4, %vjloop ], [ %j_n, %jbody ]
  %jdone = icmp uge i64 %j, %n
  br i1 %jdone, label %klatch, label %jbody
jbody:
  %bkj_p = getelementptr double, ptr %br_d, i64 %j
  %bkj = load double, ptr %bkj_p
  %cij_p = getelementptr double, ptr %row_d, i64 %j
  %cij = load double, ptr %cij_p
  %prod = fmul fast double %aik, %bkj
  %cij_n = fadd fast double %cij, %prod
  store double %cij_n, ptr %cij_p
  %j_n = add i64 %j, 1
  br label %jloop
klatch:
  %k_n = add i64 %k, 1
  br label %kloop
ilatch:
  %i_n = add i64 %i, 1
  br label %iloop
ret:
  ret i64 %out_h
}

; === Explicit Superscalar ILP & Vector Control (Accel built-in module) ===
define internal i64 @up_accel_simd_lanes() alwaysinline nounwind {
entry:
  ret i64 4
}

define internal i64 @up_accel_ilp_width() alwaysinline nounwind {
entry:
  ret i64 16
}

; Accel.dot_ilp(a, b, accumulators): explicit superscalar accumulator unroll control (1, 2, or 4)
define internal double @up_accel_dot_ilp(i64 %ha, i64 %hb, i64 %ways) {
entry:
  %use4 = icmp sge i64 %ways, 4
  br i1 %use4, label %way4, label %chk2
way4:
  %r4 = call double @up_vec_dot_f64(i64 %ha, i64 %hb, i32 0, i32 0)
  ret double %r4
chk2:
  %pa = call ptr @up_deref(i64 %ha, i32 2147483647, i32 0, i32 0)
  %pb = call ptr @up_deref(i64 %hb, i32 2147483647, i32 0, i32 0)
  %lap = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %lbp = getelementptr %UpList, ptr %pb, i32 0, i32 1
  %n = load i64, ptr %lap
  %lb = load i64, ptr %lbp
  %eq = icmp eq i64 %n, %lb
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %da = load ptr, ptr %pa
  %db = load ptr, ptr %pb
  %use2 = icmp sge i64 %ways, 2
  br i1 %use2, label %way2_init, label %way1_init
way2_init:
  %v8 = and i64 %n, -8
  br label %w2_loop
w2_loop:
  %i8 = phi i64 [ 0, %way2_init ], [ %i8_n, %w2_body ]
  %c0 = phi <4 x double> [ zeroinitializer, %way2_init ], [ %c0_n, %w2_body ]
  %c1 = phi <4 x double> [ zeroinitializer, %way2_init ], [ %c1_n, %w2_body ]
  %d8 = icmp uge i64 %i8, %v8
  br i1 %d8, label %w2_red, label %w2_body
w2_body:
  %i8_1 = add i64 %i8, 4
  %ap0 = getelementptr double, ptr %da, i64 %i8
  %bp0 = getelementptr double, ptr %db, i64 %i8
  %ap1 = getelementptr double, ptr %da, i64 %i8_1
  %bp1 = getelementptr double, ptr %db, i64 %i8_1
  %va0 = load <4 x double>, ptr %ap0, align 8
  %vb0 = load <4 x double>, ptr %bp0, align 8
  %va1 = load <4 x double>, ptr %ap1, align 8
  %vb1 = load <4 x double>, ptr %bp1, align 8
  %c0_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va0, <4 x double> %vb0, <4 x double> %c0)
  %c1_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va1, <4 x double> %vb1, <4 x double> %c1)
  %i8_n = add i64 %i8, 8
  br label %w2_loop
w2_red:
  %c01 = fadd fast <4 x double> %c0, %c1
  %s2 = call double @up_simd_sum(<4 x double> %c01)
  br label %tail_init
way1_init:
  %v4 = and i64 %n, -4
  br label %w1_loop
w1_loop:
  %i4 = phi i64 [ 0, %way1_init ], [ %i4_n, %w1_body ]
  %a0 = phi <4 x double> [ zeroinitializer, %way1_init ], [ %a0_n, %w1_body ]
  %d4 = icmp uge i64 %i4, %v4
  br i1 %d4, label %w1_red, label %w1_body
w1_body:
  %ap = getelementptr double, ptr %da, i64 %i4
  %bp = getelementptr double, ptr %db, i64 %i4
  %va = load <4 x double>, ptr %ap, align 8
  %vb = load <4 x double>, ptr %bp, align 8
  %a0_n = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va, <4 x double> %vb, <4 x double> %a0)
  %i4_n = add i64 %i4, 4
  br label %w1_loop
w1_red:
  %s1 = call double @up_simd_sum(<4 x double> %a0)
  br label %tail_init
tail_init:
  %tstart = phi i64 [ %v8, %w2_red ], [ %v4, %w1_red ]
  %sinit = phi double [ %s2, %w2_red ], [ %s1, %w1_red ]
  br label %tloop
tloop:
  %ti = phi i64 [ %tstart, %tail_init ], [ %ti_n, %tbody ]
  %acc = phi double [ %sinit, %tail_init ], [ %acc_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %tap = getelementptr double, ptr %da, i64 %ti
  %tbp = getelementptr double, ptr %db, i64 %ti
  %ta = load double, ptr %tap
  %tb = load double, ptr %tbp
  %p = fmul fast double %ta, %tb
  %acc_n = fadd fast double %acc, %p
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret double %acc
}

define internal i64 @up_accel_axpy(double %alpha, i64 %hx, i64 %hy) {
entry:
  %px = call ptr @up_deref(i64 %hx, i32 2147483647, i32 0, i32 0)
  %py = call ptr @up_deref(i64 %hy, i32 2147483647, i32 0, i32 0)
  %lxp = getelementptr %UpList, ptr %px, i32 0, i32 1
  %lyp = getelementptr %UpList, ptr %py, i32 0, i32 1
  %n = load i64, ptr %lxp
  %ly = load i64, ptr %lyp
  %eq = icmp eq i64 %n, %ly
  br i1 %eq, label %ok, label %dim_err
dim_err:
  call void @up_fail(ptr @.accel_err_dim, i32 0, i32 0)
  unreachable
ok:
  %sc = call i32 @up_scope_current()
  %out_h = call i64 @up_list_new(i32 %sc, i64 %n, i64 8, i8 0, i32 0, i32 0)
  %po = call ptr @up_deref(i64 %out_h, i32 2147483647, i32 0, i32 0)
  %dx = load ptr, ptr %px
  %dy = load ptr, ptr %py
  %do = load ptr, ptr %po
  %va = call <4 x double> @up_simd_splat(double %alpha)
  %v4 = and i64 %n, -4
  br label %vloop
vloop:
  %vi = phi i64 [ 0, %ok ], [ %vi_n, %vbody ]
  %vd = icmp uge i64 %vi, %v4
  br i1 %vd, label %tloop, label %vbody
vbody:
  %xp = getelementptr double, ptr %dx, i64 %vi
  %yp = getelementptr double, ptr %dy, i64 %vi
  %op = getelementptr double, ptr %do, i64 %vi
  %vx = load <4 x double>, ptr %xp, align 8
  %vy = load <4 x double>, ptr %yp, align 8
  %vr = call fast <4 x double> @llvm.fma.v4f64(<4 x double> %va, <4 x double> %vx, <4 x double> %vy)
  store <4 x double> %vr, ptr %op, align 8
  %vi_n = add i64 %vi, 4
  br label %vloop
tloop:
  %ti = phi i64 [ %v4, %vloop ], [ %ti_n, %tbody ]
  %td = icmp uge i64 %ti, %n
  br i1 %td, label %ret, label %tbody
tbody:
  %txp = getelementptr double, ptr %dx, i64 %ti
  %typ = getelementptr double, ptr %dy, i64 %ti
  %top = getelementptr double, ptr %do, i64 %ti
  %tx = load double, ptr %txp
  %ty = load double, ptr %typ
  %tp = fmul fast double %alpha, %tx
  %tr = fadd fast double %tp, %ty
  store double %tr, ptr %top
  %ti_n = add i64 %ti, 1
  br label %tloop
ret:
  ret i64 %out_h
}


; === v0.4.0 Extended Portable SIMD Vector Lanes: Simd<f32, 8>, Simd<f32, 4>, Simd<i32, 4>, Simd<i64, 4> ===
declare <8 x float> @llvm.fma.v8f32(<8 x float>, <8 x float>, <8 x float>)
declare <8 x float> @llvm.sqrt.v8f32(<8 x float>)
declare <8 x float> @llvm.fabs.v8f32(<8 x float>)
declare <4 x float> @llvm.fma.v4f32(<4 x float>, <4 x float>, <4 x float>)
declare <4 x float> @llvm.sqrt.v4f32(<4 x float>)
declare <4 x float> @llvm.fabs.v4f32(<4 x float>)

; --- Simd<f32, 8> (<8 x float>) ---
define internal <8 x float> @up_simd_f32x8_splat(double %x) alwaysinline nounwind {
entry:
  %f = fptrunc double %x to float
  %v0 = insertelement <8 x float> undef, float %f, i32 0
  %r = shufflevector <8 x float> %v0, <8 x float> undef, <8 x i32> zeroinitializer
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_add(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %r = fadd fast <8 x float> %a, %b
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_sub(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %r = fsub fast <8 x float> %a, %b
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_mul(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %r = fmul fast <8 x float> %a, %b
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_div(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %r = fdiv fast <8 x float> %a, %b
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_scale(<8 x float> %a, double %s) alwaysinline nounwind {
entry:
  %vs = call <8 x float> @up_simd_f32x8_splat(double %s)
  %r = fmul fast <8 x float> %a, %vs
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_fma(<8 x float> %a, <8 x float> %b, <8 x float> %c) alwaysinline nounwind {
entry:
  %r = call fast <8 x float> @llvm.fma.v8f32(<8 x float> %a, <8 x float> %b, <8 x float> %c)
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_relu(<8 x float> %v) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <8 x float> %v, zeroinitializer
  %r = select <8 x i1> %cmp, <8 x float> %v, <8 x float> zeroinitializer
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_clamp(<8 x float> %v, double %lo, double %hi) alwaysinline nounwind {
entry:
  %vlo = call <8 x float> @up_simd_f32x8_splat(double %lo)
  %vhi = call <8 x float> @up_simd_f32x8_splat(double %hi)
  %c1 = fcmp olt <8 x float> %v, %vlo
  %t1 = select <8 x i1> %c1, <8 x float> %vlo, <8 x float> %v
  %c2 = fcmp ogt <8 x float> %t1, %vhi
  %r = select <8 x i1> %c2, <8 x float> %vhi, <8 x float> %t1
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_sqrt(<8 x float> %v) alwaysinline nounwind {
entry:
  %r = call <8 x float> @llvm.sqrt.v8f32(<8 x float> %v)
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_abs(<8 x float> %v) alwaysinline nounwind {
entry:
  %r = call <8 x float> @llvm.fabs.v8f32(<8 x float> %v)
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_max(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <8 x float> %a, %b
  %r = select <8 x i1> %cmp, <8 x float> %a, <8 x float> %b
  ret <8 x float> %r
}

define internal <8 x float> @up_simd_f32x8_min(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp olt <8 x float> %a, %b
  %r = select <8 x i1> %cmp, <8 x float> %a, <8 x float> %b
  ret <8 x float> %r
}

define internal double @up_simd_f32x8_sum(<8 x float> %v) alwaysinline nounwind {
entry:
  %e0 = extractelement <8 x float> %v, i32 0
  %e1 = extractelement <8 x float> %v, i32 1
  %e2 = extractelement <8 x float> %v, i32 2
  %e3 = extractelement <8 x float> %v, i32 3
  %e4 = extractelement <8 x float> %v, i32 4
  %e5 = extractelement <8 x float> %v, i32 5
  %e6 = extractelement <8 x float> %v, i32 6
  %e7 = extractelement <8 x float> %v, i32 7
  %s01 = fadd fast float %e0, %e1
  %s23 = fadd fast float %e2, %e3
  %s45 = fadd fast float %e4, %e5
  %s67 = fadd fast float %e6, %e7
  %s03 = fadd fast float %s01, %s23
  %s47 = fadd fast float %s45, %s67
  %tot = fadd fast float %s03, %s47
  %d = fpext float %tot to double
  ret double %d
}

define internal double @up_simd_f32x8_dot(<8 x float> %a, <8 x float> %b) alwaysinline nounwind {
entry:
  %p = fmul fast <8 x float> %a, %b
  %r = call double @up_simd_f32x8_sum(<8 x float> %p)
  ret double %r
}

define internal double @up_simd_f32x8_norm(<8 x float> %v) alwaysinline nounwind {
entry:
  %d = call double @up_simd_f32x8_dot(<8 x float> %v, <8 x float> %v)
  %r = call double @llvm.sqrt.f64(double %d)
  ret double %r
}

define internal double @up_simd_f32x8_lane(<8 x float> %v, i64 %idx) alwaysinline nounwind {
entry:
  %i32 = trunc i64 %idx to i32
  %m = and i32 %i32, 7
  %f = extractelement <8 x float> %v, i32 %m
  %d = fpext float %f to double
  ret double %d
}

define internal <8 x float> @up_simd_f32x8_load_ptr(i64 %p, i64 %elem_idx) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr float, ptr %base, i64 %elem_idx
  %v = load <8 x float>, ptr %ep, align 4
  ret <8 x float> %v
}

define internal void @up_simd_f32x8_store_ptr(i64 %p, i64 %elem_idx, <8 x float> %v) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr float, ptr %base, i64 %elem_idx
  store <8 x float> %v, ptr %ep, align 4
  ret void
}

define internal <8 x float> @up_simd_f32x8_load_list(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 8
  %max_i = sub i64 %n, 8
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr double, ptr %d, i64 %idx
  %vd = load <8 x double>, ptr %ep0, align 8
  %vf = fptrunc <8 x double> %vd to <8 x float>
  ret <8 x float> %vf
}

define internal void @up_simd_f32x8_store_list(i64 %h, i64 %idx, <8 x float> %v, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %p, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %err_frz, label %chk_b
err_frz:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_b:
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 8
  %max_i = sub i64 %n, 8
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr double, ptr %d, i64 %idx
  %vd = fpext <8 x float> %v to <8 x double>
  store <8 x double> %vd, ptr %ep0, align 8
  ret void
}

; --- Simd<f32, 4> (<4 x float>) ---
define internal <4 x float> @up_simd_f32x4_splat(double %x) alwaysinline nounwind {
entry:
  %f = fptrunc double %x to float
  %v0 = insertelement <4 x float> undef, float %f, i32 0
  %r = shufflevector <4 x float> %v0, <4 x float> undef, <4 x i32> zeroinitializer
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_add(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %r = fadd fast <4 x float> %a, %b
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_sub(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %r = fsub fast <4 x float> %a, %b
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_mul(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %r = fmul fast <4 x float> %a, %b
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_div(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %r = fdiv fast <4 x float> %a, %b
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_scale(<4 x float> %a, double %s) alwaysinline nounwind {
entry:
  %vs = call <4 x float> @up_simd_f32x4_splat(double %s)
  %r = fmul fast <4 x float> %a, %vs
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_fma(<4 x float> %a, <4 x float> %b, <4 x float> %c) alwaysinline nounwind {
entry:
  %r = call fast <4 x float> @llvm.fma.v4f32(<4 x float> %a, <4 x float> %b, <4 x float> %c)
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_relu(<4 x float> %v) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <4 x float> %v, zeroinitializer
  %r = select <4 x i1> %cmp, <4 x float> %v, <4 x float> zeroinitializer
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_clamp(<4 x float> %v, double %lo, double %hi) alwaysinline nounwind {
entry:
  %vlo = call <4 x float> @up_simd_f32x4_splat(double %lo)
  %vhi = call <4 x float> @up_simd_f32x4_splat(double %hi)
  %c1 = fcmp olt <4 x float> %v, %vlo
  %t1 = select <4 x i1> %c1, <4 x float> %vlo, <4 x float> %v
  %c2 = fcmp ogt <4 x float> %t1, %vhi
  %r = select <4 x i1> %c2, <4 x float> %vhi, <4 x float> %t1
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_sqrt(<4 x float> %v) alwaysinline nounwind {
entry:
  %r = call <4 x float> @llvm.sqrt.v4f32(<4 x float> %v)
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_abs(<4 x float> %v) alwaysinline nounwind {
entry:
  %r = call <4 x float> @llvm.fabs.v4f32(<4 x float> %v)
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_max(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp ogt <4 x float> %a, %b
  %r = select <4 x i1> %cmp, <4 x float> %a, <4 x float> %b
  ret <4 x float> %r
}

define internal <4 x float> @up_simd_f32x4_min(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %cmp = fcmp olt <4 x float> %a, %b
  %r = select <4 x i1> %cmp, <4 x float> %a, <4 x float> %b
  ret <4 x float> %r
}

define internal double @up_simd_f32x4_sum(<4 x float> %v) alwaysinline nounwind {
entry:
  %e0 = extractelement <4 x float> %v, i32 0
  %e1 = extractelement <4 x float> %v, i32 1
  %e2 = extractelement <4 x float> %v, i32 2
  %e3 = extractelement <4 x float> %v, i32 3
  %s01 = fadd fast float %e0, %e1
  %s23 = fadd fast float %e2, %e3
  %tot = fadd fast float %s01, %s23
  %d = fpext float %tot to double
  ret double %d
}

define internal double @up_simd_f32x4_dot(<4 x float> %a, <4 x float> %b) alwaysinline nounwind {
entry:
  %p = fmul fast <4 x float> %a, %b
  %r = call double @up_simd_f32x4_sum(<4 x float> %p)
  ret double %r
}

define internal double @up_simd_f32x4_norm(<4 x float> %v) alwaysinline nounwind {
entry:
  %d = call double @up_simd_f32x4_dot(<4 x float> %v, <4 x float> %v)
  %r = call double @llvm.sqrt.f64(double %d)
  ret double %r
}

define internal double @up_simd_f32x4_lane(<4 x float> %v, i64 %idx) alwaysinline nounwind {
entry:
  %i32 = trunc i64 %idx to i32
  %m = and i32 %i32, 3
  %f = extractelement <4 x float> %v, i32 %m
  %d = fpext float %f to double
  ret double %d
}

define internal <4 x float> @up_simd_f32x4_load_ptr(i64 %p, i64 %elem_idx) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr float, ptr %base, i64 %elem_idx
  %v = load <4 x float>, ptr %ep, align 4
  ret <4 x float> %v
}

define internal void @up_simd_f32x4_store_ptr(i64 %p, i64 %elem_idx, <4 x float> %v) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr float, ptr %base, i64 %elem_idx
  store <4 x float> %v, ptr %ep, align 4
  ret void
}

define internal <4 x float> @up_simd_f32x4_load_list(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr double, ptr %d, i64 %idx
  %vd = load <4 x double>, ptr %ep0, align 8
  %vf = fptrunc <4 x double> %vd to <4 x float>
  ret <4 x float> %vf
}

define internal void @up_simd_f32x4_store_list(i64 %h, i64 %idx, <4 x float> %v, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %p, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %err_frz, label %chk_b
err_frz:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_b:
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr double, ptr %d, i64 %idx
  %vd = fpext <4 x float> %v to <4 x double>
  store <4 x double> %vd, ptr %ep0, align 8
  ret void
}

; --- Simd<i32, 4> (<4 x i32>) ---
define internal <4 x i32> @up_simd_i32x4_splat(i64 %x) alwaysinline nounwind {
entry:
  %x32 = trunc i64 %x to i32
  %v0 = insertelement <4 x i32> undef, i32 %x32, i32 0
  %r = shufflevector <4 x i32> %v0, <4 x i32> undef, <4 x i32> zeroinitializer
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_add(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = add <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_sub(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = sub <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_mul(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = mul <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_scale(<4 x i32> %a, i64 %s) alwaysinline nounwind {
entry:
  %vs = call <4 x i32> @up_simd_i32x4_splat(i64 %s)
  %r = mul <4 x i32> %a, %vs
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_abs(<4 x i32> %v) alwaysinline nounwind {
entry:
  %neg = sub <4 x i32> zeroinitializer, %v
  %lt = icmp slt <4 x i32> %v, zeroinitializer
  %r = select <4 x i1> %lt, <4 x i32> %neg, <4 x i32> %v
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_max(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %cmp = icmp sgt <4 x i32> %a, %b
  %r = select <4 x i1> %cmp, <4 x i32> %a, <4 x i32> %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_min(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %cmp = icmp slt <4 x i32> %a, %b
  %r = select <4 x i1> %cmp, <4 x i32> %a, <4 x i32> %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_clamp(<4 x i32> %v, i64 %lo, i64 %hi) alwaysinline nounwind {
entry:
  %vlo = call <4 x i32> @up_simd_i32x4_splat(i64 %lo)
  %vhi = call <4 x i32> @up_simd_i32x4_splat(i64 %hi)
  %c1 = icmp slt <4 x i32> %v, %vlo
  %t1 = select <4 x i1> %c1, <4 x i32> %vlo, <4 x i32> %v
  %c2 = icmp sgt <4 x i32> %t1, %vhi
  %r = select <4 x i1> %c2, <4 x i32> %vhi, <4 x i32> %t1
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_band(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = and <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_bor(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = or <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal <4 x i32> @up_simd_i32x4_bxor(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %r = xor <4 x i32> %a, %b
  ret <4 x i32> %r
}

define internal i64 @up_simd_i32x4_sum(<4 x i32> %v) alwaysinline nounwind {
entry:
  %e0 = extractelement <4 x i32> %v, i32 0
  %e1 = extractelement <4 x i32> %v, i32 1
  %e2 = extractelement <4 x i32> %v, i32 2
  %e3 = extractelement <4 x i32> %v, i32 3
  %x0 = sext i32 %e0 to i64
  %x1 = sext i32 %e1 to i64
  %x2 = sext i32 %e2 to i64
  %x3 = sext i32 %e3 to i64
  %s01 = add i64 %x0, %x1
  %s23 = add i64 %x2, %x3
  %r = add i64 %s01, %s23
  ret i64 %r
}

define internal i64 @up_simd_i32x4_dot(<4 x i32> %a, <4 x i32> %b) alwaysinline nounwind {
entry:
  %p = mul <4 x i32> %a, %b
  %r = call i64 @up_simd_i32x4_sum(<4 x i32> %p)
  ret i64 %r
}

define internal i64 @up_simd_i32x4_lane(<4 x i32> %v, i64 %idx) alwaysinline nounwind {
entry:
  %i32 = trunc i64 %idx to i32
  %m = and i32 %i32, 3
  %e = extractelement <4 x i32> %v, i32 %m
  %r = sext i32 %e to i64
  ret i64 %r
}

define internal <4 x i32> @up_simd_i32x4_load_ptr(i64 %p, i64 %elem_idx) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i32, ptr %base, i64 %elem_idx
  %v = load <4 x i32>, ptr %ep, align 4
  ret <4 x i32> %v
}

define internal void @up_simd_i32x4_store_ptr(i64 %p, i64 %elem_idx, <4 x i32> %v) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i32, ptr %base, i64 %elem_idx
  store <4 x i32> %v, ptr %ep, align 4
  ret void
}

define internal <4 x i32> @up_simd_i32x4_load_list(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr i64, ptr %d, i64 %idx
  %v64 = load <4 x i64>, ptr %ep0, align 8
  %v32 = trunc <4 x i64> %v64 to <4 x i32>
  ret <4 x i32> %v32
}

define internal void @up_simd_i32x4_store_list(i64 %h, i64 %idx, <4 x i32> %v, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %p, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %err_frz, label %chk_b
err_frz:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_b:
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr i64, ptr %d, i64 %idx
  %v64 = sext <4 x i32> %v to <4 x i64>
  store <4 x i64> %v64, ptr %ep0, align 8
  ret void
}

; --- Simd<i64, 4> (<4 x i64>) ---
define internal <4 x i64> @up_simd_i64x4_add(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = add <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_sub(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = sub <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_mul(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = mul <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_scale(<4 x i64> %a, i64 %s) alwaysinline nounwind {
entry:
  %vs = call <4 x i64> @up_simd_splat_i64(i64 %s)
  %r = mul <4 x i64> %a, %vs
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_abs(<4 x i64> %v) alwaysinline nounwind {
entry:
  %neg = sub <4 x i64> zeroinitializer, %v
  %lt = icmp slt <4 x i64> %v, zeroinitializer
  %r = select <4 x i1> %lt, <4 x i64> %neg, <4 x i64> %v
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_max(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %cmp = icmp sgt <4 x i64> %a, %b
  %r = select <4 x i1> %cmp, <4 x i64> %a, <4 x i64> %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_min(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %cmp = icmp slt <4 x i64> %a, %b
  %r = select <4 x i1> %cmp, <4 x i64> %a, <4 x i64> %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_clamp(<4 x i64> %v, i64 %lo, i64 %hi) alwaysinline nounwind {
entry:
  %vlo = call <4 x i64> @up_simd_splat_i64(i64 %lo)
  %vhi = call <4 x i64> @up_simd_splat_i64(i64 %hi)
  %c1 = icmp slt <4 x i64> %v, %vlo
  %t1 = select <4 x i1> %c1, <4 x i64> %vlo, <4 x i64> %v
  %c2 = icmp sgt <4 x i64> %t1, %vhi
  %r = select <4 x i1> %c2, <4 x i64> %vhi, <4 x i64> %t1
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_band(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = and <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_bor(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = or <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal <4 x i64> @up_simd_i64x4_bxor(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %r = xor <4 x i64> %a, %b
  ret <4 x i64> %r
}

define internal i64 @up_simd_i64x4_dot(<4 x i64> %a, <4 x i64> %b) alwaysinline nounwind {
entry:
  %p = mul <4 x i64> %a, %b
  %r = call i64 @up_simd_sum_i64(<4 x i64> %p)
  ret i64 %r
}

define internal i64 @up_simd_i64x4_lane(<4 x i64> %v, i64 %idx) alwaysinline nounwind {
entry:
  %i32 = trunc i64 %idx to i32
  %m = and i32 %i32, 3
  %r = extractelement <4 x i64> %v, i32 %m
  ret i64 %r
}

define internal <4 x i64> @up_simd_i64x4_load_ptr(i64 %p, i64 %elem_idx) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i64, ptr %base, i64 %elem_idx
  %v = load <4 x i64>, ptr %ep, align 8
  ret <4 x i64> %v
}

define internal void @up_simd_i64x4_store_ptr(i64 %p, i64 %elem_idx, <4 x i64> %v) alwaysinline nounwind {
entry:
  %base = inttoptr i64 %p to ptr
  %ep = getelementptr i64, ptr %base, i64 %elem_idx
  store <4 x i64> %v, ptr %ep, align 8
  ret void
}

define internal <4 x i64> @up_simd_i64x4_load_list(i64 %h, i64 %idx, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr i64, ptr %d, i64 %idx
  %v = load <4 x i64>, ptr %ep0, align 8
  ret <4 x i64> %v
}

define internal void @up_simd_i64x4_store_list(i64 %h, i64 %idx, <4 x i64> %v, i32 %line, i32 %col) inlinehint {
entry:
  %p = call ptr @up_deref(i64 %h, i32 2147483647, i32 %line, i32 %col)
  %fp = getelementptr %UpList, ptr %p, i32 0, i32 5
  %frz = load i8, ptr %fp
  %is_frz = icmp ne i8 %frz, 0
  br i1 %is_frz, label %err_frz, label %chk_b
err_frz:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_frozen_list, i32 %line, i32 %col)
  unreachable
chk_b:
  %lp = getelementptr %UpList, ptr %p, i32 0, i32 1
  %n = load i64, ptr %lp
  %neg = icmp slt i64 %idx, 0
  %small = icmp slt i64 %n, 4
  %max_i = sub i64 %n, 4
  %oob = icmp sgt i64 %idx, %max_i
  %b0 = or i1 %neg, %small
  %bad = or i1 %b0, %oob
  br i1 %bad, label %err, label %ok
err:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_bounds, i32 %line, i32 %col)
  unreachable
ok:
  %dp = getelementptr %UpList, ptr %p, i32 0, i32 0
  %d = load ptr, ptr %dp
  %ep0 = getelementptr i64, ptr %d, i64 %idx
  store <4 x i64> %v, ptr %ep0, align 8
  ret void
}
