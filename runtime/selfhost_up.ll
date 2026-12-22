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
  %t47 = add i64 %t46, 1
  store i64 %t47, ptr %t17
  br label %fcond_1
fend_4:
  %t48 = load i64, ptr %t11
  %t49 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t48, i32 %t49)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t48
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
  %t21 = add i64 %t20, 1
  store i64 %t21, ptr %t9
  br label %fcond_1
fend_4:
  %t22 = load i64, ptr %t4
  call void @up_scope_exit(i32 %t1)
  ret i64 %t22
}

define internal i64 @up_crypto_pbkdf2_sha256(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i1
  %t17 = alloca i64
  %t20 = alloca i64
  %t24 = alloca i64
  %t28 = alloca i64
  %t37 = alloca i64
  %t38 = alloca i64
  %t49 = alloca i64
  %t51 = alloca i64
  %t56 = alloca i64
  %t57 = alloca i64
  %t65 = alloca i64
  %t66 = alloca i64
  %t87 = alloca i64
  %t91 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t7 = load i64, ptr %t5
  %t8 = icmp sle i64 %t7, 0
  store i1 %t8, ptr %t6
  br i1 %t8, label %send_2, label %srhs_1
srhs_1:
  %t9 = load i64, ptr %t4
  %t10 = icmp sle i64 %t9, 0
  store i1 %t10, ptr %t6
  br label %send_2
send_2:
  %t11 = load i1, ptr %t6
  br i1 %t11, label %then_3, label %endif_5
then_3:
  %t12 = call i32 @up_scope_enter()
  %t13 = call i64 @up_bytes_alloc(i64 0)
  %t14 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t13, i32 %t14)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t13
endif_5:
  %t15 = load i64, ptr %t5
  %t16 = call i64 @up_bytes_alloc(i64 %t15)
  call void @up_mark_shared(i64 %t16)
  call void @up_promote(i64 %t16, i32 %t1)
  store i64 %t16, ptr %t17
  %t18 = load i64, ptr %t3
  %t19 = call i64 @up_bytes_len(i64 %t18)
  store i64 %t19, ptr %t20
  %t21 = load i64, ptr %t5
  %t22 = add i64 %t21, 31
  %t23 = sdiv i64 %t22, 32
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t20
  %t26 = add i64 %t25, 4
  %t27 = call i64 @up_bytes_alloc(i64 %t26)
  call void @up_mark_shared(i64 %t27)
  call void @up_promote(i64 %t27, i32 %t1)
  store i64 %t27, ptr %t28
  %t29 = load i64, ptr %t20
  %t30 = icmp sgt i64 %t29, 0
  br i1 %t30, label %then_6, label %endif_8
then_6:
  %t31 = load i64, ptr %t28
  %t32 = load i64, ptr %t3
  %t33 = load i64, ptr %t20
  %t34 = call i64 @up_bytes_copy_from(i64 %t31, i64 0, i64 %t32, i64 0, i64 %t33)
  br label %endif_8
endif_8:
  %t35 = load i64, ptr %t24
  %t36 = add i64 %t35, 1
  store i64 1, ptr %t37
  br label %fcond_9
fcond_9:
  %t39 = load i64, ptr %t37
  %t40 = icmp slt i64 %t39, %t36
  br i1 %t40, label %fbody_10, label %fend_12
fbody_10:
  store i64 %t39, ptr %t38
  %t41 = call i32 @up_scope_enter()
  %t42 = load i64, ptr %t28
  %t43 = load i64, ptr %t20
  %t44 = load i64, ptr %t38
  %t45 = call i64 @up_bytes_write_u32_be(i64 %t42, i64 %t43, i64 %t44)
  %t46 = load i64, ptr %t2
  %t47 = load i64, ptr %t28
  %t48 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t46, i64 %t47)
  call void @up_mark_shared(i64 %t48)
  call void @up_promote(i64 %t48, i32 %t41)
  store i64 %t48, ptr %t49
  %t50 = call i64 @up_bytes_alloc(i64 32)
  call void @up_mark_shared(i64 %t50)
  call void @up_promote(i64 %t50, i32 %t41)
  store i64 %t50, ptr %t51
  %t52 = load i64, ptr %t51
  %t53 = load i64, ptr %t49
  %t54 = call i64 @up_bytes_copy_from(i64 %t52, i64 0, i64 %t53, i64 0, i64 32)
  %t55 = load i64, ptr %t4
  store i64 1, ptr %t56
  br label %fcond_13
fcond_13:
  %t58 = load i64, ptr %t56
  %t59 = icmp slt i64 %t58, %t55
  br i1 %t59, label %fbody_14, label %fend_16
fbody_14:
  store i64 %t58, ptr %t57
  %t60 = call i32 @up_scope_enter()
  %t61 = load i64, ptr %t2
  %t62 = load i64, ptr %t49
  %t63 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t61, i64 %t62)
  call void @up_mark_shared(i64 %t63)
  %t64 = load i64, ptr %t49
  call void @up_overwrite(i64 %t64, i64 %t63, i32 %t41)
  store i64 %t63, ptr %t49
  store i64 0, ptr %t65
  br label %fcond_17
fcond_17:
  %t67 = load i64, ptr %t65
  %t68 = icmp slt i64 %t67, 32
  br i1 %t68, label %fbody_18, label %fend_20
fbody_18:
  store i64 %t67, ptr %t66
  %t69 = call i32 @up_scope_enter()
  %t70 = load i64, ptr %t51
  %t71 = load i64, ptr %t66
  %t72 = load i64, ptr %t51
  %t73 = load i64, ptr %t66
  %t74 = call i64 @up_bytes_get(i64 %t72, i64 %t73)
  %t75 = load i64, ptr %t49
  %t76 = load i64, ptr %t66
  %t77 = call i64 @up_bytes_get(i64 %t75, i64 %t76)
  %t78 = xor i64 %t74, %t77
  %t79 = call i64 @up_bytes_set(i64 %t70, i64 %t71, i64 %t78)
  call void @up_scope_exit(i32 %t69)
  br label %fstep_19
fstep_19:
  %t80 = load i64, ptr %t65
  %t81 = add i64 %t80, 1
  store i64 %t81, ptr %t65
  br label %fcond_17
fend_20:
  call void @up_scope_exit(i32 %t60)
  br label %fstep_15
fstep_15:
  %t82 = load i64, ptr %t56
  %t83 = add i64 %t82, 1
  store i64 %t83, ptr %t56
  br label %fcond_13
fend_16:
  %t84 = load i64, ptr %t38
  %t85 = sub i64 %t84, 1
  %t86 = mul i64 %t85, 32
  store i64 %t86, ptr %t87
  %t88 = load i64, ptr %t5
  %t89 = load i64, ptr %t87
  %t90 = sub i64 %t88, %t89
  store i64 %t90, ptr %t91
  %t92 = load i64, ptr %t91
  %t93 = icmp sgt i64 %t92, 32
  br i1 %t93, label %then_21, label %endif_23
then_21:
  store i64 32, ptr %t91
  br label %endif_23
endif_23:
  %t94 = load i64, ptr %t17
  %t95 = load i64, ptr %t87
  %t96 = load i64, ptr %t51
  %t97 = load i64, ptr %t91
  %t98 = call i64 @up_bytes_copy_from(i64 %t94, i64 %t95, i64 %t96, i64 0, i64 %t97)
  call void @up_scope_exit(i32 %t41)
  br label %fstep_11
fstep_11:
  %t99 = load i64, ptr %t37
  %t100 = add i64 %t99, 1
  store i64 %t100, ptr %t37
  br label %fcond_9
fend_12:
  %t101 = load i64, ptr %t17
  %t102 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t101, i32 %t102)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t101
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
  %t56 = alloca i64
  %t60 = alloca i64
  %t61 = alloca i64
  %t84 = alloca i64
  %t85 = alloca i64
  %t117 = alloca i64
  %t118 = alloca i64
  %t151 = alloca i64
  %t153 = alloca i64
  %t155 = alloca i64
  %t157 = alloca i64
  %t159 = alloca i64
  %t169 = alloca i64
  %t170 = alloca i64
  %t173 = alloca i64
  %t174 = alloca i64
  %t228 = alloca i64
  %t237 = alloca i64
  %t238 = alloca i64
  %t241 = alloca i64
  %t242 = alloca i64
  %t296 = alloca i64
  %t328 = alloca i64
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
  %t55 = add i64 %t54, 1
  store i64 %t55, ptr %t48
  br label %fcond_7
fend_10:
  store i64 0, ptr %t56
  br label %wcond_11
wcond_11:
  %t57 = load i64, ptr %t56
  %t58 = load i64, ptr %t23
  %t59 = icmp slt i64 %t57, %t58
  br i1 %t59, label %wbody_12, label %wend_13
wbody_12:
  store i64 0, ptr %t60
  br label %fcond_14
fcond_14:
  %t62 = load i64, ptr %t60
  %t63 = icmp slt i64 %t62, 16
  br i1 %t63, label %fbody_15, label %fend_17
fbody_15:
  store i64 %t62, ptr %t61
  %t64 = load i64, ptr %t47
  %t65 = load i64, ptr %t61
  %t66 = load i64, ptr %t26
  %t67 = load i64, ptr %t56
  %t68 = load i64, ptr %t61
  %t69 = mul i64 %t68, 4
  %t70 = add i64 %t67, %t69
  %t71 = call i64 @up_bytes_read_u32_be(i64 %t66, i64 %t70)
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t64, i64 %t65, i32 112, i32 1)
  store i64 %t71, ptr %t72, !tbaa !20
  br label %fstep_16
fstep_16:
  %t73 = load i64, ptr %t60
  %t74 = add i64 %t73, 1
  store i64 %t74, ptr %t60
  br label %fcond_14
fend_17:
  %t75 = load i64, ptr %t47
  %t76 = call ptr @up_deref_exact(i64 %t75, i32 2147483647, i32 114, i32 1)
  %t77 = getelementptr %UpList, ptr %t76, i32 0, i32 0
  %t78 = getelementptr %UpList, ptr %t76, i32 0, i32 1
  %t79 = load ptr, ptr %t77, !tbaa !15
  %t80 = load i64, ptr %t78, !tbaa !15
  %t81 = icmp sge i64 16, 0
  %t82 = icmp sle i64 80, %t80
  %t83 = and i1 %t81, %t82
  br i1 %t83, label %fver_fast_18, label %fver_slow_19
fver_fast_18:
  store i64 16, ptr %t84
  br label %fcond_21
fcond_21:
  %t86 = load i64, ptr %t84
  %t87 = icmp slt i64 %t86, 80
  br i1 %t87, label %fbody_22, label %fver_join_20
fbody_22:
  store i64 %t86, ptr %t85
  %t88 = load i64, ptr %t47
  %t89 = load i64, ptr %t85
  %t90 = load i64, ptr %t47
  %t91 = load i64, ptr %t85
  %t92 = sub i64 %t91, 3
  %t93 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t92, i32 115, i32 1)
  %t94 = load i64, ptr %t93, !tbaa !20
  %t95 = load i64, ptr %t47
  %t96 = load i64, ptr %t85
  %t97 = sub i64 %t96, 8
  %t98 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t97, i32 115, i32 1)
  %t99 = load i64, ptr %t98, !tbaa !20
  %t100 = xor i64 %t94, %t99
  %t101 = load i64, ptr %t47
  %t102 = load i64, ptr %t85
  %t103 = sub i64 %t102, 14
  %t104 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t103, i32 115, i32 1)
  %t105 = load i64, ptr %t104, !tbaa !20
  %t106 = xor i64 %t100, %t105
  %t107 = load i64, ptr %t47
  %t108 = load i64, ptr %t85
  %t109 = sub i64 %t108, 16
  %t110 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t109, i32 115, i32 1)
  %t111 = load i64, ptr %t110, !tbaa !20
  %t112 = xor i64 %t106, %t111
  %t113 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t112, i64 1)
  %t114 = getelementptr inbounds i64, ptr %t79, i64 %t89
  store i64 %t113, ptr %t114, !tbaa !20
  br label %fstep_23
fstep_23:
  %t115 = load i64, ptr %t84
  %t116 = add nuw nsw i64 %t115, 1
  store i64 %t116, ptr %t84
  br label %fcond_21
fver_slow_19:
  store i64 16, ptr %t117
  br label %fcond_24
fcond_24:
  %t119 = load i64, ptr %t117
  %t120 = icmp slt i64 %t119, 80
  br i1 %t120, label %fbody_25, label %fver_join_20
fbody_25:
  store i64 %t119, ptr %t118
  %t121 = load i64, ptr %t47
  %t122 = load i64, ptr %t118
  %t123 = load i64, ptr %t47
  %t124 = load i64, ptr %t118
  %t125 = sub i64 %t124, 3
  %t126 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t125, i32 115, i32 1)
  %t127 = load i64, ptr %t126, !tbaa !20
  %t128 = load i64, ptr %t47
  %t129 = load i64, ptr %t118
  %t130 = sub i64 %t129, 8
  %t131 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t130, i32 115, i32 1)
  %t132 = load i64, ptr %t131, !tbaa !20
  %t133 = xor i64 %t127, %t132
  %t134 = load i64, ptr %t47
  %t135 = load i64, ptr %t118
  %t136 = sub i64 %t135, 14
  %t137 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t136, i32 115, i32 1)
  %t138 = load i64, ptr %t137, !tbaa !20
  %t139 = xor i64 %t133, %t138
  %t140 = load i64, ptr %t47
  %t141 = load i64, ptr %t118
  %t142 = sub i64 %t141, 16
  %t143 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t142, i32 115, i32 1)
  %t144 = load i64, ptr %t143, !tbaa !20
  %t145 = xor i64 %t139, %t144
  %t146 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t145, i64 1)
  %t147 = call ptr @up_raw_elem_ptr_8(ptr %t79, i64 %t80, i64 %t122, i32 115, i32 1)
  store i64 %t146, ptr %t147, !tbaa !20
  br label %fstep_26
fstep_26:
  %t148 = load i64, ptr %t117
  %t149 = add i64 %t148, 1
  store i64 %t149, ptr %t117
  br label %fcond_24
fver_join_20:
  %t150 = load i64, ptr %t41
  store i64 %t150, ptr %t151
  %t152 = load i64, ptr %t42
  store i64 %t152, ptr %t153
  %t154 = load i64, ptr %t43
  store i64 %t154, ptr %t155
  %t156 = load i64, ptr %t44
  store i64 %t156, ptr %t157
  %t158 = load i64, ptr %t45
  store i64 %t158, ptr %t159
  %t160 = load i64, ptr %t47
  %t161 = call ptr @up_deref_exact(i64 %t160, i32 2147483647, i32 122, i32 1)
  %t162 = getelementptr %UpList, ptr %t161, i32 0, i32 0
  %t163 = getelementptr %UpList, ptr %t161, i32 0, i32 1
  %t164 = load ptr, ptr %t162, !tbaa !15
  %t165 = load i64, ptr %t163, !tbaa !15
  %t166 = icmp sge i64 0, 0
  %t167 = icmp sle i64 80, %t165
  %t168 = and i1 %t166, %t167
  br i1 %t168, label %fver_fast_27, label %fver_slow_28
fver_fast_27:
  store i64 0, ptr %t169
  br label %fcond_30
fcond_30:
  %t171 = load i64, ptr %t169
  %t172 = icmp slt i64 %t171, 80
  br i1 %t172, label %fbody_31, label %fver_join_29
fbody_31:
  store i64 %t171, ptr %t170
  store i64 0, ptr %t173
  store i64 0, ptr %t174
  %t175 = load i64, ptr %t170
  %t176 = icmp slt i64 %t175, 20
  br i1 %t176, label %then_33, label %else_34
then_33:
  %t177 = load i64, ptr %t153
  %t178 = load i64, ptr %t155
  %t179 = and i64 %t177, %t178
  %t180 = load i64, ptr %t153
  %t181 = xor i64 %t180, 4294967295
  %t182 = load i64, ptr %t157
  %t183 = and i64 %t181, %t182
  %t184 = or i64 %t179, %t183
  %t185 = and i64 %t184, 4294967295
  store i64 %t185, ptr %t173
  store i64 1518500249, ptr %t174
  br label %endif_35
else_34:
  %t186 = load i64, ptr %t170
  %t187 = icmp slt i64 %t186, 40
  br i1 %t187, label %then_36, label %else_37
then_36:
  %t188 = load i64, ptr %t153
  %t189 = load i64, ptr %t155
  %t190 = xor i64 %t188, %t189
  %t191 = load i64, ptr %t157
  %t192 = xor i64 %t190, %t191
  %t193 = and i64 %t192, 4294967295
  store i64 %t193, ptr %t173
  store i64 1859775393, ptr %t174
  br label %endif_38
else_37:
  %t194 = load i64, ptr %t170
  %t195 = icmp slt i64 %t194, 60
  br i1 %t195, label %then_39, label %else_40
