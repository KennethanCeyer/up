; === up wasm32-freestanding Zero-Import Browser / Embedded Allocator & Core Stubs ===
; Linked ONLY when building with `--target wasm32` / `--target wasm32-freestanding`.
; Produces pure zero-import WebAssembly modules runnable directly in browsers
; via `WebAssembly.instantiate(bytes, {})` with minimal linear memory footprint.

@__heap_base = external global i8
@__up_fs_heap_cur = internal global i32 0, align 4
@__up_fs_heap_end = internal global i32 0, align 4

declare i32 @llvm.wasm.memory.grow.i32(i32, i32)

; Free-list buckets: 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536
@__up_fs_buckets = internal global [13 x ptr] zeroinitializer, align 4

define internal i32 @__up_fs_bucket_idx(i32 %sz) alwaysinline nounwind {
entry:
  %c0 = icmp ule i32 %sz, 16
  br i1 %c0, label %r0, label %b1
r0: ret i32 0
b1:
  %c1 = icmp ule i32 %sz, 32
  br i1 %c1, label %r1, label %b2
r1: ret i32 1
b2:
  %c2 = icmp ule i32 %sz, 64
  br i1 %c2, label %r2, label %b3
r2: ret i32 2
b3:
  %c3 = icmp ule i32 %sz, 128
  br i1 %c3, label %r3, label %b4
r3: ret i32 3
b4:
  %c4 = icmp ule i32 %sz, 256
  br i1 %c4, label %r4, label %b5
r4: ret i32 4
b5:
  %c5 = icmp ule i32 %sz, 512
  br i1 %c5, label %r5, label %b6
r5: ret i32 5
b6:
  %c6 = icmp ule i32 %sz, 1024
  br i1 %c6, label %r6, label %b7
r6: ret i32 6
b7:
  %c7 = icmp ule i32 %sz, 2048
  br i1 %c7, label %r7, label %b8
r7: ret i32 7
b8:
  %c8 = icmp ule i32 %sz, 4096
  br i1 %c8, label %r8, label %b9
r8: ret i32 8
b9:
  %c9 = icmp ule i32 %sz, 8192
  br i1 %c9, label %r9, label %b10
r9: ret i32 9
b10:
  %c10 = icmp ule i32 %sz, 16384
  br i1 %c10, label %r10, label %b11
r10: ret i32 10
b11:
  %c11 = icmp ule i32 %sz, 32768
  br i1 %c11, label %r11, label %b12
r11: ret i32 11
b12:
  %c12 = icmp ule i32 %sz, 65536
  br i1 %c12, label %r12, label %r13
r12: ret i32 12
r13: ret i32 -1
}

