package codegen

// iotimeLLVMIR provides pure LLVM 18 IR implementations for:
// - Io console/stdin/stderr & ANSI terminal cursor/screen control + File cursor extras
// - String formatting helpers (hex, zero-pad, dynamic `{}` formatting)
// - Time (nanosleep, monotonic ns/us/ms, epoch sec) and Date (UTC/local/ISO/arithmetic)
// - Structured zero-leak exception frame stack (try / catch / finally / throw)
const iotimeLLVMIR = `
declare i32 @nanosleep(ptr, ptr)
declare i32 @fsync(i32)
declare i32 @isatty(i32)
declare i32 @ioctl(i32, i64, ...)
declare ptr @gmtime_r(ptr, ptr)
declare ptr @localtime_r(ptr, ptr)
declare i64 @timegm(ptr)
declare i64 @time(ptr)

%UpDateBox = type { i64, i32, i32, i32, i32, i32, i32, i32 }
; UpTryFrame: { [320 x i8] jmpbuf, i32 saved_scope_top, i32 saved_frame_depth }
%UpTryFrame = type { [320 x i8], i32, i32 }
; UpWinSize: { i16 ws_row, i16 ws_col, i16 ws_xpixel, i16 ws_ypixel }
%UpWinSize = type { i16, i16, i16, i16 }

@up_g_try_stack = internal thread_local global [64 x %UpTryFrame] zeroinitializer, align 16
@up_g_try_depth = internal thread_local global i32 0, align 4
@up_g_exc_code  = internal thread_local global i64 0, align 8
@up_g_exc_msg   = internal thread_local global ptr null, align 8

@.io_fmt_move   = private unnamed_addr constant [13 x i8] c"\1B[%lld;%lldH\00", align 1
@.io_fmt_up     = private unnamed_addr constant [8 x i8] c"\1B[%lldA\00", align 1
@.io_fmt_down   = private unnamed_addr constant [8 x i8] c"\1B[%lldB\00", align 1
@.io_fmt_right  = private unnamed_addr constant [8 x i8] c"\1B[%lldC\00", align 1
@.io_fmt_left   = private unnamed_addr constant [8 x i8] c"\1B[%lldD\00", align 1
@.io_seq_save   = private unnamed_addr constant [4 x i8] c"\1B[s\00", align 1
@.io_seq_rest   = private unnamed_addr constant [4 x i8] c"\1B[u\00", align 1
@.io_seq_hide   = private unnamed_addr constant [7 x i8] c"\1B[?25l\00", align 1
@.io_seq_show   = private unnamed_addr constant [7 x i8] c"\1B[?25h\00", align 1
@.io_seq_clear  = private unnamed_addr constant [8 x i8] c"\1B[2J\1B[H\00", align 1
@.io_seq_clrln  = private unnamed_addr constant [6 x i8] c"\1B[2K\0D\00", align 1
@.io_nl         = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.dt_type_name  = private unnamed_addr constant [5 x i8] c"Date\00", align 1
@.dt_fmt_iso    = private unnamed_addr constant [31 x i8] c"%04d-%02d-%02dT%02d:%02d:%02dZ\00", align 1
@.dt_fmt_date   = private unnamed_addr constant [15 x i8] c"%04d-%02d-%02d\00", align 1
@.dt_fmt_time   = private unnamed_addr constant [15 x i8] c"%02d:%02d:%02d\00", align 1
@.fmt_hex_lo    = private unnamed_addr constant [5 x i8] c"%llx\00", align 1
@.fmt_hex_hi    = private unnamed_addr constant [5 x i8] c"%llX\00", align 1
@.fmt_pad_int   = private unnamed_addr constant [7 x i8] c"%0*lld\00", align 1

; === Formatting helpers ===
define internal ptr @up_format_int_hex(i64 %v, i1 %upper) {
entry:
  %buf = alloca [32 x i8], align 1
  %fmt = select i1 %upper, ptr @.fmt_hex_hi, ptr @.fmt_hex_lo
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr %fmt, i64 %v)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %res
}

define internal ptr @up_format_int_pad(i64 %v, i64 %width) {
entry:
  %buf = alloca [64 x i8], align 1
  %w32 = trunc i64 %width to i32
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 64, ptr @.fmt_pad_int, i32 %w32, i64 %v)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %res
}

; Dynamic format("hello {}, val={}", [arg0, arg1]) replacing {} sequentially
define internal ptr @up_format_dynamic(ptr %fmt, i64 %args_h) {
entry:
  %pa = call ptr @up_deref(i64 %args_h, i32 2147483647, i32 0, i32 0)
  %dp = getelementptr %UpList, ptr %pa, i32 0, i32 0
  %lp = getelementptr %UpList, ptr %pa, i32 0, i32 1
  %data = load ptr, ptr %dp
  %argc = load i64, ptr %lp
  %flen = call i64 @up_str_len(ptr %fmt)
  %sb = call i64 @up_strbuf_new()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i_n, %latch ]
  %ai = phi i64 [ 0, %entry ], [ %ai_n, %latch ]
  %done = icmp uge i64 %i, %flen
  br i1 %done, label %finish, label %body
body:
  %cp = getelementptr i8, ptr %fmt, i64 %i
  %c = load i8, ptr %cp
  %is_lb = icmp eq i8 %c, 123
  br i1 %is_lb, label %chk_next, label %emit_ch
chk_next:
  %i1 = add i64 %i, 1
  %has_n = icmp ult i64 %i1, %flen
  br i1 %has_n, label %load_next, label %emit_ch
load_next:
  %np = getelementptr i8, ptr %fmt, i64 %i1
  %nc = load i8, ptr %np
  %is_rb = icmp eq i8 %nc, 125
  br i1 %is_rb, label %do_arg, label %emit_ch
do_arg:
  %has_arg = icmp ult i64 %ai, %argc
  br i1 %has_arg, label %put_arg, label %skip_arg
put_arg:
  %ap = getelementptr ptr, ptr %data, i64 %ai
  %as = load ptr, ptr %ap
  %sb1 = call i64 @up_strbuf_append(i64 %sb, ptr %as)
  %ai_inc = add i64 %ai, 1
  %i_skip = add i64 %i, 2
  br label %latch
skip_arg:
  %i_skip2 = add i64 %i, 2
  br label %latch
emit_ch:
  %sb2 = call i64 @up_strbuf_append_byte(i64 %sb, i8 %c)
  %i_inc = add i64 %i, 1
  br label %latch
latch:
  %i_n = phi i64 [ %i_skip, %put_arg ], [ %i_skip2, %skip_arg ], [ %i_inc, %emit_ch ]
  %ai_n = phi i64 [ %ai_inc, %put_arg ], [ %ai, %skip_arg ], [ %ai, %emit_ch ]
  br label %loop
finish:
  %out = call ptr @up_strbuf_str(i64 %sb)
  call void @up_down_handle(i64 %sb, i32 0, i32 0)
  ret ptr %out
}

; === Console / Stream / Terminal Cursor I/O ===
define internal void @up_io_print(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %w = call i64 @write(i32 1, ptr %s, i64 %n)
  ret void
}

define internal void @up_io_println(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %w1 = call i64 @write(i32 1, ptr %s, i64 %n)
  %w2 = call i64 @write(i32 1, ptr @.io_nl, i64 1)
  ret void
}

define internal void @up_io_eprint(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %w = call i64 @write(i32 2, ptr %s, i64 %n)
  ret void
}

define internal void @up_io_eprintln(ptr %s) {
entry:
  %n = call i64 @up_str_len(ptr %s)
  %w1 = call i64 @write(i32 2, ptr %s, i64 %n)
  %w2 = call i64 @write(i32 2, ptr @.io_nl, i64 1)
  ret void
}

define internal void @up_io_flush() {
entry:
  %rc = call i32 @fflush(ptr null)
  ret void
}

@up_stdin_buf = internal global [16384 x i8] zeroinitializer, align 16
@up_stdin_pos = internal global i64 0, align 8
@up_stdin_len = internal global i64 0, align 8

define internal i64 @up_io_read_byte() inlinehint {
entry:
  %pos = load i64, ptr @up_stdin_pos
  %len = load i64, ptr @up_stdin_len
  %avail = icmp ult i64 %pos, %len
  br i1 %avail, label %fast, label %refill
fast:
  %p = getelementptr [16384 x i8], ptr @up_stdin_buf, i64 0, i64 %pos
  %b = load i8, ptr %p
  %pos1 = add i64 %pos, 1
  store i64 %pos1, ptr @up_stdin_pos
  %r = zext i8 %b to i64
  ret i64 %r
refill:
  %n = call i64 @read(i32 0, ptr @up_stdin_buf, i64 16384)
  %ok = icmp sgt i64 %n, 0
  br i1 %ok, label %got, label %eof
got:
  store i64 1, ptr @up_stdin_pos
  store i64 %n, ptr @up_stdin_len
  %b0 = load i8, ptr @up_stdin_buf
  %r0 = zext i8 %b0 to i64
  ret i64 %r0
eof:
  store i64 0, ptr @up_stdin_pos
  store i64 0, ptr @up_stdin_len
  ret i64 -1
}

define internal ptr @up_io_read_line() {
entry:
  %stk = alloca [256 x i8], align 16
  br label %loop
loop:
  %buf = phi ptr [ %stk, %entry ], [ %buf_n, %append_done ], [ %buf, %chk_cr ]
  %cap = phi i64 [ 256, %entry ], [ %cap_n, %append_done ], [ %cap, %chk_cr ]
  %out_len = phi i64 [ 0, %entry ], [ %out_len_n, %append_done ], [ %out_len, %chk_cr ]
  %is_heap = phi i1 [ false, %entry ], [ %is_heap_n, %append_done ], [ %is_heap, %chk_cr ]
  %c = call i64 @up_io_read_byte()
  %is_eof = icmp slt i64 %c, 0
  br i1 %is_eof, label %done, label %got
got:
  %is_nl = icmp eq i64 %c, 10
  br i1 %is_nl, label %done, label %chk_cr
chk_cr:
  %is_cr = icmp eq i64 %c, 13
  br i1 %is_cr, label %loop, label %need_chk
need_chk:
  %need = icmp uge i64 %out_len, %cap
  br i1 %need, label %grow, label %store_b
grow:
  %ncap = shl i64 %cap, 1
  br i1 %is_heap, label %grow_realloc, label %grow_malloc
grow_malloc:
  %m0 = call ptr @malloc(i64 %ncap)
  %mok0 = icmp ne ptr %m0, null
  br i1 %mok0, label %grow_m_ok, label %oom
grow_m_ok:
  %cp0 = call ptr @memcpy(ptr %m0, ptr %buf, i64 %out_len)
  br label %store_b
grow_realloc:
  %m1 = call ptr @realloc(ptr %buf, i64 %ncap)
  %mok1 = icmp ne ptr %m1, null
  br i1 %mok1, label %store_b, label %oom
oom:
  call void @up_oom()
  unreachable
store_b:
  %buf_n = phi ptr [ %buf, %need_chk ], [ %m0, %grow_m_ok ], [ %m1, %grow_realloc ]
  %cap_n = phi i64 [ %cap, %need_chk ], [ %ncap, %grow_m_ok ], [ %ncap, %grow_realloc ]
  %is_heap_n = phi i1 [ %is_heap, %need_chk ], [ true, %grow_m_ok ], [ true, %grow_realloc ]
  %b8 = trunc i64 %c to i8
  %dp = getelementptr i8, ptr %buf_n, i64 %out_len
  store i8 %b8, ptr %dp
  %out_len_n = add i64 %out_len, 1
  br label %append_done
append_done:
  br label %loop
done:
  %is0 = icmp eq i64 %out_len, 0
  br i1 %is0, label %ret_empty, label %alloc_res
ret_empty:
  br i1 %is_heap, label %free_emp, label %ret_emp_go
free_emp:
  call void @free(ptr %buf)
  br label %ret_emp_go
ret_emp_go:
  ret ptr @.rt_str_empty
alloc_res:
  %res_sz = add i64 %out_len, 1
  %res = call ptr @malloc(i64 %res_sz)
  %rok = icmp ne ptr %res, null
  br i1 %rok, label %res_ok, label %oom
res_ok:
  %cp1 = call ptr @memcpy(ptr %res, ptr %buf, i64 %out_len)
  %zp = getelementptr i8, ptr %res, i64 %out_len
  store i8 0, ptr %zp
  br i1 %is_heap, label %free_tmp, label %reg_res
free_tmp:
  call void @free(ptr %buf)
  br label %reg_res
reg_res:
  %cur_sc = load i32, ptr @up_g_scope_top
  call void @up_scope_add_str(i32 %cur_sc, ptr %res)
  ret ptr %res
}

define internal ptr @up_io_input(ptr %prompt) {
entry:
  call void @up_io_print(ptr %prompt)
  call void @up_io_flush()
  %line = call ptr @up_io_read_line()
  ret ptr %line
}

define internal ptr @up_io_read_all() {
entry:
  %sb = call i64 @up_strbuf_new()
  br label %loop
loop:
  %c = call i64 @up_io_read_byte()
  %eof = icmp slt i64 %c, 0
  br i1 %eof, label %done, label %body
body:
  %b = trunc i64 %c to i8
  %s1 = call i64 @up_strbuf_append_byte(i64 %sb, i8 %b)
  br label %loop
done:
  %res = call ptr @up_strbuf_str(i64 %sb)
  call void @up_down_handle(i64 %sb, i32 0, i32 0)
  ret ptr %res
}

define internal void @up_io_cursor_move(i64 %row, i64 %col) {
entry:
  %buf = alloca [48 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 48, ptr @.io_fmt_move, i64 %row, i64 %col)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 1, ptr %buf, i64 %n64)
  ret void
}

define internal void @up_io_cursor_up(i64 %cnt) {
entry:
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.io_fmt_up, i64 %cnt)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 1, ptr %buf, i64 %n64)
  ret void
}

define internal void @up_io_cursor_down(i64 %cnt) {
entry:
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.io_fmt_down, i64 %cnt)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 1, ptr %buf, i64 %n64)
  ret void
}

define internal void @up_io_cursor_right(i64 %cnt) {
entry:
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.io_fmt_right, i64 %cnt)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 1, ptr %buf, i64 %n64)
  ret void
}

define internal void @up_io_cursor_left(i64 %cnt) {
entry:
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.io_fmt_left, i64 %cnt)
  %n64 = sext i32 %n to i64
  %w = call i64 @write(i32 1, ptr %buf, i64 %n64)
  ret void
}

define internal void @up_io_cursor_save() {
entry:
  %w = call i64 @write(i32 1, ptr @.io_seq_save, i64 3)
  ret void
}

define internal void @up_io_cursor_restore() {
entry:
  %w = call i64 @write(i32 1, ptr @.io_seq_rest, i64 3)
  ret void
}

define internal void @up_io_cursor_hide() {
entry:
  %w = call i64 @write(i32 1, ptr @.io_seq_hide, i64 6)
  ret void
}

define internal void @up_io_cursor_show() {
entry:
  %w = call i64 @write(i32 1, ptr @.io_seq_show, i64 6)
  ret void
}

define internal void @up_io_clear() {
entry:
  call void @up_stdout_flush()
  %w = call i64 @write(i32 1, ptr @.io_seq_clear, i64 7)
  ret void
}

define internal void @up_io_clear_line() {
entry:
  call void @up_stdout_flush()
  %w = call i64 @write(i32 1, ptr @.io_seq_clrln, i64 5)
  ret void
}

define internal i1 @up_io_is_tty() nounwind {
entry:
  %r = call i32 @isatty(i32 1)
  %ok = icmp ne i32 %r, 0
  ret i1 %ok
}

define internal i64 @up_io_term_width() nounwind {
entry:
  %ws = alloca %UpWinSize, align 2
  store %UpWinSize zeroinitializer, ptr %ws
  ; TIOCGWINSZ = 0x5413 (21523) on Linux x86_64/arm64
  %rc = call i32 (i32, i64, ...) @ioctl(i32 1, i64 21523, ptr %ws)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %got, label %def
got:
  %cp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 1
  %c = load i16, ptr %cp
  %c64 = zext i16 %c to i64
  %gt0 = icmp ugt i64 %c64, 0
  %r = select i1 %gt0, i64 %c64, i64 80
  ret i64 %r
def:
  ret i64 80
}

define internal i64 @up_io_term_height() nounwind {
entry:
  %ws = alloca %UpWinSize, align 2
  store %UpWinSize zeroinitializer, ptr %ws
  %rc = call i32 (i32, i64, ...) @ioctl(i32 1, i64 21523, ptr %ws)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %got, label %def
got:
  %rp = getelementptr %UpWinSize, ptr %ws, i32 0, i32 0
  %r16 = load i16, ptr %rp
  %r64 = zext i16 %r16 to i64
  %gt0 = icmp ugt i64 %r64, 0
  %r = select i1 %gt0, i64 %r64, i64 24
  ret i64 %r
def:
  ret i64 24
}

; === File cursor extras ===
define internal i64 @up_file_tell(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %b
  %pos = call i64 @lseek(i32 %fd, i64 0, i32 1)
  ret i64 %pos
}

define internal i64 @up_file_seek_cur(i64 %h, i64 %delta) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %b
  %pos = call i64 @lseek(i32 %fd, i64 %delta, i32 1)
  ret i64 %h
}

define internal i64 @up_file_seek_end(i64 %h, i64 %delta) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %b
  %pos = call i64 @lseek(i32 %fd, i64 %delta, i32 2)
  ret i64 %h
}

define internal i64 @up_file_flush(i64 %h) {
entry:
  %b = call ptr @up_deref(i64 %h, i32 2147483640, i32 0, i32 0)
  %fd = load i32, ptr %b
  %rc = call i32 @fsync(i32 %fd)
  ret i64 %h
}

; === Time module ===
define internal i64 @up_time_now_ns() nounwind {
entry:
  %ts = alloca %UpTimespec, align 8
  %rc = call i32 @clock_gettime(i32 1, ptr %ts)
  %sp = getelementptr %UpTimespec, ptr %ts, i32 0, i32 0
  %np = getelementptr %UpTimespec, ptr %ts, i32 0, i32 1
  %sec = load i64, ptr %sp
  %nsec = load i64, ptr %np
  %s_ns = mul i64 %sec, 1000000000
  %tot = add i64 %s_ns, %nsec
  ret i64 %tot
}

define internal i64 @up_time_now_us() nounwind {
entry:
  %ts = alloca %UpTimespec, align 8
  %rc = call i32 @clock_gettime(i32 0, ptr %ts)
  %sp = getelementptr %UpTimespec, ptr %ts, i32 0, i32 0
  %np = getelementptr %UpTimespec, ptr %ts, i32 0, i32 1
  %sec = load i64, ptr %sp
  %nsec = load i64, ptr %np
  %s_us = mul i64 %sec, 1000000
  %n_us = sdiv i64 %nsec, 1000
  %tot = add i64 %s_us, %n_us
  ret i64 %tot
}

define internal i64 @up_time_now_ms() nounwind {
entry:
  %us = call i64 @up_time_now_us()
  %ms = sdiv i64 %us, 1000
  ret i64 %ms
}

define internal i64 @up_time_now_sec() nounwind {
entry:
  %s = call i64 @time(ptr null)
  ret i64 %s
}

define internal i64 @up_time_since_ms(i64 %start_ms) nounwind {
entry:
  %now = call i64 @up_time_now_ms()
  %d = sub i64 %now, %start_ms
  ret i64 %d
}

define internal i64 @up_time_since_ns(i64 %start_ns) nounwind {
entry:
  %now = call i64 @up_time_now_ns()
  %d = sub i64 %now, %start_ns
  ret i64 %d
}

define internal void @up_time_sleep_ns(i64 %ns) nounwind {
entry:
  %le0 = icmp sle i64 %ns, 0
  br i1 %le0, label %done, label %do_sleep
do_sleep:
  %ts = alloca %UpTimespec, align 8
  %sec = sdiv i64 %ns, 1000000000
  %rem = srem i64 %ns, 1000000000
  %sp = getelementptr %UpTimespec, ptr %ts, i32 0, i32 0
  %np = getelementptr %UpTimespec, ptr %ts, i32 0, i32 1
  store i64 %sec, ptr %sp
  store i64 %rem, ptr %np
  %rc = call i32 @nanosleep(ptr %ts, ptr null)
  br label %done
done:
  ret void
}

define internal void @up_time_sleep_ms(i64 %ms) nounwind {
entry:
  %ns = mul i64 %ms, 1000000
  call void @up_time_sleep_ns(i64 %ns)
  ret void
}

define internal void @up_time_sleep_us(i64 %us) nounwind {
entry:
  %ns = mul i64 %us, 1000
  call void @up_time_sleep_ns(i64 %ns)
  ret void
}

define internal void @up_time_sleep_sec(double %sec) nounwind {
entry:
  %ns_f = fmul double %sec, 1000000000.0
  %ns = fptosi double %ns_f to i64
  call void @up_time_sleep_ns(i64 %ns)
  ret void
}

; === Date module ===
define internal i64 @up_date_from_tm(i64 %unix_sec, ptr %tm) {
entry:
  %sc = call i32 @up_scope_current()
  %sz_p = getelementptr %UpDateBox, ptr null, i32 1
  %sz = ptrtoint ptr %sz_p to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483621, ptr @.dt_type_name, i64 %sz, ptr null, ptr null, i32 0, i32 0)
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %tm_sec_p  = getelementptr i32, ptr %tm, i64 0
  %tm_min_p  = getelementptr i32, ptr %tm, i64 1
  %tm_hour_p = getelementptr i32, ptr %tm, i64 2
  %tm_mday_p = getelementptr i32, ptr %tm, i64 3
  %tm_mon_p  = getelementptr i32, ptr %tm, i64 4
  %tm_yr_p   = getelementptr i32, ptr %tm, i64 5
  %tm_wday_p = getelementptr i32, ptr %tm, i64 6
  %sec  = load i32, ptr %tm_sec_p
  %min  = load i32, ptr %tm_min_p
  %hour = load i32, ptr %tm_hour_p
  %mday = load i32, ptr %tm_mday_p
  %mon0 = load i32, ptr %tm_mon_p
  %yr0  = load i32, ptr %tm_yr_p
  %wday = load i32, ptr %tm_wday_p
  %mon  = add i32 %mon0, 1
  %yr   = add i32 %yr0, 1900
  %p0 = getelementptr %UpDateBox, ptr %d, i32 0, i32 0
  %p1 = getelementptr %UpDateBox, ptr %d, i32 0, i32 1
  %p2 = getelementptr %UpDateBox, ptr %d, i32 0, i32 2
  %p3 = getelementptr %UpDateBox, ptr %d, i32 0, i32 3
  %p4 = getelementptr %UpDateBox, ptr %d, i32 0, i32 4
  %p5 = getelementptr %UpDateBox, ptr %d, i32 0, i32 5
  %p6 = getelementptr %UpDateBox, ptr %d, i32 0, i32 6
  %p7 = getelementptr %UpDateBox, ptr %d, i32 0, i32 7
  store i64 %unix_sec, ptr %p0
  store i32 %yr, ptr %p1
  store i32 %mon, ptr %p2
  store i32 %mday, ptr %p3
  store i32 %hour, ptr %p4
  store i32 %min, ptr %p5
  store i32 %sec, ptr %p6
  store i32 %wday, ptr %p7
  ret i64 %h
}

define internal i64 @up_date_from_unix(i64 %unix_sec) {
entry:
  %sec_a = alloca i64, align 8
  store i64 %unix_sec, ptr %sec_a
  %tm = alloca [16 x i64], align 8
  store [16 x i64] zeroinitializer, ptr %tm
  %r = call ptr @gmtime_r(ptr %sec_a, ptr %tm)
  %h = call i64 @up_date_from_tm(i64 %unix_sec, ptr %tm)
  ret i64 %h
}

define internal i64 @up_date_utc() {
entry:
  %now = call i64 @time(ptr null)
  %h = call i64 @up_date_from_unix(i64 %now)
  ret i64 %h
}

define internal i64 @up_date_now() {
entry:
  %now = call i64 @time(ptr null)
  %sec_a = alloca i64, align 8
  store i64 %now, ptr %sec_a
  %tm = alloca [16 x i64], align 8
  store [16 x i64] zeroinitializer, ptr %tm
  %r = call ptr @localtime_r(ptr %sec_a, ptr %tm)
  %h = call i64 @up_date_from_tm(i64 %now, ptr %tm)
  ret i64 %h
}

define internal i64 @up_date_of(i64 %yr, i64 %mon, i64 %day, i64 %hr, i64 %min, i64 %sec) {
entry:
  %tm = alloca [16 x i64], align 8
  store [16 x i64] zeroinitializer, ptr %tm
  %s32 = trunc i64 %sec to i32
  %mi32 = trunc i64 %min to i32
  %h32 = trunc i64 %hr to i32
  %d32 = trunc i64 %day to i32
  %mo0 = sub i64 %mon, 1
  %mo32 = trunc i64 %mo0 to i32
  %yr0 = sub i64 %yr, 1900
  %y32 = trunc i64 %yr0 to i32
  %p0 = getelementptr i32, ptr %tm, i64 0
  %p1 = getelementptr i32, ptr %tm, i64 1
  %p2 = getelementptr i32, ptr %tm, i64 2
  %p3 = getelementptr i32, ptr %tm, i64 3
  %p4 = getelementptr i32, ptr %tm, i64 4
  %p5 = getelementptr i32, ptr %tm, i64 5
  store i32 %s32, ptr %p0
  store i32 %mi32, ptr %p1
  store i32 %h32, ptr %p2
  store i32 %d32, ptr %p3
  store i32 %mo32, ptr %p4
  store i32 %y32, ptr %p5
  %unix = call i64 @timegm(ptr %tm)
  %h = call i64 @up_date_from_unix(i64 %unix)
  ret i64 %h
}

define internal i64 @up_date_unix(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 0
  %v = load i64, ptr %p
  ret i64 %v
}

define internal i64 @up_date_year(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 1
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_month(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 2
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_day(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 3
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_hour(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 4
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_minute(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 5
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_second(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 6
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal i64 @up_date_weekday(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p = getelementptr %UpDateBox, ptr %d, i32 0, i32 7
  %v = load i32, ptr %p
  %r = sext i32 %v to i64
  ret i64 %r
}

define internal ptr @up_date_iso(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p1 = getelementptr %UpDateBox, ptr %d, i32 0, i32 1
  %p2 = getelementptr %UpDateBox, ptr %d, i32 0, i32 2
  %p3 = getelementptr %UpDateBox, ptr %d, i32 0, i32 3
  %p4 = getelementptr %UpDateBox, ptr %d, i32 0, i32 4
  %p5 = getelementptr %UpDateBox, ptr %d, i32 0, i32 5
  %p6 = getelementptr %UpDateBox, ptr %d, i32 0, i32 6
  %v1 = load i32, ptr %p1
  %v2 = load i32, ptr %p2
  %v3 = load i32, ptr %p3
  %v4 = load i32, ptr %p4
  %v5 = load i32, ptr %p5
  %v6 = load i32, ptr %p6
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.dt_fmt_iso, i32 %v1, i32 %v2, i32 %v3, i32 %v4, i32 %v5, i32 %v6)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %res
}

define internal ptr @up_date_format_date(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p1 = getelementptr %UpDateBox, ptr %d, i32 0, i32 1
  %p2 = getelementptr %UpDateBox, ptr %d, i32 0, i32 2
  %p3 = getelementptr %UpDateBox, ptr %d, i32 0, i32 3
  %v1 = load i32, ptr %p1
  %v2 = load i32, ptr %p2
  %v3 = load i32, ptr %p3
  %buf = alloca [16 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 16, ptr @.dt_fmt_date, i32 %v1, i32 %v2, i32 %v3)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %res
}

define internal ptr @up_date_format_time(i64 %h) {
entry:
  %d = call ptr @up_deref(i64 %h, i32 2147483621, i32 0, i32 0)
  %p4 = getelementptr %UpDateBox, ptr %d, i32 0, i32 4
  %p5 = getelementptr %UpDateBox, ptr %d, i32 0, i32 5
  %p6 = getelementptr %UpDateBox, ptr %d, i32 0, i32 6
  %v4 = load i32, ptr %p4
  %v5 = load i32, ptr %p5
  %v6 = load i32, ptr %p6
  %buf = alloca [16 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 16, ptr @.dt_fmt_time, i32 %v4, i32 %v5, i32 %v6)
  %n64 = sext i32 %n to i64
  %res = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %res
}

define internal i64 @up_date_add_seconds(i64 %h, i64 %sec) {
entry:
  %u = call i64 @up_date_unix(i64 %h)
  %nu = add i64 %u, %sec
  %res = call i64 @up_date_from_unix(i64 %nu)
  ret i64 %res
}

define internal i64 @up_date_add_days(i64 %h, i64 %days) {
entry:
  %sec = mul i64 %days, 86400
  %res = call i64 @up_date_add_seconds(i64 %h, i64 %sec)
  ret i64 %res
}

define internal i64 @up_date_diff_seconds(i64 %ha, i64 %hb) {
entry:
  %ua = call i64 @up_date_unix(i64 %ha)
  %ub = call i64 @up_date_unix(i64 %hb)
  %d = sub i64 %ua, %ub
  ret i64 %d
}

; === Zero-leak structured exception stack (try / catch / finally / throw) ===
define internal ptr @up_try_push() {
entry:
  %d = load i32, ptr @up_g_try_depth
  %d64 = zext i32 %d to i64
  %fr = getelementptr [64 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %d64
  %sc_top = load i32, ptr @up_g_scope_top
  %fr_dep = load i32, ptr @up_g_frame_depth
  %p1 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 1
  %p2 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 2
  store i32 %sc_top, ptr %p1
  store i32 %fr_dep, ptr %p2
  %d2 = add i32 %d, 1
  store i32 %d2, ptr @up_g_try_depth
  %jb = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 0
  ret ptr %jb
}

define internal void @up_try_pop() nounwind {
entry:
  %d = load i32, ptr @up_g_try_depth
  %gt0 = icmp ugt i32 %d, 0
  %d2 = sub i32 %d, 1
  %nd = select i1 %gt0, i32 %d2, i32 0
  store i32 %nd, ptr @up_g_try_depth
  ret void
}

define internal void @up_throw_code_msg(i64 %code, ptr %msg, i32 %line, i32 %col) noreturn {
entry:
  %d = load i32, ptr @up_g_try_depth
  %has_try = icmp ugt i32 %d, 0
  br i1 %has_try, label %unwind, label %delegate_flow
delegate_flow:
  call void @up_flow_fail_throw(ptr %msg, i32 %line, i32 %col)
  unreachable
unwind:
  ; Copy message onto heap before unwinding nested scopes
  %ml = call i64 @up_str_len(ptr %msg)
  %ml1 = add i64 %ml, 1
  %dup = call ptr @malloc(i64 %ml1)
  %mc = call ptr @memcpy(ptr %dup, ptr %msg, i64 %ml1)
  store i64 %code, ptr @up_g_exc_code
  store ptr %dup, ptr @up_g_exc_msg
  %top_i = sub i32 %d, 1
  store i32 %top_i, ptr @up_g_try_depth
  %t64 = zext i32 %top_i to i64
  %fr = getelementptr [64 x %UpTryFrame], ptr @up_g_try_stack, i64 0, i64 %t64
  %p1 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 1
  %p2 = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 2
  %target_sc = load i32, ptr %p1
  %target_fd = load i32, ptr %p2
  store i32 %target_fd, ptr @up_g_frame_depth
  br label %sc_loop
sc_loop:
  %cur_sc = load i32, ptr @up_g_scope_top
  %need = icmp ugt i32 %cur_sc, %target_sc
  br i1 %need, label %sc_exit, label %do_jmp
sc_exit:
  call void @up_scope_exit(i32 %cur_sc)
  br label %sc_loop
do_jmp:
  %jb = getelementptr %UpTryFrame, ptr %fr, i32 0, i32 0
  call void @_longjmp(ptr %jb, i32 1)
  unreachable
}

define internal void @up_throw_error(i64 %err_h, i32 %line, i32 %col) noreturn {
entry:
  %code = call i64 @up_err_code(i64 %err_h)
  %msg = call ptr @up_err_msg(i64 %err_h)
  call void @up_throw_code_msg(i64 %code, ptr %msg, i32 %line, i32 %col)
  unreachable
}

define internal i64 @up_exc_take_error() {
entry:
  %code = load i64, ptr @up_g_exc_code
  %msg = load ptr, ptr @up_g_exc_msg
  store ptr null, ptr @up_g_exc_msg
  %is_null = icmp eq ptr %msg, null
  %use_msg = select i1 %is_null, ptr @.rt_str_empty, ptr %msg
  %eh = call i64 @up_err_new(i64 %code, ptr %use_msg)
  br i1 %is_null, label %ret, label %free_m
free_m:
  call void @free(ptr %msg)
  br label %ret
ret:
  ret i64 %eh
}

define internal void @up_exc_rethrow(i32 %line, i32 %col) noreturn {
entry:
  %code = load i64, ptr @up_g_exc_code
  %msg = load ptr, ptr @up_g_exc_msg
  store ptr null, ptr @up_g_exc_msg
  %is_null = icmp eq ptr %msg, null
  %use_msg = select i1 %is_null, ptr @.rt_str_empty, ptr %msg
  call void @up_throw_code_msg(i64 %code, ptr %use_msg, i32 %line, i32 %col)
  unreachable
}
`