then_39:
  %t196 = load i64, ptr %t153
  %t197 = load i64, ptr %t155
  %t198 = and i64 %t196, %t197
  %t199 = load i64, ptr %t153
  %t200 = load i64, ptr %t157
  %t201 = and i64 %t199, %t200
  %t202 = or i64 %t198, %t201
  %t203 = load i64, ptr %t155
  %t204 = load i64, ptr %t157
  %t205 = and i64 %t203, %t204
  %t206 = or i64 %t202, %t205
  %t207 = and i64 %t206, 4294967295
  store i64 %t207, ptr %t173
  store i64 2400959708, ptr %t174
  br label %endif_41
else_40:
  %t208 = load i64, ptr %t153
  %t209 = load i64, ptr %t155
  %t210 = xor i64 %t208, %t209
  %t211 = load i64, ptr %t157
  %t212 = xor i64 %t210, %t211
  %t213 = and i64 %t212, 4294967295
  store i64 %t213, ptr %t173
  store i64 3395469782, ptr %t174
  br label %endif_41
endif_41:
  br label %endif_38
endif_38:
  br label %endif_35
endif_35:
  %t214 = load i64, ptr %t151
  %t215 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t214, i64 5)
  %t216 = load i64, ptr %t173
  %t217 = add i64 %t215, %t216
  %t218 = load i64, ptr %t159
  %t219 = add i64 %t217, %t218
  %t220 = load i64, ptr %t174
  %t221 = add i64 %t219, %t220
  %t222 = load i64, ptr %t47
  %t223 = load i64, ptr %t170
  %t224 = getelementptr inbounds i64, ptr %t164, i64 %t223
  %t225 = load i64, ptr %t224, !tbaa !20
  %t226 = add i64 %t221, %t225
  %t227 = and i64 %t226, 4294967295
  store i64 %t227, ptr %t228
  %t229 = load i64, ptr %t157
  store i64 %t229, ptr %t159
  %t230 = load i64, ptr %t155
  store i64 %t230, ptr %t157
  %t231 = load i64, ptr %t153
  %t232 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t231, i64 30)
  store i64 %t232, ptr %t155
  %t233 = load i64, ptr %t151
  store i64 %t233, ptr %t153
  %t234 = load i64, ptr %t228
  store i64 %t234, ptr %t151
  br label %fstep_32
fstep_32:
  %t235 = load i64, ptr %t169
  %t236 = add nuw nsw i64 %t235, 1
  store i64 %t236, ptr %t169
  br label %fcond_30
fver_slow_28:
  store i64 0, ptr %t237
  br label %fcond_42
fcond_42:
  %t239 = load i64, ptr %t237
  %t240 = icmp slt i64 %t239, 80
  br i1 %t240, label %fbody_43, label %fver_join_29
fbody_43:
  store i64 %t239, ptr %t238
  store i64 0, ptr %t241
  store i64 0, ptr %t242
  %t243 = load i64, ptr %t238
  %t244 = icmp slt i64 %t243, 20
  br i1 %t244, label %then_45, label %else_46
then_45:
  %t245 = load i64, ptr %t153
  %t246 = load i64, ptr %t155
  %t247 = and i64 %t245, %t246
  %t248 = load i64, ptr %t153
  %t249 = xor i64 %t248, 4294967295
  %t250 = load i64, ptr %t157
  %t251 = and i64 %t249, %t250
  %t252 = or i64 %t247, %t251
  %t253 = and i64 %t252, 4294967295
  store i64 %t253, ptr %t241
  store i64 1518500249, ptr %t242
  br label %endif_47
else_46:
  %t254 = load i64, ptr %t238
  %t255 = icmp slt i64 %t254, 40
  br i1 %t255, label %then_48, label %else_49
then_48:
  %t256 = load i64, ptr %t153
  %t257 = load i64, ptr %t155
  %t258 = xor i64 %t256, %t257
  %t259 = load i64, ptr %t157
  %t260 = xor i64 %t258, %t259
  %t261 = and i64 %t260, 4294967295
  store i64 %t261, ptr %t241
  store i64 1859775393, ptr %t242
  br label %endif_50
else_49:
  %t262 = load i64, ptr %t238
  %t263 = icmp slt i64 %t262, 60
  br i1 %t263, label %then_51, label %else_52
then_51:
  %t264 = load i64, ptr %t153
  %t265 = load i64, ptr %t155
  %t266 = and i64 %t264, %t265
  %t267 = load i64, ptr %t153
  %t268 = load i64, ptr %t157
  %t269 = and i64 %t267, %t268
  %t270 = or i64 %t266, %t269
  %t271 = load i64, ptr %t155
  %t272 = load i64, ptr %t157
  %t273 = and i64 %t271, %t272
  %t274 = or i64 %t270, %t273
  %t275 = and i64 %t274, 4294967295
  store i64 %t275, ptr %t241
  store i64 2400959708, ptr %t242
  br label %endif_53
else_52:
  %t276 = load i64, ptr %t153
  %t277 = load i64, ptr %t155
  %t278 = xor i64 %t276, %t277
  %t279 = load i64, ptr %t157
  %t280 = xor i64 %t278, %t279
  %t281 = and i64 %t280, 4294967295
  store i64 %t281, ptr %t241
  store i64 3395469782, ptr %t242
  br label %endif_53
endif_53:
  br label %endif_50
endif_50:
  br label %endif_47
endif_47:
  %t282 = load i64, ptr %t151
  %t283 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t282, i64 5)
  %t284 = load i64, ptr %t241
  %t285 = add i64 %t283, %t284
  %t286 = load i64, ptr %t159
  %t287 = add i64 %t285, %t286
  %t288 = load i64, ptr %t242
  %t289 = add i64 %t287, %t288
  %t290 = load i64, ptr %t47
  %t291 = load i64, ptr %t238
  %t292 = call ptr @up_raw_elem_ptr_8(ptr %t164, i64 %t165, i64 %t291, i32 138, i32 1)
  %t293 = load i64, ptr %t292, !tbaa !20
  %t294 = add i64 %t289, %t293
  %t295 = and i64 %t294, 4294967295
  store i64 %t295, ptr %t296
  %t297 = load i64, ptr %t157
  store i64 %t297, ptr %t159
  %t298 = load i64, ptr %t155
  store i64 %t298, ptr %t157
  %t299 = load i64, ptr %t153
  %t300 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t299, i64 30)
  store i64 %t300, ptr %t155
  %t301 = load i64, ptr %t151
  store i64 %t301, ptr %t153
  %t302 = load i64, ptr %t296
  store i64 %t302, ptr %t151
  br label %fstep_44
fstep_44:
  %t303 = load i64, ptr %t237
  %t304 = add i64 %t303, 1
  store i64 %t304, ptr %t237
  br label %fcond_42
fver_join_29:
  %t305 = load i64, ptr %t41
  %t306 = load i64, ptr %t151
  %t307 = add i64 %t305, %t306
  %t308 = and i64 %t307, 4294967295
  store i64 %t308, ptr %t41
  %t309 = load i64, ptr %t42
  %t310 = load i64, ptr %t153
  %t311 = add i64 %t309, %t310
  %t312 = and i64 %t311, 4294967295
  store i64 %t312, ptr %t42
  %t313 = load i64, ptr %t43
  %t314 = load i64, ptr %t155
  %t315 = add i64 %t313, %t314
  %t316 = and i64 %t315, 4294967295
  store i64 %t316, ptr %t43
  %t317 = load i64, ptr %t44
  %t318 = load i64, ptr %t157
  %t319 = add i64 %t317, %t318
  %t320 = and i64 %t319, 4294967295
  store i64 %t320, ptr %t44
  %t321 = load i64, ptr %t45
  %t322 = load i64, ptr %t159
  %t323 = add i64 %t321, %t322
  %t324 = and i64 %t323, 4294967295
  store i64 %t324, ptr %t45
  %t325 = load i64, ptr %t56
  %t326 = add i64 %t325, 64
  store i64 %t326, ptr %t56
  br label %wcond_11
wend_13:
  %t327 = call i64 @up_bytes_alloc(i64 20)
  call void @up_mark_shared(i64 %t327)
  call void @up_promote(i64 %t327, i32 %t1)
  store i64 %t327, ptr %t328
  %t329 = load i64, ptr %t328
  %t330 = load i64, ptr %t41
  %t331 = call i64 @up_bytes_write_u32_be(i64 %t329, i64 0, i64 %t330)
  %t332 = load i64, ptr %t328
  %t333 = load i64, ptr %t42
  %t334 = call i64 @up_bytes_write_u32_be(i64 %t332, i64 4, i64 %t333)
  %t335 = load i64, ptr %t328
  %t336 = load i64, ptr %t43
  %t337 = call i64 @up_bytes_write_u32_be(i64 %t335, i64 8, i64 %t336)
  %t338 = load i64, ptr %t328
  %t339 = load i64, ptr %t44
  %t340 = call i64 @up_bytes_write_u32_be(i64 %t338, i64 12, i64 %t339)
  %t341 = load i64, ptr %t328
  %t342 = load i64, ptr %t45
  %t343 = call i64 @up_bytes_write_u32_be(i64 %t341, i64 16, i64 %t342)
  %t344 = load i64, ptr %t328
  %t345 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t344, i32 %t345)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t344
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
  %t187 = alloca i64
  %t191 = alloca i64
  %t192 = alloca i64
  %t207 = alloca i64
  %t209 = alloca i64
  %t211 = alloca i64
  %t213 = alloca i64
  %t237 = alloca i64
  %t238 = alloca i64
  %t241 = alloca i64
  %t242 = alloca i64
  %t320 = alloca i64
  %t321 = alloca i64
  %t324 = alloca i64
  %t325 = alloca i64
  %t422 = alloca i64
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
  %t186 = add i64 %t185, 1
  store i64 %t186, ptr %t179
  br label %fcond_7
fend_10:
  store i64 0, ptr %t187
  br label %wcond_11
wcond_11:
  %t188 = load i64, ptr %t187
  %t189 = load i64, ptr %t23
  %t190 = icmp slt i64 %t188, %t189
  br i1 %t190, label %wbody_12, label %wend_13
wbody_12:
  store i64 0, ptr %t191
  br label %fcond_14
fcond_14:
  %t193 = load i64, ptr %t191
  %t194 = icmp slt i64 %t193, 16
  br i1 %t194, label %fbody_15, label %fend_17
fbody_15:
  store i64 %t193, ptr %t192
  %t195 = load i64, ptr %t178
  %t196 = load i64, ptr %t192
  %t197 = load i64, ptr %t26
  %t198 = load i64, ptr %t187
  %t199 = load i64, ptr %t192
  %t200 = mul i64 %t199, 4
  %t201 = add i64 %t198, %t200
  %t202 = call i64 @up_bytes_read_u32_le(i64 %t197, i64 %t201)
  %t203 = call ptr @up_list_elem_ptr_8(i64 %t195, i64 %t196, i32 209, i32 1)
  store i64 %t202, ptr %t203, !tbaa !20
  br label %fstep_16
fstep_16:
  %t204 = load i64, ptr %t191
  %t205 = add i64 %t204, 1
  store i64 %t205, ptr %t191
  br label %fcond_14
fend_17:
  %t206 = load i64, ptr %t173
  store i64 %t206, ptr %t207
  %t208 = load i64, ptr %t174
  store i64 %t208, ptr %t209
  %t210 = load i64, ptr %t175
  store i64 %t210, ptr %t211
  %t212 = load i64, ptr %t176
  store i64 %t212, ptr %t213
  %t214 = load i64, ptr %t106
  %t215 = call ptr @up_deref_exact(i64 %t214, i32 2147483647, i32 215, i32 1)
  %t216 = getelementptr %UpList, ptr %t215, i32 0, i32 0
  %t217 = getelementptr %UpList, ptr %t215, i32 0, i32 1
  %t218 = load ptr, ptr %t216, !tbaa !15
  %t220 = load i64, ptr %t178
  %t221 = call ptr @up_deref_exact(i64 %t220, i32 2147483647, i32 215, i32 1)
  %t222 = getelementptr %UpList, ptr %t221, i32 0, i32 0
  %t223 = getelementptr %UpList, ptr %t221, i32 0, i32 1
  %t224 = load ptr, ptr %t222, !tbaa !15
  %t225 = load i64, ptr %t223, !tbaa !15
  %t226 = load i64, ptr %t172
  %t227 = call ptr @up_deref_exact(i64 %t226, i32 2147483647, i32 215, i32 1)
  %t228 = getelementptr %UpList, ptr %t227, i32 0, i32 0
  %t229 = getelementptr %UpList, ptr %t227, i32 0, i32 1
  %t230 = load ptr, ptr %t228, !tbaa !15
  %t232 = icmp sge i64 0, 0
  %t233 = icmp sle i64 64, 64
  %t234 = and i1 %t232, %t233
  %t235 = icmp sle i64 64, 64
  %t236 = and i1 %t234, %t235
  br i1 %t236, label %fver_fast_18, label %fver_slow_19
fver_fast_18:
  store i64 0, ptr %t237
  br label %fcond_21
fcond_21:
  %t239 = load i64, ptr %t237
  %t240 = icmp slt i64 %t239, 64
  br i1 %t240, label %fbody_22, label %fver_join_20
fbody_22:
  store i64 %t239, ptr %t238
  store i64 0, ptr %t241
  store i64 0, ptr %t242
  %t243 = load i64, ptr %t238
  %t244 = icmp slt i64 %t243, 16
  br i1 %t244, label %then_24, label %else_25
then_24:
  %t245 = load i64, ptr %t209
  %t246 = load i64, ptr %t211
  %t247 = and i64 %t245, %t246
  %t248 = load i64, ptr %t209
  %t249 = xor i64 %t248, 4294967295
  %t250 = load i64, ptr %t213
  %t251 = and i64 %t249, %t250
  %t252 = or i64 %t247, %t251
  %t253 = and i64 %t252, 4294967295
  store i64 %t253, ptr %t241
  %t254 = load i64, ptr %t238
  store i64 %t254, ptr %t242
  br label %endif_26
else_25:
  %t255 = load i64, ptr %t238
  %t256 = icmp slt i64 %t255, 32
  br i1 %t256, label %then_27, label %else_28
then_27:
  %t257 = load i64, ptr %t213
  %t258 = load i64, ptr %t209
  %t259 = and i64 %t257, %t258
  %t260 = load i64, ptr %t213
  %t261 = xor i64 %t260, 4294967295
  %t262 = load i64, ptr %t211
  %t263 = and i64 %t261, %t262
  %t264 = or i64 %t259, %t263
  %t265 = and i64 %t264, 4294967295
  store i64 %t265, ptr %t241
  %t266 = load i64, ptr %t238
  %t267 = mul i64 5, %t266
  %t268 = add i64 %t267, 1
  %t269 = srem i64 %t268, 16
  store i64 %t269, ptr %t242
  br label %endif_29
else_28:
  %t270 = load i64, ptr %t238
  %t271 = icmp slt i64 %t270, 48
  br i1 %t271, label %then_30, label %else_31
then_30:
  %t272 = load i64, ptr %t209
  %t273 = load i64, ptr %t211
  %t274 = xor i64 %t272, %t273
  %t275 = load i64, ptr %t213
  %t276 = xor i64 %t274, %t275
  %t277 = and i64 %t276, 4294967295
  store i64 %t277, ptr %t241
  %t278 = load i64, ptr %t238
  %t279 = mul i64 3, %t278
  %t280 = add i64 %t279, 5
  %t281 = srem i64 %t280, 16
  store i64 %t281, ptr %t242
  br label %endif_32
else_31:
  %t282 = load i64, ptr %t211
  %t283 = load i64, ptr %t209
  %t284 = load i64, ptr %t213
  %t285 = xor i64 %t284, 4294967295
  %t286 = or i64 %t283, %t285
  %t287 = xor i64 %t282, %t286
  %t288 = and i64 %t287, 4294967295
  store i64 %t288, ptr %t241
  %t289 = load i64, ptr %t238
  %t290 = mul i64 7, %t289
  %t291 = srem i64 %t290, 16
  store i64 %t291, ptr %t242
  br label %endif_32
endif_32:
  br label %endif_29
endif_29:
  br label %endif_26
endif_26:
  %t292 = load i64, ptr %t241
  %t293 = load i64, ptr %t207
  %t294 = add i64 %t292, %t293
  %t295 = load i64, ptr %t106
  %t296 = load i64, ptr %t238
  %t297 = getelementptr inbounds i64, ptr %t218, i64 %t296
  %t298 = load i64, ptr %t297, !tbaa !20
  %t299 = add i64 %t294, %t298
  %t300 = load i64, ptr %t178
  %t301 = load i64, ptr %t242
  %t302 = call ptr @up_raw_elem_ptr_8(ptr %t224, i64 %t225, i64 %t301, i32 231, i32 1)
  %t303 = load i64, ptr %t302, !tbaa !20
  %t304 = add i64 %t299, %t303
  %t305 = and i64 %t304, 4294967295
  store i64 %t305, ptr %t241
  %t306 = load i64, ptr %t213
  store i64 %t306, ptr %t207
  %t307 = load i64, ptr %t211
  store i64 %t307, ptr %t213
  %t308 = load i64, ptr %t209
  store i64 %t308, ptr %t211
  %t309 = load i64, ptr %t209
  %t310 = load i64, ptr %t241
  %t311 = load i64, ptr %t172
  %t312 = load i64, ptr %t238
  %t313 = getelementptr inbounds i64, ptr %t230, i64 %t312
  %t314 = load i64, ptr %t313, !tbaa !20
  %t315 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t310, i64 %t314)
  %t316 = add i64 %t309, %t315
  %t317 = and i64 %t316, 4294967295
  store i64 %t317, ptr %t209
  br label %fstep_23
