; === Built-in term module: ANSI styling, capabilities, key decoding, interactive line editor, history ===

@up_term_color_override = internal global i32 0, align 4
@up_term_last_eof       = internal global i1 false, align 1
@up_term_hist_items     = internal global [512 x ptr] zeroinitializer, align 8
@up_term_hist_len       = internal global i64 0, align 8

@.tm_env_nocolor    = private unnamed_addr constant [9 x i8] c"NO_COLOR\00", align 1
@.tm_env_forcecolor = private unnamed_addr constant [12 x i8] c"FORCE_COLOR\00", align 1
@.tm_env_term       = private unnamed_addr constant [5 x i8] c"TERM\00", align 1
@.tm_val_dumb       = private unnamed_addr constant [5 x i8] c"dumb\00", align 1
@.tm_env_colorterm  = private unnamed_addr constant [10 x i8] c"COLORTERM\00", align 1
@.tm_val_truecolor  = private unnamed_addr constant [10 x i8] c"truecolor\00", align 1
@.tm_val_24bit      = private unnamed_addr constant [6 x i8] c"24bit\00", align 1
@.tm_esc_open       = private unnamed_addr constant [3 x i8] c"\1B[\00", align 1
@.tm_esc_reset      = private unnamed_addr constant [5 x i8] c"\1B[0m\00", align 1
@.tm_c_bold         = private unnamed_addr constant [2 x i8] c"1\00", align 1
@.tm_c_dim          = private unnamed_addr constant [2 x i8] c"2\00", align 1
@.tm_c_italic       = private unnamed_addr constant [2 x i8] c"3\00", align 1
@.tm_c_underline    = private unnamed_addr constant [2 x i8] c"4\00", align 1
@.tm_c_inverse      = private unnamed_addr constant [2 x i8] c"7\00", align 1
@.tm_c_red          = private unnamed_addr constant [3 x i8] c"31\00", align 1
@.tm_c_green        = private unnamed_addr constant [3 x i8] c"32\00", align 1
@.tm_c_yellow       = private unnamed_addr constant [3 x i8] c"33\00", align 1
@.tm_c_blue         = private unnamed_addr constant [3 x i8] c"34\00", align 1
@.tm_c_magenta      = private unnamed_addr constant [3 x i8] c"35\00", align 1
@.tm_c_cyan         = private unnamed_addr constant [3 x i8] c"36\00", align 1
@.tm_c_gray         = private unnamed_addr constant [3 x i8] c"90\00", align 1
@.tm_c_white        = private unnamed_addr constant [3 x i8] c"97\00", align 1
@.tm_fmt_fg256      = private unnamed_addr constant [10 x i8] c"38;5;%lld\00", align 1
@.tm_fmt_bg256      = private unnamed_addr constant [10 x i8] c"48;5;%lld\00", align 1
@.tm_fmt_rgb        = private unnamed_addr constant [20 x i8] c"38;2;%lld;%lld;%lld\00", align 1
@.tm_fmt_bgrgb      = private unnamed_addr constant [20 x i8] c"48;2;%lld;%lld;%lld\00", align 1
@.tm_yn_def_y       = private unnamed_addr constant [8 x i8] c" [Y/n] \00", align 1
@.tm_yn_def_n       = private unnamed_addr constant [8 x i8] c" [y/N] \00", align 1
@.tm_redraw_pre     = private unnamed_addr constant [6 x i8] c"\0D\1B[2K\00", align 1
@.tm_fmt_left       = private unnamed_addr constant [8 x i8] c"\1B[%lldD\00", align 1
@.tm_nl             = private unnamed_addr constant [2 x i8] c"\0A\00", align 1

; === Capabilities & Color Control ===
define internal i1 @up_term_is_tty() nounwind {
entry:
  %r = call i32 @isatty(i32 1)
  %ok = icmp ne i32 %r, 0
  ret i1 %ok
}

define internal i1 @up_term_is_stdin_tty() nounwind {
entry:
  %r = call i32 @isatty(i32 0)
  %ok = icmp ne i32 %r, 0
  ret i1 %ok
}

define internal i64 @up_term_width() nounwind {
entry:
  %w = call i64 @up_io_term_width()
  ret i64 %w
}

define internal i64 @up_term_height() nounwind {
entry:
  %h = call i64 @up_io_term_height()
  ret i64 %h
}

define internal void @up_term_set_color(i1 %enabled) nounwind {
entry:
  %v = select i1 %enabled, i32 1, i32 -1
  store i32 %v, ptr @up_term_color_override
  ret void
}

define internal void @up_term_reset_color() nounwind {
entry:
  store i32 0, ptr @up_term_color_override
  ret void
}

define internal i1 @up_term_color_enabled() nounwind {
entry:
  %ov = load i32, ptr @up_term_color_override
  %is_on = icmp eq i32 %ov, 1
  br i1 %is_on, label %ret_true, label %chk_off
chk_off:
  %is_off = icmp eq i32 %ov, -1
  br i1 %is_off, label %ret_false, label %chk_nocolor
chk_nocolor:
  %nc = call ptr @getenv(ptr @.tm_env_nocolor)
  %nc_has = icmp ne ptr %nc, null
  br i1 %nc_has, label %chk_nc_nonempty, label %chk_force
chk_nc_nonempty:
  %nc0 = load i8, ptr %nc
  %nc_ne = icmp ne i8 %nc0, 0
  br i1 %nc_ne, label %ret_false, label %chk_force
chk_force:
  %fc = call ptr @getenv(ptr @.tm_env_forcecolor)
  %fc_has = icmp ne ptr %fc, null
  br i1 %fc_has, label %chk_fc_val, label %chk_dumb
chk_fc_val:
  %fc0 = load i8, ptr %fc
  %fc_ne0 = icmp ne i8 %fc0, 0
  %fc_not_zero = icmp ne i8 %fc0, 48
  %fc_ok = and i1 %fc_ne0, %fc_not_zero
  br i1 %fc_ok, label %ret_true, label %chk_dumb
chk_dumb:
  %tm = call ptr @getenv(ptr @.tm_env_term)
  %tm_has = icmp ne ptr %tm, null
  br i1 %tm_has, label %chk_dumb_cmp, label %chk_tty
chk_dumb_cmp:
  %dc = call i32 @strcmp(ptr %tm, ptr @.tm_val_dumb)
  %is_dumb = icmp eq i32 %dc, 0
  br i1 %is_dumb, label %ret_false, label %chk_tty
chk_tty:
  %r = call i32 @isatty(i32 1)
  %ok = icmp ne i32 %r, 0
  ret i1 %ok
ret_true:
  ret i1 true
ret_false:
  ret i1 false
}

