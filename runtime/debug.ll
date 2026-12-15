; === Built-in Interactive Debugger Runtime (udb) ===
; Demand-loaded only when debug hooks (@up_dbg_*) are emitted.
; All metadata lives outside user heap/string scopes so memory telemetry stays exact.

@up_dbg_g_depth = internal global i64 0, align 8
@up_dbg_g_fn = internal global [128 x ptr] zeroinitializer, align 8
@up_dbg_g_file = internal global [128 x ptr] zeroinitializer, align 8
@up_dbg_g_line = internal global [128 x i64] zeroinitializer, align 8

@up_dbg_g_v_cnt = internal global i64 0, align 8
@up_dbg_g_v_name = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_v_type = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_v_kind = internal global [64 x i64] zeroinitializer, align 8
@up_dbg_g_v_i64 = internal global [64 x i64] zeroinitializer, align 8
@up_dbg_g_v_f64 = internal global [64 x double] zeroinitializer, align 8
@up_dbg_g_v_ptr = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_v_extra = internal global [64 x i64] zeroinitializer, align 8

@up_dbg_g_inited = internal global i64 0, align 8
@up_dbg_g_active = internal global i64 0, align 8
@up_dbg_g_mode = internal global i64 1, align 8
@up_dbg_g_target_depth = internal global i64 0, align 8
@up_dbg_g_until_line = internal global i64 0, align 8
@up_dbg_g_just_entered = internal global i64 0, align 8

@up_dbg_g_bp_cnt = internal global i64 0, align 8
@up_dbg_g_bp_active = internal global [64 x i64] zeroinitializer, align 8
@up_dbg_g_bp_line = internal global [64 x i64] zeroinitializer, align 8
@up_dbg_g_bp_file = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_bp_fn = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_bp_cond = internal global [64 x ptr] zeroinitializer, align 8
@up_dbg_g_bp_hits = internal global [64 x i64] zeroinitializer, align 8

@up_dbg_g_wp_cnt = internal global i64 0, align 8
@up_dbg_g_wp_active = internal global [16 x i64] zeroinitializer, align 8
@up_dbg_g_wp_var = internal global [16 x ptr] zeroinitializer, align 8
@up_dbg_g_wp_last = internal global [16 x ptr] zeroinitializer, align 8

@up_dbg_g_mem_base_live = internal global i64 0, align 8
@up_dbg_g_mem_base_str = internal global i64 0, align 8
@up_dbg_g_mem_prev_live = internal global i64 0, align 8
@up_dbg_g_mem_prev_str = internal global i64 0, align 8
@up_dbg_g_script_idx = internal global i64 0, align 8
@up_dbg_g_last_cmd = internal global ptr null, align 8

@up_dbg_g_tr_enabled = internal global i64 0, align 8
@up_dbg_g_tr_cnt = internal global i64 0, align 8
@up_dbg_g_tr_dropped = internal global i64 0, align 8
@up_dbg_g_tr_t0 = internal global i64 0, align 8
@up_dbg_g_tr_kind = internal global [4096 x i64] zeroinitializer, align 8
@up_dbg_g_tr_ts = internal global [4096 x i64] zeroinitializer, align 8
@up_dbg_g_tr_fn = internal global [4096 x ptr] zeroinitializer, align 8
@up_dbg_g_tr_file = internal global [4096 x ptr] zeroinitializer, align 8
@up_dbg_g_tr_line = internal global [4096 x i64] zeroinitializer, align 8
@up_dbg_g_tr_depth = internal global [4096 x i64] zeroinitializer, align 8
@up_dbg_g_tr_live = internal global [4096 x i64] zeroinitializer, align 8
@up_dbg_g_tr_str = internal global [4096 x i64] zeroinitializer, align 8

define internal ptr @up_dbg_strdup(ptr %s_in) {
entry:
  %is_null = icmp eq ptr %s_in, null
  %s = select i1 %is_null, ptr @.rt_str_empty, ptr %s_in
  %len = call i64 @strlen(ptr %s)
  %sz = add i64 %len, 1
  %buf = call ptr @malloc(i64 %sz)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %copy, label %oom
oom:
  call void @up_oom()
  unreachable
copy:
  %cp = call ptr @memcpy(ptr %buf, ptr %s, i64 %sz)
  ret ptr %buf
}

