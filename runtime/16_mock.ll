; === Built-in Thread-Safe Mock / Spy / Stub Runtime ===

%UpMockEntry = type { ptr, ptr, i64, i64, ptr, i8, ptr, i64, i64, i64, ptr, ptr, i64, i64 }

@up_g_mock_lock = internal global i32 0, align 4
@up_g_mock_entries = internal global ptr null, align 8
@up_g_mock_len = internal global i64 0, align 8
@up_g_mock_cap = internal global i64 0, align 8

@.mock_err_called = private unnamed_addr constant [32 x i8] c"mock.verifyCalled: never called\00", align 1
@.mock_err_not_called = private unnamed_addr constant [40 x i8] c"mock.verifyNotCalled: unexpectedly used\00", align 1
@.mock_err_times = private unnamed_addr constant [38 x i8] c"mock.verifyTimes: call count mismatch\00", align 1
@.mock_err_with = private unnamed_addr constant [39 x i8] c"mock.verifyCalledWith: arg not matched\00", align 1

define internal void @up_mock_acquire() inlinehint {
entry:
  br label %spin
spin:
  %prev = atomicrmw xchg ptr @up_g_mock_lock, i32 1 acquire
  %got = icmp eq i32 %prev, 0
  br i1 %got, label %done, label %spin
done:
  ret void
}

define internal void @up_mock_release() inlinehint {
entry:
  store atomic i32 0, ptr @up_g_mock_lock release, align 4
  ret void
}

define internal ptr @up_mock_strdup(ptr %s_in) {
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

define internal ptr @up_mock_ret_str(ptr %s_in) {
entry:
  %is_null = icmp eq ptr %s_in, null
  br i1 %is_null, label %ret_empty, label %dup
ret_empty:
  ret ptr @.rt_str_empty
dup:
  %len = call i64 @strlen(ptr %s_in)
  %out = call ptr @up_str_copy_scope(ptr %s_in, i64 %len)
  ret ptr %out
}

define internal ptr @up_mock_find_nolock(ptr %name) {
entry:
  %n = load i64, ptr @up_g_mock_len
  %arr = load ptr, ptr @up_g_mock_entries
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %inext, %cont ]
  %done = icmp sge i64 %i, %n
  br i1 %done, label %miss, label %chk
chk:
  %ep = getelementptr ptr, ptr %arr, i64 %i
  %e = load ptr, ptr %ep
  %np = getelementptr %UpMockEntry, ptr %e, i32 0, i32 0
  %en = load ptr, ptr %np
  %cmp = call i32 @strcmp(ptr %en, ptr %name)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %hit, label %cont
hit:
  ret ptr %e
cont:
  %inext = add i64 %i, 1
  br label %loop
miss:
  ret ptr null
}

define internal ptr @up_mock_get_or_create_nolock(ptr %name_in) {
entry:
  %is_null = icmp eq ptr %name_in, null
  %name = select i1 %is_null, ptr @.rt_str_empty, ptr %name_in
  %found = call ptr @up_mock_find_nolock(ptr %name)
  %has = icmp ne ptr %found, null
  br i1 %has, label %ret_found, label %create
ret_found:
  ret ptr %found
create:
  %szp = getelementptr %UpMockEntry, ptr null, i32 1
  %sz = ptrtoint ptr %szp to i64
  %e = call ptr @calloc(i64 1, i64 %sz)
  %ndup = call ptr @up_mock_strdup(ptr %name)
  %np = getelementptr %UpMockEntry, ptr %e, i32 0, i32 0
  store ptr %ndup, ptr %np
  %len = load i64, ptr @up_g_mock_len
  %cap = load i64, ptr @up_g_mock_cap
  %need = icmp sge i64 %len, %cap
  br i1 %need, label %grow, label %ins
grow:
  %is0 = icmp eq i64 %cap, 0
  %ncap0 = mul i64 %cap, 2
  %ncap = select i1 %is0, i64 16, i64 %ncap0
  %old = load ptr, ptr @up_g_mock_entries
  %bsz = mul i64 %ncap, 8
  %narr = call ptr @realloc(ptr %old, i64 %bsz)
  store ptr %narr, ptr @up_g_mock_entries
  store i64 %ncap, ptr @up_g_mock_cap
  br label %ins
ins:
  %arr = load ptr, ptr @up_g_mock_entries
  %slot = getelementptr ptr, ptr %arr, i64 %len
  store ptr %e, ptr %slot
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr @up_g_mock_len
  ret ptr %e
}

