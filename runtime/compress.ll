; =============================================================================
; up Built-in Compression Runtime (compress.*)
; Pure portable LLVM 18 IR: CRC-32, Adler-32, RFC 1951 Deflate/Inflate,
; RFC 1950 Zlib, RFC 1952 Gzip, LZ4 Block, RLE, PKZIP, POSIX ustar TAR.
; Zero external library dependencies; 0-byte leak verified.
; =============================================================================

%UpCompUpBytes = type { ptr, i64 }
%UpCompDynBuf = type { ptr, i64, i64 }
%UpCompBitWriter = type { ptr, i64, i32 }
%UpCompBitReader = type { ptr, i64, i64, i64, i32 }
%UpCompHuffTable = type { [16 x i16], [288 x i16] }



@.comp_str = private unnamed_addr constant [37 x i8] c"compress.deflate: compression failed\00", align 1
@.comp_str.1 = private unnamed_addr constant [41 x i8] c"compress.inflate: invalid deflate stream\00", align 1
@.comp_str.2 = private unnamed_addr constant [44 x i8] c"compress.inflateStr: invalid deflate stream\00", align 1
@.comp_str.3 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@.comp_str.4 = private unnamed_addr constant [66 x i8] c"compress.zlibDecompress: invalid zlib stream or Adler-32 mismatch\00", align 1
@.comp_str.5 = private unnamed_addr constant [69 x i8] c"compress.zlibDecompressStr: invalid zlib stream or Adler-32 mismatch\00", align 1
@.comp_str.6 = private unnamed_addr constant [63 x i8] c"compress.gzipDecompress: invalid gzip stream or CRC32 mismatch\00", align 1
@.comp_str.7 = private unnamed_addr constant [66 x i8] c"compress.gzipDecompressStr: invalid gzip stream or CRC32 mismatch\00", align 1
@.comp_str.8 = private unnamed_addr constant [42 x i8] c"compress.lz4Decompress: invalid LZ4 block\00", align 1
@.comp_str.9 = private unnamed_addr constant [45 x i8] c"compress.lz4DecompressStr: invalid LZ4 block\00", align 1
@.comp_str.10 = private unnamed_addr constant [24 x i8] c"compress.rleEncode: oom\00", align 1
@.comp_str.11 = private unnamed_addr constant [38 x i8] c"compress.rleDecode: truncated literal\00", align 1
@.comp_str.12 = private unnamed_addr constant [24 x i8] c"compress.rleDecode: oom\00", align 1
@.comp_str.13 = private unnamed_addr constant [34 x i8] c"compress.rleDecode: truncated run\00", align 1
@.comp_str.14 = private unnamed_addr constant [56 x i8] c"compress.zipPack: names and contents lengths must match\00", align 1
@.comp_str.15 = private unnamed_addr constant [33 x i8] c"compress.zipPack: deflate failed\00", align 1
@.comp_str.16 = private unnamed_addr constant [38 x i8] c"compress.zipList: invalid ZIP archive\00", align 1
@.comp_str.17 = private unnamed_addr constant [44 x i8] c"compress.zipList: corrupt central directory\00", align 1
@.comp_str.18 = private unnamed_addr constant [52 x i8] c"compress.zipList: truncated central directory entry\00", align 1
@.comp_str.19 = private unnamed_addr constant [41 x i8] c"compress.zipExtract: invalid ZIP archive\00", align 1
@.comp_str.20 = private unnamed_addr constant [47 x i8] c"compress.zipExtract: corrupt central directory\00", align 1
@.comp_str.21 = private unnamed_addr constant [37 x i8] c"compress.zipExtract: truncated entry\00", align 1
@.comp_str.22 = private unnamed_addr constant [42 x i8] c"compress.zipExtract: corrupt local header\00", align 1
@.comp_str.23 = private unnamed_addr constant [45 x i8] c"compress.zipExtract: truncated entry payload\00", align 1
@.comp_str.24 = private unnamed_addr constant [36 x i8] c"compress.zipExtract: CRC32 mismatch\00", align 1
@.comp_str.25 = private unnamed_addr constant [47 x i8] c"compress.zipExtract: inflate or CRC32 mismatch\00", align 1
@.comp_str.26 = private unnamed_addr constant [56 x i8] c"compress.zipExtract: unsupported ZIP compression method\00", align 1
@.comp_str.27 = private unnamed_addr constant [37 x i8] c"compress.zipExtract: entry not found\00", align 1
@.comp_str.28 = private unnamed_addr constant [56 x i8] c"compress.tarPack: names and contents lengths must match\00", align 1
@.comp_str.29 = private unnamed_addr constant [8 x i8] c"0000644\00", align 1
@.comp_str.30 = private unnamed_addr constant [8 x i8] c"0000000\00", align 1
@.comp_str.31 = private unnamed_addr constant [6 x i8] c"ustar\00", align 1
@.comp_str.32 = private unnamed_addr constant [41 x i8] c"compress.tarExtract: truncated TAR entry\00", align 1
@.comp_str.33 = private unnamed_addr constant [37 x i8] c"compress.tarExtract: entry not found\00", align 1
@up_comp_tbl_LEN_BASE = internal unnamed_addr constant [29 x i16] [i16 3, i16 4, i16 5, i16 6, i16 7, i16 8, i16 9, i16 10, i16 11, i16 13, i16 15, i16 17, i16 19, i16 23, i16 27, i16 31, i16 35, i16 43, i16 51, i16 59, i16 67, i16 83, i16 99, i16 115, i16 131, i16 163, i16 195, i16 227, i16 258], align 16
@up_comp_tbl_LEN_EXTRA = internal unnamed_addr constant [29 x i8] c"\00\00\00\00\00\00\00\00\01\01\01\01\02\02\02\02\03\03\03\03\04\04\04\04\05\05\05\05\00", align 16
@up_comp_tbl_DIST_BASE = internal unnamed_addr constant [30 x i16] [i16 1, i16 2, i16 3, i16 4, i16 5, i16 7, i16 9, i16 13, i16 17, i16 25, i16 33, i16 49, i16 65, i16 97, i16 129, i16 193, i16 257, i16 385, i16 513, i16 769, i16 1025, i16 1537, i16 2049, i16 3073, i16 4097, i16 6145, i16 8193, i16 12289, i16 16385, i16 24577], align 16
@up_comp_tbl_DIST_EXTRA = internal unnamed_addr constant [30 x i8] c"\00\00\00\00\01\01\02\02\03\03\04\04\05\05\06\06\07\07\08\08\09\09\0A\0A\0B\0B\0C\0C\0D\0D", align 16
@up_comp_tbl_CL_ORDER = internal unnamed_addr constant [19 x i8] c"\10\11\12\00\08\07\09\06\0A\05\0B\04\0C\03\0D\02\0E\01\0F", align 16
@.comp_str.34 = private unnamed_addr constant [30 x i8] c"compress.zlibCompress: failed\00", align 1
@.comp_str.35 = private unnamed_addr constant [37 x i8] c"compress.zlibCompress: out of memory\00", align 1
@__const.gzip_compress_raw.hdr = private unnamed_addr constant [10 x i8] c"\1F\8B\08\00\00\00\00\00\00\FF", align 1
@.comp_str.36 = private unnamed_addr constant [30 x i8] c"compress.gzipCompress: failed\00", align 1
@.comp_str.37 = private unnamed_addr constant [37 x i8] c"compress.gzipCompress: out of memory\00", align 1
@.comp_str.38 = private unnamed_addr constant [18 x i8] c"compress.lz4: oom\00", align 1
@.comp_str.39 = private unnamed_addr constant [61 x i8] c"compress.decompressBounded: invalid stream or limit exceeded\00", align 1
@up_comp_tls_max_out = internal thread_local global i64 268435456, align 8

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_crc32_str(ptr %0) {
  %2 = tail call i64 @strlen(ptr %0)
  %3 = icmp eq i64 %2, 0
  br i1 %3, label %27, label %7

4:                                                ; preds = %14
  %5 = xor i32 %24, -1
  %6 = zext i32 %5 to i64
  br label %27

7:                                                ; preds = %1, %14
  %8 = phi i32 [ %24, %14 ], [ -1, %1 ]
  %9 = phi i64 [ %15, %14 ], [ 0, %1 ]
  %10 = getelementptr inbounds i8, ptr %0, i64 %9
  %11 = load i8, ptr %10, align 1
  %12 = zext i8 %11 to i32
  %13 = xor i32 %8, %12
  br label %17

14:                                               ; preds = %17
  %15 = add nuw i64 %9, 1
  %16 = icmp eq i64 %15, %2
  br i1 %16, label %4, label %7

17:                                               ; preds = %17, %7
  %18 = phi i32 [ %13, %7 ], [ %24, %17 ]
  %19 = phi i32 [ 0, %7 ], [ %25, %17 ]
  %20 = and i32 %18, 1
  %21 = lshr i32 %18, 1
  %22 = icmp eq i32 %20, 0
  %23 = select i1 %22, i32 0, i32 -306674912
  %24 = xor i32 %23, %21
  %25 = add nuw nsw i32 %19, 1
  %26 = icmp eq i32 %25, 8
  br i1 %26, label %14, label %17

27:                                               ; preds = %1, %4
  %28 = phi i64 [ 0, %1 ], [ %6, %4 ]
  ret i64 %28
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_crc32_bytes(i64 %0) {
  %2 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %UpCompUpBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %30, label %10

7:                                                ; preds = %17
  %8 = xor i32 %27, -1
  %9 = zext i32 %8 to i64
  br label %30

10:                                               ; preds = %1, %17
  %11 = phi i32 [ %27, %17 ], [ -1, %1 ]
  %12 = phi i64 [ %18, %17 ], [ 0, %1 ]
  %13 = getelementptr inbounds i8, ptr %3, i64 %12
  %14 = load i8, ptr %13, align 1
  %15 = zext i8 %14 to i32
  %16 = xor i32 %11, %15
  br label %20

17:                                               ; preds = %20
  %18 = add nuw i64 %12, 1
  %19 = icmp eq i64 %18, %5
  br i1 %19, label %7, label %10

20:                                               ; preds = %20, %10
  %21 = phi i32 [ %16, %10 ], [ %27, %20 ]
  %22 = phi i32 [ 0, %10 ], [ %28, %20 ]
  %23 = and i32 %21, 1
  %24 = lshr i32 %21, 1
  %25 = icmp eq i32 %23, 0
  %26 = select i1 %25, i32 0, i32 -306674912
  %27 = xor i32 %26, %24
  %28 = add nuw nsw i32 %22, 1
  %29 = icmp eq i32 %28, 8
  br i1 %29, label %17, label %20

30:                                               ; preds = %1, %7
  %31 = phi i64 [ 0, %1 ], [ %9, %7 ]
  ret i64 %31
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_adler32_str(ptr %0) {
  %2 = tail call i64 @strlen(ptr %0)
  %3 = tail call i32 @up_comp_int_adler32_raw(ptr %0, i64 %2)
  %4 = zext i32 %3 to i64
  ret i64 %4
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: read) uwtable(sync)
define internal i32 @up_comp_int_adler32_raw(ptr nocapture readonly %0, i64 %1) unnamed_addr {
  %3 = icmp eq i64 %1, 0
  br i1 %3, label %35, label %4

4:                                                ; preds = %2, %14
  %5 = phi i64 [ %19, %14 ], [ 0, %2 ]
  %6 = phi i32 [ %18, %14 ], [ 0, %2 ]
  %7 = phi i32 [ %17, %14 ], [ 1, %2 ]
  %8 = sub i64 %1, %5
  %9 = tail call i64 @llvm.umin.i64(i64 %8, i64 5552)
  %10 = icmp eq i64 %5, %1
  br i1 %10, label %14, label %11

11:                                               ; preds = %4
  %12 = getelementptr i8, ptr %0, i64 %5
  %13 = tail call i64 @llvm.umax.i64(i64 %9, i64 1)
  br label %21

14:                                               ; preds = %21, %4
  %15 = phi i32 [ %7, %4 ], [ %28, %21 ]
  %16 = phi i32 [ %6, %4 ], [ %29, %21 ]
  %17 = urem i32 %15, 65521
  %18 = urem i32 %16, 65521
  %19 = add i64 %9, %5
  %20 = icmp ult i64 %19, %1
  br i1 %20, label %4, label %32

21:                                               ; preds = %11, %21
  %22 = phi i64 [ 0, %11 ], [ %30, %21 ]
  %23 = phi i32 [ %6, %11 ], [ %29, %21 ]
  %24 = phi i32 [ %7, %11 ], [ %28, %21 ]
  %25 = getelementptr i8, ptr %12, i64 %22
  %26 = load i8, ptr %25, align 1
  %27 = zext i8 %26 to i32
  %28 = add i32 %24, %27
  %29 = add i32 %28, %23
  %30 = add nuw nsw i64 %22, 1
  %31 = icmp eq i64 %30, %13
  br i1 %31, label %14, label %21

32:                                               ; preds = %14
  %33 = shl nuw i32 %18, 16
  %34 = or disjoint i32 %33, %17
  br label %35

35:                                               ; preds = %32, %2
  %36 = phi i32 [ 1, %2 ], [ %34, %32 ]
  ret i32 %36
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_adler32_bytes(i64 %0) {
  %2 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %UpCompUpBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call i32 @up_comp_int_adler32_raw(ptr %3, i64 %5)
  %7 = zext i32 %6 to i64
  ret i64 %7
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_deflate_bytes(i64 %0, i64 %1) {
  %3 = alloca %UpCompDynBuf, align 8
  %4 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %UpCompUpBytes, ptr %4, i64 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = trunc i64 %1 to i32
  %9 = call i32 @up_comp_int_deflate_raw_buf(ptr %5, i64 %7, i32 %8, ptr nonnull %3)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %3, align 8
  br i1 %10, label %12, label %14

12:                                               ; preds = %2
  call void @free(ptr %11)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str, i32 0, i32 0)
  %13 = call i64 @up_bytes_alloc(i64 0)
  br label %19

14:                                               ; preds = %2
  %15 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = call i64 @up_comp_int_bytes_from_buf(ptr %11, i64 %16)
  %18 = load ptr, ptr %3, align 8
  call void @free(ptr %18)
  br label %19

19:                                               ; preds = %14, %12
  %20 = phi i64 [ %17, %14 ], [ %13, %12 ]
  ret i64 %20
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg)

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_deflate_raw_buf(ptr %0, i64 %1, i32 %2, ptr %3) unnamed_addr {
  %5 = alloca [5 x i8], align 1
  %6 = alloca %UpCompBitWriter, align 8
  %7 = icmp slt i32 %2, 1
  %8 = icmp eq i64 %1, 0
  %9 = or i1 %8, %7
  br i1 %9, label %10, label %39

10:                                               ; preds = %4
  %11 = getelementptr inbounds [5 x i8], ptr %5, i64 0, i64 1
  %12 = getelementptr inbounds [5 x i8], ptr %5, i64 0, i64 2
  %13 = getelementptr inbounds [5 x i8], ptr %5, i64 0, i64 3
  %14 = getelementptr inbounds [5 x i8], ptr %5, i64 0, i64 4
  br label %15

15:                                               ; preds = %10, %37
  %16 = phi i64 [ %19, %37 ], [ 0, %10 ]
  %17 = sub i64 %1, %16
  %18 = call i64 @llvm.umin.i64(i64 %17, i64 65535)
  %19 = add i64 %18, %16
  %20 = icmp uge i64 %19, %1
  %21 = zext i1 %20 to i8
  %22 = trunc i64 %18 to i32
  %23 = xor i32 %22, 65535
  store i8 %21, ptr %5, align 1
  %24 = trunc i64 %18 to i8
  store i8 %24, ptr %11, align 1
  %25 = lshr i64 %18, 8
  %26 = trunc i64 %25 to i8
  store i8 %26, ptr %12, align 1
  %27 = trunc i32 %23 to i8
  store i8 %27, ptr %13, align 1
  %28 = lshr i32 %23, 8
  %29 = trunc i32 %28 to i8
  store i8 %29, ptr %14, align 1
  %30 = call i32 @up_comp_int_db_append(ptr %3, ptr nonnull %5, i64 5)
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %32, label %33

32:                                               ; preds = %15
  br label %300

33:                                               ; preds = %15
  %34 = getelementptr inbounds i8, ptr %0, i64 %16
  %35 = call i32 @up_comp_int_db_append(ptr %3, ptr %34, i64 %18)
  %36 = icmp eq i32 %35, 0
  br i1 %36, label %300, label %37

37:                                               ; preds = %33
  %38 = icmp ult i64 %19, %1
  br i1 %38, label %15, label %300

39:                                               ; preds = %4
  %40 = icmp ult i32 %2, 3
  br i1 %40, label %46, label %41

41:                                               ; preds = %39
  %42 = icmp ult i32 %2, 6
  br i1 %42, label %46, label %43

43:                                               ; preds = %41
  %44 = icmp ult i32 %2, 8
  %45 = select i1 %44, i32 48, i32 128
  br label %46

46:                                               ; preds = %43, %41, %39
  %47 = phi i32 [ 4, %39 ], [ %45, %43 ], [ 16, %41 ]
  %48 = tail call ptr @malloc(i64 131072)
  %49 = tail call ptr @malloc(i64 131072)
  %50 = icmp ne ptr %48, null
  %51 = icmp ne ptr %49, null
  %52 = select i1 %50, i1 %51, i1 false
  br i1 %52, label %59, label %53

53:                                               ; preds = %46
  tail call void @free(ptr %48)
  tail call void @free(ptr %49)
  br label %300

54:                                               ; preds = %59
  store ptr %3, ptr %6, align 8
  %55 = getelementptr inbounds %UpCompBitWriter, ptr %6, i64 0, i32 1
  store i64 0, ptr %55, align 8
  %56 = getelementptr inbounds %UpCompBitWriter, ptr %6, i64 0, i32 2
  store i32 0, ptr %56, align 8
  %57 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 1, i32 1)
  %58 = icmp eq i32 %57, 0
  br i1 %58, label %298, label %64

59:                                               ; preds = %46, %59
  %60 = phi i64 [ %62, %59 ], [ 0, %46 ]
  %61 = getelementptr inbounds i32, ptr %48, i64 %60
  store i32 -1, ptr %61, align 4
  %62 = add nuw nsw i64 %60, 1
  %63 = icmp eq i64 %62, 32768
  br i1 %63, label %54, label %59

64:                                               ; preds = %54
  %65 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 1, i32 2)
  %66 = icmp eq i32 %65, 0
  br i1 %66, label %298, label %70

67:                                               ; preds = %279
  %68 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 0, i32 7)
  %69 = icmp eq i32 %68, 0
  br i1 %69, label %298, label %283

70:                                               ; preds = %64, %279
  %71 = phi i64 [ %281, %279 ], [ 0, %64 ]
  %72 = add i64 %71, 3
  %73 = icmp ugt i64 %72, %1
  br i1 %73, label %273, label %74

74:                                               ; preds = %70
  %75 = getelementptr inbounds i8, ptr %0, i64 %71
  %76 = load i8, ptr %75, align 1
  %77 = zext i8 %76 to i64
  %78 = shl nuw nsw i64 %77, 16
  %79 = getelementptr i8, ptr %75, i64 1
  %80 = load i8, ptr %79, align 1
  %81 = zext i8 %80 to i64
  %82 = shl nuw nsw i64 %81, 8
  %83 = or disjoint i64 %82, %78
  %84 = getelementptr i8, ptr %75, i64 2
  %85 = load i8, ptr %84, align 1
  %86 = zext i8 %85 to i64
  %87 = or disjoint i64 %83, %86
  %88 = mul nuw nsw i64 %87, 2654435761
  %89 = lshr i64 %88, 17
  %90 = and i64 %89, 32767
  %91 = getelementptr inbounds i32, ptr %48, i64 %90
  %92 = load i32, ptr %91, align 4
  %93 = and i64 %71, 32767
  %94 = getelementptr inbounds i32, ptr %49, i64 %93
  store i32 %92, ptr %94, align 4
  %95 = trunc i64 %71 to i32
  store i32 %95, ptr %91, align 4
  %96 = sub i64 %1, %71
  %97 = tail call i64 @llvm.umin.i64(i64 %96, i64 258)
  %98 = icmp ugt i64 %96, 3
  %99 = tail call i64 @llvm.umax.i64(i64 %97, i64 4)
  br label %100

100:                                              ; preds = %157, %74
  %101 = phi i32 [ 0, %74 ], [ %158, %157 ]
  %102 = phi i32 [ 0, %74 ], [ %159, %157 ]
  %103 = phi i32 [ %92, %74 ], [ %160, %157 ]
  %104 = phi i32 [ %47, %74 ], [ %107, %157 ]
  %105 = icmp sgt i32 %103, -1
  br i1 %105, label %106, label %162

106:                                              ; preds = %100
  %107 = add nsw i32 %104, -1
  %108 = icmp sgt i32 %104, 0
  br i1 %108, label %109, label %162

109:                                              ; preds = %106
  %110 = zext nneg i32 %103 to i64
  %111 = sub i64 %71, %110
  %112 = icmp eq i64 %71, %110
  %113 = icmp ugt i64 %111, 32768
  %114 = or i1 %112, %113
  br i1 %114, label %162, label %115

115:                                              ; preds = %109
  %116 = getelementptr i8, ptr %0, i64 %110
  %117 = load i8, ptr %116, align 1
  %118 = load i8, ptr %75, align 1
  %119 = icmp eq i8 %117, %118
  br i1 %119, label %120, label %149

120:                                              ; preds = %115
  %121 = getelementptr i8, ptr %116, i64 1
  %122 = load i8, ptr %121, align 1
  %123 = load i8, ptr %79, align 1
  %124 = icmp eq i8 %122, %123
  br i1 %124, label %125, label %149

125:                                              ; preds = %120
  %126 = getelementptr i8, ptr %116, i64 2
  %127 = load i8, ptr %126, align 1
  %128 = load i8, ptr %84, align 1
  %129 = icmp eq i8 %127, %128
  br i1 %129, label %130, label %149

130:                                              ; preds = %125
  br i1 %98, label %131, label %141

131:                                              ; preds = %130, %138
  %132 = phi i64 [ %139, %138 ], [ 3, %130 ]
  %133 = getelementptr i8, ptr %116, i64 %132
  %134 = load i8, ptr %133, align 1
  %135 = getelementptr i8, ptr %75, i64 %132
  %136 = load i8, ptr %135, align 1
  %137 = icmp eq i8 %134, %136
  br i1 %137, label %138, label %141

138:                                              ; preds = %131
  %139 = add nuw nsw i64 %132, 1
  %140 = icmp eq i64 %139, %99
  br i1 %140, label %141, label %131

141:                                              ; preds = %131, %138, %130
  %142 = phi i64 [ 3, %130 ], [ %99, %138 ], [ %132, %131 ]
  %143 = zext i32 %101 to i64
  %144 = icmp ugt i64 %142, %143
  br i1 %144, label %145, label %149

145:                                              ; preds = %141
  %146 = trunc i64 %142 to i32
  %147 = trunc i64 %111 to i32
  %148 = icmp eq i64 %142, %97
  br i1 %148, label %157, label %149

149:                                              ; preds = %141, %145, %125, %120, %115
  %150 = phi i32 [ %146, %145 ], [ %101, %125 ], [ %101, %120 ], [ %101, %115 ], [ %101, %141 ]
  %151 = phi i32 [ %147, %145 ], [ %102, %125 ], [ %102, %120 ], [ %102, %115 ], [ %102, %141 ]
  %152 = and i32 %103, 32767
  %153 = zext nneg i32 %152 to i64
  %154 = getelementptr inbounds i32, ptr %49, i64 %153
  %155 = load i32, ptr %154, align 4
  %156 = icmp slt i32 %155, %103
  br i1 %156, label %157, label %162

157:                                              ; preds = %149, %145
  %158 = phi i32 [ %146, %145 ], [ %150, %149 ]
  %159 = phi i32 [ %147, %145 ], [ %151, %149 ]
  %160 = phi i32 [ %103, %145 ], [ %155, %149 ]
  %161 = phi i1 [ false, %145 ], [ true, %149 ]
  br i1 %161, label %100, label %162

162:                                              ; preds = %109, %149, %106, %100, %157
  %163 = phi i32 [ %158, %157 ], [ %101, %106 ], [ %101, %100 ], [ %101, %109 ], [ %150, %149 ]
  %164 = phi i32 [ %159, %157 ], [ %102, %106 ], [ %102, %100 ], [ %102, %109 ], [ %151, %149 ]
  %165 = icmp ugt i32 %163, 2
  br i1 %165, label %166, label %273

166:                                              ; preds = %162
  %167 = icmp eq i32 %163, 258
  br i1 %167, label %179, label %168

168:                                              ; preds = %166, %171
  %169 = phi i64 [ %172, %171 ], [ 0, %166 ]
  %170 = icmp eq i64 %169, 27
  br i1 %170, label %179, label %171

171:                                              ; preds = %168
  %172 = add nuw nsw i64 %169, 1
  %173 = getelementptr inbounds [29 x i16], ptr @up_comp_tbl_LEN_BASE, i64 0, i64 %172
  %174 = load i16, ptr %173, align 2
  %175 = zext i16 %174 to i32
  %176 = icmp ult i32 %163, %175
  br i1 %176, label %177, label %168

177:                                              ; preds = %171
  %178 = trunc i64 %169 to i32
  br label %179

179:                                              ; preds = %168, %177, %166
  %180 = phi i32 [ 28, %166 ], [ %178, %177 ], [ 27, %168 ]
  %181 = add nuw nsw i32 %180, 257
  %182 = call i32 @up_comp_int_emit_fixed_lit(ptr nonnull %6, i32 %181)
  %183 = icmp eq i32 %182, 0
  br i1 %183, label %298, label %184

184:                                              ; preds = %179
  %185 = zext nneg i32 %180 to i64
  %186 = add nsw i64 %185, -28
  %187 = icmp ult i64 %186, -20
  br i1 %187, label %198, label %188

188:                                              ; preds = %184
  %189 = getelementptr inbounds [29 x i8], ptr @up_comp_tbl_LEN_EXTRA, i64 0, i64 %185
  %190 = load i8, ptr %189, align 1
  %191 = zext i8 %190 to i32
  %192 = getelementptr inbounds [29 x i16], ptr @up_comp_tbl_LEN_BASE, i64 0, i64 %185
  %193 = load i16, ptr %192, align 2
  %194 = zext i16 %193 to i32
  %195 = sub i32 %163, %194
  %196 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 %195, i32 %191)
  %197 = icmp eq i32 %196, 0
  br i1 %197, label %298, label %198