define internal ptr @up_dbg_safe_str(ptr %p) {
entry:
  %is_null = icmp eq ptr %p, null
  %res = select i1 %is_null, ptr @.rt_str_empty, ptr %p
  ret ptr %res
}

; --- Call Stack ---

define internal void @up_dbg_enter(ptr %fn, ptr %file, i64 %line) {
entry:
  %act = load i64, ptr @up_dbg_g_active, align 8
  %skip = icmp ne i64 %act, 0
  br i1 %skip, label %done, label %push
push:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ok = icmp slt i64 %d, 128
  br i1 %ok, label %store, label %inc
store:
  %pfn = getelementptr [128 x ptr], ptr @up_dbg_g_fn, i64 0, i64 %d
  store ptr %fn, ptr %pfn, align 8
  %pfile = getelementptr [128 x ptr], ptr @up_dbg_g_file, i64 0, i64 %d
  store ptr %file, ptr %pfile, align 8
  %pline = getelementptr [128 x i64], ptr @up_dbg_g_line, i64 0, i64 %d
  store i64 %line, ptr %pline, align 8
  br label %inc
inc:
  %d2 = add i64 %d, 1
  store i64 %d2, ptr @up_dbg_g_depth, align 8
  store i64 1, ptr @up_dbg_g_just_entered, align 8
  %tr_on = load i64, ptr @up_dbg_g_tr_enabled, align 8
  %do_tr1 = icmp ne i64 %tr_on, 0
  %do_tr = and i1 %do_tr1, %ok
  br i1 %do_tr, label %rec_tr, label %done
rec_tr:
  call void @up_dbg_tr_record(i64 1, ptr %fn, ptr %file, i64 %line, i64 %d2)
  br label %done
done:
  ret void
}