define internal void @up_mock_clear_entry_nolock(ptr %e) {
entry:
  ; Free recorded calls
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %calls = load ptr, ptr %cp
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %cnt = load i64, ptr %cntp
  br label %cloop
cloop:
  %ci = phi i64 [ 0, %entry ], [ %cin, %cbody ]
  %cdone = icmp sge i64 %ci, %cnt
  br i1 %cdone, label %cfree, label %cbody
cbody:
  %sp = getelementptr ptr, ptr %calls, i64 %ci
  %s = load ptr, ptr %sp
  call void @free(ptr %s)
  %cin = add i64 %ci, 1
  br label %cloop
cfree:
  %has_c = icmp ne ptr %calls, null
  br i1 %has_c, label %do_cfree, label %clr_def
do_cfree:
  call void @free(ptr %calls)
  br label %clr_def
clr_def:
  store ptr null, ptr %cp
  store i64 0, ptr %cntp
  %ccapp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 3
  store i64 0, ptr %ccapp
  %dp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 4
  %dval = load ptr, ptr %dp
  %has_d = icmp ne ptr %dval, null
  br i1 %has_d, label %do_dfree, label %clr_seq
do_dfree:
  call void @free(ptr %dval)
  br label %clr_seq
clr_seq:
  store ptr null, ptr %dp
  %hdp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 5
  store i8 0, ptr %hdp
  %sqp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 6
  %sq = load ptr, ptr %sqp
  %sqhp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 7
  %sqlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 8
  %sqlen = load i64, ptr %sqlp
  br label %sloop
sloop:
  %si = phi i64 [ 0, %clr_seq ], [ %sin, %sbody ]
  %sdone = icmp sge i64 %si, %sqlen
  br i1 %sdone, label %sfree, label %sbody
sbody:
  %ssp = getelementptr ptr, ptr %sq, i64 %si
  %ss = load ptr, ptr %ssp
  call void @free(ptr %ss)
  %sin = add i64 %si, 1
  br label %sloop
sfree:
  %has_sq = icmp ne ptr %sq, null
  br i1 %has_sq, label %do_sfree, label %clr_when
do_sfree:
  call void @free(ptr %sq)
  br label %clr_when
clr_when:
  store ptr null, ptr %sqp
  store i64 0, ptr %sqhp
  store i64 0, ptr %sqlp
  %sqcp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 9
  store i64 0, ptr %sqcp
  %wap = getelementptr %UpMockEntry, ptr %e, i32 0, i32 10
  %wrp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 11
  %wlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 12
  %wcp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 13
  %wa = load ptr, ptr %wap
  %wr = load ptr, ptr %wrp
  %wl = load i64, ptr %wlp
  br label %wloop
wloop:
  %wi = phi i64 [ 0, %clr_when ], [ %win, %wbody ]
  %wdone = icmp sge i64 %wi, %wl
  br i1 %wdone, label %wfree, label %wbody
wbody:
  %wasp = getelementptr ptr, ptr %wa, i64 %wi
  %was = load ptr, ptr %wasp
  call void @free(ptr %was)
  %wrsp = getelementptr ptr, ptr %wr, i64 %wi
  %wrs = load ptr, ptr %wrsp
  call void @free(ptr %wrs)
  %win = add i64 %wi, 1
  br label %wloop
wfree:
  %has_wa = icmp ne ptr %wa, null
  br i1 %has_wa, label %do_wafree, label %chk_wr
do_wafree:
  call void @free(ptr %wa)
  br label %chk_wr
chk_wr:
  %has_wr = icmp ne ptr %wr, null
  br i1 %has_wr, label %do_wrfree, label %finish
do_wrfree:
  call void @free(ptr %wr)
  br label %finish
finish:
  store ptr null, ptr %wap
  store ptr null, ptr %wrp
  store i64 0, ptr %wlp
  store i64 0, ptr %wcp
  ret void
}