198:                                              ; preds = %188, %184
  br label %199

199:                                              ; preds = %198, %202
  %200 = phi i64 [ %203, %202 ], [ 0, %198 ]
  %201 = icmp eq i64 %200, 29
  br i1 %201, label %210, label %202

202:                                              ; preds = %199
  %203 = add nuw nsw i64 %200, 1
  %204 = getelementptr inbounds [30 x i16], ptr @up_comp_tbl_DIST_BASE, i64 0, i64 %203
  %205 = load i16, ptr %204, align 2
  %206 = zext i16 %205 to i32
  %207 = icmp ult i32 %164, %206
  br i1 %207, label %208, label %199

208:                                              ; preds = %202
  %209 = trunc i64 %200 to i32
  br label %210

210:                                              ; preds = %199, %208
  %211 = phi i32 [ %209, %208 ], [ 29, %199 ]
  br label %212

212:                                              ; preds = %212, %210
  %213 = phi i32 [ %220, %212 ], [ 0, %210 ]
  %214 = phi i32 [ %218, %212 ], [ 0, %210 ]
  %215 = phi i32 [ %219, %212 ], [ %211, %210 ]
  %216 = shl i32 %214, 1
  %217 = and i32 %215, 1
  %218 = or disjoint i32 %217, %216
  %219 = lshr i32 %215, 1
  %220 = add nuw nsw i32 %213, 1
  %221 = icmp eq i32 %220, 5
  br i1 %221, label %222, label %212

222:                                              ; preds = %212
  %223 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 %218, i32 5)
  %224 = icmp eq i32 %223, 0
  br i1 %224, label %298, label %225

225:                                              ; preds = %222
  %226 = icmp ult i32 %211, 4
  br i1 %226, label %238, label %227

227:                                              ; preds = %225
  %228 = zext nneg i32 %211 to i64
  %229 = getelementptr inbounds [30 x i8], ptr @up_comp_tbl_DIST_EXTRA, i64 0, i64 %228
  %230 = load i8, ptr %229, align 1
  %231 = zext i8 %230 to i32
  %232 = getelementptr inbounds [30 x i16], ptr @up_comp_tbl_DIST_BASE, i64 0, i64 %228
  %233 = load i16, ptr %232, align 2
  %234 = zext i16 %233 to i32
  %235 = sub i32 %164, %234
  %236 = call i32 @up_comp_int_bw_put(ptr nonnull %6, i32 %235, i32 %231)
  %237 = icmp eq i32 %236, 0
  br i1 %237, label %298, label %238

238:                                              ; preds = %227, %225
  %239 = tail call i32 @llvm.umax.i32(i32 %163, i32 2)
  %240 = zext i32 %239 to i64
  br label %243

241:                                              ; preds = %270
  %242 = zext i32 %163 to i64
  br label %279

243:                                              ; preds = %238, %270
  %244 = phi i64 [ 1, %238 ], [ %271, %270 ]
  %245 = add i64 %71, %244
  %246 = add i64 %245, 3
  %247 = icmp ugt i64 %246, %1
  br i1 %247, label %270, label %248

248:                                              ; preds = %243
  %249 = getelementptr inbounds i8, ptr %0, i64 %245
  %250 = load i8, ptr %249, align 1
  %251 = zext i8 %250 to i64
  %252 = shl nuw nsw i64 %251, 16
  %253 = getelementptr i8, ptr %249, i64 1
  %254 = load i8, ptr %253, align 1
  %255 = zext i8 %254 to i64
  %256 = shl nuw nsw i64 %255, 8
  %257 = or disjoint i64 %256, %252
  %258 = getelementptr i8, ptr %249, i64 2
  %259 = load i8, ptr %258, align 1
  %260 = zext i8 %259 to i64
  %261 = or disjoint i64 %257, %260
  %262 = mul nuw nsw i64 %261, 2654435761
  %263 = lshr i64 %262, 17
  %264 = and i64 %263, 32767
  %265 = getelementptr inbounds i32, ptr %48, i64 %264
  %266 = load i32, ptr %265, align 4
  %267 = and i64 %245, 32767
  %268 = getelementptr inbounds i32, ptr %49, i64 %267
  store i32 %266, ptr %268, align 4
  %269 = trunc i64 %245 to i32
  store i32 %269, ptr %265, align 4
  br label %270

270:                                              ; preds = %248, %243
  %271 = add nuw nsw i64 %244, 1
  %272 = icmp eq i64 %271, %240
  br i1 %272, label %241, label %243

273:                                              ; preds = %70, %162
  %274 = getelementptr inbounds i8, ptr %0, i64 %71
  %275 = load i8, ptr %274, align 1
  %276 = zext i8 %275 to i32
  %277 = call i32 @up_comp_int_emit_fixed_lit(ptr nonnull %6, i32 %276)
  %278 = icmp eq i32 %277, 0
  br i1 %278, label %298, label %279

279:                                              ; preds = %241, %273
  %280 = phi i64 [ %242, %241 ], [ 1, %273 ]
  %281 = add i64 %280, %71
  %282 = icmp ult i64 %281, %1
  br i1 %282, label %70, label %67

283:                                              ; preds = %67
  %284 = load i32, ptr %56, align 8
  %285 = icmp sgt i32 %284, 0
  br i1 %285, label %286, label %298

286:                                              ; preds = %283
  %287 = load ptr, ptr %6, align 8
  %288 = load i64, ptr %55, align 8
  %289 = tail call i32 @up_comp_int_db_reserve(ptr %287, i64 1)
  %290 = icmp eq i32 %289, 0
  br i1 %290, label %298, label %291

291:                                              ; preds = %286
  %292 = trunc i64 %288 to i8
  %293 = load ptr, ptr %287, align 8
  %294 = getelementptr inbounds %UpCompDynBuf, ptr %287, i64 0, i32 1
  %295 = load i64, ptr %294, align 8
  %296 = add i64 %295, 1
  store i64 %296, ptr %294, align 8
  %297 = getelementptr inbounds i8, ptr %293, i64 %295
  store i8 %292, ptr %297, align 1
  br label %298

298:                                              ; preds = %273, %227, %222, %188, %179, %67, %283, %286, %291, %54, %64
  %299 = phi i32 [ 0, %64 ], [ 0, %54 ], [ 0, %67 ], [ 1, %291 ], [ 1, %283 ], [ 0, %286 ], [ 0, %179 ], [ 0, %188 ], [ 0, %222 ], [ 0, %227 ], [ 0, %273 ]
  tail call void @free(ptr nonnull %48)
  tail call void @free(ptr nonnull %49)
  br label %300

