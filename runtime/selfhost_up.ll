; Auto-generated from runtime/up/*.up by `up build-runtime` (v0.3.0 self-hosted runtime)
; Source of truth: runtime/up/*.up — do not hand-edit.

; === Self-hosted runtime module: runtime/up/bits.up ===
define internal i64 @up_bits_popcount(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t13 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 6148914691236517205, ptr %t2
  store i64 3689348814741910323, ptr %t3
  store i64 1085102592571150095, ptr %t4
  store i64 72340172838076673, ptr %t5
  %t6 = load i64, ptr %t1
  %t7 = load i64, ptr %t1
  %t9 = and i64 1, 63
  %t8 = lshr i64 %t7, %t9
  %t10 = load i64, ptr %t2
  %t11 = and i64 %t8, %t10
  %t12 = sub i64 %t6, %t11
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t13
  %t15 = load i64, ptr %t3
  %t16 = and i64 %t14, %t15
  %t17 = load i64, ptr %t13
  %t19 = and i64 2, 63
  %t18 = lshr i64 %t17, %t19
  %t20 = load i64, ptr %t3
  %t21 = and i64 %t18, %t20
  %t22 = add i64 %t16, %t21
  store i64 %t22, ptr %t13
  %t23 = load i64, ptr %t13
  %t24 = load i64, ptr %t13
  %t26 = and i64 4, 63
  %t25 = lshr i64 %t24, %t26
  %t27 = add i64 %t23, %t25
  %t28 = load i64, ptr %t4
  %t29 = and i64 %t27, %t28
  store i64 %t29, ptr %t13
  %t30 = load i64, ptr %t13
  %t31 = load i64, ptr %t5
  %t32 = mul i64 %t30, %t31
  %t34 = and i64 56, 63
  %t33 = lshr i64 %t32, %t34
  ret i64 %t33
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
  %t9 = and i64 32, 63
  %t8 = lshr i64 %t7, %t9
  %t10 = icmp eq i64 %t8, 0
  br i1 %t10, label %then_4, label %endif_6
then_4:
  %t11 = load i64, ptr %t4
  %t12 = add i64 %t11, 32
  store i64 %t12, ptr %t4
  %t13 = load i64, ptr %t6
  %t15 = and i64 32, 63
  %t14 = shl i64 %t13, %t15
  store i64 %t14, ptr %t6
  br label %endif_6
endif_6:
  %t16 = load i64, ptr %t6
  %t18 = and i64 48, 63
  %t17 = lshr i64 %t16, %t18
  %t19 = icmp eq i64 %t17, 0
  br i1 %t19, label %then_7, label %endif_9
then_7:
  %t20 = load i64, ptr %t4
  %t21 = add i64 %t20, 16
  store i64 %t21, ptr %t4
  %t22 = load i64, ptr %t6
  %t24 = and i64 16, 63
  %t23 = shl i64 %t22, %t24
  store i64 %t23, ptr %t6
  br label %endif_9
endif_9:
  %t25 = load i64, ptr %t6
  %t27 = and i64 56, 63
  %t26 = lshr i64 %t25, %t27
  %t28 = icmp eq i64 %t26, 0
  br i1 %t28, label %then_10, label %endif_12
then_10:
  %t29 = load i64, ptr %t4
  %t30 = add i64 %t29, 8
  store i64 %t30, ptr %t4
  %t31 = load i64, ptr %t6
  %t33 = and i64 8, 63
  %t32 = shl i64 %t31, %t33
  store i64 %t32, ptr %t6
  br label %endif_12
endif_12:
  %t34 = load i64, ptr %t6
  %t36 = and i64 60, 63
  %t35 = lshr i64 %t34, %t36
  %t37 = icmp eq i64 %t35, 0
  br i1 %t37, label %then_13, label %endif_15
then_13:
  %t38 = load i64, ptr %t4
  %t39 = add i64 %t38, 4
  store i64 %t39, ptr %t4
  %t40 = load i64, ptr %t6
  %t42 = and i64 4, 63
  %t41 = shl i64 %t40, %t42
  store i64 %t41, ptr %t6
  br label %endif_15
endif_15:
  %t43 = load i64, ptr %t6
  %t45 = and i64 62, 63
  %t44 = lshr i64 %t43, %t45
  %t46 = icmp eq i64 %t44, 0
  br i1 %t46, label %then_16, label %endif_18
then_16:
  %t47 = load i64, ptr %t4
  %t48 = add i64 %t47, 2
  store i64 %t48, ptr %t4
  %t49 = load i64, ptr %t6
  %t51 = and i64 2, 63
  %t50 = shl i64 %t49, %t51
  store i64 %t50, ptr %t6
  br label %endif_18
endif_18:
  %t52 = load i64, ptr %t6
  %t54 = and i64 63, 63
  %t53 = lshr i64 %t52, %t54
  %t55 = icmp eq i64 %t53, 0
  br i1 %t55, label %then_19, label %endif_21
then_19:
  %t56 = load i64, ptr %t4
  %t57 = add i64 %t56, 1
  store i64 %t57, ptr %t4
  br label %endif_21
endif_21:
  %t58 = load i64, ptr %t4
  ret i64 %t58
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
  %t14 = and i64 32, 63
  %t13 = lshr i64 %t12, %t14
  store i64 %t13, ptr %t6
  br label %endif_6
endif_6:
  %t15 = load i64, ptr %t6
  %t16 = and i64 %t15, 65535
  %t17 = icmp eq i64 %t16, 0
  br i1 %t17, label %then_7, label %endif_9
then_7:
  %t18 = load i64, ptr %t4
  %t19 = add i64 %t18, 16
  store i64 %t19, ptr %t4
  %t20 = load i64, ptr %t6
  %t22 = and i64 16, 63
  %t21 = lshr i64 %t20, %t22
  store i64 %t21, ptr %t6
  br label %endif_9
endif_9:
  %t23 = load i64, ptr %t6
  %t24 = and i64 %t23, 255
  %t25 = icmp eq i64 %t24, 0
  br i1 %t25, label %then_10, label %endif_12
then_10:
  %t26 = load i64, ptr %t4
  %t27 = add i64 %t26, 8
  store i64 %t27, ptr %t4
  %t28 = load i64, ptr %t6
  %t30 = and i64 8, 63
  %t29 = lshr i64 %t28, %t30
  store i64 %t29, ptr %t6
  br label %endif_12
endif_12:
  %t31 = load i64, ptr %t6
  %t32 = and i64 %t31, 15
  %t33 = icmp eq i64 %t32, 0
  br i1 %t33, label %then_13, label %endif_15
then_13:
  %t34 = load i64, ptr %t4
  %t35 = add i64 %t34, 4
  store i64 %t35, ptr %t4
  %t36 = load i64, ptr %t6
  %t38 = and i64 4, 63
  %t37 = lshr i64 %t36, %t38
  store i64 %t37, ptr %t6
  br label %endif_15
endif_15:
  %t39 = load i64, ptr %t6
  %t40 = and i64 %t39, 3
  %t41 = icmp eq i64 %t40, 0
  br i1 %t41, label %then_16, label %endif_18
then_16:
  %t42 = load i64, ptr %t4
  %t43 = add i64 %t42, 2
  store i64 %t43, ptr %t4
  %t44 = load i64, ptr %t6
  %t46 = and i64 2, 63
  %t45 = lshr i64 %t44, %t46
  store i64 %t45, ptr %t6
  br label %endif_18
endif_18:
  %t47 = load i64, ptr %t6
  %t48 = and i64 %t47, 1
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
  %t17 = and i64 %t15, 63
  %t16 = lshr i64 %t13, %t17
  %t18 = or i64 %t11, %t16
  ret i64 %t18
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
  %t12 = and i64 %t10, 63
  %t11 = lshr i64 %t9, %t12
  %t13 = load i64, ptr %t1
  %t14 = load i64, ptr %t5
  %t15 = sub i64 64, %t14
  %t17 = and i64 %t15, 63
  %t16 = shl i64 %t13, %t17
  %t18 = or i64 %t11, %t16
  ret i64 %t18
}

define internal i64 @up_bits_bswap32(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t6 = alloca i64
  %t13 = alloca i64
  %t20 = alloca i64
  %t25 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = and i64 %t2, 255
  %t5 = and i64 24, 63
  %t4 = shl i64 %t3, %t5
  store i64 %t4, ptr %t6
  %t7 = load i64, ptr %t1
  %t9 = and i64 8, 63
  %t8 = lshr i64 %t7, %t9
  %t10 = and i64 %t8, 255
  %t12 = and i64 16, 63
  %t11 = shl i64 %t10, %t12
  store i64 %t11, ptr %t13
  %t14 = load i64, ptr %t1
  %t16 = and i64 16, 63
  %t15 = lshr i64 %t14, %t16
  %t17 = and i64 %t15, 255
  %t19 = and i64 8, 63
  %t18 = shl i64 %t17, %t19
  store i64 %t18, ptr %t20
  %t21 = load i64, ptr %t1
  %t23 = and i64 24, 63
  %t22 = lshr i64 %t21, %t23
  %t24 = and i64 %t22, 255
  store i64 %t24, ptr %t25
  %t26 = load i64, ptr %t6
  %t27 = load i64, ptr %t13
  %t28 = or i64 %t26, %t27
  %t29 = load i64, ptr %t20
  %t30 = or i64 %t28, %t29
  %t31 = load i64, ptr %t25
  %t32 = or i64 %t30, %t31
  ret i64 %t32
}

define internal i64 @up_bits_bswap64(i64 %p0) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  %t9 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = call i64 @up_bits_bswap32(i64 %t2)
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t1
  %t7 = and i64 32, 63
  %t6 = lshr i64 %t5, %t7
  %t8 = call i64 @up_bits_bswap32(i64 %t6)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t4
  %t12 = and i64 32, 63
  %t11 = shl i64 %t10, %t12
  %t13 = load i64, ptr %t9
  %t14 = or i64 %t11, %t13
  ret i64 %t14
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
  %t9 = and i64 %t7, 63
  %t8 = lshr i64 %t6, %t9
  %t10 = and i64 %t8, 1
  %t11 = icmp ne i64 %t10, 0
  ret i1 %t11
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
  %t4 = alloca i1
  %t5 = alloca i1
  %t18 = alloca i64
  %t26 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  store i64 %p2, ptr %t3
  %t6 = load i64, ptr %t2
  %t7 = icmp slt i64 %t6, 0
  store i1 %t7, ptr %t5
  br i1 %t7, label %send_2, label %srhs_1
srhs_1:
  %t8 = load i64, ptr %t2
  %t9 = icmp sge i64 %t8, 64
  store i1 %t9, ptr %t5
  br label %send_2
send_2:
  %t10 = load i1, ptr %t5
  store i1 %t10, ptr %t4
  br i1 %t10, label %send_4, label %srhs_3
srhs_3:
  %t11 = load i64, ptr %t3
  %t12 = icmp sle i64 %t11, 0
  store i1 %t12, ptr %t4
  br label %send_4
send_4:
  %t13 = load i1, ptr %t4
  br i1 %t13, label %then_5, label %endif_7
then_5:
  ret i64 0
endif_7:
  %t14 = load i64, ptr %t1
  %t15 = load i64, ptr %t2
  %t17 = and i64 %t15, 63
  %t16 = lshr i64 %t14, %t17
  store i64 %t16, ptr %t18
  %t19 = load i64, ptr %t3
  %t20 = icmp sge i64 %t19, 64
  br i1 %t20, label %then_8, label %endif_10
then_8:
  %t21 = load i64, ptr %t18
  ret i64 %t21
endif_10:
  %t22 = load i64, ptr %t3
  %t24 = and i64 %t22, 63
  %t23 = shl i64 1, %t24
  %t25 = sub i64 %t23, 1
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t18
  %t28 = load i64, ptr %t26
  %t29 = and i64 %t27, %t28
  ret i64 %t29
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
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 21, i32 1)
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
  %t24 = call i64 @up_span_byte_at(%UpSpan %t21, i64 %t23, i32 23, i32 1)
  %t25 = call i64 @up_rt_crypto_core_rtHexNibble(i64 %t24)
  store i64 %t25, ptr %t26
  %t27 = load %UpSpan, ptr %t15
  %t28 = load i64, ptr %t18
  %t29 = mul i64 %t28, 2
  %t30 = add i64 %t29, 1
  %t31 = call i64 @up_span_byte_at(%UpSpan %t27, i64 %t30, i32 24, i32 1)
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

define internal i64 @up_bytes_fnv1a64(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t3 = alloca i64
  %t6 = alloca i64
  %t12 = alloca i64
  %t14 = alloca i64
  %t15 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = sub i64 0, 3750763034362895579
  store i64 %t2, ptr %t3
  %t4 = load i64, ptr %t1
  %t5 = call i64 @up_bytes_len(i64 %t4)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = icmp sle i64 %t7, 0
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = load i64, ptr %t3
  ret i64 %t9
endif_3:
  %t10 = load i64, ptr %t1
  %t11 = call i64 @up_c_bytes_ptr(i64 %t10)
  store i64 %t11, ptr %t12
  %t13 = load i64, ptr %t6
  store i64 0, ptr %t14
  br label %fcond_4
fcond_4:
  %t16 = load i64, ptr %t14
  %t17 = icmp slt i64 %t16, %t13
  br i1 %t17, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t16, ptr %t15
  %t18 = load i64, ptr %t3
  %t19 = load i64, ptr %t12
  %t20 = load i64, ptr %t15
  %t21 = call i64 @up_ptr_read_u8(i64 %t19, i64 %t20)
  %t22 = xor i64 %t18, %t21
  %t23 = mul i64 %t22, 1099511628211
  store i64 %t23, ptr %t3
  br label %fstep_6
fstep_6:
  %t24 = load i64, ptr %t14
  %t25 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t24, i64 1)
  %t26 = extractvalue {i64, i1} %t25, 0
  %t27 = extractvalue {i64, i1} %t25, 1
  store i64 %t26, ptr %t14
  br i1 %t27, label %fend_7, label %fcond_4
fend_7:
  %t28 = load i64, ptr %t3
  ret i64 %t28
}

define internal i64 @up_bytes_fnv1a32_slice(i64 %p0, i64 %p1, i64 %p2) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t8 = alloca i1
  %t9 = alloca i1
  %t23 = alloca i64
  %t25 = alloca i64
  %t33 = alloca i64
  %t36 = alloca i64
  %t39 = alloca i64
  %t40 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  store i64 %p2, ptr %t3
  store i64 2166136261, ptr %t4
  %t5 = load i64, ptr %t1
  %t6 = call i64 @up_bytes_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t10 = load i64, ptr %t2
  %t11 = icmp slt i64 %t10, 0
  store i1 %t11, ptr %t9
  br i1 %t11, label %send_2, label %srhs_1
srhs_1:
  %t12 = load i64, ptr %t3
  %t13 = icmp sle i64 %t12, 0
  store i1 %t13, ptr %t9
  br label %send_2
send_2:
  %t14 = load i1, ptr %t9
  store i1 %t14, ptr %t8
  br i1 %t14, label %send_4, label %srhs_3
srhs_3:
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t7
  %t17 = icmp sge i64 %t15, %t16
  store i1 %t17, ptr %t8
  br label %send_4
send_4:
  %t18 = load i1, ptr %t8
  br i1 %t18, label %then_5, label %endif_7
then_5:
  %t19 = load i64, ptr %t4
  ret i64 %t19
endif_7:
  %t20 = load i64, ptr %t7
  %t21 = load i64, ptr %t2
  %t22 = sub i64 %t20, %t21
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t3
  store i64 %t24, ptr %t25
  %t26 = load i64, ptr %t25
  %t27 = load i64, ptr %t23
  %t28 = icmp sgt i64 %t26, %t27
  br i1 %t28, label %then_8, label %endif_10
then_8:
  %t29 = load i64, ptr %t23
  store i64 %t29, ptr %t25
  br label %endif_10
endif_10:
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t25
  %t32 = add i64 %t30, %t31
  store i64 %t32, ptr %t33
  %t34 = load i64, ptr %t1
  %t35 = call i64 @up_c_bytes_ptr(i64 %t34)
  store i64 %t35, ptr %t36
  %t37 = load i64, ptr %t2
  %t38 = load i64, ptr %t33
  store i64 %t37, ptr %t39
  br label %fcond_11
fcond_11:
  %t41 = load i64, ptr %t39
  %t42 = icmp slt i64 %t41, %t38
  br i1 %t42, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t41, ptr %t40
  %t43 = load i64, ptr %t4
  %t44 = load i64, ptr %t36
  %t45 = load i64, ptr %t40
  %t46 = call i64 @up_ptr_read_u8(i64 %t44, i64 %t45)
  %t47 = xor i64 %t43, %t46
  %t48 = mul i64 %t47, 16777619
  %t49 = and i64 %t48, 4294967295
  store i64 %t49, ptr %t4
  br label %fstep_13
fstep_13:
  %t50 = load i64, ptr %t39
  %t51 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t50, i64 1)
  %t52 = extractvalue {i64, i1} %t51, 0
  %t53 = extractvalue {i64, i1} %t51, 1
  store i64 %t52, ptr %t39
  br i1 %t53, label %fend_14, label %fcond_11
fend_14:
  %t54 = load i64, ptr %t4
  ret i64 %t54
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
  %t46 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 127, i32 1)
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
  %t53 = call ptr @up_list_push_slot(i64 %t52, i32 128, i32 1)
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
  %t74 = call ptr @up_list_elem_ptr_8(i64 %t66, i64 %t67, i32 133, i32 1)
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
  %t80 = call ptr @up_deref_exact(i64 %t79, i32 2147483647, i32 135, i32 1)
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
  %t97 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t96, i32 136, i32 1)
  %t98 = load i64, ptr %t97, !tbaa !20
  %t99 = load i64, ptr %t47
  %t100 = load i64, ptr %t89
  %t101 = sub i64 %t100, 8
  %t102 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t101, i32 136, i32 1)
  %t103 = load i64, ptr %t102, !tbaa !20
  %t104 = xor i64 %t98, %t103
  %t105 = load i64, ptr %t47
  %t106 = load i64, ptr %t89
  %t107 = sub i64 %t106, 14
  %t108 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t107, i32 136, i32 1)
  %t109 = load i64, ptr %t108, !tbaa !20
  %t110 = xor i64 %t104, %t109
  %t111 = load i64, ptr %t47
  %t112 = load i64, ptr %t89
  %t113 = sub i64 %t112, 16
  %t114 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t113, i32 136, i32 1)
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
  %t130 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t129, i32 136, i32 1)
  %t131 = load i64, ptr %t130, !tbaa !20
  %t132 = load i64, ptr %t47
  %t133 = load i64, ptr %t122
  %t134 = sub i64 %t133, 8
  %t135 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t134, i32 136, i32 1)
  %t136 = load i64, ptr %t135, !tbaa !20
  %t137 = xor i64 %t131, %t136
  %t138 = load i64, ptr %t47
  %t139 = load i64, ptr %t122
  %t140 = sub i64 %t139, 14
  %t141 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t140, i32 136, i32 1)
  %t142 = load i64, ptr %t141, !tbaa !20
  %t143 = xor i64 %t137, %t142
  %t144 = load i64, ptr %t47
  %t145 = load i64, ptr %t122
  %t146 = sub i64 %t145, 16
  %t147 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t146, i32 136, i32 1)
  %t148 = load i64, ptr %t147, !tbaa !20
  %t149 = xor i64 %t143, %t148
  %t150 = call i64 @up_rt_crypto_core_rtRotl32(i64 %t149, i64 1)
  %t151 = call ptr @up_raw_elem_ptr_8(ptr %t83, i64 %t84, i64 %t126, i32 136, i32 1)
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
  %t165 = call ptr @up_deref_exact(i64 %t164, i32 2147483647, i32 143, i32 1)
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
  %t296 = call ptr @up_raw_elem_ptr_8(ptr %t168, i64 %t169, i64 %t295, i32 159, i32 1)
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

define internal i64 @up_crypto_hmac_sha1_bytes(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t5 = alloca i64
  %t14 = alloca i64
  %t27 = alloca i64
  %t30 = alloca i64
  %t31 = alloca i64
  %t32 = alloca i64
  %t39 = alloca i64
  %t64 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load i64, ptr %t2
  store i64 0, ptr %t2
  call void @up_promote(i64 %t4, i32 %t1)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytes_len(i64 %t6)
  %t8 = icmp sgt i64 %t7, 64
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = call i32 @up_scope_enter()
  %t10 = load i64, ptr %t5
  %t11 = call i64 @up_crypto_sha1_bytes(i64 %t10)
  call void @up_mark_shared(i64 %t11)
  %t12 = load i64, ptr %t5
  call void @up_overwrite(i64 %t12, i64 %t11, i32 %t1)
  store i64 %t11, ptr %t5
  call void @up_scope_exit(i32 %t9)
  br label %endif_3
endif_3:
  %t13 = call i64 @up_bytes_alloc(i64 64)
  call void @up_mark_shared(i64 %t13)
  call void @up_promote(i64 %t13, i32 %t1)
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t5
  %t16 = call i64 @up_bytes_len(i64 %t15)
  %t17 = icmp sgt i64 %t16, 0
  br i1 %t17, label %then_4, label %endif_6
then_4:
  %t18 = load i64, ptr %t14
  %t19 = load i64, ptr %t5
  %t20 = load i64, ptr %t5
  %t21 = call i64 @up_bytes_len(i64 %t20)
  %t22 = call i64 @up_bytes_copy_from(i64 %t18, i64 0, i64 %t19, i64 0, i64 %t21)
  br label %endif_6
endif_6:
  %t23 = load i64, ptr %t3
  %t24 = call i64 @up_bytes_len(i64 %t23)
  %t25 = add i64 64, %t24
  %t26 = call i64 @up_bytes_alloc(i64 %t25)
  call void @up_mark_shared(i64 %t26)
  call void @up_promote(i64 %t26, i32 %t1)
  store i64 %t26, ptr %t27
  %t28 = add i64 64, 20
  %t29 = call i64 @up_bytes_alloc(i64 %t28)
  call void @up_mark_shared(i64 %t29)
  call void @up_promote(i64 %t29, i32 %t1)
  store i64 %t29, ptr %t30
  store i64 0, ptr %t31
  br label %fcond_7
fcond_7:
  %t33 = load i64, ptr %t31
  %t34 = icmp slt i64 %t33, 64
  br i1 %t34, label %fbody_8, label %fend_10
fbody_8:
  store i64 %t33, ptr %t32
  %t35 = call i32 @up_scope_enter()
  %t36 = load i64, ptr %t14
  %t37 = load i64, ptr %t32
  %t38 = call i64 @up_bytes_get(i64 %t36, i64 %t37)
  store i64 %t38, ptr %t39
  %t40 = load i64, ptr %t27
  %t41 = load i64, ptr %t32
  %t42 = load i64, ptr %t39
  %t43 = xor i64 %t42, 54
  %t44 = call i64 @up_bytes_set(i64 %t40, i64 %t41, i64 %t43)
  %t45 = load i64, ptr %t30
  %t46 = load i64, ptr %t32
  %t47 = load i64, ptr %t39
  %t48 = xor i64 %t47, 92
  %t49 = call i64 @up_bytes_set(i64 %t45, i64 %t46, i64 %t48)
  call void @up_scope_exit(i32 %t35)
  br label %fstep_9
fstep_9:
  %t50 = load i64, ptr %t31
  %t51 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t50, i64 1)
  %t52 = extractvalue {i64, i1} %t51, 0
  %t53 = extractvalue {i64, i1} %t51, 1
  store i64 %t52, ptr %t31
  br i1 %t53, label %fend_10, label %fcond_7
fend_10:
  %t54 = load i64, ptr %t3
  %t55 = call i64 @up_bytes_len(i64 %t54)
  %t56 = icmp sgt i64 %t55, 0
  br i1 %t56, label %then_11, label %endif_13
then_11:
  %t57 = load i64, ptr %t27
  %t58 = load i64, ptr %t3
  %t59 = load i64, ptr %t3
  %t60 = call i64 @up_bytes_len(i64 %t59)
  %t61 = call i64 @up_bytes_copy_from(i64 %t57, i64 64, i64 %t58, i64 0, i64 %t60)
  br label %endif_13
endif_13:
  %t62 = load i64, ptr %t27
  %t63 = call i64 @up_crypto_sha1_bytes(i64 %t62)
  call void @up_mark_shared(i64 %t63)
  call void @up_promote(i64 %t63, i32 %t1)
  store i64 %t63, ptr %t64
  %t65 = load i64, ptr %t30
  %t66 = load i64, ptr %t64
  %t67 = call i64 @up_bytes_copy_from(i64 %t65, i64 64, i64 %t66, i64 0, i64 20)
  %t68 = load i64, ptr %t30
  %t69 = call i64 @up_crypto_sha1_bytes(i64 %t68)
  %t70 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t69, i32 %t70)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t69
}

define internal ptr @up_crypto_hmac_sha1_hex_bytes(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load i64, ptr %t2
  %t5 = load i64, ptr %t3
  %t6 = call i64 @up_crypto_hmac_sha1_bytes(i64 %t4, i64 %t5)
  %t7 = call ptr @up_bytes_to_hex(i64 %t6)
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t7, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t7
}

define internal i64 @up_crypto_hkdf_extract_sha256(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t5 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load i64, ptr %t2
  store i64 0, ptr %t2
  call void @up_promote(i64 %t4, i32 %t1)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytes_len(i64 %t6)
  %t8 = icmp eq i64 %t7, 0
  br i1 %t8, label %then_1, label %endif_3
then_1:
  %t9 = call i32 @up_scope_enter()
  %t10 = call i64 @up_bytes_alloc(i64 32)
  call void @up_mark_shared(i64 %t10)
  %t11 = load i64, ptr %t5
  call void @up_overwrite(i64 %t11, i64 %t10, i32 %t1)
  store i64 %t10, ptr %t5
  call void @up_scope_exit(i32 %t9)
  br label %endif_3
endif_3:
  %t12 = load i64, ptr %t5
  %t13 = load i64, ptr %t3
  %t14 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t12, i64 %t13)
  %t15 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t14, i32 %t15)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t14
}

define internal i64 @up_crypto_hkdf_expand_sha256(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i1
  %t16 = alloca i64
  %t19 = alloca i64
  %t21 = alloca i64
  %t22 = alloca i64
  %t23 = alloca i64
  %t30 = alloca i64
  %t36 = alloca i64
  %t63 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t6 = load i64, ptr %t4
  %t7 = icmp sle i64 %t6, 0
  store i1 %t7, ptr %t5
  br i1 %t7, label %send_2, label %srhs_1
srhs_1:
  %t8 = load i64, ptr %t4
  %t9 = icmp sgt i64 %t8, 8160
  store i1 %t9, ptr %t5
  br label %send_2
send_2:
  %t10 = load i1, ptr %t5
  br i1 %t10, label %then_3, label %endif_5
then_3:
  %t11 = call i32 @up_scope_enter()
  %t12 = call i64 @up_bytes_alloc(i64 0)
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t12, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t12
endif_5:
  %t14 = load i64, ptr %t4
  %t15 = call i64 @up_bytes_alloc(i64 %t14)
  call void @up_mark_shared(i64 %t15)
  call void @up_promote(i64 %t15, i32 %t1)
  store i64 %t15, ptr %t16
  %t17 = load i64, ptr %t3
  %t18 = call i64 @up_bytes_len(i64 %t17)
  store i64 %t18, ptr %t19
  %t20 = call i64 @up_bytes_alloc(i64 0)
  call void @up_mark_shared(i64 %t20)
  call void @up_promote(i64 %t20, i32 %t1)
  store i64 %t20, ptr %t21
  store i64 0, ptr %t22
  store i64 1, ptr %t23
  br label %wcond_6
wcond_6:
  %t24 = load i64, ptr %t22
  %t25 = load i64, ptr %t4
  %t26 = icmp slt i64 %t24, %t25
  br i1 %t26, label %wbody_7, label %wend_8
wbody_7:
  %t27 = call i32 @up_scope_enter()
  %t28 = load i64, ptr %t21
  %t29 = call i64 @up_bytes_len(i64 %t28)
  store i64 %t29, ptr %t30
  %t31 = load i64, ptr %t30
  %t32 = load i64, ptr %t19
  %t33 = add i64 %t31, %t32
  %t34 = add i64 %t33, 1
  %t35 = call i64 @up_bytes_alloc(i64 %t34)
  call void @up_mark_shared(i64 %t35)
  call void @up_promote(i64 %t35, i32 %t27)
  store i64 %t35, ptr %t36
  %t37 = load i64, ptr %t30
  %t38 = icmp sgt i64 %t37, 0
  br i1 %t38, label %then_9, label %endif_11
then_9:
  %t39 = load i64, ptr %t36
  %t40 = load i64, ptr %t21
  %t41 = load i64, ptr %t30
  %t42 = call i64 @up_bytes_copy_from(i64 %t39, i64 0, i64 %t40, i64 0, i64 %t41)
  br label %endif_11
endif_11:
  %t43 = load i64, ptr %t19
  %t44 = icmp sgt i64 %t43, 0
  br i1 %t44, label %then_12, label %endif_14
then_12:
  %t45 = load i64, ptr %t36
  %t46 = load i64, ptr %t30
  %t47 = load i64, ptr %t3
  %t48 = load i64, ptr %t19
  %t49 = call i64 @up_bytes_copy_from(i64 %t45, i64 %t46, i64 %t47, i64 0, i64 %t48)
  br label %endif_14
endif_14:
  %t50 = load i64, ptr %t36
  %t51 = load i64, ptr %t30
  %t52 = load i64, ptr %t19
  %t53 = add i64 %t51, %t52
  %t54 = load i64, ptr %t23
  %t55 = call i64 @up_bytes_set(i64 %t50, i64 %t53, i64 %t54)
  %t56 = load i64, ptr %t2
  %t57 = load i64, ptr %t36
  %t58 = call i64 @up_crypto_hmac_sha256_bytes(i64 %t56, i64 %t57)
  call void @up_mark_shared(i64 %t58)
  %t59 = load i64, ptr %t21
  call void @up_overwrite(i64 %t59, i64 %t58, i32 %t1)
  store i64 %t58, ptr %t21
  %t60 = load i64, ptr %t4
  %t61 = load i64, ptr %t22
  %t62 = sub i64 %t60, %t61
  store i64 %t62, ptr %t63
  %t64 = load i64, ptr %t63
  %t65 = icmp sgt i64 %t64, 32
  br i1 %t65, label %then_15, label %endif_17
then_15:
  store i64 32, ptr %t63
  br label %endif_17
endif_17:
  %t66 = load i64, ptr %t16
  %t67 = load i64, ptr %t22
  %t68 = load i64, ptr %t21
  %t69 = load i64, ptr %t63
  %t70 = call i64 @up_bytes_copy_from(i64 %t66, i64 %t67, i64 %t68, i64 0, i64 %t69)
  %t71 = load i64, ptr %t63
  %t72 = load i64, ptr %t22
  %t73 = add i64 %t72, %t71
  store i64 %t73, ptr %t22
  %t74 = load i64, ptr %t23
  %t75 = add i64 %t74, 1
  store i64 %t75, ptr %t23
  call void @up_scope_exit(i32 %t27)
  br label %wcond_6
wend_8:
  %t76 = load i64, ptr %t16
  %t77 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t76, i32 %t77)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t76
}

define internal i64 @up_crypto_hkdf_sha256(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i1
  %t18 = alloca i64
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
  %t9 = load i64, ptr %t5
  %t10 = icmp sgt i64 %t9, 8160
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
  %t15 = load i64, ptr %t3
  %t16 = load i64, ptr %t2
  %t17 = call i64 @up_crypto_hkdf_extract_sha256(i64 %t15, i64 %t16)
  call void @up_mark_shared(i64 %t17)
  call void @up_promote(i64 %t17, i32 %t1)
  store i64 %t17, ptr %t18
  %t19 = load i64, ptr %t18
  %t20 = load i64, ptr %t4
  %t21 = load i64, ptr %t5
  %t22 = call i64 @up_crypto_hkdf_expand_sha256(i64 %t19, i64 %t20, i64 %t21)
  %t23 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t22, i32 %t23)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t22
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
  %t41 = call i64 @up_list_new(i32 %t1, i64 64, i64 8, i8 0, i32 271, i32 1)
  %t42 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 0, i32 271, i32 1)
  store i64 3614090360, ptr %t42, !tbaa !20
  %t43 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 1, i32 271, i32 1)
  store i64 3905402710, ptr %t43, !tbaa !20
  %t44 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 2, i32 271, i32 1)
  store i64 606105819, ptr %t44, !tbaa !20
  %t45 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 3, i32 271, i32 1)
  store i64 3250441966, ptr %t45, !tbaa !20
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 4, i32 271, i32 1)
  store i64 4118548399, ptr %t46, !tbaa !20
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 5, i32 271, i32 1)
  store i64 1200080426, ptr %t47, !tbaa !20
  %t48 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 6, i32 271, i32 1)
  store i64 2821735955, ptr %t48, !tbaa !20
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 7, i32 271, i32 1)
  store i64 4249261313, ptr %t49, !tbaa !20
  %t50 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 8, i32 271, i32 1)
  store i64 1770035416, ptr %t50, !tbaa !20
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 9, i32 271, i32 1)
  store i64 2336552879, ptr %t51, !tbaa !20
  %t52 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 10, i32 271, i32 1)
  store i64 4294925233, ptr %t52, !tbaa !20
  %t53 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 11, i32 271, i32 1)
  store i64 2304563134, ptr %t53, !tbaa !20
  %t54 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 12, i32 271, i32 1)
  store i64 1804603682, ptr %t54, !tbaa !20
  %t55 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 13, i32 271, i32 1)
  store i64 4254626195, ptr %t55, !tbaa !20
  %t56 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 14, i32 271, i32 1)
  store i64 2792965006, ptr %t56, !tbaa !20
  %t57 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 15, i32 271, i32 1)
  store i64 1236535329, ptr %t57, !tbaa !20
  %t58 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 16, i32 271, i32 1)
  store i64 4129170786, ptr %t58, !tbaa !20
  %t59 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 17, i32 271, i32 1)
  store i64 3225465664, ptr %t59, !tbaa !20
  %t60 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 18, i32 271, i32 1)
  store i64 643717713, ptr %t60, !tbaa !20
  %t61 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 19, i32 271, i32 1)
  store i64 3921069994, ptr %t61, !tbaa !20
  %t62 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 20, i32 271, i32 1)
  store i64 3593408605, ptr %t62, !tbaa !20
  %t63 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 21, i32 271, i32 1)
  store i64 38016083, ptr %t63, !tbaa !20
  %t64 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 22, i32 271, i32 1)
  store i64 3634488961, ptr %t64, !tbaa !20
  %t65 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 23, i32 271, i32 1)
  store i64 3889429448, ptr %t65, !tbaa !20
  %t66 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 24, i32 271, i32 1)
  store i64 568446438, ptr %t66, !tbaa !20
  %t67 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 25, i32 271, i32 1)
  store i64 3275163606, ptr %t67, !tbaa !20
  %t68 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 26, i32 271, i32 1)
  store i64 4107603335, ptr %t68, !tbaa !20
  %t69 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 27, i32 271, i32 1)
  store i64 1163531501, ptr %t69, !tbaa !20
  %t70 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 28, i32 271, i32 1)
  store i64 2850285829, ptr %t70, !tbaa !20
  %t71 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 29, i32 271, i32 1)
  store i64 4243563512, ptr %t71, !tbaa !20
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 30, i32 271, i32 1)
  store i64 1735328473, ptr %t72, !tbaa !20
  %t73 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 31, i32 271, i32 1)
  store i64 2368359562, ptr %t73, !tbaa !20
  %t74 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 32, i32 271, i32 1)
  store i64 4294588738, ptr %t74, !tbaa !20
  %t75 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 33, i32 271, i32 1)
  store i64 2272392833, ptr %t75, !tbaa !20
  %t76 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 34, i32 271, i32 1)
  store i64 1839030562, ptr %t76, !tbaa !20
  %t77 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 35, i32 271, i32 1)
  store i64 4259657740, ptr %t77, !tbaa !20
  %t78 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 36, i32 271, i32 1)
  store i64 2763975236, ptr %t78, !tbaa !20
  %t79 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 37, i32 271, i32 1)
  store i64 1272893353, ptr %t79, !tbaa !20
  %t80 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 38, i32 271, i32 1)
  store i64 4139469664, ptr %t80, !tbaa !20
  %t81 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 39, i32 271, i32 1)
  store i64 3200236656, ptr %t81, !tbaa !20
  %t82 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 40, i32 271, i32 1)
  store i64 681279174, ptr %t82, !tbaa !20
  %t83 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 41, i32 271, i32 1)
  store i64 3936430074, ptr %t83, !tbaa !20
  %t84 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 42, i32 271, i32 1)
  store i64 3572445317, ptr %t84, !tbaa !20
  %t85 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 43, i32 271, i32 1)
  store i64 76029189, ptr %t85, !tbaa !20
  %t86 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 44, i32 271, i32 1)
  store i64 3654602809, ptr %t86, !tbaa !20
  %t87 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 45, i32 271, i32 1)
  store i64 3873151461, ptr %t87, !tbaa !20
  %t88 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 46, i32 271, i32 1)
  store i64 530742520, ptr %t88, !tbaa !20
  %t89 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 47, i32 271, i32 1)
  store i64 3299628645, ptr %t89, !tbaa !20
  %t90 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 48, i32 271, i32 1)
  store i64 4096336452, ptr %t90, !tbaa !20
  %t91 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 49, i32 271, i32 1)
  store i64 1126891415, ptr %t91, !tbaa !20
  %t92 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 50, i32 271, i32 1)
  store i64 2878612391, ptr %t92, !tbaa !20
  %t93 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 51, i32 271, i32 1)
  store i64 4237533241, ptr %t93, !tbaa !20
  %t94 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 52, i32 271, i32 1)
  store i64 1700485571, ptr %t94, !tbaa !20
  %t95 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 53, i32 271, i32 1)
  store i64 2399980690, ptr %t95, !tbaa !20
  %t96 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 54, i32 271, i32 1)
  store i64 4293915773, ptr %t96, !tbaa !20
  %t97 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 55, i32 271, i32 1)
  store i64 2240044497, ptr %t97, !tbaa !20
  %t98 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 56, i32 271, i32 1)
  store i64 1873313359, ptr %t98, !tbaa !20
  %t99 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 57, i32 271, i32 1)
  store i64 4264355552, ptr %t99, !tbaa !20
  %t100 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 58, i32 271, i32 1)
  store i64 2734768916, ptr %t100, !tbaa !20
  %t101 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 59, i32 271, i32 1)
  store i64 1309151649, ptr %t101, !tbaa !20
  %t102 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 60, i32 271, i32 1)
  store i64 4149444226, ptr %t102, !tbaa !20
  %t103 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 61, i32 271, i32 1)
  store i64 3174756917, ptr %t103, !tbaa !20
  %t104 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 62, i32 271, i32 1)
  store i64 718787259, ptr %t104, !tbaa !20
  %t105 = call ptr @up_list_elem_ptr_8(i64 %t41, i64 63, i32 271, i32 1)
  store i64 3951481745, ptr %t105, !tbaa !20
  store i64 %t41, ptr %t106
  %t107 = call i64 @up_list_new(i32 %t1, i64 64, i64 8, i8 0, i32 281, i32 1)
  %t108 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 0, i32 281, i32 1)
  store i64 7, ptr %t108, !tbaa !20
  %t109 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 1, i32 281, i32 1)
  store i64 12, ptr %t109, !tbaa !20
  %t110 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 2, i32 281, i32 1)
  store i64 17, ptr %t110, !tbaa !20
  %t111 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 3, i32 281, i32 1)
  store i64 22, ptr %t111, !tbaa !20
  %t112 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 4, i32 281, i32 1)
  store i64 7, ptr %t112, !tbaa !20
  %t113 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 5, i32 281, i32 1)
  store i64 12, ptr %t113, !tbaa !20
  %t114 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 6, i32 281, i32 1)
  store i64 17, ptr %t114, !tbaa !20
  %t115 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 7, i32 281, i32 1)
  store i64 22, ptr %t115, !tbaa !20
  %t116 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 8, i32 281, i32 1)
  store i64 7, ptr %t116, !tbaa !20
  %t117 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 9, i32 281, i32 1)
  store i64 12, ptr %t117, !tbaa !20
  %t118 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 10, i32 281, i32 1)
  store i64 17, ptr %t118, !tbaa !20
  %t119 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 11, i32 281, i32 1)
  store i64 22, ptr %t119, !tbaa !20
  %t120 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 12, i32 281, i32 1)
  store i64 7, ptr %t120, !tbaa !20
  %t121 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 13, i32 281, i32 1)
  store i64 12, ptr %t121, !tbaa !20
  %t122 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 14, i32 281, i32 1)
  store i64 17, ptr %t122, !tbaa !20
  %t123 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 15, i32 281, i32 1)
  store i64 22, ptr %t123, !tbaa !20
  %t124 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 16, i32 281, i32 1)
  store i64 5, ptr %t124, !tbaa !20
  %t125 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 17, i32 281, i32 1)
  store i64 9, ptr %t125, !tbaa !20
  %t126 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 18, i32 281, i32 1)
  store i64 14, ptr %t126, !tbaa !20
  %t127 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 19, i32 281, i32 1)
  store i64 20, ptr %t127, !tbaa !20
  %t128 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 20, i32 281, i32 1)
  store i64 5, ptr %t128, !tbaa !20
  %t129 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 21, i32 281, i32 1)
  store i64 9, ptr %t129, !tbaa !20
  %t130 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 22, i32 281, i32 1)
  store i64 14, ptr %t130, !tbaa !20
  %t131 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 23, i32 281, i32 1)
  store i64 20, ptr %t131, !tbaa !20
  %t132 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 24, i32 281, i32 1)
  store i64 5, ptr %t132, !tbaa !20
  %t133 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 25, i32 281, i32 1)
  store i64 9, ptr %t133, !tbaa !20
  %t134 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 26, i32 281, i32 1)
  store i64 14, ptr %t134, !tbaa !20
  %t135 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 27, i32 281, i32 1)
  store i64 20, ptr %t135, !tbaa !20
  %t136 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 28, i32 281, i32 1)
  store i64 5, ptr %t136, !tbaa !20
  %t137 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 29, i32 281, i32 1)
  store i64 9, ptr %t137, !tbaa !20
  %t138 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 30, i32 281, i32 1)
  store i64 14, ptr %t138, !tbaa !20
  %t139 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 31, i32 281, i32 1)
  store i64 20, ptr %t139, !tbaa !20
  %t140 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 32, i32 281, i32 1)
  store i64 4, ptr %t140, !tbaa !20
  %t141 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 33, i32 281, i32 1)
  store i64 11, ptr %t141, !tbaa !20
  %t142 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 34, i32 281, i32 1)
  store i64 16, ptr %t142, !tbaa !20
  %t143 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 35, i32 281, i32 1)
  store i64 23, ptr %t143, !tbaa !20
  %t144 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 36, i32 281, i32 1)
  store i64 4, ptr %t144, !tbaa !20
  %t145 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 37, i32 281, i32 1)
  store i64 11, ptr %t145, !tbaa !20
  %t146 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 38, i32 281, i32 1)
  store i64 16, ptr %t146, !tbaa !20
  %t147 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 39, i32 281, i32 1)
  store i64 23, ptr %t147, !tbaa !20
  %t148 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 40, i32 281, i32 1)
  store i64 4, ptr %t148, !tbaa !20
  %t149 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 41, i32 281, i32 1)
  store i64 11, ptr %t149, !tbaa !20
  %t150 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 42, i32 281, i32 1)
  store i64 16, ptr %t150, !tbaa !20
  %t151 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 43, i32 281, i32 1)
  store i64 23, ptr %t151, !tbaa !20
  %t152 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 44, i32 281, i32 1)
  store i64 4, ptr %t152, !tbaa !20
  %t153 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 45, i32 281, i32 1)
  store i64 11, ptr %t153, !tbaa !20
  %t154 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 46, i32 281, i32 1)
  store i64 16, ptr %t154, !tbaa !20
  %t155 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 47, i32 281, i32 1)
  store i64 23, ptr %t155, !tbaa !20
  %t156 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 48, i32 281, i32 1)
  store i64 6, ptr %t156, !tbaa !20
  %t157 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 49, i32 281, i32 1)
  store i64 10, ptr %t157, !tbaa !20
  %t158 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 50, i32 281, i32 1)
  store i64 15, ptr %t158, !tbaa !20
  %t159 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 51, i32 281, i32 1)
  store i64 21, ptr %t159, !tbaa !20
  %t160 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 52, i32 281, i32 1)
  store i64 6, ptr %t160, !tbaa !20
  %t161 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 53, i32 281, i32 1)
  store i64 10, ptr %t161, !tbaa !20
  %t162 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 54, i32 281, i32 1)
  store i64 15, ptr %t162, !tbaa !20
  %t163 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 55, i32 281, i32 1)
  store i64 21, ptr %t163, !tbaa !20
  %t164 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 56, i32 281, i32 1)
  store i64 6, ptr %t164, !tbaa !20
  %t165 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 57, i32 281, i32 1)
  store i64 10, ptr %t165, !tbaa !20
  %t166 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 58, i32 281, i32 1)
  store i64 15, ptr %t166, !tbaa !20
  %t167 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 59, i32 281, i32 1)
  store i64 21, ptr %t167, !tbaa !20
  %t168 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 60, i32 281, i32 1)
  store i64 6, ptr %t168, !tbaa !20
  %t169 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 61, i32 281, i32 1)
  store i64 10, ptr %t169, !tbaa !20
  %t170 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 62, i32 281, i32 1)
  store i64 15, ptr %t170, !tbaa !20
  %t171 = call ptr @up_list_elem_ptr_8(i64 %t107, i64 63, i32 281, i32 1)
  store i64 21, ptr %t171, !tbaa !20
  store i64 %t107, ptr %t172
  store i64 1732584193, ptr %t173
  store i64 4023233417, ptr %t174
  store i64 2562383102, ptr %t175
  store i64 271733878, ptr %t176
  %t177 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 293, i32 1)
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
  %t184 = call ptr @up_list_push_slot(i64 %t183, i32 294, i32 1)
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
  %t205 = call ptr @up_list_elem_ptr_8(i64 %t197, i64 %t198, i32 299, i32 1)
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
  %t219 = call ptr @up_deref_exact(i64 %t218, i32 2147483647, i32 305, i32 1)
  %t220 = getelementptr %UpList, ptr %t219, i32 0, i32 0
  %t221 = getelementptr %UpList, ptr %t219, i32 0, i32 1
  %t222 = load ptr, ptr %t220, !tbaa !15
  %t224 = load i64, ptr %t178
  %t225 = call ptr @up_deref_exact(i64 %t224, i32 2147483647, i32 305, i32 1)
  %t226 = getelementptr %UpList, ptr %t225, i32 0, i32 0
  %t227 = getelementptr %UpList, ptr %t225, i32 0, i32 1
  %t228 = load ptr, ptr %t226, !tbaa !15
  %t229 = load i64, ptr %t227, !tbaa !15
  %t230 = load i64, ptr %t172
  %t231 = call ptr @up_deref_exact(i64 %t230, i32 2147483647, i32 305, i32 1)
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
  %t306 = call ptr @up_raw_elem_ptr_8(ptr %t228, i64 %t229, i64 %t305, i32 321, i32 1)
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
  %t384 = call ptr @up_raw_elem_ptr_8(ptr %t222, i64 64, i64 %t383, i32 321, i32 1)
  %t385 = load i64, ptr %t384, !tbaa !20
  %t386 = add i64 %t381, %t385
  %t387 = load i64, ptr %t178
  %t388 = load i64, ptr %t329
  %t389 = call ptr @up_raw_elem_ptr_8(ptr %t228, i64 %t229, i64 %t388, i32 321, i32 1)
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
  %t400 = call ptr @up_raw_elem_ptr_8(ptr %t234, i64 64, i64 %t399, i32 325, i32 1)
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
@.us_rt_fs_os_core.3 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_fs_os_core.4 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.5 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.6 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.7 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.8 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_fs_os_core.9 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_fs_os_core.10 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_fs_os_core.11 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_fs_os_core.12 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.13 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_fs_os_core.14 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.15 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.16 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.17 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.18 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.19 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.20 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.21 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.22 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.23 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.24 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.25 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.26 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.27 = private unnamed_addr constant [8 x i8] c"windows\00", align 1
@.us_rt_fs_os_core.28 = private unnamed_addr constant [8 x i8] c"PATHEXT\00", align 1
@.us_rt_fs_os_core.29 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.30 = private unnamed_addr constant [20 x i8] c".COM;.EXE;.BAT;.CMD\00", align 1
@.us_rt_fs_os_core.31 = private unnamed_addr constant [2 x i8] c";\00", align 1
@.us_rt_fs_os_core.32 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.33 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_fs_os_core.34 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_fs_os_core.35 = private unnamed_addr constant [5 x i8] c".exe\00", align 1
@.us_rt_fs_os_core.36 = private unnamed_addr constant [5 x i8] c".cmd\00", align 1
@.us_rt_fs_os_core.37 = private unnamed_addr constant [5 x i8] c".bat\00", align 1
@.us_rt_fs_os_core.38 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.39 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_fs_os_core.40 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.41 = private unnamed_addr constant [5 x i8] c"PATH\00", align 1
@.us_rt_fs_os_core.42 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.43 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.44 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_fs_os_core.45 = private unnamed_addr constant [2 x i8] c";\00", align 1
@.us_rt_fs_os_core.46 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.47 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_fs_os_core.48 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.49 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.50 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_fs_os_core.51 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.52 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_fs_os_core.53 = private unnamed_addr constant [2 x i8] c"'\00", align 1
@.us_rt_fs_os_core.54 = private unnamed_addr constant [2 x i8] c"'\00", align 1
@.us_rt_fs_os_core.55 = private unnamed_addr constant [5 x i8] c"'\5C''\00", align 1
@.us_rt_fs_os_core.56 = private unnamed_addr constant [2 x i8] c"'\00", align 1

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
  %t36 = call i64 @up_list_len(i64 %t35, i32 23, i32 1)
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
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t44, i64 %t45, i32 24, i32 1)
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

define internal ptr @up_rt_fs_os_core_rtNormPath(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca ptr
  %t8 = alloca i1
  %t11 = alloca i64
  %t13 = alloca i64
  %t16 = alloca i64
  %t17 = alloca i64
  %t26 = alloca ptr
  %t27 = alloca i1
  %t39 = alloca i1
  %t80 = alloca i64
  %t86 = alloca i64
  %t87 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call ptr @up_str_replace(ptr %t3, ptr @.us_rt_fs_os_core.3, ptr @.us_rt_fs_os_core.4)
  call void @up_str_promote(ptr %t4, i32 %t1)
  store ptr %t4, ptr %t5
  %t6 = load ptr, ptr %t5
  %t7 = call i1 @up_str_starts_with(ptr %t6, ptr @.us_rt_fs_os_core.5)
  store i1 %t7, ptr %t8
  %t9 = load ptr, ptr %t5
  %t10 = call i64 @up_str_split(ptr %t9, ptr @.us_rt_fs_os_core.6)
  store i64 %t10, ptr %t11
  %t12 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 2, i32 42, i32 1)
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t11
  %t15 = call i64 @up_list_len(i64 %t14, i32 43, i32 1)
  store i64 0, ptr %t16
  br label %fcond_1
fcond_1:
  %t18 = load i64, ptr %t16
  %t19 = icmp slt i64 %t18, %t15
  br i1 %t19, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t18, ptr %t17
  %t20 = call i32 @up_scope_enter()
  %t21 = load i64, ptr %t11
  %t22 = load i64, ptr %t17
  %t23 = call ptr @up_list_elem_ptr_8(i64 %t21, i64 %t22, i32 44, i32 1)
  %t24 = load i64, ptr %t23, !tbaa !20
  %t25 = inttoptr i64 %t24 to ptr
  call void @up_str_mark_shared(ptr %t25)
  call void @up_str_promote(ptr %t25, i32 %t20)
  store ptr %t25, ptr %t26
  %t28 = load ptr, ptr %t26
  %t30 = call i32 @up_str_cmp(ptr %t28, ptr @.us_rt_fs_os_core.7)
  %t29 = icmp eq i32 %t30, 0
  store i1 %t29, ptr %t27
  br i1 %t29, label %send_6, label %srhs_5
srhs_5:
  %t31 = load ptr, ptr %t26
  %t33 = call i32 @up_str_cmp(ptr %t31, ptr @.us_rt_fs_os_core.8)
  %t32 = icmp eq i32 %t33, 0
  store i1 %t32, ptr %t27
  br label %send_6
send_6:
  %t34 = load i1, ptr %t27
  br i1 %t34, label %then_7, label %endif_9
then_7:
  call void @up_scope_exit(i32 %t20)
  br label %fstep_3
endif_9:
  %t35 = load ptr, ptr %t26
  %t37 = call i32 @up_str_cmp(ptr %t35, ptr @.us_rt_fs_os_core.9)
  %t36 = icmp eq i32 %t37, 0
  br i1 %t36, label %then_10, label %endif_12
then_10:
  %t38 = call i32 @up_scope_enter()
  %t40 = load i64, ptr %t13
  %t41 = call i64 @up_list_len(i64 %t40, i32 47, i32 1)
  %t42 = icmp sgt i64 %t41, 0
  store i1 %t42, ptr %t39
  br i1 %t42, label %srhs_13, label %send_14
srhs_13:
  %t43 = load i64, ptr %t13
  %t44 = load i64, ptr %t13
  %t45 = call i64 @up_list_len(i64 %t44, i32 47, i32 1)
  %t46 = sub i64 %t45, 1
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t43, i64 %t46, i32 47, i32 1)
  %t48 = load i64, ptr %t47, !tbaa !20
  %t49 = inttoptr i64 %t48 to ptr
  %t51 = call i32 @up_str_cmp(ptr %t49, ptr @.us_rt_fs_os_core.10)
  %t50 = icmp ne i32 %t51, 0
  store i1 %t50, ptr %t39
  br label %send_14
send_14:
  %t52 = load i1, ptr %t39
  br i1 %t52, label %then_15, label %else_16
then_15:
  %t53 = call i32 @up_scope_enter()
  %t54 = load i64, ptr %t13
  %t55 = call ptr @up_list_pop_slot(i64 %t54, i32 48, i32 1)
  %t56 = load i64, ptr %t55, !tbaa !20
  %t57 = inttoptr i64 %t56 to ptr
  call void @up_str_demote_if_unique(ptr %t57)
  call void @up_scope_exit(i32 %t53)
  br label %endif_17
else_16:
  %t58 = load i1, ptr %t8
  %t59 = xor i1 %t58, true
  br i1 %t59, label %then_18, label %endif_20
then_18:
  %t60 = load i64, ptr %t13
  %t61 = ptrtoint ptr @.us_rt_fs_os_core.11 to i64
  %t62 = call i32 @up_handle_owner_scope(i64 %t60)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.11, i32 %t62)
  %t63 = call ptr @up_list_push_slot(i64 %t60, i32 50, i32 1)
  store i64 %t61, ptr %t63, !tbaa !20
  br label %endif_20
endif_20:
  br label %endif_17
endif_17:
  call void @up_scope_exit(i32 %t20)
  br label %fstep_3
endif_12:
  %t64 = load i64, ptr %t13
  %t65 = load ptr, ptr %t26
  %t66 = ptrtoint ptr %t65 to i64
  store ptr null, ptr %t26
  %t67 = call i32 @up_handle_owner_scope(i64 %t64)
  call void @up_str_promote(ptr %t65, i32 %t67)
  %t68 = call ptr @up_list_push_slot(i64 %t64, i32 54, i32 1)
  store i64 %t66, ptr %t68, !tbaa !20
  call void @up_scope_exit(i32 %t20)
  br label %fstep_3
fstep_3:
  %t69 = load i64, ptr %t16
  %t70 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t69, i64 1)
  %t71 = extractvalue {i64, i1} %t70, 0
  %t72 = extractvalue {i64, i1} %t70, 1
  store i64 %t71, ptr %t16
  br i1 %t72, label %fend_4, label %fcond_1
fend_4:
  %t73 = load i64, ptr %t13
  %t74 = call i64 @up_list_len(i64 %t73, i32 56, i32 1)
  %t75 = icmp eq i64 %t74, 0
  br i1 %t75, label %then_21, label %endif_23
then_21:
  %t76 = load i1, ptr %t8
  br i1 %t76, label %then_24, label %endif_26
then_24:
  %t77 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.12, i32 %t77)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.12
endif_26:
  %t78 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.13, i32 %t78)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.13
endif_23:
  %t79 = call i64 @up_strbuf_new()
  store i64 %t79, ptr %t80
  %t81 = load i1, ptr %t8
  br i1 %t81, label %then_27, label %endif_29
then_27:
  %t82 = load i64, ptr %t80
  %t83 = call i64 @up_strbuf_append(i64 %t82, ptr @.us_rt_fs_os_core.14)
  br label %endif_29
endif_29:
  %t84 = load i64, ptr %t13
  %t85 = call i64 @up_list_len(i64 %t84, i32 62, i32 1)
  store i64 0, ptr %t86
  br label %fcond_30
fcond_30:
  %t88 = load i64, ptr %t86
  %t89 = icmp slt i64 %t88, %t85
  br i1 %t89, label %fbody_31, label %fend_33
fbody_31:
  store i64 %t88, ptr %t87
  %t90 = load i64, ptr %t87
  %t91 = icmp sgt i64 %t90, 0
  br i1 %t91, label %then_34, label %endif_36
then_34:
  %t92 = load i64, ptr %t80
  %t93 = call i64 @up_strbuf_append(i64 %t92, ptr @.us_rt_fs_os_core.15)
  br label %endif_36
endif_36:
  %t94 = load i64, ptr %t80
  %t95 = load i64, ptr %t13
  %t96 = load i64, ptr %t87
  %t97 = call ptr @up_list_elem_ptr_8(i64 %t95, i64 %t96, i32 64, i32 1)
  %t98 = load i64, ptr %t97, !tbaa !20
  %t99 = inttoptr i64 %t98 to ptr
  %t100 = call i64 @up_strbuf_append(i64 %t94, ptr %t99)
  br label %fstep_32
fstep_32:
  %t101 = load i64, ptr %t86
  %t102 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t101, i64 1)
  %t103 = extractvalue {i64, i1} %t102, 0
  %t104 = extractvalue {i64, i1} %t102, 1
  store i64 %t103, ptr %t86
  br i1 %t104, label %fend_33, label %fcond_30
fend_33:
  %t105 = load i64, ptr %t80
  %t106 = call ptr @up_strbuf_str(i64 %t105)
  %t107 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t106, i32 %t107)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t106
}

define internal i1 @up_rt_fs_os_core_rtFileCopyDirDepth(ptr %p0, ptr %p1, i64 %p2) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca i1
  %t6 = alloca i1
  %t21 = alloca ptr
  %t45 = alloca ptr
  %t48 = alloca ptr
  %t49 = alloca i1
  %t67 = alloca i64
  %t68 = alloca i1
  %t71 = alloca i64
  %t72 = alloca i64
  %t81 = alloca ptr
  %t86 = alloca ptr
  %t91 = alloca ptr
  %t97 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t7 = load ptr, ptr %t2
  %t9 = call i32 @up_str_cmp(ptr %t7, ptr @.us_rt_fs_os_core.16)
  %t8 = icmp eq i32 %t9, 0
  store i1 %t8, ptr %t6
  br i1 %t8, label %send_2, label %srhs_1
srhs_1:
  %t10 = load ptr, ptr %t3
  %t12 = call i32 @up_str_cmp(ptr %t10, ptr @.us_rt_fs_os_core.17)
  %t11 = icmp eq i32 %t12, 0
  store i1 %t11, ptr %t6
  br label %send_2
send_2:
  %t13 = load i1, ptr %t6
  store i1 %t13, ptr %t5
  br i1 %t13, label %send_4, label %srhs_3
srhs_3:
  %t14 = load i64, ptr %t4
  %t15 = icmp sgt i64 %t14, 128
  store i1 %t15, ptr %t5
  br label %send_4
send_4:
  %t16 = load i1, ptr %t5
  br i1 %t16, label %then_5, label %endif_7
then_5:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_7:
  %t17 = load ptr, ptr %t2
  %t18 = call i1 @up_file_is_symlink(ptr %t17)
  br i1 %t18, label %then_8, label %endif_10
then_8:
  %t19 = load ptr, ptr %t2
  %t20 = call ptr @up_file_read_link(ptr %t19)
  call void @up_str_mark_shared(ptr %t20)
  call void @up_str_promote(ptr %t20, i32 %t1)
  store ptr %t20, ptr %t21
  %t22 = load ptr, ptr %t21
  %t24 = call i32 @up_str_cmp(ptr %t22, ptr @.us_rt_fs_os_core.18)
  %t23 = icmp ne i32 %t24, 0
  br i1 %t23, label %then_11, label %endif_13
then_11:
  %t25 = call i32 @up_scope_enter()
  %t26 = load ptr, ptr %t3
  %t27 = call i1 @up_file_remove(ptr %t26)
  %t28 = load ptr, ptr %t21
  %t29 = load ptr, ptr %t3
  %t30 = call i1 @up_file_symlink(ptr %t28, ptr %t29)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t30
endif_13:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_10:
  %t31 = load ptr, ptr %t2
  %t32 = call i1 @up_fs_exists(ptr %t31)
  %t33 = xor i1 %t32, true
  br i1 %t33, label %then_14, label %endif_16
then_14:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_16:
  %t34 = load ptr, ptr %t2
  %t35 = call i1 @up_fs_is_dir(ptr %t34)
  %t36 = xor i1 %t35, true
  br i1 %t36, label %then_17, label %endif_19
then_17:
  %t37 = load ptr, ptr %t2
  %t38 = load ptr, ptr %t3
  %t39 = call i1 @up_file_copy(ptr %t37, ptr %t38)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t39
endif_19:
  %t40 = load i64, ptr %t4
  %t41 = icmp eq i64 %t40, 0
  br i1 %t41, label %then_20, label %endif_22
then_20:
  %t42 = call i32 @up_scope_enter()
  %t43 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t43)
  %t44 = call ptr @up_rt_fs_os_core_rtNormPath(ptr %t43)
  call void @up_str_mark_shared(ptr %t44)
  call void @up_str_promote(ptr %t44, i32 %t42)
  store ptr %t44, ptr %t45
  %t46 = load ptr, ptr %t3
  call void @up_str_mark_shared(ptr %t46)
  %t47 = call ptr @up_rt_fs_os_core_rtNormPath(ptr %t46)
  call void @up_str_mark_shared(ptr %t47)
  call void @up_str_promote(ptr %t47, i32 %t42)
  store ptr %t47, ptr %t48
  %t50 = load ptr, ptr %t48
  %t51 = load ptr, ptr %t45
  %t53 = call i32 @up_str_cmp(ptr %t50, ptr %t51)
  %t52 = icmp eq i32 %t53, 0
  store i1 %t52, ptr %t49
  br i1 %t52, label %send_24, label %srhs_23
srhs_23:
  %t54 = load ptr, ptr %t48
  %t55 = load ptr, ptr %t45
  %t56 = call ptr @up_str_concat(ptr %t55, ptr @.us_rt_fs_os_core.19)
  %t57 = call i1 @up_str_starts_with(ptr %t54, ptr %t56)
  store i1 %t57, ptr %t49
  br label %send_24
send_24:
  %t58 = load i1, ptr %t49
  br i1 %t58, label %then_25, label %endif_27
then_25:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_27:
  call void @up_scope_exit(i32 %t42)
  br label %endif_22
endif_22:
  %t59 = load ptr, ptr %t3
  %t60 = call i1 @up_fs_exists(ptr %t59)
  %t61 = xor i1 %t60, true
  br i1 %t61, label %then_28, label %endif_30
then_28:
  %t62 = load ptr, ptr %t3
  %t63 = call i1 @up_fs_mkdir_all(ptr %t62)
  %t64 = xor i1 %t63, true
  br i1 %t64, label %then_31, label %endif_33
then_31:
  call void @up_scope_exit(i32 %t1)
  ret i1 false
endif_33:
  br label %endif_30
endif_30:
  %t65 = load ptr, ptr %t2
  %t66 = call i64 @up_fs_list_dir(ptr %t65)
  call void @up_mark_shared(i64 %t66)
  call void @up_promote(i64 %t66, i32 %t1)
  store i64 %t66, ptr %t67
  store i1 true, ptr %t68
  %t69 = load i64, ptr %t67
  %t70 = call i64 @up_list_len(i64 %t69, i32 94, i32 1)
  store i64 0, ptr %t71
  br label %fcond_34
fcond_34:
  %t73 = load i64, ptr %t71
  %t74 = icmp slt i64 %t73, %t70
  br i1 %t74, label %fbody_35, label %fend_37
fbody_35:
  store i64 %t73, ptr %t72
  %t75 = call i32 @up_scope_enter()
  %t76 = load i64, ptr %t67
  %t77 = load i64, ptr %t72
  %t78 = call ptr @up_list_elem_ptr_8(i64 %t76, i64 %t77, i32 95, i32 1)
  %t79 = load i64, ptr %t78, !tbaa !20
  %t80 = inttoptr i64 %t79 to ptr
  store ptr %t80, ptr %t81
  %t82 = load ptr, ptr %t2
  %t83 = call ptr @up_str_concat(ptr %t82, ptr @.us_rt_fs_os_core.20)
  %t84 = load ptr, ptr %t81
  %t85 = call ptr @up_str_concat(ptr %t83, ptr %t84)
  store ptr %t85, ptr %t86
  %t87 = load ptr, ptr %t3
  %t88 = call ptr @up_str_concat(ptr %t87, ptr @.us_rt_fs_os_core.21)
  %t89 = load ptr, ptr %t81
  %t90 = call ptr @up_str_concat(ptr %t88, ptr %t89)
  store ptr %t90, ptr %t91
  %t92 = load ptr, ptr %t86
  %t93 = call i1 @up_file_is_symlink(ptr %t92)
  br i1 %t93, label %then_38, label %else_39
then_38:
  %t94 = call i32 @up_scope_enter()
  %t95 = load ptr, ptr %t86
  %t96 = call ptr @up_file_read_link(ptr %t95)
  call void @up_str_mark_shared(ptr %t96)
  call void @up_str_promote(ptr %t96, i32 %t94)
  store ptr %t96, ptr %t97
  %t98 = load ptr, ptr %t97
  %t100 = call i32 @up_str_cmp(ptr %t98, ptr @.us_rt_fs_os_core.22)
  %t99 = icmp ne i32 %t100, 0
  br i1 %t99, label %then_41, label %else_42
then_41:
  %t101 = call i32 @up_scope_enter()
  %t102 = load ptr, ptr %t91
  %t103 = call i1 @up_file_remove(ptr %t102)
  %t104 = load ptr, ptr %t97
  %t105 = load ptr, ptr %t91
  %t106 = call i1 @up_file_symlink(ptr %t104, ptr %t105)
  %t107 = xor i1 %t106, true
  br i1 %t107, label %then_44, label %endif_46
then_44:
  store i1 false, ptr %t68
  br label %endif_46
endif_46:
  call void @up_scope_exit(i32 %t101)
  br label %endif_43
else_42:
  store i1 false, ptr %t68
  br label %endif_43
endif_43:
  call void @up_scope_exit(i32 %t94)
  br label %endif_40
else_39:
  %t108 = load ptr, ptr %t86
  %t109 = call i1 @up_fs_is_dir(ptr %t108)
  br i1 %t109, label %then_47, label %else_48
then_47:
  %t110 = call i32 @up_scope_enter()
  %t111 = load ptr, ptr %t86
  call void @up_str_mark_shared(ptr %t111)
  %t112 = load ptr, ptr %t91
  call void @up_str_mark_shared(ptr %t112)
  %t113 = load i64, ptr %t4
  %t114 = add i64 %t113, 1
  %t115 = call i1 @up_rt_fs_os_core_rtFileCopyDirDepth(ptr %t111, ptr %t112, i64 %t114)
  %t116 = xor i1 %t115, true
  br i1 %t116, label %then_50, label %endif_52
then_50:
  store i1 false, ptr %t68
  br label %endif_52
endif_52:
  call void @up_scope_exit(i32 %t110)
  br label %endif_49
else_48:
  %t117 = load ptr, ptr %t86
  %t118 = load ptr, ptr %t91
  %t119 = call i1 @up_file_copy(ptr %t117, ptr %t118)
  %t120 = xor i1 %t119, true
  br i1 %t120, label %then_53, label %endif_55
then_53:
  store i1 false, ptr %t68
  br label %endif_55
endif_55:
  br label %endif_49
endif_49:
  br label %endif_40
endif_40:
  call void @up_scope_exit(i32 %t75)
  br label %fstep_36
fstep_36:
  %t121 = load i64, ptr %t71
  %t122 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t121, i64 1)
  %t123 = extractvalue {i64, i1} %t122, 0
  %t124 = extractvalue {i64, i1} %t122, 1
  store i64 %t123, ptr %t71
  br i1 %t124, label %fend_37, label %fcond_34
fend_37:
  %t125 = load i1, ptr %t68
  call void @up_scope_exit(i32 %t1)
  ret i1 %t125
}

define internal i1 @up_file_copy_dir(ptr %p0, ptr %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  %t4 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t5 = load ptr, ptr %t3
  store ptr null, ptr %t3
  %t6 = call i1 @up_rt_fs_os_core_rtFileCopyDirDepth(ptr %t4, ptr %t5, i64 0)
  call void @up_scope_exit(i32 %t1)
  ret i1 %t6
}

define internal i1 @up_rt_fs_os_core_rtIsExecFile(ptr %p0, i1 %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i1
  %t3 = alloca i1
  %t13 = alloca i64
  %t14 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  store i1 %p1, ptr %t2
  %t4 = load ptr, ptr %t1
  %t5 = call i1 @up_fs_exists(ptr %t4)
  %t6 = xor i1 %t5, true
  store i1 %t6, ptr %t3
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load ptr, ptr %t1
  %t8 = call i1 @up_fs_is_dir(ptr %t7)
  store i1 %t8, ptr %t3
  br label %send_2
send_2:
  %t9 = load i1, ptr %t3
  br i1 %t9, label %then_3, label %endif_5
then_3:
  ret i1 false
endif_5:
  %t10 = load i1, ptr %t2
  br i1 %t10, label %then_6, label %endif_8
then_6:
  ret i1 true
endif_8:
  %t11 = load ptr, ptr %t1
  %t12 = call i64 @up_file_mode(ptr %t11)
  store i64 %t12, ptr %t13
  %t15 = load i64, ptr %t13
  %t16 = icmp sge i64 %t15, 0
  store i1 %t16, ptr %t14
  br i1 %t16, label %srhs_9, label %send_10
srhs_9:
  %t17 = load i64, ptr %t13
  %t18 = and i64 %t17, 73
  %t19 = icmp ne i64 %t18, 0
  store i1 %t19, ptr %t14
  br label %send_10
send_10:
  %t20 = load i1, ptr %t14
  ret i1 %t20
}

define internal ptr @up_rt_fs_os_core_rtWinTryPathExt(ptr %p0, i64 %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t10 = alloca ptr
  %t13 = alloca i64
  %t14 = alloca i64
  %t23 = alloca ptr
  %t35 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t4)
  %t5 = call i1 @up_rt_fs_os_core_rtIsExecFile(ptr %t4, i1 true)
  br i1 %t5, label %then_1, label %endif_3
then_1:
  %t6 = load ptr, ptr %t2
  %t7 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t6, i32 %t7)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t6
endif_3:
  %t8 = load ptr, ptr %t2
  %t9 = call ptr @up_str_to_lower(ptr %t8)
  call void @up_str_promote(ptr %t9, i32 %t1)
  store ptr %t9, ptr %t10
  %t11 = load i64, ptr %t3
  %t12 = call i64 @up_list_len(i64 %t11, i32 133, i32 1)
  store i64 0, ptr %t13
  br label %fcond_4
fcond_4:
  %t15 = load i64, ptr %t13
  %t16 = icmp slt i64 %t15, %t12
  br i1 %t16, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t15, ptr %t14
  %t17 = call i32 @up_scope_enter()
  %t18 = load i64, ptr %t3
  %t19 = load i64, ptr %t14
  %t20 = call ptr @up_list_elem_ptr_8(i64 %t18, i64 %t19, i32 134, i32 1)
  %t21 = load i64, ptr %t20, !tbaa !20
  %t22 = inttoptr i64 %t21 to ptr
  call void @up_str_mark_shared(ptr %t22)
  call void @up_str_promote(ptr %t22, i32 %t17)
  store ptr %t22, ptr %t23
  %t24 = load ptr, ptr %t23
  %t26 = call i32 @up_str_cmp(ptr %t24, ptr @.us_rt_fs_os_core.23)
  %t25 = icmp eq i32 %t26, 0
  br i1 %t25, label %then_8, label %endif_10
then_8:
  call void @up_scope_exit(i32 %t17)
  br label %fstep_6
endif_10:
  %t27 = load ptr, ptr %t10
  %t28 = load ptr, ptr %t23
  %t29 = call i1 @up_str_ends_with(ptr %t27, ptr %t28)
  %t30 = xor i1 %t29, true
  br i1 %t30, label %then_11, label %endif_13
then_11:
  %t31 = call i32 @up_scope_enter()
  %t32 = load ptr, ptr %t2
  %t33 = load ptr, ptr %t23
  %t34 = call ptr @up_str_concat(ptr %t32, ptr %t33)
  store ptr %t34, ptr %t35
  %t36 = load ptr, ptr %t35
  call void @up_str_mark_shared(ptr %t36)
  %t37 = call i1 @up_rt_fs_os_core_rtIsExecFile(ptr %t36, i1 true)
  br i1 %t37, label %then_14, label %endif_16
then_14:
  %t38 = load ptr, ptr %t35
  %t39 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t38, i32 %t39)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t38
endif_16:
  call void @up_scope_exit(i32 %t31)
  br label %endif_13
endif_13:
  call void @up_scope_exit(i32 %t17)
  br label %fstep_6
fstep_6:
  %t40 = load i64, ptr %t13
  %t41 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t40, i64 1)
  %t42 = extractvalue {i64, i1} %t41, 0
  %t43 = extractvalue {i64, i1} %t41, 1
  store i64 %t42, ptr %t13
  br i1 %t43, label %fend_7, label %fcond_4
fend_7:
  %t44 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.24, i32 %t44)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.24
}

define internal ptr @up_os_look_path(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t10 = alloca i1
  %t12 = alloca i64
  %t16 = alloca ptr
  %t24 = alloca i64
  %t27 = alloca i64
  %t28 = alloca i64
  %t39 = alloca ptr
  %t76 = alloca i1
  %t94 = alloca ptr
  %t99 = alloca ptr
  %t106 = alloca i64
  %t109 = alloca i64
  %t110 = alloca i64
  %t120 = alloca ptr
  %t126 = alloca ptr
  %t127 = alloca i1
  %t147 = alloca ptr
  %t153 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t5 = call i32 @up_str_cmp(ptr %t3, ptr @.us_rt_fs_os_core.25)
  %t4 = icmp eq i32 %t5, 0
  br i1 %t4, label %then_1, label %endif_3
then_1:
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.26, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.26
endif_3:
  %t7 = call ptr @up_os_platform()
  %t9 = call i32 @up_str_cmp(ptr %t7, ptr @.us_rt_fs_os_core.27)
  %t8 = icmp eq i32 %t9, 0
  store i1 %t8, ptr %t10
  %t11 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 2, i32 149, i32 1)
  store i64 %t11, ptr %t12
  %t13 = load i1, ptr %t10
  br i1 %t13, label %then_4, label %endif_6
then_4:
  %t14 = call i32 @up_scope_enter()
  %t15 = call ptr @up_env_get(ptr @.us_rt_fs_os_core.28)
  call void @up_str_mark_shared(ptr %t15)
  call void @up_str_promote(ptr %t15, i32 %t14)
  store ptr %t15, ptr %t16
  %t17 = load ptr, ptr %t16
  %t19 = call i32 @up_str_cmp(ptr %t17, ptr @.us_rt_fs_os_core.29)
  %t18 = icmp eq i32 %t19, 0
  br i1 %t18, label %then_7, label %endif_9
then_7:
  %t20 = load ptr, ptr %t16
  %t21 = call ptr @up_str_overwrite(ptr %t20, ptr @.us_rt_fs_os_core.30, i32 %t14, i1 0)
  store ptr %t21, ptr %t16
  br label %endif_9
endif_9:
  %t22 = load ptr, ptr %t16
  %t23 = call i64 @up_str_split(ptr %t22, ptr @.us_rt_fs_os_core.31)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t24
  %t26 = call i64 @up_list_len(i64 %t25, i32 154, i32 1)
  store i64 0, ptr %t27
  br label %fcond_10
fcond_10:
  %t29 = load i64, ptr %t27
  %t30 = icmp slt i64 %t29, %t26
  br i1 %t30, label %fbody_11, label %fend_13
fbody_11:
  store i64 %t29, ptr %t28
  %t31 = call i32 @up_scope_enter()
  %t32 = load i64, ptr %t24
  %t33 = load i64, ptr %t28
  %t34 = call ptr @up_list_elem_ptr_8(i64 %t32, i64 %t33, i32 155, i32 1)
  %t35 = load i64, ptr %t34, !tbaa !20
  %t36 = inttoptr i64 %t35 to ptr
  %t37 = call ptr @up_str_trim(ptr %t36)
  %t38 = call ptr @up_str_to_lower(ptr %t37)
  call void @up_str_promote(ptr %t38, i32 %t31)
  store ptr %t38, ptr %t39
  %t40 = load ptr, ptr %t39
  %t42 = call i32 @up_str_cmp(ptr %t40, ptr @.us_rt_fs_os_core.32)
  %t41 = icmp ne i32 %t42, 0
  br i1 %t41, label %then_14, label %endif_16
then_14:
  %t43 = call i32 @up_scope_enter()
  %t44 = load ptr, ptr %t39
  %t45 = call i1 @up_str_starts_with(ptr %t44, ptr @.us_rt_fs_os_core.33)
  %t46 = xor i1 %t45, true
  br i1 %t46, label %then_17, label %endif_19
then_17:
  %t47 = call i32 @up_scope_enter()
  %t48 = load ptr, ptr %t39
  %t49 = call ptr @up_str_concat(ptr @.us_rt_fs_os_core.34, ptr %t48)
  %t50 = load ptr, ptr %t39
  %t51 = call ptr @up_str_overwrite(ptr %t50, ptr %t49, i32 %t31, i1 0)
  store ptr %t51, ptr %t39
  call void @up_scope_exit(i32 %t47)
  br label %endif_19
endif_19:
  %t52 = load i64, ptr %t12
  %t53 = load ptr, ptr %t39
  %t54 = ptrtoint ptr %t53 to i64
  call void @up_str_mark_shared(ptr %t53)
  %t55 = call i32 @up_handle_owner_scope(i64 %t52)
  call void @up_str_promote(ptr %t53, i32 %t55)
  %t56 = call ptr @up_list_push_slot(i64 %t52, i32 158, i32 1)
  store i64 %t54, ptr %t56, !tbaa !20
  call void @up_scope_exit(i32 %t43)
  br label %endif_16
endif_16:
  call void @up_scope_exit(i32 %t31)
  br label %fstep_12
fstep_12:
  %t57 = load i64, ptr %t27
  %t58 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t57, i64 1)
  %t59 = extractvalue {i64, i1} %t58, 0
  %t60 = extractvalue {i64, i1} %t58, 1
  store i64 %t59, ptr %t27
  br i1 %t60, label %fend_13, label %fcond_10
fend_13:
  %t61 = load i64, ptr %t12
  %t62 = call i64 @up_list_len(i64 %t61, i32 161, i32 1)
  %t63 = icmp eq i64 %t62, 0
  br i1 %t63, label %then_20, label %endif_22
then_20:
  %t64 = load i64, ptr %t12
  %t65 = ptrtoint ptr @.us_rt_fs_os_core.35 to i64
  %t66 = call i32 @up_handle_owner_scope(i64 %t64)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.35, i32 %t66)
  %t67 = call ptr @up_list_push_slot(i64 %t64, i32 162, i32 1)
  store i64 %t65, ptr %t67, !tbaa !20
  %t68 = load i64, ptr %t12
  %t69 = ptrtoint ptr @.us_rt_fs_os_core.36 to i64
  %t70 = call i32 @up_handle_owner_scope(i64 %t68)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.36, i32 %t70)
  %t71 = call ptr @up_list_push_slot(i64 %t68, i32 163, i32 1)
  store i64 %t69, ptr %t71, !tbaa !20
  %t72 = load i64, ptr %t12
  %t73 = ptrtoint ptr @.us_rt_fs_os_core.37 to i64
  %t74 = call i32 @up_handle_owner_scope(i64 %t72)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.37, i32 %t74)
  %t75 = call ptr @up_list_push_slot(i64 %t72, i32 164, i32 1)
  store i64 %t73, ptr %t75, !tbaa !20
  br label %endif_22
endif_22:
  call void @up_scope_exit(i32 %t14)
  br label %endif_6
endif_6:
  %t77 = load ptr, ptr %t2
  %t78 = call i1 @up_str_contains(ptr %t77, ptr @.us_rt_fs_os_core.38)
  store i1 %t78, ptr %t76
  br i1 %t78, label %send_24, label %srhs_23
srhs_23:
  %t79 = load ptr, ptr %t2
  %t80 = call i1 @up_str_contains(ptr %t79, ptr @.us_rt_fs_os_core.39)
  store i1 %t80, ptr %t76
  br label %send_24
send_24:
  %t81 = load i1, ptr %t76
  br i1 %t81, label %then_25, label %endif_27
then_25:
  %t82 = load i1, ptr %t10
  br i1 %t82, label %then_28, label %endif_30
then_28:
  %t83 = call i32 @up_scope_enter()
  %t84 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t84)
  %t85 = load i64, ptr %t12
  %t86 = call ptr @up_rt_fs_os_core_rtWinTryPathExt(ptr %t84, i64 %t85)
  %t87 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t86, i32 %t87)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t86
endif_30:
  %t88 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t88)
  %t89 = call i1 @up_rt_fs_os_core_rtIsExecFile(ptr %t88, i1 false)
  br i1 %t89, label %then_31, label %endif_33
then_31:
  %t90 = load ptr, ptr %t2
  %t91 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t90, i32 %t91)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t90
endif_33:
  %t92 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.40, i32 %t92)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.40
endif_27:
  %t93 = call ptr @up_env_get(ptr @.us_rt_fs_os_core.41)
  call void @up_str_mark_shared(ptr %t93)
  call void @up_str_promote(ptr %t93, i32 %t1)
  store ptr %t93, ptr %t94
  %t95 = load ptr, ptr %t94
  %t97 = call i32 @up_str_cmp(ptr %t95, ptr @.us_rt_fs_os_core.42)
  %t96 = icmp eq i32 %t97, 0
  br i1 %t96, label %then_34, label %endif_36
then_34:
  %t98 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.43, i32 %t98)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.43
endif_36:
  store ptr @.us_rt_fs_os_core.44, ptr %t99
  %t100 = load i1, ptr %t10
  br i1 %t100, label %then_37, label %endif_39
then_37:
  %t101 = load ptr, ptr %t99
  %t102 = call ptr @up_str_overwrite(ptr %t101, ptr @.us_rt_fs_os_core.45, i32 %t1, i1 0)
  store ptr %t102, ptr %t99
  br label %endif_39
endif_39:
  %t103 = load ptr, ptr %t94
  %t104 = load ptr, ptr %t99
  %t105 = call i64 @up_str_split(ptr %t103, ptr %t104)
  store i64 %t105, ptr %t106
  %t107 = load i64, ptr %t106
  %t108 = call i64 @up_list_len(i64 %t107, i32 177, i32 1)
  store i64 0, ptr %t109
  br label %fcond_40
fcond_40:
  %t111 = load i64, ptr %t109
  %t112 = icmp slt i64 %t111, %t108
  br i1 %t112, label %fbody_41, label %fend_43
fbody_41:
  store i64 %t111, ptr %t110
  %t113 = call i32 @up_scope_enter()
  %t114 = load i64, ptr %t106
  %t115 = load i64, ptr %t110
  %t116 = call ptr @up_list_elem_ptr_8(i64 %t114, i64 %t115, i32 178, i32 1)
  %t117 = load i64, ptr %t116, !tbaa !20
  %t118 = inttoptr i64 %t117 to ptr
  %t119 = call ptr @up_str_trim(ptr %t118)
  call void @up_str_promote(ptr %t119, i32 %t113)
  store ptr %t119, ptr %t120
  %t121 = load ptr, ptr %t120
  %t123 = call i32 @up_str_cmp(ptr %t121, ptr @.us_rt_fs_os_core.46)
  %t122 = icmp eq i32 %t123, 0
  br i1 %t122, label %then_44, label %endif_46
then_44:
  call void @up_scope_exit(i32 %t113)
  br label %fstep_42
endif_46:
  %t124 = load ptr, ptr %t120
  %t125 = call ptr @up_str_replace(ptr %t124, ptr @.us_rt_fs_os_core.47, ptr @.us_rt_fs_os_core.48)
  call void @up_str_promote(ptr %t125, i32 %t113)
  store ptr %t125, ptr %t126
  br label %wcond_47
wcond_47:
  %t128 = load ptr, ptr %t126
  %t129 = call i64 @up_str_len(ptr %t128)
  %t130 = icmp sgt i64 %t129, 1
  store i1 %t130, ptr %t127
  br i1 %t130, label %srhs_50, label %send_51
srhs_50:
  %t131 = load ptr, ptr %t126
  %t132 = call i1 @up_str_ends_with(ptr %t131, ptr @.us_rt_fs_os_core.49)
  store i1 %t132, ptr %t127
  br label %send_51
send_51:
  %t133 = load i1, ptr %t127
  br i1 %t133, label %wbody_48, label %wend_49
wbody_48:
  %t134 = call i32 @up_scope_enter()
  %t135 = load ptr, ptr %t126
  %t136 = load ptr, ptr %t126
  %t137 = call i64 @up_str_len(ptr %t136)
  %t138 = sub i64 %t137, 1
  %t139 = call %UpSpan @up_str_read_n(ptr %t135, i64 0, i64 %t138, i32 182, i32 1)
  %t140 = call ptr @up_span_to_str(%UpSpan %t139)
  %t141 = load ptr, ptr %t126
  %t142 = call ptr @up_str_overwrite(ptr %t141, ptr %t140, i32 %t113, i1 0)
  store ptr %t142, ptr %t126
  call void @up_scope_exit(i32 %t134)
  br label %wcond_47
wend_49:
  %t143 = load ptr, ptr %t126
  %t144 = call ptr @up_str_concat(ptr %t143, ptr @.us_rt_fs_os_core.50)
  %t145 = load ptr, ptr %t2
  %t146 = call ptr @up_str_concat(ptr %t144, ptr %t145)
  store ptr %t146, ptr %t147
  %t148 = load i1, ptr %t10
  br i1 %t148, label %then_52, label %else_53
then_52:
  %t149 = call i32 @up_scope_enter()
  %t150 = load ptr, ptr %t147
  call void @up_str_mark_shared(ptr %t150)
  %t151 = load i64, ptr %t12
  %t152 = call ptr @up_rt_fs_os_core_rtWinTryPathExt(ptr %t150, i64 %t151)
  call void @up_str_mark_shared(ptr %t152)
  call void @up_str_promote(ptr %t152, i32 %t149)
  store ptr %t152, ptr %t153
  %t154 = load ptr, ptr %t153
  %t156 = call i32 @up_str_cmp(ptr %t154, ptr @.us_rt_fs_os_core.51)
  %t155 = icmp ne i32 %t156, 0
  br i1 %t155, label %then_55, label %endif_57
then_55:
  %t157 = load ptr, ptr %t153
  %t158 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t157, i32 %t158)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t157
endif_57:
  call void @up_scope_exit(i32 %t149)
  br label %endif_54
else_53:
  %t159 = load ptr, ptr %t147
  call void @up_str_mark_shared(ptr %t159)
  %t160 = call i1 @up_rt_fs_os_core_rtIsExecFile(ptr %t159, i1 false)
  br i1 %t160, label %then_58, label %endif_60
then_58:
  %t161 = load ptr, ptr %t147
  %t162 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t161, i32 %t162)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t161
endif_60:
  br label %endif_54
endif_54:
  call void @up_scope_exit(i32 %t113)
  br label %fstep_42
fstep_42:
  %t163 = load i64, ptr %t109
  %t164 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t163, i64 1)
  %t165 = extractvalue {i64, i1} %t164, 0
  %t166 = extractvalue {i64, i1} %t164, 1
  store i64 %t165, ptr %t109
  br i1 %t166, label %fend_43, label %fcond_40
fend_43:
  %t167 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_fs_os_core.52, i32 %t167)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_fs_os_core.52
}

define internal ptr @up_proc_shell_quote(ptr %p0) {
entry:
  %t2 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call ptr @up_str_replace(ptr %t3, ptr @.us_rt_fs_os_core.54, ptr @.us_rt_fs_os_core.55)
  %t5 = call ptr @up_str_concat(ptr @.us_rt_fs_os_core.53, ptr %t4)
  %t6 = call ptr @up_str_concat(ptr %t5, ptr @.us_rt_fs_os_core.56)
  %t7 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t6, i32 %t7)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t6
}

; === Self-hosted runtime module: runtime/up/hash_core.up ===
@.us_rt_hash_core.1 = private unnamed_addr constant [37 x i8] c"E_BOUNDS: Bytes offset out of bounds\00", align 1
@.us_rt_hash_core.2 = private unnamed_addr constant [37 x i8] c"E_BOUNDS: Bytes offset out of bounds\00", align 1
@.us_rt_hash_core.3 = private unnamed_addr constant [37 x i8] c"E_BOUNDS: Bytes offset out of bounds\00", align 1
@.us_rt_hash_core.4 = private unnamed_addr constant [37 x i8] c"E_BOUNDS: Bytes offset out of bounds\00", align 1
@.us_rt_hash_core.5 = private unnamed_addr constant [37 x i8] c"E_BOUNDS: Bytes offset out of bounds\00", align 1
@.us_rt_hash_core.6 = private unnamed_addr constant [1 x i8] c"\00", align 1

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
  %t21 = call %UpSpan @up_str_read_n(ptr %t19, i64 0, i64 %t20, i32 14, i32 1)
  store %UpSpan %t21, ptr %t22
  %t23 = load ptr, ptr %t2
  %t24 = load i64, ptr %t8
  %t25 = call %UpSpan @up_str_read_n(ptr %t23, i64 0, i64 %t24, i32 15, i32 1)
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
  %t35 = call i64 @up_span_byte_at(%UpSpan %t33, i64 %t34, i32 17, i32 1)
  %t36 = load %UpSpan, ptr %t26
  %t37 = load i64, ptr %t29
  %t38 = call i64 @up_span_byte_at(%UpSpan %t36, i64 %t37, i32 17, i32 1)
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
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 37, i32 1)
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
  %t19 = call i64 @up_span_byte_at(%UpSpan %t17, i64 %t18, i32 39, i32 1)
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
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 50, i32 1)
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
  %t19 = call i64 @up_span_byte_at(%UpSpan %t17, i64 %t18, i32 52, i32 1)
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

define internal i64 @up_hash_fnv1a32_str(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t5 = alloca i64
  %t9 = alloca %UpSpan
  %t11 = alloca i64
  %t12 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 2166136261, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load ptr, ptr %t1
  %t7 = load i64, ptr %t5
  %t8 = call %UpSpan @up_str_read_n(ptr %t6, i64 0, i64 %t7, i32 63, i32 1)
  store %UpSpan %t8, ptr %t9
  %t10 = load i64, ptr %t5
  store i64 0, ptr %t11
  br label %fcond_1
fcond_1:
  %t13 = load i64, ptr %t11
  %t14 = icmp slt i64 %t13, %t10
  br i1 %t14, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t13, ptr %t12
  %t15 = load i64, ptr %t2
  %t16 = load %UpSpan, ptr %t9
  %t17 = load i64, ptr %t12
  %t18 = call i64 @up_span_byte_at(%UpSpan %t16, i64 %t17, i32 65, i32 1)
  %t19 = xor i64 %t15, %t18
  %t20 = mul i64 %t19, 16777619
  %t21 = and i64 %t20, 4294967295
  store i64 %t21, ptr %t2
  br label %fstep_3
fstep_3:
  %t22 = load i64, ptr %t11
  %t23 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t22, i64 1)
  %t24 = extractvalue {i64, i1} %t23, 0
  %t25 = extractvalue {i64, i1} %t23, 1
  store i64 %t24, ptr %t11
  br i1 %t25, label %fend_4, label %fcond_1
fend_4:
  %t26 = load i64, ptr %t2
  ret i64 %t26
}

define internal i64 @up_bytes_fnv1a32(i64 %p0) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t6 = alloca i64
  %t8 = alloca i64
  %t9 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 2166136261, ptr %t3
  %t4 = load i64, ptr %t2
  %t5 = call i64 @up_bytes_len(i64 %t4)
  store i64 %t5, ptr %t6
  %t7 = load i64, ptr %t6
  store i64 0, ptr %t8
  br label %fcond_1
fcond_1:
  %t10 = load i64, ptr %t8
  %t11 = icmp slt i64 %t10, %t7
  br i1 %t11, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t10, ptr %t9
  %t12 = call i32 @up_scope_enter()
  %t13 = load i64, ptr %t3
  %t14 = load i64, ptr %t2
  %t15 = load i64, ptr %t9
  %t16 = call i64 @up_bytes_get(i64 %t14, i64 %t15)
  %t17 = xor i64 %t13, %t16
  %t18 = mul i64 %t17, 16777619
  %t19 = and i64 %t18, 4294967295
  store i64 %t19, ptr %t3
  call void @up_scope_exit(i32 %t12)
  br label %fstep_3
fstep_3:
  %t20 = load i64, ptr %t8
  %t21 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t20, i64 1)
  %t22 = extractvalue {i64, i1} %t21, 0
  %t23 = extractvalue {i64, i1} %t21, 1
  store i64 %t22, ptr %t8
  br i1 %t23, label %fend_4, label %fcond_1
fend_4:
  %t24 = load i64, ptr %t3
  call void @up_scope_exit(i32 %t1)
  ret i64 %t24
}

define internal i64 @up_bytes_fnv1a32_update(i64 %p0, i64 %p1) alwaysinline nounwind {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = load i64, ptr %t2
  %t5 = xor i64 %t3, %t4
  %t6 = mul i64 %t5, 16777619
  %t7 = and i64 %t6, 4294967295
  ret i64 %t7
}

define internal i64 @up_strings_fnv1a32_update(i64 %p0, ptr %p1) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca ptr
  %t5 = alloca i64
  %t8 = alloca i64
  %t12 = alloca %UpSpan
  %t14 = alloca i64
  %t15 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store ptr %p1, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = and i64 %t3, 4294967295
  store i64 %t4, ptr %t5
  %t6 = load ptr, ptr %t2
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load ptr, ptr %t2
  %t10 = load i64, ptr %t8
  %t11 = call %UpSpan @up_str_read_n(ptr %t9, i64 0, i64 %t10, i32 92, i32 1)
  store %UpSpan %t11, ptr %t12
  %t13 = load i64, ptr %t8
  store i64 0, ptr %t14
  br label %fcond_1
fcond_1:
  %t16 = load i64, ptr %t14
  %t17 = icmp slt i64 %t16, %t13
  br i1 %t17, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t16, ptr %t15
  %t18 = load i64, ptr %t5
  %t19 = load %UpSpan, ptr %t12
  %t20 = load i64, ptr %t15
  %t21 = call i64 @up_span_byte_at(%UpSpan %t19, i64 %t20, i32 94, i32 1)
  %t22 = xor i64 %t18, %t21
  %t23 = mul i64 %t22, 16777619
  %t24 = and i64 %t23, 4294967295
  store i64 %t24, ptr %t5
  br label %fstep_3
fstep_3:
  %t25 = load i64, ptr %t14
  %t26 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t25, i64 1)
  %t27 = extractvalue {i64, i1} %t26, 0
  %t28 = extractvalue {i64, i1} %t26, 1
  store i64 %t27, ptr %t14
  br i1 %t28, label %fend_4, label %fcond_1
fend_4:
  %t29 = load i64, ptr %t5
  ret i64 %t29
}

define internal i64 @up_comp_crc32_slice(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t8 = alloca i1
  %t9 = alloca i1
  %t20 = alloca i64
  %t29 = alloca i64
  %t31 = alloca i64
  %t32 = alloca i64
  %t44 = alloca i64
  %t45 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_bytes_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t10 = load i64, ptr %t3
  %t11 = icmp slt i64 %t10, 0
  store i1 %t11, ptr %t9
  br i1 %t11, label %send_2, label %srhs_1
srhs_1:
  %t12 = load i64, ptr %t4
  %t13 = icmp sle i64 %t12, 0
  store i1 %t13, ptr %t9
  br label %send_2
send_2:
  %t14 = load i1, ptr %t9
  store i1 %t14, ptr %t8
  br i1 %t14, label %send_4, label %srhs_3
srhs_3:
  %t15 = load i64, ptr %t3
  %t16 = load i64, ptr %t7
  %t17 = icmp sge i64 %t15, %t16
  store i1 %t17, ptr %t8
  br label %send_4
send_4:
  %t18 = load i1, ptr %t8
  br i1 %t18, label %then_5, label %endif_7
then_5:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_7:
  %t19 = load i64, ptr %t4
  store i64 %t19, ptr %t20
  %t21 = load i64, ptr %t3
  %t22 = load i64, ptr %t20
  %t23 = add i64 %t21, %t22
  %t24 = load i64, ptr %t7
  %t25 = icmp sgt i64 %t23, %t24
  br i1 %t25, label %then_8, label %endif_10
then_8:
  %t26 = load i64, ptr %t7
  %t27 = load i64, ptr %t3
  %t28 = sub i64 %t26, %t27
  store i64 %t28, ptr %t20
  br label %endif_10
endif_10:
  store i64 4294967295, ptr %t29
  %t30 = load i64, ptr %t20
  store i64 0, ptr %t31
  br label %fcond_11
fcond_11:
  %t33 = load i64, ptr %t31
  %t34 = icmp slt i64 %t33, %t30
  br i1 %t34, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t33, ptr %t32
  %t35 = call i32 @up_scope_enter()
  %t36 = load i64, ptr %t29
  %t37 = load i64, ptr %t2
  %t38 = load i64, ptr %t3
  %t39 = load i64, ptr %t32
  %t40 = add i64 %t38, %t39
  %t41 = call i64 @up_bytes_get(i64 %t37, i64 %t40)
  %t42 = and i64 %t41, 255
  %t43 = xor i64 %t36, %t42
  store i64 %t43, ptr %t29
  store i64 0, ptr %t44
  br label %fcond_15
fcond_15:
  %t46 = load i64, ptr %t44
  %t47 = icmp slt i64 %t46, 8
  br i1 %t47, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t46, ptr %t45
  %t48 = load i64, ptr %t29
  %t49 = and i64 %t48, 1
  %t50 = icmp ne i64 %t49, 0
  br i1 %t50, label %then_19, label %else_20
then_19:
  %t51 = load i64, ptr %t29
  %t53 = and i64 1, 63
  %t52 = lshr i64 %t51, %t53
  %t54 = xor i64 %t52, 3988292384
  %t55 = and i64 %t54, 4294967295
  store i64 %t55, ptr %t29
  br label %endif_21
else_20:
  %t56 = load i64, ptr %t29
  %t58 = and i64 1, 63
  %t57 = lshr i64 %t56, %t58
  %t59 = and i64 %t57, 4294967295
  store i64 %t59, ptr %t29
  br label %endif_21
endif_21:
  br label %fstep_17
fstep_17:
  %t60 = load i64, ptr %t44
  %t61 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t60, i64 1)
  %t62 = extractvalue {i64, i1} %t61, 0
  %t63 = extractvalue {i64, i1} %t61, 1
  store i64 %t62, ptr %t44
  br i1 %t63, label %fend_18, label %fcond_15
fend_18:
  call void @up_scope_exit(i32 %t35)
  br label %fstep_13
fstep_13:
  %t64 = load i64, ptr %t31
  %t65 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t64, i64 1)
  %t66 = extractvalue {i64, i1} %t65, 0
  %t67 = extractvalue {i64, i1} %t65, 1
  store i64 %t66, ptr %t31
  br i1 %t67, label %fend_14, label %fcond_11
fend_14:
  %t68 = load i64, ptr %t29
  %t69 = xor i64 %t68, 4294967295
  %t70 = and i64 %t69, 4294967295
  call void @up_scope_exit(i32 %t1)
  ret i64 %t70
}

define internal i64 @up_comp_adler32_slice(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t8 = alloca i1
  %t9 = alloca i1
  %t20 = alloca i64
  %t29 = alloca i64
  %t30 = alloca i64
  %t31 = alloca i64
  %t38 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_bytes_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t10 = load i64, ptr %t3
  %t11 = icmp slt i64 %t10, 0
  store i1 %t11, ptr %t9
  br i1 %t11, label %send_2, label %srhs_1
srhs_1:
  %t12 = load i64, ptr %t4
  %t13 = icmp sle i64 %t12, 0
  store i1 %t13, ptr %t9
  br label %send_2
send_2:
  %t14 = load i1, ptr %t9
  store i1 %t14, ptr %t8
  br i1 %t14, label %send_4, label %srhs_3
srhs_3:
  %t15 = load i64, ptr %t3
  %t16 = load i64, ptr %t7
  %t17 = icmp sge i64 %t15, %t16
  store i1 %t17, ptr %t8
  br label %send_4
send_4:
  %t18 = load i1, ptr %t8
  br i1 %t18, label %then_5, label %endif_7
then_5:
  call void @up_scope_exit(i32 %t1)
  ret i64 1
endif_7:
  %t19 = load i64, ptr %t4
  store i64 %t19, ptr %t20
  %t21 = load i64, ptr %t3
  %t22 = load i64, ptr %t20
  %t23 = add i64 %t21, %t22
  %t24 = load i64, ptr %t7
  %t25 = icmp sgt i64 %t23, %t24
  br i1 %t25, label %then_8, label %endif_10
then_8:
  %t26 = load i64, ptr %t7
  %t27 = load i64, ptr %t3
  %t28 = sub i64 %t26, %t27
  store i64 %t28, ptr %t20
  br label %endif_10
endif_10:
  store i64 1, ptr %t29
  store i64 0, ptr %t30
  store i64 0, ptr %t31
  br label %wcond_11
wcond_11:
  %t32 = load i64, ptr %t31
  %t33 = load i64, ptr %t20
  %t34 = icmp slt i64 %t32, %t33
  br i1 %t34, label %wbody_12, label %wend_13
wbody_12:
  %t35 = call i32 @up_scope_enter()
  %t36 = load i64, ptr %t31
  %t37 = add i64 %t36, 5552
  store i64 %t37, ptr %t38
  %t39 = load i64, ptr %t38
  %t40 = load i64, ptr %t20
  %t41 = icmp sgt i64 %t39, %t40
  br i1 %t41, label %then_14, label %endif_16
then_14:
  %t42 = load i64, ptr %t20
  store i64 %t42, ptr %t38
  br label %endif_16
endif_16:
  br label %wcond_17
wcond_17:
  %t43 = load i64, ptr %t31
  %t44 = load i64, ptr %t38
  %t45 = icmp slt i64 %t43, %t44
  br i1 %t45, label %wbody_18, label %wend_19
wbody_18:
  %t46 = call i32 @up_scope_enter()
  %t47 = load i64, ptr %t2
  %t48 = load i64, ptr %t3
  %t49 = load i64, ptr %t31
  %t50 = add i64 %t48, %t49
  %t51 = call i64 @up_bytes_get(i64 %t47, i64 %t50)
  %t52 = and i64 %t51, 255
  %t53 = load i64, ptr %t29
  %t54 = add i64 %t53, %t52
  store i64 %t54, ptr %t29
  %t55 = load i64, ptr %t29
  %t56 = load i64, ptr %t30
  %t57 = add i64 %t56, %t55
  store i64 %t57, ptr %t30
  %t58 = load i64, ptr %t31
  %t59 = add i64 %t58, 1
  store i64 %t59, ptr %t31
  call void @up_scope_exit(i32 %t46)
  br label %wcond_17
wend_19:
  %t60 = load i64, ptr %t29
  %t61 = srem i64 %t60, 65521
  store i64 %t61, ptr %t29
  %t62 = load i64, ptr %t30
  %t63 = srem i64 %t62, 65521
  store i64 %t63, ptr %t30
  call void @up_scope_exit(i32 %t35)
  br label %wcond_11
wend_13:
  %t64 = load i64, ptr %t30
  %t66 = and i64 16, 63
  %t65 = shl i64 %t64, %t66
  %t67 = load i64, ptr %t29
  %t68 = or i64 %t65, %t67
  %t69 = and i64 %t68, 4294967295
  call void @up_scope_exit(i32 %t1)
  ret i64 %t69
}

define internal i64 @up_bytes_from_list(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t10 = alloca i64
  %t11 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_list_len(i64 %t3, i32 147, i32 1)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytes_alloc(i64 %t6)
  call void @up_mark_shared(i64 %t7)
  call void @up_promote(i64 %t7, i32 %t1)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  store i64 0, ptr %t10
  br label %fcond_1
fcond_1:
  %t12 = load i64, ptr %t10
  %t13 = icmp slt i64 %t12, %t9
  br i1 %t13, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t12, ptr %t11
  %t14 = load i64, ptr %t8
  %t15 = load i64, ptr %t11
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t11
  %t18 = call ptr @up_list_elem_ptr_8(i64 %t16, i64 %t17, i32 150, i32 1)
  %t19 = load i64, ptr %t18, !tbaa !20
  %t20 = and i64 %t19, 255
  %t21 = call i64 @up_bytes_set(i64 %t14, i64 %t15, i64 %t20)
  br label %fstep_3
fstep_3:
  %t22 = load i64, ptr %t10
  %t23 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t22, i64 1)
  %t24 = extractvalue {i64, i1} %t23, 0
  %t25 = extractvalue {i64, i1} %t23, 1
  store i64 %t24, ptr %t10
  br i1 %t25, label %fend_4, label %fcond_1
fend_4:
  %t26 = load i64, ptr %t8
  %t27 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t26, i32 %t27)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t26
}

define internal i64 @up_bytes_to_list(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t7 = alloca i64
  %t11 = alloca i64
  %t12 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 159, i32 1)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  %t9 = load i64, ptr %t5
  call void @up_list_reserve(i64 %t8, i64 %t9, i32 160, i32 1)
  %t10 = load i64, ptr %t5
  store i64 0, ptr %t11
  br label %fcond_1
fcond_1:
  %t13 = load i64, ptr %t11
  %t14 = icmp slt i64 %t13, %t10
  br i1 %t14, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t13, ptr %t12
  %t15 = call i32 @up_scope_enter()
  %t16 = load i64, ptr %t7
  %t17 = load i64, ptr %t2
  %t18 = load i64, ptr %t12
  %t19 = call i64 @up_bytes_get(i64 %t17, i64 %t18)
  %t20 = call ptr @up_list_push_slot(i64 %t16, i32 162, i32 1)
  store i64 %t19, ptr %t20, !tbaa !20
  call void @up_scope_exit(i32 %t15)
  br label %fstep_3
fstep_3:
  %t21 = load i64, ptr %t11
  %t22 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t21, i64 1)
  %t23 = extractvalue {i64, i1} %t22, 0
  %t24 = extractvalue {i64, i1} %t22, 1
  store i64 %t23, ptr %t11
  br i1 %t24, label %fend_4, label %fcond_1
fend_4:
  %t25 = load i64, ptr %t7
  %t26 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t25, i32 %t26)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t25
}

define internal i64 @up_bytes_clone(i64 %p0) {
entry:
  %t2 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = call i64 @up_bytes_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = call i64 @up_bytes_alloc(i64 %t6)
  call void @up_mark_shared(i64 %t7)
  call void @up_promote(i64 %t7, i32 %t1)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t5
  %t10 = icmp sgt i64 %t9, 0
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = load i64, ptr %t8
  %t12 = load i64, ptr %t2
  %t13 = load i64, ptr %t5
  %t14 = call i64 @up_bytes_copy_from(i64 %t11, i64 0, i64 %t12, i64 0, i64 %t13)
  br label %endif_3
endif_3:
  %t15 = load i64, ptr %t8
  %t16 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t15, i32 %t16)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t15
}

define internal i64 @up_bytes_index_of(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t6 = alloca i64
  %t9 = alloca i64
  %t18 = alloca i64
  %t23 = alloca i64
  %t25 = alloca i64
  %t26 = alloca i64
  %t35 = alloca i1
  %t37 = alloca i64
  %t38 = alloca i64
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
  %t10 = load i64, ptr %t9
  %t11 = icmp eq i64 %t10, 0
  br i1 %t11, label %then_1, label %endif_3
then_1:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_3:
  %t12 = load i64, ptr %t9
  %t13 = load i64, ptr %t6
  %t14 = icmp sgt i64 %t12, %t13
  br i1 %t14, label %then_4, label %endif_6
then_4:
  %t15 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t15
endif_6:
  %t16 = load i64, ptr %t3
  %t17 = call i64 @up_bytes_get(i64 %t16, i64 0)
  store i64 %t17, ptr %t18
  %t19 = load i64, ptr %t6
  %t20 = load i64, ptr %t9
  %t21 = sub i64 %t19, %t20
  %t22 = add i64 %t21, 1
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t23
  store i64 0, ptr %t25
  br label %fcond_7
fcond_7:
  %t27 = load i64, ptr %t25
  %t28 = icmp slt i64 %t27, %t24
  br i1 %t28, label %fbody_8, label %fend_10
fbody_8:
  store i64 %t27, ptr %t26
  %t29 = call i32 @up_scope_enter()
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t26
  %t32 = call i64 @up_bytes_get(i64 %t30, i64 %t31)
  %t33 = load i64, ptr %t18
  %t34 = icmp ne i64 %t32, %t33
  br i1 %t34, label %then_11, label %endif_13
then_11:
  call void @up_scope_exit(i32 %t29)
  br label %fstep_9
endif_13:
  store i1 true, ptr %t35
  %t36 = load i64, ptr %t9
  store i64 1, ptr %t37
  br label %fcond_14
fcond_14:
  %t39 = load i64, ptr %t37
  %t40 = icmp slt i64 %t39, %t36
  br i1 %t40, label %fbody_15, label %fend_17
fbody_15:
  store i64 %t39, ptr %t38
  %t41 = call i32 @up_scope_enter()
  %t42 = load i64, ptr %t2
  %t43 = load i64, ptr %t26
  %t44 = load i64, ptr %t38
  %t45 = add i64 %t43, %t44
  %t46 = call i64 @up_bytes_get(i64 %t42, i64 %t45)
  %t47 = load i64, ptr %t3
  %t48 = load i64, ptr %t38
  %t49 = call i64 @up_bytes_get(i64 %t47, i64 %t48)
  %t50 = icmp ne i64 %t46, %t49
  br i1 %t50, label %then_18, label %endif_20
then_18:
  store i1 false, ptr %t35
  call void @up_scope_exit(i32 %t41)
  br label %fend_17
endif_20:
  call void @up_scope_exit(i32 %t41)
  br label %fstep_16
fstep_16:
  %t51 = load i64, ptr %t37
  %t52 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t51, i64 1)
  %t53 = extractvalue {i64, i1} %t52, 0
  %t54 = extractvalue {i64, i1} %t52, 1
  store i64 %t53, ptr %t37
  br i1 %t54, label %fend_17, label %fcond_14
fend_17:
  %t55 = load i1, ptr %t35
  br i1 %t55, label %then_21, label %endif_23
then_21:
  %t56 = load i64, ptr %t26
  call void @up_scope_exit(i32 %t1)
  ret i64 %t56
endif_23:
  call void @up_scope_exit(i32 %t29)
  br label %fstep_9
fstep_9:
  %t57 = load i64, ptr %t25
  %t58 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t57, i64 1)
  %t59 = extractvalue {i64, i1} %t58, 0
  %t60 = extractvalue {i64, i1} %t58, 1
  store i64 %t59, ptr %t25
  br i1 %t60, label %fend_10, label %fcond_7
fend_10:
  %t61 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t61
}

define internal i64 @up_bytes_read_i24_le(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  %t32 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 3
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytes_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  %t13 = call i32 @up_scope_enter()
  %t14 = call i64 @up_err_new(i64 -1, ptr @.us_rt_hash_core.1)
  call void @up_throw_error(i64 %t14, i32 204, i32 1)
  unreachable
endif_5:
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t3
  %t17 = call i64 @up_bytes_get(i64 %t15, i64 %t16)
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t3
  %t20 = add i64 %t19, 1
  %t21 = call i64 @up_bytes_get(i64 %t18, i64 %t20)
  %t23 = and i64 8, 63
  %t22 = shl i64 %t21, %t23
  %t24 = or i64 %t17, %t22
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t3
  %t27 = add i64 %t26, 2
  %t28 = call i64 @up_bytes_get(i64 %t25, i64 %t27)
  %t30 = and i64 16, 63
  %t29 = shl i64 %t28, %t30
  %t31 = or i64 %t24, %t29
  store i64 %t31, ptr %t32
  %t33 = load i64, ptr %t32
  %t34 = and i64 %t33, 8388608
  %t35 = icmp ne i64 %t34, 0
  br i1 %t35, label %then_6, label %endif_8
then_6:
  %t36 = load i64, ptr %t32
  %t37 = sub i64 %t36, 16777216
  call void @up_scope_exit(i32 %t1)
  ret i64 %t37
endif_8:
  %t38 = load i64, ptr %t32
  call void @up_scope_exit(i32 %t1)
  ret i64 %t38
}

define internal i64 @up_bytes_write_i24_le(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t6 = load i64, ptr %t3
  %t7 = icmp slt i64 %t6, 0
  store i1 %t7, ptr %t5
  br i1 %t7, label %send_2, label %srhs_1
srhs_1:
  %t8 = load i64, ptr %t3
  %t9 = add i64 %t8, 3
  %t10 = load i64, ptr %t2
  %t11 = call i64 @up_bytes_len(i64 %t10)
  %t12 = icmp sgt i64 %t9, %t11
  store i1 %t12, ptr %t5
  br label %send_2
send_2:
  %t13 = load i1, ptr %t5
  br i1 %t13, label %then_3, label %endif_5
then_3:
  %t14 = call i32 @up_scope_enter()
  %t15 = call i64 @up_err_new(i64 -1, ptr @.us_rt_hash_core.2)
  call void @up_throw_error(i64 %t15, i32 213, i32 1)
  unreachable
endif_5:
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t3
  %t18 = load i64, ptr %t4
  %t19 = and i64 %t18, 255
  %t20 = call i64 @up_bytes_set(i64 %t16, i64 %t17, i64 %t19)
  %t21 = load i64, ptr %t2
  %t22 = load i64, ptr %t3
  %t23 = add i64 %t22, 1
  %t24 = load i64, ptr %t4
  %t26 = and i64 8, 63
  %t25 = ashr i64 %t24, %t26
  %t27 = and i64 %t25, 255
  %t28 = call i64 @up_bytes_set(i64 %t21, i64 %t23, i64 %t27)
  %t29 = load i64, ptr %t2
  %t30 = load i64, ptr %t3
  %t31 = add i64 %t30, 2
  %t32 = load i64, ptr %t4
  %t34 = and i64 16, 63
  %t33 = ashr i64 %t32, %t34
  %t35 = and i64 %t33, 255
  %t36 = call i64 @up_bytes_set(i64 %t29, i64 %t31, i64 %t35)
  %t37 = load i64, ptr %t2
  %t38 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t37, i32 %t38)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t37
}

define internal i64 @up_bytes_read_u24_le(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 3
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytes_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  %t13 = call i32 @up_scope_enter()
  %t14 = call i64 @up_err_new(i64 -1, ptr @.us_rt_hash_core.3)
  call void @up_throw_error(i64 %t14, i32 223, i32 1)
  unreachable
endif_5:
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t3
  %t17 = call i64 @up_bytes_get(i64 %t15, i64 %t16)
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t3
  %t20 = add i64 %t19, 1
  %t21 = call i64 @up_bytes_get(i64 %t18, i64 %t20)
  %t23 = and i64 8, 63
  %t22 = shl i64 %t21, %t23
  %t24 = or i64 %t17, %t22
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t3
  %t27 = add i64 %t26, 2
  %t28 = call i64 @up_bytes_get(i64 %t25, i64 %t27)
  %t30 = and i64 16, 63
  %t29 = shl i64 %t28, %t30
  %t31 = or i64 %t24, %t29
  call void @up_scope_exit(i32 %t1)
  ret i64 %t31
}

define internal i64 @up_bytes_write_u24_le(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = load i64, ptr %t3
  %t7 = load i64, ptr %t4
  %t8 = call i64 @up_bytes_write_i24_le(i64 %t5, i64 %t6, i64 %t7)
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t8, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t8
}

define internal i64 @up_bytes_read_u24_be(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 3
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytes_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  %t13 = call i32 @up_scope_enter()
  %t14 = call i64 @up_err_new(i64 -1, ptr @.us_rt_hash_core.4)
  call void @up_throw_error(i64 %t14, i32 236, i32 1)
  unreachable
endif_5:
  %t15 = load i64, ptr %t2
  %t16 = load i64, ptr %t3
  %t17 = call i64 @up_bytes_get(i64 %t15, i64 %t16)
  %t19 = and i64 16, 63
  %t18 = shl i64 %t17, %t19
  %t20 = load i64, ptr %t2
  %t21 = load i64, ptr %t3
  %t22 = add i64 %t21, 1
  %t23 = call i64 @up_bytes_get(i64 %t20, i64 %t22)
  %t25 = and i64 8, 63
  %t24 = shl i64 %t23, %t25
  %t26 = or i64 %t18, %t24
  %t27 = load i64, ptr %t2
  %t28 = load i64, ptr %t3
  %t29 = add i64 %t28, 2
  %t30 = call i64 @up_bytes_get(i64 %t27, i64 %t29)
  %t31 = or i64 %t26, %t30
  call void @up_scope_exit(i32 %t1)
  ret i64 %t31
}

define internal i64 @up_bytes_write_u24_be(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t6 = load i64, ptr %t3
  %t7 = icmp slt i64 %t6, 0
  store i1 %t7, ptr %t5
  br i1 %t7, label %send_2, label %srhs_1
srhs_1:
  %t8 = load i64, ptr %t3
  %t9 = add i64 %t8, 3
  %t10 = load i64, ptr %t2
  %t11 = call i64 @up_bytes_len(i64 %t10)
  %t12 = icmp sgt i64 %t9, %t11
  store i1 %t12, ptr %t5
  br label %send_2
send_2:
  %t13 = load i1, ptr %t5
  br i1 %t13, label %then_3, label %endif_5
then_3:
  %t14 = call i32 @up_scope_enter()
  %t15 = call i64 @up_err_new(i64 -1, ptr @.us_rt_hash_core.5)
  call void @up_throw_error(i64 %t15, i32 243, i32 1)
  unreachable
endif_5:
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t3
  %t18 = load i64, ptr %t4
  %t20 = and i64 16, 63
  %t19 = ashr i64 %t18, %t20
  %t21 = and i64 %t19, 255
  %t22 = call i64 @up_bytes_set(i64 %t16, i64 %t17, i64 %t21)
  %t23 = load i64, ptr %t2
  %t24 = load i64, ptr %t3
  %t25 = add i64 %t24, 1
  %t26 = load i64, ptr %t4
  %t28 = and i64 8, 63
  %t27 = ashr i64 %t26, %t28
  %t29 = and i64 %t27, 255
  %t30 = call i64 @up_bytes_set(i64 %t23, i64 %t25, i64 %t29)
  %t31 = load i64, ptr %t2
  %t32 = load i64, ptr %t3
  %t33 = add i64 %t32, 2
  %t34 = load i64, ptr %t4
  %t35 = and i64 %t34, 255
  %t36 = call i64 @up_bytes_set(i64 %t31, i64 %t33, i64 %t35)
  %t37 = load i64, ptr %t2
  %t38 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t37, i32 %t38)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t37
}

define internal i64 @up_bytebuf_push_u24_le(i64 %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = load i64, ptr %t2
  %t5 = and i64 %t4, 255
  %t6 = call i64 @up_bytebuf_push(i64 %t3, i64 %t5)
  %t7 = load i64, ptr %t1
  %t8 = load i64, ptr %t2
  %t10 = and i64 8, 63
  %t9 = ashr i64 %t8, %t10
  %t11 = and i64 %t9, 255
  %t12 = call i64 @up_bytebuf_push(i64 %t7, i64 %t11)
  %t13 = load i64, ptr %t1
  %t14 = load i64, ptr %t2
  %t16 = and i64 16, 63
  %t15 = ashr i64 %t14, %t16
  %t17 = and i64 %t15, 255
  %t18 = call i64 @up_bytebuf_push(i64 %t13, i64 %t17)
  %t19 = load i64, ptr %t1
  ret i64 %t19
}

define internal i64 @up_bytebuf_push_u24_be(i64 %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = load i64, ptr %t2
  %t6 = and i64 16, 63
  %t5 = ashr i64 %t4, %t6
  %t7 = and i64 %t5, 255
  %t8 = call i64 @up_bytebuf_push(i64 %t3, i64 %t7)
  %t9 = load i64, ptr %t1
  %t10 = load i64, ptr %t2
  %t12 = and i64 8, 63
  %t11 = ashr i64 %t10, %t12
  %t13 = and i64 %t11, 255
  %t14 = call i64 @up_bytebuf_push(i64 %t9, i64 %t13)
  %t15 = load i64, ptr %t1
  %t16 = load i64, ptr %t2
  %t17 = and i64 %t16, 255
  %t18 = call i64 @up_bytebuf_push(i64 %t15, i64 %t17)
  %t19 = load i64, ptr %t1
  ret i64 %t19
}

define internal ptr @up_bytebuf_read_str(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t9 = alloca i64
  %t12 = alloca i1
  %t21 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_bytebuf_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t3
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t9
  %t11 = icmp slt i64 %t10, 0
  br i1 %t11, label %then_1, label %endif_3
then_1:
  store i64 0, ptr %t9
  br label %endif_3
endif_3:
  %t13 = load i64, ptr %t9
  %t14 = load i64, ptr %t7
  %t15 = icmp sge i64 %t13, %t14
  store i1 %t15, ptr %t12
  br i1 %t15, label %send_5, label %srhs_4
srhs_4:
  %t16 = load i64, ptr %t4
  %t17 = icmp sle i64 %t16, 0
  store i1 %t17, ptr %t12
  br label %send_5
send_5:
  %t18 = load i1, ptr %t12
  br i1 %t18, label %then_6, label %endif_8
then_6:
  %t19 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_hash_core.6, i32 %t19)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_hash_core.6
endif_8:
  %t20 = load i64, ptr %t4
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t21
  %t23 = load i64, ptr %t7
  %t24 = load i64, ptr %t9
  %t25 = sub i64 %t23, %t24
  %t26 = icmp sgt i64 %t22, %t25
  br i1 %t26, label %then_9, label %endif_11
then_9:
  %t27 = load i64, ptr %t7
  %t28 = load i64, ptr %t9
  %t29 = sub i64 %t27, %t28
  store i64 %t29, ptr %t21
  br label %endif_11
endif_11:
  %t30 = load i64, ptr %t2
  %t31 = call i64 @up_bytebuf_ptr(i64 %t30)
  %t32 = load i64, ptr %t9
  %t33 = add i64 %t31, %t32
  %t34 = load i64, ptr %t21
  %t35 = call i64 @up_bytes_from_ptr(i64 %t33, i64 %t34)
  %t36 = call ptr @up_bytes_to_str(i64 %t35)
  %t37 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t36, i32 %t37)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t36
}

define internal i64 @up_bytebuf_fnv1a32(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t5 = alloca i64
  %t11 = alloca i64
  %t13 = alloca i64
  %t14 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 2166136261, ptr %t2
  %t3 = load i64, ptr %t1
  %t4 = call i64 @up_bytebuf_len(i64 %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp sle i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = load i64, ptr %t2
  ret i64 %t8
endif_3:
  %t9 = load i64, ptr %t1
  %t10 = call i64 @up_bytebuf_ptr(i64 %t9)
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t5
  store i64 0, ptr %t13
  br label %fcond_4
fcond_4:
  %t15 = load i64, ptr %t13
  %t16 = icmp slt i64 %t15, %t12
  br i1 %t16, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t15, ptr %t14
  %t17 = load i64, ptr %t2
  %t18 = load i64, ptr %t11
  %t19 = load i64, ptr %t14
  %t20 = call i64 @up_ptr_read_u8(i64 %t18, i64 %t19)
  %t21 = xor i64 %t17, %t20
  %t22 = mul i64 %t21, 16777619
  %t23 = and i64 %t22, 4294967295
  store i64 %t23, ptr %t2
  br label %fstep_6
fstep_6:
  %t24 = load i64, ptr %t13
  %t25 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t24, i64 1)
  %t26 = extractvalue {i64, i1} %t25, 0
  %t27 = extractvalue {i64, i1} %t25, 1
  store i64 %t26, ptr %t13
  br i1 %t27, label %fend_7, label %fcond_4
fend_7:
  %t28 = load i64, ptr %t2
  ret i64 %t28
}

define internal i1 @up_bytebuf_is_empty(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = call i64 @up_bytebuf_len(i64 %t2)
  %t4 = icmp eq i64 %t3, 0
  ret i1 %t4
}

define internal i64 @up_bytebuf_slice(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t7 = alloca i64
  %t9 = alloca i64
  %t11 = alloca i64
  %t27 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = call i64 @up_bytebuf_len(i64 %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t3
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t4
  store i64 %t10, ptr %t11
  %t12 = load i64, ptr %t9
  %t13 = icmp slt i64 %t12, 0
  br i1 %t13, label %then_1, label %endif_3
then_1:
  store i64 0, ptr %t9
  br label %endif_3
endif_3:
  %t14 = load i64, ptr %t11
  %t15 = load i64, ptr %t7
  %t16 = icmp sgt i64 %t14, %t15
  br i1 %t16, label %then_4, label %endif_6
then_4:
  %t17 = load i64, ptr %t7
  store i64 %t17, ptr %t11
  br label %endif_6
endif_6:
  %t18 = load i64, ptr %t11
  %t19 = load i64, ptr %t9
  %t20 = icmp sle i64 %t18, %t19
  br i1 %t20, label %then_7, label %endif_9
then_7:
  %t21 = call i32 @up_scope_enter()
  %t22 = call i64 @up_bytes_alloc(i64 0)
  %t23 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t22, i32 %t23)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t22
endif_9:
  %t24 = load i64, ptr %t11
  %t25 = load i64, ptr %t9
  %t26 = sub i64 %t24, %t25
  store i64 %t26, ptr %t27
  %t28 = load i64, ptr %t2
  %t29 = call i64 @up_bytebuf_ptr(i64 %t28)
  %t30 = load i64, ptr %t9
  %t31 = add i64 %t29, %t30
  %t32 = load i64, ptr %t27
  %t33 = call i64 @up_bytes_from_ptr(i64 %t31, i64 %t32)
  %t34 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t33, i32 %t34)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t33
}

define internal i64 @up_bytebuf_read_u16_le(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 2
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t3
  %t18 = add i64 %t17, 1
  %t19 = call i64 @up_bytebuf_get(i64 %t16, i64 %t18)
  %t21 = and i64 8, 63
  %t20 = shl i64 %t19, %t21
  %t22 = or i64 %t15, %t20
  call void @up_scope_exit(i32 %t1)
  ret i64 %t22
}

define internal i64 @up_bytebuf_read_u16_be(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 2
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t17 = and i64 8, 63
  %t16 = shl i64 %t15, %t17
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t3
  %t20 = add i64 %t19, 1
  %t21 = call i64 @up_bytebuf_get(i64 %t18, i64 %t20)
  %t22 = or i64 %t16, %t21
  call void @up_scope_exit(i32 %t1)
  ret i64 %t22
}

define internal i64 @up_bytebuf_read_u32_le(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 4
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t3
  %t18 = add i64 %t17, 1
  %t19 = call i64 @up_bytebuf_get(i64 %t16, i64 %t18)
  %t21 = and i64 8, 63
  %t20 = shl i64 %t19, %t21
  %t22 = or i64 %t15, %t20
  %t23 = load i64, ptr %t2
  %t24 = load i64, ptr %t3
  %t25 = add i64 %t24, 2
  %t26 = call i64 @up_bytebuf_get(i64 %t23, i64 %t25)
  %t28 = and i64 16, 63
  %t27 = shl i64 %t26, %t28
  %t29 = or i64 %t22, %t27
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t3
  %t32 = add i64 %t31, 3
  %t33 = call i64 @up_bytebuf_get(i64 %t30, i64 %t32)
  %t35 = and i64 24, 63
  %t34 = shl i64 %t33, %t35
  %t36 = or i64 %t29, %t34
  call void @up_scope_exit(i32 %t1)
  ret i64 %t36
}

define internal i64 @up_bytebuf_read_u32_be(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 4
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t17 = and i64 24, 63
  %t16 = shl i64 %t15, %t17
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t3
  %t20 = add i64 %t19, 1
  %t21 = call i64 @up_bytebuf_get(i64 %t18, i64 %t20)
  %t23 = and i64 16, 63
  %t22 = shl i64 %t21, %t23
  %t24 = or i64 %t16, %t22
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t3
  %t27 = add i64 %t26, 2
  %t28 = call i64 @up_bytebuf_get(i64 %t25, i64 %t27)
  %t30 = and i64 8, 63
  %t29 = shl i64 %t28, %t30
  %t31 = or i64 %t24, %t29
  %t32 = load i64, ptr %t2
  %t33 = load i64, ptr %t3
  %t34 = add i64 %t33, 3
  %t35 = call i64 @up_bytebuf_get(i64 %t32, i64 %t34)
  %t36 = or i64 %t31, %t35
  call void @up_scope_exit(i32 %t1)
  ret i64 %t36
}

define internal i64 @up_bytebuf_read_i64_le(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  %t37 = alloca i64
  %t63 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 8
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t3
  %t18 = add i64 %t17, 1
  %t19 = call i64 @up_bytebuf_get(i64 %t16, i64 %t18)
  %t21 = and i64 8, 63
  %t20 = shl i64 %t19, %t21
  %t22 = or i64 %t15, %t20
  %t23 = load i64, ptr %t2
  %t24 = load i64, ptr %t3
  %t25 = add i64 %t24, 2
  %t26 = call i64 @up_bytebuf_get(i64 %t23, i64 %t25)
  %t28 = and i64 16, 63
  %t27 = shl i64 %t26, %t28
  %t29 = or i64 %t22, %t27
  %t30 = load i64, ptr %t2
  %t31 = load i64, ptr %t3
  %t32 = add i64 %t31, 3
  %t33 = call i64 @up_bytebuf_get(i64 %t30, i64 %t32)
  %t35 = and i64 24, 63
  %t34 = shl i64 %t33, %t35
  %t36 = or i64 %t29, %t34
  store i64 %t36, ptr %t37
  %t38 = load i64, ptr %t2
  %t39 = load i64, ptr %t3
  %t40 = add i64 %t39, 4
  %t41 = call i64 @up_bytebuf_get(i64 %t38, i64 %t40)
  %t42 = load i64, ptr %t2
  %t43 = load i64, ptr %t3
  %t44 = add i64 %t43, 5
  %t45 = call i64 @up_bytebuf_get(i64 %t42, i64 %t44)
  %t47 = and i64 8, 63
  %t46 = shl i64 %t45, %t47
  %t48 = or i64 %t41, %t46
  %t49 = load i64, ptr %t2
  %t50 = load i64, ptr %t3
  %t51 = add i64 %t50, 6
  %t52 = call i64 @up_bytebuf_get(i64 %t49, i64 %t51)
  %t54 = and i64 16, 63
  %t53 = shl i64 %t52, %t54
  %t55 = or i64 %t48, %t53
  %t56 = load i64, ptr %t2
  %t57 = load i64, ptr %t3
  %t58 = add i64 %t57, 7
  %t59 = call i64 @up_bytebuf_get(i64 %t56, i64 %t58)
  %t61 = and i64 24, 63
  %t60 = shl i64 %t59, %t61
  %t62 = or i64 %t55, %t60
  store i64 %t62, ptr %t63
  %t64 = load i64, ptr %t37
  %t65 = load i64, ptr %t63
  %t67 = and i64 32, 63
  %t66 = shl i64 %t65, %t67
  %t68 = or i64 %t64, %t66
  call void @up_scope_exit(i32 %t1)
  ret i64 %t68
}

define internal i64 @up_bytebuf_read_i64_be(i64 %p0, i64 %p1) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i1
  %t37 = alloca i64
  %t63 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t5 = load i64, ptr %t3
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t3
  %t8 = add i64 %t7, 8
  %t9 = load i64, ptr %t2
  %t10 = call i64 @up_bytebuf_len(i64 %t9)
  %t11 = icmp sgt i64 %t8, %t10
  store i1 %t11, ptr %t4
  br label %send_2
send_2:
  %t12 = load i1, ptr %t4
  br i1 %t12, label %then_3, label %endif_5
then_3:
  call void @up_scope_exit(i32 %t1)
  ret i64 0
endif_5:
  %t13 = load i64, ptr %t2
  %t14 = load i64, ptr %t3
  %t15 = call i64 @up_bytebuf_get(i64 %t13, i64 %t14)
  %t17 = and i64 24, 63
  %t16 = shl i64 %t15, %t17
  %t18 = load i64, ptr %t2
  %t19 = load i64, ptr %t3
  %t20 = add i64 %t19, 1
  %t21 = call i64 @up_bytebuf_get(i64 %t18, i64 %t20)
  %t23 = and i64 16, 63
  %t22 = shl i64 %t21, %t23
  %t24 = or i64 %t16, %t22
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t3
  %t27 = add i64 %t26, 2
  %t28 = call i64 @up_bytebuf_get(i64 %t25, i64 %t27)
  %t30 = and i64 8, 63
  %t29 = shl i64 %t28, %t30
  %t31 = or i64 %t24, %t29
  %t32 = load i64, ptr %t2
  %t33 = load i64, ptr %t3
  %t34 = add i64 %t33, 3
  %t35 = call i64 @up_bytebuf_get(i64 %t32, i64 %t34)
  %t36 = or i64 %t31, %t35
  store i64 %t36, ptr %t37
  %t38 = load i64, ptr %t2
  %t39 = load i64, ptr %t3
  %t40 = add i64 %t39, 4
  %t41 = call i64 @up_bytebuf_get(i64 %t38, i64 %t40)
  %t43 = and i64 24, 63
  %t42 = shl i64 %t41, %t43
  %t44 = load i64, ptr %t2
  %t45 = load i64, ptr %t3
  %t46 = add i64 %t45, 5
  %t47 = call i64 @up_bytebuf_get(i64 %t44, i64 %t46)
  %t49 = and i64 16, 63
  %t48 = shl i64 %t47, %t49
  %t50 = or i64 %t42, %t48
  %t51 = load i64, ptr %t2
  %t52 = load i64, ptr %t3
  %t53 = add i64 %t52, 6
  %t54 = call i64 @up_bytebuf_get(i64 %t51, i64 %t53)
  %t56 = and i64 8, 63
  %t55 = shl i64 %t54, %t56
  %t57 = or i64 %t50, %t55
  %t58 = load i64, ptr %t2
  %t59 = load i64, ptr %t3
  %t60 = add i64 %t59, 7
  %t61 = call i64 @up_bytebuf_get(i64 %t58, i64 %t60)
  %t62 = or i64 %t57, %t61
  store i64 %t62, ptr %t63
  %t64 = load i64, ptr %t37
  %t66 = and i64 32, 63
  %t65 = shl i64 %t64, %t66
  %t67 = load i64, ptr %t63
  %t68 = or i64 %t65, %t67
  call void @up_scope_exit(i32 %t1)
  ret i64 %t68
}

define internal i64 @up_comp_crc32_custom(i64 %p0, i64 %p1, i64 %p2, i1 %p3, i64 %p4) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i1
  %t6 = alloca i64
  %t9 = alloca i64
  %t12 = alloca i64
  %t15 = alloca i64
  %t19 = alloca i64
  %t20 = alloca i64
  %t29 = alloca i64
  %t30 = alloca i64
  %t56 = alloca i64
  %t57 = alloca i64
  %t69 = alloca i64
  %t70 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i1 %p3, ptr %t5
  store i64 %p4, ptr %t6
  %t7 = load i64, ptr %t4
  %t8 = and i64 %t7, 4294967295
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t3
  %t11 = and i64 %t10, 4294967295
  store i64 %t11, ptr %t12
  %t13 = load i64, ptr %t2
  %t14 = call i64 @up_bytes_len(i64 %t13)
  store i64 %t14, ptr %t15
  %t16 = load i1, ptr %t5
  br i1 %t16, label %then_1, label %else_2
then_1:
  %t17 = call i32 @up_scope_enter()
  %t18 = load i64, ptr %t15
  store i64 0, ptr %t19
  br label %fcond_4
fcond_4:
  %t21 = load i64, ptr %t19
  %t22 = icmp slt i64 %t21, %t18
  br i1 %t22, label %fbody_5, label %fend_7
fbody_5:
  store i64 %t21, ptr %t20
  %t23 = call i32 @up_scope_enter()
  %t24 = load i64, ptr %t9
  %t25 = load i64, ptr %t2
  %t26 = load i64, ptr %t20
  %t27 = call i64 @up_bytes_get(i64 %t25, i64 %t26)
  %t28 = xor i64 %t24, %t27
  store i64 %t28, ptr %t9
  store i64 0, ptr %t29
  br label %fcond_8
fcond_8:
  %t31 = load i64, ptr %t29
  %t32 = icmp slt i64 %t31, 8
  br i1 %t32, label %fbody_9, label %fend_11
fbody_9:
  store i64 %t31, ptr %t30
  %t33 = load i64, ptr %t9
  %t34 = and i64 %t33, 1
  %t35 = icmp ne i64 %t34, 0
  br i1 %t35, label %then_12, label %else_13
then_12:
  %t36 = load i64, ptr %t9
  %t38 = and i64 1, 63
  %t37 = lshr i64 %t36, %t38
  %t39 = load i64, ptr %t12
  %t40 = xor i64 %t37, %t39
  %t41 = and i64 %t40, 4294967295
  store i64 %t41, ptr %t9
  br label %endif_14
else_13:
  %t42 = load i64, ptr %t9
  %t44 = and i64 1, 63
  %t43 = lshr i64 %t42, %t44
  %t45 = and i64 %t43, 4294967295
  store i64 %t45, ptr %t9
  br label %endif_14
endif_14:
  br label %fstep_10
fstep_10:
  %t46 = load i64, ptr %t29
  %t47 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t46, i64 1)
  %t48 = extractvalue {i64, i1} %t47, 0
  %t49 = extractvalue {i64, i1} %t47, 1
  store i64 %t48, ptr %t29
  br i1 %t49, label %fend_11, label %fcond_8
fend_11:
  call void @up_scope_exit(i32 %t23)
  br label %fstep_6
fstep_6:
  %t50 = load i64, ptr %t19
  %t51 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t50, i64 1)
  %t52 = extractvalue {i64, i1} %t51, 0
  %t53 = extractvalue {i64, i1} %t51, 1
  store i64 %t52, ptr %t19
  br i1 %t53, label %fend_7, label %fcond_4
fend_7:
  call void @up_scope_exit(i32 %t17)
  br label %endif_3
else_2:
  %t54 = call i32 @up_scope_enter()
  %t55 = load i64, ptr %t15
  store i64 0, ptr %t56
  br label %fcond_15
fcond_15:
  %t58 = load i64, ptr %t56
  %t59 = icmp slt i64 %t58, %t55
  br i1 %t59, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t58, ptr %t57
  %t60 = call i32 @up_scope_enter()
  %t61 = load i64, ptr %t9
  %t62 = load i64, ptr %t2
  %t63 = load i64, ptr %t57
  %t64 = call i64 @up_bytes_get(i64 %t62, i64 %t63)
  %t66 = and i64 24, 63
  %t65 = shl i64 %t64, %t66
  %t67 = xor i64 %t61, %t65
  %t68 = and i64 %t67, 4294967295
  store i64 %t68, ptr %t9
  store i64 0, ptr %t69
  br label %fcond_19
fcond_19:
  %t71 = load i64, ptr %t69
  %t72 = icmp slt i64 %t71, 8
  br i1 %t72, label %fbody_20, label %fend_22
fbody_20:
  store i64 %t71, ptr %t70
  %t73 = load i64, ptr %t9
  %t74 = and i64 %t73, 2147483648
  %t75 = icmp ne i64 %t74, 0
  br i1 %t75, label %then_23, label %else_24
then_23:
  %t76 = load i64, ptr %t9
  %t78 = and i64 1, 63
  %t77 = shl i64 %t76, %t78
  %t79 = and i64 %t77, 4294967295
  %t80 = load i64, ptr %t12
  %t81 = xor i64 %t79, %t80
  %t82 = and i64 %t81, 4294967295
  store i64 %t82, ptr %t9
  br label %endif_25
else_24:
  %t83 = load i64, ptr %t9
  %t85 = and i64 1, 63
  %t84 = shl i64 %t83, %t85
  %t86 = and i64 %t84, 4294967295
  store i64 %t86, ptr %t9
  br label %endif_25
endif_25:
  br label %fstep_21
fstep_21:
  %t87 = load i64, ptr %t69
  %t88 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t87, i64 1)
  %t89 = extractvalue {i64, i1} %t88, 0
  %t90 = extractvalue {i64, i1} %t88, 1
  store i64 %t89, ptr %t69
  br i1 %t90, label %fend_22, label %fcond_19
fend_22:
  call void @up_scope_exit(i32 %t60)
  br label %fstep_17
fstep_17:
  %t91 = load i64, ptr %t56
  %t92 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t91, i64 1)
  %t93 = extractvalue {i64, i1} %t92, 0
  %t94 = extractvalue {i64, i1} %t92, 1
  store i64 %t93, ptr %t56
  br i1 %t94, label %fend_18, label %fcond_15
fend_18:
  call void @up_scope_exit(i32 %t54)
  br label %endif_3
endif_3:
  %t95 = load i64, ptr %t9
  %t96 = load i64, ptr %t6
  %t97 = and i64 %t96, 4294967295
  %t98 = xor i64 %t95, %t97
  %t99 = and i64 %t98, 4294967295
  call void @up_scope_exit(i32 %t1)
  ret i64 %t99
}

define internal i64 @up_comp_crc32_ogg_update(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t8 = alloca i64
  %t11 = alloca i64
  %t12 = alloca i1
  %t13 = alloca i1
  %t27 = alloca i64
  %t29 = alloca i64
  %t37 = alloca i64
  %t56 = alloca i64
  %t59 = alloca i64
  %t62 = alloca i64
  %t63 = alloca i64
  %t69 = alloca i64
  %t78 = alloca i64
  %t96 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load i64, ptr %t2
  %t7 = and i64 %t6, 4294967295
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t3
  %t10 = call i64 @up_bytes_len(i64 %t9)
  store i64 %t10, ptr %t11
  %t14 = load i64, ptr %t4
  %t15 = icmp slt i64 %t14, 0
  store i1 %t15, ptr %t13
  br i1 %t15, label %send_2, label %srhs_1
srhs_1:
  %t16 = load i64, ptr %t5
  %t17 = icmp sle i64 %t16, 0
  store i1 %t17, ptr %t13
  br label %send_2
send_2:
  %t18 = load i1, ptr %t13
  store i1 %t18, ptr %t12
  br i1 %t18, label %send_4, label %srhs_3
srhs_3:
  %t19 = load i64, ptr %t4
  %t20 = load i64, ptr %t11
  %t21 = icmp sge i64 %t19, %t20
  store i1 %t21, ptr %t12
  br label %send_4
send_4:
  %t22 = load i1, ptr %t12
  br i1 %t22, label %then_5, label %endif_7
then_5:
  %t23 = load i64, ptr %t8
  call void @up_scope_exit(i32 %t1)
  ret i64 %t23
endif_7:
  %t24 = load i64, ptr %t11
  %t25 = load i64, ptr %t4
  %t26 = sub i64 %t24, %t25
  store i64 %t26, ptr %t27
  %t28 = load i64, ptr %t5
  store i64 %t28, ptr %t29
  %t30 = load i64, ptr %t29
  %t31 = load i64, ptr %t27
  %t32 = icmp sgt i64 %t30, %t31
  br i1 %t32, label %then_8, label %endif_10
then_8:
  %t33 = load i64, ptr %t27
  store i64 %t33, ptr %t29
  br label %endif_10
endif_10:
  %t34 = load i64, ptr %t4
  %t35 = load i64, ptr %t29
  %t36 = add i64 %t34, %t35
  store i64 %t36, ptr %t37
  %t38 = call i64 @up_list_new(i32 %t1, i64 16, i64 8, i8 0, i32 400, i32 1)
  %t39 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 0, i32 400, i32 1)
  store i64 0, ptr %t39, !tbaa !20
  %t40 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 1, i32 400, i32 1)
  store i64 79764919, ptr %t40, !tbaa !20
  %t41 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 2, i32 400, i32 1)
  store i64 159529838, ptr %t41, !tbaa !20
  %t42 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 3, i32 400, i32 1)
  store i64 222504665, ptr %t42, !tbaa !20
  %t43 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 4, i32 400, i32 1)
  store i64 319059676, ptr %t43, !tbaa !20
  %t44 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 5, i32 400, i32 1)
  store i64 398814059, ptr %t44, !tbaa !20
  %t45 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 6, i32 400, i32 1)
  store i64 445009330, ptr %t45, !tbaa !20
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 7, i32 400, i32 1)
  store i64 507990021, ptr %t46, !tbaa !20
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 8, i32 400, i32 1)
  store i64 638119352, ptr %t47, !tbaa !20
  %t48 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 9, i32 400, i32 1)
  store i64 583659535, ptr %t48, !tbaa !20
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 10, i32 400, i32 1)
  store i64 797628118, ptr %t49, !tbaa !20
  %t50 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 11, i32 400, i32 1)
  store i64 726387553, ptr %t50, !tbaa !20
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 12, i32 400, i32 1)
  store i64 890018660, ptr %t51, !tbaa !20
  %t52 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 13, i32 400, i32 1)
  store i64 835552979, ptr %t52, !tbaa !20
  %t53 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 14, i32 400, i32 1)
  store i64 1015980042, ptr %t53, !tbaa !20
  %t54 = call ptr @up_list_elem_ptr_8(i64 %t38, i64 15, i32 400, i32 1)
  store i64 944750013, ptr %t54, !tbaa !20
  %t55 = call i64 @up_list_fit_array(i64 %t38, i64 16, i64 8, i8 0, i32 400, i32 1)
  call void @up_overwrite(i64 %t38, i64 %t55, i32 0)
  store i64 %t55, ptr %t56
  %t57 = load i64, ptr %t3
  %t58 = call i64 @up_c_bytes_ptr(i64 %t57)
  store i64 %t58, ptr %t59
  %t60 = load i64, ptr %t4
  %t61 = load i64, ptr %t37
  store i64 %t60, ptr %t62
  br label %fcond_11
fcond_11:
  %t64 = load i64, ptr %t62
  %t65 = icmp slt i64 %t64, %t61
  br i1 %t65, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t64, ptr %t63
  %t66 = load i64, ptr %t59
  %t67 = load i64, ptr %t63
  %t68 = call i64 @up_ptr_read_u8(i64 %t66, i64 %t67)
  store i64 %t68, ptr %t69
  %t70 = load i64, ptr %t8
  %t72 = and i64 28, 63
  %t71 = lshr i64 %t70, %t72
  %t73 = load i64, ptr %t69
  %t75 = and i64 4, 63
  %t74 = lshr i64 %t73, %t75
  %t76 = xor i64 %t71, %t74
  %t77 = and i64 %t76, 15
  store i64 %t77, ptr %t78
  %t79 = load i64, ptr %t8
  %t81 = and i64 4, 63
  %t80 = shl i64 %t79, %t81
  %t82 = and i64 %t80, 4294967295
  %t83 = load i64, ptr %t56
  %t84 = load i64, ptr %t78
  %t85 = call ptr @up_list_elem_ptr_8(i64 %t83, i64 %t84, i32 410, i32 1)
  %t86 = load i64, ptr %t85, !tbaa !20
  %t87 = xor i64 %t82, %t86
  %t88 = and i64 %t87, 4294967295
  store i64 %t88, ptr %t8
  %t89 = load i64, ptr %t8
  %t91 = and i64 28, 63
  %t90 = lshr i64 %t89, %t91
  %t92 = load i64, ptr %t69
  %t93 = and i64 %t92, 15
  %t94 = xor i64 %t90, %t93
  %t95 = and i64 %t94, 15
  store i64 %t95, ptr %t96
  %t97 = load i64, ptr %t8
  %t99 = and i64 4, 63
  %t98 = shl i64 %t97, %t99
  %t100 = and i64 %t98, 4294967295
  %t101 = load i64, ptr %t56
  %t102 = load i64, ptr %t96
  %t103 = call ptr @up_list_elem_ptr_8(i64 %t101, i64 %t102, i32 412, i32 1)
  %t104 = load i64, ptr %t103, !tbaa !20
  %t105 = xor i64 %t100, %t104
  %t106 = and i64 %t105, 4294967295
  store i64 %t106, ptr %t8
  br label %fstep_13
fstep_13:
  %t107 = load i64, ptr %t62
  %t108 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t107, i64 1)
  %t109 = extractvalue {i64, i1} %t108, 0
  %t110 = extractvalue {i64, i1} %t108, 1
  store i64 %t109, ptr %t62
  br i1 %t110, label %fend_14, label %fcond_11
fend_14:
  %t111 = load i64, ptr %t8
  call void @up_scope_exit(i32 %t1)
  ret i64 %t111
}

define internal i64 @up_comp_crc8_slice(i64 %p0, i64 %p1, i64 %p2, i64 %p3, i64 %p4) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i64
  %t9 = alloca i64
  %t12 = alloca i64
  %t13 = alloca i1
  %t14 = alloca i1
  %t28 = alloca i64
  %t30 = alloca i64
  %t38 = alloca i64
  %t41 = alloca i64
  %t60 = alloca i64
  %t67 = alloca i64
  %t68 = alloca i64
  %t75 = alloca i64
  %t76 = alloca i64
  %t77 = alloca i64
  %t108 = alloca i64
  %t111 = alloca i64
  %t112 = alloca i64
  %t118 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  store i64 %p4, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = and i64 %t7, 255
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t2
  %t11 = call i64 @up_bytes_len(i64 %t10)
  store i64 %t11, ptr %t12
  %t15 = load i64, ptr %t3
  %t16 = icmp slt i64 %t15, 0
  store i1 %t16, ptr %t14
  br i1 %t16, label %send_2, label %srhs_1
srhs_1:
  %t17 = load i64, ptr %t4
  %t18 = icmp sle i64 %t17, 0
  store i1 %t18, ptr %t14
  br label %send_2
send_2:
  %t19 = load i1, ptr %t14
  store i1 %t19, ptr %t13
  br i1 %t19, label %send_4, label %srhs_3
srhs_3:
  %t20 = load i64, ptr %t3
  %t21 = load i64, ptr %t12
  %t22 = icmp sge i64 %t20, %t21
  store i1 %t22, ptr %t13
  br label %send_4
send_4:
  %t23 = load i1, ptr %t13
  br i1 %t23, label %then_5, label %endif_7
then_5:
  %t24 = load i64, ptr %t9
  call void @up_scope_exit(i32 %t1)
  ret i64 %t24
endif_7:
  %t25 = load i64, ptr %t12
  %t26 = load i64, ptr %t3
  %t27 = sub i64 %t25, %t26
  store i64 %t27, ptr %t28
  %t29 = load i64, ptr %t4
  store i64 %t29, ptr %t30
  %t31 = load i64, ptr %t30
  %t32 = load i64, ptr %t28
  %t33 = icmp sgt i64 %t31, %t32
  br i1 %t33, label %then_8, label %endif_10
then_8:
  %t34 = load i64, ptr %t28
  store i64 %t34, ptr %t30
  br label %endif_10
endif_10:
  %t35 = load i64, ptr %t3
  %t36 = load i64, ptr %t30
  %t37 = add i64 %t35, %t36
  store i64 %t37, ptr %t38
  %t39 = load i64, ptr %t5
  %t40 = and i64 %t39, 255
  store i64 %t40, ptr %t41
  %t42 = call i64 @up_list_new(i32 %t1, i64 16, i64 8, i8 0, i32 428, i32 1)
  %t43 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 0, i32 428, i32 1)
  store i64 0, ptr %t43, !tbaa !20
  %t44 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 1, i32 428, i32 1)
  store i64 0, ptr %t44, !tbaa !20
  %t45 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 2, i32 428, i32 1)
  store i64 0, ptr %t45, !tbaa !20
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 3, i32 428, i32 1)
  store i64 0, ptr %t46, !tbaa !20
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 4, i32 428, i32 1)
  store i64 0, ptr %t47, !tbaa !20
  %t48 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 5, i32 428, i32 1)
  store i64 0, ptr %t48, !tbaa !20
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 6, i32 428, i32 1)
  store i64 0, ptr %t49, !tbaa !20
  %t50 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 7, i32 428, i32 1)
  store i64 0, ptr %t50, !tbaa !20
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 8, i32 428, i32 1)
  store i64 0, ptr %t51, !tbaa !20
  %t52 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 9, i32 428, i32 1)
  store i64 0, ptr %t52, !tbaa !20
  %t53 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 10, i32 428, i32 1)
  store i64 0, ptr %t53, !tbaa !20
  %t54 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 11, i32 428, i32 1)
  store i64 0, ptr %t54, !tbaa !20
  %t55 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 12, i32 428, i32 1)
  store i64 0, ptr %t55, !tbaa !20
  %t56 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 13, i32 428, i32 1)
  store i64 0, ptr %t56, !tbaa !20
  %t57 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 14, i32 428, i32 1)
  store i64 0, ptr %t57, !tbaa !20
  %t58 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 15, i32 428, i32 1)
  store i64 0, ptr %t58, !tbaa !20
  %t59 = call i64 @up_list_fit_array(i64 %t42, i64 16, i64 8, i8 0, i32 428, i32 1)
  call void @up_overwrite(i64 %t42, i64 %t59, i32 0)
  store i64 %t59, ptr %t60
  %t61 = load i64, ptr %t60
  %t62 = call ptr @up_deref_exact(i64 %t61, i32 2147483647, i32 429, i32 1)
  %t63 = getelementptr %UpList, ptr %t62, i32 0, i32 0
  %t64 = getelementptr %UpList, ptr %t62, i32 0, i32 1
  %t65 = load ptr, ptr %t63, !tbaa !15
  store i64 0, ptr %t67
  br label %fcond_11
fcond_11:
  %t69 = load i64, ptr %t67
  %t70 = icmp slt i64 %t69, 16
  br i1 %t70, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t69, ptr %t68
  %t71 = load i64, ptr %t68
  %t73 = and i64 4, 63
  %t72 = shl i64 %t71, %t73
  %t74 = and i64 %t72, 255
  store i64 %t74, ptr %t75
  store i64 0, ptr %t76
  br label %fcond_15
fcond_15:
  %t78 = load i64, ptr %t76
  %t79 = icmp slt i64 %t78, 4
  br i1 %t79, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t78, ptr %t77
  %t80 = load i64, ptr %t75
  %t81 = and i64 %t80, 128
  %t82 = icmp ne i64 %t81, 0
  br i1 %t82, label %then_19, label %else_20
then_19:
  %t83 = load i64, ptr %t75
  %t85 = and i64 1, 63
  %t84 = shl i64 %t83, %t85
  %t86 = and i64 %t84, 255
  %t87 = load i64, ptr %t41
  %t88 = xor i64 %t86, %t87
  %t89 = and i64 %t88, 255
  store i64 %t89, ptr %t75
  br label %endif_21
else_20:
  %t90 = load i64, ptr %t75
  %t92 = and i64 1, 63
  %t91 = shl i64 %t90, %t92
  %t93 = and i64 %t91, 255
  store i64 %t93, ptr %t75
  br label %endif_21
endif_21:
  br label %fstep_17
fstep_17:
  %t94 = load i64, ptr %t76
  %t95 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t94, i64 1)
  %t96 = extractvalue {i64, i1} %t95, 0
  %t97 = extractvalue {i64, i1} %t95, 1
  store i64 %t96, ptr %t76
  br i1 %t97, label %fend_18, label %fcond_15
fend_18:
  %t98 = load i64, ptr %t60
  %t99 = load i64, ptr %t68
  %t100 = load i64, ptr %t75
  %t101 = call ptr @up_raw_elem_ptr_8(ptr %t65, i64 16, i64 %t99, i32 438, i32 1)
  store i64 %t100, ptr %t101, !tbaa !20
  br label %fstep_13
fstep_13:
  %t102 = load i64, ptr %t67
  %t103 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t102, i64 1)
  %t104 = extractvalue {i64, i1} %t103, 0
  %t105 = extractvalue {i64, i1} %t103, 1
  store i64 %t104, ptr %t67
  br i1 %t105, label %fend_14, label %fcond_11
fend_14:
  %t106 = load i64, ptr %t2
  %t107 = call i64 @up_c_bytes_ptr(i64 %t106)
  store i64 %t107, ptr %t108
  %t109 = load i64, ptr %t3
  %t110 = load i64, ptr %t38
  store i64 %t109, ptr %t111
  br label %fcond_22
fcond_22:
  %t113 = load i64, ptr %t111
  %t114 = icmp slt i64 %t113, %t110
  br i1 %t114, label %fbody_23, label %fend_25
fbody_23:
  store i64 %t113, ptr %t112
  %t115 = load i64, ptr %t108
  %t116 = load i64, ptr %t112
  %t117 = call i64 @up_ptr_read_u8(i64 %t115, i64 %t116)
  store i64 %t117, ptr %t118
  %t119 = load i64, ptr %t9
  %t121 = and i64 4, 63
  %t120 = shl i64 %t119, %t121
  %t122 = and i64 %t120, 255
  %t123 = load i64, ptr %t60
  %t124 = load i64, ptr %t9
  %t126 = and i64 4, 63
  %t125 = lshr i64 %t124, %t126
  %t127 = load i64, ptr %t118
  %t129 = and i64 4, 63
  %t128 = lshr i64 %t127, %t129
  %t130 = xor i64 %t125, %t128
  %t131 = and i64 %t130, 15
  %t132 = call ptr @up_list_elem_ptr_8(i64 %t123, i64 %t131, i32 443, i32 1)
  %t133 = load i64, ptr %t132, !tbaa !20
  %t134 = xor i64 %t122, %t133
  %t135 = and i64 %t134, 255
  store i64 %t135, ptr %t9
  %t136 = load i64, ptr %t9
  %t138 = and i64 4, 63
  %t137 = shl i64 %t136, %t138
  %t139 = and i64 %t137, 255
  %t140 = load i64, ptr %t60
  %t141 = load i64, ptr %t9
  %t143 = and i64 4, 63
  %t142 = lshr i64 %t141, %t143
  %t144 = load i64, ptr %t118
  %t145 = and i64 %t144, 15
  %t146 = xor i64 %t142, %t145
  %t147 = and i64 %t146, 15
  %t148 = call ptr @up_list_elem_ptr_8(i64 %t140, i64 %t147, i32 444, i32 1)
  %t149 = load i64, ptr %t148, !tbaa !20
  %t150 = xor i64 %t139, %t149
  %t151 = and i64 %t150, 255
  store i64 %t151, ptr %t9
  br label %fstep_24
fstep_24:
  %t152 = load i64, ptr %t111
  %t153 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t152, i64 1)
  %t154 = extractvalue {i64, i1} %t153, 0
  %t155 = extractvalue {i64, i1} %t153, 1
  store i64 %t154, ptr %t111
  br i1 %t155, label %fend_25, label %fcond_22
fend_25:
  %t156 = load i64, ptr %t9
  call void @up_scope_exit(i32 %t1)
  ret i64 %t156
}

define internal i64 @up_comp_crc16_slice(i64 %p0, i64 %p1, i64 %p2, i64 %p3, i64 %p4) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i64
  %t9 = alloca i64
  %t12 = alloca i64
  %t13 = alloca i1
  %t14 = alloca i1
  %t28 = alloca i64
  %t30 = alloca i64
  %t38 = alloca i64
  %t41 = alloca i64
  %t60 = alloca i64
  %t67 = alloca i64
  %t68 = alloca i64
  %t75 = alloca i64
  %t76 = alloca i64
  %t77 = alloca i64
  %t108 = alloca i64
  %t111 = alloca i64
  %t112 = alloca i64
  %t118 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  store i64 %p4, ptr %t6
  %t7 = load i64, ptr %t6
  %t8 = and i64 %t7, 65535
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t2
  %t11 = call i64 @up_bytes_len(i64 %t10)
  store i64 %t11, ptr %t12
  %t15 = load i64, ptr %t3
  %t16 = icmp slt i64 %t15, 0
  store i1 %t16, ptr %t14
  br i1 %t16, label %send_2, label %srhs_1
srhs_1:
  %t17 = load i64, ptr %t4
  %t18 = icmp sle i64 %t17, 0
  store i1 %t18, ptr %t14
  br label %send_2
send_2:
  %t19 = load i1, ptr %t14
  store i1 %t19, ptr %t13
  br i1 %t19, label %send_4, label %srhs_3
srhs_3:
  %t20 = load i64, ptr %t3
  %t21 = load i64, ptr %t12
  %t22 = icmp sge i64 %t20, %t21
  store i1 %t22, ptr %t13
  br label %send_4
send_4:
  %t23 = load i1, ptr %t13
  br i1 %t23, label %then_5, label %endif_7
then_5:
  %t24 = load i64, ptr %t9
  call void @up_scope_exit(i32 %t1)
  ret i64 %t24
endif_7:
  %t25 = load i64, ptr %t12
  %t26 = load i64, ptr %t3
  %t27 = sub i64 %t25, %t26
  store i64 %t27, ptr %t28
  %t29 = load i64, ptr %t4
  store i64 %t29, ptr %t30
  %t31 = load i64, ptr %t30
  %t32 = load i64, ptr %t28
  %t33 = icmp sgt i64 %t31, %t32
  br i1 %t33, label %then_8, label %endif_10
then_8:
  %t34 = load i64, ptr %t28
  store i64 %t34, ptr %t30
  br label %endif_10
endif_10:
  %t35 = load i64, ptr %t3
  %t36 = load i64, ptr %t30
  %t37 = add i64 %t35, %t36
  store i64 %t37, ptr %t38
  %t39 = load i64, ptr %t5
  %t40 = and i64 %t39, 65535
  store i64 %t40, ptr %t41
  %t42 = call i64 @up_list_new(i32 %t1, i64 16, i64 8, i8 0, i32 460, i32 1)
  %t43 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 0, i32 460, i32 1)
  store i64 0, ptr %t43, !tbaa !20
  %t44 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 1, i32 460, i32 1)
  store i64 0, ptr %t44, !tbaa !20
  %t45 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 2, i32 460, i32 1)
  store i64 0, ptr %t45, !tbaa !20
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 3, i32 460, i32 1)
  store i64 0, ptr %t46, !tbaa !20
  %t47 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 4, i32 460, i32 1)
  store i64 0, ptr %t47, !tbaa !20
  %t48 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 5, i32 460, i32 1)
  store i64 0, ptr %t48, !tbaa !20
  %t49 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 6, i32 460, i32 1)
  store i64 0, ptr %t49, !tbaa !20
  %t50 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 7, i32 460, i32 1)
  store i64 0, ptr %t50, !tbaa !20
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 8, i32 460, i32 1)
  store i64 0, ptr %t51, !tbaa !20
  %t52 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 9, i32 460, i32 1)
  store i64 0, ptr %t52, !tbaa !20
  %t53 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 10, i32 460, i32 1)
  store i64 0, ptr %t53, !tbaa !20
  %t54 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 11, i32 460, i32 1)
  store i64 0, ptr %t54, !tbaa !20
  %t55 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 12, i32 460, i32 1)
  store i64 0, ptr %t55, !tbaa !20
  %t56 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 13, i32 460, i32 1)
  store i64 0, ptr %t56, !tbaa !20
  %t57 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 14, i32 460, i32 1)
  store i64 0, ptr %t57, !tbaa !20
  %t58 = call ptr @up_list_elem_ptr_8(i64 %t42, i64 15, i32 460, i32 1)
  store i64 0, ptr %t58, !tbaa !20
  %t59 = call i64 @up_list_fit_array(i64 %t42, i64 16, i64 8, i8 0, i32 460, i32 1)
  call void @up_overwrite(i64 %t42, i64 %t59, i32 0)
  store i64 %t59, ptr %t60
  %t61 = load i64, ptr %t60
  %t62 = call ptr @up_deref_exact(i64 %t61, i32 2147483647, i32 461, i32 1)
  %t63 = getelementptr %UpList, ptr %t62, i32 0, i32 0
  %t64 = getelementptr %UpList, ptr %t62, i32 0, i32 1
  %t65 = load ptr, ptr %t63, !tbaa !15
  store i64 0, ptr %t67
  br label %fcond_11
fcond_11:
  %t69 = load i64, ptr %t67
  %t70 = icmp slt i64 %t69, 16
  br i1 %t70, label %fbody_12, label %fend_14
fbody_12:
  store i64 %t69, ptr %t68
  %t71 = load i64, ptr %t68
  %t73 = and i64 12, 63
  %t72 = shl i64 %t71, %t73
  %t74 = and i64 %t72, 65535
  store i64 %t74, ptr %t75
  store i64 0, ptr %t76
  br label %fcond_15
fcond_15:
  %t78 = load i64, ptr %t76
  %t79 = icmp slt i64 %t78, 4
  br i1 %t79, label %fbody_16, label %fend_18
fbody_16:
  store i64 %t78, ptr %t77
  %t80 = load i64, ptr %t75
  %t81 = and i64 %t80, 32768
  %t82 = icmp ne i64 %t81, 0
  br i1 %t82, label %then_19, label %else_20
then_19:
  %t83 = load i64, ptr %t75
  %t85 = and i64 1, 63
  %t84 = shl i64 %t83, %t85
  %t86 = and i64 %t84, 65535
  %t87 = load i64, ptr %t41
  %t88 = xor i64 %t86, %t87
  %t89 = and i64 %t88, 65535
  store i64 %t89, ptr %t75
  br label %endif_21
else_20:
  %t90 = load i64, ptr %t75
  %t92 = and i64 1, 63
  %t91 = shl i64 %t90, %t92
  %t93 = and i64 %t91, 65535
  store i64 %t93, ptr %t75
  br label %endif_21
endif_21:
  br label %fstep_17
fstep_17:
  %t94 = load i64, ptr %t76
  %t95 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t94, i64 1)
  %t96 = extractvalue {i64, i1} %t95, 0
  %t97 = extractvalue {i64, i1} %t95, 1
  store i64 %t96, ptr %t76
  br i1 %t97, label %fend_18, label %fcond_15
fend_18:
  %t98 = load i64, ptr %t60
  %t99 = load i64, ptr %t68
  %t100 = load i64, ptr %t75
  %t101 = call ptr @up_raw_elem_ptr_8(ptr %t65, i64 16, i64 %t99, i32 470, i32 1)
  store i64 %t100, ptr %t101, !tbaa !20
  br label %fstep_13
fstep_13:
  %t102 = load i64, ptr %t67
  %t103 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t102, i64 1)
  %t104 = extractvalue {i64, i1} %t103, 0
  %t105 = extractvalue {i64, i1} %t103, 1
  store i64 %t104, ptr %t67
  br i1 %t105, label %fend_14, label %fcond_11
fend_14:
  %t106 = load i64, ptr %t2
  %t107 = call i64 @up_c_bytes_ptr(i64 %t106)
  store i64 %t107, ptr %t108
  %t109 = load i64, ptr %t3
  %t110 = load i64, ptr %t38
  store i64 %t109, ptr %t111
  br label %fcond_22
fcond_22:
  %t113 = load i64, ptr %t111
  %t114 = icmp slt i64 %t113, %t110
  br i1 %t114, label %fbody_23, label %fend_25
fbody_23:
  store i64 %t113, ptr %t112
  %t115 = load i64, ptr %t108
  %t116 = load i64, ptr %t112
  %t117 = call i64 @up_ptr_read_u8(i64 %t115, i64 %t116)
  store i64 %t117, ptr %t118
  %t119 = load i64, ptr %t9
  %t121 = and i64 4, 63
  %t120 = shl i64 %t119, %t121
  %t122 = and i64 %t120, 65535
  %t123 = load i64, ptr %t60
  %t124 = load i64, ptr %t9
  %t126 = and i64 12, 63
  %t125 = lshr i64 %t124, %t126
  %t127 = load i64, ptr %t118
  %t129 = and i64 4, 63
  %t128 = lshr i64 %t127, %t129
  %t130 = xor i64 %t125, %t128
  %t131 = and i64 %t130, 15
  %t132 = call ptr @up_list_elem_ptr_8(i64 %t123, i64 %t131, i32 475, i32 1)
  %t133 = load i64, ptr %t132, !tbaa !20
  %t134 = xor i64 %t122, %t133
  %t135 = and i64 %t134, 65535
  store i64 %t135, ptr %t9
  %t136 = load i64, ptr %t9
  %t138 = and i64 4, 63
  %t137 = shl i64 %t136, %t138
  %t139 = and i64 %t137, 65535
  %t140 = load i64, ptr %t60
  %t141 = load i64, ptr %t9
  %t143 = and i64 12, 63
  %t142 = lshr i64 %t141, %t143
  %t144 = load i64, ptr %t118
  %t145 = and i64 %t144, 15
  %t146 = xor i64 %t142, %t145
  %t147 = and i64 %t146, 15
  %t148 = call ptr @up_list_elem_ptr_8(i64 %t140, i64 %t147, i32 476, i32 1)
  %t149 = load i64, ptr %t148, !tbaa !20
  %t150 = xor i64 %t139, %t149
  %t151 = and i64 %t150, 65535
  store i64 %t151, ptr %t9
  br label %fstep_24
fstep_24:
  %t152 = load i64, ptr %t111
  %t153 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t152, i64 1)
  %t154 = extractvalue {i64, i1} %t153, 0
  %t155 = extractvalue {i64, i1} %t153, 1
  store i64 %t154, ptr %t111
  br i1 %t155, label %fend_25, label %fcond_22
fend_25:
  %t156 = load i64, ptr %t9
  call void @up_scope_exit(i32 %t1)
  ret i64 %t156
}

define internal i64 @up_comp_crc32_ogg_slice(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t2
  %t6 = load i64, ptr %t3
  %t7 = load i64, ptr %t4
  %t8 = call i64 @up_comp_crc32_ogg_update(i64 0, i64 %t5, i64 %t6, i64 %t7)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t8
}

define internal i64 @up_comp_crc32_ogg(i64 %p0) {
entry:
  %t2 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t3 = load i64, ptr %t2
  %t4 = load i64, ptr %t2
  %t5 = call i64 @up_bytes_len(i64 %t4)
  %t6 = call i64 @up_comp_crc32_ogg_update(i64 0, i64 %t3, i64 0, i64 %t5)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t6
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
@.us_rt_http_core.15 = private unnamed_addr constant [19 x i8] c"libssl-3-arm64.dll\00", align 1
@.us_rt_http_core.16 = private unnamed_addr constant [13 x i8] c"libssl-3.dll\00", align 1
@.us_rt_http_core.17 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.18 = private unnamed_addr constant [2 x i8] c";\00", align 1
@.us_rt_http_core.19 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.20 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.21 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.22 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.23 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.24 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.25 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.26 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.27 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.28 = private unnamed_addr constant [2 x i8] c"@\00", align 1
@.us_rt_http_core.29 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.30 = private unnamed_addr constant [2 x i8] c"[\00", align 1
@.us_rt_http_core.31 = private unnamed_addr constant [2 x i8] c"]\00", align 1
@.us_rt_http_core.32 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.33 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.34 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.35 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.36 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.37 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.38 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.39 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.40 = private unnamed_addr constant [18 x i8] c" HTTP/1.1\0D\0AHost: \00", align 1
@.us_rt_http_core.41 = private unnamed_addr constant [22 x i8] c"\0D\0AConnection: close\0D\0A\00", align 1
@.us_rt_http_core.42 = private unnamed_addr constant [5 x i8] c"host\00", align 1
@.us_rt_http_core.43 = private unnamed_addr constant [11 x i8] c"connection\00", align 1
@.us_rt_http_core.44 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.45 = private unnamed_addr constant [11 x i8] c"user-agent\00", align 1
@.us_rt_http_core.46 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.47 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.48 = private unnamed_addr constant [3 x i8] c": \00", align 1
@.us_rt_http_core.49 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.50 = private unnamed_addr constant [29 x i8] c"User-Agent: up-http/0.5.17\0D\0A\00", align 1
@.us_rt_http_core.51 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.52 = private unnamed_addr constant [4 x i8] c"PUT\00", align 1
@.us_rt_http_core.53 = private unnamed_addr constant [6 x i8] c"PATCH\00", align 1
@.us_rt_http_core.54 = private unnamed_addr constant [17 x i8] c"Content-Length: \00", align 1
@.us_rt_http_core.55 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.56 = private unnamed_addr constant [3 x i8] c"\0D\0A\00", align 1
@.us_rt_http_core.57 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.58 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.59 = private unnamed_addr constant [18 x i8] c"TLS_client_method\00", align 1
@.us_rt_http_core.60 = private unnamed_addr constant [12 x i8] c"SSL_CTX_new\00", align 1
@.us_rt_http_core.61 = private unnamed_addr constant [13 x i8] c"SSL_CTX_free\00", align 1
@.us_rt_http_core.62 = private unnamed_addr constant [33 x i8] c"SSL_CTX_set_default_verify_paths\00", align 1
@.us_rt_http_core.63 = private unnamed_addr constant [30 x i8] c"SSL_CTX_load_verify_locations\00", align 1
@.us_rt_http_core.64 = private unnamed_addr constant [35 x i8] c"SSL_CTX_use_certificate_chain_file\00", align 1
@.us_rt_http_core.65 = private unnamed_addr constant [29 x i8] c"SSL_CTX_use_certificate_file\00", align 1
@.us_rt_http_core.66 = private unnamed_addr constant [28 x i8] c"SSL_CTX_use_PrivateKey_file\00", align 1
@.us_rt_http_core.67 = private unnamed_addr constant [26 x i8] c"SSL_CTX_check_private_key\00", align 1
@.us_rt_http_core.68 = private unnamed_addr constant [19 x i8] c"SSL_CTX_set_verify\00", align 1
@.us_rt_http_core.69 = private unnamed_addr constant [8 x i8] c"SSL_new\00", align 1
@.us_rt_http_core.70 = private unnamed_addr constant [9 x i8] c"SSL_free\00", align 1
@.us_rt_http_core.71 = private unnamed_addr constant [11 x i8] c"SSL_set_fd\00", align 1
@.us_rt_http_core.72 = private unnamed_addr constant [14 x i8] c"SSL_set1_host\00", align 1
@.us_rt_http_core.73 = private unnamed_addr constant [15 x i8] c"SSL_get0_param\00", align 1
@.us_rt_http_core.74 = private unnamed_addr constant [30 x i8] c"X509_VERIFY_PARAM_set1_ip_asc\00", align 1
@.us_rt_http_core.75 = private unnamed_addr constant [22 x i8] c"SSL_get_verify_result\00", align 1
@.us_rt_http_core.76 = private unnamed_addr constant [9 x i8] c"SSL_ctrl\00", align 1
@.us_rt_http_core.77 = private unnamed_addr constant [12 x i8] c"SSL_connect\00", align 1
@.us_rt_http_core.78 = private unnamed_addr constant [10 x i8] c"SSL_write\00", align 1
@.us_rt_http_core.79 = private unnamed_addr constant [9 x i8] c"SSL_read\00", align 1
@.us_rt_http_core.80 = private unnamed_addr constant [13 x i8] c"SSL_shutdown\00", align 1
@.us_rt_http_core.81 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.82 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.83 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.84 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.85 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.86 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.87 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.88 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.89 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.90 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.91 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.92 = private unnamed_addr constant [2 x i8] c":\00", align 1
@.us_rt_http_core.93 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.94 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.95 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.96 = private unnamed_addr constant [6 x i8] c"HTTP/\00", align 1
@.us_rt_http_core.97 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.98 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_http_core.99 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.us_rt_http_core.100 = private unnamed_addr constant [19 x i8] c"transfer-encoding:\00", align 1
@.us_rt_http_core.101 = private unnamed_addr constant [8 x i8] c"chunked\00", align 1
@.us_rt_http_core.102 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.103 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.104 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.105 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.106 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.107 = private unnamed_addr constant [9 x i8] c"location\00", align 1
@.us_rt_http_core.108 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.109 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.110 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.111 = private unnamed_addr constant [9 x i8] c"https://\00", align 1
@.us_rt_http_core.112 = private unnamed_addr constant [3 x i8] c"//\00", align 1
@.us_rt_http_core.113 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.114 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.115 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.116 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.117 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.118 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.119 = private unnamed_addr constant [4 x i8] c"://\00", align 1
@.us_rt_http_core.120 = private unnamed_addr constant [2 x i8] c"?\00", align 1
@.us_rt_http_core.121 = private unnamed_addr constant [2 x i8] c"#\00", align 1
@.us_rt_http_core.122 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.123 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_http_core.124 = private unnamed_addr constant [8 x i8] c"http://\00", align 1
@.us_rt_http_core.125 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.126 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.127 = private unnamed_addr constant [14 x i8] c"authorization\00", align 1
@.us_rt_http_core.128 = private unnamed_addr constant [20 x i8] c"proxy-authorization\00", align 1
@.us_rt_http_core.129 = private unnamed_addr constant [7 x i8] c"cookie\00", align 1
@.us_rt_http_core.130 = private unnamed_addr constant [5 x i8] c"POST\00", align 1
@.us_rt_http_core.131 = private unnamed_addr constant [4 x i8] c"GET\00", align 1
@.us_rt_http_core.132 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.133 = private unnamed_addr constant [15 x i8] c"content-length\00", align 1
@.us_rt_http_core.134 = private unnamed_addr constant [18 x i8] c"transfer-encoding\00", align 1
@.us_rt_http_core.135 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.136 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.137 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.138 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.139 = private unnamed_addr constant [4 x i8] c"GET\00", align 1
@.us_rt_http_core.140 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.141 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.142 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_http_core.143 = private unnamed_addr constant [1 x i8] c"\00", align 1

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
  %t48 = alloca ptr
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
  %t23 = call i64 @up_list_len(i64 %t22, i32 21, i32 1)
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
  %t31 = call ptr @up_list_elem_ptr_8(i64 %t29, i64 %t30, i32 22, i32 1)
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
  %t44 = call %UpSpan @up_str_read_n(ptr %t42, i64 0, i64 %t43, i32 25, i32 1)
  %t45 = call ptr @up_span_to_str(%UpSpan %t44)
  %t46 = call ptr @up_str_trim(ptr %t45)
  %t47 = call ptr @up_str_to_lower(ptr %t46)
  call void @up_str_promote(ptr %t47, i32 %t41)
  store ptr %t47, ptr %t48
  %t49 = load ptr, ptr %t48
  %t50 = load ptr, ptr %t18
  %t52 = call i32 @up_str_cmp(ptr %t49, ptr %t50)
  %t51 = icmp eq i32 %t52, 0
  br i1 %t51, label %then_13, label %endif_15
then_13:
  %t53 = call i32 @up_scope_enter()
  %t54 = load ptr, ptr %t35
  %t55 = load i64, ptr %t38
  %t56 = add i64 %t55, 1
  %t57 = load ptr, ptr %t35
  %t58 = call i64 @up_str_len(ptr %t57)
  %t59 = load i64, ptr %t38
  %t60 = add i64 %t59, 1
  %t61 = sub i64 %t58, %t60
  %t62 = call %UpSpan @up_str_read_n(ptr %t54, i64 %t56, i64 %t61, i32 27, i32 1)
  %t63 = call ptr @up_span_to_str(%UpSpan %t62)
  %t64 = call ptr @up_str_trim(ptr %t63)
  %t65 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t64, i32 %t65)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t64
endif_15:
  call void @up_scope_exit(i32 %t41)
  br label %endif_12
endif_12:
  call void @up_scope_exit(i32 %t28)
  br label %fstep_8
fstep_8:
  %t66 = load i64, ptr %t24
  %t67 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t66, i64 1)
  %t68 = extractvalue {i64, i1} %t67, 0
  %t69 = extractvalue {i64, i1} %t67, 1
  store i64 %t68, ptr %t24
  br i1 %t69, label %fend_9, label %fcond_6
fend_9:
  %t70 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.6, i32 %t70)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.6
}

define internal i64 @up_rt_http_core_rtHttpOpenSsl() {
entry:
  %t23 = alloca i64
  %t26 = alloca i64
  %t27 = alloca i64
  %t37 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  %t2 = call i64 @up_list_new(i32 %t1, i64 10, i64 8, i8 2, i32 36, i32 1)
  %t3 = ptrtoint ptr @.us_rt_http_core.7 to i64
  %t4 = ptrtoint ptr @.us_rt_http_core.8 to i64
  %t5 = ptrtoint ptr @.us_rt_http_core.9 to i64
  %t6 = ptrtoint ptr @.us_rt_http_core.10 to i64
  %t7 = ptrtoint ptr @.us_rt_http_core.11 to i64
  %t8 = ptrtoint ptr @.us_rt_http_core.12 to i64
  %t9 = ptrtoint ptr @.us_rt_http_core.13 to i64
  %t10 = ptrtoint ptr @.us_rt_http_core.14 to i64
  %t11 = ptrtoint ptr @.us_rt_http_core.15 to i64
  %t12 = ptrtoint ptr @.us_rt_http_core.16 to i64
  call void @up_str_promote(ptr @.us_rt_http_core.7, i32 %t1)
  %t13 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 0, i32 36, i32 1)
  store i64 %t3, ptr %t13, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.8, i32 %t1)
  %t14 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 1, i32 36, i32 1)
  store i64 %t4, ptr %t14, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.9, i32 %t1)
  %t15 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 2, i32 36, i32 1)
  store i64 %t5, ptr %t15, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.10, i32 %t1)
  %t16 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 3, i32 36, i32 1)
  store i64 %t6, ptr %t16, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.11, i32 %t1)
  %t17 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 4, i32 36, i32 1)
  store i64 %t7, ptr %t17, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.12, i32 %t1)
  %t18 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 5, i32 36, i32 1)
  store i64 %t8, ptr %t18, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.13, i32 %t1)
  %t19 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 6, i32 36, i32 1)
  store i64 %t9, ptr %t19, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.14, i32 %t1)
  %t20 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 7, i32 36, i32 1)
  store i64 %t10, ptr %t20, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.15, i32 %t1)
  %t21 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 8, i32 36, i32 1)
  store i64 %t11, ptr %t21, !tbaa !20
  call void @up_str_promote(ptr @.us_rt_http_core.16, i32 %t1)
  %t22 = call ptr @up_list_elem_ptr_8(i64 %t2, i64 9, i32 36, i32 1)
  store i64 %t12, ptr %t22, !tbaa !20
  store i64 %t2, ptr %t23
  %t24 = load i64, ptr %t23
  %t25 = call i64 @up_list_len(i64 %t24, i32 48, i32 1)
  store i64 0, ptr %t26
  br label %fcond_1
fcond_1:
  %t28 = load i64, ptr %t26
  %t29 = icmp slt i64 %t28, %t25
  br i1 %t29, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t28, ptr %t27
  %t30 = call i32 @up_scope_enter()
  %t31 = load i64, ptr %t23
  %t32 = load i64, ptr %t27
  %t33 = call ptr @up_list_elem_ptr_8(i64 %t31, i64 %t32, i32 49, i32 1)
  %t34 = load i64, ptr %t33, !tbaa !20
  %t35 = inttoptr i64 %t34 to ptr
  %t36 = call i64 @up_dynlib_open(ptr %t35)
  store i64 %t36, ptr %t37
  %t38 = load i64, ptr %t37
  %t39 = call i1 @up_dynlib_is_valid(i64 %t38)
  br i1 %t39, label %then_5, label %endif_7
then_5:
  %t40 = load i64, ptr %t37
  %t41 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t40, i32 %t41)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t40
endif_7:
  call void @up_scope_exit(i32 %t30)
  br label %fstep_3
fstep_3:
  %t42 = load i64, ptr %t26
  %t43 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t42, i64 1)
  %t44 = extractvalue {i64, i1} %t43, 0
  %t45 = extractvalue {i64, i1} %t43, 1
  store i64 %t44, ptr %t26
  br i1 %t45, label %fend_4, label %fcond_1
fend_4:
  %t46 = call i64 @up_dynlib_open(ptr @.us_rt_http_core.17)
  %t47 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t46, i32 %t47)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t46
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
  %t7 = call i64 @up_str_index_of(ptr %t6, ptr @.us_rt_http_core.18)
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
  %t31 = call %UpSpan @up_str_read_n(ptr %t29, i64 0, i64 %t30, i32 63, i32 1)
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
  %t40 = call i64 @up_span_byte_at(%UpSpan %t38, i64 %t39, i32 65, i32 1)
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
  %t7 = call %UpSpan @up_str_read_n(ptr %t5, i64 0, i64 %t6, i32 80, i32 1)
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
  %t16 = call i64 @up_span_byte_at(%UpSpan %t14, i64 %t15, i32 82, i32 1)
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

define internal ptr @up_rt_http_core_rtHttpBytesRangeToStr(i64 %p0, i64 %p1, i64 %p2) {
entry:
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  store i64 %p1, ptr %t3
  store i64 %p2, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = load i64, ptr %t3
  %t7 = icmp sle i64 %t5, %t6
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.19, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.19
endif_3:
  %t9 = load i64, ptr %t2
  %t10 = load i64, ptr %t3
  %t11 = load i64, ptr %t4
  %t12 = load i64, ptr %t3
  %t13 = sub i64 %t11, %t12
  %t14 = call ptr @up_bytes_read_str(i64 %t9, i64 %t10, i64 %t13)
  %t15 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t14, i32 %t15)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t14
}

define internal void @up_rt_http_core_rtHttpPushBytesRange(i64 %p0, i64 %p1, i64 %p2, i64 %p3) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  store i64 %p1, ptr %t2
  store i64 %p2, ptr %t3
  store i64 %p3, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = icmp sle i64 %t5, 0
  br i1 %t6, label %then_1, label %endif_3
then_1:
  ret void
endif_3:
  %t7 = load i64, ptr %t1
  %t8 = load i64, ptr %t2
  %t9 = load i64, ptr %t3
  %t10 = load i64, ptr %t4
  %t11 = call i64 @up_bytebuf_push_bytes_range(i64 %t7, i64 %t8, i64 %t9, i64 %t10)
  ret void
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
  %t44 = alloca ptr
  %t47 = alloca i64
  %t57 = alloca i64
  %t64 = alloca i64
  %t78 = alloca i1
  %t79 = alloca i1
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
  %t43 = call ptr @up_rt_http_core_rtHttpBytesRangeToStr(i64 %t40, i64 %t41, i64 %t42)
  call void @up_str_mark_shared(ptr %t43)
  call void @up_str_promote(ptr %t43, i32 %t13)
  store ptr %t43, ptr %t44
  %t45 = load ptr, ptr %t44
  store ptr null, ptr %t44
  %t46 = call i64 @up_rt_http_core_rtHttpParseHexInt(ptr %t45)
  store i64 %t46, ptr %t47
  %t48 = load i64, ptr %t47
  %t49 = icmp slt i64 %t48, 0
  br i1 %t49, label %then_14, label %endif_16
then_14:
  %t50 = call i32 @up_scope_enter()
  %t51 = call i64 @up_bytes_alloc(i64 0)
  %t52 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t51, i32 %t52)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t51
endif_16:
  %t53 = load i64, ptr %t47
  %t54 = icmp eq i64 %t53, 0
  br i1 %t54, label %then_17, label %endif_19
then_17:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_19:
  %t55 = load i64, ptr %t15
  %t56 = add i64 %t55, 2
  store i64 %t56, ptr %t57
  %t58 = load i64, ptr %t57
  %t59 = load i64, ptr %t5
  %t60 = icmp sge i64 %t58, %t59
  br i1 %t60, label %then_20, label %endif_22
then_20:
  call void @up_scope_exit(i32 %t13)
  br label %wend_3
endif_22:
  %t61 = load i64, ptr %t5
  %t62 = load i64, ptr %t57
  %t63 = sub i64 %t61, %t62
  store i64 %t63, ptr %t64
  %t65 = load i64, ptr %t47
  %t66 = load i64, ptr %t64
  %t67 = icmp sgt i64 %t65, %t66
  br i1 %t67, label %then_23, label %endif_25
then_23:
  %t68 = load i64, ptr %t64
  store i64 %t68, ptr %t47
  br label %endif_25
endif_25:
  %t69 = load i64, ptr %t47
  %t70 = icmp sgt i64 %t69, 0
  br i1 %t70, label %then_26, label %endif_28
then_26:
  %t71 = load i64, ptr %t8
  %t72 = load i64, ptr %t2
  %t73 = load i64, ptr %t57
  %t74 = load i64, ptr %t47
  call void @up_rt_http_core_rtHttpPushBytesRange(i64 %t71, i64 %t72, i64 %t73, i64 %t74)
  br label %endif_28
endif_28:
  %t75 = load i64, ptr %t57
  %t76 = load i64, ptr %t47
  %t77 = add i64 %t75, %t76
  store i64 %t77, ptr %t9
  %t80 = load i64, ptr %t9
  %t81 = add i64 %t80, 1
  %t82 = load i64, ptr %t5
  %t83 = icmp sge i64 %t81, %t82
  store i1 %t83, ptr %t79
  br i1 %t83, label %send_30, label %srhs_29
srhs_29:
  %t84 = load i64, ptr %t2
  %t85 = load i64, ptr %t9
  %t86 = call i64 @up_bytes_get(i64 %t84, i64 %t85)
  %t87 = icmp ne i64 %t86, 13
  store i1 %t87, ptr %t79
  br label %send_30
send_30:
  %t88 = load i1, ptr %t79
  store i1 %t88, ptr %t78
  br i1 %t88, label %send_32, label %srhs_31
srhs_31:
  %t89 = load i64, ptr %t2
  %t90 = load i64, ptr %t9
  %t91 = add i64 %t90, 1
  %t92 = call i64 @up_bytes_get(i64 %t89, i64 %t91)
  %t93 = icmp ne i64 %t92, 10
  store i1 %t93, ptr %t78
  br label %send_32
send_32:
  %t94 = load i1, ptr %t78
  br i1 %t94, label %then_33, label %endif_35
then_33:
  %t95 = call i32 @up_scope_enter()
  %t96 = call i64 @up_bytes_alloc(i64 0)
  %t97 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t96, i32 %t97)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t96
endif_35:
  %t98 = load i64, ptr %t9
  %t99 = add i64 %t98, 2
  store i64 %t99, ptr %t9
  call void @up_scope_exit(i32 %t13)
  br label %wcond_1
wend_3:
  %t100 = load i64, ptr %t8
  %t101 = call i64 @up_bytebuf_to_bytes(i64 %t100)
  %t102 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t101, i32 %t102)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t101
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

define internal i64 @up_rt_http_core_rtHttpExchangeOnceTls(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4, ptr %p5, ptr %p6, ptr %p7) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  %t7 = alloca ptr
  %t8 = alloca ptr
  %t9 = alloca ptr
  %t10 = alloca i1
  %t12 = alloca ptr
  %t15 = alloca ptr
  %t40 = alloca i64
  %t51 = alloca i64
  %t54 = alloca i64
  %t56 = alloca ptr
  %t57 = alloca ptr
  %t58 = alloca i1
  %t61 = alloca i1
  %t105 = alloca ptr
  %t106 = alloca i64
  %t113 = alloca i64
  %t151 = alloca i64
  %t167 = alloca i1
  %t168 = alloca i1
  %t182 = alloca i1
  %t183 = alloca i1
  %t197 = alloca i64
  %t204 = alloca i64
  %t216 = alloca i64
  %t232 = alloca i1
  %t233 = alloca i1
  %t234 = alloca i1
  %t237 = alloca i64
  %t240 = alloca i64
  %t241 = alloca i64
  %t250 = alloca ptr
  %t253 = alloca ptr
  %t254 = alloca i1
  %t267 = alloca ptr
  %t268 = alloca i1
  %t269 = alloca i1
  %t270 = alloca i1
  %t310 = alloca i1
  %t311 = alloca i1
  %t317 = alloca i1
  %t318 = alloca i1
  %t319 = alloca i1
  %t354 = alloca i64
  %t356 = alloca i64
  %t357 = alloca i64
  %t358 = alloca i1
  %t365 = alloca i64
  %t379 = alloca i64
  %t397 = alloca i64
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
  %t448 = alloca i64
  %t451 = alloca i64
  %t454 = alloca i64
  %t457 = alloca i64
  %t460 = alloca i64
  %t463 = alloca i64
  %t466 = alloca i64
  %t469 = alloca i64
  %t472 = alloca i64
  %t473 = alloca i1
  %t474 = alloca i1
  %t475 = alloca i1
  %t476 = alloca i1
  %t477 = alloca i1
  %t478 = alloca i1
  %t479 = alloca i1
  %t480 = alloca i1
  %t481 = alloca i1
  %t482 = alloca i1
  %t525 = alloca i64
  %t530 = alloca i64
  %t540 = alloca i1
  %t578 = alloca i1
  %t617 = alloca i1
  %t643 = alloca i1
  %t677 = alloca i64
  %t700 = alloca i64
  %t703 = alloca i1
  %t704 = alloca i1
  %t711 = alloca i1
  %t712 = alloca i64
  %t715 = alloca i64
  %t716 = alloca i64
  %t722 = alloca i64
  %t727 = alloca i1
  %t737 = alloca i1
  %t742 = alloca i1
  %t753 = alloca i1
  %t754 = alloca i1
  %t755 = alloca i1
  %t767 = alloca i64
  %t784 = alloca i64
  %t791 = alloca i1
  %t792 = alloca i1
  %t804 = alloca i1
  %t809 = alloca i64
  %t812 = alloca i64
  %t813 = alloca i64
  %t828 = alloca i64
  %t835 = alloca i64
  %t838 = alloca i64
  %t845 = alloca i64
  %t885 = alloca i64
  %t888 = alloca i64
  %t899 = alloca ptr
  %t900 = alloca i64
  %t903 = alloca i64
  %t905 = alloca ptr
  %t925 = alloca i64
  %t936 = alloca ptr
  %t939 = alloca i64
  %t941 = alloca ptr
  %t950 = alloca i1
  %t951 = alloca i1
  %t952 = alloca i1
  %t953 = alloca i1
  %t954 = alloca i1
  %t955 = alloca i1
  %t985 = alloca i1
  %t1002 = alloca i64
  %t1003 = alloca i1
  %t1006 = alloca i64
  %t1009 = alloca i64
  %t1010 = alloca i64
  %t1021 = alloca ptr
  %t1022 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  store ptr %p5, ptr %t7
  store ptr %p6, ptr %t8
  store ptr %p7, ptr %t9
  store i1 false, ptr %t10
  %t11 = load ptr, ptr %t3
  call void @up_str_mark_shared(ptr %t11)
  call void @up_str_promote(ptr %t11, i32 %t1)
  store ptr %t11, ptr %t12
  %t13 = load ptr, ptr %t3
  %t14 = call ptr @up_str_to_lower(ptr %t13)
  call void @up_str_promote(ptr %t14, i32 %t1)
  store ptr %t14, ptr %t15
  %t16 = load ptr, ptr %t15
  %t17 = call i1 @up_str_starts_with(ptr %t16, ptr @.us_rt_http_core.20)
  br i1 %t17, label %then_1, label %else_2
then_1:
  %t18 = call i32 @up_scope_enter()
  store i1 true, ptr %t10
  %t19 = load ptr, ptr %t3
  %t20 = load ptr, ptr %t3
  %t21 = call i64 @up_str_len(ptr %t20)
  %t22 = call ptr @up_str_slice(ptr %t19, i64 8, i64 %t21)
  %t23 = load ptr, ptr %t12
  %t24 = call ptr @up_str_overwrite(ptr %t23, ptr %t22, i32 %t1, i1 0)
  store ptr %t24, ptr %t12
  call void @up_scope_exit(i32 %t18)
  br label %endif_3
else_2:
  %t25 = load ptr, ptr %t15
  %t26 = call i1 @up_str_starts_with(ptr %t25, ptr @.us_rt_http_core.21)
  br i1 %t26, label %then_4, label %else_5
then_4:
  %t27 = call i32 @up_scope_enter()
  %t28 = load ptr, ptr %t3
  %t29 = load ptr, ptr %t3
  %t30 = call i64 @up_str_len(ptr %t29)
  %t31 = call ptr @up_str_slice(ptr %t28, i64 7, i64 %t30)
  %t32 = load ptr, ptr %t12
  %t33 = call ptr @up_str_overwrite(ptr %t32, ptr %t31, i32 %t1, i1 0)
  store ptr %t33, ptr %t12
  call void @up_scope_exit(i32 %t27)
  br label %endif_6
else_5:
  %t34 = call i32 @up_scope_enter()
  %t35 = call i64 @up_bytes_alloc(i64 0)
  %t36 = call i64 @up_http_res_make(i64 0, i64 %t35, ptr @.us_rt_http_core.22)
  %t37 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t36, i32 %t37)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t36
endif_6:
  br label %endif_3
endif_3:
  %t38 = load ptr, ptr %t12
  %t39 = call i64 @up_str_index_of(ptr %t38, ptr @.us_rt_http_core.23)
  store i64 %t39, ptr %t40
  %t41 = load i64, ptr %t40
  %t42 = icmp sge i64 %t41, 0
  br i1 %t42, label %then_7, label %endif_9
then_7:
  %t43 = call i32 @up_scope_enter()
  %t44 = load ptr, ptr %t12
  %t45 = load i64, ptr %t40
  %t46 = call ptr @up_str_slice(ptr %t44, i64 0, i64 %t45)
  %t47 = load ptr, ptr %t12
  %t48 = call ptr @up_str_overwrite(ptr %t47, ptr %t46, i32 %t1, i1 0)
  store ptr %t48, ptr %t12
  call void @up_scope_exit(i32 %t43)
  br label %endif_9
endif_9:
  %t49 = load ptr, ptr %t12
  %t50 = call i64 @up_str_index_of(ptr %t49, ptr @.us_rt_http_core.24)
  store i64 %t50, ptr %t51
  %t52 = load ptr, ptr %t12
  %t53 = call i64 @up_str_index_of(ptr %t52, ptr @.us_rt_http_core.25)
  store i64 %t53, ptr %t54
  %t55 = load ptr, ptr %t12
  call void @up_str_mark_shared(ptr %t55)
  call void @up_str_promote(ptr %t55, i32 %t1)
  store ptr %t55, ptr %t56
  store ptr @.us_rt_http_core.26, ptr %t57
  %t59 = load i64, ptr %t51
  %t60 = icmp sge i64 %t59, 0
  store i1 %t60, ptr %t58
  br i1 %t60, label %srhs_10, label %send_11
srhs_10:
  %t62 = load i64, ptr %t54
  %t63 = icmp slt i64 %t62, 0
  store i1 %t63, ptr %t61
  br i1 %t63, label %send_13, label %srhs_12
srhs_12:
  %t64 = load i64, ptr %t51
  %t65 = load i64, ptr %t54
  %t66 = icmp slt i64 %t64, %t65
  store i1 %t66, ptr %t61
  br label %send_13
send_13:
  %t67 = load i1, ptr %t61
  store i1 %t67, ptr %t58
  br label %send_11
send_11:
  %t68 = load i1, ptr %t58
  br i1 %t68, label %then_14, label %else_15
then_14:
  %t69 = call i32 @up_scope_enter()
  %t70 = load ptr, ptr %t12
  %t71 = load i64, ptr %t51
  %t72 = call ptr @up_str_slice(ptr %t70, i64 0, i64 %t71)
  %t73 = load ptr, ptr %t56
  %t74 = call ptr @up_str_overwrite(ptr %t73, ptr %t72, i32 %t1, i1 0)
  store ptr %t74, ptr %t56
  %t75 = load ptr, ptr %t12
  %t76 = load i64, ptr %t51
  %t77 = load ptr, ptr %t12
  %t78 = call i64 @up_str_len(ptr %t77)
  %t79 = call ptr @up_str_slice(ptr %t75, i64 %t76, i64 %t78)
  %t80 = load ptr, ptr %t57
  %t81 = call ptr @up_str_overwrite(ptr %t80, ptr %t79, i32 %t1, i1 0)
  store ptr %t81, ptr %t57
  call void @up_scope_exit(i32 %t69)
  br label %endif_16
else_15:
  %t82 = load i64, ptr %t54
  %t83 = icmp sge i64 %t82, 0
  br i1 %t83, label %then_17, label %endif_19
then_17:
  %t84 = call i32 @up_scope_enter()
  %t85 = load ptr, ptr %t12
  %t86 = load i64, ptr %t54
  %t87 = call ptr @up_str_slice(ptr %t85, i64 0, i64 %t86)
  %t88 = load ptr, ptr %t56
  %t89 = call ptr @up_str_overwrite(ptr %t88, ptr %t87, i32 %t1, i1 0)
  store ptr %t89, ptr %t56
  %t90 = load ptr, ptr %t12
  %t91 = load i64, ptr %t54
  %t92 = load ptr, ptr %t12
  %t93 = call i64 @up_str_len(ptr %t92)
  %t94 = call ptr @up_str_slice(ptr %t90, i64 %t91, i64 %t93)
  %t95 = call ptr @up_str_concat(ptr @.us_rt_http_core.27, ptr %t94)
  %t96 = load ptr, ptr %t57
  %t97 = call ptr @up_str_overwrite(ptr %t96, ptr %t95, i32 %t1, i1 0)
  store ptr %t97, ptr %t57
  call void @up_scope_exit(i32 %t84)
  br label %endif_19
endif_19:
  br label %endif_16
endif_16:
  %t98 = load ptr, ptr %t56
  %t99 = call i1 @up_str_contains(ptr %t98, ptr @.us_rt_http_core.28)
  br i1 %t99, label %then_20, label %endif_22
then_20:
  %t100 = call i32 @up_scope_enter()
  %t101 = call i64 @up_bytes_alloc(i64 0)
  %t102 = call i64 @up_http_res_make(i64 0, i64 %t101, ptr @.us_rt_http_core.29)
  %t103 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t102, i32 %t103)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t102
endif_22:
  %t104 = load ptr, ptr %t56
  call void @up_str_mark_shared(ptr %t104)
  call void @up_str_promote(ptr %t104, i32 %t1)
  store ptr %t104, ptr %t105
  store i64 80, ptr %t106
  %t107 = load i1, ptr %t10
  br i1 %t107, label %then_23, label %endif_25
then_23:
  store i64 443, ptr %t106
  br label %endif_25
endif_25:
  %t108 = load ptr, ptr %t56
  %t109 = call i1 @up_str_starts_with(ptr %t108, ptr @.us_rt_http_core.30)
  br i1 %t109, label %then_26, label %else_27
then_26:
  %t110 = call i32 @up_scope_enter()
  %t111 = load ptr, ptr %t56
  %t112 = call i64 @up_str_index_of(ptr %t111, ptr @.us_rt_http_core.31)
  store i64 %t112, ptr %t113
  %t114 = load i64, ptr %t113
  %t115 = icmp sle i64 %t114, 1
  br i1 %t115, label %then_29, label %endif_31
then_29:
  %t116 = call i32 @up_scope_enter()
  %t117 = call i64 @up_bytes_alloc(i64 0)
  %t118 = call i64 @up_http_res_make(i64 0, i64 %t117, ptr @.us_rt_http_core.32)
  %t119 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t118, i32 %t119)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t118
endif_31:
  %t120 = load ptr, ptr %t56
  %t121 = load i64, ptr %t113
  %t122 = call ptr @up_str_slice(ptr %t120, i64 1, i64 %t121)
  %t123 = load ptr, ptr %t105
  %t124 = call ptr @up_str_overwrite(ptr %t123, ptr %t122, i32 %t1, i1 0)
  store ptr %t124, ptr %t105
  %t125 = load i64, ptr %t113
  %t126 = add i64 %t125, 1
  %t127 = load ptr, ptr %t56
  %t128 = call i64 @up_str_len(ptr %t127)
  %t129 = icmp slt i64 %t126, %t128
  br i1 %t129, label %then_32, label %endif_34
then_32:
  %t130 = call i32 @up_scope_enter()
  %t131 = load ptr, ptr %t56
  %t132 = load i64, ptr %t113
  %t133 = add i64 %t132, 1
  %t134 = call i64 @up_str_byte_at_i64(ptr %t131, i64 %t133)
  %t135 = icmp eq i64 %t134, 58
  br i1 %t135, label %then_35, label %else_36
then_35:
  %t136 = call i32 @up_scope_enter()
  %t137 = load ptr, ptr %t56
  %t138 = load i64, ptr %t113
  %t139 = add i64 %t138, 2
  %t140 = load ptr, ptr %t56
  %t141 = call i64 @up_str_len(ptr %t140)
  %t142 = call ptr @up_str_slice(ptr %t137, i64 %t139, i64 %t141)
  %t143 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t142)
  store i64 %t143, ptr %t106
  call void @up_scope_exit(i32 %t136)
  br label %endif_37
else_36:
  %t144 = call i32 @up_scope_enter()
  %t145 = call i64 @up_bytes_alloc(i64 0)
  %t146 = call i64 @up_http_res_make(i64 0, i64 %t145, ptr @.us_rt_http_core.33)
  %t147 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t146, i32 %t147)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t146
endif_37:
  call void @up_scope_exit(i32 %t130)
  br label %endif_34
endif_34:
  call void @up_scope_exit(i32 %t110)
  br label %endif_28
else_27:
  %t148 = call i32 @up_scope_enter()
  %t149 = load ptr, ptr %t56
  %t150 = call i64 @up_str_index_of(ptr %t149, ptr @.us_rt_http_core.34)
  store i64 %t150, ptr %t151
  %t152 = load i64, ptr %t151
  %t153 = icmp sgt i64 %t152, 0
  br i1 %t153, label %then_38, label %endif_40
then_38:
  %t154 = call i32 @up_scope_enter()
  %t155 = load ptr, ptr %t56
  %t156 = load i64, ptr %t151
  %t157 = call ptr @up_str_slice(ptr %t155, i64 0, i64 %t156)
  %t158 = load ptr, ptr %t105
  %t159 = call ptr @up_str_overwrite(ptr %t158, ptr %t157, i32 %t1, i1 0)
  store ptr %t159, ptr %t105
  %t160 = load ptr, ptr %t56
  %t161 = load i64, ptr %t151
  %t162 = add i64 %t161, 1
  %t163 = load ptr, ptr %t56
  %t164 = call i64 @up_str_len(ptr %t163)
  %t165 = call ptr @up_str_slice(ptr %t160, i64 %t162, i64 %t164)
  %t166 = call i64 @up_rt_http_core_rtHttpParseStrictPort(ptr %t165)
  store i64 %t166, ptr %t106
  call void @up_scope_exit(i32 %t154)
  br label %endif_40
endif_40:
  call void @up_scope_exit(i32 %t148)
  br label %endif_28
endif_28:
  %t169 = load ptr, ptr %t105
  %t171 = call i32 @up_str_cmp(ptr %t169, ptr @.us_rt_http_core.35)
  %t170 = icmp eq i32 %t171, 0
  store i1 %t170, ptr %t168
  br i1 %t170, label %send_42, label %srhs_41
srhs_41:
  %t172 = load i64, ptr %t106
  %t173 = icmp sle i64 %t172, 0
  store i1 %t173, ptr %t168
  br label %send_42
send_42:
  %t174 = load i1, ptr %t168
  store i1 %t174, ptr %t167
  br i1 %t174, label %send_44, label %srhs_43
srhs_43:
  %t175 = load i64, ptr %t106
  %t176 = icmp sgt i64 %t175, 65535
  store i1 %t176, ptr %t167
  br label %send_44
send_44:
  %t177 = load i1, ptr %t167
  br i1 %t177, label %then_45, label %endif_47
then_45:
  %t178 = call i32 @up_scope_enter()
  %t179 = call i64 @up_bytes_alloc(i64 0)
  %t180 = call i64 @up_http_res_make(i64 0, i64 %t179, ptr @.us_rt_http_core.36)
  %t181 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t180, i32 %t181)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t180
endif_47:
  %t184 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t184)
  %t185 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t184)
  store i1 %t185, ptr %t183
  br i1 %t185, label %send_49, label %srhs_48
srhs_48:
  %t186 = load ptr, ptr %t57
  call void @up_str_mark_shared(ptr %t186)
  %t187 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t186)
  store i1 %t187, ptr %t183
  br label %send_49
send_49:
  %t188 = load i1, ptr %t183
  store i1 %t188, ptr %t182
  br i1 %t188, label %send_51, label %srhs_50
srhs_50:
  %t189 = load ptr, ptr %t56
  call void @up_str_mark_shared(ptr %t189)
  %t190 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t189)
  store i1 %t190, ptr %t182
  br label %send_51
send_51:
  %t191 = load i1, ptr %t182
  br i1 %t191, label %then_52, label %endif_54
then_52:
  %t192 = call i32 @up_scope_enter()
  %t193 = call i64 @up_bytes_alloc(i64 0)
  %t194 = call i64 @up_http_res_make(i64 0, i64 %t193, ptr @.us_rt_http_core.37)
  %t195 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t194, i32 %t195)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t194
endif_54:
  %t196 = load i64, ptr %t6
  store i64 %t196, ptr %t197
  %t198 = load i64, ptr %t197
  %t199 = icmp sle i64 %t198, 0
  br i1 %t199, label %then_55, label %endif_57
then_55:
  store i64 30000, ptr %t197
  br label %endif_57
endif_57:
  %t200 = load ptr, ptr %t105
  %t201 = load i64, ptr %t106
  %t202 = load i64, ptr %t197
  %t203 = call i64 @up_net_connect_timeout(ptr %t200, i64 %t201, i64 %t202)
  store i64 %t203, ptr %t204
  %t205 = load i64, ptr %t204
  %t206 = icmp slt i64 %t205, 0
  br i1 %t206, label %then_58, label %endif_60
then_58:
  %t207 = call i32 @up_scope_enter()
  %t208 = call i64 @up_bytes_alloc(i64 0)
  %t209 = call i64 @up_http_res_make(i64 0, i64 %t208, ptr @.us_rt_http_core.38)
  %t210 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t209, i32 %t210)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t209
endif_60:
  %t211 = load i64, ptr %t204
  %t212 = load i64, ptr %t197
  %t213 = load i64, ptr %t197
  %t214 = call i1 @up_net_set_timeout(i64 %t211, i64 %t212, i64 %t213)
  %t215 = call i64 @up_strbuf_new()
  store i64 %t215, ptr %t216
  %t217 = load i64, ptr %t216
  %t218 = load ptr, ptr %t2
  %t219 = call i64 @up_strbuf_append(i64 %t217, ptr %t218)
  %t220 = load i64, ptr %t216
  %t221 = call i64 @up_strbuf_append(i64 %t220, ptr @.us_rt_http_core.39)
  %t222 = load i64, ptr %t216
  %t223 = load ptr, ptr %t57
  %t224 = call i64 @up_strbuf_append(i64 %t222, ptr %t223)
  %t225 = load i64, ptr %t216
  %t226 = call i64 @up_strbuf_append(i64 %t225, ptr @.us_rt_http_core.40)
  %t227 = load i64, ptr %t216
  %t228 = load ptr, ptr %t56
  %t229 = call i64 @up_strbuf_append(i64 %t227, ptr %t228)
  %t230 = load i64, ptr %t216
  %t231 = call i64 @up_strbuf_append(i64 %t230, ptr @.us_rt_http_core.41)
  store i1 false, ptr %t232
  store i1 false, ptr %t233
  store i1 false, ptr %t234
  %t235 = load i64, ptr %t4
  %t236 = call i64 @up_gmap_keys(i64 %t235, i64 8)
  store i64 %t236, ptr %t237
  %t238 = load i64, ptr %t237
  %t239 = call i64 @up_list_len(i64 %t238, i32 243, i32 1)
  store i64 0, ptr %t240
  br label %fcond_61
fcond_61:
  %t242 = load i64, ptr %t240
  %t243 = icmp slt i64 %t242, %t239
  br i1 %t243, label %fbody_62, label %fend_64
fbody_62:
  store i64 %t242, ptr %t241
  %t244 = call i32 @up_scope_enter()
  %t245 = load i64, ptr %t237
  %t246 = load i64, ptr %t241
  %t247 = call ptr @up_list_elem_ptr_8(i64 %t245, i64 %t246, i32 244, i32 1)
  %t248 = load i64, ptr %t247, !tbaa !20
  %t249 = inttoptr i64 %t248 to ptr
  call void @up_str_mark_shared(ptr %t249)
  call void @up_str_promote(ptr %t249, i32 %t244)
  store ptr %t249, ptr %t250
  %t251 = load ptr, ptr %t250
  %t252 = call ptr @up_str_to_lower(ptr %t251)
  call void @up_str_promote(ptr %t252, i32 %t244)
  store ptr %t252, ptr %t253
  %t255 = load ptr, ptr %t253
  %t257 = call i32 @up_str_cmp(ptr %t255, ptr @.us_rt_http_core.42)
  %t256 = icmp eq i32 %t257, 0
  store i1 %t256, ptr %t254
  br i1 %t256, label %send_66, label %srhs_65
srhs_65:
  %t258 = load ptr, ptr %t253
  %t260 = call i32 @up_str_cmp(ptr %t258, ptr @.us_rt_http_core.43)
  %t259 = icmp eq i32 %t260, 0
  store i1 %t259, ptr %t254
  br label %send_66
send_66:
  %t261 = load i1, ptr %t254
  br i1 %t261, label %then_67, label %endif_69
then_67:
  call void @up_scope_exit(i32 %t244)
  br label %fstep_63
endif_69:
  %t262 = load i64, ptr %t4
  %t263 = load ptr, ptr %t250
  %t264 = ptrtoint ptr %t263 to i64
  %t265 = call i64 @up_gmap_get(i64 %t262, i64 %t264)
  %t266 = inttoptr i64 %t265 to ptr
  call void @up_str_mark_shared(ptr %t266)
  call void @up_str_promote(ptr %t266, i32 %t244)
  store ptr %t266, ptr %t267
  %t271 = load ptr, ptr %t250
  %t272 = call i64 @up_str_len(ptr %t271)
  %t273 = icmp eq i64 %t272, 0
  store i1 %t273, ptr %t270
  br i1 %t273, label %send_71, label %srhs_70
srhs_70:
  %t274 = load ptr, ptr %t250
  call void @up_str_mark_shared(ptr %t274)
  %t275 = call i1 @up_rt_http_core_rtHttpHasCtrlOrSpace(ptr %t274)
  store i1 %t275, ptr %t270
  br label %send_71
send_71:
  %t276 = load i1, ptr %t270
  store i1 %t276, ptr %t269
  br i1 %t276, label %send_73, label %srhs_72
srhs_72:
  %t277 = load ptr, ptr %t250
  %t278 = call i1 @up_str_contains(ptr %t277, ptr @.us_rt_http_core.44)
  store i1 %t278, ptr %t269
  br label %send_73
send_73:
  %t279 = load i1, ptr %t269
  store i1 %t279, ptr %t268
  br i1 %t279, label %send_75, label %srhs_74
srhs_74:
  %t280 = load ptr, ptr %t267
  call void @up_str_mark_shared(ptr %t280)
  %t281 = call i1 @up_rt_http_core_rtHttpHasCrlf(ptr %t280)
  store i1 %t281, ptr %t268
  br label %send_75
send_75:
  %t282 = load i1, ptr %t268
  br i1 %t282, label %then_76, label %endif_78
then_76:
  call void @up_scope_exit(i32 %t244)
  br label %fstep_63
endif_78:
  %t283 = load ptr, ptr %t253
  %t285 = call i32 @up_str_cmp(ptr %t283, ptr @.us_rt_http_core.45)
  %t284 = icmp eq i32 %t285, 0
  br i1 %t284, label %then_79, label %endif_81
then_79:
  store i1 true, ptr %t232
  br label %endif_81
endif_81:
  %t286 = load ptr, ptr %t253
  %t288 = call i32 @up_str_cmp(ptr %t286, ptr @.us_rt_http_core.46)
  %t287 = icmp eq i32 %t288, 0
  br i1 %t287, label %then_82, label %endif_84
then_82:
  store i1 true, ptr %t233
  br label %endif_84
endif_84:
  %t289 = load ptr, ptr %t253
  %t291 = call i32 @up_str_cmp(ptr %t289, ptr @.us_rt_http_core.47)
  %t290 = icmp eq i32 %t291, 0
  br i1 %t290, label %then_85, label %endif_87
then_85:
  store i1 true, ptr %t234
  br label %endif_87
endif_87:
  %t292 = load i64, ptr %t216
  %t293 = load ptr, ptr %t250
  %t294 = call i64 @up_strbuf_append(i64 %t292, ptr %t293)
  %t295 = load i64, ptr %t216
  %t296 = call i64 @up_strbuf_append(i64 %t295, ptr @.us_rt_http_core.48)
  %t297 = load i64, ptr %t216
  %t298 = load ptr, ptr %t267
  %t299 = call i64 @up_strbuf_append(i64 %t297, ptr %t298)
  %t300 = load i64, ptr %t216
  %t301 = call i64 @up_strbuf_append(i64 %t300, ptr @.us_rt_http_core.49)
  call void @up_scope_exit(i32 %t244)
  br label %fstep_63
fstep_63:
  %t302 = load i64, ptr %t240
  %t303 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t302, i64 1)
  %t304 = extractvalue {i64, i1} %t303, 0
  %t305 = extractvalue {i64, i1} %t303, 1
  store i64 %t304, ptr %t240
  br i1 %t305, label %fend_64, label %fcond_61
fend_64:
  %t306 = load i1, ptr %t232
  %t307 = xor i1 %t306, true
  br i1 %t307, label %then_88, label %endif_90
then_88:
  %t308 = load i64, ptr %t216
  %t309 = call i64 @up_strbuf_append(i64 %t308, ptr @.us_rt_http_core.50)
  br label %endif_90
endif_90:
  %t312 = load i1, ptr %t233
  %t313 = xor i1 %t312, true
  store i1 %t313, ptr %t311
  br i1 %t313, label %srhs_91, label %send_92
srhs_91:
  %t314 = load i1, ptr %t234
  %t315 = xor i1 %t314, true
  store i1 %t315, ptr %t311
  br label %send_92
send_92:
  %t316 = load i1, ptr %t311
  store i1 %t316, ptr %t310
  br i1 %t316, label %srhs_93, label %send_94
srhs_93:
  %t320 = load ptr, ptr %t5
  %t321 = call i64 @up_str_len(ptr %t320)
  %t322 = icmp sgt i64 %t321, 0
  store i1 %t322, ptr %t319
  br i1 %t322, label %send_96, label %srhs_95
srhs_95:
  %t323 = load ptr, ptr %t2
  %t325 = call i32 @up_str_cmp(ptr %t323, ptr @.us_rt_http_core.51)
  %t324 = icmp eq i32 %t325, 0
  store i1 %t324, ptr %t319
  br label %send_96
send_96:
  %t326 = load i1, ptr %t319
  store i1 %t326, ptr %t318
  br i1 %t326, label %send_98, label %srhs_97
srhs_97:
  %t327 = load ptr, ptr %t2
  %t329 = call i32 @up_str_cmp(ptr %t327, ptr @.us_rt_http_core.52)
  %t328 = icmp eq i32 %t329, 0
  store i1 %t328, ptr %t318
  br label %send_98
send_98:
  %t330 = load i1, ptr %t318
  store i1 %t330, ptr %t317
  br i1 %t330, label %send_100, label %srhs_99
srhs_99:
  %t331 = load ptr, ptr %t2
  %t333 = call i32 @up_str_cmp(ptr %t331, ptr @.us_rt_http_core.53)
  %t332 = icmp eq i32 %t333, 0
  store i1 %t332, ptr %t317
  br label %send_100
send_100:
  %t334 = load i1, ptr %t317
  store i1 %t334, ptr %t310
  br label %send_94
send_94:
  %t335 = load i1, ptr %t310
  br i1 %t335, label %then_101, label %endif_103
then_101:
  %t336 = call i32 @up_scope_enter()
  %t337 = load i64, ptr %t216
  %t338 = call i64 @up_strbuf_append(i64 %t337, ptr @.us_rt_http_core.54)
  %t339 = load i64, ptr %t216
  %t340 = load ptr, ptr %t5
  %t341 = call i64 @up_str_len(ptr %t340)
  %t342 = call ptr @up_int_to_str(i64 %t341)
  %t343 = call i64 @up_strbuf_append(i64 %t339, ptr %t342)
  %t344 = load i64, ptr %t216
  %t345 = call i64 @up_strbuf_append(i64 %t344, ptr @.us_rt_http_core.55)
  call void @up_scope_exit(i32 %t336)
  br label %endif_103
endif_103:
  %t346 = load i64, ptr %t216
  %t347 = call i64 @up_strbuf_append(i64 %t346, ptr @.us_rt_http_core.56)
  %t348 = load i64, ptr %t216
  %t349 = load ptr, ptr %t5
  %t350 = call i64 @up_strbuf_append(i64 %t348, ptr %t349)
  %t351 = load i64, ptr %t216
  %t352 = call ptr @up_strbuf_str(i64 %t351)
  %t353 = call i64 @up_bytes_from_str(ptr %t352)
  call void @up_mark_shared(i64 %t353)
  call void @up_promote(i64 %t353, i32 %t1)
  store i64 %t353, ptr %t354
  %t355 = call i64 @up_bytebuf_new(i64 4096)
  store i64 %t355, ptr %t356
  store i64 67108864, ptr %t357
  store i1 false, ptr %t358
  %t359 = load i1, ptr %t10
  %t360 = xor i1 %t359, true
  br i1 %t360, label %then_104, label %else_105
then_104:
  %t361 = call i32 @up_scope_enter()
  %t362 = load i64, ptr %t204
  %t363 = load i64, ptr %t354
  %t364 = call i64 @up_net_write_bytes_fd(i64 %t362, i64 %t363)
  store i64 %t364, ptr %t365
  %t366 = load i64, ptr %t365
  %t367 = load i64, ptr %t354
  %t368 = call i64 @up_bytes_len(i64 %t367)
  %t369 = icmp slt i64 %t366, %t368
  br i1 %t369, label %then_107, label %endif_109
then_107:
  %t370 = call i32 @up_scope_enter()
  %t371 = load i64, ptr %t204
  %t372 = call i64 @up_net_close_fd(i64 %t371)
  %t373 = call i64 @up_bytes_alloc(i64 0)
  %t374 = call i64 @up_http_res_make(i64 0, i64 %t373, ptr @.us_rt_http_core.57)
  %t375 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t374, i32 %t375)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t374
endif_109:
  br label %wcond_110
wcond_110:
  br i1 true, label %wbody_111, label %wend_112
wbody_111:
  %t376 = call i32 @up_scope_enter()
  %t377 = load i64, ptr %t204
  %t378 = call i64 @up_net_read_bytes_fd(i64 %t377, i64 16384)
  call void @up_mark_shared(i64 %t378)
  call void @up_promote(i64 %t378, i32 %t376)
  store i64 %t378, ptr %t379
  %t380 = load i64, ptr %t379
  %t381 = call i64 @up_bytes_len(i64 %t380)
  %t382 = icmp sle i64 %t381, 0
  br i1 %t382, label %then_113, label %endif_115
then_113:
  call void @up_scope_exit(i32 %t376)
  br label %wend_112
endif_115:
  %t383 = load i64, ptr %t356
  %t384 = call i64 @up_bytebuf_len(i64 %t383)
  %t385 = load i64, ptr %t379
  %t386 = call i64 @up_bytes_len(i64 %t385)
  %t387 = add i64 %t384, %t386
  %t388 = load i64, ptr %t357
  %t389 = icmp sgt i64 %t387, %t388
  br i1 %t389, label %then_116, label %endif_118
then_116:
  store i1 true, ptr %t358
  call void @up_scope_exit(i32 %t376)
  br label %wend_112
endif_118:
  %t390 = load i64, ptr %t356
  %t391 = load i64, ptr %t379
  %t392 = call i64 @up_bytebuf_push_bytes(i64 %t390, i64 %t391)
  call void @up_scope_exit(i32 %t376)
  br label %wcond_110
wend_112:
  %t393 = load i64, ptr %t204
  %t394 = call i64 @up_net_close_fd(i64 %t393)
  call void @up_scope_exit(i32 %t361)
  br label %endif_106
else_105:
  %t395 = call i32 @up_scope_enter()
  %t396 = call i64 @up_rt_http_core_rtHttpOpenSsl()
  store i64 %t396, ptr %t397
  %t398 = load i64, ptr %t397
  %t399 = call i1 @up_dynlib_is_valid(i64 %t398)
  %t400 = xor i1 %t399, true
  br i1 %t400, label %then_119, label %endif_121
then_119:
  %t401 = call i32 @up_scope_enter()
  %t402 = load i64, ptr %t204
  %t403 = call i64 @up_net_close_fd(i64 %t402)
  %t404 = call i64 @up_bytes_alloc(i64 0)
  %t405 = call i64 @up_http_res_make(i64 0, i64 %t404, ptr @.us_rt_http_core.58)
  %t406 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t405, i32 %t406)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t405
endif_121:
  %t407 = load i64, ptr %t397
  %t408 = call i64 @up_dynlib_sym(i64 %t407, ptr @.us_rt_http_core.59)
  store i64 %t408, ptr %t409
  %t410 = load i64, ptr %t397
  %t411 = call i64 @up_dynlib_sym(i64 %t410, ptr @.us_rt_http_core.60)
  store i64 %t411, ptr %t412
  %t413 = load i64, ptr %t397
  %t414 = call i64 @up_dynlib_sym(i64 %t413, ptr @.us_rt_http_core.61)
  store i64 %t414, ptr %t415
  %t416 = load i64, ptr %t397
  %t417 = call i64 @up_dynlib_sym(i64 %t416, ptr @.us_rt_http_core.62)
  store i64 %t417, ptr %t418
  %t419 = load i64, ptr %t397
  %t420 = call i64 @up_dynlib_sym(i64 %t419, ptr @.us_rt_http_core.63)
  store i64 %t420, ptr %t421
  %t422 = load i64, ptr %t397
  %t423 = call i64 @up_dynlib_sym(i64 %t422, ptr @.us_rt_http_core.64)
  store i64 %t423, ptr %t424
  %t425 = load i64, ptr %t397
  %t426 = call i64 @up_dynlib_sym(i64 %t425, ptr @.us_rt_http_core.65)
  store i64 %t426, ptr %t427
  %t428 = load i64, ptr %t397
  %t429 = call i64 @up_dynlib_sym(i64 %t428, ptr @.us_rt_http_core.66)
  store i64 %t429, ptr %t430
  %t431 = load i64, ptr %t397
  %t432 = call i64 @up_dynlib_sym(i64 %t431, ptr @.us_rt_http_core.67)
  store i64 %t432, ptr %t433
  %t434 = load i64, ptr %t397
  %t435 = call i64 @up_dynlib_sym(i64 %t434, ptr @.us_rt_http_core.68)
  store i64 %t435, ptr %t436
  %t437 = load i64, ptr %t397
  %t438 = call i64 @up_dynlib_sym(i64 %t437, ptr @.us_rt_http_core.69)
  store i64 %t438, ptr %t439
  %t440 = load i64, ptr %t397
  %t441 = call i64 @up_dynlib_sym(i64 %t440, ptr @.us_rt_http_core.70)
  store i64 %t441, ptr %t442
  %t443 = load i64, ptr %t397
  %t444 = call i64 @up_dynlib_sym(i64 %t443, ptr @.us_rt_http_core.71)
  store i64 %t444, ptr %t445
  %t446 = load i64, ptr %t397
  %t447 = call i64 @up_dynlib_sym(i64 %t446, ptr @.us_rt_http_core.72)
  store i64 %t447, ptr %t448
  %t449 = load i64, ptr %t397
  %t450 = call i64 @up_dynlib_sym(i64 %t449, ptr @.us_rt_http_core.73)
  store i64 %t450, ptr %t451
  %t452 = load i64, ptr %t397
  %t453 = call i64 @up_dynlib_sym(i64 %t452, ptr @.us_rt_http_core.74)
  store i64 %t453, ptr %t454
  %t455 = load i64, ptr %t397
  %t456 = call i64 @up_dynlib_sym(i64 %t455, ptr @.us_rt_http_core.75)
  store i64 %t456, ptr %t457
  %t458 = load i64, ptr %t397
  %t459 = call i64 @up_dynlib_sym(i64 %t458, ptr @.us_rt_http_core.76)
  store i64 %t459, ptr %t460
  %t461 = load i64, ptr %t397
  %t462 = call i64 @up_dynlib_sym(i64 %t461, ptr @.us_rt_http_core.77)
  store i64 %t462, ptr %t463
  %t464 = load i64, ptr %t397
  %t465 = call i64 @up_dynlib_sym(i64 %t464, ptr @.us_rt_http_core.78)
  store i64 %t465, ptr %t466
  %t467 = load i64, ptr %t397
  %t468 = call i64 @up_dynlib_sym(i64 %t467, ptr @.us_rt_http_core.79)
  store i64 %t468, ptr %t469
  %t470 = load i64, ptr %t397
  %t471 = call i64 @up_dynlib_sym(i64 %t470, ptr @.us_rt_http_core.80)
  store i64 %t471, ptr %t472
  %t483 = load i64, ptr %t409
  %t484 = icmp eq i64 %t483, 0
  store i1 %t484, ptr %t482
  br i1 %t484, label %send_123, label %srhs_122
srhs_122:
  %t485 = load i64, ptr %t412
  %t486 = icmp eq i64 %t485, 0
  store i1 %t486, ptr %t482
  br label %send_123
send_123:
  %t487 = load i1, ptr %t482
  store i1 %t487, ptr %t481
  br i1 %t487, label %send_125, label %srhs_124
srhs_124:
  %t488 = load i64, ptr %t418
  %t489 = icmp eq i64 %t488, 0
  store i1 %t489, ptr %t481
  br label %send_125
send_125:
  %t490 = load i1, ptr %t481
  store i1 %t490, ptr %t480
  br i1 %t490, label %send_127, label %srhs_126
srhs_126:
  %t491 = load i64, ptr %t436
  %t492 = icmp eq i64 %t491, 0
  store i1 %t492, ptr %t480
  br label %send_127
send_127:
  %t493 = load i1, ptr %t480
  store i1 %t493, ptr %t479
  br i1 %t493, label %send_129, label %srhs_128
srhs_128:
  %t494 = load i64, ptr %t439
  %t495 = icmp eq i64 %t494, 0
  store i1 %t495, ptr %t479
  br label %send_129
send_129:
  %t496 = load i1, ptr %t479
  store i1 %t496, ptr %t478
  br i1 %t496, label %send_131, label %srhs_130
srhs_130:
  %t497 = load i64, ptr %t445
  %t498 = icmp eq i64 %t497, 0
  store i1 %t498, ptr %t478
  br label %send_131
send_131:
  %t499 = load i1, ptr %t478
  store i1 %t499, ptr %t477
  br i1 %t499, label %send_133, label %srhs_132
srhs_132:
  %t500 = load i64, ptr %t448
  %t501 = icmp eq i64 %t500, 0
  store i1 %t501, ptr %t477
  br label %send_133
send_133:
  %t502 = load i1, ptr %t477
  store i1 %t502, ptr %t476
  br i1 %t502, label %send_135, label %srhs_134
srhs_134:
  %t503 = load i64, ptr %t457
  %t504 = icmp eq i64 %t503, 0
  store i1 %t504, ptr %t476
  br label %send_135
send_135:
  %t505 = load i1, ptr %t476
  store i1 %t505, ptr %t475
  br i1 %t505, label %send_137, label %srhs_136
srhs_136:
  %t506 = load i64, ptr %t463
  %t507 = icmp eq i64 %t506, 0
  store i1 %t507, ptr %t475
  br label %send_137
send_137:
  %t508 = load i1, ptr %t475
  store i1 %t508, ptr %t474
  br i1 %t508, label %send_139, label %srhs_138
srhs_138:
  %t509 = load i64, ptr %t466
  %t510 = icmp eq i64 %t509, 0
  store i1 %t510, ptr %t474
  br label %send_139
send_139:
  %t511 = load i1, ptr %t474
  store i1 %t511, ptr %t473
  br i1 %t511, label %send_141, label %srhs_140
srhs_140:
  %t512 = load i64, ptr %t469
  %t513 = icmp eq i64 %t512, 0
  store i1 %t513, ptr %t473
  br label %send_141
send_141:
  %t514 = load i1, ptr %t473
  br i1 %t514, label %then_142, label %endif_144
then_142:
  %t515 = call i32 @up_scope_enter()
  %t516 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t516)
  %t517 = load i64, ptr %t204
  %t518 = call i64 @up_net_close_fd(i64 %t517)
  %t519 = call i64 @up_bytes_alloc(i64 0)
  %t520 = call i64 @up_http_res_make(i64 0, i64 %t519, ptr @.us_rt_http_core.81)
  %t521 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t520, i32 %t521)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t520
endif_144:
  %t522 = load i64, ptr %t397
  %t523 = load i64, ptr %t409
  %t524 = call i64 @up_dynlib_call0(i64 %t522, i64 %t523)
  store i64 %t524, ptr %t525
  %t526 = load i64, ptr %t397
  %t527 = load i64, ptr %t412
  %t528 = load i64, ptr %t525
  %t529 = call i64 @up_dynlib_call1(i64 %t526, i64 %t527, i64 %t528)
  store i64 %t529, ptr %t530
  %t531 = load i64, ptr %t530
  %t532 = icmp eq i64 %t531, 0
  br i1 %t532, label %then_145, label %endif_147
then_145:
  %t533 = call i32 @up_scope_enter()
  %t534 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t534)
  %t535 = load i64, ptr %t204
  %t536 = call i64 @up_net_close_fd(i64 %t535)
  %t537 = call i64 @up_bytes_alloc(i64 0)
  %t538 = call i64 @up_http_res_make(i64 0, i64 %t537, ptr @.us_rt_http_core.82)
  %t539 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t538, i32 %t539)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t538
endif_147:
  store i1 false, ptr %t540
  %t541 = load ptr, ptr %t7
  %t543 = call i32 @up_str_cmp(ptr %t541, ptr @.us_rt_http_core.83)
  %t542 = icmp ne i32 %t543, 0
  br i1 %t542, label %then_148, label %else_149
then_148:
  %t544 = load i64, ptr %t421
  %t545 = icmp ne i64 %t544, 0
  br i1 %t545, label %then_151, label %endif_153
then_151:
  %t546 = load i64, ptr %t397
  %t547 = load i64, ptr %t421
  %t548 = load i64, ptr %t530
  %t549 = load ptr, ptr %t7
  %t550 = ptrtoint ptr %t549 to i64
  %t551 = call i64 @up_dynlib_call3(i64 %t546, i64 %t547, i64 %t548, i64 %t550, i64 0)
  %t552 = call i64 @up_rt_http_core_rtSextI32(i64 %t551)
  %t553 = icmp eq i64 %t552, 1
  store i1 %t553, ptr %t540
  br label %endif_153
endif_153:
  br label %endif_150
else_149:
  %t554 = load i64, ptr %t397
  %t555 = load i64, ptr %t418
  %t556 = load i64, ptr %t530
  %t557 = call i64 @up_dynlib_call1(i64 %t554, i64 %t555, i64 %t556)
  %t558 = call i64 @up_rt_http_core_rtSextI32(i64 %t557)
  %t559 = icmp eq i64 %t558, 1
  store i1 %t559, ptr %t540
  br label %endif_150
endif_150:
  %t560 = load i1, ptr %t540
  %t561 = xor i1 %t560, true
  br i1 %t561, label %then_154, label %endif_156
then_154:
  %t562 = call i32 @up_scope_enter()
  %t563 = load i64, ptr %t415
  %t564 = icmp ne i64 %t563, 0
  br i1 %t564, label %then_157, label %endif_159
then_157:
  %t565 = load i64, ptr %t397
  %t566 = load i64, ptr %t415
  %t567 = load i64, ptr %t530
  %t568 = call i64 @up_dynlib_call1(i64 %t565, i64 %t566, i64 %t567)
  br label %endif_159
endif_159:
  %t569 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t569)
  %t570 = load i64, ptr %t204
  %t571 = call i64 @up_net_close_fd(i64 %t570)
  %t572 = call i64 @up_bytes_alloc(i64 0)
  %t573 = call i64 @up_http_res_make(i64 0, i64 %t572, ptr @.us_rt_http_core.84)
  %t574 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t573, i32 %t574)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t573
endif_156:
  %t575 = load ptr, ptr %t8
  %t577 = call i32 @up_str_cmp(ptr %t575, ptr @.us_rt_http_core.85)
  %t576 = icmp ne i32 %t577, 0
  br i1 %t576, label %then_160, label %endif_162
then_160:
  store i1 false, ptr %t578
  %t579 = load i64, ptr %t424
  %t580 = icmp ne i64 %t579, 0
  br i1 %t580, label %then_163, label %else_164
then_163:
  %t581 = load i64, ptr %t397
  %t582 = load i64, ptr %t424
  %t583 = load i64, ptr %t530
  %t584 = load ptr, ptr %t8
  %t585 = ptrtoint ptr %t584 to i64
  %t586 = call i64 @up_dynlib_call2(i64 %t581, i64 %t582, i64 %t583, i64 %t585)
  %t587 = call i64 @up_rt_http_core_rtSextI32(i64 %t586)
  %t588 = icmp eq i64 %t587, 1
  store i1 %t588, ptr %t578
  br label %endif_165
else_164:
  %t589 = load i64, ptr %t427
  %t590 = icmp ne i64 %t589, 0
  br i1 %t590, label %then_166, label %endif_168
then_166:
  %t591 = load i64, ptr %t397
  %t592 = load i64, ptr %t427
  %t593 = load i64, ptr %t530
  %t594 = load ptr, ptr %t8
  %t595 = ptrtoint ptr %t594 to i64
  %t596 = call i64 @up_dynlib_call3(i64 %t591, i64 %t592, i64 %t593, i64 %t595, i64 1)
  %t597 = call i64 @up_rt_http_core_rtSextI32(i64 %t596)
  %t598 = icmp eq i64 %t597, 1
  store i1 %t598, ptr %t578
  br label %endif_168
endif_168:
  br label %endif_165
endif_165:
  %t599 = load i1, ptr %t578
  %t600 = xor i1 %t599, true
  br i1 %t600, label %then_169, label %endif_171
then_169:
  %t601 = call i32 @up_scope_enter()
  %t602 = load i64, ptr %t415
  %t603 = icmp ne i64 %t602, 0
  br i1 %t603, label %then_172, label %endif_174
then_172:
  %t604 = load i64, ptr %t397
  %t605 = load i64, ptr %t415
  %t606 = load i64, ptr %t530
  %t607 = call i64 @up_dynlib_call1(i64 %t604, i64 %t605, i64 %t606)
  br label %endif_174
endif_174:
  %t608 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t608)
  %t609 = load i64, ptr %t204
  %t610 = call i64 @up_net_close_fd(i64 %t609)
  %t611 = call i64 @up_bytes_alloc(i64 0)
  %t612 = call i64 @up_http_res_make(i64 0, i64 %t611, ptr @.us_rt_http_core.86)
  %t613 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t612, i32 %t613)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t612
endif_171:
  br label %endif_162
endif_162:
  %t614 = load ptr, ptr %t9
  %t616 = call i32 @up_str_cmp(ptr %t614, ptr @.us_rt_http_core.87)
  %t615 = icmp ne i32 %t616, 0
  br i1 %t615, label %then_175, label %endif_177
then_175:
  store i1 false, ptr %t617
  %t618 = load i64, ptr %t430
  %t619 = icmp ne i64 %t618, 0
  br i1 %t619, label %then_178, label %endif_180
then_178:
  %t620 = load i64, ptr %t397
  %t621 = load i64, ptr %t430
  %t622 = load i64, ptr %t530
  %t623 = load ptr, ptr %t9
  %t624 = ptrtoint ptr %t623 to i64
  %t625 = call i64 @up_dynlib_call3(i64 %t620, i64 %t621, i64 %t622, i64 %t624, i64 1)
  %t626 = call i64 @up_rt_http_core_rtSextI32(i64 %t625)
  %t627 = icmp eq i64 %t626, 1
  store i1 %t627, ptr %t617
  br label %endif_180
endif_180:
  %t628 = load i1, ptr %t617
  %t629 = xor i1 %t628, true
  br i1 %t629, label %then_181, label %endif_183
then_181:
  %t630 = call i32 @up_scope_enter()
  %t631 = load i64, ptr %t415
  %t632 = icmp ne i64 %t631, 0
  br i1 %t632, label %then_184, label %endif_186
then_184:
  %t633 = load i64, ptr %t397
  %t634 = load i64, ptr %t415
  %t635 = load i64, ptr %t530
  %t636 = call i64 @up_dynlib_call1(i64 %t633, i64 %t634, i64 %t635)
  br label %endif_186
endif_186:
  %t637 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t637)
  %t638 = load i64, ptr %t204
  %t639 = call i64 @up_net_close_fd(i64 %t638)
  %t640 = call i64 @up_bytes_alloc(i64 0)
  %t641 = call i64 @up_http_res_make(i64 0, i64 %t640, ptr @.us_rt_http_core.88)
  %t642 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t641, i32 %t642)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t641
endif_183:
  %t644 = load ptr, ptr %t8
  %t646 = call i32 @up_str_cmp(ptr %t644, ptr @.us_rt_http_core.89)
  %t645 = icmp ne i32 %t646, 0
  store i1 %t645, ptr %t643
  br i1 %t645, label %srhs_187, label %send_188
srhs_187:
  %t647 = load i64, ptr %t433
  %t648 = icmp ne i64 %t647, 0
  store i1 %t648, ptr %t643
  br label %send_188
send_188:
  %t649 = load i1, ptr %t643
  br i1 %t649, label %then_189, label %endif_191
then_189:
  %t650 = load i64, ptr %t397
  %t651 = load i64, ptr %t433
  %t652 = load i64, ptr %t530
  %t653 = call i64 @up_dynlib_call1(i64 %t650, i64 %t651, i64 %t652)
  %t654 = call i64 @up_rt_http_core_rtSextI32(i64 %t653)
  %t655 = icmp ne i64 %t654, 1
  br i1 %t655, label %then_192, label %endif_194
then_192:
  %t656 = call i32 @up_scope_enter()
  %t657 = load i64, ptr %t415
  %t658 = icmp ne i64 %t657, 0
  br i1 %t658, label %then_195, label %endif_197
then_195:
  %t659 = load i64, ptr %t397
  %t660 = load i64, ptr %t415
  %t661 = load i64, ptr %t530
  %t662 = call i64 @up_dynlib_call1(i64 %t659, i64 %t660, i64 %t661)
  br label %endif_197
endif_197:
  %t663 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t663)
  %t664 = load i64, ptr %t204
  %t665 = call i64 @up_net_close_fd(i64 %t664)
  %t666 = call i64 @up_bytes_alloc(i64 0)
  %t667 = call i64 @up_http_res_make(i64 0, i64 %t666, ptr @.us_rt_http_core.90)
  %t668 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t667, i32 %t668)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t667
endif_194:
  br label %endif_191
endif_191:
  br label %endif_177
endif_177:
  %t669 = load i64, ptr %t397
  %t670 = load i64, ptr %t436
  %t671 = load i64, ptr %t530
  %t672 = call i64 @up_dynlib_call3(i64 %t669, i64 %t670, i64 %t671, i64 1, i64 0)
  %t673 = load i64, ptr %t397
  %t674 = load i64, ptr %t439
  %t675 = load i64, ptr %t530
  %t676 = call i64 @up_dynlib_call1(i64 %t673, i64 %t674, i64 %t675)
  store i64 %t676, ptr %t677
  %t678 = load i64, ptr %t677
  %t679 = icmp eq i64 %t678, 0
  br i1 %t679, label %then_198, label %endif_200
then_198:
  %t680 = call i32 @up_scope_enter()
  %t681 = load i64, ptr %t415
  %t682 = icmp ne i64 %t681, 0
  br i1 %t682, label %then_201, label %endif_203
then_201:
  %t683 = load i64, ptr %t397
  %t684 = load i64, ptr %t415
  %t685 = load i64, ptr %t530
  %t686 = call i64 @up_dynlib_call1(i64 %t683, i64 %t684, i64 %t685)
  br label %endif_203
endif_203:
  %t687 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t687)
  %t688 = load i64, ptr %t204
  %t689 = call i64 @up_net_close_fd(i64 %t688)
  %t690 = call i64 @up_bytes_alloc(i64 0)
  %t691 = call i64 @up_http_res_make(i64 0, i64 %t690, ptr @.us_rt_http_core.91)
  %t692 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t691, i32 %t692)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t691
endif_200:
  %t693 = load i64, ptr %t397
  %t694 = load i64, ptr %t445
  %t695 = load i64, ptr %t677
  %t696 = load i64, ptr %t204
  %t697 = call i64 @up_dynlib_call2(i64 %t693, i64 %t694, i64 %t695, i64 %t696)
  %t698 = load ptr, ptr %t105
  %t699 = ptrtoint ptr %t698 to i64
  store i64 %t699, ptr %t700
  %t701 = load ptr, ptr %t105
  %t702 = call i1 @up_str_contains(ptr %t701, ptr @.us_rt_http_core.92)
  store i1 %t702, ptr %t703
  %t705 = load i1, ptr %t703
  %t706 = xor i1 %t705, true
  store i1 %t706, ptr %t704
  br i1 %t706, label %srhs_204, label %send_205
srhs_204:
  %t707 = load ptr, ptr %t105
  %t708 = call i64 @up_str_len(ptr %t707)
  %t709 = icmp sgt i64 %t708, 0
  store i1 %t709, ptr %t704
  br label %send_205
send_205:
  %t710 = load i1, ptr %t704
  br i1 %t710, label %then_206, label %endif_208
then_206:
  store i1 true, ptr %t711
  store i64 0, ptr %t712
  %t713 = load ptr, ptr %t105
  %t714 = call i64 @up_str_len(ptr %t713)
  store i64 0, ptr %t715
  br label %fcond_209
fcond_209:
  %t717 = load i64, ptr %t715
  %t718 = icmp slt i64 %t717, %t714
  br i1 %t718, label %fbody_210, label %fend_212
fbody_210:
  store i64 %t717, ptr %t716
  %t719 = load ptr, ptr %t105
  %t720 = load i64, ptr %t716
  %t721 = call i64 @up_str_byte_at_i64(ptr %t719, i64 %t720)
  store i64 %t721, ptr %t722
  %t723 = load i64, ptr %t722
  %t724 = icmp eq i64 %t723, 46
  br i1 %t724, label %then_213, label %else_214
then_213:
  %t725 = load i64, ptr %t712
  %t726 = add i64 %t725, 1
  store i64 %t726, ptr %t712
  br label %endif_215
else_214:
  %t728 = load i64, ptr %t722
  %t729 = icmp slt i64 %t728, 48
  store i1 %t729, ptr %t727
  br i1 %t729, label %send_217, label %srhs_216
srhs_216:
  %t730 = load i64, ptr %t722
  %t731 = icmp sgt i64 %t730, 57
  store i1 %t731, ptr %t727
  br label %send_217
send_217:
  %t732 = load i1, ptr %t727
  br i1 %t732, label %then_218, label %endif_220
then_218:
  store i1 false, ptr %t711
  br label %fend_212
endif_220:
  br label %endif_215
endif_215:
  br label %fstep_211
fstep_211:
  %t733 = load i64, ptr %t715
  %t734 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t733, i64 1)
  %t735 = extractvalue {i64, i1} %t734, 0
  %t736 = extractvalue {i64, i1} %t734, 1
  store i64 %t735, ptr %t715
  br i1 %t736, label %fend_212, label %fcond_209
fend_212:
  %t738 = load i1, ptr %t711
  store i1 %t738, ptr %t737
  br i1 %t738, label %srhs_221, label %send_222
srhs_221:
  %t739 = load i64, ptr %t712
  %t740 = icmp eq i64 %t739, 3
  store i1 %t740, ptr %t737
  br label %send_222
send_222:
  %t741 = load i1, ptr %t737
  br i1 %t741, label %then_223, label %endif_225
then_223:
  store i1 true, ptr %t703
  br label %endif_225
endif_225:
  br label %endif_208
endif_208:
  %t743 = load i1, ptr %t703
  %t744 = xor i1 %t743, true
  store i1 %t744, ptr %t742
  br i1 %t744, label %srhs_226, label %send_227
srhs_226:
  %t745 = load i64, ptr %t460
  %t746 = icmp ne i64 %t745, 0
  store i1 %t746, ptr %t742
  br label %send_227
send_227:
  %t747 = load i1, ptr %t742
  br i1 %t747, label %then_228, label %endif_230
then_228:
  %t748 = load i64, ptr %t397
  %t749 = load i64, ptr %t460
  %t750 = load i64, ptr %t677
  %t751 = load i64, ptr %t700
  %t752 = call i64 @up_dynlib_call4(i64 %t748, i64 %t749, i64 %t750, i64 55, i64 0, i64 %t751)
  br label %endif_230
endif_230:
  store i1 false, ptr %t753
  %t756 = load i1, ptr %t703
  store i1 %t756, ptr %t755
  br i1 %t756, label %srhs_231, label %send_232
srhs_231:
  %t757 = load i64, ptr %t451
  %t758 = icmp ne i64 %t757, 0
  store i1 %t758, ptr %t755
  br label %send_232
send_232:
  %t759 = load i1, ptr %t755
  store i1 %t759, ptr %t754
  br i1 %t759, label %srhs_233, label %send_234
srhs_233:
  %t760 = load i64, ptr %t454
  %t761 = icmp ne i64 %t760, 0
  store i1 %t761, ptr %t754
  br label %send_234
send_234:
  %t762 = load i1, ptr %t754
  br i1 %t762, label %then_235, label %else_236
then_235:
  %t763 = load i64, ptr %t397
  %t764 = load i64, ptr %t451
  %t765 = load i64, ptr %t677
  %t766 = call i64 @up_dynlib_call1(i64 %t763, i64 %t764, i64 %t765)
  store i64 %t766, ptr %t767
  %t768 = load i64, ptr %t767
  %t769 = icmp ne i64 %t768, 0
  br i1 %t769, label %then_238, label %endif_240
then_238:
  %t770 = load i64, ptr %t397
  %t771 = load i64, ptr %t454
  %t772 = load i64, ptr %t767
  %t773 = load i64, ptr %t700
  %t774 = call i64 @up_dynlib_call2(i64 %t770, i64 %t771, i64 %t772, i64 %t773)
  %t775 = call i64 @up_rt_http_core_rtSextI32(i64 %t774)
  %t776 = icmp eq i64 %t775, 1
  store i1 %t776, ptr %t753
  br label %endif_240
endif_240:
  br label %endif_237
else_236:
  %t777 = load i64, ptr %t397
  %t778 = load i64, ptr %t448
  %t779 = load i64, ptr %t677
  %t780 = load i64, ptr %t700
  %t781 = call i64 @up_dynlib_call2(i64 %t777, i64 %t778, i64 %t779, i64 %t780)
  %t782 = call i64 @up_rt_http_core_rtSextI32(i64 %t781)
  %t783 = icmp eq i64 %t782, 1
  store i1 %t783, ptr %t753
  br label %endif_237
endif_237:
  store i64 0, ptr %t784
  %t785 = load i1, ptr %t753
  br i1 %t785, label %then_241, label %endif_243
then_241:
  %t786 = load i64, ptr %t397
  %t787 = load i64, ptr %t463
  %t788 = load i64, ptr %t677
  %t789 = call i64 @up_dynlib_call1(i64 %t786, i64 %t787, i64 %t788)
  %t790 = call i64 @up_rt_http_core_rtSextI32(i64 %t789)
  store i64 %t790, ptr %t784
  br label %endif_243
endif_243:
  %t793 = load i1, ptr %t753
  store i1 %t793, ptr %t792
  br i1 %t793, label %srhs_244, label %send_245
srhs_244:
  %t794 = load i64, ptr %t784
  %t795 = icmp eq i64 %t794, 1
  store i1 %t795, ptr %t792
  br label %send_245
send_245:
  %t796 = load i1, ptr %t792
  store i1 %t796, ptr %t791
  br i1 %t796, label %srhs_246, label %send_247
srhs_246:
  %t797 = load i64, ptr %t397
  %t798 = load i64, ptr %t457
  %t799 = load i64, ptr %t677
  %t800 = call i64 @up_dynlib_call1(i64 %t797, i64 %t798, i64 %t799)
  %t801 = call i64 @up_rt_http_core_rtSextI32(i64 %t800)
  %t802 = icmp eq i64 %t801, 0
  store i1 %t802, ptr %t791
  br label %send_247
send_247:
  %t803 = load i1, ptr %t791
  store i1 %t803, ptr %t804
  %t805 = load i1, ptr %t804
  br i1 %t805, label %then_248, label %endif_250
then_248:
  %t806 = call i32 @up_scope_enter()
  %t807 = load i64, ptr %t354
  %t808 = call i64 @up_c_bytes_ptr(i64 %t807)
  store i64 %t808, ptr %t809
  %t810 = load i64, ptr %t354
  %t811 = call i64 @up_bytes_len(i64 %t810)
  store i64 %t811, ptr %t812
  store i64 0, ptr %t813
  br label %wcond_251
wcond_251:
  %t814 = load i64, ptr %t813
  %t815 = load i64, ptr %t812
  %t816 = icmp slt i64 %t814, %t815
  br i1 %t816, label %wbody_252, label %wend_253
wbody_252:
  %t817 = load i64, ptr %t397
  %t818 = load i64, ptr %t466
  %t819 = load i64, ptr %t677
  %t820 = load i64, ptr %t809
  %t821 = load i64, ptr %t813
  %t822 = add i64 %t820, %t821
  %t823 = load i64, ptr %t812
  %t824 = load i64, ptr %t813
  %t825 = sub i64 %t823, %t824
  %t826 = call i64 @up_dynlib_call3(i64 %t817, i64 %t818, i64 %t819, i64 %t822, i64 %t825)
  %t827 = call i64 @up_rt_http_core_rtSextI32(i64 %t826)
  store i64 %t827, ptr %t828
  %t829 = load i64, ptr %t828
  %t830 = icmp sle i64 %t829, 0
  br i1 %t830, label %then_254, label %endif_256
then_254:
  br label %wend_253
endif_256:
  %t831 = load i64, ptr %t828
  %t832 = load i64, ptr %t813
  %t833 = add i64 %t832, %t831
  store i64 %t833, ptr %t813
  br label %wcond_251
wend_253:
  %t834 = call i64 @up_bytes_alloc(i64 16384)
  call void @up_mark_shared(i64 %t834)
  call void @up_promote(i64 %t834, i32 %t806)
  store i64 %t834, ptr %t835
  %t836 = load i64, ptr %t835
  %t837 = call i64 @up_c_bytes_ptr(i64 %t836)
  store i64 %t837, ptr %t838
  br label %wcond_257
wcond_257:
  br i1 true, label %wbody_258, label %wend_259
wbody_258:
  %t839 = load i64, ptr %t397
  %t840 = load i64, ptr %t469
  %t841 = load i64, ptr %t677
  %t842 = load i64, ptr %t838
  %t843 = call i64 @up_dynlib_call3(i64 %t839, i64 %t840, i64 %t841, i64 %t842, i64 16384)
  %t844 = call i64 @up_rt_http_core_rtSextI32(i64 %t843)
  store i64 %t844, ptr %t845
  %t846 = load i64, ptr %t845
  %t847 = icmp sle i64 %t846, 0
  br i1 %t847, label %then_260, label %endif_262
then_260:
  br label %wend_259
endif_262:
  %t848 = load i64, ptr %t356
  %t849 = call i64 @up_bytebuf_len(i64 %t848)
  %t850 = load i64, ptr %t845
  %t851 = add i64 %t849, %t850
  %t852 = load i64, ptr %t357
  %t853 = icmp sgt i64 %t851, %t852
  br i1 %t853, label %then_263, label %endif_265
then_263:
  store i1 true, ptr %t358
  br label %wend_259
endif_265:
  %t854 = load i64, ptr %t356
  %t855 = load i64, ptr %t835
  %t856 = load i64, ptr %t845
  call void @up_rt_http_core_rtHttpPushBytesRange(i64 %t854, i64 %t855, i64 0, i64 %t856)
  br label %wcond_257
wend_259:
  %t857 = load i64, ptr %t472
  %t858 = icmp ne i64 %t857, 0
  br i1 %t858, label %then_266, label %endif_268
then_266:
  %t859 = load i64, ptr %t397
  %t860 = load i64, ptr %t472
  %t861 = load i64, ptr %t677
  %t862 = call i64 @up_dynlib_call1(i64 %t859, i64 %t860, i64 %t861)
  br label %endif_268
endif_268:
  call void @up_scope_exit(i32 %t806)
  br label %endif_250
endif_250:
  %t863 = load i64, ptr %t442
  %t864 = icmp ne i64 %t863, 0
  br i1 %t864, label %then_269, label %endif_271
then_269:
  %t865 = load i64, ptr %t397
  %t866 = load i64, ptr %t442
  %t867 = load i64, ptr %t677
  %t868 = call i64 @up_dynlib_call1(i64 %t865, i64 %t866, i64 %t867)
  br label %endif_271
endif_271:
  %t869 = load i64, ptr %t415
  %t870 = icmp ne i64 %t869, 0
  br i1 %t870, label %then_272, label %endif_274
then_272:
  %t871 = load i64, ptr %t397
  %t872 = load i64, ptr %t415
  %t873 = load i64, ptr %t530
  %t874 = call i64 @up_dynlib_call1(i64 %t871, i64 %t872, i64 %t873)
  br label %endif_274
endif_274:
  %t875 = load i64, ptr %t397
  call void @up_dynlib_deinit(i64 %t875)
  %t876 = load i64, ptr %t204
  %t877 = call i64 @up_net_close_fd(i64 %t876)
  call void @up_scope_exit(i32 %t395)
  br label %endif_106
endif_106:
  %t878 = load i1, ptr %t358
  br i1 %t878, label %then_275, label %endif_277
then_275:
  %t879 = call i32 @up_scope_enter()
  %t880 = call i64 @up_bytes_alloc(i64 0)
  %t881 = call i64 @up_http_res_make(i64 0, i64 %t880, ptr @.us_rt_http_core.93)
  %t882 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t881, i32 %t882)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t881
endif_277:
  %t883 = load i64, ptr %t356
  %t884 = call i64 @up_bytebuf_to_bytes(i64 %t883)
  call void @up_mark_shared(i64 %t884)
  call void @up_promote(i64 %t884, i32 %t1)
  store i64 %t884, ptr %t885
  %t886 = load i64, ptr %t885
  %t887 = call i64 @up_rt_http_core_rtHttpFindHeaderEnd(i64 %t886)
  store i64 %t887, ptr %t888
  %t889 = load i64, ptr %t888
  %t890 = icmp slt i64 %t889, 0
  br i1 %t890, label %then_278, label %endif_280
then_278:
  %t891 = call i32 @up_scope_enter()
  %t892 = load i64, ptr %t885
  %t893 = call i64 @up_http_res_make(i64 0, i64 %t892, ptr @.us_rt_http_core.94)
  %t894 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t893, i32 %t894)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t893
endif_280:
  %t895 = load i64, ptr %t885
  %t896 = load i64, ptr %t888
  %t897 = call i64 @up_bytes_slice(i64 %t895, i64 0, i64 %t896)
  %t898 = call ptr @up_bytes_to_str(i64 %t897)
  store ptr %t898, ptr %t899
  store i64 0, ptr %t900
  %t901 = load ptr, ptr %t899
  %t902 = call i64 @up_str_index_of(ptr %t901, ptr @.us_rt_http_core.95)
  store i64 %t902, ptr %t903
  %t904 = load ptr, ptr %t899
  call void @up_str_mark_shared(ptr %t904)
  call void @up_str_promote(ptr %t904, i32 %t1)
  store ptr %t904, ptr %t905
  %t906 = load i64, ptr %t903
  %t907 = icmp sge i64 %t906, 0
  br i1 %t907, label %then_281, label %endif_283
then_281:
  %t908 = call i32 @up_scope_enter()
  %t909 = load ptr, ptr %t899
  %t910 = load i64, ptr %t903
  %t911 = call ptr @up_str_slice(ptr %t909, i64 0, i64 %t910)
  %t912 = call ptr @up_str_trim(ptr %t911)
  %t913 = load ptr, ptr %t905
  %t914 = call ptr @up_str_overwrite(ptr %t913, ptr %t912, i32 %t1, i1 0)
  store ptr %t914, ptr %t905
  call void @up_scope_exit(i32 %t908)
  br label %endif_283
endif_283:
  %t915 = load ptr, ptr %t905
  %t916 = call i1 @up_str_starts_with(ptr %t915, ptr @.us_rt_http_core.96)
  %t917 = xor i1 %t916, true
  br i1 %t917, label %then_284, label %endif_286
then_284:
  %t918 = call i32 @up_scope_enter()
  %t919 = load i64, ptr %t885
  %t920 = load ptr, ptr %t899
  %t921 = call i64 @up_http_res_make(i64 0, i64 %t919, ptr %t920)
  %t922 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t921, i32 %t922)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t921
endif_286:
  %t923 = load ptr, ptr %t905
  %t924 = call i64 @up_str_index_of(ptr %t923, ptr @.us_rt_http_core.97)
  store i64 %t924, ptr %t925
  %t926 = load i64, ptr %t925
  %t927 = icmp sge i64 %t926, 0
  br i1 %t927, label %then_287, label %endif_289
then_287:
  %t928 = call i32 @up_scope_enter()
  %t929 = load ptr, ptr %t905
  %t930 = load i64, ptr %t925
  %t931 = add i64 %t930, 1
  %t932 = load ptr, ptr %t905
  %t933 = call i64 @up_str_len(ptr %t932)
  %t934 = call ptr @up_str_slice(ptr %t929, i64 %t931, i64 %t933)
  %t935 = call ptr @up_str_trim(ptr %t934)
  call void @up_str_promote(ptr %t935, i32 %t928)
  store ptr %t935, ptr %t936
  %t937 = load ptr, ptr %t936
  %t938 = call i64 @up_str_index_of(ptr %t937, ptr @.us_rt_http_core.98)
  store i64 %t938, ptr %t939
  %t940 = load ptr, ptr %t936
  call void @up_str_mark_shared(ptr %t940)
  call void @up_str_promote(ptr %t940, i32 %t928)
  store ptr %t940, ptr %t941
  %t942 = load i64, ptr %t939
  %t943 = icmp sgt i64 %t942, 0
  br i1 %t943, label %then_290, label %endif_292
then_290:
  %t944 = call i32 @up_scope_enter()
  %t945 = load ptr, ptr %t936
  %t946 = load i64, ptr %t939
  %t947 = call ptr @up_str_slice(ptr %t945, i64 0, i64 %t946)
  %t948 = load ptr, ptr %t941
  %t949 = call ptr @up_str_overwrite(ptr %t948, ptr %t947, i32 %t928, i1 0)
  store ptr %t949, ptr %t941
  call void @up_scope_exit(i32 %t944)
  br label %endif_292
endif_292:
  %t956 = load ptr, ptr %t941
  %t957 = call i64 @up_str_len(ptr %t956)
  %t958 = icmp eq i64 %t957, 3
  store i1 %t958, ptr %t955
  br i1 %t958, label %srhs_293, label %send_294
srhs_293:
  %t959 = load ptr, ptr %t941
  %t960 = call i64 @up_str_byte_at_i64(ptr %t959, i64 0)
  %t961 = icmp sge i64 %t960, 49
  store i1 %t961, ptr %t955
  br label %send_294
send_294:
  %t962 = load i1, ptr %t955
  store i1 %t962, ptr %t954
  br i1 %t962, label %srhs_295, label %send_296
srhs_295:
  %t963 = load ptr, ptr %t941
  %t964 = call i64 @up_str_byte_at_i64(ptr %t963, i64 0)
  %t965 = icmp sle i64 %t964, 53
  store i1 %t965, ptr %t954
  br label %send_296
send_296:
  %t966 = load i1, ptr %t954
  store i1 %t966, ptr %t953
  br i1 %t966, label %srhs_297, label %send_298
srhs_297:
  %t967 = load ptr, ptr %t941
  %t968 = call i64 @up_str_byte_at_i64(ptr %t967, i64 1)
  %t969 = icmp sge i64 %t968, 48
  store i1 %t969, ptr %t953
  br label %send_298
send_298:
  %t970 = load i1, ptr %t953
  store i1 %t970, ptr %t952
  br i1 %t970, label %srhs_299, label %send_300
srhs_299:
  %t971 = load ptr, ptr %t941
  %t972 = call i64 @up_str_byte_at_i64(ptr %t971, i64 1)
  %t973 = icmp sle i64 %t972, 57
  store i1 %t973, ptr %t952
  br label %send_300
send_300:
  %t974 = load i1, ptr %t952
  store i1 %t974, ptr %t951
  br i1 %t974, label %srhs_301, label %send_302
srhs_301:
  %t975 = load ptr, ptr %t941
  %t976 = call i64 @up_str_byte_at_i64(ptr %t975, i64 2)
  %t977 = icmp sge i64 %t976, 48
  store i1 %t977, ptr %t951
  br label %send_302
send_302:
  %t978 = load i1, ptr %t951
  store i1 %t978, ptr %t950
  br i1 %t978, label %srhs_303, label %send_304
srhs_303:
  %t979 = load ptr, ptr %t941
  %t980 = call i64 @up_str_byte_at_i64(ptr %t979, i64 2)
  %t981 = icmp sle i64 %t980, 57
  store i1 %t981, ptr %t950
  br label %send_304
send_304:
  %t982 = load i1, ptr %t950
  br i1 %t982, label %then_305, label %endif_307
then_305:
  %t983 = load ptr, ptr %t941
  %t984 = call i64 @up_str_to_int(ptr %t983)
  store i64 %t984, ptr %t900
  br label %endif_307
endif_307:
  call void @up_scope_exit(i32 %t928)
  br label %endif_289
endif_289:
  %t986 = load i64, ptr %t900
  %t987 = icmp slt i64 %t986, 100
  store i1 %t987, ptr %t985
  br i1 %t987, label %send_309, label %srhs_308
srhs_308:
  %t988 = load i64, ptr %t900
  %t989 = icmp sgt i64 %t988, 599
  store i1 %t989, ptr %t985
  br label %send_309
send_309:
  %t990 = load i1, ptr %t985
  br i1 %t990, label %then_310, label %endif_312
then_310:
  %t991 = call i32 @up_scope_enter()
  %t992 = load i64, ptr %t885
  %t993 = load ptr, ptr %t899
  %t994 = call i64 @up_http_res_make(i64 0, i64 %t992, ptr %t993)
  %t995 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t994, i32 %t995)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t994
endif_312:
  %t996 = load i64, ptr %t885
  %t997 = load i64, ptr %t888
  %t998 = add i64 %t997, 4
  %t999 = load i64, ptr %t885
  %t1000 = call i64 @up_bytes_len(i64 %t999)
  %t1001 = call i64 @up_bytes_slice(i64 %t996, i64 %t998, i64 %t1000)
  store i64 %t1001, ptr %t1002
  store i1 false, ptr %t1003
  %t1004 = load ptr, ptr %t899
  %t1005 = call i64 @up_str_split(ptr %t1004, ptr @.us_rt_http_core.99)
  store i64 %t1005, ptr %t1006
  %t1007 = load i64, ptr %t1006
  %t1008 = call i64 @up_list_len(i64 %t1007, i32 472, i32 1)
  store i64 0, ptr %t1009
  br label %fcond_313
fcond_313:
  %t1011 = load i64, ptr %t1009
  %t1012 = icmp slt i64 %t1011, %t1008
  br i1 %t1012, label %fbody_314, label %fend_316
fbody_314:
  store i64 %t1011, ptr %t1010
  %t1013 = call i32 @up_scope_enter()
  %t1014 = load i64, ptr %t1006
  %t1015 = load i64, ptr %t1010
  %t1016 = call ptr @up_list_elem_ptr_8(i64 %t1014, i64 %t1015, i32 473, i32 1)
  %t1017 = load i64, ptr %t1016, !tbaa !20
  %t1018 = inttoptr i64 %t1017 to ptr
  %t1019 = call ptr @up_str_trim(ptr %t1018)
  %t1020 = call ptr @up_str_to_lower(ptr %t1019)
  call void @up_str_promote(ptr %t1020, i32 %t1013)
  store ptr %t1020, ptr %t1021
  %t1023 = load ptr, ptr %t1021
  %t1024 = call i1 @up_str_starts_with(ptr %t1023, ptr @.us_rt_http_core.100)
  store i1 %t1024, ptr %t1022
  br i1 %t1024, label %srhs_317, label %send_318
srhs_317:
  %t1025 = load ptr, ptr %t1021
  %t1026 = call i1 @up_str_contains(ptr %t1025, ptr @.us_rt_http_core.101)
  store i1 %t1026, ptr %t1022
  br label %send_318
send_318:
  %t1027 = load i1, ptr %t1022
  br i1 %t1027, label %then_319, label %endif_321
then_319:
  store i1 true, ptr %t1003
  call void @up_scope_exit(i32 %t1013)
  br label %fend_316
endif_321:
  call void @up_scope_exit(i32 %t1013)
  br label %fstep_315
fstep_315:
  %t1028 = load i64, ptr %t1009
  %t1029 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t1028, i64 1)
  %t1030 = extractvalue {i64, i1} %t1029, 0
  %t1031 = extractvalue {i64, i1} %t1029, 1
  store i64 %t1030, ptr %t1009
  br i1 %t1031, label %fend_316, label %fcond_313
fend_316:
  %t1032 = load i1, ptr %t1003
  br i1 %t1032, label %then_322, label %endif_324
then_322:
  %t1033 = call i32 @up_scope_enter()
  %t1034 = load i64, ptr %t1002
  %t1035 = call i64 @up_rt_http_core_rtHttpDecodeChunked(i64 %t1034)
  call void @up_mark_shared(i64 %t1035)
  %t1036 = load i64, ptr %t1002
  call void @up_overwrite(i64 %t1036, i64 %t1035, i32 %t1)
  store i64 %t1035, ptr %t1002
  call void @up_scope_exit(i32 %t1033)
  br label %endif_324
endif_324:
  %t1037 = load i64, ptr %t900
  %t1038 = load i64, ptr %t1002
  %t1039 = load ptr, ptr %t899
  %t1040 = call i64 @up_http_res_make(i64 %t1037, i64 %t1038, ptr %t1039)
  %t1041 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t1040, i32 %t1041)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t1040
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
  %t4 = call i64 @up_str_index_of(ptr %t3, ptr @.us_rt_http_core.102)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp slt i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_http_core.103, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_http_core.103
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
  %t17 = call i64 @up_str_index_of(ptr %t16, ptr @.us_rt_http_core.104)
  store i64 %t17, ptr %t18
  %t19 = load ptr, ptr %t15
  %t20 = call i64 @up_str_index_of(ptr %t19, ptr @.us_rt_http_core.105)
  store i64 %t20, ptr %t21
  %t22 = load ptr, ptr %t15
  %t23 = call i64 @up_str_index_of(ptr %t22, ptr @.us_rt_http_core.106)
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

define internal i64 @up_http_request_once_tls(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4, ptr %p5, ptr %p6, ptr %p7) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  %t7 = alloca ptr
  %t8 = alloca ptr
  %t9 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  store ptr %p5, ptr %t7
  store ptr %p6, ptr %t8
  store ptr %p7, ptr %t9
  %t10 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t11 = load ptr, ptr %t3
  store ptr null, ptr %t3
  %t12 = load i64, ptr %t4
  %t13 = load ptr, ptr %t5
  store ptr null, ptr %t5
  %t14 = load i64, ptr %t6
  %t15 = load ptr, ptr %t7
  store ptr null, ptr %t7
  %t16 = load ptr, ptr %t8
  store ptr null, ptr %t8
  %t17 = load ptr, ptr %t9
  store ptr null, ptr %t9
  %t18 = call i64 @up_rt_http_core_rtHttpExchangeOnceTls(ptr %t10, ptr %t11, i64 %t12, ptr %t13, i64 %t14, ptr %t15, ptr %t16, ptr %t17)
  %t19 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t18, i32 %t19)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t18
}

define internal i64 @up_http_request_tls(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4, ptr %p5, ptr %p6, ptr %p7) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  %t7 = alloca ptr
  %t8 = alloca ptr
  %t9 = alloca ptr
  %t11 = alloca ptr
  %t13 = alloca ptr
  %t15 = alloca ptr
  %t17 = alloca i64
  %t19 = alloca ptr
  %t21 = alloca ptr
  %t22 = alloca i64
  %t23 = alloca i64
  %t36 = alloca i64
  %t39 = alloca i64
  %t40 = alloca i1
  %t41 = alloca i1
  %t42 = alloca i1
  %t43 = alloca i1
  %t44 = alloca i1
  %t65 = alloca ptr
  %t74 = alloca i1
  %t77 = alloca ptr
  %t80 = alloca ptr
  %t81 = alloca i1
  %t95 = alloca i64
  %t115 = alloca i64
  %t129 = alloca ptr
  %t132 = alloca i64
  %t135 = alloca i64
  %t138 = alloca i64
  %t140 = alloca i64
  %t141 = alloca i1
  %t144 = alloca i1
  %t153 = alloca i1
  %t156 = alloca i1
  %t166 = alloca ptr
  %t187 = alloca i64
  %t192 = alloca ptr
  %t195 = alloca i64
  %t207 = alloca i64
  %t219 = alloca i64
  %t243 = alloca i1
  %t262 = alloca i64
  %t265 = alloca i64
  %t268 = alloca i64
  %t269 = alloca i64
  %t278 = alloca ptr
  %t281 = alloca ptr
  %t282 = alloca i1
  %t283 = alloca i1
  %t310 = alloca i1
  %t313 = alloca i1
  %t314 = alloca i1
  %t331 = alloca i64
  %t334 = alloca i64
  %t337 = alloca i64
  %t338 = alloca i64
  %t347 = alloca ptr
  %t350 = alloca ptr
  %t351 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  store ptr %p5, ptr %t7
  store ptr %p6, ptr %t8
  store ptr %p7, ptr %t9
  %t10 = load ptr, ptr %t3
  store ptr null, ptr %t3
  call void @up_str_promote(ptr %t10, i32 %t1)
  store ptr %t10, ptr %t11
  %t12 = load ptr, ptr %t2
  store ptr null, ptr %t2
  call void @up_str_promote(ptr %t12, i32 %t1)
  store ptr %t12, ptr %t13
  %t14 = load ptr, ptr %t5
  store ptr null, ptr %t5
  call void @up_str_promote(ptr %t14, i32 %t1)
  store ptr %t14, ptr %t15
  %t16 = load i64, ptr %t4
  store i64 0, ptr %t4
  call void @up_promote(i64 %t16, i32 %t1)
  store i64 %t16, ptr %t17
  %t18 = load ptr, ptr %t8
  store ptr null, ptr %t8
  call void @up_str_promote(ptr %t18, i32 %t1)
  store ptr %t18, ptr %t19
  %t20 = load ptr, ptr %t9
  store ptr null, ptr %t9
  call void @up_str_promote(ptr %t20, i32 %t1)
  store ptr %t20, ptr %t21
  store i64 0, ptr %t22
  br label %fcond_1
fcond_1:
  %t24 = load i64, ptr %t22
  %t25 = icmp slt i64 %t24, 6
  br i1 %t25, label %fbody_2, label %fend_4
fbody_2:
  store i64 %t24, ptr %t23
  %t26 = call i32 @up_scope_enter()
  %t27 = load ptr, ptr %t13
  call void @up_str_mark_shared(ptr %t27)
  %t28 = load ptr, ptr %t11
  call void @up_str_mark_shared(ptr %t28)
  %t29 = load i64, ptr %t17
  %t30 = load ptr, ptr %t15
  call void @up_str_mark_shared(ptr %t30)
  %t31 = load i64, ptr %t6
  %t32 = load ptr, ptr %t7
  call void @up_str_mark_shared(ptr %t32)
  %t33 = load ptr, ptr %t19
  call void @up_str_mark_shared(ptr %t33)
  %t34 = load ptr, ptr %t21
  call void @up_str_mark_shared(ptr %t34)
  %t35 = call i64 @up_rt_http_core_rtHttpExchangeOnceTls(ptr %t27, ptr %t28, i64 %t29, ptr %t30, i64 %t31, ptr %t32, ptr %t33, ptr %t34)
  call void @up_mark_shared(i64 %t35)
  call void @up_promote(i64 %t35, i32 %t26)
  store i64 %t35, ptr %t36
  %t37 = load i64, ptr %t36
  %t38 = call i64 @up_http_res_status(i64 %t37)
  store i64 %t38, ptr %t39
  %t45 = load i64, ptr %t39
  %t46 = icmp eq i64 %t45, 301
  store i1 %t46, ptr %t44
  br i1 %t46, label %send_6, label %srhs_5
srhs_5:
  %t47 = load i64, ptr %t39
  %t48 = icmp eq i64 %t47, 302
  store i1 %t48, ptr %t44
  br label %send_6
send_6:
  %t49 = load i1, ptr %t44
  store i1 %t49, ptr %t43
  br i1 %t49, label %send_8, label %srhs_7
srhs_7:
  %t50 = load i64, ptr %t39
  %t51 = icmp eq i64 %t50, 303
  store i1 %t51, ptr %t43
  br label %send_8
send_8:
  %t52 = load i1, ptr %t43
  store i1 %t52, ptr %t42
  br i1 %t52, label %send_10, label %srhs_9
srhs_9:
  %t53 = load i64, ptr %t39
  %t54 = icmp eq i64 %t53, 307
  store i1 %t54, ptr %t42
  br label %send_10
send_10:
  %t55 = load i1, ptr %t42
  store i1 %t55, ptr %t41
  br i1 %t55, label %send_12, label %srhs_11
srhs_11:
  %t56 = load i64, ptr %t39
  %t57 = icmp eq i64 %t56, 308
  store i1 %t57, ptr %t41
  br label %send_12
send_12:
  %t58 = load i1, ptr %t41
  store i1 %t58, ptr %t40
  br i1 %t58, label %srhs_13, label %send_14
srhs_13:
  %t59 = load i64, ptr %t23
  %t60 = icmp slt i64 %t59, 5
  store i1 %t60, ptr %t40
  br label %send_14
send_14:
  %t61 = load i1, ptr %t40
  br i1 %t61, label %then_15, label %endif_17
then_15:
  %t62 = call i32 @up_scope_enter()
  %t63 = load i64, ptr %t36
  %t64 = call ptr @up_http_res_header(i64 %t63, ptr @.us_rt_http_core.107)
  call void @up_str_mark_shared(ptr %t64)
  call void @up_str_promote(ptr %t64, i32 %t62)
  store ptr %t64, ptr %t65
  %t66 = load ptr, ptr %t65
  %t68 = call i32 @up_str_cmp(ptr %t66, ptr @.us_rt_http_core.108)
  %t67 = icmp eq i32 %t68, 0
  br i1 %t67, label %then_18, label %endif_20
then_18:
  %t69 = load i64, ptr %t36
  %t70 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t69, i32 %t70)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t69
endif_20:
  %t71 = load ptr, ptr %t11
  %t72 = call ptr @up_str_to_lower(ptr %t71)
  %t73 = call i1 @up_str_starts_with(ptr %t72, ptr @.us_rt_http_core.109)
  store i1 %t73, ptr %t74
  %t75 = load ptr, ptr %t11
  call void @up_str_mark_shared(ptr %t75)
  %t76 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t75)
  call void @up_str_mark_shared(ptr %t76)
  call void @up_str_promote(ptr %t76, i32 %t62)
  store ptr %t76, ptr %t77
  %t78 = load ptr, ptr %t65
  %t79 = call ptr @up_str_to_lower(ptr %t78)
  call void @up_str_promote(ptr %t79, i32 %t62)
  store ptr %t79, ptr %t80
  %t82 = load ptr, ptr %t80
  %t83 = call i1 @up_str_starts_with(ptr %t82, ptr @.us_rt_http_core.110)
  store i1 %t83, ptr %t81
  br i1 %t83, label %send_22, label %srhs_21
srhs_21:
  %t84 = load ptr, ptr %t80
  %t85 = call i1 @up_str_starts_with(ptr %t84, ptr @.us_rt_http_core.111)
  store i1 %t85, ptr %t81
  br label %send_22
send_22:
  %t86 = load i1, ptr %t81
  br i1 %t86, label %then_23, label %else_24
then_23:
  %t87 = load ptr, ptr %t65
  %t88 = load ptr, ptr %t11
  %t89 = call ptr @up_str_overwrite(ptr %t88, ptr %t87, i32 %t1, i1 1)
  store ptr %t89, ptr %t11
  br label %endif_25
else_24:
  %t90 = load ptr, ptr %t65
  %t91 = call i1 @up_str_starts_with(ptr %t90, ptr @.us_rt_http_core.112)
  br i1 %t91, label %then_26, label %else_27
then_26:
  %t92 = call i32 @up_scope_enter()
  %t93 = load ptr, ptr %t11
  %t94 = call i64 @up_str_index_of(ptr %t93, ptr @.us_rt_http_core.113)
  store i64 %t94, ptr %t95
  %t96 = load i64, ptr %t95
  %t97 = icmp sge i64 %t96, 0
  br i1 %t97, label %then_29, label %else_30
then_29:
  %t98 = call i32 @up_scope_enter()
  %t99 = load ptr, ptr %t11
  %t100 = load i64, ptr %t95
  %t101 = add i64 %t100, 1
  %t102 = call %UpSpan @up_str_read_n(ptr %t99, i64 0, i64 %t101, i32 529, i32 1)
  %t103 = call ptr @up_span_to_str(%UpSpan %t102)
  %t104 = load ptr, ptr %t65
  %t105 = call ptr @up_str_concat(ptr %t103, ptr %t104)
  %t106 = load ptr, ptr %t11
  %t107 = call ptr @up_str_overwrite(ptr %t106, ptr %t105, i32 %t1, i1 0)
  store ptr %t107, ptr %t11
  call void @up_scope_exit(i32 %t98)
  br label %endif_31
else_30:
  %t108 = load i64, ptr %t36
  %t109 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t108, i32 %t109)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t108
endif_31:
  call void @up_scope_exit(i32 %t92)
  br label %endif_28
else_27:
  %t110 = load ptr, ptr %t65
  %t111 = call i1 @up_str_starts_with(ptr %t110, ptr @.us_rt_http_core.114)
  br i1 %t111, label %then_32, label %else_33
then_32:
  %t112 = call i32 @up_scope_enter()
  %t113 = load ptr, ptr %t11
  %t114 = call i64 @up_str_index_of(ptr %t113, ptr @.us_rt_http_core.115)
  store i64 %t114, ptr %t115
  %t116 = load i64, ptr %t115
  %t117 = icmp sge i64 %t116, 0
  br i1 %t117, label %then_35, label %endif_37
then_35:
  %t118 = call i32 @up_scope_enter()
  %t119 = load ptr, ptr %t11
  %t120 = load i64, ptr %t115
  %t121 = add i64 %t120, 3
  %t122 = load ptr, ptr %t11
  %t123 = call i64 @up_str_len(ptr %t122)
  %t124 = load i64, ptr %t115
  %t125 = add i64 %t124, 3
  %t126 = sub i64 %t123, %t125
  %t127 = call %UpSpan @up_str_read_n(ptr %t119, i64 %t121, i64 %t126, i32 536, i32 1)
  %t128 = call ptr @up_span_to_str(%UpSpan %t127)
  store ptr %t128, ptr %t129
  %t130 = load ptr, ptr %t129
  %t131 = call i64 @up_str_index_of(ptr %t130, ptr @.us_rt_http_core.116)
  store i64 %t131, ptr %t132
  %t133 = load ptr, ptr %t129
  %t134 = call i64 @up_str_index_of(ptr %t133, ptr @.us_rt_http_core.117)
  store i64 %t134, ptr %t135
  %t136 = load ptr, ptr %t129
  %t137 = call i64 @up_str_index_of(ptr %t136, ptr @.us_rt_http_core.118)
  store i64 %t137, ptr %t138
  %t139 = load i64, ptr %t132
  store i64 %t139, ptr %t140
  %t142 = load i64, ptr %t135
  %t143 = icmp sge i64 %t142, 0
  store i1 %t143, ptr %t141
  br i1 %t143, label %srhs_38, label %send_39
srhs_38:
  %t145 = load i64, ptr %t140
  %t146 = icmp slt i64 %t145, 0
  store i1 %t146, ptr %t144
  br i1 %t146, label %send_41, label %srhs_40
srhs_40:
  %t147 = load i64, ptr %t135
  %t148 = load i64, ptr %t140
  %t149 = icmp slt i64 %t147, %t148
  store i1 %t149, ptr %t144
  br label %send_41
send_41:
  %t150 = load i1, ptr %t144
  store i1 %t150, ptr %t141
  br label %send_39
send_39:
  %t151 = load i1, ptr %t141
  br i1 %t151, label %then_42, label %endif_44
then_42:
  %t152 = load i64, ptr %t135
  store i64 %t152, ptr %t140
  br label %endif_44
endif_44:
  %t154 = load i64, ptr %t138
  %t155 = icmp sge i64 %t154, 0
  store i1 %t155, ptr %t153
  br i1 %t155, label %srhs_45, label %send_46
srhs_45:
  %t157 = load i64, ptr %t140
  %t158 = icmp slt i64 %t157, 0
  store i1 %t158, ptr %t156
  br i1 %t158, label %send_48, label %srhs_47
srhs_47:
  %t159 = load i64, ptr %t138
  %t160 = load i64, ptr %t140
  %t161 = icmp slt i64 %t159, %t160
  store i1 %t161, ptr %t156
  br label %send_48
send_48:
  %t162 = load i1, ptr %t156
  store i1 %t162, ptr %t153
  br label %send_46
send_46:
  %t163 = load i1, ptr %t153
  br i1 %t163, label %then_49, label %endif_51
then_49:
  %t164 = load i64, ptr %t138
  store i64 %t164, ptr %t140
  br label %endif_51
endif_51:
  %t165 = load ptr, ptr %t11
  call void @up_str_mark_shared(ptr %t165)
  call void @up_str_promote(ptr %t165, i32 %t118)
  store ptr %t165, ptr %t166
  %t167 = load i64, ptr %t140
  %t168 = icmp sge i64 %t167, 0
  br i1 %t168, label %then_52, label %endif_54
then_52:
  %t169 = call i32 @up_scope_enter()
  %t170 = load ptr, ptr %t11
  %t171 = load i64, ptr %t115
  %t172 = add i64 %t171, 3
  %t173 = load i64, ptr %t140
  %t174 = add i64 %t172, %t173
  %t175 = call %UpSpan @up_str_read_n(ptr %t170, i64 0, i64 %t174, i32 544, i32 1)
  %t176 = call ptr @up_span_to_str(%UpSpan %t175)
  %t177 = load ptr, ptr %t166
  %t178 = call ptr @up_str_overwrite(ptr %t177, ptr %t176, i32 %t118, i1 0)
  store ptr %t178, ptr %t166
  call void @up_scope_exit(i32 %t169)
  br label %endif_54
endif_54:
  %t179 = load ptr, ptr %t166
  %t180 = load ptr, ptr %t65
  %t181 = call ptr @up_str_concat(ptr %t179, ptr %t180)
  %t182 = load ptr, ptr %t11
  %t183 = call ptr @up_str_overwrite(ptr %t182, ptr %t181, i32 %t1, i1 0)
  store ptr %t183, ptr %t11
  call void @up_scope_exit(i32 %t118)
  br label %endif_37
endif_37:
  call void @up_scope_exit(i32 %t112)
  br label %endif_34
else_33:
  %t184 = call i32 @up_scope_enter()
  %t185 = load ptr, ptr %t11
  %t186 = call i64 @up_str_index_of(ptr %t185, ptr @.us_rt_http_core.119)
  store i64 %t186, ptr %t187
  %t188 = load i64, ptr %t187
  %t189 = icmp sge i64 %t188, 0
  br i1 %t189, label %then_55, label %else_56
then_55:
  %t190 = call i32 @up_scope_enter()
  %t191 = load ptr, ptr %t11
  call void @up_str_mark_shared(ptr %t191)
  call void @up_str_promote(ptr %t191, i32 %t190)
  store ptr %t191, ptr %t192
  %t193 = load ptr, ptr %t192
  %t194 = call i64 @up_str_index_of(ptr %t193, ptr @.us_rt_http_core.120)
  store i64 %t194, ptr %t195
  %t196 = load i64, ptr %t195
  %t197 = icmp sge i64 %t196, 0
  br i1 %t197, label %then_58, label %endif_60
then_58:
  %t198 = call i32 @up_scope_enter()
  %t199 = load ptr, ptr %t192
  %t200 = load i64, ptr %t195
  %t201 = call %UpSpan @up_str_read_n(ptr %t199, i64 0, i64 %t200, i32 552, i32 1)
  %t202 = call ptr @up_span_to_str(%UpSpan %t201)
  %t203 = load ptr, ptr %t192
  %t204 = call ptr @up_str_overwrite(ptr %t203, ptr %t202, i32 %t190, i1 0)
  store ptr %t204, ptr %t192
  call void @up_scope_exit(i32 %t198)
  br label %endif_60
endif_60:
  %t205 = load ptr, ptr %t192
  %t206 = call i64 @up_str_index_of(ptr %t205, ptr @.us_rt_http_core.121)
  store i64 %t206, ptr %t207
  %t208 = load i64, ptr %t207
  %t209 = icmp sge i64 %t208, 0
  br i1 %t209, label %then_61, label %endif_63
then_61:
  %t210 = call i32 @up_scope_enter()
  %t211 = load ptr, ptr %t192
  %t212 = load i64, ptr %t207
  %t213 = call %UpSpan @up_str_read_n(ptr %t211, i64 0, i64 %t212, i32 554, i32 1)
  %t214 = call ptr @up_span_to_str(%UpSpan %t213)
  %t215 = load ptr, ptr %t192
  %t216 = call ptr @up_str_overwrite(ptr %t215, ptr %t214, i32 %t190, i1 0)
  store ptr %t216, ptr %t192
  call void @up_scope_exit(i32 %t210)
  br label %endif_63
endif_63:
  %t217 = load ptr, ptr %t192
  %t218 = call i64 @up_str_last_index_of(ptr %t217, ptr @.us_rt_http_core.122)
  store i64 %t218, ptr %t219
  %t220 = load i64, ptr %t219
  %t221 = load i64, ptr %t187
  %t222 = add i64 %t221, 3
  %t223 = icmp sge i64 %t220, %t222
  br i1 %t223, label %then_64, label %else_65
then_64:
  %t224 = call i32 @up_scope_enter()
  %t225 = load ptr, ptr %t192
  %t226 = load i64, ptr %t219
  %t227 = add i64 %t226, 1
  %t228 = call %UpSpan @up_str_read_n(ptr %t225, i64 0, i64 %t227, i32 557, i32 1)
  %t229 = call ptr @up_span_to_str(%UpSpan %t228)
  %t230 = load ptr, ptr %t65
  %t231 = call ptr @up_str_concat(ptr %t229, ptr %t230)
  %t232 = load ptr, ptr %t11
  %t233 = call ptr @up_str_overwrite(ptr %t232, ptr %t231, i32 %t1, i1 0)
  store ptr %t233, ptr %t11
  call void @up_scope_exit(i32 %t224)
  br label %endif_66
else_65:
  %t234 = call i32 @up_scope_enter()
  %t235 = load ptr, ptr %t192
  %t236 = call ptr @up_str_concat(ptr %t235, ptr @.us_rt_http_core.123)
  %t237 = load ptr, ptr %t65
  %t238 = call ptr @up_str_concat(ptr %t236, ptr %t237)
  %t239 = load ptr, ptr %t11
  %t240 = call ptr @up_str_overwrite(ptr %t239, ptr %t238, i32 %t1, i1 0)
  store ptr %t240, ptr %t11
  call void @up_scope_exit(i32 %t234)
  br label %endif_66
endif_66:
  call void @up_scope_exit(i32 %t190)
  br label %endif_57
else_56:
  %t241 = load i64, ptr %t36
  %t242 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t241, i32 %t242)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t241
endif_57:
  call void @up_scope_exit(i32 %t184)
  br label %endif_34
endif_34:
  br label %endif_28
endif_28:
  br label %endif_25
endif_25:
  %t244 = load i1, ptr %t74
  store i1 %t244, ptr %t243
  br i1 %t244, label %srhs_67, label %send_68
srhs_67:
  %t245 = load ptr, ptr %t11
  %t246 = call ptr @up_str_to_lower(ptr %t245)
  %t247 = call i1 @up_str_starts_with(ptr %t246, ptr @.us_rt_http_core.124)
  store i1 %t247, ptr %t243
  br label %send_68
send_68:
  %t248 = load i1, ptr %t243
  br i1 %t248, label %then_69, label %endif_71
then_69:
  %t249 = load i64, ptr %t36
  %t250 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t249, i32 %t250)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t249
endif_71:
  %t251 = load ptr, ptr %t11
  call void @up_str_mark_shared(ptr %t251)
  %t252 = call ptr @up_rt_http_core_rtHttpUrlOrigin(ptr %t251)
  %t253 = load ptr, ptr %t77
  %t255 = call i32 @up_str_cmp(ptr %t252, ptr %t253)
  %t254 = icmp ne i32 %t255, 0
  br i1 %t254, label %then_72, label %endif_74
then_72:
  %t256 = call i32 @up_scope_enter()
  %t257 = load ptr, ptr %t19
  %t258 = call ptr @up_str_overwrite(ptr %t257, ptr @.us_rt_http_core.125, i32 %t1, i1 0)
  store ptr %t258, ptr %t19
  %t259 = load ptr, ptr %t21
  %t260 = call ptr @up_str_overwrite(ptr %t259, ptr @.us_rt_http_core.126, i32 %t1, i1 0)
  store ptr %t260, ptr %t21
  %t261 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t261, ptr %t262
  %t263 = load i64, ptr %t17
  %t264 = call i64 @up_gmap_keys(i64 %t263, i64 8)
  store i64 %t264, ptr %t265
  %t266 = load i64, ptr %t265
  %t267 = call i64 @up_list_len(i64 %t266, i32 573, i32 1)
  store i64 0, ptr %t268
  br label %fcond_75
fcond_75:
  %t270 = load i64, ptr %t268
  %t271 = icmp slt i64 %t270, %t267
  br i1 %t271, label %fbody_76, label %fend_78
fbody_76:
  store i64 %t270, ptr %t269
  %t272 = call i32 @up_scope_enter()
  %t273 = load i64, ptr %t265
  %t274 = load i64, ptr %t269
  %t275 = call ptr @up_list_elem_ptr_8(i64 %t273, i64 %t274, i32 574, i32 1)
  %t276 = load i64, ptr %t275, !tbaa !20
  %t277 = inttoptr i64 %t276 to ptr
  call void @up_str_mark_shared(ptr %t277)
  call void @up_str_promote(ptr %t277, i32 %t272)
  store ptr %t277, ptr %t278
  %t279 = load ptr, ptr %t278
  %t280 = call ptr @up_str_to_lower(ptr %t279)
  call void @up_str_promote(ptr %t280, i32 %t272)
  store ptr %t280, ptr %t281
  %t284 = load ptr, ptr %t281
  %t286 = call i32 @up_str_cmp(ptr %t284, ptr @.us_rt_http_core.127)
  %t285 = icmp ne i32 %t286, 0
  store i1 %t285, ptr %t283
  br i1 %t285, label %srhs_79, label %send_80
srhs_79:
  %t287 = load ptr, ptr %t281
  %t289 = call i32 @up_str_cmp(ptr %t287, ptr @.us_rt_http_core.128)
  %t288 = icmp ne i32 %t289, 0
  store i1 %t288, ptr %t283
  br label %send_80
send_80:
  %t290 = load i1, ptr %t283
  store i1 %t290, ptr %t282
  br i1 %t290, label %srhs_81, label %send_82
srhs_81:
  %t291 = load ptr, ptr %t281
  %t293 = call i32 @up_str_cmp(ptr %t291, ptr @.us_rt_http_core.129)
  %t292 = icmp ne i32 %t293, 0
  store i1 %t292, ptr %t282
  br label %send_82
send_82:
  %t294 = load i1, ptr %t282
  br i1 %t294, label %then_83, label %endif_85
then_83:
  %t295 = load i64, ptr %t262
  %t296 = load ptr, ptr %t278
  %t297 = load i64, ptr %t17
  %t298 = load ptr, ptr %t278
  %t299 = ptrtoint ptr %t298 to i64
  %t300 = call i64 @up_gmap_get(i64 %t297, i64 %t299)
  %t301 = inttoptr i64 %t300 to ptr
  %t302 = ptrtoint ptr %t296 to i64
  %t303 = ptrtoint ptr %t301 to i64
  call i64 @up_gmap_set(i64 %t295, i64 %t302, i64 %t303)
  br label %endif_85
endif_85:
  call void @up_scope_exit(i32 %t272)
  br label %fstep_77
fstep_77:
  %t304 = load i64, ptr %t268
  %t305 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t304, i64 1)
  %t306 = extractvalue {i64, i1} %t305, 0
  %t307 = extractvalue {i64, i1} %t305, 1
  store i64 %t306, ptr %t268
  br i1 %t307, label %fend_78, label %fcond_75
fend_78:
  %t308 = load i64, ptr %t262
  store i64 0, ptr %t262
  %t309 = load i64, ptr %t17
  call void @up_overwrite(i64 %t309, i64 %t308, i32 %t1)
  store i64 %t308, ptr %t17
  call void @up_scope_exit(i32 %t256)
  br label %endif_74
endif_74:
  %t311 = load i64, ptr %t39
  %t312 = icmp eq i64 %t311, 303
  store i1 %t312, ptr %t310
  br i1 %t312, label %send_87, label %srhs_86
srhs_86:
  %t315 = load i64, ptr %t39
  %t316 = icmp eq i64 %t315, 301
  store i1 %t316, ptr %t314
  br i1 %t316, label %send_89, label %srhs_88
srhs_88:
  %t317 = load i64, ptr %t39
  %t318 = icmp eq i64 %t317, 302
  store i1 %t318, ptr %t314
  br label %send_89
send_89:
  %t319 = load i1, ptr %t314
  store i1 %t319, ptr %t313
  br i1 %t319, label %srhs_90, label %send_91
srhs_90:
  %t320 = load ptr, ptr %t13
  %t322 = call i32 @up_str_cmp(ptr %t320, ptr @.us_rt_http_core.130)
  %t321 = icmp eq i32 %t322, 0
  store i1 %t321, ptr %t313
  br label %send_91
send_91:
  %t323 = load i1, ptr %t313
  store i1 %t323, ptr %t310
  br label %send_87
send_87:
  %t324 = load i1, ptr %t310
  br i1 %t324, label %then_92, label %endif_94
then_92:
  %t325 = call i32 @up_scope_enter()
  %t326 = load ptr, ptr %t13
  %t327 = call ptr @up_str_overwrite(ptr %t326, ptr @.us_rt_http_core.131, i32 %t1, i1 0)
  store ptr %t327, ptr %t13
  %t328 = load ptr, ptr %t15
  %t329 = call ptr @up_str_overwrite(ptr %t328, ptr @.us_rt_http_core.132, i32 %t1, i1 0)
  store ptr %t329, ptr %t15
  %t330 = call i64 @up_gmap_new(i8 1, i8 2)
  store i64 %t330, ptr %t331
  %t332 = load i64, ptr %t17
  %t333 = call i64 @up_gmap_keys(i64 %t332, i64 8)
  store i64 %t333, ptr %t334
  %t335 = load i64, ptr %t334
  %t336 = call i64 @up_list_len(i64 %t335, i32 587, i32 1)
  store i64 0, ptr %t337
  br label %fcond_95
fcond_95:
  %t339 = load i64, ptr %t337
  %t340 = icmp slt i64 %t339, %t336
  br i1 %t340, label %fbody_96, label %fend_98
fbody_96:
  store i64 %t339, ptr %t338
  %t341 = call i32 @up_scope_enter()
  %t342 = load i64, ptr %t334
  %t343 = load i64, ptr %t338
  %t344 = call ptr @up_list_elem_ptr_8(i64 %t342, i64 %t343, i32 588, i32 1)
  %t345 = load i64, ptr %t344, !tbaa !20
  %t346 = inttoptr i64 %t345 to ptr
  call void @up_str_mark_shared(ptr %t346)
  call void @up_str_promote(ptr %t346, i32 %t341)
  store ptr %t346, ptr %t347
  %t348 = load ptr, ptr %t347
  %t349 = call ptr @up_str_to_lower(ptr %t348)
  call void @up_str_promote(ptr %t349, i32 %t341)
  store ptr %t349, ptr %t350
  %t352 = load ptr, ptr %t350
  %t354 = call i32 @up_str_cmp(ptr %t352, ptr @.us_rt_http_core.133)
  %t353 = icmp ne i32 %t354, 0
  store i1 %t353, ptr %t351
  br i1 %t353, label %srhs_99, label %send_100
srhs_99:
  %t355 = load ptr, ptr %t350
  %t357 = call i32 @up_str_cmp(ptr %t355, ptr @.us_rt_http_core.134)
  %t356 = icmp ne i32 %t357, 0
  store i1 %t356, ptr %t351
  br label %send_100
send_100:
  %t358 = load i1, ptr %t351
  br i1 %t358, label %then_101, label %endif_103
then_101:
  %t359 = load i64, ptr %t331
  %t360 = load ptr, ptr %t347
  %t361 = load i64, ptr %t17
  %t362 = load ptr, ptr %t347
  %t363 = ptrtoint ptr %t362 to i64
  %t364 = call i64 @up_gmap_get(i64 %t361, i64 %t363)
  %t365 = inttoptr i64 %t364 to ptr
  %t366 = ptrtoint ptr %t360 to i64
  %t367 = ptrtoint ptr %t365 to i64
  call i64 @up_gmap_set(i64 %t359, i64 %t366, i64 %t367)
  br label %endif_103
endif_103:
  call void @up_scope_exit(i32 %t341)
  br label %fstep_97
fstep_97:
  %t368 = load i64, ptr %t337
  %t369 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t368, i64 1)
  %t370 = extractvalue {i64, i1} %t369, 0
  %t371 = extractvalue {i64, i1} %t369, 1
  store i64 %t370, ptr %t337
  br i1 %t371, label %fend_98, label %fcond_95
fend_98:
  %t372 = load i64, ptr %t331
  store i64 0, ptr %t331
  %t373 = load i64, ptr %t17
  call void @up_overwrite(i64 %t373, i64 %t372, i32 %t1)
  store i64 %t372, ptr %t17
  call void @up_scope_exit(i32 %t325)
  br label %endif_94
endif_94:
  call void @up_scope_exit(i32 %t26)
  br label %fstep_3
endif_17:
  %t374 = load i64, ptr %t36
  %t375 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t374, i32 %t375)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t374
fstep_3:
  %t376 = load i64, ptr %t22
  %t377 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t376, i64 1)
  %t378 = extractvalue {i64, i1} %t377, 0
  %t379 = extractvalue {i64, i1} %t377, 1
  store i64 %t378, ptr %t22
  br i1 %t379, label %fend_4, label %fcond_1
fend_4:
  %t380 = call i64 @up_bytes_alloc(i64 0)
  %t381 = call i64 @up_http_res_make(i64 0, i64 %t380, ptr @.us_rt_http_core.135)
  %t382 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t381, i32 %t382)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t381
}

define internal i64 @up_http_request(ptr %p0, ptr %p1, i64 %p2, ptr %p3, i64 %p4) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca ptr
  %t6 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store ptr %p3, ptr %t5
  store i64 %p4, ptr %t6
  %t7 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t8 = load ptr, ptr %t3
  store ptr null, ptr %t3
  %t9 = load i64, ptr %t4
  %t10 = load ptr, ptr %t5
  store ptr null, ptr %t5
  %t11 = load i64, ptr %t6
  %t12 = call i64 @up_http_request_tls(ptr %t7, ptr %t8, i64 %t9, ptr %t10, i64 %t11, ptr @.us_rt_http_core.136, ptr @.us_rt_http_core.137, ptr @.us_rt_http_core.138)
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t12, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t12
}

define internal i64 @up_http_download_file(ptr %p0, ptr %p1, i64 %p2, i64 %p3) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t4 = alloca i64
  %t5 = alloca i64
  %t10 = alloca i64
  %t13 = alloca i64
  %t14 = alloca i1
  %t23 = alloca i64
  %t27 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store ptr %p1, ptr %t3
  store i64 %p2, ptr %t4
  store i64 %p3, ptr %t5
  %t6 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t7 = load i64, ptr %t4
  %t8 = load i64, ptr %t5
  %t9 = call i64 @up_http_request_tls(ptr @.us_rt_http_core.139, ptr %t6, i64 %t7, ptr @.us_rt_http_core.140, i64 %t8, ptr @.us_rt_http_core.141, ptr @.us_rt_http_core.142, ptr @.us_rt_http_core.143)
  call void @up_mark_shared(i64 %t9)
  call void @up_promote(i64 %t9, i32 %t1)
  store i64 %t9, ptr %t10
  %t11 = load i64, ptr %t10
  %t12 = call i64 @up_http_res_status(i64 %t11)
  store i64 %t12, ptr %t13
  %t15 = load i64, ptr %t13
  %t16 = icmp slt i64 %t15, 200
  store i1 %t16, ptr %t14
  br i1 %t16, label %send_2, label %srhs_1
srhs_1:
  %t17 = load i64, ptr %t13
  %t18 = icmp sge i64 %t17, 300
  store i1 %t18, ptr %t14
  br label %send_2
send_2:
  %t19 = load i1, ptr %t14
  br i1 %t19, label %then_3, label %endif_5
then_3:
  %t20 = load i64, ptr %t13
  call void @up_scope_exit(i32 %t1)
  ret i64 %t20
endif_5:
  %t21 = load i64, ptr %t10
  %t22 = call i64 @up_http_res_body_bytes(i64 %t21)
  call void @up_mark_shared(i64 %t22)
  call void @up_promote(i64 %t22, i32 %t1)
  store i64 %t22, ptr %t23
  %t24 = load ptr, ptr %t3
  %t25 = load i64, ptr %t23
  %t26 = call i64 @up_file_write_bytes(ptr %t24, i64 %t25)
  store i64 %t26, ptr %t27
  %t28 = load i64, ptr %t27
  %t29 = icmp slt i64 %t28, 0
  br i1 %t29, label %then_6, label %endif_8
then_6:
  %t30 = sub i64 0, 1
  call void @up_scope_exit(i32 %t1)
  ret i64 %t30
endif_8:
  %t31 = load i64, ptr %t13
  call void @up_scope_exit(i32 %t1)
  ret i64 %t31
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

define internal double @up_math_tau() alwaysinline nounwind {
entry:
  br label %body
body:
  ret double 6.28318530717958647692
}

define internal double @up_math_sign(double %p0) alwaysinline nounwind {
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
  %t5 = load double, ptr %t1
  ret double %t5
endif_3:
  %t6 = load double, ptr %t1
  %t7 = fcmp ogt double %t6, 0.0
  br i1 %t7, label %then_4, label %endif_6
then_4:
  ret double 1.0
endif_6:
  %t8 = load double, ptr %t1
  %t9 = fcmp olt double %t8, 0.0
  br i1 %t9, label %then_7, label %endif_9
then_7:
  %t10 = fneg double 1.0
  ret double %t10
endif_9:
  ret double 0.0
}

define internal double @up_math_abs(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = fcmp olt double %t2, 0.0
  br i1 %t3, label %then_1, label %endif_3
then_1:
  %t4 = load double, ptr %t1
  %t5 = fneg double %t4
  ret double %t5
endif_3:
  %t6 = load double, ptr %t1
  %t7 = fcmp oeq double %t6, 0.0
  br i1 %t7, label %then_4, label %endif_6
then_4:
  ret double 0.0
endif_6:
  %t8 = load double, ptr %t1
  ret double %t8
}

define internal double @up_math_min(double %p0, double %p1) alwaysinline nounwind {
entry:
  %t1 = alloca double
  %t2 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  store double %p1, ptr %t2
  %t3 = load double, ptr %t1
  %t4 = load double, ptr %t1
  %t5 = fcmp une double %t3, %t4
  br i1 %t5, label %then_1, label %endif_3
then_1:
  %t6 = load double, ptr %t1
  ret double %t6
endif_3:
  %t7 = load double, ptr %t2
  %t8 = load double, ptr %t2
  %t9 = fcmp une double %t7, %t8
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load double, ptr %t2
  ret double %t10
endif_6:
  %t11 = load double, ptr %t1
  %t12 = load double, ptr %t2
  %t13 = fcmp olt double %t11, %t12
  br i1 %t13, label %then_7, label %endif_9
then_7:
  %t14 = load double, ptr %t1
  ret double %t14
endif_9:
  %t15 = load double, ptr %t2
  ret double %t15
}

define internal double @up_math_max(double %p0, double %p1) alwaysinline nounwind {
entry:
  %t1 = alloca double
  %t2 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  store double %p1, ptr %t2
  %t3 = load double, ptr %t1
  %t4 = load double, ptr %t1
  %t5 = fcmp une double %t3, %t4
  br i1 %t5, label %then_1, label %endif_3
then_1:
  %t6 = load double, ptr %t1
  ret double %t6
endif_3:
  %t7 = load double, ptr %t2
  %t8 = load double, ptr %t2
  %t9 = fcmp une double %t7, %t8
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load double, ptr %t2
  ret double %t10
endif_6:
  %t11 = load double, ptr %t1
  %t12 = load double, ptr %t2
  %t13 = fcmp ogt double %t11, %t12
  br i1 %t13, label %then_7, label %endif_9
then_7:
  %t14 = load double, ptr %t1
  ret double %t14
endif_9:
  %t15 = load double, ptr %t2
  ret double %t15
}

define internal double @up_math_bits_to_f16(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t4 = alloca i64
  %t9 = alloca i64
  %t14 = alloca i64
  %t17 = alloca i64
  %t29 = alloca double
  %t48 = alloca i64
  %t60 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = and i64 %t2, 65535
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t7 = and i64 15, 63
  %t6 = ashr i64 %t5, %t7
  %t8 = and i64 %t6, 1
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t4
  %t12 = and i64 10, 63
  %t11 = ashr i64 %t10, %t12
  %t13 = and i64 %t11, 31
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t4
  %t16 = and i64 %t15, 1023
  store i64 %t16, ptr %t17
  %t18 = load i64, ptr %t14
  %t19 = icmp eq i64 %t18, 0
  br i1 %t19, label %then_1, label %endif_3
then_1:
  %t20 = load i64, ptr %t17
  %t21 = icmp eq i64 %t20, 0
  br i1 %t21, label %then_4, label %endif_6
then_4:
  %t22 = load i64, ptr %t9
  %t24 = and i64 63, 63
  %t23 = shl i64 %t22, %t24
  %t25 = bitcast i64 %t23 to double
  ret double %t25
endif_6:
  %t26 = load i64, ptr %t17
  %t27 = sitofp i64 %t26 to double
  %t28 = fmul double %t27, 5.9604644775390625e-8
  store double %t28, ptr %t29
  %t30 = load i64, ptr %t9
  %t31 = icmp ne i64 %t30, 0
  br i1 %t31, label %then_7, label %endif_9
then_7:
  %t32 = load double, ptr %t29
  %t33 = fneg double %t32
  ret double %t33
endif_9:
  %t34 = load double, ptr %t29
  ret double %t34
endif_3:
  %t35 = load i64, ptr %t14
  %t36 = icmp eq i64 %t35, 31
  br i1 %t36, label %then_10, label %endif_12
then_10:
  %t37 = load i64, ptr %t17
  %t38 = icmp eq i64 %t37, 0
  br i1 %t38, label %then_13, label %endif_15
then_13:
  %t39 = load i64, ptr %t9
  %t40 = icmp ne i64 %t39, 0
  br i1 %t40, label %then_16, label %endif_18
then_16:
  %t41 = fneg double 1.0
  %t42 = fdiv double %t41, 0.0
  ret double %t42
endif_18:
  %t43 = fdiv double 1.0, 0.0
  ret double %t43
endif_15:
  %t44 = fdiv double 0.0, 0.0
  ret double %t44
endif_12:
  %t45 = load i64, ptr %t14
  %t46 = sub i64 %t45, 15
  %t47 = add i64 %t46, 1023
  store i64 %t47, ptr %t48
  %t49 = load i64, ptr %t9
  %t51 = and i64 63, 63
  %t50 = shl i64 %t49, %t51
  %t52 = load i64, ptr %t48
  %t54 = and i64 52, 63
  %t53 = shl i64 %t52, %t54
  %t55 = or i64 %t50, %t53
  %t56 = load i64, ptr %t17
  %t58 = and i64 42, 63
  %t57 = shl i64 %t56, %t58
  %t59 = or i64 %t55, %t57
  store i64 %t59, ptr %t60
  %t61 = load i64, ptr %t60
  %t62 = bitcast i64 %t61 to double
  ret double %t62
}

define internal i64 @up_math_f16_to_bits(double %p0) nounwind inlinehint {
entry:
  %t1 = alloca double
  %t4 = alloca i64
  %t9 = alloca i64
  %t14 = alloca i64
  %t17 = alloca i64
  %t29 = alloca i64
  %t46 = alloca i64
  %t49 = alloca i64
  %t54 = alloca i64
  %t59 = alloca i64
  %t63 = alloca i64
  %t68 = alloca i64
  %t69 = alloca i1
  %t73 = alloca i1
  %t92 = alloca i64
  %t95 = alloca i64
  %t96 = alloca i64
  %t97 = alloca i1
  %t101 = alloca i1
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = bitcast double %t2 to i64
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t7 = and i64 63, 63
  %t6 = lshr i64 %t5, %t7
  %t8 = and i64 %t6, 1
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t4
  %t12 = and i64 52, 63
  %t11 = lshr i64 %t10, %t12
  %t13 = and i64 %t11, 2047
  store i64 %t13, ptr %t14
  %t15 = load i64, ptr %t4
  %t16 = and i64 %t15, 4503599627370495
  store i64 %t16, ptr %t17
  %t18 = load i64, ptr %t14
  %t19 = icmp eq i64 %t18, 2047
  br i1 %t19, label %then_1, label %endif_3
then_1:
  %t20 = load i64, ptr %t17
  %t21 = icmp eq i64 %t20, 0
  br i1 %t21, label %then_4, label %endif_6
then_4:
  %t22 = load i64, ptr %t9
  %t24 = and i64 15, 63
  %t23 = shl i64 %t22, %t24
  %t25 = or i64 %t23, 31744
  ret i64 %t25
endif_6:
  ret i64 32256
endif_3:
  %t26 = load i64, ptr %t14
  %t27 = sub i64 %t26, 1023
  %t28 = add i64 %t27, 15
  store i64 %t28, ptr %t29
  %t30 = load i64, ptr %t29
  %t31 = icmp sge i64 %t30, 31
  br i1 %t31, label %then_7, label %endif_9
then_7:
  %t32 = load i64, ptr %t9
  %t34 = and i64 15, 63
  %t33 = shl i64 %t32, %t34
  %t35 = or i64 %t33, 31744
  ret i64 %t35
endif_9:
  %t36 = load i64, ptr %t29
  %t37 = icmp sle i64 %t36, 0
  br i1 %t37, label %then_10, label %endif_12
then_10:
  %t38 = load i64, ptr %t29
  %t39 = sub i64 0, 10
  %t40 = icmp slt i64 %t38, %t39
  br i1 %t40, label %then_13, label %endif_15
then_13:
  %t41 = load i64, ptr %t9
  %t43 = and i64 15, 63
  %t42 = shl i64 %t41, %t43
  ret i64 %t42
endif_15:
  %t44 = load i64, ptr %t17
  %t45 = or i64 %t44, 4503599627370496
  store i64 %t45, ptr %t46
  %t47 = load i64, ptr %t29
  %t48 = sub i64 43, %t47
  store i64 %t48, ptr %t49
  %t50 = load i64, ptr %t46
  %t51 = load i64, ptr %t49
  %t53 = and i64 %t51, 63
  %t52 = lshr i64 %t50, %t53
  store i64 %t52, ptr %t54
  %t55 = load i64, ptr %t49
  %t57 = and i64 %t55, 63
  %t56 = shl i64 1, %t57
  %t58 = sub i64 %t56, 1
  store i64 %t58, ptr %t59
  %t60 = load i64, ptr %t46
  %t61 = load i64, ptr %t59
  %t62 = and i64 %t60, %t61
  store i64 %t62, ptr %t63
  %t64 = load i64, ptr %t49
  %t65 = sub i64 %t64, 1
  %t67 = and i64 %t65, 63
  %t66 = shl i64 1, %t67
  store i64 %t66, ptr %t68
  %t70 = load i64, ptr %t63
  %t71 = load i64, ptr %t68
  %t72 = icmp sgt i64 %t70, %t71
  store i1 %t72, ptr %t69
  br i1 %t72, label %send_17, label %srhs_16
srhs_16:
  %t74 = load i64, ptr %t63
  %t75 = load i64, ptr %t68
  %t76 = icmp eq i64 %t74, %t75
  store i1 %t76, ptr %t73
  br i1 %t76, label %srhs_18, label %send_19
srhs_18:
  %t77 = load i64, ptr %t54
  %t78 = and i64 %t77, 1
  %t79 = icmp eq i64 %t78, 1
  store i1 %t79, ptr %t73
  br label %send_19
send_19:
  %t80 = load i1, ptr %t73
  store i1 %t80, ptr %t69
  br label %send_17
send_17:
  %t81 = load i1, ptr %t69
  br i1 %t81, label %then_20, label %endif_22
then_20:
  %t82 = load i64, ptr %t54
  %t83 = add i64 %t82, 1
  store i64 %t83, ptr %t54
  br label %endif_22
endif_22:
  %t84 = load i64, ptr %t9
  %t86 = and i64 15, 63
  %t85 = shl i64 %t84, %t86
  %t87 = load i64, ptr %t54
  %t88 = or i64 %t85, %t87
  ret i64 %t88
endif_12:
  %t89 = load i64, ptr %t17
  %t91 = and i64 42, 63
  %t90 = lshr i64 %t89, %t91
  store i64 %t90, ptr %t92
  %t93 = load i64, ptr %t17
  %t94 = and i64 %t93, 4398046511103
  store i64 %t94, ptr %t95
  store i64 2199023255552, ptr %t96
  %t98 = load i64, ptr %t95
  %t99 = load i64, ptr %t96
  %t100 = icmp sgt i64 %t98, %t99
  store i1 %t100, ptr %t97
  br i1 %t100, label %send_24, label %srhs_23
srhs_23:
  %t102 = load i64, ptr %t95
  %t103 = load i64, ptr %t96
  %t104 = icmp eq i64 %t102, %t103
  store i1 %t104, ptr %t101
  br i1 %t104, label %srhs_25, label %send_26
srhs_25:
  %t105 = load i64, ptr %t92
  %t106 = and i64 %t105, 1
  %t107 = icmp eq i64 %t106, 1
  store i1 %t107, ptr %t101
  br label %send_26
send_26:
  %t108 = load i1, ptr %t101
  store i1 %t108, ptr %t97
  br label %send_24
send_24:
  %t109 = load i1, ptr %t97
  br i1 %t109, label %then_27, label %endif_29
then_27:
  %t110 = load i64, ptr %t92
  %t111 = add i64 %t110, 1
  store i64 %t111, ptr %t92
  %t112 = load i64, ptr %t92
  %t113 = icmp eq i64 %t112, 1024
  br i1 %t113, label %then_30, label %endif_32
then_30:
  store i64 0, ptr %t92
  %t114 = load i64, ptr %t29
  %t115 = add i64 %t114, 1
  store i64 %t115, ptr %t29
  %t116 = load i64, ptr %t29
  %t117 = icmp sge i64 %t116, 31
  br i1 %t117, label %then_33, label %endif_35
then_33:
  %t118 = load i64, ptr %t9
  %t120 = and i64 15, 63
  %t119 = shl i64 %t118, %t120
  %t121 = or i64 %t119, 31744
  ret i64 %t121
endif_35:
  br label %endif_32
endif_32:
  br label %endif_29
endif_29:
  %t122 = load i64, ptr %t9
  %t124 = and i64 15, 63
  %t123 = shl i64 %t122, %t124
  %t125 = load i64, ptr %t29
  %t127 = and i64 10, 63
  %t126 = shl i64 %t125, %t127
  %t128 = or i64 %t123, %t126
  %t129 = load i64, ptr %t92
  %t130 = or i64 %t128, %t129
  ret i64 %t130
}

define internal i64 @up_math_bf16_to_bits(double %p0) nounwind inlinehint {
entry:
  %t1 = alloca double
  %t7 = alloca i64
  %t20 = alloca i64
  %t23 = alloca i64
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = fptrunc double %t2 to float
  %t4 = bitcast float %t3 to i32
  %t5 = zext i32 %t4 to i64
  %t6 = and i64 %t5, 4294967295
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  %t9 = and i64 %t8, 2147483647
  %t10 = icmp sgt i64 %t9, 2139095040
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = load i64, ptr %t7
  %t13 = and i64 16, 63
  %t12 = lshr i64 %t11, %t13
  %t14 = or i64 %t12, 64
  %t15 = and i64 %t14, 65535
  ret i64 %t15
endif_3:
  %t16 = load i64, ptr %t7
  %t18 = and i64 16, 63
  %t17 = lshr i64 %t16, %t18
  %t19 = and i64 %t17, 1
  store i64 %t19, ptr %t20
  %t21 = load i64, ptr %t20
  %t22 = add i64 32767, %t21
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t7
  %t25 = load i64, ptr %t23
  %t26 = add i64 %t24, %t25
  %t28 = and i64 16, 63
  %t27 = lshr i64 %t26, %t28
  %t29 = and i64 %t27, 65535
  ret i64 %t29
}

define internal double @up_math_bits_to_bf16(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  br label %body
body:
  store i64 %p0, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = and i64 %t2, 65535
  %t5 = and i64 16, 63
  %t4 = shl i64 %t3, %t5
  %t6 = trunc i64 %t4 to i32
  %t7 = bitcast i32 %t6 to float
  %t8 = fpext float %t7 to double
  ret double %t8
}

define internal double @up_math_lerp(double %p0, double %p1, double %p2) alwaysinline nounwind {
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
  %t6 = load double, ptr %t1
  %t7 = fsub double %t5, %t6
  %t8 = load double, ptr %t3
  %t9 = fmul double %t7, %t8
  %t10 = fadd double %t4, %t9
  ret double %t10
}

define internal double @up_math_deg_to_rad(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = fmul double %t2, 0.017453292519943295
  ret double %t3
}

define internal double @up_math_rad_to_deg(double %p0) alwaysinline nounwind {
entry:
  %t1 = alloca double
  br label %body
body:
  store double %p0, ptr %t1
  %t2 = load double, ptr %t1
  %t3 = fmul double %t2, 57.29577951308232
  ret double %t3
}

; === Self-hosted runtime module: runtime/up/path_core.up ===
@.us_rt_path_core.1 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_path_core.2 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.3 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_path_core.4 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.5 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.6 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.7 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.8 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.9 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.10 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.11 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.12 = private unnamed_addr constant [2 x i8] c"\5C\00", align 1
@.us_rt_path_core.13 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.14 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.15 = private unnamed_addr constant [3 x i8] c"//\00", align 1
@.us_rt_path_core.16 = private unnamed_addr constant [3 x i8] c"//\00", align 1
@.us_rt_path_core.17 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.18 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.19 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.20 = private unnamed_addr constant [2 x i8] c"/\00", align 1
@.us_rt_path_core.21 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.22 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.23 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_path_core.24 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_path_core.25 = private unnamed_addr constant [3 x i8] c"..\00", align 1
@.us_rt_path_core.26 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_path_core.27 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_path_core.28 = private unnamed_addr constant [2 x i8] c"/\00", align 1

define internal i1 @up_rt_path_core_rtIsPathSep(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i1
  br label %body
body:
  store i64 %p0, ptr %t1
  %t3 = load i64, ptr %t1
  %t4 = icmp eq i64 %t3, 47
  store i1 %t4, ptr %t2
  br i1 %t4, label %send_2, label %srhs_1
srhs_1:
  %t5 = load i64, ptr %t1
  %t6 = icmp eq i64 %t5, 92
  store i1 %t6, ptr %t2
  br label %send_2
send_2:
  %t7 = load i1, ptr %t2
  ret i1 %t7
}

define internal i1 @up_rt_path_core_rtIsAsciiAlpha(i64 %p0) nounwind inlinehint {
entry:
  %t1 = alloca i64
  %t2 = alloca i1
  %t3 = alloca i1
  %t9 = alloca i1
  br label %body
body:
  store i64 %p0, ptr %t1
  %t4 = load i64, ptr %t1
  %t5 = icmp sge i64 %t4, 65
  store i1 %t5, ptr %t3
  br i1 %t5, label %srhs_1, label %send_2
srhs_1:
  %t6 = load i64, ptr %t1
  %t7 = icmp sle i64 %t6, 90
  store i1 %t7, ptr %t3
  br label %send_2
send_2:
  %t8 = load i1, ptr %t3
  store i1 %t8, ptr %t2
  br i1 %t8, label %send_4, label %srhs_3
srhs_3:
  %t10 = load i64, ptr %t1
  %t11 = icmp sge i64 %t10, 97
  store i1 %t11, ptr %t9
  br i1 %t11, label %srhs_5, label %send_6
srhs_5:
  %t12 = load i64, ptr %t1
  %t13 = icmp sle i64 %t12, 122
  store i1 %t13, ptr %t9
  br label %send_6
send_6:
  %t14 = load i1, ptr %t9
  store i1 %t14, ptr %t2
  br label %send_4
send_4:
  %t15 = load i1, ptr %t2
  ret i1 %t15
}

define internal i1 @up_rt_path_core_rtHasWinDrive(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t5 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  %t4 = icmp slt i64 %t3, 2
  br i1 %t4, label %then_1, label %endif_3
then_1:
  ret i1 false
endif_3:
  %t6 = load ptr, ptr %t1
  %t7 = call i64 @up_str_byte_at_i64(ptr %t6, i64 0)
  %t8 = call i1 @up_rt_path_core_rtIsAsciiAlpha(i64 %t7)
  store i1 %t8, ptr %t5
  br i1 %t8, label %srhs_4, label %send_5
srhs_4:
  %t9 = load ptr, ptr %t1
  %t10 = call i64 @up_str_byte_at_i64(ptr %t9, i64 1)
  %t11 = icmp eq i64 %t10, 58
  store i1 %t11, ptr %t5
  br label %send_5
send_5:
  %t12 = load i1, ptr %t5
  ret i1 %t12
}

define internal ptr @up_path_join(ptr %p0, ptr %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca ptr
  %t6 = alloca i64
  %t9 = alloca i64
  %t23 = alloca i1
  %t27 = alloca i1
  %t28 = alloca i1
  %t33 = alloca i64
  %t34 = alloca i1
  %t55 = alloca i1
  %t64 = alloca i1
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
  %t18 = load ptr, ptr %t2
  %t19 = load i64, ptr %t6
  %t20 = sub i64 %t19, 1
  %t21 = call i64 @up_str_byte_at_i64(ptr %t18, i64 %t20)
  %t22 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t21)
  store i1 %t22, ptr %t23
  %t24 = load ptr, ptr %t3
  %t25 = call i64 @up_str_byte_at_i64(ptr %t24, i64 0)
  %t26 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t25)
  store i1 %t26, ptr %t27
  %t29 = load i1, ptr %t23
  store i1 %t29, ptr %t28
  br i1 %t29, label %srhs_7, label %send_8
srhs_7:
  %t30 = load i1, ptr %t27
  store i1 %t30, ptr %t28
  br label %send_8
send_8:
  %t31 = load i1, ptr %t28
  br i1 %t31, label %then_9, label %endif_11
then_9:
  %t32 = call i32 @up_scope_enter()
  store i64 0, ptr %t33
  br label %wcond_12
wcond_12:
  %t35 = load i64, ptr %t33
  %t36 = load i64, ptr %t9
  %t37 = icmp slt i64 %t35, %t36
  store i1 %t37, ptr %t34
  br i1 %t37, label %srhs_15, label %send_16
srhs_15:
  %t38 = load ptr, ptr %t3
  %t39 = load i64, ptr %t33
  %t40 = call i64 @up_str_byte_at_i64(ptr %t38, i64 %t39)
  %t41 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t40)
  store i1 %t41, ptr %t34
  br label %send_16
send_16:
  %t42 = load i1, ptr %t34
  br i1 %t42, label %wbody_13, label %wend_14
wbody_13:
  %t43 = load i64, ptr %t33
  %t44 = add i64 %t43, 1
  store i64 %t44, ptr %t33
  br label %wcond_12
wend_14:
  %t45 = load ptr, ptr %t2
  %t46 = load ptr, ptr %t3
  %t47 = load i64, ptr %t33
  %t48 = load i64, ptr %t9
  %t49 = load i64, ptr %t33
  %t50 = sub i64 %t48, %t49
  %t51 = call %UpSpan @up_str_read_n(ptr %t46, i64 %t47, i64 %t50, i32 28, i32 1)
  %t52 = call ptr @up_span_to_str(%UpSpan %t51)
  %t53 = call ptr @up_str_concat(ptr %t45, ptr %t52)
  %t54 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t53, i32 %t54)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t53
endif_11:
  %t56 = load i1, ptr %t23
  store i1 %t56, ptr %t55
  br i1 %t56, label %send_18, label %srhs_17
srhs_17:
  %t57 = load i1, ptr %t27
  store i1 %t57, ptr %t55
  br label %send_18
send_18:
  %t58 = load i1, ptr %t55
  br i1 %t58, label %then_19, label %endif_21
then_19:
  %t59 = call i32 @up_scope_enter()
  %t60 = load ptr, ptr %t2
  %t61 = load ptr, ptr %t3
  %t62 = call ptr @up_str_concat(ptr %t60, ptr %t61)
  %t63 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t62, i32 %t63)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t62
endif_21:
  %t65 = load ptr, ptr %t2
  %t66 = call i1 @up_str_contains(ptr %t65, ptr @.us_rt_path_core.1)
  store i1 %t66, ptr %t64
  br i1 %t66, label %srhs_22, label %send_23
srhs_22:
  %t67 = load ptr, ptr %t2
  %t68 = call i1 @up_str_contains(ptr %t67, ptr @.us_rt_path_core.2)
  %t69 = xor i1 %t68, true
  store i1 %t69, ptr %t64
  br label %send_23
send_23:
  %t70 = load i1, ptr %t64
  br i1 %t70, label %then_24, label %endif_26
then_24:
  %t71 = call i32 @up_scope_enter()
  %t72 = load ptr, ptr %t2
  %t73 = call ptr @up_str_concat(ptr %t72, ptr @.us_rt_path_core.3)
  %t74 = load ptr, ptr %t3
  %t75 = call ptr @up_str_concat(ptr %t73, ptr %t74)
  %t76 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t75, i32 %t76)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t75
endif_26:
  %t77 = load ptr, ptr %t2
  %t78 = call ptr @up_str_concat(ptr %t77, ptr @.us_rt_path_core.4)
  %t79 = load ptr, ptr %t3
  %t80 = call ptr @up_str_concat(ptr %t78, ptr %t79)
  %t81 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t80, i32 %t81)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t80
}

define internal ptr @up_path_base(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t12 = alloca %UpSpan
  %t14 = alloca i64
  %t15 = alloca i1
  %t24 = alloca i1
  %t32 = alloca i1
  %t44 = alloca i1
  %t45 = alloca i1
  %t61 = alloca i64
  %t63 = alloca i64
  %t86 = alloca i1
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
  call void @up_str_promote(ptr @.us_rt_path_core.5, i32 %t8)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.5
endif_3:
  %t9 = load ptr, ptr %t2
  %t10 = load i64, ptr %t5
  %t11 = call %UpSpan @up_str_read_n(ptr %t9, i64 0, i64 %t10, i32 44, i32 1)
  store %UpSpan %t11, ptr %t12
  %t13 = load i64, ptr %t5
  store i64 %t13, ptr %t14
  br label %wcond_4
wcond_4:
  %t16 = load i64, ptr %t14
  %t17 = icmp sgt i64 %t16, 1
  store i1 %t17, ptr %t15
  br i1 %t17, label %srhs_7, label %send_8
srhs_7:
  %t18 = load %UpSpan, ptr %t12
  %t19 = load i64, ptr %t14
  %t20 = sub i64 %t19, 1
  %t21 = call i64 @up_span_byte_at(%UpSpan %t18, i64 %t20, i32 46, i32 1)
  %t22 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t21)
  store i1 %t22, ptr %t15
  br label %send_8
send_8:
  %t23 = load i1, ptr %t15
  br i1 %t23, label %wbody_5, label %wend_6
wbody_5:
  %t25 = load i64, ptr %t14
  %t26 = icmp eq i64 %t25, 3
  store i1 %t26, ptr %t24
  br i1 %t26, label %srhs_9, label %send_10
srhs_9:
  %t27 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t27)
  %t28 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t27)
  store i1 %t28, ptr %t24
  br label %send_10
send_10:
  %t29 = load i1, ptr %t24
  br i1 %t29, label %then_11, label %endif_13
then_11:
  br label %wend_6
endif_13:
  %t30 = load i64, ptr %t14
  %t31 = sub i64 %t30, 1
  store i64 %t31, ptr %t14
  br label %wcond_4
wend_6:
  %t33 = load i64, ptr %t14
  %t34 = icmp eq i64 %t33, 1
  store i1 %t34, ptr %t32
  br i1 %t34, label %srhs_14, label %send_15
srhs_14:
  %t35 = load %UpSpan, ptr %t12
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 50, i32 1)
  %t37 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t36)
  store i1 %t37, ptr %t32
  br label %send_15
send_15:
  %t38 = load i1, ptr %t32
  br i1 %t38, label %then_16, label %endif_18
then_16:
  %t39 = call i32 @up_scope_enter()
  %t40 = load %UpSpan, ptr %t12
  %t41 = call %UpSpan @up_span_read_n(%UpSpan %t40, i64 0, i64 1, i64 1, i32 51, i32 1)
  %t42 = call ptr @up_span_to_str(%UpSpan %t41)
  %t43 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t42, i32 %t43)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t42
endif_18:
  %t46 = load i64, ptr %t14
  %t47 = icmp eq i64 %t46, 3
  store i1 %t47, ptr %t45
  br i1 %t47, label %srhs_19, label %send_20
srhs_19:
  %t48 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t48)
  %t49 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t48)
  store i1 %t49, ptr %t45
  br label %send_20
send_20:
  %t50 = load i1, ptr %t45
  store i1 %t50, ptr %t44
  br i1 %t50, label %srhs_21, label %send_22
srhs_21:
  %t51 = load %UpSpan, ptr %t12
  %t52 = call i64 @up_span_byte_at(%UpSpan %t51, i64 2, i32 53, i32 1)
  %t53 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t52)
  store i1 %t53, ptr %t44
  br label %send_22
send_22:
  %t54 = load i1, ptr %t44
  br i1 %t54, label %then_23, label %endif_25
then_23:
  %t55 = call i32 @up_scope_enter()
  %t56 = load %UpSpan, ptr %t12
  %t57 = call %UpSpan @up_span_read_n(%UpSpan %t56, i64 0, i64 3, i64 1, i32 54, i32 1)
  %t58 = call ptr @up_span_to_str(%UpSpan %t57)
  %t59 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t58, i32 %t59)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t58
endif_25:
  %t60 = sub i64 0, 1
  store i64 %t60, ptr %t61
  %t62 = load i64, ptr %t14
  store i64 %t62, ptr %t63
  br label %wcond_26
wcond_26:
  %t64 = load i64, ptr %t63
  %t65 = icmp sgt i64 %t64, 0
  br i1 %t65, label %wbody_27, label %wend_28
wbody_27:
  %t66 = load i64, ptr %t63
  %t67 = sub i64 %t66, 1
  store i64 %t67, ptr %t63
  %t68 = load %UpSpan, ptr %t12
  %t69 = load i64, ptr %t63
  %t70 = call i64 @up_span_byte_at(%UpSpan %t68, i64 %t69, i32 60, i32 1)
  %t71 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t70)
  br i1 %t71, label %then_29, label %endif_31
then_29:
  %t72 = load i64, ptr %t63
  store i64 %t72, ptr %t61
  br label %wend_28
endif_31:
  br label %wcond_26
wend_28:
  %t73 = load i64, ptr %t61
  %t74 = icmp sge i64 %t73, 0
  br i1 %t74, label %then_32, label %endif_34
then_32:
  %t75 = call i32 @up_scope_enter()
  %t76 = load %UpSpan, ptr %t12
  %t77 = load i64, ptr %t61
  %t78 = add i64 %t77, 1
  %t79 = load i64, ptr %t14
  %t80 = load i64, ptr %t61
  %t81 = add i64 %t80, 1
  %t82 = sub i64 %t79, %t81
  %t83 = call %UpSpan @up_span_read_n(%UpSpan %t76, i64 %t78, i64 %t82, i64 1, i32 66, i32 1)
  %t84 = call ptr @up_span_to_str(%UpSpan %t83)
  %t85 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t84, i32 %t85)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t84
endif_34:
  %t87 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t88 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t87)
  store i1 %t88, ptr %t86
  br i1 %t88, label %srhs_35, label %send_36
srhs_35:
  %t89 = load i64, ptr %t14
  %t90 = icmp sgt i64 %t89, 2
  store i1 %t90, ptr %t86
  br label %send_36
send_36:
  %t91 = load i1, ptr %t86
  br i1 %t91, label %then_37, label %endif_39
then_37:
  %t92 = call i32 @up_scope_enter()
  %t93 = load %UpSpan, ptr %t12
  %t94 = load i64, ptr %t14
  %t95 = sub i64 %t94, 2
  %t96 = call %UpSpan @up_span_read_n(%UpSpan %t93, i64 2, i64 %t95, i64 1, i32 69, i32 1)
  %t97 = call ptr @up_span_to_str(%UpSpan %t96)
  %t98 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t97, i32 %t98)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t97
endif_39:
  %t99 = load %UpSpan, ptr %t12
  %t100 = load i64, ptr %t14
  %t101 = call %UpSpan @up_span_read_n(%UpSpan %t99, i64 0, i64 %t100, i64 1, i32 71, i32 1)
  %t102 = call ptr @up_span_to_str(%UpSpan %t101)
  %t103 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t102, i32 %t103)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t102
}

define internal ptr @up_path_dir(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t12 = alloca %UpSpan
  %t14 = alloca i64
  %t15 = alloca i1
  %t24 = alloca i1
  %t32 = alloca i1
  %t45 = alloca i64
  %t47 = alloca i64
  %t67 = alloca i1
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
  %t9 = load ptr, ptr %t2
  %t10 = load i64, ptr %t5
  %t11 = call %UpSpan @up_str_read_n(ptr %t9, i64 0, i64 %t10, i32 79, i32 1)
  store %UpSpan %t11, ptr %t12
  %t13 = load i64, ptr %t5
  store i64 %t13, ptr %t14
  br label %wcond_4
wcond_4:
  %t16 = load i64, ptr %t14
  %t17 = icmp sgt i64 %t16, 1
  store i1 %t17, ptr %t15
  br i1 %t17, label %srhs_7, label %send_8
srhs_7:
  %t18 = load %UpSpan, ptr %t12
  %t19 = load i64, ptr %t14
  %t20 = sub i64 %t19, 1
  %t21 = call i64 @up_span_byte_at(%UpSpan %t18, i64 %t20, i32 81, i32 1)
  %t22 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t21)
  store i1 %t22, ptr %t15
  br label %send_8
send_8:
  %t23 = load i1, ptr %t15
  br i1 %t23, label %wbody_5, label %wend_6
wbody_5:
  %t25 = load i64, ptr %t14
  %t26 = icmp eq i64 %t25, 3
  store i1 %t26, ptr %t24
  br i1 %t26, label %srhs_9, label %send_10
srhs_9:
  %t27 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t27)
  %t28 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t27)
  store i1 %t28, ptr %t24
  br label %send_10
send_10:
  %t29 = load i1, ptr %t24
  br i1 %t29, label %then_11, label %endif_13
then_11:
  br label %wend_6
endif_13:
  %t30 = load i64, ptr %t14
  %t31 = sub i64 %t30, 1
  store i64 %t31, ptr %t14
  br label %wcond_4
wend_6:
  %t33 = load i64, ptr %t14
  %t34 = icmp eq i64 %t33, 1
  store i1 %t34, ptr %t32
  br i1 %t34, label %srhs_14, label %send_15
srhs_14:
  %t35 = load %UpSpan, ptr %t12
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 85, i32 1)
  %t37 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t36)
  store i1 %t37, ptr %t32
  br label %send_15
send_15:
  %t38 = load i1, ptr %t32
  br i1 %t38, label %then_16, label %endif_18
then_16:
  %t39 = call i32 @up_scope_enter()
  %t40 = load %UpSpan, ptr %t12
  %t41 = call %UpSpan @up_span_read_n(%UpSpan %t40, i64 0, i64 1, i64 1, i32 86, i32 1)
  %t42 = call ptr @up_span_to_str(%UpSpan %t41)
  %t43 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t42, i32 %t43)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t42
endif_18:
  %t44 = sub i64 0, 1
  store i64 %t44, ptr %t45
  %t46 = load i64, ptr %t14
  store i64 %t46, ptr %t47
  br label %wcond_19
wcond_19:
  %t48 = load i64, ptr %t47
  %t49 = icmp sgt i64 %t48, 0
  br i1 %t49, label %wbody_20, label %wend_21
wbody_20:
  %t50 = load i64, ptr %t47
  %t51 = sub i64 %t50, 1
  store i64 %t51, ptr %t47
  %t52 = load %UpSpan, ptr %t12
  %t53 = load i64, ptr %t47
  %t54 = call i64 @up_span_byte_at(%UpSpan %t52, i64 %t53, i32 92, i32 1)
  %t55 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t54)
  br i1 %t55, label %then_22, label %endif_24
then_22:
  %t56 = load i64, ptr %t47
  store i64 %t56, ptr %t45
  br label %wend_21
endif_24:
  br label %wcond_19
wend_21:
  %t57 = load i64, ptr %t45
  %t58 = icmp eq i64 %t57, 0
  br i1 %t58, label %then_25, label %endif_27
then_25:
  %t59 = call i32 @up_scope_enter()
  %t60 = load %UpSpan, ptr %t12
  %t61 = call %UpSpan @up_span_read_n(%UpSpan %t60, i64 0, i64 1, i64 1, i32 97, i32 1)
  %t62 = call ptr @up_span_to_str(%UpSpan %t61)
  %t63 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t62, i32 %t63)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t62
endif_27:
  %t64 = load i64, ptr %t45
  %t65 = icmp sgt i64 %t64, 0
  br i1 %t65, label %then_28, label %endif_30
then_28:
  %t66 = call i32 @up_scope_enter()
  %t68 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t68)
  %t69 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t68)
  store i1 %t69, ptr %t67
  br i1 %t69, label %srhs_31, label %send_32
srhs_31:
  %t70 = load i64, ptr %t45
  %t71 = icmp eq i64 %t70, 2
  store i1 %t71, ptr %t67
  br label %send_32
send_32:
  %t72 = load i1, ptr %t67
  br i1 %t72, label %then_33, label %endif_35
then_33:
  %t73 = call i32 @up_scope_enter()
  %t74 = load %UpSpan, ptr %t12
  %t75 = call %UpSpan @up_span_read_n(%UpSpan %t74, i64 0, i64 3, i64 1, i32 100, i32 1)
  %t76 = call ptr @up_span_to_str(%UpSpan %t75)
  %t77 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t76, i32 %t77)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t76
endif_35:
  %t78 = load %UpSpan, ptr %t12
  %t79 = load i64, ptr %t45
  %t80 = call %UpSpan @up_span_read_n(%UpSpan %t78, i64 0, i64 %t79, i64 1, i32 102, i32 1)
  %t81 = call ptr @up_span_to_str(%UpSpan %t80)
  %t82 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t81, i32 %t82)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t81
endif_30:
  %t83 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t84 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t83)
  br i1 %t84, label %then_36, label %endif_38
then_36:
  %t85 = call i32 @up_scope_enter()
  %t86 = load %UpSpan, ptr %t12
  %t87 = call %UpSpan @up_span_read_n(%UpSpan %t86, i64 0, i64 2, i64 1, i32 105, i32 1)
  %t88 = call ptr @up_span_to_str(%UpSpan %t87)
  %t89 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t88, i32 %t89)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t88
endif_38:
  %t90 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.7, i32 %t90)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.7
}

define internal ptr @up_path_ext(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca ptr
  %t8 = alloca i64
  %t15 = alloca %UpSpan
  %t17 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t4 = call ptr @up_path_base(ptr %t3)
  call void @up_str_mark_shared(ptr %t4)
  call void @up_str_promote(ptr %t4, i32 %t1)
  store ptr %t4, ptr %t5
  %t6 = load ptr, ptr %t5
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = icmp sle i64 %t9, 1
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.8, i32 %t11)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.8
endif_3:
  %t12 = load ptr, ptr %t5
  %t13 = load i64, ptr %t8
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 116, i32 1)
  store %UpSpan %t14, ptr %t15
  %t16 = load i64, ptr %t8
  store i64 %t16, ptr %t17
  br label %wcond_4
wcond_4:
  %t18 = load i64, ptr %t17
  %t19 = icmp sgt i64 %t18, 1
  br i1 %t19, label %wbody_5, label %wend_6
wbody_5:
  %t20 = load i64, ptr %t17
  %t21 = sub i64 %t20, 1
  store i64 %t21, ptr %t17
  %t22 = load %UpSpan, ptr %t15
  %t23 = load i64, ptr %t17
  %t24 = call i64 @up_span_byte_at(%UpSpan %t22, i64 %t23, i32 120, i32 1)
  %t25 = icmp eq i64 %t24, 46
  br i1 %t25, label %then_7, label %endif_9
then_7:
  %t26 = call i32 @up_scope_enter()
  %t27 = load i64, ptr %t17
  %t28 = load i64, ptr %t8
  %t29 = sub i64 %t28, 1
  %t30 = icmp eq i64 %t27, %t29
  br i1 %t30, label %then_10, label %endif_12
then_10:
  %t31 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.9, i32 %t31)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.9
endif_12:
  %t32 = load %UpSpan, ptr %t15
  %t33 = load i64, ptr %t17
  %t34 = load i64, ptr %t8
  %t35 = load i64, ptr %t17
  %t36 = sub i64 %t34, %t35
  %t37 = call %UpSpan @up_span_read_n(%UpSpan %t32, i64 %t33, i64 %t36, i64 1, i32 122, i32 1)
  %t38 = call ptr @up_span_to_str(%UpSpan %t37)
  %t39 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t38, i32 %t39)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t38
endif_9:
  br label %wcond_4
wend_6:
  %t40 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.10, i32 %t40)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.10
}

define internal ptr @up_path_stem(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca ptr
  %t8 = alloca ptr
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t4 = call ptr @up_path_base(ptr %t3)
  call void @up_str_mark_shared(ptr %t4)
  call void @up_str_promote(ptr %t4, i32 %t1)
  store ptr %t4, ptr %t5
  %t6 = load ptr, ptr %t5
  call void @up_str_mark_shared(ptr %t6)
  %t7 = call ptr @up_path_ext(ptr %t6)
  call void @up_str_mark_shared(ptr %t7)
  call void @up_str_promote(ptr %t7, i32 %t1)
  store ptr %t7, ptr %t8
  %t9 = load ptr, ptr %t8
  %t10 = call i64 @up_str_len(ptr %t9)
  %t11 = icmp eq i64 %t10, 0
  br i1 %t11, label %then_1, label %endif_3
then_1:
  %t12 = load ptr, ptr %t5
  %t13 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t12, i32 %t13)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t12
endif_3:
  %t14 = load ptr, ptr %t5
  %t15 = load ptr, ptr %t5
  %t16 = call i64 @up_str_len(ptr %t15)
  %t17 = load ptr, ptr %t8
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = sub i64 %t16, %t18
  %t20 = call %UpSpan @up_str_read_n(ptr %t14, i64 0, i64 %t19, i32 134, i32 1)
  %t21 = call ptr @up_span_to_str(%UpSpan %t20)
  %t22 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t21, i32 %t22)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t21
}

define internal ptr @up_path_clean(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t9 = alloca ptr
  %t10 = alloca ptr
  %t12 = alloca ptr
  %t16 = alloca i1
  %t52 = alloca i1
  %t55 = alloca i1
  %t88 = alloca i1
  %t92 = alloca i1
  %t102 = alloca i1
  %t105 = alloca i64
  %t107 = alloca i64
  %t110 = alloca i64
  %t111 = alloca i64
  %t120 = alloca ptr
  %t121 = alloca i1
  %t133 = alloca i1
  %t177 = alloca i64
  %t183 = alloca i64
  %t184 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  %t5 = icmp eq i64 %t4, 0
  br i1 %t5, label %then_1, label %endif_3
then_1:
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.11, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.11
endif_3:
  %t7 = load ptr, ptr %t2
  %t8 = call ptr @up_str_replace(ptr %t7, ptr @.us_rt_path_core.12, ptr @.us_rt_path_core.13)
  call void @up_str_promote(ptr %t8, i32 %t1)
  store ptr %t8, ptr %t9
  store ptr @.us_rt_path_core.14, ptr %t10
  %t11 = load ptr, ptr %t9
  call void @up_str_mark_shared(ptr %t11)
  call void @up_str_promote(ptr %t11, i32 %t1)
  store ptr %t11, ptr %t12
  %t13 = load ptr, ptr %t9
  call void @up_str_mark_shared(ptr %t13)
  %t14 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t13)
  br i1 %t14, label %then_4, label %else_5
then_4:
  %t15 = call i32 @up_scope_enter()
  %t17 = load ptr, ptr %t9
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = icmp sge i64 %t18, 3
  store i1 %t19, ptr %t16
  br i1 %t19, label %srhs_7, label %send_8
srhs_7:
  %t20 = load ptr, ptr %t9
  %t21 = call i64 @up_str_byte_at_i64(ptr %t20, i64 2)
  %t22 = icmp eq i64 %t21, 47
  store i1 %t22, ptr %t16
  br label %send_8
send_8:
  %t23 = load i1, ptr %t16
  br i1 %t23, label %then_9, label %else_10
then_9:
  %t24 = call i32 @up_scope_enter()
  %t25 = load ptr, ptr %t9
  %t26 = call %UpSpan @up_str_read_n(ptr %t25, i64 0, i64 3, i32 146, i32 1)
  %t27 = call ptr @up_span_to_str(%UpSpan %t26)
  %t28 = load ptr, ptr %t10
  %t29 = call ptr @up_str_overwrite(ptr %t28, ptr %t27, i32 %t1, i1 0)
  store ptr %t29, ptr %t10
  %t30 = load ptr, ptr %t9
  %t31 = load ptr, ptr %t9
  %t32 = call i64 @up_str_len(ptr %t31)
  %t33 = sub i64 %t32, 3
  %t34 = call %UpSpan @up_str_read_n(ptr %t30, i64 3, i64 %t33, i32 147, i32 1)
  %t35 = call ptr @up_span_to_str(%UpSpan %t34)
  %t36 = load ptr, ptr %t12
  %t37 = call ptr @up_str_overwrite(ptr %t36, ptr %t35, i32 %t1, i1 0)
  store ptr %t37, ptr %t12
  call void @up_scope_exit(i32 %t24)
  br label %endif_11
else_10:
  %t38 = call i32 @up_scope_enter()
  %t39 = load ptr, ptr %t9
  %t40 = call %UpSpan @up_str_read_n(ptr %t39, i64 0, i64 2, i32 149, i32 1)
  %t41 = call ptr @up_span_to_str(%UpSpan %t40)
  %t42 = load ptr, ptr %t10
  %t43 = call ptr @up_str_overwrite(ptr %t42, ptr %t41, i32 %t1, i1 0)
  store ptr %t43, ptr %t10
  %t44 = load ptr, ptr %t9
  %t45 = load ptr, ptr %t9
  %t46 = call i64 @up_str_len(ptr %t45)
  %t47 = sub i64 %t46, 2
  %t48 = call %UpSpan @up_str_read_n(ptr %t44, i64 2, i64 %t47, i32 150, i32 1)
  %t49 = call ptr @up_span_to_str(%UpSpan %t48)
  %t50 = load ptr, ptr %t12
  %t51 = call ptr @up_str_overwrite(ptr %t50, ptr %t49, i32 %t1, i1 0)
  store ptr %t51, ptr %t12
  call void @up_scope_exit(i32 %t38)
  br label %endif_11
endif_11:
  call void @up_scope_exit(i32 %t15)
  br label %endif_6
else_5:
  %t53 = load ptr, ptr %t9
  %t54 = call i1 @up_str_starts_with(ptr %t53, ptr @.us_rt_path_core.15)
  store i1 %t54, ptr %t52
  br i1 %t54, label %srhs_12, label %send_13
srhs_12:
  %t56 = load ptr, ptr %t9
  %t57 = call i64 @up_str_len(ptr %t56)
  %t58 = icmp eq i64 %t57, 2
  store i1 %t58, ptr %t55
  br i1 %t58, label %send_15, label %srhs_14
srhs_14:
  %t59 = load ptr, ptr %t9
  %t60 = call i64 @up_str_byte_at_i64(ptr %t59, i64 2)
  %t61 = icmp ne i64 %t60, 47
  store i1 %t61, ptr %t55
  br label %send_15
send_15:
  %t62 = load i1, ptr %t55
  store i1 %t62, ptr %t52
  br label %send_13
send_13:
  %t63 = load i1, ptr %t52
  br i1 %t63, label %then_16, label %else_17
then_16:
  %t64 = call i32 @up_scope_enter()
  %t65 = load ptr, ptr %t10
  %t66 = call ptr @up_str_overwrite(ptr %t65, ptr @.us_rt_path_core.16, i32 %t1, i1 0)
  store ptr %t66, ptr %t10
  %t67 = load ptr, ptr %t9
  %t68 = load ptr, ptr %t9
  %t69 = call i64 @up_str_len(ptr %t68)
  %t70 = sub i64 %t69, 2
  %t71 = call %UpSpan @up_str_read_n(ptr %t67, i64 2, i64 %t70, i32 154, i32 1)
  %t72 = call ptr @up_span_to_str(%UpSpan %t71)
  %t73 = load ptr, ptr %t12
  %t74 = call ptr @up_str_overwrite(ptr %t73, ptr %t72, i32 %t1, i1 0)
  store ptr %t74, ptr %t12
  call void @up_scope_exit(i32 %t64)
  br label %endif_18
else_17:
  %t75 = load ptr, ptr %t9
  %t76 = call i1 @up_str_starts_with(ptr %t75, ptr @.us_rt_path_core.17)
  br i1 %t76, label %then_19, label %endif_21
then_19:
  %t77 = call i32 @up_scope_enter()
  %t78 = load ptr, ptr %t10
  %t79 = call ptr @up_str_overwrite(ptr %t78, ptr @.us_rt_path_core.18, i32 %t1, i1 0)
  store ptr %t79, ptr %t10
  %t80 = load ptr, ptr %t9
  %t81 = load ptr, ptr %t9
  %t82 = call i64 @up_str_len(ptr %t81)
  %t83 = sub i64 %t82, 1
  %t84 = call %UpSpan @up_str_read_n(ptr %t80, i64 1, i64 %t83, i32 157, i32 1)
  %t85 = call ptr @up_span_to_str(%UpSpan %t84)
  %t86 = load ptr, ptr %t12
  %t87 = call ptr @up_str_overwrite(ptr %t86, ptr %t85, i32 %t1, i1 0)
  store ptr %t87, ptr %t12
  call void @up_scope_exit(i32 %t77)
  br label %endif_21
endif_21:
  br label %endif_18
endif_18:
  br label %endif_6
endif_6:
  %t89 = load ptr, ptr %t10
  %t91 = call i32 @up_str_cmp(ptr %t89, ptr @.us_rt_path_core.19)
  %t90 = icmp ne i32 %t91, 0
  store i1 %t90, ptr %t88
  br i1 %t90, label %srhs_22, label %send_23
srhs_22:
  %t93 = load ptr, ptr %t10
  %t94 = call i64 @up_str_len(ptr %t93)
  %t95 = icmp eq i64 %t94, 2
  store i1 %t95, ptr %t92
  br i1 %t95, label %srhs_24, label %send_25
srhs_24:
  %t96 = load ptr, ptr %t10
  %t97 = call i64 @up_str_byte_at_i64(ptr %t96, i64 1)
  %t98 = icmp eq i64 %t97, 58
  store i1 %t98, ptr %t92
  br label %send_25
send_25:
  %t99 = load i1, ptr %t92
  %t100 = xor i1 %t99, true
  store i1 %t100, ptr %t88
  br label %send_23
send_23:
  %t101 = load i1, ptr %t88
  store i1 %t101, ptr %t102
  %t103 = load ptr, ptr %t12
  %t104 = call i64 @up_str_split(ptr %t103, ptr @.us_rt_path_core.20)
  store i64 %t104, ptr %t105
  %t106 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 2, i32 161, i32 1)
  store i64 %t106, ptr %t107
  %t108 = load i64, ptr %t105
  %t109 = call i64 @up_list_len(i64 %t108, i32 162, i32 1)
  store i64 0, ptr %t110
  br label %fcond_26
fcond_26:
  %t112 = load i64, ptr %t110
  %t113 = icmp slt i64 %t112, %t109
  br i1 %t113, label %fbody_27, label %fend_29
fbody_27:
  store i64 %t112, ptr %t111
  %t114 = call i32 @up_scope_enter()
  %t115 = load i64, ptr %t105
  %t116 = load i64, ptr %t111
  %t117 = call ptr @up_list_elem_ptr_8(i64 %t115, i64 %t116, i32 163, i32 1)
  %t118 = load i64, ptr %t117, !tbaa !20
  %t119 = inttoptr i64 %t118 to ptr
  call void @up_str_mark_shared(ptr %t119)
  call void @up_str_promote(ptr %t119, i32 %t114)
  store ptr %t119, ptr %t120
  %t122 = load ptr, ptr %t120
  %t124 = call i32 @up_str_cmp(ptr %t122, ptr @.us_rt_path_core.21)
  %t123 = icmp eq i32 %t124, 0
  store i1 %t123, ptr %t121
  br i1 %t123, label %send_31, label %srhs_30
srhs_30:
  %t125 = load ptr, ptr %t120
  %t127 = call i32 @up_str_cmp(ptr %t125, ptr @.us_rt_path_core.22)
  %t126 = icmp eq i32 %t127, 0
  store i1 %t126, ptr %t121
  br label %send_31
send_31:
  %t128 = load i1, ptr %t121
  br i1 %t128, label %then_32, label %endif_34
then_32:
  call void @up_scope_exit(i32 %t114)
  br label %fstep_28
endif_34:
  %t129 = load ptr, ptr %t120
  %t131 = call i32 @up_str_cmp(ptr %t129, ptr @.us_rt_path_core.23)
  %t130 = icmp eq i32 %t131, 0
  br i1 %t130, label %then_35, label %endif_37
then_35:
  %t132 = call i32 @up_scope_enter()
  %t134 = load i64, ptr %t107
  %t135 = call i64 @up_list_len(i64 %t134, i32 166, i32 1)
  %t136 = icmp sgt i64 %t135, 0
  store i1 %t136, ptr %t133
  br i1 %t136, label %srhs_38, label %send_39
srhs_38:
  %t137 = load i64, ptr %t107
  %t138 = load i64, ptr %t107
  %t139 = call i64 @up_list_len(i64 %t138, i32 166, i32 1)
  %t140 = sub i64 %t139, 1
  %t141 = call ptr @up_list_elem_ptr_8(i64 %t137, i64 %t140, i32 166, i32 1)
  %t142 = load i64, ptr %t141, !tbaa !20
  %t143 = inttoptr i64 %t142 to ptr
  %t145 = call i32 @up_str_cmp(ptr %t143, ptr @.us_rt_path_core.24)
  %t144 = icmp ne i32 %t145, 0
  store i1 %t144, ptr %t133
  br label %send_39
send_39:
  %t146 = load i1, ptr %t133
  br i1 %t146, label %then_40, label %else_41
then_40:
  %t147 = call i32 @up_scope_enter()
  %t148 = load i64, ptr %t107
  %t149 = call ptr @up_list_pop_slot(i64 %t148, i32 167, i32 1)
  %t150 = load i64, ptr %t149, !tbaa !20
  %t151 = inttoptr i64 %t150 to ptr
  call void @up_str_demote_if_unique(ptr %t151)
  call void @up_scope_exit(i32 %t147)
  br label %endif_42
else_41:
  %t152 = load i1, ptr %t102
  %t153 = xor i1 %t152, true
  br i1 %t153, label %then_43, label %endif_45
then_43:
  %t154 = load i64, ptr %t107
  %t155 = ptrtoint ptr @.us_rt_path_core.25 to i64
  %t156 = call i32 @up_handle_owner_scope(i64 %t154)
  call void @up_str_promote(ptr @.us_rt_path_core.25, i32 %t156)
  %t157 = call ptr @up_list_push_slot(i64 %t154, i32 169, i32 1)
  store i64 %t155, ptr %t157, !tbaa !20
  br label %endif_45
endif_45:
  br label %endif_42
endif_42:
  call void @up_scope_exit(i32 %t114)
  br label %fstep_28
endif_37:
  %t158 = load i64, ptr %t107
  %t159 = load ptr, ptr %t120
  %t160 = ptrtoint ptr %t159 to i64
  store ptr null, ptr %t120
  %t161 = call i32 @up_handle_owner_scope(i64 %t158)
  call void @up_str_promote(ptr %t159, i32 %t161)
  %t162 = call ptr @up_list_push_slot(i64 %t158, i32 173, i32 1)
  store i64 %t160, ptr %t162, !tbaa !20
  call void @up_scope_exit(i32 %t114)
  br label %fstep_28
fstep_28:
  %t163 = load i64, ptr %t110
  %t164 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t163, i64 1)
  %t165 = extractvalue {i64, i1} %t164, 0
  %t166 = extractvalue {i64, i1} %t164, 1
  store i64 %t165, ptr %t110
  br i1 %t166, label %fend_29, label %fcond_26
fend_29:
  %t167 = load i64, ptr %t107
  %t168 = call i64 @up_list_len(i64 %t167, i32 175, i32 1)
  %t169 = icmp eq i64 %t168, 0
  br i1 %t169, label %then_46, label %endif_48
then_46:
  %t170 = load ptr, ptr %t10
  %t172 = call i32 @up_str_cmp(ptr %t170, ptr @.us_rt_path_core.26)
  %t171 = icmp ne i32 %t172, 0
  br i1 %t171, label %then_49, label %endif_51
then_49:
  %t173 = load ptr, ptr %t10
  %t174 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t173, i32 %t174)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t173
endif_51:
  %t175 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_path_core.27, i32 %t175)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_path_core.27
endif_48:
  %t176 = call i64 @up_strbuf_new()
  store i64 %t176, ptr %t177
  %t178 = load i64, ptr %t177
  %t179 = load ptr, ptr %t10
  %t180 = call i64 @up_strbuf_append(i64 %t178, ptr %t179)
  %t181 = load i64, ptr %t107
  %t182 = call i64 @up_list_len(i64 %t181, i32 181, i32 1)
  store i64 0, ptr %t183
  br label %fcond_52
fcond_52:
  %t185 = load i64, ptr %t183
  %t186 = icmp slt i64 %t185, %t182
  br i1 %t186, label %fbody_53, label %fend_55
fbody_53:
  store i64 %t185, ptr %t184
  %t187 = load i64, ptr %t184
  %t188 = icmp sgt i64 %t187, 0
  br i1 %t188, label %then_56, label %endif_58
then_56:
  %t189 = load i64, ptr %t177
  %t190 = call i64 @up_strbuf_append(i64 %t189, ptr @.us_rt_path_core.28)
  br label %endif_58
endif_58:
  %t191 = load i64, ptr %t177
  %t192 = load i64, ptr %t107
  %t193 = load i64, ptr %t184
  %t194 = call ptr @up_list_elem_ptr_8(i64 %t192, i64 %t193, i32 183, i32 1)
  %t195 = load i64, ptr %t194, !tbaa !20
  %t196 = inttoptr i64 %t195 to ptr
  %t197 = call i64 @up_strbuf_append(i64 %t191, ptr %t196)
  br label %fstep_54
fstep_54:
  %t198 = load i64, ptr %t183
  %t199 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t198, i64 1)
  %t200 = extractvalue {i64, i1} %t199, 0
  %t201 = extractvalue {i64, i1} %t199, 1
  store i64 %t200, ptr %t183
  br i1 %t201, label %fend_55, label %fcond_52
fend_55:
  %t202 = load i64, ptr %t177
  %t203 = call ptr @up_strbuf_str(i64 %t202)
  %t204 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t203, i32 %t204)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t203
}

define internal i1 @up_path_is_abs(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t4 = alloca i64
  %t10 = alloca i1
  %t11 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = icmp eq i64 %t5, 0
  br i1 %t6, label %then_1, label %endif_3
then_1:
  ret i1 false
endif_3:
  %t7 = load ptr, ptr %t1
  %t8 = call i64 @up_str_byte_at_i64(ptr %t7, i64 0)
  %t9 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t8)
  br i1 %t9, label %then_4, label %endif_6
then_4:
  ret i1 true
endif_6:
  %t12 = load i64, ptr %t4
  %t13 = icmp sge i64 %t12, 3
  store i1 %t13, ptr %t11
  br i1 %t13, label %srhs_7, label %send_8
srhs_7:
  %t14 = load ptr, ptr %t1
  call void @up_str_mark_shared(ptr %t14)
  %t15 = call i1 @up_rt_path_core_rtHasWinDrive(ptr %t14)
  store i1 %t15, ptr %t11
  br label %send_8
send_8:
  %t16 = load i1, ptr %t11
  store i1 %t16, ptr %t10
  br i1 %t16, label %srhs_9, label %send_10
srhs_9:
  %t17 = load ptr, ptr %t1
  %t18 = call i64 @up_str_byte_at_i64(ptr %t17, i64 2)
  %t19 = call i1 @up_rt_path_core_rtIsPathSep(i64 %t18)
  store i1 %t19, ptr %t10
  br label %send_10
send_10:
  %t20 = load i1, ptr %t10
  br i1 %t20, label %then_11, label %endif_13
then_11:
  ret i1 true
endif_13:
  ret i1 false
}

; === Self-hosted runtime module: runtime/up/str_core.up ===
@.us_rt_str_core.1 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.2 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.3 = private unnamed_addr constant [42 x i8] c"E_OOM: strings.repeat exceeds 256MB limit\00", align 1
@.us_rt_str_core.4 = private unnamed_addr constant [43 x i8] c"E_OOM: strings.padLeft exceeds 256MB limit\00", align 1
@.us_rt_str_core.5 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.6 = private unnamed_addr constant [43 x i8] c"E_OOM: strings.padLeft exceeds 256MB limit\00", align 1
@.us_rt_str_core.7 = private unnamed_addr constant [44 x i8] c"E_OOM: strings.padRight exceeds 256MB limit\00", align 1
@.us_rt_str_core.8 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.9 = private unnamed_addr constant [44 x i8] c"E_OOM: strings.padRight exceeds 256MB limit\00", align 1
@.us_rt_str_core.10 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.11 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.12 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.13 = private unnamed_addr constant [2 x i8] c"0\00", align 1
@.us_rt_str_core.14 = private unnamed_addr constant [17 x i8] c"0123456789abcdef\00", align 1
@.us_rt_str_core.15 = private unnamed_addr constant [17 x i8] c"0123456789ABCDEF\00", align 1
@.us_rt_str_core.16 = private unnamed_addr constant [38 x i8] c"E_OOM: format width exceeds 1MB limit\00", align 1
@.us_rt_str_core.17 = private unnamed_addr constant [38 x i8] c"E_OOM: format width exceeds 1MB limit\00", align 1
@.us_rt_str_core.18 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.19 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.20 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.21 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.22 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.23 = private unnamed_addr constant [3 x i8] c"0b\00", align 1
@.us_rt_str_core.24 = private unnamed_addr constant [3 x i8] c"0o\00", align 1
@.us_rt_str_core.25 = private unnamed_addr constant [3 x i8] c"0x\00", align 1
@.us_rt_str_core.26 = private unnamed_addr constant [3 x i8] c"0X\00", align 1
@.us_rt_str_core.27 = private unnamed_addr constant [38 x i8] c"E_OOM: format width exceeds 1MB limit\00", align 1
@.us_rt_str_core.28 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.29 = private unnamed_addr constant [3 x i8] c"10\00", align 1
@.us_rt_str_core.30 = private unnamed_addr constant [4 x i8] c"10.\00", align 1
@.us_rt_str_core.31 = private unnamed_addr constant [2 x i8] c"e\00", align 1
@.us_rt_str_core.32 = private unnamed_addr constant [2 x i8] c"E\00", align 1
@.us_rt_str_core.33 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.34 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.35 = private unnamed_addr constant [2 x i8] c"0\00", align 1
@.us_rt_str_core.36 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.37 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.38 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.39 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.40 = private unnamed_addr constant [2 x i8] c".\00", align 1
@.us_rt_str_core.41 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.us_rt_str_core.42 = private unnamed_addr constant [2 x i8] c"-\00", align 1
@.us_rt_str_core.43 = private unnamed_addr constant [2 x i8] c"+\00", align 1
@.us_rt_str_core.44 = private unnamed_addr constant [2 x i8] c" \00", align 1
@.us_rt_str_core.45 = private unnamed_addr constant [3 x i8] c"0b\00", align 1
@.us_rt_str_core.46 = private unnamed_addr constant [3 x i8] c"0o\00", align 1
@.us_rt_str_core.47 = private unnamed_addr constant [3 x i8] c"0x\00", align 1
@.us_rt_str_core.48 = private unnamed_addr constant [3 x i8] c"0X\00", align 1

define internal i64 @up_rt_str_core_rtStringsUtf8CharCount(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t4 = alloca i64
  %t10 = alloca %UpSpan
  %t11 = alloca i64
  %t12 = alloca i64
  %t19 = alloca i64
  %t26 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = icmp eq i64 %t5, 0
  br i1 %t6, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t7 = load ptr, ptr %t1
  %t8 = load i64, ptr %t4
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 10, i32 1)
  store %UpSpan %t9, ptr %t10
  store i64 0, ptr %t11
  store i64 0, ptr %t12
  br label %wcond_4
wcond_4:
  %t13 = load i64, ptr %t12
  %t14 = load i64, ptr %t4
  %t15 = icmp slt i64 %t13, %t14
  br i1 %t15, label %wbody_5, label %wend_6
wbody_5:
  %t16 = load %UpSpan, ptr %t10
  %t17 = load i64, ptr %t12
  %t18 = call i64 @up_span_byte_at(%UpSpan %t16, i64 %t17, i32 14, i32 1)
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t19
  %t21 = icmp slt i64 %t20, 128
  br i1 %t21, label %then_7, label %else_8
then_7:
  %t22 = load i64, ptr %t12
  %t23 = add i64 %t22, 1
  store i64 %t23, ptr %t12
  br label %endif_9
else_8:
  %t24 = load i64, ptr %t19
  %t25 = call i64 @up_strings_utf8_byte_len(i64 %t24)
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t12
  %t28 = load i64, ptr %t26
  %t29 = add i64 %t27, %t28
  %t30 = load i64, ptr %t4
  %t31 = icmp sgt i64 %t29, %t30
  br i1 %t31, label %then_10, label %endif_12
then_10:
  %t32 = load i64, ptr %t4
  %t33 = load i64, ptr %t12
  %t34 = sub i64 %t32, %t33
  store i64 %t34, ptr %t26
  br label %endif_12
endif_12:
  %t35 = load i64, ptr %t26
  %t36 = load i64, ptr %t12
  %t37 = add i64 %t36, %t35
  store i64 %t37, ptr %t12
  br label %endif_9
endif_9:
  %t38 = load i64, ptr %t11
  %t39 = add i64 %t38, 1
  store i64 %t39, ptr %t11
  br label %wcond_4
wend_6:
  %t40 = load i64, ptr %t11
  ret i64 %t40
}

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
  %t5 = call i64 @up_list_len(i64 %t4, i32 30, i32 1)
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
  %t25 = call ptr @up_list_elem_ptr_8(i64 %t23, i64 %t24, i32 35, i32 1)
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
  %t18 = call i64 @up_checked_sdiv(i64 %t16, i64 %t17, i32 46, i32 27)
  %t19 = icmp sgt i64 %t15, %t18
  br i1 %t19, label %then_6, label %endif_8
then_6:
  %t20 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.3, i32 47, i32 1)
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
  %t16 = alloca ptr
  %t24 = alloca i64
  %t40 = alloca i64
  %t48 = alloca i64
  %t50 = alloca i64
  %t51 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  store ptr %p2, ptr %t4
  %t5 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t5)
  %t6 = call i64 @up_rt_str_core_rtStringsUtf8CharCount(ptr %t5)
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
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.4, i32 62, i32 1)
  unreachable
endif_6:
  store ptr @.us_rt_str_core.5, ptr %t16
  %t17 = load ptr, ptr %t4
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = icmp sgt i64 %t18, 0
  br i1 %t19, label %then_7, label %endif_9
then_7:
  %t20 = call i32 @up_scope_enter()
  %t21 = load ptr, ptr %t4
  %t22 = call i64 @up_str_byte_at_i64(ptr %t21, i64 0)
  %t23 = call i64 @up_strings_utf8_byte_len(i64 %t22)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t24
  %t26 = load ptr, ptr %t4
  %t27 = call i64 @up_str_len(ptr %t26)
  %t28 = icmp sgt i64 %t25, %t27
  br i1 %t28, label %then_10, label %endif_12
then_10:
  %t29 = load ptr, ptr %t4
  %t30 = call i64 @up_str_len(ptr %t29)
  store i64 %t30, ptr %t24
  br label %endif_12
endif_12:
  %t31 = load ptr, ptr %t4
  %t32 = load i64, ptr %t24
  %t33 = call %UpSpan @up_str_read_n(ptr %t31, i64 0, i64 %t32, i32 68, i32 1)
  %t34 = call ptr @up_span_to_str(%UpSpan %t33)
  %t35 = load ptr, ptr %t16
  %t36 = call ptr @up_str_overwrite(ptr %t35, ptr %t34, i32 %t1, i1 0)
  store ptr %t36, ptr %t16
  call void @up_scope_exit(i32 %t20)
  br label %endif_9
endif_9:
  %t37 = load i64, ptr %t3
  %t38 = load i64, ptr %t7
  %t39 = sub i64 %t37, %t38
  store i64 %t39, ptr %t40
  %t41 = load i64, ptr %t40
  %t42 = load ptr, ptr %t16
  %t43 = call i64 @up_str_len(ptr %t42)
  %t44 = call i64 @up_checked_sdiv(i64 268435456, i64 %t43, i32 71, i32 34)
  %t45 = icmp sgt i64 %t41, %t44
  br i1 %t45, label %then_13, label %endif_15
then_13:
  %t46 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.6, i32 72, i32 1)
  unreachable
endif_15:
  %t47 = call i64 @up_strbuf_new()
  store i64 %t47, ptr %t48
  %t49 = load i64, ptr %t40
  store i64 0, ptr %t50
  br label %fcond_16
fcond_16:
  %t52 = load i64, ptr %t50
  %t53 = icmp slt i64 %t52, %t49
  br i1 %t53, label %fbody_17, label %fend_19
fbody_17:
  store i64 %t52, ptr %t51
  %t54 = load i64, ptr %t48
  %t55 = load ptr, ptr %t16
  %t56 = call i64 @up_strbuf_append(i64 %t54, ptr %t55)
  br label %fstep_18
fstep_18:
  %t57 = load i64, ptr %t50
  %t58 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t57, i64 1)
  %t59 = extractvalue {i64, i1} %t58, 0
  %t60 = extractvalue {i64, i1} %t58, 1
  store i64 %t59, ptr %t50
  br i1 %t60, label %fend_19, label %fcond_16
fend_19:
  %t61 = load i64, ptr %t48
  %t62 = load ptr, ptr %t2
  %t63 = call i64 @up_strbuf_append(i64 %t61, ptr %t62)
  %t64 = load i64, ptr %t48
  %t65 = call ptr @up_strbuf_str(i64 %t64)
  %t66 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t65, i32 %t66)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t65
}

define internal ptr @up_strings_pad_right(ptr %p0, i64 %p1, ptr %p2) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t4 = alloca ptr
  %t7 = alloca i64
  %t16 = alloca ptr
  %t24 = alloca i64
  %t40 = alloca i64
  %t48 = alloca i64
  %t53 = alloca i64
  %t54 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  store ptr %p2, ptr %t4
  %t5 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t5)
  %t6 = call i64 @up_rt_str_core_rtStringsUtf8CharCount(ptr %t5)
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
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.7, i32 88, i32 1)
  unreachable
endif_6:
  store ptr @.us_rt_str_core.8, ptr %t16
  %t17 = load ptr, ptr %t4
  %t18 = call i64 @up_str_len(ptr %t17)
  %t19 = icmp sgt i64 %t18, 0
  br i1 %t19, label %then_7, label %endif_9
then_7:
  %t20 = call i32 @up_scope_enter()
  %t21 = load ptr, ptr %t4
  %t22 = call i64 @up_str_byte_at_i64(ptr %t21, i64 0)
  %t23 = call i64 @up_strings_utf8_byte_len(i64 %t22)
  store i64 %t23, ptr %t24
  %t25 = load i64, ptr %t24
  %t26 = load ptr, ptr %t4
  %t27 = call i64 @up_str_len(ptr %t26)
  %t28 = icmp sgt i64 %t25, %t27
  br i1 %t28, label %then_10, label %endif_12
then_10:
  %t29 = load ptr, ptr %t4
  %t30 = call i64 @up_str_len(ptr %t29)
  store i64 %t30, ptr %t24
  br label %endif_12
endif_12:
  %t31 = load ptr, ptr %t4
  %t32 = load i64, ptr %t24
  %t33 = call %UpSpan @up_str_read_n(ptr %t31, i64 0, i64 %t32, i32 94, i32 1)
  %t34 = call ptr @up_span_to_str(%UpSpan %t33)
  %t35 = load ptr, ptr %t16
  %t36 = call ptr @up_str_overwrite(ptr %t35, ptr %t34, i32 %t1, i1 0)
  store ptr %t36, ptr %t16
  call void @up_scope_exit(i32 %t20)
  br label %endif_9
endif_9:
  %t37 = load i64, ptr %t3
  %t38 = load i64, ptr %t7
  %t39 = sub i64 %t37, %t38
  store i64 %t39, ptr %t40
  %t41 = load i64, ptr %t40
  %t42 = load ptr, ptr %t16
  %t43 = call i64 @up_str_len(ptr %t42)
  %t44 = call i64 @up_checked_sdiv(i64 268435456, i64 %t43, i32 97, i32 34)
  %t45 = icmp sgt i64 %t41, %t44
  br i1 %t45, label %then_13, label %endif_15
then_13:
  %t46 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.9, i32 98, i32 1)
  unreachable
endif_15:
  %t47 = call i64 @up_strbuf_new()
  store i64 %t47, ptr %t48
  %t49 = load i64, ptr %t48
  %t50 = load ptr, ptr %t2
  %t51 = call i64 @up_strbuf_append(i64 %t49, ptr %t50)
  %t52 = load i64, ptr %t40
  store i64 0, ptr %t53
  br label %fcond_16
fcond_16:
  %t55 = load i64, ptr %t53
  %t56 = icmp slt i64 %t55, %t52
  br i1 %t56, label %fbody_17, label %fend_19
fbody_17:
  store i64 %t55, ptr %t54
  %t57 = load i64, ptr %t48
  %t58 = load ptr, ptr %t16
  %t59 = call i64 @up_strbuf_append(i64 %t57, ptr %t58)
  br label %fstep_18
fstep_18:
  %t60 = load i64, ptr %t53
  %t61 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t60, i64 1)
  %t62 = extractvalue {i64, i1} %t61, 0
  %t63 = extractvalue {i64, i1} %t61, 1
  store i64 %t62, ptr %t53
  br i1 %t63, label %fend_19, label %fcond_16
fend_19:
  %t64 = load i64, ptr %t48
  %t65 = call ptr @up_strbuf_str(i64 %t64)
  %t66 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t65, i32 %t66)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t65
}

define internal ptr @up_strings_reverse(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t13 = alloca %UpSpan
  %t15 = alloca i64
  %t17 = alloca i64
  %t22 = alloca i64
  %t23 = alloca i64
  %t24 = alloca i1
  %t25 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = load ptr, ptr %t2
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t5
  %t7 = icmp sle i64 %t6, 1
  br i1 %t7, label %then_1, label %endif_3
then_1:
  %t8 = load ptr, ptr %t2
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t8, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t8
endif_3:
  %t10 = load ptr, ptr %t2
  %t11 = load i64, ptr %t5
  %t12 = call %UpSpan @up_str_read_n(ptr %t10, i64 0, i64 %t11, i32 113, i32 1)
  store %UpSpan %t12, ptr %t13
  %t14 = call i64 @up_strbuf_new()
  store i64 %t14, ptr %t15
  %t16 = load i64, ptr %t5
  store i64 %t16, ptr %t17
  br label %wcond_4
wcond_4:
  %t18 = load i64, ptr %t17
  %t19 = icmp sgt i64 %t18, 0
  br i1 %t19, label %wbody_5, label %wend_6
wbody_5:
  %t20 = load i64, ptr %t17
  %t21 = sub i64 %t20, 1
  store i64 %t21, ptr %t22
  store i64 0, ptr %t23
  br label %wcond_7
wcond_7:
  %t26 = load i64, ptr %t22
  %t27 = icmp sgt i64 %t26, 0
  store i1 %t27, ptr %t25
  br i1 %t27, label %srhs_10, label %send_11
srhs_10:
  %t28 = load i64, ptr %t23
  %t29 = icmp slt i64 %t28, 3
  store i1 %t29, ptr %t25
  br label %send_11
send_11:
  %t30 = load i1, ptr %t25
  store i1 %t30, ptr %t24
  br i1 %t30, label %srhs_12, label %send_13
srhs_12:
  %t31 = load %UpSpan, ptr %t13
  %t32 = load i64, ptr %t22
  %t33 = call i64 @up_span_byte_at(%UpSpan %t31, i64 %t32, i32 119, i32 1)
  %t34 = and i64 %t33, 192
  %t35 = icmp eq i64 %t34, 128
  store i1 %t35, ptr %t24
  br label %send_13
send_13:
  %t36 = load i1, ptr %t24
  br i1 %t36, label %wbody_8, label %wend_9
wbody_8:
  %t37 = load i64, ptr %t22
  %t38 = sub i64 %t37, 1
  store i64 %t38, ptr %t22
  %t39 = load i64, ptr %t23
  %t40 = add i64 %t39, 1
  store i64 %t40, ptr %t23
  br label %wcond_7
wend_9:
  %t41 = load i64, ptr %t15
  %t42 = load %UpSpan, ptr %t13
  %t43 = load i64, ptr %t22
  %t44 = load i64, ptr %t17
  %t45 = load i64, ptr %t22
  %t46 = sub i64 %t44, %t45
  %t47 = call %UpSpan @up_span_read_n(%UpSpan %t42, i64 %t43, i64 %t46, i64 1, i32 123, i32 1)
  %t48 = call i64 @up_strbuf_append_span(i64 %t41, %UpSpan %t47)
  %t49 = load i64, ptr %t22
  store i64 %t49, ptr %t17
  br label %wcond_4
wend_6:
  %t50 = load i64, ptr %t15
  %t51 = call ptr @up_strbuf_str(i64 %t50)
  %t52 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t51, i32 %t52)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t51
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
  %t29 = call %UpSpan @up_str_read_n(ptr %t27, i64 0, i64 %t28, i32 141, i32 1)
  store %UpSpan %t29, ptr %t30
  %t31 = load ptr, ptr %t2
  %t32 = load i64, ptr %t9
  %t33 = call %UpSpan @up_str_read_n(ptr %t31, i64 0, i64 %t32, i32 142, i32 1)
  store %UpSpan %t33, ptr %t34
  %t35 = load %UpSpan, ptr %t34
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 143, i32 1)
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
  %t50 = call i64 @up_span_byte_at(%UpSpan %t48, i64 %t49, i32 147, i32 1)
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
  %t62 = call i64 @up_span_byte_at(%UpSpan %t58, i64 %t61, i32 149, i32 1)
  %t63 = load %UpSpan, ptr %t34
  %t64 = load i64, ptr %t53
  %t65 = call i64 @up_span_byte_at(%UpSpan %t63, i64 %t64, i32 149, i32 1)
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
  %t26 = alloca i1
  %t41 = alloca i64
  %t46 = alloca i64
  %t51 = alloca i64
  %t52 = alloca i1
  %t53 = alloca i1
  %t83 = alloca i64
  %t84 = alloca i1
  %t92 = alloca i1
  %t93 = alloca i1
  %t108 = alloca i64
  %t113 = alloca i64
  %t114 = alloca i1
  %t135 = alloca i64
  %t136 = alloca i1
  %t139 = alloca i1
  %t148 = alloca i1
  %t149 = alloca i1
  %t164 = alloca i64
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
  %t16 = call %UpSpan @up_str_read_n(ptr %t14, i64 0, i64 %t15, i32 175, i32 1)
  store %UpSpan %t16, ptr %t17
  %t18 = load %UpSpan, ptr %t17
  %t19 = load i64, ptr %t2
  %t20 = call i64 @up_span_byte_at(%UpSpan %t18, i64 %t19, i32 176, i32 1)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t21
  %t23 = icmp slt i64 %t22, 128
  br i1 %t23, label %then_6, label %endif_8
then_6:
  %t24 = load i64, ptr %t21
  ret i64 %t24
endif_8:
  %t27 = load i64, ptr %t21
  %t28 = icmp sge i64 %t27, 240
  store i1 %t28, ptr %t26
  br i1 %t28, label %srhs_9, label %send_10
srhs_9:
  %t29 = load i64, ptr %t21
  %t30 = icmp sle i64 %t29, 244
  store i1 %t30, ptr %t26
  br label %send_10
send_10:
  %t31 = load i1, ptr %t26
  store i1 %t31, ptr %t25
  br i1 %t31, label %srhs_11, label %send_12
srhs_11:
  %t32 = load i64, ptr %t2
  %t33 = add i64 %t32, 3
  %t34 = load i64, ptr %t5
  %t35 = icmp slt i64 %t33, %t34
  store i1 %t35, ptr %t25
  br label %send_12
send_12:
  %t36 = load i1, ptr %t25
  br i1 %t36, label %then_13, label %endif_15
then_13:
  %t37 = load %UpSpan, ptr %t17
  %t38 = load i64, ptr %t2
  %t39 = add i64 %t38, 1
  %t40 = call i64 @up_span_byte_at(%UpSpan %t37, i64 %t39, i32 179, i32 1)
  store i64 %t40, ptr %t41
  %t42 = load %UpSpan, ptr %t17
  %t43 = load i64, ptr %t2
  %t44 = add i64 %t43, 2
  %t45 = call i64 @up_span_byte_at(%UpSpan %t42, i64 %t44, i32 180, i32 1)
  store i64 %t45, ptr %t46
  %t47 = load %UpSpan, ptr %t17
  %t48 = load i64, ptr %t2
  %t49 = add i64 %t48, 3
  %t50 = call i64 @up_span_byte_at(%UpSpan %t47, i64 %t49, i32 181, i32 1)
  store i64 %t50, ptr %t51
  %t54 = load i64, ptr %t41
  %t55 = and i64 %t54, 192
  %t56 = icmp ne i64 %t55, 128
  store i1 %t56, ptr %t53
  br i1 %t56, label %send_17, label %srhs_16
srhs_16:
  %t57 = load i64, ptr %t46
  %t58 = and i64 %t57, 192
  %t59 = icmp ne i64 %t58, 128
  store i1 %t59, ptr %t53
  br label %send_17
send_17:
  %t60 = load i1, ptr %t53
  store i1 %t60, ptr %t52
  br i1 %t60, label %send_19, label %srhs_18
srhs_18:
  %t61 = load i64, ptr %t51
  %t62 = and i64 %t61, 192
  %t63 = icmp ne i64 %t62, 128
  store i1 %t63, ptr %t52
  br label %send_19
send_19:
  %t64 = load i1, ptr %t52
  br i1 %t64, label %then_20, label %endif_22
then_20:
  %t65 = sub i64 0, 1
  ret i64 %t65
endif_22:
  %t66 = load i64, ptr %t21
  %t67 = and i64 %t66, 7
  %t69 = and i64 18, 63
  %t68 = shl i64 %t67, %t69
  %t70 = load i64, ptr %t41
  %t71 = and i64 %t70, 63
  %t73 = and i64 12, 63
  %t72 = shl i64 %t71, %t73
  %t74 = or i64 %t68, %t72
  %t75 = load i64, ptr %t46
  %t76 = and i64 %t75, 63
  %t78 = and i64 6, 63
  %t77 = shl i64 %t76, %t78
  %t79 = or i64 %t74, %t77
  %t80 = load i64, ptr %t51
  %t81 = and i64 %t80, 63
  %t82 = or i64 %t79, %t81
  store i64 %t82, ptr %t83
  %t85 = load i64, ptr %t83
  %t86 = icmp slt i64 %t85, 65536
  store i1 %t86, ptr %t84
  br i1 %t86, label %send_24, label %srhs_23
srhs_23:
  %t87 = load i64, ptr %t83
  %t88 = icmp sgt i64 %t87, 1114111
  store i1 %t88, ptr %t84
  br label %send_24
send_24:
  %t89 = load i1, ptr %t84
  br i1 %t89, label %then_25, label %endif_27
then_25:
  %t90 = sub i64 0, 1
  ret i64 %t90
endif_27:
  %t91 = load i64, ptr %t83
  ret i64 %t91
endif_15:
  %t94 = load i64, ptr %t21
  %t95 = icmp sge i64 %t94, 224
  store i1 %t95, ptr %t93
  br i1 %t95, label %srhs_28, label %send_29
srhs_28:
  %t96 = load i64, ptr %t21
  %t97 = icmp sle i64 %t96, 239
  store i1 %t97, ptr %t93
  br label %send_29
send_29:
  %t98 = load i1, ptr %t93
  store i1 %t98, ptr %t92
  br i1 %t98, label %srhs_30, label %send_31
srhs_30:
  %t99 = load i64, ptr %t2
  %t100 = add i64 %t99, 2
  %t101 = load i64, ptr %t5
  %t102 = icmp slt i64 %t100, %t101
  store i1 %t102, ptr %t92
  br label %send_31
send_31:
  %t103 = load i1, ptr %t92
  br i1 %t103, label %then_32, label %endif_34
then_32:
  %t104 = load %UpSpan, ptr %t17
  %t105 = load i64, ptr %t2
  %t106 = add i64 %t105, 1
  %t107 = call i64 @up_span_byte_at(%UpSpan %t104, i64 %t106, i32 188, i32 1)
  store i64 %t107, ptr %t108
  %t109 = load %UpSpan, ptr %t17
  %t110 = load i64, ptr %t2
  %t111 = add i64 %t110, 2
  %t112 = call i64 @up_span_byte_at(%UpSpan %t109, i64 %t111, i32 189, i32 1)
  store i64 %t112, ptr %t113
  %t115 = load i64, ptr %t108
  %t116 = and i64 %t115, 192
  %t117 = icmp ne i64 %t116, 128
  store i1 %t117, ptr %t114
  br i1 %t117, label %send_36, label %srhs_35
srhs_35:
  %t118 = load i64, ptr %t113
  %t119 = and i64 %t118, 192
  %t120 = icmp ne i64 %t119, 128
  store i1 %t120, ptr %t114
  br label %send_36
send_36:
  %t121 = load i1, ptr %t114
  br i1 %t121, label %then_37, label %endif_39
then_37:
  %t122 = sub i64 0, 1
  ret i64 %t122
endif_39:
  %t123 = load i64, ptr %t21
  %t124 = and i64 %t123, 15
  %t126 = and i64 12, 63
  %t125 = shl i64 %t124, %t126
  %t127 = load i64, ptr %t108
  %t128 = and i64 %t127, 63
  %t130 = and i64 6, 63
  %t129 = shl i64 %t128, %t130
  %t131 = or i64 %t125, %t129
  %t132 = load i64, ptr %t113
  %t133 = and i64 %t132, 63
  %t134 = or i64 %t131, %t133
  store i64 %t134, ptr %t135
  %t137 = load i64, ptr %t135
  %t138 = icmp slt i64 %t137, 2048
  store i1 %t138, ptr %t136
  br i1 %t138, label %send_41, label %srhs_40
srhs_40:
  %t140 = load i64, ptr %t135
  %t141 = icmp sge i64 %t140, 55296
  store i1 %t141, ptr %t139
  br i1 %t141, label %srhs_42, label %send_43
srhs_42:
  %t142 = load i64, ptr %t135
  %t143 = icmp sle i64 %t142, 57343
  store i1 %t143, ptr %t139
  br label %send_43
send_43:
  %t144 = load i1, ptr %t139
  store i1 %t144, ptr %t136
  br label %send_41
send_41:
  %t145 = load i1, ptr %t136
  br i1 %t145, label %then_44, label %endif_46
then_44:
  %t146 = sub i64 0, 1
  ret i64 %t146
endif_46:
  %t147 = load i64, ptr %t135
  ret i64 %t147
endif_34:
  %t150 = load i64, ptr %t21
  %t151 = icmp sge i64 %t150, 194
  store i1 %t151, ptr %t149
  br i1 %t151, label %srhs_47, label %send_48
srhs_47:
  %t152 = load i64, ptr %t21
  %t153 = icmp sle i64 %t152, 223
  store i1 %t153, ptr %t149
  br label %send_48
send_48:
  %t154 = load i1, ptr %t149
  store i1 %t154, ptr %t148
  br i1 %t154, label %srhs_49, label %send_50
srhs_49:
  %t155 = load i64, ptr %t2
  %t156 = add i64 %t155, 1
  %t157 = load i64, ptr %t5
  %t158 = icmp slt i64 %t156, %t157
  store i1 %t158, ptr %t148
  br label %send_50
send_50:
  %t159 = load i1, ptr %t148
  br i1 %t159, label %then_51, label %endif_53
then_51:
  %t160 = load %UpSpan, ptr %t17
  %t161 = load i64, ptr %t2
  %t162 = add i64 %t161, 1
  %t163 = call i64 @up_span_byte_at(%UpSpan %t160, i64 %t162, i32 196, i32 1)
  store i64 %t163, ptr %t164
  %t165 = load i64, ptr %t164
  %t166 = and i64 %t165, 192
  %t167 = icmp ne i64 %t166, 128
  br i1 %t167, label %then_54, label %endif_56
then_54:
  %t168 = sub i64 0, 1
  ret i64 %t168
endif_56:
  %t169 = load i64, ptr %t21
  %t170 = and i64 %t169, 31
  %t172 = and i64 6, 63
  %t171 = shl i64 %t170, %t172
  %t173 = load i64, ptr %t164
  %t174 = and i64 %t173, 63
  %t175 = or i64 %t171, %t174
  ret i64 %t175
endif_53:
  %t176 = sub i64 0, 1
  ret i64 %t176
}

define internal ptr @up_strings_from_codepoint(i64 %p0) {
entry:
  %t2 = alloca i64
  %t3 = alloca i1
  %t4 = alloca i1
  %t10 = alloca i1
  %t19 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store i64 %p0, ptr %t2
  %t5 = load i64, ptr %t2
  %t6 = icmp slt i64 %t5, 0
  store i1 %t6, ptr %t4
  br i1 %t6, label %send_2, label %srhs_1
srhs_1:
  %t7 = load i64, ptr %t2
  %t8 = icmp sgt i64 %t7, 1114111
  store i1 %t8, ptr %t4
  br label %send_2
send_2:
  %t9 = load i1, ptr %t4
  store i1 %t9, ptr %t3
  br i1 %t9, label %send_4, label %srhs_3
srhs_3:
  %t11 = load i64, ptr %t2
  %t12 = icmp sge i64 %t11, 55296
  store i1 %t12, ptr %t10
  br i1 %t12, label %srhs_5, label %send_6
srhs_5:
  %t13 = load i64, ptr %t2
  %t14 = icmp sle i64 %t13, 57343
  store i1 %t14, ptr %t10
  br label %send_6
send_6:
  %t15 = load i1, ptr %t10
  store i1 %t15, ptr %t3
  br label %send_4
send_4:
  %t16 = load i1, ptr %t3
  br i1 %t16, label %then_7, label %endif_9
then_7:
  %t17 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.10, i32 %t17)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.10
endif_9:
  %t18 = call i64 @up_strbuf_new()
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t2
  %t21 = icmp slt i64 %t20, 128
  br i1 %t21, label %then_10, label %else_11
then_10:
  %t22 = load i64, ptr %t19
  %t23 = load i64, ptr %t2
  %t24 = and i64 %t23, 255
  %t25 = trunc i64 %t24 to i8
  %t26 = call i64 @up_strbuf_append_byte(i64 %t22, i8 %t25)
  br label %endif_12
else_11:
  %t27 = load i64, ptr %t2
  %t28 = icmp slt i64 %t27, 2048
  br i1 %t28, label %then_13, label %else_14
then_13:
  %t29 = load i64, ptr %t19
  %t30 = load i64, ptr %t2
  %t32 = and i64 6, 63
  %t31 = ashr i64 %t30, %t32
  %t33 = or i64 192, %t31
  %t34 = and i64 %t33, 255
  %t35 = trunc i64 %t34 to i8
  %t36 = call i64 @up_strbuf_append_byte(i64 %t29, i8 %t35)
  %t37 = load i64, ptr %t19
  %t38 = load i64, ptr %t2
  %t39 = and i64 %t38, 63
  %t40 = or i64 128, %t39
  %t41 = and i64 %t40, 255
  %t42 = trunc i64 %t41 to i8
  %t43 = call i64 @up_strbuf_append_byte(i64 %t37, i8 %t42)
  br label %endif_15
else_14:
  %t44 = load i64, ptr %t2
  %t45 = icmp slt i64 %t44, 65536
  br i1 %t45, label %then_16, label %else_17
then_16:
  %t46 = load i64, ptr %t19
  %t47 = load i64, ptr %t2
  %t49 = and i64 12, 63
  %t48 = ashr i64 %t47, %t49
  %t50 = or i64 224, %t48
  %t51 = and i64 %t50, 255
  %t52 = trunc i64 %t51 to i8
  %t53 = call i64 @up_strbuf_append_byte(i64 %t46, i8 %t52)
  %t54 = load i64, ptr %t19
  %t55 = load i64, ptr %t2
  %t57 = and i64 6, 63
  %t56 = ashr i64 %t55, %t57
  %t58 = and i64 %t56, 63
  %t59 = or i64 128, %t58
  %t60 = and i64 %t59, 255
  %t61 = trunc i64 %t60 to i8
  %t62 = call i64 @up_strbuf_append_byte(i64 %t54, i8 %t61)
  %t63 = load i64, ptr %t19
  %t64 = load i64, ptr %t2
  %t65 = and i64 %t64, 63
  %t66 = or i64 128, %t65
  %t67 = and i64 %t66, 255
  %t68 = trunc i64 %t67 to i8
  %t69 = call i64 @up_strbuf_append_byte(i64 %t63, i8 %t68)
  br label %endif_18
else_17:
  %t70 = load i64, ptr %t19
  %t71 = load i64, ptr %t2
  %t73 = and i64 18, 63
  %t72 = ashr i64 %t71, %t73
  %t74 = or i64 240, %t72
  %t75 = and i64 %t74, 255
  %t76 = trunc i64 %t75 to i8
  %t77 = call i64 @up_strbuf_append_byte(i64 %t70, i8 %t76)
  %t78 = load i64, ptr %t19
  %t79 = load i64, ptr %t2
  %t81 = and i64 12, 63
  %t80 = ashr i64 %t79, %t81
  %t82 = and i64 %t80, 63
  %t83 = or i64 128, %t82
  %t84 = and i64 %t83, 255
  %t85 = trunc i64 %t84 to i8
  %t86 = call i64 @up_strbuf_append_byte(i64 %t78, i8 %t85)
  %t87 = load i64, ptr %t19
  %t88 = load i64, ptr %t2
  %t90 = and i64 6, 63
  %t89 = ashr i64 %t88, %t90
  %t91 = and i64 %t89, 63
  %t92 = or i64 128, %t91
  %t93 = and i64 %t92, 255
  %t94 = trunc i64 %t93 to i8
  %t95 = call i64 @up_strbuf_append_byte(i64 %t87, i8 %t94)
  %t96 = load i64, ptr %t19
  %t97 = load i64, ptr %t2
  %t98 = and i64 %t97, 63
  %t99 = or i64 128, %t98
  %t100 = and i64 %t99, 255
  %t101 = trunc i64 %t100 to i8
  %t102 = call i64 @up_strbuf_append_byte(i64 %t96, i8 %t101)
  br label %endif_18
endif_18:
  br label %endif_15
endif_15:
  br label %endif_12
endif_12:
  %t103 = load i64, ptr %t19
  %t104 = call ptr @up_strbuf_str(i64 %t103)
  %t105 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t104, i32 %t105)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t104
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
  %t24 = alloca i1
  %t25 = alloca i1
  %t26 = alloca i1
  %t27 = alloca i1
  %t28 = alloca i1
  %t29 = alloca i1
  %t30 = alloca i1
  %t31 = alloca i1
  %t32 = alloca i1
  %t33 = alloca i1
  %t34 = alloca i1
  %t35 = alloca i1
  %t36 = alloca i1
  %t37 = alloca i1
  %t38 = alloca i1
  %t39 = alloca i1
  %t40 = alloca i1
  %t41 = alloca i1
  %t42 = alloca i1
  %t43 = alloca i1
  %t44 = alloca i1
  %t45 = alloca i1
  %t46 = alloca i1
  %t49 = alloca i1
  %t56 = alloca i1
  %t63 = alloca i1
  %t88 = alloca i1
  %t95 = alloca i1
  %t105 = alloca i1
  %t112 = alloca i1
  %t125 = alloca i1
  %t132 = alloca i1
  %t139 = alloca i1
  %t146 = alloca i1
  %t153 = alloca i1
  %t160 = alloca i1
  %t167 = alloca i1
  %t174 = alloca i1
  %t181 = alloca i1
  %t188 = alloca i1
  %t195 = alloca i1
  %t202 = alloca i1
  %t209 = alloca i1
  %t219 = alloca i1
  %t226 = alloca i1
  %t233 = alloca i1
  %t240 = alloca i1
  %t241 = alloca i1
  %t242 = alloca i1
  %t243 = alloca i1
  %t244 = alloca i1
  %t245 = alloca i1
  %t246 = alloca i1
  %t247 = alloca i1
  %t248 = alloca i1
  %t249 = alloca i1
  %t250 = alloca i1
  %t251 = alloca i1
  %t252 = alloca i1
  %t253 = alloca i1
  %t254 = alloca i1
  %t255 = alloca i1
  %t256 = alloca i1
  %t257 = alloca i1
  %t258 = alloca i1
  %t259 = alloca i1
  %t260 = alloca i1
  %t261 = alloca i1
  %t262 = alloca i1
  %t263 = alloca i1
  %t264 = alloca i1
  %t265 = alloca i1
  %t266 = alloca i1
  %t267 = alloca i1
  %t268 = alloca i1
  %t269 = alloca i1
  %t270 = alloca i1
  %t271 = alloca i1
  %t272 = alloca i1
  %t273 = alloca i1
  %t274 = alloca i1
  %t275 = alloca i1
  %t276 = alloca i1
  %t277 = alloca i1
  %t278 = alloca i1
  %t279 = alloca i1
  %t280 = alloca i1
  %t281 = alloca i1
  %t282 = alloca i1
  %t283 = alloca i1
  %t284 = alloca i1
  %t285 = alloca i1
  %t286 = alloca i1
  %t292 = alloca i1
  %t311 = alloca i1
  %t324 = alloca i1
  %t331 = alloca i1
  %t338 = alloca i1
  %t354 = alloca i1
  %t361 = alloca i1
  %t368 = alloca i1
  %t384 = alloca i1
  %t403 = alloca i1
  %t419 = alloca i1
  %t429 = alloca i1
  %t442 = alloca i1
  %t455 = alloca i1
  %t456 = alloca i1
  %t466 = alloca i1
  %t473 = alloca i1
  %t480 = alloca i1
  %t487 = alloca i1
  %t494 = alloca i1
  %t501 = alloca i1
  %t508 = alloca i1
  %t515 = alloca i1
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
  %t47 = load i64, ptr %t1
  %t48 = icmp eq i64 %t47, 173
  store i1 %t48, ptr %t46
  br i1 %t48, label %send_12, label %srhs_11
srhs_11:
  %t50 = load i64, ptr %t1
  %t51 = icmp sge i64 %t50, 768
  store i1 %t51, ptr %t49
  br i1 %t51, label %srhs_13, label %send_14
srhs_13:
  %t52 = load i64, ptr %t1
  %t53 = icmp sle i64 %t52, 879
  store i1 %t53, ptr %t49
  br label %send_14
send_14:
  %t54 = load i1, ptr %t49
  store i1 %t54, ptr %t46
  br label %send_12
send_12:
  %t55 = load i1, ptr %t46
  store i1 %t55, ptr %t45
  br i1 %t55, label %send_16, label %srhs_15
srhs_15:
  %t57 = load i64, ptr %t1
  %t58 = icmp sge i64 %t57, 1155
  store i1 %t58, ptr %t56
  br i1 %t58, label %srhs_17, label %send_18
srhs_17:
  %t59 = load i64, ptr %t1
  %t60 = icmp sle i64 %t59, 1161
  store i1 %t60, ptr %t56
  br label %send_18
send_18:
  %t61 = load i1, ptr %t56
  store i1 %t61, ptr %t45
  br label %send_16
send_16:
  %t62 = load i1, ptr %t45
  store i1 %t62, ptr %t44
  br i1 %t62, label %send_20, label %srhs_19
srhs_19:
  %t64 = load i64, ptr %t1
  %t65 = icmp sge i64 %t64, 1425
  store i1 %t65, ptr %t63
  br i1 %t65, label %srhs_21, label %send_22
srhs_21:
  %t66 = load i64, ptr %t1
  %t67 = icmp sle i64 %t66, 1469
  store i1 %t67, ptr %t63
  br label %send_22
send_22:
  %t68 = load i1, ptr %t63
  store i1 %t68, ptr %t44
  br label %send_20
send_20:
  %t69 = load i1, ptr %t44
  store i1 %t69, ptr %t43
  br i1 %t69, label %send_24, label %srhs_23
srhs_23:
  %t70 = load i64, ptr %t1
  %t71 = icmp eq i64 %t70, 1471
  store i1 %t71, ptr %t43
  br label %send_24
send_24:
  %t72 = load i1, ptr %t43
  store i1 %t72, ptr %t42
  br i1 %t72, label %send_26, label %srhs_25
srhs_25:
  %t73 = load i64, ptr %t1
  %t74 = icmp eq i64 %t73, 1473
  store i1 %t74, ptr %t42
  br label %send_26
send_26:
  %t75 = load i1, ptr %t42
  store i1 %t75, ptr %t41
  br i1 %t75, label %send_28, label %srhs_27
srhs_27:
  %t76 = load i64, ptr %t1
  %t77 = icmp eq i64 %t76, 1474
  store i1 %t77, ptr %t41
  br label %send_28
send_28:
  %t78 = load i1, ptr %t41
  store i1 %t78, ptr %t40
  br i1 %t78, label %send_30, label %srhs_29
srhs_29:
  %t79 = load i64, ptr %t1
  %t80 = icmp eq i64 %t79, 1476
  store i1 %t80, ptr %t40
  br label %send_30
send_30:
  %t81 = load i1, ptr %t40
  store i1 %t81, ptr %t39
  br i1 %t81, label %send_32, label %srhs_31
srhs_31:
  %t82 = load i64, ptr %t1
  %t83 = icmp eq i64 %t82, 1477
  store i1 %t83, ptr %t39
  br label %send_32
send_32:
  %t84 = load i1, ptr %t39
  store i1 %t84, ptr %t38
  br i1 %t84, label %send_34, label %srhs_33
srhs_33:
  %t85 = load i64, ptr %t1
  %t86 = icmp eq i64 %t85, 1479
  store i1 %t86, ptr %t38
  br label %send_34
send_34:
  %t87 = load i1, ptr %t38
  store i1 %t87, ptr %t37
  br i1 %t87, label %send_36, label %srhs_35
srhs_35:
  %t89 = load i64, ptr %t1
  %t90 = icmp sge i64 %t89, 1552
  store i1 %t90, ptr %t88
  br i1 %t90, label %srhs_37, label %send_38
srhs_37:
  %t91 = load i64, ptr %t1
  %t92 = icmp sle i64 %t91, 1562
  store i1 %t92, ptr %t88
  br label %send_38
send_38:
  %t93 = load i1, ptr %t88
  store i1 %t93, ptr %t37
  br label %send_36
send_36:
  %t94 = load i1, ptr %t37
  store i1 %t94, ptr %t36
  br i1 %t94, label %send_40, label %srhs_39
srhs_39:
  %t96 = load i64, ptr %t1
  %t97 = icmp sge i64 %t96, 1611
  store i1 %t97, ptr %t95
  br i1 %t97, label %srhs_41, label %send_42
srhs_41:
  %t98 = load i64, ptr %t1
  %t99 = icmp sle i64 %t98, 1631
  store i1 %t99, ptr %t95
  br label %send_42
send_42:
  %t100 = load i1, ptr %t95
  store i1 %t100, ptr %t36
  br label %send_40
send_40:
  %t101 = load i1, ptr %t36
  store i1 %t101, ptr %t35
  br i1 %t101, label %send_44, label %srhs_43
srhs_43:
  %t102 = load i64, ptr %t1
  %t103 = icmp eq i64 %t102, 1648
  store i1 %t103, ptr %t35
  br label %send_44
send_44:
  %t104 = load i1, ptr %t35
  store i1 %t104, ptr %t34
  br i1 %t104, label %send_46, label %srhs_45
srhs_45:
  %t106 = load i64, ptr %t1
  %t107 = icmp sge i64 %t106, 1750
  store i1 %t107, ptr %t105
  br i1 %t107, label %srhs_47, label %send_48
srhs_47:
  %t108 = load i64, ptr %t1
  %t109 = icmp sle i64 %t108, 1756
  store i1 %t109, ptr %t105
  br label %send_48
send_48:
  %t110 = load i1, ptr %t105
  store i1 %t110, ptr %t34
  br label %send_46
send_46:
  %t111 = load i1, ptr %t34
  store i1 %t111, ptr %t33
  br i1 %t111, label %send_50, label %srhs_49
srhs_49:
  %t113 = load i64, ptr %t1
  %t114 = icmp sge i64 %t113, 1759
  store i1 %t114, ptr %t112
  br i1 %t114, label %srhs_51, label %send_52
srhs_51:
  %t115 = load i64, ptr %t1
  %t116 = icmp sle i64 %t115, 1764
  store i1 %t116, ptr %t112
  br label %send_52
send_52:
  %t117 = load i1, ptr %t112
  store i1 %t117, ptr %t33
  br label %send_50
send_50:
  %t118 = load i1, ptr %t33
  store i1 %t118, ptr %t32
  br i1 %t118, label %send_54, label %srhs_53
srhs_53:
  %t119 = load i64, ptr %t1
  %t120 = icmp eq i64 %t119, 1767
  store i1 %t120, ptr %t32
  br label %send_54
send_54:
  %t121 = load i1, ptr %t32
  store i1 %t121, ptr %t31
  br i1 %t121, label %send_56, label %srhs_55
srhs_55:
  %t122 = load i64, ptr %t1
  %t123 = icmp eq i64 %t122, 1768
  store i1 %t123, ptr %t31
  br label %send_56
send_56:
  %t124 = load i1, ptr %t31
  store i1 %t124, ptr %t30
  br i1 %t124, label %send_58, label %srhs_57
srhs_57:
  %t126 = load i64, ptr %t1
  %t127 = icmp sge i64 %t126, 1770
  store i1 %t127, ptr %t125
  br i1 %t127, label %srhs_59, label %send_60
srhs_59:
  %t128 = load i64, ptr %t1
  %t129 = icmp sle i64 %t128, 1773
  store i1 %t129, ptr %t125
  br label %send_60
send_60:
  %t130 = load i1, ptr %t125
  store i1 %t130, ptr %t30
  br label %send_58
send_58:
  %t131 = load i1, ptr %t30
  store i1 %t131, ptr %t29
  br i1 %t131, label %send_62, label %srhs_61
srhs_61:
  %t133 = load i64, ptr %t1
  %t134 = icmp sge i64 %t133, 4448
  store i1 %t134, ptr %t132
  br i1 %t134, label %srhs_63, label %send_64
srhs_63:
  %t135 = load i64, ptr %t1
  %t136 = icmp sle i64 %t135, 4607
  store i1 %t136, ptr %t132
  br label %send_64
send_64:
  %t137 = load i1, ptr %t132
  store i1 %t137, ptr %t29
  br label %send_62
send_62:
  %t138 = load i1, ptr %t29
  store i1 %t138, ptr %t28
  br i1 %t138, label %send_66, label %srhs_65
srhs_65:
  %t140 = load i64, ptr %t1
  %t141 = icmp sge i64 %t140, 6832
  store i1 %t141, ptr %t139
  br i1 %t141, label %srhs_67, label %send_68
srhs_67:
  %t142 = load i64, ptr %t1
  %t143 = icmp sle i64 %t142, 6911
  store i1 %t143, ptr %t139
  br label %send_68
send_68:
  %t144 = load i1, ptr %t139
  store i1 %t144, ptr %t28
  br label %send_66
send_66:
  %t145 = load i1, ptr %t28
  store i1 %t145, ptr %t27
  br i1 %t145, label %send_70, label %srhs_69
srhs_69:
  %t147 = load i64, ptr %t1
  %t148 = icmp sge i64 %t147, 7616
  store i1 %t148, ptr %t146
  br i1 %t148, label %srhs_71, label %send_72
srhs_71:
  %t149 = load i64, ptr %t1
  %t150 = icmp sle i64 %t149, 7679
  store i1 %t150, ptr %t146
  br label %send_72
send_72:
  %t151 = load i1, ptr %t146
  store i1 %t151, ptr %t27
  br label %send_70
send_70:
  %t152 = load i1, ptr %t27
  store i1 %t152, ptr %t26
  br i1 %t152, label %send_74, label %srhs_73
srhs_73:
  %t154 = load i64, ptr %t1
  %t155 = icmp sge i64 %t154, 8203
  store i1 %t155, ptr %t153
  br i1 %t155, label %srhs_75, label %send_76
srhs_75:
  %t156 = load i64, ptr %t1
  %t157 = icmp sle i64 %t156, 8207
  store i1 %t157, ptr %t153
  br label %send_76
send_76:
  %t158 = load i1, ptr %t153
  store i1 %t158, ptr %t26
  br label %send_74
send_74:
  %t159 = load i1, ptr %t26
  store i1 %t159, ptr %t25
  br i1 %t159, label %send_78, label %srhs_77
srhs_77:
  %t161 = load i64, ptr %t1
  %t162 = icmp sge i64 %t161, 8234
  store i1 %t162, ptr %t160
  br i1 %t162, label %srhs_79, label %send_80
srhs_79:
  %t163 = load i64, ptr %t1
  %t164 = icmp sle i64 %t163, 8238
  store i1 %t164, ptr %t160
  br label %send_80
send_80:
  %t165 = load i1, ptr %t160
  store i1 %t165, ptr %t25
  br label %send_78
send_78:
  %t166 = load i1, ptr %t25
  store i1 %t166, ptr %t24
  br i1 %t166, label %send_82, label %srhs_81
srhs_81:
  %t168 = load i64, ptr %t1
  %t169 = icmp sge i64 %t168, 8288
  store i1 %t169, ptr %t167
  br i1 %t169, label %srhs_83, label %send_84
srhs_83:
  %t170 = load i64, ptr %t1
  %t171 = icmp sle i64 %t170, 8303
  store i1 %t171, ptr %t167
  br label %send_84
send_84:
  %t172 = load i1, ptr %t167
  store i1 %t172, ptr %t24
  br label %send_82
send_82:
  %t173 = load i1, ptr %t24
  store i1 %t173, ptr %t23
  br i1 %t173, label %send_86, label %srhs_85
srhs_85:
  %t175 = load i64, ptr %t1
  %t176 = icmp sge i64 %t175, 8400
  store i1 %t176, ptr %t174
  br i1 %t176, label %srhs_87, label %send_88
srhs_87:
  %t177 = load i64, ptr %t1
  %t178 = icmp sle i64 %t177, 8447
  store i1 %t178, ptr %t174
  br label %send_88
send_88:
  %t179 = load i1, ptr %t174
  store i1 %t179, ptr %t23
  br label %send_86
send_86:
  %t180 = load i1, ptr %t23
  store i1 %t180, ptr %t22
  br i1 %t180, label %send_90, label %srhs_89
srhs_89:
  %t182 = load i64, ptr %t1
  %t183 = icmp sge i64 %t182, 12330
  store i1 %t183, ptr %t181
  br i1 %t183, label %srhs_91, label %send_92
srhs_91:
  %t184 = load i64, ptr %t1
  %t185 = icmp sle i64 %t184, 12335
  store i1 %t185, ptr %t181
  br label %send_92
send_92:
  %t186 = load i1, ptr %t181
  store i1 %t186, ptr %t22
  br label %send_90
send_90:
  %t187 = load i1, ptr %t22
  store i1 %t187, ptr %t21
  br i1 %t187, label %send_94, label %srhs_93
srhs_93:
  %t189 = load i64, ptr %t1
  %t190 = icmp sge i64 %t189, 12441
  store i1 %t190, ptr %t188
  br i1 %t190, label %srhs_95, label %send_96
srhs_95:
  %t191 = load i64, ptr %t1
  %t192 = icmp sle i64 %t191, 12442
  store i1 %t192, ptr %t188
  br label %send_96
send_96:
  %t193 = load i1, ptr %t188
  store i1 %t193, ptr %t21
  br label %send_94
send_94:
  %t194 = load i1, ptr %t21
  store i1 %t194, ptr %t20
  br i1 %t194, label %send_98, label %srhs_97
srhs_97:
  %t196 = load i64, ptr %t1
  %t197 = icmp sge i64 %t196, 55216
  store i1 %t197, ptr %t195
  br i1 %t197, label %srhs_99, label %send_100
srhs_99:
  %t198 = load i64, ptr %t1
  %t199 = icmp sle i64 %t198, 55295
  store i1 %t199, ptr %t195
  br label %send_100
send_100:
  %t200 = load i1, ptr %t195
  store i1 %t200, ptr %t20
  br label %send_98
send_98:
  %t201 = load i1, ptr %t20
  store i1 %t201, ptr %t19
  br i1 %t201, label %send_102, label %srhs_101
srhs_101:
  %t203 = load i64, ptr %t1
  %t204 = icmp sge i64 %t203, 65024
  store i1 %t204, ptr %t202
  br i1 %t204, label %srhs_103, label %send_104
srhs_103:
  %t205 = load i64, ptr %t1
  %t206 = icmp sle i64 %t205, 65039
  store i1 %t206, ptr %t202
  br label %send_104
send_104:
  %t207 = load i1, ptr %t202
  store i1 %t207, ptr %t19
  br label %send_102
send_102:
  %t208 = load i1, ptr %t19
  store i1 %t208, ptr %t18
  br i1 %t208, label %send_106, label %srhs_105
srhs_105:
  %t210 = load i64, ptr %t1
  %t211 = icmp sge i64 %t210, 65056
  store i1 %t211, ptr %t209
  br i1 %t211, label %srhs_107, label %send_108
srhs_107:
  %t212 = load i64, ptr %t1
  %t213 = icmp sle i64 %t212, 65071
  store i1 %t213, ptr %t209
  br label %send_108
send_108:
  %t214 = load i1, ptr %t209
  store i1 %t214, ptr %t18
  br label %send_106
send_106:
  %t215 = load i1, ptr %t18
  store i1 %t215, ptr %t17
  br i1 %t215, label %send_110, label %srhs_109
srhs_109:
  %t216 = load i64, ptr %t1
  %t217 = icmp eq i64 %t216, 65279
  store i1 %t217, ptr %t17
  br label %send_110
send_110:
  %t218 = load i1, ptr %t17
  store i1 %t218, ptr %t16
  br i1 %t218, label %send_112, label %srhs_111
srhs_111:
  %t220 = load i64, ptr %t1
  %t221 = icmp sge i64 %t220, 127995
  store i1 %t221, ptr %t219
  br i1 %t221, label %srhs_113, label %send_114
srhs_113:
  %t222 = load i64, ptr %t1
  %t223 = icmp sle i64 %t222, 127999
  store i1 %t223, ptr %t219
  br label %send_114
send_114:
  %t224 = load i1, ptr %t219
  store i1 %t224, ptr %t16
  br label %send_112
send_112:
  %t225 = load i1, ptr %t16
  store i1 %t225, ptr %t15
  br i1 %t225, label %send_116, label %srhs_115
srhs_115:
  %t227 = load i64, ptr %t1
  %t228 = icmp sge i64 %t227, 917504
  store i1 %t228, ptr %t226
  br i1 %t228, label %srhs_117, label %send_118
srhs_117:
  %t229 = load i64, ptr %t1
  %t230 = icmp sle i64 %t229, 917631
  store i1 %t230, ptr %t226
  br label %send_118
send_118:
  %t231 = load i1, ptr %t226
  store i1 %t231, ptr %t15
  br label %send_116
send_116:
  %t232 = load i1, ptr %t15
  store i1 %t232, ptr %t14
  br i1 %t232, label %send_120, label %srhs_119
srhs_119:
  %t234 = load i64, ptr %t1
  %t235 = icmp sge i64 %t234, 917760
  store i1 %t235, ptr %t233
  br i1 %t235, label %srhs_121, label %send_122
srhs_121:
  %t236 = load i64, ptr %t1
  %t237 = icmp sle i64 %t236, 917999
  store i1 %t237, ptr %t233
  br label %send_122
send_122:
  %t238 = load i1, ptr %t233
  store i1 %t238, ptr %t14
  br label %send_120
send_120:
  %t239 = load i1, ptr %t14
  br i1 %t239, label %then_123, label %endif_125
then_123:
  ret i64 0
endif_125:
  %t287 = load i64, ptr %t1
  %t288 = icmp sge i64 %t287, 4352
  store i1 %t288, ptr %t286
  br i1 %t288, label %srhs_126, label %send_127
srhs_126:
  %t289 = load i64, ptr %t1
  %t290 = icmp sle i64 %t289, 4447
  store i1 %t290, ptr %t286
  br label %send_127
send_127:
  %t291 = load i1, ptr %t286
  store i1 %t291, ptr %t285
  br i1 %t291, label %send_129, label %srhs_128
srhs_128:
  %t293 = load i64, ptr %t1
  %t294 = icmp sge i64 %t293, 43360
  store i1 %t294, ptr %t292
  br i1 %t294, label %srhs_130, label %send_131
srhs_130:
  %t295 = load i64, ptr %t1
  %t296 = icmp sle i64 %t295, 43391
  store i1 %t296, ptr %t292
  br label %send_131
send_131:
  %t297 = load i1, ptr %t292
  store i1 %t297, ptr %t285
  br label %send_129
send_129:
  %t298 = load i1, ptr %t285
  store i1 %t298, ptr %t284
  br i1 %t298, label %send_133, label %srhs_132
srhs_132:
  %t299 = load i64, ptr %t1
  %t300 = icmp eq i64 %t299, 8986
  store i1 %t300, ptr %t284
  br label %send_133
send_133:
  %t301 = load i1, ptr %t284
  store i1 %t301, ptr %t283
  br i1 %t301, label %send_135, label %srhs_134
srhs_134:
  %t302 = load i64, ptr %t1
  %t303 = icmp eq i64 %t302, 8987
  store i1 %t303, ptr %t283
  br label %send_135
send_135:
  %t304 = load i1, ptr %t283
  store i1 %t304, ptr %t282
  br i1 %t304, label %send_137, label %srhs_136
srhs_136:
  %t305 = load i64, ptr %t1
  %t306 = icmp eq i64 %t305, 9001
  store i1 %t306, ptr %t282
  br label %send_137
send_137:
  %t307 = load i1, ptr %t282
  store i1 %t307, ptr %t281
  br i1 %t307, label %send_139, label %srhs_138
srhs_138:
  %t308 = load i64, ptr %t1
  %t309 = icmp eq i64 %t308, 9002
  store i1 %t309, ptr %t281
  br label %send_139
send_139:
  %t310 = load i1, ptr %t281
  store i1 %t310, ptr %t280
  br i1 %t310, label %send_141, label %srhs_140
srhs_140:
  %t312 = load i64, ptr %t1
  %t313 = icmp sge i64 %t312, 9193
  store i1 %t313, ptr %t311
  br i1 %t313, label %srhs_142, label %send_143
srhs_142:
  %t314 = load i64, ptr %t1
  %t315 = icmp sle i64 %t314, 9196
  store i1 %t315, ptr %t311
  br label %send_143
send_143:
  %t316 = load i1, ptr %t311
  store i1 %t316, ptr %t280
  br label %send_141
send_141:
  %t317 = load i1, ptr %t280
  store i1 %t317, ptr %t279
  br i1 %t317, label %send_145, label %srhs_144
srhs_144:
  %t318 = load i64, ptr %t1
  %t319 = icmp eq i64 %t318, 9200
  store i1 %t319, ptr %t279
  br label %send_145
send_145:
  %t320 = load i1, ptr %t279
  store i1 %t320, ptr %t278
  br i1 %t320, label %send_147, label %srhs_146
srhs_146:
  %t321 = load i64, ptr %t1
  %t322 = icmp eq i64 %t321, 9203
  store i1 %t322, ptr %t278
  br label %send_147
send_147:
  %t323 = load i1, ptr %t278
  store i1 %t323, ptr %t277
  br i1 %t323, label %send_149, label %srhs_148
srhs_148:
  %t325 = load i64, ptr %t1
  %t326 = icmp sge i64 %t325, 9725
  store i1 %t326, ptr %t324
  br i1 %t326, label %srhs_150, label %send_151
srhs_150:
  %t327 = load i64, ptr %t1
  %t328 = icmp sle i64 %t327, 9726
  store i1 %t328, ptr %t324
  br label %send_151
send_151:
  %t329 = load i1, ptr %t324
  store i1 %t329, ptr %t277
  br label %send_149
send_149:
  %t330 = load i1, ptr %t277
  store i1 %t330, ptr %t276
  br i1 %t330, label %send_153, label %srhs_152
srhs_152:
  %t332 = load i64, ptr %t1
  %t333 = icmp sge i64 %t332, 9748
  store i1 %t333, ptr %t331
  br i1 %t333, label %srhs_154, label %send_155
srhs_154:
  %t334 = load i64, ptr %t1
  %t335 = icmp sle i64 %t334, 9749
  store i1 %t335, ptr %t331
  br label %send_155
send_155:
  %t336 = load i1, ptr %t331
  store i1 %t336, ptr %t276
  br label %send_153
send_153:
  %t337 = load i1, ptr %t276
  store i1 %t337, ptr %t275
  br i1 %t337, label %send_157, label %srhs_156
srhs_156:
  %t339 = load i64, ptr %t1
  %t340 = icmp sge i64 %t339, 9800
  store i1 %t340, ptr %t338
  br i1 %t340, label %srhs_158, label %send_159
srhs_158:
  %t341 = load i64, ptr %t1
  %t342 = icmp sle i64 %t341, 9811
  store i1 %t342, ptr %t338
  br label %send_159
send_159:
  %t343 = load i1, ptr %t338
  store i1 %t343, ptr %t275
  br label %send_157
send_157:
  %t344 = load i1, ptr %t275
  store i1 %t344, ptr %t274
  br i1 %t344, label %send_161, label %srhs_160
srhs_160:
  %t345 = load i64, ptr %t1
  %t346 = icmp eq i64 %t345, 9855
  store i1 %t346, ptr %t274
  br label %send_161
send_161:
  %t347 = load i1, ptr %t274
  store i1 %t347, ptr %t273
  br i1 %t347, label %send_163, label %srhs_162
srhs_162:
  %t348 = load i64, ptr %t1
  %t349 = icmp eq i64 %t348, 9875
  store i1 %t349, ptr %t273
  br label %send_163
send_163:
  %t350 = load i1, ptr %t273
  store i1 %t350, ptr %t272
  br i1 %t350, label %send_165, label %srhs_164
srhs_164:
  %t351 = load i64, ptr %t1
  %t352 = icmp eq i64 %t351, 9889
  store i1 %t352, ptr %t272
  br label %send_165
send_165:
  %t353 = load i1, ptr %t272
  store i1 %t353, ptr %t271
  br i1 %t353, label %send_167, label %srhs_166
srhs_166:
  %t355 = load i64, ptr %t1
  %t356 = icmp sge i64 %t355, 9898
  store i1 %t356, ptr %t354
  br i1 %t356, label %srhs_168, label %send_169
srhs_168:
  %t357 = load i64, ptr %t1
  %t358 = icmp sle i64 %t357, 9899
  store i1 %t358, ptr %t354
  br label %send_169
send_169:
  %t359 = load i1, ptr %t354
  store i1 %t359, ptr %t271
  br label %send_167
send_167:
  %t360 = load i1, ptr %t271
  store i1 %t360, ptr %t270
  br i1 %t360, label %send_171, label %srhs_170
srhs_170:
  %t362 = load i64, ptr %t1
  %t363 = icmp sge i64 %t362, 9917
  store i1 %t363, ptr %t361
  br i1 %t363, label %srhs_172, label %send_173
srhs_172:
  %t364 = load i64, ptr %t1
  %t365 = icmp sle i64 %t364, 9918
  store i1 %t365, ptr %t361
  br label %send_173
send_173:
  %t366 = load i1, ptr %t361
  store i1 %t366, ptr %t270
  br label %send_171
send_171:
  %t367 = load i1, ptr %t270
  store i1 %t367, ptr %t269
  br i1 %t367, label %send_175, label %srhs_174
srhs_174:
  %t369 = load i64, ptr %t1
  %t370 = icmp sge i64 %t369, 9924
  store i1 %t370, ptr %t368
  br i1 %t370, label %srhs_176, label %send_177
srhs_176:
  %t371 = load i64, ptr %t1
  %t372 = icmp sle i64 %t371, 9925
  store i1 %t372, ptr %t368
  br label %send_177
send_177:
  %t373 = load i1, ptr %t368
  store i1 %t373, ptr %t269
  br label %send_175
send_175:
  %t374 = load i1, ptr %t269
  store i1 %t374, ptr %t268
  br i1 %t374, label %send_179, label %srhs_178
srhs_178:
  %t375 = load i64, ptr %t1
  %t376 = icmp eq i64 %t375, 9934
  store i1 %t376, ptr %t268
  br label %send_179
send_179:
  %t377 = load i1, ptr %t268
  store i1 %t377, ptr %t267
  br i1 %t377, label %send_181, label %srhs_180
srhs_180:
  %t378 = load i64, ptr %t1
  %t379 = icmp eq i64 %t378, 9940
  store i1 %t379, ptr %t267
  br label %send_181
send_181:
  %t380 = load i1, ptr %t267
  store i1 %t380, ptr %t266
  br i1 %t380, label %send_183, label %srhs_182
srhs_182:
  %t381 = load i64, ptr %t1
  %t382 = icmp eq i64 %t381, 9962
  store i1 %t382, ptr %t266
  br label %send_183
send_183:
  %t383 = load i1, ptr %t266
  store i1 %t383, ptr %t265
  br i1 %t383, label %send_185, label %srhs_184
srhs_184:
  %t385 = load i64, ptr %t1
  %t386 = icmp sge i64 %t385, 9970
  store i1 %t386, ptr %t384
  br i1 %t386, label %srhs_186, label %send_187
srhs_186:
  %t387 = load i64, ptr %t1
  %t388 = icmp sle i64 %t387, 9971
  store i1 %t388, ptr %t384
  br label %send_187
send_187:
  %t389 = load i1, ptr %t384
  store i1 %t389, ptr %t265
  br label %send_185
send_185:
  %t390 = load i1, ptr %t265
  store i1 %t390, ptr %t264
  br i1 %t390, label %send_189, label %srhs_188
srhs_188:
  %t391 = load i64, ptr %t1
  %t392 = icmp eq i64 %t391, 9973
  store i1 %t392, ptr %t264
  br label %send_189
send_189:
  %t393 = load i1, ptr %t264
  store i1 %t393, ptr %t263
  br i1 %t393, label %send_191, label %srhs_190
srhs_190:
  %t394 = load i64, ptr %t1
  %t395 = icmp eq i64 %t394, 9978
  store i1 %t395, ptr %t263
  br label %send_191
send_191:
  %t396 = load i1, ptr %t263
  store i1 %t396, ptr %t262
  br i1 %t396, label %send_193, label %srhs_192
srhs_192:
  %t397 = load i64, ptr %t1
  %t398 = icmp eq i64 %t397, 9981
  store i1 %t398, ptr %t262
  br label %send_193
send_193:
  %t399 = load i1, ptr %t262
  store i1 %t399, ptr %t261
  br i1 %t399, label %send_195, label %srhs_194
srhs_194:
  %t400 = load i64, ptr %t1
  %t401 = icmp eq i64 %t400, 9989
  store i1 %t401, ptr %t261
  br label %send_195
send_195:
  %t402 = load i1, ptr %t261
  store i1 %t402, ptr %t260
  br i1 %t402, label %send_197, label %srhs_196
srhs_196:
  %t404 = load i64, ptr %t1
  %t405 = icmp sge i64 %t404, 9994
  store i1 %t405, ptr %t403
  br i1 %t405, label %srhs_198, label %send_199
srhs_198:
  %t406 = load i64, ptr %t1
  %t407 = icmp sle i64 %t406, 9995
  store i1 %t407, ptr %t403
  br label %send_199
send_199:
  %t408 = load i1, ptr %t403
  store i1 %t408, ptr %t260
  br label %send_197
send_197:
  %t409 = load i1, ptr %t260
  store i1 %t409, ptr %t259
  br i1 %t409, label %send_201, label %srhs_200
srhs_200:
  %t410 = load i64, ptr %t1
  %t411 = icmp eq i64 %t410, 10024
  store i1 %t411, ptr %t259
  br label %send_201
send_201:
  %t412 = load i1, ptr %t259
  store i1 %t412, ptr %t258
  br i1 %t412, label %send_203, label %srhs_202
srhs_202:
  %t413 = load i64, ptr %t1
  %t414 = icmp eq i64 %t413, 10060
  store i1 %t414, ptr %t258
  br label %send_203
send_203:
  %t415 = load i1, ptr %t258
  store i1 %t415, ptr %t257
  br i1 %t415, label %send_205, label %srhs_204
srhs_204:
  %t416 = load i64, ptr %t1
  %t417 = icmp eq i64 %t416, 10062
  store i1 %t417, ptr %t257
  br label %send_205
send_205:
  %t418 = load i1, ptr %t257
  store i1 %t418, ptr %t256
  br i1 %t418, label %send_207, label %srhs_206
srhs_206:
  %t420 = load i64, ptr %t1
  %t421 = icmp sge i64 %t420, 10067
  store i1 %t421, ptr %t419
  br i1 %t421, label %srhs_208, label %send_209
srhs_208:
  %t422 = load i64, ptr %t1
  %t423 = icmp sle i64 %t422, 10069
  store i1 %t423, ptr %t419
  br label %send_209
send_209:
  %t424 = load i1, ptr %t419
  store i1 %t424, ptr %t256
  br label %send_207
send_207:
  %t425 = load i1, ptr %t256
  store i1 %t425, ptr %t255
  br i1 %t425, label %send_211, label %srhs_210
srhs_210:
  %t426 = load i64, ptr %t1
  %t427 = icmp eq i64 %t426, 10071
  store i1 %t427, ptr %t255
  br label %send_211
send_211:
  %t428 = load i1, ptr %t255
  store i1 %t428, ptr %t254
  br i1 %t428, label %send_213, label %srhs_212
srhs_212:
  %t430 = load i64, ptr %t1
  %t431 = icmp sge i64 %t430, 10133
  store i1 %t431, ptr %t429
  br i1 %t431, label %srhs_214, label %send_215
srhs_214:
  %t432 = load i64, ptr %t1
  %t433 = icmp sle i64 %t432, 10135
  store i1 %t433, ptr %t429
  br label %send_215
send_215:
  %t434 = load i1, ptr %t429
  store i1 %t434, ptr %t254
  br label %send_213
send_213:
  %t435 = load i1, ptr %t254
  store i1 %t435, ptr %t253
  br i1 %t435, label %send_217, label %srhs_216
srhs_216:
  %t436 = load i64, ptr %t1
  %t437 = icmp eq i64 %t436, 10160
  store i1 %t437, ptr %t253
  br label %send_217
send_217:
  %t438 = load i1, ptr %t253
  store i1 %t438, ptr %t252
  br i1 %t438, label %send_219, label %srhs_218
srhs_218:
  %t439 = load i64, ptr %t1
  %t440 = icmp eq i64 %t439, 10175
  store i1 %t440, ptr %t252
  br label %send_219
send_219:
  %t441 = load i1, ptr %t252
  store i1 %t441, ptr %t251
  br i1 %t441, label %send_221, label %srhs_220
srhs_220:
  %t443 = load i64, ptr %t1
  %t444 = icmp sge i64 %t443, 11035
  store i1 %t444, ptr %t442
  br i1 %t444, label %srhs_222, label %send_223
srhs_222:
  %t445 = load i64, ptr %t1
  %t446 = icmp sle i64 %t445, 11036
  store i1 %t446, ptr %t442
  br label %send_223
send_223:
  %t447 = load i1, ptr %t442
  store i1 %t447, ptr %t251
  br label %send_221
send_221:
  %t448 = load i1, ptr %t251
  store i1 %t448, ptr %t250
  br i1 %t448, label %send_225, label %srhs_224
srhs_224:
  %t449 = load i64, ptr %t1
  %t450 = icmp eq i64 %t449, 11088
  store i1 %t450, ptr %t250
  br label %send_225
send_225:
  %t451 = load i1, ptr %t250
  store i1 %t451, ptr %t249
  br i1 %t451, label %send_227, label %srhs_226
srhs_226:
  %t452 = load i64, ptr %t1
  %t453 = icmp eq i64 %t452, 11093
  store i1 %t453, ptr %t249
  br label %send_227
send_227:
  %t454 = load i1, ptr %t249
  store i1 %t454, ptr %t248
  br i1 %t454, label %send_229, label %srhs_228
srhs_228:
  %t457 = load i64, ptr %t1
  %t458 = icmp sge i64 %t457, 11904
  store i1 %t458, ptr %t456
  br i1 %t458, label %srhs_230, label %send_231
srhs_230:
  %t459 = load i64, ptr %t1
  %t460 = icmp sle i64 %t459, 42191
  store i1 %t460, ptr %t456
  br label %send_231
send_231:
  %t461 = load i1, ptr %t456
  store i1 %t461, ptr %t455
  br i1 %t461, label %srhs_232, label %send_233
srhs_232:
  %t462 = load i64, ptr %t1
  %t463 = icmp ne i64 %t462, 12351
  store i1 %t463, ptr %t455
  br label %send_233
send_233:
  %t464 = load i1, ptr %t455
  store i1 %t464, ptr %t248
  br label %send_229
send_229:
  %t465 = load i1, ptr %t248
  store i1 %t465, ptr %t247
  br i1 %t465, label %send_235, label %srhs_234
srhs_234:
  %t467 = load i64, ptr %t1
  %t468 = icmp sge i64 %t467, 44032
  store i1 %t468, ptr %t466
  br i1 %t468, label %srhs_236, label %send_237
srhs_236:
  %t469 = load i64, ptr %t1
  %t470 = icmp sle i64 %t469, 55203
  store i1 %t470, ptr %t466
  br label %send_237
send_237:
  %t471 = load i1, ptr %t466
  store i1 %t471, ptr %t247
  br label %send_235
send_235:
  %t472 = load i1, ptr %t247
  store i1 %t472, ptr %t246
  br i1 %t472, label %send_239, label %srhs_238
srhs_238:
  %t474 = load i64, ptr %t1
  %t475 = icmp sge i64 %t474, 63744
  store i1 %t475, ptr %t473
  br i1 %t475, label %srhs_240, label %send_241
srhs_240:
  %t476 = load i64, ptr %t1
  %t477 = icmp sle i64 %t476, 64255
  store i1 %t477, ptr %t473
  br label %send_241
send_241:
  %t478 = load i1, ptr %t473
  store i1 %t478, ptr %t246
  br label %send_239
send_239:
  %t479 = load i1, ptr %t246
  store i1 %t479, ptr %t245
  br i1 %t479, label %send_243, label %srhs_242
srhs_242:
  %t481 = load i64, ptr %t1
  %t482 = icmp sge i64 %t481, 65040
  store i1 %t482, ptr %t480
  br i1 %t482, label %srhs_244, label %send_245
srhs_244:
  %t483 = load i64, ptr %t1
  %t484 = icmp sle i64 %t483, 65049
  store i1 %t484, ptr %t480
  br label %send_245
send_245:
  %t485 = load i1, ptr %t480
  store i1 %t485, ptr %t245
  br label %send_243
send_243:
  %t486 = load i1, ptr %t245
  store i1 %t486, ptr %t244
  br i1 %t486, label %send_247, label %srhs_246
srhs_246:
  %t488 = load i64, ptr %t1
  %t489 = icmp sge i64 %t488, 65072
  store i1 %t489, ptr %t487
  br i1 %t489, label %srhs_248, label %send_249
srhs_248:
  %t490 = load i64, ptr %t1
  %t491 = icmp sle i64 %t490, 65131
  store i1 %t491, ptr %t487
  br label %send_249
send_249:
  %t492 = load i1, ptr %t487
  store i1 %t492, ptr %t244
  br label %send_247
send_247:
  %t493 = load i1, ptr %t244
  store i1 %t493, ptr %t243
  br i1 %t493, label %send_251, label %srhs_250
srhs_250:
  %t495 = load i64, ptr %t1
  %t496 = icmp sge i64 %t495, 65281
  store i1 %t496, ptr %t494
  br i1 %t496, label %srhs_252, label %send_253
srhs_252:
  %t497 = load i64, ptr %t1
  %t498 = icmp sle i64 %t497, 65376
  store i1 %t498, ptr %t494
  br label %send_253
send_253:
  %t499 = load i1, ptr %t494
  store i1 %t499, ptr %t243
  br label %send_251
send_251:
  %t500 = load i1, ptr %t243
  store i1 %t500, ptr %t242
  br i1 %t500, label %send_255, label %srhs_254
srhs_254:
  %t502 = load i64, ptr %t1
  %t503 = icmp sge i64 %t502, 65504
  store i1 %t503, ptr %t501
  br i1 %t503, label %srhs_256, label %send_257
srhs_256:
  %t504 = load i64, ptr %t1
  %t505 = icmp sle i64 %t504, 65510
  store i1 %t505, ptr %t501
  br label %send_257
send_257:
  %t506 = load i1, ptr %t501
  store i1 %t506, ptr %t242
  br label %send_255
send_255:
  %t507 = load i1, ptr %t242
  store i1 %t507, ptr %t241
  br i1 %t507, label %send_259, label %srhs_258
srhs_258:
  %t509 = load i64, ptr %t1
  %t510 = icmp sge i64 %t509, 126976
  store i1 %t510, ptr %t508
  br i1 %t510, label %srhs_260, label %send_261
srhs_260:
  %t511 = load i64, ptr %t1
  %t512 = icmp sle i64 %t511, 131071
  store i1 %t512, ptr %t508
  br label %send_261
send_261:
  %t513 = load i1, ptr %t508
  store i1 %t513, ptr %t241
  br label %send_259
send_259:
  %t514 = load i1, ptr %t241
  store i1 %t514, ptr %t240
  br i1 %t514, label %send_263, label %srhs_262
srhs_262:
  %t516 = load i64, ptr %t1
  %t517 = icmp sge i64 %t516, 131072
  store i1 %t517, ptr %t515
  br i1 %t517, label %srhs_264, label %send_265
srhs_264:
  %t518 = load i64, ptr %t1
  %t519 = icmp sle i64 %t518, 262141
  store i1 %t519, ptr %t515
  br label %send_265
send_265:
  %t520 = load i1, ptr %t515
  store i1 %t520, ptr %t240
  br label %send_263
send_263:
  %t521 = load i1, ptr %t240
  br i1 %t521, label %then_266, label %endif_268
then_266:
  ret i64 2
endif_268:
  ret i64 1
}

define internal i64 @up_strings_utf8_prev(ptr %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t5 = alloca i64
  %t6 = alloca i1
  %t13 = alloca i64
  %t23 = alloca %UpSpan
  %t24 = alloca i64
  %t25 = alloca i1
  %t26 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t7 = load i64, ptr %t2
  %t8 = icmp sle i64 %t7, 0
  store i1 %t8, ptr %t6
  br i1 %t8, label %send_2, label %srhs_1
srhs_1:
  %t9 = load i64, ptr %t5
  %t10 = icmp eq i64 %t9, 0
  store i1 %t10, ptr %t6
  br label %send_2
send_2:
  %t11 = load i1, ptr %t6
  br i1 %t11, label %then_3, label %endif_5
then_3:
  ret i64 0
endif_5:
  %t12 = load i64, ptr %t2
  store i64 %t12, ptr %t13
  %t14 = load i64, ptr %t13
  %t15 = load i64, ptr %t5
  %t16 = icmp sgt i64 %t14, %t15
  br i1 %t16, label %then_6, label %endif_8
then_6:
  %t17 = load i64, ptr %t5
  store i64 %t17, ptr %t13
  br label %endif_8
endif_8:
  %t18 = load i64, ptr %t13
  %t19 = sub i64 %t18, 1
  store i64 %t19, ptr %t13
  %t20 = load ptr, ptr %t1
  %t21 = load i64, ptr %t5
  %t22 = call %UpSpan @up_str_read_n(ptr %t20, i64 0, i64 %t21, i32 250, i32 1)
  store %UpSpan %t22, ptr %t23
  store i64 0, ptr %t24
  br label %wcond_9
wcond_9:
  %t27 = load i64, ptr %t13
  %t28 = icmp sgt i64 %t27, 0
  store i1 %t28, ptr %t26
  br i1 %t28, label %srhs_12, label %send_13
srhs_12:
  %t29 = load i64, ptr %t24
  %t30 = icmp slt i64 %t29, 3
  store i1 %t30, ptr %t26
  br label %send_13
send_13:
  %t31 = load i1, ptr %t26
  store i1 %t31, ptr %t25
  br i1 %t31, label %srhs_14, label %send_15
srhs_14:
  %t32 = load %UpSpan, ptr %t23
  %t33 = load i64, ptr %t13
  %t34 = call i64 @up_span_byte_at(%UpSpan %t32, i64 %t33, i32 252, i32 1)
  %t35 = and i64 %t34, 192
  %t36 = icmp eq i64 %t35, 128
  store i1 %t36, ptr %t25
  br label %send_15
send_15:
  %t37 = load i1, ptr %t25
  br i1 %t37, label %wbody_10, label %wend_11
wbody_10:
  %t38 = load i64, ptr %t13
  %t39 = sub i64 %t38, 1
  store i64 %t39, ptr %t13
  %t40 = load i64, ptr %t24
  %t41 = add i64 %t40, 1
  store i64 %t41, ptr %t24
  br label %wcond_9
wend_11:
  %t42 = load i64, ptr %t13
  ret i64 %t42
}

define internal i64 @up_strings_utf8_next(ptr %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t5 = alloca i64
  %t15 = alloca %UpSpan
  %t19 = alloca i64
  %t22 = alloca i64
  %t26 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t2
  %t7 = icmp slt i64 %t6, 0
  br i1 %t7, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t8 = load i64, ptr %t2
  %t9 = load i64, ptr %t5
  %t10 = icmp sge i64 %t8, %t9
  br i1 %t10, label %then_4, label %endif_6
then_4:
  %t11 = load i64, ptr %t5
  ret i64 %t11
endif_6:
  %t12 = load ptr, ptr %t1
  %t13 = load i64, ptr %t5
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 265, i32 1)
  store %UpSpan %t14, ptr %t15
  %t16 = load %UpSpan, ptr %t15
  %t17 = load i64, ptr %t2
  %t18 = call i64 @up_span_byte_at(%UpSpan %t16, i64 %t17, i32 266, i32 1)
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t19
  %t21 = call i64 @up_strings_utf8_byte_len(i64 %t20)
  store i64 %t21, ptr %t22
  %t23 = load i64, ptr %t2
  %t24 = load i64, ptr %t22
  %t25 = add i64 %t23, %t24
  store i64 %t25, ptr %t26
  %t27 = load i64, ptr %t26
  %t28 = load i64, ptr %t5
  %t29 = icmp sgt i64 %t27, %t28
  br i1 %t29, label %then_7, label %endif_9
then_7:
  %t30 = load i64, ptr %t5
  store i64 %t30, ptr %t26
  br label %endif_9
endif_9:
  %t31 = load i64, ptr %t26
  ret i64 %t31
}

define internal i64 @up_strings_display_width(ptr %p0) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t4 = alloca i64
  %t10 = alloca %UpSpan
  %t11 = alloca i64
  %t12 = alloca i64
  %t19 = alloca i64
  %t31 = alloca i64
  %t38 = alloca i64
  br label %body
body:
  store ptr %p0, ptr %t1
  %t2 = load ptr, ptr %t1
  %t3 = call i64 @up_str_len(ptr %t2)
  store i64 %t3, ptr %t4
  %t5 = load i64, ptr %t4
  %t6 = icmp eq i64 %t5, 0
  br i1 %t6, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t7 = load ptr, ptr %t1
  %t8 = load i64, ptr %t4
  %t9 = call %UpSpan @up_str_read_n(ptr %t7, i64 0, i64 %t8, i32 278, i32 1)
  store %UpSpan %t9, ptr %t10
  store i64 0, ptr %t11
  store i64 0, ptr %t12
  br label %wcond_4
wcond_4:
  %t13 = load i64, ptr %t11
  %t14 = load i64, ptr %t4
  %t15 = icmp slt i64 %t13, %t14
  br i1 %t15, label %wbody_5, label %wend_6
wbody_5:
  %t16 = load %UpSpan, ptr %t10
  %t17 = load i64, ptr %t11
  %t18 = call i64 @up_span_byte_at(%UpSpan %t16, i64 %t17, i32 282, i32 1)
  store i64 %t18, ptr %t19
  %t20 = load i64, ptr %t19
  %t21 = icmp slt i64 %t20, 128
  br i1 %t21, label %then_7, label %else_8
then_7:
  %t22 = load i64, ptr %t19
  %t23 = call i64 @up_strings_char_width(i64 %t22)
  %t24 = load i64, ptr %t12
  %t25 = add i64 %t24, %t23
  store i64 %t25, ptr %t12
  %t26 = load i64, ptr %t11
  %t27 = add i64 %t26, 1
  store i64 %t27, ptr %t11
  br label %endif_9
else_8:
  %t28 = load ptr, ptr %t1
  call void @up_str_mark_shared(ptr %t28)
  %t29 = load i64, ptr %t11
  %t30 = call i64 @up_str_codepoint_at(ptr %t28, i64 %t29)
  store i64 %t30, ptr %t31
  %t32 = load i64, ptr %t31
  %t33 = call i64 @up_strings_char_width(i64 %t32)
  %t34 = load i64, ptr %t12
  %t35 = add i64 %t34, %t33
  store i64 %t35, ptr %t12
  %t36 = load i64, ptr %t19
  %t37 = call i64 @up_strings_utf8_byte_len(i64 %t36)
  store i64 %t37, ptr %t38
  %t39 = load i64, ptr %t38
  %t40 = load i64, ptr %t11
  %t41 = add i64 %t40, %t39
  store i64 %t41, ptr %t11
  br label %endif_9
endif_9:
  br label %wcond_4
wend_6:
  %t42 = load i64, ptr %t12
  ret i64 %t42
}

define internal ptr @up_strings_truncate_width(ptr %p0, i64 %p1) {
entry:
  %t2 = alloca ptr
  %t3 = alloca i64
  %t9 = alloca i64
  %t16 = alloca %UpSpan
  %t17 = alloca i64
  %t18 = alloca i64
  %t25 = alloca i64
  %t26 = alloca i64
  %t27 = alloca i64
  %t35 = alloca i64
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  store i64 %p1, ptr %t3
  %t4 = load i64, ptr %t3
  %t5 = icmp sle i64 %t4, 0
  br i1 %t5, label %then_1, label %endif_3
then_1:
  %t6 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.11, i32 %t6)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.11
endif_3:
  %t7 = load ptr, ptr %t2
  %t8 = call i64 @up_str_len(ptr %t7)
  store i64 %t8, ptr %t9
  %t10 = load i64, ptr %t9
  %t11 = icmp eq i64 %t10, 0
  br i1 %t11, label %then_4, label %endif_6
then_4:
  %t12 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr @.us_rt_str_core.12, i32 %t12)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.12
endif_6:
  %t13 = load ptr, ptr %t2
  %t14 = load i64, ptr %t9
  %t15 = call %UpSpan @up_str_read_n(ptr %t13, i64 0, i64 %t14, i32 302, i32 1)
  store %UpSpan %t15, ptr %t16
  store i64 0, ptr %t17
  store i64 0, ptr %t18
  br label %wcond_7
wcond_7:
  %t19 = load i64, ptr %t17
  %t20 = load i64, ptr %t9
  %t21 = icmp slt i64 %t19, %t20
  br i1 %t21, label %wbody_8, label %wend_9
wbody_8:
  %t22 = load %UpSpan, ptr %t16
  %t23 = load i64, ptr %t17
  %t24 = call i64 @up_span_byte_at(%UpSpan %t22, i64 %t23, i32 306, i32 1)
  store i64 %t24, ptr %t25
  store i64 1, ptr %t26
  store i64 0, ptr %t27
  %t28 = load i64, ptr %t25
  %t29 = icmp slt i64 %t28, 128
  br i1 %t29, label %then_10, label %else_11
then_10:
  %t30 = load i64, ptr %t25
  %t31 = call i64 @up_strings_char_width(i64 %t30)
  store i64 %t31, ptr %t27
  br label %endif_12
else_11:
  %t32 = load ptr, ptr %t2
  call void @up_str_mark_shared(ptr %t32)
  %t33 = load i64, ptr %t17
  %t34 = call i64 @up_str_codepoint_at(ptr %t32, i64 %t33)
  store i64 %t34, ptr %t35
  %t36 = load i64, ptr %t35
  %t37 = call i64 @up_strings_char_width(i64 %t36)
  store i64 %t37, ptr %t27
  %t38 = load i64, ptr %t25
  %t39 = call i64 @up_strings_utf8_byte_len(i64 %t38)
  store i64 %t39, ptr %t26
  %t40 = load i64, ptr %t17
  %t41 = load i64, ptr %t26
  %t42 = add i64 %t40, %t41
  %t43 = load i64, ptr %t9
  %t44 = icmp sgt i64 %t42, %t43
  br i1 %t44, label %then_13, label %endif_15
then_13:
  %t45 = load i64, ptr %t9
  %t46 = load i64, ptr %t17
  %t47 = sub i64 %t45, %t46
  store i64 %t47, ptr %t26
  br label %endif_15
endif_15:
  br label %endif_12
endif_12:
  %t48 = load i64, ptr %t18
  %t49 = load i64, ptr %t27
  %t50 = add i64 %t48, %t49
  %t51 = load i64, ptr %t3
  %t52 = icmp sgt i64 %t50, %t51
  br i1 %t52, label %then_16, label %endif_18
then_16:
  %t53 = call i32 @up_scope_enter()
  %t54 = load %UpSpan, ptr %t16
  %t55 = load i64, ptr %t17
  %t56 = call %UpSpan @up_span_read_n(%UpSpan %t54, i64 0, i64 %t55, i64 1, i32 318, i32 1)
  %t57 = call ptr @up_span_to_str(%UpSpan %t56)
  %t58 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t57, i32 %t58)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t57
endif_18:
  %t59 = load i64, ptr %t27
  %t60 = load i64, ptr %t18
  %t61 = add i64 %t60, %t59
  store i64 %t61, ptr %t18
  %t62 = load i64, ptr %t26
  %t63 = load i64, ptr %t17
  %t64 = add i64 %t63, %t62
  store i64 %t64, ptr %t17
  br label %wcond_7
wend_9:
  %t65 = load ptr, ptr %t2
  %t66 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t65, i32 %t66)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t65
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
  %t18 = call %UpSpan @up_str_read_n(ptr %t16, i64 0, i64 %t17, i32 333, i32 1)
  store %UpSpan %t18, ptr %t19
  %t20 = load ptr, ptr %t3
  %t21 = load i64, ptr %t9
  %t22 = call %UpSpan @up_str_read_n(ptr %t20, i64 0, i64 %t21, i32 334, i32 1)
  store %UpSpan %t22, ptr %t23
  %t24 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 335, i32 1)
  store i64 %t24, ptr %t25
  %t26 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 336, i32 1)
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
  %t36 = call ptr @up_list_push_slot(i64 %t34, i32 338, i32 1)
  store i64 %t35, ptr %t36, !tbaa !20
  %t37 = load i64, ptr %t27
  %t38 = call ptr @up_list_push_slot(i64 %t37, i32 339, i32 1)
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
  %t51 = call ptr @up_list_elem_ptr_8(i64 %t49, i64 0, i32 342, i32 1)
  store i64 %t50, ptr %t51, !tbaa !20
  %t52 = load %UpSpan, ptr %t19
  %t53 = load i64, ptr %t46
  %t54 = sub i64 %t53, 1
  %t55 = call i64 @up_span_byte_at(%UpSpan %t52, i64 %t54, i32 343, i32 1)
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
  %t68 = call i64 @up_span_byte_at(%UpSpan %t65, i64 %t67, i32 346, i32 1)
  %t69 = icmp eq i64 %t64, %t68
  br i1 %t69, label %then_19, label %endif_21
then_19:
  store i64 0, ptr %t63
  br label %endif_21
endif_21:
  %t70 = load i64, ptr %t25
  %t71 = load i64, ptr %t60
  %t72 = call ptr @up_list_elem_ptr_8(i64 %t70, i64 %t71, i32 347, i32 1)
  %t73 = load i64, ptr %t72, !tbaa !20
  %t74 = add i64 %t73, 1
  store i64 %t74, ptr %t75
  %t76 = load i64, ptr %t27
  %t77 = load i64, ptr %t60
  %t78 = sub i64 %t77, 1
  %t79 = call ptr @up_list_elem_ptr_8(i64 %t76, i64 %t78, i32 348, i32 1)
  %t80 = load i64, ptr %t79, !tbaa !20
  %t81 = add i64 %t80, 1
  store i64 %t81, ptr %t82
  %t83 = load i64, ptr %t25
  %t84 = load i64, ptr %t60
  %t85 = sub i64 %t84, 1
  %t86 = call ptr @up_list_elem_ptr_8(i64 %t83, i64 %t85, i32 349, i32 1)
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
  %t104 = call ptr @up_list_elem_ptr_8(i64 %t101, i64 %t102, i32 353, i32 1)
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
  %t112 = call ptr @up_deref_exact(i64 %t111, i32 2147483647, i32 355, i32 1)
  %t113 = getelementptr %UpList, ptr %t112, i32 0, i32 0
  %t114 = getelementptr %UpList, ptr %t112, i32 0, i32 1
  %t115 = load ptr, ptr %t113, !tbaa !15
  %t116 = load i64, ptr %t114, !tbaa !15
  %t117 = load i64, ptr %t27
  %t118 = call ptr @up_deref_exact(i64 %t117, i32 2147483647, i32 355, i32 1)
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
  %t149 = call ptr @up_raw_elem_ptr_8(ptr %t121, i64 %t122, i64 %t148, i32 356, i32 1)
  %t150 = load i64, ptr %t149, !tbaa !20
  %t151 = call ptr @up_raw_elem_ptr_8(ptr %t115, i64 %t116, i64 %t146, i32 356, i32 1)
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
  %t160 = call ptr @up_list_elem_ptr_8(i64 %t158, i64 %t159, i32 359, i32 1)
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
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 375, i32 1)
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
  %t37 = call i64 @up_span_byte_at(%UpSpan %t35, i64 %t36, i32 380, i32 1)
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
  call void @up_str_promote(ptr @.us_rt_str_core.13, i32 %t7)
  call void @up_scope_exit(i32 %t1)
  ret ptr @.us_rt_str_core.13
endif_3:
  store ptr @.us_rt_str_core.14, ptr %t8
  %t9 = load i1, ptr %t4
  br i1 %t9, label %then_4, label %endif_6
then_4:
  %t10 = load ptr, ptr %t8
  %t11 = call ptr @up_str_overwrite(ptr %t10, ptr @.us_rt_str_core.15, i32 %t1, i1 0)
  store ptr %t11, ptr %t8
  br label %endif_6
endif_6:
  %t12 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 414, i32 1)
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
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 418, i32 1)
  unreachable
urem_ok_10:
  %t22 = urem i64 %t20, %t21
  store i64 %t22, ptr %t24
  %t25 = load i64, ptr %t13
  %t26 = load ptr, ptr %t8
  %t27 = load i64, ptr %t24
  %t28 = call i64 @up_str_byte_at_i64(ptr %t26, i64 %t27)
  %t29 = call ptr @up_list_push_slot(i64 %t25, i32 419, i32 1)
  store i64 %t28, ptr %t29, !tbaa !20
  %t30 = load i64, ptr %t17
  %t31 = load i64, ptr %t15
  %t33 = icmp eq i64 %t31, 0
  br i1 %t33, label %udiv_zero_13, label %udiv_ok_12
udiv_zero_13:
  call void @up_throw_code_msg(i64 -1, ptr @.rt_err_div0, i32 420, i32 17)
  unreachable
udiv_ok_12:
  %t32 = udiv i64 %t30, %t31
  store i64 %t32, ptr %t17
  br label %wcond_7
wend_9:
  %t34 = call i64 @up_strbuf_new()
  store i64 %t34, ptr %t35
  %t36 = load i64, ptr %t13
  %t37 = call i64 @up_list_len(i64 %t36, i32 423, i32 1)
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
  %t46 = call ptr @up_list_elem_ptr_8(i64 %t44, i64 %t45, i32 426, i32 1)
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
  %t68 = alloca i64
  %t69 = alloca i1
  %t80 = alloca i1
  %t81 = alloca i1
  %t107 = alloca ptr
  %t108 = alloca i1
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
  %t13 = call %UpSpan @up_str_read_n(ptr %t11, i64 0, i64 %t12, i32 436, i32 1)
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
  %t22 = call i64 @up_span_byte_at(%UpSpan %t21, i64 1, i32 440, i32 1)
  %t23 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t22)
  %t24 = icmp ne i64 %t23, 0
  store i1 %t24, ptr %t18
  br label %send_5
send_5:
  %t25 = load i1, ptr %t18
  br i1 %t25, label %then_6, label %else_7
then_6:
  %t26 = load %UpSpan, ptr %t14
  %t27 = call i64 @up_span_byte_at(%UpSpan %t26, i64 0, i32 441, i32 1)
  store i64 %t27, ptr %t16
  %t28 = load %UpSpan, ptr %t14
  %t29 = call i64 @up_span_byte_at(%UpSpan %t28, i64 1, i32 442, i32 1)
  %t30 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t29)
  store i64 %t30, ptr %t17
  store i64 2, ptr %t15
  br label %endif_8
else_7:
  %t31 = load %UpSpan, ptr %t14
  %t32 = call i64 @up_span_byte_at(%UpSpan %t31, i64 0, i32 444, i32 1)
  %t33 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t32)
  %t34 = icmp ne i64 %t33, 0
  br i1 %t34, label %then_9, label %endif_11
then_9:
  %t35 = load %UpSpan, ptr %t14
  %t36 = call i64 @up_span_byte_at(%UpSpan %t35, i64 0, i32 445, i32 1)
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
  %t46 = call i64 @up_span_byte_at(%UpSpan %t44, i64 %t45, i32 449, i32 1)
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
  %t51 = call i64 @up_span_byte_at(%UpSpan %t49, i64 %t50, i32 449, i32 1)
  %t52 = icmp sle i64 %t51, 57
  store i1 %t52, ptr %t39
  br label %send_18
send_18:
  %t53 = load i1, ptr %t39
  br i1 %t53, label %wbody_13, label %wend_14
wbody_13:
  %t54 = call i32 @up_scope_enter()
  %t55 = load i64, ptr %t38
  %t56 = mul i64 %t55, 10
  %t57 = load %UpSpan, ptr %t14
  %t58 = load i64, ptr %t15
  %t59 = call i64 @up_span_byte_at(%UpSpan %t57, i64 %t58, i32 450, i32 1)
  %t60 = sub i64 %t59, 48
  %t61 = add i64 %t56, %t60
  store i64 %t61, ptr %t38
  %t62 = load i64, ptr %t38
  %t63 = icmp sgt i64 %t62, 1048576
  br i1 %t63, label %then_19, label %endif_21
then_19:
  %t64 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.16, i32 452, i32 1)
  unreachable
endif_21:
  %t65 = load i64, ptr %t15
  %t66 = add i64 %t65, 1
  store i64 %t66, ptr %t15
  call void @up_scope_exit(i32 %t54)
  br label %wcond_12
wend_14:
  %t67 = sub i64 0, 1
  store i64 %t67, ptr %t68
  %t70 = load i64, ptr %t15
  %t71 = load i64, ptr %t6
  %t72 = icmp slt i64 %t70, %t71
  store i1 %t72, ptr %t69
  br i1 %t72, label %srhs_22, label %send_23
srhs_22:
  %t73 = load %UpSpan, ptr %t14
  %t74 = load i64, ptr %t15
  %t75 = call i64 @up_span_byte_at(%UpSpan %t73, i64 %t74, i32 457, i32 1)
  %t76 = icmp eq i64 %t75, 46
  store i1 %t76, ptr %t69
  br label %send_23
send_23:
  %t77 = load i1, ptr %t69
  br i1 %t77, label %then_24, label %endif_26
then_24:
  %t78 = load i64, ptr %t15
  %t79 = add i64 %t78, 1
  store i64 %t79, ptr %t15
  store i64 0, ptr %t68
  br label %wcond_27
wcond_27:
  %t82 = load i64, ptr %t15
  %t83 = load i64, ptr %t6
  %t84 = icmp slt i64 %t82, %t83
  store i1 %t84, ptr %t81
  br i1 %t84, label %srhs_30, label %send_31
srhs_30:
  %t85 = load %UpSpan, ptr %t14
  %t86 = load i64, ptr %t15
  %t87 = call i64 @up_span_byte_at(%UpSpan %t85, i64 %t86, i32 460, i32 1)
  %t88 = icmp sge i64 %t87, 48
  store i1 %t88, ptr %t81
  br label %send_31
send_31:
  %t89 = load i1, ptr %t81
  store i1 %t89, ptr %t80
  br i1 %t89, label %srhs_32, label %send_33
srhs_32:
  %t90 = load %UpSpan, ptr %t14
  %t91 = load i64, ptr %t15
  %t92 = call i64 @up_span_byte_at(%UpSpan %t90, i64 %t91, i32 460, i32 1)
  %t93 = icmp sle i64 %t92, 57
  store i1 %t93, ptr %t80
  br label %send_33
send_33:
  %t94 = load i1, ptr %t80
  br i1 %t94, label %wbody_28, label %wend_29
wbody_28:
  %t95 = load i64, ptr %t68
  %t96 = icmp slt i64 %t95, 1048576
  br i1 %t96, label %then_34, label %endif_36
then_34:
  %t97 = load i64, ptr %t68
  %t98 = mul i64 %t97, 10
  %t99 = load %UpSpan, ptr %t14
  %t100 = load i64, ptr %t15
  %t101 = call i64 @up_span_byte_at(%UpSpan %t99, i64 %t100, i32 462, i32 1)
  %t102 = sub i64 %t101, 48
  %t103 = add i64 %t98, %t102
  store i64 %t103, ptr %t68
  br label %endif_36
endif_36:
  %t104 = load i64, ptr %t15
  %t105 = add i64 %t104, 1
  store i64 %t105, ptr %t15
  br label %wcond_27
wend_29:
  br label %endif_26
endif_26:
  %t106 = load ptr, ptr %t2
  store ptr null, ptr %t2
  call void @up_str_promote(ptr %t106, i32 %t1)
  store ptr %t106, ptr %t107
  %t109 = load i64, ptr %t68
  %t110 = icmp sge i64 %t109, 0
  store i1 %t110, ptr %t108
  br i1 %t110, label %srhs_37, label %send_38
srhs_37:
  %t111 = load i64, ptr %t68
  %t112 = load ptr, ptr %t107
  %t113 = call i64 @up_str_len(ptr %t112)
  %t114 = icmp slt i64 %t111, %t113
  store i1 %t114, ptr %t108
  br label %send_38
send_38:
  %t115 = load i1, ptr %t108
  br i1 %t115, label %then_39, label %endif_41
then_39:
  %t116 = call i32 @up_scope_enter()
  %t117 = load ptr, ptr %t107
  %t118 = load i64, ptr %t68
  %t119 = call ptr @up_str_slice(ptr %t117, i64 0, i64 %t118)
  %t120 = load ptr, ptr %t107
  %t121 = call ptr @up_str_overwrite(ptr %t120, ptr %t119, i32 %t1, i1 0)
  store ptr %t121, ptr %t107
  call void @up_scope_exit(i32 %t116)
  br label %endif_41
endif_41:
  %t122 = load ptr, ptr %t107
  store ptr null, ptr %t107
  %t123 = load i64, ptr %t16
  %t124 = load i64, ptr %t17
  %t125 = load i64, ptr %t38
  %t126 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t122, i64 %t123, i64 %t124, i64 %t125)
  %t127 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t126, i32 %t127)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t126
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
  %t126 = alloca i1
  %t127 = alloca i1
  %t139 = alloca i64
  %t140 = alloca i1
  %t151 = alloca i1
  %t152 = alloca i1
  %t177 = alloca i64
  %t184 = alloca i1
  %t185 = alloca i1
  %t186 = alloca i1
  %t201 = alloca double
  %t209 = alloca i1
  %t215 = alloca i1
  %t217 = alloca i64
  %t221 = alloca ptr
  %t261 = alloca ptr
  %t303 = alloca i1
  %t304 = alloca i1
  %t325 = alloca i64
  %t327 = alloca i64
  %t332 = alloca i64
  %t333 = alloca i64
  %t353 = alloca ptr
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
  %t21 = call %UpSpan @up_str_read_n(ptr %t19, i64 0, i64 %t20, i32 482, i32 1)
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
  %t30 = call i64 @up_span_byte_at(%UpSpan %t29, i64 1, i32 486, i32 1)
  %t31 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t30)
  %t32 = icmp ne i64 %t31, 0
  store i1 %t32, ptr %t26
  br label %send_8
send_8:
  %t33 = load i1, ptr %t26
  br i1 %t33, label %then_9, label %else_10
then_9:
  %t34 = load %UpSpan, ptr %t22
  %t35 = call i64 @up_span_byte_at(%UpSpan %t34, i64 0, i32 487, i32 1)
  store i64 %t35, ptr %t24
  %t36 = load %UpSpan, ptr %t22
  %t37 = call i64 @up_span_byte_at(%UpSpan %t36, i64 1, i32 488, i32 1)
  %t38 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t37)
  store i64 %t38, ptr %t25
  store i64 2, ptr %t23
  br label %endif_11
else_10:
  %t39 = load %UpSpan, ptr %t22
  %t40 = call i64 @up_span_byte_at(%UpSpan %t39, i64 0, i32 490, i32 1)
  %t41 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t40)
  %t42 = icmp ne i64 %t41, 0
  br i1 %t42, label %then_12, label %endif_14
then_12:
  %t43 = load %UpSpan, ptr %t22
  %t44 = call i64 @up_span_byte_at(%UpSpan %t43, i64 0, i32 491, i32 1)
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
  %t55 = call i64 @up_span_byte_at(%UpSpan %t53, i64 %t54, i32 495, i32 1)
  %t56 = icmp eq i64 %t55, 43
  store i1 %t56, ptr %t52
  br i1 %t56, label %send_18, label %srhs_17
srhs_17:
  %t57 = load %UpSpan, ptr %t22
  %t58 = load i64, ptr %t23
  %t59 = call i64 @up_span_byte_at(%UpSpan %t57, i64 %t58, i32 495, i32 1)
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
  %t64 = call i64 @up_span_byte_at(%UpSpan %t62, i64 %t63, i32 495, i32 1)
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
  %t70 = call i64 @up_span_byte_at(%UpSpan %t68, i64 %t69, i32 496, i32 1)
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
  %t80 = call i64 @up_span_byte_at(%UpSpan %t78, i64 %t79, i32 500, i32 1)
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
  %t92 = call i64 @up_span_byte_at(%UpSpan %t90, i64 %t91, i32 505, i32 1)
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
  %t105 = call i64 @up_span_byte_at(%UpSpan %t103, i64 %t104, i32 510, i32 1)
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
  %t110 = call i64 @up_span_byte_at(%UpSpan %t108, i64 %t109, i32 510, i32 1)
  %t111 = icmp sle i64 %t110, 57
  store i1 %t111, ptr %t98
  br label %send_40
send_40:
  %t112 = load i1, ptr %t98
  br i1 %t112, label %wbody_35, label %wend_36
wbody_35:
  %t113 = call i32 @up_scope_enter()
  %t114 = load i64, ptr %t97
  %t115 = mul i64 %t114, 10
  %t116 = load %UpSpan, ptr %t22
  %t117 = load i64, ptr %t23
  %t118 = call i64 @up_span_byte_at(%UpSpan %t116, i64 %t117, i32 511, i32 1)
  %t119 = sub i64 %t118, 48
  %t120 = add i64 %t115, %t119
  store i64 %t120, ptr %t97
  %t121 = load i64, ptr %t97
  %t122 = icmp sgt i64 %t121, 1048576
  br i1 %t122, label %then_41, label %endif_43
then_41:
  %t123 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.17, i32 513, i32 1)
  unreachable
endif_43:
  %t124 = load i64, ptr %t23
  %t125 = add i64 %t124, 1
  store i64 %t125, ptr %t23
  call void @up_scope_exit(i32 %t113)
  br label %wcond_34
wend_36:
  store i1 false, ptr %t126
  %t128 = load i64, ptr %t23
  %t129 = load i64, ptr %t7
  %t130 = icmp slt i64 %t128, %t129
  store i1 %t130, ptr %t127
  br i1 %t130, label %srhs_44, label %send_45
srhs_44:
  %t131 = load %UpSpan, ptr %t22
  %t132 = load i64, ptr %t23
  %t133 = call i64 @up_span_byte_at(%UpSpan %t131, i64 %t132, i32 518, i32 1)
  %t134 = icmp eq i64 %t133, 44
  store i1 %t134, ptr %t127
  br label %send_45
send_45:
  %t135 = load i1, ptr %t127
  br i1 %t135, label %then_46, label %endif_48
then_46:
  store i1 true, ptr %t126
  %t136 = load i64, ptr %t23
  %t137 = add i64 %t136, 1
  store i64 %t137, ptr %t23
  br label %endif_48
endif_48:
  %t138 = sub i64 0, 1
  store i64 %t138, ptr %t139
  %t141 = load i64, ptr %t23
  %t142 = load i64, ptr %t7
  %t143 = icmp slt i64 %t141, %t142
  store i1 %t143, ptr %t140
  br i1 %t143, label %srhs_49, label %send_50
srhs_49:
  %t144 = load %UpSpan, ptr %t22
  %t145 = load i64, ptr %t23
  %t146 = call i64 @up_span_byte_at(%UpSpan %t144, i64 %t145, i32 523, i32 1)
  %t147 = icmp eq i64 %t146, 46
  store i1 %t147, ptr %t140
  br label %send_50
send_50:
  %t148 = load i1, ptr %t140
  br i1 %t148, label %then_51, label %endif_53
then_51:
  %t149 = load i64, ptr %t23
  %t150 = add i64 %t149, 1
  store i64 %t150, ptr %t23
  store i64 0, ptr %t139
  br label %wcond_54
wcond_54:
  %t153 = load i64, ptr %t23
  %t154 = load i64, ptr %t7
  %t155 = icmp slt i64 %t153, %t154
  store i1 %t155, ptr %t152
  br i1 %t155, label %srhs_57, label %send_58
srhs_57:
  %t156 = load %UpSpan, ptr %t22
  %t157 = load i64, ptr %t23
  %t158 = call i64 @up_span_byte_at(%UpSpan %t156, i64 %t157, i32 526, i32 1)
  %t159 = icmp sge i64 %t158, 48
  store i1 %t159, ptr %t152
  br label %send_58
send_58:
  %t160 = load i1, ptr %t152
  store i1 %t160, ptr %t151
  br i1 %t160, label %srhs_59, label %send_60
srhs_59:
  %t161 = load %UpSpan, ptr %t22
  %t162 = load i64, ptr %t23
  %t163 = call i64 @up_span_byte_at(%UpSpan %t161, i64 %t162, i32 526, i32 1)
  %t164 = icmp sle i64 %t163, 57
  store i1 %t164, ptr %t151
  br label %send_60
send_60:
  %t165 = load i1, ptr %t151
  br i1 %t165, label %wbody_55, label %wend_56
wbody_55:
  %t166 = load i64, ptr %t139
  %t167 = icmp slt i64 %t166, 1024
  br i1 %t167, label %then_61, label %endif_63
then_61:
  %t168 = load i64, ptr %t139
  %t169 = mul i64 %t168, 10
  %t170 = load %UpSpan, ptr %t22
  %t171 = load i64, ptr %t23
  %t172 = call i64 @up_span_byte_at(%UpSpan %t170, i64 %t171, i32 528, i32 1)
  %t173 = sub i64 %t172, 48
  %t174 = add i64 %t169, %t173
  store i64 %t174, ptr %t139
  br label %endif_63
endif_63:
  %t175 = load i64, ptr %t23
  %t176 = add i64 %t175, 1
  store i64 %t176, ptr %t23
  br label %wcond_54
wend_56:
  br label %endif_53
endif_53:
  store i64 0, ptr %t177
  %t178 = load i64, ptr %t23
  %t179 = load i64, ptr %t7
  %t180 = icmp slt i64 %t178, %t179
  br i1 %t180, label %then_64, label %endif_66
then_64:
  %t181 = load %UpSpan, ptr %t22
  %t182 = load i64, ptr %t23
  %t183 = call i64 @up_span_byte_at(%UpSpan %t181, i64 %t182, i32 534, i32 1)
  store i64 %t183, ptr %t177
  br label %endif_66
endif_66:
  %t187 = load i64, ptr %t177
  %t188 = icmp eq i64 %t187, 102
  store i1 %t188, ptr %t186
  br i1 %t188, label %send_68, label %srhs_67
srhs_67:
  %t189 = load i64, ptr %t177
  %t190 = icmp eq i64 %t189, 70
  store i1 %t190, ptr %t186
  br label %send_68
send_68:
  %t191 = load i1, ptr %t186
  store i1 %t191, ptr %t185
  br i1 %t191, label %send_70, label %srhs_69
srhs_69:
  %t192 = load i64, ptr %t177
  %t193 = icmp eq i64 %t192, 101
  store i1 %t193, ptr %t185
  br label %send_70
send_70:
  %t194 = load i1, ptr %t185
  store i1 %t194, ptr %t184
  br i1 %t194, label %send_72, label %srhs_71
srhs_71:
  %t195 = load i64, ptr %t177
  %t196 = icmp eq i64 %t195, 69
  store i1 %t196, ptr %t184
  br label %send_72
send_72:
  %t197 = load i1, ptr %t184
  br i1 %t197, label %then_73, label %endif_75
then_73:
  %t198 = call i32 @up_scope_enter()
  %t199 = load i64, ptr %t2
  %t200 = sitofp i64 %t199 to double
  store double %t200, ptr %t201
  %t202 = load i1, ptr %t3
  br i1 %t202, label %then_76, label %endif_78
then_76:
  %t203 = load i64, ptr %t2
  %t204 = uitofp i64 %t203 to double
  store double %t204, ptr %t201
  br label %endif_78
endif_78:
  %t205 = load double, ptr %t201
  %t206 = load ptr, ptr %t4
  call void @up_str_mark_shared(ptr %t206)
  %t207 = call ptr @up_format_spec_float(double %t205, ptr %t206)
  %t208 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t207, i32 %t208)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t207
endif_75:
  %t210 = load i1, ptr %t3
  %t211 = xor i1 %t210, true
  store i1 %t211, ptr %t209
  br i1 %t211, label %srhs_79, label %send_80
srhs_79:
  %t212 = load i64, ptr %t2
  %t213 = icmp slt i64 %t212, 0
  store i1 %t213, ptr %t209
  br label %send_80
send_80:
  %t214 = load i1, ptr %t209
  store i1 %t214, ptr %t215
  %t216 = load i64, ptr %t2
  store i64 %t216, ptr %t217
  %t218 = load i1, ptr %t215
  br i1 %t218, label %then_81, label %endif_83
then_81:
  %t219 = load i64, ptr %t2
  %t220 = sub i64 0, %t219
  store i64 %t220, ptr %t217
  br label %endif_83
endif_83:
  store ptr @.us_rt_str_core.18, ptr %t221
  %t222 = load i64, ptr %t177
  %t223 = icmp eq i64 %t222, 98
  br i1 %t223, label %then_84, label %else_85
then_84:
  %t224 = call i32 @up_scope_enter()
  %t225 = load i64, ptr %t217
  %t226 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t225, i64 2, i1 false)
  %t227 = load ptr, ptr %t221
  %t228 = call ptr @up_str_overwrite(ptr %t227, ptr %t226, i32 %t1, i1 1)
  store ptr %t228, ptr %t221
  call void @up_scope_exit(i32 %t224)
  br label %endif_86
else_85:
  %t229 = load i64, ptr %t177
  %t230 = icmp eq i64 %t229, 111
  br i1 %t230, label %then_87, label %else_88
then_87:
  %t231 = call i32 @up_scope_enter()
  %t232 = load i64, ptr %t217
  %t233 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t232, i64 8, i1 false)
  %t234 = load ptr, ptr %t221
  %t235 = call ptr @up_str_overwrite(ptr %t234, ptr %t233, i32 %t1, i1 1)
  store ptr %t235, ptr %t221
  call void @up_scope_exit(i32 %t231)
  br label %endif_89
else_88:
  %t236 = load i64, ptr %t177
  %t237 = icmp eq i64 %t236, 120
  br i1 %t237, label %then_90, label %else_91
then_90:
  %t238 = call i32 @up_scope_enter()
  %t239 = load i64, ptr %t217
  %t240 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t239, i64 16, i1 false)
  %t241 = load ptr, ptr %t221
  %t242 = call ptr @up_str_overwrite(ptr %t241, ptr %t240, i32 %t1, i1 1)
  store ptr %t242, ptr %t221
  call void @up_scope_exit(i32 %t238)
  br label %endif_92
else_91:
  %t243 = load i64, ptr %t177
  %t244 = icmp eq i64 %t243, 88
  br i1 %t244, label %then_93, label %else_94
then_93:
  %t245 = call i32 @up_scope_enter()
  %t246 = load i64, ptr %t217
  %t247 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t246, i64 16, i1 true)
  %t248 = load ptr, ptr %t221
  %t249 = call ptr @up_str_overwrite(ptr %t248, ptr %t247, i32 %t1, i1 1)
  store ptr %t249, ptr %t221
  call void @up_scope_exit(i32 %t245)
  br label %endif_95
else_94:
  %t250 = call i32 @up_scope_enter()
  %t251 = load i64, ptr %t217
  %t252 = call ptr @up_rt_str_core_rtFmtIntBaseUnsigned(i64 %t251, i64 10, i1 false)
  %t253 = load ptr, ptr %t221
  %t254 = call ptr @up_str_overwrite(ptr %t253, ptr %t252, i32 %t1, i1 1)
  store ptr %t254, ptr %t221
  %t255 = load i1, ptr %t126
  br i1 %t255, label %then_96, label %endif_98
then_96:
  %t256 = call i32 @up_scope_enter()
  %t257 = load ptr, ptr %t221
  call void @up_str_mark_shared(ptr %t257)
  %t258 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t257)
  %t259 = load ptr, ptr %t221
  %t260 = call ptr @up_str_overwrite(ptr %t259, ptr %t258, i32 %t1, i1 1)
  store ptr %t260, ptr %t221
  call void @up_scope_exit(i32 %t256)
  br label %endif_98
endif_98:
  call void @up_scope_exit(i32 %t250)
  br label %endif_95
endif_95:
  br label %endif_92
endif_92:
  br label %endif_89
endif_89:
  br label %endif_86
endif_86:
  store ptr @.us_rt_str_core.19, ptr %t261
  %t262 = load i1, ptr %t215
  br i1 %t262, label %then_99, label %else_100
then_99:
  %t263 = load ptr, ptr %t261
  %t264 = call ptr @up_str_overwrite(ptr %t263, ptr @.us_rt_str_core.20, i32 %t1, i1 0)
  store ptr %t264, ptr %t261
  br label %endif_101
else_100:
  %t265 = load i64, ptr %t46
  %t266 = icmp eq i64 %t265, 43
  br i1 %t266, label %then_102, label %else_103
then_102:
  %t267 = load ptr, ptr %t261
  %t268 = call ptr @up_str_overwrite(ptr %t267, ptr @.us_rt_str_core.21, i32 %t1, i1 0)
  store ptr %t268, ptr %t261
  br label %endif_104
else_103:
  %t269 = load i64, ptr %t46
  %t270 = icmp eq i64 %t269, 32
  br i1 %t270, label %then_105, label %endif_107
then_105:
  %t271 = load ptr, ptr %t261
  %t272 = call ptr @up_str_overwrite(ptr %t271, ptr @.us_rt_str_core.22, i32 %t1, i1 0)
  store ptr %t272, ptr %t261
  br label %endif_107
endif_107:
  br label %endif_104
endif_104:
  br label %endif_101
endif_101:
  %t273 = load i1, ptr %t73
  br i1 %t273, label %then_108, label %endif_110
then_108:
  %t274 = call i32 @up_scope_enter()
  %t275 = load i64, ptr %t177
  %t276 = icmp eq i64 %t275, 98
  br i1 %t276, label %then_111, label %else_112
then_111:
  %t277 = call i32 @up_scope_enter()
  %t278 = load ptr, ptr %t261
  %t279 = call ptr @up_str_concat(ptr %t278, ptr @.us_rt_str_core.23)
  %t280 = load ptr, ptr %t261
  %t281 = call ptr @up_str_overwrite(ptr %t280, ptr %t279, i32 %t1, i1 0)
  store ptr %t281, ptr %t261
  call void @up_scope_exit(i32 %t277)
  br label %endif_113
else_112:
  %t282 = load i64, ptr %t177
  %t283 = icmp eq i64 %t282, 111
  br i1 %t283, label %then_114, label %else_115
then_114:
  %t284 = call i32 @up_scope_enter()
  %t285 = load ptr, ptr %t261
  %t286 = call ptr @up_str_concat(ptr %t285, ptr @.us_rt_str_core.24)
  %t287 = load ptr, ptr %t261
  %t288 = call ptr @up_str_overwrite(ptr %t287, ptr %t286, i32 %t1, i1 0)
  store ptr %t288, ptr %t261
  call void @up_scope_exit(i32 %t284)
  br label %endif_116
else_115:
  %t289 = load i64, ptr %t177
  %t290 = icmp eq i64 %t289, 120
  br i1 %t290, label %then_117, label %else_118
then_117:
  %t291 = call i32 @up_scope_enter()
  %t292 = load ptr, ptr %t261
  %t293 = call ptr @up_str_concat(ptr %t292, ptr @.us_rt_str_core.25)
  %t294 = load ptr, ptr %t261
  %t295 = call ptr @up_str_overwrite(ptr %t294, ptr %t293, i32 %t1, i1 0)
  store ptr %t295, ptr %t261
  call void @up_scope_exit(i32 %t291)
  br label %endif_119
else_118:
  %t296 = load i64, ptr %t177
  %t297 = icmp eq i64 %t296, 88
  br i1 %t297, label %then_120, label %endif_122
then_120:
  %t298 = call i32 @up_scope_enter()
  %t299 = load ptr, ptr %t261
  %t300 = call ptr @up_str_concat(ptr %t299, ptr @.us_rt_str_core.26)
  %t301 = load ptr, ptr %t261
  %t302 = call ptr @up_str_overwrite(ptr %t301, ptr %t300, i32 %t1, i1 0)
  store ptr %t302, ptr %t261
  call void @up_scope_exit(i32 %t298)
  br label %endif_122
endif_122:
  br label %endif_119
endif_119:
  br label %endif_116
endif_116:
  br label %endif_113
endif_113:
  call void @up_scope_exit(i32 %t274)
  br label %endif_110
endif_110:
  %t305 = load i1, ptr %t85
  store i1 %t305, ptr %t304
  br i1 %t305, label %srhs_123, label %send_124
srhs_123:
  %t306 = load i64, ptr %t25
  %t307 = icmp eq i64 %t306, 0
  store i1 %t307, ptr %t304
  br label %send_124
send_124:
  %t308 = load i1, ptr %t304
  store i1 %t308, ptr %t303
  br i1 %t308, label %srhs_125, label %send_126
srhs_125:
  %t309 = load i64, ptr %t97
  %t310 = load ptr, ptr %t261
  %t311 = call i64 @up_str_len(ptr %t310)
  %t312 = load ptr, ptr %t221
  %t313 = call i64 @up_str_len(ptr %t312)
  %t314 = add i64 %t311, %t313
  %t315 = icmp sgt i64 %t309, %t314
  store i1 %t315, ptr %t303
  br label %send_126
send_126:
  %t316 = load i1, ptr %t303
  br i1 %t316, label %then_127, label %endif_129
then_127:
  %t317 = call i32 @up_scope_enter()
  %t318 = load i64, ptr %t97
  %t319 = load ptr, ptr %t261
  %t320 = call i64 @up_str_len(ptr %t319)
  %t321 = sub i64 %t318, %t320
  %t322 = load ptr, ptr %t221
  %t323 = call i64 @up_str_len(ptr %t322)
  %t324 = sub i64 %t321, %t323
  store i64 %t324, ptr %t325
  %t326 = call i64 @up_strbuf_new()
  store i64 %t326, ptr %t327
  %t328 = load i64, ptr %t327
  %t329 = load ptr, ptr %t261
  %t330 = call i64 @up_strbuf_append(i64 %t328, ptr %t329)
  %t331 = load i64, ptr %t325
  store i64 0, ptr %t332
  br label %fcond_130
fcond_130:
  %t334 = load i64, ptr %t332
  %t335 = icmp slt i64 %t334, %t331
  br i1 %t335, label %fbody_131, label %fend_133
fbody_131:
  store i64 %t334, ptr %t333
  %t336 = load i64, ptr %t327
  %t337 = and i64 48, 255
  %t338 = trunc i64 %t337 to i8
  %t339 = call i64 @up_strbuf_append_byte(i64 %t336, i8 %t338)
  br label %fstep_132
fstep_132:
  %t340 = load i64, ptr %t332
  %t341 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t340, i64 1)
  %t342 = extractvalue {i64, i1} %t341, 0
  %t343 = extractvalue {i64, i1} %t341, 1
  store i64 %t342, ptr %t332
  br i1 %t343, label %fend_133, label %fcond_130
fend_133:
  %t344 = load i64, ptr %t327
  %t345 = load ptr, ptr %t221
  %t346 = call i64 @up_strbuf_append(i64 %t344, ptr %t345)
  %t347 = load i64, ptr %t327
  %t348 = call ptr @up_strbuf_str(i64 %t347)
  %t349 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t348, i32 %t349)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t348
endif_129:
  %t350 = load ptr, ptr %t261
  %t351 = load ptr, ptr %t221
  %t352 = call ptr @up_str_concat(ptr %t350, ptr %t351)
  store ptr %t352, ptr %t353
  %t354 = load i64, ptr %t25
  %t355 = icmp eq i64 %t354, 0
  br i1 %t355, label %then_134, label %endif_136
then_134:
  store i64 2, ptr %t25
  br label %endif_136
endif_136:
  %t356 = load ptr, ptr %t353
  store ptr null, ptr %t353
  %t357 = load i64, ptr %t24
  %t358 = load i64, ptr %t25
  %t359 = load i64, ptr %t97
  %t360 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t356, i64 %t357, i64 %t358, i64 %t359)
  %t361 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t360, i32 %t361)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t360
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
  %t120 = alloca i1
  %t121 = alloca i1
  %t133 = alloca i64
  %t134 = alloca i1
  %t145 = alloca i1
  %t146 = alloca i1
  %t171 = alloca i64
  %t180 = alloca i1
  %t182 = alloca double
  %t186 = alloca ptr
  %t187 = alloca i1
  %t195 = alloca i64
  %t198 = alloca i1
  %t214 = alloca i64
  %t216 = alloca double
  %t222 = alloca i64
  %t242 = alloca double
  %t243 = alloca i1
  %t258 = alloca i1
  %t268 = alloca i1
  %t269 = alloca i1
  %t285 = alloca ptr
  %t286 = alloca i1
  %t301 = alloca ptr
  %t306 = alloca ptr
  %t308 = alloca i64
  %t317 = alloca ptr
  %t326 = alloca i1
  %t327 = alloca i1
  %t350 = alloca i1
  %t351 = alloca i1
  %t362 = alloca i64
  %t370 = alloca i1
  %t371 = alloca i1
  %t394 = alloca i64
  %t415 = alloca ptr
  %t457 = alloca i1
  %t458 = alloca i1
  %t479 = alloca i64
  %t481 = alloca i64
  %t486 = alloca i64
  %t487 = alloca i64
  %t507 = alloca ptr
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
  %t15 = call %UpSpan @up_str_read_n(ptr %t13, i64 0, i64 %t14, i32 590, i32 1)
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
  %t24 = call i64 @up_span_byte_at(%UpSpan %t23, i64 1, i32 594, i32 1)
  %t25 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t24)
  %t26 = icmp ne i64 %t25, 0
  store i1 %t26, ptr %t20
  br label %send_5
send_5:
  %t27 = load i1, ptr %t20
  br i1 %t27, label %then_6, label %else_7
then_6:
  %t28 = load %UpSpan, ptr %t16
  %t29 = call i64 @up_span_byte_at(%UpSpan %t28, i64 0, i32 595, i32 1)
  store i64 %t29, ptr %t18
  %t30 = load %UpSpan, ptr %t16
  %t31 = call i64 @up_span_byte_at(%UpSpan %t30, i64 1, i32 596, i32 1)
  %t32 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t31)
  store i64 %t32, ptr %t19
  store i64 2, ptr %t17
  br label %endif_8
else_7:
  %t33 = load %UpSpan, ptr %t16
  %t34 = call i64 @up_span_byte_at(%UpSpan %t33, i64 0, i32 598, i32 1)
  %t35 = call i64 @up_rt_str_core_rtFmtParseAlign(i64 %t34)
  %t36 = icmp ne i64 %t35, 0
  br i1 %t36, label %then_9, label %endif_11
then_9:
  %t37 = load %UpSpan, ptr %t16
  %t38 = call i64 @up_span_byte_at(%UpSpan %t37, i64 0, i32 599, i32 1)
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
  %t49 = call i64 @up_span_byte_at(%UpSpan %t47, i64 %t48, i32 603, i32 1)
  %t50 = icmp eq i64 %t49, 43
  store i1 %t50, ptr %t46
  br i1 %t50, label %send_15, label %srhs_14
srhs_14:
  %t51 = load %UpSpan, ptr %t16
  %t52 = load i64, ptr %t17
  %t53 = call i64 @up_span_byte_at(%UpSpan %t51, i64 %t52, i32 603, i32 1)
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
  %t58 = call i64 @up_span_byte_at(%UpSpan %t56, i64 %t57, i32 603, i32 1)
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
  %t64 = call i64 @up_span_byte_at(%UpSpan %t62, i64 %t63, i32 604, i32 1)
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
  %t74 = call i64 @up_span_byte_at(%UpSpan %t72, i64 %t73, i32 608, i32 1)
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
  %t86 = call i64 @up_span_byte_at(%UpSpan %t84, i64 %t85, i32 613, i32 1)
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
  %t99 = call i64 @up_span_byte_at(%UpSpan %t97, i64 %t98, i32 618, i32 1)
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
  %t104 = call i64 @up_span_byte_at(%UpSpan %t102, i64 %t103, i32 618, i32 1)
  %t105 = icmp sle i64 %t104, 57
  store i1 %t105, ptr %t92
  br label %send_37
send_37:
  %t106 = load i1, ptr %t92
  br i1 %t106, label %wbody_32, label %wend_33
wbody_32:
  %t107 = call i32 @up_scope_enter()
  %t108 = load i64, ptr %t91
  %t109 = mul i64 %t108, 10
  %t110 = load %UpSpan, ptr %t16
  %t111 = load i64, ptr %t17
  %t112 = call i64 @up_span_byte_at(%UpSpan %t110, i64 %t111, i32 619, i32 1)
  %t113 = sub i64 %t112, 48
  %t114 = add i64 %t109, %t113
  store i64 %t114, ptr %t91
  %t115 = load i64, ptr %t91
  %t116 = icmp sgt i64 %t115, 1048576
  br i1 %t116, label %then_38, label %endif_40
then_38:
  %t117 = call i32 @up_scope_enter()
  call void @up_throw_code_msg(i64 -1, ptr @.us_rt_str_core.27, i32 621, i32 1)
  unreachable
endif_40:
  %t118 = load i64, ptr %t17
  %t119 = add i64 %t118, 1
  store i64 %t119, ptr %t17
  call void @up_scope_exit(i32 %t107)
  br label %wcond_31
wend_33:
  store i1 false, ptr %t120
  %t122 = load i64, ptr %t17
  %t123 = load i64, ptr %t6
  %t124 = icmp slt i64 %t122, %t123
  store i1 %t124, ptr %t121
  br i1 %t124, label %srhs_41, label %send_42
srhs_41:
  %t125 = load %UpSpan, ptr %t16
  %t126 = load i64, ptr %t17
  %t127 = call i64 @up_span_byte_at(%UpSpan %t125, i64 %t126, i32 626, i32 1)
  %t128 = icmp eq i64 %t127, 44
  store i1 %t128, ptr %t121
  br label %send_42
send_42:
  %t129 = load i1, ptr %t121
  br i1 %t129, label %then_43, label %endif_45
then_43:
  store i1 true, ptr %t120
  %t130 = load i64, ptr %t17
  %t131 = add i64 %t130, 1
  store i64 %t131, ptr %t17
  br label %endif_45
endif_45:
  %t132 = sub i64 0, 1
  store i64 %t132, ptr %t133
  %t135 = load i64, ptr %t17
  %t136 = load i64, ptr %t6
  %t137 = icmp slt i64 %t135, %t136
  store i1 %t137, ptr %t134
  br i1 %t137, label %srhs_46, label %send_47
srhs_46:
  %t138 = load %UpSpan, ptr %t16
  %t139 = load i64, ptr %t17
  %t140 = call i64 @up_span_byte_at(%UpSpan %t138, i64 %t139, i32 631, i32 1)
  %t141 = icmp eq i64 %t140, 46
  store i1 %t141, ptr %t134
  br label %send_47
send_47:
  %t142 = load i1, ptr %t134
  br i1 %t142, label %then_48, label %endif_50
then_48:
  %t143 = load i64, ptr %t17
  %t144 = add i64 %t143, 1
  store i64 %t144, ptr %t17
  store i64 0, ptr %t133
  br label %wcond_51
wcond_51:
  %t147 = load i64, ptr %t17
  %t148 = load i64, ptr %t6
  %t149 = icmp slt i64 %t147, %t148
  store i1 %t149, ptr %t146
  br i1 %t149, label %srhs_54, label %send_55
srhs_54:
  %t150 = load %UpSpan, ptr %t16
  %t151 = load i64, ptr %t17
  %t152 = call i64 @up_span_byte_at(%UpSpan %t150, i64 %t151, i32 634, i32 1)
  %t153 = icmp sge i64 %t152, 48
  store i1 %t153, ptr %t146
  br label %send_55
send_55:
  %t154 = load i1, ptr %t146
  store i1 %t154, ptr %t145
  br i1 %t154, label %srhs_56, label %send_57
srhs_56:
  %t155 = load %UpSpan, ptr %t16
  %t156 = load i64, ptr %t17
  %t157 = call i64 @up_span_byte_at(%UpSpan %t155, i64 %t156, i32 634, i32 1)
  %t158 = icmp sle i64 %t157, 57
  store i1 %t158, ptr %t145
  br label %send_57
send_57:
  %t159 = load i1, ptr %t145
  br i1 %t159, label %wbody_52, label %wend_53
wbody_52:
  %t160 = load i64, ptr %t133
  %t161 = icmp slt i64 %t160, 1024
  br i1 %t161, label %then_58, label %endif_60
then_58:
  %t162 = load i64, ptr %t133
  %t163 = mul i64 %t162, 10
  %t164 = load %UpSpan, ptr %t16
  %t165 = load i64, ptr %t17
  %t166 = call i64 @up_span_byte_at(%UpSpan %t164, i64 %t165, i32 636, i32 1)
  %t167 = sub i64 %t166, 48
  %t168 = add i64 %t163, %t167
  store i64 %t168, ptr %t133
  br label %endif_60
endif_60:
  %t169 = load i64, ptr %t17
  %t170 = add i64 %t169, 1
  store i64 %t170, ptr %t17
  br label %wcond_51
wend_53:
  br label %endif_50
endif_50:
  store i64 0, ptr %t171
  %t172 = load i64, ptr %t17
  %t173 = load i64, ptr %t6
  %t174 = icmp slt i64 %t172, %t173
  br i1 %t174, label %then_61, label %endif_63
then_61:
  %t175 = load %UpSpan, ptr %t16
  %t176 = load i64, ptr %t17
  %t177 = call i64 @up_span_byte_at(%UpSpan %t175, i64 %t176, i32 642, i32 1)
  store i64 %t177, ptr %t171
  br label %endif_63
endif_63:
  %t178 = load double, ptr %t2
  %t179 = fcmp olt double %t178, 0.0
  store i1 %t179, ptr %t180
  %t181 = load double, ptr %t2
  store double %t181, ptr %t182
  %t183 = load i1, ptr %t180
  br i1 %t183, label %then_64, label %endif_66
then_64:
  %t184 = load double, ptr %t2
  %t185 = fneg double %t184
  store double %t185, ptr %t182
  br label %endif_66
endif_66:
  store ptr @.us_rt_str_core.28, ptr %t186
  %t188 = load i64, ptr %t171
  %t189 = icmp eq i64 %t188, 101
  store i1 %t189, ptr %t187
  br i1 %t189, label %send_68, label %srhs_67
srhs_67:
  %t190 = load i64, ptr %t171
  %t191 = icmp eq i64 %t190, 69
  store i1 %t191, ptr %t187
  br label %send_68
send_68:
  %t192 = load i1, ptr %t187
  br i1 %t192, label %then_69, label %else_70
then_69:
  %t193 = call i32 @up_scope_enter()
  %t194 = load i64, ptr %t133
  store i64 %t194, ptr %t195
  %t196 = load i64, ptr %t195
  %t197 = icmp slt i64 %t196, 0
  br i1 %t197, label %then_72, label %endif_74
then_72:
  store i64 6, ptr %t195
  br label %endif_74
endif_74:
  %t199 = load double, ptr %t182
  %t200 = load double, ptr %t182
  %t201 = fcmp une double %t199, %t200
  store i1 %t201, ptr %t198
  br i1 %t201, label %send_76, label %srhs_75
srhs_75:
  %t202 = load double, ptr %t182
  %t203 = load double, ptr %t182
  %t204 = fsub double %t202, %t203
  %t205 = fcmp une double %t204, 0.0
  store i1 %t205, ptr %t198
  br label %send_76
send_76:
  %t206 = load i1, ptr %t198
  br i1 %t206, label %then_77, label %else_78
then_77:
  %t207 = call i32 @up_scope_enter()
  %t208 = load double, ptr %t182
  %t209 = load i64, ptr %t195
  %t210 = call ptr @up_format_float(double %t208, i64 %t209)
  %t211 = load ptr, ptr %t186
  %t212 = call ptr @up_str_overwrite(ptr %t211, ptr %t210, i32 %t1, i1 0)
  store ptr %t212, ptr %t186
  call void @up_scope_exit(i32 %t207)
  br label %endif_79
else_78:
  %t213 = call i32 @up_scope_enter()
  store i64 0, ptr %t214
  %t215 = load double, ptr %t182
  store double %t215, ptr %t216
  %t217 = load double, ptr %t216
  %t218 = fcmp ogt double %t217, 0.0
  br i1 %t218, label %then_80, label %endif_82
then_80:
  %t219 = load double, ptr %t216
  %t220 = call double @up_math_log10(double %t219)
  %t221 = call double @up_math_floor(double %t220)
  store i64 0, ptr %t222
  %t223 = fcmp ord double %t221, %t221
  br i1 %t223, label %sf2i_ord_83, label %sf2i_end_88
sf2i_ord_83:
  %t224 = fcmp oge double %t221, 9223372036854775808.0
  br i1 %t224, label %sf2i_hi_84, label %sf2i_chklo_85
sf2i_hi_84:
  store i64 9223372036854775807, ptr %t222
  br label %sf2i_end_88
sf2i_chklo_85:
  %t225 = fcmp ole double %t221, -9223372036854775808.0
  br i1 %t225, label %sf2i_lo_86, label %sf2i_in_87
sf2i_lo_86:
  store i64 -9223372036854775808, ptr %t222
  br label %sf2i_end_88
sf2i_in_87:
  %t226 = fptosi double %t221 to i64
  store i64 %t226, ptr %t222
  br label %sf2i_end_88
sf2i_end_88:
  %t227 = load i64, ptr %t222
  store i64 %t227, ptr %t214
  %t228 = load i64, ptr %t214
  %t229 = sub i64 0, 300
  %t230 = icmp slt i64 %t228, %t229
  br i1 %t230, label %then_89, label %else_90
then_89:
  %t231 = load double, ptr %t182
  %t232 = fmul double %t231, 1.0e300
  %t233 = load i64, ptr %t214
  %t234 = sub i64 0, %t233
  %t235 = sub i64 %t234, 300
  %t236 = sitofp i64 %t235 to double
  %t237 = call double @up_math_pow(double 10.0, double %t236)
  %t238 = fmul double %t232, %t237
  store double %t238, ptr %t216
  br label %endif_91
else_90:
  %t239 = load i64, ptr %t214
  %t240 = sitofp i64 %t239 to double
  %t241 = call double @up_math_pow(double 10.0, double %t240)
  store double %t241, ptr %t242
  %t244 = load double, ptr %t242
  %t245 = fcmp ogt double %t244, 0.0
  store i1 %t245, ptr %t243
  br i1 %t245, label %srhs_92, label %send_93
srhs_92:
  %t246 = load double, ptr %t242
  %t247 = call i1 @up_math_isfinite(double %t246)
  store i1 %t247, ptr %t243
  br label %send_93
send_93:
  %t248 = load i1, ptr %t243
  br i1 %t248, label %then_94, label %else_95
then_94:
  %t249 = load double, ptr %t216
  %t250 = load double, ptr %t242
  %t251 = fdiv double %t249, %t250
  store double %t251, ptr %t216
  br label %endif_96
else_95:
  %t252 = load double, ptr %t182
  %t253 = load i64, ptr %t214
  %t254 = sub i64 0, %t253
  %t255 = sitofp i64 %t254 to double
  %t256 = call double @up_math_pow(double 10.0, double %t255)
  %t257 = fmul double %t252, %t256
  store double %t257, ptr %t216
  br label %endif_96
endif_96:
  br label %endif_91
endif_91:
  br label %wcond_97
wcond_97:
  %t259 = load double, ptr %t216
  %t260 = fcmp oge double %t259, 10.0
  store i1 %t260, ptr %t258
  br i1 %t260, label %srhs_100, label %send_101
srhs_100:
  %t261 = load double, ptr %t216
  %t262 = call i1 @up_math_isfinite(double %t261)
  store i1 %t262, ptr %t258
  br label %send_101
send_101:
  %t263 = load i1, ptr %t258
  br i1 %t263, label %wbody_98, label %wend_99
wbody_98:
  %t264 = load double, ptr %t216
  %t265 = fdiv double %t264, 10.0
  store double %t265, ptr %t216
  %t266 = load i64, ptr %t214
  %t267 = add i64 %t266, 1
  store i64 %t267, ptr %t214
  br label %wcond_97
wend_99:
  br label %wcond_102
wcond_102:
  %t270 = load double, ptr %t216
  %t271 = fcmp ogt double %t270, 0.0
  store i1 %t271, ptr %t269
  br i1 %t271, label %srhs_105, label %send_106
srhs_105:
  %t272 = load double, ptr %t216
  %t273 = fcmp olt double %t272, 1.0
  store i1 %t273, ptr %t269
  br label %send_106
send_106:
  %t274 = load i1, ptr %t269
  store i1 %t274, ptr %t268
  br i1 %t274, label %srhs_107, label %send_108
srhs_107:
  %t275 = load double, ptr %t216
  %t276 = call i1 @up_math_isfinite(double %t275)
  store i1 %t276, ptr %t268
  br label %send_108
send_108:
  %t277 = load i1, ptr %t268
  br i1 %t277, label %wbody_103, label %wend_104
wbody_103:
  %t278 = load double, ptr %t216
  %t279 = fmul double %t278, 10.0
  store double %t279, ptr %t216
  %t280 = load i64, ptr %t214
  %t281 = sub i64 %t280, 1
  store i64 %t281, ptr %t214
  br label %wcond_102
wend_104:
  br label %endif_82
endif_82:
  %t282 = load double, ptr %t216
  %t283 = load i64, ptr %t195
  %t284 = call ptr @up_format_float(double %t282, i64 %t283)
  call void @up_str_promote(ptr %t284, i32 %t213)
  store ptr %t284, ptr %t285
  %t287 = load ptr, ptr %t285
  %t289 = call i32 @up_str_cmp(ptr %t287, ptr @.us_rt_str_core.29)
  %t288 = icmp eq i32 %t289, 0
  store i1 %t288, ptr %t286
  br i1 %t288, label %send_110, label %srhs_109
srhs_109:
  %t290 = load ptr, ptr %t285
  %t291 = call i1 @up_str_starts_with(ptr %t290, ptr @.us_rt_str_core.30)
  store i1 %t291, ptr %t286
  br label %send_110
send_110:
  %t292 = load i1, ptr %t286
  br i1 %t292, label %then_111, label %endif_113
then_111:
  %t293 = call i32 @up_scope_enter()
  store double 1.0, ptr %t216
  %t294 = load i64, ptr %t214
  %t295 = add i64 %t294, 1
  store i64 %t295, ptr %t214
  %t296 = load double, ptr %t216
  %t297 = load i64, ptr %t195
  %t298 = call ptr @up_format_float(double %t296, i64 %t297)
  %t299 = load ptr, ptr %t285
  %t300 = call ptr @up_str_overwrite(ptr %t299, ptr %t298, i32 %t213, i1 0)
  store ptr %t300, ptr %t285
  call void @up_scope_exit(i32 %t293)
  br label %endif_113
endif_113:
  store ptr @.us_rt_str_core.31, ptr %t301
  %t302 = load i64, ptr %t171
  %t303 = icmp eq i64 %t302, 69
  br i1 %t303, label %then_114, label %endif_116
then_114:
  %t304 = load ptr, ptr %t301
  %t305 = call ptr @up_str_overwrite(ptr %t304, ptr @.us_rt_str_core.32, i32 %t213, i1 0)
  store ptr %t305, ptr %t301
  br label %endif_116
endif_116:
  store ptr @.us_rt_str_core.33, ptr %t306
  %t307 = load i64, ptr %t214
  store i64 %t307, ptr %t308
  %t309 = load i64, ptr %t308
  %t310 = icmp slt i64 %t309, 0
  br i1 %t310, label %then_117, label %endif_119
then_117:
  %t311 = load ptr, ptr %t306
  %t312 = call ptr @up_str_overwrite(ptr %t311, ptr @.us_rt_str_core.34, i32 %t213, i1 0)
  store ptr %t312, ptr %t306
  %t313 = load i64, ptr %t308
  %t314 = sub i64 0, %t313
  store i64 %t314, ptr %t308
  br label %endif_119
endif_119:
  %t315 = load i64, ptr %t308
  %t316 = call ptr @up_int_to_str(i64 %t315)
  store ptr %t316, ptr %t317
  %t318 = load ptr, ptr %t317
  %t319 = call i64 @up_str_len(ptr %t318)
  %t320 = icmp eq i64 %t319, 1
  br i1 %t320, label %then_120, label %endif_122
then_120:
  %t321 = call i32 @up_scope_enter()
  %t322 = load ptr, ptr %t317
  %t323 = call ptr @up_str_concat(ptr @.us_rt_str_core.35, ptr %t322)
  %t324 = load ptr, ptr %t317
  %t325 = call ptr @up_str_overwrite(ptr %t324, ptr %t323, i32 %t213, i1 0)
  store ptr %t325, ptr %t317
  call void @up_scope_exit(i32 %t321)
  br label %endif_122
endif_122:
  %t328 = load i1, ptr %t67
  store i1 %t328, ptr %t327
  br i1 %t328, label %srhs_123, label %send_124
srhs_123:
  %t329 = load i64, ptr %t195
  %t330 = icmp eq i64 %t329, 0
  store i1 %t330, ptr %t327
  br label %send_124
send_124:
  %t331 = load i1, ptr %t327
  store i1 %t331, ptr %t326
  br i1 %t331, label %srhs_125, label %send_126
srhs_125:
  %t332 = load ptr, ptr %t285
  %t333 = call i64 @up_str_index_of(ptr %t332, ptr @.us_rt_str_core.36)
  %t334 = icmp slt i64 %t333, 0
  store i1 %t334, ptr %t326
  br label %send_126
send_126:
  %t335 = load i1, ptr %t326
  br i1 %t335, label %then_127, label %endif_129
then_127:
  %t336 = call i32 @up_scope_enter()
  %t337 = load ptr, ptr %t285
  %t338 = call ptr @up_str_concat(ptr %t337, ptr @.us_rt_str_core.37)
  %t339 = load ptr, ptr %t285
  %t340 = call ptr @up_str_overwrite(ptr %t339, ptr %t338, i32 %t213, i1 0)
  store ptr %t340, ptr %t285
  call void @up_scope_exit(i32 %t336)
  br label %endif_129
endif_129:
  %t341 = load ptr, ptr %t285
  %t342 = load ptr, ptr %t301
  %t343 = call ptr @up_str_concat(ptr %t341, ptr %t342)
  %t344 = load ptr, ptr %t306
  %t345 = call ptr @up_str_concat(ptr %t343, ptr %t344)
  %t346 = load ptr, ptr %t317
  %t347 = call ptr @up_str_concat(ptr %t345, ptr %t346)
  %t348 = load ptr, ptr %t186
  %t349 = call ptr @up_str_overwrite(ptr %t348, ptr %t347, i32 %t1, i1 0)
  store ptr %t349, ptr %t186
  call void @up_scope_exit(i32 %t213)
  br label %endif_79
endif_79:
  call void @up_scope_exit(i32 %t193)
  br label %endif_71
else_70:
  %t352 = load i64, ptr %t133
  %t353 = icmp sge i64 %t352, 0
  store i1 %t353, ptr %t351
  br i1 %t353, label %send_131, label %srhs_130
srhs_130:
  %t354 = load i64, ptr %t171
  %t355 = icmp eq i64 %t354, 102
  store i1 %t355, ptr %t351
  br label %send_131
send_131:
  %t356 = load i1, ptr %t351
  store i1 %t356, ptr %t350
  br i1 %t356, label %send_133, label %srhs_132
srhs_132:
  %t357 = load i64, ptr %t171
  %t358 = icmp eq i64 %t357, 70
  store i1 %t358, ptr %t350
  br label %send_133
send_133:
  %t359 = load i1, ptr %t350
  br i1 %t359, label %then_134, label %else_135
then_134:
  %t360 = call i32 @up_scope_enter()
  %t361 = load i64, ptr %t133
  store i64 %t361, ptr %t362
  %t363 = load i64, ptr %t362
  %t364 = icmp slt i64 %t363, 0
  br i1 %t364, label %then_137, label %endif_139
then_137:
  store i64 6, ptr %t362
  br label %endif_139
endif_139:
  %t365 = load double, ptr %t182
  %t366 = load i64, ptr %t362
  %t367 = call ptr @up_format_float(double %t365, i64 %t366)
  %t368 = load ptr, ptr %t186
  %t369 = call ptr @up_str_overwrite(ptr %t368, ptr %t367, i32 %t1, i1 0)
  store ptr %t369, ptr %t186
  %t372 = load i1, ptr %t67
  store i1 %t372, ptr %t371
  br i1 %t372, label %srhs_140, label %send_141
srhs_140:
  %t373 = load i64, ptr %t362
  %t374 = icmp eq i64 %t373, 0
  store i1 %t374, ptr %t371
  br label %send_141
send_141:
  %t375 = load i1, ptr %t371
  store i1 %t375, ptr %t370
  br i1 %t375, label %srhs_142, label %send_143
srhs_142:
  %t376 = load ptr, ptr %t186
  %t377 = call i64 @up_str_index_of(ptr %t376, ptr @.us_rt_str_core.38)
  %t378 = icmp slt i64 %t377, 0
  store i1 %t378, ptr %t370
  br label %send_143
send_143:
  %t379 = load i1, ptr %t370
  br i1 %t379, label %then_144, label %endif_146
then_144:
  %t380 = call i32 @up_scope_enter()
  %t381 = load ptr, ptr %t186
  %t382 = call ptr @up_str_concat(ptr %t381, ptr @.us_rt_str_core.39)
  %t383 = load ptr, ptr %t186
  %t384 = call ptr @up_str_overwrite(ptr %t383, ptr %t382, i32 %t1, i1 0)
  store ptr %t384, ptr %t186
  call void @up_scope_exit(i32 %t380)
  br label %endif_146
endif_146:
  call void @up_scope_exit(i32 %t360)
  br label %endif_136
else_135:
  %t385 = call i32 @up_scope_enter()
  %t386 = load double, ptr %t182
  %t387 = call ptr @up_float_to_str(double %t386)
  %t388 = load ptr, ptr %t186
  %t389 = call ptr @up_str_overwrite(ptr %t388, ptr %t387, i32 %t1, i1 0)
  store ptr %t389, ptr %t186
  call void @up_scope_exit(i32 %t385)
  br label %endif_136
endif_136:
  br label %endif_71
endif_71:
  %t390 = load i1, ptr %t120
  br i1 %t390, label %then_147, label %endif_149
then_147:
  %t391 = call i32 @up_scope_enter()
  %t392 = load ptr, ptr %t186
  %t393 = call i64 @up_str_index_of(ptr %t392, ptr @.us_rt_str_core.40)
  store i64 %t393, ptr %t394
  %t395 = load i64, ptr %t394
  %t396 = icmp sge i64 %t395, 0
  br i1 %t396, label %then_150, label %else_151
then_150:
  %t397 = call i32 @up_scope_enter()
  %t398 = load ptr, ptr %t186
  %t399 = load i64, ptr %t394
  %t400 = call ptr @up_str_slice(ptr %t398, i64 0, i64 %t399)
  %t401 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t400)
  %t402 = load ptr, ptr %t186
  %t403 = load i64, ptr %t394
  %t404 = load ptr, ptr %t186
  %t405 = call i64 @up_str_len(ptr %t404)
  %t406 = call ptr @up_str_slice(ptr %t402, i64 %t403, i64 %t405)
  %t407 = call ptr @up_str_concat(ptr %t401, ptr %t406)
  %t408 = load ptr, ptr %t186
  %t409 = call ptr @up_str_overwrite(ptr %t408, ptr %t407, i32 %t1, i1 0)
  store ptr %t409, ptr %t186
  call void @up_scope_exit(i32 %t397)
  br label %endif_152
else_151:
  %t410 = call i32 @up_scope_enter()
  %t411 = load ptr, ptr %t186
  call void @up_str_mark_shared(ptr %t411)
  %t412 = call ptr @up_rt_str_core_rtFmtGroupCommas(ptr %t411)
  %t413 = load ptr, ptr %t186
  %t414 = call ptr @up_str_overwrite(ptr %t413, ptr %t412, i32 %t1, i1 1)
  store ptr %t414, ptr %t186
  call void @up_scope_exit(i32 %t410)
  br label %endif_152
endif_152:
  call void @up_scope_exit(i32 %t391)
  br label %endif_149
endif_149:
  store ptr @.us_rt_str_core.41, ptr %t415
  %t416 = load i1, ptr %t180
  br i1 %t416, label %then_153, label %else_154
then_153:
  %t417 = load ptr, ptr %t415
  %t418 = call ptr @up_str_overwrite(ptr %t417, ptr @.us_rt_str_core.42, i32 %t1, i1 0)
  store ptr %t418, ptr %t415
  br label %endif_155
else_154:
  %t419 = load i64, ptr %t40
  %t420 = icmp eq i64 %t419, 43
  br i1 %t420, label %then_156, label %else_157
then_156:
  %t421 = load ptr, ptr %t415
  %t422 = call ptr @up_str_overwrite(ptr %t421, ptr @.us_rt_str_core.43, i32 %t1, i1 0)
  store ptr %t422, ptr %t415
  br label %endif_158
else_157:
  %t423 = load i64, ptr %t40
  %t424 = icmp eq i64 %t423, 32
  br i1 %t424, label %then_159, label %endif_161
then_159:
  %t425 = load ptr, ptr %t415
  %t426 = call ptr @up_str_overwrite(ptr %t425, ptr @.us_rt_str_core.44, i32 %t1, i1 0)
  store ptr %t426, ptr %t415
  br label %endif_161
endif_161:
  br label %endif_158
endif_158:
  br label %endif_155
endif_155:
  %t427 = load i1, ptr %t67
  br i1 %t427, label %then_162, label %endif_164
then_162:
  %t428 = call i32 @up_scope_enter()
  %t429 = load i64, ptr %t171
  %t430 = icmp eq i64 %t429, 98
  br i1 %t430, label %then_165, label %else_166
then_165:
  %t431 = call i32 @up_scope_enter()
  %t432 = load ptr, ptr %t415
  %t433 = call ptr @up_str_concat(ptr %t432, ptr @.us_rt_str_core.45)
  %t434 = load ptr, ptr %t415
  %t435 = call ptr @up_str_overwrite(ptr %t434, ptr %t433, i32 %t1, i1 0)
  store ptr %t435, ptr %t415
  call void @up_scope_exit(i32 %t431)
  br label %endif_167
else_166:
  %t436 = load i64, ptr %t171
  %t437 = icmp eq i64 %t436, 111
  br i1 %t437, label %then_168, label %else_169
then_168:
  %t438 = call i32 @up_scope_enter()
  %t439 = load ptr, ptr %t415
  %t440 = call ptr @up_str_concat(ptr %t439, ptr @.us_rt_str_core.46)
  %t441 = load ptr, ptr %t415
  %t442 = call ptr @up_str_overwrite(ptr %t441, ptr %t440, i32 %t1, i1 0)
  store ptr %t442, ptr %t415
  call void @up_scope_exit(i32 %t438)
  br label %endif_170
else_169:
  %t443 = load i64, ptr %t171
  %t444 = icmp eq i64 %t443, 120
  br i1 %t444, label %then_171, label %else_172
then_171:
  %t445 = call i32 @up_scope_enter()
  %t446 = load ptr, ptr %t415
  %t447 = call ptr @up_str_concat(ptr %t446, ptr @.us_rt_str_core.47)
  %t448 = load ptr, ptr %t415
  %t449 = call ptr @up_str_overwrite(ptr %t448, ptr %t447, i32 %t1, i1 0)
  store ptr %t449, ptr %t415
  call void @up_scope_exit(i32 %t445)
  br label %endif_173
else_172:
  %t450 = load i64, ptr %t171
  %t451 = icmp eq i64 %t450, 88
  br i1 %t451, label %then_174, label %endif_176
then_174:
  %t452 = call i32 @up_scope_enter()
  %t453 = load ptr, ptr %t415
  %t454 = call ptr @up_str_concat(ptr %t453, ptr @.us_rt_str_core.48)
  %t455 = load ptr, ptr %t415
  %t456 = call ptr @up_str_overwrite(ptr %t455, ptr %t454, i32 %t1, i1 0)
  store ptr %t456, ptr %t415
  call void @up_scope_exit(i32 %t452)
  br label %endif_176
endif_176:
  br label %endif_173
endif_173:
  br label %endif_170
endif_170:
  br label %endif_167
endif_167:
  call void @up_scope_exit(i32 %t428)
  br label %endif_164
endif_164:
  %t459 = load i1, ptr %t79
  store i1 %t459, ptr %t458
  br i1 %t459, label %srhs_177, label %send_178
srhs_177:
  %t460 = load i64, ptr %t19
  %t461 = icmp eq i64 %t460, 0
  store i1 %t461, ptr %t458
  br label %send_178
send_178:
  %t462 = load i1, ptr %t458
  store i1 %t462, ptr %t457
  br i1 %t462, label %srhs_179, label %send_180
srhs_179:
  %t463 = load i64, ptr %t91
  %t464 = load ptr, ptr %t415
  %t465 = call i64 @up_str_len(ptr %t464)
  %t466 = load ptr, ptr %t186
  %t467 = call i64 @up_str_len(ptr %t466)
  %t468 = add i64 %t465, %t467
  %t469 = icmp sgt i64 %t463, %t468
  store i1 %t469, ptr %t457
  br label %send_180
send_180:
  %t470 = load i1, ptr %t457
  br i1 %t470, label %then_181, label %endif_183
then_181:
  %t471 = call i32 @up_scope_enter()
  %t472 = load i64, ptr %t91
  %t473 = load ptr, ptr %t415
  %t474 = call i64 @up_str_len(ptr %t473)
  %t475 = sub i64 %t472, %t474
  %t476 = load ptr, ptr %t186
  %t477 = call i64 @up_str_len(ptr %t476)
  %t478 = sub i64 %t475, %t477
  store i64 %t478, ptr %t479
  %t480 = call i64 @up_strbuf_new()
  store i64 %t480, ptr %t481
  %t482 = load i64, ptr %t481
  %t483 = load ptr, ptr %t415
  %t484 = call i64 @up_strbuf_append(i64 %t482, ptr %t483)
  %t485 = load i64, ptr %t479
  store i64 0, ptr %t486
  br label %fcond_184
fcond_184:
  %t488 = load i64, ptr %t486
  %t489 = icmp slt i64 %t488, %t485
  br i1 %t489, label %fbody_185, label %fend_187
fbody_185:
  store i64 %t488, ptr %t487
  %t490 = load i64, ptr %t481
  %t491 = and i64 48, 255
  %t492 = trunc i64 %t491 to i8
  %t493 = call i64 @up_strbuf_append_byte(i64 %t490, i8 %t492)
  br label %fstep_186
fstep_186:
  %t494 = load i64, ptr %t486
  %t495 = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %t494, i64 1)
  %t496 = extractvalue {i64, i1} %t495, 0
  %t497 = extractvalue {i64, i1} %t495, 1
  store i64 %t496, ptr %t486
  br i1 %t497, label %fend_187, label %fcond_184
fend_187:
  %t498 = load i64, ptr %t481
  %t499 = load ptr, ptr %t186
  %t500 = call i64 @up_strbuf_append(i64 %t498, ptr %t499)
  %t501 = load i64, ptr %t481
  %t502 = call ptr @up_strbuf_str(i64 %t501)
  %t503 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t502, i32 %t503)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t502
endif_183:
  %t504 = load ptr, ptr %t415
  %t505 = load ptr, ptr %t186
  %t506 = call ptr @up_str_concat(ptr %t504, ptr %t505)
  store ptr %t506, ptr %t507
  %t508 = load i64, ptr %t19
  %t509 = icmp eq i64 %t508, 0
  br i1 %t509, label %then_188, label %endif_190
then_188:
  store i64 2, ptr %t19
  br label %endif_190
endif_190:
  %t510 = load ptr, ptr %t507
  store ptr null, ptr %t507
  %t511 = load i64, ptr %t18
  %t512 = load i64, ptr %t19
  %t513 = load i64, ptr %t91
  %t514 = call ptr @up_rt_str_core_rtFmtApplyAlign(ptr %t510, i64 %t511, i64 %t512, i64 %t513)
  %t515 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t514, i32 %t515)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t514
}

define internal ptr @up_enc_utf8_sanitize(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t5 = alloca i64
  %t13 = alloca %UpSpan
  %t14 = alloca i64
  %t15 = alloca i1
  %t22 = alloca i64
  %t27 = alloca i1
  %t28 = alloca i1
  %t43 = alloca i64
  %t49 = alloca i1
  %t50 = alloca i1
  %t65 = alloca i64
  %t70 = alloca i64
  %t71 = alloca i1
  %t79 = alloca i1
  %t80 = alloca i1
  %t81 = alloca i1
  %t89 = alloca i1
  %t90 = alloca i1
  %t101 = alloca i1
  %t102 = alloca i1
  %t117 = alloca i64
  %t122 = alloca i64
  %t127 = alloca i64
  %t128 = alloca i1
  %t129 = alloca i1
  %t141 = alloca i1
  %t142 = alloca i1
  %t143 = alloca i1
  %t151 = alloca i1
  %t152 = alloca i1
  %t167 = alloca i64
  %t182 = alloca i64
  %t192 = alloca i1
  %t193 = alloca i1
  %t194 = alloca i1
  %t227 = alloca i1
  %t228 = alloca i1
  %t243 = alloca i64
  %t248 = alloca i64
  %t249 = alloca i1
  %t257 = alloca i1
  %t258 = alloca i1
  %t259 = alloca i1
  %t267 = alloca i1
  %t268 = alloca i1
  %t308 = alloca i1
  %t309 = alloca i1
  %t324 = alloca i64
  %t329 = alloca i64
  %t334 = alloca i64
  %t335 = alloca i1
  %t336 = alloca i1
  %t348 = alloca i1
  %t349 = alloca i1
  %t350 = alloca i1
  %t358 = alloca i1
  %t359 = alloca i1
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
  %t8 = load ptr, ptr %t2
  %t9 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t8, i32 %t9)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t8
endif_3:
  %t10 = load ptr, ptr %t2
  %t11 = load i64, ptr %t5
  %t12 = call %UpSpan @up_str_read_n(ptr %t10, i64 0, i64 %t11, i32 734, i32 1)
  store %UpSpan %t12, ptr %t13
  store i64 0, ptr %t14
  store i1 true, ptr %t15
  br label %wcond_4
wcond_4:
  %t16 = load i64, ptr %t14
  %t17 = load i64, ptr %t5
  %t18 = icmp slt i64 %t16, %t17
  br i1 %t18, label %wbody_5, label %wend_6
wbody_5:
  %t19 = load %UpSpan, ptr %t13
  %t20 = load i64, ptr %t14
  %t21 = call i64 @up_span_byte_at(%UpSpan %t19, i64 %t20, i32 738, i32 1)
  store i64 %t21, ptr %t22
  %t23 = load i64, ptr %t22
  %t24 = icmp slt i64 %t23, 128
  br i1 %t24, label %then_7, label %else_8
then_7:
  %t25 = load i64, ptr %t14
  %t26 = add i64 %t25, 1
  store i64 %t26, ptr %t14
  br label %endif_9
else_8:
  %t29 = load i64, ptr %t22
  %t30 = icmp sge i64 %t29, 194
  store i1 %t30, ptr %t28
  br i1 %t30, label %srhs_10, label %send_11
srhs_10:
  %t31 = load i64, ptr %t22
  %t32 = icmp sle i64 %t31, 223
  store i1 %t32, ptr %t28
  br label %send_11
send_11:
  %t33 = load i1, ptr %t28
  store i1 %t33, ptr %t27
  br i1 %t33, label %srhs_12, label %send_13
srhs_12:
  %t34 = load i64, ptr %t14
  %t35 = add i64 %t34, 1
  %t36 = load i64, ptr %t5
  %t37 = icmp slt i64 %t35, %t36
  store i1 %t37, ptr %t27
  br label %send_13
send_13:
  %t38 = load i1, ptr %t27
  br i1 %t38, label %then_14, label %else_15
then_14:
  %t39 = load %UpSpan, ptr %t13
  %t40 = load i64, ptr %t14
  %t41 = add i64 %t40, 1
  %t42 = call i64 @up_span_byte_at(%UpSpan %t39, i64 %t41, i32 742, i32 1)
  store i64 %t42, ptr %t43
  %t44 = load i64, ptr %t43
  %t45 = and i64 %t44, 192
  %t46 = icmp eq i64 %t45, 128
  br i1 %t46, label %then_17, label %else_18
then_17:
  %t47 = load i64, ptr %t14
  %t48 = add i64 %t47, 2
  store i64 %t48, ptr %t14
  br label %endif_19
else_18:
  store i1 false, ptr %t15
  br label %wend_6
endif_19:
  br label %endif_16
else_15:
  %t51 = load i64, ptr %t22
  %t52 = icmp sge i64 %t51, 224
  store i1 %t52, ptr %t50
  br i1 %t52, label %srhs_20, label %send_21
srhs_20:
  %t53 = load i64, ptr %t22
  %t54 = icmp sle i64 %t53, 239
  store i1 %t54, ptr %t50
  br label %send_21
send_21:
  %t55 = load i1, ptr %t50
  store i1 %t55, ptr %t49
  br i1 %t55, label %srhs_22, label %send_23
srhs_22:
  %t56 = load i64, ptr %t14
  %t57 = add i64 %t56, 2
  %t58 = load i64, ptr %t5
  %t59 = icmp slt i64 %t57, %t58
  store i1 %t59, ptr %t49
  br label %send_23
send_23:
  %t60 = load i1, ptr %t49
  br i1 %t60, label %then_24, label %else_25
then_24:
  %t61 = load %UpSpan, ptr %t13
  %t62 = load i64, ptr %t14
  %t63 = add i64 %t62, 1
  %t64 = call i64 @up_span_byte_at(%UpSpan %t61, i64 %t63, i32 745, i32 1)
  store i64 %t64, ptr %t65
  %t66 = load %UpSpan, ptr %t13
  %t67 = load i64, ptr %t14
  %t68 = add i64 %t67, 2
  %t69 = call i64 @up_span_byte_at(%UpSpan %t66, i64 %t68, i32 746, i32 1)
  store i64 %t69, ptr %t70
  %t72 = load i64, ptr %t65
  %t73 = and i64 %t72, 192
  %t74 = icmp eq i64 %t73, 128
  store i1 %t74, ptr %t71
  br i1 %t74, label %srhs_27, label %send_28
srhs_27:
  %t75 = load i64, ptr %t70
  %t76 = and i64 %t75, 192
  %t77 = icmp eq i64 %t76, 128
  store i1 %t77, ptr %t71
  br label %send_28
send_28:
  %t78 = load i1, ptr %t71
  store i1 %t78, ptr %t79
  %t82 = load i1, ptr %t79
  store i1 %t82, ptr %t81
  br i1 %t82, label %srhs_29, label %send_30
srhs_29:
  %t83 = load i64, ptr %t22
  %t84 = icmp eq i64 %t83, 224
  store i1 %t84, ptr %t81
  br label %send_30
send_30:
  %t85 = load i1, ptr %t81
  store i1 %t85, ptr %t80
  br i1 %t85, label %srhs_31, label %send_32
srhs_31:
  %t86 = load i64, ptr %t65
  %t87 = icmp slt i64 %t86, 160
  store i1 %t87, ptr %t80
  br label %send_32
send_32:
  %t88 = load i1, ptr %t80
  br i1 %t88, label %then_33, label %endif_35
then_33:
  store i1 false, ptr %t79
  br label %endif_35
endif_35:
  %t91 = load i1, ptr %t79
  store i1 %t91, ptr %t90
  br i1 %t91, label %srhs_36, label %send_37
srhs_36:
  %t92 = load i64, ptr %t22
  %t93 = icmp eq i64 %t92, 237
  store i1 %t93, ptr %t90
  br label %send_37
send_37:
  %t94 = load i1, ptr %t90
  store i1 %t94, ptr %t89
  br i1 %t94, label %srhs_38, label %send_39
srhs_38:
  %t95 = load i64, ptr %t65
  %t96 = icmp sge i64 %t95, 160
  store i1 %t96, ptr %t89
  br label %send_39
send_39:
  %t97 = load i1, ptr %t89
  br i1 %t97, label %then_40, label %endif_42
then_40:
  store i1 false, ptr %t79
  br label %endif_42
endif_42:
  %t98 = load i1, ptr %t79
  br i1 %t98, label %then_43, label %else_44
then_43:
  %t99 = load i64, ptr %t14
  %t100 = add i64 %t99, 3
  store i64 %t100, ptr %t14
  br label %endif_45
else_44:
  store i1 false, ptr %t15
  br label %wend_6
endif_45:
  br label %endif_26
else_25:
  %t103 = load i64, ptr %t22
  %t104 = icmp sge i64 %t103, 240
  store i1 %t104, ptr %t102
  br i1 %t104, label %srhs_46, label %send_47
srhs_46:
  %t105 = load i64, ptr %t22
  %t106 = icmp sle i64 %t105, 244
  store i1 %t106, ptr %t102
  br label %send_47
send_47:
  %t107 = load i1, ptr %t102
  store i1 %t107, ptr %t101
  br i1 %t107, label %srhs_48, label %send_49
srhs_48:
  %t108 = load i64, ptr %t14
  %t109 = add i64 %t108, 3
  %t110 = load i64, ptr %t5
  %t111 = icmp slt i64 %t109, %t110
  store i1 %t111, ptr %t101
  br label %send_49
send_49:
  %t112 = load i1, ptr %t101
  br i1 %t112, label %then_50, label %else_51
then_50:
  %t113 = load %UpSpan, ptr %t13
  %t114 = load i64, ptr %t14
  %t115 = add i64 %t114, 1
  %t116 = call i64 @up_span_byte_at(%UpSpan %t113, i64 %t115, i32 752, i32 1)
  store i64 %t116, ptr %t117
  %t118 = load %UpSpan, ptr %t13
  %t119 = load i64, ptr %t14
  %t120 = add i64 %t119, 2
  %t121 = call i64 @up_span_byte_at(%UpSpan %t118, i64 %t120, i32 753, i32 1)
  store i64 %t121, ptr %t122
  %t123 = load %UpSpan, ptr %t13
  %t124 = load i64, ptr %t14
  %t125 = add i64 %t124, 3
  %t126 = call i64 @up_span_byte_at(%UpSpan %t123, i64 %t125, i32 754, i32 1)
  store i64 %t126, ptr %t127
  %t130 = load i64, ptr %t117
  %t131 = and i64 %t130, 192
  %t132 = icmp eq i64 %t131, 128
  store i1 %t132, ptr %t129
  br i1 %t132, label %srhs_53, label %send_54
srhs_53:
  %t133 = load i64, ptr %t122
  %t134 = and i64 %t133, 192
  %t135 = icmp eq i64 %t134, 128
  store i1 %t135, ptr %t129
  br label %send_54
send_54:
  %t136 = load i1, ptr %t129
  store i1 %t136, ptr %t128
  br i1 %t136, label %srhs_55, label %send_56
srhs_55:
  %t137 = load i64, ptr %t127
  %t138 = and i64 %t137, 192
  %t139 = icmp eq i64 %t138, 128
  store i1 %t139, ptr %t128
  br label %send_56
send_56:
  %t140 = load i1, ptr %t128
  store i1 %t140, ptr %t141
  %t144 = load i1, ptr %t141
  store i1 %t144, ptr %t143
  br i1 %t144, label %srhs_57, label %send_58
srhs_57:
  %t145 = load i64, ptr %t22
  %t146 = icmp eq i64 %t145, 240
  store i1 %t146, ptr %t143
  br label %send_58
send_58:
  %t147 = load i1, ptr %t143
  store i1 %t147, ptr %t142
  br i1 %t147, label %srhs_59, label %send_60
srhs_59:
  %t148 = load i64, ptr %t117
  %t149 = icmp slt i64 %t148, 144
  store i1 %t149, ptr %t142
  br label %send_60
send_60:
  %t150 = load i1, ptr %t142
  br i1 %t150, label %then_61, label %endif_63
then_61:
  store i1 false, ptr %t141
  br label %endif_63
endif_63:
  %t153 = load i1, ptr %t141
  store i1 %t153, ptr %t152
  br i1 %t153, label %srhs_64, label %send_65
srhs_64:
  %t154 = load i64, ptr %t22
  %t155 = icmp eq i64 %t154, 244
  store i1 %t155, ptr %t152
  br label %send_65
send_65:
  %t156 = load i1, ptr %t152
  store i1 %t156, ptr %t151
  br i1 %t156, label %srhs_66, label %send_67
srhs_66:
  %t157 = load i64, ptr %t117
  %t158 = icmp sgt i64 %t157, 143
  store i1 %t158, ptr %t151
  br label %send_67
send_67:
  %t159 = load i1, ptr %t151
  br i1 %t159, label %then_68, label %endif_70
then_68:
  store i1 false, ptr %t141
  br label %endif_70
endif_70:
  %t160 = load i1, ptr %t141
  br i1 %t160, label %then_71, label %else_72
then_71:
  %t161 = load i64, ptr %t14
  %t162 = add i64 %t161, 4
  store i64 %t162, ptr %t14
  br label %endif_73
else_72:
  store i1 false, ptr %t15
  br label %wend_6
endif_73:
  br label %endif_52
else_51:
  store i1 false, ptr %t15
  br label %wend_6
endif_52:
  br label %endif_26
endif_26:
  br label %endif_16
endif_16:
  br label %endif_9
endif_9:
  br label %wcond_4
wend_6:
  %t163 = load i1, ptr %t15
  br i1 %t163, label %then_74, label %endif_76
then_74:
  %t164 = load ptr, ptr %t2
  %t165 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t164, i32 %t165)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t164
endif_76:
  %t166 = call i64 @up_strbuf_new()
  store i64 %t166, ptr %t167
  %t168 = load i64, ptr %t14
  %t169 = icmp sgt i64 %t168, 0
  br i1 %t169, label %then_77, label %endif_79
then_77:
  %t170 = call i32 @up_scope_enter()
  %t171 = load i64, ptr %t167
  %t172 = load ptr, ptr %t2
  %t173 = load i64, ptr %t14
  %t174 = call ptr @up_str_slice(ptr %t172, i64 0, i64 %t173)
  %t175 = call i64 @up_strbuf_append(i64 %t171, ptr %t174)
  call void @up_scope_exit(i32 %t170)
  br label %endif_79
endif_79:
  br label %wcond_80
wcond_80:
  %t176 = load i64, ptr %t14
  %t177 = load i64, ptr %t5
  %t178 = icmp slt i64 %t176, %t177
  br i1 %t178, label %wbody_81, label %wend_82
wbody_81:
  %t179 = load %UpSpan, ptr %t13
  %t180 = load i64, ptr %t14
  %t181 = call i64 @up_span_byte_at(%UpSpan %t179, i64 %t180, i32 768, i32 1)
  store i64 %t181, ptr %t182
  %t183 = load i64, ptr %t182
  %t184 = icmp slt i64 %t183, 128
  br i1 %t184, label %then_83, label %else_84
then_83:
  %t185 = load i64, ptr %t167
  %t186 = load i64, ptr %t182
  %t187 = and i64 %t186, 255
  %t188 = trunc i64 %t187 to i8
  %t189 = call i64 @up_strbuf_append_byte(i64 %t185, i8 %t188)
  %t190 = load i64, ptr %t14
  %t191 = add i64 %t190, 1
  store i64 %t191, ptr %t14
  br label %endif_85
else_84:
  %t195 = load i64, ptr %t182
  %t196 = icmp sge i64 %t195, 194
  store i1 %t196, ptr %t194
  br i1 %t196, label %srhs_86, label %send_87
srhs_86:
  %t197 = load i64, ptr %t182
  %t198 = icmp sle i64 %t197, 223
  store i1 %t198, ptr %t194
  br label %send_87
send_87:
  %t199 = load i1, ptr %t194
  store i1 %t199, ptr %t193
  br i1 %t199, label %srhs_88, label %send_89
srhs_88:
  %t200 = load i64, ptr %t14
  %t201 = add i64 %t200, 1
  %t202 = load i64, ptr %t5
  %t203 = icmp slt i64 %t201, %t202
  store i1 %t203, ptr %t193
  br label %send_89
send_89:
  %t204 = load i1, ptr %t193
  store i1 %t204, ptr %t192
  br i1 %t204, label %srhs_90, label %send_91
srhs_90:
  %t205 = load %UpSpan, ptr %t13
  %t206 = load i64, ptr %t14
  %t207 = add i64 %t206, 1
  %t208 = call i64 @up_span_byte_at(%UpSpan %t205, i64 %t207, i32 772, i32 1)
  %t209 = and i64 %t208, 192
  %t210 = icmp eq i64 %t209, 128
  store i1 %t210, ptr %t192
  br label %send_91
send_91:
  %t211 = load i1, ptr %t192
  br i1 %t211, label %then_92, label %else_93
then_92:
  %t212 = load i64, ptr %t167
  %t213 = load i64, ptr %t182
  %t214 = and i64 %t213, 255
  %t215 = trunc i64 %t214 to i8
  %t216 = call i64 @up_strbuf_append_byte(i64 %t212, i8 %t215)
  %t217 = load i64, ptr %t167
  %t218 = load %UpSpan, ptr %t13
  %t219 = load i64, ptr %t14
  %t220 = add i64 %t219, 1
  %t221 = call i64 @up_span_byte_at(%UpSpan %t218, i64 %t220, i32 774, i32 1)
  %t222 = and i64 %t221, 255
  %t223 = trunc i64 %t222 to i8
  %t224 = call i64 @up_strbuf_append_byte(i64 %t217, i8 %t223)
  %t225 = load i64, ptr %t14
  %t226 = add i64 %t225, 2
  store i64 %t226, ptr %t14
  br label %endif_94
else_93:
  %t229 = load i64, ptr %t182
  %t230 = icmp sge i64 %t229, 224
  store i1 %t230, ptr %t228
  br i1 %t230, label %srhs_95, label %send_96
srhs_95:
  %t231 = load i64, ptr %t182
  %t232 = icmp sle i64 %t231, 239
  store i1 %t232, ptr %t228
  br label %send_96
send_96:
  %t233 = load i1, ptr %t228
  store i1 %t233, ptr %t227
  br i1 %t233, label %srhs_97, label %send_98
srhs_97:
  %t234 = load i64, ptr %t14
  %t235 = add i64 %t234, 2
  %t236 = load i64, ptr %t5
  %t237 = icmp slt i64 %t235, %t236
  store i1 %t237, ptr %t227
  br label %send_98
send_98:
  %t238 = load i1, ptr %t227
  br i1 %t238, label %then_99, label %else_100
then_99:
  %t239 = load %UpSpan, ptr %t13
  %t240 = load i64, ptr %t14
  %t241 = add i64 %t240, 1
  %t242 = call i64 @up_span_byte_at(%UpSpan %t239, i64 %t241, i32 777, i32 1)
  store i64 %t242, ptr %t243
  %t244 = load %UpSpan, ptr %t13
  %t245 = load i64, ptr %t14
  %t246 = add i64 %t245, 2
  %t247 = call i64 @up_span_byte_at(%UpSpan %t244, i64 %t246, i32 778, i32 1)
  store i64 %t247, ptr %t248
  %t250 = load i64, ptr %t243
  %t251 = and i64 %t250, 192
  %t252 = icmp eq i64 %t251, 128
  store i1 %t252, ptr %t249
  br i1 %t252, label %srhs_102, label %send_103
srhs_102:
  %t253 = load i64, ptr %t248
  %t254 = and i64 %t253, 192
  %t255 = icmp eq i64 %t254, 128
  store i1 %t255, ptr %t249
  br label %send_103
send_103:
  %t256 = load i1, ptr %t249
  store i1 %t256, ptr %t257
  %t260 = load i1, ptr %t257
  store i1 %t260, ptr %t259
  br i1 %t260, label %srhs_104, label %send_105
srhs_104:
  %t261 = load i64, ptr %t182
  %t262 = icmp eq i64 %t261, 224
  store i1 %t262, ptr %t259
  br label %send_105
send_105:
  %t263 = load i1, ptr %t259
  store i1 %t263, ptr %t258
  br i1 %t263, label %srhs_106, label %send_107
srhs_106:
  %t264 = load i64, ptr %t243
  %t265 = icmp slt i64 %t264, 160
  store i1 %t265, ptr %t258
  br label %send_107
send_107:
  %t266 = load i1, ptr %t258
  br i1 %t266, label %then_108, label %endif_110
then_108:
  store i1 false, ptr %t257
  br label %endif_110
endif_110:
  %t269 = load i1, ptr %t257
  store i1 %t269, ptr %t268
  br i1 %t269, label %srhs_111, label %send_112
srhs_111:
  %t270 = load i64, ptr %t182
  %t271 = icmp eq i64 %t270, 237
  store i1 %t271, ptr %t268
  br label %send_112
send_112:
  %t272 = load i1, ptr %t268
  store i1 %t272, ptr %t267
  br i1 %t272, label %srhs_113, label %send_114
srhs_113:
  %t273 = load i64, ptr %t243
  %t274 = icmp sge i64 %t273, 160
  store i1 %t274, ptr %t267
  br label %send_114
send_114:
  %t275 = load i1, ptr %t267
  br i1 %t275, label %then_115, label %endif_117
then_115:
  store i1 false, ptr %t257
  br label %endif_117
endif_117:
  %t276 = load i1, ptr %t257
  br i1 %t276, label %then_118, label %else_119
then_118:
  %t277 = load i64, ptr %t167
  %t278 = load i64, ptr %t182
  %t279 = and i64 %t278, 255
  %t280 = trunc i64 %t279 to i8
  %t281 = call i64 @up_strbuf_append_byte(i64 %t277, i8 %t280)
  %t282 = load i64, ptr %t167
  %t283 = load i64, ptr %t243
  %t284 = and i64 %t283, 255
  %t285 = trunc i64 %t284 to i8
  %t286 = call i64 @up_strbuf_append_byte(i64 %t282, i8 %t285)
  %t287 = load i64, ptr %t167
  %t288 = load i64, ptr %t248
  %t289 = and i64 %t288, 255
  %t290 = trunc i64 %t289 to i8
  %t291 = call i64 @up_strbuf_append_byte(i64 %t287, i8 %t290)
  %t292 = load i64, ptr %t14
  %t293 = add i64 %t292, 3
  store i64 %t293, ptr %t14
  br label %endif_120
else_119:
  %t294 = load i64, ptr %t167
  %t295 = and i64 239, 255
  %t296 = trunc i64 %t295 to i8
  %t297 = call i64 @up_strbuf_append_byte(i64 %t294, i8 %t296)
  %t298 = load i64, ptr %t167
  %t299 = and i64 191, 255
  %t300 = trunc i64 %t299 to i8
  %t301 = call i64 @up_strbuf_append_byte(i64 %t298, i8 %t300)
  %t302 = load i64, ptr %t167
  %t303 = and i64 189, 255
  %t304 = trunc i64 %t303 to i8
  %t305 = call i64 @up_strbuf_append_byte(i64 %t302, i8 %t304)
  %t306 = load i64, ptr %t14
  %t307 = add i64 %t306, 1
  store i64 %t307, ptr %t14
  br label %endif_120
endif_120:
  br label %endif_101
else_100:
  %t310 = load i64, ptr %t182
  %t311 = icmp sge i64 %t310, 240
  store i1 %t311, ptr %t309
  br i1 %t311, label %srhs_121, label %send_122
srhs_121:
  %t312 = load i64, ptr %t182
  %t313 = icmp sle i64 %t312, 244
  store i1 %t313, ptr %t309
  br label %send_122
send_122:
  %t314 = load i1, ptr %t309
  store i1 %t314, ptr %t308
  br i1 %t314, label %srhs_123, label %send_124
srhs_123:
  %t315 = load i64, ptr %t14
  %t316 = add i64 %t315, 3
  %t317 = load i64, ptr %t5
  %t318 = icmp slt i64 %t316, %t317
  store i1 %t318, ptr %t308
  br label %send_124
send_124:
  %t319 = load i1, ptr %t308
  br i1 %t319, label %then_125, label %else_126
then_125:
  %t320 = load %UpSpan, ptr %t13
  %t321 = load i64, ptr %t14
  %t322 = add i64 %t321, 1
  %t323 = call i64 @up_span_byte_at(%UpSpan %t320, i64 %t322, i32 792, i32 1)
  store i64 %t323, ptr %t324
  %t325 = load %UpSpan, ptr %t13
  %t326 = load i64, ptr %t14
  %t327 = add i64 %t326, 2
  %t328 = call i64 @up_span_byte_at(%UpSpan %t325, i64 %t327, i32 793, i32 1)
  store i64 %t328, ptr %t329
  %t330 = load %UpSpan, ptr %t13
  %t331 = load i64, ptr %t14
  %t332 = add i64 %t331, 3
  %t333 = call i64 @up_span_byte_at(%UpSpan %t330, i64 %t332, i32 794, i32 1)
  store i64 %t333, ptr %t334
  %t337 = load i64, ptr %t324
  %t338 = and i64 %t337, 192
  %t339 = icmp eq i64 %t338, 128
  store i1 %t339, ptr %t336
  br i1 %t339, label %srhs_128, label %send_129
srhs_128:
  %t340 = load i64, ptr %t329
  %t341 = and i64 %t340, 192
  %t342 = icmp eq i64 %t341, 128
  store i1 %t342, ptr %t336
  br label %send_129
send_129:
  %t343 = load i1, ptr %t336
  store i1 %t343, ptr %t335
  br i1 %t343, label %srhs_130, label %send_131
srhs_130:
  %t344 = load i64, ptr %t334
  %t345 = and i64 %t344, 192
  %t346 = icmp eq i64 %t345, 128
  store i1 %t346, ptr %t335
  br label %send_131
send_131:
  %t347 = load i1, ptr %t335
  store i1 %t347, ptr %t348
  %t351 = load i1, ptr %t348
  store i1 %t351, ptr %t350
  br i1 %t351, label %srhs_132, label %send_133
srhs_132:
  %t352 = load i64, ptr %t182
  %t353 = icmp eq i64 %t352, 240
  store i1 %t353, ptr %t350
  br label %send_133
send_133:
  %t354 = load i1, ptr %t350
  store i1 %t354, ptr %t349
  br i1 %t354, label %srhs_134, label %send_135
srhs_134:
  %t355 = load i64, ptr %t324
  %t356 = icmp slt i64 %t355, 144
  store i1 %t356, ptr %t349
  br label %send_135
send_135:
  %t357 = load i1, ptr %t349
  br i1 %t357, label %then_136, label %endif_138
then_136:
  store i1 false, ptr %t348
  br label %endif_138
endif_138:
  %t360 = load i1, ptr %t348
  store i1 %t360, ptr %t359
  br i1 %t360, label %srhs_139, label %send_140
srhs_139:
  %t361 = load i64, ptr %t182
  %t362 = icmp eq i64 %t361, 244
  store i1 %t362, ptr %t359
  br label %send_140
send_140:
  %t363 = load i1, ptr %t359
  store i1 %t363, ptr %t358
  br i1 %t363, label %srhs_141, label %send_142
srhs_141:
  %t364 = load i64, ptr %t324
  %t365 = icmp sgt i64 %t364, 143
  store i1 %t365, ptr %t358
  br label %send_142
send_142:
  %t366 = load i1, ptr %t358
  br i1 %t366, label %then_143, label %endif_145
then_143:
  store i1 false, ptr %t348
  br label %endif_145
endif_145:
  %t367 = load i1, ptr %t348
  br i1 %t367, label %then_146, label %else_147
then_146:
  %t368 = load i64, ptr %t167
  %t369 = load i64, ptr %t182
  %t370 = and i64 %t369, 255
  %t371 = trunc i64 %t370 to i8
  %t372 = call i64 @up_strbuf_append_byte(i64 %t368, i8 %t371)
  %t373 = load i64, ptr %t167
  %t374 = load i64, ptr %t324
  %t375 = and i64 %t374, 255
  %t376 = trunc i64 %t375 to i8
  %t377 = call i64 @up_strbuf_append_byte(i64 %t373, i8 %t376)
  %t378 = load i64, ptr %t167
  %t379 = load i64, ptr %t329
  %t380 = and i64 %t379, 255
  %t381 = trunc i64 %t380 to i8
  %t382 = call i64 @up_strbuf_append_byte(i64 %t378, i8 %t381)
  %t383 = load i64, ptr %t167
  %t384 = load i64, ptr %t334
  %t385 = and i64 %t384, 255
  %t386 = trunc i64 %t385 to i8
  %t387 = call i64 @up_strbuf_append_byte(i64 %t383, i8 %t386)
  %t388 = load i64, ptr %t14
  %t389 = add i64 %t388, 4
  store i64 %t389, ptr %t14
  br label %endif_148
else_147:
  %t390 = load i64, ptr %t167
  %t391 = and i64 239, 255
  %t392 = trunc i64 %t391 to i8
  %t393 = call i64 @up_strbuf_append_byte(i64 %t390, i8 %t392)
  %t394 = load i64, ptr %t167
  %t395 = and i64 191, 255
  %t396 = trunc i64 %t395 to i8
  %t397 = call i64 @up_strbuf_append_byte(i64 %t394, i8 %t396)
  %t398 = load i64, ptr %t167
  %t399 = and i64 189, 255
  %t400 = trunc i64 %t399 to i8
  %t401 = call i64 @up_strbuf_append_byte(i64 %t398, i8 %t400)
  %t402 = load i64, ptr %t14
  %t403 = add i64 %t402, 1
  store i64 %t403, ptr %t14
  br label %endif_148
endif_148:
  br label %endif_127
else_126:
  %t404 = load i64, ptr %t167
  %t405 = and i64 239, 255
  %t406 = trunc i64 %t405 to i8
  %t407 = call i64 @up_strbuf_append_byte(i64 %t404, i8 %t406)
  %t408 = load i64, ptr %t167
  %t409 = and i64 191, 255
  %t410 = trunc i64 %t409 to i8
  %t411 = call i64 @up_strbuf_append_byte(i64 %t408, i8 %t410)
  %t412 = load i64, ptr %t167
  %t413 = and i64 189, 255
  %t414 = trunc i64 %t413 to i8
  %t415 = call i64 @up_strbuf_append_byte(i64 %t412, i8 %t414)
  %t416 = load i64, ptr %t14
  %t417 = add i64 %t416, 1
  store i64 %t417, ptr %t14
  br label %endif_127
endif_127:
  br label %endif_101
endif_101:
  br label %endif_94
endif_94:
  br label %endif_85
endif_85:
  br label %wcond_80
wend_82:
  %t418 = load i64, ptr %t167
  %t419 = call ptr @up_strbuf_str(i64 %t418)
  %t420 = call i32 @up_scope_parent(i32 %t1)
  call void @up_str_promote(ptr %t419, i32 %t420)
  call void @up_scope_exit(i32 %t1)
  ret ptr %t419
}

define internal i64 @up_strings_utf8_codepoints(ptr %p0) {
entry:
  %t2 = alloca ptr
  %t4 = alloca i64
  %t7 = alloca i64
  %t15 = alloca %UpSpan
  %t16 = alloca i64
  %t23 = alloca i64
  %t31 = alloca i1
  %t32 = alloca i1
  %t47 = alloca i64
  %t66 = alloca i1
  %t67 = alloca i1
  %t82 = alloca i64
  %t87 = alloca i64
  %t88 = alloca i1
  %t96 = alloca i1
  %t97 = alloca i1
  %t98 = alloca i1
  %t106 = alloca i1
  %t107 = alloca i1
  %t136 = alloca i1
  %t137 = alloca i1
  %t152 = alloca i64
  %t157 = alloca i64
  %t162 = alloca i64
  %t163 = alloca i1
  %t164 = alloca i1
  %t176 = alloca i1
  %t177 = alloca i1
  %t178 = alloca i1
  %t186 = alloca i1
  %t187 = alloca i1
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store ptr %p0, ptr %t2
  %t3 = call i64 @up_list_new(i32 %t1, i64 0, i64 8, i8 0, i32 819, i32 1)
  store i64 %t3, ptr %t4
  %t5 = load ptr, ptr %t2
  %t6 = call i64 @up_str_len(ptr %t5)
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  %t9 = icmp eq i64 %t8, 0
  br i1 %t9, label %then_1, label %endif_3
then_1:
  %t10 = load i64, ptr %t4
  %t11 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t10, i32 %t11)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t10
endif_3:
  %t12 = load ptr, ptr %t2
  %t13 = load i64, ptr %t7
  %t14 = call %UpSpan @up_str_read_n(ptr %t12, i64 0, i64 %t13, i32 822, i32 1)
  store %UpSpan %t14, ptr %t15
  store i64 0, ptr %t16
  br label %wcond_4
wcond_4:
  %t17 = load i64, ptr %t16
  %t18 = load i64, ptr %t7
  %t19 = icmp slt i64 %t17, %t18
  br i1 %t19, label %wbody_5, label %wend_6
wbody_5:
  %t20 = load %UpSpan, ptr %t15
  %t21 = load i64, ptr %t16
  %t22 = call i64 @up_span_byte_at(%UpSpan %t20, i64 %t21, i32 825, i32 1)
  store i64 %t22, ptr %t23
  %t24 = load i64, ptr %t23
  %t25 = icmp slt i64 %t24, 128
  br i1 %t25, label %then_7, label %else_8
then_7:
  %t26 = load i64, ptr %t4
  %t27 = load i64, ptr %t23
  %t28 = call ptr @up_list_push_slot(i64 %t26, i32 827, i32 1)
  store i64 %t27, ptr %t28, !tbaa !20
  %t29 = load i64, ptr %t16
  %t30 = add i64 %t29, 1
  store i64 %t30, ptr %t16
  br label %endif_9
else_8:
  %t33 = load i64, ptr %t23
  %t34 = icmp sge i64 %t33, 194
  store i1 %t34, ptr %t32
  br i1 %t34, label %srhs_10, label %send_11
srhs_10:
  %t35 = load i64, ptr %t23
  %t36 = icmp sle i64 %t35, 223
  store i1 %t36, ptr %t32
  br label %send_11
send_11:
  %t37 = load i1, ptr %t32
  store i1 %t37, ptr %t31
  br i1 %t37, label %srhs_12, label %send_13
srhs_12:
  %t38 = load i64, ptr %t16
  %t39 = add i64 %t38, 1
  %t40 = load i64, ptr %t7
  %t41 = icmp slt i64 %t39, %t40
  store i1 %t41, ptr %t31
  br label %send_13
send_13:
  %t42 = load i1, ptr %t31
  br i1 %t42, label %then_14, label %else_15
then_14:
  %t43 = load %UpSpan, ptr %t15
  %t44 = load i64, ptr %t16
  %t45 = add i64 %t44, 1
  %t46 = call i64 @up_span_byte_at(%UpSpan %t43, i64 %t45, i32 830, i32 1)
  store i64 %t46, ptr %t47
  %t48 = load i64, ptr %t47
  %t49 = and i64 %t48, 192
  %t50 = icmp eq i64 %t49, 128
  br i1 %t50, label %then_17, label %else_18
then_17:
  %t51 = load i64, ptr %t4
  %t52 = load i64, ptr %t23
  %t53 = and i64 %t52, 31
  %t55 = and i64 6, 63
  %t54 = shl i64 %t53, %t55
  %t56 = load i64, ptr %t47
  %t57 = and i64 %t56, 63
  %t58 = or i64 %t54, %t57
  %t59 = call ptr @up_list_push_slot(i64 %t51, i32 832, i32 1)
  store i64 %t58, ptr %t59, !tbaa !20
  %t60 = load i64, ptr %t16
  %t61 = add i64 %t60, 2
  store i64 %t61, ptr %t16
  br label %endif_19
else_18:
  %t62 = load i64, ptr %t4
  %t63 = call ptr @up_list_push_slot(i64 %t62, i32 835, i32 1)
  store i64 65533, ptr %t63, !tbaa !20
  %t64 = load i64, ptr %t16
  %t65 = add i64 %t64, 1
  store i64 %t65, ptr %t16
  br label %endif_19
endif_19:
  br label %endif_16
else_15:
  %t68 = load i64, ptr %t23
  %t69 = icmp sge i64 %t68, 224
  store i1 %t69, ptr %t67
  br i1 %t69, label %srhs_20, label %send_21
srhs_20:
  %t70 = load i64, ptr %t23
  %t71 = icmp sle i64 %t70, 239
  store i1 %t71, ptr %t67
  br label %send_21
send_21:
  %t72 = load i1, ptr %t67
  store i1 %t72, ptr %t66
  br i1 %t72, label %srhs_22, label %send_23
srhs_22:
  %t73 = load i64, ptr %t16
  %t74 = add i64 %t73, 2
  %t75 = load i64, ptr %t7
  %t76 = icmp slt i64 %t74, %t75
  store i1 %t76, ptr %t66
  br label %send_23
send_23:
  %t77 = load i1, ptr %t66
  br i1 %t77, label %then_24, label %else_25
then_24:
  %t78 = load %UpSpan, ptr %t15
  %t79 = load i64, ptr %t16
  %t80 = add i64 %t79, 1
  %t81 = call i64 @up_span_byte_at(%UpSpan %t78, i64 %t80, i32 839, i32 1)
  store i64 %t81, ptr %t82
  %t83 = load %UpSpan, ptr %t15
  %t84 = load i64, ptr %t16
  %t85 = add i64 %t84, 2
  %t86 = call i64 @up_span_byte_at(%UpSpan %t83, i64 %t85, i32 840, i32 1)
  store i64 %t86, ptr %t87
  %t89 = load i64, ptr %t82
  %t90 = and i64 %t89, 192
  %t91 = icmp eq i64 %t90, 128
  store i1 %t91, ptr %t88
  br i1 %t91, label %srhs_27, label %send_28
srhs_27:
  %t92 = load i64, ptr %t87
  %t93 = and i64 %t92, 192
  %t94 = icmp eq i64 %t93, 128
  store i1 %t94, ptr %t88
  br label %send_28
send_28:
  %t95 = load i1, ptr %t88
  store i1 %t95, ptr %t96
  %t99 = load i1, ptr %t96
  store i1 %t99, ptr %t98
  br i1 %t99, label %srhs_29, label %send_30
srhs_29:
  %t100 = load i64, ptr %t23
  %t101 = icmp eq i64 %t100, 224
  store i1 %t101, ptr %t98
  br label %send_30
send_30:
  %t102 = load i1, ptr %t98
  store i1 %t102, ptr %t97
  br i1 %t102, label %srhs_31, label %send_32
srhs_31:
  %t103 = load i64, ptr %t82
  %t104 = icmp slt i64 %t103, 160
  store i1 %t104, ptr %t97
  br label %send_32
send_32:
  %t105 = load i1, ptr %t97
  br i1 %t105, label %then_33, label %endif_35
then_33:
  store i1 false, ptr %t96
  br label %endif_35
endif_35:
  %t108 = load i1, ptr %t96
  store i1 %t108, ptr %t107
  br i1 %t108, label %srhs_36, label %send_37
srhs_36:
  %t109 = load i64, ptr %t23
  %t110 = icmp eq i64 %t109, 237
  store i1 %t110, ptr %t107
  br label %send_37
send_37:
  %t111 = load i1, ptr %t107
  store i1 %t111, ptr %t106
  br i1 %t111, label %srhs_38, label %send_39
srhs_38:
  %t112 = load i64, ptr %t82
  %t113 = icmp sge i64 %t112, 160
  store i1 %t113, ptr %t106
  br label %send_39
send_39:
  %t114 = load i1, ptr %t106
  br i1 %t114, label %then_40, label %endif_42
then_40:
  store i1 false, ptr %t96
  br label %endif_42
endif_42:
  %t115 = load i1, ptr %t96
  br i1 %t115, label %then_43, label %else_44
then_43:
  %t116 = load i64, ptr %t4
  %t117 = load i64, ptr %t23
  %t118 = and i64 %t117, 15
  %t120 = and i64 12, 63
  %t119 = shl i64 %t118, %t120
  %t121 = load i64, ptr %t82
  %t122 = and i64 %t121, 63
  %t124 = and i64 6, 63
  %t123 = shl i64 %t122, %t124
  %t125 = or i64 %t119, %t123
  %t126 = load i64, ptr %t87
  %t127 = and i64 %t126, 63
  %t128 = or i64 %t125, %t127
  %t129 = call ptr @up_list_push_slot(i64 %t116, i32 845, i32 1)
  store i64 %t128, ptr %t129, !tbaa !20
  %t130 = load i64, ptr %t16
  %t131 = add i64 %t130, 3
  store i64 %t131, ptr %t16
  br label %endif_45
else_44:
  %t132 = load i64, ptr %t4
  %t133 = call ptr @up_list_push_slot(i64 %t132, i32 848, i32 1)
  store i64 65533, ptr %t133, !tbaa !20
  %t134 = load i64, ptr %t16
  %t135 = add i64 %t134, 1
  store i64 %t135, ptr %t16
  br label %endif_45
endif_45:
  br label %endif_26
else_25:
  %t138 = load i64, ptr %t23
  %t139 = icmp sge i64 %t138, 240
  store i1 %t139, ptr %t137
  br i1 %t139, label %srhs_46, label %send_47
srhs_46:
  %t140 = load i64, ptr %t23
  %t141 = icmp sle i64 %t140, 244
  store i1 %t141, ptr %t137
  br label %send_47
send_47:
  %t142 = load i1, ptr %t137
  store i1 %t142, ptr %t136
  br i1 %t142, label %srhs_48, label %send_49
srhs_48:
  %t143 = load i64, ptr %t16
  %t144 = add i64 %t143, 3
  %t145 = load i64, ptr %t7
  %t146 = icmp slt i64 %t144, %t145
  store i1 %t146, ptr %t136
  br label %send_49
send_49:
  %t147 = load i1, ptr %t136
  br i1 %t147, label %then_50, label %else_51
then_50:
  %t148 = load %UpSpan, ptr %t15
  %t149 = load i64, ptr %t16
  %t150 = add i64 %t149, 1
  %t151 = call i64 @up_span_byte_at(%UpSpan %t148, i64 %t150, i32 852, i32 1)
  store i64 %t151, ptr %t152
  %t153 = load %UpSpan, ptr %t15
  %t154 = load i64, ptr %t16
  %t155 = add i64 %t154, 2
  %t156 = call i64 @up_span_byte_at(%UpSpan %t153, i64 %t155, i32 853, i32 1)
  store i64 %t156, ptr %t157
  %t158 = load %UpSpan, ptr %t15
  %t159 = load i64, ptr %t16
  %t160 = add i64 %t159, 3
  %t161 = call i64 @up_span_byte_at(%UpSpan %t158, i64 %t160, i32 854, i32 1)
  store i64 %t161, ptr %t162
  %t165 = load i64, ptr %t152
  %t166 = and i64 %t165, 192
  %t167 = icmp eq i64 %t166, 128
  store i1 %t167, ptr %t164
  br i1 %t167, label %srhs_53, label %send_54
srhs_53:
  %t168 = load i64, ptr %t157
  %t169 = and i64 %t168, 192
  %t170 = icmp eq i64 %t169, 128
  store i1 %t170, ptr %t164
  br label %send_54
send_54:
  %t171 = load i1, ptr %t164
  store i1 %t171, ptr %t163
  br i1 %t171, label %srhs_55, label %send_56
srhs_55:
  %t172 = load i64, ptr %t162
  %t173 = and i64 %t172, 192
  %t174 = icmp eq i64 %t173, 128
  store i1 %t174, ptr %t163
  br label %send_56
send_56:
  %t175 = load i1, ptr %t163
  store i1 %t175, ptr %t176
  %t179 = load i1, ptr %t176
  store i1 %t179, ptr %t178
  br i1 %t179, label %srhs_57, label %send_58
srhs_57:
  %t180 = load i64, ptr %t23
  %t181 = icmp eq i64 %t180, 240
  store i1 %t181, ptr %t178
  br label %send_58
send_58:
  %t182 = load i1, ptr %t178
  store i1 %t182, ptr %t177
  br i1 %t182, label %srhs_59, label %send_60
srhs_59:
  %t183 = load i64, ptr %t152
  %t184 = icmp slt i64 %t183, 144
  store i1 %t184, ptr %t177
  br label %send_60
send_60:
  %t185 = load i1, ptr %t177
  br i1 %t185, label %then_61, label %endif_63
then_61:
  store i1 false, ptr %t176
  br label %endif_63
endif_63:
  %t188 = load i1, ptr %t176
  store i1 %t188, ptr %t187
  br i1 %t188, label %srhs_64, label %send_65
srhs_64:
  %t189 = load i64, ptr %t23
  %t190 = icmp eq i64 %t189, 244
  store i1 %t190, ptr %t187
  br label %send_65
send_65:
  %t191 = load i1, ptr %t187
  store i1 %t191, ptr %t186
  br i1 %t191, label %srhs_66, label %send_67
srhs_66:
  %t192 = load i64, ptr %t152
  %t193 = icmp sgt i64 %t192, 143
  store i1 %t193, ptr %t186
  br label %send_67
send_67:
  %t194 = load i1, ptr %t186
  br i1 %t194, label %then_68, label %endif_70
then_68:
  store i1 false, ptr %t176
  br label %endif_70
endif_70:
  %t195 = load i1, ptr %t176
  br i1 %t195, label %then_71, label %else_72
then_71:
  %t196 = load i64, ptr %t4
  %t197 = load i64, ptr %t23
  %t198 = and i64 %t197, 7
  %t200 = and i64 18, 63
  %t199 = shl i64 %t198, %t200
  %t201 = load i64, ptr %t152
  %t202 = and i64 %t201, 63
  %t204 = and i64 12, 63
  %t203 = shl i64 %t202, %t204
  %t205 = or i64 %t199, %t203
  %t206 = load i64, ptr %t157
  %t207 = and i64 %t206, 63
  %t209 = and i64 6, 63
  %t208 = shl i64 %t207, %t209
  %t210 = or i64 %t205, %t208
  %t211 = load i64, ptr %t162
  %t212 = and i64 %t211, 63
  %t213 = or i64 %t210, %t212
  %t214 = call ptr @up_list_push_slot(i64 %t196, i32 859, i32 1)
  store i64 %t213, ptr %t214, !tbaa !20
  %t215 = load i64, ptr %t16
  %t216 = add i64 %t215, 4
  store i64 %t216, ptr %t16
  br label %endif_73
else_72:
  %t217 = load i64, ptr %t4
  %t218 = call ptr @up_list_push_slot(i64 %t217, i32 862, i32 1)
  store i64 65533, ptr %t218, !tbaa !20
  %t219 = load i64, ptr %t16
  %t220 = add i64 %t219, 1
  store i64 %t220, ptr %t16
  br label %endif_73
endif_73:
  br label %endif_52
else_51:
  %t221 = load i64, ptr %t4
  %t222 = call ptr @up_list_push_slot(i64 %t221, i32 866, i32 1)
  store i64 65533, ptr %t222, !tbaa !20
  %t223 = load i64, ptr %t16
  %t224 = add i64 %t223, 1
  store i64 %t224, ptr %t16
  br label %endif_52
endif_52:
  br label %endif_26
endif_26:
  br label %endif_16
endif_16:
  br label %endif_9
endif_9:
  br label %wcond_4
wend_6:
  %t225 = load i64, ptr %t4
  %t226 = call i32 @up_scope_parent(i32 %t1)
  call void @up_promote(i64 %t225, i32 %t226)
  call void @up_scope_exit(i32 %t1)
  ret i64 %t225
}

define internal i64 @up_strings_utf8_snap_boundary(ptr %p0, i64 %p1) nounwind inlinehint {
entry:
  %t1 = alloca ptr
  %t2 = alloca i64
  %t5 = alloca i64
  %t7 = alloca i64
  %t17 = alloca %UpSpan
  %t18 = alloca i1
  br label %body
body:
  store ptr %p0, ptr %t1
  store i64 %p1, ptr %t2
  %t3 = load ptr, ptr %t1
  %t4 = call i64 @up_str_len(ptr %t3)
  store i64 %t4, ptr %t5
  %t6 = load i64, ptr %t2
  store i64 %t6, ptr %t7
  %t8 = load i64, ptr %t7
  %t9 = icmp sle i64 %t8, 0
  br i1 %t9, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t10 = load i64, ptr %t7
  %t11 = load i64, ptr %t5
  %t12 = icmp sge i64 %t10, %t11
  br i1 %t12, label %then_4, label %endif_6
then_4:
  %t13 = load i64, ptr %t5
  ret i64 %t13
endif_6:
  %t14 = load ptr, ptr %t1
  %t15 = load i64, ptr %t5
  %t16 = call %UpSpan @up_str_read_n(ptr %t14, i64 0, i64 %t15, i32 880, i32 1)
  store %UpSpan %t16, ptr %t17
  br label %wcond_7
wcond_7:
  %t19 = load i64, ptr %t7
  %t20 = icmp sgt i64 %t19, 0
  store i1 %t20, ptr %t18
  br i1 %t20, label %srhs_10, label %send_11
srhs_10:
  %t21 = load %UpSpan, ptr %t17
  %t22 = load i64, ptr %t7
  %t23 = call i64 @up_span_byte_at(%UpSpan %t21, i64 %t22, i32 881, i32 1)
  %t24 = and i64 %t23, 192
  %t25 = icmp eq i64 %t24, 128
  store i1 %t25, ptr %t18
  br label %send_11
send_11:
  %t26 = load i1, ptr %t18
  br i1 %t26, label %wbody_8, label %wend_9
wbody_8:
  %t27 = load i64, ptr %t7
  %t28 = sub i64 %t27, 1
  store i64 %t28, ptr %t7
  br label %wcond_7
wend_9:
  %t29 = load i64, ptr %t7
  ret i64 %t29
}

define internal i64 @up_span_index_of(%UpSpan %p0, ptr %p1) nounwind inlinehint {
entry:
  %t1 = alloca %UpSpan
  %t2 = alloca ptr
  %t5 = alloca i64
  %t8 = alloca i64
  %t18 = alloca %UpSpan
  %t21 = alloca i64
  %t26 = alloca i64
  %t27 = alloca i64
  %t36 = alloca i64
  %t37 = alloca i1
  br label %body
body:
  store %UpSpan %p0, ptr %t1
  store ptr %p1, ptr %t2
  %t3 = load %UpSpan, ptr %t1
  %t4 = extractvalue %UpSpan %t3, 1
  store i64 %t4, ptr %t5
  %t6 = load ptr, ptr %t2
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = icmp eq i64 %t9, 0
  br i1 %t10, label %then_1, label %endif_3
then_1:
  ret i64 0
endif_3:
  %t11 = load i64, ptr %t8
  %t12 = load i64, ptr %t5
  %t13 = icmp sgt i64 %t11, %t12
  br i1 %t13, label %then_4, label %endif_6
then_4:
  %t14 = sub i64 0, 1
  ret i64 %t14
endif_6:
  %t15 = load ptr, ptr %t2
  %t16 = load i64, ptr %t8
  %t17 = call %UpSpan @up_str_read_n(ptr %t15, i64 0, i64 %t16, i32 894, i32 1)
  store %UpSpan %t17, ptr %t18
  %t19 = load %UpSpan, ptr %t18
  %t20 = call i64 @up_span_byte_at(%UpSpan %t19, i64 0, i32 895, i32 1)
  store i64 %t20, ptr %t21
  %t22 = load i64, ptr %t5
  %t23 = load i64, ptr %t8
  %t24 = sub i64 %t22, %t23
  %t25 = add i64 %t24, 1
  store i64 %t25, ptr %t26
  store i64 0, ptr %t27
  br label %wcond_7
wcond_7:
  %t28 = load i64, ptr %t27
  %t29 = load i64, ptr %t26
  %t30 = icmp slt i64 %t28, %t29
  br i1 %t30, label %wbody_8, label %wend_9
wbody_8:
  %t31 = load %UpSpan, ptr %t1
  %t32 = load i64, ptr %t27
  %t33 = call i64 @up_span_byte_at(%UpSpan %t31, i64 %t32, i32 899, i32 1)
  %t34 = load i64, ptr %t21
  %t35 = icmp eq i64 %t33, %t34
  br i1 %t35, label %then_10, label %endif_12
then_10:
  store i64 1, ptr %t36
  br label %wcond_13
wcond_13:
  %t38 = load i64, ptr %t36
  %t39 = load i64, ptr %t8
  %t40 = icmp slt i64 %t38, %t39
  store i1 %t40, ptr %t37
  br i1 %t40, label %srhs_16, label %send_17
srhs_16:
  %t41 = load %UpSpan, ptr %t1
  %t42 = load i64, ptr %t27
  %t43 = load i64, ptr %t36
  %t44 = add i64 %t42, %t43
  %t45 = call i64 @up_span_byte_at(%UpSpan %t41, i64 %t44, i32 901, i32 1)
  %t46 = load %UpSpan, ptr %t18
  %t47 = load i64, ptr %t36
  %t48 = call i64 @up_span_byte_at(%UpSpan %t46, i64 %t47, i32 901, i32 1)
  %t49 = icmp eq i64 %t45, %t48
  store i1 %t49, ptr %t37
  br label %send_17
send_17:
  %t50 = load i1, ptr %t37
  br i1 %t50, label %wbody_14, label %wend_15
wbody_14:
  %t51 = load i64, ptr %t36
  %t52 = add i64 %t51, 1
  store i64 %t52, ptr %t36
  br label %wcond_13
wend_15:
  %t53 = load i64, ptr %t36
  %t54 = load i64, ptr %t8
  %t55 = icmp eq i64 %t53, %t54
  br i1 %t55, label %then_18, label %endif_20
then_18:
  %t56 = load i64, ptr %t27
  ret i64 %t56
endif_20:
  br label %endif_12
endif_12:
  %t57 = load i64, ptr %t27
  %t58 = add i64 %t57, 1
  store i64 %t58, ptr %t27
  br label %wcond_7
wend_9:
  %t59 = sub i64 0, 1
  ret i64 %t59
}

define internal i64 @up_span_last_index_of(%UpSpan %p0, ptr %p1) nounwind inlinehint {
entry:
  %t1 = alloca %UpSpan
  %t2 = alloca ptr
  %t5 = alloca i64
  %t8 = alloca i64
  %t19 = alloca %UpSpan
  %t22 = alloca i64
  %t26 = alloca i64
  %t34 = alloca i64
  %t35 = alloca i1
  br label %body
body:
  store %UpSpan %p0, ptr %t1
  store ptr %p1, ptr %t2
  %t3 = load %UpSpan, ptr %t1
  %t4 = extractvalue %UpSpan %t3, 1
  store i64 %t4, ptr %t5
  %t6 = load ptr, ptr %t2
  %t7 = call i64 @up_str_len(ptr %t6)
  store i64 %t7, ptr %t8
  %t9 = load i64, ptr %t8
  %t10 = icmp eq i64 %t9, 0
  br i1 %t10, label %then_1, label %endif_3
then_1:
  %t11 = load i64, ptr %t5
  ret i64 %t11
endif_3:
  %t12 = load i64, ptr %t8
  %t13 = load i64, ptr %t5
  %t14 = icmp sgt i64 %t12, %t13
  br i1 %t14, label %then_4, label %endif_6
then_4:
  %t15 = sub i64 0, 1
  ret i64 %t15
endif_6:
  %t16 = load ptr, ptr %t2
  %t17 = load i64, ptr %t8
  %t18 = call %UpSpan @up_str_read_n(ptr %t16, i64 0, i64 %t17, i32 916, i32 1)
  store %UpSpan %t18, ptr %t19
  %t20 = load %UpSpan, ptr %t19
  %t21 = call i64 @up_span_byte_at(%UpSpan %t20, i64 0, i32 917, i32 1)
  store i64 %t21, ptr %t22
  %t23 = load i64, ptr %t5
  %t24 = load i64, ptr %t8
  %t25 = sub i64 %t23, %t24
  store i64 %t25, ptr %t26
  br label %wcond_7
wcond_7:
  %t27 = load i64, ptr %t26
  %t28 = icmp sge i64 %t27, 0
  br i1 %t28, label %wbody_8, label %wend_9
wbody_8:
  %t29 = load %UpSpan, ptr %t1
  %t30 = load i64, ptr %t26
  %t31 = call i64 @up_span_byte_at(%UpSpan %t29, i64 %t30, i32 920, i32 1)
  %t32 = load i64, ptr %t22
  %t33 = icmp eq i64 %t31, %t32
  br i1 %t33, label %then_10, label %endif_12
then_10:
  store i64 1, ptr %t34
  br label %wcond_13
wcond_13:
  %t36 = load i64, ptr %t34
  %t37 = load i64, ptr %t8
  %t38 = icmp slt i64 %t36, %t37
  store i1 %t38, ptr %t35
  br i1 %t38, label %srhs_16, label %send_17
srhs_16:
  %t39 = load %UpSpan, ptr %t1
  %t40 = load i64, ptr %t26
  %t41 = load i64, ptr %t34
  %t42 = add i64 %t40, %t41
  %t43 = call i64 @up_span_byte_at(%UpSpan %t39, i64 %t42, i32 922, i32 1)
  %t44 = load %UpSpan, ptr %t19
  %t45 = load i64, ptr %t34
  %t46 = call i64 @up_span_byte_at(%UpSpan %t44, i64 %t45, i32 922, i32 1)
  %t47 = icmp eq i64 %t43, %t46
  store i1 %t47, ptr %t35
  br label %send_17
send_17:
  %t48 = load i1, ptr %t35
  br i1 %t48, label %wbody_14, label %wend_15
wbody_14:
  %t49 = load i64, ptr %t34
  %t50 = add i64 %t49, 1
  store i64 %t50, ptr %t34
  br label %wcond_13
wend_15:
  %t51 = load i64, ptr %t34
  %t52 = load i64, ptr %t8
  %t53 = icmp eq i64 %t51, %t52
  br i1 %t53, label %then_18, label %endif_20
then_18:
  %t54 = load i64, ptr %t26
  ret i64 %t54
endif_20:
  br label %endif_12
endif_12:
  %t55 = load i64, ptr %t26
  %t56 = sub i64 %t55, 1
  store i64 %t56, ptr %t26
  br label %wcond_7
wend_9:
  %t57 = sub i64 0, 1
  ret i64 %t57
}

define internal i1 @up_span_contains(%UpSpan %p0, ptr %p1) nounwind inlinehint {
entry:
  %t1 = alloca %UpSpan
  %t2 = alloca ptr
  br label %body
body:
  store %UpSpan %p0, ptr %t1
  store ptr %p1, ptr %t2
  %t3 = load %UpSpan, ptr %t1
  %t4 = load ptr, ptr %t2
  store ptr null, ptr %t2
  %t5 = call i64 @up_span_index_of(%UpSpan %t3, ptr %t4)
  %t6 = icmp sge i64 %t5, 0
  ret i1 %t6
}

define internal double @up_span_to_float(%UpSpan %p0) {
entry:
  %t2 = alloca %UpSpan
  br label %body
body:
  %t1 = call i32 @up_scope_enter()
  store %UpSpan %p0, ptr %t2
  %t3 = load %UpSpan, ptr %t2
  %t4 = call ptr @up_span_to_str(%UpSpan %t3)
  %t5 = call double @up_str_to_float(ptr %t4)
  call void @up_scope_exit(i32 %t1)
  ret double %t5
}

