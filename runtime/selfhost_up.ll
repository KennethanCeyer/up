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
@.us_rt_http_core.15 = private unnamed_addr constant [12 x i8] c"libssl.so.3\00", align 1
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
@.us_rt_http_core.30 = private unnamed_addr constant [2 x i8] c"@\00", align 1
@.us_rt_http_core.31 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.32 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.33 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.34 = private unnamed_addr constant [2 x i8] c"@\00", align 1
@.us_rt_http_core.35 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.36 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.37 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.38 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.39 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.40 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.41 = private unnamed_addr constant [18 x i8] c" HTTP/1.1\0D\0AHost: \00", align 1
@.us_rt_http_core.42 = private unnamed_addr constant [22 x i8] c"\0D\0AConnection: close\0D\0A\00", align 1
@.us_rt_http_core.43 = private unnamed_addr constant [5 x i8] c"host\00", align 1
@.us_rt_http_core.44 = private unnamed_addr constant [11 x i8] c"connection\00", align 1
@.us_rt_http_core.45 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.46 = private unnamed_addr constant [11 x i8] c"user-agent\00", align 1
@.us_rt_http_core.47 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.48 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.49 = private unnamed_addr constant [3 x i8] c": \00", align 1
@.us_rt_http_core.50 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.51 = private unnamed_addr constant [28 x i8] c"User-Agent: up-http/0.5.0\0D\0A\00", align 1
@.us_rt_http_core.52 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.53 = private unnamed_addr constant [4 x i8] c"PUT\00", align 1
@.us_rt_http_core.54 = private unnamed_addr constant [6 x i8] c"PATCH\00", align 1
@.us_rt_http_core.55 = private unnamed_addr constant [17 x i8] c"Content-Length: \00", align 1
@.us_rt_http_core.56 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.57 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.58 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.59 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.60 = private unnamed_addr constant [18 x i8] c"TLS_client_method\00", align 1
@.us_rt_http_core.61 = private unnamed_addr constant [12 x i8] c"SSL_CTX_new\00", align 1
@.us_rt_http_core.62 = private unnamed_addr constant [13 x i8] c"SSL_CTX_free\00", align 1
@.us_rt_http_core.63 = private unnamed_addr constant [33 x i8] c"SSL_CTX_set_default_verify_paths\00", align 1
@.us_rt_http_core.64 = private unnamed_addr constant [19 x i8] c"SSL_CTX_set_verify\00", align 1
@.us_rt_http_core.65 = private unnamed_addr constant [8 x i8] c"SSL_new\00", align 1
@.us_rt_http_core.66 = private unnamed_addr constant [9 x i8] c"SSL_free\00", align 1
@.us_rt_http_core.67 = private unnamed_addr constant [11 x i8] c"SSL_set_fd\00", align 1
@.us_rt_http_core.68 = private unnamed_addr constant [14 x i8] c"SSL_set1_host\00", align 1
@.us_rt_http_core.69 = private unnamed_addr constant [22 x i8] c"SSL_get_verify_result\00", align 1
@.us_rt_http_core.70 = private unnamed_addr constant [9 x i8] c"SSL_ctrl\00", align 1
@.us_rt_http_core.71 = private unnamed_addr constant [12 x i8] c"SSL_connect\00", align 1
@.us_rt_http_core.72 = private unnamed_addr constant [10 x i8] c"SSL_write\00", align 1
@.us_rt_http_core.73 = private unnamed_addr constant [9 x i8] c"SSL_read\00", align 1
@.us_rt_http_core.74 = private unnamed_addr constant [13 x i8] c"SSL_shutdown\00", align 1
@.us_rt_http_core.75 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.76 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.77 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.78 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.79 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.80 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.81 = private unnamed_addr constant [6 x i8] c"HTTP/\00", align 1
@.us_rt_http_core.82 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.83 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.84 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.85 = private unnamed_addr constant [19 x i8] c"transfer-encoding:\00", align 1
@.us_rt_http_core.86 = private unnamed_addr constant [8 x i8] c"chunked\00", align 1
@.us_rt_http_core.87 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.88 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.89 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.90 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.91 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.92 = private unnamed_addr constant [9 x i8] c"location\00", align 1
@.us_rt_http_core.93 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.94 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.95 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.96 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.97 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.98 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.99 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.100 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.101 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.102 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.103 = private unnamed_addr constant [14 x i8] c"authorization\00", align 1
@.us_rt_http_core.104 = private unnamed_addr constant [20 x i8] c"proxy-authorization\00", align 1
@.us_rt_http_core.105 = private unnamed_addr constant [7 x i8] c"cookie\00", align 1
@.us_rt_http_core.106 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.107 = private unnamed_addr constant [4 x i8] c"GET\00", align 1
@.us_rt_http_core.108 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.109 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.110 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.111 = private unnamed_addr constant [1 x i8] c"\00", align 1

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
  %t154 = alloca i64
  %t176 = alloca i1
  %t177 = alloca i1
  %t191 = alloca i1
  %t192 = alloca i1
  %t206 = alloca i64
  %t213 = alloca i64
  %t225 = alloca i64
  %t241 = alloca i1
  %t242 = alloca i1
  %t243 = alloca i1
  %t246 = alloca i64
  %t249 = alloca i64
  %t250 = alloca i64
  %t259 = alloca ptr
  %t262 = alloca ptr
  %t263 = alloca i1
  %t276 = alloca ptr
  %t277 = alloca i1
  %t278 = alloca i1
  %t279 = alloca i1
  %t319 = alloca i1
  %t320 = alloca i1
  %t326 = alloca i1
  %t327 = alloca i1
  %t328 = alloca i1
  %t363 = alloca i64
  %t365 = alloca i64
  %t366 = alloca i64
  %t372 = alloca i64
  %t385 = alloca i64
  %t403 = alloca i64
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
  %t448 = alloca i64
  %t451 = alloca i64
  %t454 = alloca i64
  %t457 = alloca i64
  %t458 = alloca i1
  %t459 = alloca i1
  %t460 = alloca i1
  %t461 = alloca i1
  %t462 = alloca i1
  %t463 = alloca i1
  %t464 = alloca i1
  %t465 = alloca i1
  %t466 = alloca i1
  %t467 = alloca i1
  %t509 = alloca i64
  %t514 = alloca i64
  %t549 = alloca i64
  %t571 = alloca i64
  %t586 = alloca i1
  %t587 = alloca i64
  %t594 = alloca i1
  %t595 = alloca i1
  %t607 = alloca i1
  %t612 = alloca i64
  %t615 = alloca i64
  %t616 = alloca i64
  %t631 = alloca i64
  %t638 = alloca i64
  %t641 = alloca i64
  %t649 = alloca i64
  %t662 = alloca i64
  %t688 = alloca i64
  %t691 = alloca i64
  %t701 = alloca ptr
  %t702 = alloca i64
  %t705 = alloca i64
  %t707 = alloca ptr
  %t726 = alloca i64
  %t737 = alloca ptr
  %t740 = alloca i64
  %t756 = alloca i64
  %t757 = alloca i1
  %t760 = alloca i64
  %t763 = alloca i64
  %t764 = alloca i64
  %t775 = alloca ptr
  %t776 = alloca i1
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
  %t118 = call i1 @up_str_contains(ptr %t117, ptr @.us_rt_http_core.30)
  br i1 %t118, label %then_32, label %endif_34
then_32:
  %t119 = call i32 @up_scope_enter()
  %t120 = call i64 @up_bytes_alloc(i64 0)
  %t121 = call i64 @up_http_res_make(i64 0, i64 %t120, ptr @.us_rt_http_core.31)
  %t122 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t121, i32 %t122)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t121
endif_34:
  %t123 = load ptr, ptr %t53
  %t124 = load i64, ptr %t110
  %t125 = call ptr @up_str_slice(ptr %t123, i64 1, i64 %t124)
  %t126 = load ptr, ptr %t102
  %t127 = call ptr @up_str_overwrite(ptr %t126, ptr %t125, i32 %t1, i1 0)
  store ptr %t127, ptr %t102
  %t128 = load i64, ptr %t110
  %t129 = add i64 %t128, 1
  %t130 = load ptr, ptr %t53
  %t131 = call i64 @up_str_len(ptr %t130)
  %t132 = icmp slt i64 %t129, %t131
  br i1 %t132, label %then_35, label %endif_37
then_35:
  %t133 = call i32 @up_scope_enter()
  %t134 = load ptr, ptr %t53
  %t135 = load i64, ptr %t110
  %t136 = add i64 %t135, 1
  %t137 = call i64 @up_str_byte_at_i64(ptr %t134, i64 %t136)
  %t138 = icmp eq i64 %t137, 58
  br i1 %t138, label %then_38, label %else_39
