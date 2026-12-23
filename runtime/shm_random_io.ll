declare i32 @ftruncate(i32, i64)
declare i32 @tcgetattr(i32, ptr)
declare i32 @tcsetattr(i32, i32, ptr)
declare i32 @tcflush(i32, i32)
; @poll declared in core_runtime.ll for standalone net/tcp pruning
declare float @llvm.pow.f32(float, float)
declare float @llvm.floor.f32(float)

@.fmt_u64_pr    = private unnamed_addr constant [5 x i8] c"%llu\00", align 1
@.shm_prefix    = private unnamed_addr constant [12 x i8] c"/dev/shm/%s\00", align 1
@.shm_type_name = private unnamed_addr constant [10 x i8] c"SharedMem\00", align 1
@.rand_urandom  = private unnamed_addr constant [13 x i8] c"/dev/urandom\00", align 1
@.io_fmt_fg     = private unnamed_addr constant [13 x i8] c"\1B[38;5;%lldm\00", align 1
@.io_fmt_bg     = private unnamed_addr constant [13 x i8] c"\1B[48;5;%lldm\00", align 1
@.io_seq_reset  = private unnamed_addr constant [5 x i8] c"\1B[0m\00", align 1
@.err_nm_err    = private unnamed_addr constant [6 x i8] c"Error\00", align 1
@.err_nm_nf     = private unnamed_addr constant [14 x i8] c"NotFoundError\00", align 1
@.err_nm_io     = private unnamed_addr constant [8 x i8] c"IoError\00", align 1
@.err_nm_auth   = private unnamed_addr constant [10 x i8] c"AuthError\00", align 1
@.err_nm_to     = private unnamed_addr constant [13 x i8] c"TimeoutError\00", align 1
@.err_nm_div0   = private unnamed_addr constant [18 x i8] c"DivideByZeroError\00", align 1
@.err_nm_parse  = private unnamed_addr constant [11 x i8] c"ParseError\00", align 1

; === Unsigned 64-bit print & str ===
define internal void @up_print_u64(i64 %v) {
entry:
  call i32 (ptr, ...) @printf(ptr @.fmt_u64_pr, i64 %v)
  ret void
}

define internal ptr @up_str_from_u64(i64 %v) {
entry:
  %buf = alloca [32 x i8], align 1
  %n = call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 32, ptr @.fmt_u64_pr, i64 %v)
  %n64 = sext i32 %n to i64
  %s = call ptr @up_str_copy_scope(ptr %buf, i64 %n64)
  ret ptr %s
}

; === Exception save/restore/clear/filter helpers for out & when_error ===
define internal void @up_exc_save(ptr %out_code, ptr %out_msg) {
entry:
  %c = load i64, ptr @up_g_exc_code
  %m = load ptr, ptr @up_g_exc_msg
  store i64 %c, ptr %out_code
  store ptr %m, ptr %out_msg
  store i64 0, ptr @up_g_exc_code
  store ptr null, ptr @up_g_exc_msg
  ret void
}

define internal void @up_exc_restore(i64 %saved_code, ptr %saved_msg) {
entry:
  %has_m = icmp ne ptr %saved_msg, null
  %has_c = icmp ne i64 %saved_code, 0
  %has_saved = or i1 %has_m, %has_c
  br i1 %has_saved, label %restore, label %keep
restore:
  %cur_m = load ptr, ptr @up_g_exc_msg
  %cur_nn = icmp ne ptr %cur_m, null
  br i1 %cur_nn, label %free_cur, label %do_store
free_cur:
  call void @free(ptr %cur_m)
  br label %do_store
do_store:
  store i64 %saved_code, ptr @up_g_exc_code
  store ptr %saved_msg, ptr @up_g_exc_msg
  ret void
keep:
  ret void
}

define internal void @up_exc_clear() {
entry:
  %m = load ptr, ptr @up_g_exc_msg
  store i64 0, ptr @up_g_exc_code
  store ptr null, ptr @up_g_exc_msg
  %nn = icmp ne ptr %m, null
  br i1 %nn, label %do_free, label %done
do_free:
  call void @free(ptr %m)
  br label %done
done:
  ret void
}