300:                                              ; preds = %33, %37, %32, %53, %298
  %301 = phi i32 [ %299, %298 ], [ 0, %53 ], [ 0, %32 ], [ 1, %37 ], [ 0, %33 ]
  ret i32 %301
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_int_bytes_from_buf(ptr %0, i64 %1) unnamed_addr {
  %3 = tail call i64 @up_bytes_alloc(i64 %1)
  %4 = icmp sgt i64 %1, 0
  %5 = icmp ne ptr %0, null
  %6 = and i1 %5, %4
  br i1 %6, label %7, label %11

7:                                                ; preds = %2
  %8 = tail call ptr @up_deref(i64 %3, i32 2147483620, i32 0, i32 0)
  %9 = load ptr, ptr %8, align 8
  %10 = tail call ptr @memcpy(ptr %9, ptr nonnull %0, i64 %1)
  br label %11

11:                                               ; preds = %7, %2
  ret i64 %3
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_deflate_str(ptr %0, i64 %1) {
  %3 = alloca %UpCompDynBuf, align 8
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %4 = tail call i64 @strlen(ptr %0)
  %5 = trunc i64 %1 to i32
  %6 = call i32 @up_comp_int_deflate_raw_buf(ptr %0, i64 %4, i32 %5, ptr nonnull %3)
  %7 = icmp eq i32 %6, 0
  %8 = load ptr, ptr %3, align 8
  br i1 %7, label %9, label %11

9:                                                ; preds = %2
  call void @free(ptr %8)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str, i32 0, i32 0)
  %10 = call i64 @up_bytes_alloc(i64 0)
  br label %16

11:                                               ; preds = %2
  %12 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = call i64 @up_comp_int_bytes_from_buf(ptr %8, i64 %13)
  %15 = load ptr, ptr %3, align 8
  call void @free(ptr %15)
  br label %16

16:                                               ; preds = %11, %9
  %17 = phi i64 [ %14, %11 ], [ %10, %9 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_inflate_bounded(i64 %0, i64 %max_in) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %neg = icmp slt i64 %max_in, 0
  %cl0 = select i1 %neg, i64 0, i64 %max_in
  %gtmax = icmp ugt i64 %cl0, 268435456
  %lim = select i1 %gtmax, i64 268435456, i64 %cl0
  %prev = load i64, ptr @up_comp_tls_max_out, align 8
  store i64 %lim, ptr @up_comp_tls_max_out, align 8
  %7 = call i32 @up_comp_int_inflate_raw_buf(ptr %4, i64 %6, ptr nonnull %2, ptr null)
  store i64 %prev, ptr @up_comp_tls_max_out, align 8
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.39, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zlib_decompress_bounded(i64 %0, i64 %max_in) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %neg = icmp slt i64 %max_in, 0
  %cl0 = select i1 %neg, i64 0, i64 %max_in
  %gtmax = icmp ugt i64 %cl0, 268435456
  %lim = select i1 %gtmax, i64 268435456, i64 %cl0
  %prev = load i64, ptr @up_comp_tls_max_out, align 8
  store i64 %lim, ptr @up_comp_tls_max_out, align 8
  %7 = call i32 @up_comp_int_zlib_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  store i64 %prev, ptr @up_comp_tls_max_out, align 8
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.39, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_gzip_decompress_bounded(i64 %0, i64 %max_in) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %neg = icmp slt i64 %max_in, 0
  %cl0 = select i1 %neg, i64 0, i64 %max_in
  %gtmax = icmp ugt i64 %cl0, 268435456
  %lim = select i1 %gtmax, i64 268435456, i64 %cl0
  %prev = load i64, ptr @up_comp_tls_max_out, align 8
  store i64 %lim, ptr @up_comp_tls_max_out, align 8
  %7 = call i32 @up_comp_int_gzip_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  store i64 %prev, ptr @up_comp_tls_max_out, align 8
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.39, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_inflate_bytes(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_inflate_raw_buf(ptr %4, i64 %6, ptr nonnull %2, ptr null)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.1, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:                                               ; preds = %1
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:                                               ; preds = %12, %10
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_inflate_raw_buf(ptr %0, i64 %1, ptr nocapture %2, ptr writeonly %3) unnamed_addr {
  %5 = alloca %UpCompBitReader, align 8
  %6 = alloca %UpCompHuffTable, align 2
  %7 = alloca %UpCompHuffTable, align 2
  %8 = alloca [320 x i8], align 16
  %9 = alloca [19 x i8], align 16
  %10 = alloca %UpCompHuffTable, align 2
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
  %14 = getelementptr inbounds %UpCompBitReader, ptr %5, i64 0, i32 1
  store i64 %1, ptr %14, align 8
  %15 = getelementptr inbounds %UpCompBitReader, ptr %5, i64 0, i32 2
  store i64 0, ptr %15, align 8
  %16 = getelementptr inbounds %UpCompBitReader, ptr %5, i64 0, i32 3
  store i64 0, ptr %16, align 8
  %17 = getelementptr inbounds %UpCompBitReader, ptr %5, i64 0, i32 4
  store i32 0, ptr %17, align 8
  %18 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  br label %21

19:                                               ; preds = %726
  %20 = load i32, ptr %17, align 8
  br label %21

21:                                               ; preds = %19, %4
  %22 = phi i32 [ %20, %19 ], [ 0, %4 ]
  %23 = icmp slt i32 %22, 1
  br i1 %23, label %26, label %24

24:                                               ; preds = %21
  %25 = load i64, ptr %16, align 8
  br label %46

26:                                               ; preds = %21
  %27 = load i64, ptr %14, align 8
  %28 = load i64, ptr %15, align 8
  %29 = load i64, ptr %16, align 8
  %30 = load ptr, ptr %5, align 8
  br label %31

31:                                               ; preds = %36, %26
  %32 = phi i64 [ %29, %26 ], [ %43, %36 ]
  %33 = phi i64 [ %28, %26 ], [ %37, %36 ]
  %34 = phi i32 [ %22, %26 ], [ %44, %36 ]
  %35 = icmp ult i64 %33, %27
  br i1 %35, label %36, label %737

36:                                               ; preds = %31
  %37 = add nuw i64 %33, 1
  store i64 %37, ptr %15, align 8
  %38 = getelementptr inbounds i8, ptr %30, i64 %33
  %39 = load i8, ptr %38, align 1
  %40 = zext i8 %39 to i64
  %41 = zext nneg i32 %34 to i64
  %42 = shl i64 %40, %41
  %43 = or i64 %42, %32
  store i64 %43, ptr %16, align 8
  %44 = add nsw i32 %34, 8
  store i32 %44, ptr %17, align 8
  %45 = icmp slt i32 %34, -7
  br i1 %45, label %31, label %46

46:                                               ; preds = %36, %24
  %47 = phi i32 [ %22, %24 ], [ %44, %36 ]
  %48 = phi i64 [ %25, %24 ], [ %43, %36 ]
  %49 = lshr i64 %48, 1
  store i64 %49, ptr %16, align 8
  %50 = add nsw i32 %47, -1
  store i32 %50, ptr %17, align 8
  %51 = icmp ult i32 %47, 3
  br i1 %51, label %52, label %71

52:                                               ; preds = %46
  %53 = load i64, ptr %14, align 8
  %54 = load i64, ptr %15, align 8
  %55 = load ptr, ptr %5, align 8
  br label %56

56:                                               ; preds = %61, %52
  %57 = phi i64 [ %49, %52 ], [ %68, %61 ]
  %58 = phi i64 [ %54, %52 ], [ %62, %61 ]
  %59 = phi i32 [ %50, %52 ], [ %69, %61 ]
  %60 = icmp ult i64 %58, %53
  br i1 %60, label %61, label %737

61:                                               ; preds = %56
  %62 = add nuw i64 %58, 1
  store i64 %62, ptr %15, align 8
  %63 = getelementptr inbounds i8, ptr %55, i64 %58
  %64 = load i8, ptr %63, align 1
  %65 = zext i8 %64 to i64
  %66 = zext nneg i32 %59 to i64
  %67 = shl i64 %65, %66
  %68 = or i64 %67, %57
  store i64 %68, ptr %16, align 8
  %69 = add nsw i32 %59, 8
  store i32 %69, ptr %17, align 8
  %70 = icmp slt i32 %59, -6
  br i1 %70, label %56, label %71

71:                                               ; preds = %61, %46
  %72 = phi i32 [ %50, %46 ], [ %69, %61 ]
  %73 = phi i64 [ %49, %46 ], [ %68, %61 ]
  %74 = trunc i64 %73 to i32
  %75 = and i32 %74, 3
  %76 = lshr i64 %73, 2
  store i64 %76, ptr %16, align 8
  %77 = add nsw i32 %72, -2
  store i32 %77, ptr %17, align 8
  switch i32 %75, label %234 [
    i32 0, label %78
    i32 3, label %737
  ]

78:                                               ; preds = %71
  %79 = and i32 %77, 7
  %80 = zext nneg i32 %79 to i64
  %81 = lshr i64 %76, %80
  store i64 %81, ptr %16, align 8
  %82 = and i32 %77, -8
  store i32 %82, ptr %17, align 8
  %83 = icmp eq i32 %82, 0
  br i1 %83, label %84, label %95

84:                                               ; preds = %78
  %85 = load i64, ptr %15, align 8
  %86 = load i64, ptr %14, align 8
  %87 = icmp ult i64 %85, %86
  br i1 %87, label %88, label %737

88:                                               ; preds = %84
  %89 = load ptr, ptr %5, align 8
  %90 = add nuw i64 %85, 1
  store i64 %90, ptr %15, align 8
  %91 = getelementptr inbounds i8, ptr %89, i64 %85
  %92 = load i8, ptr %91, align 1
  %93 = zext i8 %92 to i64
  %94 = or i64 %81, %93
  store i64 %94, ptr %16, align 8
  store i32 8, ptr %17, align 8
  br label %95

95:                                               ; preds = %88, %78
  %96 = phi i32 [ %82, %78 ], [ 8, %88 ]
  %97 = phi i64 [ %81, %78 ], [ %94, %88 ]
  %98 = trunc i64 %97 to i32
  %99 = and i32 %98, 255
  %100 = lshr i64 %97, 8
  store i64 %100, ptr %16, align 8
  %101 = add nsw i32 %96, -8
  store i32 %101, ptr %17, align 8
  %102 = icmp ult i32 %96, 16
  br i1 %102, label %103, label %122

103:                                              ; preds = %95
  %104 = load i64, ptr %14, align 8
  %105 = load i64, ptr %15, align 8
  %106 = load ptr, ptr %5, align 8
  br label %107

107:                                              ; preds = %112, %103
  %108 = phi i64 [ %100, %103 ], [ %119, %112 ]
  %109 = phi i64 [ %105, %103 ], [ %113, %112 ]
  %110 = phi i32 [ %101, %103 ], [ %120, %112 ]
  %111 = icmp ult i64 %109, %104
  br i1 %111, label %112, label %737

112:                                              ; preds = %107
  %113 = add nuw i64 %109, 1
  store i64 %113, ptr %15, align 8
  %114 = getelementptr inbounds i8, ptr %106, i64 %109
  %115 = load i8, ptr %114, align 1
  %116 = zext i8 %115 to i64
  %117 = zext nneg i32 %110 to i64
  %118 = shl i64 %116, %117
  %119 = or i64 %118, %108
  store i64 %119, ptr %16, align 8
  %120 = add nsw i32 %110, 8
  store i32 %120, ptr %17, align 8
  %121 = icmp slt i32 %110, 0
  br i1 %121, label %107, label %122

122:                                              ; preds = %112, %95
  %123 = phi i32 [ %101, %95 ], [ %120, %112 ]
  %124 = phi i64 [ %100, %95 ], [ %119, %112 ]
  %125 = trunc i64 %124 to i32
  %126 = lshr i64 %124, 8
  store i64 %126, ptr %16, align 8
  %127 = add nsw i32 %123, -8
  store i32 %127, ptr %17, align 8
  %128 = icmp ult i32 %123, 16
  br i1 %128, label %129, label %148

129:                                              ; preds = %122
  %130 = load i64, ptr %14, align 8
  %131 = load i64, ptr %15, align 8
  %132 = load ptr, ptr %5, align 8
  br label %133

133:                                              ; preds = %138, %129
  %134 = phi i64 [ %126, %129 ], [ %145, %138 ]
  %135 = phi i64 [ %131, %129 ], [ %139, %138 ]
  %136 = phi i32 [ %127, %129 ], [ %146, %138 ]
  %137 = icmp ult i64 %135, %130
  br i1 %137, label %138, label %737

138:                                              ; preds = %133
  %139 = add nuw i64 %135, 1
  store i64 %139, ptr %15, align 8
  %140 = getelementptr inbounds i8, ptr %132, i64 %135
  %141 = load i8, ptr %140, align 1
  %142 = zext i8 %141 to i64
  %143 = zext nneg i32 %136 to i64
  %144 = shl i64 %142, %143
  %145 = or i64 %144, %134
  store i64 %145, ptr %16, align 8
  %146 = add nsw i32 %136, 8
  store i32 %146, ptr %17, align 8
  %147 = icmp slt i32 %136, 0
  br i1 %147, label %133, label %148

148:                                              ; preds = %138, %122
  %149 = phi i32 [ %127, %122 ], [ %146, %138 ]
  %150 = phi i64 [ %126, %122 ], [ %145, %138 ]
  %151 = trunc i64 %150 to i32
  %152 = and i32 %151, 255
  %153 = lshr i64 %150, 8
  store i64 %153, ptr %16, align 8
  %154 = add nsw i32 %149, -8
  store i32 %154, ptr %17, align 8
  %155 = icmp ult i32 %149, 16
  br i1 %155, label %156, label %175

156:                                              ; preds = %148
  %157 = load i64, ptr %14, align 8
  %158 = load i64, ptr %15, align 8
  %159 = load ptr, ptr %5, align 8
  br label %160

160:                                              ; preds = %165, %156
  %161 = phi i64 [ %153, %156 ], [ %172, %165 ]
  %162 = phi i64 [ %158, %156 ], [ %166, %165 ]
  %163 = phi i32 [ %154, %156 ], [ %173, %165 ]
  %164 = icmp ult i64 %162, %157
  br i1 %164, label %165, label %737

165:                                              ; preds = %160
  %166 = add nuw i64 %162, 1
  store i64 %166, ptr %15, align 8
  %167 = getelementptr inbounds i8, ptr %159, i64 %162
  %168 = load i8, ptr %167, align 1
  %169 = zext i8 %168 to i64
  %170 = zext nneg i32 %163 to i64
  %171 = shl i64 %169, %170
  %172 = or i64 %171, %161
  store i64 %172, ptr %16, align 8
  %173 = add nsw i32 %163, 8
  store i32 %173, ptr %17, align 8
  %174 = icmp slt i32 %163, 0
  br i1 %174, label %160, label %175

175:                                              ; preds = %165, %148
  %176 = phi i32 [ %154, %148 ], [ %173, %165 ]
  %177 = phi i64 [ %153, %148 ], [ %172, %165 ]
  %178 = trunc i64 %177 to i32
  %179 = lshr i64 %177, 8
  store i64 %179, ptr %16, align 8
  %180 = add nsw i32 %176, -8
  store i32 %180, ptr %17, align 8
  %181 = shl i32 %125, 8
  %182 = and i32 %181, 65280
  %183 = or disjoint i32 %182, %99
  %184 = shl i32 %178, 8
  %185 = and i32 %184, 65280
  %186 = or disjoint i32 %185, %152
  %187 = xor i32 %186, %183
  %188 = icmp eq i32 %187, 65535
  br i1 %188, label %189, label %737

189:                                              ; preds = %175
  %190 = icmp eq i32 %183, 0
  br i1 %190, label %726, label %191

191:                                              ; preds = %189
  %192 = trunc i32 %183 to i16
  br label %193

193:                                              ; preds = %191, %226
  %194 = phi i16 [ %232, %226 ], [ 0, %191 ]
  %195 = load i32, ptr %17, align 8
  %196 = icmp slt i32 %195, 8
  br i1 %196, label %199, label %197

197:                                              ; preds = %193
  %198 = load i64, ptr %16, align 8
  br label %219

199:                                              ; preds = %193
  %200 = load i64, ptr %14, align 8
  %201 = load i64, ptr %15, align 8
  %202 = load i64, ptr %16, align 8
  %203 = load ptr, ptr %5, align 8
  br label %204

204:                                              ; preds = %209, %199
  %205 = phi i64 [ %202, %199 ], [ %216, %209 ]
  %206 = phi i64 [ %201, %199 ], [ %210, %209 ]
  %207 = phi i32 [ %195, %199 ], [ %217, %209 ]
  %208 = icmp ult i64 %206, %200
  br i1 %208, label %209, label %737

209:                                              ; preds = %204
  %210 = add nuw i64 %206, 1
  store i64 %210, ptr %15, align 8
  %211 = getelementptr inbounds i8, ptr %203, i64 %206
  %212 = load i8, ptr %211, align 1
  %213 = zext i8 %212 to i64
  %214 = zext nneg i32 %207 to i64
  %215 = shl i64 %213, %214
  %216 = or i64 %215, %205
  store i64 %216, ptr %16, align 8
  %217 = add nsw i32 %207, 8
  store i32 %217, ptr %17, align 8
  %218 = icmp slt i32 %207, 0
  br i1 %218, label %204, label %219

219:                                              ; preds = %209, %197
  %220 = phi i32 [ %195, %197 ], [ %217, %209 ]
  %221 = phi i64 [ %198, %197 ], [ %216, %209 ]
  %222 = lshr i64 %221, 8
  store i64 %222, ptr %16, align 8
  %223 = add nsw i32 %220, -8
  store i32 %223, ptr %17, align 8
  %224 = tail call i32 @up_comp_int_db_reserve(ptr %2, i64 1)
  %225 = icmp eq i32 %224, 0
  br i1 %225, label %737, label %226

226:                                              ; preds = %219
  %227 = trunc i64 %221 to i8
  %228 = load ptr, ptr %2, align 8
  %229 = load i64, ptr %18, align 8
  %230 = add i64 %229, 1
  store i64 %230, ptr %18, align 8
  %231 = getelementptr inbounds i8, ptr %228, i64 %229
  store i8 %227, ptr %231, align 1
  %232 = add nuw i16 %194, 1
  %233 = icmp ult i16 %232, %192
  br i1 %233, label %193, label %726

234:                                              ; preds = %71
  %235 = icmp eq i32 %75, 1
  br i1 %235, label %236, label %267

236:                                              ; preds = %234, %236
  %237 = phi i64 [ %239, %236 ], [ 0, %234 ]
  %238 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %237
  store i8 8, ptr %238, align 1
  %239 = add nuw nsw i64 %237, 1
  %240 = icmp eq i64 %239, 144
  br i1 %240, label %241, label %236

241:                                              ; preds = %236, %241
  %242 = phi i64 [ %244, %241 ], [ 144, %236 ]
  %243 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %242
  store i8 9, ptr %243, align 1
  %244 = add nuw nsw i64 %242, 1
  %245 = icmp eq i64 %244, 256
  br i1 %245, label %246, label %241

246:                                              ; preds = %241, %246
  %247 = phi i64 [ %249, %246 ], [ 256, %241 ]
  %248 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %247
  store i8 7, ptr %248, align 1
  %249 = add nuw nsw i64 %247, 1
  %250 = icmp eq i64 %249, 280
  br i1 %250, label %254, label %246

251:                                              ; preds = %254
  %252 = call i32 @up_comp_int_huff_build(ptr nonnull %6, ptr nonnull %8, i32 288)
  %253 = icmp eq i32 %252, 0
  br i1 %253, label %724, label %262

254:                                              ; preds = %246, %254
  %255 = phi i64 [ %257, %254 ], [ 280, %246 ]
  %256 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %255
  store i8 8, ptr %256, align 1
  %257 = add nuw nsw i64 %255, 1
  %258 = icmp eq i64 %257, 288
  br i1 %258, label %251, label %254

259:                                              ; preds = %262
  %260 = call i32 @up_comp_int_huff_build(ptr nonnull %7, ptr nonnull %8, i32 30)
  %261 = icmp eq i32 %260, 0
  br i1 %261, label %724, label %576

262:                                              ; preds = %251, %262
  %263 = phi i64 [ %265, %262 ], [ 0, %251 ]
  %264 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %263
  store i8 5, ptr %264, align 1
  %265 = add nuw nsw i64 %263, 1
  %266 = icmp eq i64 %265, 30
  br i1 %266, label %259, label %262

267:                                              ; preds = %234
  %268 = icmp ult i32 %72, 7
  br i1 %268, label %269, label %288

269:                                              ; preds = %267
  %270 = load i64, ptr %14, align 8
  %271 = load i64, ptr %15, align 8
  %272 = load ptr, ptr %5, align 8
  br label %273

273:                                              ; preds = %278, %269
  %274 = phi i64 [ %76, %269 ], [ %285, %278 ]
  %275 = phi i64 [ %271, %269 ], [ %279, %278 ]
  %276 = phi i32 [ %77, %269 ], [ %286, %278 ]
  %277 = icmp ult i64 %275, %270
  br i1 %277, label %278, label %724

278:                                              ; preds = %273
  %279 = add nuw i64 %275, 1
  store i64 %279, ptr %15, align 8
  %280 = getelementptr inbounds i8, ptr %272, i64 %275
  %281 = load i8, ptr %280, align 1
  %282 = zext i8 %281 to i64
  %283 = zext nneg i32 %276 to i64
  %284 = shl i64 %282, %283
  %285 = or i64 %284, %274
  store i64 %285, ptr %16, align 8
  %286 = add nsw i32 %276, 8
  store i32 %286, ptr %17, align 8
  %287 = icmp slt i32 %276, -3
  br i1 %287, label %273, label %288

288:                                              ; preds = %278, %267
  %289 = phi i32 [ %77, %267 ], [ %286, %278 ]
  %290 = phi i64 [ %76, %267 ], [ %285, %278 ]
  %291 = trunc i64 %290 to i32
  %292 = and i32 %291, 31
  %293 = lshr i64 %290, 5
  store i64 %293, ptr %16, align 8
  %294 = add nsw i32 %289, -5
  store i32 %294, ptr %17, align 8
  %295 = icmp ult i32 %289, 10
  br i1 %295, label %296, label %315

296:                                              ; preds = %288
  %297 = load i64, ptr %14, align 8
  %298 = load i64, ptr %15, align 8
  %299 = load ptr, ptr %5, align 8
  br label %300

300:                                              ; preds = %305, %296
  %301 = phi i64 [ %293, %296 ], [ %312, %305 ]
  %302 = phi i64 [ %298, %296 ], [ %306, %305 ]
  %303 = phi i32 [ %294, %296 ], [ %313, %305 ]
  %304 = icmp ult i64 %302, %297
  br i1 %304, label %305, label %724

305:                                              ; preds = %300
  %306 = add nuw i64 %302, 1
  store i64 %306, ptr %15, align 8
  %307 = getelementptr inbounds i8, ptr %299, i64 %302
  %308 = load i8, ptr %307, align 1
  %309 = zext i8 %308 to i64
  %310 = zext nneg i32 %303 to i64
  %311 = shl i64 %309, %310
  %312 = or i64 %311, %301
  store i64 %312, ptr %16, align 8
  %313 = add nsw i32 %303, 8
  store i32 %313, ptr %17, align 8
  %314 = icmp slt i32 %303, -3
  br i1 %314, label %300, label %315

315:                                              ; preds = %305, %288
  %316 = phi i32 [ %294, %288 ], [ %313, %305 ]
  %317 = phi i64 [ %293, %288 ], [ %312, %305 ]
  %318 = trunc i64 %317 to i32
  %319 = and i32 %318, 31
  %320 = lshr i64 %317, 5
  store i64 %320, ptr %16, align 8
  %321 = add nsw i32 %316, -5
  store i32 %321, ptr %17, align 8
  %322 = icmp ult i32 %316, 9
  br i1 %322, label %323, label %342

323:                                              ; preds = %315
  %324 = load i64, ptr %14, align 8
  %325 = load i64, ptr %15, align 8
  %326 = load ptr, ptr %5, align 8
  br label %327

327:                                              ; preds = %332, %323
  %328 = phi i64 [ %320, %323 ], [ %339, %332 ]
  %329 = phi i64 [ %325, %323 ], [ %333, %332 ]
  %330 = phi i32 [ %321, %323 ], [ %340, %332 ]
  %331 = icmp ult i64 %329, %324
  br i1 %331, label %332, label %724

332:                                              ; preds = %327
  %333 = add nuw i64 %329, 1
  store i64 %333, ptr %15, align 8
  %334 = getelementptr inbounds i8, ptr %326, i64 %329
  %335 = load i8, ptr %334, align 1
  %336 = zext i8 %335 to i64
  %337 = zext nneg i32 %330 to i64
  %338 = shl i64 %336, %337
  %339 = or i64 %338, %328
  store i64 %339, ptr %16, align 8
  %340 = add nsw i32 %330, 8
  store i32 %340, ptr %17, align 8
  %341 = icmp slt i32 %330, -4
  br i1 %341, label %327, label %342

342:                                              ; preds = %332, %315
  %343 = phi i32 [ %321, %315 ], [ %340, %332 ]
  %344 = phi i64 [ %320, %315 ], [ %339, %332 ]
  %345 = and i64 %344, 15
  %346 = lshr i64 %344, 4
  store i64 %346, ptr %16, align 8
  %347 = add nsw i32 %343, -4
  store i32 %347, ptr %17, align 8
  %348 = add nuw nsw i32 %292, 257
  %349 = add nuw nsw i32 %319, 1
  %350 = icmp ugt i32 %292, 29
  %351 = icmp ugt i32 %319, 29
  %352 = select i1 %350, i1 true, i1 %351
  br i1 %352, label %724, label %353

353:                                              ; preds = %342
  br label %359

354:                                              ; preds = %359
  %355 = load i64, ptr %15, align 8
  %356 = load i64, ptr %14, align 8
  %357 = load ptr, ptr %5, align 8
  %358 = add nuw nsw i64 %345, 3
  br label %364

359:                                              ; preds = %353, %359
  %360 = phi i64 [ 0, %353 ], [ %362, %359 ]
  %361 = getelementptr inbounds [19 x i8], ptr %9, i64 0, i64 %360
  store i8 0, ptr %361, align 1
  %362 = add nuw nsw i64 %360, 1
  %363 = icmp eq i64 %362, 19
  br i1 %363, label %354, label %359

364:                                              ; preds = %354, %385
  %365 = phi i64 [ 0, %354 ], [ %397, %385 ]
  %366 = phi i32 [ %347, %354 ], [ %392, %385 ]
  %367 = phi i64 [ %346, %354 ], [ %391, %385 ]
  %368 = phi i64 [ %355, %354 ], [ %386, %385 ]
  %369 = icmp slt i32 %366, 3
  br i1 %369, label %370, label %385

370:                                              ; preds = %364, %375
  %371 = phi i64 [ %382, %375 ], [ %367, %364 ]
  %372 = phi i64 [ %376, %375 ], [ %368, %364 ]
  %373 = phi i32 [ %383, %375 ], [ %366, %364 ]
  %374 = icmp ult i64 %372, %356
  br i1 %374, label %375, label %399

375:                                              ; preds = %370
  %376 = add nuw i64 %372, 1
  store i64 %376, ptr %15, align 8
  %377 = getelementptr inbounds i8, ptr %357, i64 %372
  %378 = load i8, ptr %377, align 1
  %379 = zext i8 %378 to i64
  %380 = zext nneg i32 %373 to i64
  %381 = shl i64 %379, %380
  %382 = or i64 %381, %371
  store i64 %382, ptr %16, align 8
  %383 = add nsw i32 %373, 8
  store i32 %383, ptr %17, align 8
  %384 = icmp slt i32 %373, -5
  br i1 %384, label %370, label %385

385:                                              ; preds = %375, %364
  %386 = phi i64 [ %368, %364 ], [ %376, %375 ]
  %387 = phi i32 [ %366, %364 ], [ %383, %375 ]
  %388 = phi i64 [ %367, %364 ], [ %382, %375 ]
  %389 = trunc i64 %388 to i8
  %390 = and i8 %389, 7
  %391 = lshr i64 %388, 3
  store i64 %391, ptr %16, align 8
  %392 = add nsw i32 %387, -3
  store i32 %392, ptr %17, align 8
  %393 = getelementptr inbounds [19 x i8], ptr @up_comp_tbl_CL_ORDER, i64 0, i64 %365
  %394 = load i8, ptr %393, align 1
  %395 = zext i8 %394 to i64
  %396 = getelementptr inbounds [19 x i8], ptr %9, i64 0, i64 %395
  store i8 %390, ptr %396, align 1
  %397 = add nuw nsw i64 %365, 1
  %398 = icmp eq i64 %365, %358
  br i1 %398, label %400, label %364

399:                                              ; preds = %370
  br label %724

400:                                              ; preds = %385
  %401 = call i32 @up_comp_int_huff_build(ptr nonnull %10, ptr nonnull %9, i32 19)
  %402 = icmp eq i32 %401, 0
  br i1 %402, label %574, label %403

403:                                              ; preds = %400
  %404 = add nuw nsw i32 %349, %348
  br label %405

405:                                              ; preds = %403, %563
  %406 = phi i32 [ 0, %403 ], [ %564, %563 ]
  store i32 0, ptr %11, align 4
  %407 = call i32 @up_comp_int_huff_decode(ptr nonnull %5, ptr nonnull %10, ptr nonnull %11)
  %408 = icmp eq i32 %407, 0
  br i1 %408, label %556, label %409

409:                                              ; preds = %405
  %410 = load i32, ptr %11, align 4
  %411 = icmp ult i32 %410, 16
  br i1 %411, label %412, label %417

412:                                              ; preds = %409
  %413 = trunc i32 %410 to i8
  %414 = add nsw i32 %406, 1
  %415 = sext i32 %406 to i64
  %416 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %415
  store i8 %413, ptr %416, align 1
  br label %563

417:                                              ; preds = %409
  switch i32 %410, label %556 [
    i32 16, label %418
    i32 17, label %468
    i32 18, label %512
  ]

418:                                              ; preds = %417
  %419 = icmp eq i32 %406, 0
  br i1 %419, label %556, label %420

420:                                              ; preds = %418
  %421 = load i32, ptr %17, align 8
  %422 = icmp slt i32 %421, 2
  br i1 %422, label %425, label %423

423:                                              ; preds = %420
  %424 = load i64, ptr %16, align 8
  br label %445

425:                                              ; preds = %420
  %426 = load i64, ptr %14, align 8
  %427 = load i64, ptr %15, align 8
  %428 = load i64, ptr %16, align 8
  %429 = load ptr, ptr %5, align 8
  br label %430

430:                                              ; preds = %435, %425
  %431 = phi i64 [ %428, %425 ], [ %442, %435 ]
  %432 = phi i64 [ %427, %425 ], [ %436, %435 ]
  %433 = phi i32 [ %421, %425 ], [ %443, %435 ]
  %434 = icmp ult i64 %432, %426
  br i1 %434, label %435, label %556

435:                                              ; preds = %430
  %436 = add nuw i64 %432, 1
  store i64 %436, ptr %15, align 8
  %437 = getelementptr inbounds i8, ptr %429, i64 %432
  %438 = load i8, ptr %437, align 1
  %439 = zext i8 %438 to i64
  %440 = zext nneg i32 %433 to i64
  %441 = shl i64 %439, %440
  %442 = or i64 %441, %431
  store i64 %442, ptr %16, align 8
  %443 = add nsw i32 %433, 8
  store i32 %443, ptr %17, align 8
  %444 = icmp slt i32 %433, -6
  br i1 %444, label %430, label %445

445:                                              ; preds = %435, %423
  %446 = phi i32 [ %421, %423 ], [ %443, %435 ]
  %447 = phi i64 [ %424, %423 ], [ %442, %435 ]
  %448 = trunc i64 %447 to i32
  %449 = and i32 %448, 3
  %450 = lshr i64 %447, 2
  store i64 %450, ptr %16, align 8
  %451 = add nsw i32 %446, -2
  store i32 %451, ptr %17, align 8
  %452 = add nuw nsw i32 %449, 3
  %453 = add nsw i32 %406, -1
  %454 = sext i32 %453 to i64
  %455 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %454
  %456 = load i8, ptr %455, align 1
  %457 = add nsw i32 %452, %406
  %458 = icmp sgt i32 %457, %404
  br i1 %458, label %556, label %459

459:                                              ; preds = %445
  %460 = sext i32 %406 to i64
  br label %461

461:                                              ; preds = %459, %461
  %462 = phi i64 [ %460, %459 ], [ %464, %461 ]
  %463 = phi i32 [ 0, %459 ], [ %466, %461 ]
  %464 = add nsw i64 %462, 1
  %465 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %462
  store i8 %456, ptr %465, align 1
  %466 = add nuw nsw i32 %463, 1
  %467 = icmp eq i32 %466, %452
  br i1 %467, label %557, label %461

468:                                              ; preds = %417
  %469 = load i32, ptr %17, align 8
  %470 = icmp slt i32 %469, 3
  br i1 %470, label %473, label %471

471:                                              ; preds = %468
  %472 = load i64, ptr %16, align 8
  br label %493

473:                                              ; preds = %468
  %474 = load i64, ptr %14, align 8
  %475 = load i64, ptr %15, align 8
  %476 = load i64, ptr %16, align 8
  %477 = load ptr, ptr %5, align 8
  br label %478

478:                                              ; preds = %483, %473
  %479 = phi i64 [ %476, %473 ], [ %490, %483 ]
  %480 = phi i64 [ %475, %473 ], [ %484, %483 ]
  %481 = phi i32 [ %469, %473 ], [ %491, %483 ]
  %482 = icmp ult i64 %480, %474
  br i1 %482, label %483, label %556

483:                                              ; preds = %478
  %484 = add nuw i64 %480, 1
  store i64 %484, ptr %15, align 8
  %485 = getelementptr inbounds i8, ptr %477, i64 %480
  %486 = load i8, ptr %485, align 1
  %487 = zext i8 %486 to i64
  %488 = zext nneg i32 %481 to i64
  %489 = shl i64 %487, %488
  %490 = or i64 %489, %479
  store i64 %490, ptr %16, align 8
  %491 = add nsw i32 %481, 8
  store i32 %491, ptr %17, align 8
  %492 = icmp slt i32 %481, -5
  br i1 %492, label %478, label %493

493:                                              ; preds = %483, %471
  %494 = phi i32 [ %469, %471 ], [ %491, %483 ]
  %495 = phi i64 [ %472, %471 ], [ %490, %483 ]
  %496 = trunc i64 %495 to i32
  %497 = and i32 %496, 7
  %498 = lshr i64 %495, 3
  store i64 %498, ptr %16, align 8
  %499 = add nsw i32 %494, -3
  store i32 %499, ptr %17, align 8
  %500 = add nuw nsw i32 %497, 3
  %501 = add nsw i32 %500, %406
  %502 = icmp sgt i32 %501, %404
  br i1 %502, label %556, label %503

503:                                              ; preds = %493
  %504 = sext i32 %406 to i64
  br label %505

505:                                              ; preds = %503, %505
  %506 = phi i64 [ %504, %503 ], [ %508, %505 ]
  %507 = phi i32 [ 0, %503 ], [ %510, %505 ]
  %508 = add nsw i64 %506, 1
  %509 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %506
  store i8 0, ptr %509, align 1
  %510 = add nuw nsw i32 %507, 1
  %511 = icmp eq i32 %510, %500
  br i1 %511, label %559, label %505

512:                                              ; preds = %417
  %513 = load i32, ptr %17, align 8
  %514 = icmp slt i32 %513, 7
  br i1 %514, label %517, label %515

515:                                              ; preds = %512
  %516 = load i64, ptr %16, align 8
  br label %537

517:                                              ; preds = %512
  %518 = load i64, ptr %14, align 8
  %519 = load i64, ptr %15, align 8
  %520 = load i64, ptr %16, align 8
  %521 = load ptr, ptr %5, align 8
  br label %522

522:                                              ; preds = %527, %517
  %523 = phi i64 [ %520, %517 ], [ %534, %527 ]
  %524 = phi i64 [ %519, %517 ], [ %528, %527 ]
  %525 = phi i32 [ %513, %517 ], [ %535, %527 ]
  %526 = icmp ult i64 %524, %518
  br i1 %526, label %527, label %556

527:                                              ; preds = %522
  %528 = add nuw i64 %524, 1
  store i64 %528, ptr %15, align 8
  %529 = getelementptr inbounds i8, ptr %521, i64 %524
  %530 = load i8, ptr %529, align 1
  %531 = zext i8 %530 to i64
  %532 = zext nneg i32 %525 to i64
  %533 = shl i64 %531, %532
  %534 = or i64 %533, %523
  store i64 %534, ptr %16, align 8
  %535 = add nsw i32 %525, 8
  store i32 %535, ptr %17, align 8
  %536 = icmp slt i32 %525, -1
  br i1 %536, label %522, label %537

537:                                              ; preds = %527, %515
  %538 = phi i32 [ %513, %515 ], [ %535, %527 ]
  %539 = phi i64 [ %516, %515 ], [ %534, %527 ]
  %540 = trunc i64 %539 to i32
  %541 = and i32 %540, 127
  %542 = lshr i64 %539, 7
  store i64 %542, ptr %16, align 8
  %543 = add nsw i32 %538, -7
  store i32 %543, ptr %17, align 8
  %544 = add nuw nsw i32 %541, 11
  %545 = add nsw i32 %544, %406
  %546 = icmp sgt i32 %545, %404
  br i1 %546, label %556, label %547

547:                                              ; preds = %537
  %548 = sext i32 %406 to i64
  br label %549

549:                                              ; preds = %547, %549
  %550 = phi i64 [ %548, %547 ], [ %552, %549 ]
  %551 = phi i32 [ 0, %547 ], [ %554, %549 ]
  %552 = add nsw i64 %550, 1
  %553 = getelementptr inbounds [320 x i8], ptr %8, i64 0, i64 %550
  store i8 0, ptr %553, align 1
  %554 = add nuw nsw i32 %551, 1
  %555 = icmp eq i32 %554, %544
  br i1 %555, label %561, label %549

556:                                              ; preds = %405, %418, %417, %445, %493, %537, %522, %478, %430
  br label %574

557:                                              ; preds = %461
  %558 = trunc i64 %464 to i32
  br label %563

559:                                              ; preds = %505
  %560 = trunc i64 %508 to i32
  br label %563

561:                                              ; preds = %549
  %562 = trunc i64 %552 to i32
  br label %563

563:                                              ; preds = %561, %559, %557, %412
  %564 = phi i32 [ %414, %412 ], [ %558, %557 ], [ %560, %559 ], [ %562, %561 ]
  %565 = icmp slt i32 %564, %404
  br i1 %565, label %405, label %566

566:                                              ; preds = %563
  %567 = call i32 @up_comp_int_huff_build(ptr nonnull %6, ptr nonnull %8, i32 %348)
  %568 = icmp eq i32 %567, 0
  br i1 %568, label %574, label %569

569:                                              ; preds = %566
  %570 = zext nneg i32 %348 to i64
  %571 = getelementptr inbounds i8, ptr %8, i64 %570
  %572 = call i32 @up_comp_int_huff_build(ptr nonnull %7, ptr nonnull %571, i32 %349)
  %573 = icmp eq i32 %572, 0
  br i1 %573, label %574, label %575

574:                                              ; preds = %400, %566, %569, %556
  br label %724

575:                                              ; preds = %569
  br label %576

576:                                              ; preds = %575, %259
  store i32 0, ptr %12, align 4
  %577 = call i32 @up_comp_int_huff_decode(ptr nonnull %5, ptr nonnull %6, ptr nonnull %12)
  %578 = icmp eq i32 %577, 0
  br i1 %578, label %720, label %579

579:                                              ; preds = %576, %721
  %580 = load i32, ptr %12, align 4
  %581 = icmp ult i32 %580, 256
  br i1 %581, label %582, label %591

582:                                              ; preds = %579
  %583 = tail call i32 @up_comp_int_db_reserve(ptr %2, i64 1)
  %584 = icmp eq i32 %583, 0
  br i1 %584, label %720, label %585

585:                                              ; preds = %582
  %586 = trunc i32 %580 to i8
  %587 = load ptr, ptr %2, align 8
  %588 = load i64, ptr %18, align 8
  %589 = add i64 %588, 1
  store i64 %589, ptr %18, align 8
  %590 = getelementptr inbounds i8, ptr %587, i64 %588
  store i8 %586, ptr %590, align 1
  br label %721

591:                                              ; preds = %579
  %592 = icmp eq i32 %580, 256
  br i1 %592, label %725, label %593

593:                                              ; preds = %591
  %594 = icmp ugt i32 %580, 285
  br i1 %594, label %720, label %595

595:                                              ; preds = %593
  %596 = add nsw i32 %580, -257
  %597 = zext nneg i32 %596 to i64
  %598 = getelementptr inbounds [29 x i8], ptr @up_comp_tbl_LEN_EXTRA, i64 0, i64 %597
  %599 = load i8, ptr %598, align 1
  %600 = zext i8 %599 to i32
  %601 = add nsw i64 %597, -28
  %602 = icmp ult i64 %601, -20
  br i1 %602, label %638, label %603

603:                                              ; preds = %595
  %604 = load i32, ptr %17, align 8
  %605 = icmp slt i32 %604, %600
  br i1 %605, label %608, label %606

606:                                              ; preds = %603
  %607 = load i64, ptr %16, align 8
  br label %628

608:                                              ; preds = %603
  %609 = load i64, ptr %14, align 8
  %610 = load i64, ptr %15, align 8
  %611 = load i64, ptr %16, align 8
  %612 = load ptr, ptr %5, align 8
  br label %613

613:                                              ; preds = %618, %608
  %614 = phi i64 [ %611, %608 ], [ %625, %618 ]
  %615 = phi i64 [ %610, %608 ], [ %619, %618 ]
  %616 = phi i32 [ %604, %608 ], [ %626, %618 ]
  %617 = icmp ult i64 %615, %609
  br i1 %617, label %618, label %720

618:                                              ; preds = %613
  %619 = add nuw i64 %615, 1
  store i64 %619, ptr %15, align 8
  %620 = getelementptr inbounds i8, ptr %612, i64 %615
  %621 = load i8, ptr %620, align 1
  %622 = zext i8 %621 to i64
  %623 = zext nneg i32 %616 to i64
  %624 = shl i64 %622, %623
  %625 = or i64 %624, %614
  store i64 %625, ptr %16, align 8
  %626 = add nsw i32 %616, 8
  store i32 %626, ptr %17, align 8
  %627 = icmp slt i32 %626, %600
  br i1 %627, label %613, label %628

628:                                              ; preds = %618, %606
  %629 = phi i32 [ %604, %606 ], [ %626, %618 ]
  %630 = phi i64 [ %607, %606 ], [ %625, %618 ]
  %631 = zext i8 %599 to i64
  %632 = shl nsw i64 -1, %631
  %633 = xor i64 %632, -1
  %634 = and i64 %630, %633
  %635 = trunc i64 %634 to i32
  %636 = lshr i64 %630, %631
  store i64 %636, ptr %16, align 8
  %637 = sub nsw i32 %629, %600
  store i32 %637, ptr %17, align 8
  br label %638

638:                                              ; preds = %628, %595
  %639 = phi i32 [ 0, %595 ], [ %635, %628 ]
  %640 = getelementptr inbounds [29 x i16], ptr @up_comp_tbl_LEN_BASE, i64 0, i64 %597
  %641 = load i16, ptr %640, align 2
  %642 = zext i16 %641 to i32
  %643 = add i32 %639, %642
  store i32 0, ptr %13, align 4
  %644 = call i32 @up_comp_int_huff_decode(ptr nonnull %5, ptr nonnull %7, ptr nonnull %13)
  %645 = icmp eq i32 %644, 0
  %646 = load i32, ptr %13, align 4
  %647 = icmp ugt i32 %646, 29
  %648 = select i1 %645, i1 true, i1 %647
  br i1 %648, label %718, label %649

649:                                              ; preds = %638
  %650 = zext nneg i32 %646 to i64
  %651 = getelementptr inbounds [30 x i8], ptr @up_comp_tbl_DIST_EXTRA, i64 0, i64 %650
  %652 = load i8, ptr %651, align 1
  %653 = zext i8 %652 to i32
  %654 = icmp ult i32 %646, 4
  br i1 %654, label %690, label %655

655:                                              ; preds = %649
  %656 = load i32, ptr %17, align 8
  %657 = icmp slt i32 %656, %653
  br i1 %657, label %660, label %658

658:                                              ; preds = %655
  %659 = load i64, ptr %16, align 8
  br label %680

660:                                              ; preds = %655
  %661 = load i64, ptr %14, align 8
  %662 = load i64, ptr %15, align 8
  %663 = load i64, ptr %16, align 8
  %664 = load ptr, ptr %5, align 8
  br label %665

665:                                              ; preds = %670, %660
  %666 = phi i64 [ %663, %660 ], [ %677, %670 ]
  %667 = phi i64 [ %662, %660 ], [ %671, %670 ]
  %668 = phi i32 [ %656, %660 ], [ %678, %670 ]
  %669 = icmp ult i64 %667, %661
  br i1 %669, label %670, label %718

670:                                              ; preds = %665
  %671 = add nuw i64 %667, 1
  store i64 %671, ptr %15, align 8
  %672 = getelementptr inbounds i8, ptr %664, i64 %667
  %673 = load i8, ptr %672, align 1
  %674 = zext i8 %673 to i64
  %675 = zext nneg i32 %668 to i64
  %676 = shl i64 %674, %675
  %677 = or i64 %676, %666
  store i64 %677, ptr %16, align 8
  %678 = add nsw i32 %668, 8
  store i32 %678, ptr %17, align 8
  %679 = icmp slt i32 %678, %653
  br i1 %679, label %665, label %680

680:                                              ; preds = %670, %658
  %681 = phi i32 [ %656, %658 ], [ %678, %670 ]
  %682 = phi i64 [ %659, %658 ], [ %677, %670 ]
  %683 = zext i8 %652 to i64
  %684 = shl nsw i64 -1, %683
  %685 = xor i64 %684, -1
  %686 = and i64 %682, %685
  %687 = trunc i64 %686 to i32
  %688 = lshr i64 %682, %683
  store i64 %688, ptr %16, align 8
  %689 = sub nsw i32 %681, %653
  store i32 %689, ptr %17, align 8
  br label %690

690:                                              ; preds = %680, %649
  %691 = phi i32 [ 0, %649 ], [ %687, %680 ]
  %692 = getelementptr inbounds [30 x i16], ptr @up_comp_tbl_DIST_BASE, i64 0, i64 %650
  %693 = load i16, ptr %692, align 2
  %694 = zext i16 %693 to i32
  %695 = add i32 %691, %694
  %696 = icmp eq i32 %695, 0
  br i1 %696, label %718, label %697

697:                                              ; preds = %690
  %698 = zext i32 %695 to i64
  %699 = load i64, ptr %18, align 8
  %700 = icmp ult i64 %699, %698
  br i1 %700, label %718, label %701

701:                                              ; preds = %697
  %702 = zext i32 %643 to i64
  %703 = tail call i32 @up_comp_int_db_reserve(ptr nonnull %2, i64 %702)
  %704 = icmp eq i32 %703, 0
  br i1 %704, label %718, label %705

705:                                              ; preds = %701
  %706 = icmp eq i32 %643, 0
  br i1 %706, label %719, label %707

707:                                              ; preds = %705, %707
  %708 = phi i32 [ %716, %707 ], [ 0, %705 ]
  %709 = load ptr, ptr %2, align 8
  %710 = load i64, ptr %18, align 8
  %711 = sub i64 %710, %698
  %712 = getelementptr inbounds i8, ptr %709, i64 %711
  %713 = load i8, ptr %712, align 1
  %714 = add i64 %710, 1
  store i64 %714, ptr %18, align 8
  %715 = getelementptr inbounds i8, ptr %709, i64 %710
  store i8 %713, ptr %715, align 1
  %716 = add nuw i32 %708, 1
  %717 = icmp eq i32 %716, %643
  br i1 %717, label %719, label %707

718:                                              ; preds = %638, %697, %690, %701, %665
  br label %720

719:                                              ; preds = %707, %705
  br label %721

720:                                              ; preds = %576, %582, %593, %721, %613, %718
  br label %724

721:                                              ; preds = %585, %719
  store i32 0, ptr %12, align 4
  %722 = call i32 @up_comp_int_huff_decode(ptr nonnull %5, ptr nonnull %6, ptr nonnull %12)
  %723 = icmp eq i32 %722, 0
  br i1 %723, label %720, label %579

724:                                              ; preds = %251, %259, %342, %273, %300, %327, %399, %574, %720
  br label %737

725:                                              ; preds = %591
  br label %726

726:                                              ; preds = %226, %189, %725
  %727 = and i64 %48, 1
  %728 = icmp eq i64 %727, 0
  br i1 %728, label %19, label %729

729:                                              ; preds = %726
  %730 = icmp eq ptr %3, null
  br i1 %730, label %737, label %731

731:                                              ; preds = %729
  %732 = load i64, ptr %15, align 8
  %733 = load i32, ptr %17, align 8
  %734 = sdiv i32 %733, 8
  %735 = sext i32 %734 to i64
  %736 = sub i64 %732, %735
  store i64 %736, ptr %3, align 8
  br label %737

737:                                              ; preds = %71, %175, %84, %31, %56, %107, %133, %160, %219, %204, %724, %729, %731
  %738 = phi i32 [ 1, %731 ], [ 1, %729 ], [ 0, %724 ], [ 0, %204 ], [ 0, %219 ], [ 0, %160 ], [ 0, %133 ], [ 0, %107 ], [ 0, %56 ], [ 0, %31 ], [ 0, %84 ], [ 0, %175 ], [ 0, %71 ]
  ret i32 %738
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal ptr @up_comp_inflate_str(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_inflate_raw_buf(ptr %4, i64 %6, ptr nonnull %2, ptr null)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.2, i32 0, i32 0)
  %11 = tail call ptr @up_str_copy_scope(ptr nonnull @.comp_str.3, i64 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp_str.3, ptr %9
  %15 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr nonnull %14, i64 %16)
  tail call void @free(ptr %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  ret ptr %19
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zlib_compress_bytes(i64 %0, i64 %1) {
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = trunc i64 %1 to i32
  %8 = tail call i64 @up_comp_int_zlib_compress_raw(ptr %4, i64 %6, i32 %7)
  ret i64 %8
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_int_zlib_compress_raw(ptr %0, i64 %1, i32 %2) unnamed_addr {
  %4 = alloca %UpCompDynBuf, align 8
  %5 = alloca [2 x i8], align 2
  %6 = alloca [4 x i8], align 1
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  store i16 -25480, ptr %5, align 2
  %7 = icmp slt i32 %2, 1
  br i1 %7, label %8, label %10

8:                                                ; preds = %3
  %9 = getelementptr inbounds [2 x i8], ptr %5, i64 0, i64 1
  store i8 1, ptr %9, align 1
  br label %10

10:                                               ; preds = %8, %3
  %11 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %5, i64 2)
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %16, label %13

13:                                               ; preds = %10
  %14 = call i32 @up_comp_int_deflate_raw_buf(ptr %0, i64 %1, i32 %2, ptr nonnull %4)
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %19

16:                                               ; preds = %13, %10
  %17 = load ptr, ptr %4, align 8
  call void @free(ptr %17)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.34, i32 0, i32 0)
  %18 = call i64 @up_bytes_alloc(i64 0)
  br label %43

19:                                               ; preds = %13
  %20 = call i32 @up_comp_int_adler32_raw(ptr %0, i64 %1)
  %21 = lshr i32 %20, 24
  %22 = trunc i32 %21 to i8
  store i8 %22, ptr %6, align 1
  %23 = getelementptr inbounds i8, ptr %6, i64 1
  %24 = lshr i32 %20, 16
  %25 = trunc i32 %24 to i8
  store i8 %25, ptr %23, align 1
  %26 = getelementptr inbounds i8, ptr %6, i64 2
  %27 = lshr i32 %20, 8
  %28 = trunc i32 %27 to i8
  store i8 %28, ptr %26, align 1
  %29 = getelementptr inbounds i8, ptr %6, i64 3
  %30 = trunc i32 %20 to i8
  store i8 %30, ptr %29, align 1
  %31 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %6, i64 4)
  %32 = icmp eq i32 %31, 0
  %33 = load ptr, ptr %4, align 8
  br i1 %32, label %34, label %36

34:                                               ; preds = %19
  call void @free(ptr %33)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.35, i32 0, i32 0)
  %35 = call i64 @up_bytes_alloc(i64 0)
  br label %41

36:                                               ; preds = %19
  %37 = getelementptr inbounds %UpCompDynBuf, ptr %4, i64 0, i32 1
  %38 = load i64, ptr %37, align 8
  %39 = call i64 @up_comp_int_bytes_from_buf(ptr %33, i64 %38)
  %40 = load ptr, ptr %4, align 8
  call void @free(ptr %40)
  br label %41

41:                                               ; preds = %36, %34
  %42 = phi i64 [ %39, %36 ], [ %35, %34 ]
  br label %43

43:                                               ; preds = %41, %16
  %44 = phi i64 [ %42, %41 ], [ %18, %16 ]
  ret i64 %44
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zlib_compress_str(ptr %0, i64 %1) {
  %3 = tail call i64 @strlen(ptr %0)
  %4 = trunc i64 %1 to i32
  %5 = tail call i64 @up_comp_int_zlib_compress_raw(ptr %0, i64 %3, i32 %4)
  ret i64 %5
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zlib_decompress_bytes(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_zlib_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.4, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:                                               ; preds = %1
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:                                               ; preds = %12, %10
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_zlib_decompress_raw(ptr %0, i64 %1, ptr nocapture %2) unnamed_addr {
  %4 = alloca i64, align 8
  %5 = icmp ult i64 %1, 6
  br i1 %5, label %56, label %6

6:                                                ; preds = %3
  %7 = load i8, ptr %0, align 1
  %8 = zext i8 %7 to i32
  %9 = and i32 %8, 15
  %10 = icmp eq i32 %9, 8
  br i1 %10, label %11, label %56

11:                                               ; preds = %6
  %12 = getelementptr inbounds i8, ptr %0, i64 1
  %13 = load i8, ptr %12, align 1
  %14 = shl nuw nsw i32 %8, 8
  %15 = zext i8 %13 to i32
  %16 = or disjoint i32 %14, %15
  %17 = trunc i32 %16 to i16
  %18 = urem i16 %17, 31
  %19 = icmp eq i16 %18, 0
  %20 = and i32 %15, 32
  %21 = icmp eq i32 %20, 0
  %22 = and i1 %21, %19
  br i1 %22, label %23, label %56

23:                                               ; preds = %11
  store i64 0, ptr %4, align 8
  %24 = getelementptr inbounds i8, ptr %0, i64 2
  %25 = add i64 %1, -6
  %26 = call i32 @up_comp_int_inflate_raw_buf(ptr nonnull %24, i64 %25, ptr %2, ptr nonnull %4)
  %27 = icmp eq i32 %26, 0
  br i1 %27, label %54, label %28

28:                                               ; preds = %23
  %29 = getelementptr i8, ptr %0, i64 %1
  %30 = getelementptr i8, ptr %29, i64 -4
  %31 = load i8, ptr %30, align 1
  %32 = zext i8 %31 to i32
  %33 = shl nuw i32 %32, 24
  %34 = getelementptr i8, ptr %29, i64 -3
  %35 = load i8, ptr %34, align 1
  %36 = zext i8 %35 to i32
  %37 = shl nuw nsw i32 %36, 16
  %38 = or disjoint i32 %37, %33
  %39 = getelementptr i8, ptr %29, i64 -2
  %40 = load i8, ptr %39, align 1
  %41 = zext i8 %40 to i32
  %42 = shl nuw nsw i32 %41, 8
  %43 = or disjoint i32 %38, %42
  %44 = getelementptr i8, ptr %29, i64 -1
  %45 = load i8, ptr %44, align 1
  %46 = zext i8 %45 to i32
  %47 = or disjoint i32 %43, %46
  %48 = load ptr, ptr %2, align 8
  %49 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %50 = load i64, ptr %49, align 8
  %51 = call i32 @up_comp_int_adler32_raw(ptr %48, i64 %50)
  %52 = icmp eq i32 %47, %51
  %53 = zext i1 %52 to i32
  br label %54

54:                                               ; preds = %23, %28
  %55 = phi i32 [ %53, %28 ], [ 0, %23 ]
  br label %56

56:                                               ; preds = %54, %6, %11, %3
  %57 = phi i32 [ 0, %3 ], [ %55, %54 ], [ 0, %6 ], [ 0, %11 ]
  ret i32 %57
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal ptr @up_comp_zlib_decompress_str(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_zlib_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.5, i32 0, i32 0)
  %11 = tail call ptr @up_str_copy_scope(ptr nonnull @.comp_str.3, i64 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp_str.3, ptr %9
  %15 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr nonnull %14, i64 %16)
  tail call void @free(ptr %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  ret ptr %19
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_gzip_compress_bytes(i64 %0, i64 %1) {
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = trunc i64 %1 to i32
  %8 = tail call i64 @up_comp_int_gzip_compress_raw(ptr %4, i64 %6, i32 %7)
  ret i64 %8
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_int_gzip_compress_raw(ptr %0, i64 %1, i32 %2) unnamed_addr {
  %4 = alloca %UpCompDynBuf, align 8
  %5 = alloca [10 x i8], align 1
  %6 = alloca [8 x i8], align 1
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 dereferenceable(10) %5, ptr nonnull align 1 dereferenceable(10) @__const.gzip_compress_raw.hdr, i64 10, i1 false)
  %7 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %5, i64 10)
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %12, label %9

9:                                                ; preds = %3
  %10 = call i32 @up_comp_int_deflate_raw_buf(ptr %0, i64 %1, i32 %2, ptr nonnull %4)
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %12, label %15

12:                                               ; preds = %9, %3
  %13 = load ptr, ptr %4, align 8
  call void @free(ptr %13)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.36, i32 0, i32 0)
  %14 = call i64 @up_bytes_alloc(i64 0)
  br label %74

15:                                               ; preds = %9
  %16 = icmp eq i64 %1, 0
  br i1 %16, label %39, label %19

17:                                               ; preds = %26
  %18 = xor i32 %36, -1
  br label %39

19:                                               ; preds = %15, %26
  %20 = phi i32 [ %36, %26 ], [ -1, %15 ]
  %21 = phi i64 [ %27, %26 ], [ 0, %15 ]
  %22 = getelementptr inbounds i8, ptr %0, i64 %21
  %23 = load i8, ptr %22, align 1
  %24 = zext i8 %23 to i32
  %25 = xor i32 %20, %24
  br label %29

26:                                               ; preds = %29
  %27 = add nuw i64 %21, 1
  %28 = icmp eq i64 %27, %1
  br i1 %28, label %17, label %19

29:                                               ; preds = %29, %19
  %30 = phi i32 [ %25, %19 ], [ %36, %29 ]
  %31 = phi i32 [ 0, %19 ], [ %37, %29 ]
  %32 = and i32 %30, 1
  %33 = lshr i32 %30, 1
  %34 = icmp eq i32 %32, 0
  %35 = select i1 %34, i32 0, i32 -306674912
  %36 = xor i32 %35, %33
  %37 = add nuw nsw i32 %31, 1
  %38 = icmp eq i32 %37, 8
  br i1 %38, label %26, label %29

39:                                               ; preds = %15, %17
  %40 = phi i32 [ 0, %15 ], [ %18, %17 ]
  %41 = trunc i32 %40 to i8
  store i8 %41, ptr %6, align 1
  %42 = getelementptr inbounds i8, ptr %6, i64 1
  %43 = lshr i32 %40, 8
  %44 = trunc i32 %43 to i8
  store i8 %44, ptr %42, align 1
  %45 = getelementptr inbounds i8, ptr %6, i64 2
  %46 = lshr i32 %40, 16
  %47 = trunc i32 %46 to i8
  store i8 %47, ptr %45, align 1
  %48 = getelementptr inbounds i8, ptr %6, i64 3
  %49 = lshr i32 %40, 24
  %50 = trunc i32 %49 to i8
  store i8 %50, ptr %48, align 1
  %51 = getelementptr inbounds i8, ptr %6, i64 4
  %52 = trunc i64 %1 to i8
  store i8 %52, ptr %51, align 1
  %53 = getelementptr inbounds i8, ptr %6, i64 5
  %54 = lshr i64 %1, 8
  %55 = trunc i64 %54 to i8
  store i8 %55, ptr %53, align 1
  %56 = getelementptr inbounds i8, ptr %6, i64 6
  %57 = lshr i64 %1, 16
  %58 = trunc i64 %57 to i8
  store i8 %58, ptr %56, align 1
  %59 = getelementptr inbounds i8, ptr %6, i64 7
  %60 = lshr i64 %1, 24
  %61 = trunc i64 %60 to i8
  store i8 %61, ptr %59, align 1
  %62 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %6, i64 8)
  %63 = icmp eq i32 %62, 0
  %64 = load ptr, ptr %4, align 8
  br i1 %63, label %65, label %67

65:                                               ; preds = %39
  call void @free(ptr %64)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.37, i32 0, i32 0)
  %66 = call i64 @up_bytes_alloc(i64 0)
  br label %72

67:                                               ; preds = %39
  %68 = getelementptr inbounds %UpCompDynBuf, ptr %4, i64 0, i32 1
  %69 = load i64, ptr %68, align 8
  %70 = call i64 @up_comp_int_bytes_from_buf(ptr %64, i64 %69)
  %71 = load ptr, ptr %4, align 8
  call void @free(ptr %71)
  br label %72

72:                                               ; preds = %67, %65
  %73 = phi i64 [ %70, %67 ], [ %66, %65 ]
  br label %74

74:                                               ; preds = %72, %12
  %75 = phi i64 [ %73, %72 ], [ %14, %12 ]
  ret i64 %75
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_gzip_compress_str(ptr %0, i64 %1) {
  %3 = tail call i64 @strlen(ptr %0)
  %4 = trunc i64 %1 to i32
  %5 = tail call i64 @up_comp_int_gzip_compress_raw(ptr %0, i64 %3, i32 %4)
  ret i64 %5
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_gzip_decompress_bytes(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_gzip_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.6, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:                                               ; preds = %1
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:                                               ; preds = %12, %10
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_gzip_decompress_raw(ptr %0, i64 %1, ptr nocapture %2) unnamed_addr {
  %4 = alloca i64, align 8
  %5 = icmp ult i64 %1, 18
  br i1 %5, label %115, label %6

6:                                                ; preds = %3
  %7 = load i8, ptr %0, align 1
  %8 = icmp eq i8 %7, 31
  br i1 %8, label %9, label %115

9:                                                ; preds = %6
  %10 = getelementptr inbounds i8, ptr %0, i64 1
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, -117
  br i1 %12, label %13, label %115

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %0, i64 2
  %15 = load i8, ptr %14, align 1
  %16 = icmp eq i8 %15, 8
  br i1 %16, label %17, label %115

17:                                               ; preds = %13
  %18 = getelementptr inbounds i8, ptr %0, i64 3
  %19 = load i8, ptr %18, align 1
  %20 = zext i8 %19 to i32
  %21 = and i32 %20, 4
  %22 = icmp eq i32 %21, 0
  br i1 %22, label %29, label %23

23:                                               ; preds = %17
  %24 = getelementptr inbounds i8, ptr %0, i64 10
  %25 = load i16, ptr %24, align 1
  %26 = zext i16 %25 to i64
  %27 = add nuw nsw i64 %26, 12
  %28 = icmp ugt i64 %27, %1
  br i1 %28, label %115, label %29

29:                                               ; preds = %23, %17
  %30 = phi i64 [ %27, %23 ], [ 10, %17 ]
  %31 = and i32 %20, 8
  %32 = icmp eq i32 %31, 0
  br i1 %32, label %43, label %33

33:                                               ; preds = %29
  %34 = icmp ult i64 %30, %1
  br i1 %34, label %35, label %115

35:                                               ; preds = %33, %41
  %36 = phi i64 [ %40, %41 ], [ %30, %33 ]
  %37 = getelementptr inbounds i8, ptr %0, i64 %36
  %38 = load i8, ptr %37, align 1
  %39 = icmp eq i8 %38, 0
  %40 = add i64 %36, 1
  br i1 %39, label %43, label %41

41:                                               ; preds = %35
  %42 = icmp eq i64 %40, %1
  br i1 %42, label %115, label %35

43:                                               ; preds = %35, %29
  %44 = phi i64 [ %30, %29 ], [ %40, %35 ]
  %45 = and i32 %20, 16
  %46 = icmp eq i32 %45, 0
  br i1 %46, label %57, label %47

47:                                               ; preds = %43
  %48 = icmp ult i64 %44, %1
  br i1 %48, label %49, label %115

49:                                               ; preds = %47, %55
  %50 = phi i64 [ %54, %55 ], [ %44, %47 ]
  %51 = getelementptr inbounds i8, ptr %0, i64 %50
  %52 = load i8, ptr %51, align 1
  %53 = icmp eq i8 %52, 0
  %54 = add i64 %50, 1
  br i1 %53, label %57, label %55

55:                                               ; preds = %49
  %56 = icmp eq i64 %54, %1
  br i1 %56, label %115, label %49

57:                                               ; preds = %49, %43
  %58 = phi i64 [ %44, %43 ], [ %54, %49 ]
  %59 = and i32 %20, 2
  %60 = icmp eq i32 %59, 0
  br i1 %60, label %64, label %61

61:                                               ; preds = %57
  %62 = add i64 %58, 2
  %63 = icmp ugt i64 %62, %1
  br i1 %63, label %115, label %64

64:                                               ; preds = %61, %57
  %65 = phi i64 [ %58, %57 ], [ %62, %61 ]
  %66 = add i64 %65, 8
  %67 = icmp ugt i64 %66, %1
  br i1 %67, label %115, label %68

68:                                               ; preds = %64
  store i64 0, ptr %4, align 8
  %69 = getelementptr inbounds i8, ptr %0, i64 %65
  %70 = add i64 %1, -8
  %71 = sub i64 %70, %65
  %72 = call i32 @up_comp_int_inflate_raw_buf(ptr nonnull %69, i64 %71, ptr %2, ptr nonnull %4)
  %73 = icmp eq i32 %72, 0
  br i1 %73, label %113, label %74

74:                                               ; preds = %68
  %75 = getelementptr inbounds i8, ptr %0, i64 %1
  %76 = getelementptr inbounds i8, ptr %75, i64 -8
  %77 = load i32, ptr %76, align 1
  %78 = getelementptr inbounds i8, ptr %75, i64 -4
  %79 = load i32, ptr %78, align 1
  %80 = load ptr, ptr %2, align 8
  %81 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %82 = load i64, ptr %81, align 8
  %83 = icmp eq i64 %82, 0
  br i1 %83, label %106, label %86

84:                                               ; preds = %93
  %85 = xor i32 %103, -1
  br label %106

86:                                               ; preds = %74, %93
  %87 = phi i32 [ %103, %93 ], [ -1, %74 ]
  %88 = phi i64 [ %94, %93 ], [ 0, %74 ]
  %89 = getelementptr inbounds i8, ptr %80, i64 %88
  %90 = load i8, ptr %89, align 1
  %91 = zext i8 %90 to i32
  %92 = xor i32 %87, %91
  br label %96

93:                                               ; preds = %96
  %94 = add nuw i64 %88, 1
  %95 = icmp eq i64 %94, %82
  br i1 %95, label %84, label %86

96:                                               ; preds = %96, %86
  %97 = phi i32 [ %92, %86 ], [ %103, %96 ]
  %98 = phi i32 [ 0, %86 ], [ %104, %96 ]
  %99 = and i32 %97, 1
  %100 = lshr i32 %97, 1
  %101 = icmp eq i32 %99, 0
  %102 = select i1 %101, i32 0, i32 -306674912
  %103 = xor i32 %102, %100
  %104 = add nuw nsw i32 %98, 1
  %105 = icmp eq i32 %104, 8
  br i1 %105, label %93, label %96

106:                                              ; preds = %74, %84
  %107 = phi i32 [ 0, %74 ], [ %85, %84 ]
  %108 = trunc i64 %82 to i32
  %109 = icmp eq i32 %77, %107
  %110 = icmp eq i32 %79, %108
  %111 = select i1 %109, i1 %110, i1 false
  %112 = zext i1 %111 to i32
  br label %113

113:                                              ; preds = %68, %106
  %114 = phi i32 [ %112, %106 ], [ 0, %68 ]
  br label %115

115:                                              ; preds = %41, %55, %33, %47, %113, %23, %61, %64, %6, %9, %13, %3
  %116 = phi i32 [ 0, %3 ], [ 0, %13 ], [ 0, %9 ], [ 0, %6 ], [ %114, %113 ], [ 0, %23 ], [ 0, %61 ], [ 0, %64 ], [ 0, %47 ], [ 0, %33 ], [ 0, %55 ], [ 0, %41 ]
  ret i32 %116
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal ptr @up_comp_gzip_decompress_str(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_gzip_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.7, i32 0, i32 0)
  %11 = tail call ptr @up_str_copy_scope(ptr nonnull @.comp_str.3, i64 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp_str.3, ptr %9
  %15 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr nonnull %14, i64 %16)
  tail call void @free(ptr %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  ret ptr %19
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_lz4_compress_bytes(i64 %0) {
  %2 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %UpCompUpBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call i64 @up_comp_int_lz4_compress_raw(ptr %3, i64 %5)
  ret i64 %6
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_int_lz4_compress_raw(ptr %0, i64 %1) unnamed_addr {
  %3 = alloca %UpCompDynBuf, align 8
  %4 = alloca [4 x i8], align 1
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %5 = trunc i64 %1 to i8
  store i8 %5, ptr %4, align 1
  %6 = getelementptr inbounds i8, ptr %4, i64 1
  %7 = lshr i64 %1, 8
  %8 = trunc i64 %7 to i8
  store i8 %8, ptr %6, align 1
  %9 = getelementptr inbounds i8, ptr %4, i64 2
  %10 = lshr i64 %1, 16
  %11 = trunc i64 %10 to i8
  store i8 %11, ptr %9, align 1
  %12 = getelementptr inbounds i8, ptr %4, i64 3
  %13 = lshr i64 %1, 24
  %14 = trunc i64 %13 to i8
  store i8 %14, ptr %12, align 1
  %15 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr nonnull %4, i64 4)
  %16 = icmp eq i32 %15, 0
  br i1 %16, label %17, label %20

17:                                               ; preds = %2
  %18 = load ptr, ptr %3, align 8
  call void @free(ptr %18)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %19 = call i64 @up_bytes_alloc(i64 0)
  br label %283

20:                                               ; preds = %2
  %21 = icmp eq i64 %1, 0
  br i1 %21, label %22, label %25

22:                                               ; preds = %20
  %23 = load ptr, ptr %3, align 8
  %24 = call i64 @up_comp_int_bytes_from_buf(ptr %23, i64 4)
  call void @free(ptr %23)
  br label %283

25:                                               ; preds = %20
  %26 = call ptr @malloc(i64 65536)
  %27 = icmp eq ptr %26, null
  br i1 %27, label %28, label %37

28:                                               ; preds = %25
  %29 = load ptr, ptr %3, align 8
  call void @free(ptr %29)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %30 = call i64 @up_bytes_alloc(i64 0)
  br label %283

31:                                               ; preds = %37
  %32 = call i64 @llvm.usub.sat.i64(i64 %1, i64 12)
  %33 = icmp ult i64 %1, 13
  br i1 %33, label %225, label %34

34:                                               ; preds = %31
  %35 = add i64 %1, -5
  %36 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  br label %221

37:                                               ; preds = %25, %37
  %38 = phi i64 [ %40, %37 ], [ 0, %25 ]
  %39 = getelementptr inbounds i32, ptr %26, i64 %38
  store i32 -1, ptr %39, align 4
  %40 = add nuw nsw i64 %38, 1
  %41 = icmp eq i64 %40, 16384
  br i1 %41, label %31, label %37

42:                                               ; preds = %221, %223
  %43 = phi i64 [ %222, %221 ], [ %47, %223 ]
  %44 = getelementptr inbounds i8, ptr %0, i64 %43
  %45 = load i8, ptr %44, align 1
  %46 = zext i8 %45 to i64
  %47 = add nuw i64 %43, 1
  %48 = getelementptr inbounds i8, ptr %0, i64 %47
  %49 = load i8, ptr %48, align 1
  %50 = zext i8 %49 to i64
  %51 = shl nuw nsw i64 %50, 8
  %52 = or disjoint i64 %51, %46
  %53 = getelementptr i8, ptr %44, i64 2
  %54 = load i8, ptr %53, align 1
  %55 = zext i8 %54 to i64
  %56 = shl nuw nsw i64 %55, 16
  %57 = or disjoint i64 %52, %56
  %58 = getelementptr i8, ptr %44, i64 3
  %59 = load i8, ptr %58, align 1
  %60 = zext i8 %59 to i64
  %61 = shl nuw nsw i64 %60, 24
  %62 = or disjoint i64 %57, %61
  %63 = mul nuw i64 %62, 2654435761
  %64 = lshr i64 %63, 18
  %65 = and i64 %64, 16383
  %66 = getelementptr inbounds i32, ptr %26, i64 %65
  %67 = load i32, ptr %66, align 4
  %68 = trunc i64 %43 to i32
  store i32 %68, ptr %66, align 4
  %69 = icmp sgt i32 %67, -1
  br i1 %69, label %70, label %223

70:                                               ; preds = %42
  %71 = zext nneg i32 %67 to i64
  %72 = sub i64 %43, %71
  %73 = icmp ult i64 %72, 65536
  br i1 %73, label %74, label %223

74:                                               ; preds = %70
  %75 = getelementptr i8, ptr %0, i64 %71
  %76 = load i8, ptr %75, align 1
  %77 = load i8, ptr %44, align 1
  %78 = icmp eq i8 %76, %77
  br i1 %78, label %79, label %223

79:                                               ; preds = %74
  %80 = getelementptr i8, ptr %75, i64 1
  %81 = load i8, ptr %80, align 1
  %82 = load i8, ptr %48, align 1
  %83 = icmp eq i8 %81, %82
  br i1 %83, label %84, label %223

84:                                               ; preds = %79
  %85 = getelementptr i8, ptr %75, i64 2
  %86 = load i8, ptr %85, align 1
  %87 = load i8, ptr %53, align 1
  %88 = icmp eq i8 %86, %87
  br i1 %88, label %89, label %223

89:                                               ; preds = %84
  %90 = getelementptr i8, ptr %75, i64 3
  %91 = load i8, ptr %90, align 1
  %92 = load i8, ptr %58, align 1
  %93 = icmp eq i8 %91, %92
  br i1 %93, label %94, label %223

94:                                               ; preds = %89
  %95 = sub nuw i64 %43, %222
  %96 = add i64 %43, 4
  %97 = icmp ult i64 %96, %35
  br i1 %97, label %98, label %110

98:                                               ; preds = %94, %106
  %99 = phi i64 [ %108, %106 ], [ %96, %94 ]
  %100 = phi i64 [ %107, %106 ], [ 4, %94 ]
  %101 = getelementptr i8, ptr %75, i64 %100
  %102 = load i8, ptr %101, align 1
  %103 = getelementptr inbounds i8, ptr %0, i64 %99
  %104 = load i8, ptr %103, align 1
  %105 = icmp eq i8 %102, %104
  br i1 %105, label %106, label %110

106:                                              ; preds = %98
  %107 = add i64 %100, 1
  %108 = add i64 %107, %43
  %109 = icmp ult i64 %108, %35
  br i1 %109, label %98, label %110

110:                                              ; preds = %98, %106, %94
  %111 = phi i64 [ 4, %94 ], [ %107, %106 ], [ %100, %98 ]
  %112 = phi i64 [ %96, %94 ], [ %35, %106 ], [ %99, %98 ]
  %113 = add i64 %111, -4
  %114 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %115 = icmp eq i32 %114, 0
  br i1 %115, label %116, label %119

116:                                              ; preds = %110
  call void @free(ptr nonnull %26)
  %117 = load ptr, ptr %3, align 8
  call void @free(ptr %117)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %118 = call i64 @up_bytes_alloc(i64 0)
  br label %283

119:                                              ; preds = %110
  %120 = call i64 @llvm.umin.i64(i64 %95, i64 15)
  %121 = shl nuw nsw i64 %120, 4
  %122 = call i64 @llvm.umin.i64(i64 %113, i64 15)
  %123 = or disjoint i64 %122, %121
  %124 = trunc i64 %123 to i8
  %125 = load ptr, ptr %3, align 8
  %126 = load i64, ptr %36, align 8
  %127 = add i64 %126, 1
  store i64 %127, ptr %36, align 8
  %128 = getelementptr inbounds i8, ptr %125, i64 %126
  store i8 %124, ptr %128, align 1
  %129 = icmp ugt i64 %95, 14
  br i1 %129, label %130, label %160

130:                                              ; preds = %119
  %131 = add i64 %95, -15
  %132 = icmp ugt i64 %131, 254
  br i1 %132, label %133, label %147

133:                                              ; preds = %130, %140
  %134 = phi i64 [ %145, %140 ], [ %131, %130 ]
  %135 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %136 = icmp eq i32 %135, 0
  br i1 %136, label %137, label %140

137:                                              ; preds = %133
  call void @free(ptr nonnull %26)
  %138 = load ptr, ptr %3, align 8
  call void @free(ptr %138)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %139 = call i64 @up_bytes_alloc(i64 0)
  br label %283

140:                                              ; preds = %133
  %141 = load ptr, ptr %3, align 8
  %142 = load i64, ptr %36, align 8
  %143 = add i64 %142, 1
  store i64 %143, ptr %36, align 8
  %144 = getelementptr inbounds i8, ptr %141, i64 %142
  store i8 -1, ptr %144, align 1
  %145 = add i64 %134, -255
  %146 = icmp ugt i64 %145, 254
  br i1 %146, label %133, label %147

147:                                              ; preds = %140, %130
  %148 = phi i64 [ %131, %130 ], [ %145, %140 ]
  %149 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %150 = icmp eq i32 %149, 0
  br i1 %150, label %151, label %154

151:                                              ; preds = %147
  call void @free(ptr nonnull %26)
  %152 = load ptr, ptr %3, align 8
  call void @free(ptr %152)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %153 = call i64 @up_bytes_alloc(i64 0)
  br label %283

154:                                              ; preds = %147
  %155 = trunc i64 %148 to i8
  %156 = load ptr, ptr %3, align 8
  %157 = load i64, ptr %36, align 8
  %158 = add i64 %157, 1
  store i64 %158, ptr %36, align 8
  %159 = getelementptr inbounds i8, ptr %156, i64 %157
  store i8 %155, ptr %159, align 1
  br label %160

160:                                              ; preds = %154, %119
  %161 = getelementptr inbounds i8, ptr %0, i64 %222
  %162 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr %161, i64 %95)
  %163 = icmp eq i32 %162, 0
  br i1 %163, label %164, label %167

164:                                              ; preds = %160
  call void @free(ptr nonnull %26)
  %165 = load ptr, ptr %3, align 8
  call void @free(ptr %165)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %166 = call i64 @up_bytes_alloc(i64 0)
  br label %283

167:                                              ; preds = %160
  %168 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %169 = icmp eq i32 %168, 0
  br i1 %169, label %178, label %170

170:                                              ; preds = %167
  %171 = trunc i64 %72 to i8
  %172 = load ptr, ptr %3, align 8
  %173 = load i64, ptr %36, align 8
  %174 = add i64 %173, 1
  store i64 %174, ptr %36, align 8
  %175 = getelementptr inbounds i8, ptr %172, i64 %173
  store i8 %171, ptr %175, align 1
  %176 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %177 = icmp eq i32 %176, 0
  br i1 %177, label %178, label %181

178:                                              ; preds = %170, %167
  call void @free(ptr nonnull %26)
  %179 = load ptr, ptr %3, align 8
  call void @free(ptr %179)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %180 = call i64 @up_bytes_alloc(i64 0)
  br label %283

181:                                              ; preds = %170
  %182 = lshr i64 %72, 8
  %183 = trunc i64 %182 to i8
  %184 = load ptr, ptr %3, align 8
  %185 = load i64, ptr %36, align 8
  %186 = add i64 %185, 1
  store i64 %186, ptr %36, align 8
  %187 = getelementptr inbounds i8, ptr %184, i64 %185
  store i8 %183, ptr %187, align 1
  %188 = icmp ugt i64 %113, 14
  br i1 %188, label %189, label %219

189:                                              ; preds = %181
  %190 = add i64 %111, -19
  %191 = icmp ugt i64 %190, 254
  br i1 %191, label %192, label %206

192:                                              ; preds = %189, %199
  %193 = phi i64 [ %204, %199 ], [ %190, %189 ]
  %194 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %195 = icmp eq i32 %194, 0
  br i1 %195, label %196, label %199

196:                                              ; preds = %192
  call void @free(ptr nonnull %26)
  %197 = load ptr, ptr %3, align 8
  call void @free(ptr %197)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %198 = call i64 @up_bytes_alloc(i64 0)
  br label %283

199:                                              ; preds = %192
  %200 = load ptr, ptr %3, align 8
  %201 = load i64, ptr %36, align 8
  %202 = add i64 %201, 1
  store i64 %202, ptr %36, align 8
  %203 = getelementptr inbounds i8, ptr %200, i64 %201
  store i8 -1, ptr %203, align 1
  %204 = add i64 %193, -255
  %205 = icmp ugt i64 %204, 254
  br i1 %205, label %192, label %206

206:                                              ; preds = %199, %189
  %207 = phi i64 [ %190, %189 ], [ %204, %199 ]
  %208 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %209 = icmp eq i32 %208, 0
  br i1 %209, label %210, label %213

210:                                              ; preds = %206
  call void @free(ptr nonnull %26)
  %211 = load ptr, ptr %3, align 8
  call void @free(ptr %211)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %212 = call i64 @up_bytes_alloc(i64 0)
  br label %283

213:                                              ; preds = %206
  %214 = trunc i64 %207 to i8
  %215 = load ptr, ptr %3, align 8
  %216 = load i64, ptr %36, align 8
  %217 = add i64 %216, 1
  store i64 %217, ptr %36, align 8
  %218 = getelementptr inbounds i8, ptr %215, i64 %216
  store i8 %214, ptr %218, align 1
  br label %219

219:                                              ; preds = %213, %181
  %220 = icmp ult i64 %112, %32
  br i1 %220, label %221, label %225

221:                                              ; preds = %34, %219
  %222 = phi i64 [ 0, %34 ], [ %112, %219 ]
  br label %42

223:                                              ; preds = %89, %84, %79, %74, %70, %42
  %224 = icmp ult i64 %47, %32
  br i1 %224, label %42, label %225

225:                                              ; preds = %219, %223, %31
  %226 = phi i64 [ 0, %31 ], [ %222, %223 ], [ %112, %219 ]
  %227 = sub i64 %1, %226
  %228 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %229 = icmp eq i32 %228, 0
  br i1 %229, label %230, label %233

230:                                              ; preds = %225
  call void @free(ptr nonnull %26)
  %231 = load ptr, ptr %3, align 8
  call void @free(ptr %231)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %232 = call i64 @up_bytes_alloc(i64 0)
  br label %283

233:                                              ; preds = %225
  %234 = call i64 @llvm.umin.i64(i64 %227, i64 15)
  %235 = trunc i64 %234 to i8
  %236 = shl nuw i8 %235, 4
  %237 = load ptr, ptr %3, align 8
  %238 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  %239 = load i64, ptr %238, align 8
  %240 = add i64 %239, 1
  store i64 %240, ptr %238, align 8
  %241 = getelementptr inbounds i8, ptr %237, i64 %239
  store i8 %236, ptr %241, align 1
  %242 = icmp ugt i64 %227, 14
  br i1 %242, label %243, label %273

243:                                              ; preds = %233
  %244 = add i64 %227, -15
  %245 = icmp ugt i64 %244, 254
  br i1 %245, label %246, label %260

246:                                              ; preds = %243, %253
  %247 = phi i64 [ %258, %253 ], [ %244, %243 ]
  %248 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %249 = icmp eq i32 %248, 0
  br i1 %249, label %250, label %253

250:                                              ; preds = %246
  call void @free(ptr nonnull %26)
  %251 = load ptr, ptr %3, align 8
  call void @free(ptr %251)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %252 = call i64 @up_bytes_alloc(i64 0)
  br label %283

253:                                              ; preds = %246
  %254 = load ptr, ptr %3, align 8
  %255 = load i64, ptr %238, align 8
  %256 = add i64 %255, 1
  store i64 %256, ptr %238, align 8
  %257 = getelementptr inbounds i8, ptr %254, i64 %255
  store i8 -1, ptr %257, align 1
  %258 = add i64 %247, -255
  %259 = icmp ugt i64 %258, 254
  br i1 %259, label %246, label %260

260:                                              ; preds = %253, %243
  %261 = phi i64 [ %244, %243 ], [ %258, %253 ]
  %262 = call i32 @up_comp_int_db_reserve(ptr nonnull %3, i64 1)
  %263 = icmp eq i32 %262, 0
  br i1 %263, label %264, label %267

264:                                              ; preds = %260
  call void @free(ptr nonnull %26)
  %265 = load ptr, ptr %3, align 8
  call void @free(ptr %265)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %266 = call i64 @up_bytes_alloc(i64 0)
  br label %283

267:                                              ; preds = %260
  %268 = trunc i64 %261 to i8
  %269 = load ptr, ptr %3, align 8
  %270 = load i64, ptr %238, align 8
  %271 = add i64 %270, 1
  store i64 %271, ptr %238, align 8
  %272 = getelementptr inbounds i8, ptr %269, i64 %270
  store i8 %268, ptr %272, align 1
  br label %273

273:                                              ; preds = %267, %233
  %274 = getelementptr inbounds i8, ptr %0, i64 %226
  %275 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr %274, i64 %227)
  %276 = icmp eq i32 %275, 0
  call void @free(ptr nonnull %26)
  %277 = load ptr, ptr %3, align 8
  br i1 %276, label %278, label %280

278:                                              ; preds = %273
  call void @free(ptr %277)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.38, i32 0, i32 0)
  %279 = call i64 @up_bytes_alloc(i64 0)
  br label %283

280:                                              ; preds = %273
  %281 = load i64, ptr %238, align 8
  %282 = call i64 @up_comp_int_bytes_from_buf(ptr %277, i64 %281)
  call void @free(ptr %277)
  br label %283

283:                                              ; preds = %210, %196, %151, %137, %178, %116, %164, %264, %250, %28, %230, %278, %280, %22, %17
  %284 = phi i64 [ %24, %22 ], [ %19, %17 ], [ %30, %28 ], [ %282, %280 ], [ %279, %278 ], [ %232, %230 ], [ %266, %264 ], [ %252, %250 ], [ %198, %196 ], [ %212, %210 ], [ %139, %137 ], [ %153, %151 ], [ %180, %178 ], [ %118, %116 ], [ %166, %164 ]
  ret i64 %284
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_lz4_compress_str(ptr %0) {
  %2 = tail call i64 @strlen(ptr %0)
  %3 = tail call i64 @up_comp_int_lz4_compress_raw(ptr %0, i64 %2)
  ret i64 %3
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_lz4_decompress_bytes(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_lz4_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.8, i32 0, i32 0)
  %11 = tail call i64 @up_bytes_alloc(i64 0)
  br label %16

12:                                               ; preds = %1
  %13 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = tail call i64 @up_comp_int_bytes_from_buf(ptr %9, i64 %14)
  tail call void @free(ptr %9)
  br label %16

16:                                               ; preds = %12, %10
  %17 = phi i64 [ %15, %12 ], [ %11, %10 ]
  ret i64 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_lz4_decompress_raw(ptr %0, i64 %1, ptr nocapture %2) unnamed_addr {
  %4 = icmp ult i64 %1, 4
  br i1 %4, label %124, label %5

5:                                                ; preds = %3
  %6 = load i16, ptr %0, align 1
  %7 = zext i16 %6 to i64
  %8 = getelementptr inbounds i8, ptr %0, i64 2
  %9 = load i8, ptr %8, align 1
  %10 = zext i8 %9 to i64
  %11 = shl nuw nsw i64 %10, 16
  %12 = or disjoint i64 %11, %7
  %13 = getelementptr inbounds i8, ptr %0, i64 3
  %14 = load i8, ptr %13, align 1
  %15 = zext i8 %14 to i64
  %16 = shl nuw nsw i64 %15, 24
  %17 = or disjoint i64 %12, %16
  %18 = icmp ugt i64 %17, 536870912
  br i1 %18, label %124, label %19

19:                                               ; preds = %5
  %20 = icmp eq i64 %17, 0
  br i1 %20, label %21, label %23

21:                                               ; preds = %19
  %22 = icmp eq i64 %1, 4
  br label %124

23:                                               ; preds = %19
  %lz4_in_cap0 = mul i64 %1, 256
  %lz4_in_small = icmp ult i64 %lz4_in_cap0, 65536
  %lz4_in_cap = select i1 %lz4_in_small, i64 65536, i64 %lz4_in_cap0
  %lz4_too_big = icmp ugt i64 %17, %lz4_in_cap
  %lz4_init_cap = select i1 %lz4_too_big, i64 %lz4_in_cap, i64 %17
  %24 = tail call i32 @up_comp_int_db_reserve(ptr %2, i64 %lz4_init_cap)
  %25 = icmp eq i32 %24, 0
  br i1 %25, label %124, label %26

26:                                               ; preds = %23
  %27 = icmp eq i64 %1, 4
  %28 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  br i1 %27, label %29, label %34

29:                                               ; preds = %26
  %30 = load i64, ptr %28, align 8
  br label %121

31:                                               ; preds = %109, %107
  %32 = phi i64 [ %70, %107 ], [ %118, %109 ]
  %33 = icmp ult i64 %103, %1
  br i1 %33, label %34, label %121

34:                                               ; preds = %26, %31
  %35 = phi i64 [ %103, %31 ], [ 4, %26 ]
  %36 = add nuw i64 %35, 1
  %37 = getelementptr inbounds i8, ptr %0, i64 %35
  %38 = load i8, ptr %37, align 1
  %39 = zext i8 %38 to i32
  %40 = lshr i32 %39, 4
  %41 = zext nneg i32 %40 to i64
  %42 = icmp eq i32 %40, 15
  br i1 %42, label %43, label %54

43:                                               ; preds = %34, %47
  %44 = phi i64 [ %52, %47 ], [ 15, %34 ]
  %45 = phi i64 [ %48, %47 ], [ %36, %34 ]
  %46 = icmp ult i64 %45, %1
  br i1 %46, label %47, label %124

47:                                               ; preds = %43
  %48 = add nuw i64 %45, 1
  %49 = getelementptr inbounds i8, ptr %0, i64 %45
  %50 = load i8, ptr %49, align 1
  %51 = zext i8 %50 to i64
  %52 = add i64 %44, %51
  %53 = icmp eq i8 %50, -1
  br i1 %53, label %43, label %54

54:                                               ; preds = %47, %34
  %55 = phi i64 [ %41, %34 ], [ %52, %47 ]
  %56 = phi i64 [ %36, %34 ], [ %48, %47 ]
  %57 = add i64 %56, %55
  %58 = icmp ugt i64 %57, %1
  br i1 %58, label %124, label %59

59:                                               ; preds = %54
  %60 = load i64, ptr %28, align 8
  %61 = add i64 %60, %55
  %62 = icmp ugt i64 %61, %17
  br i1 %62, label %124, label %63

63:                                               ; preds = %59
  %64 = load ptr, ptr %2, align 8
  %65 = getelementptr inbounds i8, ptr %64, i64 %60
  %66 = getelementptr inbounds i8, ptr %0, i64 %56
  %67 = tail call ptr @memcpy(ptr %65, ptr nonnull %66, i64 %55)
  %68 = load i64, ptr %28, align 8
  %69 = add i64 %68, %55
  %70 = freeze i64 %69
  store i64 %70, ptr %28, align 8
  %71 = icmp ult i64 %57, %1
  br i1 %71, label %72, label %121

72:                                               ; preds = %63
  %73 = add i64 %57, 2
  %74 = icmp ugt i64 %73, %1
  br i1 %74, label %124, label %75

75:                                               ; preds = %72
  %76 = getelementptr inbounds i8, ptr %0, i64 %57
  %77 = load i8, ptr %76, align 1
  %78 = zext i8 %77 to i64
  %79 = getelementptr i8, ptr %76, i64 1
  %80 = load i8, ptr %79, align 1
  %81 = zext i8 %80 to i64
  %82 = shl nuw nsw i64 %81, 8
  %83 = or disjoint i64 %82, %78
  %84 = add nsw i64 %83, -1
  %85 = icmp ult i64 %84, %70
  br i1 %85, label %86, label %124

86:                                               ; preds = %75
  %87 = and i32 %39, 15
  %88 = add nuw nsw i32 %87, 4
  %89 = zext nneg i32 %88 to i64
  %90 = icmp eq i32 %87, 15
  br i1 %90, label %91, label %102

91:                                               ; preds = %86, %95
  %92 = phi i64 [ %96, %95 ], [ %73, %86 ]
  %93 = phi i64 [ %100, %95 ], [ 19, %86 ]
  %94 = icmp ult i64 %92, %1
  br i1 %94, label %95, label %124

95:                                               ; preds = %91
  %96 = add nuw i64 %92, 1
  %97 = getelementptr inbounds i8, ptr %0, i64 %92
  %98 = load i8, ptr %97, align 1
  %99 = zext i8 %98 to i64
  %100 = add i64 %93, %99
  %101 = icmp eq i8 %98, -1
  br i1 %101, label %91, label %102

102:                                              ; preds = %95, %86
  %103 = phi i64 [ %73, %86 ], [ %96, %95 ]
  %104 = phi i64 [ %89, %86 ], [ %100, %95 ]
  %105 = add i64 %104, %70
  %106 = icmp ugt i64 %105, %17
  br i1 %106, label %124, label %107

107:                                              ; preds = %102
  %108 = icmp eq i64 %104, 0
  br i1 %108, label %31, label %109

109:                                              ; preds = %107, %109
  %110 = phi i64 [ %118, %109 ], [ %70, %107 ]
  %111 = phi i64 [ %119, %109 ], [ 0, %107 ]
  %112 = load ptr, ptr %2, align 8
  %113 = sub i64 %110, %83
  %114 = getelementptr inbounds i8, ptr %112, i64 %113
  %115 = load i8, ptr %114, align 1
  %116 = getelementptr inbounds i8, ptr %112, i64 %110
  store i8 %115, ptr %116, align 1
  %117 = load i64, ptr %28, align 8
  %118 = add i64 %117, 1
  store i64 %118, ptr %28, align 8
  %119 = add nuw i64 %111, 1
  %120 = icmp eq i64 %119, %104
  br i1 %120, label %31, label %109

121:                                              ; preds = %31, %63, %29
  %122 = phi i64 [ %30, %29 ], [ %32, %31 ], [ %70, %63 ]
  %123 = icmp eq i64 %122, %17
  br label %124

124:                                              ; preds = %102, %75, %72, %54, %59, %43, %91, %21, %5, %23, %121, %3
  %125 = phi i1 [ false, %3 ], [ %22, %21 ], [ false, %5 ], [ false, %23 ], [ %123, %121 ], [ false, %91 ], [ false, %43 ], [ false, %59 ], [ false, %54 ], [ false, %72 ], [ false, %75 ], [ false, %102 ]
  %126 = zext i1 %125 to i32
  ret i32 %126
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal ptr @up_comp_lz4_decompress_str(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call i32 @up_comp_int_lz4_decompress_raw(ptr %4, i64 %6, ptr nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr %9)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.9, i32 0, i32 0)
  %11 = tail call ptr @up_str_copy_scope(ptr nonnull @.comp_str.3, i64 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp_str.3, ptr %9
  %15 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr nonnull %14, i64 %16)
  tail call void @free(ptr %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  ret ptr %19
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_rle_encode(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %7 = icmp eq i64 %6, 0
  br i1 %7, label %102, label %8

8:                                                ; preds = %1
  %9 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  br label %10

10:                                               ; preds = %8, %96
  %11 = phi i64 [ 0, %8 ], [ %97, %96 ]
  %12 = add nuw i64 %11, 1
  %13 = icmp ult i64 %12, %6
  br i1 %13, label %14, label %33

14:                                               ; preds = %10
  %15 = getelementptr inbounds i8, ptr %4, i64 %11
  %16 = load i8, ptr %15, align 1
  br label %17

17:                                               ; preds = %14, %23
  %18 = phi i64 [ %12, %14 ], [ %25, %23 ]
  %19 = phi i64 [ 1, %14 ], [ %24, %23 ]
  %20 = getelementptr inbounds i8, ptr %4, i64 %18
  %21 = load i8, ptr %20, align 1
  %22 = icmp eq i8 %21, %16
  br i1 %22, label %23, label %29

23:                                               ; preds = %17
  %24 = add nuw nsw i64 %19, 1
  %25 = add i64 %24, %11
  %26 = icmp ult i64 %25, %6
  %27 = icmp ult i64 %19, 127
  %28 = and i1 %27, %26
  br i1 %28, label %17, label %29

29:                                               ; preds = %17, %23
  %30 = phi i64 [ %19, %17 ], [ %24, %23 ]
  %31 = phi i64 [ %18, %17 ], [ %25, %23 ]
  %32 = icmp ugt i64 %30, 2
  br i1 %32, label %35, label %33

33:                                               ; preds = %10, %29
  %34 = icmp ult i64 %11, %6
  br i1 %34, label %57, label %78

35:                                               ; preds = %29
  %36 = call i32 @up_comp_int_db_reserve(ptr nonnull %2, i64 1)
  %37 = icmp eq i32 %36, 0
  br i1 %37, label %54, label %38

38:                                               ; preds = %35
  %39 = trunc i64 %30 to i8
  %40 = sub i8 1, %39
  %41 = load ptr, ptr %2, align 8
  %42 = load i64, ptr %9, align 8
  %43 = add i64 %42, 1
  store i64 %43, ptr %9, align 8
  %44 = getelementptr inbounds i8, ptr %41, i64 %42
  store i8 %40, ptr %44, align 1
  %45 = getelementptr inbounds i8, ptr %4, i64 %11
  %46 = load i8, ptr %45, align 1
  %47 = call i32 @up_comp_int_db_reserve(ptr nonnull %2, i64 1)
  %48 = icmp eq i32 %47, 0
  br i1 %48, label %54, label %49

49:                                               ; preds = %38
  %50 = load ptr, ptr %2, align 8
  %51 = load i64, ptr %9, align 8
  %52 = add i64 %51, 1
  store i64 %52, ptr %9, align 8
  %53 = getelementptr inbounds i8, ptr %50, i64 %51
  store i8 %46, ptr %53, align 1
  br label %96

54:                                               ; preds = %38, %35
  %55 = load ptr, ptr %2, align 8
  tail call void @free(ptr %55)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.10, i32 0, i32 0)
  %56 = tail call i64 @up_bytes_alloc(i64 0)
  br label %106

57:                                               ; preds = %33, %72
  %58 = phi i64 [ %74, %72 ], [ 0, %33 ]
  %59 = phi i64 [ %73, %72 ], [ %11, %33 ]
  %60 = add i64 %59, 2
  %61 = icmp ult i64 %60, %6
  br i1 %61, label %62, label %72

62:                                               ; preds = %57
  %63 = getelementptr inbounds i8, ptr %4, i64 %59
  %64 = load i8, ptr %63, align 1
  %65 = getelementptr i8, ptr %63, i64 1
  %66 = load i8, ptr %65, align 1
  %67 = icmp eq i8 %64, %66
  br i1 %67, label %68, label %72

68:                                               ; preds = %62
  %69 = getelementptr inbounds i8, ptr %4, i64 %60
  %70 = load i8, ptr %69, align 1
  %71 = icmp eq i8 %64, %70
  br i1 %71, label %78, label %72

72:                                               ; preds = %68, %62, %57
  %73 = add nuw i64 %59, 1
  %74 = add nuw nsw i64 %58, 1
  %75 = icmp ult i64 %73, %6
  %76 = icmp ult i64 %58, 127
  %77 = select i1 %75, i1 %76, i1 false
  br i1 %77, label %57, label %78

78:                                               ; preds = %72, %68, %33
  %79 = phi i64 [ %11, %33 ], [ %59, %68 ], [ %73, %72 ]
  %80 = phi i64 [ 0, %33 ], [ %58, %68 ], [ %74, %72 ]
  %81 = call i32 @up_comp_int_db_reserve(ptr nonnull %2, i64 1)
  %82 = icmp eq i32 %81, 0
  br i1 %82, label %93, label %83

83:                                               ; preds = %78
  %84 = trunc i64 %80 to i8
  %85 = add i8 %84, -1
  %86 = load ptr, ptr %2, align 8
  %87 = load i64, ptr %9, align 8
  %88 = add i64 %87, 1
  store i64 %88, ptr %9, align 8
  %89 = getelementptr inbounds i8, ptr %86, i64 %87
  store i8 %85, ptr %89, align 1
  %90 = getelementptr inbounds i8, ptr %4, i64 %11
  %91 = call i32 @up_comp_int_db_append(ptr nonnull %2, ptr %90, i64 %80)
  %92 = icmp eq i32 %91, 0
  br i1 %92, label %93, label %96

93:                                               ; preds = %78, %83
  %94 = load ptr, ptr %2, align 8
  tail call void @free(ptr %94)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.10, i32 0, i32 0)
  %95 = tail call i64 @up_bytes_alloc(i64 0)
  br label %106

96:                                               ; preds = %83, %49
  %97 = phi i64 [ %31, %49 ], [ %79, %83 ]
  %98 = icmp ult i64 %97, %6
  br i1 %98, label %10, label %99

99:                                               ; preds = %96
  %100 = load ptr, ptr %2, align 8
  %101 = load i64, ptr %9, align 8
  br label %102

102:                                              ; preds = %99, %1
  %103 = phi i64 [ %101, %99 ], [ 0, %1 ]
  %104 = phi ptr [ %100, %99 ], [ null, %1 ]
  %105 = tail call i64 @up_comp_int_bytes_from_buf(ptr %104, i64 %103)
  tail call void @free(ptr %104)
  br label %106

106:                                              ; preds = %93, %54, %102
  %107 = phi i64 [ %105, %102 ], [ %95, %93 ], [ %56, %54 ]
  ret i64 %107
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_db_append(ptr nocapture %0, ptr %1, i64 %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %16, label %5

5:                                                ; preds = %3
  %6 = tail call i32 @up_comp_int_db_reserve(ptr %0, i64 %2)
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %5
  %9 = load ptr, ptr %0, align 8
  %10 = getelementptr inbounds %UpCompDynBuf, ptr %0, i64 0, i32 1
  %11 = load i64, ptr %10, align 8
  %12 = getelementptr inbounds i8, ptr %9, i64 %11
  %13 = tail call ptr @memcpy(ptr %12, ptr %1, i64 %2)
  %14 = load i64, ptr %10, align 8
  %15 = add i64 %14, %2
  store i64 %15, ptr %10, align 8
  br label %16

16:                                               ; preds = %5, %3, %8
  %17 = phi i32 [ 1, %8 ], [ 1, %3 ], [ 0, %5 ]
  ret i32 %17
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_rle_decode(i64 %0) {
  %2 = alloca %UpCompDynBuf, align 8
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %7 = icmp eq i64 %6, 0
  br i1 %7, label %62, label %8

8:                                                ; preds = %1
  %9 = getelementptr inbounds %UpCompDynBuf, ptr %2, i64 0, i32 1
  br label %10

10:                                               ; preds = %8, %56
  %11 = phi i64 [ 0, %8 ], [ %57, %56 ]
  %12 = add nuw i64 %11, 1
  %13 = getelementptr inbounds i8, ptr %4, i64 %11
  %14 = load i8, ptr %13, align 1
  %15 = sext i8 %14 to i64
  %16 = icmp sgt i8 %14, -1
  br i1 %16, label %17, label %32

17:                                               ; preds = %10
  %18 = add nuw i8 %14, 1
  %19 = zext i8 %18 to i64
  %20 = add i64 %12, %19
  %21 = icmp ugt i64 %20, %6
  br i1 %21, label %22, label %25

22:                                               ; preds = %17
  %23 = load ptr, ptr %2, align 8
  tail call void @free(ptr %23)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.11, i32 0, i32 0)
  %24 = tail call i64 @up_bytes_alloc(i64 0)
  br label %66

25:                                               ; preds = %17
  %26 = getelementptr inbounds i8, ptr %4, i64 %12
  %27 = call i32 @up_comp_int_db_append(ptr nonnull %2, ptr nonnull %26, i64 %19)
  %28 = icmp eq i32 %27, 0
  br i1 %28, label %29, label %56

29:                                               ; preds = %25
  %30 = load ptr, ptr %2, align 8
  tail call void @free(ptr %30)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.12, i32 0, i32 0)
  %31 = tail call i64 @up_bytes_alloc(i64 0)
  br label %66

32:                                               ; preds = %10
  %33 = icmp eq i8 %14, -128
  br i1 %33, label %56, label %34

34:                                               ; preds = %32
  %35 = sub nsw i64 1, %15
  %36 = icmp ult i64 %12, %6
  br i1 %36, label %40, label %37

37:                                               ; preds = %34
  %38 = load ptr, ptr %2, align 8
  tail call void @free(ptr %38)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.13, i32 0, i32 0)
  %39 = tail call i64 @up_bytes_alloc(i64 0)
  br label %66

40:                                               ; preds = %34
  %41 = getelementptr inbounds i8, ptr %4, i64 %12
  %42 = load i8, ptr %41, align 1
  %43 = call i32 @up_comp_int_db_reserve(ptr nonnull %2, i64 %35)
  %44 = icmp eq i32 %43, 0
  br i1 %44, label %45, label %48

45:                                               ; preds = %40
  %46 = load ptr, ptr %2, align 8
  tail call void @free(ptr %46)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.12, i32 0, i32 0)
  %47 = tail call i64 @up_bytes_alloc(i64 0)
  br label %66

48:                                               ; preds = %40
  %49 = add nuw i64 %11, 2
  %50 = load ptr, ptr %2, align 8
  %51 = load i64, ptr %9, align 8
  %52 = getelementptr inbounds i8, ptr %50, i64 %51
  %53 = zext i8 %42 to i32
  %54 = tail call ptr @memset(ptr %52, i32 %53, i64 %35)
  %55 = add i64 %51, %35
  store i64 %55, ptr %9, align 8
  br label %56

56:                                               ; preds = %32, %25, %48
  %57 = phi i64 [ %49, %48 ], [ %12, %32 ], [ %20, %25 ]
  %58 = icmp ult i64 %57, %6
  br i1 %58, label %10, label %59

59:                                               ; preds = %56
  %60 = load ptr, ptr %2, align 8
  %61 = load i64, ptr %9, align 8
  br label %62

62:                                               ; preds = %59, %1
  %63 = phi i64 [ %61, %59 ], [ 0, %1 ]
  %64 = phi ptr [ %60, %59 ], [ null, %1 ]
  %65 = tail call i64 @up_comp_int_bytes_from_buf(ptr %64, i64 %63)
  tail call void @free(ptr %64)
  br label %66

66:                                               ; preds = %45, %37, %29, %22, %62
  %67 = phi i64 [ %65, %62 ], [ %31, %29 ], [ %24, %22 ], [ %47, %45 ], [ %39, %37 ]
  ret i64 %67
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_db_reserve(ptr nocapture %0, i64 %1) unnamed_addr {
  %cap = load i64, ptr @up_comp_tls_max_out, align 8
  %too_big_arg = icmp ugt i64 %1, %cap
  br i1 %too_big_arg, label %cap_fail, label %chk_sum

cap_fail:
  ret i32 0

chk_sum:
  %3 = getelementptr inbounds %UpCompDynBuf, ptr %0, i64 0, i32 1
  %4 = load i64, ptr %3, align 8
  %5 = add i64 %4, %1
  %wrap_sum = icmp ult i64 %5, %4
  %over_cap = icmp ugt i64 %5, %cap
  %bad_sum = or i1 %wrap_sum, %over_cap
  br i1 %bad_sum, label %cap_fail, label %ok_sum

ok_sum:
  %6 = getelementptr inbounds %UpCompDynBuf, ptr %0, i64 0, i32 2
  %7 = load i64, ptr %6, align 8
  %8 = icmp ugt i64 %5, %7
  br i1 %8, label %9, label %22

9:                                                ; preds = %ok_sum
  %10 = icmp eq i64 %7, 0
  %11 = shl i64 %7, 1
  %12 = select i1 %10, i64 256, i64 %11
  br label %13

13:                                               ; preds = %13, %9
  %14 = phi i64 [ %12, %9 ], [ %16, %13 ]
  %15 = icmp ult i64 %14, %5
  %16 = shl i64 %14, 1
  br i1 %15, label %13, label %17

17:                                               ; preds = %13
  %18 = load ptr, ptr %0, align 8
  %19 = tail call ptr @realloc(ptr %18, i64 %14)
  %20 = icmp eq ptr %19, null
  br i1 %20, label %22, label %21

21:                                               ; preds = %17
  store ptr %19, ptr %0, align 8
  store i64 %14, ptr %6, align 8
  br label %22

22:                                               ; preds = %21, %17, %ok_sum
  %23 = phi i32 [ 1, %ok_sum ], [ 1, %21 ], [ 0, %17 ]
  ret i32 %23
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zip_pack(i64 %0, i64 %1, i64 %2) {
  %4 = alloca %UpCompDynBuf, align 8
  %5 = alloca %UpCompDynBuf, align 8
  %6 = alloca %UpCompDynBuf, align 8
  %7 = alloca [30 x i8], align 16
  %8 = alloca [46 x i8], align 16
  %9 = alloca [22 x i8], align 16
  %10 = tail call i64 @up_list_len(i64 %0)
  %11 = tail call i64 @up_list_len(i64 %1)
  %12 = icmp eq i64 %10, %11
  br i1 %12, label %15, label %13

13:                                               ; preds = %3
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.14, i32 0, i32 0)
  %14 = tail call i64 @up_bytes_alloc(i64 0)
  br label %230

15:                                               ; preds = %3
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  %16 = icmp sgt i64 %10, 0
  br i1 %16, label %17, label %185

17:                                               ; preds = %15
  %18 = icmp sgt i64 %2, 0
  %19 = trunc i64 %2 to i32
  %20 = getelementptr inbounds %UpCompDynBuf, ptr %6, i64 0, i32 1
  %21 = getelementptr inbounds %UpCompDynBuf, ptr %4, i64 0, i32 1
  %22 = getelementptr inbounds i8, ptr %7, i64 1
  %23 = getelementptr inbounds i8, ptr %7, i64 2
  %24 = getelementptr inbounds i8, ptr %7, i64 3
  %25 = getelementptr inbounds i8, ptr %7, i64 4
  %26 = getelementptr inbounds i8, ptr %7, i64 5
  %27 = getelementptr inbounds i8, ptr %7, i64 8
  %28 = getelementptr inbounds i8, ptr %7, i64 9
  %29 = getelementptr inbounds i8, ptr %7, i64 14
  %30 = getelementptr inbounds i8, ptr %7, i64 15
  %31 = getelementptr inbounds i8, ptr %7, i64 16
  %32 = getelementptr inbounds i8, ptr %7, i64 17
  %33 = getelementptr inbounds i8, ptr %7, i64 18
  %34 = getelementptr inbounds i8, ptr %7, i64 19
  %35 = getelementptr inbounds i8, ptr %7, i64 20
  %36 = getelementptr inbounds i8, ptr %7, i64 21
  %37 = getelementptr inbounds i8, ptr %7, i64 22
  %38 = getelementptr inbounds i8, ptr %7, i64 23
  %39 = getelementptr inbounds i8, ptr %7, i64 24
  %40 = getelementptr inbounds i8, ptr %7, i64 25
  %41 = getelementptr inbounds i8, ptr %7, i64 26
  %42 = getelementptr inbounds i8, ptr %7, i64 27
  %43 = getelementptr inbounds i8, ptr %8, i64 1
  %44 = getelementptr inbounds i8, ptr %8, i64 2
  %45 = getelementptr inbounds i8, ptr %8, i64 3
  %46 = getelementptr inbounds i8, ptr %8, i64 4
  %47 = getelementptr inbounds i8, ptr %8, i64 5
  %48 = getelementptr inbounds i8, ptr %8, i64 6
  %49 = getelementptr inbounds i8, ptr %8, i64 7
  %50 = getelementptr inbounds i8, ptr %8, i64 10
  %51 = getelementptr inbounds i8, ptr %8, i64 11
  %52 = getelementptr inbounds i8, ptr %8, i64 16
  %53 = getelementptr inbounds i8, ptr %8, i64 17
  %54 = getelementptr inbounds i8, ptr %8, i64 18
  %55 = getelementptr inbounds i8, ptr %8, i64 19
  %56 = getelementptr inbounds i8, ptr %8, i64 20
  %57 = getelementptr inbounds i8, ptr %8, i64 21
  %58 = getelementptr inbounds i8, ptr %8, i64 22
  %59 = getelementptr inbounds i8, ptr %8, i64 23
  %60 = getelementptr inbounds i8, ptr %8, i64 24
  %61 = getelementptr inbounds i8, ptr %8, i64 25
  %62 = getelementptr inbounds i8, ptr %8, i64 26
  %63 = getelementptr inbounds i8, ptr %8, i64 27
  %64 = getelementptr inbounds i8, ptr %8, i64 28
  %65 = getelementptr inbounds i8, ptr %8, i64 29
  %66 = getelementptr inbounds i8, ptr %8, i64 42
  %67 = getelementptr inbounds i8, ptr %8, i64 43
  %68 = getelementptr inbounds i8, ptr %8, i64 44
  %69 = getelementptr inbounds i8, ptr %8, i64 45
  br label %70

70:                                               ; preds = %17, %117
  %71 = phi i64 [ 0, %17 ], [ %173, %117 ]
  %72 = call ptr @up_list_elem_ptr_8(i64 %0, i64 %71, i32 0, i32 0)
  %73 = load ptr, ptr %72, align 8
  %74 = call ptr @up_list_elem_ptr_8(i64 %1, i64 %71, i32 0, i32 0)
  %75 = load i64, ptr %74, align 8
  %76 = call ptr @up_deref(i64 %75, i32 2147483620, i32 0, i32 0)
  %77 = call i64 @strlen(ptr %73)
  %78 = load ptr, ptr %76, align 8
  %79 = getelementptr inbounds %UpCompUpBytes, ptr %76, i64 0, i32 1
  %80 = load i64, ptr %79, align 8
  %81 = icmp eq i64 %80, 0
  br i1 %81, label %106, label %82

82:                                               ; preds = %70, %89
  %83 = phi i32 [ %99, %89 ], [ -1, %70 ]
  %84 = phi i64 [ %90, %89 ], [ 0, %70 ]
  %85 = getelementptr inbounds i8, ptr %78, i64 %84
  %86 = load i8, ptr %85, align 1
  %87 = zext i8 %86 to i32
  %88 = xor i32 %83, %87
  br label %92

89:                                               ; preds = %92
  %90 = add nuw i64 %84, 1
  %91 = icmp eq i64 %90, %80
  br i1 %91, label %102, label %82

92:                                               ; preds = %92, %82
  %93 = phi i32 [ %88, %82 ], [ %99, %92 ]
  %94 = phi i32 [ 0, %82 ], [ %100, %92 ]
  %95 = and i32 %93, 1
  %96 = lshr i32 %93, 1
  %97 = icmp eq i32 %95, 0
  %98 = select i1 %97, i32 0, i32 -306674912
  %99 = xor i32 %98, %96
  %100 = add nuw nsw i32 %94, 1
  %101 = icmp eq i32 %100, 8
  br i1 %101, label %89, label %92

102:                                              ; preds = %89
  %103 = xor i32 %99, -1
  %104 = icmp sgt i64 %80, 0
  %105 = and i1 %18, %104
  br i1 %105, label %110, label %107

106:                                              ; preds = %70
  br i1 %18, label %109, label %107

107:                                              ; preds = %106, %102
  %108 = phi i32 [ 0, %106 ], [ %103, %102 ]
  br label %115

109:                                              ; preds = %106
  br label %115

110:                                              ; preds = %102
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %6, i8 0, i64 24, i1 false)
  %111 = load ptr, ptr %76, align 8
  %112 = load i64, ptr %79, align 8
  %113 = call i32 @up_comp_int_deflate_raw_buf(ptr %111, i64 %112, i32 %19, ptr nonnull %6)
  %114 = icmp eq i32 %113, 0
  br i1 %114, label %175, label %117

115:                                              ; preds = %109, %107
  %116 = phi i32 [ %108, %107 ], [ 0, %109 ]
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %6, i8 0, i64 24, i1 false)
  br label %117

117:                                              ; preds = %115, %110
  %118 = phi ptr [ %20, %110 ], [ %79, %115 ]
  %119 = phi i8 [ 8, %110 ], [ 0, %115 ]
  %120 = phi i32 [ %103, %110 ], [ %116, %115 ]
  %121 = phi ptr [ %6, %110 ], [ %76, %115 ]
  %122 = load i64, ptr %118, align 8
  %123 = load ptr, ptr %121, align 8
  %124 = load i64, ptr %21, align 8
  %125 = call ptr @memset(ptr nonnull %7, i32 0, i64 30)
  store i8 80, ptr %7, align 16
  store i8 75, ptr %22, align 1
  store i8 3, ptr %23, align 2
  store i8 4, ptr %24, align 1
  store i8 20, ptr %25, align 4
  store i8 0, ptr %26, align 1
  store i8 %119, ptr %27, align 8
  store i8 0, ptr %28, align 1
  %126 = trunc i32 %120 to i8
  store i8 %126, ptr %29, align 2
  %127 = lshr i32 %120, 8
  %128 = trunc i32 %127 to i8
  store i8 %128, ptr %30, align 1
  %129 = lshr i32 %120, 16
  %130 = trunc i32 %129 to i8
  store i8 %130, ptr %31, align 16
  %131 = lshr i32 %120, 24
  %132 = trunc i32 %131 to i8
  store i8 %132, ptr %32, align 1
  %133 = trunc i64 %122 to i8
  store i8 %133, ptr %33, align 2
  %134 = lshr i64 %122, 8
  %135 = trunc i64 %134 to i8
  store i8 %135, ptr %34, align 1
  %136 = lshr i64 %122, 16
  %137 = trunc i64 %136 to i8
  store i8 %137, ptr %35, align 4
  %138 = lshr i64 %122, 24
  %139 = trunc i64 %138 to i8
  store i8 %139, ptr %36, align 1
  %140 = load i64, ptr %79, align 8
  %141 = trunc i64 %140 to i8
  store i8 %141, ptr %37, align 2
  %142 = lshr i64 %140, 8
  %143 = trunc i64 %142 to i8
  store i8 %143, ptr %38, align 1
  %144 = lshr i64 %140, 16
  %145 = trunc i64 %144 to i8
  store i8 %145, ptr %39, align 8
  %146 = lshr i64 %140, 24
  %147 = trunc i64 %146 to i8
  store i8 %147, ptr %40, align 1
  %148 = trunc i64 %77 to i8
  store i8 %148, ptr %41, align 2
  %149 = lshr i64 %77, 8
  %150 = trunc i64 %149 to i8
  store i8 %150, ptr %42, align 1
  %151 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %7, i64 30)
  %152 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr %73, i64 %77)
  %153 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr %123, i64 %122)
  %154 = load ptr, ptr %6, align 8
  call void @free(ptr %154)
  %155 = call ptr @memset(ptr nonnull %8, i32 0, i64 46)
  store i8 80, ptr %8, align 16
  store i8 75, ptr %43, align 1
  store i8 1, ptr %44, align 2
  store i8 2, ptr %45, align 1
  store i8 20, ptr %46, align 4
  store i8 0, ptr %47, align 1
  store i8 20, ptr %48, align 2
  store i8 0, ptr %49, align 1
  store i8 %119, ptr %50, align 2
  store i8 0, ptr %51, align 1
  store i8 %126, ptr %52, align 16
  store i8 %128, ptr %53, align 1
  store i8 %130, ptr %54, align 2
  store i8 %132, ptr %55, align 1
  store i8 %133, ptr %56, align 4
  store i8 %135, ptr %57, align 1
  store i8 %137, ptr %58, align 2
  store i8 %139, ptr %59, align 1
  %156 = load i64, ptr %79, align 8
  %157 = trunc i64 %156 to i8
  store i8 %157, ptr %60, align 8
  %158 = lshr i64 %156, 8
  %159 = trunc i64 %158 to i8
  store i8 %159, ptr %61, align 1
  %160 = lshr i64 %156, 16
  %161 = trunc i64 %160 to i8
  store i8 %161, ptr %62, align 2
  %162 = lshr i64 %156, 24
  %163 = trunc i64 %162 to i8
  store i8 %163, ptr %63, align 1
  store i8 %148, ptr %64, align 4
  store i8 %150, ptr %65, align 1
  %164 = trunc i64 %124 to i8
  store i8 %164, ptr %66, align 2
  %165 = lshr i64 %124, 8
  %166 = trunc i64 %165 to i8
  store i8 %166, ptr %67, align 1
  %167 = lshr i64 %124, 16
  %168 = trunc i64 %167 to i8
  store i8 %168, ptr %68, align 4
  %169 = lshr i64 %124, 24
  %170 = trunc i64 %169 to i8
  store i8 %170, ptr %69, align 1
  %171 = call i32 @up_comp_int_db_append(ptr nonnull %5, ptr nonnull %8, i64 46)
  %172 = call i32 @up_comp_int_db_append(ptr nonnull %5, ptr %73, i64 %77)
  %173 = add nuw nsw i64 %71, 1
  %174 = icmp eq i64 %173, %10
  br i1 %174, label %180, label %70

175:                                              ; preds = %110
  %176 = load ptr, ptr %6, align 8
  call void @free(ptr %176)
  %177 = load ptr, ptr %4, align 8
  call void @free(ptr %177)
  %178 = load ptr, ptr %5, align 8
  call void @free(ptr %178)
  call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.15, i32 0, i32 0)
  %179 = call i64 @up_bytes_alloc(i64 0)
  br label %228

180:                                              ; preds = %117
  %181 = load i64, ptr %21, align 8
  %182 = load ptr, ptr %5, align 8
  %183 = getelementptr inbounds %UpCompDynBuf, ptr %5, i64 0, i32 1
  %184 = load i64, ptr %183, align 8
  br label %185

185:                                              ; preds = %180, %15
  %186 = phi i64 [ %184, %180 ], [ 0, %15 ]
  %187 = phi ptr [ %182, %180 ], [ null, %15 ]
  %188 = phi i64 [ %181, %180 ], [ 0, %15 ]
  %189 = getelementptr inbounds %UpCompDynBuf, ptr %4, i64 0, i32 1
  %190 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr %187, i64 %186)
  %191 = call ptr @memset(ptr nonnull %9, i32 0, i64 22)
  store i8 80, ptr %9, align 16
  %192 = getelementptr inbounds i8, ptr %9, i64 1
  store i8 75, ptr %192, align 1
  %193 = getelementptr inbounds i8, ptr %9, i64 2
  store i8 5, ptr %193, align 2
  %194 = getelementptr inbounds i8, ptr %9, i64 3
  store i8 6, ptr %194, align 1
  %195 = getelementptr inbounds i8, ptr %9, i64 8
  %196 = trunc i64 %10 to i8
  store i8 %196, ptr %195, align 8
  %197 = lshr i64 %10, 8
  %198 = trunc i64 %197 to i8
  %199 = getelementptr inbounds i8, ptr %9, i64 9
  store i8 %198, ptr %199, align 1
  %200 = getelementptr inbounds i8, ptr %9, i64 10
  store i8 %196, ptr %200, align 2
  %201 = getelementptr inbounds i8, ptr %9, i64 11
  store i8 %198, ptr %201, align 1
  %202 = getelementptr inbounds i8, ptr %9, i64 12
  %203 = trunc i64 %186 to i8
  store i8 %203, ptr %202, align 4
  %204 = lshr i64 %186, 8
  %205 = trunc i64 %204 to i8
  %206 = getelementptr inbounds i8, ptr %9, i64 13
  store i8 %205, ptr %206, align 1
  %207 = lshr i64 %186, 16
  %208 = trunc i64 %207 to i8
  %209 = getelementptr inbounds i8, ptr %9, i64 14
  store i8 %208, ptr %209, align 2
  %210 = lshr i64 %186, 24
  %211 = trunc i64 %210 to i8
  %212 = getelementptr inbounds i8, ptr %9, i64 15
  store i8 %211, ptr %212, align 1
  %213 = getelementptr inbounds i8, ptr %9, i64 16
  %214 = trunc i64 %188 to i8
  store i8 %214, ptr %213, align 16
  %215 = lshr i64 %188, 8
  %216 = trunc i64 %215 to i8
  %217 = getelementptr inbounds i8, ptr %9, i64 17
  store i8 %216, ptr %217, align 1
  %218 = lshr i64 %188, 16
  %219 = trunc i64 %218 to i8
  %220 = getelementptr inbounds i8, ptr %9, i64 18
  store i8 %219, ptr %220, align 2
  %221 = lshr i64 %188, 24
  %222 = trunc i64 %221 to i8
  %223 = getelementptr inbounds i8, ptr %9, i64 19
  store i8 %222, ptr %223, align 1
  %224 = call i32 @up_comp_int_db_append(ptr nonnull %4, ptr nonnull %9, i64 22)
  call void @free(ptr %187)
  %225 = load ptr, ptr %4, align 8
  %226 = load i64, ptr %189, align 8
  %227 = call i64 @up_comp_int_bytes_from_buf(ptr %225, i64 %226)
  call void @free(ptr %225)
  br label %228