define internal i1 @up_term_supports_truecolor() nounwind {
entry:
  %ct = call ptr @getenv(ptr @.tm_env_colorterm)
  %has = icmp ne ptr %ct, null
  br i1 %has, label %cmp1, label %ret_f
cmp1:
  %c1 = call i32 @strcmp(ptr %ct, ptr @.tm_val_truecolor)
  %eq1 = icmp eq i32 %c1, 0
  br i1 %eq1, label %ret_t, label %cmp2
cmp2:
  %c2 = call i32 @strcmp(ptr %ct, ptr @.tm_val_24bit)
  %eq2 = icmp eq i32 %c2, 0
  br i1 %eq2, label %ret_t, label %ret_f
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_term_clamp_u8(i64 %v) inlinehint nounwind {
entry:
  %lo = icmp slt i64 %v, 0
  %v1 = select i1 %lo, i64 0, i64 %v
  %hi = icmp sgt i64 %v1, 255
  %v2 = select i1 %hi, i64 255, i64 %v1
  ret i64 %v2
}

; === Composable ANSI Styling ===
define internal ptr @up_term_style(ptr %text, ptr %code) {
entry:
  %tlen = call i64 @up_str_len(ptr %text)
  %en = call i1 @up_term_color_enabled()
  br i1 %en, label %chk_code, label %plain
chk_code:
  %clen = call i64 @up_str_len(ptr %code)
  %c_empty = icmp eq i64 %clen, 0
  br i1 %c_empty, label %plain, label %wrap
plain:
  %p = call ptr @up_str_copy_scope(ptr %text, i64 %tlen)
  ret ptr %p
wrap:
  ; total = 2 (\x1b[) + clen + 1 (m) + tlen + 4 (\x1b[0m)
  %s1 = add i64 %clen, 7
  %tot = add i64 %s1, %tlen
  %alloc = add i64 %tot, 1
  %buf = call ptr @malloc(i64 %alloc)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %build, label %oom
oom:
  call void @up_oom()
  unreachable
build:
  call ptr @memcpy(ptr %buf, ptr @.tm_esc_open, i64 2)
  %p1 = getelementptr i8, ptr %buf, i64 2
  call ptr @memcpy(ptr %p1, ptr %code, i64 %clen)
  %off_m = add i64 2, %clen
  %pm = getelementptr i8, ptr %buf, i64 %off_m
  store i8 109, ptr %pm
  %off_t = add i64 %off_m, 1
  %pt = getelementptr i8, ptr %buf, i64 %off_t
  call ptr @memcpy(ptr %pt, ptr %text, i64 %tlen)
  %off_r = add i64 %off_t, %tlen
  %pr = getelementptr i8, ptr %buf, i64 %off_r
  call ptr @memcpy(ptr %pr, ptr @.tm_esc_reset, i64 4)
  %pz = getelementptr i8, ptr %buf, i64 %tot
  store i8 0, ptr %pz
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %tot)
  call void @free(ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_fg(ptr %text, i64 %code) {
entry:
  %c = call i64 @up_term_clamp_u8(i64 %code)
  %buf = alloca [24 x i8], align 1
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 24, ptr @.tm_fmt_fg256, i64 %c)
  %out = call ptr @up_term_style(ptr %text, ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_bg(ptr %text, i64 %code) {
entry:
  %c = call i64 @up_term_clamp_u8(i64 %code)
  %buf = alloca [24 x i8], align 1
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 24, ptr @.tm_fmt_bg256, i64 %c)
  %out = call ptr @up_term_style(ptr %text, ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_rgb(ptr %text, i64 %r, i64 %g, i64 %b) {
entry:
  %rc = call i64 @up_term_clamp_u8(i64 %r)
  %gc = call i64 @up_term_clamp_u8(i64 %g)
  %bc = call i64 @up_term_clamp_u8(i64 %b)
  %buf = alloca [32 x i8], align 1
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.tm_fmt_rgb, i64 %rc, i64 %gc, i64 %bc)
  %out = call ptr @up_term_style(ptr %text, ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_bg_rgb(ptr %text, i64 %r, i64 %g, i64 %b) {
entry:
  %rc = call i64 @up_term_clamp_u8(i64 %r)
  %gc = call i64 @up_term_clamp_u8(i64 %g)
  %bc = call i64 @up_term_clamp_u8(i64 %b)
  %buf = alloca [32 x i8], align 1
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.tm_fmt_bgrgb, i64 %rc, i64 %gc, i64 %bc)
  %out = call ptr @up_term_style(ptr %text, ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_bold(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_bold)
  ret ptr %r
}

define internal ptr @up_term_dim(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_dim)
  ret ptr %r
}

define internal ptr @up_term_italic(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_italic)
  ret ptr %r
}

define internal ptr @up_term_underline(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_underline)
  ret ptr %r
}

define internal ptr @up_term_inverse(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_inverse)
  ret ptr %r
}

define internal ptr @up_term_red(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_red)
  ret ptr %r
}

define internal ptr @up_term_green(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_green)
  ret ptr %r
}

define internal ptr @up_term_yellow(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_yellow)
  ret ptr %r
}

define internal ptr @up_term_blue(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_blue)
  ret ptr %r
}

define internal ptr @up_term_magenta(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_magenta)
  ret ptr %r
}

define internal ptr @up_term_cyan(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_cyan)
  ret ptr %r
}

define internal ptr @up_term_gray(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_gray)
  ret ptr %r
}

define internal ptr @up_term_white(ptr %s) {
entry:
  %r = call ptr @up_term_style(ptr %s, ptr @.tm_c_white)
  ret ptr %r
}

; === ANSI Stripping, Visible Column Width & Minimal Drawing ===
define internal ptr @up_term_strip_ansi(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %alloc = add i64 %n, 1
  %buf = call ptr @malloc(i64 %alloc)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %loop, label %oom
oom:
  call void @up_oom()
  unreachable
loop:
  %i = phi i64 [ 0, %entry ], [ %i_next, %latch ]
  %o = phi i64 [ 0, %entry ], [ %o_next, %latch ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %finish, label %body
body:
  %p = getelementptr i8, ptr %s, i64 %i
  %c = load i8, ptr %p
  %is_esc = icmp eq i8 %c, 27
  br i1 %is_esc, label %chk_seq, label %emit_c
chk_seq:
  %i1 = add i64 %i, 1
  %has1 = icmp ult i64 %i1, %n
  br i1 %has1, label %chk_br, label %emit_c
chk_br:
  %p1 = getelementptr i8, ptr %s, i64 %i1
  %c1 = load i8, ptr %p1
  %is_csi = icmp eq i8 %c1, 91
  br i1 %is_csi, label %csi_loop, label %chk_ss3
chk_ss3:
  %is_o = icmp eq i8 %c1, 79
  br i1 %is_o, label %skip_ss3, label %emit_c
skip_ss3:
  %i_ss = add i64 %i, 3
  %ss_gt = icmp ugt i64 %i_ss, %n
  %i_ss_c = select i1 %ss_gt, i64 %n, i64 %i_ss
  br label %latch
csi_loop:
  %j = phi i64 [ %i1, %chk_br ], [ %j_n, %csi_step ]
  %j_n = add i64 %j, 1
  %j_end = icmp uge i64 %j_n, %n
  br i1 %j_end, label %csi_done_eof, label %csi_chk
csi_chk:
  %pj = getelementptr i8, ptr %s, i64 %j_n
  %cj = load i8, ptr %pj
  %ge40 = icmp uge i8 %cj, 64
  %le7e = icmp ule i8 %cj, 126
  %is_fin = and i1 %ge40, %le7e
  br i1 %is_fin, label %csi_done_fin, label %csi_step
csi_step:
  br label %csi_loop
csi_done_fin:
  %i_fin = add i64 %j_n, 1
  br label %latch
csi_done_eof:
  br label %latch
emit_c:
  %dp = getelementptr i8, ptr %buf, i64 %o
  store i8 %c, ptr %dp
  %o_inc = add i64 %o, 1
  %i_inc = add i64 %i, 1
  br label %latch
latch:
  %i_next = phi i64 [ %i_ss_c, %skip_ss3 ], [ %i_fin, %csi_done_fin ], [ %n, %csi_done_eof ], [ %i_inc, %emit_c ]
  %o_next = phi i64 [ %o, %skip_ss3 ], [ %o, %csi_done_fin ], [ %o, %csi_done_eof ], [ %o_inc, %emit_c ]
  br label %loop
finish:
  %zp = getelementptr i8, ptr %buf, i64 %o
  store i8 0, ptr %zp
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %o)
  call void @free(ptr %buf)
  ret ptr %out
}

define internal i64 @up_term_visible_len(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_next, %latch ]
  %cols = phi i64 [ 0, %entry ], [ %cols_next, %latch ]
  %done = icmp uge i64 %i, %n
  br i1 %done, label %finish, label %body
body:
  %p = getelementptr i8, ptr %s, i64 %i
  %c = load i8, ptr %p
  %is_esc = icmp eq i8 %c, 27
  br i1 %is_esc, label %chk_seq, label %count_ch
chk_seq:
  %i1 = add i64 %i, 1
  %has1 = icmp ult i64 %i1, %n
  br i1 %has1, label %chk_br, label %count_ch