define internal i1 @up_exc_matches_name(ptr %filter) {
entry:
  %f0 = load i8, ptr %filter
  %is_empty = icmp eq i8 %f0, 0
  br i1 %is_empty, label %yes, label %chk_err
chk_err:
  %ce = call i32 @strcmp(ptr %filter, ptr @.err_nm_err)
  %is_err = icmp eq i32 %ce, 0
  br i1 %is_err, label %yes, label %chk_sub
chk_sub:
  %msg = load ptr, ptr @up_g_exc_msg
  %has_msg = icmp ne ptr %msg, null
  br i1 %has_msg, label %do_strstr, label %chk_codes
do_strstr:
  %hit = call ptr @strstr(ptr %msg, ptr %filter)
  %found = icmp ne ptr %hit, null
  br i1 %found, label %yes, label %chk_codes
chk_codes:
  %code = load i64, ptr @up_g_exc_code
  %c_nf = call i32 @strcmp(ptr %filter, ptr @.err_nm_nf)
  %is_nf = icmp eq i32 %c_nf, 0
  %code_404 = icmp eq i64 %code, 404
  %m_nf = and i1 %is_nf, %code_404
  br i1 %m_nf, label %yes, label %chk_auth
chk_auth:
  %c_au = call i32 @strcmp(ptr %filter, ptr @.err_nm_auth)
  %is_au = icmp eq i32 %c_au, 0
  %code_401 = icmp eq i64 %code, 401
  %code_403 = icmp eq i64 %code, 403
  %code_au = or i1 %code_401, %code_403
  %m_au = and i1 %is_au, %code_au
  br i1 %m_au, label %yes, label %chk_to
chk_to:
  %c_to = call i32 @strcmp(ptr %filter, ptr @.err_nm_to)
  %is_to = icmp eq i32 %c_to, 0
  %code_408 = icmp eq i64 %code, 408
  %code_504 = icmp eq i64 %code, 504
  %code_to = or i1 %code_408, %code_504
  %m_to = and i1 %is_to, %code_to
  br i1 %m_to, label %yes, label %chk_io
chk_io:
  %c_io = call i32 @strcmp(ptr %filter, ptr @.err_nm_io)
  %is_io = icmp eq i32 %c_io, 0
  %code_500 = icmp eq i64 %code, 500
  %code_2 = icmp eq i64 %code, 2
  %code_13 = icmp eq i64 %code, 13
  %cio1 = or i1 %code_500, %code_2
  %cio2 = or i1 %cio1, %code_13
  %m_io = and i1 %is_io, %cio2
  br i1 %m_io, label %yes, label %no
yes:
  ret i1 true
no:
  ret i1 false
}

; === random package (xoshiro256** PRNG + SplitMix64) ===
@up_rng_s0   = internal thread_local global i64 0, align 8
@up_rng_s1   = internal thread_local global i64 0, align 8
@up_rng_s2   = internal thread_local global i64 0, align 8
@up_rng_s3   = internal thread_local global i64 0, align 8
@up_rng_init = internal thread_local global i1 false, align 1

define internal i64 @up_splitmix64(ptr %state_ptr) {
entry:
  %s0 = load i64, ptr %state_ptr
  %s1 = add i64 %s0, -7046029254386353131
  store i64 %s1, ptr %state_ptr
  %z1 = lshr i64 %s1, 30
  %z2 = xor i64 %s1, %z1
  %z3 = mul i64 %z2, -4658895280553007687
  %z4 = lshr i64 %z3, 27
  %z5 = xor i64 %z3, %z4
  %z6 = mul i64 %z5, -7723592293110705685
  %z7 = lshr i64 %z6, 31
  %z8 = xor i64 %z6, %z7
  ret i64 %z8
}

define internal void @up_rand_seed(i64 %seed) {
entry:
  %st = alloca i64, align 8
  store i64 %seed, ptr %st
  %a0 = call i64 @up_splitmix64(ptr %st)
  %a1 = call i64 @up_splitmix64(ptr %st)
  %a2 = call i64 @up_splitmix64(ptr %st)
  %a3 = call i64 @up_splitmix64(ptr %st)
  store i64 %a0, ptr @up_rng_s0
  store i64 %a1, ptr @up_rng_s1
  store i64 %a2, ptr @up_rng_s2
  store i64 %a3, ptr @up_rng_s3
  store i1 true, ptr @up_rng_init
  ret void
}

define internal void @up_rand_ensure_init() {
entry:
  %inited = load i1, ptr @up_rng_init
  br i1 %inited, label %done, label %do_init
do_init:
  %buf = alloca [4 x i64], align 8
  %fd = call i32 (ptr, i32, ...) @open(ptr @.rand_urandom, i32 0)
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %rd, label %seed_fb
rd:
  %nr = call i64 @read(i32 %fd, ptr %buf, i64 32)
  call i32 @close(i32 %fd)
  %got = icmp eq i64 %nr, 32
  br i1 %got, label %store_urand, label %seed_fb
store_urand:
  %p0 = getelementptr [4 x i64], ptr %buf, i64 0, i64 0
  %p1 = getelementptr [4 x i64], ptr %buf, i64 0, i64 1
  %p2 = getelementptr [4 x i64], ptr %buf, i64 0, i64 2
  %p3 = getelementptr [4 x i64], ptr %buf, i64 0, i64 3
  %v0 = load i64, ptr %p0
  %v1 = load i64, ptr %p1
  %v2 = load i64, ptr %p2
  %v3 = load i64, ptr %p3
  store i64 %v0, ptr @up_rng_s0
  store i64 %v1, ptr @up_rng_s1
  store i64 %v2, ptr @up_rng_s2
  store i64 %v3, ptr @up_rng_s3
  store i1 true, ptr @up_rng_init
  ret void
seed_fb:
  %t = call i64 @time(ptr null)
  %pid = call i32 @getpid()
  %p64 = sext i32 %pid to i64
  %mix = xor i64 %t, %p64
  call void @up_rand_seed(i64 %mix)
  ret void
done:
  ret void
}