228:                                              ; preds = %175, %185
  %229 = phi i64 [ %227, %185 ], [ %179, %175 ]
  br label %230

230:                                              ; preds = %228, %13
  %231 = phi i64 [ %14, %13 ], [ %229, %228 ]
  ret i64 %231
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zip_list(i64 %0) {
  %2 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %UpCompUpBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = icmp ult i64 %5, 22
  br i1 %6, label %21, label %7

7:                                                ; preds = %1
  %8 = tail call i64 @llvm.usub.sat.i64(i64 %5, i64 65557)
  %9 = add i64 %5, -22
  %10 = getelementptr inbounds i8, ptr %3, i64 %9
  %11 = load i32, ptr %10, align 1
  %12 = icmp eq i32 %11, 101010256
  br i1 %12, label %24, label %13

13:                                               ; preds = %7, %16
  %14 = phi i64 [ %17, %16 ], [ %9, %7 ]
  %15 = icmp eq i64 %14, %8
  br i1 %15, label %21, label %16

16:                                               ; preds = %13
  %17 = add i64 %14, -1
  %18 = getelementptr inbounds i8, ptr %3, i64 %17
  %19 = load i32, ptr %18, align 1
  %20 = icmp eq i32 %19, 101010256
  br i1 %20, label %24, label %13

21:                                               ; preds = %13, %1
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.16, i32 0, i32 0)
  %22 = tail call i32 @up_scope_current()
  %23 = tail call i64 @up_list_new(i32 %22, i64 0, i64 8, i8 2, i32 0, i32 0)
  br label %70