fstep_23:
  %t318 = load i64, ptr %t237
  %t319 = add nuw nsw i64 %t318, 1
  store i64 %t319, ptr %t237
  br label %fcond_21
fver_slow_19:
  store i64 0, ptr %t320
  br label %fcond_33
fcond_33:
  %t322 = load i64, ptr %t320
  %t323 = icmp slt i64 %t322, 64
  br i1 %t323, label %fbody_34, label %fver_join_20
fbody_34:
  store i64 %t322, ptr %t321
  store i64 0, ptr %t324
  store i64 0, ptr %t325
  %t326 = load i64, ptr %t321
  %t327 = icmp slt i64 %t326, 16
  br i1 %t327, label %then_36, label %else_37
then_36:
  %t328 = load i64, ptr %t209
  %t329 = load i64, ptr %t211
  %t330 = and i64 %t328, %t329
  %t331 = load i64, ptr %t209
  %t332 = xor i64 %t331, 4294967295
  %t333 = load i64, ptr %t213
  %t334 = and i64 %t332, %t333
  %t335 = or i64 %t330, %t334
  %t336 = and i64 %t335, 4294967295
  store i64 %t336, ptr %t324
  %t337 = load i64, ptr %t321
  store i64 %t337, ptr %t325
  br label %endif_38
else_37:
  %t338 = load i64, ptr %t321
  %t339 = icmp slt i64 %t338, 32
  br i1 %t339, label %then_39, label %else_40
then_39:
  %t340 = load i64, ptr %t213
  %t341 = load i64, ptr %t209
  %t342 = and i64 %t340, %t341
  %t343 = load i64, ptr %t213
  %t344 = xor i64 %t343, 4294967295
  %t345 = load i64, ptr %t211
  %t346 = and i64 %t344, %t345
  %t347 = or i64 %t342, %t346
  %t348 = and i64 %t347, 4294967295
  store i64 %t348, ptr %t324
  %t349 = load i64, ptr %t321
  %t350 = mul i64 5, %t349
  %t351 = add i64 %t350, 1
  %t352 = srem i64 %t351, 16
  store i64 %t352, ptr %t325
  br label %endif_41
else_40:
  %t353 = load i64, ptr %t321
  %t354 = icmp slt i64 %t353, 48
  br i1 %t354, label %then_42, label %else_43
then_42:
  %t355 = load i64, ptr %t209
  %t356 = load i64, ptr %t211
  %t357 = xor i64 %t355, %t356
  %t358 = load i64, ptr %t213
  %t359 = xor i64 %t357, %t358
  %t360 = and i64 %t359, 4294967295
  store i64 %t360, ptr %t324
  %t361 = load i64, ptr %t321
  %t362 = mul i64 3, %t361
  %t363 = add i64 %t362, 5
  %t364 = srem i64 %t363, 16
  store i64 %t364, ptr %t325
  br label %endif_44
else_43:
  %t365 = load i64, ptr %t211
  %t366 = load i64, ptr %t209
  %t367 = load i64, ptr %t213
  %t368 = xor i64 %t367, 4294967295
  %t369 = or i64 %t366, %t368
  %t370 = xor i64 %t365, %t369
  %t371 = and i64 %t370, 4294967295
  store i64 %t371, ptr %t324
  %t372 = load i64, ptr %t321
  %t373 = mul i64 7, %t372
  %t374 = srem i64 %t373, 16
  store i64 %t374, ptr %t325
  br label %endif_44
endif_44:
  br label %endif_41
endif_41:
  br label %endif_38
endif_38:
  %t375 = load i64, ptr %t324
  %t376 = load i64, ptr %t207
  %t377 = add i64 %t375, %t376
  %t378 = load i64, ptr %t106
  %t379 = load i64, ptr %t321
  %t380 = call ptr @up_raw_elem_ptr_8(ptr %t218, i64 64, i64 %t379, i32 231, i32 1)
  %t381 = load i64, ptr %t380, !tbaa !20
  %t382 = add i64 %t377, %t381
  %t383 = load i64, ptr %t178
  %t384 = load i64, ptr %t325
  %t385 = call ptr @up_raw_elem_ptr_8(ptr %t224, i64 %t225, i64 %t384, i32 231, i32 1)
  %t386 = load i64, ptr %t385, !tbaa !20
  %t387 = add i64 %t382, %t386
  %t388 = and i64 %t387, 4294967295
  store i64 %t388, ptr %t324
  %t389 = load i64, ptr %t213
  store i64 %t389, ptr %t207
  %t390 = load i64, ptr %t211
  store i64 %t390, ptr %t213
  %t391 = load i64, ptr %t209
  store i64 %t391, ptr %t211
  %t392 = load i64, ptr %t209
  %t393 = load i64, ptr %t324
  %t394 = load i64, ptr %t172
  %t395 = load i64, ptr %t321
  %t396 = call ptr @up_raw_elem_ptr_8(ptr %t230, i64 64, i64 %t395, i32 235, i32 1)
  %t397 = load i64, ptr %t396, !tbaa !20
  %t398 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t393, i64 %t397)
  %t399 = add i64 %t392, %t398
  %t400 = and i64 %t399, 4294967295
  store i64 %t400, ptr %t209
  br label %fstep_35
fstep_35:
  %t401 = load i64, ptr %t320
  %t402 = add i64 %t401, 1
  store i64 %t402, ptr %t320
  br label %fcond_33
fver_join_20:
  %t403 = load i64, ptr %t173
  %t404 = load i64, ptr %t207
  %t405 = add i64 %t403, %t404
  %t406 = and i64 %t405, 4294967295
  store i64 %t406, ptr %t173
  %t407 = load i64, ptr %t174
  %t408 = load i64, ptr %t209
  %t409 = add i64 %t407, %t408
  %t410 = and i64 %t409, 4294967295
  store i64 %t410, ptr %t174
  %t411 = load i64, ptr %t175
  %t412 = load i64, ptr %t211
  %t413 = add i64 %t411, %t412
  %t414 = and i64 %t413, 4294967295
  store i64 %t414, ptr %t175
  %t415 = load i64, ptr %t176
  %t416 = load i64, ptr %t213
  %t417 = add i64 %t415, %t416
  %t418 = and i64 %t417, 4294967295
  store i64 %t418, ptr %t176
  %t419 = load i64, ptr %t187
  %t420 = add i64 %t419, 64
  store i64 %t420, ptr %t187
  br label %wcond_11
wend_13:
  %t421 = call i64 @up_bytes_alloc(i64 16)
  call void @up_mark_shared(i64 %t421)
  call void @up_promote(i64 %t421, i32 %t1)
  store i64 %t421, ptr %t422
  %t423 = load i64, ptr %t422
  %t424 = load i64, ptr %t173
  %t425 = call i64 @up_bytes_write_u32_le(i64 %t423, i64 0, i64 %t424)
  %t426 = load i64, ptr %t422
  %t427 = load i64, ptr %t174
  %t428 = call i64 @up_bytes_write_u32_le(i64 %t426, i64 4, i64 %t427)
  %t429 = load i64, ptr %t422
  %t430 = load i64, ptr %t175
  %t431 = call i64 @up_bytes_write_u32_le(i64 %t429, i64 8, i64 %t430)
  %t432 = load i64, ptr %t422
  %t433 = load i64, ptr %t176
  %t434 = call i64 @up_bytes_write_u32_le(i64 %t432, i64 12, i64 %t433)
  %t435 = load i64, ptr %t422
  %t436 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t435, i32 %t436)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t435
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

define internal i1 @up_file_remove_all(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t22 = alloca i64
  %t23 = alloca i1
  %t26 = alloca i64
  %t27 = alloca i64
  %t39 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t5 = call i32 @strcmp(ptr %t3, ptr @.us_rt_fs_os_core.1)
  %t4 = icmp eq i32 %t5, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_3:
  %t6 = load ptr, ptr %t2
  %t7 = call i1 @up_file_is_symlink(ptr %t6)
  br i1 %t7, label %then_4, label %endif_6
then_4:
  %t8 = call i32 @up_scope_enter()
  %t9 = load ptr, ptr %t2
  %t10 = call i1 @up_file_remove(ptr %t9)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t10
endif_6:
  %t11 = load ptr, ptr %t2
  %t12 = call i1 @up_fs_exists(ptr %t11)
  %t13 = xor i1 %t12, true
  br i1 %t13, label %then_7, label %endif_9
then_7:
  call void @up_scope_exit(i32 %t1)
  ret i1 true
endif_9:
  %t14 = load ptr, ptr %t2
  %t15 = call i1 @up_fs_is_dir(ptr %t14)
  %t16 = xor i1 %t15, true
  br i1 %t16, label %then_10, label %endif_12
then_10:
  %t17 = call i32 @up_scope_enter()
  %t18 = load ptr, ptr %t2
  %t19 = call i1 @up_file_remove(ptr %t18)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t19
endif_12:
  %t20 = load ptr, ptr %t2
  %t21 = call i64 @up_fs_list_dir(ptr %t20)
  call void @up_mark_shared(i64 %t21)
  call void @up_promote(i64 %t21, i32 %t1)
  store i64 %t21, ptr %t22
  store i1 true, ptr %t23
  %t24 = load i64, ptr %t22
  %t25 = call i64 @up_list_len(i64 %t24, i32 20, i32 1)
  store i64 0, ptr %t26
  br label %fcond_13
fcond_13:
  %t28 = load i64, ptr %t26
  %t29 = icmp slt i64 %t28, %t25
  br i1 %t29, label %fbody_14, label %fend_16
fbody_14:
  store i64 %t28, ptr %t27
  %t30 = call i32 @up_scope_enter()
  %t31 = load ptr, ptr %t2
  %t32 = call ptr @up_str_concat(ptr %t31, ptr @.us_rt_fs_os_core.2)
  %t33 = load i64, ptr %t22
  %t34 = load i64, ptr %t27
  %t35 = call ptr @up_list_elem_ptr_8(i64 %t33, i64 %t34, i32 21, i32 1)
  %t36 = load i64, ptr %t35, !tbaa !20
  %t37 = inttoptr i64 %t36 to ptr
  %t38 = call ptr @up_str_concat(ptr %t32, ptr %t37)
  store ptr %t38, ptr %t39
  %t40 = load ptr, ptr %t39
  store ptr null, ptr %t39
  %t41 = call i1 @up_file_remove_all(ptr %t40)
  %t42 = xor i1 %t41, true
  br i1 %t42, label %then_17, label %endif_19
then_17:
  store i1 false, ptr %t23
  br label %endif_19
endif_19:
  call void @up_scope_exit(i32 %t30)
  br label %fstep_15
fstep_15:
  %t43 = load i64, ptr %t26
  %t44 = add i64 %t43, 1
  store i64 %t44, ptr %t26
  br label %fcond_13
fend_16:
  %t45 = load ptr, ptr %t2
  %t46 = call i1 @up_fs_rmdir(ptr %t45)
  %t47 = xor i1 %t46, true
  br i1 %t47, label %then_20, label %endif_22
then_20:
  store i1 false, ptr %t23
  br label %endif_22
endif_22:
  %t48 = load i1, ptr %t23
  call void @up_scope_exit(i32 %t1)
  ret i1 %t48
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
  %t5 = call i32 @strcmp(ptr %t3, ptr @.us_rt_fs_os_core.3)
  %t4 = icmp eq i32 %t5, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.4, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.4
endif_3:
  %t7 = call ptr @up_os_platform()
  %t9 = call i32 @strcmp(ptr %t7, ptr @.us_rt_fs_os_core.5)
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
  %t48 = call i32 @strcmp(ptr %t46, ptr @.us_rt_fs_os_core.13)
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
  %t59 = call i64 @up_list_len(i64 %t58, i32 43, i32 1)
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
  %t67 = call ptr @up_list_elem_ptr_8(i64 %t65, i64 %t66, i32 44, i32 1)
  %t68 = load i64, ptr %t67, !tbaa !20
  %t69 = inttoptr i64 %t68 to ptr
  %t70 = call ptr @up_str_trim(ptr %t69)
  call void @up_str_promote(ptr %t70, i32 %t64)
  store ptr %t70, ptr %t71
  %t72 = load ptr, ptr %t71
  %t74 = call i32 @strcmp(ptr %t72, ptr @.us_rt_fs_os_core.17)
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
  %t90 = call %UpSpan @up_str_read_n(ptr %t86, i64 0, i64 %t89, i32 48, i32 1)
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
  %t129 = add i64 %t128, 1
  store i64 %t129, ptr %t60
  br label %fcond_27
fend_30:
  %t130 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.24, i32 %t130)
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
  %t42 = add i64 %t41, 1
  store i64 %t42, ptr %t28
  br label %fcond_4
fend_7:
  %t43 = load i64, ptr %t12
  %t44 = icmp eq i64 %t43, 0
  ret i1 %t44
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
  %t23 = add i64 %t22, 1
  store i64 %t23, ptr %t12
  br label %fcond_1
fend_4:
  %t24 = load i64, ptr %t3
  ret i64 %t24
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
  %t27 = add i64 %t26, 1
  store i64 %t27, ptr %t12
  br label %fcond_1
fend_4:
  %t28 = load i64, ptr %t3
  %t30 = and i64 16, 63
  %t29 = shl i64 %t28, %t30
  %t31 = load i64, ptr %t2
  %t32 = or i64 %t29, %t31
  ret i64 %t32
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
@.us_rt_http_core.25 = private unnamed_addr constant [2 x i8] c"[\00", align 1
@.us_rt_http_core.26 = private unnamed_addr constant [2 x i8] c"]\00", align 1
@.us_rt_http_core.27 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.28 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.29 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.30 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.31 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.32 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.33 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.34 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.35 = private unnamed_addr constant [18 x i8] c" HTTP/1.1\0D\0AHost: \00", align 1
@.us_rt_http_core.36 = private unnamed_addr constant [22 x i8] c"\0D\0AConnection: close\0D\0A\00", align 1
@.us_rt_http_core.37 = private unnamed_addr constant [5 x i8] c"host\00", align 1
@.us_rt_http_core.38 = private unnamed_addr constant [11 x i8] c"connection\00", align 1
@.us_rt_http_core.39 = private unnamed_addr constant [11 x i8] c"user-agent\00", align 1
@.us_rt_http_core.40 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.41 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.42 = private unnamed_addr constant [3 x i8] c": \00", align 1
@.us_rt_http_core.43 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.44 = private unnamed_addr constant [28 x i8] c"User-Agent: up-http/0.5.0\0D\0A\00", align 1
@.us_rt_http_core.45 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.46 = private unnamed_addr constant [4 x i8] c"PUT\00", align 1
@.us_rt_http_core.47 = private unnamed_addr constant [6 x i8] c"PATCH\00", align 1
@.us_rt_http_core.48 = private unnamed_addr constant [17 x i8] c"Content-Length: \00", align 1
@.us_rt_http_core.49 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.50 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.51 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.52 = private unnamed_addr constant [18 x i8] c"TLS_client_method\00", align 1
@.us_rt_http_core.53 = private unnamed_addr constant [12 x i8] c"SSL_CTX_new\00", align 1
@.us_rt_http_core.54 = private unnamed_addr constant [13 x i8] c"SSL_CTX_free\00", align 1
@.us_rt_http_core.55 = private unnamed_addr constant [33 x i8] c"SSL_CTX_set_default_verify_paths\00", align 1
@.us_rt_http_core.56 = private unnamed_addr constant [19 x i8] c"SSL_CTX_set_verify\00", align 1
@.us_rt_http_core.57 = private unnamed_addr constant [8 x i8] c"SSL_new\00", align 1
@.us_rt_http_core.58 = private unnamed_addr constant [9 x i8] c"SSL_free\00", align 1
@.us_rt_http_core.59 = private unnamed_addr constant [11 x i8] c"SSL_set_fd\00", align 1
@.us_rt_http_core.60 = private unnamed_addr constant [14 x i8] c"SSL_set1_host\00", align 1
@.us_rt_http_core.61 = private unnamed_addr constant [22 x i8] c"SSL_get_verify_result\00", align 1
@.us_rt_http_core.62 = private unnamed_addr constant [9 x i8] c"SSL_ctrl\00", align 1
@.us_rt_http_core.63 = private unnamed_addr constant [12 x i8] c"SSL_connect\00", align 1
@.us_rt_http_core.64 = private unnamed_addr constant [10 x i8] c"SSL_write\00", align 1
@.us_rt_http_core.65 = private unnamed_addr constant [9 x i8] c"SSL_read\00", align 1
@.us_rt_http_core.66 = private unnamed_addr constant [13 x i8] c"SSL_shutdown\00", align 1
@.us_rt_http_core.67 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.68 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.69 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.70 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.71 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.72 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.73 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.74 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.75 = private unnamed_addr constant [19 x i8] c"transfer-encoding:\00", align 1
@.us_rt_http_core.76 = private unnamed_addr constant [8 x i8] c"chunked\00", align 1
@.us_rt_http_core.77 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.78 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.79 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.80 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.81 = private unnamed_addr constant [9 x i8] c"location\00", align 1
@.us_rt_http_core.82 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.83 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.84 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.85 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.86 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.87 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.88 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.89 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.90 = private unnamed_addr constant [14 x i8] c"authorization\00", align 1
@.us_rt_http_core.91 = private unnamed_addr constant [20 x i8] c"proxy-authorization\00", align 1
@.us_rt_http_core.92 = private unnamed_addr constant [7 x i8] c"cookie\00", align 1
@.us_rt_http_core.93 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.94 = private unnamed_addr constant [4 x i8] c"GET\00", align 1
@.us_rt_http_core.95 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.96 = private unnamed_addr constant [1 x i8] c"\00", align 1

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
  %t10 = call i32 @strcmp(ptr %t8, ptr @.us_rt_http_core.1)
  %t9 = icmp eq i32 %t10, 0
  store i1 %t9, ptr %t7
  br i1 %t9, label %send_2, label %srhs_1