define internal i64 @up_rand_u64() {
entry:
  call void @up_rand_ensure_init()
  %s0 = load i64, ptr @up_rng_s0
  %s1 = load i64, ptr @up_rng_s1
  %s2 = load i64, ptr @up_rng_s2
  %s3 = load i64, ptr @up_rng_s3
  %m5 = mul i64 %s1, 5
  %rot = call i64 @llvm.fshl.i64(i64 %m5, i64 %m5, i64 7)
  %res = mul i64 %rot, 9
  %t = shl i64 %s1, 17
  %ns2 = xor i64 %s2, %s0
  %ns3 = xor i64 %s3, %s1
  %ns1 = xor i64 %s1, %ns2
  %ns0 = xor i64 %s0, %ns3
  %ns2b = xor i64 %ns2, %t
  %ns3b = call i64 @llvm.fshl.i64(i64 %ns3, i64 %ns3, i64 45)
  store i64 %ns0, ptr @up_rng_s0
  store i64 %ns1, ptr @up_rng_s1
  store i64 %ns2b, ptr @up_rng_s2
  store i64 %ns3b, ptr @up_rng_s3
  ret i64 %res
}

define internal i64 @up_rand_int(i64 %lo, i64 %hi) {
entry:
  %bad = icmp sle i64 %hi, %lo
  br i1 %bad, label %ret_lo, label %gen
ret_lo:
  ret i64 %lo
gen:
  %diff = sub i64 %hi, %lo
  %span = add i64 %diff, 1
  %r = call i64 @up_rand_u64()
  %full_range = icmp eq i64 %span, 0
  br i1 %full_range, label %ret_full, label %mod_range
ret_full:
  ret i64 %r
mod_range:
  %rem = urem i64 %r, %span
  %out = add i64 %lo, %rem
  ret i64 %out
}

define internal double @up_rand_float() {
entry:
  %r = call i64 @up_rand_u64()
  %top53 = lshr i64 %r, 11
  %d = uitofp i64 %top53 to double
  %out = fmul double %d, 0x3CA0000000000000
  ret double %out
}

define internal double @up_rand_range_float(double %lo, double %hi) {
entry:
  %u = call double @up_rand_float()
  %span = fsub double %hi, %lo
  %off = fmul double %u, %span
  %out = fadd double %lo, %off
  ret double %out
}

define internal i1 @up_rand_bool() {
entry:
  %r = call i64 @up_rand_u64()
  %b = and i64 %r, 1
  %out = icmp ne i64 %b, 0
  ret i1 %out
}

define internal i64 @up_rand_bytes(i64 %n) {
entry:
  %h = call i64 @up_bytes_alloc(i64 %n)
  %i = alloca i64, align 8
  store i64 0, ptr %i
  br label %loop
loop:
  %ci = load i64, ptr %i
  %cond = icmp slt i64 %ci, %n
  br i1 %cond, label %body, label %done
body:
  %rv = call i64 @up_rand_u64()
  %b = and i64 %rv, 255
  call i64 @up_bytes_set(i64 %h, i64 %ci, i64 %b)
  %ni = add i64 %ci, 1
  store i64 %ni, ptr %i
  br label %loop
done:
  ret i64 %h
}

; === shm package & SharedMem (typeID 2147483615) ===
%UpShm = type { ptr, i64, i32 }

define internal void @up_shm_build_path(ptr %name, ptr %buf) {
entry:
  %is_null = icmp eq ptr %name, null
  br i1 %is_null, label %reject, label %chk_lead
chk_lead:
  %c0 = load i8, ptr %name
  %is_sl = icmp eq i8 %c0, 47
  %p1 = getelementptr i8, ptr %name, i64 1
  %clean = select i1 %is_sl, ptr %p1, ptr %name
  %fc = load i8, ptr %clean
  %empty = icmp eq i8 %fc, 0
  br i1 %empty, label %reject, label %scan
scan:
  %i = phi i64 [ 0, %chk_lead ], [ %ni, %next ]
  %prev_dot = phi i1 [ false, %chk_lead ], [ %is_dot, %next ]
  %too_long = icmp sge i64 %i, 200
  br i1 %too_long, label %reject, label %load_ch
load_ch:
  %cp = getelementptr i8, ptr %clean, i64 %i
  %ch = load i8, ptr %cp
  %is_end = icmp eq i8 %ch, 0
  br i1 %is_end, label %emit, label %chk_ch
chk_ch:
  %bad_sl = icmp eq i8 %ch, 47
  %bad_bs = icmp eq i8 %ch, 92
  %is_dot = icmp eq i8 %ch, 46
  %bad_dd = and i1 %prev_dot, %is_dot
  %b0 = or i1 %bad_sl, %bad_bs
  %bad = or i1 %b0, %bad_dd
  br i1 %bad, label %reject, label %next
next:
  %ni = add i64 %i, 1
  br label %scan
reject:
  store i8 0, ptr %buf
  ret void
emit:
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %buf, i64 256, ptr @.shm_prefix, ptr %clean)
  ret void
}

define internal void @up_shm_deinit(i64 %h) {
entry:
  %s = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %s, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %s, i32 0, i32 1
  %fp = getelementptr %UpShm, ptr %s, i32 0, i32 2
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %fd = load i32, ptr %fp
  %has_map = icmp ne ptr %base, null
  br i1 %has_map, label %do_unmap, label %chk_fd
do_unmap:
  call i32 @munmap(ptr %base, i64 %sz)
  store ptr null, ptr %bp
  br label %chk_fd
chk_fd:
  %has_fd = icmp sge i32 %fd, 0
  br i1 %has_fd, label %do_close, label %done
do_close:
  call i32 @close(i32 %fd)
  store i32 -1, ptr %fp
  br label %done
done:
  ret void
}