define internal void @up_mock_record_nolock(ptr %e, ptr %arg) {
entry:
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %capp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 3
  %cnt = load i64, ptr %cntp
  %cap = load i64, ptr %capp
  %need = icmp sge i64 %cnt, %cap
  br i1 %need, label %grow, label %push
grow:
  %is0 = icmp eq i64 %cap, 0
  %ncap0 = mul i64 %cap, 2
  %ncap = select i1 %is0, i64 8, i64 %ncap0
  %old = load ptr, ptr %cp
  %bsz = mul i64 %ncap, 8
  %narr = call ptr @realloc(ptr %old, i64 %bsz)
  store ptr %narr, ptr %cp
  store i64 %ncap, ptr %capp
  br label %push
push:
  %arr = load ptr, ptr %cp
  %adup = call ptr @up_mock_strdup(ptr %arg)
  %slot = getelementptr ptr, ptr %arr, i64 %cnt
  store ptr %adup, ptr %slot
  %ncnt = add i64 %cnt, 1
  store i64 %ncnt, ptr %cntp
  ret void
}

define internal void @up_mock_spy(ptr %name) {
entry:
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  call void @up_mock_release()
  ret void
}

define internal void @up_mock_record(ptr %name, ptr %arg) {
entry:
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  call void @up_mock_record_nolock(ptr %e, ptr %arg)
  call void @up_mock_release()
  ret void
}

define internal void @up_mock_stub(ptr %name, ptr %ret_val) {
entry:
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  %dp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 4
  %old = load ptr, ptr %dp
  %has = icmp ne ptr %old, null
  br i1 %has, label %free_old, label %set_new
free_old:
  call void @free(ptr %old)
  br label %set_new
set_new:
  %dup = call ptr @up_mock_strdup(ptr %ret_val)
  store ptr %dup, ptr %dp
  %hdp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 5
  store i8 1, ptr %hdp
  call void @up_mock_release()
  ret void
}

define internal void @up_mock_stub_once(ptr %name, ptr %ret_val) {
entry:
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  %sqp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 6
  %sqlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 8
  %sqcp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 9
  %len = load i64, ptr %sqlp
  %cap = load i64, ptr %sqcp
  %need = icmp sge i64 %len, %cap
  br i1 %need, label %grow, label %push
grow:
  %is0 = icmp eq i64 %cap, 0
  %ncap0 = mul i64 %cap, 2
  %ncap = select i1 %is0, i64 8, i64 %ncap0
  %old = load ptr, ptr %sqp
  %bsz = mul i64 %ncap, 8
  %narr = call ptr @realloc(ptr %old, i64 %bsz)
  store ptr %narr, ptr %sqp
  store i64 %ncap, ptr %sqcp
  br label %push
push:
  %arr = load ptr, ptr %sqp
  %dup = call ptr @up_mock_strdup(ptr %ret_val)
  %slot = getelementptr ptr, ptr %arr, i64 %len
  store ptr %dup, ptr %slot
  %nlen = add i64 %len, 1
  store i64 %nlen, ptr %sqlp
  call void @up_mock_release()
  ret void
}

define internal void @up_mock_stub_when(ptr %name, ptr %arg_in, ptr %ret_val) {
entry:
  %anull = icmp eq ptr %arg_in, null
  %arg = select i1 %anull, ptr @.rt_str_empty, ptr %arg_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  %wap = getelementptr %UpMockEntry, ptr %e, i32 0, i32 10
  %wrp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 11
  %wlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 12
  %wcp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 13
  %wa = load ptr, ptr %wap
  %wr = load ptr, ptr %wrp
  %wl = load i64, ptr %wlp
  br label %scan
scan:
  %i = phi i64 [ 0, %entry ], [ %in, %cont ]
  %done = icmp sge i64 %i, %wl
  br i1 %done, label %append, label %chk
chk:
  %ap = getelementptr ptr, ptr %wa, i64 %i
  %as = load ptr, ptr %ap
  %cmp = call i32 @strcmp(ptr %as, ptr %arg)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %replace, label %cont
replace:
  %rp = getelementptr ptr, ptr %wr, i64 %i
  %rold = load ptr, ptr %rp
  call void @free(ptr %rold)
  %rnew = call ptr @up_mock_strdup(ptr %ret_val)
  store ptr %rnew, ptr %rp
  call void @up_mock_release()
  ret void
cont:
  %in = add i64 %i, 1
  br label %scan
append:
  %wc = load i64, ptr %wcp
  %need = icmp sge i64 %wl, %wc
  br i1 %need, label %grow, label %ins
grow:
  %is0 = icmp eq i64 %wc, 0
  %nc0 = mul i64 %wc, 2
  %nc = select i1 %is0, i64 8, i64 %nc0
  %bsz = mul i64 %nc, 8
  %nwa = call ptr @realloc(ptr %wa, i64 %bsz)
  %nwr = call ptr @realloc(ptr %wr, i64 %bsz)
  store ptr %nwa, ptr %wap
  store ptr %nwr, ptr %wrp
  store i64 %nc, ptr %wcp
  br label %ins
ins:
  %wa2 = load ptr, ptr %wap
  %wr2 = load ptr, ptr %wrp
  %adup = call ptr @up_mock_strdup(ptr %arg)
  %rdup = call ptr @up_mock_strdup(ptr %ret_val)
  %aslot = getelementptr ptr, ptr %wa2, i64 %wl
  %rslot = getelementptr ptr, ptr %wr2, i64 %wl
  store ptr %adup, ptr %aslot
  store ptr %rdup, ptr %rslot
  %nwl = add i64 %wl, 1
  store i64 %nwl, ptr %wlp
  call void @up_mock_release()
  ret void
}