24:                                               ; preds = %16, %7
  %25 = phi i64 [ %9, %7 ], [ %17, %16 ]
  %26 = getelementptr inbounds i8, ptr %3, i64 %25
  %27 = getelementptr inbounds i8, ptr %26, i64 10
  %28 = load i16, ptr %27, align 1
  %29 = getelementptr inbounds i8, ptr %26, i64 16
  %30 = load i32, ptr %29, align 1
  %31 = tail call i32 @up_scope_current()
  %32 = tail call i64 @up_list_new(i32 %31, i64 0, i64 8, i8 2, i32 0, i32 0)
  %33 = icmp eq i16 %28, 0
  br i1 %33, label %70, label %34

34:                                               ; preds = %24
  %35 = zext i32 %30 to i64
  br label %36

36:                                               ; preds = %34, %61
  %37 = phi i64 [ %67, %61 ], [ %35, %34 ]
  %38 = phi i16 [ %68, %61 ], [ 0, %34 ]
  %39 = add i64 %37, 46
  %40 = icmp ugt i64 %39, %5
  br i1 %40, label %45, label %41

41:                                               ; preds = %36
  %42 = getelementptr inbounds i8, ptr %3, i64 %37
  %43 = load i32, ptr %42, align 1
  %44 = icmp eq i32 %43, 33639248
  br i1 %44, label %46, label %45