srhs_1:
  %t11 = load ptr, ptr %t3
  %t13 = call i32 @strcmp(ptr %t11, ptr @.us_rt_http_core.2)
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
  %t51 = call i32 @strcmp(ptr %t48, ptr %t49)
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
  %t62 = add i64 %t61, 1
  store i64 %t62, ptr %t24
  br label %fcond_6
fend_9:
  %t63 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.6, i32 %t63)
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
  %t39 = add i64 %t38, 1
  store i64 %t39, ptr %t22
  br label %fcond_1
fend_4:
  %t40 = call i64 @up_dynlib_open(ptr @.us_rt_http_core.15)
  %t41 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t40, i32 %t41)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t40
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
  %t78 = add i64 %t77, 1
  store i64 %t78, ptr %t34
  br label %fcond_9
fend_12:
  %t79 = load i64, ptr %t28
  call void @up_scope_exit(i32 %t1)
  ret i64 %t79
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
  %t29 = add i64 %t28, 1
  store i64 %t29, ptr %t10
  br label %fcond_1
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
  %t53 = alloca i64
  %t60 = alloca i64
  %t79 = alloca i1
  %t80 = alloca i1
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
  %t50 = icmp sle i64 %t49, 0
  br i1 %t50, label %then_14, label %endif_16
then_14:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_16:
  %t51 = load i64, ptr %t15
  %t52 = add i64 %t51, 2
  store i64 %t52, ptr %t53
  %t54 = load i64, ptr %t53
  %t55 = load i64, ptr %t5
  %t56 = icmp sge i64 %t54, %t55
  br i1 %t56, label %then_17, label %endif_19
then_17:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_19:
  %t57 = load i64, ptr %t5
  %t58 = load i64, ptr %t53
  %t59 = sub i64 %t57, %t58
  store i64 %t59, ptr %t60
  %t61 = load i64, ptr %t48
  %t62 = load i64, ptr %t60
  %t63 = icmp sgt i64 %t61, %t62
  br i1 %t63, label %then_20, label %endif_22
then_20:
  %t64 = load i64, ptr %t60
  store i64 %t64, ptr %t48
  br label %endif_22
endif_22:
  %t65 = load i64, ptr %t48
  %t66 = icmp sgt i64 %t65, 0
  br i1 %t66, label %then_23, label %endif_25
then_23:
  %t67 = call i32 @up_scope_enter()
  %t68 = load i64, ptr %t8
  %t69 = load i64, ptr %t2
  %t70 = load i64, ptr %t53
  %t71 = load i64, ptr %t53
  %t72 = load i64, ptr %t48
  %t73 = add i64 %t71, %t72
  %t74 = call i64 @up_bytes_slice(i64 %t69, i64 %t70, i64 %t73)
  %t75 = call i64 @up_bytebuf_push_bytes(i64 %t68, i64 %t74)
  call void @up_scope_exit(i32 %t67)
  br label %endif_25
endif_25:
  %t76 = load i64, ptr %t53
  %t77 = load i64, ptr %t48
  %t78 = add i64 %t76, %t77
  store i64 %t78, ptr %t9
  %t81 = load i64, ptr %t9
  %t82 = add i64 %t81, 1
  %t83 = load i64, ptr %t5
  %t84 = icmp slt i64 %t82, %t83
  store i1 %t84, ptr %t80
  br i1 %t84, label %srhs_26, label %send_27
srhs_26:
  %t85 = load i64, ptr %t2
  %t86 = load i64, ptr %t9
  %t87 = call i64 @up_bytes_get(i64 %t85, i64 %t86)
  %t88 = icmp eq i64 %t87, 13
  store i1 %t88, ptr %t80
  br label %send_27
send_27:
  %t89 = load i1, ptr %t80
  store i1 %t89, ptr %t79
  br i1 %t89, label %srhs_28, label %send_29
srhs_28:
  %t90 = load i64, ptr %t2
  %t91 = load i64, ptr %t9
  %t92 = add i64 %t91, 1
  %t93 = call i64 @up_bytes_get(i64 %t90, i64 %t92)
  %t94 = icmp eq i64 %t93, 10
  store i1 %t94, ptr %t79
  br label %send_29
send_29:
  %t95 = load i1, ptr %t79
  br i1 %t95, label %then_30, label %endif_32
then_30:
  %t96 = load i64, ptr %t9
  %t97 = add i64 %t96, 2
  store i64 %t97, ptr %t9
  br label %endif_32
endif_32:
  call void @up_scope_exit(i32 %t13)
  br label %wcond_1
wend_3:
  %t98 = load i64, ptr %t8
  %t99 = call i64 @up_bytebuf_to_bytes(i64 %t98)
  %t100 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t99, i32 %t100)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t99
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
  %t19 = add i64 %t18, 1
  store i64 %t19, ptr %t4
  br label %fcond_1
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
  %t35 = add i64 %t34, 1
  store i64 %t35, ptr %t14
  br label %fcond_6
fend_9:
  %t36 = load i64, ptr %t11
  ret i64 %t36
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
  %t96 = alloca ptr
  %t97 = alloca i64
  %t104 = alloca i64
  %t142 = alloca i64
  %t158 = alloca i1
  %t159 = alloca i1
  %t173 = alloca i1
  %t174 = alloca i1
  %t188 = alloca i64
  %t195 = alloca i64
  %t207 = alloca i64
  %t223 = alloca i1
  %t224 = alloca i1
  %t227 = alloca i64
  %t230 = alloca i64
  %t231 = alloca i64
  %t240 = alloca ptr
  %t243 = alloca ptr
  %t244 = alloca i1
  %t263 = alloca ptr
  %t264 = alloca i1
  %t265 = alloca i1
  %t266 = alloca i1
  %t295 = alloca i1
  %t298 = alloca i1
  %t299 = alloca i1
  %t300 = alloca i1
  %t335 = alloca i64
  %t337 = alloca i64
  %t338 = alloca i64
  %t346 = alloca i64
  %t364 = alloca i64
  %t376 = alloca i64
  %t379 = alloca i64
  %t382 = alloca i64
  %t385 = alloca i64
  %t388 = alloca i64
  %t391 = alloca i64
  %t394 = alloca i64
  %t397 = alloca i64
  %t400 = alloca i64
  %t403 = alloca i64
  %t406 = alloca i64
  %t409 = alloca i64
  %t412 = alloca i64
  %t415 = alloca i64
  %t418 = alloca i64
  %t419 = alloca i1
  %t420 = alloca i1
  %t421 = alloca i1
  %t422 = alloca i1
  %t423 = alloca i1
  %t424 = alloca i1
  %t425 = alloca i1
  %t426 = alloca i1
  %t427 = alloca i1
  %t466 = alloca i64
  %t471 = alloca i64
  %t506 = alloca i64
  %t528 = alloca i64
  %t543 = alloca i1
  %t544 = alloca i64
  %t551 = alloca i1
  %t552 = alloca i1
  %t564 = alloca i1
  %t569 = alloca i64
  %t572 = alloca i64
  %t573 = alloca i64
  %t588 = alloca i64
  %t595 = alloca i64
  %t598 = alloca i64
  %t606 = alloca i64
  %t619 = alloca i64
  %t645 = alloca i64
  %t648 = alloca i64
  %t658 = alloca ptr
  %t659 = alloca i64
  %t662 = alloca i64
  %t664 = alloca ptr
  %t676 = alloca i64
  %t687 = alloca ptr
  %t690 = alloca i64
  %t706 = alloca i64
  %t707 = alloca i1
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
  call void @up_str_mark_shared(ptr %t95)
  call void @up_str_promote(ptr %t95, i32 %t1)
  store ptr %t95, ptr %t96
  store i64 80, ptr %t97
  %t98 = load i1, ptr %t7
  br i1 %t98, label %then_20, label %endif_22
then_20:
  store i64 443, ptr %t97
  br label %endif_22
endif_22:
  %t99 = load ptr, ptr %t53
  %t100 = call i1 @up_str_starts_with(ptr %t99, ptr @.us_rt_http_core.25)
  br i1 %t100, label %then_23, label %else_24
then_23:
  %t101 = call i32 @up_scope_enter()
  %t102 = load ptr, ptr %t53
  %t103 = call i64 @up_str_index_of(ptr %t102, ptr @.us_rt_http_core.26)
  store i64 %t103, ptr %t104
  %t105 = load i64, ptr %t104
  %t106 = icmp sle i64 %t105, 1
  br i1 %t106, label %then_26, label %endif_28
then_26:
  %t107 = call i32 @up_scope_enter()
  %t108 = call i64 @up_bytes_alloc(i64 0)
  %t109 = call i64 @up_http_res_make(i64 0, i64 %t108, ptr @.us_rt_http_core.27)
  %t110 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t109, i32 %t110)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t109
endif_28:
  %t111 = load ptr, ptr %t53
  %t112 = load i64, ptr %t104
  %t113 = call ptr @up_str_slice(ptr %t111, i64 1, i64 %t112)
  %t114 = load ptr, ptr %t96
  %t115 = call ptr @up_str_overwrite(ptr %t114, ptr %t113, i32 %t1, i1 0)
  store ptr %t115, ptr %t96
  %t116 = load i64, ptr %t104
  %t117 = add i64 %t116, 1
  %t118 = load ptr, ptr %t53
  %t119 = call i64 @up_str_len(ptr %t118)
  %t120 = icmp slt i64 %t117, %t119
  br i1 %t120, label %then_29, label %endif_31
then_29:
  %t121 = call i32 @up_scope_enter()
  %t122 = load ptr, ptr %t53
  %t123 = load i64, ptr %t104
  %t124 = add i64 %t123, 1
  %t125 = call i64 @up_str_byte_at_i64(ptr %t122, i64 %t124)
  %t126 = icmp eq i64 %t125, 58
  br i1 %t126, label %then_32, label %else_33
then_32:
  %t127 = call i32 @up_scope_enter()
  %t128 = load ptr, ptr %t53
  %t129 = load i64, ptr %t104
  %t130 = add i64 %t129, 2
  %t131 = load ptr, ptr %t53
  %t132 = call i64 @up_str_len(ptr %t131)
  %t133 = call ptr @up_str_slice(ptr %t128, i64 %t130, i64 %t132)
  %t134 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t133)
  store i64 %t134, ptr %t97
  call void @up_scope_exit(i32 %t127)
  br label %endif_34
else_33:
  %t135 = call i32 @up_scope_enter()
  %t136 = call i64 @up_bytes_alloc(i64 0)
  %t137 = call i64 @up_http_res_make(i64 0, i64 %t136, ptr @.us_rt_http_core.28)
  %t138 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t137, i32 %t138)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t137
endif_34:
  call void @up_scope_exit(i32 %t121)
  br label %endif_31
endif_31:
  call void @up_scope_exit(i32 %t101)
  br label %endif_25
else_24:
  %t139 = call i32 @up_scope_enter()
  %t140 = load ptr, ptr %t53
  %t141 = call i64 @up_str_index_of(ptr %t140, ptr @.us_rt_http_core.29)
  store i64 %t141, ptr %t142
  %t143 = load i64, ptr %t142
  %t144 = icmp sgt i64 %t143, 0
  br i1 %t144, label %then_35, label %endif_37
then_35:
  %t145 = call i32 @up_scope_enter()
  %t146 = load ptr, ptr %t53
  %t147 = load i64, ptr %t142
  %t148 = call ptr @up_str_slice(ptr %t146, i64 0, i64 %t147)
  %t149 = load ptr, ptr %t96
  %t150 = call ptr @up_str_overwrite(ptr %t149, ptr %t148, i32 %t1, i1 0)
  store ptr %t150, ptr %t96
  %t151 = load ptr, ptr %t53
  %t152 = load i64, ptr %t142
  %t153 = add i64 %t152, 1
  %t154 = load ptr, ptr %t53
  %t155 = call i64 @up_str_len(ptr %t154)
  %t156 = call ptr @up_str_slice(ptr %t151, i64 %t153, i64 %t155)
  %t157 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t156)
  store i64 %t157, ptr %t97
  call void @up_scope_exit(i32 %t145)
  br label %endif_37
endif_37:
  call void @up_scope_exit(i32 %t139)
  br label %endif_25
endif_25:
  %t160 = load ptr, ptr %t96
  %t162 = call i32 @strcmp(ptr %t160, ptr @.us_rt_http_core.30)
  %t161 = icmp eq i32 %t162, 0
  store i1 %t161, ptr %t159
  br i1 %t161, label %send_39, label %srhs_38
srhs_38:
  %t163 = load i64, ptr %t97
  %t164 = icmp sle i64 %t163, 0
  store i1 %t164, ptr %t159
  br label %send_39
send_39:
  %t165 = load i1, ptr %t159
  store i1 %t165, ptr %t158
  br i1 %t165, label %send_41, label %srhs_40
srhs_40:
  %t166 = load i64, ptr %t97
  %t167 = icmp sgt i64 %t166, 65535
  store i1 %t167, ptr %t158
  br label %send_41
send_41:
  %t168 = load i1, ptr %t158
  br i1 %t168, label %then_42, label %endif_44
then_42:
  %t169 = call i32 @up_scope_enter()
  %t170 = call i64 @up_bytes_alloc(i64 0)
  %t171 = call i64 @up_http_res_make(i64 0, i64 %t170, ptr @.us_rt_http_core.31)
  %t172 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t171, i32 %t172)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t171
endif_44:
  %t175 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t175)
  %t176 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t175)
  store i1 %t176, ptr %t174
  br i1 %t176, label %send_46, label %srhs_45
srhs_45:
  %t177 = load ptr, ptr %t54
  call void @up_str_mark_shared(ptr %t177)
  %t178 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t177)
  store i1 %t178, ptr %t174
  br label %send_46
send_46:
  %t179 = load i1, ptr %t174
  store i1 %t179, ptr %t173
  br i1 %t179, label %send_48, label %srhs_47
srhs_47:
  %t180 = load ptr, ptr %t53
  call void @up_str_mark_shared(ptr %t180)
  %t181 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t180)
  store i1 %t181, ptr %t173
  br label %send_48
send_48:
  %t182 = load i1, ptr %t173
  br i1 %t182, label %then_49, label %endif_51
then_49:
  %t183 = call i32 @up_scope_enter()
  %t184 = call i64 @up_bytes_alloc(i64 0)
  %t185 = call i64 @up_http_res_make(i64 0, i64 %t184, ptr @.us_rt_http_core.32)
  %t186 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t185, i32 %t186)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t185
endif_51:
  %t187 = load i64, ptr %t6
  store i64 %t187, ptr %t188
  %t189 = load i64, ptr %t188
  %t190 = icmp sle i64 %t189, 0
  br i1 %t190, label %then_52, label %endif_54
then_52:
  store i64 30000, ptr %t188
  br label %endif_54
endif_54:
  %t191 = load ptr, ptr %t96
  %t192 = load i64, ptr %t97
  %t193 = load i64, ptr %t188
  %t194 = call i64 @up_net_connect_timeout(ptr %t191, i64 %t192, i64 %t193)
  store i64 %t194, ptr %t195
  %t196 = load i64, ptr %t195
  %t197 = icmp slt i64 %t196, 0
  br i1 %t197, label %then_55, label %endif_57
then_55:
  %t198 = call i32 @up_scope_enter()
  %t199 = call i64 @up_bytes_alloc(i64 0)
  %t200 = call i64 @up_http_res_make(i64 0, i64 %t199, ptr @.us_rt_http_core.33)
  %t201 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t200, i32 %t201)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t200