define internal noalias ptr @malloc(i32 %req) nounwind {
entry:
  %sz0 = icmp eq i32 %req, 0
  %sz = select i1 %sz0, i32 8, i32 %req
  %bidx = call i32 @__up_fs_bucket_idx(i32 %sz)
  %has_b = icmp sge i32 %bidx, 0
  br i1 %has_b, label %try_pop, label %bump_prep
try_pop:
  %bp = getelementptr [13 x ptr], ptr @__up_fs_buckets, i32 0, i32 %bidx
  %hd = load ptr, ptr %bp
  %ok_hd = icmp ne ptr %hd, null
  br i1 %ok_hd, label %pop_ok, label %bucket_sz
pop_ok:
  %nxt = load ptr, ptr %hd
  store ptr %nxt, ptr %bp
  ret ptr %hd
bucket_sz:
  %sh = add i32 %bidx, 4
  %bsz = shl i32 1, %sh
  br label %bump_prep
bump_prep:
  %alloc_sz = phi i32 [ %sz, %entry ], [ %bsz, %bucket_sz ]
  %ovf_req = icmp ugt i32 %alloc_sz, -16
  br i1 %ovf_req, label %oom, label %align_ok
align_ok:
  %a1 = add i32 %alloc_sz, 15
  %aligned = and i32 %a1, -8
  %cur0 = load i32, ptr @__up_fs_heap_cur
  %uninit = icmp eq i32 %cur0, 0
  br i1 %uninit, label %init_heap, label %chk_end
init_heap:
  %hb = ptrtoint ptr @__heap_base to i32
  %hb1 = add i32 %hb, 7
  %hb_al = and i32 %hb1, -8
  %pg0 = call i32 @llvm.wasm.memory.size.i32(i32 0)
  %end0 = shl i32 %pg0, 16
  store i32 %hb_al, ptr @__up_fs_heap_cur
  store i32 %end0, ptr @__up_fs_heap_end
  br label %chk_end
chk_end:
  %cur = load i32, ptr @__up_fs_heap_cur
  %end = load i32, ptr @__up_fs_heap_end
  %nxt_cur = add i32 %cur, %aligned
  %ovf_cur = icmp ult i32 %nxt_cur, %cur
  br i1 %ovf_cur, label %oom, label %chk_grow
chk_grow:
  %need_grow = icmp ugt i32 %nxt_cur, %end
  br i1 %need_grow, label %do_grow, label %finish
do_grow:
  %diff = sub i32 %nxt_cur, %end
  %d1 = add i32 %diff, 65535
  %ovf_d = icmp ult i32 %d1, %diff
  br i1 %ovf_d, label %oom, label %do_grow2
do_grow2:
  %pages = lshr i32 %d1, 16
  %prev_pg = call i32 @llvm.wasm.memory.grow.i32(i32 0, i32 %pages)
  %fail = icmp eq i32 %prev_pg, -1
  br i1 %fail, label %oom, label %grew
oom:
  ret ptr null
grew:
  %new_pg = add i32 %prev_pg, %pages
  %pg_ovf = icmp uge i32 %new_pg, 65536
  %new_end0 = shl i32 %new_pg, 16
  %new_end = select i1 %pg_ovf, i32 -1, i32 %new_end0
  store i32 %new_end, ptr @__up_fs_heap_end
  br label %finish
finish:
  store i32 %nxt_cur, ptr @__up_fs_heap_cur
  %hdr = inttoptr i32 %cur to ptr
  %use_sz = sub i32 %aligned, 8
  store i32 %use_sz, ptr %hdr
  %out = getelementptr i8, ptr %hdr, i32 8
  ret ptr %out
}

define internal void @free(ptr %p) nounwind {
entry:
  %z = icmp eq ptr %p, null
  br i1 %z, label %done, label %chk
chk:
  %hdr = getelementptr i8, ptr %p, i32 -8
  %sz = load i32, ptr %hdr
  %bidx = call i32 @__up_fs_bucket_idx(i32 %sz)
  %has_b = icmp sge i32 %bidx, 0
  br i1 %has_b, label %push, label %done
push:
  %bp = getelementptr [13 x ptr], ptr @__up_fs_buckets, i32 0, i32 %bidx
  %old = load ptr, ptr %bp
  store ptr %old, ptr %p
  store ptr %p, ptr %bp
  br label %done
done:
  ret void
}

define internal noalias ptr @calloc(i32 %cnt, i32 %sz) nounwind {
entry:
  %c64 = zext i32 %cnt to i64
  %s64 = zext i32 %sz to i64
  %tot64 = mul i64 %c64, %s64
  %ovf = icmp ugt i64 %tot64, 4294967295
  br i1 %ovf, label %ret_null, label %do_alloc
ret_null:
  ret ptr null
do_alloc:
  %tot = trunc i64 %tot64 to i32
  %p = call ptr @malloc(i32 %tot)
  %ok = icmp ne ptr %p, null
  br i1 %ok, label %zero, label %ret
zero:
  call void @llvm.memset.p0.i32(ptr %p, i8 0, i32 %tot, i1 false)
  br label %ret
ret:
  ret ptr %p
}