chk_br:
  %p1 = getelementptr i8, ptr %s, i64 %i1
  %c1 = load i8, ptr %p1
  %is_csi = icmp eq i8 %c1, 91
  br i1 %is_csi, label %csi_loop, label %count_ch
csi_loop:
  %j = phi i64 [ %i1, %chk_br ], [ %j_n, %csi_step ]
  %j_n = add i64 %j, 1
  %j_end = icmp uge i64 %j_n, %n
  br i1 %j_end, label %csi_eof, label %csi_chk
csi_chk:
  %pj = getelementptr i8, ptr %s, i64 %j_n
  %cj = load i8, ptr %pj
  %ge40 = icmp uge i8 %cj, 64
  %le7e = icmp ule i8 %cj, 126
  %is_fin = and i1 %ge40, %le7e
  br i1 %is_fin, label %csi_fin, label %csi_step
csi_step:
  br label %csi_loop
csi_fin:
  %i_fin = add i64 %j_n, 1
  br label %latch
csi_eof:
  br label %latch
count_ch:
  %cu = zext i8 %c to i64
  ; Continuation byte (0x80..0xBF) => +0
  %is_cont1 = icmp uge i64 %cu, 128
  %is_cont2 = icmp ule i64 %cu, 191
  %is_cont = and i1 %is_cont1, %is_cont2
  br i1 %is_cont, label %add0, label %chk_wide
add0:
  %i_c0 = add i64 %i, 1
  br label %latch
chk_wide:
  ; 3-byte Hangul/CJK lead bytes: 0xE3..0xE9 (U+3000..U+9FFF), 0xEA..0xED (Hangul), 0xEF (fullwidth) or 4-byte >= 0xF0
  %w1 = icmp uge i64 %cu, 227
  %w2 = icmp ule i64 %cu, 237
  %is_cjk = and i1 %w1, %w2
  %is_fw = icmp eq i64 %cu, 239
  %is_4b = icmp uge i64 %cu, 240
  %w12 = or i1 %is_cjk, %is_fw
  %is_w = or i1 %w12, %is_4b
  %inc = select i1 %is_w, i64 2, i64 1
  %cols_inc = add i64 %cols, %inc
  %i_c1 = add i64 %i, 1
  br label %latch
latch:
  %i_next = phi i64 [ %i_fin, %csi_fin ], [ %n, %csi_eof ], [ %i_c0, %add0 ], [ %i_c1, %chk_wide ]
  %cols_next = phi i64 [ %cols, %csi_fin ], [ %cols, %csi_eof ], [ %cols, %add0 ], [ %cols_inc, %chk_wide ]
  br label %loop
finish:
  ret i64 %cols
}

define internal ptr @up_term_hr(i64 %width) {
entry:
  %lo = icmp slt i64 %width, 0
  %w1 = select i1 %lo, i64 0, i64 %width
  %hi = icmp sgt i64 %w1, 512
  %w = select i1 %hi, i64 512, i64 %w1
  %blen = mul i64 %w, 3
  %alloc = add i64 %blen, 1
  %buf = call ptr @malloc(i64 %alloc)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %loop, label %oom
oom:
  call void @up_oom()
  unreachable
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp sge i64 %i, %w
  br i1 %done, label %finish, label %body
body:
  %off = mul i64 %i, 3
  %p0 = getelementptr i8, ptr %buf, i64 %off
  store i8 -30, ptr %p0
  %o1 = add i64 %off, 1
  %p1 = getelementptr i8, ptr %buf, i64 %o1
  store i8 -108, ptr %p1
  %o2 = add i64 %off, 2
  %p2 = getelementptr i8, ptr %buf, i64 %o2
  store i8 -128, ptr %p2
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %zp = getelementptr i8, ptr %buf, i64 %blen
  store i8 0, ptr %zp
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %blen)
  call void @free(ptr %buf)
  ret ptr %out
}

define internal ptr @up_term_bar(double %ratio, i64 %width) {
entry:
  %lo = icmp slt i64 %width, 1
  %w1 = select i1 %lo, i64 1, i64 %width
  %hi = icmp sgt i64 %w1, 200
  %w = select i1 %hi, i64 200, i64 %w1
  %r_lt0 = fcmp olt double %ratio, 0.0
  %r1 = select i1 %r_lt0, double 0.0, double %ratio
  %r_gt1 = fcmp ogt double %r1, 1.0
  %r = select i1 %r_gt1, double 1.0, double %r1
  %wf = sitofp i64 %w to double
  %prod = fmul double %r, %wf
  %prod_r = fadd double %prod, 5.000000e-01
  %filled0 = fptosi double %prod_r to i64
  %f_hi = icmp sgt i64 %filled0, %w
  %filled = select i1 %f_hi, i64 %w, i64 %filled0
  %blen = mul i64 %w, 3
  %alloc = add i64 %blen, 1
  %buf = call ptr @malloc(i64 %alloc)
  %ok = icmp ne ptr %buf, null
  br i1 %ok, label %loop, label %oom
oom:
  call void @up_oom()
  unreachable
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp sge i64 %i, %w
  br i1 %done, label %finish, label %body
body:
  %is_f = icmp slt i64 %i, %filled
  %off = mul i64 %i, 3
  %p0 = getelementptr i8, ptr %buf, i64 %off
  store i8 -30, ptr %p0
  %o1 = add i64 %off, 1
  %p1 = getelementptr i8, ptr %buf, i64 %o1
  store i8 -106, ptr %p1
  %o2 = add i64 %off, 2
  %p2 = getelementptr i8, ptr %buf, i64 %o2
  ; U+2588 (full block): E2 96 88 (-120), U+2591 (light shade): E2 96 91 (-111)
  %b2 = select i1 %is_f, i8 -120, i8 -111
  store i8 %b2, ptr %p2
  %i_n = add i64 %i, 1
  br label %loop
finish:
  %zp = getelementptr i8, ptr %buf, i64 %blen
  store i8 0, ptr %zp
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %blen)
  call void @free(ptr %buf)
  ret ptr %out
}

; === Screen, Cursor, Raw Mode & Key Decoding ===
define internal void @up_term_clear() {
entry:
  call void @up_io_clear()
  ret void
}

define internal void @up_term_clear_line() {
entry:
  call void @up_io_clear_line()
  ret void
}

define internal void @up_term_move_to(i64 %row, i64 %col) {
entry:
  call void @up_io_cursor_move(i64 %row, i64 %col)
  ret void
}

define internal void @up_term_hide_cursor() {
entry:
  call void @up_io_cursor_hide()
  ret void
}

define internal void @up_term_show_cursor() {
entry:
  call void @up_io_cursor_show()
  ret void
}

define internal i1 @up_term_raw_mode(i1 %enable) {
entry:
  %r = call i1 @up_io_set_raw_mode(i1 %enable)
  ret i1 %r
}

define internal i1 @up_term_stdin_ready(i64 %timeout_ms) {
entry:
  %r = call i1 @up_io_stdin_available(i64 %timeout_ms)
  ret i1 %r
}