then_38:
  %t139 = call i32 @up_scope_enter()
  %t140 = load ptr, ptr %t53
  %t141 = load i64, ptr %t110
  %t142 = add i64 %t141, 2
  %t143 = load ptr, ptr %t53
  %t144 = call i64 @up_str_len(ptr %t143)
  %t145 = call ptr @up_str_slice(ptr %t140, i64 %t142, i64 %t144)
  %t146 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t145)
  store i64 %t146, ptr %t103
  call void @up_scope_exit(i32 %t139)
  br label %endif_40
else_39:
  %t147 = call i32 @up_scope_enter()
  %t148 = call i64 @up_bytes_alloc(i64 0)
  %t149 = call i64 @up_http_res_make(i64 0, i64 %t148, ptr @.us_rt_http_core.32)
  %t150 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t149, i32 %t150)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t149
endif_40:
  call void @up_scope_exit(i32 %t133)
  br label %endif_37
endif_37:
  call void @up_scope_exit(i32 %t107)
  br label %endif_28
else_27:
  %t151 = call i32 @up_scope_enter()
  %t152 = load ptr, ptr %t53
  %t153 = call i64 @up_str_index_of(ptr %t152, ptr @.us_rt_http_core.33)
  store i64 %t153, ptr %t154
  %t155 = load i64, ptr %t154
  %t156 = icmp sgt i64 %t155, 0
  br i1 %t156, label %then_41, label %endif_43
then_41:
  %t157 = call i32 @up_scope_enter()
  %t158 = load ptr, ptr %t53
  %t159 = call i1 @up_str_contains(ptr %t158, ptr @.us_rt_http_core.34)
  br i1 %t159, label %then_44, label %endif_46
then_44:
  %t160 = call i32 @up_scope_enter()
  %t161 = call i64 @up_bytes_alloc(i64 0)
  %t162 = call i64 @up_http_res_make(i64 0, i64 %t161, ptr @.us_rt_http_core.35)
  %t163 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t162, i32 %t163)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t162
endif_46:
  %t164 = load ptr, ptr %t53
  %t165 = load i64, ptr %t154
  %t166 = call ptr @up_str_slice(ptr %t164, i64 0, i64 %t165)
  %t167 = load ptr, ptr %t102
  %t168 = call ptr @up_str_overwrite(ptr %t167, ptr %t166, i32 %t1, i1 0)
  store ptr %t168, ptr %t102
  %t169 = load ptr, ptr %t53
  %t170 = load i64, ptr %t154
  %t171 = add i64 %t170, 1
  %t172 = load ptr, ptr %t53
  %t173 = call i64 @up_str_len(ptr %t172)
  %t174 = call ptr @up_str_slice(ptr %t169, i64 %t171, i64 %t173)
  %t175 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t174)
  store i64 %t175, ptr %t103
  call void @up_scope_exit(i32 %t157)
  br label %endif_43
endif_43:
  call void @up_scope_exit(i32 %t151)
  br label %endif_28
endif_28:
  %t178 = load ptr, ptr %t102
  %t180 = call i32 @up_str_cmp(ptr %t178, ptr @.us_rt_http_core.36)
  %t179 = icmp eq i32 %t180, 0
  store i1 %t179, ptr %t177
  br i1 %t179, label %send_48, label %srhs_47
srhs_47:
  %t181 = load i64, ptr %t103
  %t182 = icmp sle i64 %t181, 0
  store i1 %t182, ptr %t177
  br label %send_48
send_48:
  %t183 = load i1, ptr %t177
  store i1 %t183, ptr %t176
  br i1 %t183, label %send_50, label %srhs_49
srhs_49:
  %t184 = load i64, ptr %t103
  %t185 = icmp sgt i64 %t184, 65535
  store i1 %t185, ptr %t176
  br label %send_50
send_50:
  %t186 = load i1, ptr %t176
  br i1 %t186, label %then_51, label %endif_53
then_51:
  %t187 = call i32 @up_scope_enter()
  %t188 = call i64 @up_bytes_alloc(i64 0)
  %t189 = call i64 @up_http_res_make(i64 0, i64 %t188, ptr @.us_rt_http_core.37)
  %t190 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t189, i32 %t190)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t189
endif_53:
  %t193 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t193)
  %t194 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t193)
  store i1 %t194, ptr %t192
  br i1 %t194, label %send_55, label %srhs_54
srhs_54:
  %t195 = load ptr, ptr %t54
  call void @up_str_mark_shared(ptr %t195)
  %t196 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t195)
  store i1 %t196, ptr %t192
  br label %send_55
send_55:
  %t197 = load i1, ptr %t192
  store i1 %t197, ptr %t191
  br i1 %t197, label %send_57, label %srhs_56
srhs_56:
  %t198 = load ptr, ptr %t53
  call void @up_str_mark_shared(ptr %t198)
  %t199 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t198)
  store i1 %t199, ptr %t191
  br label %send_57
send_57:
  %t200 = load i1, ptr %t191
  br i1 %t200, label %then_58, label %endif_60
then_58:
  %t201 = call i32 @up_scope_enter()
  %t202 = call i64 @up_bytes_alloc(i64 0)
  %t203 = call i64 @up_http_res_make(i64 0, i64 %t202, ptr @.us_rt_http_core.38)
  %t204 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t203, i32 %t204)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t203
endif_60:
  %t205 = load i64, ptr %t6
  store i64 %t205, ptr %t206
  %t207 = load i64, ptr %t206
  %t208 = icmp sle i64 %t207, 0
  br i1 %t208, label %then_61, label %endif_63
then_61:
  store i64 30000, ptr %t206
  br label %endif_63
endif_63:
  %t209 = load ptr, ptr %t102
  %t210 = load i64, ptr %t103
  %t211 = load i64, ptr %t206
  %t212 = call i64 @up_net_connect_timeout(ptr %t209, i64 %t210, i64 %t211)
  store i64 %t212, ptr %t213
  %t214 = load i64, ptr %t213
  %t215 = icmp slt i64 %t214, 0
  br i1 %t215, label %then_64, label %endif_66
then_64:
  %t216 = call i32 @up_scope_enter()
  %t217 = call i64 @up_bytes_alloc(i64 0)
  %t218 = call i64 @up_http_res_make(i64 0, i64 %t217, ptr @.us_rt_http_core.39)
  %t219 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t218, i32 %t219)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t218
endif_66:
  %t220 = load i64, ptr %t213
  %t221 = load i64, ptr %t206
  %t222 = load i64, ptr %t206
  %t223 = call i1 @up_net_set_timeout(i64 %t220, i64 %t221, i64 %t222)
  %t224 = call i64 @up_strbuf_new()
  store i64 %t224, ptr %t225
  %t226 = load i64, ptr %t225
  %t227 = load ptr, ptr %t2
  %t228 = call i64 @up_strbuf_append(i64 %t226, ptr %t227)
  %t229 = load i64, ptr %t225
  %t230 = call i64 @up_strbuf_append(i64 %t229, ptr @.us_rt_http_core.40)
  %t231 = load i64, ptr %t225
  %t232 = load ptr, ptr %t54
  %t233 = call i64 @up_strbuf_append(i64 %t231, ptr %t232)
  %t234 = load i64, ptr %t225
  %t235 = call i64 @up_strbuf_append(i64 %t234, ptr @.us_rt_http_core.41)
  %t236 = load i64, ptr %t225
  %t237 = load ptr, ptr %t53
  %t238 = call i64 @up_strbuf_append(i64 %t236, ptr %t237)
  %t239 = load i64, ptr %t225
  %t240 = call i64 @up_strbuf_append(i64 %t239, ptr @.us_rt_http_core.42)
  store i1 false, ptr %t241
  store i1 false, ptr %t242
  store i1 false, ptr %t243
  %t244 = load i64, ptr %t4
  %t245 = call i64 @up_gmap_keys(i64 %t244, i64 8)
  store i64 %t245, ptr %t246
  %t247 = load i64, ptr %t246
  %t248 = call i64 @up_list_len(i64 %t247, i32 225, i32 1)
  store i64 0, ptr %t249
  br label %fcond_67
fcond_67:
  %t251 = load i64, ptr %t249
  %t252 = icmp slt i64 %t251, %t248
  br i1 %t252, label %fbody_68, label %fend_70