define internal void @up_dbg_leave() {
entry:
  %act = load i64, ptr @up_dbg_g_active, align 8
  %skip = icmp ne i64 %act, 0
  br i1 %skip, label %done, label %pop
pop:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ok = icmp sgt i64 %d, 0
  br i1 %ok, label %dec, label %done
dec:
  %tr_on = load i64, ptr @up_dbg_g_tr_enabled, align 8
  %do_tr = icmp ne i64 %tr_on, 0
  br i1 %do_tr, label %rec_exit, label %do_sub
rec_exit:
  %idx = sub i64 %d, 1
  %inb = icmp slt i64 %idx, 128
  br i1 %inb, label %rec_rd, label %do_sub
rec_rd:
  %pfn = getelementptr [128 x ptr], ptr @up_dbg_g_fn, i64 0, i64 %idx
  %fnv = load ptr, ptr %pfn, align 8
  %pfl = getelementptr [128 x ptr], ptr @up_dbg_g_file, i64 0, i64 %idx
  %flv = load ptr, ptr %pfl, align 8
  %pln = getelementptr [128 x i64], ptr @up_dbg_g_line, i64 0, i64 %idx
  %lnv = load i64, ptr %pln, align 8
  call void @up_dbg_tr_record(i64 2, ptr %fnv, ptr %flv, i64 %lnv, i64 %d)
  br label %do_sub
do_sub:
  %d2 = sub i64 %d, 1
  store i64 %d2, ptr @up_dbg_g_depth, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_unwind_to(i64 %target) {
entry:
  br label %loop
loop:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %more = icmp sgt i64 %d, %target
  br i1 %more, label %step, label %done
step:
  call void @up_dbg_leave()
  br label %loop
done:
  ret void
}

define internal void @up_dbg_set_loc(ptr %file, i64 %line) {
entry:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ok = icmp sgt i64 %d, 0
  br i1 %ok, label %chk, label %done
chk:
  %idx = sub i64 %d, 1
  %inb = icmp slt i64 %idx, 128
  br i1 %inb, label %upd, label %done
upd:
  %pfile = getelementptr [128 x ptr], ptr @up_dbg_g_file, i64 0, i64 %idx
  store ptr %file, ptr %pfile, align 8
  %pline = getelementptr [128 x i64], ptr @up_dbg_g_line, i64 0, i64 %idx
  store i64 %line, ptr %pline, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_dbg_depth() {
entry:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  ret i64 %d
}

define internal ptr @up_dbg_frame_fn(i64 %idx) {
entry:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %d
  %lt128 = icmp slt i64 %idx, 128
  %a1 = and i1 %ge0, %lt
  %ok = and i1 %a1, %lt128
  br i1 %ok, label %rd, label %empty
rd:
  %p = getelementptr [128 x ptr], ptr @up_dbg_g_fn, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
empty:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_frame_file(i64 %idx) {
entry:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %d
  %lt128 = icmp slt i64 %idx, 128
  %a1 = and i1 %ge0, %lt
  %ok = and i1 %a1, %lt128
  br i1 %ok, label %rd, label %empty
rd:
  %p = getelementptr [128 x ptr], ptr @up_dbg_g_file, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
empty:
  ret ptr @.rt_str_empty
}

define internal i64 @up_dbg_frame_line(i64 %idx) {
entry:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %d
  %lt128 = icmp slt i64 %idx, 128
  %a1 = and i1 %ge0, %lt
  %ok = and i1 %a1, %lt128
  br i1 %ok, label %rd, label %zero
rd:
  %p = getelementptr [128 x i64], ptr @up_dbg_g_line, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
zero:
  ret i64 0
}

; --- Current Frame Locals ---

define internal void @up_dbg_vars_clear() {
entry:
  store i64 0, ptr @up_dbg_g_v_cnt, align 8
  ret void
}

define internal void @up_dbg_var_int(ptr %name, ptr %ty, i64 %val) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %st, label %done
st:
  %pn = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %c
  store ptr %name, ptr %pn, align 8
  %pt = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %c
  store ptr %ty, ptr %pt, align 8
  %pk = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %c
  store i64 0, ptr %pk, align 8
  %pv = getelementptr [64 x i64], ptr @up_dbg_g_v_i64, i64 0, i64 %c
  store i64 %val, ptr %pv, align 8
  %pe = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %c
  store i64 0, ptr %pe, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_v_cnt, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_var_float(ptr %name, ptr %ty, double %val) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %st, label %done
st:
  %pn = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %c
  store ptr %name, ptr %pn, align 8
  %pt = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %c
  store ptr %ty, ptr %pt, align 8
  %pk = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %c
  store i64 1, ptr %pk, align 8
  %pv = getelementptr [64 x double], ptr @up_dbg_g_v_f64, i64 0, i64 %c
  store double %val, ptr %pv, align 8
  %pe = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %c
  store i64 0, ptr %pe, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_v_cnt, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_var_bool(ptr %name, ptr %ty, i1 %val) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %st, label %done
st:
  %pn = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %c
  store ptr %name, ptr %pn, align 8
  %pt = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %c
  store ptr %ty, ptr %pt, align 8
  %pk = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %c
  store i64 2, ptr %pk, align 8
  %b64 = zext i1 %val to i64
  %pv = getelementptr [64 x i64], ptr @up_dbg_g_v_i64, i64 0, i64 %c
  store i64 %b64, ptr %pv, align 8
  %pe = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %c
  store i64 0, ptr %pe, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_v_cnt, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_var_str(ptr %name, ptr %ty, ptr %val) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %st, label %done
st:
  %pn = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %c
  store ptr %name, ptr %pn, align 8
  %pt = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %c
  store ptr %ty, ptr %pt, align 8
  %pk = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %c
  store i64 3, ptr %pk, align 8
  %pv = getelementptr [64 x ptr], ptr @up_dbg_g_v_ptr, i64 0, i64 %c
  store ptr %val, ptr %pv, align 8
  %pe = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %c
  store i64 0, ptr %pe, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_v_cnt, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_var_handle(ptr %name, ptr %ty, i64 %val, i64 %extra) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %st, label %done
st:
  %pn = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %c
  store ptr %name, ptr %pn, align 8
  %pt = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %c
  store ptr %ty, ptr %pt, align 8
  %pk = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %c
  store i64 4, ptr %pk, align 8
  %pv = getelementptr [64 x i64], ptr @up_dbg_g_v_i64, i64 0, i64 %c
  store i64 %val, ptr %pv, align 8
  %pe = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %c
  store i64 %extra, ptr %pe, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_v_cnt, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_dbg_var_count() {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  ret i64 %c
}

define internal ptr @up_dbg_var_name(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %empty
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_v_name, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
empty:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_var_type(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %empty
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_v_type, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
empty:
  ret ptr @.rt_str_empty
}

define internal i64 @up_dbg_var_kind(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %zero
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_v_kind, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
zero:
  ret i64 0
}

define internal i64 @up_dbg_var_i64(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %zero
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_v_i64, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
zero:
  ret i64 0
}

define internal double @up_dbg_var_f64(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %zero
rd:
  %p = getelementptr [64 x double], ptr @up_dbg_g_v_f64, i64 0, i64 %idx
  %v = load double, ptr %p, align 8
  ret double %v
zero:
  ret double 0.0
}

define internal ptr @up_dbg_var_ptr(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %empty
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_v_ptr, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
empty:
  ret ptr @.rt_str_empty
}

define internal i64 @up_dbg_var_extra(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_v_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %zero
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_v_extra, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
zero:
  ret i64 0
}

; --- Mode & State Accessors ---

define internal i64 @up_dbg_get_state(i64 %key) {
entry:
  switch i64 %key, label %ret0 [
    i64 0, label %k0
    i64 1, label %k1
    i64 2, label %k2
    i64 3, label %k3
    i64 4, label %k4
    i64 5, label %k5
    i64 6, label %k6
    i64 7, label %k7
    i64 8, label %k8
    i64 9, label %k9
    i64 10, label %k10
  ]
k0:
  %v0 = load i64, ptr @up_dbg_g_inited, align 8
  ret i64 %v0
k1:
  %v1 = load i64, ptr @up_dbg_g_active, align 8
  ret i64 %v1
k2:
  %v2 = load i64, ptr @up_dbg_g_mode, align 8
  ret i64 %v2
k3:
  %v3 = load i64, ptr @up_dbg_g_target_depth, align 8
  ret i64 %v3
k4:
  %v4 = load i64, ptr @up_dbg_g_until_line, align 8
  ret i64 %v4
k5:
  %v5 = load i64, ptr @up_dbg_g_just_entered, align 8
  ret i64 %v5
k6:
  %v6 = load i64, ptr @up_dbg_g_mem_base_live, align 8
  ret i64 %v6
k7:
  %v7 = load i64, ptr @up_dbg_g_mem_base_str, align 8
  ret i64 %v7
k8:
  %v8 = load i64, ptr @up_dbg_g_mem_prev_live, align 8
  ret i64 %v8
k9:
  %v9 = load i64, ptr @up_dbg_g_mem_prev_str, align 8
  ret i64 %v9
k10:
  %v10 = load i64, ptr @up_dbg_g_script_idx, align 8
  ret i64 %v10
ret0:
  ret i64 0
}

define internal void @up_dbg_set_state(i64 %key, i64 %val) {
entry:
  switch i64 %key, label %done [
    i64 0, label %k0
    i64 1, label %k1
    i64 2, label %k2
    i64 3, label %k3
    i64 4, label %k4
    i64 5, label %k5
    i64 6, label %k6
    i64 7, label %k7
    i64 8, label %k8
    i64 9, label %k9
    i64 10, label %k10
  ]
k0:
  store i64 %val, ptr @up_dbg_g_inited, align 8
  ret void
k1:
  store i64 %val, ptr @up_dbg_g_active, align 8
  ret void
k2:
  store i64 %val, ptr @up_dbg_g_mode, align 8
  ret void
k3:
  store i64 %val, ptr @up_dbg_g_target_depth, align 8
  ret void
k4:
  store i64 %val, ptr @up_dbg_g_until_line, align 8
  ret void
k5:
  store i64 %val, ptr @up_dbg_g_just_entered, align 8
  ret void
k6:
  store i64 %val, ptr @up_dbg_g_mem_base_live, align 8
  ret void
k7:
  store i64 %val, ptr @up_dbg_g_mem_base_str, align 8
  ret void
k8:
  store i64 %val, ptr @up_dbg_g_mem_prev_live, align 8
  ret void
k9:
  store i64 %val, ptr @up_dbg_g_mem_prev_str, align 8
  ret void
k10:
  store i64 %val, ptr @up_dbg_g_script_idx, align 8
  ret void
done:
  ret void
}

define internal ptr @up_dbg_get_last_cmd() {
entry:
  %p = load ptr, ptr @up_dbg_g_last_cmd, align 8
  %s = call ptr @up_dbg_safe_str(ptr %p)
  ret ptr %s
}

define internal void @up_dbg_set_last_cmd(ptr %cmd) {
entry:
  %old = load ptr, ptr @up_dbg_g_last_cmd, align 8
  %has_old = icmp ne ptr %old, null
  br i1 %has_old, label %free_old, label %set_new
free_old:
  call void @free(ptr %old)
  br label %set_new
set_new:
  %dup = call ptr @up_dbg_strdup(ptr %cmd)
  store ptr %dup, ptr @up_dbg_g_last_cmd, align 8
  ret void
}

; --- Breakpoints (64 slots) ---

define internal i64 @up_dbg_bp_add(ptr %file, i64 %line, ptr %fn, ptr %cond) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ok = icmp slt i64 %c, 64
  br i1 %ok, label %add, label %full
add:
  %pa = getelementptr [64 x i64], ptr @up_dbg_g_bp_active, i64 0, i64 %c
  store i64 1, ptr %pa, align 8
  %pl = getelementptr [64 x i64], ptr @up_dbg_g_bp_line, i64 0, i64 %c
  store i64 %line, ptr %pl, align 8
  %df = call ptr @up_dbg_strdup(ptr %file)
  %pf = getelementptr [64 x ptr], ptr @up_dbg_g_bp_file, i64 0, i64 %c
  store ptr %df, ptr %pf, align 8
  %dfn = call ptr @up_dbg_strdup(ptr %fn)
  %pfn = getelementptr [64 x ptr], ptr @up_dbg_g_bp_fn, i64 0, i64 %c
  store ptr %dfn, ptr %pfn, align 8
  %dc = call ptr @up_dbg_strdup(ptr %cond)
  %pc = getelementptr [64 x ptr], ptr @up_dbg_g_bp_cond, i64 0, i64 %c
  store ptr %dc, ptr %pc, align 8
  %ph = getelementptr [64 x i64], ptr @up_dbg_g_bp_hits, i64 0, i64 %c
  store i64 0, ptr %ph, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_bp_cnt, align 8
  ret i64 %c2
full:
  ret i64 0
}

define internal i64 @up_dbg_bp_del(i64 %id) {
entry:
  %idx = sub i64 %id, 1
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %do_del, label %fail
do_del:
  %pa = getelementptr [64 x i64], ptr @up_dbg_g_bp_active, i64 0, i64 %idx
  %was = load i64, ptr %pa, align 8
  store i64 0, ptr %pa, align 8
  ret i64 %was
fail:
  ret i64 0
}

define internal void @up_dbg_bp_clear() {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i2, %next ]
  %more = icmp slt i64 %i, %c
  br i1 %more, label %body, label %done
body:
  %pf = getelementptr [64 x ptr], ptr @up_dbg_g_bp_file, i64 0, i64 %i
  %vf = load ptr, ptr %pf, align 8
  %hf = icmp ne ptr %vf, null
  br i1 %hf, label %ff, label %c2
ff:
  call void @free(ptr %vf)
  store ptr null, ptr %pf, align 8
  br label %c2
c2:
  %pfn = getelementptr [64 x ptr], ptr @up_dbg_g_bp_fn, i64 0, i64 %i
  %vfn = load ptr, ptr %pfn, align 8
  %hfn = icmp ne ptr %vfn, null
  br i1 %hfn, label %ffn, label %c3
ffn:
  call void @free(ptr %vfn)
  store ptr null, ptr %pfn, align 8
  br label %c3
c3:
  %pc = getelementptr [64 x ptr], ptr @up_dbg_g_bp_cond, i64 0, i64 %i
  %vc = load ptr, ptr %pc, align 8
  %hc = icmp ne ptr %vc, null
  br i1 %hc, label %fc, label %next
fc:
  call void @free(ptr %vc)
  store ptr null, ptr %pc, align 8
  br label %next
next:
  %i2 = add i64 %i, 1
  br label %loop
done:
  store i64 0, ptr @up_dbg_g_bp_cnt, align 8
  ret void
}

define internal i64 @up_dbg_bp_count() {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  ret i64 %c
}

define internal i64 @up_dbg_bp_active(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_bp_active, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal i64 @up_dbg_bp_line(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_bp_line, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal ptr @up_dbg_bp_file(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_bp_file, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_bp_fn(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_bp_fn, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_bp_cond(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x ptr], ptr @up_dbg_g_bp_cond, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal i64 @up_dbg_bp_hits(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_bp_hits, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal void @up_dbg_bp_inc_hit(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %inc, label %done
inc:
  %p = getelementptr [64 x i64], ptr @up_dbg_g_bp_hits, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  %v2 = add i64 %v, 1
  store i64 %v2, ptr %p, align 8
  br label %done
done:
  ret void
}

; --- Watchpoints (16 slots) ---

define internal i64 @up_dbg_wp_add(ptr %var) {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ok = icmp slt i64 %c, 16
  br i1 %ok, label %add, label %full
add:
  %pa = getelementptr [16 x i64], ptr @up_dbg_g_wp_active, i64 0, i64 %c
  store i64 1, ptr %pa, align 8
  %dv = call ptr @up_dbg_strdup(ptr %var)
  %pv = getelementptr [16 x ptr], ptr @up_dbg_g_wp_var, i64 0, i64 %c
  store ptr %dv, ptr %pv, align 8
  %pl = getelementptr [16 x ptr], ptr @up_dbg_g_wp_last, i64 0, i64 %c
  store ptr null, ptr %pl, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_wp_cnt, align 8
  ret i64 %c2
full:
  ret i64 0
}

define internal i64 @up_dbg_wp_del(i64 %id) {
entry:
  %idx = sub i64 %id, 1
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %do_del, label %fail
do_del:
  %pa = getelementptr [16 x i64], ptr @up_dbg_g_wp_active, i64 0, i64 %idx
  %was = load i64, ptr %pa, align 8
  store i64 0, ptr %pa, align 8
  ret i64 %was
fail:
  ret i64 0
}

define internal i64 @up_dbg_wp_count() {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  ret i64 %c
}

define internal i64 @up_dbg_wp_active(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [16 x i64], ptr @up_dbg_g_wp_active, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal ptr @up_dbg_wp_var(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [16 x ptr], ptr @up_dbg_g_wp_var, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_wp_last(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [16 x ptr], ptr @up_dbg_g_wp_last, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal void @up_dbg_wp_set_last(i64 %idx, ptr %val) {
entry:
  %c = load i64, ptr @up_dbg_g_wp_cnt, align 8
  %ge0 = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge0, %lt
  br i1 %ok, label %upd, label %done
upd:
  %p = getelementptr [16 x ptr], ptr @up_dbg_g_wp_last, i64 0, i64 %idx
  %old = load ptr, ptr %p, align 8
  %has = icmp ne ptr %old, null
  br i1 %has, label %fre, label %st
fre:
  call void @free(ptr %old)
  br label %st
st:
  %dup = call ptr @up_dbg_strdup(ptr %val)
  store ptr %dup, ptr %p, align 8
  br label %done
done:
  ret void
}

; --- Fast-path pause predicate ---

define internal i1 @up_dbg_should_pause(ptr %file, i64 %line) {
entry:
  %act = load i64, ptr @up_dbg_g_active, align 8
  %is_act = icmp ne i64 %act, 0
  br i1 %is_act, label %ret_false, label %upd_loc
upd_loc:
  call void @up_dbg_set_loc(ptr %file, i64 %line)
  %inited = load i64, ptr @up_dbg_g_inited, align 8
  %need_init = icmp eq i64 %inited, 0
  br i1 %need_init, label %ret_true, label %chk_mode
chk_mode:
  %mode = load i64, ptr @up_dbg_g_mode, align 8
  %is_step = icmp eq i64 %mode, 1
  br i1 %is_step, label %ret_true, label %chk_next
chk_next:
  %d = load i64, ptr @up_dbg_g_depth, align 8
  %td = load i64, ptr @up_dbg_g_target_depth, align 8
  %is_next = icmp eq i64 %mode, 2
  br i1 %is_next, label %do_next, label %chk_fin
do_next:
  %le = icmp sle i64 %d, %td
  br i1 %le, label %ret_true, label %chk_wp
chk_fin:
  %is_fin = icmp eq i64 %mode, 3
  br i1 %is_fin, label %do_fin, label %chk_until
do_fin:
  %lt = icmp slt i64 %d, %td
  br i1 %lt, label %ret_true, label %chk_wp
chk_until:
  %is_u = icmp eq i64 %mode, 4
  br i1 %is_u, label %do_until, label %chk_wp
do_until:
  %u_lt = icmp slt i64 %d, %td
  br i1 %u_lt, label %ret_true, label %do_until_line
do_until_line:
  %ul = load i64, ptr @up_dbg_g_until_line, align 8
  %u_eq = icmp eq i64 %line, %ul
  %u_le = icmp sle i64 %d, %td
  %u_hit = and i1 %u_eq, %u_le
  br i1 %u_hit, label %ret_true, label %chk_wp
chk_wp:
  %wc = load i64, ptr @up_dbg_g_wp_cnt, align 8
  br label %wp_loop
wp_loop:
  %wi = phi i64 [ 0, %chk_wp ], [ %wi_next, %wp_next ]
  %w_more = icmp slt i64 %wi, %wc
  br i1 %w_more, label %wp_body, label %chk_bp
wp_body:
  %wpa = getelementptr [16 x i64], ptr @up_dbg_g_wp_active, i64 0, i64 %wi
  %wa = load i64, ptr %wpa, align 8
  %w_on = icmp ne i64 %wa, 0
  br i1 %w_on, label %ret_true, label %wp_next
wp_next:
  %wi_next = add i64 %wi, 1
  br label %wp_loop
chk_bp:
  %bc = load i64, ptr @up_dbg_g_bp_cnt, align 8
  %je = load i64, ptr @up_dbg_g_just_entered, align 8
  br label %bp_loop
bp_loop:
  %bi = phi i64 [ 0, %chk_bp ], [ %bi_next, %bp_next ]
  %b_more = icmp slt i64 %bi, %bc
  br i1 %b_more, label %bp_body, label %clear_je
bp_body:
  %bpa = getelementptr [64 x i64], ptr @up_dbg_g_bp_active, i64 0, i64 %bi
  %ba = load i64, ptr %bpa, align 8
  %b_on = icmp ne i64 %ba, 0
  br i1 %b_on, label %bp_chk_line, label %bp_next
bp_chk_line:
  %bpl = getelementptr [64 x i64], ptr @up_dbg_g_bp_line, i64 0, i64 %bi
  %bl = load i64, ptr %bpl, align 8
  %is_line_bp = icmp sgt i64 %bl, 0
  br i1 %is_line_bp, label %bp_eq_line, label %bp_fn_chk
bp_eq_line:
  %hit_l = icmp eq i64 %bl, %line
  br i1 %hit_l, label %ret_true, label %bp_next
bp_fn_chk:
  %hit_fn = icmp ne i64 %je, 0
  br i1 %hit_fn, label %ret_true, label %bp_next
bp_next:
  %bi_next = add i64 %bi, 1
  br label %bp_loop
clear_je:
  store i64 0, ptr @up_dbg_g_just_entered, align 8
  br label %ret_false
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

; --- Exact Call-Tree & Event Trace Recorder ---

define internal void @up_dbg_tr_record(i64 %kind, ptr %fn, ptr %file, i64 %line, i64 %depth) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ok = icmp slt i64 %c, 4096
  br i1 %ok, label %store, label %drop
drop:
  %dr = load i64, ptr @up_dbg_g_tr_dropped, align 8
  %dr2 = add i64 %dr, 1
  store i64 %dr2, ptr @up_dbg_g_tr_dropped, align 8
  ret void
store:
  %t0 = load i64, ptr @up_dbg_g_tr_t0, align 8
  %now = call i64 @up_time_now_ns()
  %need_t0 = icmp eq i64 %t0, 0
  br i1 %need_t0, label %init_t0, label %have_t0
init_t0:
  store i64 %now, ptr @up_dbg_g_tr_t0, align 8
  br label %have_t0
have_t0:
  %base = phi i64 [ %now, %init_t0 ], [ %t0, %store ]
  %rel = sub i64 %now, %base
  %lv = call i64 @up_mem_live()
  %sv = call i64 @up_mem_str_live()
  %pk = getelementptr [4096 x i64], ptr @up_dbg_g_tr_kind, i64 0, i64 %c
  store i64 %kind, ptr %pk, align 8
  %pt = getelementptr [4096 x i64], ptr @up_dbg_g_tr_ts, i64 0, i64 %c
  store i64 %rel, ptr %pt, align 8
  %pfn = getelementptr [4096 x ptr], ptr @up_dbg_g_tr_fn, i64 0, i64 %c
  store ptr %fn, ptr %pfn, align 8
  %pfl = getelementptr [4096 x ptr], ptr @up_dbg_g_tr_file, i64 0, i64 %c
  store ptr %file, ptr %pfl, align 8
  %pln = getelementptr [4096 x i64], ptr @up_dbg_g_tr_line, i64 0, i64 %c
  store i64 %line, ptr %pln, align 8
  %pd = getelementptr [4096 x i64], ptr @up_dbg_g_tr_depth, i64 0, i64 %c
  store i64 %depth, ptr %pd, align 8
  %plv = getelementptr [4096 x i64], ptr @up_dbg_g_tr_live, i64 0, i64 %c
  store i64 %lv, ptr %plv, align 8
  %psv = getelementptr [4096 x i64], ptr @up_dbg_g_tr_str, i64 0, i64 %c
  store i64 %sv, ptr %psv, align 8
  %c2 = add i64 %c, 1
  store i64 %c2, ptr @up_dbg_g_tr_cnt, align 8
  ret void
}

define internal void @up_dbg_tr_set(i64 %on) {
entry:
  store i64 %on, ptr @up_dbg_g_tr_enabled, align 8
  %nz = icmp ne i64 %on, 0
  br i1 %nz, label %chk_t0, label %done
chk_t0:
  %t0 = load i64, ptr @up_dbg_g_tr_t0, align 8
  %is0 = icmp eq i64 %t0, 0
  br i1 %is0, label %set_t0, label %done
set_t0:
  %now = call i64 @up_time_now_ns()
  store i64 %now, ptr @up_dbg_g_tr_t0, align 8
  br label %done
done:
  ret void
}

define internal void @up_dbg_tr_reset() {
entry:
  store i64 0, ptr @up_dbg_g_tr_cnt, align 8
  store i64 0, ptr @up_dbg_g_tr_dropped, align 8
  %now = call i64 @up_time_now_ns()
  store i64 %now, ptr @up_dbg_g_tr_t0, align 8
  ret void
}

define internal i64 @up_dbg_tr_enabled() {
entry:
  %v = load i64, ptr @up_dbg_g_tr_enabled, align 8
  ret i64 %v
}

define internal i64 @up_dbg_tr_count() {
entry:
  %v = load i64, ptr @up_dbg_g_tr_cnt, align 8
  ret i64 %v
}

define internal i64 @up_dbg_tr_dropped() {
entry:
  %v = load i64, ptr @up_dbg_g_tr_dropped, align 8
  ret i64 %v
}

define internal i64 @up_dbg_tr_kind(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_kind, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal i64 @up_dbg_tr_ts(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_ts, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal ptr @up_dbg_tr_fn(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x ptr], ptr @up_dbg_g_tr_fn, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal ptr @up_dbg_tr_file(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x ptr], ptr @up_dbg_g_tr_file, i64 0, i64 %idx
  %v = load ptr, ptr %p, align 8
  %s = call ptr @up_dbg_safe_str(ptr %v)
  ret ptr %s
z:
  ret ptr @.rt_str_empty
}

define internal i64 @up_dbg_tr_line(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_line, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal i64 @up_dbg_tr_depth(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_depth, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal i64 @up_dbg_tr_live(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_live, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}

define internal i64 @up_dbg_tr_str(i64 %idx) {
entry:
  %c = load i64, ptr @up_dbg_g_tr_cnt, align 8
  %ge = icmp sge i64 %idx, 0
  %lt = icmp slt i64 %idx, %c
  %ok = and i1 %ge, %lt
  br i1 %ok, label %rd, label %z
rd:
  %p = getelementptr [4096 x i64], ptr @up_dbg_g_tr_str, i64 0, i64 %idx
  %v = load i64, ptr %p, align 8
  ret i64 %v
z:
  ret i64 0
}