define internal ptr @realloc(ptr %p, i32 %nsz) nounwind {
entry:
  %z = icmp eq ptr %p, null
  br i1 %z, label %just_m, label %has_p
just_m:
  %m = call ptr @malloc(i32 %nsz)
  ret ptr %m
has_p:
  %hdr = getelementptr i8, ptr %p, i32 -8
  %osz = load i32, ptr %hdr
  %fits = icmp ule i32 %nsz, %osz
  br i1 %fits, label %keep, label %move
keep:
  ret ptr %p
move:
  %np = call ptr @malloc(i32 %nsz)
  %ok = icmp ne ptr %np, null
  br i1 %ok, label %cp, label %ret_np
cp:
  call void @llvm.memcpy.p0.p0.i32(ptr %np, ptr %p, i32 %osz, i1 false)
  call void @free(ptr %p)
  br label %ret_np
ret_np:
  ret ptr %np
}

define internal i32 @strlen(ptr %s) nounwind {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %p = getelementptr i8, ptr %s, i32 %i
  %c = load i8, ptr %p
  %z = icmp eq i8 %c, 0
  br i1 %z, label %done, label %step
step:
  %in = add i32 %i, 1
  br label %loop
done:
  ret i32 %i
}

define internal i32 @strcmp(ptr %a, ptr %b) nounwind {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %pa = getelementptr i8, ptr %a, i32 %i
  %pb = getelementptr i8, ptr %b, i32 %i
  %ca = load i8, ptr %pa
  %cb = load i8, ptr %pb
  %neq = icmp ne i8 %ca, %cb
  %z = icmp eq i8 %ca, 0
  %stop = or i1 %neq, %z
  br i1 %stop, label %done, label %step
step:
  %in = add i32 %i, 1
  br label %loop
done:
  %za = zext i8 %ca to i32
  %zb = zext i8 %cb to i32
  %d = sub i32 %za, %zb
  ret i32 %d
}

define internal i32 @memcmp(ptr %a, ptr %b, i32 %n) nounwind {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %end = icmp uge i32 %i, %n
  br i1 %end, label %eq, label %chk
chk:
  %pa = getelementptr i8, ptr %a, i32 %i
  %pb = getelementptr i8, ptr %b, i32 %i
  %ca = load i8, ptr %pa
  %cb = load i8, ptr %pb
  %neq = icmp ne i8 %ca, %cb
  br i1 %neq, label %diff, label %step
step:
  %in = add i32 %i, 1
  br label %loop
diff:
  %za = zext i8 %ca to i32
  %zb = zext i8 %cb to i32
  %d = sub i32 %za, %zb
  ret i32 %d
eq:
  ret i32 0
}

define internal ptr @memchr(ptr %s, i32 %c, i32 %n) nounwind {
entry:
  %t = trunc i32 %c to i8
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %end = icmp uge i32 %i, %n
  br i1 %end, label %nf, label %chk
chk:
  %p = getelementptr i8, ptr %s, i32 %i
  %b = load i8, ptr %p
  %eq = icmp eq i8 %b, %t
  br i1 %eq, label %found, label %step
step:
  %in = add i32 %i, 1
  br label %loop
found:
  ret ptr %p
nf:
  ret ptr null
}

define dso_local ptr @memcpy(ptr %dst, ptr %src, i32 %n) nounwind {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %end = icmp uge i32 %i, %n
  br i1 %end, label %done, label %step
step:
  %sp = getelementptr i8, ptr %src, i32 %i
  %dp = getelementptr i8, ptr %dst, i32 %i
  %v = load i8, ptr %sp
  store i8 %v, ptr %dp
  %in = add i32 %i, 1
  br label %loop
done:
  ret ptr %dst
}

define dso_local ptr @memmove(ptr %dst, ptr %src, i32 %n) nounwind {
entry:
  %rev = icmp ugt ptr %dst, %src
  br i1 %rev, label %rloop, label %floop
floop:
  %fi = phi i32 [ 0, %entry ], [ %fin, %fstep ]
  %fend = icmp uge i32 %fi, %n
  br i1 %fend, label %done, label %fstep
fstep:
  %fsp = getelementptr i8, ptr %src, i32 %fi
  %fdp = getelementptr i8, ptr %dst, i32 %fi
  %fv = load i8, ptr %fsp
  store i8 %fv, ptr %fdp
  %fin = add i32 %fi, 1
  br label %floop
rloop:
  %ri = phi i32 [ %n, %entry ], [ %ridx, %rstep ]
  %rend = icmp eq i32 %ri, 0
  br i1 %rend, label %done, label %rstep
rstep:
  %ridx = sub i32 %ri, 1
  %rsp = getelementptr i8, ptr %src, i32 %ridx
  %rdp = getelementptr i8, ptr %dst, i32 %ridx
  %rv = load i8, ptr %rsp
  store i8 %rv, ptr %rdp
  br label %rloop
done:
  ret ptr %dst
}