define internal i64 @up_term_read_key() {
entry:
  %b1 = call i64 @up_io_read_key()
  %is_esc = icmp eq i64 %b1, 27
  br i1 %is_esc, label %esc_wait, label %ret_b1
ret_b1:
  ret i64 %b1
esc_wait:
  %avail = call i1 @up_io_stdin_available(i64 25)
  br i1 %avail, label %read_b2, label %ret_esc
ret_esc:
  ret i64 27
read_b2:
  %b2 = call i64 @up_io_read_key()
  %is_csi = icmp eq i64 %b2, 91
  br i1 %is_csi, label %read_csi, label %chk_ss3
chk_ss3:
  %is_o = icmp eq i64 %b2, 79
  br i1 %is_o, label %read_ss3, label %ret_esc
read_ss3:
  %s3 = call i64 @up_io_read_key()
  switch i64 %s3, label %ret_esc [
    i64 65, label %k_up
    i64 66, label %k_down
    i64 67, label %k_right
    i64 68, label %k_left
    i64 72, label %k_home
    i64 70, label %k_end
  ]
read_csi:
  %b3 = call i64 @up_io_read_key()
  switch i64 %b3, label %ret_esc [
    i64 65, label %k_up
    i64 66, label %k_down
    i64 67, label %k_right
    i64 68, label %k_left
    i64 72, label %k_home
    i64 70, label %k_end
    i64 49, label %tilde_home
    i64 55, label %tilde_home
    i64 52, label %tilde_end
    i64 56, label %tilde_end
    i64 51, label %tilde_del
    i64 53, label %tilde_pgup
    i64 54, label %tilde_pgdn
  ]
tilde_home:
  %th = call i64 @up_io_read_key()
  br label %k_home
tilde_end:
  %te = call i64 @up_io_read_key()
  br label %k_end
tilde_del:
  %td = call i64 @up_io_read_key()
  ret i64 1007
tilde_pgup:
  %tpu = call i64 @up_io_read_key()
  ret i64 1008
tilde_pgdn:
  %tpd = call i64 @up_io_read_key()
  ret i64 1009
k_up:
  ret i64 1001
k_down:
  ret i64 1002
k_right:
  ret i64 1003
k_left:
  ret i64 1004
k_home:
  ret i64 1005
k_end:
  ret i64 1006
}

; === Command History ===
define internal void @up_term_history_add(ptr %line) {
entry:
  %n = call i64 @up_str_len(ptr %line)
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %done, label %chk_dup
chk_dup:
  %hl = load i64, ptr @up_term_hist_len
  %has_prev = icmp sgt i64 %hl, 0
  br i1 %has_prev, label %cmp_prev, label %chk_full
cmp_prev:
  %prev_i = sub i64 %hl, 1
  %pp = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %prev_i
  %prev_s = load ptr, ptr %pp
  %eq = call i32 @strcmp(ptr %prev_s, ptr %line)
  %same = icmp eq i32 %eq, 0
  br i1 %same, label %done, label %chk_full
chk_full:
  %full = icmp sge i64 %hl, 512
  br i1 %full, label %evict, label %store_item
evict:
  %first_p = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 0
  %first_s = load ptr, ptr %first_p
  call void @free(ptr %first_s)
  %src_p = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 1
  ; shift 511 ptrs = 4088 bytes
  call ptr @memmove(ptr %first_p, ptr %src_p, i64 4088)
  store i64 511, ptr @up_term_hist_len
  br label %store_item
store_item:
  %idx = load i64, ptr @up_term_hist_len
  %alloc = add i64 %n, 1
  %cp = call ptr @malloc(i64 %alloc)
  %ok = icmp ne ptr %cp, null
  br i1 %ok, label %do_cp, label %done
do_cp:
  call ptr @memcpy(ptr %cp, ptr %line, i64 %n)
  %zp = getelementptr i8, ptr %cp, i64 %n
  store i8 0, ptr %zp
  %slot = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %idx
  store ptr %cp, ptr %slot
  %nidx = add i64 %idx, 1
  store i64 %nidx, ptr @up_term_hist_len
  br label %done
done:
  ret void
}

define internal i64 @up_term_history_len() nounwind {
entry:
  %hl = load i64, ptr @up_term_hist_len
  ret i64 %hl
}

define internal ptr @up_term_history_get(i64 %idx) {
entry:
  %hl = load i64, ptr @up_term_hist_len
  %neg = icmp slt i64 %idx, 0
  %oob = icmp sge i64 %idx, %hl
  %bad = or i1 %neg, %oob
  br i1 %bad, label %ret_emp, label %ok
ret_emp:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
ok:
  %slot = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %idx
  %s = load ptr, ptr %slot
  %n = call i64 @strlen(ptr %s)
  %out = call ptr @up_str_copy_scope(ptr %s, i64 %n)
  ret ptr %out
}

define internal void @up_term_history_clear() {
entry:
  %hl = load i64, ptr @up_term_hist_len
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp sge i64 %i, %hl
  br i1 %done, label %fin, label %body
body:
  %slot = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %i
  %s = load ptr, ptr %slot
  call void @free(ptr %s)
  store ptr null, ptr %slot
  %i_n = add i64 %i, 1
  br label %loop
fin:
  store i64 0, ptr @up_term_hist_len
  ret void
}

define internal i64 @up_term_history_load(ptr %path) {
entry:
  %ex = call i1 @up_fs_exists(ptr %path)
  br i1 %ex, label %read_f, label %ret0
ret0:
  ret i64 0
read_f:
  %raw = call ptr @up_file_read_all(ptr %path)
  %n = call i64 @up_str_len(ptr %raw)
  %cnt = alloca i64, align 8
  store i64 0, ptr %cnt
  br label %loop
loop:
  %i = phi i64 [ 0, %read_f ], [ %i_next, %latch ]
  %start = phi i64 [ 0, %read_f ], [ %start_next, %latch ]
  %at_end = icmp uge i64 %i, %n
  br i1 %at_end, label %tail, label %chk
chk:
  %p = getelementptr i8, ptr %raw, i64 %i
  %c = load i8, ptr %p
  %is_nl = icmp eq i8 %c, 10
  br i1 %is_nl, label %emit_line, label %step
emit_line:
  %llen = sub i64 %i, %start
  %has = icmp sgt i64 %llen, 0
  br i1 %has, label %do_add, label %after_add
do_add:
  %alloc = add i64 %llen, 1
  %tmp = call ptr @malloc(i64 %alloc)
  %sp = getelementptr i8, ptr %raw, i64 %start
  call ptr @memcpy(ptr %tmp, ptr %sp, i64 %llen)
  %zp = getelementptr i8, ptr %tmp, i64 %llen
  store i8 0, ptr %zp
  call void @up_term_history_add(ptr %tmp)
  call void @free(ptr %tmp)
  %c0 = load i64, ptr %cnt
  %c1 = add i64 %c0, 1
  store i64 %c1, ptr %cnt
  br label %after_add
after_add:
  %ns = add i64 %i, 1
  br label %latch
step:
  %ni = add i64 %i, 1
  br label %latch
latch:
  %i_next = phi i64 [ %ns, %after_add ], [ %ni, %step ]
  %start_next = phi i64 [ %ns, %after_add ], [ %start, %step ]
  br label %loop
tail:
  %rem = sub i64 %n, %start
  %has_rem = icmp sgt i64 %rem, 0
  br i1 %has_rem, label %add_rem, label %ret_cnt
add_rem:
  %alloc2 = add i64 %rem, 1
  %tmp2 = call ptr @malloc(i64 %alloc2)
  %sp2 = getelementptr i8, ptr %raw, i64 %start
  call ptr @memcpy(ptr %tmp2, ptr %sp2, i64 %rem)
  %zp2 = getelementptr i8, ptr %tmp2, i64 %rem
  store i8 0, ptr %zp2
  call void @up_term_history_add(ptr %tmp2)
  call void @free(ptr %tmp2)
  %c2 = load i64, ptr %cnt
  %c3 = add i64 %c2, 1
  store i64 %c3, ptr %cnt
  br label %ret_cnt
ret_cnt:
  %res = load i64, ptr %cnt
  ret i64 %res
}

define internal i1 @up_term_history_save(ptr %path) {
entry:
  %hl = load i64, ptr @up_term_hist_len
  %sb = call i64 @up_strbuf_new()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %body ]
  %done = icmp sge i64 %i, %hl
  br i1 %done, label %write_f, label %body
body:
  %slot = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %i
  %s = load ptr, ptr %slot
  call i64 @up_strbuf_append(i64 %sb, ptr %s)
  call i64 @up_strbuf_append_byte(i64 %sb, i8 10)
  %i_n = add i64 %i, 1
  br label %loop
write_f:
  %content = call ptr @up_strbuf_str(i64 %sb)
  %wr = call i64 @up_file_write_all(ptr %path, ptr %content)
  call void @up_down_handle(i64 %sb, i32 0, i32 0)
  %ok = icmp sge i64 %wr, 0
  ret i1 %ok
}