define internal i1 @up_mock_has_stub(ptr %name_in) {
entry:
  %is_null = icmp eq ptr %name_in, null
  %name = select i1 %is_null, ptr @.rt_str_empty, ptr %name_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %ret_false, label %chk
chk:
  %hdp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 5
  %hd = load i8, ptr %hdp
  %c1 = icmp ne i8 %hd, 0
  %sqhp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 7
  %sqlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 8
  %sqh = load i64, ptr %sqhp
  %sql = load i64, ptr %sqlp
  %c2 = icmp slt i64 %sqh, %sql
  %wlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 12
  %wl = load i64, ptr %wlp
  %c3 = icmp sgt i64 %wl, 0
  %o1 = or i1 %c1, %c2
  %res = or i1 %o1, %c3
  call void @up_mock_release()
  ret i1 %res
ret_false:
  call void @up_mock_release()
  ret i1 false
}

define internal ptr @up_mock_call(ptr %name, ptr %arg_in) {
entry:
  %anull = icmp eq ptr %arg_in, null
  %arg = select i1 %anull, ptr @.rt_str_empty, ptr %arg_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_get_or_create_nolock(ptr %name)
  call void @up_mock_record_nolock(ptr %e, ptr %arg)
  ; Priority 1: exact stubWhen match
  %wap = getelementptr %UpMockEntry, ptr %e, i32 0, i32 10
  %wrp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 11
  %wlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 12
  %wa = load ptr, ptr %wap
  %wr = load ptr, ptr %wrp
  %wl = load i64, ptr %wlp
  br label %wscan
wscan:
  %wi = phi i64 [ 0, %entry ], [ %win, %wcont ]
  %wdone = icmp sge i64 %wi, %wl
  br i1 %wdone, label %chk_seq, label %wchk
wchk:
  %ap = getelementptr ptr, ptr %wa, i64 %wi
  %as = load ptr, ptr %ap
  %cmp = call i32 @strcmp(ptr %as, ptr %arg)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %whit, label %wcont
whit:
  %rp = getelementptr ptr, ptr %wr, i64 %wi
  %rs = load ptr, ptr %rp
  %wout = call ptr @up_mock_ret_str(ptr %rs)
  call void @up_mock_release()
  ret ptr %wout
wcont:
  %win = add i64 %wi, 1
  br label %wscan
chk_seq:
  ; Priority 2: FIFO stubOnce queue
  %sqp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 6
  %sqhp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 7
  %sqlp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 8
  %sqh = load i64, ptr %sqhp
  %sql = load i64, ptr %sqlp
  %has_seq = icmp slt i64 %sqh, %sql
  br i1 %has_seq, label %pop_seq, label %chk_def
pop_seq:
  %sq = load ptr, ptr %sqp
  %ssp = getelementptr ptr, ptr %sq, i64 %sqh
  %ss = load ptr, ptr %ssp
  %sqh2 = add i64 %sqh, 1
  store i64 %sqh2, ptr %sqhp
  %sout = call ptr @up_mock_ret_str(ptr %ss)
  call void @up_mock_release()
  ret ptr %sout
chk_def:
  ; Priority 3: default stub return value
  %hdp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 5
  %hd = load i8, ptr %hdp
  %has_d = icmp ne i8 %hd, 0
  br i1 %has_d, label %ret_def, label %ret_emp
ret_def:
  %dp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 4
  %ds = load ptr, ptr %dp
  %dout = call ptr @up_mock_ret_str(ptr %ds)
  call void @up_mock_release()
  ret ptr %dout
ret_emp:
  call void @up_mock_release()
  ret ptr @.rt_str_empty
}