define dso_local ptr @memset(ptr %dst, i32 %c, i32 %n) nounwind {
entry:
  %b = trunc i32 %c to i8
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %in, %step ]
  %end = icmp uge i32 %i, %n
  br i1 %end, label %done, label %step
step:
  %dp = getelementptr i8, ptr %dst, i32 %i
  store i8 %b, ptr %dp
  %in = add i32 %i, 1
  br label %loop
done:
  ret ptr %dst
}

define internal ptr @strstr(ptr %hay, ptr %ndl) nounwind {
entry:
  %n0 = load i8, ptr %ndl
  %n_emp = icmp eq i8 %n0, 0
  br i1 %n_emp, label %ret_hay, label %outer
ret_hay:
  ret ptr %hay
outer:
  %hi = phi i32 [ 0, %entry ], [ %hi_n, %outer_next ]
  %hp = getelementptr i8, ptr %hay, i32 %hi
  %hc = load i8, ptr %hp
  %hend = icmp eq i8 %hc, 0
  br i1 %hend, label %not_found, label %inner_init
inner_init:
  br label %inner
inner:
  %k = phi i32 [ 0, %inner_init ], [ %k_n, %inner_step ]
  %np = getelementptr i8, ptr %ndl, i32 %k
  %nc = load i8, ptr %np
  %nend = icmp eq i8 %nc, 0
  br i1 %nend, label %found_at, label %inner_cmp
inner_cmp:
  %hk = add i32 %hi, %k
  %hkp = getelementptr i8, ptr %hay, i32 %hk
  %hkc = load i8, ptr %hkp
  %eq = icmp eq i8 %hkc, %nc
  br i1 %eq, label %inner_step, label %outer_next
inner_step:
  %k_n = add i32 %k, 1
  br label %inner
outer_next:
  %hi_n = add i32 %hi, 1
  br label %outer
found_at:
  ret ptr %hp
not_found:
  ret ptr null
}

define internal void @exit(i32 %c) noreturn {
  unreachable
}

define internal void @_exit(i32 %c) noreturn {
  unreachable
}

define internal i32 @putchar(i32 %c) nounwind { ret i32 %c }
define internal i32 @fflush(ptr %f) nounwind { ret i32 0 }
define internal i32 @printf(ptr %f, ...) nounwind { ret i32 0 }
define internal i32 @snprintf(ptr %b, i32 %n, ptr %f, ...) nounwind {
  %ok = icmp ugt i32 %n, 0
  br i1 %ok, label %z, label %r
z:
  store i8 0, ptr %b
  br label %r
r:
  ret i32 0
}
define internal i32 @write(i32 %fd, ptr %buf, i32 %n) nounwind { ret i32 %n }
define internal i32 @read(i32 %fd, ptr %buf, i32 %n) nounwind { ret i32 0 }
define internal i32 @__wasi_clock_time_get(i32 %id, i64 %p, ptr %out) nounwind { ret i32 0 }
define internal i32 @__wasi_random_get(ptr %buf, i32 %n) nounwind { ret i32 0 }

; Host/Browser memory interop exports
define ptr @up_wasm_alloc(i32 %n) #92 {
  %p = call ptr @malloc(i32 %n)
  ret ptr %p
}

define void @up_wasm_free(ptr %p) #93 {
  call void @free(ptr %p)
  ret void
}

attributes #92 = { "wasm-export-name"="up_wasm_alloc" }
attributes #93 = { "wasm-export-name"="up_wasm_free" }
