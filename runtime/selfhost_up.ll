; Auto-generated from runtime/up/*.up by `up build-runtime` (v0.3.0 self-hosted runtime)
; Source of truth: runtime/up/*.up — do not hand-edit.

; === Self-hosted runtime module: runtime/up/bits.up ===
define internal i64 @up_rt_bits_rtLshr64(i64 %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t13 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = icmp sle i64 %t3, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  %t5 = load i64, ptr %t1
  ret i64 %t5
endif_3:
  %t6 = load i64, ptr %t2
  %t7 = icmp sge i64 %t6, 64
  br i1 %t7, label %then_4, label %endif_6
then_4:
  ret i64 0
endif_6:
  %t8 = load i64, ptr %t2
  %t9 = sub i64 64, %t8
  %t11 = and i64 %t9, 63
  %t10 = shl i64 1, %t11
  %t12 = sub i64 %t10, 1
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t1
  %t15 = load i64, ptr %t2
  %t17 = and i64 %t15, 63
  %t16 = ashr i64 %t14, %t17
  %t18 = load i64, ptr %t13
  %t19 = and i64 %t16, %t18
  ret i64 %t19
}

define internal i64 @up_bits_popcount(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t12 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 6148914691236517205, ptr %t2
  store i64 3689348814741910323, ptr %t3
  store i64 1085102592571150095, ptr %t4
  store i64 72340172838076673, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t1
  %t8 = call i64 @up_rt_bits_rtLshr64(i64 %t7, i64 1)
  %t9 = load i64, ptr %t2
  %t10 = and i64 %t8, %t9
  %t11 = sub i64 %t6, %t10
  store i64 %t11, ptr %t12
  %t13 = load i64, ptr %t12
  %t14 = load i64, ptr %t3
  %t15 = and i64 %t13, %t14
  %t16 = load i64, ptr %t12
  %t17 = call i64 @up_rt_bits_rtLshr64(i64 %t16, i64 2)
  %t18 = load i64, ptr %t3
  %t19 = and i64 %t17, %t18
  %t20 = add i64 %t15, %t19
  store i64 %t20, ptr %t12
  %t21 = load i64, ptr %t12
  %t22 = load i64, ptr %t12
  %t23 = call i64 @up_rt_bits_rtLshr64(i64 %t22, i64 4)
  %t24 = add i64 %t21, %t23
  %t25 = load i64, ptr %t4
  %t26 = and i64 %t24, %t25
  store i64 %t26, ptr %t12
  %t27 = load i64, ptr %t12
  %t28 = load i64, ptr %t5
  %t29 = mul i64 %t27, %t28
  %t30 = call i64 @up_rt_bits_rtLshr64(i64 %t29, i64 56)
  ret i64 %t30
}

define internal i64 @up_bits_clz(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  %t6 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = icmp eq i64 %t2, 0
  br i1 %t3, label %then_1, label %endif_3
then_1:
  ret i64 64
endif_3:
  store i64 0, ptr %t4
  %t5 = load i64, ptr %t1
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = call i64 @up_rt_bits_rtLshr64(i64 %t7, i64 32)
  %t9 = icmp eq i64 %t8, 0
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load i64, ptr %t4
  %t11 = add i64 %t10, 32
  store i64 %t11, ptr %t4
  %t12 = load i64, ptr %t6
  %t14 = and i64 32, 63
  %t13 = shl i64 %t12, %t14
  store i64 %t13, ptr %t6
  br label %endif_6
endif_6:
  %t15 = load i64, ptr %t6
  %t16 = call i64 @up_rt_bits_rtLshr64(i64 %t15, i64 48)
  %t17 = icmp eq i64 %t16, 0
  br i1 %t17, label %then_7, label %endif_9
then_7:
  %t18 = load i64, ptr %t4
  %t19 = add i64 %t18, 16
  store i64 %t19, ptr %t4
  %t20 = load i64, ptr %t6
  %t22 = and i64 16, 63
  %t21 = shl i64 %t20, %t22
  store i64 %t21, ptr %t6
  br label %endif_9
endif_9:
  %t23 = load i64, ptr %t6
  %t24 = call i64 @up_rt_bits_rtLshr64(i64 %t23, i64 56)
  %t25 = icmp eq i64 %t24, 0
  br i1 %t25, label %then_10, label %endif_12
then_10:
  %t26 = load i64, ptr %t4
  %t27 = add i64 %t26, 8
  store i64 %t27, ptr %t4
  %t28 = load i64, ptr %t6
  %t30 = and i64 8, 63
  %t29 = shl i64 %t28, %t30
  store i64 %t29, ptr %t6
  br label %endif_12
endif_12:
  %t31 = load i64, ptr %t6
  %t32 = call i64 @up_rt_bits_rtLshr64(i64 %t31, i64 60)
  %t33 = icmp eq i64 %t32, 0
  br i1 %t33, label %then_13, label %endif_15
then_13:
  %t34 = load i64, ptr %t4
  %t35 = add i64 %t34, 4
  store i64 %t35, ptr %t4
  %t36 = load i64, ptr %t6
  %t38 = and i64 4, 63
  %t37 = shl i64 %t36, %t38
  store i64 %t37, ptr %t6
  br label %endif_15
endif_15:
  %t39 = load i64, ptr %t6
  %t40 = call i64 @up_rt_bits_rtLshr64(i64 %t39, i64 62)
  %t41 = icmp eq i64 %t40, 0
  br i1 %t41, label %then_16, label %endif_18
then_16:
  %t42 = load i64, ptr %t4
  %t43 = add i64 %t42, 2
  store i64 %t43, ptr %t4
  %t44 = load i64, ptr %t6
  %t46 = and i64 2, 63
  %t45 = shl i64 %t44, %t46
  store i64 %t45, ptr %t6
  br label %endif_18
endif_18:
  %t47 = load i64, ptr %t6
  %t48 = call i64 @up_rt_bits_rtLshr64(i64 %t47, i64 63)
  %t49 = icmp eq i64 %t48, 0
  br i1 %t49, label %then_19, label %endif_21
then_19:
  %t50 = load i64, ptr %t4
  %t51 = add i64 %t50, 1
  store i64 %t51, ptr %t4
  br label %endif_21
endif_21:
  %t52 = load i64, ptr %t4
  ret i64 %t52
}

define internal i64 @up_bits_ctz(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  %t6 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = icmp eq i64 %t2, 0
  br i1 %t3, label %then_1, label %endif_3
then_1:
  ret i64 64
endif_3:
  store i64 0, ptr %t4
  %t5 = load i64, ptr %t1
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = and i64 %t7, 4294967295
  %t9 = icmp eq i64 %t8, 0
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load i64, ptr %t4
  %t11 = add i64 %t10, 32
  store i64 %t11, ptr %t4
  %t12 = load i64, ptr %t6
  %t13 = call i64 @up_rt_bits_rtLshr64(i64 %t12, i64 32)
  store i64 %t13, ptr %t6
  br label %endif_6
endif_6:
  %t14 = load i64, ptr %t6
  %t15 = and i64 %t14, 65535
  %t16 = icmp eq i64 %t15, 0
  br i1 %t16, label %then_7, label %endif_9
then_7:
  %t17 = load i64, ptr %t4
  %t18 = add i64 %t17, 16
  store i64 %t18, ptr %t4
  %t19 = load i64, ptr %t6
  %t20 = call i64 @up_rt_bits_rtLshr64(i64 %t19, i64 16)
  store i64 %t20, ptr %t6
  br label %endif_9
endif_9:
  %t21 = load i64, ptr %t6
  %t22 = and i64 %t21, 255
  %t23 = icmp eq i64 %t22, 0
  br i1 %t23, label %then_10, label %endif_12
then_10:
  %t24 = load i64, ptr %t4
  %t25 = add i64 %t24, 8
  store i64 %t25, ptr %t4
  %t26 = load i64, ptr %t6
  %t27 = call i64 @up_rt_bits_rtLshr64(i64 %t26, i64 8)
  store i64 %t27, ptr %t6
  br label %endif_12
endif_12:
  %t28 = load i64, ptr %t6
  %t29 = and i64 %t28, 15
  %t30 = icmp eq i64 %t29, 0
  br i1 %t30, label %then_13, label %endif_15
then_13:
  %t31 = load i64, ptr %t4
  %t32 = add i64 %t31, 4
  store i64 %t32, ptr %t4
  %t33 = load i64, ptr %t6
  %t34 = call i64 @up_rt_bits_rtLshr64(i64 %t33, i64 4)
  store i64 %t34, ptr %t6
  br label %endif_15
endif_15:
  %t35 = load i64, ptr %t6
  %t36 = and i64 %t35, 3
  %t37 = icmp eq i64 %t36, 0
  br i1 %t37, label %then_16, label %endif_18
then_16:
  %t38 = load i64, ptr %t4
  %t39 = add i64 %t38, 2
  store i64 %t39, ptr %t4
  %t40 = load i64, ptr %t6
  %t41 = call i64 @up_rt_bits_rtLshr64(i64 %t40, i64 2)
  store i64 %t41, ptr %t6
  br label %endif_18
endif_18:
  %t42 = load i64, ptr %t6
  %t43 = and i64 %t42, 1
  %t44 = icmp eq i64 %t43, 0
  br i1 %t44, label %then_19, label %endif_21
then_19:
  %t45 = load i64, ptr %t4
  %t46 = add i64 %t45, 1
  store i64 %t46, ptr %t4
  br label %endif_21
endif_21:
  %t47 = load i64, ptr %t4
  ret i64 %t47
}

define internal i64 @up_bits_rotl(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp eq i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = load i64, ptr %t1
  ret i64 %t8
endif_3:
  %t9 = load i64, ptr %t1
  %t10 = load i64, ptr %t5
  %t12 = and i64 %t10, 63
  %t11 = shl i64 %t9, %t12
  %t13 = load i64, ptr %t1
  %t14 = load i64, ptr %t5
  %t15 = sub i64 64, %t14
  %t16 = call i64 @up_rt_bits_rtLshr64(i64 %t13, i64 %t15)
  %t17 = or i64 %t11, %t16
  ret i64 %t17
}

define internal i64 @up_bits_rotr(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp eq i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = load i64, ptr %t1
  ret i64 %t8
endif_3:
  %t9 = load i64, ptr %t1
  %t10 = load i64, ptr %t5
  %t11 = call i64 @up_rt_bits_rtLshr64(i64 %t9, i64 %t10)
  %t12 = load i64, ptr %t1
  %t13 = load i64, ptr %t5
  %t14 = sub i64 64, %t13
  %t16 = and i64 %t14, 63
  %t15 = shl i64 %t12, %t16
  %t17 = or i64 %t11, %t15
  ret i64 %t17
}

define internal i64 @up_bits_bswap32(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t6 = alloca i64
  %t12 = alloca i64
  %t18 = alloca i64
  %t22 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = and i64 %t2, 255
  %t5 = and i64 24, 63
  %t4 = shl i64 %t3, %t5
  store i64 %t4, ptr %t6
  %t7 = load i64, ptr %t1
  %t8 = call i64 @up_rt_bits_rtLshr64(i64 %t7, i64 8)
  %t9 = and i64 %t8, 255
  %t11 = and i64 16, 63
  %t10 = shl i64 %t9, %t11
  store i64 %t10, ptr %t12
  %t13 = load i64, ptr %t1
  %t14 = call i64 @up_rt_bits_rtLshr64(i64 %t13, i64 16)
  %t15 = and i64 %t14, 255
  %t17 = and i64 8, 63
  %t16 = shl i64 %t15, %t17
  store i64 %t16, ptr %t18
  %t19 = load i64, ptr %t1
  %t20 = call i64 @up_rt_bits_rtLshr64(i64 %t19, i64 24)
  %t21 = and i64 %t20, 255
  store i64 %t21, ptr %t22
  %t23 = load i64, ptr %t6
  %t24 = load i64, ptr %t12
  %t25 = or i64 %t23, %t24
  %t26 = load i64, ptr %t18
  %t27 = or i64 %t25, %t26
  %t28 = load i64, ptr %t22
  %t29 = or i64 %t27, %t28
  ret i64 %t29
}

define internal i64 @up_bits_bswap64(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  %t8 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = call i64 @up_bits_bswap32(i64 %t2)
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t1
  %t6 = call i64 @up_rt_bits_rtLshr64(i64 %t5, i64 32)
  %t7 = call i64 @up_bits_bswap32(i64 %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t4
  %t11 = and i64 32, 63
  %t10 = shl i64 %t9, %t11
  %t12 = load i64, ptr %t8
  %t13 = or i64 %t10, %t12
  ret i64 %t13
}

define internal i1 @up_bits_get(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t5
  %t8 = call i64 @up_rt_bits_rtLshr64(i64 %t6, i64 %t7)
  %t9 = and i64 %t8, 1
  %t10 = icmp ne i64 %t9, 0
  ret i1 %t10
}

define internal i64 @up_bits_set(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t5
  %t9 = and i64 %t7, 63
  %t8 = shl i64 1, %t9
  %t10 = or i64 %t6, %t8
  ret i64 %t10
}

define internal i64 @up_bits_clear(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t5
  %t9 = and i64 %t7, 63
  %t8 = shl i64 1, %t9
  %t10 = sub i64 0, 1
  %t11 = xor i64 %t8, %t10
  %t12 = and i64 %t6, %t11
  ret i64 %t12
}

define internal i64 @up_bits_toggle(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = and i64 %t3, 63
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t5
  %t9 = and i64 %t7, 63
  %t8 = shl i64 1, %t9
  %t10 = xor i64 %t6, %t8
  ret i64 %t10
}

define internal i64 @up_bits_extract(i64 %p0, i64 %p1, i64 %p2) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t7 = alloca i64
  %t17 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  store i64 %p2, ptr %t3
  %t4 = load i64, ptr %t1
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_rt_bits_rtLshr64(i64 %t4, i64 %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t3
  %t9 = icmp sge i64 %t8, 64
  br i1 %t9, label %then_1, label %endif_3
then_1:
  %t10 = load i64, ptr %t7
  ret i64 %t10
endif_3:
  %t11 = load i64, ptr %t3
  %t12 = icmp sle i64 %t11, 0
  br i1 %t12, label %then_4, label %endif_6
then_4:
  ret i64 0
endif_6:
  %t13 = load i64, ptr %t3
  %t15 = and i64 %t13, 63
  %t14 = shl i64 1, %t15
  %t16 = sub i64 %t14, 1
  store i64 %t16, ptr %t17
  %t18 = load i64, ptr %t7
  %t19 = load i64, ptr %t17
  %t20 = and i64 %t18, %t19
  ret i64 %t20
}

define internal i64 @up_bits_insert(i64 %p0, i64 %p1, i64 %p2, i64 %p3) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i1
  %t6 = alloca i1
  %t26 = alloca i64
  %t31 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  store i64 %p2, ptr %t3
  store i64 %p3, ptr %t4
  %t7 = load i64, ptr %t3
  %t8 = icmp slt i64 %t7, 0
  store i1 %t8, ptr %t6
  br i1 %t8, label %send_2, label %srhs_1
srhs_1:
  %t9 = load i64, ptr %t3
  %t10 = icmp sge i64 %t9, 64
  store i1 %t10, ptr %t6
  br label %send_2
send_2:
  %t11 = load i1, ptr %t6
  store i1 %t11, ptr %t5
  br i1 %t11, label %send_4, label %srhs_3
srhs_3:
  %t12 = load i64, ptr %t4
  %t13 = icmp sle i64 %t12, 0
  store i1 %t13, ptr %t5
  br label %send_4
send_4:
  %t14 = load i1, ptr %t5
  br i1 %t14, label %then_5, label %endif_7
then_5:
  %t15 = load i64, ptr %t1
  ret i64 %t15
endif_7:
  %t16 = load i64, ptr %t4
  %t17 = icmp sge i64 %t16, 64
  br i1 %t17, label %then_8, label %endif_10
then_8:
  %t18 = load i64, ptr %t3
  %t19 = icmp eq i64 %t18, 0
  br i1 %t19, label %then_11, label %endif_13
then_11:
  %t20 = load i64, ptr %t2
  ret i64 %t20
endif_13:
  %t21 = load i64, ptr %t1
  ret i64 %t21
endif_10:
  %t22 = load i64, ptr %t4
  %t24 = and i64 %t22, 63
  %t23 = shl i64 1, %t24
  %t25 = sub i64 %t23, 1
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t26
  %t28 = load i64, ptr %t3
  %t30 = and i64 %t28, 63
  %t29 = shl i64 %t27, %t30
  store i64 %t29, ptr %t31
  %t32 = load i64, ptr %t1
  %t33 = load i64, ptr %t31
  %t34 = sub i64 0, 1
  %t35 = xor i64 %t33, %t34
  %t36 = and i64 %t32, %t35
  %t37 = load i64, ptr %t2
  %t38 = load i64, ptr %t26
  %t39 = and i64 %t37, %t38
  %t40 = load i64, ptr %t3
  %t42 = and i64 %t40, 63
  %t41 = shl i64 %t39, %t42
  %t43 = or i64 %t36, %t41
  ret i64 %t43
}

; === Self-hosted runtime module: runtime/up/crypto_core.up ===
@.us_rt_crypto_core.1 = private unnamed_addr constant [5 x i8] c"enc|\00", align 1
@.us_rt_crypto_core.2 = private unnamed_addr constant [5 x i8] c"mac|\00", align 1
@.us_rt_crypto_core.3 = private unnamed_addr constant [5 x i8] c"mac|\00", align 1
@.us_rt_crypto_core.4 = private unnamed_addr constant [5 x i8] c"enc|\00", align 1

define internal i64 @up_rt_crypto_core_rtHexNibble(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i1
  %t10 = alloca i1
  %t18 = alloca i1
  br label %body
body:
  store i64 %p0, ptr %t1
  %t3 = load i64, ptr %t1
  %t4 = icmp sge i64 %t3, 48
  store i1 %t4, ptr %t2
  br i1 %t4, label %srhs_1, label %send_2
srhs_1:
  %t5 = load i64, ptr %t1
  %t6 = icmp sle i64 %t5, 57
  store i1 %t6, ptr %t2
  br label %send_2
send_2:
  %t7 = load i1, ptr %t2
  br i1 %t7, label %then_3, label %endif_5
then_3:
  %t8 = load i64, ptr %t1
  %t9 = sub i64 %t8, 48
  ret i64 %t9
endif_5:
  %t11 = load i64, ptr %t1
  %t12 = icmp sge i64 %t11, 97
  store i1 %t12, ptr %t10
  br i1 %t12, label %srhs_6, label %send_7
srhs_6:
  %t13 = load i64, ptr %t1
  %t14 = icmp sle i64 %t13, 102
  store i1 %t14, ptr %t10
  br label %send_7
send_7:
  %t15 = load i1, ptr %t10
  br i1 %t15, label %then_8, label %endif_10
then_8:
  %t16 = load i64, ptr %t1
  %t17 = sub i64 %t16, 87
  ret i64 %t17
endif_10:
  %t19 = load i64, ptr %t1
  %t20 = icmp sge i64 %t19, 65
  store i1 %t20, ptr %t18
  br i1 %t20, label %srhs_11, label %send_12
srhs_11:
  %t21 = load i64, ptr %t1
  %t22 = icmp sle i64 %t21, 70
  store i1 %t22, ptr %t18
  br label %send_12
send_12:
  %t23 = load i1, ptr %t18
  br i1 %t23, label %then_13, label %endif_15
then_13:
  %t24 = load i64, ptr %t1
  %t25 = sub i64 %t24, 55
  ret i64 %t25
endif_15:
  %t26 = sub i64 0, 1
  ret i64 %t26
}

define internal i64 @up_bytes_from_hex(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t8 = alloca i64
  %t11 = alloca i64
  %t15 = alloca %UpSpan
  %t17 = alloca i64
  %t18 = alloca i64
  %t26 = alloca i64
  %t33 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = sdiv i64 %t6, 2
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = call i64 @up_bytes_alloc(i64 %t9)
  call void @up_mark_shared(i64 %t10)
  call void @up_promote(i64 %t10, i32 %t1)
  store i64 %t10, ptr %t11
  %t12 = load ptr, ptr %t2
  %t13 = load i64, ptr %t5
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 20, i32 1)
  store %UpSpan %t14, ptr %t15
  %t16 = load i64, ptr %t8
  store i64 0, ptr %t17
  br label %fcond_1
fcond_1:
  %t19 = load i64, ptr %t17
  %t20 = icmp slt i64 %t19, %t16
  br i1 %t20, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t19, ptr %t18
  %t21 = load %UpSpan, ptr %t15
  %t22 = load i64, ptr %t18
  %t23 = mul i64 %t22, 2
  %t24 = call i64 @up_span_byte_at(%UpSpan %t21, i64 %t23, i32 22, i32 1)
  %t25 = call i64 @up_rt_crypto_core_rtHexNibble(i64 %t24)
  store i64 %t25, ptr %t26
  %t27 = load %UpSpan, ptr %t15
  %t28 = load i64, ptr %t18
  %t29 = mul i64 %t28, 2
  %t30 = add i64 %t29, 1
  %t31 = call i64 @up_span_byte_at(%UpSpan %t27, i64 %t30, i32 23, i32 1)
  %t32 = call i64 @up_rt_crypto_core_rtHexNibble(i64 %t31)
  store i64 %t32, ptr %t33
  %t34 = load i64, ptr %t26
  %t35 = icmp slt i64 %t34, 0
  br i1 %t35, label %then_5, label %endif_7
then_5:
  store i64 0, ptr %t26
  br label %endif_7
endif_7:
  %t36 = load i64, ptr %t33
  %t37 = icmp slt i64 %t36, 0
  br i1 %t37, label %then_8, label %endif_10
then_8:
  store i64 0, ptr %t33
  br label %endif_10
endif_10:
  %t38 = load i64, ptr %t11
  %t39 = load i64, ptr %t18
  %t40 = load i64, ptr %t26
  %t42 = and i64 4, 63
  %t41 = shl i64 %t40, %t42
  %t43 = load i64, ptr %t33
  %t44 = or i64 %t41, %t43
  %t45 = call i64 @up_bytes_set(i64 %t38, i64 %t39, i64 %t44)
  br label %fstep_3
fstep_3:
  %t46 = load i64, ptr %t17
  %t47 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t46, i64 1)
  %t48 = extractvalue {i64, i1} %t47, 0
  %t49 = extractvalue {i64, i1} %t47, 1
  store i64 %t48, ptr %t17
  br i1 %t49, label %fend_4, label %fcond_1
fend_4:
  %t50 = load i64, ptr %t11
  %t51 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t50, i32 %t51)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t50
}

define internal i64 @up_bytes_concat(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t6 = alloca i64
  %t9 = alloca i64
  %t14 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load i64, ptr %t2
  %t5 = call i64 @up_bytes_len(i64 %t4)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t3
  %t8 = call i64 @up_bytes_len(i64 %t7)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t6
  %t11 = load i64, ptr %t9
  %t12 = add i64 %t10, %t11
  %t13 = call i64 @up_bytes_alloc(i64 %t12)
  call void @up_mark_shared(i64 %t13)
  call void @up_promote(i64 %t13, i32 %t1)
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t6
  %t16 = icmp sgt i64 %t15, 0
  br i1 %t16, label %then_1, label %endif_3
then_1:
  %t17 = load i64, ptr %t14
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t6
  %t20 = call i64 @up_bytes_copy_from(i64 %t17, i64 0, i64 %t18, i64 0, i64 %t19)
  br label %endif_3
endif_3:
  %t21 = load i64, ptr %t9
  %t22 = icmp sgt i64 %t21, 0
  br i1 %t22, label %then_4, label %endif_6
then_4:
  %t23 = load i64, ptr %t14
  %t24 = load i64, ptr %t6
  %t25 = load i64, ptr %t3
  %t26 = load i64, ptr %t9
  %t27 = call i64 @up_bytes_copy_from(i64 %t23, i64 %t24, i64 %t25, i64 0, i64 %t26)
  br label %endif_6
endif_6:
  %t28 = load i64, ptr %t14
  %t29 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t28, i32 %t29)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t28
}

define internal i64 @up_bytes_fnv1a64(i64 %p0) {
entry:
  %t2 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t9 = alloca i64
  %t10 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = sub i64 0, 3750763034362895579
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_bytes_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  store i64 0, ptr %t9
  br label %fcond_1
fcond_1:
  %t11 = load i64, ptr %t9
  %t12 = icmp slt i64 %t11, %t8
  br i1 %t12, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t11, ptr %t10
  %t13 = call i32 @up_scope_enter()
  %t14 = load i64, ptr %t4
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t10
  %t17 = call i64 @up_bytes_get(i64 %t15, i64 %t16)
  %t18 = xor i64 %t14, %t17
  %t19 = mul i64 %t18, 1099511628211
  store i64 %t19, ptr %t4
  call void @up_scope_exit(i32 %t13)
  br label %fstep_3
fstep_3:
  %t20 = load i64, ptr %t9
  %t21 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t20, i64 1)
  %t22 = extractvalue {i64, i1} %t21, 0
  %t23 = extractvalue {i64, i1} %t21, 1
  store i64 %t22, ptr %t9
  br i1 %t23, label %fend_4, label %fcond_1
fend_4:
  %t24 = load i64, ptr %t4
  call void @up_scope_exit(i32 %t1)
  ret i64 %t24
}

define internal i64 @up_crypto_pbkdf2_sha256(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i1
  %t7 = alloca i1
  %t21 = alloca i64
  %t24 = alloca i64
  %t28 = alloca i64
  %t32 = alloca i64
  %t41 = alloca i64
  %t42 = alloca i64
  %t53 = alloca i64
  %t55 = alloca i64
  %t60 = alloca i64
  %t61 = alloca i64
  %t69 = alloca i64
  %t70 = alloca i64
  %t95 = alloca i64
  %t99 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t8 = load i64, ptr %t5
  %t9 = icmp sle i64 %t8, 0
  store i1 %t9, ptr %t7
  br i1 %t9, label %send_2, label %srhs_1
srhs_1:
  %t10 = load i64, ptr %t4
  %t11 = icmp sle i64 %t10, 0
  store i1 %t11, ptr %t7
  br label %send_2
send_2:
  %t12 = load i1, ptr %t7
  store i1 %t12, ptr %t6
  br i1 %t12, label %send_4, label %srhs_3
srhs_3:
  %t13 = load i64, ptr %t5
  %t14 = icmp sgt i64 %t13, 1048576
  store i1 %t14, ptr %t6
  br label %send_4
send_4:
  %t15 = load i1, ptr %t6
  br i1 %t15, label %then_5, label %endif_7
then_5:
  %t16 = call i32 @up_scope_enter()
  %t17 = call i64 @up_bytes_alloc(i64 0)
  %t18 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t17, i32 %t18)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t17
endif_7:
  %t19 = load i64, ptr %t5
  %t20 = call i64 @up_bytes_alloc(i64 %t19)
  call void @up_mark_shared(i64 %t20)
  call void @up_promote(i64 %t20, i32 %t1)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t3
  %t23 = call i64 @up_bytes_len(i64 %t22)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t5
  %t26 = add i64 %t25, 31
  %t27 = sdiv i64 %t26, 32
  store i64 %t27, ptr %t28
  %t29 = load i64, ptr %t24
  %t30 = add i64 %t29, 4
  %t31 = call i64 @up_bytes_alloc(i64 %t30)
  call void @up_mark_shared(i64 %t31)
  call void @up_promote(i64 %t31, i32 %t1)
  store i64 %t31, ptr %t32
  %t33 = load i64, ptr %t24
  %t34 = icmp sgt i64 %t33, 0
  br i1 %t34, label %then_8, label %endif_10
then_8:
  %t35 = load i64, ptr %t32
  %t36 = load i64, ptr %t3
  %t37 = load i64, ptr %t24
  %t38 = call i64 @up_bytes_copy_from(i64 %t35, i64 0, i64 %t36, i64 0, i64 %t37)
  br label %endif_10
endif_10:
  %t39 = load i64, ptr %t28
  %t40 = add i64 %t39, 1
  store i64 1, ptr %t41
  br label %fcond_11
fcond_11:
  %t43 = load i64, ptr %t41
  %t44 = icmp slt i64 %t43, %t40
  br i1 %t44, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t43, ptr %t42
  %t45 = call i32 @up_scope_enter()
  %t46 = load i64, ptr %t32
  %t47 = load i64, ptr %t24
  %t48 = load i64, ptr %t42
  %t49 = call i64 @up_bytes_write_u32_be(i64 %t46, i64 %t47, i64 %t48)
  %t50 = load i64, ptr %t2
  %t51 = load i64, ptr %t32
  %t52 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t50, i64 %t51)
  call void @up_mark_shared(i64 %t52)
  call void @up_promote(i64 %t52, i32 %t45)
  store i64 %t52, ptr %t53
  %t54 = call i64 @up_bytes_alloc(i64 32)
  call void @up_mark_shared(i64 %t54)
  call void @up_promote(i64 %t54, i32 %t45)
  store i64 %t54, ptr %t55
  %t56 = load i64, ptr %t55
  %t57 = load i64, ptr %t53
  %t58 = call i64 @up_bytes_copy_from(i64 %t56, i64 0, i64 %t57, i64 0, i64 32)
  %t59 = load i64, ptr %t4
  store i64 1, ptr %t60
  br label %fcond_15
fcond_15:
  %t62 = load i64, ptr %t60
  %t63 = icmp slt i64 %t62, %t59
  br i1 %t63, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t62, ptr %t61
  %t64 = call i32 @up_scope_enter()
  %t65 = load i64, ptr %t2
  %t66 = load i64, ptr %t53
  %t67 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t65, i64 %t66)
  call void @up_mark_shared(i64 %t67)
  %t68 = load i64, ptr %t53
  call void @up_overwrite(i64 %t68, i64 %t67, i32 %t45)
  store i64 %t67, ptr %t53
  store i64 0, ptr %t69
  br label %fcond_19
fcond_19:
  %t71 = load i64, ptr %t69
  %t72 = icmp slt i64 %t71, 32
  br i1 %t72, label %fbody_20, label %fend_22
fbody_20:
  store i64 %t71, ptr %t70
  %t73 = call i32 @up_scope_enter()
  %t74 = load i64, ptr %t55
  %t75 = load i64, ptr %t70
  %t76 = load i64, ptr %t55
  %t77 = load i64, ptr %t70
  %t78 = call i64 @up_bytes_get(i64 %t76, i64 %t77)
  %t79 = load i64, ptr %t53
  %t80 = load i64, ptr %t70
  %t81 = call i64 @up_bytes_get(i64 %t79, i64 %t80)
  %t82 = xor i64 %t78, %t81
  %t83 = call i64 @up_bytes_set(i64 %t74, i64 %t75, i64 %t82)
  call void @up_scope_exit(i32 %t73)
  br label %fstep_21
fstep_21:
  %t84 = load i64, ptr %t69
  %t85 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t84, i64 1)
  %t86 = extractvalue {i64, i1} %t85, 0
  %t87 = extractvalue {i64, i1} %t85, 1
  store i64 %t86, ptr %t69
  br i1 %t87, label %fend_22, label %fcond_19
fend_22:
  call void @up_scope_exit(i32 %t64)
  br label %fstep_17
fstep_17:
  %t88 = load i64, ptr %t60
  %t89 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t88, i64 1)
  %t90 = extractvalue {i64, i1} %t89, 0
  %t91 = extractvalue {i64, i1} %t89, 1
  store i64 %t90, ptr %t60
  br i1 %t91, label %fend_18, label %fcond_15
fend_18:
  %t92 = load i64, ptr %t42
  %t93 = sub i64 %t92, 1
  %t94 = mul i64 %t93, 32
  store i64 %t94, ptr %t95
  %t96 = load i64, ptr %t5
  %t97 = load i64, ptr %t95
  %t98 = sub i64 %t96, %t97
  store i64 %t98, ptr %t99
  %t100 = load i64, ptr %t99
  %t101 = icmp sgt i64 %t100, 32
  br i1 %t101, label %then_23, label %endif_25
then_23:
  store i64 32, ptr %t99
  br label %endif_25
endif_25:
  %t102 = load i64, ptr %t21
  %t103 = load i64, ptr %t95
  %t104 = load i64, ptr %t55
  %t105 = load i64, ptr %t99
  %t106 = call i64 @up_bytes_copy_from(i64 %t102, i64 %t103, i64 %t104, i64 0, i64 %t105)
  call void @up_scope_exit(i32 %t45)
  br label %fstep_13
fstep_13:
  %t107 = load i64, ptr %t41
  %t108 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t107, i64 1)
  %t109 = extractvalue {i64, i1} %t108, 0
  %t110 = extractvalue {i64, i1} %t108, 1
  store i64 %t109, ptr %t41
  br i1 %t110, label %fend_14, label %fcond_11
fend_14:
  %t111 = load i64, ptr %t21
  %t112 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t111, i32 %t112)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t111
}

define internal i64 @up_rt_crypto_core_rtRotl32(i64 %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = and i64 %t3, 4294967295
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = load i64, ptr %t2
  %t9 = and i64 %t7, 63
  %t8 = shl i64 %t6, %t9
  %t10 = load i64, ptr %t5
  %t11 = load i64, ptr %t2
  %t12 = sub i64 32, %t11
  %t14 = and i64 %t12, 63
  %t13 = lshr i64 %t10, %t14
  %t15 = and i64 %t13, 4294967295
  %t16 = or i64 %t8, %t15
  %t17 = and i64 %t16, 4294967295
  ret i64 %t17
}

define internal i64 @up_crypto_sha1_bytes(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t12 = alloca i64
  %t13 = alloca i64
  %t23 = alloca i64
  %t26 = alloca i64
  %t41 = alloca i64
  %t42 = alloca i64
  %t43 = alloca i64
  %t44 = alloca i64
  %t45 = alloca i64
  %t47 = alloca i64
  %t48 = alloca i64
  %t49 = alloca i64
  %t58 = alloca i64
  %t62 = alloca i64
  %t63 = alloca i64
  %t88 = alloca i64
  %t89 = alloca i64
  %t121 = alloca i64
  %t122 = alloca i64
  %t155 = alloca i64
  %t157 = alloca i64
  %t159 = alloca i64
  %t161 = alloca i64
  %t163 = alloca i64
  %t173 = alloca i64
  %t174 = alloca i64
  %t177 = alloca i64
  %t178 = alloca i64
  %t232 = alloca i64
  %t241 = alloca i64
  %t242 = alloca i64
  %t245 = alloca i64
  %t246 = alloca i64
  %t300 = alloca i64
  %t332 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = mul i64 %t6, 8
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  %t10 = add i64 %t9, 9
  %t11 = srem i64 %t10, 64
  store i64 %t11, ptr %t12
  store i64 0, ptr %t13
  %t14 = load i64, ptr %t12
  %t15 = icmp ne i64 %t14, 0
  br i1 %t15, label %then_1, label %endif_3
then_1:
  %t16 = load i64, ptr %t12
  %t17 = sub i64 64, %t16
  store i64 %t17, ptr %t13
  br label %endif_3
endif_3:
  %t18 = load i64, ptr %t5
  %t19 = add i64 %t18, 1
  %t20 = load i64, ptr %t13
  %t21 = add i64 %t19, %t20
  %t22 = add i64 %t21, 8
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t23
  %t25 = call i64 @up_bytes_alloc(i64 %t24)
  call void @up_mark_shared(i64 %t25)
  call void @up_promote(i64 %t25, i32 %t1)
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t5
  %t28 = icmp sgt i64 %t27, 0
  br i1 %t28, label %then_4, label %endif_6
then_4:
  %t29 = load i64, ptr %t26
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t5
  %t32 = call i64 @up_bytes_copy_from(i64 %t29, i64 0, i64 %t30, i64 0, i64 %t31)
  br label %endif_6
endif_6:
  %t33 = load i64, ptr %t26
  %t34 = load i64, ptr %t5
  %t35 = call i64 @up_bytes_set(i64 %t33, i64 %t34, i64 128)
  %t36 = load i64, ptr %t26
  %t37 = load i64, ptr %t23
  %t38 = sub i64 %t37, 8
  %t39 = load i64, ptr %t8
  %t40 = call i64 @up_bytes_write_i64_be(i64 %t36, i64 %t38, i64 %t39)
  store i64 1732584193, ptr %t41
  store i64 4023233417, ptr %t42
  store i64 2562383102, ptr %t43
  store i64 271733878, ptr %t44
  store i64 3285377520, ptr %t45
  %t46 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 106, i32 1)
  store i64 %t46, ptr %t47
  store i64 0, ptr %t48
  br label %fcond_7
fcond_7:
  %t50 = load i64, ptr %t48
  %t51 = icmp slt i64 %t50, 80
  br i1 %t51, label %fbody_8, label %fend_10
fbody_8:
  store i64 %t50, ptr %t49
  %t52 = load i64, ptr %t47
  %t53 = call ptr @up_list_push_slot(i64 %t52, i32 107, i32 1)
  store i64 0, ptr %t53, !tbaa !20
  br label %fstep_9
fstep_9:
  %t54 = load i64, ptr %t48
  %t55 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t54, i64 1)
  %t56 = extractvalue {i64, i1} %t55, 0
  %t57 = extractvalue {i64, i1} %t55, 1
  store i64 %t56, ptr %t48
  br i1 %t57, label %fend_10, label %fcond_7
fend_10:
  store i64 0, ptr %t58
  br label %wcond_11
wcond_11:
  %t59 = load i64, ptr %t58
  %t60 = load i64, ptr %t23
  %t61 = icmp slt i64 %t59, %t60
  br i1 %t61, label %wbody_12, label %wend_13
wbody_12:
  store i64 0, ptr %t62
  br label %fcond_14
fcond_14:
  %t64 = load i64, ptr %t62
  %t65 = icmp slt i64 %t64, 16
  br i1 %t65, label %fbody_15, label %fend_17
fbody_15:
  store i64 %t64, ptr %t63
  %t66 = load i64, ptr %t47
  %t67 = load i64, ptr %t63
  %t68 = load i64, ptr %t26
  %t69 = load i64, ptr %t58
  %t70 = load i64, ptr %t63
  %t71 = mul i64 %t70, 4
  %t72 = add i64 %t69, %t71
  %t73 = call i64 @up_bytes_read_u32_be(i64 %t68, i64 %t72)
  %t74 = call ptr @up_list_elem_ptr_8(i64 %t66, i64 %t67, i32 112, i32 1)
  store i64 %t73, ptr %t74, !tbaa !20
  br label %fstep_16
fstep_16:
  %t75 = load i64, ptr %t62
  %t76 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t75, i64 1)
  %t77 = extractvalue {i64, i1} %t76, 0
  %t78 = extractvalue {i64, i1} %t76, 1
  store i64 %t77, ptr %t62
  br i1 %t78, label %fend_17, label %fcond_14
fend_17:
  %t79 = load i64, ptr %t47
  %t80 = call ptr @up_deref_exact(i64 %t79, i32 2147483647, i32 114, i32 1)
  %t81 = getelementptr %UpList, ptr %t80, i32 0, i32 0
  %t82 = getelementptr %UpList, ptr %t80, i32 0, i32 1
  %t83 = load ptr, ptr %t81, !tbaa !15
  %t84 = load i64, ptr %t82, !tbaa !15
  %t85 = icmp sge i64 16, 0
  %t86 = icmp sle i64 80, %t84
  %t87 = and i1 %t85, %t86
  br i1 %t87, label %fver_fast_18, label %fver_slow_19
fver_fast_18:
  store i64 16, ptr %t88
  br label %fcond_21
fcond_21:
  %t90 = load i64, ptr %t88
  %t91 = icmp slt i64 %t90, 80
  br i1 %t91, label %fbody_22, label %fver_join_20
fbody_22:
  store i64 %t90, ptr %t89
  %t92 = load i64, ptr %t47
  %t93 = load i64, ptr %t89
  %t94 = load i64, ptr %t47
  %t95 = load i64, ptr %t89
  %t96 = sub i64 %t95, 3
  %t97 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t96, i32 115, i32 1)
  %t98 = load i64, ptr %t97, !tbaa !20
  %t99 = load i64, ptr %t47
  %t100 = load i64, ptr %t89
  %t101 = sub i64 %t100, 8
  %t102 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t101, i32 115, i32 1)
  %t103 = load i64, ptr %t102, !tbaa !20
  %t104 = xor i64 %t98, %t103
  %t105 = load i64, ptr %t47
  %t106 = load i64, ptr %t89
  %t107 = sub i64 %t106, 14
  %t108 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t107, i32 115, i32 1)
  %t109 = load i64, ptr %t108, !tbaa !20
  %t110 = xor i64 %t104, %t109
  %t111 = load i64, ptr %t47
  %t112 = load i64, ptr %t89
  %t113 = sub i64 %t112, 16
  %t114 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t113, i32 115, i32 1)
  %t115 = load i64, ptr %t114, !tbaa !20
  %t116 = xor i64 %t110, %t115
  %t117 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t116, i64 1)
  %t118 = getelementptr inbounds i64, ptr %t83, i64 %t93
  store i64 %t117, ptr %t118, !tbaa !20
  br label %fstep_23
fstep_23:
  %t119 = load i64, ptr %t88
  %t120 = add nuw nsw i64 %t119, 1
  store i64 %t120, ptr %t88
  br label %fcond_21
fver_slow_19:
  store i64 16, ptr %t121
  br label %fcond_24
fcond_24:
  %t123 = load i64, ptr %t121
  %t124 = icmp slt i64 %t123, 80
  br i1 %t124, label %fbody_25, label %fver_join_20
fbody_25:
  store i64 %t123, ptr %t122
  %t125 = load i64, ptr %t47
  %t126 = load i64, ptr %t122
  %t127 = load i64, ptr %t47
  %t128 = load i64, ptr %t122
  %t129 = sub i64 %t128, 3
  %t130 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t129, i32 115, i32 1)
  %t131 = load i64, ptr %t130, !tbaa !20
  %t132 = load i64, ptr %t47
  %t133 = load i64, ptr %t122
  %t134 = sub i64 %t133, 8
  %t135 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t134, i32 115, i32 1)
  %t136 = load i64, ptr %t135, !tbaa !20
  %t137 = xor i64 %t131, %t136
  %t138 = load i64, ptr %t47
  %t139 = load i64, ptr %t122
  %t140 = sub i64 %t139, 14
  %t141 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t140, i32 115, i32 1)
  %t142 = load i64, ptr %t141, !tbaa !20
  %t143 = xor i64 %t137, %t142
  %t144 = load i64, ptr %t47
  %t145 = load i64, ptr %t122
  %t146 = sub i64 %t145, 16
  %t147 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t146, i32 115, i32 1)
  %t148 = load i64, ptr %t147, !tbaa !20
  %t149 = xor i64 %t143, %t148
  %t150 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t149, i64 1)
  %t151 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t126, i32 115, i32 1)
  store i64 %t150, ptr %t151, !tbaa !20
  br label %fstep_26
fstep_26:
  %t152 = load i64, ptr %t121
  %t153 = add i64 %t152, 1
  store i64 %t153, ptr %t121
  br label %fcond_24
fver_join_20:
  %t154 = load i64, ptr %t41
  store i64 %t154, ptr %t155
  %t156 = load i64, ptr %t42
  store i64 %t156, ptr %t157
  %t158 = load i64, ptr %t43
  store i64 %t158, ptr %t159
  %t160 = load i64, ptr %t44
  store i64 %t160, ptr %t161
  %t162 = load i64, ptr %t45
  store i64 %t162, ptr %t163
  %t164 = load i64, ptr %t47
  %t165 = call ptr @up_deref_exact(i64 %t164, i32 2147483647, i32 122, i32 1)
  %t166 = getelementptr %UpList, ptr %t165, i32 0, i32 0
  %t167 = getelementptr %UpList, ptr %t165, i32 0, i32 1
  %t168 = load ptr, ptr %t166, !tbaa !15
  %t169 = load i64, ptr %t167, !tbaa !15
  %t170 = icmp sge i64 0, 0
  %t171 = icmp sle i64 80, %t169
  %t172 = and i1 %t170, %t171
  br i1 %t172, label %fver_fast_27, label %fver_slow_28
fver_fast_27:
  store i64 0, ptr %t173
  br label %fcond_30
fcond_30:
  %t175 = load i64, ptr %t173
  %t176 = icmp slt i64 %t175, 80
  br i1 %t176, label %fbody_31, label %fver_join_29
fbody_31:
  store i64 %t175, ptr %t174
  store i64 0, ptr %t177
  store i64 0, ptr %t178
  %t179 = load i64, ptr %t174
  %t180 = icmp slt i64 %t179, 20
  br i1 %t180, label %then_33, label %else_34
then_33:
  %t181 = load i64, ptr %t157
  %t182 = load i64, ptr %t159
  %t183 = and i64 %t181, %t182
  %t184 = load i64, ptr %t157
  %t185 = xor i64 %t184, 4294967295
  %t186 = load i64, ptr %t161
  %t187 = and i64 %t185, %t186
  %t188 = or i64 %t183, %t187
  %t189 = and i64 %t188, 4294967295
  store i64 %t189, ptr %t177
  store i64 1518500249, ptr %t178
  br label %endif_35
else_34:
  %t190 = load i64, ptr %t174
  %t191 = icmp slt i64 %t190, 40
  br i1 %t191, label %then_36, label %else_37
then_36:
  %t192 = load i64, ptr %t157
  %t193 = load i64, ptr %t159
  %t194 = xor i64 %t192, %t193
  %t195 = load i64, ptr %t161
  %t196 = xor i64 %t194, %t195
  %t197 = and i64 %t196, 4294967295
  store i64 %t197, ptr %t177
  store i64 1859775393, ptr %t178
  br label %endif_38
else_37:
  %t198 = load i64, ptr %t174
  %t199 = icmp slt i64 %t198, 60
  br i1 %t199, label %then_39, label %else_40
then_39:
  %t200 = load i64, ptr %t157
  %t201 = load i64, ptr %t159
  %t202 = and i64 %t200, %t201
  %t203 = load i64, ptr %t157
  %t204 = load i64, ptr %t161
  %t205 = and i64 %t203, %t204
  %t206 = or i64 %t202, %t205
  %t207 = load i64, ptr %t159
  %t208 = load i64, ptr %t161
  %t209 = and i64 %t207, %t208
  %t210 = or i64 %t206, %t209
  %t211 = and i64 %t210, 4294967295
  store i64 %t211, ptr %t177
  store i64 2400959708, ptr %t178
  br label %endif_41
else_40:
  %t212 = load i64, ptr %t157
  %t213 = load i64, ptr %t159
  %t214 = xor i64 %t212, %t213
  %t215 = load i64, ptr %t161
  %t216 = xor i64 %t214, %t215
  %t217 = and i64 %t216, 4294967295
  store i64 %t217, ptr %t177
  store i64 3395469782, ptr %t178
  br label %endif_41
endif_41:
  br label %endif_38
endif_38:
  br label %endif_35
endif_35:
  %t218 = load i64, ptr %t155
  %t219 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t218, i64 5)
  %t220 = load i64, ptr %t177
  %t221 = add i64 %t219, %t220
  %t222 = load i64, ptr %t163
  %t223 = add i64 %t221, %t222
  %t224 = load i64, ptr %t178
  %t225 = add i64 %t223, %t224
  %t226 = load i64, ptr %t47
  %t227 = load i64, ptr %t174
  %t228 = getelementptr inbounds i64, ptr %t168, i64 %t227
  %t229 = load i64, ptr %t228, !tbaa !20
  %t230 = add i64 %t225, %t229
  %t231 = and i64 %t230, 4294967295
  store i64 %t231, ptr %t232
  %t233 = load i64, ptr %t161
  store i64 %t233, ptr %t163
  %t234 = load i64, ptr %t159
  store i64 %t234, ptr %t161
  %t235 = load i64, ptr %t157
  %t236 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t235, i64 30)
  store i64 %t236, ptr %t159
  %t237 = load i64, ptr %t155
  store i64 %t237, ptr %t157
  %t238 = load i64, ptr %t232
  store i64 %t238, ptr %t155
  br label %fstep_32
fstep_32:
  %t239 = load i64, ptr %t173
  %t240 = add nuw nsw i64 %t239, 1
  store i64 %t240, ptr %t173
  br label %fcond_30
fver_slow_28:
  store i64 0, ptr %t241
  br label %fcond_42
fcond_42:
  %t243 = load i64, ptr %t241
  %t244 = icmp slt i64 %t243, 80
  br i1 %t244, label %fbody_43, label %fver_join_29
fbody_43:
  store i64 %t243, ptr %t242
  store i64 0, ptr %t245
  store i64 0, ptr %t246
  %t247 = load i64, ptr %t242
  %t248 = icmp slt i64 %t247, 20
  br i1 %t248, label %then_45, label %else_46
then_45:
  %t249 = load i64, ptr %t157
  %t250 = load i64, ptr %t159
  %t251 = and i64 %t249, %t250
  %t252 = load i64, ptr %t157
  %t253 = xor i64 %t252, 4294967295
  %t254 = load i64, ptr %t161
  %t255 = and i64 %t253, %t254
  %t256 = or i64 %t251, %t255
  %t257 = and i64 %t256, 4294967295
  store i64 %t257, ptr %t245
  store i64 1518500249, ptr %t246
  br label %endif_47
else_46:
  %t258 = load i64, ptr %t242
  %t259 = icmp slt i64 %t258, 40
  br i1 %t259, label %then_48, label %else_49
then_48:
  %t260 = load i64, ptr %t157
  %t261 = load i64, ptr %t159
  %t262 = xor i64 %t260, %t261
  %t263 = load i64, ptr %t161
  %t264 = xor i64 %t262, %t263
  %t265 = and i64 %t264, 4294967295
  store i64 %t265, ptr %t245
  store i64 1859775393, ptr %t246
  br label %endif_50
else_49:
  %t266 = load i64, ptr %t242
  %t267 = icmp slt i64 %t266, 60
  br i1 %t267, label %then_51, label %else_52
then_51:
  %t268 = load i64, ptr %t157
  %t269 = load i64, ptr %t159
  %t270 = and i64 %t268, %t269
  %t271 = load i64, ptr %t157
  %t272 = load i64, ptr %t161
  %t273 = and i64 %t271, %t272
  %t274 = or i64 %t270, %t273
  %t275 = load i64, ptr %t159
  %t276 = load i64, ptr %t161
  %t277 = and i64 %t275, %t276
  %t278 = or i64 %t274, %t277
  %t279 = and i64 %t278, 4294967295
  store i64 %t279, ptr %t245
  store i64 2400959708, ptr %t246
  br label %endif_53
else_52:
  %t280 = load i64, ptr %t157
  %t281 = load i64, ptr %t159
  %t282 = xor i64 %t280, %t281
  %t283 = load i64, ptr %t161
  %t284 = xor i64 %t282, %t283
  %t285 = and i64 %t284, 4294967295
  store i64 %t285, ptr %t245
  store i64 3395469782, ptr %t246
  br label %endif_53
endif_53:
  br label %endif_50
endif_50:
  br label %endif_47
endif_47:
  %t286 = load i64, ptr %t155
  %t287 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t286, i64 5)
  %t288 = load i64, ptr %t245
  %t289 = add i64 %t287, %t288
  %t290 = load i64, ptr %t163
  %t291 = add i64 %t289, %t290
  %t292 = load i64, ptr %t246
  %t293 = add i64 %t291, %t292
  %t294 = load i64, ptr %t47
  %t295 = load i64, ptr %t242
  %t296 = call ptr @up_raw_elem_ptr_8(ptr %t168, i64 %t169, i64 %t295, i32 138, i32 1)
  %t297 = load i64, ptr %t296, !tbaa !20
  %t298 = add i64 %t293, %t297
  %t299 = and i64 %t298, 4294967295
  store i64 %t299, ptr %t300
  %t301 = load i64, ptr %t161
  store i64 %t301, ptr %t163
  %t302 = load i64, ptr %t159
  store i64 %t302, ptr %t161
  %t303 = load i64, ptr %t157
  %t304 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t303, i64 30)
  store i64 %t304, ptr %t159
  %t305 = load i64, ptr %t155
  store i64 %t305, ptr %t157
  %t306 = load i64, ptr %t300
  store i64 %t306, ptr %t155
  br label %fstep_44
fstep_44:
  %t307 = load i64, ptr %t241
  %t308 = add i64 %t307, 1
  store i64 %t308, ptr %t241
  br label %fcond_42
fver_join_29:
  %t309 = load i64, ptr %t41
  %t310 = load i64, ptr %t155
  %t311 = add i64 %t309, %t310
  %t312 = and i64 %t311, 4294967295
  store i64 %t312, ptr %t41
  %t313 = load i64, ptr %t42
  %t314 = load i64, ptr %t157
  %t315 = add i64 %t313, %t314
  %t316 = and i64 %t315, 4294967295
  store i64 %t316, ptr %t42
  %t317 = load i64, ptr %t43
  %t318 = load i64, ptr %t159
  %t319 = add i64 %t317, %t318
  %t320 = and i64 %t319, 4294967295
  store i64 %t320, ptr %t43
  %t321 = load i64, ptr %t44
  %t322 = load i64, ptr %t161
  %t323 = add i64 %t321, %t322
  %t324 = and i64 %t323, 4294967295
  store i64 %t324, ptr %t44
  %t325 = load i64, ptr %t45
  %t326 = load i64, ptr %t163
  %t327 = add i64 %t325, %t326
  %t328 = and i64 %t327, 4294967295
  store i64 %t328, ptr %t45
  %t329 = load i64, ptr %t58
  %t330 = add i64 %t329, 64
  store i64 %t330, ptr %t58
  br label %wcond_11
wend_13:
  %t331 = call i64 @up_bytes_alloc(i64 20)
  call void @up_mark_shared(i64 %t331)
  call void @up_promote(i64 %t331, i32 %t1)
  store i64 %t331, ptr %t332
  %t333 = load i64, ptr %t332
  %t334 = load i64, ptr %t41
  %t335 = call i64 @up_bytes_write_u32_be(i64 %t333, i64 0, i64 %t334)
  %t336 = load i64, ptr %t332
  %t337 = load i64, ptr %t42
  %t338 = call i64 @up_bytes_write_u32_be(i64 %t336, i64 4, i64 %t337)
  %t339 = load i64, ptr %t332
  %t340 = load i64, ptr %t43
  %t341 = call i64 @up_bytes_write_u32_be(i64 %t339, i64 8, i64 %t340)
  %t342 = load i64, ptr %t332
  %t343 = load i64, ptr %t44
  %t344 = call i64 @up_bytes_write_u32_be(i64 %t342, i64 12, i64 %t343)
  %t345 = load i64, ptr %t332
  %t346 = load i64, ptr %t45
  %t347 = call i64 @up_bytes_write_u32_be(i64 %t345, i64 16, i64 %t346)
  %t348 = load i64, ptr %t332
  %t349 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t348, i32 %t349)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t348
}

define internal ptr @up_crypto_sha1_hex_bytes(i64 %p0) {
entry:
  %t2 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_crypto_sha1_bytes(i64 %t3)
  %t5 = call ptr @up_bytes_to_hex(i64 %t4)
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t5, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t5
}

define internal i64 @up_crypto_md5_bytes(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t12 = alloca i64
  %t13 = alloca i64
  %t23 = alloca i64
  %t26 = alloca i64
  %t106 = alloca i64
  %t172 = alloca i64
  %t173 = alloca i64
  %t174 = alloca i64
  %t175 = alloca i64
  %t176 = alloca i64
  %t178 = alloca i64
  %t179 = alloca i64
  %t180 = alloca i64
  %t189 = alloca i64
  %t193 = alloca i64
  %t194 = alloca i64
  %t211 = alloca i64
  %t213 = alloca i64
  %t215 = alloca i64
  %t217 = alloca i64
  %t241 = alloca i64
  %t242 = alloca i64
  %t245 = alloca i64
  %t246 = alloca i64
  %t324 = alloca i64
  %t325 = alloca i64
  %t328 = alloca i64
  %t329 = alloca i64
  %t426 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = mul i64 %t6, 8
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  %t10 = add i64 %t9, 9
  %t11 = srem i64 %t10, 64
  store i64 %t11, ptr %t12
  store i64 0, ptr %t13
  %t14 = load i64, ptr %t12
  %t15 = icmp ne i64 %t14, 0
  br i1 %t15, label %then_1, label %endif_3
then_1:
  %t16 = load i64, ptr %t12
  %t17 = sub i64 64, %t16
  store i64 %t17, ptr %t13
  br label %endif_3
endif_3:
  %t18 = load i64, ptr %t5
  %t19 = add i64 %t18, 1
  %t20 = load i64, ptr %t13
  %t21 = add i64 %t19, %t20
  %t22 = add i64 %t21, 8
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t23
  %t25 = call i64 @up_bytes_alloc(i64 %t24)
  call void @up_mark_shared(i64 %t25)
  call void @up_promote(i64 %t25, i32 %t1)
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t5
  %t28 = icmp sgt i64 %t27, 0
  br i1 %t28, label %then_4, label %endif_6
then_4:
  %t29 = load i64, ptr %t26
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t5
  %t32 = call i64 @up_bytes_copy_from(i64 %t29, i64 0, i64 %t30, i64 0, i64 %t31)
  br label %endif_6
endif_6:
  %t33 = load i64, ptr %t26
  %t34 = load i64, ptr %t5
  %t35 = call i64 @up_bytes_set(i64 %t33, i64 %t34, i64 128)
  %t36 = load i64, ptr %t26
  %t37 = load i64, ptr %t23
  %t38 = sub i64 %t37, 8
  %t39 = load i64, ptr %t8
  %t40 = call i64 @up_bytes_write_i64_le(i64 %t36, i64 %t38, i64 %t39)
  %t41 = call i64 @up_list_new(i32 %t1, i64 64, i64 8, i8 0, i32 181, i32 1)
  %t42 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 0, i32 181, i32 1)
  store i64 3614090360, ptr %t42, !tbaa !20
  %t43 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 1, i32 181, i32 1)
  store i64 3905402710, ptr %t43, !tbaa !20
  %t44 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 2, i32 181, i32 1)
  store i64 606105819, ptr %t44, !tbaa !20
  %t45 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 3, i32 181, i32 1)
  store i64 3250441966, ptr %t45, !tbaa !20
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 4, i32 181, i32 1)
  store i64 4118548399, ptr %t46, !tbaa !20
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 5, i32 181, i32 1)
  store i64 1200080426, ptr %t47, !tbaa !20
  %t48 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 6, i32 181, i32 1)
  store i64 2821735955, ptr %t48, !tbaa !20
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 7, i32 181, i32 1)
  store i64 4249261313, ptr %t49, !tbaa !20
  %t50 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 8, i32 181, i32 1)
  store i64 1770035416, ptr %t50, !tbaa !20
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 9, i32 181, i32 1)
  store i64 2336552879, ptr %t51, !tbaa !20
  %t52 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 10, i32 181, i32 1)
  store i64 4294925233, ptr %t52, !tbaa !20
  %t53 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 11, i32 181, i32 1)
  store i64 2304563134, ptr %t53, !tbaa !20
  %t54 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 12, i32 181, i32 1)
  store i64 1804603682, ptr %t54, !tbaa !20
  %t55 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 13, i32 181, i32 1)
  store i64 4254626195, ptr %t55, !tbaa !20
  %t56 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 14, i32 181, i32 1)
  store i64 2792965006, ptr %t56, !tbaa !20
  %t57 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 15, i32 181, i32 1)
  store i64 1236535329, ptr %t57, !tbaa !20
  %t58 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 16, i32 181, i32 1)
  store i64 4129170786, ptr %t58, !tbaa !20
  %t59 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 17, i32 181, i32 1)
  store i64 3225465664, ptr %t59, !tbaa !20
  %t60 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 18, i32 181, i32 1)
  store i64 643717713, ptr %t60, !tbaa !20
  %t61 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 19, i32 181, i32 1)
  store i64 3921069994, ptr %t61, !tbaa !20
  %t62 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 20, i32 181, i32 1)
  store i64 3593408605, ptr %t62, !tbaa !20
  %t63 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 21, i32 181, i32 1)
  store i64 38016083, ptr %t63, !tbaa !20
  %t64 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 22, i32 181, i32 1)
  store i64 3634488961, ptr %t64, !tbaa !20
  %t65 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 23, i32 181, i32 1)
  store i64 3889429448, ptr %t65, !tbaa !20
  %t66 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 24, i32 181, i32 1)
  store i64 568446438, ptr %t66, !tbaa !20
  %t67 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 25, i32 181, i32 1)
  store i64 3275163606, ptr %t67, !tbaa !20
  %t68 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 26, i32 181, i32 1)
  store i64 4107603335, ptr %t68, !tbaa !20
  %t69 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 27, i32 181, i32 1)
  store i64 1163531501, ptr %t69, !tbaa !20
  %t70 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 28, i32 181, i32 1)
  store i64 2850285829, ptr %t70, !tbaa !20
  %t71 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 29, i32 181, i32 1)
  store i64 4243563512, ptr %t71, !tbaa !20
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 30, i32 181, i32 1)
  store i64 1735328473, ptr %t72, !tbaa !20
  %t73 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 31, i32 181, i32 1)
  store i64 2368359562, ptr %t73, !tbaa !20
  %t74 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 32, i32 181, i32 1)
  store i64 4294588738, ptr %t74, !tbaa !20
  %t75 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 33, i32 181, i32 1)
  store i64 2272392833, ptr %t75, !tbaa !20
  %t76 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 34, i32 181, i32 1)
  store i64 1839030562, ptr %t76, !tbaa !20
  %t77 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 35, i32 181, i32 1)
  store i64 4259657740, ptr %t77, !tbaa !20
  %t78 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 36, i32 181, i32 1)
  store i64 2763975236, ptr %t78, !tbaa !20
  %t79 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 37, i32 181, i32 1)
  store i64 1272893353, ptr %t79, !tbaa !20
  %t80 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 38, i32 181, i32 1)
  store i64 4139469664, ptr %t80, !tbaa !20
  %t81 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 39, i32 181, i32 1)
  store i64 3200236656, ptr %t81, !tbaa !20
  %t82 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 40, i32 181, i32 1)
  store i64 681279174, ptr %t82, !tbaa !20
  %t83 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 41, i32 181, i32 1)
  store i64 3936430074, ptr %t83, !tbaa !20
  %t84 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 42, i32 181, i32 1)
  store i64 3572445317, ptr %t84, !tbaa !20
  %t85 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 43, i32 181, i32 1)
  store i64 76029189, ptr %t85, !tbaa !20
  %t86 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 44, i32 181, i32 1)
  store i64 3654602809, ptr %t86, !tbaa !20
  %t87 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 45, i32 181, i32 1)
  store i64 3873151461, ptr %t87, !tbaa !20
  %t88 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 46, i32 181, i32 1)
  store i64 530742520, ptr %t88, !tbaa !20
  %t89 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 47, i32 181, i32 1)
  store i64 3299628645, ptr %t89, !tbaa !20
  %t90 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 48, i32 181, i32 1)
  store i64 4096336452, ptr %t90, !tbaa !20
  %t91 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 49, i32 181, i32 1)
  store i64 1126891415, ptr %t91, !tbaa !20
  %t92 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 50, i32 181, i32 1)
  store i64 2878612391, ptr %t92, !tbaa !20
  %t93 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 51, i32 181, i32 1)
  store i64 4237533241, ptr %t93, !tbaa !20
  %t94 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 52, i32 181, i32 1)
  store i64 1700485571, ptr %t94, !tbaa !20
  %t95 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 53, i32 181, i32 1)
  store i64 2399980690, ptr %t95, !tbaa !20
  %t96 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 54, i32 181, i32 1)
  store i64 4293915773, ptr %t96, !tbaa !20
  %t97 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 55, i32 181, i32 1)
  store i64 2240044497, ptr %t97, !tbaa !20
  %t98 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 56, i32 181, i32 1)
  store i64 1873313359, ptr %t98, !tbaa !20
  %t99 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 57, i32 181, i32 1)
  store i64 4264355552, ptr %t99, !tbaa !20
  %t100 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 58, i32 181, i32 1)
  store i64 2734768916, ptr %t100, !tbaa !20
  %t101 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 59, i32 181, i32 1)
  store i64 1309151649, ptr %t101, !tbaa !20
  %t102 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 60, i32 181, i32 1)
  store i64 4149444226, ptr %t102, !tbaa !20
  %t103 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 61, i32 181, i32 1)
  store i64 3174756917, ptr %t103, !tbaa !20
  %t104 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 62, i32 181, i32 1)
  store i64 718787259, ptr %t104, !tbaa !20
  %t105 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 63, i32 181, i32 1)
  store i64 3951481745, ptr %t105, !tbaa !20
  store i64 %t41, ptr %t106
  %t107 = call i64 @up_list_new(i32 %t1, i64 64, i64 8, i8 0, i32 191, i32 1)
  %t108 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 0, i32 191, i32 1)
  store i64 7, ptr %t108, !tbaa !20
  %t109 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 1, i32 191, i32 1)
  store i64 12, ptr %t109, !tbaa !20
  %t110 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 2, i32 191, i32 1)
  store i64 17, ptr %t110, !tbaa !20
  %t111 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 3, i32 191, i32 1)
  store i64 22, ptr %t111, !tbaa !20
  %t112 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 4, i32 191, i32 1)
  store i64 7, ptr %t112, !tbaa !20
  %t113 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 5, i32 191, i32 1)
  store i64 12, ptr %t113, !tbaa !20
  %t114 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 6, i32 191, i32 1)
  store i64 17, ptr %t114, !tbaa !20
  %t115 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 7, i32 191, i32 1)
  store i64 22, ptr %t115, !tbaa !20
  %t116 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 8, i32 191, i32 1)
  store i64 7, ptr %t116, !tbaa !20
  %t117 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 9, i32 191, i32 1)
  store i64 12, ptr %t117, !tbaa !20
  %t118 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 10, i32 191, i32 1)
  store i64 17, ptr %t118, !tbaa !20
  %t119 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 11, i32 191, i32 1)
  store i64 22, ptr %t119, !tbaa !20
  %t120 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 12, i32 191, i32 1)
  store i64 7, ptr %t120, !tbaa !20
  %t121 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 13, i32 191, i32 1)
  store i64 12, ptr %t121, !tbaa !20
  %t122 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 14, i32 191, i32 1)
  store i64 17, ptr %t122, !tbaa !20
  %t123 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 15, i32 191, i32 1)
  store i64 22, ptr %t123, !tbaa !20
  %t124 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 16, i32 191, i32 1)
  store i64 5, ptr %t124, !tbaa !20
  %t125 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 17, i32 191, i32 1)
  store i64 9, ptr %t125, !tbaa !20
  %t126 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 18, i32 191, i32 1)
  store i64 14, ptr %t126, !tbaa !20
  %t127 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 19, i32 191, i32 1)
  store i64 20, ptr %t127, !tbaa !20
  %t128 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 20, i32 191, i32 1)
  store i64 5, ptr %t128, !tbaa !20
  %t129 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 21, i32 191, i32 1)
  store i64 9, ptr %t129, !tbaa !20
  %t130 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 22, i32 191, i32 1)
  store i64 14, ptr %t130, !tbaa !20
  %t131 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 23, i32 191, i32 1)
  store i64 20, ptr %t131, !tbaa !20
  %t132 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 24, i32 191, i32 1)
  store i64 5, ptr %t132, !tbaa !20
  %t133 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 25, i32 191, i32 1)
  store i64 9, ptr %t133, !tbaa !20
  %t134 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 26, i32 191, i32 1)
  store i64 14, ptr %t134, !tbaa !20
  %t135 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 27, i32 191, i32 1)
  store i64 20, ptr %t135, !tbaa !20
  %t136 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 28, i32 191, i32 1)
  store i64 5, ptr %t136, !tbaa !20
  %t137 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 29, i32 191, i32 1)
  store i64 9, ptr %t137, !tbaa !20
  %t138 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 30, i32 191, i32 1)
  store i64 14, ptr %t138, !tbaa !20
  %t139 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 31, i32 191, i32 1)
  store i64 20, ptr %t139, !tbaa !20
  %t140 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 32, i32 191, i32 1)
  store i64 4, ptr %t140, !tbaa !20
  %t141 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 33, i32 191, i32 1)
  store i64 11, ptr %t141, !tbaa !20
  %t142 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 34, i32 191, i32 1)
  store i64 16, ptr %t142, !tbaa !20
  %t143 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 35, i32 191, i32 1)
  store i64 23, ptr %t143, !tbaa !20
  %t144 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 36, i32 191, i32 1)
  store i64 4, ptr %t144, !tbaa !20
  %t145 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 37, i32 191, i32 1)
  store i64 11, ptr %t145, !tbaa !20
  %t146 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 38, i32 191, i32 1)
  store i64 16, ptr %t146, !tbaa !20
  %t147 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 39, i32 191, i32 1)
  store i64 23, ptr %t147, !tbaa !20
  %t148 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 40, i32 191, i32 1)
  store i64 4, ptr %t148, !tbaa !20
  %t149 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 41, i32 191, i32 1)
  store i64 11, ptr %t149, !tbaa !20
  %t150 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 42, i32 191, i32 1)
  store i64 16, ptr %t150, !tbaa !20
  %t151 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 43, i32 191, i32 1)
  store i64 23, ptr %t151, !tbaa !20
  %t152 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 44, i32 191, i32 1)
  store i64 4, ptr %t152, !tbaa !20
  %t153 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 45, i32 191, i32 1)
  store i64 11, ptr %t153, !tbaa !20
  %t154 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 46, i32 191, i32 1)
  store i64 16, ptr %t154, !tbaa !20
  %t155 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 47, i32 191, i32 1)
  store i64 23, ptr %t155, !tbaa !20
  %t156 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 48, i32 191, i32 1)
  store i64 6, ptr %t156, !tbaa !20
  %t157 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 49, i32 191, i32 1)
  store i64 10, ptr %t157, !tbaa !20
  %t158 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 50, i32 191, i32 1)
  store i64 15, ptr %t158, !tbaa !20
  %t159 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 51, i32 191, i32 1)
  store i64 21, ptr %t159, !tbaa !20
  %t160 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 52, i32 191, i32 1)
  store i64 6, ptr %t160, !tbaa !20
  %t161 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 53, i32 191, i32 1)
  store i64 10, ptr %t161, !tbaa !20
  %t162 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 54, i32 191, i32 1)
  store i64 15, ptr %t162, !tbaa !20
  %t163 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 55, i32 191, i32 1)
  store i64 21, ptr %t163, !tbaa !20
  %t164 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 56, i32 191, i32 1)
  store i64 6, ptr %t164, !tbaa !20
  %t165 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 57, i32 191, i32 1)
  store i64 10, ptr %t165, !tbaa !20
  %t166 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 58, i32 191, i32 1)
  store i64 15, ptr %t166, !tbaa !20
  %t167 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 59, i32 191, i32 1)
  store i64 21, ptr %t167, !tbaa !20
  %t168 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 60, i32 191, i32 1)
  store i64 6, ptr %t168, !tbaa !20
  %t169 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 61, i32 191, i32 1)
  store i64 10, ptr %t169, !tbaa !20
  %t170 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 62, i32 191, i32 1)
  store i64 15, ptr %t170, !tbaa !20
  %t171 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 63, i32 191, i32 1)
  store i64 21, ptr %t171, !tbaa !20
  store i64 %t107, ptr %t172
  store i64 1732584193, ptr %t173
  store i64 4023233417, ptr %t174
  store i64 2562383102, ptr %t175
  store i64 271733878, ptr %t176
  %t177 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 203, i32 1)
  store i64 %t177, ptr %t178
  store i64 0, ptr %t179
  br label %fcond_7
fcond_7:
  %t181 = load i64, ptr %t179
  %t182 = icmp slt i64 %t181, 16
  br i1 %t182, label %fbody_8, label %fend_10
fbody_8:
  store i64 %t181, ptr %t180
  %t183 = load i64, ptr %t178
  %t184 = call ptr @up_list_push_slot(i64 %t183, i32 204, i32 1)
  store i64 0, ptr %t184, !tbaa !20
  br label %fstep_9
fstep_9:
  %t185 = load i64, ptr %t179
  %t186 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t185, i64 1)
  %t187 = extractvalue {i64, i1} %t186, 0
  %t188 = extractvalue {i64, i1} %t186, 1
  store i64 %t187, ptr %t179
  br i1 %t188, label %fend_10, label %fcond_7
fend_10:
  store i64 0, ptr %t189
  br label %wcond_11
wcond_11:
  %t190 = load i64, ptr %t189
  %t191 = load i64, ptr %t23
  %t192 = icmp slt i64 %t190, %t191
  br i1 %t192, label %wbody_12, label %wend_13
wbody_12:
  store i64 0, ptr %t193
  br label %fcond_14
fcond_14:
  %t195 = load i64, ptr %t193
  %t196 = icmp slt i64 %t195, 16
  br i1 %t196, label %fbody_15, label %fend_17
fbody_15:
  store i64 %t195, ptr %t194
  %t197 = load i64, ptr %t178
  %t198 = load i64, ptr %t194
  %t199 = load i64, ptr %t26
  %t200 = load i64, ptr %t189
  %t201 = load i64, ptr %t194
  %t202 = mul i64 %t201, 4
  %t203 = add i64 %t200, %t202
  %t204 = call i64 @up_bytes_read_u32_le(i64 %t199, i64 %t203)
  %t205 = call ptr @up_list_elem_ptr_8(i64 %t197, i64 %t198, i32 209, i32 1)
  store i64 %t204, ptr %t205, !tbaa !20
  br label %fstep_16
fstep_16:
  %t206 = load i64, ptr %t193
  %t207 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t206, i64 1)
  %t208 = extractvalue {i64, i1} %t207, 0
  %t209 = extractvalue {i64, i1} %t207, 1
  store i64 %t208, ptr %t193
  br i1 %t209, label %fend_17, label %fcond_14
fend_17:
  %t210 = load i64, ptr %t173
  store i64 %t210, ptr %t211
  %t212 = load i64, ptr %t174
  store i64 %t212, ptr %t213
  %t214 = load i64, ptr %t175
  store i64 %t214, ptr %t215
  %t216 = load i64, ptr %t176
  store i64 %t216, ptr %t217
  %t218 = load i64, ptr %t106
  %t219 = call ptr @up_deref_exact(i64 %t218, i32 2147483647, i32 215, i32 1)
  %t220 = getelementptr %UpList, ptr %t219, i32 0, i32 0
  %t221 = getelementptr %UpList, ptr %t219, i32 0, i32 1
  %t222 = load ptr, ptr %t220, !tbaa !15
  %t224 = load i64, ptr %t178
  %t225 = call ptr @up_deref_exact(i64 %t224, i32 2147483647, i32 215, i32 1)
  %t226 = getelementptr %UpList, ptr %t225, i32 0, i32 0
  %t227 = getelementptr %UpList, ptr %t225, i32 0, i32 1
  %t228 = load ptr, ptr %t226, !tbaa !15
  %t229 = load i64, ptr %t227, !tbaa !15
  %t230 = load i64, ptr %t172
  %t231 = call ptr @up_deref_exact(i64 %t230, i32 2147483647, i32 215, i32 1)
  %t232 = getelementptr %UpList, ptr %t231, i32 0, i32 0
  %t233 = getelementptr %UpList, ptr %t231, i32 0, i32 1
  %t234 = load ptr, ptr %t232, !tbaa !15
  %t236 = icmp sge i64 0, 0
  %t237 = icmp sle i64 64, 64
  %t238 = and i1 %t236, %t237
  %t239 = icmp sle i64 64, 64
  %t240 = and i1 %t238, %t239
  br i1 %t240, label %fver_fast_18, label %fver_slow_19
fver_fast_18:
  store i64 0, ptr %t241
  br label %fcond_21
fcond_21:
  %t243 = load i64, ptr %t241
  %t244 = icmp slt i64 %t243, 64
  br i1 %t244, label %fbody_22, label %fver_join_20
fbody_22:
  store i64 %t243, ptr %t242
  store i64 0, ptr %t245
  store i64 0, ptr %t246
  %t247 = load i64, ptr %t242
  %t248 = icmp slt i64 %t247, 16
  br i1 %t248, label %then_24, label %else_25
then_24:
  %t249 = load i64, ptr %t213
  %t250 = load i64, ptr %t215
  %t251 = and i64 %t249, %t250
  %t252 = load i64, ptr %t213
  %t253 = xor i64 %t252, 4294967295
  %t254 = load i64, ptr %t217
  %t255 = and i64 %t253, %t254
  %t256 = or i64 %t251, %t255
  %t257 = and i64 %t256, 4294967295
  store i64 %t257, ptr %t245
  %t258 = load i64, ptr %t242
  store i64 %t258, ptr %t246
  br label %endif_26
else_25:
  %t259 = load i64, ptr %t242
  %t260 = icmp slt i64 %t259, 32
  br i1 %t260, label %then_27, label %else_28
then_27:
  %t261 = load i64, ptr %t217
  %t262 = load i64, ptr %t213
  %t263 = and i64 %t261, %t262
  %t264 = load i64, ptr %t217
  %t265 = xor i64 %t264, 4294967295
  %t266 = load i64, ptr %t215
  %t267 = and i64 %t265, %t266
  %t268 = or i64 %t263, %t267
  %t269 = and i64 %t268, 4294967295
  store i64 %t269, ptr %t245
  %t270 = load i64, ptr %t242
  %t271 = mul i64 5, %t270
  %t272 = add i64 %t271, 1
  %t273 = srem i64 %t272, 16
  store i64 %t273, ptr %t246
  br label %endif_29
else_28:
  %t274 = load i64, ptr %t242
  %t275 = icmp slt i64 %t274, 48
  br i1 %t275, label %then_30, label %else_31
then_30:
  %t276 = load i64, ptr %t213
  %t277 = load i64, ptr %t215
  %t278 = xor i64 %t276, %t277
  %t279 = load i64, ptr %t217
  %t280 = xor i64 %t278, %t279
  %t281 = and i64 %t280, 4294967295
  store i64 %t281, ptr %t245
  %t282 = load i64, ptr %t242
  %t283 = mul i64 3, %t282
  %t284 = add i64 %t283, 5
  %t285 = srem i64 %t284, 16
  store i64 %t285, ptr %t246
  br label %endif_32
else_31:
  %t286 = load i64, ptr %t215
  %t287 = load i64, ptr %t213
  %t288 = load i64, ptr %t217
  %t289 = xor i64 %t288, 4294967295
  %t290 = or i64 %t287, %t289
  %t291 = xor i64 %t286, %t290
  %t292 = and i64 %t291, 4294967295
  store i64 %t292, ptr %t245
  %t293 = load i64, ptr %t242
  %t294 = mul i64 7, %t293
  %t295 = srem i64 %t294, 16
  store i64 %t295, ptr %t246
  br label %endif_32
endif_32:
  br label %endif_29
endif_29:
  br label %endif_26
endif_26:
  %t296 = load i64, ptr %t245
  %t297 = load i64, ptr %t211
  %t298 = add i64 %t296, %t297
  %t299 = load i64, ptr %t106
  %t300 = load i64, ptr %t242
  %t301 = getelementptr inbounds i64, ptr %t222, i64 %t300
  %t302 = load i64, ptr %t301, !tbaa !20
  %t303 = add i64 %t298, %t302
  %t304 = load i64, ptr %t178
  %t305 = load i64, ptr %t246
  %t306 = call ptr @up_raw_elem_ptr_8(ptr %t228, i64 %t229, i64 %t305, i32 231, i32 1)
  %t307 = load i64, ptr %t306, !tbaa !20
  %t308 = add i64 %t303, %t307
  %t309 = and i64 %t308, 4294967295
  store i64 %t309, ptr %t245
  %t310 = load i64, ptr %t217
  store i64 %t310, ptr %t211
  %t311 = load i64, ptr %t215
  store i64 %t311, ptr %t217
  %t312 = load i64, ptr %t213
  store i64 %t312, ptr %t215
  %t313 = load i64, ptr %t213
  %t314 = load i64, ptr %t245
  %t315 = load i64, ptr %t172
  %t316 = load i64, ptr %t242
  %t317 = getelementptr inbounds i64, ptr %t234, i64 %t316
  %t318 = load i64, ptr %t317, !tbaa !20
  %t319 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t314, i64 %t318)
  %t320 = add i64 %t313, %t319
  %t321 = and i64 %t320, 4294967295
  store i64 %t321, ptr %t213
  br label %fstep_23
fstep_23:
  %t322 = load i64, ptr %t241
  %t323 = add nuw nsw i64 %t322, 1
  store i64 %t323, ptr %t241
  br label %fcond_21
fver_slow_19:
  store i64 0, ptr %t324
  br label %fcond_33
fcond_33:
  %t326 = load i64, ptr %t324
  %t327 = icmp slt i64 %t326, 64
  br i1 %t327, label %fbody_34, label %fver_join_20
fbody_34:
  store i64 %t326, ptr %t325
  store i64 0, ptr %t328
  store i64 0, ptr %t329
  %t330 = load i64, ptr %t325
  %t331 = icmp slt i64 %t330, 16
  br i1 %t331, label %then_36, label %else_37
then_36:
  %t332 = load i64, ptr %t213
  %t333 = load i64, ptr %t215
  %t334 = and i64 %t332, %t333
  %t335 = load i64, ptr %t213
  %t336 = xor i64 %t335, 4294967295
  %t337 = load i64, ptr %t217
  %t338 = and i64 %t336, %t337
  %t339 = or i64 %t334, %t338
  %t340 = and i64 %t339, 4294967295
  store i64 %t340, ptr %t328
  %t341 = load i64, ptr %t325
  store i64 %t341, ptr %t329
  br label %endif_38
else_37:
  %t342 = load i64, ptr %t325
  %t343 = icmp slt i64 %t342, 32
  br i1 %t343, label %then_39, label %else_40
then_39:
  %t344 = load i64, ptr %t217
  %t345 = load i64, ptr %t213
  %t346 = and i64 %t344, %t345
  %t347 = load i64, ptr %t217
  %t348 = xor i64 %t347, 4294967295
  %t349 = load i64, ptr %t215
  %t350 = and i64 %t348, %t349
  %t351 = or i64 %t346, %t350
  %t352 = and i64 %t351, 4294967295
  store i64 %t352, ptr %t328
  %t353 = load i64, ptr %t325
  %t354 = mul i64 5, %t353
  %t355 = add i64 %t354, 1
  %t356 = srem i64 %t355, 16
  store i64 %t356, ptr %t329
  br label %endif_41
else_40:
  %t357 = load i64, ptr %t325
  %t358 = icmp slt i64 %t357, 48
  br i1 %t358, label %then_42, label %else_43
then_42:
  %t359 = load i64, ptr %t213
  %t360 = load i64, ptr %t215
  %t361 = xor i64 %t359, %t360
  %t362 = load i64, ptr %t217
  %t363 = xor i64 %t361, %t362
  %t364 = and i64 %t363, 4294967295
  store i64 %t364, ptr %t328
  %t365 = load i64, ptr %t325
  %t366 = mul i64 3, %t365
  %t367 = add i64 %t366, 5
  %t368 = srem i64 %t367, 16
  store i64 %t368, ptr %t329
  br label %endif_44
else_43:
  %t369 = load i64, ptr %t215
  %t370 = load i64, ptr %t213
  %t371 = load i64, ptr %t217
  %t372 = xor i64 %t371, 4294967295
  %t373 = or i64 %t370, %t372
  %t374 = xor i64 %t369, %t373
  %t375 = and i64 %t374, 4294967295
  store i64 %t375, ptr %t328
  %t376 = load i64, ptr %t325
  %t377 = mul i64 7, %t376
  %t378 = srem i64 %t377, 16
  store i64 %t378, ptr %t329
  br label %endif_44
endif_44:
  br label %endif_41
endif_41:
  br label %endif_38
endif_38:
  %t379 = load i64, ptr %t328
  %t380 = load i64, ptr %t211
  %t381 = add i64 %t379, %t380
  %t382 = load i64, ptr %t106
  %t383 = load i64, ptr %t325
  %t384 = call ptr @up_raw_elem_ptr_8(ptr %t222, i64 64, i64 %t383, i32 231, i32 1)
  %t385 = load i64, ptr %t384, !tbaa !20
  %t386 = add i64 %t381, %t385
  %t387 = load i64, ptr %t178
  %t388 = load i64, ptr %t329
  %t389 = call ptr @up_raw_elem_ptr_8(ptr %t228, i64 %t229, i64 %t388, i32 231, i32 1)
  %t390 = load i64, ptr %t389, !tbaa !20
  %t391 = add i64 %t386, %t390
  %t392 = and i64 %t391, 4294967295
  store i64 %t392, ptr %t328
  %t393 = load i64, ptr %t217
  store i64 %t393, ptr %t211
  %t394 = load i64, ptr %t215
  store i64 %t394, ptr %t217
  %t395 = load i64, ptr %t213
  store i64 %t395, ptr %t215
  %t396 = load i64, ptr %t213
  %t397 = load i64, ptr %t328
  %t398 = load i64, ptr %t172
  %t399 = load i64, ptr %t325
  %t400 = call ptr @up_raw_elem_ptr_8(ptr %t234, i64 64, i64 %t399, i32 235, i32 1)
  %t401 = load i64, ptr %t400, !tbaa !20
  %t402 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t397, i64 %t401)
  %t403 = add i64 %t396, %t402
  %t404 = and i64 %t403, 4294967295
  store i64 %t404, ptr %t213
  br label %fstep_35
fstep_35:
  %t405 = load i64, ptr %t324
  %t406 = add i64 %t405, 1
  store i64 %t406, ptr %t324
  br label %fcond_33
fver_join_20:
  %t407 = load i64, ptr %t173
  %t408 = load i64, ptr %t211
  %t409 = add i64 %t407, %t408
  %t410 = and i64 %t409, 4294967295
  store i64 %t410, ptr %t173
  %t411 = load i64, ptr %t174
  %t412 = load i64, ptr %t213
  %t413 = add i64 %t411, %t412
  %t414 = and i64 %t413, 4294967295
  store i64 %t414, ptr %t174
  %t415 = load i64, ptr %t175
  %t416 = load i64, ptr %t215
  %t417 = add i64 %t415, %t416
  %t418 = and i64 %t417, 4294967295
  store i64 %t418, ptr %t175
  %t419 = load i64, ptr %t176
  %t420 = load i64, ptr %t217
  %t421 = add i64 %t419, %t420
  %t422 = and i64 %t421, 4294967295
  store i64 %t422, ptr %t176
  %t423 = load i64, ptr %t189
  %t424 = add i64 %t423, 64
  store i64 %t424, ptr %t189
  br label %wcond_11
wend_13:
  %t425 = call i64 @up_bytes_alloc(i64 16)
  call void @up_mark_shared(i64 %t425)
  call void @up_promote(i64 %t425, i32 %t1)
  store i64 %t425, ptr %t426
  %t427 = load i64, ptr %t426
  %t428 = load i64, ptr %t173
  %t429 = call i64 @up_bytes_write_u32_le(i64 %t427, i64 0, i64 %t428)
  %t430 = load i64, ptr %t426
  %t431 = load i64, ptr %t174
  %t432 = call i64 @up_bytes_write_u32_le(i64 %t430, i64 4, i64 %t431)
  %t433 = load i64, ptr %t426
  %t434 = load i64, ptr %t175
  %t435 = call i64 @up_bytes_write_u32_le(i64 %t433, i64 8, i64 %t434)
  %t436 = load i64, ptr %t426
  %t437 = load i64, ptr %t176
  %t438 = call i64 @up_bytes_write_u32_le(i64 %t436, i64 12, i64 %t437)
  %t439 = load i64, ptr %t426
  %t440 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t439, i32 %t440)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t439
}

define internal ptr @up_crypto_md5_hex_bytes(i64 %p0) {
entry:
  %t2 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_crypto_md5_bytes(i64 %t3)
  %t5 = call ptr @up_bytes_to_hex(i64 %t4)
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t5, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t5
}

define internal i64 @up_rt_crypto_core_rtAeadTagBytes(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t11 = alloca i64
  %t14 = alloca i64
  %t24 = alloca i64
  %t36 = alloca i64
  %t53 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load i64, ptr %t3
  %t7 = call i64 @up_bytes_len(i64 %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t4
  %t10 = call i64 @up_bytes_len(i64 %t9)
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t5
  %t13 = call i64 @up_bytes_len(i64 %t12)
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t8
  %t16 = add i64 8, %t15
  %t17 = add i64 %t16, 8
  %t18 = load i64, ptr %t11
  %t19 = add i64 %t17, %t18
  %t20 = add i64 %t19, 8
  %t21 = load i64, ptr %t14
  %t22 = add i64 %t20, %t21
  %t23 = call i64 @up_bytes_alloc(i64 %t22)
  call void @up_mark_shared(i64 %t23)
  call void @up_promote(i64 %t23, i32 %t1)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t24
  %t26 = load i64, ptr %t8
  %t27 = call i64 @up_bytes_write_i64_le(i64 %t25, i64 0, i64 %t26)
  %t28 = load i64, ptr %t8
  %t29 = icmp sgt i64 %t28, 0
  br i1 %t29, label %then_1, label %endif_3
then_1:
  %t30 = load i64, ptr %t24
  %t31 = load i64, ptr %t3
  %t32 = load i64, ptr %t8
  %t33 = call i64 @up_bytes_copy_from(i64 %t30, i64 8, i64 %t31, i64 0, i64 %t32)
  br label %endif_3
endif_3:
  %t34 = load i64, ptr %t8
  %t35 = add i64 8, %t34
  store i64 %t35, ptr %t36
  %t37 = load i64, ptr %t24
  %t38 = load i64, ptr %t36
  %t39 = load i64, ptr %t11
  %t40 = call i64 @up_bytes_write_i64_le(i64 %t37, i64 %t38, i64 %t39)
  %t41 = load i64, ptr %t11
  %t42 = icmp sgt i64 %t41, 0
  br i1 %t42, label %then_4, label %endif_6
then_4:
  %t43 = load i64, ptr %t24
  %t44 = load i64, ptr %t36
  %t45 = add i64 %t44, 8
  %t46 = load i64, ptr %t4
  %t47 = load i64, ptr %t11
  %t48 = call i64 @up_bytes_copy_from(i64 %t43, i64 %t45, i64 %t46, i64 0, i64 %t47)
  br label %endif_6
endif_6:
  %t49 = load i64, ptr %t36
  %t50 = add i64 %t49, 8
  %t51 = load i64, ptr %t11
  %t52 = add i64 %t50, %t51
  store i64 %t52, ptr %t53
  %t54 = load i64, ptr %t24
  %t55 = load i64, ptr %t53
  %t56 = load i64, ptr %t14
  %t57 = call i64 @up_bytes_write_i64_le(i64 %t54, i64 %t55, i64 %t56)
  %t58 = load i64, ptr %t14
  %t59 = icmp sgt i64 %t58, 0
  br i1 %t59, label %then_7, label %endif_9
then_7:
  %t60 = load i64, ptr %t24
  %t61 = load i64, ptr %t53
  %t62 = add i64 %t61, 8
  %t63 = load i64, ptr %t5
  %t64 = load i64, ptr %t14
  %t65 = call i64 @up_bytes_copy_from(i64 %t60, i64 %t62, i64 %t63, i64 0, i64 %t64)
  br label %endif_9
endif_9:
  %t66 = load i64, ptr %t2
  %t67 = load i64, ptr %t24
  %t68 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t66, i64 %t67)
  %t69 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t68, i32 %t69)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t68
}

define internal i64 @up_crypto_aead_seal_bytes(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t10 = alloca i64
  %t15 = alloca i64
  %t19 = alloca i64
  %t24 = alloca i64
  %t30 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = call i64 @up_bytes_from_str(ptr @.us_rt_crypto_core.1)
  %t7 = load i64, ptr %t2
  %t8 = call i64 @up_bytes_concat(i64 %t6, i64 %t7)
  %t9 = call i64 @up_crypto_sha256_bytes(i64 %t8)
  call void @up_mark_shared(i64 %t9)
  call void @up_promote(i64 %t9, i32 %t1)
  store i64 %t9, ptr %t10
  %t11 = call i64 @up_bytes_from_str(ptr @.us_rt_crypto_core.2)
  %t12 = load i64, ptr %t2
  %t13 = call i64 @up_bytes_concat(i64 %t11, i64 %t12)
  %t14 = call i64 @up_crypto_sha256_bytes(i64 %t13)
  call void @up_mark_shared(i64 %t14)
  call void @up_promote(i64 %t14, i32 %t1)
  store i64 %t14, ptr %t15
  %t16 = load i64, ptr %t3
  %t17 = call i64 @up_crypto_sha256_bytes(i64 %t16)
  %t18 = call i64 @up_bytes_slice(i64 %t17, i64 0, i64 12)
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t10
  %t21 = load i64, ptr %t19
  %t22 = load i64, ptr %t5
  %t23 = call i64 @up_crypto_chacha20_xor_bytes(i64 %t20, i64 %t21, i64 1, i64 %t22)
  call void @up_mark_shared(i64 %t23)
  call void @up_promote(i64 %t23, i32 %t1)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t15
  %t26 = load i64, ptr %t3
  %t27 = load i64, ptr %t4
  %t28 = load i64, ptr %t24
  %t29 = call i64 @up_rt_crypto_core_rtAeadTagBytes(i64 %t25, i64 %t26, i64 %t27, i64 %t28)
  call void @up_mark_shared(i64 %t29)
  call void @up_promote(i64 %t29, i32 %t1)
  store i64 %t29, ptr %t30
  %t31 = load i64, ptr %t30
  %t32 = load i64, ptr %t24
  %t33 = call i64 @up_bytes_concat(i64 %t31, i64 %t32)
  %t34 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t33, i32 %t34)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t33
}

define internal i1 @up_crypto_aead_verify_bytes(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t13 = alloca i64
  %t16 = alloca i64
  %t21 = alloca i64
  %t27 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytes_len(i64 %t6)
  %t8 = icmp slt i64 %t7, 32
  br i1 %t8, label %then_1, label %endif_3
then_1:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_3:
  %t9 = call i64 @up_bytes_from_str(ptr @.us_rt_crypto_core.3)
  %t10 = load i64, ptr %t2
  %t11 = call i64 @up_bytes_concat(i64 %t9, i64 %t10)
  %t12 = call i64 @up_crypto_sha256_bytes(i64 %t11)
  call void @up_mark_shared(i64 %t12)
  call void @up_promote(i64 %t12, i32 %t1)
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t5
  %t15 = call i64 @up_bytes_slice(i64 %t14, i64 0, i64 32)
  store i64 %t15, ptr %t16
  %t17 = load i64, ptr %t5
  %t18 = load i64, ptr %t5
  %t19 = call i64 @up_bytes_len(i64 %t18)
  %t20 = call i64 @up_bytes_slice(i64 %t17, i64 32, i64 %t19)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t13
  %t23 = load i64, ptr %t3
  %t24 = load i64, ptr %t4
  %t25 = load i64, ptr %t21
  %t26 = call i64 @up_rt_crypto_core_rtAeadTagBytes(i64 %t22, i64 %t23, i64 %t24, i64 %t25)
  call void @up_mark_shared(i64 %t26)
  call void @up_promote(i64 %t26, i32 %t1)
  store i64 %t26, ptr %t27
  %t28 = load i64, ptr %t16
  %t29 = load i64, ptr %t27
  %t30 = call i1 @up_crypto_const_eq_bytes(i64 %t28, i64 %t29)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t30
}

define internal i64 @up_crypto_aead_open_bytes(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t19 = alloca i64
  %t23 = alloca i64
  %t28 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load i64, ptr %t2
  %t7 = load i64, ptr %t3
  %t8 = load i64, ptr %t4
  %t9 = load i64, ptr %t5
  %t10 = call i1 @up_crypto_aead_verify_bytes(i64 %t6, i64 %t7, i64 %t8, i64 %t9)
  %t11 = xor i1 %t10, true
  br i1 %t11, label %then_1, label %endif_3
then_1:
  %t12 = call i32 @up_scope_enter()
  %t13 = call i64 @up_bytes_alloc(i64 0)
  %t14 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t13, i32 %t14)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t13
endif_3:
  %t15 = call i64 @up_bytes_from_str(ptr @.us_rt_crypto_core.4)
  %t16 = load i64, ptr %t2
  %t17 = call i64 @up_bytes_concat(i64 %t15, i64 %t16)
  %t18 = call i64 @up_crypto_sha256_bytes(i64 %t17)
  call void @up_mark_shared(i64 %t18)
  call void @up_promote(i64 %t18, i32 %t1)
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t3
  %t21 = call i64 @up_crypto_sha256_bytes(i64 %t20)
  %t22 = call i64 @up_bytes_slice(i64 %t21, i64 0, i64 12)
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t5
  %t25 = load i64, ptr %t5
  %t26 = call i64 @up_bytes_len(i64 %t25)
  %t27 = call i64 @up_bytes_slice(i64 %t24, i64 32, i64 %t26)
  store i64 %t27, ptr %t28
  %t29 = load i64, ptr %t19
  %t30 = load i64, ptr %t23
  %t31 = load i64, ptr %t28
  %t32 = call i64 @up_crypto_chacha20_xor_bytes(i64 %t29, i64 %t30, i64 1, i64 %t31)
  %t33 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t32, i32 %t33)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t32
}

; === Self-hosted runtime module: runtime/up/fs_os_core.up ===
@.us_rt_fs_os_core.1 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.2 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.3 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.4 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.5 = private unnamed_addr constant [8 x i8] c"windows\00", align 1
@.us_rt_fs_os_core.6 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.7 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_fs_os_core.8 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.9 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.10 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.11 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.12 = private unnamed_addr constant [5 x i8] c"PATH\00", align 1
@.us_rt_fs_os_core.13 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.14 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.15 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_fs_os_core.16 = private unnamed_addr constant [2 x i8] c";\00", align 1
@.us_rt_fs_os_core.17 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.18 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_fs_os_core.19 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.20 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.21 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.22 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.23 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.24 = private unnamed_addr constant [1 x i8] c"\00", align 1

define internal i1 @up_rt_fs_os_core_rtFileRemoveAllDepth(ptr %p0, i64 %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t4 = alloca i1
  %t33 = alloca i64
  %t34 = alloca i1
  %t37 = alloca i64
  %t38 = alloca i64
  %t50 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load ptr, ptr %t2
  %t7 = call i32 @up_str_cmp(ptr %t5, ptr @.us_rt_fs_os_core.1)
  %t6 = icmp eq i32 %t7, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t8 = load i64, ptr %t3
  %t9 = icmp sgt i64 %t8, 128
  store i1 %t9, ptr %t4
  br label %send_2
send_2:
  %t10 = load i1, ptr %t4
  br i1 %t10, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_5:
  %t11 = load ptr, ptr %t2
  %t12 = call i1 @up_file_is_symlink(ptr %t11)
  br i1 %t12, label %then_6, label %endif_8
then_6:
  %t13 = call i32 @up_scope_enter()
  %t14 = load ptr, ptr %t2
  %t15 = call i1 @up_file_remove(ptr %t14)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t15
endif_8:
  %t16 = load ptr, ptr %t2
  %t17 = call i1 @up_fs_exists(ptr %t16)
  %t18 = xor i1 %t17, true
  br i1 %t18, label %then_9, label %endif_11
then_9:
  call void @up_scope_exit(i32 %t1)
  ret i1 true
endif_11:
  %t19 = load ptr, ptr %t2
  %t20 = call i1 @up_fs_is_dir(ptr %t19)
  %t21 = xor i1 %t20, true
  br i1 %t21, label %then_12, label %endif_14
then_12:
  %t22 = call i32 @up_scope_enter()
  %t23 = load ptr, ptr %t2
  %t24 = call i1 @up_file_remove(ptr %t23)
  %t25 = xor i1 %t24, true
  br i1 %t25, label %then_15, label %endif_17
then_15:
  %t26 = call i32 @up_scope_enter()
  %t27 = load ptr, ptr %t2
  %t28 = call i1 @up_file_chmod(ptr %t27, i64 438)
  %t29 = load ptr, ptr %t2
  %t30 = call i1 @up_file_remove(ptr %t29)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t30
endif_17:
  call void @up_scope_exit(i32 %t1)
  ret i1 true
endif_14:
  %t31 = load ptr, ptr %t2
  %t32 = call i64 @up_fs_list_dir(ptr %t31)
  call void @up_mark_shared(i64 %t32)
  call void @up_promote(i64 %t32, i32 %t1)
  store i64 %t32, ptr %t33
  store i1 true, ptr %t34
  %t35 = load i64, ptr %t33
  %t36 = call i64 @up_list_len(i64 %t35, i32 22, i32 1)
  store i64 0, ptr %t37
  br label %fcond_18
fcond_18:
  %t39 = load i64, ptr %t37
  %t40 = icmp slt i64 %t39, %t36
  br i1 %t40, label %fbody_19, label %fend_21
fbody_19:
  store i64 %t39, ptr %t38
  %t41 = call i32 @up_scope_enter()
  %t42 = load ptr, ptr %t2
  %t43 = call ptr @up_str_concat(ptr %t42, ptr @.us_rt_fs_os_core.2)
  %t44 = load i64, ptr %t33
  %t45 = load i64, ptr %t38
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t44, i64 %t45, i32 23, i32 1)
  %t47 = load i64, ptr %t46, !tbaa !20
  %t48 = inttoptr i64 %t47 to ptr
  %t49 = call ptr @up_str_concat(ptr %t43, ptr %t48)
  store ptr %t49, ptr %t50
  %t51 = load ptr, ptr %t50
  store ptr null, ptr %t50
  %t52 = load i64, ptr %t3
  %t53 = add i64 %t52, 1
  %t54 = call i1 @up_rt_fs_os_core_rtFileRemoveAllDepth(ptr %t51, i64 %t53)
  %t55 = xor i1 %t54, true
  br i1 %t55, label %then_22, label %endif_24
then_22:
  store i1 false, ptr %t34
  br label %endif_24
endif_24:
  call void @up_scope_exit(i32 %t41)
  br label %fstep_20
fstep_20:
  %t56 = load i64, ptr %t37
  %t57 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t56, i64 1)
  %t58 = extractvalue {i64, i1} %t57, 0
  %t59 = extractvalue {i64, i1} %t57, 1
  store i64 %t58, ptr %t37
  br i1 %t59, label %fend_21, label %fcond_18
fend_21:
  %t60 = load ptr, ptr %t2
  %t61 = call i1 @up_fs_rmdir(ptr %t60)
  %t62 = xor i1 %t61, true
  br i1 %t62, label %then_25, label %endif_27
then_25:
  store i1 false, ptr %t34
  br label %endif_27
endif_27:
  %t63 = load i1, ptr %t34
  call void @up_scope_exit(i32 %t1)
  ret i1 %t63
}

define internal i1 @up_file_remove_all(ptr %p0) {
entry:
  %t2 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t4 = call i1 @up_rt_fs_os_core_rtFileRemoveAllDepth(ptr %t3, i64 0)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t4
}

define internal ptr @up_os_look_path(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t10 = alloca i1
  %t11 = alloca i1
  %t18 = alloca i1
  %t27 = alloca i1
  %t28 = alloca i1
  %t45 = alloca ptr
  %t50 = alloca ptr
  %t57 = alloca i64
  %t60 = alloca i64
  %t61 = alloca i64
  %t71 = alloca ptr
  %t77 = alloca ptr
  %t78 = alloca i1
  %t98 = alloca ptr
  %t99 = alloca i1
  %t108 = alloca i1
  %t118 = alloca ptr
  %t119 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t5 = call i32 @up_str_cmp(ptr %t3, ptr @.us_rt_fs_os_core.3)
  %t4 = icmp eq i32 %t5, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.4, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.4
endif_3:
  %t7 = call ptr @up_os_platform()
  %t9 = call i32 @up_str_cmp(ptr %t7, ptr @.us_rt_fs_os_core.5)
  %t8 = icmp eq i32 %t9, 0
  store i1 %t8, ptr %t10
  %t12 = load ptr, ptr %t2
  %t13 = call i1 @up_str_contains(ptr %t12, ptr @.us_rt_fs_os_core.6)
  store i1 %t13, ptr %t11
  br i1 %t13, label %send_5, label %srhs_4
srhs_4:
  %t14 = load ptr, ptr %t2
  %t15 = call i1 @up_str_contains(ptr %t14, ptr @.us_rt_fs_os_core.7)
  store i1 %t15, ptr %t11
  br label %send_5
send_5:
  %t16 = load i1, ptr %t11
  br i1 %t16, label %then_6, label %endif_8
then_6:
  %t17 = call i32 @up_scope_enter()
  %t19 = load ptr, ptr %t2
  %t20 = call i1 @up_fs_exists(ptr %t19)
  store i1 %t20, ptr %t18
  br i1 %t20, label %srhs_9, label %send_10
srhs_9:
  %t21 = load ptr, ptr %t2
  %t22 = call i1 @up_fs_is_dir(ptr %t21)
  %t23 = xor i1 %t22, true
  store i1 %t23, ptr %t18
  br label %send_10
send_10:
  %t24 = load i1, ptr %t18
  br i1 %t24, label %then_11, label %endif_13
then_11:
  %t25 = load ptr, ptr %t2
  %t26 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t25, i32 %t26)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t25
endif_13:
  %t29 = load i1, ptr %t10
  store i1 %t29, ptr %t28
  br i1 %t29, label %srhs_14, label %send_15
srhs_14:
  %t30 = load ptr, ptr %t2
  %t31 = call ptr @up_str_to_lower(ptr %t30)
  %t32 = call i1 @up_str_ends_with(ptr %t31, ptr @.us_rt_fs_os_core.8)
  %t33 = xor i1 %t32, true
  store i1 %t33, ptr %t28
  br label %send_15
send_15:
  %t34 = load i1, ptr %t28
  store i1 %t34, ptr %t27
  br i1 %t34, label %srhs_16, label %send_17
srhs_16:
  %t35 = load ptr, ptr %t2
  %t36 = call ptr @up_str_concat(ptr %t35, ptr @.us_rt_fs_os_core.9)
  %t37 = call i1 @up_fs_exists(ptr %t36)
  store i1 %t37, ptr %t27
  br label %send_17
send_17:
  %t38 = load i1, ptr %t27
  br i1 %t38, label %then_18, label %endif_20
then_18:
  %t39 = call i32 @up_scope_enter()
  %t40 = load ptr, ptr %t2
  %t41 = call ptr @up_str_concat(ptr %t40, ptr @.us_rt_fs_os_core.10)
  %t42 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t41, i32 %t42)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t41
endif_20:
  %t43 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.11, i32 %t43)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.11
endif_8:
  %t44 = call ptr @up_env_get(ptr @.us_rt_fs_os_core.12)
  call void @up_str_mark_shared(ptr %t44)
  call void @up_str_promote(ptr %t44, i32 %t1)
  store ptr %t44, ptr %t45
  %t46 = load ptr, ptr %t45
  %t48 = call i32 @up_str_cmp(ptr %t46, ptr @.us_rt_fs_os_core.13)
  %t47 = icmp eq i32 %t48, 0
  br i1 %t47, label %then_21, label %endif_23
then_21:
  %t49 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.14, i32 %t49)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.14
endif_23:
  store ptr @.us_rt_fs_os_core.15, ptr %t50
  %t51 = load i1, ptr %t10
  br i1 %t51, label %then_24, label %endif_26
then_24:
  %t52 = load ptr, ptr %t50
  %t53 = call ptr @up_str_overwrite(ptr %t52, ptr @.us_rt_fs_os_core.16, i32 %t1, i1 0)
  store ptr %t53, ptr %t50
  br label %endif_26
endif_26:
  %t54 = load ptr, ptr %t45
  %t55 = load ptr, ptr %t50
  %t56 = call i64 @up_str_split(ptr %t54, ptr %t55)
  store i64 %t56, ptr %t57
  %t58 = load i64, ptr %t57
  %t59 = call i64 @up_list_len(i64 %t58, i32 51, i32 1)
  store i64 0, ptr %t60
  br label %fcond_27
fcond_27:
  %t62 = load i64, ptr %t60
  %t63 = icmp slt i64 %t62, %t59
  br i1 %t63, label %fbody_28, label %fend_30
fbody_28:
  store i64 %t62, ptr %t61
  %t64 = call i32 @up_scope_enter()
  %t65 = load i64, ptr %t57
  %t66 = load i64, ptr %t61
  %t67 = call ptr @up_list_elem_ptr_8(i64 %t65, i64 %t66, i32 52, i32 1)
  %t68 = load i64, ptr %t67, !tbaa !20
  %t69 = inttoptr i64 %t68 to ptr
  %t70 = call ptr @up_str_trim(ptr %t69)
  call void @up_str_promote(ptr %t70, i32 %t64)
  store ptr %t70, ptr %t71
  %t72 = load ptr, ptr %t71
  %t74 = call i32 @up_str_cmp(ptr %t72, ptr @.us_rt_fs_os_core.17)
  %t73 = icmp eq i32 %t74, 0
  br i1 %t73, label %then_31, label %endif_33
then_31:
  call void @up_scope_exit(i32 %t64)
  br label %fstep_29
endif_33:
  %t75 = load ptr, ptr %t71
  %t76 = call ptr @up_str_replace(ptr %t75, ptr @.us_rt_fs_os_core.18, ptr @.us_rt_fs_os_core.19)
  call void @up_str_promote(ptr %t76, i32 %t64)
  store ptr %t76, ptr %t77
  br label %wcond_34
wcond_34:
  %t79 = load ptr, ptr %t77
  %t80 = call i64 @up_str_len(ptr %t79)
  %t81 = icmp sgt i64 %t80, 1
  store i1 %t81, ptr %t78
  br i1 %t81, label %srhs_37, label %send_38
srhs_37:
  %t82 = load ptr, ptr %t77
  %t83 = call i1 @up_str_ends_with(ptr %t82, ptr @.us_rt_fs_os_core.20)
  store i1 %t83, ptr %t78
  br label %send_38
send_38:
  %t84 = load i1, ptr %t78
  br i1 %t84, label %wbody_35, label %wend_36
wbody_35:
  %t85 = call i32 @up_scope_enter()
  %t86 = load ptr, ptr %t77
  %t87 = load ptr, ptr %t77
  %t88 = call i64 @up_str_len(ptr %t87)
  %t89 = sub i64 %t88, 1
  %t90 = call %UpSpan @up_str_read_n(ptr %t86, i64 0, i64 %t89, i32 56, i32 1)
  %t91 = call ptr @up_span_to_str(%UpSpan %t90)
  %t92 = load ptr, ptr %t77
  %t93 = call ptr @up_str_overwrite(ptr %t92, ptr %t91, i32 %t64, i1 0)
  store ptr %t93, ptr %t77
  call void @up_scope_exit(i32 %t85)
  br label %wcond_34
wend_36:
  %t94 = load ptr, ptr %t77
  %t95 = call ptr @up_str_concat(ptr %t94, ptr @.us_rt_fs_os_core.21)
  %t96 = load ptr, ptr %t2
  %t97 = call ptr @up_str_concat(ptr %t95, ptr %t96)
  store ptr %t97, ptr %t98
  %t100 = load ptr, ptr %t98
  %t101 = call i1 @up_fs_exists(ptr %t100)
  store i1 %t101, ptr %t99
  br i1 %t101, label %srhs_39, label %send_40
srhs_39:
  %t102 = load ptr, ptr %t98
  %t103 = call i1 @up_fs_is_dir(ptr %t102)
  %t104 = xor i1 %t103, true
  store i1 %t104, ptr %t99
  br label %send_40
send_40:
  %t105 = load i1, ptr %t99
  br i1 %t105, label %then_41, label %endif_43
then_41:
  %t106 = load ptr, ptr %t98
  %t107 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t106, i32 %t107)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t106
endif_43:
  %t109 = load i1, ptr %t10
  store i1 %t109, ptr %t108
  br i1 %t109, label %srhs_44, label %send_45
srhs_44:
  %t110 = load ptr, ptr %t2
  %t111 = call ptr @up_str_to_lower(ptr %t110)
  %t112 = call i1 @up_str_ends_with(ptr %t111, ptr @.us_rt_fs_os_core.22)
  %t113 = xor i1 %t112, true
  store i1 %t113, ptr %t108
  br label %send_45
send_45:
  %t114 = load i1, ptr %t108
  br i1 %t114, label %then_46, label %endif_48
then_46:
  %t115 = call i32 @up_scope_enter()
  %t116 = load ptr, ptr %t98
  %t117 = call ptr @up_str_concat(ptr %t116, ptr @.us_rt_fs_os_core.23)
  store ptr %t117, ptr %t118
  %t120 = load ptr, ptr %t118
  %t121 = call i1 @up_fs_exists(ptr %t120)
  store i1 %t121, ptr %t119
  br i1 %t121, label %srhs_49, label %send_50
srhs_49:
  %t122 = load ptr, ptr %t118
  %t123 = call i1 @up_fs_is_dir(ptr %t122)
  %t124 = xor i1 %t123, true
  store i1 %t124, ptr %t119
  br label %send_50
send_50:
  %t125 = load i1, ptr %t119
  br i1 %t125, label %then_51, label %endif_53
then_51:
  %t126 = load ptr, ptr %t118
  %t127 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t126, i32 %t127)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t126
endif_53:
  call void @up_scope_exit(i32 %t115)
  br label %endif_48
endif_48:
  call void @up_scope_exit(i32 %t64)
  br label %fstep_29
fstep_29:
  %t128 = load i64, ptr %t60
  %t129 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t128, i64 1)
  %t130 = extractvalue {i64, i1} %t129, 0
  %t131 = extractvalue {i64, i1} %t129, 1
  store i64 %t130, ptr %t60
  br i1 %t131, label %fend_30, label %fcond_27
fend_30:
  %t132 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.24, i32 %t132)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.24
}

; === Self-hosted runtime module: runtime/up/hash_core.up ===
define internal i1 @up_crypto_const_eq(ptr %p0, ptr %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca ptr
  %t5 = alloca i64
  %t8 = alloca i64
  %t12 = alloca i64
  %t14 = alloca i64
  %t22 = alloca %UpSpan
  %t26 = alloca %UpSpan
  %t28 = alloca i64
  %t29 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  store ptr %p1, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load ptr, ptr %t2
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  %t10 = load i64, ptr %t8
  %t11 = xor i64 %t9, %t10
  store i64 %t11, ptr %t12
  %t13 = load i64, ptr %t5
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t8
  %t16 = load i64, ptr %t14
  %t17 = icmp slt i64 %t15, %t16
  br i1 %t17, label %then_1, label %endif_3
then_1:
  %t18 = load i64, ptr %t8
  store i64 %t18, ptr %t14
  br label %endif_3
endif_3:
  %t19 = load ptr, ptr %t1
  %t20 = load i64, ptr %t5
  %t21 = call %UpSpan @up_str_read_n(ptr %t19, i64 0, i64 %t20, i32 12, i32 1)
  store %UpSpan %t21, ptr %t22
  %t23 = load ptr, ptr %t2
  %t24 = load i64, ptr %t8
  %t25 = call %UpSpan @up_str_read_n(ptr %t23, i64 0, i64 %t24, i32 13, i32 1)
  store %UpSpan %t25, ptr %t26
  %t27 = load i64, ptr %t14
  store i64 0, ptr %t28
  br label %fcond_4
fcond_4:
  %t30 = load i64, ptr %t28
  %t31 = icmp slt i64 %t30, %t27
  br i1 %t31, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t30, ptr %t29
  %t32 = load i64, ptr %t12
  %t33 = load %UpSpan, ptr %t22
  %t34 = load i64, ptr %t29
  %t35 = call i64 @up_span_byte_at(%UpSpan %t33, i64 %t34, i32 15, i32 1)
  %t36 = load %UpSpan, ptr %t26
  %t37 = load i64, ptr %t29
  %t38 = call i64 @up_span_byte_at(%UpSpan %t36, i64 %t37, i32 15, i32 1)
  %t39 = xor i64 %t35, %t38
  %t40 = or i64 %t32, %t39
  store i64 %t40, ptr %t12
  br label %fstep_6
fstep_6:
  %t41 = load i64, ptr %t28
  %t42 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t41, i64 1)
  %t43 = extractvalue {i64, i1} %t42, 0
  %t44 = extractvalue {i64, i1} %t42, 1
  store i64 %t43, ptr %t28
  br i1 %t44, label %fend_7, label %fcond_4
fend_7:
  %t45 = load i64, ptr %t12
  %t46 = icmp eq i64 %t45, 0
  ret i1 %t46
}

define internal i64 @up_hash_mix64(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t8 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = load i64, ptr %t1
  %t5 = and i64 30, 63
  %t4 = ashr i64 %t3, %t5
  %t6 = and i64 %t4, 17179869183
  %t7 = xor i64 %t2, %t6
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = sub i64 0, 4658895280553007687
  %t11 = mul i64 %t9, %t10
  store i64 %t11, ptr %t8
  %t12 = load i64, ptr %t8
  %t13 = load i64, ptr %t8
  %t15 = and i64 27, 63
  %t14 = ashr i64 %t13, %t15
  %t16 = and i64 %t14, 137438953471
  %t17 = xor i64 %t12, %t16
  store i64 %t17, ptr %t8
  %t18 = load i64, ptr %t8
  %t19 = sub i64 0, 7723592293110705685
  %t20 = mul i64 %t18, %t19
  store i64 %t20, ptr %t8
  %t21 = load i64, ptr %t8
  %t22 = load i64, ptr %t8
  %t24 = and i64 31, 63
  %t23 = ashr i64 %t22, %t24
  %t25 = and i64 %t23, 8589934591
  %t26 = xor i64 %t21, %t25
  ret i64 %t26
}

define internal i64 @up_hash_fnv1a_up(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t3 = alloca i64
  %t6 = alloca i64
  %t10 = alloca %UpSpan
  %t12 = alloca i64
  %t13 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = sub i64 0, 3750763034362895579
  store i64 %t2, ptr %t3
  %t4 = load ptr, ptr %t1
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load ptr, ptr %t1
  %t8 = load i64, ptr %t6
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 35, i32 1)
  store %UpSpan %t9, ptr %t10
  %t11 = load i64, ptr %t6
  store i64 0, ptr %t12
  br label %fcond_1
fcond_1:
  %t14 = load i64, ptr %t12
  %t15 = icmp slt i64 %t14, %t11
  br i1 %t15, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t14, ptr %t13
  %t16 = load i64, ptr %t3
  %t17 = load %UpSpan, ptr %t10
  %t18 = load i64, ptr %t13
  %t19 = call i64 @up_span_byte_at(%UpSpan %t17, i64 %t18, i32 37, i32 1)
  %t20 = xor i64 %t16, %t19
  %t21 = mul i64 %t20, 1099511628211
  store i64 %t21, ptr %t3
  br label %fstep_3
fstep_3:
  %t22 = load i64, ptr %t12
  %t23 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t22, i64 1)
  %t24 = extractvalue {i64, i1} %t23, 0
  %t25 = extractvalue {i64, i1} %t23, 1
  store i64 %t24, ptr %t12
  br i1 %t25, label %fend_4, label %fcond_1
fend_4:
  %t26 = load i64, ptr %t3
  ret i64 %t26
}

define internal i64 @up_adler32_up(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t3 = alloca i64
  %t6 = alloca i64
  %t10 = alloca %UpSpan
  %t12 = alloca i64
  %t13 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 1, ptr %t2
  store i64 0, ptr %t3
  %t4 = load ptr, ptr %t1
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load ptr, ptr %t1
  %t8 = load i64, ptr %t6
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 48, i32 1)
  store %UpSpan %t9, ptr %t10
  %t11 = load i64, ptr %t6
  store i64 0, ptr %t12
  br label %fcond_1
fcond_1:
  %t14 = load i64, ptr %t12
  %t15 = icmp slt i64 %t14, %t11
  br i1 %t15, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t14, ptr %t13
  %t16 = load i64, ptr %t2
  %t17 = load %UpSpan, ptr %t10
  %t18 = load i64, ptr %t13
  %t19 = call i64 @up_span_byte_at(%UpSpan %t17, i64 %t18, i32 50, i32 1)
  %t20 = add i64 %t16, %t19
  %t21 = srem i64 %t20, 65521
  store i64 %t21, ptr %t2
  %t22 = load i64, ptr %t3
  %t23 = load i64, ptr %t2
  %t24 = add i64 %t22, %t23
  %t25 = srem i64 %t24, 65521
  store i64 %t25, ptr %t3
  br label %fstep_3
fstep_3:
  %t26 = load i64, ptr %t12
  %t27 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t26, i64 1)
  %t28 = extractvalue {i64, i1} %t27, 0
  %t29 = extractvalue {i64, i1} %t27, 1
  store i64 %t28, ptr %t12
  br i1 %t29, label %fend_4, label %fcond_1
fend_4:
  %t30 = load i64, ptr %t3
  %t32 = and i64 16, 63
  %t31 = shl i64 %t30, %t32
  %t33 = load i64, ptr %t2
  %t34 = or i64 %t31, %t33
  ret i64 %t34
}

; === Self-hosted runtime module: runtime/up/http_core.up ===
@.us_rt_http_core.1 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.2 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.3 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.4 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.5 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.6 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.7 = private unnamed_addr constant [12 x i8] c"libssl.so.3\00", align 1
@.us_rt_http_core.8 = private unnamed_addr constant [14 x i8] c"libssl.so.1.1\00", align 1
@.us_rt_http_core.9 = private unnamed_addr constant [10 x i8] c"libssl.so\00", align 1
@.us_rt_http_core.10 = private unnamed_addr constant [47 x i8] c"/opt/homebrew/opt/openssl@3/lib/libssl.3.dylib\00", align 1
@.us_rt_http_core.11 = private unnamed_addr constant [44 x i8] c"/usr/local/opt/openssl@3/lib/libssl.3.dylib\00", align 1
@.us_rt_http_core.12 = private unnamed_addr constant [15 x i8] c"libssl.3.dylib\00", align 1
@.us_rt_http_core.13 = private unnamed_addr constant [13 x i8] c"libssl.dylib\00", align 1
@.us_rt_http_core.14 = private unnamed_addr constant [17 x i8] c"libssl-3-x64.dll\00", align 1
@.us_rt_http_core.15 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.16 = private unnamed_addr constant [2 x i8] c";\00", align 1
@.us_rt_http_core.17 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.18 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.19 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.20 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.21 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.22 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.23 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.24 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.25 = private unnamed_addr constant [2 x i8] c"@\00", align 1
@.us_rt_http_core.26 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.27 = private unnamed_addr constant [2 x i8] c"[\00", align 1
@.us_rt_http_core.28 = private unnamed_addr constant [2 x i8] c"]\00", align 1
@.us_rt_http_core.29 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.30 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.31 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.32 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.33 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.34 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.35 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.36 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.37 = private unnamed_addr constant [18 x i8] c" HTTP/1.1\0D\0AHost: \00", align 1
@.us_rt_http_core.38 = private unnamed_addr constant [22 x i8] c"\0D\0AConnection: close\0D\0A\00", align 1
@.us_rt_http_core.39 = private unnamed_addr constant [5 x i8] c"host\00", align 1
@.us_rt_http_core.40 = private unnamed_addr constant [11 x i8] c"connection\00", align 1
@.us_rt_http_core.41 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.42 = private unnamed_addr constant [11 x i8] c"user-agent\00", align 1
@.us_rt_http_core.43 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.44 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.45 = private unnamed_addr constant [3 x i8] c": \00", align 1
@.us_rt_http_core.46 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.47 = private unnamed_addr constant [28 x i8] c"User-Agent: up-http/0.5.2\0D\0A\00", align 1
@.us_rt_http_core.48 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.49 = private unnamed_addr constant [4 x i8] c"PUT\00", align 1
@.us_rt_http_core.50 = private unnamed_addr constant [6 x i8] c"PATCH\00", align 1
@.us_rt_http_core.51 = private unnamed_addr constant [17 x i8] c"Content-Length: \00", align 1
@.us_rt_http_core.52 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.53 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.54 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.55 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.56 = private unnamed_addr constant [18 x i8] c"TLS_client_method\00", align 1
@.us_rt_http_core.57 = private unnamed_addr constant [12 x i8] c"SSL_CTX_new\00", align 1
@.us_rt_http_core.58 = private unnamed_addr constant [13 x i8] c"SSL_CTX_free\00", align 1
@.us_rt_http_core.59 = private unnamed_addr constant [33 x i8] c"SSL_CTX_set_default_verify_paths\00", align 1
@.us_rt_http_core.60 = private unnamed_addr constant [19 x i8] c"SSL_CTX_set_verify\00", align 1
@.us_rt_http_core.61 = private unnamed_addr constant [8 x i8] c"SSL_new\00", align 1
@.us_rt_http_core.62 = private unnamed_addr constant [9 x i8] c"SSL_free\00", align 1
@.us_rt_http_core.63 = private unnamed_addr constant [11 x i8] c"SSL_set_fd\00", align 1
@.us_rt_http_core.64 = private unnamed_addr constant [14 x i8] c"SSL_set1_host\00", align 1
@.us_rt_http_core.65 = private unnamed_addr constant [22 x i8] c"SSL_get_verify_result\00", align 1
@.us_rt_http_core.66 = private unnamed_addr constant [9 x i8] c"SSL_ctrl\00", align 1
@.us_rt_http_core.67 = private unnamed_addr constant [12 x i8] c"SSL_connect\00", align 1
@.us_rt_http_core.68 = private unnamed_addr constant [10 x i8] c"SSL_write\00", align 1
@.us_rt_http_core.69 = private unnamed_addr constant [9 x i8] c"SSL_read\00", align 1
@.us_rt_http_core.70 = private unnamed_addr constant [13 x i8] c"SSL_shutdown\00", align 1
@.us_rt_http_core.71 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.72 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.73 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.74 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.75 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.76 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.77 = private unnamed_addr constant [6 x i8] c"HTTP/\00", align 1
@.us_rt_http_core.78 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.79 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.80 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.81 = private unnamed_addr constant [19 x i8] c"transfer-encoding:\00", align 1
@.us_rt_http_core.82 = private unnamed_addr constant [8 x i8] c"chunked\00", align 1
@.us_rt_http_core.83 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.84 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.85 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.86 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.87 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.88 = private unnamed_addr constant [9 x i8] c"location\00", align 1
@.us_rt_http_core.89 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.90 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.91 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.92 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.93 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.94 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.95 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.96 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.97 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.98 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.99 = private unnamed_addr constant [14 x i8] c"authorization\00", align 1
@.us_rt_http_core.100 = private unnamed_addr constant [20 x i8] c"proxy-authorization\00", align 1
@.us_rt_http_core.101 = private unnamed_addr constant [7 x i8] c"cookie\00", align 1
@.us_rt_http_core.102 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.103 = private unnamed_addr constant [4 x i8] c"GET\00", align 1
@.us_rt_http_core.104 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.105 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.106 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.107 = private unnamed_addr constant [1 x i8] c"\00", align 1

define internal i64 @up_rt_http_core_rtSextI32(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t4 = and i64 32, 63
  %t3 = shl i64 %t2, %t4
  %t6 = and i64 32, 63
  %t5 = ashr i64 %t3, %t6
  ret i64 %t5
}

define internal ptr @up_http_res_header(i64 %p0, ptr %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca ptr
  %t6 = alloca ptr
  %t7 = alloca i1
  %t18 = alloca ptr
  %t21 = alloca i64
  %t24 = alloca i64
  %t25 = alloca i64
  %t35 = alloca ptr
  %t38 = alloca i64
  %t47 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load i64, ptr %t2
  %t5 = call ptr @up_http_res_headers_raw(i64 %t4)
  call void @up_str_mark_shared(ptr %t5)
  call void @up_str_promote(ptr %t5, i32 %t1)
  store ptr %t5, ptr %t6
  %t8 = load ptr, ptr %t6
  %t10 = call i32 @up_str_cmp(ptr %t8, ptr @.us_rt_http_core.1)
  %t9 = icmp eq i32 %t10, 0
  store i1 %t9, ptr %t7
  br i1 %t9, label %send_2, label %srhs_1
srhs_1:
  %t11 = load ptr, ptr %t3
  %t13 = call i32 @up_str_cmp(ptr %t11, ptr @.us_rt_http_core.2)
  %t12 = icmp eq i32 %t13, 0
  store i1 %t12, ptr %t7
  br label %send_2
send_2:
  %t14 = load i1, ptr %t7
  br i1 %t14, label %then_3, label %endif_5
then_3:
  %t15 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.3, i32 %t15)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.3
endif_5:
  %t16 = load ptr, ptr %t3
  %t17 = call ptr @up_str_to_lower(ptr %t16)
  call void @up_str_promote(ptr %t17, i32 %t1)
  store ptr %t17, ptr %t18
  %t19 = load ptr, ptr %t6
  %t20 = call i64 @up_str_split(ptr %t19, ptr @.us_rt_http_core.4)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t21
  %t23 = call i64 @up_list_len(i64 %t22, i32 20, i32 1)
  store i64 0, ptr %t24
  br label %fcond_6
fcond_6:
  %t26 = load i64, ptr %t24
  %t27 = icmp slt i64 %t26, %t23
  br i1 %t27, label %fbody_7, label %fend_9
fbody_7:
  store i64 %t26, ptr %t25
  %t28 = call i32 @up_scope_enter()
  %t29 = load i64, ptr %t21
  %t30 = load i64, ptr %t25
  %t31 = call ptr @up_list_elem_ptr_8(i64 %t29, i64 %t30, i32 21, i32 1)
  %t32 = load i64, ptr %t31, !tbaa !20
  %t33 = inttoptr i64 %t32 to ptr
  %t34 = call ptr @up_str_trim(ptr %t33)
  call void @up_str_promote(ptr %t34, i32 %t28)
  store ptr %t34, ptr %t35
  %t36 = load ptr, ptr %t35
  %t37 = call i64 @up_str_index_of(ptr %t36, ptr @.us_rt_http_core.5)
  store i64 %t37, ptr %t38
  %t39 = load i64, ptr %t38
  %t40 = icmp sgt i64 %t39, 0
  br i1 %t40, label %then_10, label %endif_12
then_10:
  %t41 = call i32 @up_scope_enter()
  %t42 = load ptr, ptr %t35
  %t43 = load i64, ptr %t38
  %t44 = call ptr @up_str_slice(ptr %t42, i64 0, i64 %t43)
  %t45 = call ptr @up_str_trim(ptr %t44)
  %t46 = call ptr @up_str_to_lower(ptr %t45)
  call void @up_str_promote(ptr %t46, i32 %t41)
  store ptr %t46, ptr %t47
  %t48 = load ptr, ptr %t47
  %t49 = load ptr, ptr %t18
  %t51 = call i32 @up_str_cmp(ptr %t48, ptr %t49)
  %t50 = icmp eq i32 %t51, 0
  br i1 %t50, label %then_13, label %endif_15
then_13:
  %t52 = call i32 @up_scope_enter()
  %t53 = load ptr, ptr %t35
  %t54 = load i64, ptr %t38
  %t55 = add i64 %t54, 1
  %t56 = load ptr, ptr %t35
  %t57 = call i64 @up_str_len(ptr %t56)
  %t58 = call ptr @up_str_slice(ptr %t53, i64 %t55, i64 %t57)
  %t59 = call ptr @up_str_trim(ptr %t58)
  %t60 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t59, i32 %t60)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t59
endif_15:
  call void @up_scope_exit(i32 %t41)
  br label %endif_12
endif_12:
  call void @up_scope_exit(i32 %t28)
  br label %fstep_8
fstep_8:
  %t61 = load i64, ptr %t24
  %t62 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t61, i64 1)
  %t63 = extractvalue {i64, i1} %t62, 0
  %t64 = extractvalue {i64, i1} %t62, 1
  store i64 %t63, ptr %t24
  br i1 %t64, label %fend_9, label %fcond_6
fend_9:
  %t65 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.6, i32 %t65)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.6
}

define internal i64 @up_rt_http_core_rtHttpOpenSsl() {
entry:
  %t19 = alloca i64
  %t22 = alloca i64
  %t23 = alloca i64
  %t33 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  %t2 = ptrtoint ptr @.us_rt_http_core.7 to i64
  %t3 = ptrtoint ptr @.us_rt_http_core.8 to i64
  %t4 = ptrtoint ptr @.us_rt_http_core.9 to i64
  %t5 = ptrtoint ptr @.us_rt_http_core.10 to i64
  %t6 = ptrtoint ptr @.us_rt_http_core.11 to i64
  %t7 = ptrtoint ptr @.us_rt_http_core.12 to i64
  %t8 = ptrtoint ptr @.us_rt_http_core.13 to i64
  %t9 = ptrtoint ptr @.us_rt_http_core.14 to i64
  %t10 = call i64 @up_list_new(i32 %t1, i64 8, i64 8, i8 2, i32 34, i32 1)
  call void @up_str_promote(ptr @.us_rt_http_core.7, i32 %t1)
  %t11 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 0, i32 34, i32 1)
  store i64 %t2, ptr %t11, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.8, i32 %t1)
  %t12 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 1, i32 34, i32 1)
  store i64 %t3, ptr %t12, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.9, i32 %t1)
  %t13 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 2, i32 34, i32 1)
  store i64 %t4, ptr %t13, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.10, i32 %t1)
  %t14 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 3, i32 34, i32 1)
  store i64 %t5, ptr %t14, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.11, i32 %t1)
  %t15 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 4, i32 34, i32 1)
  store i64 %t6, ptr %t15, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.12, i32 %t1)
  %t16 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 5, i32 34, i32 1)
  store i64 %t7, ptr %t16, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.13, i32 %t1)
  %t17 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 6, i32 34, i32 1)
  store i64 %t8, ptr %t17, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.14, i32 %t1)
  %t18 = call ptr @up_list_elem_ptr_8(i64 %t10, i64 7, i32 34, i32 1)
  store i64 %t9, ptr %t18, !tbaa !20
  store i64 %t10, ptr %t19
  %t20 = load i64, ptr %t19
  %t21 = call i64 @up_list_len(i64 %t20, i32 44, i32 1)
  store i64 0, ptr %t22
  br label %fcond_1
fcond_1:
  %t24 = load i64, ptr %t22
  %t25 = icmp slt i64 %t24, %t21
  br i1 %t25, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t24, ptr %t23
  %t26 = call i32 @up_scope_enter()
  %t27 = load i64, ptr %t19
  %t28 = load i64, ptr %t23
  %t29 = call ptr @up_list_elem_ptr_8(i64 %t27, i64 %t28, i32 45, i32 1)
  %t30 = load i64, ptr %t29, !tbaa !20
  %t31 = inttoptr i64 %t30 to ptr
  %t32 = call i64 @up_dynlib_open(ptr %t31)
  store i64 %t32, ptr %t33
  %t34 = load i64, ptr %t33
  %t35 = call i1 @up_dynlib_is_valid(i64 %t34)
  br i1 %t35, label %then_5, label %endif_7
then_5:
  %t36 = load i64, ptr %t33
  %t37 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t36, i32 %t37)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t36
endif_7:
  call void @up_scope_exit(i32 %t26)
  br label %fstep_3
fstep_3:
  %t38 = load i64, ptr %t22
  %t39 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t38, i64 1)
  %t40 = extractvalue {i64, i1} %t39, 0
  %t41 = extractvalue {i64, i1} %t39, 1
  store i64 %t40, ptr %t22
  br i1 %t41, label %fend_4, label %fcond_1
fend_4:
  %t42 = call i64 @up_dynlib_open(ptr @.us_rt_http_core.15)
  %t43 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t42, i32 %t43)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t42
}

define internal i64 @up_rt_http_core_rtHttpParseHexInt(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca ptr
  %t8 = alloca i64
  %t20 = alloca i64
  %t21 = alloca i1
  %t28 = alloca i64
  %t32 = alloca %UpSpan
  %t34 = alloca i64
  %t35 = alloca i64
  %t41 = alloca i64
  %t43 = alloca i64
  %t44 = alloca i1
  %t52 = alloca i1
  %t60 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call ptr @up_str_trim(ptr %t3)
  call void @up_str_promote(ptr %t4, i32 %t1)
  store ptr %t4, ptr %t5
  %t6 = load ptr, ptr %t5
  %t7 = call i64 @up_str_index_of(ptr %t6, ptr @.us_rt_http_core.16)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = icmp sge i64 %t9, 0
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = call i32 @up_scope_enter()
  %t12 = load ptr, ptr %t5
  %t13 = load i64, ptr %t8
  %t14 = call ptr @up_str_slice(ptr %t12, i64 0, i64 %t13)
  %t15 = call ptr @up_str_trim(ptr %t14)
  %t16 = load ptr, ptr %t5
  %t17 = call ptr @up_str_overwrite(ptr %t16, ptr %t15, i32 %t1, i1 0)
  store ptr %t17, ptr %t5
  call void @up_scope_exit(i32 %t11)
  br label %endif_3
endif_3:
  %t18 = load ptr, ptr %t5
  %t19 = call i64 @up_str_len(ptr %t18)
  store i64 %t19, ptr %t20
  %t22 = load i64, ptr %t20
  %t23 = icmp eq i64 %t22, 0
  store i1 %t23, ptr %t21
  br i1 %t23, label %send_5, label %srhs_4
srhs_4:
  %t24 = load i64, ptr %t20
  %t25 = icmp sgt i64 %t24, 14
  store i1 %t25, ptr %t21
  br label %send_5
send_5:
  %t26 = load i1, ptr %t21
  br i1 %t26, label %then_6, label %endif_8
then_6:
  %t27 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t27
endif_8:
  store i64 0, ptr %t28
  %t29 = load ptr, ptr %t5
  %t30 = load i64, ptr %t20
  %t31 = call %UpSpan @up_str_read_n(ptr %t29, i64 0, i64 %t30, i32 58, i32 1)
  store %UpSpan %t31, ptr %t32
  %t33 = load i64, ptr %t20
  store i64 0, ptr %t34
  br label %fcond_9
fcond_9:
  %t36 = load i64, ptr %t34
  %t37 = icmp slt i64 %t36, %t33
  br i1 %t37, label %fbody_10, label %fend_12
fbody_10:
  store i64 %t36, ptr %t35
  %t38 = load %UpSpan, ptr %t32
  %t39 = load i64, ptr %t35
  %t40 = call i64 @up_span_byte_at(%UpSpan %t38, i64 %t39, i32 60, i32 1)
  store i64 %t40, ptr %t41
  %t42 = sub i64 0, 1
  store i64 %t42, ptr %t43
  %t45 = load i64, ptr %t41
  %t46 = icmp sge i64 %t45, 48
  store i1 %t46, ptr %t44
  br i1 %t46, label %srhs_13, label %send_14
srhs_13:
  %t47 = load i64, ptr %t41
  %t48 = icmp sle i64 %t47, 57
  store i1 %t48, ptr %t44
  br label %send_14
send_14:
  %t49 = load i1, ptr %t44
  br i1 %t49, label %then_15, label %else_16
then_15:
  %t50 = load i64, ptr %t41
  %t51 = sub i64 %t50, 48
  store i64 %t51, ptr %t43
  br label %endif_17
else_16:
  %t53 = load i64, ptr %t41
  %t54 = icmp sge i64 %t53, 97
  store i1 %t54, ptr %t52
  br i1 %t54, label %srhs_18, label %send_19
srhs_18:
  %t55 = load i64, ptr %t41
  %t56 = icmp sle i64 %t55, 102
  store i1 %t56, ptr %t52
  br label %send_19
send_19:
  %t57 = load i1, ptr %t52
  br i1 %t57, label %then_20, label %else_21
then_20:
  %t58 = load i64, ptr %t41
  %t59 = sub i64 %t58, 87
  store i64 %t59, ptr %t43
  br label %endif_22
else_21:
  %t61 = load i64, ptr %t41
  %t62 = icmp sge i64 %t61, 65
  store i1 %t62, ptr %t60
  br i1 %t62, label %srhs_23, label %send_24
srhs_23:
  %t63 = load i64, ptr %t41
  %t64 = icmp sle i64 %t63, 70
  store i1 %t64, ptr %t60
  br label %send_24
send_24:
  %t65 = load i1, ptr %t60
  br i1 %t65, label %then_25, label %else_26
then_25:
  %t66 = load i64, ptr %t41
  %t67 = sub i64 %t66, 55
  store i64 %t67, ptr %t43
  br label %endif_27
else_26:
  %t68 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t68
endif_27:
  br label %endif_22
endif_22:
  br label %endif_17
endif_17:
  %t69 = load i64, ptr %t28
  %t70 = icmp sgt i64 %t69, 16777216
  br i1 %t70, label %then_28, label %endif_30
then_28:
  %t71 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t71
endif_30:
  %t72 = load i64, ptr %t28
  %t74 = and i64 4, 63
  %t73 = shl i64 %t72, %t74
  %t75 = load i64, ptr %t43
  %t76 = or i64 %t73, %t75
  store i64 %t76, ptr %t28
  br label %fstep_11
fstep_11:
  %t77 = load i64, ptr %t34
  %t78 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t77, i64 1)
  %t79 = extractvalue {i64, i1} %t78, 0
  %t80 = extractvalue {i64, i1} %t78, 1
  store i64 %t79, ptr %t34
  br i1 %t80, label %fend_12, label %fcond_9
fend_12:
  %t81 = load i64, ptr %t28
  call void @up_scope_exit(i32 %t1)
  ret i64 %t81
}

define internal i1 @up_rt_http_core_rtHttpHasCrlf(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t4 = alloca i64
  %t8 = alloca %UpSpan
  %t10 = alloca i64
  %t11 = alloca i64
  %t17 = alloca i64
  %t18 = alloca i1
  %t19 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  store i64 %t3, ptr %t4
  %t5 = load ptr, ptr %t1
  %t6 = load i64, ptr %t4
  %t7 = call %UpSpan @up_str_read_n(ptr %t5, i64 0, i64 %t6, i32 74, i32 1)
  store %UpSpan %t7, ptr %t8
  %t9 = load i64, ptr %t4
  store i64 0, ptr %t10
  br label %fcond_1
fcond_1:
  %t12 = load i64, ptr %t10
  %t13 = icmp slt i64 %t12, %t9
  br i1 %t13, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t12, ptr %t11
  %t14 = load %UpSpan, ptr %t8
  %t15 = load i64, ptr %t11
  %t16 = call i64 @up_span_byte_at(%UpSpan %t14, i64 %t15, i32 76, i32 1)
  store i64 %t16, ptr %t17
  %t20 = load i64, ptr %t17
  %t21 = icmp eq i64 %t20, 13
  store i1 %t21, ptr %t19
  br i1 %t21, label %send_6, label %srhs_5
srhs_5:
  %t22 = load i64, ptr %t17
  %t23 = icmp eq i64 %t22, 10
  store i1 %t23, ptr %t19
  br label %send_6
send_6:
  %t24 = load i1, ptr %t19
  store i1 %t24, ptr %t18
  br i1 %t24, label %send_8, label %srhs_7
srhs_7:
  %t25 = load i64, ptr %t17
  %t26 = icmp eq i64 %t25, 0
  store i1 %t26, ptr %t18
  br label %send_8
send_8:
  %t27 = load i1, ptr %t18
  br i1 %t27, label %then_9, label %endif_11
then_9:
  ret i1 true
endif_11:
  br label %fstep_3
fstep_3:
  %t28 = load i64, ptr %t10
  %t29 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t28, i64 1)
  %t30 = extractvalue {i64, i1} %t29, 0
  %t31 = extractvalue {i64, i1} %t29, 1
  store i64 %t30, ptr %t10
  br i1 %t31, label %fend_4, label %fcond_1
fend_4:
  ret i1 false
}

define internal i64 @up_rt_http_core_rtHttpDecodeChunked(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t9 = alloca i64
  %t15 = alloca i64
  %t16 = alloca i1
  %t21 = alloca i1
  %t45 = alloca ptr
  %t48 = alloca i64
  %t58 = alloca i64
  %t65 = alloca i64
  %t84 = alloca i1
  %t85 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytebuf_new(i64 %t6)
  store i64 %t7, ptr %t8
  store i64 0, ptr %t9
  br label %wcond_1
wcond_1:
  %t10 = load i64, ptr %t9
  %t11 = load i64, ptr %t5
  %t12 = icmp slt i64 %t10, %t11
  br i1 %t12, label %wbody_2, label %wend_3
wbody_2:
  %t13 = call i32 @up_scope_enter()
  %t14 = load i64, ptr %t9
  store i64 %t14, ptr %t15
  br label %wcond_4
wcond_4:
  %t17 = load i64, ptr %t15
  %t18 = add i64 %t17, 1
  %t19 = load i64, ptr %t5
  %t20 = icmp slt i64 %t18, %t19
  store i1 %t20, ptr %t16
  br i1 %t20, label %srhs_7, label %send_8
srhs_7:
  %t22 = load i64, ptr %t2
  %t23 = load i64, ptr %t15
  %t24 = call i64 @up_bytes_get(i64 %t22, i64 %t23)
  %t25 = icmp eq i64 %t24, 13
  store i1 %t25, ptr %t21
  br i1 %t25, label %srhs_9, label %send_10
srhs_9:
  %t26 = load i64, ptr %t2
  %t27 = load i64, ptr %t15
  %t28 = add i64 %t27, 1
  %t29 = call i64 @up_bytes_get(i64 %t26, i64 %t28)
  %t30 = icmp eq i64 %t29, 10
  store i1 %t30, ptr %t21
  br label %send_10
send_10:
  %t31 = load i1, ptr %t21
  %t32 = xor i1 %t31, true
  store i1 %t32, ptr %t16
  br label %send_8
send_8:
  %t33 = load i1, ptr %t16
  br i1 %t33, label %wbody_5, label %wend_6
wbody_5:
  %t34 = load i64, ptr %t15
  %t35 = add i64 %t34, 1
  store i64 %t35, ptr %t15
  br label %wcond_4
wend_6:
  %t36 = load i64, ptr %t15
  %t37 = add i64 %t36, 1
  %t38 = load i64, ptr %t5
  %t39 = icmp sge i64 %t37, %t38
  br i1 %t39, label %then_11, label %endif_13
then_11:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_13:
  %t40 = load i64, ptr %t2
  %t41 = load i64, ptr %t9
  %t42 = load i64, ptr %t15
  %t43 = call i64 @up_bytes_slice(i64 %t40, i64 %t41, i64 %t42)
  %t44 = call ptr @up_bytes_to_str(i64 %t43)
  store ptr %t44, ptr %t45
  %t46 = load ptr, ptr %t45
  store ptr null, ptr %t45
  %t47 = call i64 @up_rt_http_core_rtHttpParseHexInt(ptr %t46)
  store i64 %t47, ptr %t48
  %t49 = load i64, ptr %t48
  %t50 = icmp slt i64 %t49, 0
  br i1 %t50, label %then_14, label %endif_16
then_14:
  %t51 = call i32 @up_scope_enter()
  %t52 = call i64 @up_bytes_alloc(i64 0)
  %t53 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t52, i32 %t53)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t52
endif_16:
  %t54 = load i64, ptr %t48
  %t55 = icmp eq i64 %t54, 0
  br i1 %t55, label %then_17, label %endif_19
then_17:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_19:
  %t56 = load i64, ptr %t15
  %t57 = add i64 %t56, 2
  store i64 %t57, ptr %t58
  %t59 = load i64, ptr %t58
  %t60 = load i64, ptr %t5
  %t61 = icmp sge i64 %t59, %t60
  br i1 %t61, label %then_20, label %endif_22
then_20:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_22:
  %t62 = load i64, ptr %t5
  %t63 = load i64, ptr %t58
  %t64 = sub i64 %t62, %t63
  store i64 %t64, ptr %t65
  %t66 = load i64, ptr %t48
  %t67 = load i64, ptr %t65
  %t68 = icmp sgt i64 %t66, %t67
  br i1 %t68, label %then_23, label %endif_25
then_23:
  %t69 = load i64, ptr %t65
  store i64 %t69, ptr %t48
  br label %endif_25
endif_25:
  %t70 = load i64, ptr %t48
  %t71 = icmp sgt i64 %t70, 0
  br i1 %t71, label %then_26, label %endif_28
then_26:
  %t72 = call i32 @up_scope_enter()
  %t73 = load i64, ptr %t8
  %t74 = load i64, ptr %t2
  %t75 = load i64, ptr %t58
  %t76 = load i64, ptr %t58
  %t77 = load i64, ptr %t48
  %t78 = add i64 %t76, %t77
  %t79 = call i64 @up_bytes_slice(i64 %t74, i64 %t75, i64 %t78)
  %t80 = call i64 @up_bytebuf_push_bytes(i64 %t73, i64 %t79)
  call void @up_scope_exit(i32 %t72)
  br label %endif_28
endif_28:
  %t81 = load i64, ptr %t58
  %t82 = load i64, ptr %t48
  %t83 = add i64 %t81, %t82
  store i64 %t83, ptr %t9
  %t86 = load i64, ptr %t9
  %t87 = add i64 %t86, 1
  %t88 = load i64, ptr %t5
  %t89 = icmp slt i64 %t87, %t88
  store i1 %t89, ptr %t85
  br i1 %t89, label %srhs_29, label %send_30
srhs_29:
  %t90 = load i64, ptr %t2
  %t91 = load i64, ptr %t9
  %t92 = call i64 @up_bytes_get(i64 %t90, i64 %t91)
  %t93 = icmp eq i64 %t92, 13
  store i1 %t93, ptr %t85
  br label %send_30
send_30:
  %t94 = load i1, ptr %t85
  store i1 %t94, ptr %t84
  br i1 %t94, label %srhs_31, label %send_32
srhs_31:
  %t95 = load i64, ptr %t2
  %t96 = load i64, ptr %t9
  %t97 = add i64 %t96, 1
  %t98 = call i64 @up_bytes_get(i64 %t95, i64 %t97)
  %t99 = icmp eq i64 %t98, 10
  store i1 %t99, ptr %t84
  br label %send_32
send_32:
  %t100 = load i1, ptr %t84
  br i1 %t100, label %then_33, label %endif_35
then_33:
  %t101 = load i64, ptr %t9
  %t102 = add i64 %t101, 2
  store i64 %t102, ptr %t9
  br label %endif_35
endif_35:
  call void @up_scope_exit(i32 %t13)
  br label %wcond_1
wend_3:
  %t103 = load i64, ptr %t8
  %t104 = call i64 @up_bytebuf_to_bytes(i64 %t103)
  %t105 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t104, i32 %t105)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t104
}

define internal i64 @up_rt_http_core_rtHttpFindHeaderEnd(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i64
  %t12 = alloca i1
  %t13 = alloca i1
  %t14 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  store i64 0, ptr %t6
  br label %wcond_1
wcond_1:
  %t7 = load i64, ptr %t6
  %t8 = add i64 %t7, 3
  %t9 = load i64, ptr %t5
  %t10 = icmp slt i64 %t8, %t9
  br i1 %t10, label %wbody_2, label %wend_3
wbody_2:
  %t11 = call i32 @up_scope_enter()
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t6
  %t17 = call i64 @up_bytes_get(i64 %t15, i64 %t16)
  %t18 = icmp eq i64 %t17, 13
  store i1 %t18, ptr %t14
  br i1 %t18, label %srhs_4, label %send_5
srhs_4:
  %t19 = load i64, ptr %t2
  %t20 = load i64, ptr %t6
  %t21 = add i64 %t20, 1
  %t22 = call i64 @up_bytes_get(i64 %t19, i64 %t21)
  %t23 = icmp eq i64 %t22, 10
  store i1 %t23, ptr %t14
  br label %send_5
send_5:
  %t24 = load i1, ptr %t14
  store i1 %t24, ptr %t13
  br i1 %t24, label %srhs_6, label %send_7
srhs_6:
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t6
  %t27 = add i64 %t26, 2
  %t28 = call i64 @up_bytes_get(i64 %t25, i64 %t27)
  %t29 = icmp eq i64 %t28, 13
  store i1 %t29, ptr %t13
  br label %send_7
send_7:
  %t30 = load i1, ptr %t13
  store i1 %t30, ptr %t12
  br i1 %t30, label %srhs_8, label %send_9
srhs_8:
  %t31 = load i64, ptr %t2
  %t32 = load i64, ptr %t6
  %t33 = add i64 %t32, 3
  %t34 = call i64 @up_bytes_get(i64 %t31, i64 %t33)
  %t35 = icmp eq i64 %t34, 10
  store i1 %t35, ptr %t12
  br label %send_9
send_9:
  %t36 = load i1, ptr %t12
  br i1 %t36, label %then_10, label %endif_12
then_10:
  %t37 = load i64, ptr %t6
  call void @up_scope_exit(i32 %t1)
  ret i64 %t37
endif_12:
  %t38 = load i64, ptr %t6
  %t39 = add i64 %t38, 1
  store i64 %t39, ptr %t6
  call void @up_scope_exit(i32 %t11)
  br label %wcond_1
wend_3:
  %t40 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t40
}

define internal i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca i64
  %t11 = alloca i64
  %t12 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  store i64 0, ptr %t4
  br label %fcond_1
fcond_1:
  %t6 = load i64, ptr %t4
  %t7 = icmp slt i64 %t6, %t3
  br i1 %t7, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t6, ptr %t5
  %t8 = load ptr, ptr %t1
  %t9 = load i64, ptr %t5
  %t10 = call i64 @up_str_byte_at_i64(ptr %t8, i64 %t9)
  store i64 %t10, ptr %t11
  %t13 = load i64, ptr %t11
  %t14 = icmp sle i64 %t13, 32
  store i1 %t14, ptr %t12
  br i1 %t14, label %send_6, label %srhs_5
srhs_5:
  %t15 = load i64, ptr %t11
  %t16 = icmp eq i64 %t15, 127
  store i1 %t16, ptr %t12
  br label %send_6
send_6:
  %t17 = load i1, ptr %t12
  br i1 %t17, label %then_7, label %endif_9
then_7:
  ret i1 true
endif_9:
  br label %fstep_3
fstep_3:
  %t18 = load i64, ptr %t4
  %t19 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t18, i64 1)
  %t20 = extractvalue {i64, i1} %t19, 0
  %t21 = extractvalue {i64, i1} %t19, 1
  store i64 %t20, ptr %t4
  br i1 %t21, label %fend_4, label %fcond_1
fend_4:
  ret i1 false
}

define internal i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i1
  %t11 = alloca i64
  %t14 = alloca i64
  %t15 = alloca i64
  %t21 = alloca i64
  %t22 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  %t5 = icmp eq i64 %t4, 0
  store i1 %t5, ptr %t2
  br i1 %t5, label %send_2, label %srhs_1
srhs_1:
  %t6 = load ptr, ptr %t1
  %t7 = call i64 @up_str_len(ptr %t6)
  %t8 = icmp sgt i64 %t7, 5
  store i1 %t8, ptr %t2
  br label %send_2
send_2:
  %t9 = load i1, ptr %t2
  br i1 %t9, label %then_3, label %endif_5
then_3:
  %t10 = sub i64 0, 1
  ret i64 %t10
endif_5:
  store i64 0, ptr %t11
  %t12 = load ptr, ptr %t1
  %t13 = call i64 @up_str_len(ptr %t12)
  store i64 0, ptr %t14
  br label %fcond_6
fcond_6:
  %t16 = load i64, ptr %t14
  %t17 = icmp slt i64 %t16, %t13
  br i1 %t17, label %fbody_7, label %fend_9
fbody_7:
  store i64 %t16, ptr %t15
  %t18 = load ptr, ptr %t1
  %t19 = load i64, ptr %t15
  %t20 = call i64 @up_str_byte_at_i64(ptr %t18, i64 %t19)
  store i64 %t20, ptr %t21
  %t23 = load i64, ptr %t21
  %t24 = icmp slt i64 %t23, 48
  store i1 %t24, ptr %t22
  br i1 %t24, label %send_11, label %srhs_10
srhs_10:
  %t25 = load i64, ptr %t21
  %t26 = icmp sgt i64 %t25, 57
  store i1 %t26, ptr %t22
  br label %send_11
send_11:
  %t27 = load i1, ptr %t22
  br i1 %t27, label %then_12, label %endif_14
then_12:
  %t28 = sub i64 0, 1
  ret i64 %t28
endif_14:
  %t29 = load i64, ptr %t11
  %t30 = mul i64 %t29, 10
  %t31 = load i64, ptr %t21
  %t32 = sub i64 %t31, 48
  %t33 = add i64 %t30, %t32
  store i64 %t33, ptr %t11
  br label %fstep_8
fstep_8:
  %t34 = load i64, ptr %t14
  %t35 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t34, i64 1)
  %t36 = extractvalue {i64, i1} %t35, 0
  %t37 = extractvalue {i64, i1} %t35, 1
  store i64 %t36, ptr %t14
  br i1 %t37, label %fend_9, label %fcond_6
fend_9:
  %t38 = load i64, ptr %t11
  ret i64 %t38
}

define internal i64 @up_rt_http_core_rtHttpExchangeOnce(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  %t7 = alloca i1
  %t9 = alloca ptr
  %t12 = alloca ptr
  %t37 = alloca i64
  %t48 = alloca i64
  %t51 = alloca i64
  %t53 = alloca ptr
  %t54 = alloca ptr
  %t55 = alloca i1
  %t58 = alloca i1
  %t102 = alloca ptr
  %t103 = alloca i64
  %t110 = alloca i64
  %t148 = alloca i64
  %t164 = alloca i1
  %t165 = alloca i1
  %t179 = alloca i1
  %t180 = alloca i1
  %t194 = alloca i64
  %t201 = alloca i64
  %t213 = alloca i64
  %t229 = alloca i1
  %t230 = alloca i1
  %t231 = alloca i1
  %t234 = alloca i64
  %t237 = alloca i64
  %t238 = alloca i64
  %t247 = alloca ptr
  %t250 = alloca ptr
  %t251 = alloca i1
  %t264 = alloca ptr
  %t265 = alloca i1
  %t266 = alloca i1
  %t267 = alloca i1
  %t307 = alloca i1
  %t308 = alloca i1
  %t314 = alloca i1
  %t315 = alloca i1
  %t316 = alloca i1
  %t351 = alloca i64
  %t353 = alloca i64
  %t354 = alloca i64
  %t360 = alloca i64
  %t373 = alloca i64
  %t391 = alloca i64
  %t403 = alloca i64
  %t406 = alloca i64
  %t409 = alloca i64
  %t412 = alloca i64
  %t415 = alloca i64
  %t418 = alloca i64
  %t421 = alloca i64
  %t424 = alloca i64
  %t427 = alloca i64
  %t430 = alloca i64
  %t433 = alloca i64
  %t436 = alloca i64
  %t439 = alloca i64
  %t442 = alloca i64
  %t445 = alloca i64
  %t446 = alloca i1
  %t447 = alloca i1
  %t448 = alloca i1
  %t449 = alloca i1
  %t450 = alloca i1
  %t451 = alloca i1
  %t452 = alloca i1
  %t453 = alloca i1
  %t454 = alloca i1
  %t455 = alloca i1
  %t498 = alloca i64
  %t503 = alloca i64
  %t540 = alloca i64
  %t563 = alloca i64
  %t578 = alloca i1
  %t579 = alloca i64
  %t586 = alloca i1
  %t587 = alloca i1
  %t599 = alloca i1
  %t604 = alloca i64
  %t607 = alloca i64
  %t608 = alloca i64
  %t623 = alloca i64
  %t630 = alloca i64
  %t633 = alloca i64
  %t641 = alloca i64
  %t654 = alloca i64
  %t681 = alloca i64
  %t684 = alloca i64
  %t694 = alloca ptr
  %t695 = alloca i64
  %t698 = alloca i64
  %t700 = alloca ptr
  %t719 = alloca i64
  %t730 = alloca ptr
  %t733 = alloca i64
  %t749 = alloca i64
  %t750 = alloca i1
  %t753 = alloca i64
  %t756 = alloca i64
  %t757 = alloca i64
  %t768 = alloca ptr
  %t769 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  store i1 false, ptr %t7
  %t8 = load ptr, ptr %t3
  call void @up_str_mark_shared(ptr %t8)
  call void @up_str_promote(ptr %t8, i32 %t1)
  store ptr %t8, ptr %t9
  %t10 = load ptr, ptr %t3
  %t11 = call ptr @up_str_to_lower(ptr %t10)
  call void @up_str_promote(ptr %t11, i32 %t1)
  store ptr %t11, ptr %t12
  %t13 = load ptr, ptr %t12
  %t14 = call i1 @up_str_starts_with(ptr %t13, ptr @.us_rt_http_core.17)
  br i1 %t14, label %then_1, label %else_2
then_1:
  %t15 = call i32 @up_scope_enter()
  store i1 true, ptr %t7
  %t16 = load ptr, ptr %t3
  %t17 = load ptr, ptr %t3
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = call ptr @up_str_slice(ptr %t16, i64 8, i64 %t18)
  %t20 = load ptr, ptr %t9
  %t21 = call ptr @up_str_overwrite(ptr %t20, ptr %t19, i32 %t1, i1 0)
  store ptr %t21, ptr %t9
  call void @up_scope_exit(i32 %t15)
  br label %endif_3
else_2:
  %t22 = load ptr, ptr %t12
  %t23 = call i1 @up_str_starts_with(ptr %t22, ptr @.us_rt_http_core.18)
  br i1 %t23, label %then_4, label %else_5
then_4:
  %t24 = call i32 @up_scope_enter()
  %t25 = load ptr, ptr %t3
  %t26 = load ptr, ptr %t3
  %t27 = call i64 @up_str_len(ptr %t26)
  %t28 = call ptr @up_str_slice(ptr %t25, i64 7, i64 %t27)
  %t29 = load ptr, ptr %t9
  %t30 = call ptr @up_str_overwrite(ptr %t29, ptr %t28, i32 %t1, i1 0)
  store ptr %t30, ptr %t9
  call void @up_scope_exit(i32 %t24)
  br label %endif_6
else_5:
  %t31 = call i32 @up_scope_enter()
  %t32 = call i64 @up_bytes_alloc(i64 0)
  %t33 = call i64 @up_http_res_make(i64 0, i64 %t32, ptr @.us_rt_http_core.19)
  %t34 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t33, i32 %t34)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t33
endif_6:
  br label %endif_3
endif_3:
  %t35 = load ptr, ptr %t9
  %t36 = call i64 @up_str_index_of(ptr %t35, ptr @.us_rt_http_core.20)
  store i64 %t36, ptr %t37
  %t38 = load i64, ptr %t37
  %t39 = icmp sge i64 %t38, 0
  br i1 %t39, label %then_7, label %endif_9
then_7:
  %t40 = call i32 @up_scope_enter()
  %t41 = load ptr, ptr %t9
  %t42 = load i64, ptr %t37
  %t43 = call ptr @up_str_slice(ptr %t41, i64 0, i64 %t42)
  %t44 = load ptr, ptr %t9
  %t45 = call ptr @up_str_overwrite(ptr %t44, ptr %t43, i32 %t1, i1 0)
  store ptr %t45, ptr %t9
  call void @up_scope_exit(i32 %t40)
  br label %endif_9
endif_9:
  %t46 = load ptr, ptr %t9
  %t47 = call i64 @up_str_index_of(ptr %t46, ptr @.us_rt_http_core.21)
  store i64 %t47, ptr %t48
  %t49 = load ptr, ptr %t9
  %t50 = call i64 @up_str_index_of(ptr %t49, ptr @.us_rt_http_core.22)
  store i64 %t50, ptr %t51
  %t52 = load ptr, ptr %t9
  call void @up_str_mark_shared(ptr %t52)
  call void @up_str_promote(ptr %t52, i32 %t1)
  store ptr %t52, ptr %t53
  store ptr @.us_rt_http_core.23, ptr %t54
  %t56 = load i64, ptr %t48
  %t57 = icmp sge i64 %t56, 0
  store i1 %t57, ptr %t55
  br i1 %t57, label %srhs_10, label %send_11
srhs_10:
  %t59 = load i64, ptr %t51
  %t60 = icmp slt i64 %t59, 0
  store i1 %t60, ptr %t58
  br i1 %t60, label %send_13, label %srhs_12
srhs_12:
  %t61 = load i64, ptr %t48
  %t62 = load i64, ptr %t51
  %t63 = icmp slt i64 %t61, %t62
  store i1 %t63, ptr %t58
  br label %send_13
send_13:
  %t64 = load i1, ptr %t58
  store i1 %t64, ptr %t55
  br label %send_11
send_11:
  %t65 = load i1, ptr %t55
  br i1 %t65, label %then_14, label %else_15
then_14:
  %t66 = call i32 @up_scope_enter()
  %t67 = load ptr, ptr %t9
  %t68 = load i64, ptr %t48
  %t69 = call ptr @up_str_slice(ptr %t67, i64 0, i64 %t68)
  %t70 = load ptr, ptr %t53
  %t71 = call ptr @up_str_overwrite(ptr %t70, ptr %t69, i32 %t1, i1 0)
  store ptr %t71, ptr %t53
  %t72 = load ptr, ptr %t9
  %t73 = load i64, ptr %t48
  %t74 = load ptr, ptr %t9
  %t75 = call i64 @up_str_len(ptr %t74)
  %t76 = call ptr @up_str_slice(ptr %t72, i64 %t73, i64 %t75)
  %t77 = load ptr, ptr %t54
  %t78 = call ptr @up_str_overwrite(ptr %t77, ptr %t76, i32 %t1, i1 0)
  store ptr %t78, ptr %t54
  call void @up_scope_exit(i32 %t66)
  br label %endif_16
else_15:
  %t79 = load i64, ptr %t51
  %t80 = icmp sge i64 %t79, 0
  br i1 %t80, label %then_17, label %endif_19
then_17:
  %t81 = call i32 @up_scope_enter()
  %t82 = load ptr, ptr %t9
  %t83 = load i64, ptr %t51
  %t84 = call ptr @up_str_slice(ptr %t82, i64 0, i64 %t83)
  %t85 = load ptr, ptr %t53
  %t86 = call ptr @up_str_overwrite(ptr %t85, ptr %t84, i32 %t1, i1 0)
  store ptr %t86, ptr %t53
  %t87 = load ptr, ptr %t9
  %t88 = load i64, ptr %t51
  %t89 = load ptr, ptr %t9
  %t90 = call i64 @up_str_len(ptr %t89)
  %t91 = call ptr @up_str_slice(ptr %t87, i64 %t88, i64 %t90)
  %t92 = call ptr @up_str_concat(ptr @.us_rt_http_core.24, ptr %t91)
  %t93 = load ptr, ptr %t54
  %t94 = call ptr @up_str_overwrite(ptr %t93, ptr %t92, i32 %t1, i1 0)
  store ptr %t94, ptr %t54
  call void @up_scope_exit(i32 %t81)
  br label %endif_19
endif_19:
  br label %endif_16
endif_16:
  %t95 = load ptr, ptr %t53
  %t96 = call i1 @up_str_contains(ptr %t95, ptr @.us_rt_http_core.25)
  br i1 %t96, label %then_20, label %endif_22
then_20:
  %t97 = call i32 @up_scope_enter()
  %t98 = call i64 @up_bytes_alloc(i64 0)
  %t99 = call i64 @up_http_res_make(i64 0, i64 %t98, ptr @.us_rt_http_core.26)
  %t100 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t99, i32 %t100)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t99
endif_22:
  %t101 = load ptr, ptr %t53
  call void @up_str_mark_shared(ptr %t101)
  call void @up_str_promote(ptr %t101, i32 %t1)
  store ptr %t101, ptr %t102
  store i64 80, ptr %t103
  %t104 = load i1, ptr %t7
  br i1 %t104, label %then_23, label %endif_25
then_23:
  store i64 443, ptr %t103
  br label %endif_25
endif_25:
  %t105 = load ptr, ptr %t53
  %t106 = call i1 @up_str_starts_with(ptr %t105, ptr @.us_rt_http_core.27)
  br i1 %t106, label %then_26, label %else_27
then_26:
  %t107 = call i32 @up_scope_enter()
  %t108 = load ptr, ptr %t53
  %t109 = call i64 @up_str_index_of(ptr %t108, ptr @.us_rt_http_core.28)
  store i64 %t109, ptr %t110
  %t111 = load i64, ptr %t110
  %t112 = icmp sle i64 %t111, 1
  br i1 %t112, label %then_29, label %endif_31
then_29:
  %t113 = call i32 @up_scope_enter()
  %t114 = call i64 @up_bytes_alloc(i64 0)
  %t115 = call i64 @up_http_res_make(i64 0, i64 %t114, ptr @.us_rt_http_core.29)
  %t116 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t115, i32 %t116)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t115
endif_31:
  %t117 = load ptr, ptr %t53
  %t118 = load i64, ptr %t110
  %t119 = call ptr @up_str_slice(ptr %t117, i64 1, i64 %t118)
  %t120 = load ptr, ptr %t102
  %t121 = call ptr @up_str_overwrite(ptr %t120, ptr %t119, i32 %t1, i1 0)
  store ptr %t121, ptr %t102
  %t122 = load i64, ptr %t110
  %t123 = add i64 %t122, 1
  %t124 = load ptr, ptr %t53
  %t125 = call i64 @up_str_len(ptr %t124)
  %t126 = icmp slt i64 %t123, %t125
  br i1 %t126, label %then_32, label %endif_34
then_32:
  %t127 = call i32 @up_scope_enter()
  %t128 = load ptr, ptr %t53
  %t129 = load i64, ptr %t110
  %t130 = add i64 %t129, 1
  %t131 = call i64 @up_str_byte_at_i64(ptr %t128, i64 %t130)
  %t132 = icmp eq i64 %t131, 58
  br i1 %t132, label %then_35, label %else_36
then_35:
  %t133 = call i32 @up_scope_enter()
  %t134 = load ptr, ptr %t53
  %t135 = load i64, ptr %t110
  %t136 = add i64 %t135, 2
  %t137 = load ptr, ptr %t53
  %t138 = call i64 @up_str_len(ptr %t137)
  %t139 = call ptr @up_str_slice(ptr %t134, i64 %t136, i64 %t138)
  %t140 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t139)
  store i64 %t140, ptr %t103
  call void @up_scope_exit(i32 %t133)
  br label %endif_37
else_36:
  %t141 = call i32 @up_scope_enter()
  %t142 = call i64 @up_bytes_alloc(i64 0)
  %t143 = call i64 @up_http_res_make(i64 0, i64 %t142, ptr @.us_rt_http_core.30)
  %t144 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t143, i32 %t144)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t143
endif_37:
  call void @up_scope_exit(i32 %t127)
  br label %endif_34
endif_34:
  call void @up_scope_exit(i32 %t107)
  br label %endif_28
else_27:
  %t145 = call i32 @up_scope_enter()
  %t146 = load ptr, ptr %t53
  %t147 = call i64 @up_str_index_of(ptr %t146, ptr @.us_rt_http_core.31)
  store i64 %t147, ptr %t148
  %t149 = load i64, ptr %t148
  %t150 = icmp sgt i64 %t149, 0
  br i1 %t150, label %then_38, label %endif_40
then_38:
  %t151 = call i32 @up_scope_enter()
  %t152 = load ptr, ptr %t53
  %t153 = load i64, ptr %t148
  %t154 = call ptr @up_str_slice(ptr %t152, i64 0, i64 %t153)
  %t155 = load ptr, ptr %t102
  %t156 = call ptr @up_str_overwrite(ptr %t155, ptr %t154, i32 %t1, i1 0)
  store ptr %t156, ptr %t102
  %t157 = load ptr, ptr %t53
  %t158 = load i64, ptr %t148
  %t159 = add i64 %t158, 1
  %t160 = load ptr, ptr %t53
  %t161 = call i64 @up_str_len(ptr %t160)
  %t162 = call ptr @up_str_slice(ptr %t157, i64 %t159, i64 %t161)
  %t163 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t162)
  store i64 %t163, ptr %t103
  call void @up_scope_exit(i32 %t151)
  br label %endif_40
endif_40:
  call void @up_scope_exit(i32 %t145)
  br label %endif_28
endif_28:
  %t166 = load ptr, ptr %t102
  %t168 = call i32 @up_str_cmp(ptr %t166, ptr @.us_rt_http_core.32)
  %t167 = icmp eq i32 %t168, 0
  store i1 %t167, ptr %t165
  br i1 %t167, label %send_42, label %srhs_41
srhs_41:
  %t169 = load i64, ptr %t103
  %t170 = icmp sle i64 %t169, 0
  store i1 %t170, ptr %t165
  br label %send_42
send_42:
  %t171 = load i1, ptr %t165
  store i1 %t171, ptr %t164
  br i1 %t171, label %send_44, label %srhs_43
srhs_43:
  %t172 = load i64, ptr %t103
  %t173 = icmp sgt i64 %t172, 65535
  store i1 %t173, ptr %t164
  br label %send_44
send_44:
  %t174 = load i1, ptr %t164
  br i1 %t174, label %then_45, label %endif_47
then_45:
  %t175 = call i32 @up_scope_enter()
  %t176 = call i64 @up_bytes_alloc(i64 0)
  %t177 = call i64 @up_http_res_make(i64 0, i64 %t176, ptr @.us_rt_http_core.33)
  %t178 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t177, i32 %t178)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t177
endif_47:
  %t181 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t181)
  %t182 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t181)
  store i1 %t182, ptr %t180
  br i1 %t182, label %send_49, label %srhs_48
srhs_48:
  %t183 = load ptr, ptr %t54
  call void @up_str_mark_shared(ptr %t183)
  %t184 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t183)
  store i1 %t184, ptr %t180
  br label %send_49
send_49:
  %t185 = load i1, ptr %t180
  store i1 %t185, ptr %t179
  br i1 %t185, label %send_51, label %srhs_50
srhs_50:
  %t186 = load ptr, ptr %t53
  call void @up_str_mark_shared(ptr %t186)
  %t187 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t186)
  store i1 %t187, ptr %t179
  br label %send_51
send_51:
  %t188 = load i1, ptr %t179
  br i1 %t188, label %then_52, label %endif_54
then_52:
  %t189 = call i32 @up_scope_enter()
  %t190 = call i64 @up_bytes_alloc(i64 0)
  %t191 = call i64 @up_http_res_make(i64 0, i64 %t190, ptr @.us_rt_http_core.34)
  %t192 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t191, i32 %t192)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t191
endif_54:
  %t193 = load i64, ptr %t6
  store i64 %t193, ptr %t194
  %t195 = load i64, ptr %t194
  %t196 = icmp sle i64 %t195, 0
  br i1 %t196, label %then_55, label %endif_57
then_55:
  store i64 30000, ptr %t194
  br label %endif_57
endif_57:
  %t197 = load ptr, ptr %t102
  %t198 = load i64, ptr %t103
  %t199 = load i64, ptr %t194
  %t200 = call i64 @up_net_connect_timeout(ptr %t197, i64 %t198, i64 %t199)
  store i64 %t200, ptr %t201
  %t202 = load i64, ptr %t201
  %t203 = icmp slt i64 %t202, 0
  br i1 %t203, label %then_58, label %endif_60
then_58:
  %t204 = call i32 @up_scope_enter()
  %t205 = call i64 @up_bytes_alloc(i64 0)
  %t206 = call i64 @up_http_res_make(i64 0, i64 %t205, ptr @.us_rt_http_core.35)
  %t207 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t206, i32 %t207)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t206
endif_60:
  %t208 = load i64, ptr %t201
  %t209 = load i64, ptr %t194
  %t210 = load i64, ptr %t194
  %t211 = call i1 @up_net_set_timeout(i64 %t208, i64 %t209, i64 %t210)
  %t212 = call i64 @up_strbuf_new()
  store i64 %t212, ptr %t213
  %t214 = load i64, ptr %t213
  %t215 = load ptr, ptr %t2
  %t216 = call i64 @up_strbuf_append(i64 %t214, ptr %t215)
  %t217 = load i64, ptr %t213
  %t218 = call i64 @up_strbuf_append(i64 %t217, ptr @.us_rt_http_core.36)
  %t219 = load i64, ptr %t213
  %t220 = load ptr, ptr %t54
  %t221 = call i64 @up_strbuf_append(i64 %t219, ptr %t220)
  %t222 = load i64, ptr %t213
  %t223 = call i64 @up_strbuf_append(i64 %t222, ptr @.us_rt_http_core.37)
  %t224 = load i64, ptr %t213
  %t225 = load ptr, ptr %t53
  %t226 = call i64 @up_strbuf_append(i64 %t224, ptr %t225)
  %t227 = load i64, ptr %t213
  %t228 = call i64 @up_strbuf_append(i64 %t227, ptr @.us_rt_http_core.38)
  store i1 false, ptr %t229
  store i1 false, ptr %t230
  store i1 false, ptr %t231
  %t232 = load i64, ptr %t4
  %t233 = call i64 @up_gmap_keys(i64 %t232, i64 8)
  store i64 %t233, ptr %t234
  %t235 = load i64, ptr %t234
  %t236 = call i64 @up_list_len(i64 %t235, i32 219, i32 1)
  store i64 0, ptr %t237
  br label %fcond_61
fcond_61:
  %t239 = load i64, ptr %t237
  %t240 = icmp slt i64 %t239, %t236
  br i1 %t240, label %fbody_62, label %fend_64
fbody_62:
  store i64 %t239, ptr %t238
  %t241 = call i32 @up_scope_enter()
  %t242 = load i64, ptr %t234
  %t243 = load i64, ptr %t238
  %t244 = call ptr @up_list_elem_ptr_8(i64 %t242, i64 %t243, i32 220, i32 1)
  %t245 = load i64, ptr %t244, !tbaa !20
  %t246 = inttoptr i64 %t245 to ptr
  call void @up_str_mark_shared(ptr %t246)
  call void @up_str_promote(ptr %t246, i32 %t241)
  store ptr %t246, ptr %t247
  %t248 = load ptr, ptr %t247
  %t249 = call ptr @up_str_to_lower(ptr %t248)
  call void @up_str_promote(ptr %t249, i32 %t241)
  store ptr %t249, ptr %t250
  %t252 = load ptr, ptr %t250
  %t254 = call i32 @up_str_cmp(ptr %t252, ptr @.us_rt_http_core.39)
  %t253 = icmp eq i32 %t254, 0
  store i1 %t253, ptr %t251
  br i1 %t253, label %send_66, label %srhs_65
srhs_65:
  %t255 = load ptr, ptr %t250
  %t257 = call i32 @up_str_cmp(ptr %t255, ptr @.us_rt_http_core.40)
  %t256 = icmp eq i32 %t257, 0
  store i1 %t256, ptr %t251
  br label %send_66
send_66:
  %t258 = load i1, ptr %t251
  br i1 %t258, label %then_67, label %endif_69
then_67:
  call void @up_scope_exit(i32 %t241)
  br label %fstep_63
endif_69:
  %t259 = load i64, ptr %t4
  %t260 = load ptr, ptr %t247
  %t261 = ptrtoint ptr %t260 to i64
  %t262 = call i64 @up_gmap_get(i64 %t259, i64 %t261)
  %t263 = inttoptr i64 %t262 to ptr
  call void @up_str_mark_shared(ptr %t263)
  call void @up_str_promote(ptr %t263, i32 %t241)
  store ptr %t263, ptr %t264
  %t268 = load ptr, ptr %t247
  %t269 = call i64 @up_str_len(ptr %t268)
  %t270 = icmp eq i64 %t269, 0
  store i1 %t270, ptr %t267
  br i1 %t270, label %send_71, label %srhs_70
srhs_70:
  %t271 = load ptr, ptr %t247
  call void @up_str_mark_shared(ptr %t271)
  %t272 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t271)
  store i1 %t272, ptr %t267
  br label %send_71
send_71:
  %t273 = load i1, ptr %t267
  store i1 %t273, ptr %t266
  br i1 %t273, label %send_73, label %srhs_72
srhs_72:
  %t274 = load ptr, ptr %t247
  %t275 = call i1 @up_str_contains(ptr %t274, ptr @.us_rt_http_core.41)
  store i1 %t275, ptr %t266
  br label %send_73
send_73:
  %t276 = load i1, ptr %t266
  store i1 %t276, ptr %t265
  br i1 %t276, label %send_75, label %srhs_74
srhs_74:
  %t277 = load ptr, ptr %t264
  call void @up_str_mark_shared(ptr %t277)
  %t278 = call i1 @up_rt_http_core_rtHttpHasCrlf(ptr %t277)
  store i1 %t278, ptr %t265
  br label %send_75
send_75:
  %t279 = load i1, ptr %t265
  br i1 %t279, label %then_76, label %endif_78
then_76:
  call void @up_scope_exit(i32 %t241)
  br label %fstep_63
endif_78:
  %t280 = load ptr, ptr %t250
  %t282 = call i32 @up_str_cmp(ptr %t280, ptr @.us_rt_http_core.42)
  %t281 = icmp eq i32 %t282, 0
  br i1 %t281, label %then_79, label %endif_81
then_79:
  store i1 true, ptr %t229
  br label %endif_81
endif_81:
  %t283 = load ptr, ptr %t250
  %t285 = call i32 @up_str_cmp(ptr %t283, ptr @.us_rt_http_core.43)
  %t284 = icmp eq i32 %t285, 0
  br i1 %t284, label %then_82, label %endif_84
then_82:
  store i1 true, ptr %t230
  br label %endif_84
endif_84:
  %t286 = load ptr, ptr %t250
  %t288 = call i32 @up_str_cmp(ptr %t286, ptr @.us_rt_http_core.44)
  %t287 = icmp eq i32 %t288, 0
  br i1 %t287, label %then_85, label %endif_87
then_85:
  store i1 true, ptr %t231
  br label %endif_87
endif_87:
  %t289 = load i64, ptr %t213
  %t290 = load ptr, ptr %t247
  %t291 = call i64 @up_strbuf_append(i64 %t289, ptr %t290)
  %t292 = load i64, ptr %t213
  %t293 = call i64 @up_strbuf_append(i64 %t292, ptr @.us_rt_http_core.45)
  %t294 = load i64, ptr %t213
  %t295 = load ptr, ptr %t264
  %t296 = call i64 @up_strbuf_append(i64 %t294, ptr %t295)
  %t297 = load i64, ptr %t213
  %t298 = call i64 @up_strbuf_append(i64 %t297, ptr @.us_rt_http_core.46)
  call void @up_scope_exit(i32 %t241)
  br label %fstep_63
fstep_63:
  %t299 = load i64, ptr %t237
  %t300 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t299, i64 1)
  %t301 = extractvalue {i64, i1} %t300, 0
  %t302 = extractvalue {i64, i1} %t300, 1
  store i64 %t301, ptr %t237
  br i1 %t302, label %fend_64, label %fcond_61
fend_64:
  %t303 = load i1, ptr %t229
  %t304 = xor i1 %t303, true
  br i1 %t304, label %then_88, label %endif_90
then_88:
  %t305 = load i64, ptr %t213
  %t306 = call i64 @up_strbuf_append(i64 %t305, ptr @.us_rt_http_core.47)
  br label %endif_90
endif_90:
  %t309 = load i1, ptr %t230
  %t310 = xor i1 %t309, true
  store i1 %t310, ptr %t308
  br i1 %t310, label %srhs_91, label %send_92
srhs_91:
  %t311 = load i1, ptr %t231
  %t312 = xor i1 %t311, true
  store i1 %t312, ptr %t308
  br label %send_92
send_92:
  %t313 = load i1, ptr %t308
  store i1 %t313, ptr %t307
  br i1 %t313, label %srhs_93, label %send_94
srhs_93:
  %t317 = load ptr, ptr %t5
  %t318 = call i64 @up_str_len(ptr %t317)
  %t319 = icmp sgt i64 %t318, 0
  store i1 %t319, ptr %t316
  br i1 %t319, label %send_96, label %srhs_95
srhs_95:
  %t320 = load ptr, ptr %t2
  %t322 = call i32 @up_str_cmp(ptr %t320, ptr @.us_rt_http_core.48)
  %t321 = icmp eq i32 %t322, 0
  store i1 %t321, ptr %t316
  br label %send_96
send_96:
  %t323 = load i1, ptr %t316
  store i1 %t323, ptr %t315
  br i1 %t323, label %send_98, label %srhs_97
srhs_97:
  %t324 = load ptr, ptr %t2
  %t326 = call i32 @up_str_cmp(ptr %t324, ptr @.us_rt_http_core.49)
  %t325 = icmp eq i32 %t326, 0
  store i1 %t325, ptr %t315
  br label %send_98
send_98:
  %t327 = load i1, ptr %t315
  store i1 %t327, ptr %t314
  br i1 %t327, label %send_100, label %srhs_99
srhs_99:
  %t328 = load ptr, ptr %t2
  %t330 = call i32 @up_str_cmp(ptr %t328, ptr @.us_rt_http_core.50)
  %t329 = icmp eq i32 %t330, 0
  store i1 %t329, ptr %t314
  br label %send_100
send_100:
  %t331 = load i1, ptr %t314
  store i1 %t331, ptr %t307
  br label %send_94
send_94:
  %t332 = load i1, ptr %t307
  br i1 %t332, label %then_101, label %endif_103
then_101:
  %t333 = call i32 @up_scope_enter()
  %t334 = load i64, ptr %t213
  %t335 = call i64 @up_strbuf_append(i64 %t334, ptr @.us_rt_http_core.51)
  %t336 = load i64, ptr %t213
  %t337 = load ptr, ptr %t5
  %t338 = call i64 @up_str_len(ptr %t337)
  %t339 = call ptr @up_int_to_str(i64 %t338)
  %t340 = call i64 @up_strbuf_append(i64 %t336, ptr %t339)
  %t341 = load i64, ptr %t213
  %t342 = call i64 @up_strbuf_append(i64 %t341, ptr @.us_rt_http_core.52)
  call void @up_scope_exit(i32 %t333)
  br label %endif_103
endif_103:
  %t343 = load i64, ptr %t213
  %t344 = call i64 @up_strbuf_append(i64 %t343, ptr @.us_rt_http_core.53)
  %t345 = load i64, ptr %t213
  %t346 = load ptr, ptr %t5
  %t347 = call i64 @up_strbuf_append(i64 %t345, ptr %t346)
  %t348 = load i64, ptr %t213
  %t349 = call ptr @up_strbuf_str(i64 %t348)
  %t350 = call i64 @up_bytes_from_str(ptr %t349)
  call void @up_mark_shared(i64 %t350)
  call void @up_promote(i64 %t350, i32 %t1)
  store i64 %t350, ptr %t351
  %t352 = call i64 @up_bytebuf_new(i64 4096)
  store i64 %t352, ptr %t353
  store i64 67108864, ptr %t354
  %t355 = load i1, ptr %t7
  %t356 = xor i1 %t355, true
  br i1 %t356, label %then_104, label %else_105
then_104:
  %t357 = load i64, ptr %t201
  %t358 = load i64, ptr %t351
  %t359 = call i64 @up_net_write_bytes_fd(i64 %t357, i64 %t358)
  store i64 %t359, ptr %t360
  %t361 = load i64, ptr %t360
  %t362 = load i64, ptr %t351
  %t363 = call i64 @up_bytes_len(i64 %t362)
  %t364 = icmp slt i64 %t361, %t363
  br i1 %t364, label %then_107, label %endif_109
then_107:
  %t365 = call i32 @up_scope_enter()
  %t366 = load i64, ptr %t201
  %t367 = call i64 @up_net_close_fd(i64 %t366)
  %t368 = call i64 @up_bytes_alloc(i64 0)
  %t369 = call i64 @up_http_res_make(i64 0, i64 %t368, ptr @.us_rt_http_core.54)
  %t370 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t369, i32 %t370)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t369
endif_109:
  br label %wcond_110
wcond_110:
  br i1 true, label %wbody_111, label %wend_112
wbody_111:
  %t371 = load i64, ptr %t201
  %t372 = call i64 @up_net_read_bytes_fd(i64 %t371, i64 16384)
  call void @up_mark_shared(i64 %t372)
  call void @up_promote(i64 %t372, i32 %t1)
  store i64 %t372, ptr %t373
  %t374 = load i64, ptr %t373
  %t375 = call i64 @up_bytes_len(i64 %t374)
  %t376 = icmp sle i64 %t375, 0
  br i1 %t376, label %then_113, label %endif_115
then_113:
  br label %wend_112
endif_115:
  %t377 = load i64, ptr %t353
  %t378 = call i64 @up_bytebuf_len(i64 %t377)
  %t379 = load i64, ptr %t373
  %t380 = call i64 @up_bytes_len(i64 %t379)
  %t381 = add i64 %t378, %t380
  %t382 = load i64, ptr %t354
  %t383 = icmp sgt i64 %t381, %t382
  br i1 %t383, label %then_116, label %endif_118
then_116:
  br label %wend_112
endif_118:
  %t384 = load i64, ptr %t353
  %t385 = load i64, ptr %t373
  %t386 = call i64 @up_bytebuf_push_bytes(i64 %t384, i64 %t385)
  br label %wcond_110
wend_112:
  %t387 = load i64, ptr %t201
  %t388 = call i64 @up_net_close_fd(i64 %t387)
  br label %endif_106
else_105:
  %t389 = call i32 @up_scope_enter()
  %t390 = call i64 @up_rt_http_core_rtHttpOpenSsl()
  store i64 %t390, ptr %t391
  %t392 = load i64, ptr %t391
  %t393 = call i1 @up_dynlib_is_valid(i64 %t392)
  %t394 = xor i1 %t393, true
  br i1 %t394, label %then_119, label %endif_121
then_119:
  %t395 = call i32 @up_scope_enter()
  %t396 = load i64, ptr %t201
  %t397 = call i64 @up_net_close_fd(i64 %t396)
  %t398 = call i64 @up_bytes_alloc(i64 0)
  %t399 = call i64 @up_http_res_make(i64 0, i64 %t398, ptr @.us_rt_http_core.55)
  %t400 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t399, i32 %t400)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t399
endif_121:
  %t401 = load i64, ptr %t391
  %t402 = call i64 @up_dynlib_sym(i64 %t401, ptr @.us_rt_http_core.56)
  store i64 %t402, ptr %t403
  %t404 = load i64, ptr %t391
  %t405 = call i64 @up_dynlib_sym(i64 %t404, ptr @.us_rt_http_core.57)
  store i64 %t405, ptr %t406
  %t407 = load i64, ptr %t391
  %t408 = call i64 @up_dynlib_sym(i64 %t407, ptr @.us_rt_http_core.58)
  store i64 %t408, ptr %t409
  %t410 = load i64, ptr %t391
  %t411 = call i64 @up_dynlib_sym(i64 %t410, ptr @.us_rt_http_core.59)
  store i64 %t411, ptr %t412
  %t413 = load i64, ptr %t391
  %t414 = call i64 @up_dynlib_sym(i64 %t413, ptr @.us_rt_http_core.60)
  store i64 %t414, ptr %t415
  %t416 = load i64, ptr %t391
  %t417 = call i64 @up_dynlib_sym(i64 %t416, ptr @.us_rt_http_core.61)
  store i64 %t417, ptr %t418
  %t419 = load i64, ptr %t391
  %t420 = call i64 @up_dynlib_sym(i64 %t419, ptr @.us_rt_http_core.62)
  store i64 %t420, ptr %t421
  %t422 = load i64, ptr %t391
  %t423 = call i64 @up_dynlib_sym(i64 %t422, ptr @.us_rt_http_core.63)
  store i64 %t423, ptr %t424
  %t425 = load i64, ptr %t391
  %t426 = call i64 @up_dynlib_sym(i64 %t425, ptr @.us_rt_http_core.64)
  store i64 %t426, ptr %t427
  %t428 = load i64, ptr %t391
  %t429 = call i64 @up_dynlib_sym(i64 %t428, ptr @.us_rt_http_core.65)
  store i64 %t429, ptr %t430
  %t431 = load i64, ptr %t391
  %t432 = call i64 @up_dynlib_sym(i64 %t431, ptr @.us_rt_http_core.66)
  store i64 %t432, ptr %t433
  %t434 = load i64, ptr %t391
  %t435 = call i64 @up_dynlib_sym(i64 %t434, ptr @.us_rt_http_core.67)
  store i64 %t435, ptr %t436
  %t437 = load i64, ptr %t391
  %t438 = call i64 @up_dynlib_sym(i64 %t437, ptr @.us_rt_http_core.68)
  store i64 %t438, ptr %t439
  %t440 = load i64, ptr %t391
  %t441 = call i64 @up_dynlib_sym(i64 %t440, ptr @.us_rt_http_core.69)
  store i64 %t441, ptr %t442
  %t443 = load i64, ptr %t391
  %t444 = call i64 @up_dynlib_sym(i64 %t443, ptr @.us_rt_http_core.70)
  store i64 %t444, ptr %t445
  %t456 = load i64, ptr %t403
  %t457 = icmp eq i64 %t456, 0
  store i1 %t457, ptr %t455
  br i1 %t457, label %send_123, label %srhs_122
srhs_122:
  %t458 = load i64, ptr %t406
  %t459 = icmp eq i64 %t458, 0
  store i1 %t459, ptr %t455
  br label %send_123
send_123:
  %t460 = load i1, ptr %t455
  store i1 %t460, ptr %t454
  br i1 %t460, label %send_125, label %srhs_124
srhs_124:
  %t461 = load i64, ptr %t412
  %t462 = icmp eq i64 %t461, 0
  store i1 %t462, ptr %t454
  br label %send_125
send_125:
  %t463 = load i1, ptr %t454
  store i1 %t463, ptr %t453
  br i1 %t463, label %send_127, label %srhs_126
srhs_126:
  %t464 = load i64, ptr %t415
  %t465 = icmp eq i64 %t464, 0
  store i1 %t465, ptr %t453
  br label %send_127
send_127:
  %t466 = load i1, ptr %t453
  store i1 %t466, ptr %t452
  br i1 %t466, label %send_129, label %srhs_128
srhs_128:
  %t467 = load i64, ptr %t418
  %t468 = icmp eq i64 %t467, 0
  store i1 %t468, ptr %t452
  br label %send_129
send_129:
  %t469 = load i1, ptr %t452
  store i1 %t469, ptr %t451
  br i1 %t469, label %send_131, label %srhs_130
srhs_130:
  %t470 = load i64, ptr %t424
  %t471 = icmp eq i64 %t470, 0
  store i1 %t471, ptr %t451
  br label %send_131
send_131:
  %t472 = load i1, ptr %t451
  store i1 %t472, ptr %t450
  br i1 %t472, label %send_133, label %srhs_132
srhs_132:
  %t473 = load i64, ptr %t427
  %t474 = icmp eq i64 %t473, 0
  store i1 %t474, ptr %t450
  br label %send_133
send_133:
  %t475 = load i1, ptr %t450
  store i1 %t475, ptr %t449
  br i1 %t475, label %send_135, label %srhs_134
srhs_134:
  %t476 = load i64, ptr %t430
  %t477 = icmp eq i64 %t476, 0
  store i1 %t477, ptr %t449
  br label %send_135
send_135:
  %t478 = load i1, ptr %t449
  store i1 %t478, ptr %t448
  br i1 %t478, label %send_137, label %srhs_136
srhs_136:
  %t479 = load i64, ptr %t436
  %t480 = icmp eq i64 %t479, 0
  store i1 %t480, ptr %t448
  br label %send_137
send_137:
  %t481 = load i1, ptr %t448
  store i1 %t481, ptr %t447
  br i1 %t481, label %send_139, label %srhs_138
srhs_138:
  %t482 = load i64, ptr %t439
  %t483 = icmp eq i64 %t482, 0
  store i1 %t483, ptr %t447
  br label %send_139
send_139:
  %t484 = load i1, ptr %t447
  store i1 %t484, ptr %t446
  br i1 %t484, label %send_141, label %srhs_140
srhs_140:
  %t485 = load i64, ptr %t442
  %t486 = icmp eq i64 %t485, 0
  store i1 %t486, ptr %t446
  br label %send_141
send_141:
  %t487 = load i1, ptr %t446
  br i1 %t487, label %then_142, label %endif_144
then_142:
  %t488 = call i32 @up_scope_enter()
  %t489 = load i64, ptr %t391
  call void @up_dynlib_deinit(i64 %t489)
  %t490 = load i64, ptr %t201
  %t491 = call i64 @up_net_close_fd(i64 %t490)
  %t492 = call i64 @up_bytes_alloc(i64 0)
  %t493 = call i64 @up_http_res_make(i64 0, i64 %t492, ptr @.us_rt_http_core.71)
  %t494 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t493, i32 %t494)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t493
endif_144:
  %t495 = load i64, ptr %t391
  %t496 = load i64, ptr %t403
  %t497 = call i64 @up_dynlib_call0(i64 %t495, i64 %t496)
  store i64 %t497, ptr %t498
  %t499 = load i64, ptr %t391
  %t500 = load i64, ptr %t406
  %t501 = load i64, ptr %t498
  %t502 = call i64 @up_dynlib_call1(i64 %t499, i64 %t500, i64 %t501)
  store i64 %t502, ptr %t503
  %t504 = load i64, ptr %t503
  %t505 = icmp eq i64 %t504, 0
  br i1 %t505, label %then_145, label %endif_147
then_145:
  %t506 = call i32 @up_scope_enter()
  %t507 = load i64, ptr %t391
  call void @up_dynlib_deinit(i64 %t507)
  %t508 = load i64, ptr %t201
  %t509 = call i64 @up_net_close_fd(i64 %t508)
  %t510 = call i64 @up_bytes_alloc(i64 0)
  %t511 = call i64 @up_http_res_make(i64 0, i64 %t510, ptr @.us_rt_http_core.72)
  %t512 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t511, i32 %t512)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t511
endif_147:
  %t513 = load i64, ptr %t391
  %t514 = load i64, ptr %t412
  %t515 = load i64, ptr %t503
  %t516 = call i64 @up_dynlib_call1(i64 %t513, i64 %t514, i64 %t515)
  %t517 = call i64 @up_rt_http_core_rtSextI32(i64 %t516)
  %t518 = icmp ne i64 %t517, 1
  br i1 %t518, label %then_148, label %endif_150
then_148:
  %t519 = call i32 @up_scope_enter()
  %t520 = load i64, ptr %t409
  %t521 = icmp ne i64 %t520, 0
  br i1 %t521, label %then_151, label %endif_153
then_151:
  %t522 = load i64, ptr %t391
  %t523 = load i64, ptr %t409
  %t524 = load i64, ptr %t503
  %t525 = call i64 @up_dynlib_call1(i64 %t522, i64 %t523, i64 %t524)
  br label %endif_153
endif_153:
  %t526 = load i64, ptr %t391
  call void @up_dynlib_deinit(i64 %t526)
  %t527 = load i64, ptr %t201
  %t528 = call i64 @up_net_close_fd(i64 %t527)
  %t529 = call i64 @up_bytes_alloc(i64 0)
  %t530 = call i64 @up_http_res_make(i64 0, i64 %t529, ptr @.us_rt_http_core.73)
  %t531 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t530, i32 %t531)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t530
endif_150:
  %t532 = load i64, ptr %t391
  %t533 = load i64, ptr %t415
  %t534 = load i64, ptr %t503
  %t535 = call i64 @up_dynlib_call3(i64 %t532, i64 %t533, i64 %t534, i64 1, i64 0)
  %t536 = load i64, ptr %t391
  %t537 = load i64, ptr %t418
  %t538 = load i64, ptr %t503
  %t539 = call i64 @up_dynlib_call1(i64 %t536, i64 %t537, i64 %t538)
  store i64 %t539, ptr %t540
  %t541 = load i64, ptr %t540
  %t542 = icmp eq i64 %t541, 0
  br i1 %t542, label %then_154, label %endif_156
then_154:
  %t543 = call i32 @up_scope_enter()
  %t544 = load i64, ptr %t409
  %t545 = icmp ne i64 %t544, 0
  br i1 %t545, label %then_157, label %endif_159
then_157:
  %t546 = load i64, ptr %t391
  %t547 = load i64, ptr %t409
  %t548 = load i64, ptr %t503
  %t549 = call i64 @up_dynlib_call1(i64 %t546, i64 %t547, i64 %t548)
  br label %endif_159
endif_159:
  %t550 = load i64, ptr %t391
  call void @up_dynlib_deinit(i64 %t550)
  %t551 = load i64, ptr %t201
  %t552 = call i64 @up_net_close_fd(i64 %t551)
  %t553 = call i64 @up_bytes_alloc(i64 0)
  %t554 = call i64 @up_http_res_make(i64 0, i64 %t553, ptr @.us_rt_http_core.74)
  %t555 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t554, i32 %t555)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t554
endif_156:
  %t556 = load i64, ptr %t391
  %t557 = load i64, ptr %t424
  %t558 = load i64, ptr %t540
  %t559 = load i64, ptr %t201
  %t560 = call i64 @up_dynlib_call2(i64 %t556, i64 %t557, i64 %t558, i64 %t559)
  %t561 = load ptr, ptr %t102
  %t562 = ptrtoint ptr %t561 to i64
  store i64 %t562, ptr %t563
  %t564 = load i64, ptr %t433
  %t565 = icmp ne i64 %t564, 0
  br i1 %t565, label %then_160, label %endif_162
then_160:
  %t566 = load i64, ptr %t391
  %t567 = load i64, ptr %t433
  %t568 = load i64, ptr %t540
  %t569 = load i64, ptr %t563
  %t570 = call i64 @up_dynlib_call4(i64 %t566, i64 %t567, i64 %t568, i64 55, i64 0, i64 %t569)
  br label %endif_162
endif_162:
  %t571 = load i64, ptr %t391
  %t572 = load i64, ptr %t427
  %t573 = load i64, ptr %t540
  %t574 = load i64, ptr %t563
  %t575 = call i64 @up_dynlib_call2(i64 %t571, i64 %t572, i64 %t573, i64 %t574)
  %t576 = call i64 @up_rt_http_core_rtSextI32(i64 %t575)
  %t577 = icmp eq i64 %t576, 1
  store i1 %t577, ptr %t578
  store i64 0, ptr %t579
  %t580 = load i1, ptr %t578
  br i1 %t580, label %then_163, label %endif_165
then_163:
  %t581 = load i64, ptr %t391
  %t582 = load i64, ptr %t436
  %t583 = load i64, ptr %t540
  %t584 = call i64 @up_dynlib_call1(i64 %t581, i64 %t582, i64 %t583)
  %t585 = call i64 @up_rt_http_core_rtSextI32(i64 %t584)
  store i64 %t585, ptr %t579
  br label %endif_165
endif_165:
  %t588 = load i1, ptr %t578
  store i1 %t588, ptr %t587
  br i1 %t588, label %srhs_166, label %send_167
srhs_166:
  %t589 = load i64, ptr %t579
  %t590 = icmp eq i64 %t589, 1
  store i1 %t590, ptr %t587
  br label %send_167
send_167:
  %t591 = load i1, ptr %t587
  store i1 %t591, ptr %t586
  br i1 %t591, label %srhs_168, label %send_169
srhs_168:
  %t592 = load i64, ptr %t391
  %t593 = load i64, ptr %t430
  %t594 = load i64, ptr %t540
  %t595 = call i64 @up_dynlib_call1(i64 %t592, i64 %t593, i64 %t594)
  %t596 = call i64 @up_rt_http_core_rtSextI32(i64 %t595)
  %t597 = icmp eq i64 %t596, 0
  store i1 %t597, ptr %t586
  br label %send_169
send_169:
  %t598 = load i1, ptr %t586
  store i1 %t598, ptr %t599
  %t600 = load i1, ptr %t599
  br i1 %t600, label %then_170, label %endif_172
then_170:
  %t601 = call i32 @up_scope_enter()
  %t602 = load i64, ptr %t351
  %t603 = call i64 @up_c_bytes_ptr(i64 %t602)
  store i64 %t603, ptr %t604
  %t605 = load i64, ptr %t351
  %t606 = call i64 @up_bytes_len(i64 %t605)
  store i64 %t606, ptr %t607
  store i64 0, ptr %t608
  br label %wcond_173
wcond_173:
  %t609 = load i64, ptr %t608
  %t610 = load i64, ptr %t607
  %t611 = icmp slt i64 %t609, %t610
  br i1 %t611, label %wbody_174, label %wend_175
wbody_174:
  %t612 = load i64, ptr %t391
  %t613 = load i64, ptr %t439
  %t614 = load i64, ptr %t540
  %t615 = load i64, ptr %t604
  %t616 = load i64, ptr %t608
  %t617 = add i64 %t615, %t616
  %t618 = load i64, ptr %t607
  %t619 = load i64, ptr %t608
  %t620 = sub i64 %t618, %t619
  %t621 = call i64 @up_dynlib_call3(i64 %t612, i64 %t613, i64 %t614, i64 %t617, i64 %t620)
  %t622 = call i64 @up_rt_http_core_rtSextI32(i64 %t621)
  store i64 %t622, ptr %t623
  %t624 = load i64, ptr %t623
  %t625 = icmp sle i64 %t624, 0
  br i1 %t625, label %then_176, label %endif_178
then_176:
  br label %wend_175
endif_178:
  %t626 = load i64, ptr %t623
  %t627 = load i64, ptr %t608
  %t628 = add i64 %t627, %t626
  store i64 %t628, ptr %t608
  br label %wcond_173
wend_175:
  %t629 = call i64 @up_bytes_alloc(i64 16384)
  call void @up_mark_shared(i64 %t629)
  call void @up_promote(i64 %t629, i32 %t601)
  store i64 %t629, ptr %t630
  %t631 = load i64, ptr %t630
  %t632 = call i64 @up_c_bytes_ptr(i64 %t631)
  store i64 %t632, ptr %t633
  br label %wcond_179
wcond_179:
  br i1 true, label %wbody_180, label %wend_181
wbody_180:
  %t634 = call i32 @up_scope_enter()
  %t635 = load i64, ptr %t391
  %t636 = load i64, ptr %t442
  %t637 = load i64, ptr %t540
  %t638 = load i64, ptr %t633
  %t639 = call i64 @up_dynlib_call3(i64 %t635, i64 %t636, i64 %t637, i64 %t638, i64 16384)
  %t640 = call i64 @up_rt_http_core_rtSextI32(i64 %t639)
  store i64 %t640, ptr %t641
  %t642 = load i64, ptr %t641
  %t643 = icmp sle i64 %t642, 0
  br i1 %t643, label %then_182, label %endif_184
then_182:
  call void @up_scope_exit(i32 %t634)
  br label %wend_181
endif_184:
  %t644 = load i64, ptr %t353
  %t645 = call i64 @up_bytebuf_len(i64 %t644)
  %t646 = load i64, ptr %t641
  %t647 = add i64 %t645, %t646
  %t648 = load i64, ptr %t354
  %t649 = icmp sgt i64 %t647, %t648
  br i1 %t649, label %then_185, label %endif_187
then_185:
  call void @up_scope_exit(i32 %t634)
  br label %wend_181
endif_187:
  %t650 = call i32 @up_scope_enter()
  %t651 = load i64, ptr %t630
  %t652 = load i64, ptr %t641
  %t653 = call i64 @up_bytes_slice(i64 %t651, i64 0, i64 %t652)
  store i64 %t653, ptr %t654
  %t655 = load i64, ptr %t353
  %t656 = load i64, ptr %t654
  %t657 = call i64 @up_bytebuf_push_bytes(i64 %t655, i64 %t656)
  call void @up_scope_exit(i32 %t650)
  call void @up_scope_exit(i32 %t634)
  br label %wcond_179
wend_181:
  %t658 = load i64, ptr %t445
  %t659 = icmp ne i64 %t658, 0
  br i1 %t659, label %then_188, label %endif_190
then_188:
  %t660 = load i64, ptr %t391
  %t661 = load i64, ptr %t445
  %t662 = load i64, ptr %t540
  %t663 = call i64 @up_dynlib_call1(i64 %t660, i64 %t661, i64 %t662)
  br label %endif_190
endif_190:
  call void @up_scope_exit(i32 %t601)
  br label %endif_172
endif_172:
  %t664 = load i64, ptr %t421
  %t665 = icmp ne i64 %t664, 0
  br i1 %t665, label %then_191, label %endif_193
then_191:
  %t666 = load i64, ptr %t391
  %t667 = load i64, ptr %t421
  %t668 = load i64, ptr %t540
  %t669 = call i64 @up_dynlib_call1(i64 %t666, i64 %t667, i64 %t668)
  br label %endif_193
endif_193:
  %t670 = load i64, ptr %t409
  %t671 = icmp ne i64 %t670, 0
  br i1 %t671, label %then_194, label %endif_196
then_194:
  %t672 = load i64, ptr %t391
  %t673 = load i64, ptr %t409
  %t674 = load i64, ptr %t503
  %t675 = call i64 @up_dynlib_call1(i64 %t672, i64 %t673, i64 %t674)
  br label %endif_196
endif_196:
  %t676 = load i64, ptr %t391
  call void @up_dynlib_deinit(i64 %t676)
  %t677 = load i64, ptr %t201
  %t678 = call i64 @up_net_close_fd(i64 %t677)
  call void @up_scope_exit(i32 %t389)
  br label %endif_106
endif_106:
  %t679 = load i64, ptr %t353
  %t680 = call i64 @up_bytebuf_to_bytes(i64 %t679)
  call void @up_mark_shared(i64 %t680)
  call void @up_promote(i64 %t680, i32 %t1)
  store i64 %t680, ptr %t681
  %t682 = load i64, ptr %t681
  %t683 = call i64 @up_rt_http_core_rtHttpFindHeaderEnd(i64 %t682)
  store i64 %t683, ptr %t684
  %t685 = load i64, ptr %t684
  %t686 = icmp slt i64 %t685, 0
  br i1 %t686, label %then_197, label %endif_199
then_197:
  %t687 = load i64, ptr %t681
  %t688 = call i64 @up_http_res_make(i64 0, i64 %t687, ptr @.us_rt_http_core.75)
  %t689 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t688, i32 %t689)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t688
endif_199:
  %t690 = load i64, ptr %t681
  %t691 = load i64, ptr %t684
  %t692 = call i64 @up_bytes_slice(i64 %t690, i64 0, i64 %t691)
  %t693 = call ptr @up_bytes_to_str(i64 %t692)
  store ptr %t693, ptr %t694
  store i64 0, ptr %t695
  %t696 = load ptr, ptr %t694
  %t697 = call i64 @up_str_index_of(ptr %t696, ptr @.us_rt_http_core.76)
  store i64 %t697, ptr %t698
  %t699 = load ptr, ptr %t694
  call void @up_str_mark_shared(ptr %t699)
  call void @up_str_promote(ptr %t699, i32 %t1)
  store ptr %t699, ptr %t700
  %t701 = load i64, ptr %t698
  %t702 = icmp sge i64 %t701, 0
  br i1 %t702, label %then_200, label %endif_202
then_200:
  %t703 = call i32 @up_scope_enter()
  %t704 = load ptr, ptr %t694
  %t705 = load i64, ptr %t698
  %t706 = call ptr @up_str_slice(ptr %t704, i64 0, i64 %t705)
  %t707 = call ptr @up_str_trim(ptr %t706)
  %t708 = load ptr, ptr %t700
  %t709 = call ptr @up_str_overwrite(ptr %t708, ptr %t707, i32 %t1, i1 0)
  store ptr %t709, ptr %t700
  call void @up_scope_exit(i32 %t703)
  br label %endif_202
endif_202:
  %t710 = load ptr, ptr %t700
  %t711 = call i1 @up_str_starts_with(ptr %t710, ptr @.us_rt_http_core.77)
  %t712 = xor i1 %t711, true
  br i1 %t712, label %then_203, label %endif_205
then_203:
  %t713 = load i64, ptr %t681
  %t714 = load ptr, ptr %t694
  %t715 = call i64 @up_http_res_make(i64 0, i64 %t713, ptr %t714)
  %t716 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t715, i32 %t716)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t715
endif_205:
  %t717 = load ptr, ptr %t700
  %t718 = call i64 @up_str_index_of(ptr %t717, ptr @.us_rt_http_core.78)
  store i64 %t718, ptr %t719
  %t720 = load i64, ptr %t719
  %t721 = icmp sge i64 %t720, 0
  br i1 %t721, label %then_206, label %endif_208
then_206:
  %t722 = call i32 @up_scope_enter()
  %t723 = load ptr, ptr %t700
  %t724 = load i64, ptr %t719
  %t725 = add i64 %t724, 1
  %t726 = load ptr, ptr %t700
  %t727 = call i64 @up_str_len(ptr %t726)
  %t728 = call ptr @up_str_slice(ptr %t723, i64 %t725, i64 %t727)
  %t729 = call ptr @up_str_trim(ptr %t728)
  call void @up_str_promote(ptr %t729, i32 %t722)
  store ptr %t729, ptr %t730
  %t731 = load ptr, ptr %t730
  %t732 = call i64 @up_str_index_of(ptr %t731, ptr @.us_rt_http_core.79)
  store i64 %t732, ptr %t733
  %t734 = load i64, ptr %t733
  %t735 = icmp sgt i64 %t734, 0
  br i1 %t735, label %then_209, label %else_210
then_209:
  %t736 = call i32 @up_scope_enter()
  %t737 = load ptr, ptr %t730
  %t738 = load i64, ptr %t733
  %t739 = call ptr @up_str_slice(ptr %t737, i64 0, i64 %t738)
  %t740 = call i64 @up_str_to_int(ptr %t739)
  store i64 %t740, ptr %t695
  call void @up_scope_exit(i32 %t736)
  br label %endif_211
else_210:
  %t741 = load ptr, ptr %t730
  %t742 = call i64 @up_str_to_int(ptr %t741)
  store i64 %t742, ptr %t695
  br label %endif_211
endif_211:
  call void @up_scope_exit(i32 %t722)
  br label %endif_208
endif_208:
  %t743 = load i64, ptr %t681
  %t744 = load i64, ptr %t684
  %t745 = add i64 %t744, 4
  %t746 = load i64, ptr %t681
  %t747 = call i64 @up_bytes_len(i64 %t746)
  %t748 = call i64 @up_bytes_slice(i64 %t743, i64 %t745, i64 %t747)
  store i64 %t748, ptr %t749
  store i1 false, ptr %t750
  %t751 = load ptr, ptr %t694
  %t752 = call i64 @up_str_split(ptr %t751, ptr @.us_rt_http_core.80)
  store i64 %t752, ptr %t753
  %t754 = load i64, ptr %t753
  %t755 = call i64 @up_list_len(i64 %t754, i32 367, i32 1)
  store i64 0, ptr %t756
  br label %fcond_212
fcond_212:
  %t758 = load i64, ptr %t756
  %t759 = icmp slt i64 %t758, %t755
  br i1 %t759, label %fbody_213, label %fend_215
fbody_213:
  store i64 %t758, ptr %t757
  %t760 = call i32 @up_scope_enter()
  %t761 = load i64, ptr %t753
  %t762 = load i64, ptr %t757
  %t763 = call ptr @up_list_elem_ptr_8(i64 %t761, i64 %t762, i32 368, i32 1)
  %t764 = load i64, ptr %t763, !tbaa !20
  %t765 = inttoptr i64 %t764 to ptr
  %t766 = call ptr @up_str_trim(ptr %t765)
  %t767 = call ptr @up_str_to_lower(ptr %t766)
  call void @up_str_promote(ptr %t767, i32 %t760)
  store ptr %t767, ptr %t768
  %t770 = load ptr, ptr %t768
  %t771 = call i1 @up_str_starts_with(ptr %t770, ptr @.us_rt_http_core.81)
  store i1 %t771, ptr %t769
  br i1 %t771, label %srhs_216, label %send_217
srhs_216:
  %t772 = load ptr, ptr %t768
  %t773 = call i1 @up_str_contains(ptr %t772, ptr @.us_rt_http_core.82)
  store i1 %t773, ptr %t769
  br label %send_217
send_217:
  %t774 = load i1, ptr %t769
  br i1 %t774, label %then_218, label %endif_220
then_218:
  store i1 true, ptr %t750
  call void @up_scope_exit(i32 %t760)
  br label %fend_215
endif_220:
  call void @up_scope_exit(i32 %t760)
  br label %fstep_214
fstep_214:
  %t775 = load i64, ptr %t756
  %t776 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t775, i64 1)
  %t777 = extractvalue {i64, i1} %t776, 0
  %t778 = extractvalue {i64, i1} %t776, 1
  store i64 %t777, ptr %t756
  br i1 %t778, label %fend_215, label %fcond_212
fend_215:
  %t779 = load i1, ptr %t750
  br i1 %t779, label %then_221, label %endif_223
then_221:
  %t780 = call i32 @up_scope_enter()
  %t781 = load i64, ptr %t749
  %t782 = call i64 @up_rt_http_core_rtHttpDecodeChunked(i64 %t781)
  call void @up_mark_shared(i64 %t782)
  %t783 = load i64, ptr %t749
  call void @up_overwrite(i64 %t783, i64 %t782, i32 %t1)
  store i64 %t782, ptr %t749
  call void @up_scope_exit(i32 %t780)
  br label %endif_223
endif_223:
  %t784 = load i64, ptr %t695
  %t785 = load i64, ptr %t749
  %t786 = load ptr, ptr %t694
  %t787 = call i64 @up_http_res_make(i64 %t784, i64 %t785, ptr %t786)
  %t788 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t787, i32 %t788)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t787
}

define internal ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t15 = alloca ptr
  %t18 = alloca i64
  %t21 = alloca i64
  %t24 = alloca i64
  %t26 = alloca i64
  %t27 = alloca i1
  %t30 = alloca i1
  %t39 = alloca i1
  %t42 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_index_of(ptr %t3, ptr @.us_rt_http_core.83)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp slt i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.84, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.84
endif_3:
  %t9 = load ptr, ptr %t2
  %t10 = load i64, ptr %t5
  %t11 = add i64 %t10, 3
  %t12 = load ptr, ptr %t2
  %t13 = call i64 @up_str_len(ptr %t12)
  %t14 = call ptr @up_str_slice(ptr %t9, i64 %t11, i64 %t13)
  call void @up_str_promote(ptr %t14, i32 %t1)
  store ptr %t14, ptr %t15
  %t16 = load ptr, ptr %t15
  %t17 = call i64 @up_str_index_of(ptr %t16, ptr @.us_rt_http_core.85)
  store i64 %t17, ptr %t18
  %t19 = load ptr, ptr %t15
  %t20 = call i64 @up_str_index_of(ptr %t19, ptr @.us_rt_http_core.86)
  store i64 %t20, ptr %t21
  %t22 = load ptr, ptr %t15
  %t23 = call i64 @up_str_index_of(ptr %t22, ptr @.us_rt_http_core.87)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t18
  store i64 %t25, ptr %t26
  %t28 = load i64, ptr %t21
  %t29 = icmp sge i64 %t28, 0
  store i1 %t29, ptr %t27
  br i1 %t29, label %srhs_4, label %send_5
srhs_4:
  %t31 = load i64, ptr %t26
  %t32 = icmp slt i64 %t31, 0
  store i1 %t32, ptr %t30
  br i1 %t32, label %send_7, label %srhs_6
srhs_6:
  %t33 = load i64, ptr %t21
  %t34 = load i64, ptr %t26
  %t35 = icmp slt i64 %t33, %t34
  store i1 %t35, ptr %t30
  br label %send_7
send_7:
  %t36 = load i1, ptr %t30
  store i1 %t36, ptr %t27
  br label %send_5
send_5:
  %t37 = load i1, ptr %t27
  br i1 %t37, label %then_8, label %endif_10
then_8:
  %t38 = load i64, ptr %t21
  store i64 %t38, ptr %t26
  br label %endif_10
endif_10:
  %t40 = load i64, ptr %t24
  %t41 = icmp sge i64 %t40, 0
  store i1 %t41, ptr %t39
  br i1 %t41, label %srhs_11, label %send_12
srhs_11:
  %t43 = load i64, ptr %t26
  %t44 = icmp slt i64 %t43, 0
  store i1 %t44, ptr %t42
  br i1 %t44, label %send_14, label %srhs_13
srhs_13:
  %t45 = load i64, ptr %t24
  %t46 = load i64, ptr %t26
  %t47 = icmp slt i64 %t45, %t46
  store i1 %t47, ptr %t42
  br label %send_14
send_14:
  %t48 = load i1, ptr %t42
  store i1 %t48, ptr %t39
  br label %send_12
send_12:
  %t49 = load i1, ptr %t39
  br i1 %t49, label %then_15, label %endif_17
then_15:
  %t50 = load i64, ptr %t24
  store i64 %t50, ptr %t26
  br label %endif_17
endif_17:
  %t51 = load i64, ptr %t26
  %t52 = icmp sge i64 %t51, 0
  br i1 %t52, label %then_18, label %endif_20
then_18:
  %t53 = call i32 @up_scope_enter()
  %t54 = load ptr, ptr %t2
  %t55 = load i64, ptr %t5
  %t56 = add i64 %t55, 3
  %t57 = load i64, ptr %t26
  %t58 = add i64 %t56, %t57
  %t59 = call ptr @up_str_slice(ptr %t54, i64 0, i64 %t58)
  %t60 = call ptr @up_str_to_lower(ptr %t59)
  %t61 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t60, i32 %t61)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t60
endif_20:
  %t62 = load ptr, ptr %t2
  %t63 = call ptr @up_str_to_lower(ptr %t62)
  %t64 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t63, i32 %t64)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t63
}

define internal i64 @up_http_request(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  %t8 = alloca ptr
  %t10 = alloca ptr
  %t12 = alloca ptr
  %t14 = alloca i64
  %t15 = alloca i64
  %t16 = alloca i64
  %t26 = alloca i64
  %t29 = alloca i64
  %t30 = alloca i1
  %t31 = alloca i1
  %t32 = alloca i1
  %t33 = alloca i1
  %t34 = alloca i1
  %t55 = alloca ptr
  %t64 = alloca i1
  %t67 = alloca ptr
  %t70 = alloca ptr
  %t71 = alloca i1
  %t85 = alloca i64
  %t95 = alloca ptr
  %t98 = alloca i64
  %t101 = alloca i64
  %t104 = alloca i64
  %t106 = alloca i64
  %t107 = alloca i1
  %t110 = alloca i1
  %t119 = alloca i1
  %t122 = alloca i1
  %t132 = alloca ptr
  %t151 = alloca i1
  %t166 = alloca i64
  %t169 = alloca i64
  %t172 = alloca i64
  %t173 = alloca i64
  %t182 = alloca ptr
  %t185 = alloca ptr
  %t186 = alloca i1
  %t187 = alloca i1
  %t214 = alloca i1
  %t217 = alloca i1
  %t218 = alloca i1
  %t235 = alloca i64
  %t238 = alloca i64
  %t241 = alloca i64
  %t242 = alloca i64
  %t251 = alloca ptr
  %t254 = alloca ptr
  %t255 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  %t7 = load ptr, ptr %t3
  store ptr null, ptr %t3
  call void @up_str_promote(ptr %t7, i32 %t1)
  store ptr %t7, ptr %t8
  %t9 = load ptr, ptr %t2
  store ptr null, ptr %t2
  call void @up_str_promote(ptr %t9, i32 %t1)
  store ptr %t9, ptr %t10
  %t11 = load ptr, ptr %t5
  store ptr null, ptr %t5
  call void @up_str_promote(ptr %t11, i32 %t1)
  store ptr %t11, ptr %t12
  %t13 = load i64, ptr %t4
  store i64 0, ptr %t4
  call void @up_promote(i64 %t13, i32 %t1)
  store i64 %t13, ptr %t14
  store i64 0, ptr %t15
  br label %fcond_1
fcond_1:
  %t17 = load i64, ptr %t15
  %t18 = icmp slt i64 %t17, 6
  br i1 %t18, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t17, ptr %t16
  %t19 = call i32 @up_scope_enter()
  %t20 = load ptr, ptr %t10
  call void @up_str_mark_shared(ptr %t20)
  %t21 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t21)
  %t22 = load i64, ptr %t14
  %t23 = load ptr, ptr %t12
  call void @up_str_mark_shared(ptr %t23)
  %t24 = load i64, ptr %t6
  %t25 = call i64 @up_rt_http_core_rtHttpExchangeOnce(ptr %t20, ptr %t21, i64 %t22, ptr %t23, i64 %t24)
  call void @up_mark_shared(i64 %t25)
  call void @up_promote(i64 %t25, i32 %t19)
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t26
  %t28 = call i64 @up_http_res_status(i64 %t27)
  store i64 %t28, ptr %t29
  %t35 = load i64, ptr %t29
  %t36 = icmp eq i64 %t35, 301
  store i1 %t36, ptr %t34
  br i1 %t36, label %send_6, label %srhs_5
srhs_5:
  %t37 = load i64, ptr %t29
  %t38 = icmp eq i64 %t37, 302
  store i1 %t38, ptr %t34
  br label %send_6
send_6:
  %t39 = load i1, ptr %t34
  store i1 %t39, ptr %t33
  br i1 %t39, label %send_8, label %srhs_7
srhs_7:
  %t40 = load i64, ptr %t29
  %t41 = icmp eq i64 %t40, 303
  store i1 %t41, ptr %t33
  br label %send_8
send_8:
  %t42 = load i1, ptr %t33
  store i1 %t42, ptr %t32
  br i1 %t42, label %send_10, label %srhs_9
srhs_9:
  %t43 = load i64, ptr %t29
  %t44 = icmp eq i64 %t43, 307
  store i1 %t44, ptr %t32
  br label %send_10
send_10:
  %t45 = load i1, ptr %t32
  store i1 %t45, ptr %t31
  br i1 %t45, label %send_12, label %srhs_11
srhs_11:
  %t46 = load i64, ptr %t29
  %t47 = icmp eq i64 %t46, 308
  store i1 %t47, ptr %t31
  br label %send_12
send_12:
  %t48 = load i1, ptr %t31
  store i1 %t48, ptr %t30
  br i1 %t48, label %srhs_13, label %send_14
srhs_13:
  %t49 = load i64, ptr %t16
  %t50 = icmp slt i64 %t49, 5
  store i1 %t50, ptr %t30
  br label %send_14
send_14:
  %t51 = load i1, ptr %t30
  br i1 %t51, label %then_15, label %endif_17
then_15:
  %t52 = call i32 @up_scope_enter()
  %t53 = load i64, ptr %t26
  %t54 = call ptr @up_http_res_header(i64 %t53, ptr @.us_rt_http_core.88)
  call void @up_str_mark_shared(ptr %t54)
  call void @up_str_promote(ptr %t54, i32 %t52)
  store ptr %t54, ptr %t55
  %t56 = load ptr, ptr %t55
  %t58 = call i32 @up_str_cmp(ptr %t56, ptr @.us_rt_http_core.89)
  %t57 = icmp eq i32 %t58, 0
  br i1 %t57, label %then_18, label %endif_20
then_18:
  %t59 = load i64, ptr %t26
  %t60 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t59, i32 %t60)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t59
endif_20:
  %t61 = load ptr, ptr %t8
  %t62 = call ptr @up_str_to_lower(ptr %t61)
  %t63 = call i1 @up_str_starts_with(ptr %t62, ptr @.us_rt_http_core.90)
  store i1 %t63, ptr %t64
  %t65 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t65)
  %t66 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t65)
  call void @up_str_mark_shared(ptr %t66)
  call void @up_str_promote(ptr %t66, i32 %t52)
  store ptr %t66, ptr %t67
  %t68 = load ptr, ptr %t55
  %t69 = call ptr @up_str_to_lower(ptr %t68)
  call void @up_str_promote(ptr %t69, i32 %t52)
  store ptr %t69, ptr %t70
  %t72 = load ptr, ptr %t70
  %t73 = call i1 @up_str_starts_with(ptr %t72, ptr @.us_rt_http_core.91)
  store i1 %t73, ptr %t71
  br i1 %t73, label %send_22, label %srhs_21
srhs_21:
  %t74 = load ptr, ptr %t70
  %t75 = call i1 @up_str_starts_with(ptr %t74, ptr @.us_rt_http_core.92)
  store i1 %t75, ptr %t71
  br label %send_22
send_22:
  %t76 = load i1, ptr %t71
  br i1 %t76, label %then_23, label %else_24
then_23:
  %t77 = load ptr, ptr %t55
  %t78 = load ptr, ptr %t8
  %t79 = call ptr @up_str_overwrite(ptr %t78, ptr %t77, i32 %t1, i1 1)
  store ptr %t79, ptr %t8
  br label %endif_25
else_24:
  %t80 = load ptr, ptr %t55
  %t81 = call i1 @up_str_starts_with(ptr %t80, ptr @.us_rt_http_core.93)
  br i1 %t81, label %then_26, label %else_27
then_26:
  %t82 = call i32 @up_scope_enter()
  %t83 = load ptr, ptr %t8
  %t84 = call i64 @up_str_index_of(ptr %t83, ptr @.us_rt_http_core.94)
  store i64 %t84, ptr %t85
  %t86 = load i64, ptr %t85
  %t87 = icmp sge i64 %t86, 0
  br i1 %t87, label %then_29, label %endif_31
then_29:
  %t88 = call i32 @up_scope_enter()
  %t89 = load ptr, ptr %t8
  %t90 = load i64, ptr %t85
  %t91 = add i64 %t90, 3
  %t92 = load ptr, ptr %t8
  %t93 = call i64 @up_str_len(ptr %t92)
  %t94 = call ptr @up_str_slice(ptr %t89, i64 %t91, i64 %t93)
  call void @up_str_promote(ptr %t94, i32 %t88)
  store ptr %t94, ptr %t95
  %t96 = load ptr, ptr %t95
  %t97 = call i64 @up_str_index_of(ptr %t96, ptr @.us_rt_http_core.95)
  store i64 %t97, ptr %t98
  %t99 = load ptr, ptr %t95
  %t100 = call i64 @up_str_index_of(ptr %t99, ptr @.us_rt_http_core.96)
  store i64 %t100, ptr %t101
  %t102 = load ptr, ptr %t95
  %t103 = call i64 @up_str_index_of(ptr %t102, ptr @.us_rt_http_core.97)
  store i64 %t103, ptr %t104
  %t105 = load i64, ptr %t98
  store i64 %t105, ptr %t106
  %t108 = load i64, ptr %t101
  %t109 = icmp sge i64 %t108, 0
  store i1 %t109, ptr %t107
  br i1 %t109, label %srhs_32, label %send_33
srhs_32:
  %t111 = load i64, ptr %t106
  %t112 = icmp slt i64 %t111, 0
  store i1 %t112, ptr %t110
  br i1 %t112, label %send_35, label %srhs_34
srhs_34:
  %t113 = load i64, ptr %t101
  %t114 = load i64, ptr %t106
  %t115 = icmp slt i64 %t113, %t114
  store i1 %t115, ptr %t110
  br label %send_35
send_35:
  %t116 = load i1, ptr %t110
  store i1 %t116, ptr %t107
  br label %send_33
send_33:
  %t117 = load i1, ptr %t107
  br i1 %t117, label %then_36, label %endif_38
then_36:
  %t118 = load i64, ptr %t101
  store i64 %t118, ptr %t106
  br label %endif_38
endif_38:
  %t120 = load i64, ptr %t104
  %t121 = icmp sge i64 %t120, 0
  store i1 %t121, ptr %t119
  br i1 %t121, label %srhs_39, label %send_40
srhs_39:
  %t123 = load i64, ptr %t106
  %t124 = icmp slt i64 %t123, 0
  store i1 %t124, ptr %t122
  br i1 %t124, label %send_42, label %srhs_41
srhs_41:
  %t125 = load i64, ptr %t104
  %t126 = load i64, ptr %t106
  %t127 = icmp slt i64 %t125, %t126
  store i1 %t127, ptr %t122
  br label %send_42
send_42:
  %t128 = load i1, ptr %t122
  store i1 %t128, ptr %t119
  br label %send_40
send_40:
  %t129 = load i1, ptr %t119
  br i1 %t129, label %then_43, label %endif_45
then_43:
  %t130 = load i64, ptr %t104
  store i64 %t130, ptr %t106
  br label %endif_45
endif_45:
  %t131 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t131)
  call void @up_str_promote(ptr %t131, i32 %t88)
  store ptr %t131, ptr %t132
  %t133 = load i64, ptr %t106
  %t134 = icmp sge i64 %t133, 0
  br i1 %t134, label %then_46, label %endif_48
then_46:
  %t135 = call i32 @up_scope_enter()
  %t136 = load ptr, ptr %t8
  %t137 = load i64, ptr %t85
  %t138 = add i64 %t137, 3
  %t139 = load i64, ptr %t106
  %t140 = add i64 %t138, %t139
  %t141 = call ptr @up_str_slice(ptr %t136, i64 0, i64 %t140)
  %t142 = load ptr, ptr %t132
  %t143 = call ptr @up_str_overwrite(ptr %t142, ptr %t141, i32 %t88, i1 0)
  store ptr %t143, ptr %t132
  call void @up_scope_exit(i32 %t135)
  br label %endif_48
endif_48:
  %t144 = load ptr, ptr %t132
  %t145 = load ptr, ptr %t55
  %t146 = call ptr @up_str_concat(ptr %t144, ptr %t145)
  %t147 = load ptr, ptr %t8
  %t148 = call ptr @up_str_overwrite(ptr %t147, ptr %t146, i32 %t1, i1 0)
  store ptr %t148, ptr %t8
  call void @up_scope_exit(i32 %t88)
  br label %endif_31
endif_31:
  call void @up_scope_exit(i32 %t82)
  br label %endif_28
else_27:
  %t149 = load i64, ptr %t26
  %t150 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t149, i32 %t150)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t149
endif_28:
  br label %endif_25
endif_25:
  %t152 = load i1, ptr %t64
  store i1 %t152, ptr %t151
  br i1 %t152, label %srhs_49, label %send_50
srhs_49:
  %t153 = load ptr, ptr %t8
  %t154 = call ptr @up_str_to_lower(ptr %t153)
  %t155 = call i1 @up_str_starts_with(ptr %t154, ptr @.us_rt_http_core.98)
  store i1 %t155, ptr %t151
  br label %send_50
send_50:
  %t156 = load i1, ptr %t151
  br i1 %t156, label %then_51, label %endif_53
then_51:
  %t157 = load i64, ptr %t26
  %t158 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t157, i32 %t158)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t157
endif_53:
  %t159 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t159)
  %t160 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t159)
  %t161 = load ptr, ptr %t67
  %t163 = call i32 @up_str_cmp(ptr %t160, ptr %t161)
  %t162 = icmp ne i32 %t163, 0
  br i1 %t162, label %then_54, label %endif_56
then_54:
  %t164 = call i32 @up_scope_enter()
  %t165 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t165, ptr %t166
  %t167 = load i64, ptr %t14
  %t168 = call i64 @up_gmap_keys(i64 %t167, i64 8)
  store i64 %t168, ptr %t169
  %t170 = load i64, ptr %t169
  %t171 = call i64 @up_list_len(i64 %t170, i32 435, i32 1)
  store i64 0, ptr %t172
  br label %fcond_57
fcond_57:
  %t174 = load i64, ptr %t172
  %t175 = icmp slt i64 %t174, %t171
  br i1 %t175, label %fbody_58, label %fend_60
fbody_58:
  store i64 %t174, ptr %t173
  %t176 = call i32 @up_scope_enter()
  %t177 = load i64, ptr %t169
  %t178 = load i64, ptr %t173
  %t179 = call ptr @up_list_elem_ptr_8(i64 %t177, i64 %t178, i32 436, i32 1)
  %t180 = load i64, ptr %t179, !tbaa !20
  %t181 = inttoptr i64 %t180 to ptr
  call void @up_str_mark_shared(ptr %t181)
  call void @up_str_promote(ptr %t181, i32 %t176)
  store ptr %t181, ptr %t182
  %t183 = load ptr, ptr %t182
  %t184 = call ptr @up_str_to_lower(ptr %t183)
  call void @up_str_promote(ptr %t184, i32 %t176)
  store ptr %t184, ptr %t185
  %t188 = load ptr, ptr %t185
  %t190 = call i32 @up_str_cmp(ptr %t188, ptr @.us_rt_http_core.99)
  %t189 = icmp ne i32 %t190, 0
  store i1 %t189, ptr %t187
  br i1 %t189, label %srhs_61, label %send_62
srhs_61:
  %t191 = load ptr, ptr %t185
  %t193 = call i32 @up_str_cmp(ptr %t191, ptr @.us_rt_http_core.100)
  %t192 = icmp ne i32 %t193, 0
  store i1 %t192, ptr %t187
  br label %send_62
send_62:
  %t194 = load i1, ptr %t187
  store i1 %t194, ptr %t186
  br i1 %t194, label %srhs_63, label %send_64
srhs_63:
  %t195 = load ptr, ptr %t185
  %t197 = call i32 @up_str_cmp(ptr %t195, ptr @.us_rt_http_core.101)
  %t196 = icmp ne i32 %t197, 0
  store i1 %t196, ptr %t186
  br label %send_64
send_64:
  %t198 = load i1, ptr %t186
  br i1 %t198, label %then_65, label %endif_67
then_65:
  %t199 = load i64, ptr %t166
  %t200 = load ptr, ptr %t182
  %t201 = load i64, ptr %t14
  %t202 = load ptr, ptr %t182
  %t203 = ptrtoint ptr %t202 to i64
  %t204 = call i64 @up_gmap_get(i64 %t201, i64 %t203)
  %t205 = inttoptr i64 %t204 to ptr
  %t206 = ptrtoint ptr %t200 to i64
  %t207 = ptrtoint ptr %t205 to i64
  call i64 @up_gmap_set(i64 %t199, i64 %t206, i64 %t207)
  br label %endif_67
endif_67:
  call void @up_scope_exit(i32 %t176)
  br label %fstep_59
fstep_59:
  %t208 = load i64, ptr %t172
  %t209 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t208, i64 1)
  %t210 = extractvalue {i64, i1} %t209, 0
  %t211 = extractvalue {i64, i1} %t209, 1
  store i64 %t210, ptr %t172
  br i1 %t211, label %fend_60, label %fcond_57
fend_60:
  %t212 = load i64, ptr %t166
  store i64 0, ptr %t166
  %t213 = load i64, ptr %t14
  call void @up_overwrite(i64 %t213, i64 %t212, i32 %t1)
  store i64 %t212, ptr %t14
  call void @up_scope_exit(i32 %t164)
  br label %endif_56
endif_56:
  %t215 = load i64, ptr %t29
  %t216 = icmp eq i64 %t215, 303
  store i1 %t216, ptr %t214
  br i1 %t216, label %send_69, label %srhs_68
srhs_68:
  %t219 = load i64, ptr %t29
  %t220 = icmp eq i64 %t219, 301
  store i1 %t220, ptr %t218
  br i1 %t220, label %send_71, label %srhs_70
srhs_70:
  %t221 = load i64, ptr %t29
  %t222 = icmp eq i64 %t221, 302
  store i1 %t222, ptr %t218
  br label %send_71
send_71:
  %t223 = load i1, ptr %t218
  store i1 %t223, ptr %t217
  br i1 %t223, label %srhs_72, label %send_73
srhs_72:
  %t224 = load ptr, ptr %t10
  %t226 = call i32 @up_str_cmp(ptr %t224, ptr @.us_rt_http_core.102)
  %t225 = icmp eq i32 %t226, 0
  store i1 %t225, ptr %t217
  br label %send_73
send_73:
  %t227 = load i1, ptr %t217
  store i1 %t227, ptr %t214
  br label %send_69
send_69:
  %t228 = load i1, ptr %t214
  br i1 %t228, label %then_74, label %endif_76
then_74:
  %t229 = call i32 @up_scope_enter()
  %t230 = load ptr, ptr %t10
  %t231 = call ptr @up_str_overwrite(ptr %t230, ptr @.us_rt_http_core.103, i32 %t1, i1 0)
  store ptr %t231, ptr %t10
  %t232 = load ptr, ptr %t12
  %t233 = call ptr @up_str_overwrite(ptr %t232, ptr @.us_rt_http_core.104, i32 %t1, i1 0)
  store ptr %t233, ptr %t12
  %t234 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t234, ptr %t235
  %t236 = load i64, ptr %t14
  %t237 = call i64 @up_gmap_keys(i64 %t236, i64 8)
  store i64 %t237, ptr %t238
  %t239 = load i64, ptr %t238
  %t240 = call i64 @up_list_len(i64 %t239, i32 449, i32 1)
  store i64 0, ptr %t241
  br label %fcond_77
fcond_77:
  %t243 = load i64, ptr %t241
  %t244 = icmp slt i64 %t243, %t240
  br i1 %t244, label %fbody_78, label %fend_80
fbody_78:
  store i64 %t243, ptr %t242
  %t245 = call i32 @up_scope_enter()
  %t246 = load i64, ptr %t238
  %t247 = load i64, ptr %t242
  %t248 = call ptr @up_list_elem_ptr_8(i64 %t246, i64 %t247, i32 450, i32 1)
  %t249 = load i64, ptr %t248, !tbaa !20
  %t250 = inttoptr i64 %t249 to ptr
  call void @up_str_mark_shared(ptr %t250)
  call void @up_str_promote(ptr %t250, i32 %t245)
  store ptr %t250, ptr %t251
  %t252 = load ptr, ptr %t251
  %t253 = call ptr @up_str_to_lower(ptr %t252)
  call void @up_str_promote(ptr %t253, i32 %t245)
  store ptr %t253, ptr %t254
  %t256 = load ptr, ptr %t254
  %t258 = call i32 @up_str_cmp(ptr %t256, ptr @.us_rt_http_core.105)
  %t257 = icmp ne i32 %t258, 0
  store i1 %t257, ptr %t255
  br i1 %t257, label %srhs_81, label %send_82
srhs_81:
  %t259 = load ptr, ptr %t254
  %t261 = call i32 @up_str_cmp(ptr %t259, ptr @.us_rt_http_core.106)
  %t260 = icmp ne i32 %t261, 0
  store i1 %t260, ptr %t255
  br label %send_82
send_82:
  %t262 = load i1, ptr %t255
  br i1 %t262, label %then_83, label %endif_85
then_83:
  %t263 = load i64, ptr %t235
  %t264 = load ptr, ptr %t251
  %t265 = load i64, ptr %t14
  %t266 = load ptr, ptr %t251
  %t267 = ptrtoint ptr %t266 to i64
  %t268 = call i64 @up_gmap_get(i64 %t265, i64 %t267)
  %t269 = inttoptr i64 %t268 to ptr
  %t270 = ptrtoint ptr %t264 to i64
  %t271 = ptrtoint ptr %t269 to i64
  call i64 @up_gmap_set(i64 %t263, i64 %t270, i64 %t271)
  br label %endif_85
endif_85:
  call void @up_scope_exit(i32 %t245)
  br label %fstep_79
fstep_79:
  %t272 = load i64, ptr %t241
  %t273 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t272, i64 1)
  %t274 = extractvalue {i64, i1} %t273, 0
  %t275 = extractvalue {i64, i1} %t273, 1
  store i64 %t274, ptr %t241
  br i1 %t275, label %fend_80, label %fcond_77
fend_80:
  %t276 = load i64, ptr %t235
  store i64 0, ptr %t235
  %t277 = load i64, ptr %t14
  call void @up_overwrite(i64 %t277, i64 %t276, i32 %t1)
  store i64 %t276, ptr %t14
  call void @up_scope_exit(i32 %t229)
  br label %endif_76
endif_76:
  call void @up_scope_exit(i32 %t19)
  br label %fstep_3
endif_17:
  %t278 = load i64, ptr %t26
  %t279 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t278, i32 %t279)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t278
fstep_3:
  %t280 = load i64, ptr %t15
  %t281 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t280, i64 1)
  %t282 = extractvalue {i64, i1} %t281, 0
  %t283 = extractvalue {i64, i1} %t281, 1
  store i64 %t282, ptr %t15
  br i1 %t283, label %fend_4, label %fcond_1
fend_4:
  %t284 = call i64 @up_bytes_alloc(i64 0)
  %t285 = call i64 @up_http_res_make(i64 0, i64 %t284, ptr @.us_rt_http_core.107)
  %t286 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t285, i32 %t286)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t285
}

; === Self-hosted runtime module: runtime/up/math_core.up ===
define internal double @up_math_pi() alwaysinline nounwind {
entry:
  br label %body
body:
  ret double 3.14159265358979323846
}

define internal double @up_math_e() alwaysinline nounwind {
entry:
  br label %body
body:
  ret double 2.71828182845904523536
}

define internal i1 @up_math_isnan(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = load double, ptr %t1
  %t4 = fcmp une double %t2, %t3
  ret i1 %t4
}

define internal i1 @up_math_isinf(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = load double, ptr %t1
  %t4 = fcmp une double %t2, %t3
  br i1 %t4, label %then_1, label %endif_3
then_1:
  ret i1 false
endif_3:
  %t5 = load double, ptr %t1
  %t6 = load double, ptr %t1
  %t7 = fsub double %t5, %t6
  %t8 = fcmp une double %t7, 0.0
  ret i1 %t8
}

define internal i1 @up_math_isfinite(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = load double, ptr %t1
  %t4 = fsub double %t2, %t3
  %t5 = fcmp oeq double %t4, 0.0
  ret i1 %t5
}

define internal double @up_math_clamp(double %p0, double %p1, double %p2) alwaysinline nounwind {
entry:
  %t1 = alloca double
  %t2 = alloca double
  %t3 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  store double %p1, ptr %t2
  store double %p2, ptr %t3
  %t4 = load double, ptr %t1
  %t5 = load double, ptr %t2
  %t6 = fcmp olt double %t4, %t5
  br i1 %t6, label %then_1, label %endif_3
then_1:
  %t7 = load double, ptr %t2
  ret double %t7
endif_3:
  %t8 = load double, ptr %t1
  %t9 = load double, ptr %t3
  %t10 = fcmp ogt double %t8, %t9
  br i1 %t10, label %then_4, label %endif_6
then_4:
  %t11 = load double, ptr %t3
  ret double %t11
endif_6:
  %t12 = load double, ptr %t1
  ret double %t12
}

; === Self-hosted runtime module: runtime/up/path_core.up ===
@.us_rt_path_core.1 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.2 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.3 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.4 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.5 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.6 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.7 = private unnamed_addr constant [1 x i8] c"\00", align 1

define internal ptr @up_path_join(ptr %p0, ptr %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t6 = alloca i64
  %t9 = alloca i64
  %t18 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load ptr, ptr %t2
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load ptr, ptr %t3
  %t8 = call i64 @up_str_len(ptr %t7)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t6
  %t11 = icmp eq i64 %t10, 0
  br i1 %t11, label %then_1, label %endif_3
then_1:
  %t12 = load ptr, ptr %t3
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t12, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t12
endif_3:
  %t14 = load i64, ptr %t9
  %t15 = icmp eq i64 %t14, 0
  br i1 %t15, label %then_4, label %endif_6
then_4:
  %t16 = load ptr, ptr %t2
  %t17 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t16, i32 %t17)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t16
endif_6:
  %t19 = load ptr, ptr %t2
  %t20 = load i64, ptr %t6
  %t21 = sub i64 %t20, 1
  %t22 = call i64 @up_str_byte_at_i64(ptr %t19, i64 %t21)
  %t23 = icmp eq i64 %t22, 47
  store i1 %t23, ptr %t18
  br i1 %t23, label %send_8, label %srhs_7
srhs_7:
  %t24 = load ptr, ptr %t3
  %t25 = call i64 @up_str_byte_at_i64(ptr %t24, i64 0)
  %t26 = icmp eq i64 %t25, 47
  store i1 %t26, ptr %t18
  br label %send_8
send_8:
  %t27 = load i1, ptr %t18
  br i1 %t27, label %then_9, label %endif_11
then_9:
  %t28 = call i32 @up_scope_enter()
  %t29 = load ptr, ptr %t2
  %t30 = load ptr, ptr %t3
  %t31 = call ptr @up_str_concat(ptr %t29, ptr %t30)
  %t32 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t31, i32 %t32)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t31
endif_11:
  %t33 = load ptr, ptr %t2
  %t34 = call ptr @up_str_concat(ptr %t33, ptr @.us_rt_path_core.1)
  %t35 = load ptr, ptr %t3
  %t36 = call ptr @up_str_concat(ptr %t34, ptr %t35)
  %t37 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t36, i32 %t37)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t36
}

define internal ptr @up_path_base(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t10 = alloca i64
  %t12 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp eq i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.2, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.2
endif_3:
  %t9 = sub i64 0, 1
  store i64 %t9, ptr %t10
  %t11 = load i64, ptr %t5
  store i64 %t11, ptr %t12
  br label %wcond_4
wcond_4:
  %t13 = load i64, ptr %t12
  %t14 = icmp sgt i64 %t13, 0
  br i1 %t14, label %wbody_5, label %wend_6
wbody_5:
  %t15 = load i64, ptr %t12
  %t16 = sub i64 %t15, 1
  store i64 %t16, ptr %t12
  %t17 = load ptr, ptr %t2
  %t18 = load i64, ptr %t12
  %t19 = call i64 @up_str_byte_at_i64(ptr %t17, i64 %t18)
  %t20 = icmp eq i64 %t19, 47
  br i1 %t20, label %then_7, label %endif_9
then_7:
  %t21 = load i64, ptr %t12
  store i64 %t21, ptr %t10
  br label %wend_6
endif_9:
  br label %wcond_4
wend_6:
  %t22 = load i64, ptr %t10
  %t23 = icmp sge i64 %t22, 0
  br i1 %t23, label %then_10, label %endif_12
then_10:
  %t24 = call i32 @up_scope_enter()
  %t25 = load ptr, ptr %t2
  %t26 = load i64, ptr %t10
  %t27 = add i64 %t26, 1
  %t28 = load i64, ptr %t5
  %t29 = call ptr @up_str_slice(ptr %t25, i64 %t27, i64 %t28)
  %t30 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t29, i32 %t30)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t29
endif_12:
  %t31 = load ptr, ptr %t2
  %t32 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t31, i32 %t32)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t31
}

define internal ptr @up_path_dir(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t10 = alloca i64
  %t12 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp eq i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.3, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.3
endif_3:
  %t9 = sub i64 0, 1
  store i64 %t9, ptr %t10
  %t11 = load i64, ptr %t5
  store i64 %t11, ptr %t12
  br label %wcond_4
wcond_4:
  %t13 = load i64, ptr %t12
  %t14 = icmp sgt i64 %t13, 0
  br i1 %t14, label %wbody_5, label %wend_6
wbody_5:
  %t15 = load i64, ptr %t12
  %t16 = sub i64 %t15, 1
  store i64 %t16, ptr %t12
  %t17 = load ptr, ptr %t2
  %t18 = load i64, ptr %t12
  %t19 = call i64 @up_str_byte_at_i64(ptr %t17, i64 %t18)
  %t20 = icmp eq i64 %t19, 47
  br i1 %t20, label %then_7, label %endif_9
then_7:
  %t21 = load i64, ptr %t12
  store i64 %t21, ptr %t10
  br label %wend_6
endif_9:
  br label %wcond_4
wend_6:
  %t22 = load i64, ptr %t10
  %t23 = icmp eq i64 %t22, 0
  br i1 %t23, label %then_10, label %endif_12
then_10:
  %t24 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.4, i32 %t24)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.4
endif_12:
  %t25 = load i64, ptr %t10
  %t26 = icmp sgt i64 %t25, 0
  br i1 %t26, label %then_13, label %endif_15
then_13:
  %t27 = call i32 @up_scope_enter()
  %t28 = load ptr, ptr %t2
  %t29 = load i64, ptr %t10
  %t30 = call ptr @up_str_slice(ptr %t28, i64 0, i64 %t29)
  %t31 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t30, i32 %t31)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t30
endif_15:
  %t32 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.5, i32 %t32)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.5
}

define internal ptr @up_path_ext(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t10 = alloca i64
  %t12 = alloca i64
  %t20 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp eq i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.6, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.6
endif_3:
  %t9 = sub i64 0, 1
  store i64 %t9, ptr %t10
  %t11 = load i64, ptr %t5
  store i64 %t11, ptr %t12
  br label %wcond_4
wcond_4:
  %t13 = load i64, ptr %t12
  %t14 = icmp sgt i64 %t13, 0
  br i1 %t14, label %wbody_5, label %wend_6
wbody_5:
  %t15 = load i64, ptr %t12
  %t16 = sub i64 %t15, 1
  store i64 %t16, ptr %t12
  %t17 = load ptr, ptr %t2
  %t18 = load i64, ptr %t12
  %t19 = call i64 @up_str_byte_at_i64(ptr %t17, i64 %t18)
  store i64 %t19, ptr %t20
  %t21 = load i64, ptr %t20
  %t22 = icmp eq i64 %t21, 47
  br i1 %t22, label %then_7, label %endif_9
then_7:
  br label %wend_6
endif_9:
  %t23 = load i64, ptr %t20
  %t24 = icmp eq i64 %t23, 46
  br i1 %t24, label %then_10, label %endif_12
then_10:
  %t25 = load i64, ptr %t12
  store i64 %t25, ptr %t10
  br label %wend_6
endif_12:
  br label %wcond_4
wend_6:
  %t26 = load i64, ptr %t10
  %t27 = icmp sge i64 %t26, 0
  br i1 %t27, label %then_13, label %endif_15
then_13:
  %t28 = call i32 @up_scope_enter()
  %t29 = load ptr, ptr %t2
  %t30 = load i64, ptr %t10
  %t31 = load i64, ptr %t5
  %t32 = call ptr @up_str_slice(ptr %t29, i64 %t30, i64 %t31)
  %t33 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t32, i32 %t33)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t32
endif_15:
  %t34 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.7, i32 %t34)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.7
}

define internal i1 @up_path_is_abs(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  %t4 = icmp eq i64 %t3, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  ret i1 false
endif_3:
  %t5 = load ptr, ptr %t1
  %t6 = call i64 @up_str_byte_at_i64(ptr %t5, i64 0)
  %t7 = icmp eq i64 %t6, 47
  ret i1 %t7
}

; === Self-hosted runtime module: runtime/up/str_core.up ===
@.us_rt_str_core.1 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.2 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.3 = private unnamed_addr constant [42 x i8] c"E_OOM: strings.repeat exceeds 256MB limit\00", align 1
@.us_rt_str_core.4 = private unnamed_addr constant [43 x i8] c"E_OOM: strings.padLeft exceeds 256MB limit\00", align 1
@.us_rt_str_core.5 = private unnamed_addr constant [44 x i8] c"E_OOM: strings.padRight exceeds 256MB limit\00", align 1
@.us_rt_str_core.6 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.7 = private unnamed_addr constant [2 x i8] c"0\00", align 1
@.us_rt_str_core.8 = private unnamed_addr constant [17 x i8] c"0123456789abcdef\00", align 1
@.us_rt_str_core.9 = private unnamed_addr constant [17 x i8] c"0123456789ABCDEF\00", align 1
@.us_rt_str_core.10 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.11 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.12 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.13 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.14 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.15 = private unnamed_addr constant [3 x i8] c"0b\00", align 1
@.us_rt_str_core.16 = private unnamed_addr constant [3 x i8] c"0o\00", align 1
@.us_rt_str_core.17 = private unnamed_addr constant [3 x i8] c"0x\00", align 1
@.us_rt_str_core.18 = private unnamed_addr constant [3 x i8] c"0X\00", align 1
@.us_rt_str_core.19 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.20 = private unnamed_addr constant [2 x i8] c"e\00", align 1
@.us_rt_str_core.21 = private unnamed_addr constant [2 x i8] c"E\00", align 1
@.us_rt_str_core.22 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.23 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.24 = private unnamed_addr constant [2 x i8] c"0\00", align 1
@.us_rt_str_core.25 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.26 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.27 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.28 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.29 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.30 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.31 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.32 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.33 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.34 = private unnamed_addr constant [3 x i8] c"0b\00", align 1
@.us_rt_str_core.35 = private unnamed_addr constant [3 x i8] c"0o\00", align 1
@.us_rt_str_core.36 = private unnamed_addr constant [3 x i8] c"0x\00", align 1
@.us_rt_str_core.37 = private unnamed_addr constant [3 x i8] c"0X\00", align 1

define internal ptr @up_strings_join(i64 %p0, ptr %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca ptr
  %t6 = alloca i64
  %t11 = alloca i64
  %t13 = alloca i64
  %t14 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load i64, ptr %t2
  %t5 = call i64 @up_list_len(i64 %t4, i32 7, i32 1)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = icmp eq i64 %t7, 0
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.1, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.1
endif_3:
  %t10 = call i64 @up_strbuf_new()
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t6
  store i64 0, ptr %t13
  br label %fcond_4
fcond_4:
  %t15 = load i64, ptr %t13
  %t16 = icmp slt i64 %t15, %t12
  br i1 %t16, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t15, ptr %t14
  %t17 = load i64, ptr %t14
  %t18 = icmp sgt i64 %t17, 0
  br i1 %t18, label %then_8, label %endif_10
then_8:
  %t19 = load i64, ptr %t11
  %t20 = load ptr, ptr %t3
  %t21 = call i64 @up_strbuf_append(i64 %t19, ptr %t20)
  br label %endif_10
endif_10:
  %t22 = load i64, ptr %t11
  %t23 = load i64, ptr %t2
  %t24 = load i64, ptr %t14
  %t25 = call ptr @up_list_elem_ptr_8(i64 %t23, i64 %t24, i32 12, i32 1)
  %t26 = load i64, ptr %t25, !tbaa !20
  %t27 = inttoptr i64 %t26 to ptr
  %t28 = call i64 @up_strbuf_append(i64 %t22, ptr %t27)
  br label %fstep_6
fstep_6:
  %t29 = load i64, ptr %t13
  %t30 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t29, i64 1)
  %t31 = extractvalue {i64, i1} %t30, 0
  %t32 = extractvalue {i64, i1} %t30, 1
  store i64 %t31, ptr %t13
  br i1 %t32, label %fend_7, label %fcond_4
fend_7:
  %t33 = load i64, ptr %t11
  %t34 = call ptr @up_strbuf_str(i64 %t33)
  %t35 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t34, i32 %t35)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t34
}

define internal ptr @up_strings_repeat(ptr %p0, i64 %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t6 = alloca i64
  %t7 = alloca i1
  %t14 = alloca i64
  %t22 = alloca i64
  %t24 = alloca i64
  %t25 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load ptr, ptr %t2
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t8 = load i64, ptr %t3
  %t9 = icmp sle i64 %t8, 0
  store i1 %t9, ptr %t7
  br i1 %t9, label %send_2, label %srhs_1
srhs_1:
  %t10 = load i64, ptr %t6
  %t11 = icmp eq i64 %t10, 0
  store i1 %t11, ptr %t7
  br label %send_2
send_2:
  %t12 = load i1, ptr %t7
  br i1 %t12, label %then_3, label %endif_5
then_3:
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.2, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.2
endif_5:
  store i64 268435456, ptr %t14
  %t15 = load i64, ptr %t3
  %t16 = load i64, ptr %t14
  %t17 = load i64, ptr %t6
  %t18 = call i64 @up_checked_sdiv(i64 %t16, i64 %t17, i32 23, i32 27)
  %t19 = icmp sgt i64 %t15, %t18
  br i1 %t19, label %then_6, label %endif_8
then_6:
  %t20 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.3, i32 24, i32 1)
  unreachable
endif_8:
  %t21 = call i64 @up_strbuf_new()
  store i64 %t21, ptr %t22
  %t23 = load i64, ptr %t3
  store i64 0, ptr %t24
  br label %fcond_9
fcond_9:
  %t26 = load i64, ptr %t24
  %t27 = icmp slt i64 %t26, %t23
  br i1 %t27, label %fbody_10, label %fend_12
fbody_10:
  store i64 %t26, ptr %t25
  %t28 = load i64, ptr %t22
  %t29 = load ptr, ptr %t2
  %t30 = call i64 @up_strbuf_append(i64 %t28, ptr %t29)
  br label %fstep_11
fstep_11:
  %t31 = load i64, ptr %t24
  %t32 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t31, i64 1)
  %t33 = extractvalue {i64, i1} %t32, 0
  %t34 = extractvalue {i64, i1} %t32, 1
  store i64 %t33, ptr %t24
  br i1 %t34, label %fend_12, label %fcond_9
fend_12:
  %t35 = load i64, ptr %t22
  %t36 = call ptr @up_strbuf_str(i64 %t35)
  %t37 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t36, i32 %t37)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t36
}

define internal ptr @up_strings_pad_left(ptr %p0, i64 %p1, ptr %p2) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t4 = alloca ptr
  %t7 = alloca i64
  %t16 = alloca i64
  %t23 = alloca i64
  %t27 = alloca i64
  %t28 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  store ptr %p2, ptr %t4
  %t5 = load ptr, ptr %t2
  %t6 = call i64 @up_str_len(ptr %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t3
  %t9 = load i64, ptr %t7
  %t10 = icmp sle i64 %t8, %t9
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = load ptr, ptr %t2
  %t12 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t11, i32 %t12)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t11
endif_3:
  %t13 = load i64, ptr %t3
  %t14 = icmp sgt i64 %t13, 268435456
  br i1 %t14, label %then_4, label %endif_6
then_4:
  %t15 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.4, i32 39, i32 1)
  unreachable
endif_6:
  store i64 32, ptr %t16
  %t17 = load ptr, ptr %t4
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = icmp sgt i64 %t18, 0
  br i1 %t19, label %then_7, label %endif_9
then_7:
  %t20 = load ptr, ptr %t4
  %t21 = call i64 @up_str_byte_at_i64(ptr %t20, i64 0)
  store i64 %t21, ptr %t16
  br label %endif_9
endif_9:
  %t22 = call i64 @up_strbuf_new()
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t3
  %t25 = load i64, ptr %t7
  %t26 = sub i64 %t24, %t25
  store i64 0, ptr %t27
  br label %fcond_10
fcond_10:
  %t29 = load i64, ptr %t27
  %t30 = icmp slt i64 %t29, %t26
  br i1 %t30, label %fbody_11, label %fend_13
fbody_11:
  store i64 %t29, ptr %t28
  %t31 = load i64, ptr %t23
  %t32 = load i64, ptr %t16
  %t33 = and i64 %t32, 255
  %t34 = trunc i64 %t33 to i8
  %t35 = call i64 @up_strbuf_append_byte(i64 %t31, i8 %t34)
  br label %fstep_12
fstep_12:
  %t36 = load i64, ptr %t27
  %t37 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t36, i64 1)
  %t38 = extractvalue {i64, i1} %t37, 0
  %t39 = extractvalue {i64, i1} %t37, 1
  store i64 %t38, ptr %t27
  br i1 %t39, label %fend_13, label %fcond_10
fend_13:
  %t40 = load i64, ptr %t23
  %t41 = load ptr, ptr %t2
  %t42 = call i64 @up_strbuf_append(i64 %t40, ptr %t41)
  %t43 = load i64, ptr %t23
  %t44 = call ptr @up_strbuf_str(i64 %t43)
  %t45 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t44, i32 %t45)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t44
}

define internal ptr @up_strings_pad_right(ptr %p0, i64 %p1, ptr %p2) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t4 = alloca ptr
  %t7 = alloca i64
  %t16 = alloca i64
  %t23 = alloca i64
  %t30 = alloca i64
  %t31 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  store ptr %p2, ptr %t4
  %t5 = load ptr, ptr %t2
  %t6 = call i64 @up_str_len(ptr %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t3
  %t9 = load i64, ptr %t7
  %t10 = icmp sle i64 %t8, %t9
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = load ptr, ptr %t2
  %t12 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t11, i32 %t12)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t11
endif_3:
  %t13 = load i64, ptr %t3
  %t14 = icmp sgt i64 %t13, 268435456
  br i1 %t14, label %then_4, label %endif_6
then_4:
  %t15 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.5, i32 57, i32 1)
  unreachable
endif_6:
  store i64 32, ptr %t16
  %t17 = load ptr, ptr %t4
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = icmp sgt i64 %t18, 0
  br i1 %t19, label %then_7, label %endif_9
then_7:
  %t20 = load ptr, ptr %t4
  %t21 = call i64 @up_str_byte_at_i64(ptr %t20, i64 0)
  store i64 %t21, ptr %t16
  br label %endif_9
endif_9:
  %t22 = call i64 @up_strbuf_new()
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t23
  %t25 = load ptr, ptr %t2
  %t26 = call i64 @up_strbuf_append(i64 %t24, ptr %t25)
  %t27 = load i64, ptr %t3
  %t28 = load i64, ptr %t7
  %t29 = sub i64 %t27, %t28
  store i64 0, ptr %t30
  br label %fcond_10
fcond_10:
  %t32 = load i64, ptr %t30
  %t33 = icmp slt i64 %t32, %t29
  br i1 %t33, label %fbody_11, label %fend_13
fbody_11:
  store i64 %t32, ptr %t31
  %t34 = load i64, ptr %t23
  %t35 = load i64, ptr %t16
  %t36 = and i64 %t35, 255
  %t37 = trunc i64 %t36 to i8
  %t38 = call i64 @up_strbuf_append_byte(i64 %t34, i8 %t37)
  br label %fstep_12
fstep_12:
  %t39 = load i64, ptr %t30
  %t40 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t39, i64 1)
  %t41 = extractvalue {i64, i1} %t40, 0
  %t42 = extractvalue {i64, i1} %t40, 1
  store i64 %t41, ptr %t30
  br i1 %t42, label %fend_13, label %fcond_10
fend_13:
  %t43 = load i64, ptr %t23
  %t44 = call ptr @up_strbuf_str(i64 %t43)
  %t45 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t44, i32 %t45)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t44
}

define internal ptr @up_strings_reverse(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t7 = alloca i64
  %t11 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_chars(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = call i64 @up_strbuf_new()
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t5
  %t9 = call i64 @up_list_len(i64 %t8, i32 74, i32 1)
  %t10 = sub i64 %t9, 1
  store i64 %t10, ptr %t11
  br label %wcond_1
wcond_1:
  %t12 = load i64, ptr %t11
  %t13 = icmp sge i64 %t12, 0
  br i1 %t13, label %wbody_2, label %wend_3
wbody_2:
  %t14 = load i64, ptr %t7
  %t15 = load i64, ptr %t5
  %t16 = load i64, ptr %t11
  %t17 = call ptr @up_list_elem_ptr_8(i64 %t15, i64 %t16, i32 76, i32 1)
  %t18 = load i64, ptr %t17, !tbaa !20
  %t19 = inttoptr i64 %t18 to ptr
  %t20 = call i64 @up_strbuf_append(i64 %t14, ptr %t19)
  %t21 = load i64, ptr %t11
  %t22 = sub i64 %t21, 1
  store i64 %t22, ptr %t11
  br label %wcond_1
wend_3:
  %t23 = load i64, ptr %t7
  %t24 = call ptr @up_strbuf_str(i64 %t23)
  %t25 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t24, i32 %t25)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t24
}

define internal i64 @up_str_index_of_from(ptr %p0, ptr %p1, i64 %p2) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca ptr
  %t3 = alloca i64
  %t6 = alloca i64
  %t9 = alloca i64
  %t11 = alloca i64
  %t30 = alloca %UpSpan
  %t34 = alloca %UpSpan
  %t37 = alloca i64
  %t42 = alloca i64
  %t44 = alloca i64
  %t53 = alloca i64
  %t54 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  store ptr %p1, ptr %t2
  store i64 %p2, ptr %t3
  %t4 = load ptr, ptr %t1
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load ptr, ptr %t2
  %t8 = call i64 @up_str_len(ptr %t7)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t3
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t11
  %t13 = icmp slt i64 %t12, 0
  br i1 %t13, label %then_1, label %endif_3
then_1:
  store i64 0, ptr %t11
  br label %endif_3
endif_3:
  %t14 = load i64, ptr %t9
  %t15 = icmp eq i64 %t14, 0
  br i1 %t15, label %then_4, label %endif_6
then_4:
  %t16 = load i64, ptr %t11
  %t17 = load i64, ptr %t6
  %t18 = icmp sle i64 %t16, %t17
  br i1 %t18, label %then_7, label %endif_9
then_7:
  %t19 = load i64, ptr %t11
  ret i64 %t19
endif_9:
  %t20 = sub i64 0, 1
  ret i64 %t20
endif_6:
  %t21 = load i64, ptr %t11
  %t22 = load i64, ptr %t9
  %t23 = add i64 %t21, %t22
  %t24 = load i64, ptr %t6
  %t25 = icmp sgt i64 %t23, %t24
  br i1 %t25, label %then_10, label %endif_12
then_10:
  %t26 = sub i64 0, 1
  ret i64 %t26
endif_12:
  %t27 = load ptr, ptr %t1
  %t28 = load i64, ptr %t6
  %t29 = call %UpSpan @up_str_read_n(ptr %t27, i64 0, i64 %t28, i32 94, i32 1)
  store %UpSpan %t29, ptr %t30
  %t31 = load ptr, ptr %t2
  %t32 = load i64, ptr %t9
  %t33 = call %UpSpan @up_str_read_n(ptr %t31, i64 0, i64 %t32, i32 95, i32 1)
  store %UpSpan %t33, ptr %t34
  %t35 = load %UpSpan, ptr %t34
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 96, i32 1)
  store i64 %t36, ptr %t37
  %t38 = load i64, ptr %t6
  %t39 = load i64, ptr %t9
  %t40 = sub i64 %t38, %t39
  %t41 = add i64 %t40, 1
  store i64 %t41, ptr %t42
  %t43 = load i64, ptr %t11
  store i64 %t43, ptr %t44
  br label %wcond_13
wcond_13:
  %t45 = load i64, ptr %t44
  %t46 = load i64, ptr %t42
  %t47 = icmp slt i64 %t45, %t46
  br i1 %t47, label %wbody_14, label %wend_15
wbody_14:
  %t48 = load %UpSpan, ptr %t30
  %t49 = load i64, ptr %t44
  %t50 = call i64 @up_span_byte_at(%UpSpan %t48, i64 %t49, i32 100, i32 1)
  %t51 = load i64, ptr %t37
  %t52 = icmp eq i64 %t50, %t51
  br i1 %t52, label %then_16, label %endif_18
then_16:
  store i64 1, ptr %t53
  br label %wcond_19
wcond_19:
  %t55 = load i64, ptr %t53
  %t56 = load i64, ptr %t9
  %t57 = icmp slt i64 %t55, %t56
  store i1 %t57, ptr %t54
  br i1 %t57, label %srhs_22, label %send_23
srhs_22:
  %t58 = load %UpSpan, ptr %t30
  %t59 = load i64, ptr %t44
  %t60 = load i64, ptr %t53
  %t61 = add i64 %t59, %t60
  %t62 = call i64 @up_span_byte_at(%UpSpan %t58, i64 %t61, i32 102, i32 1)
  %t63 = load %UpSpan, ptr %t34
  %t64 = load i64, ptr %t53
  %t65 = call i64 @up_span_byte_at(%UpSpan %t63, i64 %t64, i32 102, i32 1)
  %t66 = icmp eq i64 %t62, %t65
  store i1 %t66, ptr %t54
  br label %send_23
send_23:
  %t67 = load i1, ptr %t54
  br i1 %t67, label %wbody_20, label %wend_21
wbody_20:
  %t68 = load i64, ptr %t53
  %t69 = add i64 %t68, 1
  store i64 %t69, ptr %t53
  br label %wcond_19
wend_21:
  %t70 = load i64, ptr %t53
  %t71 = load i64, ptr %t9
  %t72 = icmp eq i64 %t70, %t71
  br i1 %t72, label %then_24, label %endif_26
then_24:
  %t73 = load i64, ptr %t44
  ret i64 %t73
endif_26:
  br label %endif_18
endif_18:
  %t74 = load i64, ptr %t44
  %t75 = add i64 %t74, 1
  store i64 %t75, ptr %t44
  br label %wcond_13
wend_15:
  %t76 = sub i64 0, 1
  ret i64 %t76
}

define internal i64 @up_strings_utf8_byte_len(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = and i64 %t2, 255
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = icmp slt i64 %t5, 128
  br i1 %t6, label %then_1, label %endif_3
then_1:
  ret i64 1
endif_3:
  %t7 = load i64, ptr %t4
  %t8 = icmp sge i64 %t7, 240
  br i1 %t8, label %then_4, label %endif_6
then_4:
  ret i64 4
endif_6:
  %t9 = load i64, ptr %t4
  %t10 = icmp sge i64 %t9, 224
  br i1 %t10, label %then_7, label %endif_9
then_7:
  ret i64 3
endif_9:
  %t11 = load i64, ptr %t4
  %t12 = icmp sge i64 %t11, 192
  br i1 %t12, label %then_10, label %endif_12
then_10:
  ret i64 2
endif_12:
  ret i64 1
}

define internal i64 @up_str_codepoint_at(ptr %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i1
  %t17 = alloca %UpSpan
  %t21 = alloca i64
  %t25 = alloca i1
  %t59 = alloca i1
  %t85 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t7 = load i64, ptr %t2
  %t8 = icmp slt i64 %t7, 0
  store i1 %t8, ptr %t6
  br i1 %t8, label %send_2, label %srhs_1
srhs_1:
  %t9 = load i64, ptr %t2
  %t10 = load i64, ptr %t5
  %t11 = icmp sge i64 %t9, %t10
  store i1 %t11, ptr %t6
  br label %send_2
send_2:
  %t12 = load i1, ptr %t6
  br i1 %t12, label %then_3, label %endif_5
then_3:
  %t13 = sub i64 0, 1
  ret i64 %t13
endif_5:
  %t14 = load ptr, ptr %t1
  %t15 = load i64, ptr %t5
  %t16 = call %UpSpan @up_str_read_n(ptr %t14, i64 0, i64 %t15, i32 128, i32 1)
  store %UpSpan %t16, ptr %t17
  %t18 = load %UpSpan, ptr %t17
  %t19 = load i64, ptr %t2
  %t20 = call i64 @up_span_byte_at(%UpSpan %t18, i64 %t19, i32 129, i32 1)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t21
  %t23 = icmp slt i64 %t22, 128
  br i1 %t23, label %then_6, label %endif_8
then_6:
  %t24 = load i64, ptr %t21
  ret i64 %t24
endif_8:
  %t26 = load i64, ptr %t21
  %t27 = icmp sge i64 %t26, 240
  store i1 %t27, ptr %t25
  br i1 %t27, label %srhs_9, label %send_10
srhs_9:
  %t28 = load i64, ptr %t2
  %t29 = add i64 %t28, 3
  %t30 = load i64, ptr %t5
  %t31 = icmp slt i64 %t29, %t30
  store i1 %t31, ptr %t25
  br label %send_10
send_10:
  %t32 = load i1, ptr %t25
  br i1 %t32, label %then_11, label %endif_13
then_11:
  %t33 = load i64, ptr %t21
  %t34 = and i64 %t33, 7
  %t36 = and i64 18, 63
  %t35 = shl i64 %t34, %t36
  %t37 = load %UpSpan, ptr %t17
  %t38 = load i64, ptr %t2
  %t39 = add i64 %t38, 1
  %t40 = call i64 @up_span_byte_at(%UpSpan %t37, i64 %t39, i32 132, i32 1)
  %t41 = and i64 %t40, 63
  %t43 = and i64 12, 63
  %t42 = shl i64 %t41, %t43
  %t44 = or i64 %t35, %t42
  %t45 = load %UpSpan, ptr %t17
  %t46 = load i64, ptr %t2
  %t47 = add i64 %t46, 2
  %t48 = call i64 @up_span_byte_at(%UpSpan %t45, i64 %t47, i32 132, i32 1)
  %t49 = and i64 %t48, 63
  %t51 = and i64 6, 63
  %t50 = shl i64 %t49, %t51
  %t52 = or i64 %t44, %t50
  %t53 = load %UpSpan, ptr %t17
  %t54 = load i64, ptr %t2
  %t55 = add i64 %t54, 3
  %t56 = call i64 @up_span_byte_at(%UpSpan %t53, i64 %t55, i32 132, i32 1)
  %t57 = and i64 %t56, 63
  %t58 = or i64 %t52, %t57
  ret i64 %t58
endif_13:
  %t60 = load i64, ptr %t21
  %t61 = icmp sge i64 %t60, 224
  store i1 %t61, ptr %t59
  br i1 %t61, label %srhs_14, label %send_15
srhs_14:
  %t62 = load i64, ptr %t2
  %t63 = add i64 %t62, 2
  %t64 = load i64, ptr %t5
  %t65 = icmp slt i64 %t63, %t64
  store i1 %t65, ptr %t59
  br label %send_15
send_15:
  %t66 = load i1, ptr %t59
  br i1 %t66, label %then_16, label %endif_18
then_16:
  %t67 = load i64, ptr %t21
  %t68 = and i64 %t67, 15
  %t70 = and i64 12, 63
  %t69 = shl i64 %t68, %t70
  %t71 = load %UpSpan, ptr %t17
  %t72 = load i64, ptr %t2
  %t73 = add i64 %t72, 1
  %t74 = call i64 @up_span_byte_at(%UpSpan %t71, i64 %t73, i32 135, i32 1)
  %t75 = and i64 %t74, 63
  %t77 = and i64 6, 63
  %t76 = shl i64 %t75, %t77
  %t78 = or i64 %t69, %t76
  %t79 = load %UpSpan, ptr %t17
  %t80 = load i64, ptr %t2
  %t81 = add i64 %t80, 2
  %t82 = call i64 @up_span_byte_at(%UpSpan %t79, i64 %t81, i32 135, i32 1)
  %t83 = and i64 %t82, 63
  %t84 = or i64 %t78, %t83
  ret i64 %t84
endif_18:
  %t86 = load i64, ptr %t21
  %t87 = icmp sge i64 %t86, 192
  store i1 %t87, ptr %t85
  br i1 %t87, label %srhs_19, label %send_20
srhs_19:
  %t88 = load i64, ptr %t2
  %t89 = add i64 %t88, 1
  %t90 = load i64, ptr %t5
  %t91 = icmp slt i64 %t89, %t90
  store i1 %t91, ptr %t85
  br label %send_20
send_20:
  %t92 = load i1, ptr %t85
  br i1 %t92, label %then_21, label %endif_23
then_21:
  %t93 = load i64, ptr %t21
  %t94 = and i64 %t93, 31
  %t96 = and i64 6, 63
  %t95 = shl i64 %t94, %t96
  %t97 = load %UpSpan, ptr %t17
  %t98 = load i64, ptr %t2
  %t99 = add i64 %t98, 1
  %t100 = call i64 @up_span_byte_at(%UpSpan %t97, i64 %t99, i32 138, i32 1)
  %t101 = and i64 %t100, 63
  %t102 = or i64 %t95, %t101
  ret i64 %t102
endif_23:
  %t103 = load i64, ptr %t21
  ret i64 %t103
}

define internal ptr @up_strings_from_codepoint(i64 %p0) {
entry:
  %t2 = alloca i64
  %t3 = alloca i1
  %t11 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t4 = load i64, ptr %t2
  %t5 = icmp slt i64 %t4, 0
  store i1 %t5, ptr %t3
  br i1 %t5, label %send_2, label %srhs_1
srhs_1:
  %t6 = load i64, ptr %t2
  %t7 = icmp sgt i64 %t6, 1114111
  store i1 %t7, ptr %t3
  br label %send_2
send_2:
  %t8 = load i1, ptr %t3
  br i1 %t8, label %then_3, label %endif_5
then_3:
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.6, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.6
endif_5:
  %t10 = call i64 @up_strbuf_new()
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t2
  %t13 = icmp slt i64 %t12, 128
  br i1 %t13, label %then_6, label %else_7
then_6:
  %t14 = load i64, ptr %t11
  %t15 = load i64, ptr %t2
  %t16 = and i64 %t15, 255
  %t17 = trunc i64 %t16 to i8
  %t18 = call i64 @up_strbuf_append_byte(i64 %t14, i8 %t17)
  br label %endif_8
else_7:
  %t19 = load i64, ptr %t2
  %t20 = icmp slt i64 %t19, 2048
  br i1 %t20, label %then_9, label %else_10
then_9:
  %t21 = load i64, ptr %t11
  %t22 = load i64, ptr %t2
  %t24 = and i64 6, 63
  %t23 = ashr i64 %t22, %t24
  %t25 = or i64 192, %t23
  %t26 = and i64 %t25, 255
  %t27 = trunc i64 %t26 to i8
  %t28 = call i64 @up_strbuf_append_byte(i64 %t21, i8 %t27)
  %t29 = load i64, ptr %t11
  %t30 = load i64, ptr %t2
  %t31 = and i64 %t30, 63
  %t32 = or i64 128, %t31
  %t33 = and i64 %t32, 255
  %t34 = trunc i64 %t33 to i8
  %t35 = call i64 @up_strbuf_append_byte(i64 %t29, i8 %t34)
  br label %endif_11
else_10:
  %t36 = load i64, ptr %t2
  %t37 = icmp slt i64 %t36, 65536
  br i1 %t37, label %then_12, label %else_13
then_12:
  %t38 = load i64, ptr %t11
  %t39 = load i64, ptr %t2
  %t41 = and i64 12, 63
  %t40 = ashr i64 %t39, %t41
  %t42 = or i64 224, %t40
  %t43 = and i64 %t42, 255
  %t44 = trunc i64 %t43 to i8
  %t45 = call i64 @up_strbuf_append_byte(i64 %t38, i8 %t44)
  %t46 = load i64, ptr %t11
  %t47 = load i64, ptr %t2
  %t49 = and i64 6, 63
  %t48 = ashr i64 %t47, %t49
  %t50 = and i64 %t48, 63
  %t51 = or i64 128, %t50
  %t52 = and i64 %t51, 255
  %t53 = trunc i64 %t52 to i8
  %t54 = call i64 @up_strbuf_append_byte(i64 %t46, i8 %t53)
  %t55 = load i64, ptr %t11
  %t56 = load i64, ptr %t2
  %t57 = and i64 %t56, 63
  %t58 = or i64 128, %t57
  %t59 = and i64 %t58, 255
  %t60 = trunc i64 %t59 to i8
  %t61 = call i64 @up_strbuf_append_byte(i64 %t55, i8 %t60)
  br label %endif_14
else_13:
  %t62 = load i64, ptr %t11
  %t63 = load i64, ptr %t2
  %t65 = and i64 18, 63
  %t64 = ashr i64 %t63, %t65
  %t66 = or i64 240, %t64
  %t67 = and i64 %t66, 255
  %t68 = trunc i64 %t67 to i8
  %t69 = call i64 @up_strbuf_append_byte(i64 %t62, i8 %t68)
  %t70 = load i64, ptr %t11
  %t71 = load i64, ptr %t2
  %t73 = and i64 12, 63
  %t72 = ashr i64 %t71, %t73
  %t74 = and i64 %t72, 63
  %t75 = or i64 128, %t74
  %t76 = and i64 %t75, 255
  %t77 = trunc i64 %t76 to i8
  %t78 = call i64 @up_strbuf_append_byte(i64 %t70, i8 %t77)
  %t79 = load i64, ptr %t11
  %t80 = load i64, ptr %t2
  %t82 = and i64 6, 63
  %t81 = ashr i64 %t80, %t82
  %t83 = and i64 %t81, 63
  %t84 = or i64 128, %t83
  %t85 = and i64 %t84, 255
  %t86 = trunc i64 %t85 to i8
  %t87 = call i64 @up_strbuf_append_byte(i64 %t79, i8 %t86)
  %t88 = load i64, ptr %t11
  %t89 = load i64, ptr %t2
  %t90 = and i64 %t89, 63
  %t91 = or i64 128, %t90
  %t92 = and i64 %t91, 255
  %t93 = trunc i64 %t92 to i8
  %t94 = call i64 @up_strbuf_append_byte(i64 %t88, i8 %t93)
  br label %endif_14
endif_14:
  br label %endif_11
endif_11:
  br label %endif_8
endif_8:
  %t95 = load i64, ptr %t11
  %t96 = call ptr @up_strbuf_str(i64 %t95)
  %t97 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t96, i32 %t97)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t96
}

define internal i64 @up_strings_char_width(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t4 = alloca i1
  %t7 = alloca i1
  %t14 = alloca i1
  %t15 = alloca i1
  %t16 = alloca i1
  %t17 = alloca i1
  %t18 = alloca i1
  %t19 = alloca i1
  %t20 = alloca i1
  %t21 = alloca i1
  %t22 = alloca i1
  %t23 = alloca i1
  %t29 = alloca i1
  %t36 = alloca i1
  %t43 = alloca i1
  %t50 = alloca i1
  %t57 = alloca i1
  %t76 = alloca i1
  %t77 = alloca i1
  %t78 = alloca i1
  %t79 = alloca i1
  %t80 = alloca i1
  %t81 = alloca i1
  %t82 = alloca i1
  %t83 = alloca i1
  %t84 = alloca i1
  %t85 = alloca i1
  %t86 = alloca i1
  %t87 = alloca i1
  %t99 = alloca i1
  %t100 = alloca i1
  %t110 = alloca i1
  %t117 = alloca i1
  %t124 = alloca i1
  %t131 = alloca i1
  %t138 = alloca i1
  %t145 = alloca i1
  %t152 = alloca i1
  %t159 = alloca i1
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = icmp eq i64 %t2, 0
  br i1 %t3, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t5 = load i64, ptr %t1
  %t6 = icmp slt i64 %t5, 32
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_5, label %srhs_4
srhs_4:
  %t8 = load i64, ptr %t1
  %t9 = icmp sge i64 %t8, 127
  store i1 %t9, ptr %t7
  br i1 %t9, label %srhs_6, label %send_7
srhs_6:
  %t10 = load i64, ptr %t1
  %t11 = icmp slt i64 %t10, 160
  store i1 %t11, ptr %t7
  br label %send_7
send_7:
  %t12 = load i1, ptr %t7
  store i1 %t12, ptr %t4
  br label %send_5
send_5:
  %t13 = load i1, ptr %t4
  br i1 %t13, label %then_8, label %endif_10
then_8:
  ret i64 0
endif_10:
  %t24 = load i64, ptr %t1
  %t25 = icmp sge i64 %t24, 768
  store i1 %t25, ptr %t23
  br i1 %t25, label %srhs_11, label %send_12
srhs_11:
  %t26 = load i64, ptr %t1
  %t27 = icmp sle i64 %t26, 879
  store i1 %t27, ptr %t23
  br label %send_12
send_12:
  %t28 = load i1, ptr %t23
  store i1 %t28, ptr %t22
  br i1 %t28, label %send_14, label %srhs_13
srhs_13:
  %t30 = load i64, ptr %t1
  %t31 = icmp sge i64 %t30, 6832
  store i1 %t31, ptr %t29
  br i1 %t31, label %srhs_15, label %send_16
srhs_15:
  %t32 = load i64, ptr %t1
  %t33 = icmp sle i64 %t32, 6911
  store i1 %t33, ptr %t29
  br label %send_16
send_16:
  %t34 = load i1, ptr %t29
  store i1 %t34, ptr %t22
  br label %send_14
send_14:
  %t35 = load i1, ptr %t22
  store i1 %t35, ptr %t21
  br i1 %t35, label %send_18, label %srhs_17
srhs_17:
  %t37 = load i64, ptr %t1
  %t38 = icmp sge i64 %t37, 7616
  store i1 %t38, ptr %t36
  br i1 %t38, label %srhs_19, label %send_20
srhs_19:
  %t39 = load i64, ptr %t1
  %t40 = icmp sle i64 %t39, 7679
  store i1 %t40, ptr %t36
  br label %send_20
send_20:
  %t41 = load i1, ptr %t36
  store i1 %t41, ptr %t21
  br label %send_18
send_18:
  %t42 = load i1, ptr %t21
  store i1 %t42, ptr %t20
  br i1 %t42, label %send_22, label %srhs_21
srhs_21:
  %t44 = load i64, ptr %t1
  %t45 = icmp sge i64 %t44, 8400
  store i1 %t45, ptr %t43
  br i1 %t45, label %srhs_23, label %send_24
srhs_23:
  %t46 = load i64, ptr %t1
  %t47 = icmp sle i64 %t46, 8447
  store i1 %t47, ptr %t43
  br label %send_24
send_24:
  %t48 = load i1, ptr %t43
  store i1 %t48, ptr %t20
  br label %send_22
send_22:
  %t49 = load i1, ptr %t20
  store i1 %t49, ptr %t19
  br i1 %t49, label %send_26, label %srhs_25
srhs_25:
  %t51 = load i64, ptr %t1
  %t52 = icmp sge i64 %t51, 65024
  store i1 %t52, ptr %t50
  br i1 %t52, label %srhs_27, label %send_28
srhs_27:
  %t53 = load i64, ptr %t1
  %t54 = icmp sle i64 %t53, 65039
  store i1 %t54, ptr %t50
  br label %send_28
send_28:
  %t55 = load i1, ptr %t50
  store i1 %t55, ptr %t19
  br label %send_26
send_26:
  %t56 = load i1, ptr %t19
  store i1 %t56, ptr %t18
  br i1 %t56, label %send_30, label %srhs_29
srhs_29:
  %t58 = load i64, ptr %t1
  %t59 = icmp sge i64 %t58, 65056
  store i1 %t59, ptr %t57
  br i1 %t59, label %srhs_31, label %send_32
srhs_31:
  %t60 = load i64, ptr %t1
  %t61 = icmp sle i64 %t60, 65071
  store i1 %t61, ptr %t57
  br label %send_32
send_32:
  %t62 = load i1, ptr %t57
  store i1 %t62, ptr %t18
  br label %send_30
send_30:
  %t63 = load i1, ptr %t18
  store i1 %t63, ptr %t17
  br i1 %t63, label %send_34, label %srhs_33
srhs_33:
  %t64 = load i64, ptr %t1
  %t65 = icmp eq i64 %t64, 8203
  store i1 %t65, ptr %t17
  br label %send_34
send_34:
  %t66 = load i1, ptr %t17
  store i1 %t66, ptr %t16
  br i1 %t66, label %send_36, label %srhs_35
srhs_35:
  %t67 = load i64, ptr %t1
  %t68 = icmp eq i64 %t67, 8204
  store i1 %t68, ptr %t16
  br label %send_36
send_36:
  %t69 = load i1, ptr %t16
  store i1 %t69, ptr %t15
  br i1 %t69, label %send_38, label %srhs_37
srhs_37:
  %t70 = load i64, ptr %t1
  %t71 = icmp eq i64 %t70, 8205
  store i1 %t71, ptr %t15
  br label %send_38
send_38:
  %t72 = load i1, ptr %t15
  store i1 %t72, ptr %t14
  br i1 %t72, label %send_40, label %srhs_39
srhs_39:
  %t73 = load i64, ptr %t1
  %t74 = icmp eq i64 %t73, 65279
  store i1 %t74, ptr %t14
  br label %send_40
send_40:
  %t75 = load i1, ptr %t14
  br i1 %t75, label %then_41, label %endif_43
then_41:
  ret i64 0
endif_43:
  %t88 = load i64, ptr %t1
  %t89 = icmp sge i64 %t88, 4352
  store i1 %t89, ptr %t87
  br i1 %t89, label %srhs_44, label %send_45
srhs_44:
  %t90 = load i64, ptr %t1
  %t91 = icmp sle i64 %t90, 4447
  store i1 %t91, ptr %t87
  br label %send_45
send_45:
  %t92 = load i1, ptr %t87
  store i1 %t92, ptr %t86
  br i1 %t92, label %send_47, label %srhs_46
srhs_46:
  %t93 = load i64, ptr %t1
  %t94 = icmp eq i64 %t93, 9001
  store i1 %t94, ptr %t86
  br label %send_47
send_47:
  %t95 = load i1, ptr %t86
  store i1 %t95, ptr %t85
  br i1 %t95, label %send_49, label %srhs_48
srhs_48:
  %t96 = load i64, ptr %t1
  %t97 = icmp eq i64 %t96, 9002
  store i1 %t97, ptr %t85
  br label %send_49
send_49:
  %t98 = load i1, ptr %t85
  store i1 %t98, ptr %t84
  br i1 %t98, label %send_51, label %srhs_50
srhs_50:
  %t101 = load i64, ptr %t1
  %t102 = icmp sge i64 %t101, 11904
  store i1 %t102, ptr %t100
  br i1 %t102, label %srhs_52, label %send_53
srhs_52:
  %t103 = load i64, ptr %t1
  %t104 = icmp sle i64 %t103, 42191
  store i1 %t104, ptr %t100
  br label %send_53
send_53:
  %t105 = load i1, ptr %t100
  store i1 %t105, ptr %t99
  br i1 %t105, label %srhs_54, label %send_55
srhs_54:
  %t106 = load i64, ptr %t1
  %t107 = icmp ne i64 %t106, 12351
  store i1 %t107, ptr %t99
  br label %send_55
send_55:
  %t108 = load i1, ptr %t99
  store i1 %t108, ptr %t84
  br label %send_51
send_51:
  %t109 = load i1, ptr %t84
  store i1 %t109, ptr %t83
  br i1 %t109, label %send_57, label %srhs_56
srhs_56:
  %t111 = load i64, ptr %t1
  %t112 = icmp sge i64 %t111, 44032
  store i1 %t112, ptr %t110
  br i1 %t112, label %srhs_58, label %send_59
srhs_58:
  %t113 = load i64, ptr %t1
  %t114 = icmp sle i64 %t113, 55203
  store i1 %t114, ptr %t110
  br label %send_59
send_59:
  %t115 = load i1, ptr %t110
  store i1 %t115, ptr %t83
  br label %send_57
send_57:
  %t116 = load i1, ptr %t83
  store i1 %t116, ptr %t82
  br i1 %t116, label %send_61, label %srhs_60
srhs_60:
  %t118 = load i64, ptr %t1
  %t119 = icmp sge i64 %t118, 63744
  store i1 %t119, ptr %t117
  br i1 %t119, label %srhs_62, label %send_63
srhs_62:
  %t120 = load i64, ptr %t1
  %t121 = icmp sle i64 %t120, 64255
  store i1 %t121, ptr %t117
  br label %send_63
send_63:
  %t122 = load i1, ptr %t117
  store i1 %t122, ptr %t82
  br label %send_61
send_61:
  %t123 = load i1, ptr %t82
  store i1 %t123, ptr %t81
  br i1 %t123, label %send_65, label %srhs_64
srhs_64:
  %t125 = load i64, ptr %t1
  %t126 = icmp sge i64 %t125, 65040
  store i1 %t126, ptr %t124
  br i1 %t126, label %srhs_66, label %send_67
srhs_66:
  %t127 = load i64, ptr %t1
  %t128 = icmp sle i64 %t127, 65049
  store i1 %t128, ptr %t124
  br label %send_67
send_67:
  %t129 = load i1, ptr %t124
  store i1 %t129, ptr %t81
  br label %send_65
send_65:
  %t130 = load i1, ptr %t81
  store i1 %t130, ptr %t80
  br i1 %t130, label %send_69, label %srhs_68
srhs_68:
  %t132 = load i64, ptr %t1
  %t133 = icmp sge i64 %t132, 65072
  store i1 %t133, ptr %t131
  br i1 %t133, label %srhs_70, label %send_71
srhs_70:
  %t134 = load i64, ptr %t1
  %t135 = icmp sle i64 %t134, 65131
  store i1 %t135, ptr %t131
  br label %send_71
send_71:
  %t136 = load i1, ptr %t131
  store i1 %t136, ptr %t80
  br label %send_69
send_69:
  %t137 = load i1, ptr %t80
  store i1 %t137, ptr %t79
  br i1 %t137, label %send_73, label %srhs_72
srhs_72:
  %t139 = load i64, ptr %t1
  %t140 = icmp sge i64 %t139, 65281
  store i1 %t140, ptr %t138
  br i1 %t140, label %srhs_74, label %send_75
srhs_74:
  %t141 = load i64, ptr %t1
  %t142 = icmp sle i64 %t141, 65376
  store i1 %t142, ptr %t138
  br label %send_75
send_75:
  %t143 = load i1, ptr %t138
  store i1 %t143, ptr %t79
  br label %send_73
send_73:
  %t144 = load i1, ptr %t79
  store i1 %t144, ptr %t78
  br i1 %t144, label %send_77, label %srhs_76
srhs_76:
  %t146 = load i64, ptr %t1
  %t147 = icmp sge i64 %t146, 65504
  store i1 %t147, ptr %t145
  br i1 %t147, label %srhs_78, label %send_79
srhs_78:
  %t148 = load i64, ptr %t1
  %t149 = icmp sle i64 %t148, 65510
  store i1 %t149, ptr %t145
  br label %send_79
send_79:
  %t150 = load i1, ptr %t145
  store i1 %t150, ptr %t78
  br label %send_77
send_77:
  %t151 = load i1, ptr %t78
  store i1 %t151, ptr %t77
  br i1 %t151, label %send_81, label %srhs_80
srhs_80:
  %t153 = load i64, ptr %t1
  %t154 = icmp sge i64 %t153, 126976
  store i1 %t154, ptr %t152
  br i1 %t154, label %srhs_82, label %send_83
srhs_82:
  %t155 = load i64, ptr %t1
  %t156 = icmp sle i64 %t155, 131071
  store i1 %t156, ptr %t152
  br label %send_83
send_83:
  %t157 = load i1, ptr %t152
  store i1 %t157, ptr %t77
  br label %send_81
send_81:
  %t158 = load i1, ptr %t77
  store i1 %t158, ptr %t76
  br i1 %t158, label %send_85, label %srhs_84
srhs_84:
  %t160 = load i64, ptr %t1
  %t161 = icmp sge i64 %t160, 131072
  store i1 %t161, ptr %t159
  br i1 %t161, label %srhs_86, label %send_87
srhs_86:
  %t162 = load i64, ptr %t1
  %t163 = icmp sle i64 %t162, 196605
  store i1 %t163, ptr %t159
  br label %send_87
send_87:
  %t164 = load i1, ptr %t159
  store i1 %t164, ptr %t76
  br label %send_85
send_85:
  %t165 = load i1, ptr %t76
  br i1 %t165, label %then_88, label %endif_90
then_88:
  ret i64 2
endif_90:
  ret i64 1
}

define internal i64 @up_strings_levenshtein(ptr %p0, ptr %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t6 = alloca i64
  %t9 = alloca i64
  %t19 = alloca %UpSpan
  %t23 = alloca %UpSpan
  %t25 = alloca i64
  %t27 = alloca i64
  %t30 = alloca i64
  %t31 = alloca i64
  %t45 = alloca i64
  %t46 = alloca i64
  %t56 = alloca i64
  %t59 = alloca i64
  %t60 = alloca i64
  %t63 = alloca i64
  %t75 = alloca i64
  %t82 = alloca i64
  %t90 = alloca i64
  %t92 = alloca i64
  %t128 = alloca i64
  %t129 = alloca i64
  %t141 = alloca i64
  %t142 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load ptr, ptr %t2
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load ptr, ptr %t3
  %t8 = call i64 @up_str_len(ptr %t7)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t6
  %t11 = icmp eq i64 %t10, 0
  br i1 %t11, label %then_1, label %endif_3
then_1:
  %t12 = load i64, ptr %t9
  call void @up_scope_exit(i32 %t1)
  ret i64 %t12
endif_3:
  %t13 = load i64, ptr %t9
  %t14 = icmp eq i64 %t13, 0
  br i1 %t14, label %then_4, label %endif_6
then_4:
  %t15 = load i64, ptr %t6
  call void @up_scope_exit(i32 %t1)
  ret i64 %t15
endif_6:
  %t16 = load ptr, ptr %t2
  %t17 = load i64, ptr %t6
  %t18 = call %UpSpan @up_str_read_n(ptr %t16, i64 0, i64 %t17, i32 189, i32 1)
  store %UpSpan %t18, ptr %t19
  %t20 = load ptr, ptr %t3
  %t21 = load i64, ptr %t9
  %t22 = call %UpSpan @up_str_read_n(ptr %t20, i64 0, i64 %t21, i32 190, i32 1)
  store %UpSpan %t22, ptr %t23
  %t24 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 191, i32 1)
  store i64 %t24, ptr %t25
  %t26 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 192, i32 1)
  store i64 %t26, ptr %t27
  %t28 = load i64, ptr %t9
  %t29 = add i64 %t28, 1
  store i64 0, ptr %t30
  br label %fcond_7
fcond_7:
  %t32 = load i64, ptr %t30
  %t33 = icmp slt i64 %t32, %t29
  br i1 %t33, label %fbody_8, label %fend_10
fbody_8:
  store i64 %t32, ptr %t31
  %t34 = load i64, ptr %t25
  %t35 = load i64, ptr %t31
  %t36 = call ptr @up_list_push_slot(i64 %t34, i32 194, i32 1)
  store i64 %t35, ptr %t36, !tbaa !20
  %t37 = load i64, ptr %t27
  %t38 = call ptr @up_list_push_slot(i64 %t37, i32 195, i32 1)
  store i64 0, ptr %t38, !tbaa !20
  br label %fstep_9
fstep_9:
  %t39 = load i64, ptr %t30
  %t40 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t39, i64 1)
  %t41 = extractvalue {i64, i1} %t40, 0
  %t42 = extractvalue {i64, i1} %t40, 1
  store i64 %t41, ptr %t30
  br i1 %t42, label %fend_10, label %fcond_7
fend_10:
  %t43 = load i64, ptr %t6
  %t44 = add i64 %t43, 1
  store i64 1, ptr %t45
  br label %fcond_11
fcond_11:
  %t47 = load i64, ptr %t45
  %t48 = icmp slt i64 %t47, %t44
  br i1 %t48, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t47, ptr %t46
  %t49 = load i64, ptr %t27
  %t50 = load i64, ptr %t46
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t49, i64 0, i32 198, i32 1)
  store i64 %t50, ptr %t51, !tbaa !20
  %t52 = load %UpSpan, ptr %t19
  %t53 = load i64, ptr %t46
  %t54 = sub i64 %t53, 1
  %t55 = call i64 @up_span_byte_at(%UpSpan %t52, i64 %t54, i32 199, i32 1)
  store i64 %t55, ptr %t56
  %t57 = load i64, ptr %t9
  %t58 = add i64 %t57, 1
  store i64 1, ptr %t59
  br label %fcond_15
fcond_15:
  %t61 = load i64, ptr %t59
  %t62 = icmp slt i64 %t61, %t58
  br i1 %t62, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t61, ptr %t60
  store i64 1, ptr %t63
  %t64 = load i64, ptr %t56
  %t65 = load %UpSpan, ptr %t23
  %t66 = load i64, ptr %t60
  %t67 = sub i64 %t66, 1
  %t68 = call i64 @up_span_byte_at(%UpSpan %t65, i64 %t67, i32 202, i32 1)
  %t69 = icmp eq i64 %t64, %t68
  br i1 %t69, label %then_19, label %endif_21
then_19:
  store i64 0, ptr %t63
  br label %endif_21
endif_21:
  %t70 = load i64, ptr %t25
  %t71 = load i64, ptr %t60
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t70, i64 %t71, i32 203, i32 1)
  %t73 = load i64, ptr %t72, !tbaa !20
  %t74 = add i64 %t73, 1
  store i64 %t74, ptr %t75
  %t76 = load i64, ptr %t27
  %t77 = load i64, ptr %t60
  %t78 = sub i64 %t77, 1
  %t79 = call ptr @up_list_elem_ptr_8(i64 %t76, i64 %t78, i32 204, i32 1)
  %t80 = load i64, ptr %t79, !tbaa !20
  %t81 = add i64 %t80, 1
  store i64 %t81, ptr %t82
  %t83 = load i64, ptr %t25
  %t84 = load i64, ptr %t60
  %t85 = sub i64 %t84, 1
  %t86 = call ptr @up_list_elem_ptr_8(i64 %t83, i64 %t85, i32 205, i32 1)
  %t87 = load i64, ptr %t86, !tbaa !20
  %t88 = load i64, ptr %t63
  %t89 = add i64 %t87, %t88
  store i64 %t89, ptr %t90
  %t91 = load i64, ptr %t75
  store i64 %t91, ptr %t92
  %t93 = load i64, ptr %t82
  %t94 = load i64, ptr %t92
  %t95 = icmp slt i64 %t93, %t94
  br i1 %t95, label %then_22, label %endif_24
then_22:
  %t96 = load i64, ptr %t82
  store i64 %t96, ptr %t92
  br label %endif_24
endif_24:
  %t97 = load i64, ptr %t90
  %t98 = load i64, ptr %t92
  %t99 = icmp slt i64 %t97, %t98
  br i1 %t99, label %then_25, label %endif_27
then_25:
  %t100 = load i64, ptr %t90
  store i64 %t100, ptr %t92
  br label %endif_27
endif_27:
  %t101 = load i64, ptr %t27
  %t102 = load i64, ptr %t60
  %t103 = load i64, ptr %t92
  %t104 = call ptr @up_list_elem_ptr_8(i64 %t101, i64 %t102, i32 209, i32 1)
  store i64 %t103, ptr %t104, !tbaa !20
  br label %fstep_17
fstep_17:
  %t105 = load i64, ptr %t59
  %t106 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t105, i64 1)
  %t107 = extractvalue {i64, i1} %t106, 0
  %t108 = extractvalue {i64, i1} %t106, 1
  store i64 %t107, ptr %t59
  br i1 %t108, label %fend_18, label %fcond_15
fend_18:
  %t109 = load i64, ptr %t9
  %t110 = add i64 %t109, 1
  %t111 = load i64, ptr %t25
  %t112 = call ptr @up_deref_exact(i64 %t111, i32 2147483647, i32 211, i32 1)
  %t113 = getelementptr %UpList, ptr %t112, i32 0, i32 0
  %t114 = getelementptr %UpList, ptr %t112, i32 0, i32 1
  %t115 = load ptr, ptr %t113, !tbaa !15
  %t116 = load i64, ptr %t114, !tbaa !15
  %t117 = load i64, ptr %t27
  %t118 = call ptr @up_deref_exact(i64 %t117, i32 2147483647, i32 211, i32 1)
  %t119 = getelementptr %UpList, ptr %t118, i32 0, i32 0
  %t120 = getelementptr %UpList, ptr %t118, i32 0, i32 1
  %t121 = load ptr, ptr %t119, !tbaa !15
  %t122 = load i64, ptr %t120, !tbaa !15
  %t123 = icmp sge i64 0, 0
  %t124 = icmp sle i64 %t110, %t116
  %t125 = and i1 %t123, %t124
  %t126 = icmp sle i64 %t110, %t122
  %t127 = and i1 %t125, %t126
  br i1 %t127, label %fver_fast_28, label %fver_slow_29
fver_fast_28:
  store i64 0, ptr %t128
  br label %fcond_31
fcond_31:
  %t130 = load i64, ptr %t128
  %t131 = icmp slt i64 %t130, %t110
  br i1 %t131, label %fbody_32, label %fver_join_30
fbody_32:
  store i64 %t130, ptr %t129
  %t132 = load i64, ptr %t25
  %t133 = load i64, ptr %t129
  %t134 = load i64, ptr %t27
  %t135 = load i64, ptr %t129
  %t136 = getelementptr inbounds i64, ptr %t121, i64 %t135
  %t137 = load i64, ptr %t136, !tbaa !20
  %t138 = getelementptr inbounds i64, ptr %t115, i64 %t133
  store i64 %t137, ptr %t138, !tbaa !20
  br label %fstep_33
fstep_33:
  %t139 = load i64, ptr %t128
  %t140 = add nuw nsw i64 %t139, 1
  store i64 %t140, ptr %t128
  br label %fcond_31
fver_slow_29:
  store i64 0, ptr %t141
  br label %fcond_34
fcond_34:
  %t143 = load i64, ptr %t141
  %t144 = icmp slt i64 %t143, %t110
  br i1 %t144, label %fbody_35, label %fver_join_30
fbody_35:
  store i64 %t143, ptr %t142
  %t145 = load i64, ptr %t25
  %t146 = load i64, ptr %t142
  %t147 = load i64, ptr %t27
  %t148 = load i64, ptr %t142
  %t149 = call ptr @up_raw_elem_ptr_8(ptr %t121, i64 %t122, i64 %t148, i32 212, i32 1)
  %t150 = load i64, ptr %t149, !tbaa !20
  %t151 = call ptr @up_raw_elem_ptr_8(ptr %t115, i64 %t116, i64 %t146, i32 212, i32 1)
  store i64 %t150, ptr %t151, !tbaa !20
  br label %fstep_36
fstep_36:
  %t152 = load i64, ptr %t141
  %t153 = add i64 %t152, 1
  store i64 %t153, ptr %t141
  br label %fcond_34
fver_join_30:
  br label %fstep_13
fstep_13:
  %t154 = load i64, ptr %t45
  %t155 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t154, i64 1)
  %t156 = extractvalue {i64, i1} %t155, 0
  %t157 = extractvalue {i64, i1} %t155, 1
  store i64 %t156, ptr %t45
  br i1 %t157, label %fend_14, label %fcond_11
fend_14:
  %t158 = load i64, ptr %t25
  %t159 = load i64, ptr %t9
  %t160 = call ptr @up_list_elem_ptr_8(i64 %t158, i64 %t159, i32 215, i32 1)
  %t161 = load i64, ptr %t160, !tbaa !20
  call void @up_scope_exit(i32 %t1)
  ret i64 %t161
}

define internal i64 @up_rt_str_core_rtFmtParseAlign(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = icmp eq i64 %t2, 60
  br i1 %t3, label %then_1, label %endif_3
then_1:
  ret i64 1
endif_3:
  %t4 = load i64, ptr %t1
  %t5 = icmp eq i64 %t4, 62
  br i1 %t5, label %then_4, label %endif_6
then_4:
  ret i64 2
endif_6:
  %t6 = load i64, ptr %t1
  %t7 = icmp eq i64 %t6, 94
  br i1 %t7, label %then_7, label %endif_9
then_7:
  ret i64 3
endif_9:
  ret i64 0
}

define internal ptr @up_rt_str_core_rtFmtGroupCommas(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t11 = alloca i64
  %t15 = alloca %UpSpan
  %t17 = alloca i64
  %t18 = alloca i64
  %t21 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp sle i64 %t6, 3
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = load ptr, ptr %t2
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t8, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t8
endif_3:
  %t10 = call i64 @up_strbuf_new()
  store i64 %t10, ptr %t11
  %t12 = load ptr, ptr %t2
  %t13 = load i64, ptr %t5
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 229, i32 1)
  store %UpSpan %t14, ptr %t15
  %t16 = load i64, ptr %t5
  store i64 0, ptr %t17
  br label %fcond_4
fcond_4:
  %t19 = load i64, ptr %t17
  %t20 = icmp slt i64 %t19, %t16
  br i1 %t20, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t19, ptr %t18
  %t22 = load i64, ptr %t18
  %t23 = icmp sgt i64 %t22, 0
  store i1 %t23, ptr %t21
  br i1 %t23, label %srhs_8, label %send_9
srhs_8:
  %t24 = load i64, ptr %t5
  %t25 = load i64, ptr %t18
  %t26 = sub i64 %t24, %t25
  %t27 = srem i64 %t26, 3
  %t28 = icmp eq i64 %t27, 0
  store i1 %t28, ptr %t21
  br label %send_9
send_9:
  %t29 = load i1, ptr %t21
  br i1 %t29, label %then_10, label %endif_12
then_10:
  %t30 = load i64, ptr %t11
  %t31 = and i64 44, 255
  %t32 = trunc i64 %t31 to i8
  %t33 = call i64 @up_strbuf_append_byte(i64 %t30, i8 %t32)
  br label %endif_12
endif_12:
  %t34 = load i64, ptr %t11
  %t35 = load %UpSpan, ptr %t15
  %t36 = load i64, ptr %t18
  %t37 = call i64 @up_span_byte_at(%UpSpan %t35, i64 %t36, i32 234, i32 1)
  %t38 = and i64 %t37, 255
  %t39 = trunc i64 %t38 to i8
  %t40 = call i64 @up_strbuf_append_byte(i64 %t34, i8 %t39)
  br label %fstep_6
fstep_6:
  %t41 = load i64, ptr %t17
  %t42 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t41, i64 1)
  %t43 = extractvalue {i64, i1} %t42, 0
  %t44 = extractvalue {i64, i1} %t42, 1
  store i64 %t43, ptr %t17
  br i1 %t44, label %fend_7, label %fcond_4
fend_7:
  %t45 = load i64, ptr %t11
  %t46 = call ptr @up_strbuf_str(i64 %t45)
  %t47 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t46, i32 %t47)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t46
}

define internal ptr @up_rt_str_core_rtFmtApplyAlign(ptr %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t17 = alloca i64
  %t19 = alloca i64
  %t23 = alloca i64
  %t30 = alloca i64
  %t31 = alloca i64
  %t47 = alloca i64
  %t51 = alloca i64
  %t53 = alloca i64
  %t54 = alloca i64
  %t70 = alloca i64
  %t71 = alloca i64
  %t84 = alloca i64
  %t85 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load ptr, ptr %t2
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  %t10 = load i64, ptr %t8
  %t11 = icmp sle i64 %t9, %t10
  br i1 %t11, label %then_1, label %endif_3
then_1:
  %t12 = load ptr, ptr %t2
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t12, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t12
endif_3:
  %t14 = load i64, ptr %t5
  %t15 = load i64, ptr %t8
  %t16 = sub i64 %t14, %t15
  store i64 %t16, ptr %t17
  %t18 = load i64, ptr %t3
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t19
  %t21 = icmp eq i64 %t20, 0
  br i1 %t21, label %then_4, label %endif_6
then_4:
  store i64 32, ptr %t19
  br label %endif_6
endif_6:
  %t22 = call i64 @up_strbuf_new()
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t4
  %t25 = icmp eq i64 %t24, 1
  br i1 %t25, label %then_7, label %else_8
then_7:
  %t26 = load i64, ptr %t23
  %t27 = load ptr, ptr %t2
  %t28 = call i64 @up_strbuf_append(i64 %t26, ptr %t27)
  %t29 = load i64, ptr %t17
  store i64 0, ptr %t30
  br label %fcond_10
fcond_10:
  %t32 = load i64, ptr %t30
  %t33 = icmp slt i64 %t32, %t29
  br i1 %t33, label %fbody_11, label %fend_13
fbody_11:
  store i64 %t32, ptr %t31
  %t34 = load i64, ptr %t23
  %t35 = load i64, ptr %t19
  %t36 = and i64 %t35, 255
  %t37 = trunc i64 %t36 to i8
  %t38 = call i64 @up_strbuf_append_byte(i64 %t34, i8 %t37)
  br label %fstep_12
fstep_12:
  %t39 = load i64, ptr %t30
  %t40 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t39, i64 1)
  %t41 = extractvalue {i64, i1} %t40, 0
  %t42 = extractvalue {i64, i1} %t40, 1
  store i64 %t41, ptr %t30
  br i1 %t42, label %fend_13, label %fcond_10
fend_13:
  br label %endif_9
else_8:
  %t43 = load i64, ptr %t4
  %t44 = icmp eq i64 %t43, 3
  br i1 %t44, label %then_14, label %else_15
then_14:
  %t45 = load i64, ptr %t17
  %t46 = sdiv i64 %t45, 2
  store i64 %t46, ptr %t47
  %t48 = load i64, ptr %t17
  %t49 = load i64, ptr %t47
  %t50 = sub i64 %t48, %t49
  store i64 %t50, ptr %t51
  %t52 = load i64, ptr %t47
  store i64 0, ptr %t53
  br label %fcond_17
fcond_17:
  %t55 = load i64, ptr %t53
  %t56 = icmp slt i64 %t55, %t52
  br i1 %t56, label %fbody_18, label %fend_20
fbody_18:
  store i64 %t55, ptr %t54
  %t57 = load i64, ptr %t23
  %t58 = load i64, ptr %t19
  %t59 = and i64 %t58, 255
  %t60 = trunc i64 %t59 to i8
  %t61 = call i64 @up_strbuf_append_byte(i64 %t57, i8 %t60)
  br label %fstep_19
fstep_19:
  %t62 = load i64, ptr %t53
  %t63 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t62, i64 1)
  %t64 = extractvalue {i64, i1} %t63, 0
  %t65 = extractvalue {i64, i1} %t63, 1
  store i64 %t64, ptr %t53
  br i1 %t65, label %fend_20, label %fcond_17
fend_20:
  %t66 = load i64, ptr %t23
  %t67 = load ptr, ptr %t2
  %t68 = call i64 @up_strbuf_append(i64 %t66, ptr %t67)
  %t69 = load i64, ptr %t51
  store i64 0, ptr %t70
  br label %fcond_21
fcond_21:
  %t72 = load i64, ptr %t70
  %t73 = icmp slt i64 %t72, %t69
  br i1 %t73, label %fbody_22, label %fend_24
fbody_22:
  store i64 %t72, ptr %t71
  %t74 = load i64, ptr %t23
  %t75 = load i64, ptr %t19
  %t76 = and i64 %t75, 255
  %t77 = trunc i64 %t76 to i8
  %t78 = call i64 @up_strbuf_append_byte(i64 %t74, i8 %t77)
  br label %fstep_23
fstep_23:
  %t79 = load i64, ptr %t70
  %t80 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t79, i64 1)
  %t81 = extractvalue {i64, i1} %t80, 0
  %t82 = extractvalue {i64, i1} %t80, 1
  store i64 %t81, ptr %t70
  br i1 %t82, label %fend_24, label %fcond_21
fend_24:
  br label %endif_16
else_15:
  %t83 = load i64, ptr %t17
  store i64 0, ptr %t84
  br label %fcond_25
fcond_25:
  %t86 = load i64, ptr %t84
  %t87 = icmp slt i64 %t86, %t83
  br i1 %t87, label %fbody_26, label %fend_28
fbody_26:
  store i64 %t86, ptr %t85
  %t88 = load i64, ptr %t23
  %t89 = load i64, ptr %t19
  %t90 = and i64 %t89, 255
  %t91 = trunc i64 %t90 to i8
  %t92 = call i64 @up_strbuf_append_byte(i64 %t88, i8 %t91)
  br label %fstep_27
fstep_27:
  %t93 = load i64, ptr %t84
  %t94 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t93, i64 1)
  %t95 = extractvalue {i64, i1} %t94, 0
  %t96 = extractvalue {i64, i1} %t94, 1
  store i64 %t95, ptr %t84
  br i1 %t96, label %fend_28, label %fcond_25
fend_28:
  %t97 = load i64, ptr %t23
  %t98 = load ptr, ptr %t2
  %t99 = call i64 @up_strbuf_append(i64 %t97, ptr %t98)
  br label %endif_16
endif_16:
  br label %endif_9
endif_9:
  %t100 = load i64, ptr %t23
  %t101 = call ptr @up_strbuf_str(i64 %t100)
  %t102 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t101, i32 %t102)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t101
}

define internal ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %p0, i64 %p1, i1 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  %t8 = alloca ptr
  %t13 = alloca i64
  %t15 = alloca i64
  %t17 = alloca i64
  %t24 = alloca i64
  %t35 = alloca i64
  %t38 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i1 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = icmp eq i64 %t5, 0
  br i1 %t6, label %then_1, label %endif_3
then_1:
  %t7 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.7, i32 %t7)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.7
endif_3:
  store ptr @.us_rt_str_core.8, ptr %t8
  %t9 = load i1, ptr %t4
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load ptr, ptr %t8
  %t11 = call ptr @up_str_overwrite(ptr %t10, ptr @.us_rt_str_core.9, i32 %t1, i1 0)
  store ptr %t11, ptr %t8
  br label %endif_6
endif_6:
  %t12 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 266, i32 1)
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t3
  store i64 %t14, ptr %t15
  %t16 = load i64, ptr %t2
  store i64 %t16, ptr %t17
  br label %wcond_7
wcond_7:
  %t18 = load i64, ptr %t17
  %t19 = icmp ugt i64 %t18, 0
  br i1 %t19, label %wbody_8, label %wend_9
wbody_8:
  %t20 = load i64, ptr %t17
  %t21 = load i64, ptr %t15
  %t23 = icmp eq i64 %t21, 0
  br i1 %t23, label %urem_zero_11, label %urem_ok_10
urem_zero_11:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 270, i32 1)
  unreachable
urem_ok_10:
  %t22 = urem i64 %t20, %t21
  store i64 %t22, ptr %t24
  %t25 = load i64, ptr %t13
  %t26 = load ptr, ptr %t8
  %t27 = load i64, ptr %t24
  %t28 = call i64 @up_str_byte_at_i64(ptr %t26, i64 %t27)
  %t29 = call ptr @up_list_push_slot(i64 %t25, i32 271, i32 1)
  store i64 %t28, ptr %t29, !tbaa !20
  %t30 = load i64, ptr %t17
  %t31 = load i64, ptr %t15
  %t33 = icmp eq i64 %t31, 0
  br i1 %t33, label %udiv_zero_13, label %udiv_ok_12
udiv_zero_13:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 272, i32 17)
  unreachable
udiv_ok_12:
  %t32 = udiv i64 %t30, %t31
  store i64 %t32, ptr %t17
  br label %wcond_7
wend_9:
  %t34 = call i64 @up_strbuf_new()
  store i64 %t34, ptr %t35
  %t36 = load i64, ptr %t13
  %t37 = call i64 @up_list_len(i64 %t36, i32 275, i32 1)
  store i64 %t37, ptr %t38
  br label %wcond_14
wcond_14:
  %t39 = load i64, ptr %t38
  %t40 = icmp sgt i64 %t39, 0
  br i1 %t40, label %wbody_15, label %wend_16
wbody_15:
  %t41 = load i64, ptr %t38
  %t42 = sub i64 %t41, 1
  store i64 %t42, ptr %t38
  %t43 = load i64, ptr %t35
  %t44 = load i64, ptr %t13
  %t45 = load i64, ptr %t38
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t44, i64 %t45, i32 278, i32 1)
  %t47 = load i64, ptr %t46, !tbaa !20
  %t48 = and i64 %t47, 255
  %t49 = trunc i64 %t48 to i8
  %t50 = call i64 @up_strbuf_append_byte(i64 %t43, i8 %t49)
  br label %wcond_14
wend_16:
  %t51 = load i64, ptr %t35
  %t52 = call ptr @up_strbuf_str(i64 %t51)
  %t53 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t52, i32 %t53)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t52
}

define internal ptr @up_format_spec_str(ptr %p0, ptr %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t6 = alloca i64
  %t14 = alloca %UpSpan
  %t15 = alloca i64
  %t16 = alloca i64
  %t17 = alloca i64
  %t18 = alloca i1
  %t38 = alloca i64
  %t39 = alloca i1
  %t40 = alloca i1
  %t64 = alloca i64
  %t65 = alloca i1
  %t76 = alloca i1
  %t77 = alloca i1
  %t101 = alloca ptr
  %t102 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load ptr, ptr %t3
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = icmp eq i64 %t7, 0
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = load ptr, ptr %t2
  %t10 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t9, i32 %t10)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t9
endif_3:
  %t11 = load ptr, ptr %t3
  %t12 = load i64, ptr %t6
  %t13 = call %UpSpan @up_str_read_n(ptr %t11, i64 0, i64 %t12, i32 288, i32 1)
  store %UpSpan %t13, ptr %t14
  store i64 0, ptr %t15
  store i64 32, ptr %t16
  store i64 1, ptr %t17
  %t19 = load i64, ptr %t6
  %t20 = icmp sge i64 %t19, 2
  store i1 %t20, ptr %t18
  br i1 %t20, label %srhs_4, label %send_5
srhs_4:
  %t21 = load %UpSpan, ptr %t14
  %t22 = call i64 @up_span_byte_at(%UpSpan %t21, i64 1, i32 292, i32 1)
  %t23 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t22)
  %t24 = icmp ne i64 %t23, 0
  store i1 %t24, ptr %t18
  br label %send_5
send_5:
  %t25 = load i1, ptr %t18
  br i1 %t25, label %then_6, label %else_7
then_6:
  %t26 = load %UpSpan, ptr %t14
  %t27 = call i64 @up_span_byte_at(%UpSpan %t26, i64 0, i32 293, i32 1)
  store i64 %t27, ptr %t16
  %t28 = load %UpSpan, ptr %t14
  %t29 = call i64 @up_span_byte_at(%UpSpan %t28, i64 1, i32 294, i32 1)
  %t30 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t29)
  store i64 %t30, ptr %t17
  store i64 2, ptr %t15
  br label %endif_8
else_7:
  %t31 = load %UpSpan, ptr %t14
  %t32 = call i64 @up_span_byte_at(%UpSpan %t31, i64 0, i32 296, i32 1)
  %t33 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t32)
  %t34 = icmp ne i64 %t33, 0
  br i1 %t34, label %then_9, label %endif_11
then_9:
  %t35 = load %UpSpan, ptr %t14
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 297, i32 1)
  %t37 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t36)
  store i64 %t37, ptr %t17
  store i64 1, ptr %t15
  br label %endif_11
endif_11:
  br label %endif_8
endif_8:
  store i64 0, ptr %t38
  br label %wcond_12
wcond_12:
  %t41 = load i64, ptr %t15
  %t42 = load i64, ptr %t6
  %t43 = icmp slt i64 %t41, %t42
  store i1 %t43, ptr %t40
  br i1 %t43, label %srhs_15, label %send_16
srhs_15:
  %t44 = load %UpSpan, ptr %t14
  %t45 = load i64, ptr %t15
  %t46 = call i64 @up_span_byte_at(%UpSpan %t44, i64 %t45, i32 301, i32 1)
  %t47 = icmp sge i64 %t46, 48
  store i1 %t47, ptr %t40
  br label %send_16
send_16:
  %t48 = load i1, ptr %t40
  store i1 %t48, ptr %t39
  br i1 %t48, label %srhs_17, label %send_18
srhs_17:
  %t49 = load %UpSpan, ptr %t14
  %t50 = load i64, ptr %t15
  %t51 = call i64 @up_span_byte_at(%UpSpan %t49, i64 %t50, i32 301, i32 1)
  %t52 = icmp sle i64 %t51, 57
  store i1 %t52, ptr %t39
  br label %send_18
send_18:
  %t53 = load i1, ptr %t39
  br i1 %t53, label %wbody_13, label %wend_14
wbody_13:
  %t54 = load i64, ptr %t38
  %t55 = mul i64 %t54, 10
  %t56 = load %UpSpan, ptr %t14
  %t57 = load i64, ptr %t15
  %t58 = call i64 @up_span_byte_at(%UpSpan %t56, i64 %t57, i32 302, i32 1)
  %t59 = sub i64 %t58, 48
  %t60 = add i64 %t55, %t59
  store i64 %t60, ptr %t38
  %t61 = load i64, ptr %t15
  %t62 = add i64 %t61, 1
  store i64 %t62, ptr %t15
  br label %wcond_12
wend_14:
  %t63 = sub i64 0, 1
  store i64 %t63, ptr %t64
  %t66 = load i64, ptr %t15
  %t67 = load i64, ptr %t6
  %t68 = icmp slt i64 %t66, %t67
  store i1 %t68, ptr %t65
  br i1 %t68, label %srhs_19, label %send_20
srhs_19:
  %t69 = load %UpSpan, ptr %t14
  %t70 = load i64, ptr %t15
  %t71 = call i64 @up_span_byte_at(%UpSpan %t69, i64 %t70, i32 306, i32 1)
  %t72 = icmp eq i64 %t71, 46
  store i1 %t72, ptr %t65
  br label %send_20
send_20:
  %t73 = load i1, ptr %t65
  br i1 %t73, label %then_21, label %endif_23
then_21:
  %t74 = load i64, ptr %t15
  %t75 = add i64 %t74, 1
  store i64 %t75, ptr %t15
  store i64 0, ptr %t64
  br label %wcond_24
wcond_24:
  %t78 = load i64, ptr %t15
  %t79 = load i64, ptr %t6
  %t80 = icmp slt i64 %t78, %t79
  store i1 %t80, ptr %t77
  br i1 %t80, label %srhs_27, label %send_28
srhs_27:
  %t81 = load %UpSpan, ptr %t14
  %t82 = load i64, ptr %t15
  %t83 = call i64 @up_span_byte_at(%UpSpan %t81, i64 %t82, i32 309, i32 1)
  %t84 = icmp sge i64 %t83, 48
  store i1 %t84, ptr %t77
  br label %send_28
send_28:
  %t85 = load i1, ptr %t77
  store i1 %t85, ptr %t76
  br i1 %t85, label %srhs_29, label %send_30
srhs_29:
  %t86 = load %UpSpan, ptr %t14
  %t87 = load i64, ptr %t15
  %t88 = call i64 @up_span_byte_at(%UpSpan %t86, i64 %t87, i32 309, i32 1)
  %t89 = icmp sle i64 %t88, 57
  store i1 %t89, ptr %t76
  br label %send_30
send_30:
  %t90 = load i1, ptr %t76
  br i1 %t90, label %wbody_25, label %wend_26
wbody_25:
  %t91 = load i64, ptr %t64
  %t92 = mul i64 %t91, 10
  %t93 = load %UpSpan, ptr %t14
  %t94 = load i64, ptr %t15
  %t95 = call i64 @up_span_byte_at(%UpSpan %t93, i64 %t94, i32 310, i32 1)
  %t96 = sub i64 %t95, 48
  %t97 = add i64 %t92, %t96
  store i64 %t97, ptr %t64
  %t98 = load i64, ptr %t15
  %t99 = add i64 %t98, 1
  store i64 %t99, ptr %t15
  br label %wcond_24
wend_26:
  br label %endif_23
endif_23:
  %t100 = load ptr, ptr %t2
  store ptr null, ptr %t2
  call void @up_str_promote(ptr %t100, i32 %t1)
  store ptr %t100, ptr %t101
  %t103 = load i64, ptr %t64
  %t104 = icmp sge i64 %t103, 0
  store i1 %t104, ptr %t102
  br i1 %t104, label %srhs_31, label %send_32
srhs_31:
  %t105 = load i64, ptr %t64
  %t106 = load ptr, ptr %t101
  %t107 = call i64 @up_str_len(ptr %t106)
  %t108 = icmp slt i64 %t105, %t107
  store i1 %t108, ptr %t102
  br label %send_32
send_32:
  %t109 = load i1, ptr %t102
  br i1 %t109, label %then_33, label %endif_35
then_33:
  %t110 = call i32 @up_scope_enter()
  %t111 = load ptr, ptr %t101
  %t112 = load i64, ptr %t64
  %t113 = call ptr @up_str_slice(ptr %t111, i64 0, i64 %t112)
  %t114 = load ptr, ptr %t101
  %t115 = call ptr @up_str_overwrite(ptr %t114, ptr %t113, i32 %t1, i1 0)
  store ptr %t115, ptr %t101
  call void @up_scope_exit(i32 %t110)
  br label %endif_35
endif_35:
  %t116 = load ptr, ptr %t101
  store ptr null, ptr %t101
  %t117 = load i64, ptr %t16
  %t118 = load i64, ptr %t17
  %t119 = load i64, ptr %t38
  %t120 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t116, i64 %t117, i64 %t118, i64 %t119)
  %t121 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t120, i32 %t121)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t120
}

define internal ptr @up_format_spec_int(i64 %p0, i1 %p1, ptr %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i1
  %t4 = alloca ptr
  %t7 = alloca i64
  %t22 = alloca %UpSpan
  %t23 = alloca i64
  %t24 = alloca i64
  %t25 = alloca i64
  %t26 = alloca i1
  %t46 = alloca i64
  %t47 = alloca i1
  %t51 = alloca i1
  %t52 = alloca i1
  %t73 = alloca i1
  %t74 = alloca i1
  %t85 = alloca i1
  %t86 = alloca i1
  %t97 = alloca i64
  %t98 = alloca i1
  %t99 = alloca i1
  %t122 = alloca i1
  %t123 = alloca i1
  %t135 = alloca i64
  %t136 = alloca i1
  %t147 = alloca i1
  %t148 = alloca i1
  %t171 = alloca i64
  %t178 = alloca i1
  %t179 = alloca i1
  %t180 = alloca i1
  %t195 = alloca double
  %t203 = alloca i1
  %t209 = alloca i1
  %t211 = alloca i64
  %t215 = alloca ptr
  %t255 = alloca ptr
  %t297 = alloca i1
  %t298 = alloca i1
  %t319 = alloca i64
  %t321 = alloca i64
  %t326 = alloca i64
  %t327 = alloca i64
  %t347 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i1 %p1, ptr %t3
  store ptr %p2, ptr %t4
  %t5 = load ptr, ptr %t4
  %t6 = call i64 @up_str_len(ptr %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  %t9 = icmp eq i64 %t8, 0
  br i1 %t9, label %then_1, label %endif_3
then_1:
  %t10 = call i32 @up_scope_enter()
  %t11 = load i1, ptr %t3
  br i1 %t11, label %then_4, label %endif_6
then_4:
  %t12 = call i32 @up_scope_enter()
  %t13 = load i64, ptr %t2
  %t14 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t13, i64 10, i1 false)
  %t15 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t14, i32 %t15)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t14
endif_6:
  %t16 = load i64, ptr %t2
  %t17 = call ptr @up_int_to_str(i64 %t16)
  %t18 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t17, i32 %t18)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t17
endif_3:
  %t19 = load ptr, ptr %t4
  %t20 = load i64, ptr %t7
  %t21 = call %UpSpan @up_str_read_n(ptr %t19, i64 0, i64 %t20, i32 329, i32 1)
  store %UpSpan %t21, ptr %t22
  store i64 0, ptr %t23
  store i64 32, ptr %t24
  store i64 0, ptr %t25
  %t27 = load i64, ptr %t7
  %t28 = icmp sge i64 %t27, 2
  store i1 %t28, ptr %t26
  br i1 %t28, label %srhs_7, label %send_8
srhs_7:
  %t29 = load %UpSpan, ptr %t22
  %t30 = call i64 @up_span_byte_at(%UpSpan %t29, i64 1, i32 333, i32 1)
  %t31 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t30)
  %t32 = icmp ne i64 %t31, 0
  store i1 %t32, ptr %t26
  br label %send_8
send_8:
  %t33 = load i1, ptr %t26
  br i1 %t33, label %then_9, label %else_10
then_9:
  %t34 = load %UpSpan, ptr %t22
  %t35 = call i64 @up_span_byte_at(%UpSpan %t34, i64 0, i32 334, i32 1)
  store i64 %t35, ptr %t24
  %t36 = load %UpSpan, ptr %t22
  %t37 = call i64 @up_span_byte_at(%UpSpan %t36, i64 1, i32 335, i32 1)
  %t38 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t37)
  store i64 %t38, ptr %t25
  store i64 2, ptr %t23
  br label %endif_11
else_10:
  %t39 = load %UpSpan, ptr %t22
  %t40 = call i64 @up_span_byte_at(%UpSpan %t39, i64 0, i32 337, i32 1)
  %t41 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t40)
  %t42 = icmp ne i64 %t41, 0
  br i1 %t42, label %then_12, label %endif_14
then_12:
  %t43 = load %UpSpan, ptr %t22
  %t44 = call i64 @up_span_byte_at(%UpSpan %t43, i64 0, i32 338, i32 1)
  %t45 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t44)
  store i64 %t45, ptr %t25
  store i64 1, ptr %t23
  br label %endif_14
endif_14:
  br label %endif_11
endif_11:
  store i64 0, ptr %t46
  %t48 = load i64, ptr %t23
  %t49 = load i64, ptr %t7
  %t50 = icmp slt i64 %t48, %t49
  store i1 %t50, ptr %t47
  br i1 %t50, label %srhs_15, label %send_16
srhs_15:
  %t53 = load %UpSpan, ptr %t22
  %t54 = load i64, ptr %t23
  %t55 = call i64 @up_span_byte_at(%UpSpan %t53, i64 %t54, i32 342, i32 1)
  %t56 = icmp eq i64 %t55, 43
  store i1 %t56, ptr %t52
  br i1 %t56, label %send_18, label %srhs_17
srhs_17:
  %t57 = load %UpSpan, ptr %t22
  %t58 = load i64, ptr %t23
  %t59 = call i64 @up_span_byte_at(%UpSpan %t57, i64 %t58, i32 342, i32 1)
  %t60 = icmp eq i64 %t59, 45
  store i1 %t60, ptr %t52
  br label %send_18
send_18:
  %t61 = load i1, ptr %t52
  store i1 %t61, ptr %t51
  br i1 %t61, label %send_20, label %srhs_19
srhs_19:
  %t62 = load %UpSpan, ptr %t22
  %t63 = load i64, ptr %t23
  %t64 = call i64 @up_span_byte_at(%UpSpan %t62, i64 %t63, i32 342, i32 1)
  %t65 = icmp eq i64 %t64, 32
  store i1 %t65, ptr %t51
  br label %send_20
send_20:
  %t66 = load i1, ptr %t51
  store i1 %t66, ptr %t47
  br label %send_16
send_16:
  %t67 = load i1, ptr %t47
  br i1 %t67, label %then_21, label %endif_23
then_21:
  %t68 = load %UpSpan, ptr %t22
  %t69 = load i64, ptr %t23
  %t70 = call i64 @up_span_byte_at(%UpSpan %t68, i64 %t69, i32 343, i32 1)
  store i64 %t70, ptr %t46
  %t71 = load i64, ptr %t23
  %t72 = add i64 %t71, 1
  store i64 %t72, ptr %t23
  br label %endif_23
endif_23:
  store i1 false, ptr %t73
  %t75 = load i64, ptr %t23
  %t76 = load i64, ptr %t7
  %t77 = icmp slt i64 %t75, %t76
  store i1 %t77, ptr %t74
  br i1 %t77, label %srhs_24, label %send_25
srhs_24:
  %t78 = load %UpSpan, ptr %t22
  %t79 = load i64, ptr %t23
  %t80 = call i64 @up_span_byte_at(%UpSpan %t78, i64 %t79, i32 347, i32 1)
  %t81 = icmp eq i64 %t80, 35
  store i1 %t81, ptr %t74
  br label %send_25
send_25:
  %t82 = load i1, ptr %t74
  br i1 %t82, label %then_26, label %endif_28
then_26:
  store i1 true, ptr %t73
  %t83 = load i64, ptr %t23
  %t84 = add i64 %t83, 1
  store i64 %t84, ptr %t23
  br label %endif_28
endif_28:
  store i1 false, ptr %t85
  %t87 = load i64, ptr %t23
  %t88 = load i64, ptr %t7
  %t89 = icmp slt i64 %t87, %t88
  store i1 %t89, ptr %t86
  br i1 %t89, label %srhs_29, label %send_30
srhs_29:
  %t90 = load %UpSpan, ptr %t22
  %t91 = load i64, ptr %t23
  %t92 = call i64 @up_span_byte_at(%UpSpan %t90, i64 %t91, i32 352, i32 1)
  %t93 = icmp eq i64 %t92, 48
  store i1 %t93, ptr %t86
  br label %send_30
send_30:
  %t94 = load i1, ptr %t86
  br i1 %t94, label %then_31, label %endif_33
then_31:
  store i1 true, ptr %t85
  %t95 = load i64, ptr %t23
  %t96 = add i64 %t95, 1
  store i64 %t96, ptr %t23
  br label %endif_33
endif_33:
  store i64 0, ptr %t97
  br label %wcond_34
wcond_34:
  %t100 = load i64, ptr %t23
  %t101 = load i64, ptr %t7
  %t102 = icmp slt i64 %t100, %t101
  store i1 %t102, ptr %t99
  br i1 %t102, label %srhs_37, label %send_38
srhs_37:
  %t103 = load %UpSpan, ptr %t22
  %t104 = load i64, ptr %t23
  %t105 = call i64 @up_span_byte_at(%UpSpan %t103, i64 %t104, i32 357, i32 1)
  %t106 = icmp sge i64 %t105, 48
  store i1 %t106, ptr %t99
  br label %send_38
send_38:
  %t107 = load i1, ptr %t99
  store i1 %t107, ptr %t98
  br i1 %t107, label %srhs_39, label %send_40
srhs_39:
  %t108 = load %UpSpan, ptr %t22
  %t109 = load i64, ptr %t23
  %t110 = call i64 @up_span_byte_at(%UpSpan %t108, i64 %t109, i32 357, i32 1)
  %t111 = icmp sle i64 %t110, 57
  store i1 %t111, ptr %t98
  br label %send_40
send_40:
  %t112 = load i1, ptr %t98
  br i1 %t112, label %wbody_35, label %wend_36
wbody_35:
  %t113 = load i64, ptr %t97
  %t114 = mul i64 %t113, 10
  %t115 = load %UpSpan, ptr %t22
  %t116 = load i64, ptr %t23
  %t117 = call i64 @up_span_byte_at(%UpSpan %t115, i64 %t116, i32 358, i32 1)
  %t118 = sub i64 %t117, 48
  %t119 = add i64 %t114, %t118
  store i64 %t119, ptr %t97
  %t120 = load i64, ptr %t23
  %t121 = add i64 %t120, 1
  store i64 %t121, ptr %t23
  br label %wcond_34
wend_36:
  store i1 false, ptr %t122
  %t124 = load i64, ptr %t23
  %t125 = load i64, ptr %t7
  %t126 = icmp slt i64 %t124, %t125
  store i1 %t126, ptr %t123
  br i1 %t126, label %srhs_41, label %send_42
srhs_41:
  %t127 = load %UpSpan, ptr %t22
  %t128 = load i64, ptr %t23
  %t129 = call i64 @up_span_byte_at(%UpSpan %t127, i64 %t128, i32 362, i32 1)
  %t130 = icmp eq i64 %t129, 44
  store i1 %t130, ptr %t123
  br label %send_42
send_42:
  %t131 = load i1, ptr %t123
  br i1 %t131, label %then_43, label %endif_45
then_43:
  store i1 true, ptr %t122
  %t132 = load i64, ptr %t23
  %t133 = add i64 %t132, 1
  store i64 %t133, ptr %t23
  br label %endif_45
endif_45:
  %t134 = sub i64 0, 1
  store i64 %t134, ptr %t135
  %t137 = load i64, ptr %t23
  %t138 = load i64, ptr %t7
  %t139 = icmp slt i64 %t137, %t138
  store i1 %t139, ptr %t136
  br i1 %t139, label %srhs_46, label %send_47
srhs_46:
  %t140 = load %UpSpan, ptr %t22
  %t141 = load i64, ptr %t23
  %t142 = call i64 @up_span_byte_at(%UpSpan %t140, i64 %t141, i32 367, i32 1)
  %t143 = icmp eq i64 %t142, 46
  store i1 %t143, ptr %t136
  br label %send_47
send_47:
  %t144 = load i1, ptr %t136
  br i1 %t144, label %then_48, label %endif_50
then_48:
  %t145 = load i64, ptr %t23
  %t146 = add i64 %t145, 1
  store i64 %t146, ptr %t23
  store i64 0, ptr %t135
  br label %wcond_51
wcond_51:
  %t149 = load i64, ptr %t23
  %t150 = load i64, ptr %t7
  %t151 = icmp slt i64 %t149, %t150
  store i1 %t151, ptr %t148
  br i1 %t151, label %srhs_54, label %send_55
srhs_54:
  %t152 = load %UpSpan, ptr %t22
  %t153 = load i64, ptr %t23
  %t154 = call i64 @up_span_byte_at(%UpSpan %t152, i64 %t153, i32 370, i32 1)
  %t155 = icmp sge i64 %t154, 48
  store i1 %t155, ptr %t148
  br label %send_55
send_55:
  %t156 = load i1, ptr %t148
  store i1 %t156, ptr %t147
  br i1 %t156, label %srhs_56, label %send_57
srhs_56:
  %t157 = load %UpSpan, ptr %t22
  %t158 = load i64, ptr %t23
  %t159 = call i64 @up_span_byte_at(%UpSpan %t157, i64 %t158, i32 370, i32 1)
  %t160 = icmp sle i64 %t159, 57
  store i1 %t160, ptr %t147
  br label %send_57
send_57:
  %t161 = load i1, ptr %t147
  br i1 %t161, label %wbody_52, label %wend_53
wbody_52:
  %t162 = load i64, ptr %t135
  %t163 = mul i64 %t162, 10
  %t164 = load %UpSpan, ptr %t22
  %t165 = load i64, ptr %t23
  %t166 = call i64 @up_span_byte_at(%UpSpan %t164, i64 %t165, i32 371, i32 1)
  %t167 = sub i64 %t166, 48
  %t168 = add i64 %t163, %t167
  store i64 %t168, ptr %t135
  %t169 = load i64, ptr %t23
  %t170 = add i64 %t169, 1
  store i64 %t170, ptr %t23
  br label %wcond_51
wend_53:
  br label %endif_50
endif_50:
  store i64 0, ptr %t171
  %t172 = load i64, ptr %t23
  %t173 = load i64, ptr %t7
  %t174 = icmp slt i64 %t172, %t173
  br i1 %t174, label %then_58, label %endif_60
then_58:
  %t175 = load %UpSpan, ptr %t22
  %t176 = load i64, ptr %t23
  %t177 = call i64 @up_span_byte_at(%UpSpan %t175, i64 %t176, i32 376, i32 1)
  store i64 %t177, ptr %t171
  br label %endif_60
endif_60:
  %t181 = load i64, ptr %t171
  %t182 = icmp eq i64 %t181, 102
  store i1 %t182, ptr %t180
  br i1 %t182, label %send_62, label %srhs_61
srhs_61:
  %t183 = load i64, ptr %t171
  %t184 = icmp eq i64 %t183, 70
  store i1 %t184, ptr %t180
  br label %send_62
send_62:
  %t185 = load i1, ptr %t180
  store i1 %t185, ptr %t179
  br i1 %t185, label %send_64, label %srhs_63
srhs_63:
  %t186 = load i64, ptr %t171
  %t187 = icmp eq i64 %t186, 101
  store i1 %t187, ptr %t179
  br label %send_64
send_64:
  %t188 = load i1, ptr %t179
  store i1 %t188, ptr %t178
  br i1 %t188, label %send_66, label %srhs_65
srhs_65:
  %t189 = load i64, ptr %t171
  %t190 = icmp eq i64 %t189, 69
  store i1 %t190, ptr %t178
  br label %send_66
send_66:
  %t191 = load i1, ptr %t178
  br i1 %t191, label %then_67, label %endif_69
then_67:
  %t192 = call i32 @up_scope_enter()
  %t193 = load i64, ptr %t2
  %t194 = sitofp i64 %t193 to double
  store double %t194, ptr %t195
  %t196 = load i1, ptr %t3
  br i1 %t196, label %then_70, label %endif_72
then_70:
  %t197 = load i64, ptr %t2
  %t198 = uitofp i64 %t197 to double
  store double %t198, ptr %t195
  br label %endif_72
endif_72:
  %t199 = load double, ptr %t195
  %t200 = load ptr, ptr %t4
  call void @up_str_mark_shared(ptr %t200)
  %t201 = call ptr @up_format_spec_float(double %t199, ptr %t200)
  %t202 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t201, i32 %t202)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t201
endif_69:
  %t204 = load i1, ptr %t3
  %t205 = xor i1 %t204, true
  store i1 %t205, ptr %t203
  br i1 %t205, label %srhs_73, label %send_74
srhs_73:
  %t206 = load i64, ptr %t2
  %t207 = icmp slt i64 %t206, 0
  store i1 %t207, ptr %t203
  br label %send_74
send_74:
  %t208 = load i1, ptr %t203
  store i1 %t208, ptr %t209
  %t210 = load i64, ptr %t2
  store i64 %t210, ptr %t211
  %t212 = load i1, ptr %t209
  br i1 %t212, label %then_75, label %endif_77
then_75:
  %t213 = load i64, ptr %t2
  %t214 = sub i64 0, %t213
  store i64 %t214, ptr %t211
  br label %endif_77
endif_77:
  store ptr @.us_rt_str_core.10, ptr %t215
  %t216 = load i64, ptr %t171
  %t217 = icmp eq i64 %t216, 98
  br i1 %t217, label %then_78, label %else_79
then_78:
  %t218 = call i32 @up_scope_enter()
  %t219 = load i64, ptr %t211
  %t220 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t219, i64 2, i1 false)
  %t221 = load ptr, ptr %t215
  %t222 = call ptr @up_str_overwrite(ptr %t221, ptr %t220, i32 %t1, i1 1)
  store ptr %t222, ptr %t215
  call void @up_scope_exit(i32 %t218)
  br label %endif_80
else_79:
  %t223 = load i64, ptr %t171
  %t224 = icmp eq i64 %t223, 111
  br i1 %t224, label %then_81, label %else_82
then_81:
  %t225 = call i32 @up_scope_enter()
  %t226 = load i64, ptr %t211
  %t227 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t226, i64 8, i1 false)
  %t228 = load ptr, ptr %t215
  %t229 = call ptr @up_str_overwrite(ptr %t228, ptr %t227, i32 %t1, i1 1)
  store ptr %t229, ptr %t215
  call void @up_scope_exit(i32 %t225)
  br label %endif_83
else_82:
  %t230 = load i64, ptr %t171
  %t231 = icmp eq i64 %t230, 120
  br i1 %t231, label %then_84, label %else_85
then_84:
  %t232 = call i32 @up_scope_enter()
  %t233 = load i64, ptr %t211
  %t234 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t233, i64 16, i1 false)
  %t235 = load ptr, ptr %t215
  %t236 = call ptr @up_str_overwrite(ptr %t235, ptr %t234, i32 %t1, i1 1)
  store ptr %t236, ptr %t215
  call void @up_scope_exit(i32 %t232)
  br label %endif_86
else_85:
  %t237 = load i64, ptr %t171
  %t238 = icmp eq i64 %t237, 88
  br i1 %t238, label %then_87, label %else_88
then_87:
  %t239 = call i32 @up_scope_enter()
  %t240 = load i64, ptr %t211
  %t241 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t240, i64 16, i1 true)
  %t242 = load ptr, ptr %t215
  %t243 = call ptr @up_str_overwrite(ptr %t242, ptr %t241, i32 %t1, i1 1)
  store ptr %t243, ptr %t215
  call void @up_scope_exit(i32 %t239)
  br label %endif_89
else_88:
  %t244 = call i32 @up_scope_enter()
  %t245 = load i64, ptr %t211
  %t246 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t245, i64 10, i1 false)
  %t247 = load ptr, ptr %t215
  %t248 = call ptr @up_str_overwrite(ptr %t247, ptr %t246, i32 %t1, i1 1)
  store ptr %t248, ptr %t215
  %t249 = load i1, ptr %t122
  br i1 %t249, label %then_90, label %endif_92
then_90:
  %t250 = call i32 @up_scope_enter()
  %t251 = load ptr, ptr %t215
  call void @up_str_mark_shared(ptr %t251)
  %t252 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t251)
  %t253 = load ptr, ptr %t215
  %t254 = call ptr @up_str_overwrite(ptr %t253, ptr %t252, i32 %t1, i1 1)
  store ptr %t254, ptr %t215
  call void @up_scope_exit(i32 %t250)
  br label %endif_92
endif_92:
  call void @up_scope_exit(i32 %t244)
  br label %endif_89
endif_89:
  br label %endif_86
endif_86:
  br label %endif_83
endif_83:
  br label %endif_80
endif_80:
  store ptr @.us_rt_str_core.11, ptr %t255
  %t256 = load i1, ptr %t209
  br i1 %t256, label %then_93, label %else_94
then_93:
  %t257 = load ptr, ptr %t255
  %t258 = call ptr @up_str_overwrite(ptr %t257, ptr @.us_rt_str_core.12, i32 %t1, i1 0)
  store ptr %t258, ptr %t255
  br label %endif_95
else_94:
  %t259 = load i64, ptr %t46
  %t260 = icmp eq i64 %t259, 43
  br i1 %t260, label %then_96, label %else_97
then_96:
  %t261 = load ptr, ptr %t255
  %t262 = call ptr @up_str_overwrite(ptr %t261, ptr @.us_rt_str_core.13, i32 %t1, i1 0)
  store ptr %t262, ptr %t255
  br label %endif_98
else_97:
  %t263 = load i64, ptr %t46
  %t264 = icmp eq i64 %t263, 32
  br i1 %t264, label %then_99, label %endif_101
then_99:
  %t265 = load ptr, ptr %t255
  %t266 = call ptr @up_str_overwrite(ptr %t265, ptr @.us_rt_str_core.14, i32 %t1, i1 0)
  store ptr %t266, ptr %t255
  br label %endif_101
endif_101:
  br label %endif_98
endif_98:
  br label %endif_95
endif_95:
  %t267 = load i1, ptr %t73
  br i1 %t267, label %then_102, label %endif_104
then_102:
  %t268 = call i32 @up_scope_enter()
  %t269 = load i64, ptr %t171
  %t270 = icmp eq i64 %t269, 98
  br i1 %t270, label %then_105, label %else_106
then_105:
  %t271 = call i32 @up_scope_enter()
  %t272 = load ptr, ptr %t255
  %t273 = call ptr @up_str_concat(ptr %t272, ptr @.us_rt_str_core.15)
  %t274 = load ptr, ptr %t255
  %t275 = call ptr @up_str_overwrite(ptr %t274, ptr %t273, i32 %t1, i1 0)
  store ptr %t275, ptr %t255
  call void @up_scope_exit(i32 %t271)
  br label %endif_107
else_106:
  %t276 = load i64, ptr %t171
  %t277 = icmp eq i64 %t276, 111
  br i1 %t277, label %then_108, label %else_109
then_108:
  %t278 = call i32 @up_scope_enter()
  %t279 = load ptr, ptr %t255
  %t280 = call ptr @up_str_concat(ptr %t279, ptr @.us_rt_str_core.16)
  %t281 = load ptr, ptr %t255
  %t282 = call ptr @up_str_overwrite(ptr %t281, ptr %t280, i32 %t1, i1 0)
  store ptr %t282, ptr %t255
  call void @up_scope_exit(i32 %t278)
  br label %endif_110
else_109:
  %t283 = load i64, ptr %t171
  %t284 = icmp eq i64 %t283, 120
  br i1 %t284, label %then_111, label %else_112
then_111:
  %t285 = call i32 @up_scope_enter()
  %t286 = load ptr, ptr %t255
  %t287 = call ptr @up_str_concat(ptr %t286, ptr @.us_rt_str_core.17)
  %t288 = load ptr, ptr %t255
  %t289 = call ptr @up_str_overwrite(ptr %t288, ptr %t287, i32 %t1, i1 0)
  store ptr %t289, ptr %t255
  call void @up_scope_exit(i32 %t285)
  br label %endif_113
else_112:
  %t290 = load i64, ptr %t171
  %t291 = icmp eq i64 %t290, 88
  br i1 %t291, label %then_114, label %endif_116
then_114:
  %t292 = call i32 @up_scope_enter()
  %t293 = load ptr, ptr %t255
  %t294 = call ptr @up_str_concat(ptr %t293, ptr @.us_rt_str_core.18)
  %t295 = load ptr, ptr %t255
  %t296 = call ptr @up_str_overwrite(ptr %t295, ptr %t294, i32 %t1, i1 0)
  store ptr %t296, ptr %t255
  call void @up_scope_exit(i32 %t292)
  br label %endif_116
endif_116:
  br label %endif_113
endif_113:
  br label %endif_110
endif_110:
  br label %endif_107
endif_107:
  call void @up_scope_exit(i32 %t268)
  br label %endif_104
endif_104:
  %t299 = load i1, ptr %t85
  store i1 %t299, ptr %t298
  br i1 %t299, label %srhs_117, label %send_118
srhs_117:
  %t300 = load i64, ptr %t25
  %t301 = icmp eq i64 %t300, 0
  store i1 %t301, ptr %t298
  br label %send_118
send_118:
  %t302 = load i1, ptr %t298
  store i1 %t302, ptr %t297
  br i1 %t302, label %srhs_119, label %send_120
srhs_119:
  %t303 = load i64, ptr %t97
  %t304 = load ptr, ptr %t255
  %t305 = call i64 @up_str_len(ptr %t304)
  %t306 = load ptr, ptr %t215
  %t307 = call i64 @up_str_len(ptr %t306)
  %t308 = add i64 %t305, %t307
  %t309 = icmp sgt i64 %t303, %t308
  store i1 %t309, ptr %t297
  br label %send_120
send_120:
  %t310 = load i1, ptr %t297
  br i1 %t310, label %then_121, label %endif_123
then_121:
  %t311 = call i32 @up_scope_enter()
  %t312 = load i64, ptr %t97
  %t313 = load ptr, ptr %t255
  %t314 = call i64 @up_str_len(ptr %t313)
  %t315 = sub i64 %t312, %t314
  %t316 = load ptr, ptr %t215
  %t317 = call i64 @up_str_len(ptr %t316)
  %t318 = sub i64 %t315, %t317
  store i64 %t318, ptr %t319
  %t320 = call i64 @up_strbuf_new()
  store i64 %t320, ptr %t321
  %t322 = load i64, ptr %t321
  %t323 = load ptr, ptr %t255
  %t324 = call i64 @up_strbuf_append(i64 %t322, ptr %t323)
  %t325 = load i64, ptr %t319
  store i64 0, ptr %t326
  br label %fcond_124
fcond_124:
  %t328 = load i64, ptr %t326
  %t329 = icmp slt i64 %t328, %t325
  br i1 %t329, label %fbody_125, label %fend_127
fbody_125:
  store i64 %t328, ptr %t327
  %t330 = load i64, ptr %t321
  %t331 = and i64 48, 255
  %t332 = trunc i64 %t331 to i8
  %t333 = call i64 @up_strbuf_append_byte(i64 %t330, i8 %t332)
  br label %fstep_126
fstep_126:
  %t334 = load i64, ptr %t326
  %t335 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t334, i64 1)
  %t336 = extractvalue {i64, i1} %t335, 0
  %t337 = extractvalue {i64, i1} %t335, 1
  store i64 %t336, ptr %t326
  br i1 %t337, label %fend_127, label %fcond_124
fend_127:
  %t338 = load i64, ptr %t321
  %t339 = load ptr, ptr %t215
  %t340 = call i64 @up_strbuf_append(i64 %t338, ptr %t339)
  %t341 = load i64, ptr %t321
  %t342 = call ptr @up_strbuf_str(i64 %t341)
  %t343 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t342, i32 %t343)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t342
endif_123:
  %t344 = load ptr, ptr %t255
  %t345 = load ptr, ptr %t215
  %t346 = call ptr @up_str_concat(ptr %t344, ptr %t345)
  store ptr %t346, ptr %t347
  %t348 = load i64, ptr %t25
  %t349 = icmp eq i64 %t348, 0
  br i1 %t349, label %then_128, label %endif_130
then_128:
  store i64 2, ptr %t25
  br label %endif_130
endif_130:
  %t350 = load ptr, ptr %t347
  store ptr null, ptr %t347
  %t351 = load i64, ptr %t24
  %t352 = load i64, ptr %t25
  %t353 = load i64, ptr %t97
  %t354 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t350, i64 %t351, i64 %t352, i64 %t353)
  %t355 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t354, i32 %t355)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t354
}

define internal ptr @up_format_spec_float(double %p0, ptr %p1) {
entry:
  %t2 = alloca double
  %t3 = alloca ptr
  %t6 = alloca i64
  %t16 = alloca %UpSpan
  %t17 = alloca i64
  %t18 = alloca i64
  %t19 = alloca i64
  %t20 = alloca i1
  %t40 = alloca i64
  %t41 = alloca i1
  %t45 = alloca i1
  %t46 = alloca i1
  %t67 = alloca i1
  %t68 = alloca i1
  %t79 = alloca i1
  %t80 = alloca i1
  %t91 = alloca i64
  %t92 = alloca i1
  %t93 = alloca i1
  %t116 = alloca i1
  %t117 = alloca i1
  %t129 = alloca i64
  %t130 = alloca i1
  %t141 = alloca i1
  %t142 = alloca i1
  %t165 = alloca i64
  %t174 = alloca i1
  %t176 = alloca double
  %t180 = alloca ptr
  %t181 = alloca i1
  %t189 = alloca i64
  %t192 = alloca i64
  %t194 = alloca double
  %t195 = alloca i1
  %t196 = alloca i1
  %t220 = alloca ptr
  %t225 = alloca ptr
  %t227 = alloca i64
  %t236 = alloca ptr
  %t248 = alloca ptr
  %t249 = alloca i1
  %t250 = alloca i1
  %t273 = alloca i1
  %t274 = alloca i1
  %t285 = alloca i64
  %t293 = alloca i1
  %t294 = alloca i1
  %t317 = alloca i64
  %t338 = alloca ptr
  %t380 = alloca i1
  %t381 = alloca i1
  %t402 = alloca i64
  %t404 = alloca i64
  %t409 = alloca i64
  %t410 = alloca i64
  %t430 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store double %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load ptr, ptr %t3
  %t5 = call i64 @up_str_len(ptr %t4)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = icmp eq i64 %t7, 0
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = call i32 @up_scope_enter()
  %t10 = load double, ptr %t2
  %t11 = call ptr @up_float_to_str(double %t10)
  %t12 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t11, i32 %t12)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t11
endif_3:
  %t13 = load ptr, ptr %t3
  %t14 = load i64, ptr %t6
  %t15 = call %UpSpan @up_str_read_n(ptr %t13, i64 0, i64 %t14, i32 432, i32 1)
  store %UpSpan %t15, ptr %t16
  store i64 0, ptr %t17
  store i64 32, ptr %t18
  store i64 0, ptr %t19
  %t21 = load i64, ptr %t6
  %t22 = icmp sge i64 %t21, 2
  store i1 %t22, ptr %t20
  br i1 %t22, label %srhs_4, label %send_5
srhs_4:
  %t23 = load %UpSpan, ptr %t16
  %t24 = call i64 @up_span_byte_at(%UpSpan %t23, i64 1, i32 436, i32 1)
  %t25 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t24)
  %t26 = icmp ne i64 %t25, 0
  store i1 %t26, ptr %t20
  br label %send_5
send_5:
  %t27 = load i1, ptr %t20
  br i1 %t27, label %then_6, label %else_7
then_6:
  %t28 = load %UpSpan, ptr %t16
  %t29 = call i64 @up_span_byte_at(%UpSpan %t28, i64 0, i32 437, i32 1)
  store i64 %t29, ptr %t18
  %t30 = load %UpSpan, ptr %t16
  %t31 = call i64 @up_span_byte_at(%UpSpan %t30, i64 1, i32 438, i32 1)
  %t32 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t31)
  store i64 %t32, ptr %t19
  store i64 2, ptr %t17
  br label %endif_8
else_7:
  %t33 = load %UpSpan, ptr %t16
  %t34 = call i64 @up_span_byte_at(%UpSpan %t33, i64 0, i32 440, i32 1)
  %t35 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t34)
  %t36 = icmp ne i64 %t35, 0
  br i1 %t36, label %then_9, label %endif_11
then_9:
  %t37 = load %UpSpan, ptr %t16
  %t38 = call i64 @up_span_byte_at(%UpSpan %t37, i64 0, i32 441, i32 1)
  %t39 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t38)
  store i64 %t39, ptr %t19
  store i64 1, ptr %t17
  br label %endif_11
endif_11:
  br label %endif_8
endif_8:
  store i64 0, ptr %t40
  %t42 = load i64, ptr %t17
  %t43 = load i64, ptr %t6
  %t44 = icmp slt i64 %t42, %t43
  store i1 %t44, ptr %t41
  br i1 %t44, label %srhs_12, label %send_13
srhs_12:
  %t47 = load %UpSpan, ptr %t16
  %t48 = load i64, ptr %t17
  %t49 = call i64 @up_span_byte_at(%UpSpan %t47, i64 %t48, i32 445, i32 1)
  %t50 = icmp eq i64 %t49, 43
  store i1 %t50, ptr %t46
  br i1 %t50, label %send_15, label %srhs_14
srhs_14:
  %t51 = load %UpSpan, ptr %t16
  %t52 = load i64, ptr %t17
  %t53 = call i64 @up_span_byte_at(%UpSpan %t51, i64 %t52, i32 445, i32 1)
  %t54 = icmp eq i64 %t53, 45
  store i1 %t54, ptr %t46
  br label %send_15
send_15:
  %t55 = load i1, ptr %t46
  store i1 %t55, ptr %t45
  br i1 %t55, label %send_17, label %srhs_16
srhs_16:
  %t56 = load %UpSpan, ptr %t16
  %t57 = load i64, ptr %t17
  %t58 = call i64 @up_span_byte_at(%UpSpan %t56, i64 %t57, i32 445, i32 1)
  %t59 = icmp eq i64 %t58, 32
  store i1 %t59, ptr %t45
  br label %send_17
send_17:
  %t60 = load i1, ptr %t45
  store i1 %t60, ptr %t41
  br label %send_13
send_13:
  %t61 = load i1, ptr %t41
  br i1 %t61, label %then_18, label %endif_20
then_18:
  %t62 = load %UpSpan, ptr %t16
  %t63 = load i64, ptr %t17
  %t64 = call i64 @up_span_byte_at(%UpSpan %t62, i64 %t63, i32 446, i32 1)
  store i64 %t64, ptr %t40
  %t65 = load i64, ptr %t17
  %t66 = add i64 %t65, 1
  store i64 %t66, ptr %t17
  br label %endif_20
endif_20:
  store i1 false, ptr %t67
  %t69 = load i64, ptr %t17
  %t70 = load i64, ptr %t6
  %t71 = icmp slt i64 %t69, %t70
  store i1 %t71, ptr %t68
  br i1 %t71, label %srhs_21, label %send_22
srhs_21:
  %t72 = load %UpSpan, ptr %t16
  %t73 = load i64, ptr %t17
  %t74 = call i64 @up_span_byte_at(%UpSpan %t72, i64 %t73, i32 450, i32 1)
  %t75 = icmp eq i64 %t74, 35
  store i1 %t75, ptr %t68
  br label %send_22
send_22:
  %t76 = load i1, ptr %t68
  br i1 %t76, label %then_23, label %endif_25
then_23:
  store i1 true, ptr %t67
  %t77 = load i64, ptr %t17
  %t78 = add i64 %t77, 1
  store i64 %t78, ptr %t17
  br label %endif_25
endif_25:
  store i1 false, ptr %t79
  %t81 = load i64, ptr %t17
  %t82 = load i64, ptr %t6
  %t83 = icmp slt i64 %t81, %t82
  store i1 %t83, ptr %t80
  br i1 %t83, label %srhs_26, label %send_27
srhs_26:
  %t84 = load %UpSpan, ptr %t16
  %t85 = load i64, ptr %t17
  %t86 = call i64 @up_span_byte_at(%UpSpan %t84, i64 %t85, i32 455, i32 1)
  %t87 = icmp eq i64 %t86, 48
  store i1 %t87, ptr %t80
  br label %send_27
send_27:
  %t88 = load i1, ptr %t80
  br i1 %t88, label %then_28, label %endif_30
then_28:
  store i1 true, ptr %t79
  %t89 = load i64, ptr %t17
  %t90 = add i64 %t89, 1
  store i64 %t90, ptr %t17
  br label %endif_30
endif_30:
  store i64 0, ptr %t91
  br label %wcond_31
wcond_31:
  %t94 = load i64, ptr %t17
  %t95 = load i64, ptr %t6
  %t96 = icmp slt i64 %t94, %t95
  store i1 %t96, ptr %t93
  br i1 %t96, label %srhs_34, label %send_35
srhs_34:
  %t97 = load %UpSpan, ptr %t16
  %t98 = load i64, ptr %t17
  %t99 = call i64 @up_span_byte_at(%UpSpan %t97, i64 %t98, i32 460, i32 1)
  %t100 = icmp sge i64 %t99, 48
  store i1 %t100, ptr %t93
  br label %send_35
send_35:
  %t101 = load i1, ptr %t93
  store i1 %t101, ptr %t92
  br i1 %t101, label %srhs_36, label %send_37
srhs_36:
  %t102 = load %UpSpan, ptr %t16
  %t103 = load i64, ptr %t17
  %t104 = call i64 @up_span_byte_at(%UpSpan %t102, i64 %t103, i32 460, i32 1)
  %t105 = icmp sle i64 %t104, 57
  store i1 %t105, ptr %t92
  br label %send_37
send_37:
  %t106 = load i1, ptr %t92
  br i1 %t106, label %wbody_32, label %wend_33
wbody_32:
  %t107 = load i64, ptr %t91
  %t108 = mul i64 %t107, 10
  %t109 = load %UpSpan, ptr %t16
  %t110 = load i64, ptr %t17
  %t111 = call i64 @up_span_byte_at(%UpSpan %t109, i64 %t110, i32 461, i32 1)
  %t112 = sub i64 %t111, 48
  %t113 = add i64 %t108, %t112
  store i64 %t113, ptr %t91
  %t114 = load i64, ptr %t17
  %t115 = add i64 %t114, 1
  store i64 %t115, ptr %t17
  br label %wcond_31
wend_33:
  store i1 false, ptr %t116
  %t118 = load i64, ptr %t17
  %t119 = load i64, ptr %t6
  %t120 = icmp slt i64 %t118, %t119
  store i1 %t120, ptr %t117
  br i1 %t120, label %srhs_38, label %send_39
srhs_38:
  %t121 = load %UpSpan, ptr %t16
  %t122 = load i64, ptr %t17
  %t123 = call i64 @up_span_byte_at(%UpSpan %t121, i64 %t122, i32 465, i32 1)
  %t124 = icmp eq i64 %t123, 44
  store i1 %t124, ptr %t117
  br label %send_39
send_39:
  %t125 = load i1, ptr %t117
  br i1 %t125, label %then_40, label %endif_42
then_40:
  store i1 true, ptr %t116
  %t126 = load i64, ptr %t17
  %t127 = add i64 %t126, 1
  store i64 %t127, ptr %t17
  br label %endif_42
endif_42:
  %t128 = sub i64 0, 1
  store i64 %t128, ptr %t129
  %t131 = load i64, ptr %t17
  %t132 = load i64, ptr %t6
  %t133 = icmp slt i64 %t131, %t132
  store i1 %t133, ptr %t130
  br i1 %t133, label %srhs_43, label %send_44
srhs_43:
  %t134 = load %UpSpan, ptr %t16
  %t135 = load i64, ptr %t17
  %t136 = call i64 @up_span_byte_at(%UpSpan %t134, i64 %t135, i32 470, i32 1)
  %t137 = icmp eq i64 %t136, 46
  store i1 %t137, ptr %t130
  br label %send_44
send_44:
  %t138 = load i1, ptr %t130
  br i1 %t138, label %then_45, label %endif_47
then_45:
  %t139 = load i64, ptr %t17
  %t140 = add i64 %t139, 1
  store i64 %t140, ptr %t17
  store i64 0, ptr %t129
  br label %wcond_48
wcond_48:
  %t143 = load i64, ptr %t17
  %t144 = load i64, ptr %t6
  %t145 = icmp slt i64 %t143, %t144
  store i1 %t145, ptr %t142
  br i1 %t145, label %srhs_51, label %send_52
srhs_51:
  %t146 = load %UpSpan, ptr %t16
  %t147 = load i64, ptr %t17
  %t148 = call i64 @up_span_byte_at(%UpSpan %t146, i64 %t147, i32 473, i32 1)
  %t149 = icmp sge i64 %t148, 48
  store i1 %t149, ptr %t142
  br label %send_52
send_52:
  %t150 = load i1, ptr %t142
  store i1 %t150, ptr %t141
  br i1 %t150, label %srhs_53, label %send_54
srhs_53:
  %t151 = load %UpSpan, ptr %t16
  %t152 = load i64, ptr %t17
  %t153 = call i64 @up_span_byte_at(%UpSpan %t151, i64 %t152, i32 473, i32 1)
  %t154 = icmp sle i64 %t153, 57
  store i1 %t154, ptr %t141
  br label %send_54
send_54:
  %t155 = load i1, ptr %t141
  br i1 %t155, label %wbody_49, label %wend_50
wbody_49:
  %t156 = load i64, ptr %t129
  %t157 = mul i64 %t156, 10
  %t158 = load %UpSpan, ptr %t16
  %t159 = load i64, ptr %t17
  %t160 = call i64 @up_span_byte_at(%UpSpan %t158, i64 %t159, i32 474, i32 1)
  %t161 = sub i64 %t160, 48
  %t162 = add i64 %t157, %t161
  store i64 %t162, ptr %t129
  %t163 = load i64, ptr %t17
  %t164 = add i64 %t163, 1
  store i64 %t164, ptr %t17
  br label %wcond_48
wend_50:
  br label %endif_47
endif_47:
  store i64 0, ptr %t165
  %t166 = load i64, ptr %t17
  %t167 = load i64, ptr %t6
  %t168 = icmp slt i64 %t166, %t167
  br i1 %t168, label %then_55, label %endif_57
then_55:
  %t169 = load %UpSpan, ptr %t16
  %t170 = load i64, ptr %t17
  %t171 = call i64 @up_span_byte_at(%UpSpan %t169, i64 %t170, i32 479, i32 1)
  store i64 %t171, ptr %t165
  br label %endif_57
endif_57:
  %t172 = load double, ptr %t2
  %t173 = fcmp olt double %t172, 0.0
  store i1 %t173, ptr %t174
  %t175 = load double, ptr %t2
  store double %t175, ptr %t176
  %t177 = load i1, ptr %t174
  br i1 %t177, label %then_58, label %endif_60
then_58:
  %t178 = load double, ptr %t2
  %t179 = fneg double %t178
  store double %t179, ptr %t176
  br label %endif_60
endif_60:
  store ptr @.us_rt_str_core.19, ptr %t180
  %t182 = load i64, ptr %t165
  %t183 = icmp eq i64 %t182, 101
  store i1 %t183, ptr %t181
  br i1 %t183, label %send_62, label %srhs_61
srhs_61:
  %t184 = load i64, ptr %t165
  %t185 = icmp eq i64 %t184, 69
  store i1 %t185, ptr %t181
  br label %send_62
send_62:
  %t186 = load i1, ptr %t181
  br i1 %t186, label %then_63, label %else_64
then_63:
  %t187 = call i32 @up_scope_enter()
  %t188 = load i64, ptr %t129
  store i64 %t188, ptr %t189
  %t190 = load i64, ptr %t189
  %t191 = icmp slt i64 %t190, 0
  br i1 %t191, label %then_66, label %endif_68
then_66:
  store i64 6, ptr %t189
  br label %endif_68
endif_68:
  store i64 0, ptr %t192
  %t193 = load double, ptr %t176
  store double %t193, ptr %t194
  %t197 = load double, ptr %t194
  %t198 = fcmp ogt double %t197, 0.0
  store i1 %t198, ptr %t196
  br i1 %t198, label %srhs_69, label %send_70
srhs_69:
  %t199 = load double, ptr %t194
  %t200 = load double, ptr %t194
  %t201 = fcmp oeq double %t199, %t200
  store i1 %t201, ptr %t196
  br label %send_70
send_70:
  %t202 = load i1, ptr %t196
  store i1 %t202, ptr %t195
  br i1 %t202, label %srhs_71, label %send_72
srhs_71:
  %t203 = load double, ptr %t194
  %t204 = load double, ptr %t194
  %t205 = fsub double %t203, %t204
  %t206 = fcmp oeq double %t205, 0.0
  store i1 %t206, ptr %t195
  br label %send_72
send_72:
  %t207 = load i1, ptr %t195
  br i1 %t207, label %then_73, label %endif_75
then_73:
  br label %wcond_76
wcond_76:
  %t208 = load double, ptr %t194
  %t209 = fcmp oge double %t208, 10.0
  br i1 %t209, label %wbody_77, label %wend_78
wbody_77:
  %t210 = load double, ptr %t194
  %t211 = fdiv double %t210, 10.0
  store double %t211, ptr %t194
  %t212 = load i64, ptr %t192
  %t213 = add i64 %t212, 1
  store i64 %t213, ptr %t192
  br label %wcond_76
wend_78:
  br label %wcond_79
wcond_79:
  %t214 = load double, ptr %t194
  %t215 = fcmp olt double %t214, 1.0
  br i1 %t215, label %wbody_80, label %wend_81
wbody_80:
  %t216 = load double, ptr %t194
  %t217 = fmul double %t216, 10.0
  store double %t217, ptr %t194
  %t218 = load i64, ptr %t192
  %t219 = sub i64 %t218, 1
  store i64 %t219, ptr %t192
  br label %wcond_79
wend_81:
  br label %endif_75
endif_75:
  store ptr @.us_rt_str_core.20, ptr %t220
  %t221 = load i64, ptr %t165
  %t222 = icmp eq i64 %t221, 69
  br i1 %t222, label %then_82, label %endif_84
then_82:
  %t223 = load ptr, ptr %t220
  %t224 = call ptr @up_str_overwrite(ptr %t223, ptr @.us_rt_str_core.21, i32 %t187, i1 0)
  store ptr %t224, ptr %t220
  br label %endif_84
endif_84:
  store ptr @.us_rt_str_core.22, ptr %t225
  %t226 = load i64, ptr %t192
  store i64 %t226, ptr %t227
  %t228 = load i64, ptr %t227
  %t229 = icmp slt i64 %t228, 0
  br i1 %t229, label %then_85, label %endif_87
then_85:
  %t230 = load ptr, ptr %t225
  %t231 = call ptr @up_str_overwrite(ptr %t230, ptr @.us_rt_str_core.23, i32 %t187, i1 0)
  store ptr %t231, ptr %t225
  %t232 = load i64, ptr %t227
  %t233 = sub i64 0, %t232
  store i64 %t233, ptr %t227
  br label %endif_87
endif_87:
  %t234 = load i64, ptr %t227
  %t235 = call ptr @up_int_to_str(i64 %t234)
  store ptr %t235, ptr %t236
  %t237 = load ptr, ptr %t236
  %t238 = call i64 @up_str_len(ptr %t237)
  %t239 = icmp eq i64 %t238, 1
  br i1 %t239, label %then_88, label %endif_90
then_88:
  %t240 = call i32 @up_scope_enter()
  %t241 = load ptr, ptr %t236
  %t242 = call ptr @up_str_concat(ptr @.us_rt_str_core.24, ptr %t241)
  %t243 = load ptr, ptr %t236
  %t244 = call ptr @up_str_overwrite(ptr %t243, ptr %t242, i32 %t187, i1 0)
  store ptr %t244, ptr %t236
  call void @up_scope_exit(i32 %t240)
  br label %endif_90
endif_90:
  %t245 = load double, ptr %t194
  %t246 = load i64, ptr %t189
  %t247 = call ptr @up_format_float(double %t245, i64 %t246)
  call void @up_str_promote(ptr %t247, i32 %t187)
  store ptr %t247, ptr %t248
  %t251 = load i1, ptr %t67
  store i1 %t251, ptr %t250
  br i1 %t251, label %srhs_91, label %send_92
srhs_91:
  %t252 = load i64, ptr %t189
  %t253 = icmp eq i64 %t252, 0
  store i1 %t253, ptr %t250
  br label %send_92
send_92:
  %t254 = load i1, ptr %t250
  store i1 %t254, ptr %t249
  br i1 %t254, label %srhs_93, label %send_94
srhs_93:
  %t255 = load ptr, ptr %t248
  %t256 = call i64 @up_str_index_of(ptr %t255, ptr @.us_rt_str_core.25)
  %t257 = icmp slt i64 %t256, 0
  store i1 %t257, ptr %t249
  br label %send_94
send_94:
  %t258 = load i1, ptr %t249
  br i1 %t258, label %then_95, label %endif_97
then_95:
  %t259 = call i32 @up_scope_enter()
  %t260 = load ptr, ptr %t248
  %t261 = call ptr @up_str_concat(ptr %t260, ptr @.us_rt_str_core.26)
  %t262 = load ptr, ptr %t248
  %t263 = call ptr @up_str_overwrite(ptr %t262, ptr %t261, i32 %t187, i1 0)
  store ptr %t263, ptr %t248
  call void @up_scope_exit(i32 %t259)
  br label %endif_97
endif_97:
  %t264 = load ptr, ptr %t248
  %t265 = load ptr, ptr %t220
  %t266 = call ptr @up_str_concat(ptr %t264, ptr %t265)
  %t267 = load ptr, ptr %t225
  %t268 = call ptr @up_str_concat(ptr %t266, ptr %t267)
  %t269 = load ptr, ptr %t236
  %t270 = call ptr @up_str_concat(ptr %t268, ptr %t269)
  %t271 = load ptr, ptr %t180
  %t272 = call ptr @up_str_overwrite(ptr %t271, ptr %t270, i32 %t1, i1 0)
  store ptr %t272, ptr %t180
  call void @up_scope_exit(i32 %t187)
  br label %endif_65
else_64:
  %t275 = load i64, ptr %t129
  %t276 = icmp sge i64 %t275, 0
  store i1 %t276, ptr %t274
  br i1 %t276, label %send_99, label %srhs_98
srhs_98:
  %t277 = load i64, ptr %t165
  %t278 = icmp eq i64 %t277, 102
  store i1 %t278, ptr %t274
  br label %send_99
send_99:
  %t279 = load i1, ptr %t274
  store i1 %t279, ptr %t273
  br i1 %t279, label %send_101, label %srhs_100
srhs_100:
  %t280 = load i64, ptr %t165
  %t281 = icmp eq i64 %t280, 70
  store i1 %t281, ptr %t273
  br label %send_101
send_101:
  %t282 = load i1, ptr %t273
  br i1 %t282, label %then_102, label %else_103
then_102:
  %t283 = call i32 @up_scope_enter()
  %t284 = load i64, ptr %t129
  store i64 %t284, ptr %t285
  %t286 = load i64, ptr %t285
  %t287 = icmp slt i64 %t286, 0
  br i1 %t287, label %then_105, label %endif_107
then_105:
  store i64 6, ptr %t285
  br label %endif_107
endif_107:
  %t288 = load double, ptr %t176
  %t289 = load i64, ptr %t285
  %t290 = call ptr @up_format_float(double %t288, i64 %t289)
  %t291 = load ptr, ptr %t180
  %t292 = call ptr @up_str_overwrite(ptr %t291, ptr %t290, i32 %t1, i1 0)
  store ptr %t292, ptr %t180
  %t295 = load i1, ptr %t67
  store i1 %t295, ptr %t294
  br i1 %t295, label %srhs_108, label %send_109
srhs_108:
  %t296 = load i64, ptr %t285
  %t297 = icmp eq i64 %t296, 0
  store i1 %t297, ptr %t294
  br label %send_109
send_109:
  %t298 = load i1, ptr %t294
  store i1 %t298, ptr %t293
  br i1 %t298, label %srhs_110, label %send_111
srhs_110:
  %t299 = load ptr, ptr %t180
  %t300 = call i64 @up_str_index_of(ptr %t299, ptr @.us_rt_str_core.27)
  %t301 = icmp slt i64 %t300, 0
  store i1 %t301, ptr %t293
  br label %send_111
send_111:
  %t302 = load i1, ptr %t293
  br i1 %t302, label %then_112, label %endif_114
then_112:
  %t303 = call i32 @up_scope_enter()
  %t304 = load ptr, ptr %t180
  %t305 = call ptr @up_str_concat(ptr %t304, ptr @.us_rt_str_core.28)
  %t306 = load ptr, ptr %t180
  %t307 = call ptr @up_str_overwrite(ptr %t306, ptr %t305, i32 %t1, i1 0)
  store ptr %t307, ptr %t180
  call void @up_scope_exit(i32 %t303)
  br label %endif_114
endif_114:
  call void @up_scope_exit(i32 %t283)
  br label %endif_104
else_103:
  %t308 = call i32 @up_scope_enter()
  %t309 = load double, ptr %t176
  %t310 = call ptr @up_float_to_str(double %t309)
  %t311 = load ptr, ptr %t180
  %t312 = call ptr @up_str_overwrite(ptr %t311, ptr %t310, i32 %t1, i1 0)
  store ptr %t312, ptr %t180
  call void @up_scope_exit(i32 %t308)
  br label %endif_104
endif_104:
  br label %endif_65
endif_65:
  %t313 = load i1, ptr %t116
  br i1 %t313, label %then_115, label %endif_117
then_115:
  %t314 = call i32 @up_scope_enter()
  %t315 = load ptr, ptr %t180
  %t316 = call i64 @up_str_index_of(ptr %t315, ptr @.us_rt_str_core.29)
  store i64 %t316, ptr %t317
  %t318 = load i64, ptr %t317
  %t319 = icmp sge i64 %t318, 0
  br i1 %t319, label %then_118, label %else_119
then_118:
  %t320 = call i32 @up_scope_enter()
  %t321 = load ptr, ptr %t180
  %t322 = load i64, ptr %t317
  %t323 = call ptr @up_str_slice(ptr %t321, i64 0, i64 %t322)
  %t324 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t323)
  %t325 = load ptr, ptr %t180
  %t326 = load i64, ptr %t317
  %t327 = load ptr, ptr %t180
  %t328 = call i64 @up_str_len(ptr %t327)
  %t329 = call ptr @up_str_slice(ptr %t325, i64 %t326, i64 %t328)
  %t330 = call ptr @up_str_concat(ptr %t324, ptr %t329)
  %t331 = load ptr, ptr %t180
  %t332 = call ptr @up_str_overwrite(ptr %t331, ptr %t330, i32 %t1, i1 0)
  store ptr %t332, ptr %t180
  call void @up_scope_exit(i32 %t320)
  br label %endif_120
else_119:
  %t333 = call i32 @up_scope_enter()
  %t334 = load ptr, ptr %t180
  call void @up_str_mark_shared(ptr %t334)
  %t335 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t334)
  %t336 = load ptr, ptr %t180
  %t337 = call ptr @up_str_overwrite(ptr %t336, ptr %t335, i32 %t1, i1 1)
  store ptr %t337, ptr %t180
  call void @up_scope_exit(i32 %t333)
  br label %endif_120
endif_120:
  call void @up_scope_exit(i32 %t314)
  br label %endif_117
endif_117:
  store ptr @.us_rt_str_core.30, ptr %t338
  %t339 = load i1, ptr %t174
  br i1 %t339, label %then_121, label %else_122
then_121:
  %t340 = load ptr, ptr %t338
  %t341 = call ptr @up_str_overwrite(ptr %t340, ptr @.us_rt_str_core.31, i32 %t1, i1 0)
  store ptr %t341, ptr %t338
  br label %endif_123
else_122:
  %t342 = load i64, ptr %t40
  %t343 = icmp eq i64 %t342, 43
  br i1 %t343, label %then_124, label %else_125
then_124:
  %t344 = load ptr, ptr %t338
  %t345 = call ptr @up_str_overwrite(ptr %t344, ptr @.us_rt_str_core.32, i32 %t1, i1 0)
  store ptr %t345, ptr %t338
  br label %endif_126
else_125:
  %t346 = load i64, ptr %t40
  %t347 = icmp eq i64 %t346, 32
  br i1 %t347, label %then_127, label %endif_129
then_127:
  %t348 = load ptr, ptr %t338
  %t349 = call ptr @up_str_overwrite(ptr %t348, ptr @.us_rt_str_core.33, i32 %t1, i1 0)
  store ptr %t349, ptr %t338
  br label %endif_129
endif_129:
  br label %endif_126
endif_126:
  br label %endif_123
endif_123:
  %t350 = load i1, ptr %t67
  br i1 %t350, label %then_130, label %endif_132
then_130:
  %t351 = call i32 @up_scope_enter()
  %t352 = load i64, ptr %t165
  %t353 = icmp eq i64 %t352, 98
  br i1 %t353, label %then_133, label %else_134
then_133:
  %t354 = call i32 @up_scope_enter()
  %t355 = load ptr, ptr %t338
  %t356 = call ptr @up_str_concat(ptr %t355, ptr @.us_rt_str_core.34)
  %t357 = load ptr, ptr %t338
  %t358 = call ptr @up_str_overwrite(ptr %t357, ptr %t356, i32 %t1, i1 0)
  store ptr %t358, ptr %t338
  call void @up_scope_exit(i32 %t354)
  br label %endif_135
else_134:
  %t359 = load i64, ptr %t165
  %t360 = icmp eq i64 %t359, 111
  br i1 %t360, label %then_136, label %else_137
then_136:
  %t361 = call i32 @up_scope_enter()
  %t362 = load ptr, ptr %t338
  %t363 = call ptr @up_str_concat(ptr %t362, ptr @.us_rt_str_core.35)
  %t364 = load ptr, ptr %t338
  %t365 = call ptr @up_str_overwrite(ptr %t364, ptr %t363, i32 %t1, i1 0)
  store ptr %t365, ptr %t338
  call void @up_scope_exit(i32 %t361)
  br label %endif_138
else_137:
  %t366 = load i64, ptr %t165
  %t367 = icmp eq i64 %t366, 120
  br i1 %t367, label %then_139, label %else_140
then_139:
  %t368 = call i32 @up_scope_enter()
  %t369 = load ptr, ptr %t338
  %t370 = call ptr @up_str_concat(ptr %t369, ptr @.us_rt_str_core.36)
  %t371 = load ptr, ptr %t338
  %t372 = call ptr @up_str_overwrite(ptr %t371, ptr %t370, i32 %t1, i1 0)
  store ptr %t372, ptr %t338
  call void @up_scope_exit(i32 %t368)
  br label %endif_141
else_140:
  %t373 = load i64, ptr %t165
  %t374 = icmp eq i64 %t373, 88
  br i1 %t374, label %then_142, label %endif_144
then_142:
  %t375 = call i32 @up_scope_enter()
  %t376 = load ptr, ptr %t338
  %t377 = call ptr @up_str_concat(ptr %t376, ptr @.us_rt_str_core.37)
  %t378 = load ptr, ptr %t338
  %t379 = call ptr @up_str_overwrite(ptr %t378, ptr %t377, i32 %t1, i1 0)
  store ptr %t379, ptr %t338
  call void @up_scope_exit(i32 %t375)
  br label %endif_144
endif_144:
  br label %endif_141
endif_141:
  br label %endif_138
endif_138:
  br label %endif_135
endif_135:
  call void @up_scope_exit(i32 %t351)
  br label %endif_132
endif_132:
  %t382 = load i1, ptr %t79
  store i1 %t382, ptr %t381
  br i1 %t382, label %srhs_145, label %send_146
srhs_145:
  %t383 = load i64, ptr %t19
  %t384 = icmp eq i64 %t383, 0
  store i1 %t384, ptr %t381
  br label %send_146
send_146:
  %t385 = load i1, ptr %t381
  store i1 %t385, ptr %t380
  br i1 %t385, label %srhs_147, label %send_148
srhs_147:
  %t386 = load i64, ptr %t91
  %t387 = load ptr, ptr %t338
  %t388 = call i64 @up_str_len(ptr %t387)
  %t389 = load ptr, ptr %t180
  %t390 = call i64 @up_str_len(ptr %t389)
  %t391 = add i64 %t388, %t390
  %t392 = icmp sgt i64 %t386, %t391
  store i1 %t392, ptr %t380
  br label %send_148
send_148:
  %t393 = load i1, ptr %t380
  br i1 %t393, label %then_149, label %endif_151
then_149:
  %t394 = call i32 @up_scope_enter()
  %t395 = load i64, ptr %t91
  %t396 = load ptr, ptr %t338
  %t397 = call i64 @up_str_len(ptr %t396)
  %t398 = sub i64 %t395, %t397
  %t399 = load ptr, ptr %t180
  %t400 = call i64 @up_str_len(ptr %t399)
  %t401 = sub i64 %t398, %t400
  store i64 %t401, ptr %t402
  %t403 = call i64 @up_strbuf_new()
  store i64 %t403, ptr %t404
  %t405 = load i64, ptr %t404
  %t406 = load ptr, ptr %t338
  %t407 = call i64 @up_strbuf_append(i64 %t405, ptr %t406)
  %t408 = load i64, ptr %t402
  store i64 0, ptr %t409
  br label %fcond_152
fcond_152:
  %t411 = load i64, ptr %t409
  %t412 = icmp slt i64 %t411, %t408
  br i1 %t412, label %fbody_153, label %fend_155
fbody_153:
  store i64 %t411, ptr %t410
  %t413 = load i64, ptr %t404
  %t414 = and i64 48, 255
  %t415 = trunc i64 %t414 to i8
  %t416 = call i64 @up_strbuf_append_byte(i64 %t413, i8 %t415)
  br label %fstep_154
fstep_154:
  %t417 = load i64, ptr %t409
  %t418 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t417, i64 1)
  %t419 = extractvalue {i64, i1} %t418, 0
  %t420 = extractvalue {i64, i1} %t418, 1
  store i64 %t419, ptr %t409
  br i1 %t420, label %fend_155, label %fcond_152
fend_155:
  %t421 = load i64, ptr %t404
  %t422 = load ptr, ptr %t180
  %t423 = call i64 @up_strbuf_append(i64 %t421, ptr %t422)
  %t424 = load i64, ptr %t404
  %t425 = call ptr @up_strbuf_str(i64 %t424)
  %t426 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t425, i32 %t426)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t425
endif_151:
  %t427 = load ptr, ptr %t338
  %t428 = load ptr, ptr %t180
  %t429 = call ptr @up_str_concat(ptr %t427, ptr %t428)
  store ptr %t429, ptr %t430
  %t431 = load i64, ptr %t19
  %t432 = icmp eq i64 %t431, 0
  br i1 %t432, label %then_156, label %endif_158
then_156:
  store i64 2, ptr %t19
  br label %endif_158
endif_158:
  %t433 = load ptr, ptr %t430
  store ptr null, ptr %t430
  %t434 = load i64, ptr %t18
  %t435 = load i64, ptr %t19
  %t436 = load i64, ptr %t91
  %t437 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t433, i64 %t434, i64 %t435, i64 %t436)
  %t438 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t437, i32 %t438)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t437
}