; === Interactive Line Editor & Confirm ===
define internal i1 @up_term_eof() nounwind {
entry:
  %e = load i1, ptr @up_term_last_eof
  ret i1 %e
}

define internal void @up_term_redraw(ptr %prompt, ptr %buf, i64 %blen, i64 %cur) {
entry:
  call i64 @write(i32 1, ptr @.tm_redraw_pre, i64 5)
  %plen = call i64 @up_str_len(ptr %prompt)
  call i64 @write(i32 1, ptr %prompt, i64 %plen)
  %has_b = icmp sgt i64 %blen, 0
  br i1 %has_b, label %wr_b, label %chk_back
wr_b:
  call i64 @write(i32 1, ptr %buf, i64 %blen)
  br label %chk_back
chk_back:
  %back = sub i64 %blen, %cur
  %need_back = icmp sgt i64 %back, 0
  br i1 %need_back, label %mv_back, label %done
mv_back:
  %mv = alloca [32 x i8], align 1
  %mn = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %mv, i64 32, ptr @.tm_fmt_left, i64 %back)
  %mn64 = sext i32 %mn to i64
  call i64 @write(i32 1, ptr %mv, i64 %mn64)
  br label %done
done:
  ret void
}

define internal ptr @up_term_read_line_prompt(ptr %prompt) {
entry:
  store i1 false, ptr @up_term_last_eof
  %tty = call i32 @isatty(i32 0)
  %is_tty = icmp ne i32 %tty, 0
  br i1 %is_tty, label %tty_mode, label %pipe_mode

pipe_mode:
  ; Non-TTY: read byte-by-byte via up_io_read_byte so we accurately detect EOF vs empty line
  %pbuf = call ptr @malloc(i64 4096)
  %pcap = alloca i64, align 8
  %plen = alloca i64, align 8
  %pptr = alloca ptr, align 8
  store i64 4096, ptr %pcap
  store i64 0, ptr %plen
  store ptr %pbuf, ptr %pptr
  br label %pipe_loop
pipe_loop:
  %pb = call i64 @up_io_read_byte()
  %peof = icmp slt i64 %pb, 0
  br i1 %peof, label %pipe_eof, label %pipe_got
pipe_eof:
  %pl0 = load i64, ptr %plen
  %p_empty = icmp eq i64 %pl0, 0
  br i1 %p_empty, label %pipe_set_eof, label %pipe_finish
pipe_set_eof:
  store i1 true, ptr @up_term_last_eof
  br label %pipe_finish
pipe_got:
  %is_nl = icmp eq i64 %pb, 10
  br i1 %is_nl, label %pipe_finish, label %pipe_cr
pipe_cr:
  %is_cr = icmp eq i64 %pb, 13
  br i1 %is_cr, label %pipe_loop, label %pipe_append
pipe_append:
  %pl1 = load i64, ptr %plen
  %pc1 = load i64, ptr %pcap
  %need_g = icmp sge i64 %pl1, %pc1
  br i1 %need_g, label %pipe_grow, label %pipe_store
pipe_grow:
  %nc = shl i64 %pc1, 1
  %op = load ptr, ptr %pptr
  %np = call ptr @realloc(ptr %op, i64 %nc)
  store ptr %np, ptr %pptr
  store i64 %nc, ptr %pcap
  br label %pipe_store
pipe_store:
  %bp = load ptr, ptr %pptr
  %dp = getelementptr i8, ptr %bp, i64 %pl1
  %b8 = trunc i64 %pb to i8
  store i8 %b8, ptr %dp
  %pl2 = add i64 %pl1, 1
  store i64 %pl2, ptr %plen
  br label %pipe_loop
pipe_finish:
  %fbp = load ptr, ptr %pptr
  %fpl = load i64, ptr %plen
  %pout = call ptr @up_str_copy_scope(ptr %fbp, i64 %fpl)
  call void @free(ptr %fbp)
  ret ptr %pout

tty_mode:
  call void @up_io_flush()
  %buf = call ptr @malloc(i64 4096)
  %blen = alloca i64, align 8
  %cur = alloca i64, align 8
  %hidx = alloca i64, align 8
  store i64 0, ptr %blen
  store i64 0, ptr %cur
  %hl0 = load i64, ptr @up_term_hist_len
  store i64 %hl0, ptr %hidx
  call i1 @up_io_set_raw_mode(i1 true)
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 0, i64 0)
  br label %tty_loop
tty_loop:
  %k = call i64 @up_term_read_key()
  %is_k_eof = icmp slt i64 %k, 0
  br i1 %is_k_eof, label %tty_eof, label %chk_enter
chk_enter:
  %is_lf = icmp eq i64 %k, 10
  %is_cr2 = icmp eq i64 %k, 13
  %is_ent = or i1 %is_lf, %is_cr2
  br i1 %is_ent, label %tty_submit, label %chk_ctrlc
chk_ctrlc:
  %is_cc = icmp eq i64 %k, 3
  br i1 %is_cc, label %tty_cancel, label %chk_ctrld
chk_ctrld:
  %is_cd = icmp eq i64 %k, 4
  br i1 %is_cd, label %tty_ctrld, label %chk_bs
tty_ctrld:
  %l_cd = load i64, ptr %blen
  %emp_cd = icmp eq i64 %l_cd, 0
  br i1 %emp_cd, label %tty_eof, label %tty_del_key
chk_bs:
  %is_bs1 = icmp eq i64 %k, 127
  %is_bs2 = icmp eq i64 %k, 8
  %is_bs = or i1 %is_bs1, %is_bs2
  br i1 %is_bs, label %tty_bs, label %chk_del
tty_bs:
  %c_bs = load i64, ptr %cur
  %can_bs = icmp sgt i64 %c_bs, 0
  br i1 %can_bs, label %do_bs, label %tty_loop
do_bs:
  %l_bs = load i64, ptr %blen
  %c_bs_m = sub i64 %c_bs, 1
  %tail_bs = sub i64 %l_bs, %c_bs
  %dst_bs = getelementptr i8, ptr %buf, i64 %c_bs_m
  %src_bs = getelementptr i8, ptr %buf, i64 %c_bs
  call ptr @memmove(ptr %dst_bs, ptr %src_bs, i64 %tail_bs)
  %nl_bs = sub i64 %l_bs, 1
  store i64 %nl_bs, ptr %blen
  store i64 %c_bs_m, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %nl_bs, i64 %c_bs_m)
  br label %tty_loop
chk_del:
  %is_del = icmp eq i64 %k, 1007
  br i1 %is_del, label %tty_del_key, label %chk_left
tty_del_key:
  %c_dl = load i64, ptr %cur
  %l_dl = load i64, ptr %blen
  %can_dl = icmp slt i64 %c_dl, %l_dl
  br i1 %can_dl, label %do_del, label %tty_loop
do_del:
  %c_dl_p = add i64 %c_dl, 1
  %tail_dl = sub i64 %l_dl, %c_dl_p
  %dst_dl = getelementptr i8, ptr %buf, i64 %c_dl
  %src_dl = getelementptr i8, ptr %buf, i64 %c_dl_p
  call ptr @memmove(ptr %dst_dl, ptr %src_dl, i64 %tail_dl)
  %nl_dl = sub i64 %l_dl, 1
  store i64 %nl_dl, ptr %blen
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %nl_dl, i64 %c_dl)
  br label %tty_loop
chk_left:
  %is_l = icmp eq i64 %k, 1004
  br i1 %is_l, label %do_left, label %chk_right
do_left:
  %cl = load i64, ptr %cur
  %can_l = icmp sgt i64 %cl, 0
  br i1 %can_l, label %step_left, label %tty_loop
step_left:
  %ncl = sub i64 %cl, 1
  store i64 %ncl, ptr %cur
  %ll = load i64, ptr %blen
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %ll, i64 %ncl)
  br label %tty_loop
chk_right:
  %is_r = icmp eq i64 %k, 1003
  br i1 %is_r, label %do_right, label %chk_home