endif_57:
  %t202 = load i64, ptr %t195
  %t203 = load i64, ptr %t188
  %t204 = load i64, ptr %t188
  %t205 = call i1 @up_net_set_timeout(i64 %t202, i64 %t203, i64 %t204)
  %t206 = call i64 @up_strbuf_new()
  store i64 %t206, ptr %t207
  %t208 = load i64, ptr %t207
  %t209 = load ptr, ptr %t2
  %t210 = call i64 @up_strbuf_append(i64 %t208, ptr %t209)
  %t211 = load i64, ptr %t207
  %t212 = call i64 @up_strbuf_append(i64 %t211, ptr @.us_rt_http_core.34)
  %t213 = load i64, ptr %t207
  %t214 = load ptr, ptr %t54
  %t215 = call i64 @up_strbuf_append(i64 %t213, ptr %t214)
  %t216 = load i64, ptr %t207
  %t217 = call i64 @up_strbuf_append(i64 %t216, ptr @.us_rt_http_core.35)
  %t218 = load i64, ptr %t207
  %t219 = load ptr, ptr %t53
  %t220 = call i64 @up_strbuf_append(i64 %t218, ptr %t219)
  %t221 = load i64, ptr %t207
  %t222 = call i64 @up_strbuf_append(i64 %t221, ptr @.us_rt_http_core.36)
  store i1 false, ptr %t223
  store i1 false, ptr %t224
  %t225 = load i64, ptr %t4
  %t226 = call i64 @up_gmap_keys(i64 %t225, i64 8)
  store i64 %t226, ptr %t227
  %t228 = load i64, ptr %t227
  %t229 = call i64 @up_list_len(i64 %t228, i32 214, i32 1)
  store i64 0, ptr %t230
  br label %fcond_58
fcond_58:
  %t232 = load i64, ptr %t230
  %t233 = icmp slt i64 %t232, %t229
  br i1 %t233, label %fbody_59, label %fend_61
fbody_59:
  store i64 %t232, ptr %t231
  %t234 = call i32 @up_scope_enter()
  %t235 = load i64, ptr %t227
  %t236 = load i64, ptr %t231
  %t237 = call ptr @up_list_elem_ptr_8(i64 %t235, i64 %t236, i32 215, i32 1)
  %t238 = load i64, ptr %t237, !tbaa !20
  %t239 = inttoptr i64 %t238 to ptr
  call void @up_str_mark_shared(ptr %t239)
  call void @up_str_promote(ptr %t239, i32 %t234)
  store ptr %t239, ptr %t240
  %t241 = load ptr, ptr %t240
  %t242 = call ptr @up_str_to_lower(ptr %t241)
  call void @up_str_promote(ptr %t242, i32 %t234)
  store ptr %t242, ptr %t243
  %t245 = load ptr, ptr %t243
  %t247 = call i32 @strcmp(ptr %t245, ptr @.us_rt_http_core.37)
  %t246 = icmp eq i32 %t247, 0
  store i1 %t246, ptr %t244
  br i1 %t246, label %send_63, label %srhs_62
srhs_62:
  %t248 = load ptr, ptr %t243
  %t250 = call i32 @strcmp(ptr %t248, ptr @.us_rt_http_core.38)
  %t249 = icmp eq i32 %t250, 0
  store i1 %t249, ptr %t244
  br label %send_63
send_63:
  %t251 = load i1, ptr %t244
  br i1 %t251, label %then_64, label %endif_66
then_64:
  call void @up_scope_exit(i32 %t234)
  br label %fstep_60
endif_66:
  %t252 = load ptr, ptr %t243
  %t254 = call i32 @strcmp(ptr %t252, ptr @.us_rt_http_core.39)
  %t253 = icmp eq i32 %t254, 0
  br i1 %t253, label %then_67, label %endif_69
then_67:
  store i1 true, ptr %t223
  br label %endif_69
endif_69:
  %t255 = load ptr, ptr %t243
  %t257 = call i32 @strcmp(ptr %t255, ptr @.us_rt_http_core.40)
  %t256 = icmp eq i32 %t257, 0
  br i1 %t256, label %then_70, label %endif_72
then_70:
  store i1 true, ptr %t224
  br label %endif_72
endif_72:
  %t258 = load i64, ptr %t4
  %t259 = load ptr, ptr %t240
  %t260 = ptrtoint ptr %t259 to i64
  %t261 = call i64 @up_gmap_get(i64 %t258, i64 %t260)
  %t262 = inttoptr i64 %t261 to ptr
  call void @up_str_mark_shared(ptr %t262)
  call void @up_str_promote(ptr %t262, i32 %t234)
  store ptr %t262, ptr %t263
  %t267 = load ptr, ptr %t240
  %t268 = call i64 @up_str_len(ptr %t267)
  %t269 = icmp eq i64 %t268, 0
  store i1 %t269, ptr %t266
  br i1 %t269, label %send_74, label %srhs_73
srhs_73:
  %t270 = load ptr, ptr %t240
  call void @up_str_mark_shared(ptr %t270)
  %t271 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t270)
  store i1 %t271, ptr %t266
  br label %send_74
send_74:
  %t272 = load i1, ptr %t266
  store i1 %t272, ptr %t265
  br i1 %t272, label %send_76, label %srhs_75
srhs_75:
  %t273 = load ptr, ptr %t240
  %t274 = call i1 @up_str_contains(ptr %t273, ptr @.us_rt_http_core.41)
  store i1 %t274, ptr %t265
  br label %send_76
send_76:
  %t275 = load i1, ptr %t265
  store i1 %t275, ptr %t264
  br i1 %t275, label %send_78, label %srhs_77
srhs_77:
  %t276 = load ptr, ptr %t263
  call void @up_str_mark_shared(ptr %t276)
  %t277 = call i1 @up_rt_http_core_rtHttpHasCrlf(ptr %t276)
  store i1 %t277, ptr %t264
  br label %send_78
send_78:
  %t278 = load i1, ptr %t264
  br i1 %t278, label %then_79, label %endif_81
then_79:
  call void @up_scope_exit(i32 %t234)
  br label %fstep_60
endif_81:
  %t279 = load i64, ptr %t207
  %t280 = load ptr, ptr %t240
  %t281 = call i64 @up_strbuf_append(i64 %t279, ptr %t280)
  %t282 = load i64, ptr %t207
  %t283 = call i64 @up_strbuf_append(i64 %t282, ptr @.us_rt_http_core.42)
  %t284 = load i64, ptr %t207
  %t285 = load ptr, ptr %t263
  %t286 = call i64 @up_strbuf_append(i64 %t284, ptr %t285)
  %t287 = load i64, ptr %t207
  %t288 = call i64 @up_strbuf_append(i64 %t287, ptr @.us_rt_http_core.43)
  call void @up_scope_exit(i32 %t234)
  br label %fstep_60
fstep_60:
  %t289 = load i64, ptr %t230
  %t290 = add i64 %t289, 1
  store i64 %t290, ptr %t230
  br label %fcond_58
fend_61:
  %t291 = load i1, ptr %t223
  %t292 = xor i1 %t291, true
  br i1 %t292, label %then_82, label %endif_84
then_82:
  %t293 = load i64, ptr %t207
  %t294 = call i64 @up_strbuf_append(i64 %t293, ptr @.us_rt_http_core.44)
  br label %endif_84
endif_84:
  %t296 = load i1, ptr %t224
  %t297 = xor i1 %t296, true
  store i1 %t297, ptr %t295
  br i1 %t297, label %srhs_85, label %send_86
srhs_85:
  %t301 = load ptr, ptr %t5
  %t302 = call i64 @up_str_len(ptr %t301)
  %t303 = icmp sgt i64 %t302, 0
  store i1 %t303, ptr %t300
  br i1 %t303, label %send_88, label %srhs_87
srhs_87:
  %t304 = load ptr, ptr %t2
  %t306 = call i32 @strcmp(ptr %t304, ptr @.us_rt_http_core.45)
  %t305 = icmp eq i32 %t306, 0
  store i1 %t305, ptr %t300
  br label %send_88
send_88:
  %t307 = load i1, ptr %t300
  store i1 %t307, ptr %t299
  br i1 %t307, label %send_90, label %srhs_89
srhs_89:
  %t308 = load ptr, ptr %t2
  %t310 = call i32 @strcmp(ptr %t308, ptr @.us_rt_http_core.46)
  %t309 = icmp eq i32 %t310, 0
  store i1 %t309, ptr %t299
  br label %send_90
send_90:
  %t311 = load i1, ptr %t299
  store i1 %t311, ptr %t298
  br i1 %t311, label %send_92, label %srhs_91
srhs_91:
  %t312 = load ptr, ptr %t2
  %t314 = call i32 @strcmp(ptr %t312, ptr @.us_rt_http_core.47)
  %t313 = icmp eq i32 %t314, 0
  store i1 %t313, ptr %t298
  br label %send_92
send_92:
  %t315 = load i1, ptr %t298
  store i1 %t315, ptr %t295
  br label %send_86
send_86:
  %t316 = load i1, ptr %t295
  br i1 %t316, label %then_93, label %endif_95
then_93:
  %t317 = call i32 @up_scope_enter()
  %t318 = load i64, ptr %t207
  %t319 = call i64 @up_strbuf_append(i64 %t318, ptr @.us_rt_http_core.48)
  %t320 = load i64, ptr %t207
  %t321 = load ptr, ptr %t5
  %t322 = call i64 @up_str_len(ptr %t321)
  %t323 = call ptr @up_int_to_str(i64 %t322)
  %t324 = call i64 @up_strbuf_append(i64 %t320, ptr %t323)
  %t325 = load i64, ptr %t207
  %t326 = call i64 @up_strbuf_append(i64 %t325, ptr @.us_rt_http_core.49)
  call void @up_scope_exit(i32 %t317)
  br label %endif_95
endif_95:
  %t327 = load i64, ptr %t207
  %t328 = call i64 @up_strbuf_append(i64 %t327, ptr @.us_rt_http_core.50)
  %t329 = load i64, ptr %t207
  %t330 = load ptr, ptr %t5
  %t331 = call i64 @up_strbuf_append(i64 %t329, ptr %t330)
  %t332 = load i64, ptr %t207
  %t333 = call ptr @up_strbuf_str(i64 %t332)
  %t334 = call i64 @up_bytes_from_str(ptr %t333)
  call void @up_mark_shared(i64 %t334)
  call void @up_promote(i64 %t334, i32 %t1)
  store i64 %t334, ptr %t335
  %t336 = call i64 @up_bytebuf_new(i64 4096)
  store i64 %t336, ptr %t337
  store i64 67108864, ptr %t338
  %t339 = load i1, ptr %t7
  %t340 = xor i1 %t339, true
  br i1 %t340, label %then_96, label %else_97
then_96:
  %t341 = load i64, ptr %t195
  %t342 = load i64, ptr %t335
  %t343 = call i64 @up_net_write_bytes_fd(i64 %t341, i64 %t342)
  br label %wcond_99
wcond_99:
  br i1 true, label %wbody_100, label %wend_101
wbody_100:
  %t344 = load i64, ptr %t195
  %t345 = call i64 @up_net_read_bytes_fd(i64 %t344, i64 16384)
  call void @up_mark_shared(i64 %t345)
  call void @up_promote(i64 %t345, i32 %t1)
  store i64 %t345, ptr %t346
  %t347 = load i64, ptr %t346
  %t348 = call i64 @up_bytes_len(i64 %t347)
  %t349 = icmp sle i64 %t348, 0
  br i1 %t349, label %then_102, label %endif_104
then_102:
  br label %wend_101
endif_104:
  %t350 = load i64, ptr %t337
  %t351 = call i64 @up_bytebuf_len(i64 %t350)
  %t352 = load i64, ptr %t346
  %t353 = call i64 @up_bytes_len(i64 %t352)
  %t354 = add i64 %t351, %t353
  %t355 = load i64, ptr %t338
  %t356 = icmp sgt i64 %t354, %t355
  br i1 %t356, label %then_105, label %endif_107
then_105:
  br label %wend_101
endif_107:
  %t357 = load i64, ptr %t337
  %t358 = load i64, ptr %t346
  %t359 = call i64 @up_bytebuf_push_bytes(i64 %t357, i64 %t358)
  br label %wcond_99
wend_101:
  %t360 = load i64, ptr %t195
  %t361 = call i64 @up_net_close_fd(i64 %t360)
  br label %endif_98
else_97:
  %t362 = call i32 @up_scope_enter()
  %t363 = call i64 @up_rt_http_core_rtHttpOpenSsl()
  store i64 %t363, ptr %t364
  %t365 = load i64, ptr %t364
  %t366 = call i1 @up_dynlib_is_valid(i64 %t365)
  %t367 = xor i1 %t366, true
  br i1 %t367, label %then_108, label %endif_110
then_108:
  %t368 = call i32 @up_scope_enter()
  %t369 = load i64, ptr %t195
  %t370 = call i64 @up_net_close_fd(i64 %t369)
  %t371 = call i64 @up_bytes_alloc(i64 0)
  %t372 = call i64 @up_http_res_make(i64 0, i64 %t371, ptr @.us_rt_http_core.51)
  %t373 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t372, i32 %t373)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t372
endif_110:
  %t374 = load i64, ptr %t364
  %t375 = call i64 @up_dynlib_sym(i64 %t374, ptr @.us_rt_http_core.52)
  store i64 %t375, ptr %t376
  %t377 = load i64, ptr %t364
  %t378 = call i64 @up_dynlib_sym(i64 %t377, ptr @.us_rt_http_core.53)
  store i64 %t378, ptr %t379
  %t380 = load i64, ptr %t364
  %t381 = call i64 @up_dynlib_sym(i64 %t380, ptr @.us_rt_http_core.54)
  store i64 %t381, ptr %t382
  %t383 = load i64, ptr %t364
  %t384 = call i64 @up_dynlib_sym(i64 %t383, ptr @.us_rt_http_core.55)
  store i64 %t384, ptr %t385
  %t386 = load i64, ptr %t364
  %t387 = call i64 @up_dynlib_sym(i64 %t386, ptr @.us_rt_http_core.56)
  store i64 %t387, ptr %t388
  %t389 = load i64, ptr %t364
  %t390 = call i64 @up_dynlib_sym(i64 %t389, ptr @.us_rt_http_core.57)
  store i64 %t390, ptr %t391
  %t392 = load i64, ptr %t364
  %t393 = call i64 @up_dynlib_sym(i64 %t392, ptr @.us_rt_http_core.58)
  store i64 %t393, ptr %t394
  %t395 = load i64, ptr %t364
  %t396 = call i64 @up_dynlib_sym(i64 %t395, ptr @.us_rt_http_core.59)
  store i64 %t396, ptr %t397
  %t398 = load i64, ptr %t364
  %t399 = call i64 @up_dynlib_sym(i64 %t398, ptr @.us_rt_http_core.60)
  store i64 %t399, ptr %t400
  %t401 = load i64, ptr %t364
  %t402 = call i64 @up_dynlib_sym(i64 %t401, ptr @.us_rt_http_core.61)
  store i64 %t402, ptr %t403
  %t404 = load i64, ptr %t364
  %t405 = call i64 @up_dynlib_sym(i64 %t404, ptr @.us_rt_http_core.62)
  store i64 %t405, ptr %t406
  %t407 = load i64, ptr %t364
  %t408 = call i64 @up_dynlib_sym(i64 %t407, ptr @.us_rt_http_core.63)
  store i64 %t408, ptr %t409
  %t410 = load i64, ptr %t364
  %t411 = call i64 @up_dynlib_sym(i64 %t410, ptr @.us_rt_http_core.64)
  store i64 %t411, ptr %t412
  %t413 = load i64, ptr %t364
  %t414 = call i64 @up_dynlib_sym(i64 %t413, ptr @.us_rt_http_core.65)
  store i64 %t414, ptr %t415
  %t416 = load i64, ptr %t364
  %t417 = call i64 @up_dynlib_sym(i64 %t416, ptr @.us_rt_http_core.66)
  store i64 %t417, ptr %t418
  %t428 = load i64, ptr %t376
  %t429 = icmp eq i64 %t428, 0
  store i1 %t429, ptr %t427
  br i1 %t429, label %send_112, label %srhs_111
srhs_111:
  %t430 = load i64, ptr %t379
  %t431 = icmp eq i64 %t430, 0
  store i1 %t431, ptr %t427
  br label %send_112
send_112:
  %t432 = load i1, ptr %t427
  store i1 %t432, ptr %t426
  br i1 %t432, label %send_114, label %srhs_113
srhs_113:
  %t433 = load i64, ptr %t385
  %t434 = icmp eq i64 %t433, 0
  store i1 %t434, ptr %t426
  br label %send_114
send_114:
  %t435 = load i1, ptr %t426
  store i1 %t435, ptr %t425
  br i1 %t435, label %send_116, label %srhs_115
srhs_115:
  %t436 = load i64, ptr %t388
  %t437 = icmp eq i64 %t436, 0
  store i1 %t437, ptr %t425
  br label %send_116
send_116:
  %t438 = load i1, ptr %t425
  store i1 %t438, ptr %t424
  br i1 %t438, label %send_118, label %srhs_117