define internal void @up_shm_close(i64 %h) {
entry:
  call void @up_shm_deinit(i64 %h)
  ret void
}

define internal i64 @up_shm_create(ptr %name, i64 %size) {
entry:
  %path = alloca [256 x i8], align 1
  %small = icmp slt i64 %size, 8
  %sz = select i1 %small, i64 8, i64 %size
  call void @up_shm_build_path(ptr %name, ptr %path)
  %p0c = load i8, ptr %path
  %p_empty = icmp eq i8 %p0c, 0
  br i1 %p_empty, label %fail, label %do_open
do_open:
  ; O_RDWR|O_CREAT = 66, mode 0600 = 384
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 66, i32 384)
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %do_trunc, label %fail
do_trunc:
  %ftrc = call i32 @ftruncate(i32 %fd, i64 %sz)
  %ft_bad = icmp slt i32 %ftrc, 0
  br i1 %ft_bad, label %fail_close, label %do_map
fail_close:
  call i32 @close(i32 %fd)
  br label %fail
do_map:
  ; PROT_READ|PROT_WRITE = 3, MAP_SHARED = 1
  %base = call ptr @mmap(ptr null, i64 %sz, i32 3, i32 1, i32 %fd, i64 0)
  %bi = ptrtoint ptr %base to i64
  %bad = icmp eq i64 %bi, -1
  br i1 %bad, label %fail_close, label %map_ok
map_ok:
  %sc = call i32 @up_scope_current()
  %hszp = getelementptr %UpShm, ptr null, i32 1
  %hsz = ptrtoint ptr %hszp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483615, ptr @.shm_type_name, i64 %hsz, ptr @up_shm_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %fp = getelementptr %UpShm, ptr %box, i32 0, i32 2
  store ptr %base, ptr %bp
  store i64 %sz, ptr %sp
  store i32 %fd, ptr %fp
  ret i64 %h
fail:
  %sc2 = call i32 @up_scope_current()
  %hszp2 = getelementptr %UpShm, ptr null, i32 1
  %hsz2 = ptrtoint ptr %hszp2 to i64
  %h2 = call i64 @up_alloc(i32 %sc2, i32 2147483615, ptr @.shm_type_name, i64 %hsz2, ptr @up_shm_deinit, ptr null, i32 0, i32 0)
  %box2 = call ptr @up_deref(i64 %h2, i32 2147483615, i32 0, i32 0)
  %bp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 0
  %sp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 1
  %fp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 2
  store ptr null, ptr %bp2
  store i64 0, ptr %sp2
  store i32 -1, ptr %fp2
  ret i64 %h2
}

define internal i64 @up_shm_open(ptr %name, i64 %size) {
entry:
  %path = alloca [256 x i8], align 1
  %small = icmp slt i64 %size, 8
  %sz = select i1 %small, i64 8, i64 %size
  call void @up_shm_build_path(ptr %name, ptr %path)
  %p0c = load i8, ptr %path
  %p_empty = icmp eq i8 %p0c, 0
  br i1 %p_empty, label %fail, label %do_open
do_open:
  ; O_RDWR = 2
  %fd = call i32 (ptr, i32, ...) @open(ptr %path, i32 2)
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %chk_fsize, label %fail
chk_fsize:
  %fsz = call i64 @lseek(i32 %fd, i64 0, i32 2)
  %fsz_ok = icmp sge i64 %fsz, %sz
  br i1 %fsz_ok, label %do_map, label %fail_close
fail_close:
  %cl_f = call i32 @close(i32 %fd)
  br label %fail
do_map:
  %base = call ptr @mmap(ptr null, i64 %sz, i32 3, i32 1, i32 %fd, i64 0)
  %bi = ptrtoint ptr %base to i64
  %bad = icmp eq i64 %bi, -1
  br i1 %bad, label %fail_close, label %map_ok
map_ok:
  %sc = call i32 @up_scope_current()
  %hszp = getelementptr %UpShm, ptr null, i32 1
  %hsz = ptrtoint ptr %hszp to i64
  %h = call i64 @up_alloc(i32 %sc, i32 2147483615, ptr @.shm_type_name, i64 %hsz, ptr @up_shm_deinit, ptr null, i32 0, i32 0)
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %fp = getelementptr %UpShm, ptr %box, i32 0, i32 2
  store ptr %base, ptr %bp
  store i64 %sz, ptr %sp
  store i32 %fd, ptr %fp
  ret i64 %h
fail:
  %sc2 = call i32 @up_scope_current()
  %hszp2 = getelementptr %UpShm, ptr null, i32 1
  %hsz2 = ptrtoint ptr %hszp2 to i64
  %h2 = call i64 @up_alloc(i32 %sc2, i32 2147483615, ptr @.shm_type_name, i64 %hsz2, ptr @up_shm_deinit, ptr null, i32 0, i32 0)
  %box2 = call ptr @up_deref(i64 %h2, i32 2147483615, i32 0, i32 0)
  %bp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 0
  %sp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 1
  %fp2 = getelementptr %UpShm, ptr %box2, i32 0, i32 2
  store ptr null, ptr %bp2
  store i64 0, ptr %sp2
  store i32 -1, ptr %fp2
  ret i64 %h2
}