define internal i64 @up_mock_call_count(ptr %name_in) {
entry:
  %is_null = icmp eq ptr %name_in, null
  %name = select i1 %is_null, ptr @.rt_str_empty, ptr %name_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %ret0, label %hit
hit:
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %cnt = load i64, ptr %cntp
  call void @up_mock_release()
  ret i64 %cnt
ret0:
  call void @up_mock_release()
  ret i64 0
}

define internal i1 @up_mock_called(ptr %name) {
entry:
  %c = call i64 @up_mock_call_count(ptr %name)
  %ok = icmp sgt i64 %c, 0
  ret i1 %ok
}

define internal i1 @up_mock_called_with(ptr %name_in, ptr %arg_in) {
entry:
  %nnull = icmp eq ptr %name_in, null
  %name = select i1 %nnull, ptr @.rt_str_empty, ptr %name_in
  %anull = icmp eq ptr %arg_in, null
  %arg = select i1 %anull, ptr @.rt_str_empty, ptr %arg_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %ret_f, label %scan_init
scan_init:
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %calls = load ptr, ptr %cp
  %cnt = load i64, ptr %cntp
  br label %loop
loop:
  %i = phi i64 [ 0, %scan_init ], [ %in, %cont ]
  %done = icmp sge i64 %i, %cnt
  br i1 %done, label %ret_f, label %chk
chk:
  %sp = getelementptr ptr, ptr %calls, i64 %i
  %s = load ptr, ptr %sp
  %cmp = call i32 @strcmp(ptr %s, ptr %arg)
  %eq = icmp eq i32 %cmp, 0
  br i1 %eq, label %ret_t, label %cont
cont:
  %in = add i64 %i, 1
  br label %loop
ret_t:
  call void @up_mock_release()
  ret i1 true
ret_f:
  call void @up_mock_release()
  ret i1 false
}

define internal ptr @up_mock_arg_at(ptr %name_in, i64 %idx) {
entry:
  %nnull = icmp eq ptr %name_in, null
  %name = select i1 %nnull, ptr @.rt_str_empty, ptr %name_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %ret_emp, label %chk
chk:
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %cnt = load i64, ptr %cntp
  %neg = icmp slt i64 %idx, 0
  %oob = icmp sge i64 %idx, %cnt
  %bad = or i1 %neg, %oob
  br i1 %bad, label %ret_emp, label %hit
hit:
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %calls = load ptr, ptr %cp
  %sp = getelementptr ptr, ptr %calls, i64 %idx
  %s = load ptr, ptr %sp
  %out = call ptr @up_mock_ret_str(ptr %s)
  call void @up_mock_release()
  ret ptr %out
ret_emp:
  call void @up_mock_release()
  ret ptr @.rt_str_empty
}

define internal ptr @up_mock_last_arg(ptr %name_in) {
entry:
  %nnull = icmp eq ptr %name_in, null
  %name = select i1 %nnull, ptr @.rt_str_empty, ptr %name_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %ret_emp, label %chk
chk:
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %cnt = load i64, ptr %cntp
  %le0 = icmp sle i64 %cnt, 0
  br i1 %le0, label %ret_emp, label %hit
hit:
  %last = sub i64 %cnt, 1
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %calls = load ptr, ptr %cp
  %sp = getelementptr ptr, ptr %calls, i64 %last
  %s = load ptr, ptr %sp
  %out = call ptr @up_mock_ret_str(ptr %s)
  call void @up_mock_release()
  ret ptr %out
ret_emp:
  call void @up_mock_release()
  ret ptr @.rt_str_empty
}