fbody_68:
  store i64 %t251, ptr %t250
  %t253 = call i32 @up_scope_enter()
  %t254 = load i64, ptr %t246
  %t255 = load i64, ptr %t250
  %t256 = call ptr @up_list_elem_ptr_8(i64 %t254, i64 %t255, i32 226, i32 1)
  %t257 = load i64, ptr %t256, !tbaa !20
  %t258 = inttoptr i64 %t257 to ptr
  call void @up_str_mark_shared(ptr %t258)
  call void @up_str_promote(ptr %t258, i32 %t253)
  store ptr %t258, ptr %t259
  %t260 = load ptr, ptr %t259
  %t261 = call ptr @up_str_to_lower(ptr %t260)
  call void @up_str_promote(ptr %t261, i32 %t253)
  store ptr %t261, ptr %t262
  %t264 = load ptr, ptr %t262
  %t266 = call i32 @up_str_cmp(ptr %t264, ptr @.us_rt_http_core.43)
  %t265 = icmp eq i32 %t266, 0
  store i1 %t265, ptr %t263
  br i1 %t265, label %send_72, label %srhs_71
srhs_71:
  %t267 = load ptr, ptr %t262
  %t269 = call i32 @up_str_cmp(ptr %t267, ptr @.us_rt_http_core.44)
  %t268 = icmp eq i32 %t269, 0
  store i1 %t268, ptr %t263
  br label %send_72
send_72:
  %t270 = load i1, ptr %t263
  br i1 %t270, label %then_73, label %endif_75
then_73:
  call void @up_scope_exit(i32 %t253)
  br label %fstep_69
endif_75:
  %t271 = load i64, ptr %t4
  %t272 = load ptr, ptr %t259
  %t273 = ptrtoint ptr %t272 to i64
  %t274 = call i64 @up_gmap_get(i64 %t271, i64 %t273)
  %t275 = inttoptr i64 %t274 to ptr
  call void @up_str_mark_shared(ptr %t275)
  call void @up_str_promote(ptr %t275, i32 %t253)
  store ptr %t275, ptr %t276
  %t280 = load ptr, ptr %t259
  %t281 = call i64 @up_str_len(ptr %t280)
  %t282 = icmp eq i64 %t281, 0
  store i1 %t282, ptr %t279
  br i1 %t282, label %send_77, label %srhs_76
srhs_76:
  %t283 = load ptr, ptr %t259
  call void @up_str_mark_shared(ptr %t283)
  %t284 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t283)
  store i1 %t284, ptr %t279
  br label %send_77
send_77:
  %t285 = load i1, ptr %t279
  store i1 %t285, ptr %t278
  br i1 %t285, label %send_79, label %srhs_78
srhs_78:
  %t286 = load ptr, ptr %t259
  %t287 = call i1 @up_str_contains(ptr %t286, ptr @.us_rt_http_core.45)
  store i1 %t287, ptr %t278
  br label %send_79
send_79:
  %t288 = load i1, ptr %t278
  store i1 %t288, ptr %t277
  br i1 %t288, label %send_81, label %srhs_80
srhs_80:
  %t289 = load ptr, ptr %t276
  call void @up_str_mark_shared(ptr %t289)
  %t290 = call i1 @up_rt_http_core_rtHttpHasCrlf(ptr %t289)
  store i1 %t290, ptr %t277
  br label %send_81
send_81:
  %t291 = load i1, ptr %t277
  br i1 %t291, label %then_82, label %endif_84
then_82:
  call void @up_scope_exit(i32 %t253)
  br label %fstep_69
endif_84:
  %t292 = load ptr, ptr %t262
  %t294 = call i32 @up_str_cmp(ptr %t292, ptr @.us_rt_http_core.46)
  %t293 = icmp eq i32 %t294, 0
  br i1 %t293, label %then_85, label %endif_87
then_85:
  store i1 true, ptr %t241
  br label %endif_87
endif_87:
  %t295 = load ptr, ptr %t262
  %t297 = call i32 @up_str_cmp(ptr %t295, ptr @.us_rt_http_core.47)
  %t296 = icmp eq i32 %t297, 0
  br i1 %t296, label %then_88, label %endif_90
then_88:
  store i1 true, ptr %t242
  br label %endif_90
endif_90:
  %t298 = load ptr, ptr %t262
  %t300 = call i32 @up_str_cmp(ptr %t298, ptr @.us_rt_http_core.48)
  %t299 = icmp eq i32 %t300, 0
  br i1 %t299, label %then_91, label %endif_93
then_91:
  store i1 true, ptr %t243
  br label %endif_93
endif_93:
  %t301 = load i64, ptr %t225
  %t302 = load ptr, ptr %t259
  %t303 = call i64 @up_strbuf_append(i64 %t301, ptr %t302)
  %t304 = load i64, ptr %t225
  %t305 = call i64 @up_strbuf_append(i64 %t304, ptr @.us_rt_http_core.49)
  %t306 = load i64, ptr %t225
  %t307 = load ptr, ptr %t276
  %t308 = call i64 @up_strbuf_append(i64 %t306, ptr %t307)
  %t309 = load i64, ptr %t225
  %t310 = call i64 @up_strbuf_append(i64 %t309, ptr @.us_rt_http_core.50)
  call void @up_scope_exit(i32 %t253)
  br label %fstep_69
fstep_69:
  %t311 = load i64, ptr %t249
  %t312 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t311, i64 1)
  %t313 = extractvalue {i64, i1} %t312, 0
  %t314 = extractvalue {i64, i1} %t312, 1
  store i64 %t313, ptr %t249
  br i1 %t314, label %fend_70, label %fcond_67
fend_70:
  %t315 = load i1, ptr %t241
  %t316 = xor i1 %t315, true
  br i1 %t316, label %then_94, label %endif_96
then_94:
  %t317 = load i64, ptr %t225
  %t318 = call i64 @up_strbuf_append(i64 %t317, ptr @.us_rt_http_core.51)
  br label %endif_96
endif_96:
  %t321 = load i1, ptr %t242
  %t322 = xor i1 %t321, true
  store i1 %t322, ptr %t320
  br i1 %t322, label %srhs_97, label %send_98
srhs_97:
  %t323 = load i1, ptr %t243
  %t324 = xor i1 %t323, true
  store i1 %t324, ptr %t320
  br label %send_98
send_98:
  %t325 = load i1, ptr %t320
  store i1 %t325, ptr %t319
  br i1 %t325, label %srhs_99, label %send_100
srhs_99:
  %t329 = load ptr, ptr %t5
  %t330 = call i64 @up_str_len(ptr %t329)
  %t331 = icmp sgt i64 %t330, 0
  store i1 %t331, ptr %t328
  br i1 %t331, label %send_102, label %srhs_101
srhs_101:
  %t332 = load ptr, ptr %t2
  %t334 = call i32 @up_str_cmp(ptr %t332, ptr @.us_rt_http_core.52)
  %t333 = icmp eq i32 %t334, 0
  store i1 %t333, ptr %t328
  br label %send_102
send_102:
  %t335 = load i1, ptr %t328
  store i1 %t335, ptr %t327
  br i1 %t335, label %send_104, label %srhs_103
srhs_103:
  %t336 = load ptr, ptr %t2
  %t338 = call i32 @up_str_cmp(ptr %t336, ptr @.us_rt_http_core.53)
  %t337 = icmp eq i32 %t338, 0
  store i1 %t337, ptr %t327
  br label %send_104
send_104:
  %t339 = load i1, ptr %t327
  store i1 %t339, ptr %t326
  br i1 %t339, label %send_106, label %srhs_105
srhs_105:
  %t340 = load ptr, ptr %t2
  %t342 = call i32 @up_str_cmp(ptr %t340, ptr @.us_rt_http_core.54)
  %t341 = icmp eq i32 %t342, 0
  store i1 %t341, ptr %t326
  br label %send_106
send_106:
  %t343 = load i1, ptr %t326
  store i1 %t343, ptr %t319
  br label %send_100
send_100:
  %t344 = load i1, ptr %t319
  br i1 %t344, label %then_107, label %endif_109
then_107:
  %t345 = call i32 @up_scope_enter()
  %t346 = load i64, ptr %t225
  %t347 = call i64 @up_strbuf_append(i64 %t346, ptr @.us_rt_http_core.55)
  %t348 = load i64, ptr %t225
  %t349 = load ptr, ptr %t5
  %t350 = call i64 @up_str_len(ptr %t349)
  %t351 = call ptr @up_int_to_str(i64 %t350)
  %t352 = call i64 @up_strbuf_append(i64 %t348, ptr %t351)
  %t353 = load i64, ptr %t225
  %t354 = call i64 @up_strbuf_append(i64 %t353, ptr @.us_rt_http_core.56)
  call void @up_scope_exit(i32 %t345)
  br label %endif_109