do_right:
  %cr = load i64, ptr %cur
  %lr = load i64, ptr %blen
  %can_r = icmp slt i64 %cr, %lr
  br i1 %can_r, label %step_right, label %tty_loop
step_right:
  %ncr = add i64 %cr, 1
  store i64 %ncr, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %lr, i64 %ncr)
  br label %tty_loop
chk_home:
  %is_hm = icmp eq i64 %k, 1005
  %is_ca = icmp eq i64 %k, 1
  %go_hm = or i1 %is_hm, %is_ca
  br i1 %go_hm, label %do_home, label %chk_end
do_home:
  store i64 0, ptr %cur
  %lhm = load i64, ptr %blen
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %lhm, i64 0)
  br label %tty_loop
chk_end:
  %is_en = icmp eq i64 %k, 1006
  %is_ce = icmp eq i64 %k, 5
  %go_en = or i1 %is_en, %is_ce
  br i1 %go_en, label %do_end, label %chk_ctrlu
do_end:
  %len_e = load i64, ptr %blen
  store i64 %len_e, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %len_e, i64 %len_e)
  br label %tty_loop
chk_ctrlu:
  %is_cu = icmp eq i64 %k, 21
  br i1 %is_cu, label %do_ctrlu, label %chk_ctrlk
do_ctrlu:
  store i64 0, ptr %blen
  store i64 0, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 0, i64 0)
  br label %tty_loop
chk_ctrlk:
  %is_ck = icmp eq i64 %k, 11
  br i1 %is_ck, label %do_ctrlk, label %chk_up
do_ctrlk:
  %cck = load i64, ptr %cur
  store i64 %cck, ptr %blen
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %cck, i64 %cck)
  br label %tty_loop
chk_up:
  %is_up = icmp eq i64 %k, 1001
  br i1 %is_up, label %do_up, label %chk_down
do_up:
  %hi_u = load i64, ptr %hidx
  %can_u = icmp sgt i64 %hi_u, 0
  br i1 %can_u, label %load_hist_u, label %tty_loop
load_hist_u:
  %nhi_u = sub i64 %hi_u, 1
  store i64 %nhi_u, ptr %hidx
  %hslot_u = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %nhi_u
  %hs_u = load ptr, ptr %hslot_u
  %hlen_u0 = call i64 @strlen(ptr %hs_u)
  %hlen_u_big = icmp sgt i64 %hlen_u0, 4095
  %hlen_u = select i1 %hlen_u_big, i64 4095, i64 %hlen_u0
  call ptr @memcpy(ptr %buf, ptr %hs_u, i64 %hlen_u)
  store i64 %hlen_u, ptr %blen
  store i64 %hlen_u, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %hlen_u, i64 %hlen_u)
  br label %tty_loop
chk_down:
  %is_dn = icmp eq i64 %k, 1002
  br i1 %is_dn, label %do_down, label %chk_print
do_down:
  %hi_d = load i64, ptr %hidx
  %hl_d = load i64, ptr @up_term_hist_len
  %can_d = icmp slt i64 %hi_d, %hl_d
  br i1 %can_d, label %step_down, label %tty_loop
step_down:
  %nhi_d = add i64 %hi_d, 1
  store i64 %nhi_d, ptr %hidx
  %at_bottom = icmp sge i64 %nhi_d, %hl_d
  br i1 %at_bottom, label %clear_bottom, label %load_hist_d
clear_bottom:
  store i64 0, ptr %blen
  store i64 0, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 0, i64 0)
  br label %tty_loop
load_hist_d:
  %hslot_d = getelementptr [512 x ptr], ptr @up_term_hist_items, i64 0, i64 %nhi_d
  %hs_d = load ptr, ptr %hslot_d
  %hlen_d0 = call i64 @strlen(ptr %hs_d)
  %hlen_d_big = icmp sgt i64 %hlen_d0, 4095
  %hlen_d = select i1 %hlen_d_big, i64 4095, i64 %hlen_d0
  call ptr @memcpy(ptr %buf, ptr %hs_d, i64 %hlen_d)
  store i64 %hlen_d, ptr %blen
  store i64 %hlen_d, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %hlen_d, i64 %hlen_d)
  br label %tty_loop
chk_print:
  %is_p1 = icmp sge i64 %k, 32
  %is_p2 = icmp slt i64 %k, 256
  %is_p3 = icmp ne i64 %k, 127
  %p12 = and i1 %is_p1, %is_p2
  %is_pr = and i1 %p12, %is_p3
  br i1 %is_pr, label %do_insert, label %tty_loop
do_insert:
  %li = load i64, ptr %blen
  %ci = load i64, ptr %cur
  %room = icmp slt i64 %li, 4095
  br i1 %room, label %ins_go, label %tty_loop
ins_go:
  %tail_i = sub i64 %li, %ci
  %src_i = getelementptr i8, ptr %buf, i64 %ci
  %ci1 = add i64 %ci, 1
  %dst_i = getelementptr i8, ptr %buf, i64 %ci1
  call ptr @memmove(ptr %dst_i, ptr %src_i, i64 %tail_i)
  %kb8 = trunc i64 %k to i8
  store i8 %kb8, ptr %src_i
  %nli = add i64 %li, 1
  store i64 %nli, ptr %blen
  store i64 %ci1, ptr %cur
  call void @up_term_redraw(ptr %prompt, ptr %buf, i64 %nli, i64 %ci1)
  br label %tty_loop
tty_cancel:
  call i1 @up_io_set_raw_mode(i1 false)
  call i64 @write(i32 1, ptr @.tm_nl, i64 1)
  call void @free(ptr %buf)
  %ce = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %ce
tty_eof:
  store i1 true, ptr @up_term_last_eof
  call i1 @up_io_set_raw_mode(i1 false)
  call i64 @write(i32 1, ptr @.tm_nl, i64 1)
  call void @free(ptr %buf)
  %ee = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %ee
tty_submit:
  call i1 @up_io_set_raw_mode(i1 false)
  call i64 @write(i32 1, ptr @.tm_nl, i64 1)
  %fl = load i64, ptr %blen
  %tout = call ptr @up_str_copy_scope(ptr %buf, i64 %fl)
  call void @free(ptr %buf)
  ret ptr %tout
}

define internal i1 @up_term_confirm(ptr %prompt, i1 %default_yes) {
entry:
  call void @up_io_print(ptr %prompt)
  %suf = select i1 %default_yes, ptr @.tm_yn_def_y, ptr @.tm_yn_def_n
  call void @up_io_print(ptr %suf)
  call void @up_io_flush()
  %line = call ptr @up_io_read_line()
  %n = call i64 @up_str_len(ptr %line)
  %emp = icmp eq i64 %n, 0
  br i1 %emp, label %ret_def, label %chk_ch
chk_ch:
  %c0 = load i8, ptr %line
  %iy1 = icmp eq i8 %c0, 121
  %iy2 = icmp eq i8 %c0, 89
  %is_y = or i1 %iy1, %iy2
  br i1 %is_y, label %ret_t, label %chk_n
chk_n:
  %in1 = icmp eq i8 %c0, 110
  %in2 = icmp eq i8 %c0, 78
  %is_n = or i1 %in1, %in2
  br i1 %is_n, label %ret_f, label %ret_def
ret_t:
  ret i1 true
ret_f:
  ret i1 false
ret_def:
  ret i1 %default_yes
}

; === POSIX PTY & OSC Color Query ===
declare i32 @posix_openpt(i32)
declare i32 @grantpt(i32)
declare i32 @unlockpt(i32)
declare ptr @ptsname(i32)
declare i32 @setsid()
declare i32 @dup2(i32, i32)
declare i32 @execl(ptr, ptr, ...)
declare i32 @kill(i32, i32)

@up_pty_fds    = internal global [16 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], align 4
@up_pty_pids   = internal global [16 x i32] zeroinitializer, align 4
@up_pty_exits  = internal global [16 x i32] zeroinitializer, align 4
@up_pty_active = internal global [16 x i8] zeroinitializer, align 1