45:                                               ; preds = %41, %36
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.17, i32 0, i32 0)
  br label %70

46:                                               ; preds = %41
  %47 = getelementptr inbounds i8, ptr %42, i64 28
  %48 = load i16, ptr %47, align 1
  %49 = getelementptr inbounds i8, ptr %42, i64 30
  %50 = load i16, ptr %49, align 1
  %51 = getelementptr inbounds i8, ptr %42, i64 32
  %52 = load i16, ptr %51, align 1
  %53 = zext i16 %48 to i64
  %54 = zext i16 %50 to i64
  %55 = zext i16 %52 to i64
  %56 = add nuw nsw i64 %54, %53
  %57 = add i64 %56, %39
  %58 = add i64 %57, %55
  %59 = icmp ugt i64 %58, %5
  br i1 %59, label %60, label %61

60:                                               ; preds = %46
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.18, i32 0, i32 0)
  br label %70

61:                                               ; preds = %46
  %62 = getelementptr inbounds i8, ptr %42, i64 46
  %63 = tail call ptr @up_str_copy_scope(ptr nonnull %62, i64 %53)
  %64 = tail call ptr @up_list_push_slot(i64 %32, i32 0, i32 0)
  store ptr %63, ptr %64, align 8
  %65 = add i64 %39, %53
  %66 = add i64 %65, %54
  %67 = add i64 %66, %55
  %68 = add nuw i16 %38, 1
  %69 = icmp eq i16 %68, %28
  br i1 %69, label %70, label %36