endif_109:
  %t355 = load i64, ptr %t225
  %t356 = call i64 @up_strbuf_append(i64 %t355, ptr @.us_rt_http_core.57)
  %t357 = load i64, ptr %t225
  %t358 = load ptr, ptr %t5
  %t359 = call i64 @up_strbuf_append(i64 %t357, ptr %t358)
  %t360 = load i64, ptr %t225
  %t361 = call ptr @up_strbuf_str(i64 %t360)
  %t362 = call i64 @up_bytes_from_str(ptr %t361)
  call void @up_mark_shared(i64 %t362)
  call void @up_promote(i64 %t362, i32 %t1)
  store i64 %t362, ptr %t363
  %t364 = call i64 @up_bytebuf_new(i64 4096)
  store i64 %t364, ptr %t365
  store i64 67108864, ptr %t366
  %t367 = load i1, ptr %t7
  %t368 = xor i1 %t367, true
  br i1 %t368, label %then_110, label %else_111
then_110:
  %t369 = load i64, ptr %t213
  %t370 = load i64, ptr %t363
  %t371 = call i64 @up_net_write_bytes_fd(i64 %t369, i64 %t370)
  store i64 %t371, ptr %t372
  %t373 = load i64, ptr %t372
  %t374 = load i64, ptr %t363
  %t375 = call i64 @up_bytes_len(i64 %t374)
  %t376 = icmp slt i64 %t373, %t375
  br i1 %t376, label %then_113, label %endif_115
then_113:
  %t377 = call i32 @up_scope_enter()
  %t378 = load i64, ptr %t213
  %t379 = call i64 @up_net_close_fd(i64 %t378)
  %t380 = call i64 @up_bytes_alloc(i64 0)
  %t381 = call i64 @up_http_res_make(i64 0, i64 %t380, ptr @.us_rt_http_core.58)
  %t382 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t381, i32 %t382)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t381
endif_115:
  br label %wcond_116
wcond_116:
  br i1 true, label %wbody_117, label %wend_118
wbody_117:
  %t383 = load i64, ptr %t213
  %t384 = call i64 @up_net_read_bytes_fd(i64 %t383, i64 16384)
  call void @up_mark_shared(i64 %t384)
  call void @up_promote(i64 %t384, i32 %t1)
  store i64 %t384, ptr %t385
  %t386 = load i64, ptr %t385
  %t387 = call i64 @up_bytes_len(i64 %t386)
  %t388 = icmp sle i64 %t387, 0
  br i1 %t388, label %then_119, label %endif_121
then_119:
  br label %wend_118
endif_121:
  %t389 = load i64, ptr %t365
  %t390 = call i64 @up_bytebuf_len(i64 %t389)
  %t391 = load i64, ptr %t385
  %t392 = call i64 @up_bytes_len(i64 %t391)
  %t393 = add i64 %t390, %t392
  %t394 = load i64, ptr %t366
  %t395 = icmp sgt i64 %t393, %t394
  br i1 %t395, label %then_122, label %endif_124
then_122:
  br label %wend_118
endif_124:
  %t396 = load i64, ptr %t365
  %t397 = load i64, ptr %t385
  %t398 = call i64 @up_bytebuf_push_bytes(i64 %t396, i64 %t397)
  br label %wcond_116
wend_118:
  %t399 = load i64, ptr %t213
  %t400 = call i64 @up_net_close_fd(i64 %t399)
  br label %endif_112
else_111:
  %t401 = call i32 @up_scope_enter()
  %t402 = call i64 @up_rt_http_core_rtHttpOpenSsl()
  store i64 %t402, ptr %t403
  %t404 = load i64, ptr %t403
  %t405 = call i1 @up_dynlib_is_valid(i64 %t404)
  %t406 = xor i1 %t405, true
  br i1 %t406, label %then_125, label %endif_127
then_125:
  %t407 = call i32 @up_scope_enter()
  %t408 = load i64, ptr %t213
  %t409 = call i64 @up_net_close_fd(i64 %t408)
  %t410 = call i64 @up_bytes_alloc(i64 0)
  %t411 = call i64 @up_http_res_make(i64 0, i64 %t410, ptr @.us_rt_http_core.59)
  %t412 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t411, i32 %t412)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t411
endif_127:
  %t413 = load i64, ptr %t403
  %t414 = call i64 @up_dynlib_sym(i64 %t413, ptr @.us_rt_http_core.60)
  store i64 %t414, ptr %t415
  %t416 = load i64, ptr %t403
  %t417 = call i64 @up_dynlib_sym(i64 %t416, ptr @.us_rt_http_core.61)
  store i64 %t417, ptr %t418
  %t419 = load i64, ptr %t403
  %t420 = call i64 @up_dynlib_sym(i64 %t419, ptr @.us_rt_http_core.62)
  store i64 %t420, ptr %t421
  %t422 = load i64, ptr %t403
  %t423 = call i64 @up_dynlib_sym(i64 %t422, ptr @.us_rt_http_core.63)
  store i64 %t423, ptr %t424
  %t425 = load i64, ptr %t403
  %t426 = call i64 @up_dynlib_sym(i64 %t425, ptr @.us_rt_http_core.64)
  store i64 %t426, ptr %t427
  %t428 = load i64, ptr %t403
  %t429 = call i64 @up_dynlib_sym(i64 %t428, ptr @.us_rt_http_core.65)
  store i64 %t429, ptr %t430
  %t431 = load i64, ptr %t403
  %t432 = call i64 @up_dynlib_sym(i64 %t431, ptr @.us_rt_http_core.66)
  store i64 %t432, ptr %t433
  %t434 = load i64, ptr %t403
  %t435 = call i64 @up_dynlib_sym(i64 %t434, ptr @.us_rt_http_core.67)
  store i64 %t435, ptr %t436
  %t437 = load i64, ptr %t403
  %t438 = call i64 @up_dynlib_sym(i64 %t437, ptr @.us_rt_http_core.68)
  store i64 %t438, ptr %t439
  %t440 = load i64, ptr %t403
  %t441 = call i64 @up_dynlib_sym(i64 %t440, ptr @.us_rt_http_core.69)
  store i64 %t441, ptr %t442
  %t443 = load i64, ptr %t403
  %t444 = call i64 @up_dynlib_sym(i64 %t443, ptr @.us_rt_http_core.70)
  store i64 %t444, ptr %t445
  %t446 = load i64, ptr %t403
  %t447 = call i64 @up_dynlib_sym(i64 %t446, ptr @.us_rt_http_core.71)
  store i64 %t447, ptr %t448
  %t449 = load i64, ptr %t403
  %t450 = call i64 @up_dynlib_sym(i64 %t449, ptr @.us_rt_http_core.72)
  store i64 %t450, ptr %t451
  %t452 = load i64, ptr %t403
  %t453 = call i64 @up_dynlib_sym(i64 %t452, ptr @.us_rt_http_core.73)
  store i64 %t453, ptr %t454
  %t455 = load i64, ptr %t403
  %t456 = call i64 @up_dynlib_sym(i64 %t455, ptr @.us_rt_http_core.74)
  store i64 %t456, ptr %t457
  %t468 = load i64, ptr %t415
  %t469 = icmp eq i64 %t468, 0
  store i1 %t469, ptr %t467
  br i1 %t469, label %send_129, label %srhs_128
srhs_128:
  %t470 = load i64, ptr %t418
  %t471 = icmp eq i64 %t470, 0
  store i1 %t471, ptr %t467
  br label %send_129
send_129:
  %t472 = load i1, ptr %t467
  store i1 %t472, ptr %t466
  br i1 %t472, label %send_131, label %srhs_130
srhs_130:
  %t473 = load i64, ptr %t424
  %t474 = icmp eq i64 %t473, 0
  store i1 %t474, ptr %t466
  br label %send_131
send_131:
  %t475 = load i1, ptr %t466
  store i1 %t475, ptr %t465
  br i1 %t475, label %send_133, label %srhs_132
srhs_132:
  %t476 = load i64, ptr %t427
  %t477 = icmp eq i64 %t476, 0
  store i1 %t477, ptr %t465
  br label %send_133
send_133:
  %t478 = load i1, ptr %t465
  store i1 %t478, ptr %t464
  br i1 %t478, label %send_135, label %srhs_134
srhs_134:
  %t479 = load i64, ptr %t430
  %t480 = icmp eq i64 %t479, 0
  store i1 %t480, ptr %t464
  br label %send_135
send_135:
  %t481 = load i1, ptr %t464
  store i1 %t481, ptr %t463
  br i1 %t481, label %send_137, label %srhs_136
srhs_136:
  %t482 = load i64, ptr %t436
  %t483 = icmp eq i64 %t482, 0
  store i1 %t483, ptr %t463
  br label %send_137
send_137:
  %t484 = load i1, ptr %t463
  store i1 %t484, ptr %t462
  br i1 %t484, label %send_139, label %srhs_138
srhs_138:
  %t485 = load i64, ptr %t439
  %t486 = icmp eq i64 %t485, 0
  store i1 %t486, ptr %t462
  br label %send_139