define internal i1 @up_shm_unlink(ptr %name) {
entry:
  %path = alloca [256 x i8], align 1
  call void @up_shm_build_path(ptr %name, ptr %path)
  %p0c = load i8, ptr %path
  %p_empty = icmp eq i8 %p0c, 0
  br i1 %p_empty, label %ret_f, label %do_un
ret_f:
  ret i1 false
do_un:
  %rc = call i32 @unlink(ptr %path)
  %ok = icmp eq i32 %rc, 0
  ret i1 %ok
}

define internal i64 @up_shm_size(i64 %h) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %sz = load i64, ptr %sp
  ret i64 %sz
}

define internal i64 @up_shm_write_str(i64 %h, i64 %off, ptr %str) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %null_b = icmp eq ptr %base, null
  %null_s = icmp eq ptr %str, null
  %neg_o = icmp slt i64 %off, 0
  %oob = icmp sge i64 %off, %sz
  %b0 = or i1 %null_b, %null_s
  %b1 = or i1 %b0, %neg_o
  %b2 = or i1 %b1, %oob
  br i1 %b2, label %ret0, label %do_wr
ret0:
  ret i64 0
do_wr:
  %slen = call i64 @strlen(ptr %str)
  %rem = sub i64 %sz, %off
  %maxc = sub i64 %rem, 1
  %over = icmp sgt i64 %slen, %maxc
  %n = select i1 %over, i64 %maxc, i64 %slen
  %dst = getelementptr i8, ptr %base, i64 %off
  call ptr @memcpy(ptr %dst, ptr %str, i64 %n)
  %nul = getelementptr i8, ptr %dst, i64 %n
  store i8 0, ptr %nul
  ret i64 %n
}

define internal ptr @up_shm_read_str(i64 %h, i64 %off, i64 %max_len) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %null_b = icmp eq ptr %base, null
  %bad_ml = icmp sle i64 %max_len, 0
  %neg_o = icmp slt i64 %off, 0
  %oob = icmp sge i64 %off, %sz
  %b0 = or i1 %null_b, %bad_ml
  %b1 = or i1 %b0, %neg_o
  %b2 = or i1 %b1, %oob
  br i1 %b2, label %ret_emp, label %scan_init
ret_emp:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
scan_init:
  %rem = sub i64 %sz, %off
  %cap1 = icmp sgt i64 %max_len, %rem
  %lim = select i1 %cap1, i64 %rem, i64 %max_len
  %src = getelementptr i8, ptr %base, i64 %off
  %i = alloca i64, align 8
  store i64 0, ptr %i
  br label %scan_loop
scan_loop:
  %ci = load i64, ptr %i
  %lt = icmp slt i64 %ci, %lim
  br i1 %lt, label %scan_chk, label %copy_out
scan_chk:
  %cp = getelementptr i8, ptr %src, i64 %ci
  %ch = load i8, ptr %cp
  %is_z = icmp eq i8 %ch, 0
  br i1 %is_z, label %copy_out, label %scan_next
scan_next:
  %ni = add i64 %ci, 1
  store i64 %ni, ptr %i
  br label %scan_loop
copy_out:
  %n = load i64, ptr %i
  %out = call ptr @up_str_copy_scope(ptr %src, i64 %n)
  ret ptr %out
}

define internal void @up_shm_write_int(i64 %h, i64 %off, i64 %val) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %max_off = sub i64 %sz, 8
  %align_m = and i64 %off, 7
  %ok1 = icmp ne ptr %base, null
  %ok_sz = icmp sge i64 %sz, 8
  %ok2 = icmp sge i64 %off, 0
  %ok3 = icmp sle i64 %off, %max_off
  %ok4 = icmp eq i64 %align_m, 0
  %ok12 = and i1 %ok1, %ok_sz
  %ok123 = and i1 %ok12, %ok2
  %ok1234 = and i1 %ok123, %ok3
  %ok = and i1 %ok1234, %ok4
  br i1 %ok, label %do_st, label %done
do_st:
  %p = getelementptr i8, ptr %base, i64 %off
  store atomic i64 %val, ptr %p seq_cst, align 8
  br label %done
done:
  ret void
}

define internal i64 @up_shm_read_int(i64 %h, i64 %off) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %max_off = sub i64 %sz, 8
  %align_m = and i64 %off, 7
  %ok1 = icmp ne ptr %base, null
  %ok_sz = icmp sge i64 %sz, 8
  %ok2 = icmp sge i64 %off, 0
  %ok3 = icmp sle i64 %off, %max_off
  %ok4 = icmp eq i64 %align_m, 0
  %ok12 = and i1 %ok1, %ok_sz
  %ok123 = and i1 %ok12, %ok2
  %ok1234 = and i1 %ok123, %ok3
  %ok = and i1 %ok1234, %ok4
  br i1 %ok, label %do_ld, label %ret0
do_ld:
  %p = getelementptr i8, ptr %base, i64 %off
  %v = load atomic i64, ptr %p seq_cst, align 8
  ret i64 %v
ret0:
  ret i64 0
}