srhs_117:
  %t439 = load i64, ptr %t391
  %t440 = icmp eq i64 %t439, 0
  store i1 %t440, ptr %t424
  br label %send_118
send_118:
  %t441 = load i1, ptr %t424
  store i1 %t441, ptr %t423
  br i1 %t441, label %send_120, label %srhs_119
srhs_119:
  %t442 = load i64, ptr %t400
  %t443 = icmp eq i64 %t442, 0
  store i1 %t443, ptr %t423
  br label %send_120
send_120:
  %t444 = load i1, ptr %t423
  store i1 %t444, ptr %t422
  br i1 %t444, label %send_122, label %srhs_121
srhs_121:
  %t445 = load i64, ptr %t403
  %t446 = icmp eq i64 %t445, 0
  store i1 %t446, ptr %t422
  br label %send_122
send_122:
  %t447 = load i1, ptr %t422
  store i1 %t447, ptr %t421
  br i1 %t447, label %send_124, label %srhs_123
srhs_123:
  %t448 = load i64, ptr %t409
  %t449 = icmp eq i64 %t448, 0
  store i1 %t449, ptr %t421
  br label %send_124
send_124:
  %t450 = load i1, ptr %t421
  store i1 %t450, ptr %t420
  br i1 %t450, label %send_126, label %srhs_125
srhs_125:
  %t451 = load i64, ptr %t412
  %t452 = icmp eq i64 %t451, 0
  store i1 %t452, ptr %t420
  br label %send_126
send_126:
  %t453 = load i1, ptr %t420
  store i1 %t453, ptr %t419
  br i1 %t453, label %send_128, label %srhs_127
srhs_127:
  %t454 = load i64, ptr %t415
  %t455 = icmp eq i64 %t454, 0
  store i1 %t455, ptr %t419
  br label %send_128
send_128:
  %t456 = load i1, ptr %t419
  br i1 %t456, label %then_129, label %endif_131
then_129:
  %t457 = call i32 @up_scope_enter()
  %t458 = load i64, ptr %t195
  %t459 = call i64 @up_net_close_fd(i64 %t458)
  %t460 = call i64 @up_bytes_alloc(i64 0)
  %t461 = call i64 @up_http_res_make(i64 0, i64 %t460, ptr @.us_rt_http_core.67)
  %t462 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t461, i32 %t462)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t461
endif_131:
  %t463 = load i64, ptr %t364
  %t464 = load i64, ptr %t376
  %t465 = call i64 @up_dynlib_call0(i64 %t463, i64 %t464)
  store i64 %t465, ptr %t466
  %t467 = load i64, ptr %t364
  %t468 = load i64, ptr %t379
  %t469 = load i64, ptr %t466
  %t470 = call i64 @up_dynlib_call1(i64 %t467, i64 %t468, i64 %t469)
  store i64 %t470, ptr %t471
  %t472 = load i64, ptr %t471
  %t473 = icmp eq i64 %t472, 0
  br i1 %t473, label %then_132, label %endif_134
then_132:
  %t474 = call i32 @up_scope_enter()
  %t475 = load i64, ptr %t195
  %t476 = call i64 @up_net_close_fd(i64 %t475)
  %t477 = call i64 @up_bytes_alloc(i64 0)
  %t478 = call i64 @up_http_res_make(i64 0, i64 %t477, ptr @.us_rt_http_core.68)
  %t479 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t478, i32 %t479)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t478
endif_134:
  %t480 = load i64, ptr %t364
  %t481 = load i64, ptr %t385
  %t482 = load i64, ptr %t471
  %t483 = call i64 @up_dynlib_call1(i64 %t480, i64 %t481, i64 %t482)
  %t484 = call i64 @up_rt_http_core_rtSextI32(i64 %t483)
  %t485 = icmp ne i64 %t484, 1
  br i1 %t485, label %then_135, label %endif_137
then_135:
  %t486 = call i32 @up_scope_enter()
  %t487 = load i64, ptr %t382
  %t488 = icmp ne i64 %t487, 0
  br i1 %t488, label %then_138, label %endif_140
then_138:
  %t489 = load i64, ptr %t364
  %t490 = load i64, ptr %t382
  %t491 = load i64, ptr %t471
  %t492 = call i64 @up_dynlib_call1(i64 %t489, i64 %t490, i64 %t491)
  br label %endif_140
endif_140:
  %t493 = load i64, ptr %t195
  %t494 = call i64 @up_net_close_fd(i64 %t493)
  %t495 = call i64 @up_bytes_alloc(i64 0)
  %t496 = call i64 @up_http_res_make(i64 0, i64 %t495, ptr @.us_rt_http_core.69)
  %t497 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t496, i32 %t497)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t496
endif_137:
  %t498 = load i64, ptr %t364
  %t499 = load i64, ptr %t388
  %t500 = load i64, ptr %t471
  %t501 = call i64 @up_dynlib_call3(i64 %t498, i64 %t499, i64 %t500, i64 1, i64 0)
  %t502 = load i64, ptr %t364
  %t503 = load i64, ptr %t391
  %t504 = load i64, ptr %t471
  %t505 = call i64 @up_dynlib_call1(i64 %t502, i64 %t503, i64 %t504)
  store i64 %t505, ptr %t506
  %t507 = load i64, ptr %t506
  %t508 = icmp eq i64 %t507, 0
  br i1 %t508, label %then_141, label %endif_143
then_141:
  %t509 = call i32 @up_scope_enter()
  %t510 = load i64, ptr %t382
  %t511 = icmp ne i64 %t510, 0
  br i1 %t511, label %then_144, label %endif_146
then_144:
  %t512 = load i64, ptr %t364
  %t513 = load i64, ptr %t382
  %t514 = load i64, ptr %t471
  %t515 = call i64 @up_dynlib_call1(i64 %t512, i64 %t513, i64 %t514)
  br label %endif_146
endif_146:
  %t516 = load i64, ptr %t195
  %t517 = call i64 @up_net_close_fd(i64 %t516)
  %t518 = call i64 @up_bytes_alloc(i64 0)
  %t519 = call i64 @up_http_res_make(i64 0, i64 %t518, ptr @.us_rt_http_core.70)
  %t520 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t519, i32 %t520)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t519
endif_143:
  %t521 = load i64, ptr %t364
  %t522 = load i64, ptr %t397
  %t523 = load i64, ptr %t506
  %t524 = load i64, ptr %t195
  %t525 = call i64 @up_dynlib_call2(i64 %t521, i64 %t522, i64 %t523, i64 %t524)
  %t526 = load ptr, ptr %t96
  %t527 = ptrtoint ptr %t526 to i64
  store i64 %t527, ptr %t528
  %t529 = load i64, ptr %t406
  %t530 = icmp ne i64 %t529, 0
  br i1 %t530, label %then_147, label %endif_149
then_147:
  %t531 = load i64, ptr %t364
  %t532 = load i64, ptr %t406
  %t533 = load i64, ptr %t506
  %t534 = load i64, ptr %t528
  %t535 = call i64 @up_dynlib_call4(i64 %t531, i64 %t532, i64 %t533, i64 55, i64 0, i64 %t534)
  br label %endif_149
endif_149:
  %t536 = load i64, ptr %t364
  %t537 = load i64, ptr %t400
  %t538 = load i64, ptr %t506
  %t539 = load i64, ptr %t528
  %t540 = call i64 @up_dynlib_call2(i64 %t536, i64 %t537, i64 %t538, i64 %t539)
  %t541 = call i64 @up_rt_http_core_rtSextI32(i64 %t540)
  %t542 = icmp eq i64 %t541, 1
  store i1 %t542, ptr %t543
  store i64 0, ptr %t544
  %t545 = load i1, ptr %t543
  br i1 %t545, label %then_150, label %endif_152
then_150:
  %t546 = load i64, ptr %t364
  %t547 = load i64, ptr %t409
  %t548 = load i64, ptr %t506
  %t549 = call i64 @up_dynlib_call1(i64 %t546, i64 %t547, i64 %t548)
  %t550 = call i64 @up_rt_http_core_rtSextI32(i64 %t549)
  store i64 %t550, ptr %t544
  br label %endif_152
endif_152:
  %t553 = load i1, ptr %t543
  store i1 %t553, ptr %t552
  br i1 %t553, label %srhs_153, label %send_154
srhs_153:
  %t554 = load i64, ptr %t544
  %t555 = icmp eq i64 %t554, 1
  store i1 %t555, ptr %t552
  br label %send_154
send_154:
  %t556 = load i1, ptr %t552
  store i1 %t556, ptr %t551
  br i1 %t556, label %srhs_155, label %send_156
srhs_155:
  %t557 = load i64, ptr %t364
  %t558 = load i64, ptr %t403
  %t559 = load i64, ptr %t506
  %t560 = call i64 @up_dynlib_call1(i64 %t557, i64 %t558, i64 %t559)
  %t561 = call i64 @up_rt_http_core_rtSextI32(i64 %t560)
  %t562 = icmp eq i64 %t561, 0
  store i1 %t562, ptr %t551
  br label %send_156
send_156:
  %t563 = load i1, ptr %t551
  store i1 %t563, ptr %t564
  %t565 = load i1, ptr %t564
  br i1 %t565, label %then_157, label %endif_159
then_157:
  %t566 = call i32 @up_scope_enter()
  %t567 = load i64, ptr %t335
  %t568 = call i64 @up_c_bytes_ptr(i64 %t567)
  store i64 %t568, ptr %t569
  %t570 = load i64, ptr %t335
  %t571 = call i64 @up_bytes_len(i64 %t570)
  store i64 %t571, ptr %t572
  store i64 0, ptr %t573
  br label %wcond_160
wcond_160:
  %t574 = load i64, ptr %t573
  %t575 = load i64, ptr %t572
  %t576 = icmp slt i64 %t574, %t575
  br i1 %t576, label %wbody_161, label %wend_162
wbody_161:
  %t577 = load i64, ptr %t364
  %t578 = load i64, ptr %t412
  %t579 = load i64, ptr %t506
  %t580 = load i64, ptr %t569
  %t581 = load i64, ptr %t573
  %t582 = add i64 %t580, %t581
  %t583 = load i64, ptr %t572
  %t584 = load i64, ptr %t573
  %t585 = sub i64 %t583, %t584
  %t586 = call i64 @up_dynlib_call3(i64 %t577, i64 %t578, i64 %t579, i64 %t582, i64 %t585)
  %t587 = call i64 @up_rt_http_core_rtSextI32(i64 %t586)
  store i64 %t587, ptr %t588
  %t589 = load i64, ptr %t588
  %t590 = icmp sle i64 %t589, 0
  br i1 %t590, label %then_163, label %endif_165
then_163:
  br label %wend_162
endif_165:
  %t591 = load i64, ptr %t588
  %t592 = load i64, ptr %t573
  %t593 = add i64 %t592, %t591
  store i64 %t593, ptr %t573
  br label %wcond_160
wend_162:
  %t594 = call i64 @up_bytes_alloc(i64 16384)
  call void @up_mark_shared(i64 %t594)
  call void @up_promote(i64 %t594, i32 %t566)
  store i64 %t594, ptr %t595
  %t596 = load i64, ptr %t595
  %t597 = call i64 @up_c_bytes_ptr(i64 %t596)
  store i64 %t597, ptr %t598
  br label %wcond_166
wcond_166:
  br i1 true, label %wbody_167, label %wend_168
wbody_167:
  %t599 = call i32 @up_scope_enter()
  %t600 = load i64, ptr %t364
  %t601 = load i64, ptr %t415
  %t602 = load i64, ptr %t506
  %t603 = load i64, ptr %t598
  %t604 = call i64 @up_dynlib_call3(i64 %t600, i64 %t601, i64 %t602, i64 %t603, i64 16384)
  %t605 = call i64 @up_rt_http_core_rtSextI32(i64 %t604)
  store i64 %t605, ptr %t606
  %t607 = load i64, ptr %t606
  %t608 = icmp sle i64 %t607, 0
  br i1 %t608, label %then_169, label %endif_171
then_169:
  call void @up_scope_exit(i32 %t599)
  br label %wend_168
endif_171:
  %t609 = load i64, ptr %t337
  %t610 = call i64 @up_bytebuf_len(i64 %t609)
  %t611 = load i64, ptr %t606
  %t612 = add i64 %t610, %t611
  %t613 = load i64, ptr %t338
  %t614 = icmp sgt i64 %t612, %t613
  br i1 %t614, label %then_172, label %endif_174
then_172:
  call void @up_scope_exit(i32 %t599)
  br label %wend_168
endif_174:
  %t615 = call i32 @up_scope_enter()
  %t616 = load i64, ptr %t595
  %t617 = load i64, ptr %t606
  %t618 = call i64 @up_bytes_slice(i64 %t616, i64 0, i64 %t617)
  store i64 %t618, ptr %t619
  %t620 = load i64, ptr %t337
  %t621 = load i64, ptr %t619
  %t622 = call i64 @up_bytebuf_push_bytes(i64 %t620, i64 %t621)
  call void @up_scope_exit(i32 %t615)
  call void @up_scope_exit(i32 %t599)
  br label %wcond_166
wend_168:
  %t623 = load i64, ptr %t418
  %t624 = icmp ne i64 %t623, 0
  br i1 %t624, label %then_175, label %endif_177
then_175:
  %t625 = load i64, ptr %t364
  %t626 = load i64, ptr %t418
  %t627 = load i64, ptr %t506
  %t628 = call i64 @up_dynlib_call1(i64 %t625, i64 %t626, i64 %t627)
  br label %endif_177
endif_177:
  call void @up_scope_exit(i32 %t566)
  br label %endif_159
endif_159:
  %t629 = load i64, ptr %t394
  %t630 = icmp ne i64 %t629, 0
  br i1 %t630, label %then_178, label %endif_180
then_178:
  %t631 = load i64, ptr %t364
  %t632 = load i64, ptr %t394
  %t633 = load i64, ptr %t506
  %t634 = call i64 @up_dynlib_call1(i64 %t631, i64 %t632, i64 %t633)
  br label %endif_180
endif_180:
  %t635 = load i64, ptr %t382
  %t636 = icmp ne i64 %t635, 0
  br i1 %t636, label %then_181, label %endif_183
then_181:
  %t637 = load i64, ptr %t364
  %t638 = load i64, ptr %t382
  %t639 = load i64, ptr %t471
  %t640 = call i64 @up_dynlib_call1(i64 %t637, i64 %t638, i64 %t639)
  br label %endif_183
endif_183:
  %t641 = load i64, ptr %t195
  %t642 = call i64 @up_net_close_fd(i64 %t641)
  call void @up_scope_exit(i32 %t362)
  br label %endif_98
endif_98:
  %t643 = load i64, ptr %t337
  %t644 = call i64 @up_bytebuf_to_bytes(i64 %t643)
  call void @up_mark_shared(i64 %t644)
  call void @up_promote(i64 %t644, i32 %t1)
  store i64 %t644, ptr %t645
  %t646 = load i64, ptr %t645
  %t647 = call i64 @up_rt_http_core_rtHttpFindHeaderEnd(i64 %t646)
  store i64 %t647, ptr %t648
  %t649 = load i64, ptr %t648
  %t650 = icmp slt i64 %t649, 0
  br i1 %t650, label %then_184, label %endif_186
then_184:
  %t651 = load i64, ptr %t645
  %t652 = call i64 @up_http_res_make(i64 0, i64 %t651, ptr @.us_rt_http_core.71)
  %t653 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t652, i32 %t653)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t652
endif_186:
  %t654 = load i64, ptr %t645
  %t655 = load i64, ptr %t648
  %t656 = call i64 @up_bytes_slice(i64 %t654, i64 0, i64 %t655)
  %t657 = call ptr @up_bytes_to_str(i64 %t656)
  store ptr %t657, ptr %t658
  store i64 0, ptr %t659
  %t660 = load ptr, ptr %t658
  %t661 = call i64 @up_str_index_of(ptr %t660, ptr @.us_rt_http_core.72)
  store i64 %t661, ptr %t662
  %t663 = load ptr, ptr %t658
  call void @up_str_mark_shared(ptr %t663)
  call void @up_str_promote(ptr %t663, i32 %t1)
  store ptr %t663, ptr %t664
  %t665 = load i64, ptr %t662
  %t666 = icmp sge i64 %t665, 0
  br i1 %t666, label %then_187, label %endif_189
then_187:
  %t667 = call i32 @up_scope_enter()
  %t668 = load ptr, ptr %t658
  %t669 = load i64, ptr %t662
  %t670 = call ptr @up_str_slice(ptr %t668, i64 0, i64 %t669)
  %t671 = call ptr @up_str_trim(ptr %t670)
  %t672 = load ptr, ptr %t664
  %t673 = call ptr @up_str_overwrite(ptr %t672, ptr %t671, i32 %t1, i1 0)
  store ptr %t673, ptr %t664
  call void @up_scope_exit(i32 %t667)
  br label %endif_189