send_139:
  %t487 = load i1, ptr %t462
  store i1 %t487, ptr %t461
  br i1 %t487, label %send_141, label %srhs_140
srhs_140:
  %t488 = load i64, ptr %t442
  %t489 = icmp eq i64 %t488, 0
  store i1 %t489, ptr %t461
  br label %send_141
send_141:
  %t490 = load i1, ptr %t461
  store i1 %t490, ptr %t460
  br i1 %t490, label %send_143, label %srhs_142
srhs_142:
  %t491 = load i64, ptr %t448
  %t492 = icmp eq i64 %t491, 0
  store i1 %t492, ptr %t460
  br label %send_143
send_143:
  %t493 = load i1, ptr %t460
  store i1 %t493, ptr %t459
  br i1 %t493, label %send_145, label %srhs_144
srhs_144:
  %t494 = load i64, ptr %t451
  %t495 = icmp eq i64 %t494, 0
  store i1 %t495, ptr %t459
  br label %send_145
send_145:
  %t496 = load i1, ptr %t459
  store i1 %t496, ptr %t458
  br i1 %t496, label %send_147, label %srhs_146
srhs_146:
  %t497 = load i64, ptr %t454
  %t498 = icmp eq i64 %t497, 0
  store i1 %t498, ptr %t458
  br label %send_147
send_147:
  %t499 = load i1, ptr %t458
  br i1 %t499, label %then_148, label %endif_150
then_148:
  %t500 = call i32 @up_scope_enter()
  %t501 = load i64, ptr %t213
  %t502 = call i64 @up_net_close_fd(i64 %t501)
  %t503 = call i64 @up_bytes_alloc(i64 0)
  %t504 = call i64 @up_http_res_make(i64 0, i64 %t503, ptr @.us_rt_http_core.75)
  %t505 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t504, i32 %t505)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t504
endif_150:
  %t506 = load i64, ptr %t403
  %t507 = load i64, ptr %t415
  %t508 = call i64 @up_dynlib_call0(i64 %t506, i64 %t507)
  store i64 %t508, ptr %t509
  %t510 = load i64, ptr %t403
  %t511 = load i64, ptr %t418
  %t512 = load i64, ptr %t509
  %t513 = call i64 @up_dynlib_call1(i64 %t510, i64 %t511, i64 %t512)
  store i64 %t513, ptr %t514
  %t515 = load i64, ptr %t514
  %t516 = icmp eq i64 %t515, 0
  br i1 %t516, label %then_151, label %endif_153
then_151:
  %t517 = call i32 @up_scope_enter()
  %t518 = load i64, ptr %t213
  %t519 = call i64 @up_net_close_fd(i64 %t518)
  %t520 = call i64 @up_bytes_alloc(i64 0)
  %t521 = call i64 @up_http_res_make(i64 0, i64 %t520, ptr @.us_rt_http_core.76)
  %t522 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t521, i32 %t522)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t521
endif_153:
  %t523 = load i64, ptr %t403
  %t524 = load i64, ptr %t424
  %t525 = load i64, ptr %t514
  %t526 = call i64 @up_dynlib_call1(i64 %t523, i64 %t524, i64 %t525)
  %t527 = call i64 @up_rt_http_core_rtSextI32(i64 %t526)
  %t528 = icmp ne i64 %t527, 1
  br i1 %t528, label %then_154, label %endif_156
then_154:
  %t529 = call i32 @up_scope_enter()
  %t530 = load i64, ptr %t421
  %t531 = icmp ne i64 %t530, 0
  br i1 %t531, label %then_157, label %endif_159
then_157:
  %t532 = load i64, ptr %t403
  %t533 = load i64, ptr %t421
  %t534 = load i64, ptr %t514
  %t535 = call i64 @up_dynlib_call1(i64 %t532, i64 %t533, i64 %t534)
  br label %endif_159
endif_159:
  %t536 = load i64, ptr %t213
  %t537 = call i64 @up_net_close_fd(i64 %t536)
  %t538 = call i64 @up_bytes_alloc(i64 0)
  %t539 = call i64 @up_http_res_make(i64 0, i64 %t538, ptr @.us_rt_http_core.77)
  %t540 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t539, i32 %t540)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t539
endif_156:
  %t541 = load i64, ptr %t403
  %t542 = load i64, ptr %t427
  %t543 = load i64, ptr %t514
  %t544 = call i64 @up_dynlib_call3(i64 %t541, i64 %t542, i64 %t543, i64 1, i64 0)
  %t545 = load i64, ptr %t403
  %t546 = load i64, ptr %t430
  %t547 = load i64, ptr %t514
  %t548 = call i64 @up_dynlib_call1(i64 %t545, i64 %t546, i64 %t547)
  store i64 %t548, ptr %t549
  %t550 = load i64, ptr %t549
  %t551 = icmp eq i64 %t550, 0
  br i1 %t551, label %then_160, label %endif_162
then_160:
  %t552 = call i32 @up_scope_enter()
  %t553 = load i64, ptr %t421
  %t554 = icmp ne i64 %t553, 0
  br i1 %t554, label %then_163, label %endif_165
then_163:
  %t555 = load i64, ptr %t403
  %t556 = load i64, ptr %t421
  %t557 = load i64, ptr %t514
  %t558 = call i64 @up_dynlib_call1(i64 %t555, i64 %t556, i64 %t557)
  br label %endif_165
endif_165:
  %t559 = load i64, ptr %t213
  %t560 = call i64 @up_net_close_fd(i64 %t559)
  %t561 = call i64 @up_bytes_alloc(i64 0)
  %t562 = call i64 @up_http_res_make(i64 0, i64 %t561, ptr @.us_rt_http_core.78)
  %t563 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t562, i32 %t563)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t562
endif_162:
  %t564 = load i64, ptr %t403
  %t565 = load i64, ptr %t436
  %t566 = load i64, ptr %t549
  %t567 = load i64, ptr %t213
  %t568 = call i64 @up_dynlib_call2(i64 %t564, i64 %t565, i64 %t566, i64 %t567)
  %t569 = load ptr, ptr %t102
  %t570 = ptrtoint ptr %t569 to i64
  store i64 %t570, ptr %t571
  %t572 = load i64, ptr %t445
  %t573 = icmp ne i64 %t572, 0
  br i1 %t573, label %then_166, label %endif_168
then_166:
  %t574 = load i64, ptr %t403
  %t575 = load i64, ptr %t445
  %t576 = load i64, ptr %t549
  %t577 = load i64, ptr %t571
  %t578 = call i64 @up_dynlib_call4(i64 %t574, i64 %t575, i64 %t576, i64 55, i64 0, i64 %t577)
  br label %endif_168
endif_168:
  %t579 = load i64, ptr %t403
  %t580 = load i64, ptr %t439
  %t581 = load i64, ptr %t549
  %t582 = load i64, ptr %t571
  %t583 = call i64 @up_dynlib_call2(i64 %t579, i64 %t580, i64 %t581, i64 %t582)
  %t584 = call i64 @up_rt_http_core_rtSextI32(i64 %t583)
  %t585 = icmp eq i64 %t584, 1
  store i1 %t585, ptr %t586
  store i64 0, ptr %t587
  %t588 = load i1, ptr %t586
  br i1 %t588, label %then_169, label %endif_171
then_169:
  %t589 = load i64, ptr %t403
  %t590 = load i64, ptr %t448
  %t591 = load i64, ptr %t549
  %t592 = call i64 @up_dynlib_call1(i64 %t589, i64 %t590, i64 %t591)
  %t593 = call i64 @up_rt_http_core_rtSextI32(i64 %t592)
  store i64 %t593, ptr %t587
  br label %endif_171
endif_171:
  %t596 = load i1, ptr %t586
  store i1 %t596, ptr %t595
  br i1 %t596, label %srhs_172, label %send_173
srhs_172:
  %t597 = load i64, ptr %t587
  %t598 = icmp eq i64 %t597, 1
  store i1 %t598, ptr %t595
  br label %send_173
send_173:
  %t599 = load i1, ptr %t595
  store i1 %t599, ptr %t594
  br i1 %t599, label %srhs_174, label %send_175
srhs_174:
  %t600 = load i64, ptr %t403
  %t601 = load i64, ptr %t442
  %t602 = load i64, ptr %t549
  %t603 = call i64 @up_dynlib_call1(i64 %t600, i64 %t601, i64 %t602)
  %t604 = call i64 @up_rt_http_core_rtSextI32(i64 %t603)
  %t605 = icmp eq i64 %t604, 0
  store i1 %t605, ptr %t594
  br label %send_175