define internal i64 @up_mock_args(ptr %name_in) {
entry:
  %nnull = icmp eq ptr %name_in, null
  %name = select i1 %nnull, ptr @.rt_str_empty, ptr %name_in
  %sc = call i32 @up_scope_current()
  %list = call i64 @up_list_new(i32 %sc, i64 0, i64 8, i8 2, i32 0, i32 0)
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %miss = icmp eq ptr %e, null
  br i1 %miss, label %done, label %init
init:
  %cp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 1
  %cntp = getelementptr %UpMockEntry, ptr %e, i32 0, i32 2
  %calls = load ptr, ptr %cp
  %cnt = load i64, ptr %cntp
  br label %loop
loop:
  %i = phi i64 [ 0, %init ], [ %in, %body ]
  %fin = icmp sge i64 %i, %cnt
  br i1 %fin, label %done, label %body
body:
  %sp = getelementptr ptr, ptr %calls, i64 %i
  %s = load ptr, ptr %sp
  %out = call ptr @up_mock_ret_str(ptr %s)
  %slot = call ptr @up_list_push_slot(i64 %list, i32 0, i32 0)
  store ptr %out, ptr %slot
  %in = add i64 %i, 1
  br label %loop
done:
  call void @up_mock_release()
  ret i64 %list
}

define internal void @up_mock_verify_called(ptr %name, i32 %line, i32 %col) {
entry:
  %ok = call i1 @up_mock_called(ptr %name)
  br i1 %ok, label %pass, label %fail
fail:
  call void @up_assert_fail(ptr @.mock_err_called, i32 %line, i32 %col)
  unreachable
pass:
  ret void
}

define internal void @up_mock_verify_not_called(ptr %name, i32 %line, i32 %col) {
entry:
  %c = call i64 @up_mock_call_count(ptr %name)
  %ok = icmp eq i64 %c, 0
  br i1 %ok, label %pass, label %fail
fail:
  call void @up_assert_fail(ptr @.mock_err_not_called, i32 %line, i32 %col)
  unreachable
pass:
  ret void
}

define internal void @up_mock_verify_times(ptr %name, i64 %expected, i32 %line, i32 %col) {
entry:
  %c = call i64 @up_mock_call_count(ptr %name)
  %ok = icmp eq i64 %c, %expected
  br i1 %ok, label %pass, label %fail
fail:
  call void @up_assert_fail(ptr @.mock_err_times, i32 %line, i32 %col)
  unreachable
pass:
  ret void
}

define internal void @up_mock_verify_called_with(ptr %name, ptr %arg, i32 %line, i32 %col) {
entry:
  %ok = call i1 @up_mock_called_with(ptr %name, ptr %arg)
  br i1 %ok, label %pass, label %fail
fail:
  call void @up_assert_fail(ptr @.mock_err_with, i32 %line, i32 %col)
  unreachable
pass:
  ret void
}

define internal void @up_mock_reset(ptr %name_in) {
entry:
  %nnull = icmp eq ptr %name_in, null
  %name = select i1 %nnull, ptr @.rt_str_empty, ptr %name_in
  call void @up_mock_acquire()
  %e = call ptr @up_mock_find_nolock(ptr %name)
  %has = icmp ne ptr %e, null
  br i1 %has, label %clr, label %done
clr:
  call void @up_mock_clear_entry_nolock(ptr %e)
  br label %done
done:
  call void @up_mock_release()
  ret void
}

define internal void @up_mock_reset_all() {
entry:
  call void @up_mock_acquire()
  %n = load i64, ptr @up_g_mock_len
  %arr = load ptr, ptr @up_g_mock_entries
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %in, %body ]
  %fin = icmp sge i64 %i, %n
  br i1 %fin, label %done, label %body
body:
  %ep = getelementptr ptr, ptr %arr, i64 %i
  %e = load ptr, ptr %ep
  call void @up_mock_clear_entry_nolock(ptr %e)
  %np = getelementptr %UpMockEntry, ptr %e, i32 0, i32 0
  %nm = load ptr, ptr %np
  call void @free(ptr %nm)
  call void @free(ptr %e)
  %in = add i64 %i, 1
  br label %loop
done:
  call void @free(ptr %arr)
  store ptr null, ptr @up_g_mock_entries
  store i64 0, ptr @up_g_mock_len
  store i64 0, ptr @up_g_mock_cap
  call void @up_mock_release()
  ret void
}