@.pty_sh_path = private unnamed_addr constant [8 x i8] c"/bin/sh\00", align 1
@.pty_sh_arg0 = private unnamed_addr constant [3 x i8] c"sh\00", align 1
@.pty_sh_c    = private unnamed_addr constant [3 x i8] c"-c\00", align 1
@.pty_term_v  = private unnamed_addr constant [15 x i8] c"xterm-256color\00", align 1
@.tm_fmt_osc  = private unnamed_addr constant [10 x i8] c"\1B]%lld;?\07\00", align 1

define internal i64 @up_term_pty_spawn(ptr %cmd, i64 %cols, i64 %rows) {
entry:
  ; Find free slot 0..15
  br label %find_slot
find_slot:
  %si = phi i64 [ 0, %entry ], [ %si_n, %find_next ]
  %s_end = icmp sge i64 %si, 16
  br i1 %s_end, label %fail0, label %chk_slot
chk_slot:
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %si
  %av = load i8, ptr %ap
  %is_free = icmp eq i8 %av, 0
  br i1 %is_free, label %got_slot, label %find_next
find_next:
  %si_n = add i64 %si, 1
  br label %find_slot
fail0:
  ret i64 0
got_slot:
  %mfd = call i32 @posix_openpt(i32 258)
  %m_bad = icmp slt i32 %mfd, 0
  br i1 %m_bad, label %fail0, label %setup_pt
setup_pt:
  %gr = call i32 @grantpt(i32 %mfd)
  %ur = call i32 @unlockpt(i32 %mfd)
  %sname = call ptr @ptsname(i32 %mfd)
  %ok1 = icmp eq i32 %gr, 0
  %ok2 = icmp eq i32 %ur, 0
  %ok3 = icmp ne ptr %sname, null
  %ok12 = and i1 %ok1, %ok2
  %ok_pt = and i1 %ok12, %ok3
  br i1 %ok_pt, label %set_ws, label %fail_close
fail_close:
  call i32 @close(i32 %mfd)
  ret i64 0
set_ws:
  %ws = alloca %UpWinSize, align 2
  store %UpWinSize zeroinitializer, ptr %ws
  %c_lo = icmp slt i64 %cols, 10
  %c1 = select i1 %c_lo, i64 80, i64 %cols
  %r_lo = icmp slt i64 %rows, 4
  %r1 = select i1 %r_lo, i64 24, i64 %rows
  %r16 = trunc i64 %r1 to i16
  %c16 = trunc i64 %c1 to i16
  %rp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 0
  %cp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 1
  store i16 %r16, ptr %rp
  store i16 %c16, ptr %cp
  call i32 (i32, i64, ...) @ioctl(i32 %mfd, i64 21524, ptr %ws)
  %pid = call i32 @fork()
  %f_bad = icmp slt i32 %pid, 0
  br i1 %f_bad, label %fail_close, label %chk_child
chk_child:
  %is_child = icmp eq i32 %pid, 0
  br i1 %is_child, label %child, label %parent
child:
  call i32 @setsid()
  %sfd = call i32 (ptr, i32, ...) @open(ptr %sname, i32 2)
  %s_bad = icmp slt i32 %sfd, 0
  br i1 %s_bad, label %child_die, label %child_wire
child_wire:
  call i32 (i32, i64, ...) @ioctl(i32 %sfd, i64 21518, i64 0)
  call i32 (i32, i64, ...) @ioctl(i32 %sfd, i64 21524, ptr %ws)
  call i32 @dup2(i32 %sfd, i32 0)
  call i32 @dup2(i32 %sfd, i32 1)
  call i32 @dup2(i32 %sfd, i32 2)
  call i32 @close(i32 %mfd)
  %s_gt2 = icmp sgt i32 %sfd, 2
  br i1 %s_gt2, label %cls_sfd, label %child_exec
cls_sfd:
  call i32 @close(i32 %sfd)
  br label %child_exec
child_exec:
  call i32 @setenv(ptr @.tm_env_term, ptr @.pty_term_v, i32 1)
  call i32 (ptr, ptr, ...) @execl(ptr @.pty_sh_path, ptr @.pty_sh_arg0, ptr @.pty_sh_c, ptr %cmd, ptr null)
  br label %child_die
child_die:
  call void @_exit(i32 127)
  unreachable
parent:
  %fp = getelementptr [16 x i32], ptr @up_pty_fds, i64 0, i64 %si
  %pp = getelementptr [16 x i32], ptr @up_pty_pids, i64 0, i64 %si
  %ep = getelementptr [16 x i32], ptr @up_pty_exits, i64 0, i64 %si
  %ap2 = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %si
  store i32 %mfd, ptr %fp
  store i32 %pid, ptr %pp
  store i32 0, ptr %ep
  store i8 1, ptr %ap2
  %handle = add i64 %si, 1
  ret i64 %handle
}

define internal ptr @up_term_pty_read(i64 %h, i64 %timeout_ms) {
entry:
  %bad1 = icmp slt i64 %h, 1
  %bad2 = icmp sgt i64 %h, 16
  %bad = or i1 %bad1, %bad2
  br i1 %bad, label %ret_emp, label %chk
chk:
  %idx = sub i64 %h, 1
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %idx
  %av = load i8, ptr %ap
  %act = icmp ne i8 %av, 0
  br i1 %act, label %do_poll, label %ret_emp
do_poll:
  %fp = getelementptr [16 x i32], ptr @up_pty_fds, i64 0, i64 %idx
  %fd = load i32, ptr %fp
  %fd_bad = icmp slt i32 %fd, 0
  br i1 %fd_bad, label %ret_emp, label %poll_go
poll_go:
  %pfd = alloca %UpPollFd, align 4
  %p0 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 0
  %p1 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 1
  %p2 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 2
  store i32 %fd, ptr %p0
  store i16 1, ptr %p1
  store i16 0, ptr %p2
  %ms32 = trunc i64 %timeout_ms to i32
  %prc = call i32 @poll(ptr %pfd, i64 1, i32 %ms32)
  %ready = icmp sgt i32 %prc, 0
  br i1 %ready, label %do_rd, label %ret_emp
do_rd:
  %rev = load i16, ptr %p2
  %has_in = and i16 %rev, 1
  %can_rd = icmp ne i16 %has_in, 0
  br i1 %can_rd, label %rd_go, label %ret_emp
rd_go:
  %buf = call ptr @malloc(i64 16384)
  %n = call i64 @read(i32 %fd, ptr %buf, i64 16384)
  %got = icmp sgt i64 %n, 0
  br i1 %got, label %copy_out, label %free_emp
copy_out:
  %out = call ptr @up_str_copy_scope(ptr %buf, i64 %n)
  call void @free(ptr %buf)
  ret ptr %out
free_emp:
  call void @free(ptr %buf)
  br label %ret_emp
ret_emp:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
}

define internal i64 @up_term_pty_write(i64 %h, ptr %data) {
entry:
  %bad1 = icmp slt i64 %h, 1
  %bad2 = icmp sgt i64 %h, 16
  %bad = or i1 %bad1, %bad2
  br i1 %bad, label %ret_err, label %chk
chk:
  %idx = sub i64 %h, 1
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %idx
  %av = load i8, ptr %ap
  %act = icmp ne i8 %av, 0
  br i1 %act, label %wr, label %ret_err
wr:
  %fp = getelementptr [16 x i32], ptr @up_pty_fds, i64 0, i64 %idx
  %fd = load i32, ptr %fp
  %n = call i64 @up_str_len(ptr %data)
  %w = call i64 @write(i32 %fd, ptr %data, i64 %n)
  ret i64 %w
ret_err:
  ret i64 -1
}