send_175:
  %t606 = load i1, ptr %t594
  store i1 %t606, ptr %t607
  %t608 = load i1, ptr %t607
  br i1 %t608, label %then_176, label %endif_178
then_176:
  %t609 = call i32 @up_scope_enter()
  %t610 = load i64, ptr %t363
  %t611 = call i64 @up_c_bytes_ptr(i64 %t610)
  store i64 %t611, ptr %t612
  %t613 = load i64, ptr %t363
  %t614 = call i64 @up_bytes_len(i64 %t613)
  store i64 %t614, ptr %t615
  store i64 0, ptr %t616
  br label %wcond_179
wcond_179:
  %t617 = load i64, ptr %t616
  %t618 = load i64, ptr %t615
  %t619 = icmp slt i64 %t617, %t618
  br i1 %t619, label %wbody_180, label %wend_181
wbody_180:
  %t620 = load i64, ptr %t403
  %t621 = load i64, ptr %t451
  %t622 = load i64, ptr %t549
  %t623 = load i64, ptr %t612
  %t624 = load i64, ptr %t616
  %t625 = add i64 %t623, %t624
  %t626 = load i64, ptr %t615
  %t627 = load i64, ptr %t616
  %t628 = sub i64 %t626, %t627
  %t629 = call i64 @up_dynlib_call3(i64 %t620, i64 %t621, i64 %t622, i64 %t625, i64 %t628)
  %t630 = call i64 @up_rt_http_core_rtSextI32(i64 %t629)
  store i64 %t630, ptr %t631
  %t632 = load i64, ptr %t631
  %t633 = icmp sle i64 %t632, 0
  br i1 %t633, label %then_182, label %endif_184
then_182:
  br label %wend_181
endif_184:
  %t634 = load i64, ptr %t631
  %t635 = load i64, ptr %t616
  %t636 = add i64 %t635, %t634
  store i64 %t636, ptr %t616
  br label %wcond_179
wend_181:
  %t637 = call i64 @up_bytes_alloc(i64 16384)
  call void @up_mark_shared(i64 %t637)
  call void @up_promote(i64 %t637, i32 %t609)
  store i64 %t637, ptr %t638
  %t639 = load i64, ptr %t638
  %t640 = call i64 @up_c_bytes_ptr(i64 %t639)
  store i64 %t640, ptr %t641
  br label %wcond_185
wcond_185:
  br i1 true, label %wbody_186, label %wend_187
wbody_186:
  %t642 = call i32 @up_scope_enter()
  %t643 = load i64, ptr %t403
  %t644 = load i64, ptr %t454
  %t645 = load i64, ptr %t549
  %t646 = load i64, ptr %t641
  %t647 = call i64 @up_dynlib_call3(i64 %t643, i64 %t644, i64 %t645, i64 %t646, i64 16384)
  %t648 = call i64 @up_rt_http_core_rtSextI32(i64 %t647)
  store i64 %t648, ptr %t649
  %t650 = load i64, ptr %t649
  %t651 = icmp sle i64 %t650, 0
  br i1 %t651, label %then_188, label %endif_190
then_188:
  call void @up_scope_exit(i32 %t642)
  br label %wend_187
endif_190:
  %t652 = load i64, ptr %t365
  %t653 = call i64 @up_bytebuf_len(i64 %t652)
  %t654 = load i64, ptr %t649
  %t655 = add i64 %t653, %t654
  %t656 = load i64, ptr %t366
  %t657 = icmp sgt i64 %t655, %t656
  br i1 %t657, label %then_191, label %endif_193
then_191:
  call void @up_scope_exit(i32 %t642)
  br label %wend_187
endif_193:
  %t658 = call i32 @up_scope_enter()
  %t659 = load i64, ptr %t638
  %t660 = load i64, ptr %t649
  %t661 = call i64 @up_bytes_slice(i64 %t659, i64 0, i64 %t660)
  store i64 %t661, ptr %t662
  %t663 = load i64, ptr %t365
  %t664 = load i64, ptr %t662
  %t665 = call i64 @up_bytebuf_push_bytes(i64 %t663, i64 %t664)
  call void @up_scope_exit(i32 %t658)
  call void @up_scope_exit(i32 %t642)
  br label %wcond_185
wend_187:
  %t666 = load i64, ptr %t457
  %t667 = icmp ne i64 %t666, 0
  br i1 %t667, label %then_194, label %endif_196
then_194:
  %t668 = load i64, ptr %t403
  %t669 = load i64, ptr %t457
  %t670 = load i64, ptr %t549
  %t671 = call i64 @up_dynlib_call1(i64 %t668, i64 %t669, i64 %t670)
  br label %endif_196
endif_196:
  call void @up_scope_exit(i32 %t609)
  br label %endif_178
endif_178:
  %t672 = load i64, ptr %t433
  %t673 = icmp ne i64 %t672, 0
  br i1 %t673, label %then_197, label %endif_199
then_197:
  %t674 = load i64, ptr %t403
  %t675 = load i64, ptr %t433
  %t676 = load i64, ptr %t549
  %t677 = call i64 @up_dynlib_call1(i64 %t674, i64 %t675, i64 %t676)
  br label %endif_199
endif_199:
  %t678 = load i64, ptr %t421
  %t679 = icmp ne i64 %t678, 0
  br i1 %t679, label %then_200, label %endif_202
then_200:
  %t680 = load i64, ptr %t403
  %t681 = load i64, ptr %t421
  %t682 = load i64, ptr %t514
  %t683 = call i64 @up_dynlib_call1(i64 %t680, i64 %t681, i64 %t682)
  br label %endif_202
endif_202:
  %t684 = load i64, ptr %t213
  %t685 = call i64 @up_net_close_fd(i64 %t684)
  call void @up_scope_exit(i32 %t401)
  br label %endif_112
endif_112:
  %t686 = load i64, ptr %t365
  %t687 = call i64 @up_bytebuf_to_bytes(i64 %t686)
  call void @up_mark_shared(i64 %t687)
  call void @up_promote(i64 %t687, i32 %t1)
  store i64 %t687, ptr %t688
  %t689 = load i64, ptr %t688
  %t690 = call i64 @up_rt_http_core_rtHttpFindHeaderEnd(i64 %t689)
  store i64 %t690, ptr %t691
  %t692 = load i64, ptr %t691
  %t693 = icmp slt i64 %t692, 0
  br i1 %t693, label %then_203, label %endif_205
then_203:
  %t694 = load i64, ptr %t688
  %t695 = call i64 @up_http_res_make(i64 0, i64 %t694, ptr @.us_rt_http_core.79)
  %t696 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t695, i32 %t696)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t695
endif_205:
  %t697 = load i64, ptr %t688
  %t698 = load i64, ptr %t691
  %t699 = call i64 @up_bytes_slice(i64 %t697, i64 0, i64 %t698)
  %t700 = call ptr @up_bytes_to_str(i64 %t699)
  store ptr %t700, ptr %t701
  store i64 0, ptr %t702
  %t703 = load ptr, ptr %t701
  %t704 = call i64 @up_str_index_of(ptr %t703, ptr @.us_rt_http_core.80)
  store i64 %t704, ptr %t705
  %t706 = load ptr, ptr %t701
  call void @up_str_mark_shared(ptr %t706)
  call void @up_str_promote(ptr %t706, i32 %t1)
  store ptr %t706, ptr %t707
  %t708 = load i64, ptr %t705
  %t709 = icmp sge i64 %t708, 0
  br i1 %t709, label %then_206, label %endif_208
then_206:
  %t710 = call i32 @up_scope_enter()
  %t711 = load ptr, ptr %t701
  %t712 = load i64, ptr %t705
  %t713 = call ptr @up_str_slice(ptr %t711, i64 0, i64 %t712)
  %t714 = call ptr @up_str_trim(ptr %t713)
  %t715 = load ptr, ptr %t707
  %t716 = call ptr @up_str_overwrite(ptr %t715, ptr %t714, i32 %t1, i1 0)
  store ptr %t716, ptr %t707
  call void @up_scope_exit(i32 %t710)
  br label %endif_208
endif_208:
  %t717 = load ptr, ptr %t707
  %t718 = call i1 @up_str_starts_with(ptr %t717, ptr @.us_rt_http_core.81)
  %t719 = xor i1 %t718, true
  br i1 %t719, label %then_209, label %endif_211
then_209:
  %t720 = load i64, ptr %t688
  %t721 = load ptr, ptr %t701
  %t722 = call i64 @up_http_res_make(i64 0, i64 %t720, ptr %t721)
  %t723 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t722, i32 %t723)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t722