endif_189:
  %t674 = load ptr, ptr %t664
  %t675 = call i64 @up_str_index_of(ptr %t674, ptr @.us_rt_http_core.73)
  store i64 %t675, ptr %t676
  %t677 = load i64, ptr %t676
  %t678 = icmp sge i64 %t677, 0
  br i1 %t678, label %then_190, label %endif_192
then_190:
  %t679 = call i32 @up_scope_enter()
  %t680 = load ptr, ptr %t664
  %t681 = load i64, ptr %t676
  %t682 = add i64 %t681, 1
  %t683 = load ptr, ptr %t664
  %t684 = call i64 @up_str_len(ptr %t683)
  %t685 = call ptr @up_str_slice(ptr %t680, i64 %t682, i64 %t684)
  %t686 = call ptr @up_str_trim(ptr %t685)
  call void @up_str_promote(ptr %t686, i32 %t679)
  store ptr %t686, ptr %t687
  %t688 = load ptr, ptr %t687
  %t689 = call i64 @up_str_index_of(ptr %t688, ptr @.us_rt_http_core.74)
  store i64 %t689, ptr %t690
  %t691 = load i64, ptr %t690
  %t692 = icmp sgt i64 %t691, 0
  br i1 %t692, label %then_193, label %else_194
then_193:
  %t693 = call i32 @up_scope_enter()
  %t694 = load ptr, ptr %t687
  %t695 = load i64, ptr %t690
  %t696 = call ptr @up_str_slice(ptr %t694, i64 0, i64 %t695)
  %t697 = call i64 @up_str_to_int(ptr %t696)
  store i64 %t697, ptr %t659
  call void @up_scope_exit(i32 %t693)
  br label %endif_195
else_194:
  %t698 = load ptr, ptr %t687
  %t699 = call i64 @up_str_to_int(ptr %t698)
  store i64 %t699, ptr %t659
  br label %endif_195
endif_195:
  call void @up_scope_exit(i32 %t679)
  br label %endif_192
endif_192:
  %t700 = load i64, ptr %t645
  %t701 = load i64, ptr %t648
  %t702 = add i64 %t701, 4
  %t703 = load i64, ptr %t645
  %t704 = call i64 @up_bytes_len(i64 %t703)
  %t705 = call i64 @up_bytes_slice(i64 %t700, i64 %t702, i64 %t704)
  store i64 %t705, ptr %t706
  %t708 = load ptr, ptr %t658
  %t709 = call ptr @up_str_to_lower(ptr %t708)
  %t710 = call i1 @up_str_contains(ptr %t709, ptr @.us_rt_http_core.75)
  store i1 %t710, ptr %t707
  br i1 %t710, label %srhs_196, label %send_197
srhs_196:
  %t711 = load ptr, ptr %t658
  %t712 = call ptr @up_str_to_lower(ptr %t711)
  %t713 = call i1 @up_str_contains(ptr %t712, ptr @.us_rt_http_core.76)
  store i1 %t713, ptr %t707
  br label %send_197
send_197:
  %t714 = load i1, ptr %t707
  br i1 %t714, label %then_198, label %endif_200
then_198:
  %t715 = call i32 @up_scope_enter()
  %t716 = load i64, ptr %t706
  %t717 = call i64 @up_rt_http_core_rtHttpDecodeChunked(i64 %t716)
  call void @up_mark_shared(i64 %t717)
  %t718 = load i64, ptr %t706
  call void @up_overwrite(i64 %t718, i64 %t717, i32 %t1)
  store i64 %t717, ptr %t706
  call void @up_scope_exit(i32 %t715)
  br label %endif_200
endif_200:
  %t719 = load i64, ptr %t659
  %t720 = load i64, ptr %t706
  %t721 = load ptr, ptr %t658
  %t722 = call i64 @up_http_res_make(i64 %t719, i64 %t720, ptr %t721)
  %t723 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t722, i32 %t723)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t722
}

define internal ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t15 = alloca ptr
  %t18 = alloca i64
  %t21 = alloca i64
  %t23 = alloca i64
  %t24 = alloca i1
  %t27 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_index_of(ptr %t3, ptr @.us_rt_http_core.77)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp slt i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.78, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.78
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
  %t17 = call i64 @up_str_index_of(ptr %t16, ptr @.us_rt_http_core.79)
  store i64 %t17, ptr %t18
  %t19 = load ptr, ptr %t15
  %t20 = call i64 @up_str_index_of(ptr %t19, ptr @.us_rt_http_core.80)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t18
  store i64 %t22, ptr %t23
  %t25 = load i64, ptr %t21
  %t26 = icmp sge i64 %t25, 0
  store i1 %t26, ptr %t24
  br i1 %t26, label %srhs_4, label %send_5
srhs_4:
  %t28 = load i64, ptr %t23
  %t29 = icmp slt i64 %t28, 0
  store i1 %t29, ptr %t27
  br i1 %t29, label %send_7, label %srhs_6
srhs_6:
  %t30 = load i64, ptr %t21
  %t31 = load i64, ptr %t23
  %t32 = icmp slt i64 %t30, %t31
  store i1 %t32, ptr %t27
  br label %send_7
send_7:
  %t33 = load i1, ptr %t27
  store i1 %t33, ptr %t24
  br label %send_5
send_5:
  %t34 = load i1, ptr %t24
  br i1 %t34, label %then_8, label %endif_10
then_8:
  %t35 = load i64, ptr %t21
  store i64 %t35, ptr %t23
  br label %endif_10
endif_10:
  %t36 = load i64, ptr %t23
  %t37 = icmp sge i64 %t36, 0
  br i1 %t37, label %then_11, label %endif_13
then_11:
  %t38 = call i32 @up_scope_enter()
  %t39 = load ptr, ptr %t2
  %t40 = load i64, ptr %t5
  %t41 = add i64 %t40, 3
  %t42 = load i64, ptr %t23
  %t43 = add i64 %t41, %t42
  %t44 = call ptr @up_str_slice(ptr %t39, i64 0, i64 %t43)
  %t45 = call ptr @up_str_to_lower(ptr %t44)
  %t46 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t45, i32 %t46)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t45
endif_13:
  %t47 = load ptr, ptr %t2
  %t48 = call ptr @up_str_to_lower(ptr %t47)
  %t49 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t48, i32 %t49)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t48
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
  %t63 = alloca ptr
  %t64 = alloca i1
  %t78 = alloca i64
  %t88 = alloca ptr
  %t91 = alloca i64
  %t94 = alloca i64
  %t97 = alloca i64
  %t99 = alloca i64
  %t100 = alloca i1
  %t103 = alloca i1
  %t112 = alloca i1
  %t115 = alloca i1
  %t125 = alloca ptr
  %t151 = alloca i64
  %t154 = alloca i64
  %t157 = alloca i64
  %t158 = alloca i64
  %t167 = alloca ptr
  %t170 = alloca ptr
  %t171 = alloca i1
  %t172 = alloca i1
  %t197 = alloca i1
  %t200 = alloca i1
  %t201 = alloca i1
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
  %t54 = call ptr @up_http_res_header(i64 %t53, ptr @.us_rt_http_core.81)
  call void @up_str_mark_shared(ptr %t54)
  call void @up_str_promote(ptr %t54, i32 %t52)
  store ptr %t54, ptr %t55
  %t56 = load ptr, ptr %t55
  %t58 = call i32 @strcmp(ptr %t56, ptr @.us_rt_http_core.82)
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
  call void @up_str_mark_shared(ptr %t61)
  %t62 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t61)
  call void @up_str_mark_shared(ptr %t62)
  call void @up_str_promote(ptr %t62, i32 %t52)
  store ptr %t62, ptr %t63
  %t65 = load ptr, ptr %t55
  %t66 = call i1 @up_str_starts_with(ptr %t65, ptr @.us_rt_http_core.83)
  store i1 %t66, ptr %t64
  br i1 %t66, label %send_22, label %srhs_21
srhs_21:
  %t67 = load ptr, ptr %t55
  %t68 = call i1 @up_str_starts_with(ptr %t67, ptr @.us_rt_http_core.84)
  store i1 %t68, ptr %t64
  br label %send_22
send_22:
  %t69 = load i1, ptr %t64
  br i1 %t69, label %then_23, label %else_24
then_23:
  %t70 = load ptr, ptr %t55
  %t71 = load ptr, ptr %t8
  %t72 = call ptr @up_str_overwrite(ptr %t71, ptr %t70, i32 %t1, i1 1)
  store ptr %t72, ptr %t8
  br label %endif_25
else_24:
  %t73 = load ptr, ptr %t55
  %t74 = call i1 @up_str_starts_with(ptr %t73, ptr @.us_rt_http_core.85)
  br i1 %t74, label %then_26, label %else_27
then_26:
  %t75 = call i32 @up_scope_enter()
  %t76 = load ptr, ptr %t8
  %t77 = call i64 @up_str_index_of(ptr %t76, ptr @.us_rt_http_core.86)
  store i64 %t77, ptr %t78
  %t79 = load i64, ptr %t78
  %t80 = icmp sge i64 %t79, 0
  br i1 %t80, label %then_29, label %endif_31
then_29:
  %t81 = call i32 @up_scope_enter()
  %t82 = load ptr, ptr %t8
  %t83 = load i64, ptr %t78
  %t84 = add i64 %t83, 3
  %t85 = load ptr, ptr %t8
  %t86 = call i64 @up_str_len(ptr %t85)
  %t87 = call ptr @up_str_slice(ptr %t82, i64 %t84, i64 %t86)
  call void @up_str_promote(ptr %t87, i32 %t81)
  store ptr %t87, ptr %t88
  %t89 = load ptr, ptr %t88
  %t90 = call i64 @up_str_index_of(ptr %t89, ptr @.us_rt_http_core.87)
  store i64 %t90, ptr %t91
  %t92 = load ptr, ptr %t88
  %t93 = call i64 @up_str_index_of(ptr %t92, ptr @.us_rt_http_core.88)
  store i64 %t93, ptr %t94
  %t95 = load ptr, ptr %t88
  %t96 = call i64 @up_str_index_of(ptr %t95, ptr @.us_rt_http_core.89)
  store i64 %t96, ptr %t97
  %t98 = load i64, ptr %t91
  store i64 %t98, ptr %t99
  %t101 = load i64, ptr %t94
  %t102 = icmp sge i64 %t101, 0
  store i1 %t102, ptr %t100
  br i1 %t102, label %srhs_32, label %send_33
srhs_32:
  %t104 = load i64, ptr %t99
  %t105 = icmp slt i64 %t104, 0
  store i1 %t105, ptr %t103
  br i1 %t105, label %send_35, label %srhs_34
srhs_34:
  %t106 = load i64, ptr %t94
  %t107 = load i64, ptr %t99
  %t108 = icmp slt i64 %t106, %t107
  store i1 %t108, ptr %t103
  br label %send_35
send_35:
  %t109 = load i1, ptr %t103
  store i1 %t109, ptr %t100
  br label %send_33
send_33:
  %t110 = load i1, ptr %t100
  br i1 %t110, label %then_36, label %endif_38
then_36:
  %t111 = load i64, ptr %t94
  store i64 %t111, ptr %t99
  br label %endif_38
endif_38:
  %t113 = load i64, ptr %t97
  %t114 = icmp sge i64 %t113, 0
  store i1 %t114, ptr %t112
  br i1 %t114, label %srhs_39, label %send_40
srhs_39:
  %t116 = load i64, ptr %t99
  %t117 = icmp slt i64 %t116, 0
  store i1 %t117, ptr %t115
  br i1 %t117, label %send_42, label %srhs_41
srhs_41:
  %t118 = load i64, ptr %t97
  %t119 = load i64, ptr %t99
  %t120 = icmp slt i64 %t118, %t119
  store i1 %t120, ptr %t115
  br label %send_42
send_42:
  %t121 = load i1, ptr %t115
  store i1 %t121, ptr %t112
  br label %send_40
send_40:
  %t122 = load i1, ptr %t112
  br i1 %t122, label %then_43, label %endif_45
then_43:
  %t123 = load i64, ptr %t97
  store i64 %t123, ptr %t99
  br label %endif_45
endif_45:
  %t124 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t124)
  call void @up_str_promote(ptr %t124, i32 %t81)
  store ptr %t124, ptr %t125
  %t126 = load i64, ptr %t99
  %t127 = icmp sge i64 %t126, 0
  br i1 %t127, label %then_46, label %endif_48
then_46:
  %t128 = call i32 @up_scope_enter()
  %t129 = load ptr, ptr %t8
  %t130 = load i64, ptr %t78
  %t131 = add i64 %t130, 3
  %t132 = load i64, ptr %t99
  %t133 = add i64 %t131, %t132
  %t134 = call ptr @up_str_slice(ptr %t129, i64 0, i64 %t133)
  %t135 = load ptr, ptr %t125
  %t136 = call ptr @up_str_overwrite(ptr %t135, ptr %t134, i32 %t81, i1 0)
  store ptr %t136, ptr %t125
  call void @up_scope_exit(i32 %t128)
  br label %endif_48
endif_48:
  %t137 = load ptr, ptr %t125
  %t138 = load ptr, ptr %t55
  %t139 = call ptr @up_str_concat(ptr %t137, ptr %t138)
  %t140 = load ptr, ptr %t8
  %t141 = call ptr @up_str_overwrite(ptr %t140, ptr %t139, i32 %t1, i1 0)
  store ptr %t141, ptr %t8
  call void @up_scope_exit(i32 %t81)
  br label %endif_31
endif_31:
  call void @up_scope_exit(i32 %t75)
  br label %endif_28
else_27:
  %t142 = load i64, ptr %t26
  %t143 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t142, i32 %t143)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t142
endif_28:
  br label %endif_25
endif_25:
  %t144 = load ptr, ptr %t8
  call void @up_str_mark_shared(ptr %t144)
  %t145 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t144)
  %t146 = load ptr, ptr %t63
  %t148 = call i32 @strcmp(ptr %t145, ptr %t146)
  %t147 = icmp ne i32 %t148, 0
  br i1 %t147, label %then_49, label %endif_51
then_49:
  %t149 = call i32 @up_scope_enter()
  %t150 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t150, ptr %t151
  %t152 = load i64, ptr %t14
  %t153 = call i64 @up_gmap_keys(i64 %t152, i64 8)
  store i64 %t153, ptr %t154
  %t155 = load i64, ptr %t154
  %t156 = call i64 @up_list_len(i64 %t155, i32 401, i32 1)
  store i64 0, ptr %t157
  br label %fcond_52
fcond_52:
  %t159 = load i64, ptr %t157
  %t160 = icmp slt i64 %t159, %t156
  br i1 %t160, label %fbody_53, label %fend_55
fbody_53:
  store i64 %t159, ptr %t158
  %t161 = call i32 @up_scope_enter()
  %t162 = load i64, ptr %t154
  %t163 = load i64, ptr %t158
  %t164 = call ptr @up_list_elem_ptr_8(i64 %t162, i64 %t163, i32 402, i32 1)
  %t165 = load i64, ptr %t164, !tbaa !20
  %t166 = inttoptr i64 %t165 to ptr
  call void @up_str_mark_shared(ptr %t166)
  call void @up_str_promote(ptr %t166, i32 %t161)
  store ptr %t166, ptr %t167
  %t168 = load ptr, ptr %t167
  %t169 = call ptr @up_str_to_lower(ptr %t168)
  call void @up_str_promote(ptr %t169, i32 %t161)
  store ptr %t169, ptr %t170
  %t173 = load ptr, ptr %t170
  %t175 = call i32 @strcmp(ptr %t173, ptr @.us_rt_http_core.90)
  %t174 = icmp ne i32 %t175, 0
  store i1 %t174, ptr %t172
  br i1 %t174, label %srhs_56, label %send_57
srhs_56:
  %t176 = load ptr, ptr %t170
  %t178 = call i32 @strcmp(ptr %t176, ptr @.us_rt_http_core.91)
  %t177 = icmp ne i32 %t178, 0
  store i1 %t177, ptr %t172
  br label %send_57
send_57:
  %t179 = load i1, ptr %t172
  store i1 %t179, ptr %t171
  br i1 %t179, label %srhs_58, label %send_59
srhs_58:
  %t180 = load ptr, ptr %t170
  %t182 = call i32 @strcmp(ptr %t180, ptr @.us_rt_http_core.92)
  %t181 = icmp ne i32 %t182, 0
  store i1 %t181, ptr %t171
  br label %send_59
send_59:
  %t183 = load i1, ptr %t171
  br i1 %t183, label %then_60, label %endif_62
then_60:
  %t184 = load i64, ptr %t151
  %t185 = load ptr, ptr %t167
  %t186 = load i64, ptr %t14
  %t187 = load ptr, ptr %t167
  %t188 = ptrtoint ptr %t187 to i64
  %t189 = call i64 @up_gmap_get(i64 %t186, i64 %t188)
  %t190 = inttoptr i64 %t189 to ptr
  %t191 = ptrtoint ptr %t185 to i64
  %t192 = ptrtoint ptr %t190 to i64
  call i64 @up_gmap_set(i64 %t184, i64 %t191, i64 %t192)
  br label %endif_62