define internal i1 @up_term_pty_resize(i64 %h, i64 %cols, i64 %rows) {
entry:
  %bad1 = icmp slt i64 %h, 1
  %bad2 = icmp sgt i64 %h, 16
  %bad = or i1 %bad1, %bad2
  br i1 %bad, label %ret_f, label %chk
chk:
  %idx = sub i64 %h, 1
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %idx
  %av = load i8, ptr %ap
  %act = icmp ne i8 %av, 0
  br i1 %act, label %do_rs, label %ret_f
do_rs:
  %fp = getelementptr [16 x i32], ptr @up_pty_fds, i64 0, i64 %idx
  %pp = getelementptr [16 x i32], ptr @up_pty_pids, i64 0, i64 %idx
  %fd = load i32, ptr %fp
  %pid = load i32, ptr %pp
  %ws = alloca %UpWinSize, align 2
  store %UpWinSize zeroinitializer, ptr %ws
  %r16 = trunc i64 %rows to i16
  %c16 = trunc i64 %cols to i16
  %rp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 0
  %cp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 1
  store i16 %r16, ptr %rp
  store i16 %c16, ptr %cp
  br label %try_io
try_io:
  %att = phi i32 [ 0, %do_rs ], [ %natt, %retry_io ]
  %rc = call i32 (i32, i64, ...) @ioctl(i32 %fd, i64 21524, ptr %ws)
  %io_ok = icmp eq i32 %rc, 0
  br i1 %io_ok, label %after_io, label %chk_retry
chk_retry:
  %can_retry = icmp slt i32 %att, 10
  br i1 %can_retry, label %retry_io, label %after_io
retry_io:
  call i32 @usleep(i32 5000)
  %natt = add i32 %att, 1
  br label %try_io
after_io:
  %has_p = icmp sgt i32 %pid, 0
  br i1 %has_p, label %sig, label %ret_ok
sig:
  call i32 @kill(i32 %pid, i32 28)
  br label %ret_ok
ret_ok:
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
ret_f:
  ret i1 false
}

define internal i1 @up_term_pty_alive(i64 %h) {
entry:
  %bad1 = icmp slt i64 %h, 1
  %bad2 = icmp sgt i64 %h, 16
  %bad = or i1 %bad1, %bad2
  br i1 %bad, label %ret_f, label %chk
chk:
  %idx = sub i64 %h, 1
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %idx
  %av = load i8, ptr %ap
  %act = icmp ne i8 %av, 0
  br i1 %act, label %chk_pid, label %ret_f
chk_pid:
  %pp = getelementptr [16 x i32], ptr @up_pty_pids, i64 0, i64 %idx
  %pid = load i32, ptr %pp
  %has_p = icmp sgt i32 %pid, 0
  br i1 %has_p, label %do_wp, label %ret_f
do_wp:
  %st = alloca i32, align 4
  store i32 0, ptr %st
  %wrc = call i32 @waitpid(i32 %pid, ptr %st, i32 1)
  %still = icmp eq i32 %wrc, 0
  br i1 %still, label %ret_t, label %exited
exited:
  %sv = load i32, ptr %st
  %ec0 = lshr i32 %sv, 8
  %ec = and i32 %ec0, 255
  %ep = getelementptr [16 x i32], ptr @up_pty_exits, i64 0, i64 %idx
  store i32 %ec, ptr %ep
  store i32 0, ptr %pp
  ret i1 false
ret_t:
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_term_pty_close(i64 %h) {
entry:
  %bad1 = icmp slt i64 %h, 1
  %bad2 = icmp sgt i64 %h, 16
  %bad = or i1 %bad1, %bad2
  br i1 %bad, label %ret0, label %chk
chk:
  %idx = sub i64 %h, 1
  %ap = getelementptr [16 x i8], ptr @up_pty_active, i64 0, i64 %idx
  %av = load i8, ptr %ap
  %act = icmp ne i8 %av, 0
  br i1 %act, label %do_close, label %ret0
do_close:
  %fp = getelementptr [16 x i32], ptr @up_pty_fds, i64 0, i64 %idx
  %pp = getelementptr [16 x i32], ptr @up_pty_pids, i64 0, i64 %idx
  %ep = getelementptr [16 x i32], ptr @up_pty_exits, i64 0, i64 %idx
  %fd = load i32, ptr %fp
  %fd_ok = icmp sge i32 %fd, 0
  br i1 %fd_ok, label %cls_fd, label %chk_reap
cls_fd:
  call i32 @close(i32 %fd)
  store i32 -1, ptr %fp
  br label %chk_reap
chk_reap:
  %pid = load i32, ptr %pp
  %has_p = icmp sgt i32 %pid, 0
  br i1 %has_p, label %reap, label %finish
reap:
  %st = alloca i32, align 4
  store i32 0, ptr %st
  %w1 = call i32 @waitpid(i32 %pid, ptr %st, i32 1)
  %still = icmp eq i32 %w1, 0
  br i1 %still, label %kill_wait, label %save_ec
kill_wait:
  call i32 @kill(i32 %pid, i32 1)
  call i32 @waitpid(i32 %pid, ptr %st, i32 0)
  br label %save_ec
save_ec:
  %sv = load i32, ptr %st
  %ec0 = lshr i32 %sv, 8
  %ec = and i32 %ec0, 255
  store i32 %ec, ptr %ep
  store i32 0, ptr %pp
  br label %finish
finish:
  store i8 0, ptr %ap
  %ec_f = load i32, ptr %ep
  %ec64 = sext i32 %ec_f to i64
  ret i64 %ec64
ret0:
  ret i64 0
}

define internal ptr @up_term_query_osc(i64 %osc_code, i64 %timeout_ms) {
entry:
  %t0 = call i32 @isatty(i32 0)
  %t1 = call i32 @isatty(i32 1)
  %ok0 = icmp ne i32 %t0, 0
  %ok1 = icmp ne i32 %t1, 0
  %both = and i1 %ok0, %ok1
  br i1 %both, label %go, label %ret_emp
ret_emp:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
go:
  %qbuf = alloca [32 x i8], align 1
  %qn = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %qbuf, i64 32, ptr @.tm_fmt_osc, i64 %osc_code)
  %qn64 = sext i32 %qn to i64
  call i1 @up_io_set_raw_mode(i1 true)
  call i64 @write(i32 1, ptr %qbuf, i64 %qn64)
  %rbuf = alloca [256 x i8], align 1
  %rlen = alloca i64, align 8
  store i64 0, ptr %rlen
  br label %rloop
rloop:
  %cur = load i64, ptr %rlen
  %full = icmp sge i64 %cur, 255
  br i1 %full, label %rdone, label %wait_b
wait_b:
  %av = call i1 @up_io_stdin_available(i64 %timeout_ms)
  br i1 %av, label %read_b, label %rdone
read_b:
  %b = call i64 @up_io_read_key()
  %eof = icmp slt i64 %b, 0
  br i1 %eof, label %rdone, label %chk_term
chk_term:
  %is_bel = icmp eq i64 %b, 7
  br i1 %is_bel, label %rdone, label %store_b
store_b:
  %b8 = trunc i64 %b to i8
  %dp = getelementptr [256 x i8], ptr %rbuf, i64 0, i64 %cur
  store i8 %b8, ptr %dp
  %ncur = add i64 %cur, 1
  store i64 %ncur, ptr %rlen
  ; Check for ST terminator ESC '\' (27, 92)
  %is_bs = icmp eq i64 %b, 92
  %has2 = icmp sge i64 %cur, 1
  %chk_st = and i1 %is_bs, %has2
  br i1 %chk_st, label %chk_prev_esc, label %rloop
chk_prev_esc:
  %pi = sub i64 %cur, 1
  %pp = getelementptr [256 x i8], ptr %rbuf, i64 0, i64 %pi
  %pb = load i8, ptr %pp
  %is_esc = icmp eq i8 %pb, 27
  br i1 %is_esc, label %trim_st, label %rloop
trim_st:
  store i64 %pi, ptr %rlen
  br label %rdone
rdone:
  call i1 @up_io_set_raw_mode(i1 false)
  %fl = load i64, ptr %rlen
  %out = call ptr @up_str_copy_scope(ptr %rbuf, i64 %fl)
  ret ptr %out
}