endif_211:
  %t724 = load ptr, ptr %t707
  %t725 = call i64 @up_str_index_of(ptr %t724, ptr @.us_rt_http_core.82)
  store i64 %t725, ptr %t726
  %t727 = load i64, ptr %t726
  %t728 = icmp sge i64 %t727, 0
  br i1 %t728, label %then_212, label %endif_214
then_212:
  %t729 = call i32 @up_scope_enter()
  %t730 = load ptr, ptr %t707
  %t731 = load i64, ptr %t726
  %t732 = add i64 %t731, 1
  %t733 = load ptr, ptr %t707
  %t734 = call i64 @up_str_len(ptr %t733)
  %t735 = call ptr @up_str_slice(ptr %t730, i64 %t732, i64 %t734)
  %t736 = call ptr @up_str_trim(ptr %t735)
  call void @up_str_promote(ptr %t736, i32 %t729)
  store ptr %t736, ptr %t737
  %t738 = load ptr, ptr %t737
  %t739 = call i64 @up_str_index_of(ptr %t738, ptr @.us_rt_http_core.83)
  store i64 %t739, ptr %t740
  %t741 = load i64, ptr %t740
  %t742 = icmp sgt i64 %t741, 0
  br i1 %t742, label %then_215, label %else_216
then_215:
  %t743 = call i32 @up_scope_enter()
  %t744 = load ptr, ptr %t737
  %t745 = load i64, ptr %t740
  %t746 = call ptr @up_str_slice(ptr %t744, i64 0, i64 %t745)
  %t747 = call i64 @up_str_to_int(ptr %t746)
  store i64 %t747, ptr %t702
  call void @up_scope_exit(i32 %t743)
  br label %endif_217
else_216:
  %t748 = load ptr, ptr %t737
  %t749 = call i64 @up_str_to_int(ptr %t748)
  store i64 %t749, ptr %t702
  br label %endif_217
endif_217:
  call void @up_scope_exit(i32 %t729)
  br label %endif_214
endif_214:
  %t750 = load i64, ptr %t688
  %t751 = load i64, ptr %t691
  %t752 = add i64 %t751, 4
  %t753 = load i64, ptr %t688
  %t754 = call i64 @up_bytes_len(i64 %t753)
  %t755 = call i64 @up_bytes_slice(i64 %t750, i64 %t752, i64 %t754)
  store i64 %t755, ptr %t756
  store i1 false, ptr %t757
  %t758 = load ptr, ptr %t701
  %t759 = call i64 @up_str_split(ptr %t758, ptr @.us_rt_http_core.84)
  store i64 %t759, ptr %t760
  %t761 = load i64, ptr %t760
  %t762 = call i64 @up_list_len(i64 %t761, i32 368, i32 1)
  store i64 0, ptr %t763
  br label %fcond_218
fcond_218:
  %t765 = load i64, ptr %t763
  %t766 = icmp slt i64 %t765, %t762
  br i1 %t766, label %fbody_219, label %fend_221
fbody_219:
  store i64 %t765, ptr %t764
  %t767 = call i32 @up_scope_enter()
  %t768 = load i64, ptr %t760
  %t769 = load i64, ptr %t764
  %t770 = call ptr @up_list_elem_ptr_8(i64 %t768, i64 %t769, i32 369, i32 1)
  %t771 = load i64, ptr %t770, !tbaa !20
  %t772 = inttoptr i64 %t771 to ptr
  %t773 = call ptr @up_str_trim(ptr %t772)
  %t774 = call ptr @up_str_to_lower(ptr %t773)
  call void @up_str_promote(ptr %t774, i32 %t767)
  store ptr %t774, ptr %t775
  %t777 = load ptr, ptr %t775
  %t778 = call i1 @up_str_starts_with(ptr %t777, ptr @.us_rt_http_core.85)
  store i1 %t778, ptr %t776
  br i1 %t778, label %srhs_222, label %send_223
srhs_222:
  %t779 = load ptr, ptr %t775
  %t780 = call i1 @up_str_contains(ptr %t779, ptr @.us_rt_http_core.86)
  store i1 %t780, ptr %t776
  br label %send_223
send_223:
  %t781 = load i1, ptr %t776
  br i1 %t781, label %then_224, label %endif_226
then_224:
  store i1 true, ptr %t757
  call void @up_scope_exit(i32 %t767)
  br label %fend_221
endif_226:
  call void @up_scope_exit(i32 %t767)
  br label %fstep_220
fstep_220:
  %t782 = load i64, ptr %t763
  %t783 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t782, i64 1)
  %t784 = extractvalue {i64, i1} %t783, 0
  %t785 = extractvalue {i64, i1} %t783, 1
  store i64 %t784, ptr %t763
  br i1 %t785, label %fend_221, label %fcond_218
fend_221:
  %t786 = load i1, ptr %t757
  br i1 %t786, label %then_227, label %endif_229
then_227:
  %t787 = call i32 @up_scope_enter()
  %t788 = load i64, ptr %t756
  %t789 = call i64 @up_rt_http_core_rtHttpDecodeChunked(i64 %t788)
  call void @up_mark_shared(i64 %t789)
  %t790 = load i64, ptr %t756
  call void @up_overwrite(i64 %t790, i64 %t789, i32 %t1)
  store i64 %t789, ptr %t756
  call void @up_scope_exit(i32 %t787)
  br label %endif_229
endif_229:
  %t791 = load i64, ptr %t702
  %t792 = load i64, ptr %t756
  %t793 = load ptr, ptr %t701
  %t794 = call i64 @up_http_res_make(i64 %t791, i64 %t792, ptr %t793)
  %t795 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t794, i32 %t795)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t794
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
  %t4 = call i64 @up_str_index_of(ptr %t3, ptr @.us_rt_http_core.87)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp slt i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.88, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.88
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
  %t17 = call i64 @up_str_index_of(ptr %t16, ptr @.us_rt_http_core.89)
  store i64 %t17, ptr %t18
  %t19 = load ptr, ptr %t15
  %t20 = call i64 @up_str_index_of(ptr %t19, ptr @.us_rt_http_core.90)
  store i64 %t20, ptr %t21
  %t22 = load ptr, ptr %t15
  %t23 = call i64 @up_str_index_of(ptr %t22, ptr @.us_rt_http_core.91)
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
  %t54 = call ptr @up_http_res_header(i64 %t53, ptr @.us_rt_http_core.92)
  call void @up_str_mark_shared(ptr %t54)
  call void @up_str_promote(ptr %t54, i32 %t52)
  store ptr %t54, ptr %t55
  %t56 = load ptr, ptr %t55
  %t58 = call i32 @up_str_cmp(ptr %t56, ptr @.us_rt_http_core.93)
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
  %t63 = call i1 @up_str_starts_with(ptr %t62, ptr @.us_rt_http_core.94)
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
  %t73 = call i1 @up_str_starts_with(ptr %t72, ptr @.us_rt_http_core.95)
  store i1 %t73, ptr %t71
  br i1 %t73, label %send_22, label %srhs_21
srhs_21:
  %t74 = load ptr, ptr %t70
  %t75 = call i1 @up_str_starts_with(ptr %t74, ptr @.us_rt_http_core.96)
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
  %t81 = call i1 @up_str_starts_with(ptr %t80, ptr @.us_rt_http_core.97)
  br i1 %t81, label %then_26, label %else_27
then_26:
  %t82 = call i32 @up_scope_enter()
  %t83 = load ptr, ptr %t8
  %t84 = call i64 @up_str_index_of(ptr %t83, ptr @.us_rt_http_core.98)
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
  %t97 = call i64 @up_str_index_of(ptr %t96, ptr @.us_rt_http_core.99)
  store i64 %t97, ptr %t98
  %t99 = load ptr, ptr %t95
  %t100 = call i64 @up_str_index_of(ptr %t99, ptr @.us_rt_http_core.100)
  store i64 %t100, ptr %t101
  %t102 = load ptr, ptr %t95
  %t103 = call i64 @up_str_index_of(ptr %t102, ptr @.us_rt_http_core.101)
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
  %t155 = call i1 @up_str_starts_with(ptr %t154, ptr @.us_rt_http_core.102)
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
  %t171 = call i64 @up_list_len(i64 %t170, i32 436, i32 1)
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
  %t179 = call ptr @up_list_elem_ptr_8(i64 %t177, i64 %t178, i32 437, i32 1)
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
  %t190 = call i32 @up_str_cmp(ptr %t188, ptr @.us_rt_http_core.103)
  %t189 = icmp ne i32 %t190, 0
  store i1 %t189, ptr %t187
  br i1 %t189, label %srhs_61, label %send_62
srhs_61:
  %t191 = load ptr, ptr %t185
  %t193 = call i32 @up_str_cmp(ptr %t191, ptr @.us_rt_http_core.104)
  %t192 = icmp ne i32 %t193, 0
  store i1 %t192, ptr %t187
  br label %send_62