70:                                               ; preds = %61, %24, %45, %60, %21
  %71 = phi i64 [ %23, %21 ], [ %32, %60 ], [ %32, %45 ], [ %32, %24 ], [ %32, %61 ]
  ret i64 %71
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_zip_extract(i64 %0, ptr %1) {
  %3 = alloca %UpCompDynBuf, align 8
  %4 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %UpCompUpBytes, ptr %4, i64 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = icmp ult i64 %7, 22
  br i1 %8, label %23, label %9

9:                                                ; preds = %2
  %10 = tail call i64 @llvm.usub.sat.i64(i64 %7, i64 65557)
  %11 = add i64 %7, -22
  %12 = getelementptr inbounds i8, ptr %5, i64 %11
  %13 = load i32, ptr %12, align 1
  %14 = icmp eq i32 %13, 101010256
  br i1 %14, label %25, label %15

15:                                               ; preds = %9, %18
  %16 = phi i64 [ %19, %18 ], [ %11, %9 ]
  %17 = icmp eq i64 %16, %10
  br i1 %17, label %23, label %18

18:                                               ; preds = %15
  %19 = add i64 %16, -1
  %20 = getelementptr inbounds i8, ptr %5, i64 %19
  %21 = load i32, ptr %20, align 1
  %22 = icmp eq i32 %21, 101010256
  br i1 %22, label %25, label %15

23:                                               ; preds = %15, %2
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.19, i32 0, i32 0)
  %24 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

25:                                               ; preds = %18, %9
  %26 = phi i64 [ %11, %9 ], [ %19, %18 ]
  %27 = tail call i64 @strlen(ptr %1)
  %28 = getelementptr inbounds i8, ptr %5, i64 %26
  %29 = getelementptr inbounds i8, ptr %28, i64 10
  %30 = load i16, ptr %29, align 1
  %31 = icmp eq i16 %30, 0
  br i1 %31, label %190, label %32

32:                                               ; preds = %25
  %33 = getelementptr inbounds i8, ptr %28, i64 16
  %34 = load i32, ptr %33, align 1
  %35 = zext i32 %34 to i64
  br label %36

36:                                               ; preds = %32, %184
  %37 = phi i64 [ %187, %184 ], [ %35, %32 ]
  %38 = phi i16 [ %188, %184 ], [ 0, %32 ]
  %39 = add i64 %37, 46
  %40 = icmp ugt i64 %39, %7
  br i1 %40, label %45, label %41

41:                                               ; preds = %36
  %42 = getelementptr inbounds i8, ptr %5, i64 %37
  %43 = load i32, ptr %42, align 1
  %44 = icmp eq i32 %43, 33639248
  br i1 %44, label %47, label %45

45:                                               ; preds = %36, %41
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.20, i32 0, i32 0)
  %46 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

47:                                               ; preds = %41
  %48 = getelementptr inbounds i8, ptr %42, i64 10
  %49 = load i16, ptr %48, align 1
  %50 = getelementptr inbounds i8, ptr %42, i64 16
  %51 = load i32, ptr %50, align 1
  %52 = getelementptr inbounds i8, ptr %42, i64 20
  %53 = load i32, ptr %52, align 1
  %54 = getelementptr inbounds i8, ptr %42, i64 24
  %55 = load i32, ptr %54, align 1
  %56 = getelementptr inbounds i8, ptr %42, i64 28
  %57 = load i16, ptr %56, align 1
  %58 = getelementptr inbounds i8, ptr %42, i64 30
  %59 = load i16, ptr %58, align 1
  %60 = getelementptr inbounds i8, ptr %42, i64 32
  %61 = load i16, ptr %60, align 1
  %62 = getelementptr inbounds i8, ptr %42, i64 42
  %63 = load i32, ptr %62, align 1
  %64 = zext i16 %57 to i64
  %65 = zext i16 %59 to i64
  %66 = zext i16 %61 to i64
  %67 = add nuw nsw i64 %65, %64
  %68 = add i64 %67, %39
  %69 = add i64 %68, %66
  %70 = icmp ugt i64 %69, %7
  br i1 %70, label %71, label %73

71:                                               ; preds = %47
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.21, i32 0, i32 0)
  %72 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

73:                                               ; preds = %47
  %74 = icmp eq i64 %27, %64
  br i1 %74, label %75, label %184

75:                                               ; preds = %73
  %76 = getelementptr inbounds i8, ptr %42, i64 46
  %77 = tail call i32 @memcmp(ptr nonnull %76, ptr %1, i64 %27)
  %78 = icmp eq i32 %77, 0
  br i1 %78, label %79, label %184

79:                                               ; preds = %75
  %80 = zext i32 %63 to i64
  %81 = add nuw nsw i64 %80, 30
  %82 = icmp ugt i64 %81, %7
  br i1 %82, label %87, label %83

83:                                               ; preds = %79
  %84 = getelementptr inbounds i8, ptr %5, i64 %80
  %85 = load i32, ptr %84, align 1
  %86 = icmp eq i32 %85, 67324752
  br i1 %86, label %89, label %87

87:                                               ; preds = %83, %79
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.22, i32 0, i32 0)
  %88 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

89:                                               ; preds = %83
  %90 = getelementptr inbounds i8, ptr %84, i64 26
  %91 = load i16, ptr %90, align 1
  %92 = getelementptr inbounds i8, ptr %84, i64 28
  %93 = load i16, ptr %92, align 1
  %94 = zext i16 %91 to i64
  %95 = add nuw nsw i64 %81, %94
  %96 = zext i16 %93 to i64
  %97 = add nuw nsw i64 %95, %96
  %98 = zext i32 %53 to i64
  %99 = add nuw nsw i64 %97, %98
  %100 = icmp ugt i64 %99, %7
  br i1 %100, label %101, label %103

101:                                              ; preds = %89
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.23, i32 0, i32 0)
  %102 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

103:                                              ; preds = %89
  switch i16 %49, label %182 [
    i16 0, label %104
    i16 8, label %136
  ]

104:                                              ; preds = %103
  %105 = getelementptr inbounds i8, ptr %5, i64 %97
  %106 = icmp eq i32 %53, 0
  br i1 %106, label %129, label %109

107:                                              ; preds = %116
  %108 = xor i32 %126, -1
  br label %129

109:                                              ; preds = %104, %116
  %110 = phi i32 [ %126, %116 ], [ -1, %104 ]
  %111 = phi i64 [ %117, %116 ], [ 0, %104 ]
  %112 = getelementptr inbounds i8, ptr %105, i64 %111
  %113 = load i8, ptr %112, align 1
  %114 = zext i8 %113 to i32
  %115 = xor i32 %110, %114
  br label %119

116:                                              ; preds = %119
  %117 = add nuw nsw i64 %111, 1
  %118 = icmp eq i64 %117, %98
  br i1 %118, label %107, label %109

119:                                              ; preds = %119, %109
  %120 = phi i32 [ %115, %109 ], [ %126, %119 ]
  %121 = phi i32 [ 0, %109 ], [ %127, %119 ]
  %122 = and i32 %120, 1
  %123 = lshr i32 %120, 1
  %124 = icmp eq i32 %122, 0
  %125 = select i1 %124, i32 0, i32 -306674912
  %126 = xor i32 %125, %123
  %127 = add nuw nsw i32 %121, 1
  %128 = icmp eq i32 %127, 8
  br i1 %128, label %116, label %119

129:                                              ; preds = %104, %107
  %130 = phi i32 [ 0, %104 ], [ %108, %107 ]
  %131 = icmp eq i32 %130, %51
  br i1 %131, label %134, label %132

132:                                              ; preds = %129
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.24, i32 0, i32 0)
  %133 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

134:                                              ; preds = %129
  %135 = tail call i64 @up_comp_int_bytes_from_buf(ptr nonnull %105, i64 %98)
  br label %192

136:                                              ; preds = %103
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %137 = getelementptr inbounds i8, ptr %5, i64 %97
  %138 = call i32 @up_comp_int_inflate_raw_buf(ptr nonnull %137, i64 %98, ptr nonnull %3, ptr null)
  %139 = icmp eq i32 %138, 0
  br i1 %139, label %140, label %142

140:                                              ; preds = %136
  %141 = load ptr, ptr %3, align 8
  br label %175

142:                                              ; preds = %136
  %143 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  %144 = load i64, ptr %143, align 8
  %145 = zext i32 %55 to i64
  %146 = icmp eq i64 %144, %145
  %147 = load ptr, ptr %3, align 8
  br i1 %146, label %148, label %175

148:                                              ; preds = %142
  %149 = icmp eq i64 %144, 0
  br i1 %149, label %172, label %152

150:                                              ; preds = %159
  %151 = xor i32 %169, -1
  br label %172

152:                                              ; preds = %148, %159
  %153 = phi i32 [ %169, %159 ], [ -1, %148 ]
  %154 = phi i64 [ %160, %159 ], [ 0, %148 ]
  %155 = getelementptr inbounds i8, ptr %147, i64 %154
  %156 = load i8, ptr %155, align 1
  %157 = zext i8 %156 to i32
  %158 = xor i32 %153, %157
  br label %162

159:                                              ; preds = %162
  %160 = add nuw i64 %154, 1
  %161 = icmp eq i64 %160, %144
  br i1 %161, label %150, label %152

162:                                              ; preds = %162, %152
  %163 = phi i32 [ %158, %152 ], [ %169, %162 ]
  %164 = phi i32 [ 0, %152 ], [ %170, %162 ]
  %165 = and i32 %163, 1
  %166 = lshr i32 %163, 1
  %167 = icmp eq i32 %165, 0
  %168 = select i1 %167, i32 0, i32 -306674912
  %169 = xor i32 %168, %166
  %170 = add nuw nsw i32 %164, 1
  %171 = icmp eq i32 %170, 8
  br i1 %171, label %159, label %162

172:                                              ; preds = %148, %150
  %173 = phi i32 [ 0, %148 ], [ %151, %150 ]
  %174 = icmp eq i32 %173, %51
  br i1 %174, label %178, label %175

175:                                              ; preds = %140, %172, %142
  %176 = phi ptr [ %141, %140 ], [ %147, %172 ], [ %147, %142 ]
  tail call void @free(ptr %176)
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.25, i32 0, i32 0)
  %177 = tail call i64 @up_bytes_alloc(i64 0)
  br label %180

178:                                              ; preds = %172
  %179 = tail call i64 @up_comp_int_bytes_from_buf(ptr %147, i64 %144)
  tail call void @free(ptr %147)
  br label %180

180:                                              ; preds = %178, %175
  %181 = phi i64 [ %177, %175 ], [ %179, %178 ]
  br label %192

182:                                              ; preds = %103
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.26, i32 0, i32 0)
  %183 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

184:                                              ; preds = %75, %73
  %185 = add i64 %39, %64
  %186 = add i64 %185, %65
  %187 = add i64 %186, %66
  %188 = add nuw i16 %38, 1
  %189 = icmp eq i16 %188, %30
  br i1 %189, label %190, label %36

190:                                              ; preds = %184, %25
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.27, i32 0, i32 0)
  %191 = tail call i64 @up_bytes_alloc(i64 0)
  br label %192

192:                                              ; preds = %132, %134, %180, %101, %182, %87, %71, %45, %190, %23
  %193 = phi i64 [ %24, %23 ], [ %191, %190 ], [ %46, %45 ], [ %72, %71 ], [ %88, %87 ], [ %102, %101 ], [ %183, %182 ], [ %181, %180 ], [ %135, %134 ], [ %133, %132 ]
  ret i64 %193
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_tar_pack(i64 %0, i64 %1) {
  %3 = alloca %UpCompDynBuf, align 8
  %4 = alloca [512 x i8], align 16
  %5 = alloca [512 x i8], align 16
  %6 = tail call i64 @up_list_len(i64 %0)
  %7 = tail call i64 @up_list_len(i64 %1)
  %8 = icmp eq i64 %6, %7
  br i1 %8, label %11, label %9

9:                                                ; preds = %2
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.28, i32 0, i32 0)
  %10 = tail call i64 @up_bytes_alloc(i64 0)
  br label %77

11:                                               ; preds = %2
  call void @llvm.memset.p0.i64(ptr nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %12 = call ptr @memset(ptr nonnull %4, i32 0, i64 512)
  %13 = icmp sgt i64 %6, 0
  br i1 %13, label %14, label %27

14:                                               ; preds = %11
  %15 = getelementptr inbounds i8, ptr %5, i64 100
  %16 = getelementptr inbounds i8, ptr %5, i64 108
  %17 = getelementptr inbounds i8, ptr %5, i64 116
  %18 = getelementptr inbounds i8, ptr %5, i64 124
  %19 = getelementptr inbounds i8, ptr %5, i64 136
  %20 = getelementptr inbounds i8, ptr %5, i64 147
  %21 = getelementptr inbounds i8, ptr %5, i64 148
  %22 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 156
  %23 = getelementptr inbounds i8, ptr %5, i64 257
  %24 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 263
  %25 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 264
  %26 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 155
  br label %34

27:                                               ; preds = %74, %11
  %28 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr nonnull %4, i64 512)
  %29 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr nonnull %4, i64 512)
  %30 = load ptr, ptr %3, align 8
  %31 = getelementptr inbounds %UpCompDynBuf, ptr %3, i64 0, i32 1
  %32 = load i64, ptr %31, align 8
  %33 = call i64 @up_comp_int_bytes_from_buf(ptr %30, i64 %32)
  call void @free(ptr %30)
  br label %77

34:                                               ; preds = %14, %74
  %35 = phi i64 [ 0, %14 ], [ %75, %74 ]
  %36 = call ptr @up_list_elem_ptr_8(i64 %0, i64 %35, i32 0, i32 0)
  %37 = load ptr, ptr %36, align 8
  %38 = call ptr @up_list_elem_ptr_8(i64 %1, i64 %35, i32 0, i32 0)
  %39 = load i64, ptr %38, align 8
  %40 = call ptr @up_deref(i64 %39, i32 2147483620, i32 0, i32 0)
  %41 = call i64 @strlen(ptr %37)
  %42 = call i64 @llvm.umin.i64(i64 %41, i64 99)
  %43 = call ptr @memset(ptr nonnull %5, i32 0, i64 512)
  %44 = call ptr @memcpy(ptr nonnull %5, ptr %37, i64 %42)
  %45 = call ptr @memcpy(ptr nonnull %15, ptr nonnull @.comp_str.29, i64 7)
  %46 = call ptr @memcpy(ptr nonnull %16, ptr nonnull @.comp_str.30, i64 7)
  %47 = call ptr @memcpy(ptr nonnull %17, ptr nonnull @.comp_str.30, i64 7)
  %48 = getelementptr inbounds %UpCompUpBytes, ptr %40, i64 0, i32 1
  %49 = load i64, ptr %48, align 8
  call void @up_comp_int_tar_write_octal(ptr nonnull %18, i64 12, i64 %49)
  %50 = call ptr @memset(ptr nonnull %19, i32 48, i64 11)
  store i8 0, ptr %20, align 1
  %51 = call ptr @memset(ptr nonnull %21, i32 32, i64 8)
  store i8 48, ptr %22, align 4
  %52 = call ptr @memcpy(ptr nonnull %23, ptr nonnull @.comp_str.31, i64 6)
  store i8 48, ptr %24, align 1
  store i8 48, ptr %25, align 8
  br label %63