endif_62:
  call void @up_scope_exit(i32 %t161)
  br label %fstep_54
fstep_54:
  %t193 = load i64, ptr %t157
  %t194 = add i64 %t193, 1
  store i64 %t194, ptr %t157
  br label %fcond_52
fend_55:
  %t195 = load i64, ptr %t151
  store i64 0, ptr %t151
  %t196 = load i64, ptr %t14
  call void @up_overwrite(i64 %t196, i64 %t195, i32 %t1)
  store i64 %t195, ptr %t14
  call void @up_scope_exit(i32 %t149)
  br label %endif_51
endif_51:
  %t198 = load i64, ptr %t29
  %t199 = icmp eq i64 %t198, 303
  store i1 %t199, ptr %t197
  br i1 %t199, label %send_64, label %srhs_63
srhs_63:
  %t202 = load i64, ptr %t29
  %t203 = icmp eq i64 %t202, 301
  store i1 %t203, ptr %t201
  br i1 %t203, label %send_66, label %srhs_65
srhs_65:
  %t204 = load i64, ptr %t29
  %t205 = icmp eq i64 %t204, 302
  store i1 %t205, ptr %t201
  br label %send_66
send_66:
  %t206 = load i1, ptr %t201
  store i1 %t206, ptr %t200
  br i1 %t206, label %srhs_67, label %send_68
srhs_67:
  %t207 = load ptr, ptr %t10
  %t209 = call i32 @strcmp(ptr %t207, ptr @.us_rt_http_core.93)
  %t208 = icmp eq i32 %t209, 0
  store i1 %t208, ptr %t200
  br label %send_68
send_68:
  %t210 = load i1, ptr %t200
  store i1 %t210, ptr %t197
  br label %send_64
send_64:
  %t211 = load i1, ptr %t197
  br i1 %t211, label %then_69, label %endif_71
then_69:
  %t212 = load ptr, ptr %t10
  %t213 = call ptr @up_str_overwrite(ptr %t212, ptr @.us_rt_http_core.94, i32 %t1, i1 0)
  store ptr %t213, ptr %t10
  %t214 = load ptr, ptr %t12
  %t215 = call ptr @up_str_overwrite(ptr %t214, ptr @.us_rt_http_core.95, i32 %t1, i1 0)
  store ptr %t215, ptr %t12
  br label %endif_71
endif_71:
  call void @up_scope_exit(i32 %t19)
  br label %fstep_3
endif_17:
  %t216 = load i64, ptr %t26
  %t217 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t216, i32 %t217)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t216
fstep_3:
  %t218 = load i64, ptr %t15
  %t219 = add i64 %t218, 1
  store i64 %t219, ptr %t15
  br label %fcond_1
fend_4:
  %t220 = call i64 @up_bytes_alloc(i64 0)
  %t221 = call i64 @up_http_res_make(i64 0, i64 %t220, ptr @.us_rt_http_core.96)
  %t222 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t221, i32 %t222)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t221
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
  %t30 = add i64 %t29, 1
  store i64 %t30, ptr %t13
  br label %fcond_4
fend_7:
  %t31 = load i64, ptr %t11
  %t32 = call ptr @up_strbuf_str(i64 %t31)
  %t33 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t32, i32 %t33)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t32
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
  %t32 = add i64 %t31, 1
  store i64 %t32, ptr %t24
  br label %fcond_9
fend_12:
  %t33 = load i64, ptr %t22
  %t34 = call ptr @up_strbuf_str(i64 %t33)
  %t35 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t34, i32 %t35)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t34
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
  %t33 = trunc i64 %t32 to i8
  %t34 = call i64 @up_strbuf_append_byte(i64 %t31, i8 %t33)
  br label %fstep_12
fstep_12:
  %t35 = load i64, ptr %t27
  %t36 = add i64 %t35, 1
  store i64 %t36, ptr %t27
  br label %fcond_10
fend_13:
  %t37 = load i64, ptr %t23
  %t38 = load ptr, ptr %t2
  %t39 = call i64 @up_strbuf_append(i64 %t37, ptr %t38)
  %t40 = load i64, ptr %t23
  %t41 = call ptr @up_strbuf_str(i64 %t40)
  %t42 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t41, i32 %t42)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t41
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
  %t36 = trunc i64 %t35 to i8
  %t37 = call i64 @up_strbuf_append_byte(i64 %t34, i8 %t36)
  br label %fstep_12
fstep_12:
  %t38 = load i64, ptr %t30
  %t39 = add i64 %t38, 1
  store i64 %t39, ptr %t30
  br label %fcond_10
fend_13:
  %t40 = load i64, ptr %t23
  %t41 = call ptr @up_strbuf_str(i64 %t40)
  %t42 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t41, i32 %t42)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t41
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
  %t16 = trunc i64 %t15 to i8
  %t17 = call i64 @up_strbuf_append_byte(i64 %t14, i8 %t16)
  br label %endif_8
else_7:
  %t18 = load i64, ptr %t2
  %t19 = icmp slt i64 %t18, 2048
  br i1 %t19, label %then_9, label %else_10
then_9:
  %t20 = load i64, ptr %t11
  %t21 = load i64, ptr %t2
  %t23 = and i64 6, 63
  %t22 = ashr i64 %t21, %t23
  %t24 = or i64 192, %t22
  %t25 = trunc i64 %t24 to i8
  %t26 = call i64 @up_strbuf_append_byte(i64 %t20, i8 %t25)
  %t27 = load i64, ptr %t11
  %t28 = load i64, ptr %t2
  %t29 = and i64 %t28, 63
  %t30 = or i64 128, %t29
  %t31 = trunc i64 %t30 to i8
  %t32 = call i64 @up_strbuf_append_byte(i64 %t27, i8 %t31)
  br label %endif_11
else_10:
  %t33 = load i64, ptr %t2
  %t34 = icmp slt i64 %t33, 65536
  br i1 %t34, label %then_12, label %else_13
then_12:
  %t35 = load i64, ptr %t11
  %t36 = load i64, ptr %t2
  %t38 = and i64 12, 63
  %t37 = ashr i64 %t36, %t38
  %t39 = or i64 224, %t37
  %t40 = trunc i64 %t39 to i8
  %t41 = call i64 @up_strbuf_append_byte(i64 %t35, i8 %t40)
  %t42 = load i64, ptr %t11
  %t43 = load i64, ptr %t2
  %t45 = and i64 6, 63
  %t44 = ashr i64 %t43, %t45
  %t46 = and i64 %t44, 63
  %t47 = or i64 128, %t46
  %t48 = trunc i64 %t47 to i8
  %t49 = call i64 @up_strbuf_append_byte(i64 %t42, i8 %t48)
  %t50 = load i64, ptr %t11
  %t51 = load i64, ptr %t2
  %t52 = and i64 %t51, 63
  %t53 = or i64 128, %t52
  %t54 = trunc i64 %t53 to i8
  %t55 = call i64 @up_strbuf_append_byte(i64 %t50, i8 %t54)
  br label %endif_14
else_13:
  %t56 = load i64, ptr %t11
  %t57 = load i64, ptr %t2
  %t59 = and i64 18, 63
  %t58 = ashr i64 %t57, %t59
  %t60 = or i64 240, %t58
  %t61 = trunc i64 %t60 to i8
  %t62 = call i64 @up_strbuf_append_byte(i64 %t56, i8 %t61)
  %t63 = load i64, ptr %t11
  %t64 = load i64, ptr %t2
  %t66 = and i64 12, 63
  %t65 = ashr i64 %t64, %t66
  %t67 = and i64 %t65, 63
  %t68 = or i64 128, %t67
  %t69 = trunc i64 %t68 to i8
  %t70 = call i64 @up_strbuf_append_byte(i64 %t63, i8 %t69)
  %t71 = load i64, ptr %t11
  %t72 = load i64, ptr %t2
  %t74 = and i64 6, 63
  %t73 = ashr i64 %t72, %t74
  %t75 = and i64 %t73, 63
  %t76 = or i64 128, %t75
  %t77 = trunc i64 %t76 to i8
  %t78 = call i64 @up_strbuf_append_byte(i64 %t71, i8 %t77)
  %t79 = load i64, ptr %t11
  %t80 = load i64, ptr %t2
  %t81 = and i64 %t80, 63
  %t82 = or i64 128, %t81
  %t83 = trunc i64 %t82 to i8
  %t84 = call i64 @up_strbuf_append_byte(i64 %t79, i8 %t83)
  br label %endif_14
endif_14:
  br label %endif_11
endif_11:
  br label %endif_8
endif_8:
  %t85 = load i64, ptr %t11
  %t86 = call ptr @up_strbuf_str(i64 %t85)
  %t87 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t86, i32 %t87)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t86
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
  %t43 = alloca i64
  %t44 = alloca i64
  %t54 = alloca i64
  %t57 = alloca i64
  %t58 = alloca i64
  %t61 = alloca i64
  %t73 = alloca i64
  %t80 = alloca i64
  %t88 = alloca i64
  %t90 = alloca i64
  %t124 = alloca i64
  %t125 = alloca i64
  %t137 = alloca i64
  %t138 = alloca i64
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
  %t40 = add i64 %t39, 1
  store i64 %t40, ptr %t30
  br label %fcond_7
fend_10:
  %t41 = load i64, ptr %t6
  %t42 = add i64 %t41, 1
  store i64 1, ptr %t43
  br label %fcond_11
fcond_11:
  %t45 = load i64, ptr %t43
  %t46 = icmp slt i64 %t45, %t42
  br i1 %t46, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t45, ptr %t44
  %t47 = load i64, ptr %t27
  %t48 = load i64, ptr %t44
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t47, i64 0, i32 185, i32 1)
  store i64 %t48, ptr %t49, !tbaa !20
  %t50 = load %UpSpan, ptr %t19
  %t51 = load i64, ptr %t44
  %t52 = sub i64 %t51, 1
  %t53 = call i64 @up_span_byte_at(%UpSpan %t50, i64 %t52, i32 186, i32 1)
  store i64 %t53, ptr %t54
  %t55 = load i64, ptr %t9
  %t56 = add i64 %t55, 1
  store i64 1, ptr %t57
  br label %fcond_15
fcond_15:
  %t59 = load i64, ptr %t57
  %t60 = icmp slt i64 %t59, %t56
  br i1 %t60, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t59, ptr %t58
  store i64 1, ptr %t61
  %t62 = load i64, ptr %t54
  %t63 = load %UpSpan, ptr %t23
  %t64 = load i64, ptr %t58
  %t65 = sub i64 %t64, 1
  %t66 = call i64 @up_span_byte_at(%UpSpan %t63, i64 %t65, i32 189, i32 1)
  %t67 = icmp eq i64 %t62, %t66
  br i1 %t67, label %then_19, label %endif_21
then_19:
  store i64 0, ptr %t61
  br label %endif_21
endif_21:
  %t68 = load i64, ptr %t25
  %t69 = load i64, ptr %t58
  %t70 = call ptr @up_list_elem_ptr_8(i64 %t68, i64 %t69, i32 190, i32 1)
  %t71 = load i64, ptr %t70, !tbaa !20
  %t72 = add i64 %t71, 1
  store i64 %t72, ptr %t73
  %t74 = load i64, ptr %t27
  %t75 = load i64, ptr %t58
  %t76 = sub i64 %t75, 1
  %t77 = call ptr @up_list_elem_ptr_8(i64 %t74, i64 %t76, i32 191, i32 1)
  %t78 = load i64, ptr %t77, !tbaa !20
  %t79 = add i64 %t78, 1
  store i64 %t79, ptr %t80
  %t81 = load i64, ptr %t25
  %t82 = load i64, ptr %t58
  %t83 = sub i64 %t82, 1
  %t84 = call ptr @up_list_elem_ptr_8(i64 %t81, i64 %t83, i32 192, i32 1)
  %t85 = load i64, ptr %t84, !tbaa !20
  %t86 = load i64, ptr %t61
  %t87 = add i64 %t85, %t86
  store i64 %t87, ptr %t88
  %t89 = load i64, ptr %t73
  store i64 %t89, ptr %t90
  %t91 = load i64, ptr %t80
  %t92 = load i64, ptr %t90
  %t93 = icmp slt i64 %t91, %t92
  br i1 %t93, label %then_22, label %endif_24
then_22:
  %t94 = load i64, ptr %t80
  store i64 %t94, ptr %t90
  br label %endif_24
endif_24:
  %t95 = load i64, ptr %t88
  %t96 = load i64, ptr %t90
  %t97 = icmp slt i64 %t95, %t96
  br i1 %t97, label %then_25, label %endif_27
then_25:
  %t98 = load i64, ptr %t88
  store i64 %t98, ptr %t90
  br label %endif_27
endif_27:
  %t99 = load i64, ptr %t27
  %t100 = load i64, ptr %t58
  %t101 = load i64, ptr %t90
  %t102 = call ptr @up_list_elem_ptr_8(i64 %t99, i64 %t100, i32 196, i32 1)
  store i64 %t101, ptr %t102, !tbaa !20
  br label %fstep_17
fstep_17:
  %t103 = load i64, ptr %t57
  %t104 = add i64 %t103, 1
  store i64 %t104, ptr %t57
  br label %fcond_15
fend_18:
  %t105 = load i64, ptr %t9
  %t106 = add i64 %t105, 1
  %t107 = load i64, ptr %t25
  %t108 = call ptr @up_deref_exact(i64 %t107, i32 2147483647, i32 198, i32 1)
  %t109 = getelementptr %UpList, ptr %t108, i32 0, i32 0
  %t110 = getelementptr %UpList, ptr %t108, i32 0, i32 1
  %t111 = load ptr, ptr %t109, !tbaa !15
  %t112 = load i64, ptr %t110, !tbaa !15
  %t113 = load i64, ptr %t27
  %t114 = call ptr @up_deref_exact(i64 %t113, i32 2147483647, i32 198, i32 1)
  %t115 = getelementptr %UpList, ptr %t114, i32 0, i32 0
  %t116 = getelementptr %UpList, ptr %t114, i32 0, i32 1
  %t117 = load ptr, ptr %t115, !tbaa !15
  %t118 = load i64, ptr %t116, !tbaa !15
  %t119 = icmp sge i64 0, 0
  %t120 = icmp sle i64 %t106, %t112
  %t121 = and i1 %t119, %t120
  %t122 = icmp sle i64 %t106, %t118
  %t123 = and i1 %t121, %t122
  br i1 %t123, label %fver_fast_28, label %fver_slow_29
fver_fast_28:
  store i64 0, ptr %t124
  br label %fcond_31
fcond_31:
  %t126 = load i64, ptr %t124
  %t127 = icmp slt i64 %t126, %t106
  br i1 %t127, label %fbody_32, label %fver_join_30
fbody_32:
  store i64 %t126, ptr %t125
  %t128 = load i64, ptr %t25
  %t129 = load i64, ptr %t125
  %t130 = load i64, ptr %t27
  %t131 = load i64, ptr %t125
  %t132 = getelementptr inbounds i64, ptr %t117, i64 %t131
  %t133 = load i64, ptr %t132, !tbaa !20
  %t134 = getelementptr inbounds i64, ptr %t111, i64 %t129
  store i64 %t133, ptr %t134, !tbaa !20
  br label %fstep_33
fstep_33:
  %t135 = load i64, ptr %t124
  %t136 = add nuw nsw i64 %t135, 1
  store i64 %t136, ptr %t124
  br label %fcond_31
fver_slow_29:
  store i64 0, ptr %t137
  br label %fcond_34
fcond_34:
  %t139 = load i64, ptr %t137
  %t140 = icmp slt i64 %t139, %t106
  br i1 %t140, label %fbody_35, label %fver_join_30
fbody_35:
  store i64 %t139, ptr %t138
  %t141 = load i64, ptr %t25
  %t142 = load i64, ptr %t138
  %t143 = load i64, ptr %t27
  %t144 = load i64, ptr %t138
  %t145 = call ptr @up_raw_elem_ptr_8(ptr %t117, i64 %t118, i64 %t144, i32 199, i32 1)
  %t146 = load i64, ptr %t145, !tbaa !20
  %t147 = call ptr @up_raw_elem_ptr_8(ptr %t111, i64 %t112, i64 %t142, i32 199, i32 1)
  store i64 %t146, ptr %t147, !tbaa !20
  br label %fstep_36
fstep_36:
  %t148 = load i64, ptr %t137
  %t149 = add i64 %t148, 1
  store i64 %t149, ptr %t137
  br label %fcond_34
fver_join_30:
  br label %fstep_13
fstep_13:
  %t150 = load i64, ptr %t43
  %t151 = add i64 %t150, 1
  store i64 %t151, ptr %t43
  br label %fcond_11
fend_14:
  %t152 = load i64, ptr %t25
  %t153 = load i64, ptr %t9
  %t154 = call ptr @up_list_elem_ptr_8(i64 %t152, i64 %t153, i32 202, i32 1)
  %t155 = load i64, ptr %t154, !tbaa !20
  call void @up_scope_exit(i32 %t1)
  ret i64 %t155
}