define internal i64 @up_shm_atomic_add(i64 %h, i64 %off, i64 %delta) {
entry:
  %box = call ptr @up_deref(i64 %h, i32 2147483615, i32 0, i32 0)
  %bp = getelementptr %UpShm, ptr %box, i32 0, i32 0
  %sp = getelementptr %UpShm, ptr %box, i32 0, i32 1
  %base = load ptr, ptr %bp
  %sz = load i64, ptr %sp
  %max_off = sub i64 %sz, 8
  %align_m = and i64 %off, 7
  %ok1 = icmp ne ptr %base, null
  %ok_sz = icmp sge i64 %sz, 8
  %ok2 = icmp sge i64 %off, 0
  %ok3 = icmp sle i64 %off, %max_off
  %ok4 = icmp eq i64 %align_m, 0
  %ok12 = and i1 %ok1, %ok_sz
  %ok123 = and i1 %ok12, %ok2
  %ok1234 = and i1 %ok123, %ok3
  %ok = and i1 %ok1234, %ok4
  br i1 %ok, label %do_rmw, label %ret0
do_rmw:
  %p = getelementptr i8, ptr %base, i64 %off
  %old = atomicrmw add ptr %p, i64 %delta seq_cst, align 8
  %res = add i64 %old, %delta
  ret i64 %res
ret0:
  ret i64 0
}

; === Interactive Console io & Input Buffering ===
%UpPollFd = type { i32, i16, i16 }

@up_io_term_saved = internal global [128 x i8] zeroinitializer, align 8
@up_io_raw_active = internal global i1 false, align 1
@up_io_inbuf_ptr  = internal global ptr null, align 8
@up_io_inbuf_cap  = internal global i64 4096, align 8
@up_io_inbuf_head = internal global i64 0, align 8
@up_io_inbuf_tail = internal global i64 0, align 8
@up_io_unbuf      = internal global [16 x i8] zeroinitializer, align 1
@up_io_unbuf_len  = internal global i64 0, align 8

define internal i1 @up_io_set_raw_mode(i1 %enable) {
entry:
  %tmp = alloca [128 x i8], align 8
  br i1 %enable, label %do_en, label %do_dis
do_en:
  %rc = call i32 @tcgetattr(i32 0, ptr @up_io_term_saved)
  %ok = icmp eq i32 %rc, 0
  br i1 %ok, label %apply_raw, label %ret_f
apply_raw:
  call ptr @memcpy(ptr %tmp, ptr @up_io_term_saved, i64 128)
  ; c_lflag is at byte offset 12 on Linux x86_64/aarch64; clear ICANON(2) | ECHO(8) = 10
  %lfp = getelementptr i8, ptr %tmp, i64 12
  %lf = load i32, ptr %lfp
  %nlf = and i32 %lf, -11
  store i32 %nlf, ptr %lfp
  %sr = call i32 @tcsetattr(i32 0, i32 0, ptr %tmp)
  %sok = icmp eq i32 %sr, 0
  store i1 %sok, ptr @up_io_raw_active
  ret i1 %sok
do_dis:
  %act = load i1, ptr @up_io_raw_active
  br i1 %act, label %restore_term, label %ret_f
restore_term:
  call i32 @tcsetattr(i32 0, i32 0, ptr @up_io_term_saved)
  store i1 false, ptr @up_io_raw_active
  ret i1 true
ret_f:
  ret i1 false
}

define internal i1 @up_io_stdin_available(i64 %timeout_ms) {
entry:
  %pfd = alloca %UpPollFd, align 4
  %ulen = load i64, ptr @up_io_unbuf_len
  %has_u = icmp sgt i64 %ulen, 0
  br i1 %has_u, label %ret_t, label %chk_buf
chk_buf:
  %hd = load i64, ptr @up_io_inbuf_head
  %tl = load i64, ptr @up_io_inbuf_tail
  %has_b = icmp slt i64 %hd, %tl
  br i1 %has_b, label %ret_t, label %do_poll
do_poll:
  %p0 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 0
  %p1 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 1
  %p2 = getelementptr %UpPollFd, ptr %pfd, i32 0, i32 2
  store i32 0, ptr %p0
  store i16 1, ptr %p1
  store i16 0, ptr %p2
  %ms_lt0 = icmp slt i64 %timeout_ms, 0
  %ms_0 = select i1 %ms_lt0, i64 0, i64 %timeout_ms
  %ms_gt = icmp sgt i64 %ms_0, 2147483647
  %ms_cl = select i1 %ms_gt, i64 2147483647, i64 %ms_0
  %ms32 = trunc i64 %ms_cl to i32
  %rc = call i32 @poll(ptr %pfd, i64 1, i32 %ms32)
  %ready = icmp sgt i32 %rc, 0
  ret i1 %ready
ret_t:
  ret i1 true
}

define internal void @up_io_set_input_buf(i64 %size) {
entry:
  %small = icmp slt i64 %size, 64
  %cap0 = select i1 %small, i64 64, i64 %size
  %too_big = icmp sgt i64 %cap0, 16777216
  %cap = select i1 %too_big, i64 16777216, i64 %cap0
  %old = load ptr, ptr @up_io_inbuf_ptr
  %has_old = icmp ne ptr %old, null
  br i1 %has_old, label %free_old, label %alloc_new
free_old:
  call void @free(ptr %old)
  br label %alloc_new
alloc_new:
  %nb = call ptr @malloc(i64 %cap)
  %nb_null = icmp eq ptr %nb, null
  %eff_cap = select i1 %nb_null, i64 0, i64 %cap
  store ptr %nb, ptr @up_io_inbuf_ptr
  store i64 %eff_cap, ptr @up_io_inbuf_cap
  store i64 0, ptr @up_io_inbuf_head
  store i64 0, ptr @up_io_inbuf_tail
  ret void
}