53:                                               ; preds = %63
  %54 = zext i32 %69 to i64
  call void @up_comp_int_tar_write_octal(ptr nonnull %21, i64 7, i64 %54)
  store i8 32, ptr %26, align 1
  %55 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr nonnull %5, i64 512)
  %56 = load ptr, ptr %40, align 8
  %57 = load i64, ptr %48, align 8
  %58 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr %56, i64 %57)
  %59 = load i64, ptr %48, align 8
  %60 = sub i64 0, %59
  %61 = and i64 %60, 511
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %74, label %72

63:                                               ; preds = %34, %63
  %64 = phi i64 [ 0, %34 ], [ %70, %63 ]
  %65 = phi i32 [ 0, %34 ], [ %69, %63 ]
  %66 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 %64
  %67 = load i8, ptr %66, align 1
  %68 = zext i8 %67 to i32
  %69 = add i32 %65, %68
  %70 = add nuw nsw i64 %64, 1
  %71 = icmp eq i64 %70, 512
  br i1 %71, label %53, label %63

72:                                               ; preds = %53
  %73 = call i32 @up_comp_int_db_append(ptr nonnull %3, ptr nonnull %4, i64 %61)
  br label %74

74:                                               ; preds = %72, %53
  %75 = add nuw nsw i64 %35, 1
  %76 = icmp eq i64 %75, %6
  br i1 %76, label %27, label %34

77:                                               ; preds = %27, %9
  %78 = phi i64 [ %10, %9 ], [ %33, %27 ]
  ret i64 %78
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal void @up_comp_int_tar_write_octal(ptr %0, i64 %1, i64 %2) unnamed_addr {
  %4 = add nsw i64 %1, -1
  %5 = tail call ptr @memset(ptr %0, i32 48, i64 %4)
  %6 = getelementptr inbounds i8, ptr %0, i64 %4
  store i8 0, ptr %6, align 1
  %7 = icmp ne i64 %4, 0
  %8 = icmp ne i64 %2, 0
  %9 = and i1 %7, %8
  br i1 %9, label %10, label %22

10:                                               ; preds = %3, %10
  %11 = phi i64 [ %13, %10 ], [ %4, %3 ]
  %12 = phi i64 [ %18, %10 ], [ %2, %3 ]
  %13 = add i64 %11, -1
  %14 = trunc i64 %12 to i8
  %15 = and i8 %14, 7
  %16 = or disjoint i8 %15, 48
  %17 = getelementptr inbounds i8, ptr %0, i64 %13
  store i8 %16, ptr %17, align 1
  %18 = lshr i64 %12, 3
  %19 = icmp ne i64 %13, 0
  %20 = icmp ugt i64 %12, 7
  %21 = select i1 %19, i1 %20, i1 false
  br i1 %21, label %10, label %22

22:                                               ; preds = %10, %3
  ret void
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_tar_list(i64 %0) {
  %2 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %UpCompUpBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call i32 @up_scope_current()
  %7 = tail call i64 @up_list_new(i32 %6, i64 0, i64 8, i8 2, i32 0, i32 0)
  %8 = icmp ult i64 %5, 512
  br i1 %8, label %35, label %9

9:                                                ; preds = %1, %23
  %10 = phi i64 [ %32, %23 ], [ 0, %1 ]
  %11 = getelementptr inbounds i8, ptr %3, i64 %10
  %12 = load i8, ptr %11, align 1
  %13 = icmp eq i8 %12, 0
  br i1 %13, label %35, label %14

14:                                               ; preds = %9, %20
  %15 = phi i64 [ %21, %20 ], [ 0, %9 ]
  %16 = or disjoint i64 %15, %10
  %17 = getelementptr inbounds i8, ptr %3, i64 %16
  %18 = load i8, ptr %17, align 1
  %19 = icmp eq i8 %18, 0
  br i1 %19, label %23, label %20

20:                                               ; preds = %14
  %21 = add nuw nsw i64 %15, 1
  %22 = icmp eq i64 %21, 100
  br i1 %22, label %23, label %14

23:                                               ; preds = %20, %14
  %24 = phi i64 [ 100, %20 ], [ %15, %14 ]
  %25 = getelementptr inbounds i8, ptr %11, i64 124
  %26 = tail call i64 @up_comp_int_tar_parse_octal(ptr nonnull %25)
  %27 = tail call ptr @up_str_copy_scope(ptr nonnull %11, i64 %24)
  %28 = tail call ptr @up_list_push_slot(i64 %7, i32 0, i32 0)
  store ptr %27, ptr %28, align 8
  %29 = add i64 %26, 511
  %30 = and i64 %29, -512
  %31 = add i64 %10, 512
  %32 = add i64 %31, %30
  %33 = add i64 %32, 512
  %34 = icmp ugt i64 %33, %5
  br i1 %34, label %35, label %9

35:                                               ; preds = %23, %9, %1
  ret i64 %7
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: read) uwtable(sync)
define internal i64 @up_comp_int_tar_parse_octal(ptr nocapture readonly %0) unnamed_addr {
  br label %2

2:                                                ; preds = %1, %6
  %3 = phi i64 [ 0, %1 ], [ %7, %6 ]
  %4 = getelementptr inbounds i8, ptr %0, i64 %3
  %5 = load i8, ptr %4, align 1
  switch i8 %5, label %9 [
    i8 32, label %6
    i8 0, label %6
  ]

6:                                                ; preds = %2, %2
  %7 = add nuw nsw i64 %3, 1
  %8 = icmp eq i64 %7, 12
  br i1 %8, label %25, label %2

9:                                                ; preds = %2
  %10 = icmp ult i64 %3, 12
  br i1 %10, label %11, label %25

11:                                               ; preds = %9, %18
  %12 = phi i64 [ %23, %18 ], [ %3, %9 ]
  %13 = phi i64 [ %22, %18 ], [ 0, %9 ]
  %14 = getelementptr inbounds i8, ptr %0, i64 %12
  %15 = load i8, ptr %14, align 1
  %16 = and i8 %15, -8
  %17 = icmp eq i8 %16, 48
  br i1 %17, label %18, label %25

18:                                               ; preds = %11
  %19 = shl i64 %13, 3
  %20 = and i8 %15, 7
  %21 = zext nneg i8 %20 to i64
  %22 = or disjoint i64 %19, %21
  %23 = add nuw nsw i64 %12, 1
  %24 = icmp eq i64 %23, 12
  br i1 %24, label %25, label %11

25:                                               ; preds = %6, %18, %11, %9
  %26 = phi i64 [ 0, %9 ], [ %13, %11 ], [ %22, %18 ], [ 0, %6 ]
  ret i64 %26
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i64 @up_comp_tar_extract(i64 %0, ptr %1) {
  %3 = tail call ptr @up_deref(i64 %0, i32 2147483620, i32 0, i32 0)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %UpCompUpBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = tail call i64 @strlen(ptr %1)
  %8 = icmp ult i64 %6, 512
  br i1 %8, label %46, label %9

9:                                                ; preds = %2, %39
  %10 = phi i64 [ %44, %39 ], [ 512, %2 ]
  %11 = phi i64 [ %43, %39 ], [ 0, %2 ]
  %12 = getelementptr inbounds i8, ptr %4, i64 %11
  %13 = load i8, ptr %12, align 1
  %14 = icmp eq i8 %13, 0
  br i1 %14, label %46, label %15

15:                                               ; preds = %9, %20
  %16 = phi i64 [ %21, %20 ], [ 0, %9 ]
  %17 = getelementptr i8, ptr %12, i64 %16
  %18 = load i8, ptr %17, align 1
  %19 = icmp eq i8 %18, 0
  br i1 %19, label %23, label %20

20:                                               ; preds = %15
  %21 = add nuw nsw i64 %16, 1
  %22 = icmp eq i64 %21, 100
  br i1 %22, label %23, label %15

23:                                               ; preds = %20, %15
  %24 = phi i64 [ 100, %20 ], [ %16, %15 ]
  %25 = getelementptr inbounds i8, ptr %12, i64 124
  %26 = tail call i64 @up_comp_int_tar_parse_octal(ptr nonnull %25)
  %27 = add i64 %26, %10
  %28 = icmp ugt i64 %27, %6
  br i1 %28, label %29, label %31

29:                                               ; preds = %23
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.32, i32 0, i32 0)
  %30 = tail call i64 @up_bytes_alloc(i64 0)
  br label %48

31:                                               ; preds = %23
  %32 = icmp eq i64 %24, %7
  br i1 %32, label %33, label %39

33:                                               ; preds = %31
  %34 = tail call i32 @memcmp(ptr nonnull %12, ptr %1, i64 %7)
  %35 = icmp eq i32 %34, 0
  br i1 %35, label %36, label %39

36:                                               ; preds = %33
  %37 = getelementptr inbounds i8, ptr %12, i64 512
  %38 = tail call i64 @up_comp_int_bytes_from_buf(ptr nonnull %37, i64 %26)
  br label %48

39:                                               ; preds = %31, %33
  %40 = add i64 %26, 511
  %41 = and i64 %40, -512
  %42 = add i64 %11, 512
  %43 = add i64 %42, %41
  %44 = add i64 %43, 512
  %45 = icmp ugt i64 %44, %6
  br i1 %45, label %46, label %9

46:                                               ; preds = %39, %9, %2
  tail call void @up_throw_code_msg(i64 400, ptr nonnull @.comp_str.33, i32 0, i32 0)
  %47 = tail call i64 @up_bytes_alloc(i64 0)
  br label %48

48:                                               ; preds = %36, %29, %46
  %49 = phi i64 [ %47, %46 ], [ %38, %36 ], [ %30, %29 ]
  ret i64 %49
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_bw_put(ptr nocapture %0, i32 %1, i32 %2) unnamed_addr {
  %4 = zext i32 %1 to i64
  %5 = getelementptr inbounds %UpCompBitWriter, ptr %0, i64 0, i32 2
  %6 = load i32, ptr %5, align 8
  %7 = zext nneg i32 %6 to i64
  %8 = shl i64 %4, %7
  %9 = getelementptr inbounds %UpCompBitWriter, ptr %0, i64 0, i32 1
  %10 = load i64, ptr %9, align 8
  %11 = or i64 %8, %10
  store i64 %11, ptr %9, align 8
  %12 = add nsw i32 %6, %2
  store i32 %12, ptr %5, align 8
  %13 = icmp sgt i32 %12, 7
  br i1 %13, label %14, label %31

14:                                               ; preds = %3, %19
  %15 = phi i64 [ %27, %19 ], [ %11, %3 ]
  %16 = load ptr, ptr %0, align 8
  %17 = tail call i32 @up_comp_int_db_reserve(ptr %16, i64 1)
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %31, label %19

19:                                               ; preds = %14
  %20 = trunc i64 %15 to i8
  %21 = load ptr, ptr %16, align 8
  %22 = getelementptr inbounds %UpCompDynBuf, ptr %16, i64 0, i32 1
  %23 = load i64, ptr %22, align 8
  %24 = add i64 %23, 1
  store i64 %24, ptr %22, align 8
  %25 = getelementptr inbounds i8, ptr %21, i64 %23
  store i8 %20, ptr %25, align 1
  %26 = load i64, ptr %9, align 8
  %27 = lshr i64 %26, 8
  store i64 %27, ptr %9, align 8
  %28 = load i32, ptr %5, align 8
  %29 = add nsw i32 %28, -8
  store i32 %29, ptr %5, align 8
  %30 = icmp sgt i32 %28, 15
  br i1 %30, label %14, label %31

31:                                               ; preds = %19, %14, %3
  %32 = phi i32 [ 1, %3 ], [ 0, %14 ], [ 1, %19 ]
  ret i32 %32
}

; Function Attrs: nounwind optsize uwtable(sync)
define internal i32 @up_comp_int_emit_fixed_lit(ptr nocapture %0, i32 %1) unnamed_addr {
  %3 = icmp ult i32 %1, 144
  br i1 %3, label %4, label %18

4:                                                ; preds = %2
  %5 = add nuw nsw i32 %1, 48
  br label %6

6:                                                ; preds = %6, %4
  %7 = phi i32 [ %14, %6 ], [ 0, %4 ]
  %8 = phi i32 [ %12, %6 ], [ 0, %4 ]
  %9 = phi i32 [ %13, %6 ], [ %5, %4 ]
  %10 = shl i32 %8, 1
  %11 = and i32 %9, 1
  %12 = or disjoint i32 %11, %10
  %13 = lshr i32 %9, 1
  %14 = add nuw nsw i32 %7, 1
  %15 = icmp eq i32 %14, 8
  br i1 %15, label %16, label %6

16:                                               ; preds = %6
  %17 = tail call i32 @up_comp_int_bw_put(ptr %0, i32 %12, i32 8)
  br label %64

18:                                               ; preds = %2
  %19 = icmp ult i32 %1, 256
  br i1 %19, label %20, label %34

20:                                               ; preds = %18
  %21 = or disjoint i32 %1, 256
  br label %22

22:                                               ; preds = %22, %20
  %23 = phi i32 [ %30, %22 ], [ 0, %20 ]
  %24 = phi i32 [ %28, %22 ], [ 0, %20 ]
  %25 = phi i32 [ %29, %22 ], [ %21, %20 ]
  %26 = shl i32 %24, 1
  %27 = and i32 %25, 1
  %28 = or disjoint i32 %27, %26
  %29 = lshr i32 %25, 1
  %30 = add nuw nsw i32 %23, 1
  %31 = icmp eq i32 %30, 9
  br i1 %31, label %32, label %22

32:                                               ; preds = %22
  %33 = tail call i32 @up_comp_int_bw_put(ptr %0, i32 %28, i32 9)
  br label %64

34:                                               ; preds = %18
  %35 = icmp ult i32 %1, 280
  br i1 %35, label %36, label %50

36:                                               ; preds = %34
  %37 = add nsw i32 %1, -256
  br label %38

38:                                               ; preds = %38, %36
  %39 = phi i32 [ %46, %38 ], [ 0, %36 ]
  %40 = phi i32 [ %44, %38 ], [ 0, %36 ]
  %41 = phi i32 [ %45, %38 ], [ %37, %36 ]
  %42 = shl i32 %40, 1
  %43 = and i32 %41, 1
  %44 = or disjoint i32 %43, %42
  %45 = lshr i32 %41, 1
  %46 = add nuw nsw i32 %39, 1
  %47 = icmp eq i32 %46, 7
  br i1 %47, label %48, label %38

48:                                               ; preds = %38
  %49 = tail call i32 @up_comp_int_bw_put(ptr %0, i32 %44, i32 7)
  br label %64

50:                                               ; preds = %34
  %51 = add i32 %1, -88
  br label %52

52:                                               ; preds = %52, %50
  %53 = phi i32 [ %60, %52 ], [ 0, %50 ]
  %54 = phi i32 [ %58, %52 ], [ 0, %50 ]
  %55 = phi i32 [ %59, %52 ], [ %51, %50 ]
  %56 = shl i32 %54, 1
  %57 = and i32 %55, 1
  %58 = or disjoint i32 %57, %56
  %59 = lshr i32 %55, 1
  %60 = add nuw nsw i32 %53, 1
  %61 = icmp eq i32 %60, 8
  br i1 %61, label %62, label %52

62:                                               ; preds = %52
  %63 = tail call i32 @up_comp_int_bw_put(ptr %0, i32 %58, i32 8)
  br label %64

64:                                               ; preds = %62, %48, %32, %16
  %65 = phi i32 [ %17, %16 ], [ %33, %32 ], [ %49, %48 ], [ %63, %62 ]
  ret i32 %65
}

; Function Attrs: optsize

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, argmem: readwrite, inaccessiblemem: none) uwtable(sync)
define internal i32 @up_comp_int_br_read(ptr nocapture %0, i32 %1, ptr nocapture writeonly %2) unnamed_addr {
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %5, label %6

5:                                                ; preds = %3
  store i32 0, ptr %2, align 4
  br label %46

6:                                                ; preds = %3
  %7 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 2
  %8 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 4
  %9 = load i32, ptr %8, align 8
  %10 = icmp slt i32 %9, %1
  br i1 %10, label %14, label %11

11:                                               ; preds = %6
  %12 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 3
  %13 = load i64, ptr %12, align 8
  br label %35

14:                                               ; preds = %6
  %15 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 3
  %18 = load i64, ptr %7, align 8
  br label %19

19:                                               ; preds = %23, %14
  %20 = phi i64 [ %18, %14 ], [ %25, %23 ]
  %21 = phi i32 [ %9, %14 ], [ %33, %23 ]
  %22 = icmp ult i64 %20, %16
  br i1 %22, label %23, label %46

23:                                               ; preds = %19
  %24 = load ptr, ptr %0, align 8
  %25 = add nuw i64 %20, 1
  store i64 %25, ptr %7, align 8
  %26 = getelementptr inbounds i8, ptr %24, i64 %20
  %27 = load i8, ptr %26, align 1
  %28 = zext i8 %27 to i64
  %29 = zext nneg i32 %21 to i64
  %30 = shl i64 %28, %29
  %31 = load i64, ptr %17, align 8
  %32 = or i64 %30, %31
  store i64 %32, ptr %17, align 8
  %33 = add nsw i32 %21, 8
  store i32 %33, ptr %8, align 8
  %34 = icmp slt i32 %33, %1
  br i1 %34, label %19, label %35

35:                                               ; preds = %23, %11
  %36 = phi i64 [ %13, %11 ], [ %32, %23 ]
  %37 = getelementptr inbounds %UpCompBitReader, ptr %0, i64 0, i32 3
  %38 = zext nneg i32 %1 to i64
  %39 = shl nsw i64 -1, %38
  %40 = xor i64 %39, -1
  %41 = and i64 %36, %40
  %42 = trunc i64 %41 to i32
  store i32 %42, ptr %2, align 4
  %43 = lshr i64 %36, %38
  store i64 %43, ptr %37, align 8
  %44 = load i32, ptr %8, align 8
  %45 = sub nsw i32 %44, %1
  store i32 %45, ptr %8, align 8
  br label %46

46:                                               ; preds = %19, %35, %5
  %47 = phi i32 [ 1, %5 ], [ 1, %35 ], [ 0, %19 ]
  ret i32 %47
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite) uwtable(sync)
define internal i32 @up_comp_int_huff_build(ptr nocapture %0, ptr nocapture readonly %1, i32 %2) unnamed_addr {
  %4 = alloca [16 x i16], align 16
  br label %9

5:                                                ; preds = %9
  %6 = icmp sgt i32 %2, 0
  br i1 %6, label %7, label %26

7:                                                ; preds = %5
  %8 = zext nneg i32 %2 to i64
  br label %14

9:                                                ; preds = %3, %9
  %10 = phi i64 [ 0, %3 ], [ %12, %9 ]
  %11 = getelementptr inbounds [16 x i16], ptr %0, i64 0, i64 %10
  store i16 0, ptr %11, align 2
  %12 = add nuw nsw i64 %10, 1
  %13 = icmp eq i64 %12, 16
  br i1 %13, label %5, label %9

14:                                               ; preds = %7, %19
  %15 = phi i64 [ 0, %7 ], [ %24, %19 ]
  %16 = getelementptr inbounds i8, ptr %1, i64 %15
  %17 = load i8, ptr %16, align 1
  %18 = icmp ugt i8 %17, 15
  br i1 %18, label %72, label %19

19:                                               ; preds = %14
  %20 = zext nneg i8 %17 to i64
  %21 = getelementptr inbounds [16 x i16], ptr %0, i64 0, i64 %20
  %22 = load i16, ptr %21, align 2
  %23 = add i16 %22, 1
  store i16 %23, ptr %21, align 2
  %24 = add nuw nsw i64 %15, 1
  %25 = icmp eq i64 %24, %8
  br i1 %25, label %26, label %14

26:                                               ; preds = %19, %5
  %27 = load i16, ptr %0, align 2
  %28 = zext i16 %27 to i32
  %29 = icmp eq i32 %28, %2
  br i1 %29, label %72, label %33

30:                                               ; preds = %33
  %31 = add nuw nsw i64 %34, 1
  %32 = icmp eq i64 %31, 16
  br i1 %32, label %42, label %33

33:                                               ; preds = %26, %30
  %34 = phi i64 [ %31, %30 ], [ 1, %26 ]
  %35 = phi i32 [ %40, %30 ], [ 1, %26 ]
  %36 = shl i32 %35, 1
  %37 = getelementptr inbounds [16 x i16], ptr %0, i64 0, i64 %34
  %38 = load i16, ptr %37, align 2
  %39 = zext i16 %38 to i32
  %40 = sub nsw i32 %36, %39
  %41 = icmp slt i32 %40, 0
  br i1 %41, label %72, label %30

42:                                               ; preds = %30
  %43 = getelementptr inbounds [16 x i16], ptr %4, i64 0, i64 1
  store i16 0, ptr %43, align 2
  br label %47

44:                                               ; preds = %47
  br i1 %6, label %45, label %72

45:                                               ; preds = %44
  %46 = zext nneg i32 %2 to i64
  br label %56

47:                                               ; preds = %42, %47
  %48 = phi i16 [ 0, %42 ], [ %52, %47 ]
  %49 = phi i64 [ 1, %42 ], [ %53, %47 ]
  %50 = getelementptr inbounds [16 x i16], ptr %0, i64 0, i64 %49
  %51 = load i16, ptr %50, align 2
  %52 = add i16 %51, %48
  %53 = add nuw nsw i64 %49, 1
  %54 = getelementptr inbounds [16 x i16], ptr %4, i64 0, i64 %53
  store i16 %52, ptr %54, align 2
  %55 = icmp eq i64 %53, 15
  br i1 %55, label %44, label %47

56:                                               ; preds = %45, %69
  %57 = phi i64 [ 0, %45 ], [ %70, %69 ]
  %58 = getelementptr inbounds i8, ptr %1, i64 %57
  %59 = load i8, ptr %58, align 1
  %60 = icmp eq i8 %59, 0
  br i1 %60, label %69, label %61

61:                                               ; preds = %56
  %62 = trunc i64 %57 to i16
  %63 = zext i8 %59 to i64
  %64 = getelementptr inbounds [16 x i16], ptr %4, i64 0, i64 %63
  %65 = load i16, ptr %64, align 2
  %66 = add i16 %65, 1
  store i16 %66, ptr %64, align 2
  %67 = zext i16 %65 to i64
  %68 = getelementptr inbounds %UpCompHuffTable, ptr %0, i64 0, i32 1, i64 %67
  store i16 %62, ptr %68, align 2
  br label %69

69:                                               ; preds = %56, %61
  %70 = add nuw nsw i64 %57, 1
  %71 = icmp eq i64 %70, %46
  br i1 %71, label %72, label %56

72:                                               ; preds = %14, %33, %69, %44, %26
  %73 = phi i32 [ 1, %26 ], [ 1, %44 ], [ 1, %69 ], [ 0, %33 ], [ 0, %14 ]
  ret i32 %73
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, argmem: readwrite, inaccessiblemem: none) uwtable(sync)
define internal i32 @up_comp_int_huff_decode(ptr nocapture %0, ptr nocapture readonly %1, ptr nocapture writeonly %2) unnamed_addr {
  %4 = alloca i32, align 4
  br label %5

5:                                                ; preds = %3, %29
  %6 = phi i64 [ 1, %3 ], [ %34, %29 ]
  %7 = phi i32 [ 0, %3 ], [ %30, %29 ]
  %8 = phi i32 [ 0, %3 ], [ %32, %29 ]
  %9 = phi i32 [ 0, %3 ], [ %33, %29 ]
  store i32 0, ptr %4, align 4
  %10 = call i32 @up_comp_int_br_read(ptr %0, i32 1, ptr nonnull %4)
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %27, label %12

12:                                               ; preds = %5
  %13 = load i32, ptr %4, align 4
  %14 = or i32 %13, %9
  %15 = getelementptr inbounds [16 x i16], ptr %1, i64 0, i64 %6
  %16 = load i16, ptr %15, align 2
  %17 = zext i16 %16 to i32
  %18 = sub nsw i32 %14, %17
  %19 = icmp slt i32 %18, %8
  br i1 %19, label %20, label %29

20:                                               ; preds = %12
  %21 = sub i32 %7, %8
  %22 = add i32 %21, %14
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds %UpCompHuffTable, ptr %1, i64 0, i32 1, i64 %23
  %25 = load i16, ptr %24, align 2
  %26 = zext i16 %25 to i32
  store i32 %26, ptr %2, align 4
  br label %27

27:                                               ; preds = %5, %20
  %28 = phi i32 [ 1, %20 ], [ 0, %5 ]
  br label %36

29:                                               ; preds = %12
  %30 = add nuw nsw i32 %7, %17
  %31 = add nsw i32 %8, %17
  %32 = shl i32 %31, 1
  %33 = shl i32 %14, 1
  %34 = add nuw nsw i64 %6, 1
  %35 = icmp eq i64 %34, 16
  br i1 %35, label %36, label %5

36:                                               ; preds = %29, %27
  %37 = phi i32 [ %28, %27 ], [ 0, %29 ]
  ret i32 %37
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias nocapture writeonly, ptr noalias nocapture readonly, i64, i1 immarg)

; Function Attrs: optsize

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32)