send_62:
  %t194 = load i1, ptr %t187
  store i1 %t194, ptr %t186
  br i1 %t194, label %srhs_63, label %send_64
srhs_63:
  %t195 = load ptr, ptr %t185
  %t197 = call i32 @up_str_cmp(ptr %t195, ptr @.us_rt_http_core.105)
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
  %t226 = call i32 @up_str_cmp(ptr %t224, ptr @.us_rt_http_core.106)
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
  %t231 = call ptr @up_str_overwrite(ptr %t230, ptr @.us_rt_http_core.107, i32 %t1, i1 0)
  store ptr %t231, ptr %t10
  %t232 = load ptr, ptr %t12
  %t233 = call ptr @up_str_overwrite(ptr %t232, ptr @.us_rt_http_core.108, i32 %t1, i1 0)
  store ptr %t233, ptr %t12
  %t234 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t234, ptr %t235
  %t236 = load i64, ptr %t14
  %t237 = call i64 @up_gmap_keys(i64 %t236, i64 8)
  store i64 %t237, ptr %t238
  %t239 = load i64, ptr %t238
  %t240 = call i64 @up_list_len(i64 %t239, i32 450, i32 1)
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
  %t248 = call ptr @up_list_elem_ptr_8(i64 %t246, i64 %t247, i32 451, i32 1)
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
  %t258 = call i32 @up_str_cmp(ptr %t256, ptr @.us_rt_http_core.109)
  %t257 = icmp ne i32 %t258, 0
  store i1 %t257, ptr %t255
  br i1 %t257, label %srhs_81, label %send_82
srhs_81:
  %t259 = load ptr, ptr %t254
  %t261 = call i32 @up_str_cmp(ptr %t259, ptr @.us_rt_http_core.110)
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
  %t285 = call i64 @up_http_res_make(i64 0, i64 %t284, ptr @.us_rt_http_core.111)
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
  %t29 = call %UpSpan @up_str_read_n(ptr %t27, i64 0, i64 %t28, i32 81, i32 1)
  store %UpSpan %t29, ptr %t30
  %t31 = load ptr, ptr %t2
  %t32 = load i64, ptr %t9
  %t33 = call %UpSpan @up_str_read_n(ptr %t31, i64 0, i64 %t32, i32 82, i32 1)
  store %UpSpan %t33, ptr %t34
  %t35 = load %UpSpan, ptr %t34
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 83, i32 1)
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
  %t50 = call i64 @up_span_byte_at(%UpSpan %t48, i64 %t49, i32 87, i32 1)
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
  %t62 = call i64 @up_span_byte_at(%UpSpan %t58, i64 %t61, i32 89, i32 1)
  %t63 = load %UpSpan, ptr %t34
  %t64 = load i64, ptr %t53
  %t65 = call i64 @up_span_byte_at(%UpSpan %t63, i64 %t64, i32 89, i32 1)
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
  %t16 = call %UpSpan @up_str_read_n(ptr %t14, i64 0, i64 %t15, i32 115, i32 1)
  store %UpSpan %t16, ptr %t17
  %t18 = load %UpSpan, ptr %t17
  %t19 = load i64, ptr %t2
  %t20 = call i64 @up_span_byte_at(%UpSpan %t18, i64 %t19, i32 116, i32 1)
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
  %t40 = call i64 @up_span_byte_at(%UpSpan %t37, i64 %t39, i32 119, i32 1)
  %t41 = and i64 %t40, 63
  %t43 = and i64 12, 63
  %t42 = shl i64 %t41, %t43
  %t44 = or i64 %t35, %t42
  %t45 = load %UpSpan, ptr %t17
  %t46 = load i64, ptr %t2
  %t47 = add i64 %t46, 2
  %t48 = call i64 @up_span_byte_at(%UpSpan %t45, i64 %t47, i32 119, i32 1)
  %t49 = and i64 %t48, 63
  %t51 = and i64 6, 63
  %t50 = shl i64 %t49, %t51
  %t52 = or i64 %t44, %t50
  %t53 = load %UpSpan, ptr %t17
  %t54 = load i64, ptr %t2
  %t55 = add i64 %t54, 3
  %t56 = call i64 @up_span_byte_at(%UpSpan %t53, i64 %t55, i32 119, i32 1)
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
  %t74 = call i64 @up_span_byte_at(%UpSpan %t71, i64 %t73, i32 122, i32 1)
  %t75 = and i64 %t74, 63
  %t77 = and i64 6, 63
  %t76 = shl i64 %t75, %t77
  %t78 = or i64 %t69, %t76
  %t79 = load %UpSpan, ptr %t17
  %t80 = load i64, ptr %t2
  %t81 = add i64 %t80, 2
  %t82 = call i64 @up_span_byte_at(%UpSpan %t79, i64 %t81, i32 122, i32 1)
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
  %t100 = call i64 @up_span_byte_at(%UpSpan %t97, i64 %t99, i32 125, i32 1)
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
  %t18 = call %UpSpan @up_str_read_n(ptr %t16, i64 0, i64 %t17, i32 176, i32 1)
  store %UpSpan %t18, ptr %t19
  %t20 = load ptr, ptr %t3
  %t21 = load i64, ptr %t9
  %t22 = call %UpSpan @up_str_read_n(ptr %t20, i64 0, i64 %t21, i32 177, i32 1)
  store %UpSpan %t22, ptr %t23
  %t24 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 178, i32 1)
  store i64 %t24, ptr %t25
  %t26 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 179, i32 1)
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
  %t36 = call ptr @up_list_push_slot(i64 %t34, i32 181, i32 1)
  store i64 %t35, ptr %t36, !tbaa !20
  %t37 = load i64, ptr %t27
  %t38 = call ptr @up_list_push_slot(i64 %t37, i32 182, i32 1)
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
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t49, i64 0, i32 185, i32 1)
  store i64 %t50, ptr %t51, !tbaa !20
  %t52 = load %UpSpan, ptr %t19
  %t53 = load i64, ptr %t46
  %t54 = sub i64 %t53, 1
  %t55 = call i64 @up_span_byte_at(%UpSpan %t52, i64 %t54, i32 186, i32 1)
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
  %t68 = call i64 @up_span_byte_at(%UpSpan %t65, i64 %t67, i32 189, i32 1)
  %t69 = icmp eq i64 %t64, %t68
  br i1 %t69, label %then_19, label %endif_21
then_19:
  store i64 0, ptr %t63
  br label %endif_21
endif_21:
  %t70 = load i64, ptr %t25
  %t71 = load i64, ptr %t60
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t70, i64 %t71, i32 190, i32 1)
  %t73 = load i64, ptr %t72, !tbaa !20
  %t74 = add i64 %t73, 1
  store i64 %t74, ptr %t75
  %t76 = load i64, ptr %t27
  %t77 = load i64, ptr %t60
  %t78 = sub i64 %t77, 1
  %t79 = call ptr @up_list_elem_ptr_8(i64 %t76, i64 %t78, i32 191, i32 1)
  %t80 = load i64, ptr %t79, !tbaa !20
  %t81 = add i64 %t80, 1
  store i64 %t81, ptr %t82
  %t83 = load i64, ptr %t25
  %t84 = load i64, ptr %t60
  %t85 = sub i64 %t84, 1
  %t86 = call ptr @up_list_elem_ptr_8(i64 %t83, i64 %t85, i32 192, i32 1)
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
  %t104 = call ptr @up_list_elem_ptr_8(i64 %t101, i64 %t102, i32 196, i32 1)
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
  %t112 = call ptr @up_deref_exact(i64 %t111, i32 2147483647, i32 198, i32 1)
  %t113 = getelementptr %UpList, ptr %t112, i32 0, i32 0
  %t114 = getelementptr %UpList, ptr %t112, i32 0, i32 1
  %t115 = load ptr, ptr %t113, !tbaa !15
  %t116 = load i64, ptr %t114, !tbaa !15
  %t117 = load i64, ptr %t27
  %t118 = call ptr @up_deref_exact(i64 %t117, i32 2147483647, i32 198, i32 1)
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
  %t149 = call ptr @up_raw_elem_ptr_8(ptr %t121, i64 %t122, i64 %t148, i32 199, i32 1)
  %t150 = load i64, ptr %t149, !tbaa !20
  %t151 = call ptr @up_raw_elem_ptr_8(ptr %t115, i64 %t116, i64 %t146, i32 199, i32 1)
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
  %t160 = call ptr @up_list_elem_ptr_8(i64 %t158, i64 %t159, i32 202, i32 1)
  %t161 = load i64, ptr %t160, !tbaa !20
  call void @up_scope_exit(i32 %t1)
  ret i64 %t161
}