define internal i1 @up_io_unread_byte(i64 %b) {
entry:
  %n = load i64, ptr @up_io_unbuf_len
  %full = icmp sge i64 %n, 16
  br i1 %full, label %ret_f, label %push
push:
  %b8 = trunc i64 %b to i8
  %slot = getelementptr [16 x i8], ptr @up_io_unbuf, i64 0, i64 %n
  store i8 %b8, ptr %slot
  %nn = add i64 %n, 1
  store i64 %nn, ptr @up_io_unbuf_len
  ret i1 true
ret_f:
  ret i1 false
}

define internal i64 @up_io_read_key() {
entry:
  %ch = alloca i8, align 1
  %un = load i64, ptr @up_io_unbuf_len
  %has_u = icmp sgt i64 %un, 0
  br i1 %has_u, label %pop_u, label %chk_buf
pop_u:
  %nu = sub i64 %un, 1
  store i64 %nu, ptr @up_io_unbuf_len
  %up = getelementptr [16 x i8], ptr @up_io_unbuf, i64 0, i64 %nu
  %uv = load i8, ptr %up
  %u64 = zext i8 %uv to i64
  ret i64 %u64
chk_buf:
  %hd = load i64, ptr @up_io_inbuf_head
  %tl = load i64, ptr @up_io_inbuf_tail
  %has_b = icmp slt i64 %hd, %tl
  br i1 %has_b, label %pop_b, label %do_rd
pop_b:
  %bp = load ptr, ptr @up_io_inbuf_ptr
  %ep = getelementptr i8, ptr %bp, i64 %hd
  %bv = load i8, ptr %ep
  %nhd = add i64 %hd, 1
  store i64 %nhd, ptr @up_io_inbuf_head
  %b64 = zext i8 %bv to i64
  ret i64 %b64
do_rd:
  %n = call i64 @read(i32 0, ptr %ch, i64 1)
  %ok = icmp eq i64 %n, 1
  br i1 %ok, label %got, label %eof
got:
  %v = load i8, ptr %ch
  %v64 = zext i8 %v to i64
  ret i64 %v64
eof:
  ret i64 -1
}

define internal ptr @up_io_read_buffered(i64 %max_len) {
entry:
  %cnt = alloca i64, align 8
  %bad = icmp sle i64 %max_len, 0
  br i1 %bad, label %ret_emp, label %prep
ret_emp:
  %e = call ptr @up_str_copy_scope(ptr @.rt_str_empty, i64 0)
  ret ptr %e
prep:
  %hi_m = icmp sgt i64 %max_len, 67108864
  %eff_max = select i1 %hi_m, i64 67108864, i64 %max_len
  %alloc_n = add i64 %eff_max, 1
  %tmp = call ptr @malloc(i64 %alloc_n)
  %tmp_null = icmp eq ptr %tmp, null
  br i1 %tmp_null, label %ret_emp, label %prep_ok
prep_ok:
  store i64 0, ptr %cnt
  br label %drain_u
drain_u:
  %c1 = load i64, ptr %cnt
  %need1 = icmp slt i64 %c1, %eff_max
  %un = load i64, ptr @up_io_unbuf_len
  %has_u = icmp sgt i64 %un, 0
  %go_u = and i1 %need1, %has_u
  br i1 %go_u, label %step_u, label %drain_b
step_u:
  %nu = sub i64 %un, 1
  store i64 %nu, ptr @up_io_unbuf_len
  %up = getelementptr [16 x i8], ptr @up_io_unbuf, i64 0, i64 %nu
  %uv = load i8, ptr %up
  %dp1 = getelementptr i8, ptr %tmp, i64 %c1
  store i8 %uv, ptr %dp1
  %nc1 = add i64 %c1, 1
  store i64 %nc1, ptr %cnt
  br label %drain_u
drain_b:
  %c2 = load i64, ptr %cnt
  %need2 = icmp slt i64 %c2, %eff_max
  %hd = load i64, ptr @up_io_inbuf_head
  %tl = load i64, ptr @up_io_inbuf_tail
  %has_b = icmp slt i64 %hd, %tl
  %go_b = and i1 %need2, %has_b
  br i1 %go_b, label %step_b, label %maybe_refill
step_b:
  %bp = load ptr, ptr @up_io_inbuf_ptr
  %ep = getelementptr i8, ptr %bp, i64 %hd
  %bv = load i8, ptr %ep
  %nhd = add i64 %hd, 1
  store i64 %nhd, ptr @up_io_inbuf_head
  %dp2 = getelementptr i8, ptr %tmp, i64 %c2
  store i8 %bv, ptr %dp2
  %nc2 = add i64 %c2, 1
  store i64 %nc2, ptr %cnt
  br label %drain_b
maybe_refill:
  %c3 = load i64, ptr %cnt
  %zero = icmp eq i64 %c3, 0
  br i1 %zero, label %ensure_buf, label %finish
ensure_buf:
  %curp = load ptr, ptr @up_io_inbuf_ptr
  %is_null = icmp eq ptr %curp, null
  br i1 %is_null, label %init_buf, label %do_refill
init_buf:
  %cap0 = load i64, ptr @up_io_inbuf_cap
  %nb = call ptr @malloc(i64 %cap0)
  %nb_null = icmp eq ptr %nb, null
  br i1 %nb_null, label %finish, label %init_ok
init_ok:
  store ptr %nb, ptr @up_io_inbuf_ptr
  br label %do_refill
do_refill:
  %bufp = load ptr, ptr @up_io_inbuf_ptr
  %cap = load i64, ptr @up_io_inbuf_cap
  %nr = call i64 @read(i32 0, ptr %bufp, i64 %cap)
  %got = icmp sgt i64 %nr, 0
  br i1 %got, label %copy_refill, label %finish
copy_refill:
  %take_gt = icmp sgt i64 %nr, %eff_max
  %take = select i1 %take_gt, i64 %eff_max, i64 %nr
  call ptr @memcpy(ptr %tmp, ptr %bufp, i64 %take)
  store i64 %take, ptr %cnt
  store i64 %take, ptr @up_io_inbuf_head
  store i64 %nr, ptr @up_io_inbuf_tail
  br label %finish
finish:
  %final_n = load i64, ptr %cnt
  %out = call ptr @up_str_copy_scope(ptr %tmp, i64 %final_n)
  call void @free(ptr %tmp)
  ret ptr %out
}

define internal void @up_io_flush_stdin() {
entry:
  store i64 0, ptr @up_io_unbuf_len
  store i64 0, ptr @up_io_inbuf_head
  store i64 0, ptr @up_io_inbuf_tail
  call i32 @tcflush(i32 0, i32 0)
  ret void
}

define internal void @up_io_color(i64 %fg) {
entry:
  call i32 (ptr, ...) @printf(ptr @.io_fmt_fg, i64 %fg)
  ret void
}

define internal void @up_io_bg_color(i64 %bg) {
entry:
  call i32 (ptr, ...) @printf(ptr @.io_fmt_bg, i64 %bg)
  ret void
}

define internal void @up_io_style_reset() {
entry:
  call i32 (ptr, ...) @printf(ptr @.io_seq_reset)
  ret void
}

define internal i64 @up_io_read_int() {
entry:
  %line = call ptr @up_io_read_line()
  %v = call i64 @strtoll(ptr %line, ptr null, i32 10)
  ret i64 %v
}

define internal double @up_io_read_float() {
entry:
  %line = call ptr @up_io_read_line()
  %v = call double @strtod(ptr %line, ptr null)
  ret double %v
}

; === JSON Map Serialization (val_kind: 0=int, 1=float, 2=string, 3=bool) ===
define internal i64 @up_json_from_map(i64 %map_h, i8 %val_kind) {
entry:
  %obj = call i64 @up_json_object()
  %m = call ptr @up_deref(i64 %map_h, i32 2147483624, i32 0, i32 0)
  %ep = getelementptr %UpGMap, ptr %m, i32 0, i32 0
  %cp = getelementptr %UpGMap, ptr %m, i32 0, i32 1
  %entries = load ptr, ptr %ep
  %cap = load i64, ptr %cp
  %i = alloca i64, align 8
  store i64 0, ptr %i
  br label %loop
loop:
  %ci = load i64, ptr %i
  %lt = icmp slt i64 %ci, %cap
  br i1 %lt, label %chk, label %done
chk:
  %ent = getelementptr %UpGMapEntry, ptr %entries, i64 %ci
  %stp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 3
  %st = load i8, ptr %stp
  %occ = icmp eq i8 %st, 1
  br i1 %occ, label %ins, label %next
ins:
  %kp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 0
  %vp = getelementptr %UpGMapEntry, ptr %ent, i32 0, i32 1
  %kb = load i64, ptr %kp
  %vb = load i64, ptr %vp
  %kstr = inttoptr i64 %kb to ptr
  switch i8 %val_kind, label %as_int [ i8 1, label %as_flt i8 2, label %as_str i8 3, label %as_bool ]
as_int:
  call i64 @up_json_set_int(i64 %obj, ptr %kstr, i64 %vb)
  br label %next
as_flt:
  %fv = bitcast i64 %vb to double
  call i64 @up_json_set_float(i64 %obj, ptr %kstr, double %fv)
  br label %next
as_str:
  %sv = inttoptr i64 %vb to ptr
  call i64 @up_json_set_str(i64 %obj, ptr %kstr, ptr %sv)
  br label %next
as_bool:
  %bv = icmp ne i64 %vb, 0
  call i64 @up_json_set_bool(i64 %obj, ptr %kstr, i1 %bv)
  br label %next
next:
  %ni = add i64 %ci, 1
  store i64 %ni, ptr %i
  br label %loop
done:
  ret i64 %obj
}

define internal ptr @up_json_stringify_map(i64 %map_h, i8 %val_kind) {
entry:
  %obj = call i64 @up_json_from_map(i64 %map_h, i8 %val_kind)
  %s = call ptr @up_json_stringify(i64 %obj)
  ret ptr %s
}

