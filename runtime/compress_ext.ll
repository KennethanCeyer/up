; =============================================================================
; up Extended Compression Runtime (zstd, lz4Frame, lzw, ltz, snappy, xxhash64)
; Pure portable LLVM 18 IR; zero external dependencies; 0-byte leak verified.
; =============================================================================


%comp2_UpComp2Bytes = type { ptr, i64 }
%comp2_UpComp2DynBuf = type { ptr, i64, i64 }
%comp2_UpComp2FseTable = type { i32, [512 x %comp2_UpComp2FseEntry] }
%comp2_UpComp2FseEntry = type { i8, i8, i16 }
%comp2_UpComp2ZBitW = type { %comp2_UpComp2DynBuf, i64, i32 }
%comp2_UpComp2ZSeq = type { i32, i32, i32 }
%comp2_UpComp2FseEnc = type { i32, [64 x i16], [64 x [512 x i16]], [64 x [512 x i8]], [64 x [512 x i16]] }
%comp2_UpComp2HuffTable = type { i32, [2048 x i8], [2048 x i8] }

@.comp2_str = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@up_comp2_tls_max_out = internal thread_local global i64 268435456, align 8
@.comp2_str.1 = private unnamed_addr constant [30 x i8] c"compress.zstdCompress: failed\00", align 1
@.comp2_str.2 = private unnamed_addr constant [65 x i8] c"compress.zstdDecompress: invalid zstd frame or checksum mismatch\00", align 1
@.comp2_str.3 = private unnamed_addr constant [68 x i8] c"compress.zstdDecompressStr: invalid zstd frame or checksum mismatch\00", align 1
@.comp2_str.4 = private unnamed_addr constant [34 x i8] c"compress.lz4FrameCompress: failed\00", align 1
@.comp2_str.5 = private unnamed_addr constant [47 x i8] c"compress.lz4FrameDecompress: invalid LZ4 frame\00", align 1
@.comp2_str.6 = private unnamed_addr constant [50 x i8] c"compress.lz4FrameDecompressStr: invalid LZ4 frame\00", align 1
@.comp2_str.7 = private unnamed_addr constant [29 x i8] c"compress.lzwCompress: failed\00", align 1
@.comp2_str.8 = private unnamed_addr constant [43 x i8] c"compress.lzwDecompress: invalid LZW stream\00", align 1
@.comp2_str.9 = private unnamed_addr constant [46 x i8] c"compress.lzwDecompressStr: invalid LZW stream\00", align 1
@.comp2_str.10 = private unnamed_addr constant [29 x i8] c"compress.ltzCompress: failed\00", align 1
@.comp2_str.11 = private unnamed_addr constant [62 x i8] c"compress.ltzDecompress: invalid LTZ1 stream or CRC32 mismatch\00", align 1
@.comp2_str.12 = private unnamed_addr constant [65 x i8] c"compress.ltzDecompressStr: invalid LTZ1 stream or CRC32 mismatch\00", align 1
@.comp2_str.13 = private unnamed_addr constant [32 x i8] c"compress.snappyCompress: failed\00", align 1
@.comp2_str.14 = private unnamed_addr constant [48 x i8] c"compress.snappyDecompress: invalid Snappy block\00", align 1
@.comp2_str.15 = private unnamed_addr constant [51 x i8] c"compress.snappyDecompressStr: invalid Snappy block\00", align 1
@__comp2_const.up_comp2_int_zstd_compress_raw.bh = private unnamed_addr constant [3 x i8] c"\01\00\00", align 1
@up_comp2_zstd_ll_norm = internal constant [36 x i16] [i16 4, i16 3, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 1, i16 1, i16 1, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 3, i16 2, i16 1, i16 1, i16 1, i16 1, i16 1, i16 -1, i16 -1, i16 -1, i16 -1], align 16
@up_comp2_zstd_of_norm = internal constant [29 x i16] [i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 2, i16 2, i16 2, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 -1, i16 -1, i16 -1, i16 -1, i16 -1], align 16
@up_comp2_zstd_ml_norm = internal constant [53 x i16] [i16 1, i16 4, i16 3, i16 2, i16 2, i16 2, i16 2, i16 2, i16 2, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 1, i16 -1, i16 -1, i16 -1, i16 -1, i16 -1, i16 -1, i16 -1], align 16
@up_comp2_zstd_ll_base = internal unnamed_addr constant [36 x i32] [i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 18, i32 20, i32 22, i32 24, i32 28, i32 32, i32 40, i32 48, i32 64, i32 128, i32 256, i32 512, i32 1024, i32 2048, i32 4096, i32 8192, i32 16384, i32 32768, i32 65536], align 16
@up_comp2_zstd_ll_bits = internal unnamed_addr constant [36 x i8] c"\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\01\01\01\01\02\02\03\03\04\06\07\08\09\0A\0B\0C\0D\0E\0F\10", align 16
@up_comp2_zstd_ml_base = internal unnamed_addr constant [53 x i32] [i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17, i32 18, i32 19, i32 20, i32 21, i32 22, i32 23, i32 24, i32 25, i32 26, i32 27, i32 28, i32 29, i32 30, i32 31, i32 32, i32 33, i32 34, i32 35, i32 37, i32 39, i32 41, i32 43, i32 47, i32 51, i32 59, i32 67, i32 83, i32 99, i32 131, i32 259, i32 515, i32 1027, i32 2051, i32 4099, i32 8195, i32 16387, i32 32771, i32 65539], align 16
@up_comp2_zstd_ml_bits = internal unnamed_addr constant [53 x i8] c"\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\01\01\01\01\02\02\03\03\04\04\05\07\08\09\0A\0B\0C\0D\0E\0F\10", align 16

; Function Attrs: nofree nounwind optsize memory(read, inaccessiblemem: none)
define internal i64 @up_comp2_xxhash64_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %3, label %5

3:                                                ; preds = %1
  %4 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %8

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %7 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef nonnull %0, i64 noundef %6)
  br label %8

8:                                                ; preds = %5, %3
  %9 = phi i64 [ %7, %5 ], [ %4, %3 ]
  ret i64 %9
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, inaccessiblemem: none)
define internal fastcc i64 @up_comp2_int_xxh64(ptr noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = getelementptr inbounds i8, ptr %0, i64 %1
  %4 = icmp ugt i64 %1, 31
  br i1 %4, label %5, label %86

5:                                                ; preds = %2
  %6 = getelementptr inbounds i8, ptr %3, i64 -32
  br label %7

7:                                                ; preds = %7, %5
  %8 = phi i64 [ 6983438078262162902, %5 ], [ %17, %7 ]
  %9 = phi i64 [ -4417276706812531889, %5 ], [ %23, %7 ]
  %10 = phi i64 [ 0, %5 ], [ %29, %7 ]
  %11 = phi i64 [ 7046029288634856825, %5 ], [ %35, %7 ]
  %12 = phi ptr [ %0, %5 ], [ %36, %7 ]
  %13 = load i64, ptr %12, align 1
  %14 = mul i64 %13, -4417276706812531889
  %15 = add i64 %14, %8
  %16 = tail call i64 @llvm.fshl.i64(i64 %15, i64 %15, i64 31)
  %17 = mul i64 %16, -7046029288634856825
  %18 = getelementptr inbounds i8, ptr %12, i64 8
  %19 = load i64, ptr %18, align 1
  %20 = mul i64 %19, -4417276706812531889
  %21 = add i64 %20, %9
  %22 = tail call i64 @llvm.fshl.i64(i64 %21, i64 %21, i64 31)
  %23 = mul i64 %22, -7046029288634856825
  %24 = getelementptr inbounds i8, ptr %12, i64 16
  %25 = load i64, ptr %24, align 1
  %26 = mul i64 %25, -4417276706812531889
  %27 = add i64 %26, %10
  %28 = tail call i64 @llvm.fshl.i64(i64 %27, i64 %27, i64 31)
  %29 = mul i64 %28, -7046029288634856825
  %30 = getelementptr inbounds i8, ptr %12, i64 24
  %31 = load i64, ptr %30, align 1
  %32 = mul i64 %31, -4417276706812531889
  %33 = add i64 %32, %11
  %34 = tail call i64 @llvm.fshl.i64(i64 %33, i64 %33, i64 31)
  %35 = mul i64 %34, -7046029288634856825
  %36 = getelementptr inbounds i8, ptr %12, i64 32
  %37 = icmp ugt ptr %36, %6
  br i1 %37, label %38, label %7

38:                                               ; preds = %7
  %39 = mul i64 %16, 4354685496439837966
  %40 = lshr i64 %17, 63
  %41 = mul i64 %22, 1998710666506355584
  %42 = lshr i64 %23, 57
  %43 = mul i64 %28, 8618509107074723840
  %44 = lshr i64 %29, 52
  %45 = mul i64 %34, -1817739358504222720
  %46 = lshr i64 %35, 46
  %47 = or disjoint i64 %40, %39
  %48 = add i64 %47, %41
  %49 = add i64 %48, %42
  %50 = add i64 %49, %43
  %51 = add i64 %50, %44
  %52 = add i64 %51, %45
  %53 = add i64 %52, %46
  %54 = mul i64 %16, -2381459717836149591
  %55 = mul i64 %16, -8665851108926685184
  %56 = lshr i64 %54, 33
  %57 = or disjoint i64 %56, %55
  %58 = mul i64 %57, -7046029288634856825
  %59 = xor i64 %53, %58
  %60 = mul i64 %59, -7046029288634856825
  %61 = add i64 %60, -8796714831421723037
  %62 = mul i64 %22, -2381459717836149591
  %63 = mul i64 %22, -8665851108926685184
  %64 = lshr i64 %62, 33
  %65 = or disjoint i64 %64, %63
  %66 = mul i64 %65, -7046029288634856825
  %67 = xor i64 %61, %66
  %68 = mul i64 %67, -7046029288634856825
  %69 = add i64 %68, -8796714831421723037
  %70 = mul i64 %28, -2381459717836149591
  %71 = mul i64 %28, -8665851108926685184
  %72 = lshr i64 %70, 33
  %73 = or disjoint i64 %72, %71
  %74 = mul i64 %73, -7046029288634856825
  %75 = xor i64 %69, %74
  %76 = mul i64 %75, -7046029288634856825
  %77 = add i64 %76, -8796714831421723037
  %78 = mul i64 %34, -2381459717836149591
  %79 = mul i64 %34, -8665851108926685184
  %80 = lshr i64 %78, 33
  %81 = or disjoint i64 %80, %79
  %82 = mul i64 %81, -7046029288634856825
  %83 = xor i64 %77, %82
  %84 = mul i64 %83, -7046029288634856825
  %85 = add i64 %84, -8796714831421723037
  br label %86

86:                                               ; preds = %2, %38
  %87 = phi i64 [ %85, %38 ], [ 2870177450012600261, %2 ]
  %88 = phi ptr [ %36, %38 ], [ %0, %2 ]
  %89 = add i64 %87, %1
  %90 = getelementptr inbounds i8, ptr %88, i64 8
  %91 = icmp ugt ptr %90, %3
  br i1 %91, label %108, label %92

92:                                               ; preds = %86, %92
  %93 = phi ptr [ %106, %92 ], [ %90, %86 ]
  %94 = phi ptr [ %93, %92 ], [ %88, %86 ]
  %95 = phi i64 [ %105, %92 ], [ %89, %86 ]
  %96 = load i64, ptr %94, align 1
  %97 = mul i64 %96, -4417276706812531889
  %98 = mul i64 %96, -7788283243316379648
  %99 = lshr i64 %97, 33
  %100 = or disjoint i64 %99, %98
  %101 = mul i64 %100, -7046029288634856825
  %102 = xor i64 %101, %95
  %103 = tail call i64 @llvm.fshl.i64(i64 %102, i64 %102, i64 27)
  %104 = mul i64 %103, -7046029288634856825
  %105 = add i64 %104, -8796714831421723037
  %106 = getelementptr inbounds i8, ptr %93, i64 8
  %107 = icmp ugt ptr %106, %3
  br i1 %107, label %108, label %92

108:                                              ; preds = %92, %86
  %109 = phi i64 [ %89, %86 ], [ %105, %92 ]
  %110 = phi ptr [ %88, %86 ], [ %93, %92 ]
  %111 = getelementptr inbounds i8, ptr %110, i64 4
  %112 = icmp ugt ptr %111, %3
  br i1 %112, label %121, label %113

113:                                              ; preds = %108
  %114 = load i32, ptr %110, align 1
  %115 = zext i32 %114 to i64
  %116 = mul i64 %115, -7046029288634856825
  %117 = xor i64 %116, %109
  %118 = tail call i64 @llvm.fshl.i64(i64 %117, i64 %117, i64 23)
  %119 = mul i64 %118, -4417276706812531889
  %120 = add i64 %119, 1609587929392839161
  br label %121

121:                                              ; preds = %113, %108
  %122 = phi i64 [ %120, %113 ], [ %109, %108 ]
  %123 = phi ptr [ %111, %113 ], [ %110, %108 ]
  %124 = icmp ult ptr %123, %3
  br i1 %124, label %125, label %136

125:                                              ; preds = %121, %125
  %126 = phi ptr [ %134, %125 ], [ %123, %121 ]
  %127 = phi i64 [ %133, %125 ], [ %122, %121 ]
  %128 = load i8, ptr %126, align 1
  %129 = zext i8 %128 to i64
  %130 = mul i64 %129, 2870177450012600261
  %131 = xor i64 %130, %127
  %132 = tail call i64 @llvm.fshl.i64(i64 %131, i64 %131, i64 11)
  %133 = mul i64 %132, -7046029288634856825
  %134 = getelementptr inbounds i8, ptr %126, i64 1
  %135 = icmp ult ptr %134, %3
  br i1 %135, label %125, label %136

136:                                              ; preds = %125, %121
  %137 = phi i64 [ %122, %121 ], [ %133, %125 ]
  %138 = lshr i64 %137, 33
  %139 = xor i64 %138, %137
  %140 = mul i64 %139, -4417276706812531889
  %141 = lshr i64 %140, 29
  %142 = xor i64 %141, %140
  %143 = mul i64 %142, 1609587929392839161
  %144 = lshr i64 %143, 32
  %145 = xor i64 %144, %143
  ret i64 %145
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn memory(argmem: read)

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_xxhash64_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef %3, i64 noundef %5)
  ret i64 %6
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture)

; Function Attrs: optsize

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture)

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_zstd_compress_bytes(i64 noundef %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %comp2_UpComp2DynBuf, align 8
  %4 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %4, i64 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = trunc i64 %1 to i32
  %9 = call fastcc i32 @up_comp2_int_zstd_compress_raw(ptr noundef %5, i64 noundef %7, i32 noundef %8, ptr noundef nonnull %3)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %3, align 8
  br i1 %10, label %12, label %13

12:                                               ; preds = %2
  tail call void @free(ptr noundef %11)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.1, i32 noundef 0, i32 noundef 0)
  br label %17

13:                                               ; preds = %2
  %14 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %15 = load i64, ptr %14, align 8
  %16 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %11, i64 noundef %15)
  tail call void @free(ptr noundef %11)
  br label %17

17:                                               ; preds = %13, %12
  %18 = phi i64 [ %16, %13 ], [ 0, %12 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret i64 %18
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: write)

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_zstd_compress_raw(ptr noundef %0, i64 noundef %1, i32 noundef %2, ptr nocapture noundef %3) unnamed_addr {
  %5 = alloca [16 x i8], align 16
  %6 = alloca %comp2_UpComp2FseTable, align 4
  %7 = alloca %comp2_UpComp2FseTable, align 4
  %8 = alloca %comp2_UpComp2FseTable, align 4
  %9 = alloca %comp2_UpComp2DynBuf, align 8
  %10 = alloca %comp2_UpComp2DynBuf, align 8
  %11 = alloca %comp2_UpComp2ZBitW, align 8
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %5)
  store i8 40, ptr %5, align 16
  %12 = getelementptr inbounds i8, ptr %5, i64 1
  store i8 -75, ptr %12, align 1
  %13 = getelementptr inbounds i8, ptr %5, i64 2
  store i8 47, ptr %13, align 2
  %14 = getelementptr inbounds i8, ptr %5, i64 3
  store i8 -3, ptr %14, align 1
  %15 = icmp ult i64 %1, 256
  br i1 %15, label %16, label %20

16:                                               ; preds = %4
  %17 = getelementptr inbounds i8, ptr %5, i64 4
  store i8 36, ptr %17, align 4
  %18 = trunc i64 %1 to i8
  %19 = getelementptr inbounds i8, ptr %5, i64 5
  store i8 %18, ptr %19, align 1
  br label %64

20:                                               ; preds = %4
  %21 = icmp ult i64 %1, 65792
  br i1 %21, label %22, label %31

22:                                               ; preds = %20
  %23 = getelementptr inbounds i8, ptr %5, i64 4
  store i8 100, ptr %23, align 4
  %24 = trunc i64 %1 to i16
  %25 = add i16 %24, -256
  %26 = trunc i64 %1 to i8
  %27 = getelementptr inbounds i8, ptr %5, i64 5
  store i8 %26, ptr %27, align 1
  %28 = lshr i16 %25, 8
  %29 = trunc i16 %28 to i8
  %30 = getelementptr inbounds i8, ptr %5, i64 6
  store i8 %29, ptr %30, align 2
  br label %64

31:                                               ; preds = %20
  %32 = icmp ult i64 %1, 4294967296
  %33 = trunc i64 %1 to i8
  %34 = lshr i64 %1, 8
  %35 = trunc i64 %34 to i8
  %36 = lshr i64 %1, 16
  %37 = trunc i64 %36 to i8
  %38 = lshr i64 %1, 24
  %39 = trunc i64 %38 to i8
  br i1 %32, label %40, label %46

40:                                               ; preds = %31
  %41 = getelementptr inbounds i8, ptr %5, i64 4
  store i8 -92, ptr %41, align 4
  %42 = getelementptr inbounds i8, ptr %5, i64 5
  store i8 %33, ptr %42, align 1
  %43 = getelementptr inbounds i8, ptr %5, i64 6
  store i8 %35, ptr %43, align 2
  %44 = getelementptr inbounds i8, ptr %5, i64 7
  store i8 %37, ptr %44, align 1
  %45 = getelementptr inbounds i8, ptr %5, i64 8
  store i8 %39, ptr %45, align 8
  br label %64

46:                                               ; preds = %31
  %47 = getelementptr inbounds i8, ptr %5, i64 4
  store i8 -28, ptr %47, align 4
  %48 = getelementptr inbounds i8, ptr %5, i64 5
  store i8 %33, ptr %48, align 1
  %49 = getelementptr inbounds i8, ptr %5, i64 6
  store i8 %35, ptr %49, align 2
  %50 = getelementptr inbounds i8, ptr %5, i64 7
  store i8 %37, ptr %50, align 1
  %51 = getelementptr inbounds i8, ptr %5, i64 8
  store i8 %39, ptr %51, align 8
  %52 = lshr i64 %1, 32
  %53 = trunc i64 %52 to i8
  %54 = getelementptr inbounds i8, ptr %5, i64 9
  store i8 %53, ptr %54, align 1
  %55 = lshr i64 %1, 40
  %56 = trunc i64 %55 to i8
  %57 = getelementptr inbounds i8, ptr %5, i64 10
  store i8 %56, ptr %57, align 2
  %58 = lshr i64 %1, 48
  %59 = trunc i64 %58 to i8
  %60 = getelementptr inbounds i8, ptr %5, i64 11
  store i8 %59, ptr %60, align 1
  %61 = lshr i64 %1, 56
  %62 = trunc i64 %61 to i8
  %63 = getelementptr inbounds i8, ptr %5, i64 12
  store i8 %62, ptr %63, align 4
  br label %64

64:                                               ; preds = %22, %46, %40, %16
  %65 = phi i64 [ 6, %16 ], [ 7, %22 ], [ 9, %40 ], [ 13, %46 ]
  %66 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %3, i64 noundef %65)
  %67 = icmp eq i32 %66, 0
  br i1 %67, label %761, label %68

68:                                               ; preds = %64
  %69 = load ptr, ptr %3, align 8
  %70 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %71 = load i64, ptr %70, align 8
  %72 = getelementptr inbounds i8, ptr %69, i64 %71
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(1) %72, ptr noundef nonnull align 16 dereferenceable(1) %5, i64 %65, i1 false)
  %73 = load i64, ptr %70, align 8
  %74 = add i64 %73, %65
  store i64 %74, ptr %70, align 8
  %75 = icmp eq i64 %1, 0
  br i1 %75, label %76, label %104

76:                                               ; preds = %68
  %77 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 3)
  %78 = icmp eq i32 %77, 0
  br i1 %78, label %761, label %79

79:                                               ; preds = %76
  %80 = load ptr, ptr %3, align 8
  %81 = load i64, ptr %70, align 8
  %82 = getelementptr inbounds i8, ptr %80, i64 %81
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(3) %82, ptr noundef nonnull align 1 dereferenceable(3) @__comp2_const.up_comp2_int_zstd_compress_raw.bh, i64 3, i1 false)
  %83 = load i64, ptr %70, align 8
  %84 = add i64 %83, 3
  store i64 %84, ptr %70, align 8
  %85 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef %0, i64 noundef 0)
  %86 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 4)
  %87 = icmp eq i32 %86, 0
  br i1 %87, label %761, label %88

88:                                               ; preds = %79
  %89 = lshr i64 %85, 24
  %90 = trunc i64 %89 to i8
  %91 = lshr i64 %85, 16
  %92 = trunc i64 %91 to i8
  %93 = lshr i64 %85, 8
  %94 = trunc i64 %93 to i8
  %95 = trunc i64 %85 to i8
  %96 = load ptr, ptr %3, align 8
  %97 = load i64, ptr %70, align 8
  %98 = getelementptr inbounds i8, ptr %96, i64 %97
  store i8 %95, ptr %98, align 1
  %99 = getelementptr inbounds i8, ptr %98, i64 1
  store i8 %94, ptr %99, align 1
  %100 = getelementptr inbounds i8, ptr %98, i64 2
  store i8 %92, ptr %100, align 1
  %101 = getelementptr inbounds i8, ptr %98, i64 3
  store i8 %90, ptr %101, align 1
  %102 = load i64, ptr %70, align 8
  %103 = add i64 %102, 4
  store i64 %103, ptr %70, align 8
  br label %761

104:                                              ; preds = %68
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %6)
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %7)
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %8)
  %105 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %6, ptr noundef nonnull @up_comp2_zstd_ll_norm, i32 noundef 35, i32 noundef 6)
  %106 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %7, ptr noundef nonnull @up_comp2_zstd_of_norm, i32 noundef 28, i32 noundef 5)
  %107 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %8, ptr noundef nonnull @up_comp2_zstd_ml_norm, i32 noundef 52, i32 noundef 6)
  %108 = tail call noalias dereferenceable_or_null(163972) ptr @malloc(i64 noundef 163972)
  %109 = tail call noalias dereferenceable_or_null(163972) ptr @malloc(i64 noundef 163972)
  %110 = tail call noalias dereferenceable_or_null(163972) ptr @malloc(i64 noundef 163972)
  %111 = tail call noalias dereferenceable_or_null(65536) ptr @malloc(i64 noundef 65536)
  %112 = icmp ne ptr %108, null
  %113 = icmp ne ptr %109, null
  %114 = and i1 %112, %113
  %115 = icmp ne ptr %110, null
  %116 = and i1 %114, %115
  %117 = icmp ne ptr %111, null
  %118 = and i1 %116, %117
  br i1 %118, label %120, label %119

119:                                              ; preds = %104
  tail call void @free(ptr noundef %108)
  tail call void @free(ptr noundef %109)
  tail call void @free(ptr noundef %110)
  tail call void @free(ptr noundef %111)
  br label %759

120:                                              ; preds = %104
  call fastcc void @up_comp2_int_fse_enc_build(ptr noundef nonnull %108, ptr noundef nonnull %6, i32 noundef 35)
  call fastcc void @up_comp2_int_fse_enc_build(ptr noundef nonnull %109, ptr noundef nonnull %7, i32 noundef 28)
  call fastcc void @up_comp2_int_fse_enc_build(ptr noundef nonnull %110, ptr noundef nonnull %8, i32 noundef 52)
  %121 = icmp sgt i32 %2, 0
  %122 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %9, i64 0, i32 1
  %123 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %10, i64 0, i32 1
  %124 = getelementptr inbounds %comp2_UpComp2ZBitW, ptr %11, i64 0, i32 2
  %125 = getelementptr inbounds %comp2_UpComp2ZBitW, ptr %11, i64 0, i32 1
  %126 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %11, i64 0, i32 1
  br label %127

127:                                              ; preds = %120, %729
  %128 = phi i32 [ 1, %120 ], [ %733, %729 ]
  %129 = phi i64 [ 0, %120 ], [ %135, %729 ]
  %130 = phi i32 [ 8, %120 ], [ %732, %729 ]
  %131 = phi i32 [ 4, %120 ], [ %731, %729 ]
  %132 = phi i32 [ 1, %120 ], [ %730, %729 ]
  %133 = sub i64 %1, %129
  %134 = tail call i64 @llvm.umin.i64(i64 %133, i64 131072)
  %135 = add i64 %134, %129
  %136 = icmp eq i64 %135, %1
  %137 = zext i1 %136 to i32
  %138 = getelementptr inbounds i8, ptr %0, i64 %129
  %139 = icmp ugt i64 %133, 3
  br i1 %139, label %140, label %687

140:                                              ; preds = %127
  %141 = load i8, ptr %138, align 1
  br label %143

142:                                              ; preds = %143
  br i1 %147, label %151, label %171

143:                                              ; preds = %140, %143
  %144 = phi i64 [ 1, %140 ], [ %148, %143 ]
  %145 = getelementptr inbounds i8, ptr %138, i64 %144
  %146 = load i8, ptr %145, align 1
  %147 = icmp eq i8 %146, %141
  %148 = add nuw nsw i64 %144, 1
  %149 = icmp ult i64 %148, %134
  %150 = select i1 %147, i1 %149, i1 false
  br i1 %150, label %143, label %142

151:                                              ; preds = %142
  %152 = load i8, ptr %138, align 1
  %153 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 4)
  %154 = icmp eq i32 %153, 0
  br i1 %154, label %758, label %155

155:                                              ; preds = %151
  %156 = lshr i64 %134, 13
  %157 = trunc i64 %156 to i8
  %158 = lshr i64 %134, 5
  %159 = trunc i64 %158 to i8
  %160 = trunc i64 %134 to i32
  %161 = shl nuw nsw i32 %160, 3
  %162 = or disjoint i32 %161, %137
  %163 = trunc i32 %162 to i8
  %164 = or disjoint i8 %163, 2
  %165 = load ptr, ptr %3, align 8
  %166 = load i64, ptr %70, align 8
  %167 = getelementptr inbounds i8, ptr %165, i64 %166
  store i8 %164, ptr %167, align 1
  %168 = getelementptr inbounds i8, ptr %167, i64 1
  store i8 %159, ptr %168, align 1
  %169 = getelementptr inbounds i8, ptr %167, i64 2
  store i8 %157, ptr %169, align 1
  %170 = getelementptr inbounds i8, ptr %167, i64 3
  store i8 %152, ptr %170, align 1
  br label %721

171:                                              ; preds = %142
  %172 = icmp ugt i64 %133, 15
  %173 = and i1 %121, %172
  br i1 %173, label %174, label %687

174:                                              ; preds = %171
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(65536) %111, i8 -1, i64 65536, i1 false)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %9)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %9, i8 0, i64 24, i1 false)
  %175 = tail call noalias dereferenceable_or_null(3072) ptr @malloc(i64 noundef 3072)
  %176 = icmp eq ptr %175, null
  br i1 %176, label %680, label %177

177:                                              ; preds = %174, %297
  %178 = phi i64 [ %306, %297 ], [ 4, %174 ]
  %179 = phi i32 [ %305, %297 ], [ %130, %174 ]
  %180 = phi i32 [ %304, %297 ], [ %131, %174 ]
  %181 = phi i32 [ %303, %297 ], [ %132, %174 ]
  %182 = phi i64 [ %302, %297 ], [ 256, %174 ]
  %183 = phi i64 [ %301, %297 ], [ 0, %174 ]
  %184 = phi ptr [ %300, %297 ], [ %175, %174 ]
  %185 = phi i64 [ %299, %297 ], [ 0, %174 ]
  %186 = phi i64 [ %298, %297 ], [ 0, %174 ]
  %187 = getelementptr inbounds i8, ptr %138, i64 %185
  %188 = load i32, ptr %187, align 1
  %189 = mul i32 %188, -1640531535
  %190 = lshr i32 %189, 18
  %191 = zext nneg i32 %190 to i64
  %192 = getelementptr inbounds i32, ptr %111, i64 %191
  %193 = load i32, ptr %192, align 4
  %194 = trunc i64 %185 to i32
  store i32 %194, ptr %192, align 4
  %195 = icmp sgt i32 %193, -1
  br i1 %195, label %196, label %295

196:                                              ; preds = %177
  %197 = zext nneg i32 %193 to i64
  %198 = icmp ugt i64 %185, %197
  br i1 %198, label %199, label %295

199:                                              ; preds = %196
  %200 = sub i64 %185, %197
  %201 = icmp ult i64 %200, 131073
  br i1 %201, label %202, label %295

202:                                              ; preds = %199
  %203 = getelementptr i8, ptr %138, i64 %197
  %204 = load i32, ptr %203, align 1
  %205 = icmp eq i32 %204, %188
  br i1 %205, label %206, label %295

206:                                              ; preds = %202
  %207 = icmp ult i64 %178, %134
  br i1 %207, label %208, label %225

208:                                              ; preds = %206, %216
  %209 = phi i64 [ %218, %216 ], [ %178, %206 ]
  %210 = phi i64 [ %217, %216 ], [ 4, %206 ]
  %211 = getelementptr i8, ptr %203, i64 %210
  %212 = load i8, ptr %211, align 1
  %213 = getelementptr inbounds i8, ptr %138, i64 %209
  %214 = load i8, ptr %213, align 1
  %215 = icmp eq i8 %212, %214
  br i1 %215, label %216, label %222

216:                                              ; preds = %208
  %217 = add nuw nsw i64 %210, 1
  %218 = add i64 %217, %185
  %219 = icmp ult i64 %218, %134
  %220 = icmp ult i64 %210, 65534
  %221 = and i1 %220, %219
  br i1 %221, label %208, label %222

222:                                              ; preds = %208, %216
  %223 = phi i64 [ %210, %208 ], [ %217, %216 ]
  %224 = icmp ugt i64 %223, 3
  br i1 %224, label %225, label %295

225:                                              ; preds = %206, %222
  %226 = phi i64 [ %223, %222 ], [ 4, %206 ]
  %227 = sub i64 %185, %186
  %228 = trunc i64 %227 to i32
  %229 = getelementptr inbounds i8, ptr %138, i64 %186
  %230 = and i64 %227, 4294967295
  %231 = icmp eq i64 %230, 0
  br i1 %231, label %240, label %232

232:                                              ; preds = %225
  %233 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %9, i64 noundef %230)
  %234 = icmp eq i32 %233, 0
  br i1 %234, label %668, label %235

235:                                              ; preds = %232
  %236 = load ptr, ptr %9, align 8
  %237 = load i64, ptr %122, align 8
  %238 = getelementptr inbounds i8, ptr %236, i64 %237
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %238, ptr nonnull align 1 %229, i64 %230, i1 false)
  %239 = add i64 %237, %230
  store i64 %239, ptr %122, align 8
  br label %240

240:                                              ; preds = %235, %225
  %241 = icmp eq i32 %228, 0
  br i1 %241, label %256, label %242

242:                                              ; preds = %240
  %243 = zext i32 %181 to i64
  %244 = icmp eq i64 %200, %243
  br i1 %244, label %275, label %245

245:                                              ; preds = %242
  %246 = zext i32 %180 to i64
  %247 = icmp eq i64 %200, %246
  br i1 %247, label %248, label %250

248:                                              ; preds = %245
  %249 = trunc i64 %200 to i32
  br label %275

250:                                              ; preds = %245
  %251 = zext i32 %179 to i64
  %252 = icmp eq i64 %200, %251
  %253 = trunc i64 %200 to i32
  %254 = add nuw nsw i32 %253, 3
  %255 = select i1 %252, i32 3, i32 %254
  br label %275

256:                                              ; preds = %240
  %257 = zext i32 %180 to i64
  %258 = icmp eq i64 %200, %257
  br i1 %258, label %259, label %261

259:                                              ; preds = %256
  %260 = trunc i64 %200 to i32
  br label %275

261:                                              ; preds = %256
  %262 = zext i32 %179 to i64
  %263 = icmp eq i64 %200, %262
  br i1 %263, label %264, label %266

264:                                              ; preds = %261
  %265 = trunc i64 %200 to i32
  br label %275

266:                                              ; preds = %261
  %267 = icmp ugt i32 %181, 1
  %268 = add i32 %181, -1
  %269 = zext i32 %268 to i64
  %270 = icmp eq i64 %200, %269
  %271 = select i1 %267, i1 %270, i1 false
  %272 = trunc i64 %200 to i32
  %273 = add nuw nsw i32 %272, 3
  %274 = select i1 %271, i32 3, i32 %273
  br label %275

275:                                              ; preds = %266, %250, %242, %259, %264, %248
  %276 = phi i32 [ 2, %248 ], [ 1, %259 ], [ 2, %264 ], [ 1, %242 ], [ %255, %250 ], [ %274, %266 ]
  %277 = phi i32 [ %249, %248 ], [ %260, %259 ], [ %265, %264 ], [ %181, %242 ], [ %253, %250 ], [ %272, %266 ]
  %278 = phi i32 [ %181, %248 ], [ %181, %259 ], [ %181, %264 ], [ %180, %242 ], [ %181, %250 ], [ %181, %266 ]
  %279 = phi i32 [ %179, %248 ], [ %179, %259 ], [ %180, %264 ], [ %179, %242 ], [ %180, %250 ], [ %180, %266 ]
  %280 = icmp eq i64 %183, %182
  br i1 %280, label %281, label %286

281:                                              ; preds = %275
  %282 = shl i64 %183, 1
  %283 = mul i64 %183, 24
  %284 = tail call ptr @realloc(ptr noundef %184, i64 noundef %283)
  %285 = icmp eq ptr %284, null
  br i1 %285, label %668, label %286

286:                                              ; preds = %281, %275
  %287 = phi ptr [ %284, %281 ], [ %184, %275 ]
  %288 = phi i64 [ %282, %281 ], [ %182, %275 ]
  %289 = getelementptr inbounds %comp2_UpComp2ZSeq, ptr %287, i64 %183
  store i32 %228, ptr %289, align 4
  %290 = getelementptr inbounds %comp2_UpComp2ZSeq, ptr %287, i64 %183, i32 1
  store i32 %276, ptr %290, align 4
  %291 = trunc i64 %226 to i32
  %292 = getelementptr inbounds %comp2_UpComp2ZSeq, ptr %287, i64 %183, i32 2
  store i32 %291, ptr %292, align 4
  %293 = add i64 %183, 1
  %294 = add i64 %226, %185
  br label %297

295:                                              ; preds = %199, %202, %177, %196, %222
  %296 = add i64 %185, 1
  br label %297

297:                                              ; preds = %286, %295
  %298 = phi i64 [ %186, %295 ], [ %294, %286 ]
  %299 = phi i64 [ %296, %295 ], [ %294, %286 ]
  %300 = phi ptr [ %184, %295 ], [ %287, %286 ]
  %301 = phi i64 [ %183, %295 ], [ %293, %286 ]
  %302 = phi i64 [ %182, %295 ], [ %288, %286 ]
  %303 = phi i32 [ %181, %295 ], [ %277, %286 ]
  %304 = phi i32 [ %180, %295 ], [ %278, %286 ]
  %305 = phi i32 [ %179, %295 ], [ %279, %286 ]
  %306 = add i64 %299, 4
  %307 = icmp ugt i64 %306, %134
  br i1 %307, label %308, label %177

308:                                              ; preds = %297
  %309 = icmp eq i32 %128, 0
  br i1 %309, label %668, label %310

310:                                              ; preds = %308
  %311 = icmp ult i64 %298, %134
  br i1 %311, label %312, label %322

312:                                              ; preds = %310
  %313 = sub i64 %134, %298
  %314 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %9, i64 noundef %313)
  %315 = icmp eq i32 %314, 0
  br i1 %315, label %668, label %316

316:                                              ; preds = %312
  %317 = getelementptr inbounds i8, ptr %138, i64 %298
  %318 = load ptr, ptr %9, align 8
  %319 = load i64, ptr %122, align 8
  %320 = getelementptr inbounds i8, ptr %318, i64 %319
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %320, ptr nonnull align 1 %317, i64 %313, i1 false)
  %321 = add i64 %319, %313
  store i64 %321, ptr %122, align 8
  br label %322

322:                                              ; preds = %316, %310
  %323 = icmp eq i64 %301, 0
  br i1 %323, label %668, label %324

324:                                              ; preds = %322
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %10)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %10, i8 0, i64 24, i1 false)
  %325 = load i64, ptr %122, align 8
  %326 = icmp ult i64 %325, 32
  br i1 %326, label %327, label %337

327:                                              ; preds = %324
  %328 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %329 = icmp eq i32 %328, 0
  br i1 %329, label %389, label %330

330:                                              ; preds = %327
  %331 = trunc i64 %325 to i8
  %332 = shl nuw i8 %331, 3
  %333 = load ptr, ptr %10, align 8
  %334 = load i64, ptr %123, align 8
  %335 = add i64 %334, 1
  store i64 %335, ptr %123, align 8
  %336 = getelementptr inbounds i8, ptr %333, i64 %334
  store i8 %332, ptr %336, align 1
  br label %389

337:                                              ; preds = %324
  %338 = icmp ult i64 %325, 4096
  %339 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %340 = icmp eq i32 %339, 0
  br i1 %338, label %341, label %360

341:                                              ; preds = %337
  br i1 %340, label %350, label %342

342:                                              ; preds = %341
  %343 = trunc i64 %325 to i8
  %344 = shl i8 %343, 4
  %345 = or disjoint i8 %344, 4
  %346 = load ptr, ptr %10, align 8
  %347 = load i64, ptr %123, align 8
  %348 = add i64 %347, 1
  store i64 %348, ptr %123, align 8
  %349 = getelementptr inbounds i8, ptr %346, i64 %347
  store i8 %345, ptr %349, align 1
  br label %350

350:                                              ; preds = %341, %342
  %351 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %352 = icmp eq i32 %351, 0
  br i1 %352, label %391, label %353

353:                                              ; preds = %350
  %354 = lshr i64 %325, 4
  %355 = trunc i64 %354 to i8
  %356 = load ptr, ptr %10, align 8
  %357 = load i64, ptr %123, align 8
  %358 = add i64 %357, 1
  store i64 %358, ptr %123, align 8
  %359 = getelementptr inbounds i8, ptr %356, i64 %357
  store i8 %355, ptr %359, align 1
  br label %391

360:                                              ; preds = %337
  br i1 %340, label %369, label %361

361:                                              ; preds = %360
  %362 = trunc i64 %325 to i8
  %363 = shl i8 %362, 4
  %364 = or disjoint i8 %363, 12
  %365 = load ptr, ptr %10, align 8
  %366 = load i64, ptr %123, align 8
  %367 = add i64 %366, 1
  store i64 %367, ptr %123, align 8
  %368 = getelementptr inbounds i8, ptr %365, i64 %366
  store i8 %364, ptr %368, align 1
  br label %369

369:                                              ; preds = %360, %361
  %370 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %371 = icmp eq i32 %370, 0
  br i1 %371, label %379, label %372

372:                                              ; preds = %369
  %373 = lshr i64 %325, 4
  %374 = trunc i64 %373 to i8
  %375 = load ptr, ptr %10, align 8
  %376 = load i64, ptr %123, align 8
  %377 = add i64 %376, 1
  store i64 %377, ptr %123, align 8
  %378 = getelementptr inbounds i8, ptr %375, i64 %376
  store i8 %374, ptr %378, align 1
  br label %379

379:                                              ; preds = %369, %372
  %380 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %381 = icmp eq i32 %380, 0
  br i1 %381, label %391, label %382

382:                                              ; preds = %379
  %383 = lshr i64 %325, 12
  %384 = trunc i64 %383 to i8
  %385 = load ptr, ptr %10, align 8
  %386 = load i64, ptr %123, align 8
  %387 = add i64 %386, 1
  store i64 %387, ptr %123, align 8
  %388 = getelementptr inbounds i8, ptr %385, i64 %386
  store i8 %384, ptr %388, align 1
  br label %391

389:                                              ; preds = %330, %327
  %390 = icmp eq i64 %325, 0
  br i1 %390, label %400, label %391

391:                                              ; preds = %350, %353, %379, %382, %389
  %392 = load ptr, ptr %9, align 8
  %393 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef %325)
  %394 = icmp eq i32 %393, 0
  br i1 %394, label %400, label %395

395:                                              ; preds = %391
  %396 = load ptr, ptr %10, align 8
  %397 = load i64, ptr %123, align 8
  %398 = getelementptr inbounds i8, ptr %396, i64 %397
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %398, ptr align 1 %392, i64 %325, i1 false)
  %399 = add i64 %397, %325
  store i64 %399, ptr %123, align 8
  br label %400

400:                                              ; preds = %389, %391, %395
  %401 = icmp ult i64 %301, 128
  br i1 %401, label %402, label %411

402:                                              ; preds = %400
  %403 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %404 = icmp eq i32 %403, 0
  br i1 %404, label %453, label %405

405:                                              ; preds = %402
  %406 = trunc i64 %301 to i8
  %407 = load ptr, ptr %10, align 8
  %408 = load i64, ptr %123, align 8
  %409 = add i64 %408, 1
  store i64 %409, ptr %123, align 8
  %410 = getelementptr inbounds i8, ptr %407, i64 %408
  store i8 %406, ptr %410, align 1
  br label %453

411:                                              ; preds = %400
  %412 = icmp ult i64 %301, 32512
  %413 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %414 = icmp eq i32 %413, 0
  br i1 %412, label %415, label %433

415:                                              ; preds = %411
  br i1 %414, label %424, label %416

416:                                              ; preds = %415
  %417 = lshr i64 %301, 8
  %418 = trunc i64 %417 to i8
  %419 = or disjoint i8 %418, -128
  %420 = load ptr, ptr %10, align 8
  %421 = load i64, ptr %123, align 8
  %422 = add i64 %421, 1
  store i64 %422, ptr %123, align 8
  %423 = getelementptr inbounds i8, ptr %420, i64 %421
  store i8 %419, ptr %423, align 1
  br label %424

424:                                              ; preds = %415, %416
  %425 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %426 = icmp eq i32 %425, 0
  br i1 %426, label %453, label %427

427:                                              ; preds = %424
  %428 = trunc i64 %301 to i8
  %429 = load ptr, ptr %10, align 8
  %430 = load i64, ptr %123, align 8
  %431 = add i64 %430, 1
  store i64 %431, ptr %123, align 8
  %432 = getelementptr inbounds i8, ptr %429, i64 %430
  store i8 %428, ptr %432, align 1
  br label %453

433:                                              ; preds = %411
  br i1 %414, label %439, label %434

434:                                              ; preds = %433
  %435 = load ptr, ptr %10, align 8
  %436 = load i64, ptr %123, align 8
  %437 = add i64 %436, 1
  store i64 %437, ptr %123, align 8
  %438 = getelementptr inbounds i8, ptr %435, i64 %436
  store i8 -1, ptr %438, align 1
  br label %439

439:                                              ; preds = %433, %434
  %440 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 2)
  %441 = icmp eq i32 %440, 0
  br i1 %441, label %453, label %442

442:                                              ; preds = %439
  %443 = trunc i64 %301 to i16
  %444 = add i16 %443, -32512
  %445 = lshr i16 %444, 8
  %446 = trunc i16 %445 to i8
  %447 = trunc i64 %301 to i8
  %448 = load ptr, ptr %10, align 8
  %449 = load i64, ptr %123, align 8
  %450 = getelementptr inbounds i8, ptr %448, i64 %449
  store i8 %447, ptr %450, align 1
  %451 = getelementptr inbounds i8, ptr %450, i64 1
  store i8 %446, ptr %451, align 1
  %452 = add i64 %449, 2
  store i64 %452, ptr %123, align 8
  br label %453

453:                                              ; preds = %442, %439, %427, %424, %405, %402
  %454 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef 1)
  %455 = icmp eq i32 %454, 0
  br i1 %455, label %461, label %456

456:                                              ; preds = %453
  %457 = load ptr, ptr %10, align 8
  %458 = load i64, ptr %123, align 8
  %459 = add i64 %458, 1
  store i64 %459, ptr %123, align 8
  %460 = getelementptr inbounds i8, ptr %457, i64 %458
  store i8 0, ptr %460, align 1
  br label %461

461:                                              ; preds = %453, %456
  call void @llvm.lifetime.start.p0(i64 40, ptr nonnull %11)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(40) %11, i8 0, i64 40, i1 false)
  br label %509

462:                                              ; preds = %608
  %463 = zext i16 %613 to i32
  %464 = load i32, ptr %110, align 4
  %465 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %463, i32 noundef %464)
  %466 = zext i16 %612 to i32
  %467 = load i32, ptr %109, align 4
  %468 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %466, i32 noundef %467)
  %469 = zext i16 %611 to i32
  %470 = load i32, ptr %108, align 4
  %471 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %469, i32 noundef %470)
  %472 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef 1, i32 noundef 1)
  %473 = icmp ne i32 %472, 0
  %474 = load i32, ptr %124, align 8
  %475 = icmp sgt i32 %474, 0
  %476 = select i1 %473, i1 %475, i1 false
  br i1 %476, label %480, label %477

477:                                              ; preds = %462
  %478 = load ptr, ptr %11, align 8
  %479 = load i64, ptr %126, align 8
  br label %490

480:                                              ; preds = %462
  %481 = load i64, ptr %125, align 8
  %482 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %11, i64 noundef 1)
  %483 = icmp eq i32 %482, 0
  %484 = load ptr, ptr %11, align 8
  %485 = load i64, ptr %126, align 8
  br i1 %483, label %490, label %486

486:                                              ; preds = %480
  %487 = trunc i64 %481 to i8
  %488 = add i64 %485, 1
  store i64 %488, ptr %126, align 8
  %489 = getelementptr inbounds i8, ptr %484, i64 %485
  store i8 %487, ptr %489, align 1
  store i64 0, ptr %125, align 8
  store i32 0, ptr %124, align 8
  br label %490

490:                                              ; preds = %477, %480, %486
  %491 = phi i64 [ %479, %477 ], [ %485, %480 ], [ %488, %486 ]
  %492 = phi ptr [ %478, %477 ], [ %484, %480 ], [ %484, %486 ]
  %493 = icmp eq i64 %491, 0
  br i1 %493, label %494, label %496

494:                                              ; preds = %490
  %495 = load i64, ptr %123, align 8
  br label %504

496:                                              ; preds = %490
  %497 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %10, i64 noundef %491)
  %498 = icmp eq i32 %497, 0
  %499 = load i64, ptr %123, align 8
  br i1 %498, label %504, label %500

500:                                              ; preds = %496
  %501 = load ptr, ptr %10, align 8
  %502 = getelementptr inbounds i8, ptr %501, i64 %499
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %502, ptr align 1 %492, i64 %491, i1 false)
  %503 = add i64 %499, %491
  store i64 %503, ptr %123, align 8
  br label %504

504:                                              ; preds = %494, %496, %500
  %505 = phi i64 [ %495, %494 ], [ %499, %496 ], [ %503, %500 ]
  tail call void @free(ptr noundef %492)
  %506 = icmp ult i64 %505, %134
  br i1 %506, label %633, label %507

507:                                              ; preds = %504
  %508 = load ptr, ptr %10, align 8
  br label %664

509:                                              ; preds = %461, %608
  %510 = phi i64 [ %301, %461 ], [ %514, %608 ]
  %511 = phi i16 [ 0, %461 ], [ %613, %608 ]
  %512 = phi i16 [ 0, %461 ], [ %612, %608 ]
  %513 = phi i16 [ 0, %461 ], [ %611, %608 ]
  %514 = add i64 %510, -1
  %515 = getelementptr inbounds %comp2_UpComp2ZSeq, ptr %300, i64 %514
  %516 = load i32, ptr %515, align 4
  %517 = getelementptr inbounds i8, ptr %515, i64 4
  %518 = load i32, ptr %517, align 4
  %519 = getelementptr inbounds i8, ptr %515, i64 8
  %520 = load i32, ptr %519, align 4
  %521 = icmp ult i32 %516, 16
  br i1 %521, label %522, label %524

522:                                              ; preds = %509
  %523 = trunc i32 %516 to i8
  br label %535

524:                                              ; preds = %509, %532
  %525 = phi i32 [ %533, %532 ], [ 35, %509 ]
  %526 = zext nneg i32 %525 to i64
  %527 = getelementptr inbounds [36 x i32], ptr @up_comp2_zstd_ll_base, i64 0, i64 %526
  %528 = load i32, ptr %527, align 4
  %529 = icmp ugt i32 %528, %516
  br i1 %529, label %532, label %530

530:                                              ; preds = %524
  %531 = trunc i32 %525 to i8
  br label %535

532:                                              ; preds = %524
  %533 = add nsw i32 %525, -1
  %534 = icmp ult i32 %525, 17
  br i1 %534, label %535, label %524

535:                                              ; preds = %532, %522, %530
  %536 = phi i8 [ %523, %522 ], [ %531, %530 ], [ 35, %532 ]
  %537 = icmp ult i32 %520, 35
  br i1 %537, label %538, label %541

538:                                              ; preds = %535
  %539 = trunc i32 %520 to i8
  %540 = add nsw i8 %539, -3
  br label %552

541:                                              ; preds = %535, %549
  %542 = phi i32 [ %550, %549 ], [ 52, %535 ]
  %543 = zext nneg i32 %542 to i64
  %544 = getelementptr inbounds [53 x i32], ptr @up_comp2_zstd_ml_base, i64 0, i64 %543
  %545 = load i32, ptr %544, align 4
  %546 = icmp ugt i32 %545, %520
  br i1 %546, label %549, label %547

547:                                              ; preds = %541
  %548 = trunc i32 %542 to i8
  br label %552

549:                                              ; preds = %541
  %550 = add nsw i32 %542, -1
  %551 = icmp ult i32 %542, 33
  br i1 %551, label %552, label %541

552:                                              ; preds = %549, %538, %547
  %553 = phi i8 [ %540, %538 ], [ %548, %547 ], [ 52, %549 ]
  %554 = icmp ugt i32 %518, 1
  br i1 %554, label %555, label %561

555:                                              ; preds = %552, %555
  %556 = phi i32 [ %558, %555 ], [ %518, %552 ]
  %557 = phi i8 [ %559, %555 ], [ 0, %552 ]
  %558 = lshr i32 %556, 1
  %559 = add nuw nsw i8 %557, 1
  %560 = icmp ugt i32 %556, 3
  br i1 %560, label %555, label %561

561:                                              ; preds = %555, %552
  %562 = phi i8 [ 0, %552 ], [ %559, %555 ]
  %563 = icmp eq i64 %510, %301
  br i1 %563, label %564, label %574

564:                                              ; preds = %561
  %565 = zext i8 %536 to i64
  %566 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %108, i64 0, i32 1, i64 %565
  %567 = load i16, ptr %566, align 2
  %568 = zext i8 %562 to i64
  %569 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %109, i64 0, i32 1, i64 %568
  %570 = load i16, ptr %569, align 2
  %571 = zext i8 %553 to i64
  %572 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %110, i64 0, i32 1, i64 %571
  %573 = load i16, ptr %572, align 2
  br label %608

574:                                              ; preds = %561
  %575 = zext i8 %562 to i64
  %576 = zext i16 %512 to i64
  %577 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %109, i64 0, i32 2, i64 %575, i64 %576
  %578 = load i16, ptr %577, align 2
  %579 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %109, i64 0, i32 4, i64 %575, i64 %576
  %580 = load i16, ptr %579, align 2
  %581 = zext i16 %580 to i32
  %582 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %109, i64 0, i32 3, i64 %575, i64 %576
  %583 = load i8, ptr %582, align 1
  %584 = zext i8 %583 to i32
  %585 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %581, i32 noundef %584)
  %586 = zext i8 %553 to i64
  %587 = zext i16 %511 to i64
  %588 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %110, i64 0, i32 2, i64 %586, i64 %587
  %589 = load i16, ptr %588, align 2
  %590 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %110, i64 0, i32 4, i64 %586, i64 %587
  %591 = load i16, ptr %590, align 2
  %592 = zext i16 %591 to i32
  %593 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %110, i64 0, i32 3, i64 %586, i64 %587
  %594 = load i8, ptr %593, align 1
  %595 = zext i8 %594 to i32
  %596 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %592, i32 noundef %595)
  %597 = zext i8 %536 to i64
  %598 = zext i16 %513 to i64
  %599 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %108, i64 0, i32 2, i64 %597, i64 %598
  %600 = load i16, ptr %599, align 2
  %601 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %108, i64 0, i32 4, i64 %597, i64 %598
  %602 = load i16, ptr %601, align 2
  %603 = zext i16 %602 to i32
  %604 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %108, i64 0, i32 3, i64 %597, i64 %598
  %605 = load i8, ptr %604, align 1
  %606 = zext i8 %605 to i32
  %607 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %603, i32 noundef %606)
  br label %608

608:                                              ; preds = %574, %564
  %609 = phi i64 [ %586, %574 ], [ %571, %564 ]
  %610 = phi i64 [ %597, %574 ], [ %565, %564 ]
  %611 = phi i16 [ %600, %574 ], [ %567, %564 ]
  %612 = phi i16 [ %578, %574 ], [ %570, %564 ]
  %613 = phi i16 [ %589, %574 ], [ %573, %564 ]
  %614 = getelementptr inbounds [36 x i32], ptr @up_comp2_zstd_ll_base, i64 0, i64 %610
  %615 = load i32, ptr %614, align 4
  %616 = sub i32 %516, %615
  %617 = getelementptr inbounds [36 x i8], ptr @up_comp2_zstd_ll_bits, i64 0, i64 %610
  %618 = load i8, ptr %617, align 1
  %619 = zext i8 %618 to i32
  %620 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %616, i32 noundef %619)
  %621 = getelementptr inbounds [53 x i32], ptr @up_comp2_zstd_ml_base, i64 0, i64 %609
  %622 = load i32, ptr %621, align 4
  %623 = sub i32 %520, %622
  %624 = getelementptr inbounds [53 x i8], ptr @up_comp2_zstd_ml_bits, i64 0, i64 %609
  %625 = load i8, ptr %624, align 1
  %626 = zext i8 %625 to i32
  %627 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %623, i32 noundef %626)
  %628 = zext i8 %562 to i32
  %629 = shl nsw i32 -1, %628
  %630 = add i32 %629, %518
  %631 = call fastcc i32 @up_comp2_int_zbw_put(ptr noundef nonnull %11, i32 noundef %630, i32 noundef %628)
  %632 = icmp eq i64 %514, 0
  br i1 %632, label %462, label %509

633:                                              ; preds = %504
  %634 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 3)
  %635 = icmp eq i32 %634, 0
  %636 = load ptr, ptr %10, align 8
  br i1 %635, label %664, label %637

637:                                              ; preds = %633
  %638 = trunc i64 %505 to i32
  %639 = shl i32 %638, 3
  %640 = lshr i32 %639, 16
  %641 = trunc i32 %640 to i8
  %642 = lshr i32 %639, 8
  %643 = trunc i32 %642 to i8
  %644 = or disjoint i32 %639, %137
  %645 = trunc i32 %644 to i8
  %646 = or disjoint i8 %645, 4
  %647 = load ptr, ptr %3, align 8
  %648 = load i64, ptr %70, align 8
  %649 = getelementptr inbounds i8, ptr %647, i64 %648
  store i8 %646, ptr %649, align 1
  %650 = getelementptr inbounds i8, ptr %649, i64 1
  store i8 %643, ptr %650, align 1
  %651 = getelementptr inbounds i8, ptr %649, i64 2
  store i8 %641, ptr %651, align 1
  %652 = load i64, ptr %70, align 8
  %653 = add i64 %652, 3
  store i64 %653, ptr %70, align 8
  %654 = icmp eq i64 %505, 0
  br i1 %654, label %664, label %655

655:                                              ; preds = %637
  %656 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef %505)
  %657 = icmp eq i32 %656, 0
  br i1 %657, label %664, label %658

658:                                              ; preds = %655
  %659 = load ptr, ptr %3, align 8
  %660 = load i64, ptr %70, align 8
  %661 = getelementptr inbounds i8, ptr %659, i64 %660
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %661, ptr align 1 %636, i64 %505, i1 false)
  %662 = load i64, ptr %70, align 8
  %663 = add i64 %662, %505
  store i64 %663, ptr %70, align 8
  br label %664

664:                                              ; preds = %507, %637, %658, %633, %655
  %665 = phi ptr [ %508, %507 ], [ %636, %655 ], [ %636, %633 ], [ %636, %658 ], [ %636, %637 ]
  %666 = phi i32 [ 0, %507 ], [ 1, %655 ], [ 1, %633 ], [ 1, %658 ], [ 1, %637 ]
  %667 = phi i32 [ %128, %507 ], [ 0, %655 ], [ 0, %633 ], [ %128, %658 ], [ %128, %637 ]
  tail call void @free(ptr noundef %665)
  call void @llvm.lifetime.end.p0(i64 40, ptr nonnull %11)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %10)
  br label %668

668:                                              ; preds = %281, %232, %312, %308, %664, %322
  %669 = phi ptr [ %300, %664 ], [ %300, %322 ], [ %300, %308 ], [ %300, %312 ], [ %184, %232 ], [ %184, %281 ]
  %670 = phi i32 [ %305, %664 ], [ %305, %322 ], [ %305, %308 ], [ %305, %312 ], [ %279, %281 ], [ %179, %232 ]
  %671 = phi i32 [ %304, %664 ], [ %304, %322 ], [ %304, %308 ], [ %304, %312 ], [ %278, %281 ], [ %180, %232 ]
  %672 = phi i32 [ %303, %664 ], [ %303, %322 ], [ %303, %308 ], [ %303, %312 ], [ %277, %281 ], [ %181, %232 ]
  %673 = phi i32 [ %666, %664 ], [ 0, %322 ], [ 0, %308 ], [ 0, %312 ], [ 0, %232 ], [ 0, %281 ]
  %674 = phi i32 [ %667, %664 ], [ %128, %322 ], [ 0, %308 ], [ 0, %312 ], [ 0, %232 ], [ 0, %281 ]
  %675 = icmp eq i32 %673, 0
  %676 = select i1 %675, i32 %132, i32 %672
  %677 = select i1 %675, i32 %131, i32 %671
  %678 = select i1 %675, i32 %130, i32 %670
  tail call void @free(ptr noundef %669)
  %679 = load ptr, ptr %9, align 8
  br label %680

680:                                              ; preds = %668, %174
  %681 = phi ptr [ %679, %668 ], [ null, %174 ]
  %682 = phi i32 [ %673, %668 ], [ 0, %174 ]
  %683 = phi i32 [ %676, %668 ], [ %132, %174 ]
  %684 = phi i32 [ %677, %668 ], [ %131, %174 ]
  %685 = phi i32 [ %678, %668 ], [ %130, %174 ]
  %686 = phi i32 [ %674, %668 ], [ %128, %174 ]
  tail call void @free(ptr noundef %681)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %9)
  br label %687

687:                                              ; preds = %127, %680, %171
  %688 = phi i32 [ %682, %680 ], [ 0, %171 ], [ 0, %127 ]
  %689 = phi i32 [ %683, %680 ], [ %132, %171 ], [ %132, %127 ]
  %690 = phi i32 [ %684, %680 ], [ %131, %171 ], [ %131, %127 ]
  %691 = phi i32 [ %685, %680 ], [ %130, %171 ], [ %130, %127 ]
  %692 = phi i32 [ %686, %680 ], [ %128, %171 ], [ %128, %127 ]
  %693 = icmp eq i32 %692, 0
  %694 = icmp ne i32 %688, 0
  %695 = or i1 %694, %693
  br i1 %695, label %729, label %696

696:                                              ; preds = %687
  %697 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 3)
  %698 = icmp eq i32 %697, 0
  br i1 %698, label %758, label %699

699:                                              ; preds = %696
  %700 = lshr i64 %134, 13
  %701 = trunc i64 %700 to i8
  %702 = lshr i64 %134, 5
  %703 = trunc i64 %702 to i8
  %704 = trunc i64 %134 to i32
  %705 = shl nuw nsw i32 %704, 3
  %706 = or disjoint i32 %705, %137
  %707 = trunc i32 %706 to i8
  %708 = load ptr, ptr %3, align 8
  %709 = load i64, ptr %70, align 8
  %710 = getelementptr inbounds i8, ptr %708, i64 %709
  store i8 %707, ptr %710, align 1
  %711 = getelementptr inbounds i8, ptr %710, i64 1
  store i8 %703, ptr %711, align 1
  %712 = getelementptr inbounds i8, ptr %710, i64 2
  store i8 %701, ptr %712, align 1
  %713 = load i64, ptr %70, align 8
  %714 = add i64 %713, 3
  store i64 %714, ptr %70, align 8
  %715 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef %134)
  %716 = icmp eq i32 %715, 0
  br i1 %716, label %758, label %717

717:                                              ; preds = %699
  %718 = load ptr, ptr %3, align 8
  %719 = load i64, ptr %70, align 8
  %720 = getelementptr inbounds i8, ptr %718, i64 %719
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %720, ptr align 1 %138, i64 %134, i1 false)
  br label %721

721:                                              ; preds = %155, %717
  %722 = phi i64 [ %134, %717 ], [ 4, %155 ]
  %723 = phi i32 [ %689, %717 ], [ %132, %155 ]
  %724 = phi i32 [ %690, %717 ], [ %131, %155 ]
  %725 = phi i32 [ %691, %717 ], [ %130, %155 ]
  %726 = phi i32 [ %692, %717 ], [ %128, %155 ]
  %727 = load i64, ptr %70, align 8
  %728 = add i64 %727, %722
  store i64 %728, ptr %70, align 8
  br label %729

729:                                              ; preds = %721, %687
  %730 = phi i32 [ %689, %687 ], [ %723, %721 ]
  %731 = phi i32 [ %690, %687 ], [ %724, %721 ]
  %732 = phi i32 [ %691, %687 ], [ %725, %721 ]
  %733 = phi i32 [ %692, %687 ], [ %726, %721 ]
  %734 = icmp ult i64 %135, %1
  %735 = icmp ne i32 %733, 0
  %736 = select i1 %734, i1 %735, i1 false
  br i1 %736, label %127, label %737

737:                                              ; preds = %729
  tail call void @free(ptr noundef %108)
  tail call void @free(ptr noundef %109)
  tail call void @free(ptr noundef %110)
  tail call void @free(ptr noundef %111)
  br i1 %735, label %738, label %759

738:                                              ; preds = %737
  %739 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef %0, i64 noundef %1)
  %740 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 4)
  %741 = icmp eq i32 %740, 0
  br i1 %741, label %759, label %742

742:                                              ; preds = %738
  %743 = lshr i64 %739, 24
  %744 = trunc i64 %743 to i8
  %745 = lshr i64 %739, 16
  %746 = trunc i64 %745 to i8
  %747 = lshr i64 %739, 8
  %748 = trunc i64 %747 to i8
  %749 = trunc i64 %739 to i8
  %750 = load ptr, ptr %3, align 8
  %751 = load i64, ptr %70, align 8
  %752 = getelementptr inbounds i8, ptr %750, i64 %751
  store i8 %749, ptr %752, align 1
  %753 = getelementptr inbounds i8, ptr %752, i64 1
  store i8 %748, ptr %753, align 1
  %754 = getelementptr inbounds i8, ptr %752, i64 2
  store i8 %746, ptr %754, align 1
  %755 = getelementptr inbounds i8, ptr %752, i64 3
  store i8 %744, ptr %755, align 1
  %756 = load i64, ptr %70, align 8
  %757 = add i64 %756, 4
  store i64 %757, ptr %70, align 8
  br label %759

758:                                              ; preds = %696, %699, %151
  tail call void @free(ptr noundef %108)
  tail call void @free(ptr noundef %109)
  tail call void @free(ptr noundef %110)
  tail call void @free(ptr noundef %111)
  br label %759

759:                                              ; preds = %758, %742, %738, %737, %119
  %760 = phi i32 [ 0, %119 ], [ 0, %737 ], [ 1, %742 ], [ 0, %738 ], [ 0, %758 ]
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %8)
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %7)
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %6)
  br label %761

761:                                              ; preds = %79, %88, %76, %64, %759
  %762 = phi i32 [ %760, %759 ], [ 0, %64 ], [ 1, %88 ], [ 0, %79 ], [ 0, %76 ]
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %5)
  ret i32 %762
}

; Function Attrs: mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc i64 @up_comp2_int_bytes_from_buf(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = tail call i64 @up_bytes_alloc(i64 noundef %1)
  %4 = icmp eq i64 %1, 0
  br i1 %4, label %8, label %5

5:                                                ; preds = %2
  %6 = tail call ptr @up_deref(i64 noundef %3, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %7 = load ptr, ptr %6, align 8
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %7, ptr align 1 %0, i64 %1, i1 false)
  br label %8

8:                                                ; preds = %5, %2
  ret i64 %3
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_zstd_compress_str(ptr noundef %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %comp2_UpComp2DynBuf, align 8
  %4 = icmp eq ptr %0, null
  %5 = select i1 %4, ptr @.comp2_str, ptr %0
  br i1 %4, label %8, label %6

6:                                                ; preds = %2
  %7 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %8

8:                                                ; preds = %2, %6
  %9 = phi i64 [ %7, %6 ], [ 0, %2 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %10 = trunc i64 %1 to i32
  %11 = call fastcc i32 @up_comp2_int_zstd_compress_raw(ptr noundef nonnull %5, i64 noundef %9, i32 noundef %10, ptr noundef nonnull %3)
  %12 = icmp eq i32 %11, 0
  %13 = load ptr, ptr %3, align 8
  br i1 %12, label %14, label %15

14:                                               ; preds = %8
  tail call void @free(ptr noundef %13)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.1, i32 noundef 0, i32 noundef 0)
  br label %19

15:                                               ; preds = %8
  %16 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %17 = load i64, ptr %16, align 8
  %18 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %13, i64 noundef %17)
  tail call void @free(ptr noundef %13)
  br label %19

19:                                               ; preds = %15, %14
  %20 = phi i64 [ %18, %15 ], [ 0, %14 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret i64 %20
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_zstd_decompress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_zstd_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.2, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_zstd_decompress_bounded(i64 noundef %0, i64 noundef %max_out) unnamed_addr {
entry:
  %b = alloca %comp2_UpComp2DynBuf, align 8
  %p = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %b)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %b, i8 0, i64 24, i1 false)
  %d = load ptr, ptr %p, align 8
  %lp = getelementptr inbounds %comp2_UpComp2Bytes, ptr %p, i64 0, i32 1
  %n = load i64, ptr %lp, align 8
  %has_lim = icmp sge i64 %max_out, 0
  %over_hard = icmp sgt i64 %max_out, 268435456
  %cl_lim = select i1 %over_hard, i64 268435456, i64 %max_out
  %eff_lim = select i1 %has_lim, i64 %cl_lim, i64 268435456
  %prev_lim = load i64, ptr @up_comp2_tls_max_out, align 8
  store i64 %eff_lim, ptr @up_comp2_tls_max_out, align 8
  %ok = call fastcc i32 @up_comp2_int_zstd_decompress_raw(ptr noundef %d, i64 noundef %n, ptr noundef nonnull %b)
  store i64 %prev_lim, ptr @up_comp2_tls_max_out, align 8
  %fail = icmp eq i32 %ok, 0
  %outp = load ptr, ptr %b, align 8
  br i1 %fail, label %err_dec, label %chk_len
err_dec:
  tail call void @free(ptr noundef %outp)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.2, i32 noundef 0, i32 noundef 0)
  br label %done
chk_len:
  %olenp = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %b, i64 0, i32 1
  %olen = load i64, ptr %olenp, align 8
  %over = icmp ugt i64 %olen, %eff_lim
  %too_big = and i1 %has_lim, %over
  br i1 %too_big, label %err_lim, label %ok_out
err_lim:
  tail call void @free(ptr noundef %outp)
  tail call void @up_throw_code_msg(i64 noundef 413, ptr noundef nonnull @.comp2_str.2, i32 noundef 0, i32 noundef 0)
  br label %done
ok_out:
  %res = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %outp, i64 noundef %olen)
  tail call void @free(ptr noundef %outp)
  br label %done
done:
  %retv = phi i64 [ %res, %ok_out ], [ 0, %err_dec ], [ 0, %err_lim ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %b)
  ret i64 %retv
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_zstd_decompress_raw(ptr noundef %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = alloca %comp2_UpComp2HuffTable, align 4
  %5 = alloca %comp2_UpComp2FseTable, align 4
  %6 = alloca %comp2_UpComp2FseTable, align 4
  %7 = alloca %comp2_UpComp2FseTable, align 4
  %8 = alloca %comp2_UpComp2DynBuf, align 8
  %9 = alloca [256 x i8], align 16
  %10 = alloca [16 x i16], align 16
  %11 = alloca i32, align 4
  %12 = alloca i64, align 8
  %13 = alloca %comp2_UpComp2FseTable, align 4
  %14 = alloca [64 x i16], align 16
  %15 = alloca i32, align 4
  %16 = alloca i64, align 8
  call void @llvm.lifetime.start.p0(i64 4100, ptr nonnull %4)
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %5)
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %6)
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %7)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %8)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %8, i8 0, i64 24, i1 false)
  %17 = icmp eq i64 %1, 0
  br i1 %17, label %1214, label %18

18:                                               ; preds = %3
  %19 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %20 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %8, i64 0, i32 1
  %21 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %5, i64 0, i32 1
  %22 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %5, i64 0, i32 1, i64 0, i32 1
  %23 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %5, i64 0, i32 1, i64 0, i32 2
  %24 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %6, i64 0, i32 1
  %25 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %6, i64 0, i32 1, i64 0, i32 1
  %26 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %6, i64 0, i32 1, i64 0, i32 2
  %27 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %7, i64 0, i32 1
  %28 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %7, i64 0, i32 1, i64 0, i32 1
  %29 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %7, i64 0, i32 1, i64 0, i32 2
  br label %30

30:                                               ; preds = %18, %1207
  %31 = phi i64 [ 0, %18 ], [ %1208, %1207 ]
  %32 = add i64 %31, 4
  %33 = icmp ugt i64 %32, %1
  br i1 %33, label %1212, label %34

34:                                               ; preds = %30
  %35 = getelementptr inbounds i8, ptr %0, i64 %31
  %36 = load i32, ptr %35, align 1
  %37 = and i32 %36, -16
  %38 = icmp eq i32 %37, 407710288
  br i1 %38, label %39, label %48

39:                                               ; preds = %34
  %40 = add i64 %31, 8
  %41 = icmp ugt i64 %40, %1
  br i1 %41, label %1212, label %42

42:                                               ; preds = %39
  %43 = getelementptr inbounds i8, ptr %0, i64 %32
  %44 = load i32, ptr %43, align 1
  %45 = zext i32 %44 to i64
  %46 = add i64 %40, %45
  %47 = icmp ugt i64 %46, %1
  br i1 %47, label %1212, label %1207

48:                                               ; preds = %34
  %49 = icmp eq i32 %36, -47205080
  %50 = icmp ult i64 %32, %1
  %51 = and i1 %50, %49
  br i1 %51, label %52, label %1212

52:                                               ; preds = %48
  %53 = add i64 %31, 5
  %54 = getelementptr inbounds i8, ptr %0, i64 %32
  %55 = load i8, ptr %54, align 1
  %56 = zext i8 %55 to i32
  %57 = lshr i32 %56, 6
  %58 = and i32 %56, 3
  %59 = and i32 %56, 8
  %60 = icmp eq i32 %59, 0
  br i1 %60, label %61, label %1212

61:                                               ; preds = %52
  %62 = and i32 %56, 32
  %63 = icmp eq i32 %62, 0
  br i1 %63, label %64, label %68

64:                                               ; preds = %61
  %65 = icmp ult i64 %53, %1
  br i1 %65, label %66, label %1212

66:                                               ; preds = %64
  %67 = add i64 %31, 6
  br label %68

68:                                               ; preds = %66, %61
  %69 = phi i64 [ %53, %61 ], [ %67, %66 ]
  %70 = icmp eq i32 %58, 3
  %71 = select i1 %70, i32 4, i32 %58
  %72 = zext nneg i32 %71 to i64
  %73 = add i64 %69, %72
  %74 = icmp ule i64 %73, %1
  %75 = icmp eq i32 %71, 0
  %76 = and i1 %75, %74
  br i1 %76, label %77, label %1212

77:                                               ; preds = %68
  %78 = icmp ult i8 %55, 64
  br i1 %78, label %79, label %82

79:                                               ; preds = %77
  %80 = lshr i32 %56, 5
  %81 = zext nneg i32 %80 to i64
  br label %87

82:                                               ; preds = %77
  %83 = icmp eq i32 %57, 2
  %84 = select i1 %83, i64 4, i64 8
  %85 = icmp eq i32 %57, 1
  %86 = select i1 %85, i64 2, i64 %84
  br label %87

87:                                               ; preds = %82, %79
  %88 = phi i64 [ %81, %79 ], [ %86, %82 ]
  %89 = add i64 %88, %73
  %90 = icmp ugt i64 %89, %1
  br i1 %90, label %1212, label %91

91:                                               ; preds = %87
  switch i64 %88, label %108 [
    i64 1, label %92
    i64 2, label %96
    i64 4, label %101
    i64 8, label %105
  ]

92:                                               ; preds = %91
  %93 = getelementptr inbounds i8, ptr %0, i64 %73
  %94 = load i8, ptr %93, align 1
  %95 = zext i8 %94 to i64
  br label %108

96:                                               ; preds = %91
  %97 = getelementptr inbounds i8, ptr %0, i64 %73
  %98 = load i16, ptr %97, align 1
  %99 = zext i16 %98 to i64
  %100 = add nuw nsw i64 %99, 256
  br label %108

101:                                              ; preds = %91
  %102 = getelementptr inbounds i8, ptr %0, i64 %73
  %103 = load i32, ptr %102, align 1
  %104 = zext i32 %103 to i64
  br label %108

105:                                              ; preds = %91
  %106 = getelementptr inbounds i8, ptr %0, i64 %73
  %107 = load i64, ptr %106, align 1
  br label %108

108:                                              ; preds = %91, %96, %105, %101, %92
  %109 = phi i1 [ false, %92 ], [ false, %96 ], [ false, %101 ], [ false, %105 ], [ true, %91 ]
  %110 = phi i64 [ %95, %92 ], [ %100, %96 ], [ %104, %101 ], [ %107, %105 ], [ 0, %91 ]
  %111 = load i64, ptr %19, align 8
  br label %112

112:                                              ; preds = %108, %1180
  %113 = phi i64 [ %89, %108 ], [ %1186, %1180 ]
  %114 = phi i32 [ 0, %108 ], [ %1185, %1180 ]
  %115 = phi i32 [ 0, %108 ], [ %1184, %1180 ]
  %116 = phi i32 [ 8, %108 ], [ %1183, %1180 ]
  %117 = phi i32 [ 4, %108 ], [ %1182, %1180 ]
  %118 = phi i32 [ 1, %108 ], [ %1181, %1180 ]
  %119 = add i64 %113, 3
  %120 = icmp ugt i64 %119, %1
  br i1 %120, label %1212, label %121

121:                                              ; preds = %112
  %122 = getelementptr inbounds i8, ptr %0, i64 %113
  %123 = load i8, ptr %122, align 1
  %124 = zext i8 %123 to i32
  %125 = getelementptr i8, ptr %122, i64 1
  %126 = load i16, ptr %125, align 1
  %127 = zext i16 %126 to i32
  %128 = shl nuw nsw i32 %127, 8
  %129 = or disjoint i32 %128, %124
  %130 = and i32 %124, 1
  %131 = lshr i32 %124, 1
  %132 = and i32 %131, 3
  %133 = lshr i32 %129, 3
  %134 = zext nneg i32 %133 to i64
  switch i32 %132, label %1212 [
    i32 0, label %135
    i32 1, label %150
    i32 2, label %164
  ]

135:                                              ; preds = %121
  %136 = add i64 %119, %134
  %137 = icmp ugt i64 %136, %1
  br i1 %137, label %1212, label %138

138:                                              ; preds = %135
  %139 = getelementptr inbounds i8, ptr %0, i64 %119
  %140 = icmp ult i32 %129, 8
  br i1 %140, label %1180, label %141

141:                                              ; preds = %138
  %142 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %134)
  %143 = icmp eq i32 %142, 0
  br i1 %143, label %1212, label %144

144:                                              ; preds = %141
  %145 = load ptr, ptr %2, align 8
  %146 = load i64, ptr %19, align 8
  %147 = getelementptr inbounds i8, ptr %145, i64 %146
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %147, ptr align 1 %139, i64 %134, i1 false)
  %148 = load i64, ptr %19, align 8
  %149 = add i64 %148, %134
  store i64 %149, ptr %19, align 8
  br label %1180

150:                                              ; preds = %121
  %151 = icmp ult i64 %119, %1
  br i1 %151, label %152, label %1212

152:                                              ; preds = %150
  %153 = getelementptr inbounds i8, ptr %0, i64 %119
  %154 = load i8, ptr %153, align 1
  %155 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %134)
  %156 = icmp eq i32 %155, 0
  br i1 %156, label %1212, label %157

157:                                              ; preds = %152
  %158 = add i64 %113, 4
  %159 = load ptr, ptr %2, align 8
  %160 = load i64, ptr %19, align 8
  %161 = getelementptr inbounds i8, ptr %159, i64 %160
  tail call void @llvm.memset.p0.i64(ptr align 1 %161, i8 %154, i64 %134, i1 false)
  %162 = load i64, ptr %19, align 8
  %163 = add i64 %162, %134
  store i64 %163, ptr %19, align 8
  br label %1180

164:                                              ; preds = %121
  %165 = add i64 %119, %134
  %166 = icmp ugt i64 %165, %1
  br i1 %166, label %1212, label %167

167:                                              ; preds = %164
  %168 = getelementptr inbounds i8, ptr %0, i64 %119
  %169 = getelementptr inbounds i8, ptr %168, i64 %134
  %170 = icmp ult i32 %129, 8
  br i1 %170, label %1212, label %171

171:                                              ; preds = %167
  %172 = load i8, ptr %168, align 1
  %173 = zext i8 %172 to i32
  %174 = and i32 %173, 3
  %175 = lshr i32 %173, 2
  %176 = and i32 %175, 3
  %177 = icmp ult i32 %174, 2
  br i1 %177, label %178, label %214

178:                                              ; preds = %171
  %179 = and i32 %173, 4
  %180 = icmp eq i32 %179, 0
  br i1 %180, label %181, label %185

181:                                              ; preds = %178
  %182 = lshr i32 %173, 3
  %183 = zext nneg i32 %182 to i64
  %184 = getelementptr inbounds i8, ptr %168, i64 1
  br label %277

185:                                              ; preds = %178
  %186 = icmp eq i32 %176, 1
  br i1 %186, label %187, label %198

187:                                              ; preds = %185
  %188 = icmp ult i32 %129, 16
  br i1 %188, label %1212, label %189

189:                                              ; preds = %187
  %190 = getelementptr inbounds i8, ptr %168, i64 2
  %191 = lshr i8 %172, 4
  %192 = zext nneg i8 %191 to i64
  %193 = getelementptr inbounds i8, ptr %168, i64 1
  %194 = load i8, ptr %193, align 1
  %195 = zext i8 %194 to i64
  %196 = shl nuw nsw i64 %195, 4
  %197 = or disjoint i64 %196, %192
  br label %277

198:                                              ; preds = %185
  %199 = icmp ult i32 %129, 24
  br i1 %199, label %1212, label %200

200:                                              ; preds = %198
  %201 = getelementptr inbounds i8, ptr %168, i64 3
  %202 = lshr i8 %172, 4
  %203 = zext nneg i8 %202 to i64
  %204 = getelementptr inbounds i8, ptr %168, i64 1
  %205 = load i8, ptr %204, align 1
  %206 = zext i8 %205 to i64
  %207 = shl nuw nsw i64 %206, 4
  %208 = or disjoint i64 %207, %203
  %209 = getelementptr inbounds i8, ptr %168, i64 2
  %210 = load i8, ptr %209, align 1
  %211 = zext i8 %210 to i64
  %212 = shl nuw nsw i64 %211, 12
  %213 = or disjoint i64 %208, %212
  br label %277

214:                                              ; preds = %171
  switch i32 %176, label %263 [
    i32 0, label %215
    i32 1, label %234
    i32 2, label %253
  ]

215:                                              ; preds = %214
  %216 = icmp ult i32 %129, 24
  br i1 %216, label %1212, label %217

217:                                              ; preds = %215
  %218 = getelementptr inbounds i8, ptr %168, i64 3
  %219 = getelementptr inbounds i8, ptr %168, i64 1
  %220 = load i8, ptr %219, align 1
  %221 = zext i8 %220 to i32
  %222 = shl nuw nsw i32 %221, 8
  %223 = getelementptr inbounds i8, ptr %168, i64 2
  %224 = load i8, ptr %223, align 1
  %225 = zext i8 %224 to i32
  %226 = shl nuw nsw i32 %225, 16
  %227 = or disjoint i32 %226, %222
  %228 = or disjoint i32 %222, %173
  %229 = lshr i32 %228, 4
  %230 = and i32 %229, 1023
  %231 = zext nneg i32 %230 to i64
  %232 = lshr i32 %227, 14
  %233 = zext nneg i32 %232 to i64
  br label %277

234:                                              ; preds = %214
  %235 = icmp ult i32 %129, 24
  br i1 %235, label %1212, label %236

236:                                              ; preds = %234
  %237 = getelementptr inbounds i8, ptr %168, i64 3
  %238 = getelementptr inbounds i8, ptr %168, i64 1
  %239 = load i8, ptr %238, align 1
  %240 = zext i8 %239 to i32
  %241 = shl nuw nsw i32 %240, 8
  %242 = getelementptr inbounds i8, ptr %168, i64 2
  %243 = load i8, ptr %242, align 1
  %244 = zext i8 %243 to i32
  %245 = shl nuw nsw i32 %244, 16
  %246 = or disjoint i32 %245, %241
  %247 = or disjoint i32 %241, %173
  %248 = lshr i32 %247, 4
  %249 = and i32 %248, 1023
  %250 = zext nneg i32 %249 to i64
  %251 = lshr i32 %246, 14
  %252 = zext nneg i32 %251 to i64
  br label %277

253:                                              ; preds = %214
  %254 = icmp ult i32 %129, 32
  br i1 %254, label %1212, label %255

255:                                              ; preds = %253
  %256 = getelementptr inbounds i8, ptr %168, i64 4
  %257 = load i32, ptr %168, align 1
  %258 = lshr i32 %257, 4
  %259 = and i32 %258, 16383
  %260 = zext nneg i32 %259 to i64
  %261 = lshr i32 %257, 18
  %262 = zext nneg i32 %261 to i64
  br label %277

263:                                              ; preds = %214
  %264 = icmp ult i32 %129, 40
  br i1 %264, label %1212, label %265

265:                                              ; preds = %263
  %266 = getelementptr inbounds i8, ptr %168, i64 5
  %267 = load i32, ptr %168, align 1
  %268 = zext i32 %267 to i64
  %269 = getelementptr inbounds i8, ptr %168, i64 4
  %270 = load i8, ptr %269, align 1
  %271 = zext i8 %270 to i64
  %272 = shl nuw nsw i64 %271, 32
  %273 = or disjoint i64 %272, %268
  %274 = lshr i64 %268, 4
  %275 = and i64 %274, 262143
  %276 = lshr i64 %273, 22
  br label %277

277:                                              ; preds = %217, %255, %265, %236, %181, %200, %189
  %278 = phi i1 [ true, %181 ], [ true, %189 ], [ true, %200 ], [ true, %217 ], [ false, %236 ], [ false, %255 ], [ false, %265 ]
  %279 = phi i64 [ 0, %181 ], [ 0, %189 ], [ 0, %200 ], [ %233, %217 ], [ %252, %236 ], [ %262, %255 ], [ %276, %265 ]
  %280 = phi i64 [ %183, %181 ], [ %197, %189 ], [ %213, %200 ], [ %231, %217 ], [ %250, %236 ], [ %260, %255 ], [ %275, %265 ]
  %281 = phi ptr [ %184, %181 ], [ %190, %189 ], [ %201, %200 ], [ %218, %217 ], [ %237, %236 ], [ %256, %255 ], [ %266, %265 ]
  store i64 0, ptr %20, align 8
  %282 = add nuw nsw i64 %280, 1
  %283 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %8, i64 noundef %282)
  %284 = icmp eq i32 %283, 0
  br i1 %284, label %1212, label %285

285:                                              ; preds = %277
  switch i32 %174, label %301 [
    i32 0, label %286
    i32 1, label %293
  ]

286:                                              ; preds = %285
  %287 = getelementptr inbounds i8, ptr %281, i64 %280
  %288 = icmp ugt ptr %287, %169
  br i1 %288, label %1212, label %289

289:                                              ; preds = %286
  %290 = icmp eq i64 %280, 0
  br i1 %290, label %615, label %291

291:                                              ; preds = %289
  %292 = load ptr, ptr %8, align 8
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %292, ptr nonnull align 1 %281, i64 %280, i1 false)
  br label %615

293:                                              ; preds = %285
  %294 = icmp ult ptr %281, %169
  br i1 %294, label %295, label %1212

295:                                              ; preds = %293
  %296 = getelementptr inbounds i8, ptr %281, i64 1
  %297 = icmp eq i64 %280, 0
  br i1 %297, label %615, label %298

298:                                              ; preds = %295
  %299 = load i8, ptr %281, align 1
  %300 = load ptr, ptr %8, align 8
  tail call void @llvm.memset.p0.i64(ptr align 1 %300, i8 %299, i64 %280, i1 false)
  br label %615

301:                                              ; preds = %285
  %302 = getelementptr inbounds i8, ptr %281, i64 %279
  %303 = icmp ugt ptr %302, %169
  br i1 %303, label %1212, label %304

304:                                              ; preds = %301
  %305 = icmp eq i32 %174, 2
  br i1 %305, label %306, label %563

306:                                              ; preds = %304
  %307 = icmp eq i64 %279, 0
  br i1 %307, label %1212, label %308

308:                                              ; preds = %306
  %309 = getelementptr inbounds i8, ptr %281, i64 1
  %310 = load i8, ptr %281, align 1
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %9)
  %311 = icmp slt i8 %310, 0
  br i1 %311, label %312, label %336

312:                                              ; preds = %308
  %313 = zext i8 %310 to i32
  %314 = add nsw i32 %313, -127
  %315 = add nsw i32 %313, -126
  %316 = lshr i32 %315, 1
  %317 = zext nneg i32 %316 to i64
  %318 = getelementptr inbounds i8, ptr %309, i64 %317
  %319 = icmp ugt ptr %318, %302
  br i1 %319, label %561, label %320

320:                                              ; preds = %312
  %321 = zext nneg i32 %314 to i64
  br label %322

322:                                              ; preds = %320, %322
  %323 = phi i64 [ 0, %320 ], [ %334, %322 ]
  %324 = lshr i64 %323, 1
  %325 = and i64 %324, 2147483647
  %326 = getelementptr inbounds i8, ptr %309, i64 %325
  %327 = load i8, ptr %326, align 1
  %328 = and i64 %323, 1
  %329 = icmp eq i64 %328, 0
  %330 = and i8 %327, 15
  %331 = lshr i8 %327, 4
  %332 = select i1 %329, i8 %331, i8 %330
  %333 = getelementptr inbounds [256 x i8], ptr %9, i64 0, i64 %323
  store i8 %332, ptr %333, align 1
  %334 = add nuw nsw i64 %323, 1
  %335 = icmp eq i64 %334, %321
  br i1 %335, label %556, label %322

336:                                              ; preds = %308
  %337 = zext nneg i8 %310 to i64
  %338 = getelementptr inbounds i8, ptr %309, i64 %337
  %339 = icmp ugt ptr %338, %302
  br i1 %339, label %561, label %340

340:                                              ; preds = %336
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %10)
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %11)
  store i32 0, ptr %11, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %12)
  store i64 0, ptr %12, align 8
  %341 = call fastcc i32 @up_comp2_int_fse_read_norm(ptr noundef nonnull %309, i64 noundef %337, ptr noundef nonnull %10, i32 noundef 12, i32 noundef 6, ptr noundef nonnull %11, ptr noundef nonnull %12)
  %342 = icmp eq i32 %341, 0
  br i1 %342, label %343, label %344

343:                                              ; preds = %340
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %12)
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %11)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %10)
  br label %561

344:                                              ; preds = %340
  call void @llvm.lifetime.start.p0(i64 2052, ptr nonnull %13)
  %345 = load i32, ptr %11, align 4
  %346 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %13, ptr noundef nonnull %10, i32 noundef 12, i32 noundef %345)
  %347 = icmp eq i32 %346, 0
  br i1 %347, label %547, label %348

348:                                              ; preds = %344
  %349 = load i64, ptr %12, align 8
  %350 = getelementptr inbounds i8, ptr %309, i64 %349
  %351 = icmp eq i64 %349, %337
  br i1 %351, label %547, label %352

352:                                              ; preds = %348
  %353 = xor i64 %349, -1
  %354 = add i64 %353, %337
  %355 = getelementptr inbounds i8, ptr %350, i64 %354
  %356 = load i8, ptr %355, align 1
  %357 = zext i8 %356 to i32
  %358 = icmp eq i8 %356, 0
  br i1 %358, label %547, label %359

359:                                              ; preds = %352, %364
  %360 = phi i32 [ %365, %364 ], [ 7, %352 ]
  %361 = shl nuw i32 1, %360
  %362 = and i32 %361, %357
  %363 = icmp eq i32 %362, 0
  br i1 %363, label %364, label %367

364:                                              ; preds = %359
  %365 = add nsw i32 %360, -1
  %366 = icmp ugt i32 %360, 1
  br i1 %366, label %359, label %367

367:                                              ; preds = %364, %359
  %368 = phi i32 [ 0, %364 ], [ %360, %359 ]
  %369 = shl i64 %354, 3
  %370 = sext i32 %368 to i64
  %371 = add i64 %369, %370
  %372 = icmp sgt i32 %345, 0
  br i1 %372, label %373, label %425

373:                                              ; preds = %367, %393
  %374 = phi i64 [ %394, %393 ], [ %371, %367 ]
  %375 = phi i64 [ %395, %393 ], [ %371, %367 ]
  %376 = phi i32 [ %396, %393 ], [ 0, %367 ]
  %377 = phi i32 [ %397, %393 ], [ 0, %367 ]
  %378 = icmp eq i64 %375, 0
  br i1 %378, label %379, label %381

379:                                              ; preds = %373
  %380 = shl i32 %376, 1
  br label %393

381:                                              ; preds = %373
  %382 = add i64 %375, -1
  %383 = lshr i64 %382, 3
  %384 = getelementptr inbounds i8, ptr %350, i64 %383
  %385 = load i8, ptr %384, align 1
  %386 = zext i8 %385 to i32
  %387 = trunc i64 %382 to i32
  %388 = and i32 %387, 7
  %389 = lshr i32 %386, %388
  %390 = and i32 %389, 1
  %391 = shl i32 %376, 1
  %392 = or disjoint i32 %390, %391
  br label %393

393:                                              ; preds = %381, %379
  %394 = phi i64 [ %374, %379 ], [ %382, %381 ]
  %395 = phi i64 [ 0, %379 ], [ %382, %381 ]
  %396 = phi i32 [ %380, %379 ], [ %392, %381 ]
  %397 = add nuw nsw i32 %377, 1
  %398 = icmp eq i32 %397, %345
  br i1 %398, label %399, label %373

399:                                              ; preds = %393, %419
  %400 = phi i64 [ %420, %419 ], [ %394, %393 ]
  %401 = phi i64 [ %421, %419 ], [ %394, %393 ]
  %402 = phi i32 [ %422, %419 ], [ 0, %393 ]
  %403 = phi i32 [ %423, %419 ], [ 0, %393 ]
  %404 = icmp eq i64 %401, 0
  br i1 %404, label %405, label %407

405:                                              ; preds = %399
  %406 = shl i32 %402, 1
  br label %419

407:                                              ; preds = %399
  %408 = add i64 %401, -1
  %409 = lshr i64 %408, 3
  %410 = getelementptr inbounds i8, ptr %350, i64 %409
  %411 = load i8, ptr %410, align 1
  %412 = zext i8 %411 to i32
  %413 = trunc i64 %408 to i32
  %414 = and i32 %413, 7
  %415 = lshr i32 %412, %414
  %416 = and i32 %415, 1
  %417 = shl i32 %402, 1
  %418 = or disjoint i32 %416, %417
  br label %419

419:                                              ; preds = %407, %405
  %420 = phi i64 [ %400, %405 ], [ %408, %407 ]
  %421 = phi i64 [ 0, %405 ], [ %408, %407 ]
  %422 = phi i32 [ %406, %405 ], [ %418, %407 ]
  %423 = add nuw nsw i32 %403, 1
  %424 = icmp eq i32 %423, %345
  br i1 %424, label %425, label %399

425:                                              ; preds = %419, %367
  %426 = phi i32 [ 0, %367 ], [ %396, %419 ]
  %427 = phi i64 [ %371, %367 ], [ %420, %419 ]
  %428 = phi i32 [ 0, %367 ], [ %422, %419 ]
  %429 = zext i32 %426 to i64
  %430 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %13, i64 0, i32 1, i64 %429
  %431 = load i8, ptr %430, align 4
  %432 = getelementptr inbounds i8, ptr %430, i64 1
  %433 = load i8, ptr %432, align 1
  %434 = getelementptr inbounds i8, ptr %430, i64 2
  %435 = load i16, ptr %434, align 2
  store i8 %431, ptr %9, align 16
  %436 = zext i8 %433 to i64
  %437 = icmp ult i64 %427, %436
  br i1 %437, label %438, label %445

438:                                              ; preds = %532, %425
  %439 = phi i64 [ 0, %425 ], [ %494, %532 ]
  %440 = phi i32 [ %428, %425 ], [ %535, %532 ]
  %441 = phi i64 [ 1, %425 ], [ %543, %532 ]
  %442 = trunc i64 %439 to i32
  %443 = add nuw nsw i32 %442, 2
  %444 = and i64 %441, 4294967295
  br label %548

445:                                              ; preds = %425, %532
  %446 = phi i64 [ %543, %532 ], [ 1, %425 ]
  %447 = phi i16 [ %542, %532 ], [ %435, %425 ]
  %448 = phi i8 [ %540, %532 ], [ %433, %425 ]
  %449 = phi i64 [ %533, %532 ], [ %427, %425 ]
  %450 = phi i32 [ %535, %532 ], [ %428, %425 ]
  %451 = phi i64 [ %494, %532 ], [ 0, %425 ]
  %452 = zext i16 %447 to i32
  %453 = zext i8 %448 to i32
  %454 = icmp eq i8 %448, 0
  br i1 %454, label %481, label %455

455:                                              ; preds = %445, %475
  %456 = phi i64 [ %476, %475 ], [ %449, %445 ]
  %457 = phi i64 [ %477, %475 ], [ %449, %445 ]
  %458 = phi i32 [ %478, %475 ], [ 0, %445 ]
  %459 = phi i32 [ %479, %475 ], [ 0, %445 ]
  %460 = icmp eq i64 %457, 0
  br i1 %460, label %461, label %463

461:                                              ; preds = %455
  %462 = shl i32 %458, 1
  br label %475

463:                                              ; preds = %455
  %464 = add i64 %457, -1
  %465 = lshr i64 %464, 3
  %466 = getelementptr inbounds i8, ptr %350, i64 %465
  %467 = load i8, ptr %466, align 1
  %468 = zext i8 %467 to i32
  %469 = trunc i64 %464 to i32
  %470 = and i32 %469, 7
  %471 = lshr i32 %468, %470
  %472 = and i32 %471, 1
  %473 = shl i32 %458, 1
  %474 = or disjoint i32 %472, %473
  br label %475

475:                                              ; preds = %463, %461
  %476 = phi i64 [ %456, %461 ], [ %464, %463 ]
  %477 = phi i64 [ 0, %461 ], [ %464, %463 ]
  %478 = phi i32 [ %462, %461 ], [ %474, %463 ]
  %479 = add nuw nsw i32 %459, 1
  %480 = icmp eq i32 %479, %453
  br i1 %480, label %481, label %455

481:                                              ; preds = %475, %445
  %482 = phi i64 [ %449, %445 ], [ %476, %475 ]
  %483 = phi i32 [ 0, %445 ], [ %478, %475 ]
  %484 = add i32 %483, %452
  %485 = icmp eq i64 %451, 254
  br i1 %485, label %547, label %486

486:                                              ; preds = %481
  %487 = zext i32 %450 to i64
  %488 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %13, i64 0, i32 1, i64 %487
  %489 = load i8, ptr %488, align 4
  %490 = getelementptr inbounds i8, ptr %488, i64 1
  %491 = load i8, ptr %490, align 1
  %492 = getelementptr inbounds i8, ptr %488, i64 2
  %493 = load i16, ptr %492, align 2
  %494 = add nuw nsw i64 %451, 2
  %495 = getelementptr inbounds [256 x i8], ptr %9, i64 0, i64 %446
  store i8 %489, ptr %495, align 1
  %496 = zext i8 %491 to i64
  %497 = icmp ult i64 %482, %496
  br i1 %497, label %498, label %502

498:                                              ; preds = %486
  %499 = trunc i64 %451 to i32
  %500 = add nuw nsw i32 %499, 3
  %501 = and i64 %494, 4294967294
  br label %548

502:                                              ; preds = %486
  %503 = zext i16 %493 to i32
  %504 = zext i8 %491 to i32
  %505 = icmp eq i8 %491, 0
  br i1 %505, label %532, label %506

506:                                              ; preds = %502, %526
  %507 = phi i64 [ %527, %526 ], [ %482, %502 ]
  %508 = phi i64 [ %528, %526 ], [ %482, %502 ]
  %509 = phi i32 [ %529, %526 ], [ 0, %502 ]
  %510 = phi i32 [ %530, %526 ], [ 0, %502 ]
  %511 = icmp eq i64 %508, 0
  br i1 %511, label %512, label %514

512:                                              ; preds = %506
  %513 = shl i32 %509, 1
  br label %526

514:                                              ; preds = %506
  %515 = add i64 %508, -1
  %516 = lshr i64 %515, 3
  %517 = getelementptr inbounds i8, ptr %350, i64 %516
  %518 = load i8, ptr %517, align 1
  %519 = zext i8 %518 to i32
  %520 = trunc i64 %515 to i32
  %521 = and i32 %520, 7
  %522 = lshr i32 %519, %521
  %523 = and i32 %522, 1
  %524 = shl i32 %509, 1
  %525 = or disjoint i32 %523, %524
  br label %526

526:                                              ; preds = %514, %512
  %527 = phi i64 [ %507, %512 ], [ %515, %514 ]
  %528 = phi i64 [ 0, %512 ], [ %515, %514 ]
  %529 = phi i32 [ %513, %512 ], [ %525, %514 ]
  %530 = add nuw nsw i32 %510, 1
  %531 = icmp eq i32 %530, %504
  br i1 %531, label %532, label %506

532:                                              ; preds = %526, %502
  %533 = phi i64 [ %482, %502 ], [ %527, %526 ]
  %534 = phi i32 [ 0, %502 ], [ %529, %526 ]
  %535 = add i32 %534, %503
  %536 = zext i32 %484 to i64
  %537 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %13, i64 0, i32 1, i64 %536
  %538 = load i8, ptr %537, align 4
  %539 = getelementptr inbounds i8, ptr %537, i64 1
  %540 = load i8, ptr %539, align 1
  %541 = getelementptr inbounds i8, ptr %537, i64 2
  %542 = load i16, ptr %541, align 2
  %543 = or disjoint i64 %494, 1
  %544 = getelementptr inbounds [256 x i8], ptr %9, i64 0, i64 %494
  store i8 %538, ptr %544, align 2
  %545 = zext i8 %540 to i64
  %546 = icmp ult i64 %533, %545
  br i1 %546, label %438, label %445

547:                                              ; preds = %344, %348, %352, %481
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %13)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %12)
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %11)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %10)
  br label %561

548:                                              ; preds = %498, %438
  %549 = phi i64 [ %501, %498 ], [ %444, %438 ]
  %550 = phi i32 [ %484, %498 ], [ %440, %438 ]
  %551 = phi i32 [ %500, %498 ], [ %443, %438 ]
  %552 = zext i32 %550 to i64
  %553 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %13, i64 0, i32 1, i64 %552
  %554 = load i8, ptr %553, align 4
  %555 = getelementptr inbounds [256 x i8], ptr %9, i64 0, i64 %549
  store i8 %554, ptr %555, align 1
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %13)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %12)
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %11)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %10)
  br label %556

556:                                              ; preds = %322, %548
  %557 = phi i32 [ %551, %548 ], [ %314, %322 ]
  %558 = phi ptr [ %338, %548 ], [ %318, %322 ]
  %559 = call fastcc i32 @up_comp2_int_huff_build(ptr noundef nonnull %4, ptr noundef nonnull %9, i32 noundef %557)
  %560 = icmp eq i32 %559, 0
  br i1 %560, label %561, label %562

561:                                              ; preds = %312, %336, %556, %343, %547
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %9)
  br label %1212

562:                                              ; preds = %556
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %9)
  br label %565

563:                                              ; preds = %304
  %564 = icmp eq i32 %114, 0
  br i1 %564, label %1212, label %565

565:                                              ; preds = %562, %563
  %566 = phi ptr [ %558, %562 ], [ %281, %563 ]
  br i1 %278, label %567, label %574

567:                                              ; preds = %565
  %568 = ptrtoint ptr %302 to i64
  %569 = ptrtoint ptr %566 to i64
  %570 = sub i64 %568, %569
  %571 = load ptr, ptr %8, align 8
  %572 = call fastcc i32 @up_comp2_int_huff_decode_stream(ptr noundef nonnull %4, ptr noundef %566, i64 noundef %570, ptr noundef %571, i64 noundef %280)
  %573 = icmp eq i32 %572, 0
  br i1 %573, label %1212, label %615

574:                                              ; preds = %565
  %575 = getelementptr inbounds i8, ptr %566, i64 6
  %576 = icmp ugt ptr %575, %302
  br i1 %576, label %1212, label %577

577:                                              ; preds = %574
  %578 = load i16, ptr %566, align 1
  %579 = zext i16 %578 to i64
  %580 = getelementptr inbounds i8, ptr %566, i64 2
  %581 = load i16, ptr %580, align 1
  %582 = zext i16 %581 to i64
  %583 = getelementptr inbounds i8, ptr %566, i64 4
  %584 = load i16, ptr %583, align 1
  %585 = zext i16 %584 to i64
  %586 = getelementptr inbounds i8, ptr %575, i64 %579
  %587 = getelementptr inbounds i8, ptr %586, i64 %582
  %588 = getelementptr inbounds i8, ptr %587, i64 %585
  %589 = icmp ugt ptr %588, %302
  br i1 %589, label %1212, label %590

590:                                              ; preds = %577
  %591 = ptrtoint ptr %302 to i64
  %592 = ptrtoint ptr %588 to i64
  %593 = sub i64 %591, %592
  %594 = add nuw nsw i64 %280, 3
  %595 = lshr i64 %594, 2
  %596 = mul nuw nsw i64 %595, 3
  %597 = icmp ugt i64 %596, %280
  br i1 %597, label %1212, label %598

598:                                              ; preds = %590
  %599 = sub nsw i64 %280, %596
  %600 = load ptr, ptr %8, align 8
  %601 = call fastcc i32 @up_comp2_int_huff_decode_stream(ptr noundef nonnull %4, ptr noundef nonnull %575, i64 noundef %579, ptr noundef %600, i64 noundef %595)
  %602 = icmp eq i32 %601, 0
  br i1 %602, label %1212, label %603

603:                                              ; preds = %598
  %604 = getelementptr inbounds i8, ptr %600, i64 %595
  %605 = call fastcc i32 @up_comp2_int_huff_decode_stream(ptr noundef nonnull %4, ptr noundef nonnull %586, i64 noundef %582, ptr noundef %604, i64 noundef %595)
  %606 = icmp eq i32 %605, 0
  br i1 %606, label %1212, label %607

607:                                              ; preds = %603
  %608 = getelementptr inbounds i8, ptr %604, i64 %595
  %609 = call fastcc i32 @up_comp2_int_huff_decode_stream(ptr noundef nonnull %4, ptr noundef nonnull %587, i64 noundef %585, ptr noundef %608, i64 noundef %595)
  %610 = icmp eq i32 %609, 0
  br i1 %610, label %1212, label %611

611:                                              ; preds = %607
  %612 = getelementptr inbounds i8, ptr %608, i64 %595
  %613 = call fastcc i32 @up_comp2_int_huff_decode_stream(ptr noundef nonnull %4, ptr noundef nonnull %588, i64 noundef %593, ptr noundef %612, i64 noundef %599)
  %614 = icmp eq i32 %613, 0
  br i1 %614, label %1212, label %615

615:                                              ; preds = %611, %567, %295, %298, %289, %291
  %616 = phi ptr [ %287, %291 ], [ %287, %289 ], [ %296, %298 ], [ %296, %295 ], [ %302, %567 ], [ %302, %611 ]
  %617 = phi i32 [ %114, %291 ], [ %114, %289 ], [ %114, %298 ], [ %114, %295 ], [ 1, %567 ], [ 1, %611 ]
  store i64 %280, ptr %20, align 8
  %618 = icmp ult ptr %616, %169
  br i1 %618, label %619, label %1212

619:                                              ; preds = %615
  %620 = getelementptr inbounds i8, ptr %616, i64 1
  %621 = load i8, ptr %616, align 1
  %622 = icmp eq i8 %621, 0
  br i1 %622, label %647, label %623

623:                                              ; preds = %619
  %624 = icmp sgt i8 %621, -1
  br i1 %624, label %625, label %627

625:                                              ; preds = %623
  %626 = zext nneg i8 %621 to i64
  br label %651

627:                                              ; preds = %623
  %628 = icmp eq i8 %621, -1
  br i1 %628, label %631, label %629

629:                                              ; preds = %627
  %630 = icmp ult ptr %620, %169
  br i1 %630, label %638, label %1212

631:                                              ; preds = %627
  %632 = getelementptr inbounds i8, ptr %616, i64 3
  %633 = icmp ugt ptr %632, %169
  br i1 %633, label %1212, label %634

634:                                              ; preds = %631
  %635 = load i16, ptr %620, align 1
  %636 = zext i16 %635 to i64
  %637 = add nuw nsw i64 %636, 32512
  br label %651

638:                                              ; preds = %629
  %639 = zext i8 %621 to i64
  %640 = shl nuw nsw i64 %639, 8
  %641 = add nsw i64 %640, -32768
  %642 = getelementptr inbounds i8, ptr %616, i64 2
  %643 = load i8, ptr %620, align 1
  %644 = zext i8 %643 to i64
  %645 = or disjoint i64 %641, %644
  %646 = icmp eq i64 %645, 0
  br i1 %646, label %647, label %651

647:                                              ; preds = %619, %638
  %648 = load ptr, ptr %8, align 8
  %649 = tail call fastcc i32 @up_comp2_int_db_append(ptr noundef %2, ptr noundef %648, i64 noundef %280)
  %650 = icmp eq i32 %649, 0
  br i1 %650, label %1212, label %1180

651:                                              ; preds = %634, %625, %638
  %652 = phi ptr [ %642, %638 ], [ %632, %634 ], [ %620, %625 ]
  %653 = phi i64 [ %645, %638 ], [ %637, %634 ], [ %626, %625 ]
  %654 = icmp ult ptr %652, %169
  br i1 %654, label %655, label %1212

655:                                              ; preds = %651
  %656 = getelementptr inbounds i8, ptr %652, i64 1
  %657 = load i8, ptr %652, align 1
  %658 = zext i8 %657 to i32
  %659 = lshr i32 %658, 6
  %660 = lshr i32 %658, 4
  %661 = and i32 %660, 3
  %662 = lshr i32 %658, 2
  %663 = and i32 %662, 3
  %664 = and i32 %658, 3
  %665 = icmp eq i32 %664, 0
  br i1 %665, label %666, label %1212

666:                                              ; preds = %655
  call void @llvm.lifetime.start.p0(i64 128, ptr nonnull %14)
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %15)
  store i32 0, ptr %15, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %16)
  store i64 0, ptr %16, align 8
  %667 = icmp ult i8 %657, 64
  br i1 %667, label %668, label %671

668:                                              ; preds = %666
  %669 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %5, ptr noundef nonnull @up_comp2_zstd_ll_norm, i32 noundef 35, i32 noundef 6)
  %670 = icmp eq i32 %669, 0
  br i1 %670, label %1178, label %692

671:                                              ; preds = %666
  switch i32 %659, label %690 [
    i32 1, label %672
    i32 2, label %677
  ]

672:                                              ; preds = %671
  %673 = icmp ult ptr %656, %169
  br i1 %673, label %674, label %1178

674:                                              ; preds = %672
  %675 = getelementptr inbounds i8, ptr %652, i64 2
  %676 = load i8, ptr %656, align 1
  store i32 0, ptr %5, align 4
  store i8 %676, ptr %21, align 4
  store i8 0, ptr %22, align 1
  store i16 0, ptr %23, align 2
  br label %692

677:                                              ; preds = %671
  %678 = ptrtoint ptr %169 to i64
  %679 = ptrtoint ptr %656 to i64
  %680 = sub i64 %678, %679
  %681 = call fastcc i32 @up_comp2_int_fse_read_norm(ptr noundef nonnull %656, i64 noundef %680, ptr noundef nonnull %14, i32 noundef 35, i32 noundef 9, ptr noundef nonnull %15, ptr noundef nonnull %16)
  %682 = icmp eq i32 %681, 0
  br i1 %682, label %1178, label %683

683:                                              ; preds = %677
  %684 = load i32, ptr %15, align 4
  %685 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %5, ptr noundef nonnull %14, i32 noundef 35, i32 noundef %684)
  %686 = icmp eq i32 %685, 0
  br i1 %686, label %1178, label %687

687:                                              ; preds = %683
  %688 = load i64, ptr %16, align 8
  %689 = getelementptr inbounds i8, ptr %656, i64 %688
  br label %692

690:                                              ; preds = %671
  %691 = icmp eq i32 %115, 0
  br i1 %691, label %1178, label %692

692:                                              ; preds = %674, %690, %687, %668
  %693 = phi ptr [ %656, %668 ], [ %675, %674 ], [ %689, %687 ], [ %656, %690 ]
  switch i32 %661, label %715 [
    i32 0, label %694
    i32 1, label %697
    i32 2, label %702
  ]

694:                                              ; preds = %692
  %695 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %6, ptr noundef nonnull @up_comp2_zstd_of_norm, i32 noundef 28, i32 noundef 5)
  %696 = icmp eq i32 %695, 0
  br i1 %696, label %1178, label %717

697:                                              ; preds = %692
  %698 = icmp ult ptr %693, %169
  br i1 %698, label %699, label %1178

699:                                              ; preds = %697
  %700 = getelementptr inbounds i8, ptr %693, i64 1
  %701 = load i8, ptr %693, align 1
  store i32 0, ptr %6, align 4
  store i8 %701, ptr %24, align 4
  store i8 0, ptr %25, align 1
  store i16 0, ptr %26, align 2
  br label %717

702:                                              ; preds = %692
  %703 = ptrtoint ptr %169 to i64
  %704 = ptrtoint ptr %693 to i64
  %705 = sub i64 %703, %704
  %706 = call fastcc i32 @up_comp2_int_fse_read_norm(ptr noundef nonnull %693, i64 noundef %705, ptr noundef nonnull %14, i32 noundef 31, i32 noundef 8, ptr noundef nonnull %15, ptr noundef nonnull %16)
  %707 = icmp eq i32 %706, 0
  br i1 %707, label %1178, label %708

708:                                              ; preds = %702
  %709 = load i32, ptr %15, align 4
  %710 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %6, ptr noundef nonnull %14, i32 noundef 31, i32 noundef %709)
  %711 = icmp eq i32 %710, 0
  br i1 %711, label %1178, label %712

712:                                              ; preds = %708
  %713 = load i64, ptr %16, align 8
  %714 = getelementptr inbounds i8, ptr %693, i64 %713
  br label %717

715:                                              ; preds = %692
  %716 = icmp eq i32 %115, 0
  br i1 %716, label %1178, label %717

717:                                              ; preds = %699, %715, %712, %694
  %718 = phi ptr [ %693, %694 ], [ %700, %699 ], [ %714, %712 ], [ %693, %715 ]
  switch i32 %663, label %740 [
    i32 0, label %719
    i32 1, label %722
    i32 2, label %727
  ]

719:                                              ; preds = %717
  %720 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %7, ptr noundef nonnull @up_comp2_zstd_ml_norm, i32 noundef 52, i32 noundef 6)
  %721 = icmp eq i32 %720, 0
  br i1 %721, label %1178, label %742

722:                                              ; preds = %717
  %723 = icmp ult ptr %718, %169
  br i1 %723, label %724, label %1178

724:                                              ; preds = %722
  %725 = getelementptr inbounds i8, ptr %718, i64 1
  %726 = load i8, ptr %718, align 1
  store i32 0, ptr %7, align 4
  store i8 %726, ptr %27, align 4
  store i8 0, ptr %28, align 1
  store i16 0, ptr %29, align 2
  br label %742

727:                                              ; preds = %717
  %728 = ptrtoint ptr %169 to i64
  %729 = ptrtoint ptr %718 to i64
  %730 = sub i64 %728, %729
  %731 = call fastcc i32 @up_comp2_int_fse_read_norm(ptr noundef %718, i64 noundef %730, ptr noundef nonnull %14, i32 noundef 52, i32 noundef 9, ptr noundef nonnull %15, ptr noundef nonnull %16)
  %732 = icmp eq i32 %731, 0
  br i1 %732, label %1178, label %733

733:                                              ; preds = %727
  %734 = load i32, ptr %15, align 4
  %735 = call fastcc i32 @up_comp2_int_fse_build(ptr noundef nonnull %7, ptr noundef nonnull %14, i32 noundef 52, i32 noundef %734)
  %736 = icmp eq i32 %735, 0
  br i1 %736, label %1178, label %737

737:                                              ; preds = %733
  %738 = load i64, ptr %16, align 8
  %739 = getelementptr inbounds i8, ptr %718, i64 %738
  br label %742

740:                                              ; preds = %717
  %741 = icmp eq i32 %115, 0
  br i1 %741, label %1178, label %742

742:                                              ; preds = %724, %740, %737, %719
  %743 = phi ptr [ %718, %719 ], [ %725, %724 ], [ %739, %737 ], [ %718, %740 ]
  %744 = icmp eq ptr %169, %743
  br i1 %744, label %1178, label %745

745:                                              ; preds = %742
  %746 = ptrtoint ptr %743 to i64
  %747 = ptrtoint ptr %169 to i64
  %748 = xor i64 %746, -1
  %749 = add i64 %748, %747
  %750 = getelementptr inbounds i8, ptr %743, i64 %749
  %751 = load i8, ptr %750, align 1
  %752 = zext i8 %751 to i32
  %753 = icmp eq i8 %751, 0
  br i1 %753, label %1178, label %754

754:                                              ; preds = %745, %759
  %755 = phi i32 [ %760, %759 ], [ 7, %745 ]
  %756 = shl nuw i32 1, %755
  %757 = and i32 %756, %752
  %758 = icmp eq i32 %757, 0
  br i1 %758, label %759, label %762

759:                                              ; preds = %754
  %760 = add nsw i32 %755, -1
  %761 = icmp ugt i32 %755, 1
  br i1 %761, label %754, label %762

762:                                              ; preds = %759, %754
  %763 = phi i32 [ 0, %759 ], [ %755, %754 ]
  %764 = shl i64 %749, 3
  %765 = sext i32 %763 to i64
  %766 = add i64 %764, %765
  %767 = load i32, ptr %5, align 4
  %768 = icmp sgt i32 %767, 0
  br i1 %768, label %769, label %795

769:                                              ; preds = %762, %789
  %770 = phi i64 [ %790, %789 ], [ %766, %762 ]
  %771 = phi i64 [ %791, %789 ], [ %766, %762 ]
  %772 = phi i32 [ %792, %789 ], [ 0, %762 ]
  %773 = phi i32 [ %793, %789 ], [ 0, %762 ]
  %774 = icmp eq i64 %771, 0
  br i1 %774, label %775, label %777

775:                                              ; preds = %769
  %776 = shl i32 %772, 1
  br label %789

777:                                              ; preds = %769
  %778 = add i64 %771, -1
  %779 = lshr i64 %778, 3
  %780 = getelementptr inbounds i8, ptr %743, i64 %779
  %781 = load i8, ptr %780, align 1
  %782 = zext i8 %781 to i32
  %783 = trunc i64 %778 to i32
  %784 = and i32 %783, 7
  %785 = lshr i32 %782, %784
  %786 = and i32 %785, 1
  %787 = shl i32 %772, 1
  %788 = or disjoint i32 %786, %787
  br label %789

789:                                              ; preds = %777, %775
  %790 = phi i64 [ %770, %775 ], [ %778, %777 ]
  %791 = phi i64 [ 0, %775 ], [ %778, %777 ]
  %792 = phi i32 [ %776, %775 ], [ %788, %777 ]
  %793 = add nuw nsw i32 %773, 1
  %794 = icmp eq i32 %793, %767
  br i1 %794, label %795, label %769

795:                                              ; preds = %789, %762
  %796 = phi i64 [ %766, %762 ], [ %790, %789 ]
  %797 = phi i32 [ 0, %762 ], [ %792, %789 ]
  %798 = load i32, ptr %6, align 4
  %799 = icmp sgt i32 %798, 0
  br i1 %799, label %800, label %826

800:                                              ; preds = %795, %820
  %801 = phi i64 [ %821, %820 ], [ %796, %795 ]
  %802 = phi i64 [ %822, %820 ], [ %796, %795 ]
  %803 = phi i32 [ %823, %820 ], [ 0, %795 ]
  %804 = phi i32 [ %824, %820 ], [ 0, %795 ]
  %805 = icmp eq i64 %802, 0
  br i1 %805, label %806, label %808

806:                                              ; preds = %800
  %807 = shl i32 %803, 1
  br label %820

808:                                              ; preds = %800
  %809 = add i64 %802, -1
  %810 = lshr i64 %809, 3
  %811 = getelementptr inbounds i8, ptr %743, i64 %810
  %812 = load i8, ptr %811, align 1
  %813 = zext i8 %812 to i32
  %814 = trunc i64 %809 to i32
  %815 = and i32 %814, 7
  %816 = lshr i32 %813, %815
  %817 = and i32 %816, 1
  %818 = shl i32 %803, 1
  %819 = or disjoint i32 %817, %818
  br label %820

820:                                              ; preds = %808, %806
  %821 = phi i64 [ %801, %806 ], [ %809, %808 ]
  %822 = phi i64 [ 0, %806 ], [ %809, %808 ]
  %823 = phi i32 [ %807, %806 ], [ %819, %808 ]
  %824 = add nuw nsw i32 %804, 1
  %825 = icmp eq i32 %824, %798
  br i1 %825, label %826, label %800

826:                                              ; preds = %820, %795
  %827 = phi i64 [ %796, %795 ], [ %821, %820 ]
  %828 = phi i32 [ 0, %795 ], [ %823, %820 ]
  %829 = load i32, ptr %7, align 4
  %830 = icmp sgt i32 %829, 0
  br i1 %830, label %831, label %857

831:                                              ; preds = %826, %851
  %832 = phi i64 [ %852, %851 ], [ %827, %826 ]
  %833 = phi i64 [ %853, %851 ], [ %827, %826 ]
  %834 = phi i32 [ %854, %851 ], [ 0, %826 ]
  %835 = phi i32 [ %855, %851 ], [ 0, %826 ]
  %836 = icmp eq i64 %833, 0
  br i1 %836, label %837, label %839

837:                                              ; preds = %831
  %838 = shl i32 %834, 1
  br label %851

839:                                              ; preds = %831
  %840 = add i64 %833, -1
  %841 = lshr i64 %840, 3
  %842 = getelementptr inbounds i8, ptr %743, i64 %841
  %843 = load i8, ptr %842, align 1
  %844 = zext i8 %843 to i32
  %845 = trunc i64 %840 to i32
  %846 = and i32 %845, 7
  %847 = lshr i32 %844, %846
  %848 = and i32 %847, 1
  %849 = shl i32 %834, 1
  %850 = or disjoint i32 %848, %849
  br label %851

851:                                              ; preds = %839, %837
  %852 = phi i64 [ %832, %837 ], [ %840, %839 ]
  %853 = phi i64 [ 0, %837 ], [ %840, %839 ]
  %854 = phi i32 [ %838, %837 ], [ %850, %839 ]
  %855 = add nuw nsw i32 %835, 1
  %856 = icmp eq i32 %855, %829
  br i1 %856, label %857, label %831

857:                                              ; preds = %851, %826
  %858 = phi i64 [ %827, %826 ], [ %852, %851 ]
  %859 = phi i32 [ 0, %826 ], [ %854, %851 ]
  %860 = icmp eq i64 %653, 0
  br i1 %860, label %1166, label %861

861:                                              ; preds = %857
  %862 = load ptr, ptr %8, align 8
  br label %863

863:                                              ; preds = %861, %1164
  %864 = phi i32 [ %116, %861 ], [ %1129, %1164 ]
  %865 = phi i32 [ %117, %861 ], [ %1128, %1164 ]
  %866 = phi i32 [ %118, %861 ], [ %1127, %1164 ]
  %867 = phi i64 [ 0, %861 ], [ %1007, %1164 ]
  %868 = phi i64 [ 0, %861 ], [ %1131, %1164 ]
  %869 = phi i32 [ %859, %861 ], [ %1113, %1164 ]
  %870 = phi i32 [ %828, %861 ], [ %1112, %1164 ]
  %871 = phi i32 [ %797, %861 ], [ %1111, %1164 ]
  %872 = phi i64 [ %858, %861 ], [ %1110, %1164 ]
  %873 = zext i32 %870 to i64
  %874 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %6, i64 0, i32 1, i64 %873
  %875 = load i8, ptr %874, align 4
  %876 = getelementptr inbounds i8, ptr %874, i64 1
  %877 = load i8, ptr %876, align 1
  %878 = getelementptr inbounds i8, ptr %874, i64 2
  %879 = load i16, ptr %878, align 2
  %880 = zext i32 %869 to i64
  %881 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %7, i64 0, i32 1, i64 %880
  %882 = load i8, ptr %881, align 4
  %883 = getelementptr inbounds i8, ptr %881, i64 1
  %884 = load i8, ptr %883, align 1
  %885 = getelementptr inbounds i8, ptr %881, i64 2
  %886 = load i16, ptr %885, align 2
  %887 = zext i32 %871 to i64
  %888 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %5, i64 0, i32 1, i64 %887
  %889 = load i8, ptr %888, align 4
  %890 = getelementptr inbounds i8, ptr %888, i64 1
  %891 = load i8, ptr %890, align 1
  %892 = getelementptr inbounds i8, ptr %888, i64 2
  %893 = load i16, ptr %892, align 2
  %894 = icmp ugt i8 %889, 35
  %895 = icmp ugt i8 %882, 52
  %896 = select i1 %894, i1 true, i1 %895
  %897 = icmp ugt i8 %875, 31
  %898 = select i1 %896, i1 true, i1 %897
  br i1 %898, label %1178, label %899

899:                                              ; preds = %863
  %900 = zext nneg i8 %875 to i32
  %901 = shl nuw i32 1, %900
  %902 = icmp eq i8 %875, 0
  br i1 %902, label %929, label %903

903:                                              ; preds = %899, %923
  %904 = phi i64 [ %924, %923 ], [ %872, %899 ]
  %905 = phi i64 [ %925, %923 ], [ %872, %899 ]
  %906 = phi i32 [ %926, %923 ], [ 0, %899 ]
  %907 = phi i32 [ %927, %923 ], [ 0, %899 ]
  %908 = icmp eq i64 %905, 0
  br i1 %908, label %909, label %911

909:                                              ; preds = %903
  %910 = shl i32 %906, 1
  br label %923

911:                                              ; preds = %903
  %912 = add i64 %905, -1
  %913 = lshr i64 %912, 3
  %914 = getelementptr inbounds i8, ptr %743, i64 %913
  %915 = load i8, ptr %914, align 1
  %916 = zext i8 %915 to i32
  %917 = trunc i64 %912 to i32
  %918 = and i32 %917, 7
  %919 = lshr i32 %916, %918
  %920 = and i32 %919, 1
  %921 = shl i32 %906, 1
  %922 = or disjoint i32 %920, %921
  br label %923

923:                                              ; preds = %911, %909
  %924 = phi i64 [ %904, %909 ], [ %912, %911 ]
  %925 = phi i64 [ 0, %909 ], [ %912, %911 ]
  %926 = phi i32 [ %910, %909 ], [ %922, %911 ]
  %927 = add nuw nsw i32 %907, 1
  %928 = icmp eq i32 %927, %900
  br i1 %928, label %929, label %903

929:                                              ; preds = %923, %899
  %930 = phi i64 [ %872, %899 ], [ %924, %923 ]
  %931 = phi i32 [ 0, %899 ], [ %926, %923 ]
  %932 = add i32 %931, %901
  %933 = zext i8 %882 to i64
  %934 = getelementptr inbounds [53 x i32], ptr @up_comp2_zstd_ml_base, i64 0, i64 %933
  %935 = load i32, ptr %934, align 4
  %936 = getelementptr inbounds [53 x i8], ptr @up_comp2_zstd_ml_bits, i64 0, i64 %933
  %937 = load i8, ptr %936, align 1
  %938 = zext i8 %937 to i32
  %939 = icmp ult i8 %882, 32
  br i1 %939, label %966, label %940

940:                                              ; preds = %929, %960
  %941 = phi i64 [ %961, %960 ], [ %930, %929 ]
  %942 = phi i64 [ %962, %960 ], [ %930, %929 ]
  %943 = phi i32 [ %963, %960 ], [ 0, %929 ]
  %944 = phi i32 [ %964, %960 ], [ 0, %929 ]
  %945 = icmp eq i64 %942, 0
  br i1 %945, label %946, label %948

946:                                              ; preds = %940
  %947 = shl i32 %943, 1
  br label %960

948:                                              ; preds = %940
  %949 = add i64 %942, -1
  %950 = lshr i64 %949, 3
  %951 = getelementptr inbounds i8, ptr %743, i64 %950
  %952 = load i8, ptr %951, align 1
  %953 = zext i8 %952 to i32
  %954 = trunc i64 %949 to i32
  %955 = and i32 %954, 7
  %956 = lshr i32 %953, %955
  %957 = and i32 %956, 1
  %958 = shl i32 %943, 1
  %959 = or disjoint i32 %957, %958
  br label %960

960:                                              ; preds = %948, %946
  %961 = phi i64 [ %941, %946 ], [ %949, %948 ]
  %962 = phi i64 [ 0, %946 ], [ %949, %948 ]
  %963 = phi i32 [ %947, %946 ], [ %959, %948 ]
  %964 = add nuw nsw i32 %944, 1
  %965 = icmp eq i32 %964, %938
  br i1 %965, label %966, label %940

966:                                              ; preds = %960, %929
  %967 = phi i64 [ %930, %929 ], [ %961, %960 ]
  %968 = phi i32 [ 0, %929 ], [ %963, %960 ]
  %969 = add i32 %968, %935
  %970 = zext i8 %889 to i64
  %971 = getelementptr inbounds [36 x i32], ptr @up_comp2_zstd_ll_base, i64 0, i64 %970
  %972 = load i32, ptr %971, align 4
  %973 = getelementptr inbounds [36 x i8], ptr @up_comp2_zstd_ll_bits, i64 0, i64 %970
  %974 = load i8, ptr %973, align 1
  %975 = zext i8 %974 to i32
  %976 = icmp ult i8 %889, 16
  br i1 %976, label %1003, label %977

977:                                              ; preds = %966, %997
  %978 = phi i64 [ %998, %997 ], [ %967, %966 ]
  %979 = phi i64 [ %999, %997 ], [ %967, %966 ]
  %980 = phi i32 [ %1000, %997 ], [ 0, %966 ]
  %981 = phi i32 [ %1001, %997 ], [ 0, %966 ]
  %982 = icmp eq i64 %979, 0
  br i1 %982, label %983, label %985

983:                                              ; preds = %977
  %984 = shl i32 %980, 1
  br label %997

985:                                              ; preds = %977
  %986 = add i64 %979, -1
  %987 = lshr i64 %986, 3
  %988 = getelementptr inbounds i8, ptr %743, i64 %987
  %989 = load i8, ptr %988, align 1
  %990 = zext i8 %989 to i32
  %991 = trunc i64 %986 to i32
  %992 = and i32 %991, 7
  %993 = lshr i32 %990, %992
  %994 = and i32 %993, 1
  %995 = shl i32 %980, 1
  %996 = or disjoint i32 %994, %995
  br label %997

997:                                              ; preds = %985, %983
  %998 = phi i64 [ %978, %983 ], [ %986, %985 ]
  %999 = phi i64 [ 0, %983 ], [ %986, %985 ]
  %1000 = phi i32 [ %984, %983 ], [ %996, %985 ]
  %1001 = add nuw nsw i32 %981, 1
  %1002 = icmp eq i32 %1001, %975
  br i1 %1002, label %1003, label %977

1003:                                             ; preds = %997, %966
  %1004 = phi i64 [ %967, %966 ], [ %998, %997 ]
  %1005 = phi i32 [ 0, %966 ], [ %1000, %997 ]
  %1006 = add i32 %1005, %972
  %1007 = add nuw i64 %867, 1
  %1008 = icmp ult i64 %1007, %653
  br i1 %1008, label %1009, label %1109

1009:                                             ; preds = %1003
  %1010 = zext i16 %893 to i32
  %1011 = zext i8 %891 to i32
  %1012 = icmp eq i8 %891, 0
  br i1 %1012, label %1039, label %1013

1013:                                             ; preds = %1009, %1033
  %1014 = phi i64 [ %1034, %1033 ], [ %1004, %1009 ]
  %1015 = phi i64 [ %1035, %1033 ], [ %1004, %1009 ]
  %1016 = phi i32 [ %1036, %1033 ], [ 0, %1009 ]
  %1017 = phi i32 [ %1037, %1033 ], [ 0, %1009 ]
  %1018 = icmp eq i64 %1015, 0
  br i1 %1018, label %1019, label %1021

1019:                                             ; preds = %1013
  %1020 = shl i32 %1016, 1
  br label %1033

1021:                                             ; preds = %1013
  %1022 = add i64 %1015, -1
  %1023 = lshr i64 %1022, 3
  %1024 = getelementptr inbounds i8, ptr %743, i64 %1023
  %1025 = load i8, ptr %1024, align 1
  %1026 = zext i8 %1025 to i32
  %1027 = trunc i64 %1022 to i32
  %1028 = and i32 %1027, 7
  %1029 = lshr i32 %1026, %1028
  %1030 = and i32 %1029, 1
  %1031 = shl i32 %1016, 1
  %1032 = or disjoint i32 %1030, %1031
  br label %1033

1033:                                             ; preds = %1021, %1019
  %1034 = phi i64 [ %1014, %1019 ], [ %1022, %1021 ]
  %1035 = phi i64 [ 0, %1019 ], [ %1022, %1021 ]
  %1036 = phi i32 [ %1020, %1019 ], [ %1032, %1021 ]
  %1037 = add nuw nsw i32 %1017, 1
  %1038 = icmp eq i32 %1037, %1011
  br i1 %1038, label %1039, label %1013

1039:                                             ; preds = %1033, %1009
  %1040 = phi i64 [ %1004, %1009 ], [ %1034, %1033 ]
  %1041 = phi i32 [ 0, %1009 ], [ %1036, %1033 ]
  %1042 = add i32 %1041, %1010
  %1043 = zext i16 %886 to i32
  %1044 = zext i8 %884 to i32
  %1045 = icmp eq i8 %884, 0
  br i1 %1045, label %1072, label %1046

1046:                                             ; preds = %1039, %1066
  %1047 = phi i64 [ %1067, %1066 ], [ %1040, %1039 ]
  %1048 = phi i64 [ %1068, %1066 ], [ %1040, %1039 ]
  %1049 = phi i32 [ %1069, %1066 ], [ 0, %1039 ]
  %1050 = phi i32 [ %1070, %1066 ], [ 0, %1039 ]
  %1051 = icmp eq i64 %1048, 0
  br i1 %1051, label %1052, label %1054

1052:                                             ; preds = %1046
  %1053 = shl i32 %1049, 1
  br label %1066

1054:                                             ; preds = %1046
  %1055 = add i64 %1048, -1
  %1056 = lshr i64 %1055, 3
  %1057 = getelementptr inbounds i8, ptr %743, i64 %1056
  %1058 = load i8, ptr %1057, align 1
  %1059 = zext i8 %1058 to i32
  %1060 = trunc i64 %1055 to i32
  %1061 = and i32 %1060, 7
  %1062 = lshr i32 %1059, %1061
  %1063 = and i32 %1062, 1
  %1064 = shl i32 %1049, 1
  %1065 = or disjoint i32 %1063, %1064
  br label %1066

1066:                                             ; preds = %1054, %1052
  %1067 = phi i64 [ %1047, %1052 ], [ %1055, %1054 ]
  %1068 = phi i64 [ 0, %1052 ], [ %1055, %1054 ]
  %1069 = phi i32 [ %1053, %1052 ], [ %1065, %1054 ]
  %1070 = add nuw nsw i32 %1050, 1
  %1071 = icmp eq i32 %1070, %1044
  br i1 %1071, label %1072, label %1046

1072:                                             ; preds = %1066, %1039
  %1073 = phi i64 [ %1040, %1039 ], [ %1067, %1066 ]
  %1074 = phi i32 [ 0, %1039 ], [ %1069, %1066 ]
  %1075 = add i32 %1074, %1043
  %1076 = zext i16 %879 to i32
  %1077 = zext i8 %877 to i32
  %1078 = icmp eq i8 %877, 0
  br i1 %1078, label %1105, label %1079

1079:                                             ; preds = %1072, %1099
  %1080 = phi i64 [ %1100, %1099 ], [ %1073, %1072 ]
  %1081 = phi i64 [ %1101, %1099 ], [ %1073, %1072 ]
  %1082 = phi i32 [ %1102, %1099 ], [ 0, %1072 ]
  %1083 = phi i32 [ %1103, %1099 ], [ 0, %1072 ]
  %1084 = icmp eq i64 %1081, 0
  br i1 %1084, label %1085, label %1087

1085:                                             ; preds = %1079
  %1086 = shl i32 %1082, 1
  br label %1099

1087:                                             ; preds = %1079
  %1088 = add i64 %1081, -1
  %1089 = lshr i64 %1088, 3
  %1090 = getelementptr inbounds i8, ptr %743, i64 %1089
  %1091 = load i8, ptr %1090, align 1
  %1092 = zext i8 %1091 to i32
  %1093 = trunc i64 %1088 to i32
  %1094 = and i32 %1093, 7
  %1095 = lshr i32 %1092, %1094
  %1096 = and i32 %1095, 1
  %1097 = shl i32 %1082, 1
  %1098 = or disjoint i32 %1096, %1097
  br label %1099

1099:                                             ; preds = %1087, %1085
  %1100 = phi i64 [ %1080, %1085 ], [ %1088, %1087 ]
  %1101 = phi i64 [ 0, %1085 ], [ %1088, %1087 ]
  %1102 = phi i32 [ %1086, %1085 ], [ %1098, %1087 ]
  %1103 = add nuw nsw i32 %1083, 1
  %1104 = icmp eq i32 %1103, %1077
  br i1 %1104, label %1105, label %1079

1105:                                             ; preds = %1099, %1072
  %1106 = phi i64 [ %1073, %1072 ], [ %1100, %1099 ]
  %1107 = phi i32 [ 0, %1072 ], [ %1102, %1099 ]
  %1108 = add i32 %1107, %1076
  br label %1109

1109:                                             ; preds = %1105, %1003
  %1110 = phi i64 [ %1106, %1105 ], [ %1004, %1003 ]
  %1111 = phi i32 [ %1042, %1105 ], [ %871, %1003 ]
  %1112 = phi i32 [ %1108, %1105 ], [ %870, %1003 ]
  %1113 = phi i32 [ %1075, %1105 ], [ %869, %1003 ]
  %1114 = icmp ugt i32 %932, 3
  br i1 %1114, label %1115, label %1117

1115:                                             ; preds = %1109
  %1116 = add i32 %932, -3
  br label %1126

1117:                                             ; preds = %1109
  %1118 = icmp ne i32 %1006, 0
  %1119 = sext i1 %1118 to i32
  %1120 = add nsw i32 %932, %1119
  switch i32 %1120, label %1123 [
    i32 0, label %1126
    i32 1, label %1121
    i32 2, label %1122
  ]

1121:                                             ; preds = %1117
  br label %1126

1122:                                             ; preds = %1117
  br label %1126

1123:                                             ; preds = %1117
  %1124 = add i32 %866, -1
  %1125 = icmp eq i32 %1124, 0
  br i1 %1125, label %1178, label %1126

1126:                                             ; preds = %1123, %1122, %1121, %1117, %1115
  %1127 = phi i32 [ %1116, %1115 ], [ %866, %1117 ], [ %864, %1122 ], [ %865, %1121 ], [ %1124, %1123 ]
  %1128 = phi i32 [ %866, %1115 ], [ %865, %1117 ], [ %866, %1122 ], [ %866, %1121 ], [ %866, %1123 ]
  %1129 = phi i32 [ %865, %1115 ], [ %864, %1117 ], [ %865, %1122 ], [ %864, %1121 ], [ %865, %1123 ]
  %1130 = zext i32 %1006 to i64
  %1131 = add i64 %868, %1130
  %1132 = icmp ugt i64 %1131, %280
  br i1 %1132, label %1178, label %1133

1133:                                             ; preds = %1126
  %1134 = getelementptr inbounds i8, ptr %862, i64 %868
  %1135 = tail call fastcc i32 @up_comp2_int_db_append(ptr noundef %2, ptr noundef %1134, i64 noundef %1130)
  %1136 = icmp eq i32 %1135, 0
  %1137 = icmp eq i32 %1127, 0
  %1138 = select i1 %1136, i1 true, i1 %1137
  br i1 %1138, label %1178, label %1139

1139:                                             ; preds = %1133
  %1140 = load i64, ptr %19, align 8
  %1141 = sub i64 %1140, %111
  %1142 = zext i32 %1127 to i64
  %1143 = icmp ult i64 %1141, %1142
  br i1 %1143, label %1178, label %1144

1144:                                             ; preds = %1139
  %1145 = zext i32 %969 to i64
  %1146 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef %1145)
  %1147 = icmp eq i32 %1146, 0
  br i1 %1147, label %1178, label %1148

1148:                                             ; preds = %1144
  %1149 = icmp eq i32 %969, 0
  br i1 %1149, label %1164, label %1150

1150:                                             ; preds = %1148
  %1151 = load i64, ptr %19, align 8
  br label %1152

1152:                                             ; preds = %1150, %1152
  %1153 = phi i64 [ %1161, %1152 ], [ %1151, %1150 ]
  %1154 = phi i32 [ %1162, %1152 ], [ 0, %1150 ]
  %1155 = load ptr, ptr %2, align 8
  %1156 = sub i64 %1153, %1142
  %1157 = getelementptr inbounds i8, ptr %1155, i64 %1156
  %1158 = load i8, ptr %1157, align 1
  %1159 = getelementptr inbounds i8, ptr %1155, i64 %1153
  store i8 %1158, ptr %1159, align 1
  %1160 = load i64, ptr %19, align 8
  %1161 = add i64 %1160, 1
  store i64 %1161, ptr %19, align 8
  %1162 = add nuw i32 %1154, 1
  %1163 = icmp eq i32 %1162, %969
  br i1 %1163, label %1164, label %1152

1164:                                             ; preds = %1152, %1148
  %1165 = icmp eq i64 %1007, %653
  br i1 %1165, label %1166, label %863

1166:                                             ; preds = %1164, %857
  %1167 = phi i64 [ 0, %857 ], [ %1131, %1164 ]
  %1168 = phi i32 [ %118, %857 ], [ %1127, %1164 ]
  %1169 = phi i32 [ %117, %857 ], [ %1128, %1164 ]
  %1170 = phi i32 [ %116, %857 ], [ %1129, %1164 ]
  %1171 = icmp ult i64 %1167, %280
  br i1 %1171, label %1172, label %1179

1172:                                             ; preds = %1166
  %1173 = load ptr, ptr %8, align 8
  %1174 = getelementptr inbounds i8, ptr %1173, i64 %1167
  %1175 = sub i64 %280, %1167
  %1176 = tail call fastcc i32 @up_comp2_int_db_append(ptr noundef %2, ptr noundef %1174, i64 noundef %1175)
  %1177 = icmp eq i32 %1176, 0
  br i1 %1177, label %1178, label %1179

1178:                                             ; preds = %668, %672, %677, %683, %690, %694, %697, %702, %708, %715, %719, %722, %727, %733, %740, %1172, %742, %745, %863, %1126, %1133, %1139, %1144, %1123
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %16)
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %15)
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %14)
  br label %1212

1179:                                             ; preds = %1166, %1172
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %16)
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %15)
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %14)
  br label %1180

1180:                                             ; preds = %647, %138, %144, %157, %1179
  %1181 = phi i32 [ %1168, %1179 ], [ %118, %157 ], [ %118, %144 ], [ %118, %138 ], [ %118, %647 ]
  %1182 = phi i32 [ %1169, %1179 ], [ %117, %157 ], [ %117, %144 ], [ %117, %138 ], [ %117, %647 ]
  %1183 = phi i32 [ %1170, %1179 ], [ %116, %157 ], [ %116, %144 ], [ %116, %138 ], [ %116, %647 ]
  %1184 = phi i32 [ 1, %1179 ], [ %115, %157 ], [ %115, %144 ], [ %115, %138 ], [ %115, %647 ]
  %1185 = phi i32 [ %617, %1179 ], [ %114, %157 ], [ %114, %144 ], [ %114, %138 ], [ %617, %647 ]
  %1186 = phi i64 [ %165, %1179 ], [ %158, %157 ], [ %136, %144 ], [ %136, %138 ], [ %165, %647 ]
  %1187 = icmp eq i32 %130, 0
  br i1 %1187, label %112, label %1188

1188:                                             ; preds = %1180
  %1189 = load i64, ptr %19, align 8
  %1190 = sub i64 %1189, %111
  %1191 = icmp eq i64 %1190, %110
  %1192 = select i1 %109, i1 true, i1 %1191
  br i1 %1192, label %1193, label %1212

1193:                                             ; preds = %1188
  %1194 = and i32 %56, 4
  %1195 = icmp eq i32 %1194, 0
  br i1 %1195, label %1207, label %1196

1196:                                             ; preds = %1193
  %1197 = add i64 %1186, 4
  %1198 = icmp ugt i64 %1197, %1
  br i1 %1198, label %1212, label %1199

1199:                                             ; preds = %1196
  %1200 = getelementptr inbounds i8, ptr %0, i64 %1186
  %1201 = load i32, ptr %1200, align 1
  %1202 = load ptr, ptr %2, align 8
  %1203 = getelementptr inbounds i8, ptr %1202, i64 %111
  %1204 = tail call fastcc i64 @up_comp2_int_xxh64(ptr noundef %1203, i64 noundef %1190)
  %1205 = trunc i64 %1204 to i32
  %1206 = icmp eq i32 %1201, %1205
  br i1 %1206, label %1207, label %1212

1207:                                             ; preds = %1199, %42, %1193
  %1208 = phi i64 [ %1186, %1193 ], [ %46, %42 ], [ %1197, %1199 ]
  %1209 = icmp ult i64 %1208, %1
  br i1 %1209, label %30, label %1210

1210:                                             ; preds = %1207
  %1211 = load ptr, ptr %8, align 8
  br label %1214

1212:                                             ; preds = %42, %1196, %1188, %87, %68, %64, %52, %48, %39, %30, %1199, %655, %651, %631, %629, %615, %301, %293, %286, %277, %263, %253, %234, %215, %198, %187, %167, %306, %563, %567, %574, %577, %590, %598, %603, %607, %611, %647, %152, %141, %121, %164, %150, %135, %112, %561, %1178
  %1213 = load ptr, ptr %8, align 8
  br label %1214

1214:                                             ; preds = %3, %1210, %1212
  %1215 = phi ptr [ %1213, %1212 ], [ %1211, %1210 ], [ null, %3 ]
  %1216 = phi i32 [ 0, %1212 ], [ 1, %1210 ], [ 1, %3 ]
  tail call void @free(ptr noundef %1215)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %8)
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %7)
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 2052, ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 4100, ptr nonnull %4)
  ret i32 %1216
}

; Function Attrs: nounwind optsize
define internal ptr @up_comp2_zstd_decompress_str(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_zstd_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.3, i32 noundef 0, i32 noundef 0)
  %11 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp2_str, ptr %9
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %14, i64 noundef %16)
  tail call void @free(ptr noundef %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %19
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lz4frame_compress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lz4frame_compress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.4, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_lz4frame_compress_raw(ptr noundef %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = alloca [7 x i8], align 1
  call void @llvm.lifetime.start.p0(i64 7, ptr nonnull %4)
  store i8 4, ptr %4, align 1
  %5 = getelementptr inbounds i8, ptr %4, i64 1
  store i8 34, ptr %5, align 1
  %6 = getelementptr inbounds i8, ptr %4, i64 2
  store i8 77, ptr %6, align 1
  %7 = getelementptr inbounds i8, ptr %4, i64 3
  store i8 24, ptr %7, align 1
  %8 = getelementptr inbounds [7 x i8], ptr %4, i64 0, i64 4
  store i8 100, ptr %8, align 1
  %9 = getelementptr inbounds [7 x i8], ptr %4, i64 0, i64 5
  store i8 112, ptr %9, align 1
  %10 = call fastcc i32 @up_comp2_int_xxh32(ptr noundef nonnull %8, i64 noundef 2)
  %11 = lshr i32 %10, 8
  %12 = trunc i32 %11 to i8
  %13 = getelementptr inbounds [7 x i8], ptr %4, i64 0, i64 6
  store i8 %12, ptr %13, align 1
  %14 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef 7)
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %115, label %16

16:                                               ; preds = %3
  %17 = load ptr, ptr %2, align 8
  %18 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %19 = load i64, ptr %18, align 8
  %20 = getelementptr inbounds i8, ptr %17, i64 %19
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(7) %20, ptr noundef nonnull align 1 dereferenceable(7) %4, i64 7, i1 false)
  %21 = load i64, ptr %18, align 8
  %22 = add i64 %21, 7
  store i64 %22, ptr %18, align 8
  %23 = icmp eq i64 %1, 0
  br i1 %23, label %94, label %24

24:                                               ; preds = %16, %91
  %25 = phi i64 [ %92, %91 ], [ 0, %16 ]
  %26 = sub i64 %1, %25
  %27 = call i64 @llvm.umin.i64(i64 %26, i64 1048576)
  %28 = getelementptr inbounds i8, ptr %0, i64 %25
  %29 = call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %28, i64 noundef %27)
  %30 = call i64 @up_comp_lz4_compress_bytes(i64 noundef %29)
  %31 = call ptr @up_deref(i64 noundef %30, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %32 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %31, i64 0, i32 1
  %33 = load i64, ptr %32, align 8
  %34 = icmp sgt i64 %33, 0
  %35 = icmp ult i64 %33, %27
  %36 = and i1 %34, %35
  %37 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 4)
  %38 = icmp eq i32 %37, 0
  br i1 %36, label %39, label %66

39:                                               ; preds = %24
  br i1 %38, label %115, label %40

40:                                               ; preds = %39
  %41 = lshr i64 %33, 24
  %42 = trunc i64 %41 to i8
  %43 = lshr i64 %33, 16
  %44 = trunc i64 %43 to i8
  %45 = lshr i64 %33, 8
  %46 = trunc i64 %45 to i8
  %47 = trunc i64 %33 to i8
  %48 = load ptr, ptr %2, align 8
  %49 = load i64, ptr %18, align 8
  %50 = getelementptr inbounds i8, ptr %48, i64 %49
  store i8 %47, ptr %50, align 1
  %51 = getelementptr inbounds i8, ptr %50, i64 1
  store i8 %46, ptr %51, align 1
  %52 = getelementptr inbounds i8, ptr %50, i64 2
  store i8 %44, ptr %52, align 1
  %53 = getelementptr inbounds i8, ptr %50, i64 3
  store i8 %42, ptr %53, align 1
  %54 = load i64, ptr %18, align 8
  %55 = add i64 %54, 4
  store i64 %55, ptr %18, align 8
  %56 = load ptr, ptr %31, align 8
  %57 = load i64, ptr %32, align 8
  %58 = icmp eq i64 %57, 0
  br i1 %58, label %91, label %59

59:                                               ; preds = %40
  %60 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef %57)
  %61 = icmp eq i32 %60, 0
  br i1 %61, label %115, label %62

62:                                               ; preds = %59
  %63 = load ptr, ptr %2, align 8
  %64 = load i64, ptr %18, align 8
  %65 = getelementptr inbounds i8, ptr %63, i64 %64
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %65, ptr align 1 %56, i64 %57, i1 false)
  br label %87

66:                                               ; preds = %24
  br i1 %38, label %115, label %67

67:                                               ; preds = %66
  %68 = lshr i64 %27, 16
  %69 = trunc i64 %68 to i8
  %70 = lshr i64 %27, 8
  %71 = trunc i64 %70 to i8
  %72 = trunc i64 %27 to i8
  %73 = load ptr, ptr %2, align 8
  %74 = load i64, ptr %18, align 8
  %75 = getelementptr inbounds i8, ptr %73, i64 %74
  store i8 %72, ptr %75, align 1
  %76 = getelementptr inbounds i8, ptr %75, i64 1
  store i8 %71, ptr %76, align 1
  %77 = getelementptr inbounds i8, ptr %75, i64 2
  store i8 %69, ptr %77, align 1
  %78 = getelementptr inbounds i8, ptr %75, i64 3
  store i8 -128, ptr %78, align 1
  %79 = load i64, ptr %18, align 8
  %80 = add i64 %79, 4
  store i64 %80, ptr %18, align 8
  %81 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef %27)
  %82 = icmp eq i32 %81, 0
  br i1 %82, label %115, label %83

83:                                               ; preds = %67
  %84 = load ptr, ptr %2, align 8
  %85 = load i64, ptr %18, align 8
  %86 = getelementptr inbounds i8, ptr %84, i64 %85
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %86, ptr align 1 %28, i64 %27, i1 false)
  br label %87

87:                                               ; preds = %62, %83
  %88 = phi i64 [ %27, %83 ], [ %57, %62 ]
  %89 = load i64, ptr %18, align 8
  %90 = add i64 %89, %88
  store i64 %90, ptr %18, align 8
  br label %91

91:                                               ; preds = %87, %40
  %92 = add i64 %27, %25
  %93 = icmp ult i64 %92, %1
  br i1 %93, label %24, label %94

94:                                               ; preds = %91, %16
  %95 = call fastcc i32 @up_comp2_int_xxh32(ptr noundef %0, i64 noundef %1)
  %96 = call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 8)
  %97 = icmp eq i32 %96, 0
  br i1 %97, label %115, label %98

98:                                               ; preds = %94
  %99 = lshr i32 %95, 24
  %100 = trunc i32 %99 to i8
  %101 = lshr i32 %95, 16
  %102 = trunc i32 %101 to i8
  %103 = lshr i32 %95, 8
  %104 = trunc i32 %103 to i8
  %105 = trunc i32 %95 to i8
  %106 = load ptr, ptr %2, align 8
  %107 = load i64, ptr %18, align 8
  %108 = getelementptr inbounds i8, ptr %106, i64 %107
  %109 = getelementptr inbounds i8, ptr %108, i64 4
  store i32 0, ptr %108, align 1
  store i8 %105, ptr %109, align 1
  %110 = getelementptr inbounds i8, ptr %108, i64 5
  store i8 %104, ptr %110, align 1
  %111 = getelementptr inbounds i8, ptr %108, i64 6
  store i8 %102, ptr %111, align 1
  %112 = getelementptr inbounds i8, ptr %108, i64 7
  store i8 %100, ptr %112, align 1
  %113 = load i64, ptr %18, align 8
  %114 = add i64 %113, 8
  store i64 %114, ptr %18, align 8
  br label %115

115:                                              ; preds = %66, %39, %67, %59, %3, %98, %94
  %116 = phi i32 [ 1, %98 ], [ 0, %94 ], [ 0, %3 ], [ 0, %59 ], [ 0, %67 ], [ 0, %39 ], [ 0, %66 ]
  call void @llvm.lifetime.end.p0(i64 7, ptr nonnull %4)
  ret i32 %116
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lz4frame_compress_str(ptr noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = icmp eq ptr %0, null
  %4 = select i1 %3, ptr @.comp2_str, ptr %0
  br i1 %3, label %7, label %5

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %7

7:                                                ; preds = %1, %5
  %8 = phi i64 [ %6, %5 ], [ 0, %1 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %9 = call fastcc i32 @up_comp2_int_lz4frame_compress_raw(ptr noundef nonnull %4, i64 noundef %8, ptr noundef nonnull %2)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %2, align 8
  br i1 %10, label %12, label %13

12:                                               ; preds = %7
  tail call void @free(ptr noundef %11)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.4, i32 noundef 0, i32 noundef 0)
  br label %17

13:                                               ; preds = %7
  %14 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %15 = load i64, ptr %14, align 8
  %16 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %11, i64 noundef %15)
  tail call void @free(ptr noundef %11)
  br label %17

17:                                               ; preds = %13, %12
  %18 = phi i64 [ %16, %13 ], [ 0, %12 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %18
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lz4frame_decompress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lz4frame_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.5, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_lz4frame_decompress_raw(ptr noundef %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = icmp ult i64 %1, 7
  br i1 %4, label %137, label %5

5:                                                ; preds = %3
  %6 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  br label %7

7:                                                ; preds = %5, %134
  %8 = phi i64 [ 0, %5 ], [ %135, %134 ]
  %9 = add i64 %8, 4
  %10 = icmp ugt i64 %9, %1
  br i1 %10, label %137, label %11

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %0, i64 %8
  %13 = load i32, ptr %12, align 1
  %14 = and i32 %13, -16
  %15 = icmp eq i32 %14, 407710288
  br i1 %15, label %16, label %25

16:                                               ; preds = %11
  %17 = add i64 %8, 8
  %18 = icmp ugt i64 %17, %1
  br i1 %18, label %137, label %19

19:                                               ; preds = %16
  %20 = getelementptr inbounds i8, ptr %0, i64 %9
  %21 = load i32, ptr %20, align 1
  %22 = zext i32 %21 to i64
  %23 = add i64 %17, %22
  %24 = icmp ugt i64 %23, %1
  br i1 %24, label %137, label %134

25:                                               ; preds = %11
  %26 = icmp ne i32 %13, 407708164
  %27 = add i64 %8, 7
  %28 = icmp ugt i64 %27, %1
  %29 = or i1 %28, %26
  br i1 %29, label %137, label %30

30:                                               ; preds = %25
  %31 = getelementptr inbounds i8, ptr %0, i64 %9
  %32 = load i8, ptr %31, align 1
  %33 = zext i8 %32 to i32
  %34 = and i32 %33, 192
  %35 = icmp eq i32 %34, 64
  br i1 %35, label %36, label %137

36:                                               ; preds = %30
  %37 = add i64 %8, 6
  %38 = and i32 %33, 1
  %39 = and i32 %33, 8
  %40 = icmp eq i32 %39, 0
  br i1 %40, label %44, label %41

41:                                               ; preds = %36
  %42 = add i64 %8, 14
  %43 = icmp ugt i64 %42, %1
  br i1 %43, label %137, label %44

44:                                               ; preds = %41, %36
  %45 = phi i64 [ %37, %36 ], [ %42, %41 ]
  %46 = icmp eq i32 %38, 0
  br i1 %46, label %50, label %47

47:                                               ; preds = %44
  %48 = add i64 %45, 4
  %49 = icmp ugt i64 %48, %1
  br i1 %49, label %137, label %50

50:                                               ; preds = %47, %44
  %51 = phi i64 [ %45, %44 ], [ %48, %47 ]
  %52 = icmp ult i64 %51, %1
  br i1 %52, label %53, label %137

53:                                               ; preds = %50
  %54 = getelementptr inbounds i8, ptr %0, i64 %51
  %55 = load i8, ptr %54, align 1
  %56 = sub i64 %51, %9
  %57 = tail call fastcc i32 @up_comp2_int_xxh32(ptr noundef nonnull %31, i64 noundef %56)
  %58 = lshr i32 %57, 8
  %59 = trunc i32 %58 to i8
  %60 = icmp eq i8 %55, %59
  br i1 %60, label %61, label %137

61:                                               ; preds = %53
  %62 = load i64, ptr %6, align 8
  %63 = add i64 %51, 5
  %64 = icmp ugt i64 %63, %1
  br i1 %64, label %137, label %65

65:                                               ; preds = %61
  %66 = add nuw i64 %51, 1
  %67 = and i32 %33, 16
  %68 = icmp eq i32 %67, 0
  br label %69

69:                                               ; preds = %65, %115
  %70 = phi i64 [ %63, %65 ], [ %117, %115 ]
  %71 = phi i64 [ %66, %65 ], [ %116, %115 ]
  %72 = getelementptr inbounds i8, ptr %0, i64 %71
  %73 = load i32, ptr %72, align 1
  %74 = icmp eq i32 %73, 0
  br i1 %74, label %119, label %75

75:                                               ; preds = %69
  %76 = and i32 %73, 2147483647
  %77 = zext nneg i32 %76 to i64
  %78 = add i64 %70, %77
  %79 = icmp ugt i64 %78, %1
  br i1 %79, label %137, label %80

80:                                               ; preds = %75
  %81 = icmp sgt i32 %73, -1
  %82 = getelementptr inbounds i8, ptr %0, i64 %70
  br i1 %81, label %92, label %83

83:                                               ; preds = %80
  %84 = icmp eq i32 %76, 0
  br i1 %84, label %111, label %85

85:                                               ; preds = %83
  %86 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %77)
  %87 = icmp eq i32 %86, 0
  br i1 %87, label %137, label %88

88:                                               ; preds = %85
  %89 = load ptr, ptr %2, align 8
  %90 = load i64, ptr %6, align 8
  %91 = getelementptr inbounds i8, ptr %89, i64 %90
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %91, ptr align 1 %82, i64 %77, i1 false)
  br label %107

92:                                               ; preds = %80
  %93 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %82, i64 noundef %77)
  %94 = tail call i64 @up_comp_lz4_decompress_bytes(i64 noundef %93)
  %95 = tail call ptr @up_deref(i64 noundef %94, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %96 = load ptr, ptr %95, align 8
  %97 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %95, i64 0, i32 1
  %98 = load i64, ptr %97, align 8
  %99 = icmp eq i64 %98, 0
  br i1 %99, label %111, label %100

100:                                              ; preds = %92
  %101 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %98)
  %102 = icmp eq i32 %101, 0
  br i1 %102, label %137, label %103

103:                                              ; preds = %100
  %104 = load ptr, ptr %2, align 8
  %105 = load i64, ptr %6, align 8
  %106 = getelementptr inbounds i8, ptr %104, i64 %105
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %106, ptr align 1 %96, i64 %98, i1 false)
  br label %107

107:                                              ; preds = %88, %103
  %108 = phi i64 [ %98, %103 ], [ %77, %88 ]
  %109 = load i64, ptr %6, align 8
  %110 = add i64 %109, %108
  store i64 %110, ptr %6, align 8
  br label %111

111:                                              ; preds = %107, %92, %83
  br i1 %68, label %115, label %112

112:                                              ; preds = %111
  %113 = add i64 %78, 4
  %114 = icmp ugt i64 %113, %1
  br i1 %114, label %137, label %115

115:                                              ; preds = %112, %111
  %116 = phi i64 [ %78, %111 ], [ %113, %112 ]
  %117 = add i64 %116, 4
  %118 = icmp ugt i64 %117, %1
  br i1 %118, label %137, label %69

119:                                              ; preds = %69
  %120 = and i32 %33, 4
  %121 = icmp eq i32 %120, 0
  br i1 %121, label %134, label %122

122:                                              ; preds = %119
  %123 = add i64 %71, 8
  %124 = icmp ugt i64 %123, %1
  br i1 %124, label %137, label %125

125:                                              ; preds = %122
  %126 = getelementptr inbounds i8, ptr %0, i64 %70
  %127 = load i32, ptr %126, align 1
  %128 = load ptr, ptr %2, align 8
  %129 = getelementptr inbounds i8, ptr %128, i64 %62
  %130 = load i64, ptr %6, align 8
  %131 = sub i64 %130, %62
  %132 = tail call fastcc i32 @up_comp2_int_xxh32(ptr noundef %129, i64 noundef %131)
  %133 = icmp eq i32 %132, %127
  br i1 %133, label %134, label %137

134:                                              ; preds = %125, %19, %119
  %135 = phi i64 [ %23, %19 ], [ %70, %119 ], [ %123, %125 ]
  %136 = icmp ult i64 %135, %1
  br i1 %136, label %7, label %137

137:                                              ; preds = %19, %125, %122, %53, %50, %47, %41, %30, %25, %16, %134, %7, %61, %115, %75, %85, %100, %112, %3
  %138 = phi i32 [ 0, %3 ], [ 0, %112 ], [ 0, %100 ], [ 0, %85 ], [ 0, %75 ], [ 0, %115 ], [ 0, %61 ], [ 0, %19 ], [ 0, %125 ], [ 0, %122 ], [ 0, %53 ], [ 0, %50 ], [ 0, %47 ], [ 0, %41 ], [ 0, %30 ], [ 0, %25 ], [ 0, %16 ], [ 1, %134 ], [ 0, %7 ]
  ret i32 %138
}

; Function Attrs: nounwind optsize
define internal ptr @up_comp2_lz4frame_decompress_str(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lz4frame_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.6, i32 noundef 0, i32 noundef 0)
  %11 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp2_str, ptr %9
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %14, i64 noundef %16)
  tail call void @free(ptr noundef %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %19
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lzw_compress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lzw_compress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.7, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_lzw_compress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = tail call noalias dereferenceable_or_null(32768) ptr @malloc(i64 noundef 32768)
  %5 = tail call noalias dereferenceable_or_null(16384) ptr @malloc(i64 noundef 16384)
  %6 = icmp ne ptr %4, null
  %7 = icmp ne ptr %5, null
  %8 = and i1 %6, %7
  br i1 %8, label %10, label %9

9:                                                ; preds = %3
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

10:                                               ; preds = %3
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(32768) %4, i8 -1, i64 32768, i1 false)
  %11 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %12 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef 1)
  %13 = icmp eq i32 %12, 0
  br i1 %13, label %14, label %15

14:                                               ; preds = %10
  tail call void @free(ptr noundef nonnull %4)
  tail call void @free(ptr noundef nonnull %5)
  br label %189

15:                                               ; preds = %10
  %16 = load ptr, ptr %2, align 8
  %17 = load i64, ptr %11, align 8
  %18 = add i64 %17, 1
  store i64 %18, ptr %11, align 8
  %19 = getelementptr inbounds i8, ptr %16, i64 %17
  store i8 0, ptr %19, align 1
  %20 = icmp eq i64 %1, 0
  br i1 %20, label %151, label %21

21:                                               ; preds = %15
  %22 = load i8, ptr %0, align 1
  %23 = zext i8 %22 to i32
  %24 = icmp eq i64 %1, 1
  br i1 %24, label %127, label %25

25:                                               ; preds = %21, %119
  %26 = phi i64 [ %125, %119 ], [ 1, %21 ]
  %27 = phi i32 [ %124, %119 ], [ %23, %21 ]
  %28 = phi i32 [ %123, %119 ], [ 258, %21 ]
  %29 = phi i32 [ %122, %119 ], [ 9, %21 ]
  %30 = phi i32 [ %121, %119 ], [ 1, %21 ]
  %31 = phi i32 [ %120, %119 ], [ 1, %21 ]
  %32 = getelementptr inbounds i8, ptr %0, i64 %26
  %33 = load i8, ptr %32, align 1
  %34 = zext i8 %33 to i32
  %35 = shl nuw nsw i32 %27, 8
  %36 = or disjoint i32 %35, %34
  %37 = mul i32 %36, -1640531535
  %38 = lshr i32 %37, 19
  %39 = zext nneg i32 %38 to i64
  %40 = getelementptr inbounds i32, ptr %4, i64 %39
  %41 = load i32, ptr %40, align 4
  %42 = icmp eq i32 %41, -1
  br i1 %42, label %60, label %43

43:                                               ; preds = %25
  %44 = icmp eq i32 %41, %36
  br i1 %44, label %47, label %52

45:                                               ; preds = %52
  %46 = icmp eq i32 %58, %36
  br i1 %46, label %47, label %52

47:                                               ; preds = %45, %43
  %48 = phi i64 [ %39, %43 ], [ %56, %45 ]
  %49 = getelementptr inbounds i16, ptr %5, i64 %48
  %50 = load i16, ptr %49, align 2
  %51 = zext i16 %50 to i32
  br label %119

52:                                               ; preds = %43, %45
  %53 = phi i32 [ %55, %45 ], [ %38, %43 ]
  %54 = add nuw nsw i32 %53, 1
  %55 = and i32 %54, 8191
  %56 = zext nneg i32 %55 to i64
  %57 = getelementptr inbounds i32, ptr %4, i64 %56
  %58 = load i32, ptr %57, align 4
  %59 = icmp eq i32 %58, -1
  br i1 %59, label %60, label %45

60:                                               ; preds = %52, %25
  %61 = phi i64 [ %39, %25 ], [ %56, %52 ]
  %62 = getelementptr inbounds i32, ptr %4, i64 %61
  %63 = shl i32 %27, %30
  %64 = or i32 %63, %31
  %65 = add nsw i32 %29, %30
  %66 = icmp sgt i32 %65, 7
  br i1 %66, label %67, label %82

67:                                               ; preds = %60, %73
  %68 = phi i32 [ %80, %73 ], [ %65, %60 ]
  %69 = phi i32 [ %79, %73 ], [ %64, %60 ]
  %70 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %71 = icmp eq i32 %70, 0
  br i1 %71, label %72, label %73

72:                                               ; preds = %67
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

73:                                               ; preds = %67
  %74 = trunc i32 %69 to i8
  %75 = load ptr, ptr %2, align 8
  %76 = load i64, ptr %11, align 8
  %77 = add i64 %76, 1
  store i64 %77, ptr %11, align 8
  %78 = getelementptr inbounds i8, ptr %75, i64 %76
  store i8 %74, ptr %78, align 1
  %79 = lshr i32 %69, 8
  %80 = add nsw i32 %68, -8
  %81 = icmp sgt i32 %68, 15
  br i1 %81, label %67, label %82

82:                                               ; preds = %73, %60
  %83 = phi i32 [ %64, %60 ], [ %79, %73 ]
  %84 = phi i32 [ %65, %60 ], [ %80, %73 ]
  %85 = icmp slt i32 %28, 4096
  br i1 %85, label %86, label %96

86:                                               ; preds = %82
  store i32 %36, ptr %62, align 4
  %87 = add nsw i32 %28, 1
  %88 = trunc i32 %28 to i16
  %89 = getelementptr inbounds i16, ptr %5, i64 %61
  store i16 %88, ptr %89, align 2
  %90 = shl nuw i32 1, %29
  %91 = icmp sge i32 %28, %90
  %92 = icmp slt i32 %29, 12
  %93 = and i1 %92, %91
  %94 = zext i1 %93 to i32
  %95 = add nsw i32 %29, %94
  br label %119

96:                                               ; preds = %82
  %97 = shl nuw nsw i32 256, %84
  %98 = or i32 %97, %83
  %99 = add nsw i32 %84, %29
  %100 = icmp sgt i32 %99, 7
  br i1 %100, label %101, label %116

101:                                              ; preds = %96, %107
  %102 = phi i32 [ %114, %107 ], [ %99, %96 ]
  %103 = phi i32 [ %113, %107 ], [ %98, %96 ]
  %104 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %105 = icmp eq i32 %104, 0
  br i1 %105, label %106, label %107

106:                                              ; preds = %101
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

107:                                              ; preds = %101
  %108 = trunc i32 %103 to i8
  %109 = load ptr, ptr %2, align 8
  %110 = load i64, ptr %11, align 8
  %111 = add i64 %110, 1
  store i64 %111, ptr %11, align 8
  %112 = getelementptr inbounds i8, ptr %109, i64 %110
  store i8 %108, ptr %112, align 1
  %113 = lshr i32 %103, 8
  %114 = add nsw i32 %102, -8
  %115 = icmp sgt i32 %102, 15
  br i1 %115, label %101, label %116

116:                                              ; preds = %107, %96
  %117 = phi i32 [ %98, %96 ], [ %113, %107 ]
  %118 = phi i32 [ %99, %96 ], [ %114, %107 ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(32768) %4, i8 -1, i64 32768, i1 false)
  br label %119

119:                                              ; preds = %116, %86, %47
  %120 = phi i32 [ %31, %47 ], [ %83, %86 ], [ %117, %116 ]
  %121 = phi i32 [ %30, %47 ], [ %84, %86 ], [ %118, %116 ]
  %122 = phi i32 [ %29, %47 ], [ %95, %86 ], [ 9, %116 ]
  %123 = phi i32 [ %28, %47 ], [ %87, %86 ], [ 258, %116 ]
  %124 = phi i32 [ %51, %47 ], [ %34, %86 ], [ %34, %116 ]
  %125 = add nuw i64 %26, 1
  %126 = icmp eq i64 %125, %1
  br i1 %126, label %127, label %25

127:                                              ; preds = %119, %21
  %128 = phi i32 [ 1, %21 ], [ %120, %119 ]
  %129 = phi i32 [ 1, %21 ], [ %121, %119 ]
  %130 = phi i32 [ 9, %21 ], [ %122, %119 ]
  %131 = phi i32 [ %23, %21 ], [ %124, %119 ]
  %132 = shl i32 %131, %129
  %133 = or i32 %128, %132
  %134 = add nsw i32 %129, %130
  %135 = icmp sgt i32 %134, 7
  br i1 %135, label %136, label %151

136:                                              ; preds = %127, %142
  %137 = phi i32 [ %149, %142 ], [ %134, %127 ]
  %138 = phi i32 [ %148, %142 ], [ %133, %127 ]
  %139 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %140 = icmp eq i32 %139, 0
  br i1 %140, label %141, label %142

141:                                              ; preds = %136
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

142:                                              ; preds = %136
  %143 = trunc i32 %138 to i8
  %144 = load ptr, ptr %2, align 8
  %145 = load i64, ptr %11, align 8
  %146 = add i64 %145, 1
  store i64 %146, ptr %11, align 8
  %147 = getelementptr inbounds i8, ptr %144, i64 %145
  store i8 %143, ptr %147, align 1
  %148 = lshr i32 %138, 8
  %149 = add nsw i32 %137, -8
  %150 = icmp sgt i32 %137, 15
  br i1 %150, label %136, label %151

151:                                              ; preds = %142, %127, %15
  %152 = phi i32 [ 1, %15 ], [ %133, %127 ], [ %148, %142 ]
  %153 = phi i32 [ 1, %15 ], [ %134, %127 ], [ %149, %142 ]
  %154 = phi i32 [ 9, %15 ], [ %130, %127 ], [ %130, %142 ]
  %155 = shl nuw nsw i32 257, %153
  %156 = or i32 %155, %152
  %157 = add nsw i32 %154, %153
  %158 = icmp sgt i32 %157, 7
  br i1 %158, label %159, label %174

159:                                              ; preds = %151, %165
  %160 = phi i32 [ %172, %165 ], [ %157, %151 ]
  %161 = phi i32 [ %171, %165 ], [ %156, %151 ]
  %162 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %163 = icmp eq i32 %162, 0
  br i1 %163, label %164, label %165

164:                                              ; preds = %159
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

165:                                              ; preds = %159
  %166 = trunc i32 %161 to i8
  %167 = load ptr, ptr %2, align 8
  %168 = load i64, ptr %11, align 8
  %169 = add i64 %168, 1
  store i64 %169, ptr %11, align 8
  %170 = getelementptr inbounds i8, ptr %167, i64 %168
  store i8 %166, ptr %170, align 1
  %171 = lshr i32 %161, 8
  %172 = add nsw i32 %160, -8
  %173 = icmp sgt i32 %160, 15
  br i1 %173, label %159, label %174

174:                                              ; preds = %165, %151
  %175 = phi i32 [ %156, %151 ], [ %171, %165 ]
  %176 = phi i32 [ %157, %151 ], [ %172, %165 ]
  %177 = icmp sgt i32 %176, 0
  br i1 %177, label %178, label %188

178:                                              ; preds = %174
  %179 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %180 = icmp eq i32 %179, 0
  br i1 %180, label %187, label %181

181:                                              ; preds = %178
  %182 = trunc i32 %175 to i8
  %183 = load ptr, ptr %2, align 8
  %184 = load i64, ptr %11, align 8
  %185 = add i64 %184, 1
  store i64 %185, ptr %11, align 8
  %186 = getelementptr inbounds i8, ptr %183, i64 %184
  store i8 %182, ptr %186, align 1
  br label %188

187:                                              ; preds = %178
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

188:                                              ; preds = %181, %174
  tail call void @free(ptr noundef %4)
  tail call void @free(ptr noundef %5)
  br label %189

189:                                              ; preds = %106, %72, %141, %14, %164, %187, %188, %9
  %190 = phi i32 [ 0, %9 ], [ 0, %14 ], [ 0, %164 ], [ 1, %188 ], [ 0, %187 ], [ 0, %141 ], [ 0, %72 ], [ 0, %106 ]
  ret i32 %190
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lzw_compress_str(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = icmp eq ptr %0, null
  %4 = select i1 %3, ptr @.comp2_str, ptr %0
  br i1 %3, label %7, label %5

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %7

7:                                                ; preds = %1, %5
  %8 = phi i64 [ %6, %5 ], [ 0, %1 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %9 = call fastcc i32 @up_comp2_int_lzw_compress_raw(ptr noundef nonnull %4, i64 noundef %8, ptr noundef nonnull %2)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %2, align 8
  br i1 %10, label %12, label %13

12:                                               ; preds = %7
  tail call void @free(ptr noundef %11)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.7, i32 noundef 0, i32 noundef 0)
  br label %17

13:                                               ; preds = %7
  %14 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %15 = load i64, ptr %14, align 8
  %16 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %11, i64 noundef %15)
  tail call void @free(ptr noundef %11)
  br label %17

17:                                               ; preds = %13, %12
  %18 = phi i64 [ %16, %13 ], [ 0, %12 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %18
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_lzw_decompress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lzw_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.8, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_lzw_decompress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = alloca [4096 x i16], align 16
  %5 = alloca [4096 x i8], align 16
  %6 = alloca [4096 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 8192, ptr nonnull %4)
  call void @llvm.lifetime.start.p0(i64 4096, ptr nonnull %5)
  call void @llvm.lifetime.start.p0(i64 4096, ptr nonnull %6)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(512) %4, i8 -1, i64 512, i1 false)
  br label %9

7:                                                ; preds = %9
  %8 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  br label %47

9:                                                ; preds = %3, %9
  %10 = phi i64 [ 0, %3 ], [ %13, %9 ]
  %11 = trunc i64 %10 to i8
  %12 = getelementptr inbounds [4096 x i8], ptr %5, i64 0, i64 %10
  store i8 %11, ptr %12, align 1
  %13 = add nuw nsw i64 %10, 1
  %14 = icmp eq i64 %13, 256
  br i1 %14, label %7, label %9

15:                                               ; preds = %47, %104
  %16 = phi i64 [ %39, %104 ], [ %48, %47 ]
  %17 = phi i32 [ %45, %104 ], [ %49, %47 ]
  %18 = phi i32 [ %46, %104 ], [ %50, %47 ]
  %19 = phi i32 [ %44, %104 ], [ %53, %47 ]
  %20 = phi i8 [ %87, %104 ], [ %54, %47 ]
  %21 = icmp slt i32 %18, %51
  %22 = icmp ult i64 %16, %1
  %23 = select i1 %21, i1 %22, i1 false
  br i1 %23, label %24, label %38

24:                                               ; preds = %15, %24
  %25 = phi i32 [ %34, %24 ], [ %18, %15 ]
  %26 = phi i32 [ %33, %24 ], [ %17, %15 ]
  %27 = phi i64 [ %28, %24 ], [ %16, %15 ]
  %28 = add nuw i64 %27, 1
  %29 = getelementptr inbounds i8, ptr %0, i64 %27
  %30 = load i8, ptr %29, align 1
  %31 = zext i8 %30 to i32
  %32 = shl i32 %31, %25
  %33 = or i32 %32, %26
  %34 = add nsw i32 %25, 8
  %35 = icmp slt i32 %34, %51
  %36 = icmp ult i64 %28, %1
  %37 = select i1 %35, i1 %36, i1 false
  br i1 %37, label %24, label %38

38:                                               ; preds = %24, %15
  %39 = phi i64 [ %16, %15 ], [ %28, %24 ]
  %40 = phi i32 [ %17, %15 ], [ %33, %24 ]
  %41 = phi i32 [ %18, %15 ], [ %34, %24 ]
  %42 = phi i1 [ %21, %15 ], [ %35, %24 ]
  br i1 %42, label %122, label %43

43:                                               ; preds = %38
  %44 = and i32 %40, %56
  %45 = lshr i32 %40, %51
  %46 = sub nsw i32 %41, %51
  switch i32 %44, label %58 [
    i32 257, label %122
    i32 256, label %117
  ]

47:                                               ; preds = %117, %7
  %48 = phi i64 [ 0, %7 ], [ %39, %117 ]
  %49 = phi i32 [ 0, %7 ], [ %45, %117 ]
  %50 = phi i32 [ 0, %7 ], [ %46, %117 ]
  %51 = phi i32 [ 9, %7 ], [ %118, %117 ]
  %52 = phi i32 [ 258, %7 ], [ %119, %117 ]
  %53 = phi i32 [ -1, %7 ], [ %120, %117 ]
  %54 = phi i8 [ 0, %7 ], [ %121, %117 ]
  %55 = shl nuw i32 1, %51
  %56 = add i32 %55, -1
  %57 = icmp slt i32 %52, 4096
  br label %15

58:                                               ; preds = %43
  %59 = icmp eq i32 %44, %52
  %60 = icmp sgt i32 %19, -1
  %61 = and i1 %60, %59
  br i1 %61, label %62, label %63

62:                                               ; preds = %58
  store i8 %20, ptr %6, align 16
  br label %65

63:                                               ; preds = %58
  %64 = icmp sge i32 %44, %52
  br i1 %64, label %122, label %65

65:                                               ; preds = %63, %62
  %66 = phi i64 [ 0, %63 ], [ 1, %62 ]
  %67 = phi i32 [ %44, %63 ], [ %19, %62 ]
  br label %68

68:                                               ; preds = %65, %76
  %69 = phi i64 [ %72, %76 ], [ %66, %65 ]
  %70 = phi i64 [ %80, %76 ], [ %66, %65 ]
  %71 = phi i32 [ %84, %76 ], [ %67, %65 ]
  %72 = add nuw nsw i64 %69, 1
  %73 = icmp sgt i32 %71, 255
  br i1 %73, label %74, label %86

74:                                               ; preds = %68
  %75 = icmp uge i64 %70, 4095
  br i1 %75, label %122, label %76

76:                                               ; preds = %74
  %77 = zext nneg i32 %71 to i64
  %78 = getelementptr inbounds [4096 x i8], ptr %5, i64 0, i64 %77
  %79 = load i8, ptr %78, align 1
  %80 = add nuw nsw i64 %70, 1
  %81 = getelementptr inbounds [4096 x i8], ptr %6, i64 0, i64 %70
  store i8 %79, ptr %81, align 1
  %82 = getelementptr inbounds [4096 x i16], ptr %4, i64 0, i64 %77
  %83 = load i16, ptr %82, align 2
  %84 = zext i16 %83 to i32
  %85 = icmp eq i16 %83, -1
  br i1 %85, label %122, label %68

86:                                               ; preds = %68
  %87 = trunc i32 %71 to i8
  %88 = and i64 %70, 4294967295
  %89 = getelementptr inbounds [4096 x i8], ptr %6, i64 0, i64 %88
  store i8 %87, ptr %89, align 1
  br label %90

90:                                               ; preds = %86, %98
  %91 = phi i64 [ %72, %86 ], [ %92, %98 ]
  %92 = add nsw i64 %91, -1
  %93 = and i64 %92, 4294967295
  %94 = getelementptr inbounds [4096 x i8], ptr %6, i64 0, i64 %93
  %95 = load i8, ptr %94, align 1
  %96 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef 1)
  %97 = icmp eq i32 %96, 0
  br i1 %97, label %122, label %98

98:                                               ; preds = %90
  %99 = load ptr, ptr %2, align 8
  %100 = load i64, ptr %8, align 8
  %101 = add i64 %100, 1
  store i64 %101, ptr %8, align 8
  %102 = getelementptr inbounds i8, ptr %99, i64 %100
  store i8 %95, ptr %102, align 1
  %103 = icmp sgt i64 %91, 1
  br i1 %103, label %90, label %104

104:                                              ; preds = %98
  %105 = select i1 %60, i1 %57, i1 false
  br i1 %105, label %106, label %15

106:                                              ; preds = %104
  %107 = trunc i32 %19 to i16
  %108 = sext i32 %52 to i64
  %109 = getelementptr inbounds [4096 x i16], ptr %4, i64 0, i64 %108
  store i16 %107, ptr %109, align 2
  %110 = getelementptr inbounds [4096 x i8], ptr %5, i64 0, i64 %108
  store i8 %87, ptr %110, align 1
  %111 = add nsw i32 %52, 1
  %112 = icmp sge i32 %111, %55
  %113 = icmp slt i32 %51, 12
  %114 = and i1 %113, %112
  %115 = zext i1 %114 to i32
  %116 = add nsw i32 %51, %115
  br label %117

117:                                              ; preds = %43, %106
  %118 = phi i32 [ %116, %106 ], [ 9, %43 ]
  %119 = phi i32 [ %111, %106 ], [ 258, %43 ]
  %120 = phi i32 [ %44, %106 ], [ -1, %43 ]
  %121 = phi i8 [ %87, %106 ], [ %20, %43 ]
  br label %47

122:                                              ; preds = %63, %43, %38, %76, %74, %90
  %123 = phi i32 [ 0, %90 ], [ 0, %74 ], [ 0, %76 ], [ 0, %63 ], [ 1, %43 ], [ 0, %38 ]
  call void @llvm.lifetime.end.p0(i64 4096, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 4096, ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 8192, ptr nonnull %4)
  ret i32 %123
}

; Function Attrs: nounwind optsize
define internal ptr @up_comp2_lzw_decompress_str(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_lzw_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.9, i32 noundef 0, i32 noundef 0)
  %11 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp2_str, ptr %9
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %14, i64 noundef %16)
  tail call void @free(ptr noundef %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %19
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_ltz_compress_bytes(i64 noundef %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %comp2_UpComp2DynBuf, align 8
  %4 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %4, i64 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = trunc i64 %1 to i32
  %9 = call fastcc i32 @up_comp2_int_ltz_compress_raw(ptr noundef %5, i64 noundef %7, i32 noundef %8, ptr noundef nonnull %3)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %3, align 8
  br i1 %10, label %12, label %13

12:                                               ; preds = %2
  tail call void @free(ptr noundef %11)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.10, i32 noundef 0, i32 noundef 0)
  br label %17

13:                                               ; preds = %2
  %14 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %15 = load i64, ptr %14, align 8
  %16 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %11, i64 noundef %15)
  tail call void @free(ptr noundef %11)
  br label %17

17:                                               ; preds = %13, %12
  %18 = phi i64 [ %16, %13 ], [ 0, %12 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret i64 %18
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_ltz_compress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, i32 noundef %2, ptr nocapture noundef %3) unnamed_addr {
  %5 = alloca [256 x i8], align 16
  %6 = trunc i64 %1 to i8
  %7 = lshr i64 %1, 8
  %8 = trunc i64 %7 to i8
  %9 = lshr i64 %1, 16
  %10 = trunc i64 %9 to i8
  %11 = lshr i64 %1, 24
  %12 = trunc i64 %11 to i8
  %13 = lshr i64 %1, 32
  %14 = trunc i64 %13 to i8
  %15 = lshr i64 %1, 40
  %16 = trunc i64 %15 to i8
  %17 = lshr i64 %1, 48
  %18 = trunc i64 %17 to i8
  %19 = lshr i64 %1, 56
  %20 = trunc i64 %19 to i8
  %21 = icmp eq i64 %1, 0
  br i1 %21, label %42, label %22

22:                                               ; preds = %4, %29
  %23 = phi i64 [ %30, %29 ], [ 0, %4 ]
  %24 = phi i32 [ %39, %29 ], [ -1, %4 ]
  %25 = getelementptr inbounds i8, ptr %0, i64 %23
  %26 = load i8, ptr %25, align 1
  %27 = zext i8 %26 to i32
  %28 = xor i32 %24, %27
  br label %32

29:                                               ; preds = %32
  %30 = add nuw i64 %23, 1
  %31 = icmp eq i64 %30, %1
  br i1 %31, label %70, label %22

32:                                               ; preds = %32, %22
  %33 = phi i32 [ 0, %22 ], [ %40, %32 ]
  %34 = phi i32 [ %28, %22 ], [ %39, %32 ]
  %35 = lshr i32 %34, 1
  %36 = and i32 %34, 1
  %37 = icmp eq i32 %36, 0
  %38 = select i1 %37, i32 0, i32 -306674912
  %39 = xor i32 %38, %35
  %40 = add nuw nsw i32 %33, 1
  %41 = icmp eq i32 %40, 8
  br i1 %41, label %29, label %32

42:                                               ; preds = %4
  %43 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %3, i64 noundef 13)
  %44 = icmp eq i32 %43, 0
  br i1 %44, label %185, label %45

45:                                               ; preds = %42
  %46 = load ptr, ptr %3, align 8
  %47 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %48 = load i64, ptr %47, align 8
  %49 = getelementptr inbounds i8, ptr %46, i64 %48
  store i8 76, ptr %49, align 1
  %50 = getelementptr inbounds i8, ptr %49, i64 1
  store i8 84, ptr %50, align 1
  %51 = getelementptr inbounds i8, ptr %49, i64 2
  store i8 90, ptr %51, align 1
  %52 = getelementptr inbounds i8, ptr %49, i64 3
  store i8 49, ptr %52, align 1
  %53 = getelementptr inbounds i8, ptr %49, i64 4
  store i8 %6, ptr %53, align 1
  %54 = getelementptr inbounds i8, ptr %49, i64 5
  store i8 %8, ptr %54, align 1
  %55 = getelementptr inbounds i8, ptr %49, i64 6
  store i8 %10, ptr %55, align 1
  %56 = getelementptr inbounds i8, ptr %49, i64 7
  store i8 %12, ptr %56, align 1
  %57 = getelementptr inbounds i8, ptr %49, i64 8
  store i8 %14, ptr %57, align 1
  %58 = getelementptr inbounds i8, ptr %49, i64 9
  store i8 %16, ptr %58, align 1
  %59 = getelementptr inbounds i8, ptr %49, i64 10
  store i8 %18, ptr %59, align 1
  %60 = getelementptr inbounds i8, ptr %49, i64 11
  store i8 %20, ptr %60, align 1
  %61 = getelementptr inbounds i8, ptr %49, i64 12
  store i8 0, ptr %61, align 1
  %62 = load i64, ptr %47, align 8
  %63 = add i64 %62, 13
  store i64 %63, ptr %47, align 8
  %64 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 4)
  %65 = icmp eq i32 %64, 0
  br i1 %65, label %185, label %66

66:                                               ; preds = %45
  %67 = load ptr, ptr %3, align 8
  %68 = load i64, ptr %47, align 8
  %69 = getelementptr inbounds i8, ptr %67, i64 %68
  store i32 0, ptr %69, align 1
  br label %181

70:                                               ; preds = %29
  %71 = xor i32 %39, -1
  %72 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %0, i64 noundef %1)
  %73 = icmp sgt i32 %2, 0
  %74 = select i1 %73, i32 %2, i32 6
  %75 = zext nneg i32 %74 to i64
  %76 = tail call i64 @up_comp_deflate_bytes(i64 noundef %72, i64 noundef %75)
  %77 = tail call ptr @up_deref(i64 noundef %76, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %78 = tail call noalias ptr @malloc(i64 noundef %1)
  %79 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %77, i64 0, i32 1
  %80 = load i64, ptr %79, align 8
  %81 = icmp ult i64 %80, %1
  br i1 %81, label %82, label %84

82:                                               ; preds = %70
  %83 = load ptr, ptr %77, align 8
  br label %84

84:                                               ; preds = %82, %70
  %85 = phi ptr [ %83, %82 ], [ %0, %70 ]
  %86 = phi i64 [ %80, %82 ], [ %1, %70 ]
  %87 = phi i8 [ 1, %82 ], [ 0, %70 ]
  %88 = icmp eq ptr %78, null
  br i1 %88, label %129, label %89

89:                                               ; preds = %84
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %5)
  br label %92

90:                                               ; preds = %92
  %91 = getelementptr inbounds i8, ptr %5, i64 1
  br label %98

92:                                               ; preds = %92, %89
  %93 = phi i64 [ 0, %89 ], [ %96, %92 ]
  %94 = trunc i64 %93 to i8
  %95 = getelementptr inbounds [256 x i8], ptr %5, i64 0, i64 %93
  store i8 %94, ptr %95, align 1
  %96 = add nuw nsw i64 %93, 1
  %97 = icmp eq i64 %96, 256
  br i1 %97, label %90, label %92

98:                                               ; preds = %113, %90
  %99 = phi i64 [ 0, %90 ], [ %114, %113 ]
  %100 = getelementptr inbounds i8, ptr %0, i64 %99
  %101 = load i8, ptr %100, align 1
  br label %102

102:                                              ; preds = %102, %98
  %103 = phi i8 [ 0, %98 ], [ %108, %102 ]
  %104 = zext i8 %103 to i64
  %105 = getelementptr inbounds [256 x i8], ptr %5, i64 0, i64 %104
  %106 = load i8, ptr %105, align 1
  %107 = icmp eq i8 %106, %101
  %108 = add i8 %103, 1
  br i1 %107, label %109, label %102

109:                                              ; preds = %102
  %110 = getelementptr inbounds i8, ptr %78, i64 %99
  store i8 %103, ptr %110, align 1
  %111 = icmp eq i8 %103, 0
  br i1 %111, label %113, label %112

112:                                              ; preds = %109
  call void @llvm.memmove.p0.p0.i64(ptr nonnull align 1 %91, ptr nonnull align 16 %5, i64 %104, i1 false)
  store i8 %101, ptr %5, align 16
  br label %113

113:                                              ; preds = %112, %109
  %114 = add nuw i64 %99, 1
  %115 = icmp eq i64 %114, %1
  br i1 %115, label %116, label %98

116:                                              ; preds = %113
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %5)
  %117 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef nonnull %78, i64 noundef %1)
  %118 = tail call i64 @up_comp_deflate_bytes(i64 noundef %117, i64 noundef %75)
  %119 = tail call ptr @up_deref(i64 noundef %118, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %120 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %119, i64 0, i32 1
  %121 = load i64, ptr %120, align 8
  %122 = icmp ult i64 %121, %86
  br i1 %122, label %123, label %125

123:                                              ; preds = %116
  %124 = load ptr, ptr %119, align 8
  br label %125

125:                                              ; preds = %123, %116
  %126 = phi ptr [ %124, %123 ], [ %85, %116 ]
  %127 = phi i64 [ %121, %123 ], [ %86, %116 ]
  %128 = phi i8 [ 2, %123 ], [ %87, %116 ]
  tail call void @free(ptr noundef nonnull %78)
  br label %129

129:                                              ; preds = %125, %84
  %130 = phi ptr [ %126, %125 ], [ %85, %84 ]
  %131 = phi i64 [ %127, %125 ], [ %86, %84 ]
  %132 = phi i8 [ %128, %125 ], [ %87, %84 ]
  %133 = trunc i32 %71 to i8
  %134 = lshr i32 %71, 8
  %135 = trunc i32 %134 to i8
  %136 = lshr i32 %71, 16
  %137 = trunc i32 %136 to i8
  %138 = lshr i32 %71, 24
  %139 = trunc i32 %138 to i8
  %140 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %3, i64 noundef 13)
  %141 = icmp eq i32 %140, 0
  br i1 %141, label %185, label %142

142:                                              ; preds = %129
  %143 = load ptr, ptr %3, align 8
  %144 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %145 = load i64, ptr %144, align 8
  %146 = getelementptr inbounds i8, ptr %143, i64 %145
  store i8 76, ptr %146, align 1
  %147 = getelementptr inbounds i8, ptr %146, i64 1
  store i8 84, ptr %147, align 1
  %148 = getelementptr inbounds i8, ptr %146, i64 2
  store i8 90, ptr %148, align 1
  %149 = getelementptr inbounds i8, ptr %146, i64 3
  store i8 49, ptr %149, align 1
  %150 = getelementptr inbounds i8, ptr %146, i64 4
  store i8 %6, ptr %150, align 1
  %151 = getelementptr inbounds i8, ptr %146, i64 5
  store i8 %8, ptr %151, align 1
  %152 = getelementptr inbounds i8, ptr %146, i64 6
  store i8 %10, ptr %152, align 1
  %153 = getelementptr inbounds i8, ptr %146, i64 7
  store i8 %12, ptr %153, align 1
  %154 = getelementptr inbounds i8, ptr %146, i64 8
  store i8 %14, ptr %154, align 1
  %155 = getelementptr inbounds i8, ptr %146, i64 9
  store i8 %16, ptr %155, align 1
  %156 = getelementptr inbounds i8, ptr %146, i64 10
  store i8 %18, ptr %156, align 1
  %157 = getelementptr inbounds i8, ptr %146, i64 11
  store i8 %20, ptr %157, align 1
  %158 = getelementptr inbounds i8, ptr %146, i64 12
  store i8 %132, ptr %158, align 1
  %159 = load i64, ptr %144, align 8
  %160 = add i64 %159, 13
  store i64 %160, ptr %144, align 8
  %161 = icmp eq i64 %131, 0
  br i1 %161, label %171, label %162

162:                                              ; preds = %142
  %163 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef %131)
  %164 = icmp eq i32 %163, 0
  br i1 %164, label %185, label %165

165:                                              ; preds = %162
  %166 = load ptr, ptr %3, align 8
  %167 = load i64, ptr %144, align 8
  %168 = getelementptr inbounds i8, ptr %166, i64 %167
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %168, ptr align 1 %130, i64 %131, i1 false)
  %169 = load i64, ptr %144, align 8
  %170 = add i64 %169, %131
  store i64 %170, ptr %144, align 8
  br label %171

171:                                              ; preds = %165, %142
  %172 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %3, i64 noundef 4)
  %173 = icmp eq i32 %172, 0
  br i1 %173, label %185, label %174

174:                                              ; preds = %171
  %175 = load ptr, ptr %3, align 8
  %176 = load i64, ptr %144, align 8
  %177 = getelementptr inbounds i8, ptr %175, i64 %176
  store i8 %133, ptr %177, align 1
  %178 = getelementptr inbounds i8, ptr %177, i64 1
  store i8 %135, ptr %178, align 1
  %179 = getelementptr inbounds i8, ptr %177, i64 2
  store i8 %137, ptr %179, align 1
  %180 = getelementptr inbounds i8, ptr %177, i64 3
  store i8 %139, ptr %180, align 1
  br label %181

181:                                              ; preds = %66, %174
  %182 = phi ptr [ %144, %174 ], [ %47, %66 ]
  %183 = load i64, ptr %182, align 8
  %184 = add i64 %183, 4
  store i64 %184, ptr %182, align 8
  br label %185

185:                                              ; preds = %181, %129, %42, %162, %171, %45
  %186 = phi i32 [ 0, %45 ], [ 0, %162 ], [ 0, %171 ], [ 0, %42 ], [ 0, %129 ], [ 1, %181 ]
  ret i32 %186
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_ltz_compress_str(ptr noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %comp2_UpComp2DynBuf, align 8
  %4 = icmp eq ptr %0, null
  %5 = select i1 %4, ptr @.comp2_str, ptr %0
  br i1 %4, label %8, label %6

6:                                                ; preds = %2
  %7 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %8

8:                                                ; preds = %2, %6
  %9 = phi i64 [ %7, %6 ], [ 0, %2 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %10 = trunc i64 %1 to i32
  %11 = call fastcc i32 @up_comp2_int_ltz_compress_raw(ptr noundef nonnull %5, i64 noundef %9, i32 noundef %10, ptr noundef nonnull %3)
  %12 = icmp eq i32 %11, 0
  %13 = load ptr, ptr %3, align 8
  br i1 %12, label %14, label %15

14:                                               ; preds = %8
  tail call void @free(ptr noundef %13)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.10, i32 noundef 0, i32 noundef 0)
  br label %19

15:                                               ; preds = %8
  %16 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %3, i64 0, i32 1
  %17 = load i64, ptr %16, align 8
  %18 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %13, i64 noundef %17)
  tail call void @free(ptr noundef %13)
  br label %19

19:                                               ; preds = %15, %14
  %20 = phi i64 [ %18, %15 ], [ 0, %14 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret i64 %20
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_ltz_decompress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_ltz_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.11, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc i32 @up_comp2_int_ltz_decompress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = alloca [256 x i8], align 16
  %5 = icmp ult i64 %1, 17
  br i1 %5, label %122, label %6

6:                                                ; preds = %3
  %7 = load i8, ptr %0, align 1
  %8 = icmp eq i8 %7, 76
  br i1 %8, label %9, label %122

9:                                                ; preds = %6
  %10 = getelementptr inbounds i8, ptr %0, i64 1
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, 84
  br i1 %12, label %13, label %122

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %0, i64 2
  %15 = load i8, ptr %14, align 1
  %16 = icmp eq i8 %15, 90
  br i1 %16, label %17, label %122

17:                                               ; preds = %13
  %18 = getelementptr inbounds i8, ptr %0, i64 3
  %19 = load i8, ptr %18, align 1
  %20 = icmp eq i8 %19, 49
  br i1 %20, label %21, label %122

21:                                               ; preds = %17
  %22 = getelementptr inbounds i8, ptr %0, i64 4
  %23 = load i64, ptr %22, align 1
  %24 = getelementptr inbounds i8, ptr %0, i64 12
  %25 = load i8, ptr %24, align 1
  %26 = getelementptr inbounds i8, ptr %0, i64 13
  %27 = add i64 %1, -17
  %28 = getelementptr inbounds i8, ptr %0, i64 %1
  %29 = getelementptr inbounds i8, ptr %28, i64 -4
  %30 = load i32, ptr %29, align 1
  switch i8 %25, label %122 [
    i8 0, label %31
    i8 1, label %36
    i8 2, label %47
  ]

31:                                               ; preds = %21
  %32 = icmp eq i64 %27, %23
  br i1 %32, label %33, label %122

33:                                               ; preds = %31
  %34 = tail call fastcc i32 @up_comp2_int_db_append(ptr noundef %2, ptr noundef nonnull %26, i64 noundef %23)
  %35 = icmp eq i32 %34, 0
  br i1 %35, label %122, label %91

36:                                               ; preds = %21
  %37 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef nonnull %26, i64 noundef %27)
  %38 = tail call i64 @up_comp_inflate_bytes(i64 noundef %37)
  %39 = tail call ptr @up_deref(i64 noundef %38, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %40 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %39, i64 0, i32 1
  %41 = load i64, ptr %40, align 8
  %42 = icmp eq i64 %41, %23
  br i1 %42, label %43, label %122

43:                                               ; preds = %36
  %44 = load ptr, ptr %39, align 8
  %45 = tail call fastcc i32 @up_comp2_int_db_append(ptr noundef %2, ptr noundef %44, i64 noundef %23)
  %46 = icmp eq i32 %45, 0
  br i1 %46, label %122, label %91

47:                                               ; preds = %21
  %48 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef nonnull %26, i64 noundef %27)
  %49 = tail call i64 @up_comp_inflate_bytes(i64 noundef %48)
  %50 = tail call ptr @up_deref(i64 noundef %49, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %51 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %50, i64 0, i32 1
  %52 = load i64, ptr %51, align 8
  %53 = icmp eq i64 %52, %23
  br i1 %53, label %54, label %122

54:                                               ; preds = %47
  %55 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %23)
  %56 = icmp eq i32 %55, 0
  br i1 %56, label %122, label %57

57:                                               ; preds = %54
  %58 = load ptr, ptr %50, align 8
  %59 = load ptr, ptr %2, align 8
  %60 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %61 = load i64, ptr %60, align 8
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %4)
  br label %67

62:                                               ; preds = %67
  %63 = getelementptr inbounds i8, ptr %59, i64 %61
  %64 = icmp eq i64 %23, 0
  br i1 %64, label %88, label %65

65:                                               ; preds = %62
  %66 = getelementptr inbounds i8, ptr %4, i64 1
  br label %73

67:                                               ; preds = %67, %57
  %68 = phi i64 [ 0, %57 ], [ %71, %67 ]
  %69 = trunc i64 %68 to i8
  %70 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %68
  store i8 %69, ptr %70, align 1
  %71 = add nuw nsw i64 %68, 1
  %72 = icmp eq i64 %71, 256
  br i1 %72, label %62, label %67

73:                                               ; preds = %83, %65
  %74 = phi i64 [ 0, %65 ], [ %84, %83 ]
  %75 = getelementptr inbounds i8, ptr %58, i64 %74
  %76 = load i8, ptr %75, align 1
  %77 = zext i8 %76 to i64
  %78 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %77
  %79 = load i8, ptr %78, align 1
  %80 = getelementptr inbounds i8, ptr %63, i64 %74
  store i8 %79, ptr %80, align 1
  %81 = icmp eq i8 %76, 0
  br i1 %81, label %83, label %82

82:                                               ; preds = %73
  call void @llvm.memmove.p0.p0.i64(ptr nonnull align 1 %66, ptr nonnull align 16 %4, i64 %77, i1 false)
  store i8 %79, ptr %4, align 16
  br label %83

83:                                               ; preds = %82, %73
  %84 = add nuw i64 %74, 1
  %85 = icmp eq i64 %84, %23
  br i1 %85, label %86, label %73

86:                                               ; preds = %83
  %87 = load i64, ptr %60, align 8
  br label %88

88:                                               ; preds = %86, %62
  %89 = phi i64 [ %87, %86 ], [ %61, %62 ]
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %4)
  %90 = add i64 %89, %23
  store i64 %90, ptr %60, align 8
  br label %91

91:                                               ; preds = %88, %43, %33
  %92 = load ptr, ptr %2, align 8
  %93 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %94 = load i64, ptr %93, align 8
  %95 = icmp eq i64 %94, 0
  br i1 %95, label %118, label %98

96:                                               ; preds = %105
  %97 = xor i32 %115, -1
  br label %118

98:                                               ; preds = %91, %105
  %99 = phi i64 [ %106, %105 ], [ 0, %91 ]
  %100 = phi i32 [ %115, %105 ], [ -1, %91 ]
  %101 = getelementptr inbounds i8, ptr %92, i64 %99
  %102 = load i8, ptr %101, align 1
  %103 = zext i8 %102 to i32
  %104 = xor i32 %100, %103
  br label %108

105:                                              ; preds = %108
  %106 = add nuw i64 %99, 1
  %107 = icmp eq i64 %106, %94
  br i1 %107, label %96, label %98

108:                                              ; preds = %108, %98
  %109 = phi i32 [ 0, %98 ], [ %116, %108 ]
  %110 = phi i32 [ %104, %98 ], [ %115, %108 ]
  %111 = lshr i32 %110, 1
  %112 = and i32 %110, 1
  %113 = icmp eq i32 %112, 0
  %114 = select i1 %113, i32 0, i32 -306674912
  %115 = xor i32 %114, %111
  %116 = add nuw nsw i32 %109, 1
  %117 = icmp eq i32 %116, 8
  br i1 %117, label %105, label %108

118:                                              ; preds = %91, %96
  %119 = phi i32 [ 0, %91 ], [ %97, %96 ]
  %120 = icmp eq i32 %119, %30
  %121 = zext i1 %120 to i32
  br label %122

122:                                              ; preds = %118, %43, %31, %33, %54, %47, %21, %36, %6, %9, %13, %17, %3
  %123 = phi i32 [ 0, %3 ], [ 0, %17 ], [ 0, %13 ], [ 0, %9 ], [ 0, %6 ], [ %121, %118 ], [ 0, %43 ], [ 0, %31 ], [ 0, %33 ], [ 0, %54 ], [ 0, %47 ], [ 0, %21 ], [ 0, %36 ]
  ret i32 %123
}

; Function Attrs: nounwind optsize
define internal ptr @up_comp2_ltz_decompress_str(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_ltz_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.12, i32 noundef 0, i32 noundef 0)
  %11 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp2_str, ptr %9
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %14, i64 noundef %16)
  tail call void @free(ptr noundef %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %19
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_snappy_compress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_snappy_compress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.13, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_snappy_compress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  br label %5

5:                                                ; preds = %9, %3
  %6 = phi i64 [ %1, %3 ], [ %15, %9 ]
  %7 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef 1)
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %140, label %9

9:                                                ; preds = %5
  %10 = icmp ult i64 %6, 128
  %11 = trunc i64 %6 to i8
  %12 = and i8 %11, 127
  %13 = select i1 %10, i8 0, i8 -128
  %14 = or disjoint i8 %12, %13
  %15 = lshr i64 %6, 7
  %16 = load ptr, ptr %2, align 8
  %17 = load i64, ptr %4, align 8
  %18 = add i64 %17, 1
  store i64 %18, ptr %4, align 8
  %19 = getelementptr inbounds i8, ptr %16, i64 %17
  store i8 %14, ptr %19, align 1
  br i1 %10, label %20, label %5

20:                                               ; preds = %9
  %21 = icmp eq i64 %1, 0
  br i1 %21, label %140, label %22

22:                                               ; preds = %20
  %23 = tail call noalias dereferenceable_or_null(65536) ptr @malloc(i64 noundef 65536)
  %24 = icmp eq ptr %23, null
  br i1 %24, label %140, label %25

25:                                               ; preds = %22
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(65536) %23, i8 -1, i64 65536, i1 false)
  %26 = icmp ult i64 %1, 4
  br i1 %26, label %135, label %27

27:                                               ; preds = %25, %130
  %28 = phi i64 [ %132, %130 ], [ 0, %25 ]
  %29 = phi i64 [ %131, %130 ], [ 0, %25 ]
  %30 = getelementptr inbounds i8, ptr %0, i64 %28
  %31 = load i32, ptr %30, align 1
  %32 = mul i32 %31, 506832829
  %33 = lshr i32 %32, 18
  %34 = zext nneg i32 %33 to i64
  %35 = getelementptr inbounds i32, ptr %23, i64 %34
  %36 = load i32, ptr %35, align 4
  %37 = trunc i64 %28 to i32
  store i32 %37, ptr %35, align 4
  %38 = icmp sgt i32 %36, -1
  br i1 %38, label %39, label %128

39:                                               ; preds = %27
  %40 = zext nneg i32 %36 to i64
  %41 = icmp ugt i64 %28, %40
  br i1 %41, label %42, label %128

42:                                               ; preds = %39
  %43 = sub i64 %28, %40
  %44 = icmp ult i64 %43, 65536
  br i1 %44, label %45, label %128

45:                                               ; preds = %42
  %46 = getelementptr i8, ptr %0, i64 %40
  %47 = load i32, ptr %46, align 1
  %48 = icmp eq i32 %47, %31
  br i1 %48, label %49, label %128

49:                                               ; preds = %45
  %50 = getelementptr inbounds i8, ptr %0, i64 %29
  %51 = sub i64 %28, %29
  %52 = tail call fastcc i32 @up_comp2_int_snappy_emit_lit(ptr noundef nonnull %2, ptr noundef %50, i64 noundef %51)
  %53 = icmp eq i32 %52, 0
  br i1 %53, label %59, label %54

54:                                               ; preds = %49
  %55 = add i64 %28, 4
  %56 = icmp ult i64 %55, %1
  br i1 %56, label %57, label %76

57:                                               ; preds = %54
  %58 = sub i64 %1, %28
  br label %60

59:                                               ; preds = %49
  tail call void @free(ptr noundef nonnull %23)
  br label %140

60:                                               ; preds = %57, %68
  %61 = phi i64 [ %70, %68 ], [ %55, %57 ]
  %62 = phi i64 [ %69, %68 ], [ 4, %57 ]
  %63 = getelementptr i8, ptr %46, i64 %62
  %64 = load i8, ptr %63, align 1
  %65 = getelementptr inbounds i8, ptr %0, i64 %61
  %66 = load i8, ptr %65, align 1
  %67 = icmp eq i8 %64, %66
  br i1 %67, label %68, label %72

68:                                               ; preds = %60
  %69 = add i64 %62, 1
  %70 = add i64 %69, %28
  %71 = icmp eq i64 %69, %58
  br i1 %71, label %72, label %60

72:                                               ; preds = %60, %68
  %73 = phi i64 [ %62, %60 ], [ %58, %68 ]
  %74 = phi i64 [ %61, %60 ], [ %1, %68 ]
  %75 = icmp eq i64 %73, 0
  br i1 %75, label %130, label %76

76:                                               ; preds = %54, %72
  %77 = phi i64 [ %74, %72 ], [ %55, %54 ]
  %78 = phi i64 [ %73, %72 ], [ 4, %54 ]
  %79 = icmp ult i64 %43, 2048
  %80 = lshr i64 %43, 8
  %81 = trunc i64 %80 to i8
  %82 = trunc i64 %43 to i8
  %83 = lshr i64 %43, 3
  %84 = and i64 %83, 224
  br label %85

85:                                               ; preds = %76, %125
  %86 = phi i64 [ %78, %76 ], [ %126, %125 ]
  %87 = tail call i64 @llvm.umin.i64(i64 %86, i64 64)
  %88 = icmp ult i64 %86, 12
  %89 = and i1 %79, %88
  br i1 %89, label %90, label %110

90:                                               ; preds = %85
  %91 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %92 = icmp eq i32 %91, 0
  br i1 %92, label %109, label %93

93:                                               ; preds = %90
  %94 = shl nuw nsw i64 %87, 2
  %95 = add nuw nsw i64 %94, 241
  %96 = or i64 %95, %84
  %97 = trunc i64 %96 to i8
  %98 = load ptr, ptr %2, align 8
  %99 = load i64, ptr %4, align 8
  %100 = add i64 %99, 1
  store i64 %100, ptr %4, align 8
  %101 = getelementptr inbounds i8, ptr %98, i64 %99
  store i8 %97, ptr %101, align 1
  %102 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 1)
  %103 = icmp eq i32 %102, 0
  br i1 %103, label %109, label %104

104:                                              ; preds = %93
  %105 = load ptr, ptr %2, align 8
  %106 = load i64, ptr %4, align 8
  %107 = add i64 %106, 1
  store i64 %107, ptr %4, align 8
  %108 = getelementptr inbounds i8, ptr %105, i64 %106
  store i8 %82, ptr %108, align 1
  br label %125

109:                                              ; preds = %93, %90
  tail call void @free(ptr noundef %23)
  br label %140

110:                                              ; preds = %85
  %111 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef 3)
  %112 = icmp eq i32 %111, 0
  br i1 %112, label %113, label %114

113:                                              ; preds = %110
  tail call void @free(ptr noundef %23)
  br label %140

114:                                              ; preds = %110
  %115 = trunc i64 %87 to i8
  %116 = shl i8 %115, 2
  %117 = add i8 %116, -2
  %118 = load ptr, ptr %2, align 8
  %119 = load i64, ptr %4, align 8
  %120 = getelementptr inbounds i8, ptr %118, i64 %119
  store i8 %117, ptr %120, align 1
  %121 = getelementptr inbounds i8, ptr %120, i64 1
  store i8 %82, ptr %121, align 1
  %122 = getelementptr inbounds i8, ptr %120, i64 2
  store i8 %81, ptr %122, align 1
  %123 = load i64, ptr %4, align 8
  %124 = add i64 %123, 3
  store i64 %124, ptr %4, align 8
  br label %125

125:                                              ; preds = %114, %104
  %126 = sub i64 %86, %87
  %127 = icmp eq i64 %126, 0
  br i1 %127, label %130, label %85

128:                                              ; preds = %45, %42, %39, %27
  %129 = add i64 %28, 1
  br label %130

130:                                              ; preds = %125, %72, %128
  %131 = phi i64 [ %29, %128 ], [ %74, %72 ], [ %77, %125 ]
  %132 = phi i64 [ %129, %128 ], [ %74, %72 ], [ %77, %125 ]
  %133 = add i64 %132, 4
  %134 = icmp ugt i64 %133, %1
  br i1 %134, label %135, label %27

135:                                              ; preds = %130, %25
  %136 = phi i64 [ 0, %25 ], [ %131, %130 ]
  tail call void @free(ptr noundef %23)
  %137 = getelementptr inbounds i8, ptr %0, i64 %136
  %138 = sub i64 %1, %136
  %139 = tail call fastcc i32 @up_comp2_int_snappy_emit_lit(ptr noundef nonnull %2, ptr noundef %137, i64 noundef %138)
  br label %140

140:                                              ; preds = %5, %109, %113, %59, %22, %135, %20
  %141 = phi i32 [ 1, %20 ], [ 0, %22 ], [ %139, %135 ], [ 0, %59 ], [ 0, %113 ], [ 0, %109 ], [ 0, %5 ]
  ret i32 %141
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_snappy_compress_str(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = icmp eq ptr %0, null
  %4 = select i1 %3, ptr @.comp2_str, ptr %0
  br i1 %3, label %7, label %5

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %7

7:                                                ; preds = %1, %5
  %8 = phi i64 [ %6, %5 ], [ 0, %1 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %9 = call fastcc i32 @up_comp2_int_snappy_compress_raw(ptr noundef nonnull %4, i64 noundef %8, ptr noundef nonnull %2)
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr %2, align 8
  br i1 %10, label %12, label %13

12:                                               ; preds = %7
  tail call void @free(ptr noundef %11)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.13, i32 noundef 0, i32 noundef 0)
  br label %17

13:                                               ; preds = %7
  %14 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %15 = load i64, ptr %14, align 8
  %16 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %11, i64 noundef %15)
  tail call void @free(ptr noundef %11)
  br label %17

17:                                               ; preds = %13, %12
  %18 = phi i64 [ %16, %13 ], [ 0, %12 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %18
}

; Function Attrs: nounwind optsize
define internal i64 @up_comp2_snappy_decompress_bytes(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_snappy_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %11

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.14, i32 noundef 0, i32 noundef 0)
  br label %15

11:                                               ; preds = %1
  %12 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call fastcc i64 @up_comp2_int_bytes_from_buf(ptr noundef %9, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  br label %15

15:                                               ; preds = %11, %10
  %16 = phi i64 [ %14, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc i32 @up_comp2_int_snappy_decompress_raw(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2) unnamed_addr {
  %4 = tail call i64 @llvm.umin.i64(i64 %1, i64 10)
  br label %5

5:                                                ; preds = %10, %3
  %6 = phi i64 [ 0, %3 ], [ %17, %10 ]
  %7 = phi i64 [ 0, %3 ], [ %19, %10 ]
  %8 = phi i64 [ 0, %3 ], [ %11, %10 ]
  %9 = icmp eq i64 %8, %4
  br i1 %9, label %143, label %10

10:                                               ; preds = %5
  %11 = add nuw nsw i64 %8, 1
  %12 = getelementptr inbounds i8, ptr %0, i64 %8
  %13 = load i8, ptr %12, align 1
  %14 = and i8 %13, 127
  %15 = zext nneg i8 %14 to i64
  %16 = shl i64 %15, %7
  %17 = or i64 %16, %6
  %18 = icmp sgt i8 %13, -1
  %19 = add nuw nsw i64 %7, 7
  br i1 %18, label %20, label %5

20:                                               ; preds = %10
  %sn_cap_in0 = shl i64 %1, 6
  %sn_cap_in = tail call i64 @llvm.umax.i64(i64 %sn_cap_in0, i64 65536)
  %sn_init_res = tail call i64 @llvm.umin.i64(i64 %17, i64 %sn_cap_in)
  %21 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %sn_init_res)
  %22 = icmp eq i32 %21, 0
  br i1 %22, label %143, label %23

23:                                               ; preds = %20
  %24 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %25 = load i64, ptr %24, align 8
  %26 = icmp ult i64 %11, %1
  br i1 %26, label %27, label %138

27:                                               ; preds = %23, %134
  %28 = phi i64 [ %135, %134 ], [ %25, %23 ]
  %29 = phi i64 [ %136, %134 ], [ %11, %23 ]
  %30 = add nuw i64 %29, 1
  %31 = getelementptr inbounds i8, ptr %0, i64 %29
  %32 = load i8, ptr %31, align 1
  %33 = zext i8 %32 to i32
  %34 = and i32 %33, 3
  switch i32 %34, label %99 [
    i32 0, label %35
    i32 1, label %76
    i32 2, label %90
  ]

35:                                               ; preds = %27
  %36 = lshr exact i32 %33, 2
  %37 = zext nneg i32 %36 to i64
  %38 = icmp ult i8 %32, -16
  br i1 %38, label %58, label %39

39:                                               ; preds = %35
  %40 = add nsw i64 %37, -59
  %41 = add i64 %40, %30
  %42 = icmp ugt i64 %41, %1
  br i1 %42, label %143, label %43

43:                                               ; preds = %39
  %44 = icmp eq i64 %40, 0
  br i1 %44, label %58, label %45

45:                                               ; preds = %43, %45
  %46 = phi i64 [ %56, %45 ], [ 0, %43 ]
  %47 = phi i64 [ %49, %45 ], [ %30, %43 ]
  %48 = phi i64 [ %55, %45 ], [ 0, %43 ]
  %49 = add i64 %47, 1
  %50 = getelementptr inbounds i8, ptr %0, i64 %47
  %51 = load i8, ptr %50, align 1
  %52 = zext i8 %51 to i64
  %53 = shl nuw nsw i64 %46, 3
  %54 = shl nuw nsw i64 %52, %53
  %55 = or i64 %54, %48
  %56 = add nuw nsw i64 %46, 1
  %57 = icmp eq i64 %56, %40
  br i1 %57, label %58, label %45

58:                                               ; preds = %45, %43, %35
  %59 = phi i64 [ %37, %35 ], [ 0, %43 ], [ %55, %45 ]
  %60 = phi i64 [ %30, %35 ], [ %30, %43 ], [ %41, %45 ]
  %61 = add i64 %59, 1
  %62 = add i64 %60, %61
  %63 = icmp ugt i64 %62, %1
  br i1 %63, label %143, label %64

64:                                               ; preds = %58
  %65 = getelementptr inbounds i8, ptr %0, i64 %60
  %66 = icmp eq i64 %61, 0
  br i1 %66, label %134, label %67

67:                                               ; preds = %64
  %68 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %2, i64 noundef %61)
  %69 = icmp eq i32 %68, 0
  br i1 %69, label %143, label %70

70:                                               ; preds = %67
  %71 = load ptr, ptr %2, align 8
  %72 = load i64, ptr %24, align 8
  %73 = getelementptr inbounds i8, ptr %71, i64 %72
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %73, ptr align 1 %65, i64 %61, i1 false)
  %74 = load i64, ptr %24, align 8
  %75 = add i64 %74, %61
  store i64 %75, ptr %24, align 8
  br label %134

76:                                               ; preds = %27
  %77 = icmp ult i64 %30, %1
  br i1 %77, label %78, label %143

78:                                               ; preds = %76
  %79 = lshr i32 %33, 2
  %80 = and i32 %79, 7
  %81 = add nuw nsw i32 %80, 4
  %82 = shl nuw nsw i32 %33, 3
  %83 = and i32 %82, 1792
  %84 = add nuw i64 %29, 2
  %85 = getelementptr inbounds i8, ptr %0, i64 %30
  %86 = load i8, ptr %85, align 1
  %87 = zext i8 %86 to i32
  %88 = or disjoint i32 %83, %87
  %89 = zext nneg i32 %88 to i64
  br label %108

90:                                               ; preds = %27
  %91 = add i64 %29, 3
  %92 = icmp ugt i64 %91, %1
  br i1 %92, label %143, label %93

93:                                               ; preds = %90
  %94 = lshr i32 %33, 2
  %95 = add nuw nsw i32 %94, 1
  %96 = getelementptr inbounds i8, ptr %0, i64 %30
  %97 = load i16, ptr %96, align 1
  %98 = zext i16 %97 to i64
  br label %108

99:                                               ; preds = %27
  %100 = add i64 %29, 5
  %101 = icmp ugt i64 %100, %1
  br i1 %101, label %143, label %102

102:                                              ; preds = %99
  %103 = lshr i32 %33, 2
  %104 = add nuw nsw i32 %103, 1
  %105 = getelementptr inbounds i8, ptr %0, i64 %30
  %106 = load i32, ptr %105, align 1
  %107 = zext i32 %106 to i64
  br label %108

108:                                              ; preds = %93, %102, %78
  %109 = phi i64 [ %84, %78 ], [ %91, %93 ], [ %100, %102 ]
  %110 = phi i32 [ %81, %78 ], [ %95, %93 ], [ %104, %102 ]
  %111 = phi i64 [ %89, %78 ], [ %98, %93 ], [ %107, %102 ]
  %112 = zext nneg i32 %110 to i64
  %113 = sub i64 %28, %25
  %114 = freeze i64 %113
  %115 = add nsw i64 %111, -1
  %116 = icmp ult i64 %115, %114
  br i1 %116, label %117, label %143

117:                                              ; preds = %108
  %118 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %2, i64 noundef %112)
  %119 = icmp eq i32 %118, 0
  br i1 %119, label %143, label %120

120:                                              ; preds = %117
  %121 = load i64, ptr %24, align 8
  br label %122

122:                                              ; preds = %120, %122
  %123 = phi i64 [ %131, %122 ], [ %121, %120 ]
  %124 = phi i64 [ %132, %122 ], [ 0, %120 ]
  %125 = load ptr, ptr %2, align 8
  %126 = sub i64 %123, %111
  %127 = getelementptr inbounds i8, ptr %125, i64 %126
  %128 = load i8, ptr %127, align 1
  %129 = getelementptr inbounds i8, ptr %125, i64 %123
  store i8 %128, ptr %129, align 1
  %130 = load i64, ptr %24, align 8
  %131 = add i64 %130, 1
  store i64 %131, ptr %24, align 8
  %132 = add nuw nsw i64 %124, 1
  %133 = icmp eq i64 %132, %112
  br i1 %133, label %134, label %122

134:                                              ; preds = %122, %64, %70
  %135 = phi i64 [ %75, %70 ], [ %28, %64 ], [ %131, %122 ]
  %136 = phi i64 [ %62, %70 ], [ %62, %64 ], [ %109, %122 ]
  %137 = icmp ult i64 %136, %1
  br i1 %137, label %27, label %138

138:                                              ; preds = %134, %23
  %139 = phi i64 [ %25, %23 ], [ %135, %134 ]
  %140 = sub i64 %139, %25
  %141 = icmp eq i64 %140, %17
  %142 = zext i1 %141 to i32
  br label %143

143:                                              ; preds = %5, %117, %108, %99, %90, %76, %39, %58, %67, %138, %20
  %144 = phi i32 [ 0, %20 ], [ %142, %138 ], [ 0, %67 ], [ 0, %58 ], [ 0, %39 ], [ 0, %76 ], [ 0, %90 ], [ 0, %99 ], [ 0, %108 ], [ 0, %117 ], [ 0, %5 ]
  ret i32 %144
}

; Function Attrs: nounwind optsize
define internal ptr @up_comp2_snappy_decompress_str(i64 noundef %0) unnamed_addr {
  %2 = alloca %comp2_UpComp2DynBuf, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %comp2_UpComp2Bytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i32 @up_comp2_int_snappy_decompress_raw(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2)
  %8 = icmp eq i32 %7, 0
  %9 = load ptr, ptr %2, align 8
  br i1 %8, label %10, label %12

10:                                               ; preds = %1
  tail call void @free(ptr noundef %9)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.comp2_str.15, i32 noundef 0, i32 noundef 0)
  %11 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.comp2_str, i64 noundef 0)
  br label %18

12:                                               ; preds = %1
  %13 = icmp eq ptr %9, null
  %14 = select i1 %13, ptr @.comp2_str, ptr %9
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %2, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %14, i64 noundef %16)
  tail call void @free(ptr noundef %9)
  br label %18

18:                                               ; preds = %12, %10
  %19 = phi ptr [ %17, %12 ], [ %11, %10 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %19
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_db_append(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %15, label %5

5:                                                ; preds = %3
  %6 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef %2)
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %15, label %8

8:                                                ; preds = %5
  %9 = load ptr, ptr %0, align 8
  %10 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %11 = load i64, ptr %10, align 8
  %12 = getelementptr inbounds i8, ptr %9, i64 %11
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %12, ptr align 1 %1, i64 %2, i1 false)
  %13 = load i64, ptr %10, align 8
  %14 = add i64 %13, %2
  store i64 %14, ptr %10, align 8
  br label %15

15:                                               ; preds = %5, %3, %8
  %16 = phi i32 [ 1, %8 ], [ 1, %3 ], [ 0, %5 ]
  ret i32 %16
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite)
define internal fastcc noundef i32 @up_comp2_int_fse_build(ptr nocapture noundef writeonly %0, ptr nocapture noundef readonly %1, i32 noundef %2, i32 noundef %3) unnamed_addr {
  %5 = alloca [512 x i8], align 16
  %6 = alloca [256 x i16], align 16
  %7 = icmp ugt i32 %3, 9
  br i1 %7, label %104, label %8

8:                                                ; preds = %4
  %9 = shl nuw nsw i32 1, %3
  %10 = add nsw i32 %9, -1
  %11 = lshr i32 %9, 1
  %12 = lshr i32 %9, 3
  call void @llvm.lifetime.start.p0(i64 512, ptr nonnull %5)
  call void @llvm.lifetime.start.p0(i64 512, ptr nonnull %6)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(512) %5, i8 0, i64 512, i1 false)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(512) %6, i8 0, i64 512, i1 false)
  %13 = icmp slt i32 %2, 0
  br i1 %13, label %72, label %14

14:                                               ; preds = %8
  %15 = add nuw i32 %2, 1
  %16 = zext i32 %15 to i64
  br label %23

17:                                               ; preds = %40
  br i1 %13, label %72, label %18

18:                                               ; preds = %17
  %19 = add nuw nsw i32 %12, 3
  %20 = add nuw nsw i32 %19, %11
  %21 = add nuw i32 %2, 1
  %22 = zext i32 %21 to i64
  br label %46

23:                                               ; preds = %14, %40
  %24 = phi i64 [ 0, %14 ], [ %42, %40 ]
  %25 = phi i32 [ %10, %14 ], [ %41, %40 ]
  %26 = getelementptr inbounds i16, ptr %1, i64 %24
  %27 = load i16, ptr %26, align 2
  %28 = icmp eq i16 %27, -1
  br i1 %28, label %29, label %34

29:                                               ; preds = %23
  %30 = trunc i64 %24 to i8
  %31 = add nsw i32 %25, -1
  %32 = sext i32 %25 to i64
  %33 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 %32
  store i8 %30, ptr %33, align 1
  br label %36

34:                                               ; preds = %23
  %35 = icmp sgt i16 %27, 0
  br i1 %35, label %36, label %40

36:                                               ; preds = %34, %29
  %37 = phi i16 [ 1, %29 ], [ %27, %34 ]
  %38 = phi i32 [ %31, %29 ], [ %25, %34 ]
  %39 = getelementptr inbounds [256 x i16], ptr %6, i64 0, i64 %24
  store i16 %37, ptr %39, align 2
  br label %40

40:                                               ; preds = %36, %34
  %41 = phi i32 [ %25, %34 ], [ %38, %36 ]
  %42 = add nuw nsw i64 %24, 1
  %43 = icmp eq i64 %42, %16
  br i1 %43, label %17, label %23

44:                                               ; preds = %68
  %45 = icmp eq i32 %69, 0
  br i1 %45, label %72, label %102

46:                                               ; preds = %18, %68
  %47 = phi i64 [ 0, %18 ], [ %70, %68 ]
  %48 = phi i32 [ 0, %18 ], [ %69, %68 ]
  %49 = getelementptr inbounds i16, ptr %1, i64 %47
  %50 = load i16, ptr %49, align 2
  %51 = sext i16 %50 to i32
  %52 = icmp slt i16 %50, 1
  br i1 %52, label %68, label %53

53:                                               ; preds = %46
  %54 = trunc i64 %47 to i8
  br label %55

55:                                               ; preds = %53, %65
  %56 = phi i32 [ 0, %53 ], [ %66, %65 ]
  %57 = phi i32 [ %48, %53 ], [ %63, %65 ]
  %58 = sext i32 %57 to i64
  %59 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 %58
  store i8 %54, ptr %59, align 1
  br label %60

60:                                               ; preds = %60, %55
  %61 = phi i32 [ %57, %55 ], [ %63, %60 ]
  %62 = add nsw i32 %20, %61
  %63 = and i32 %62, %10
  %64 = icmp sgt i32 %63, %41
  br i1 %64, label %60, label %65

65:                                               ; preds = %60
  %66 = add nuw nsw i32 %56, 1
  %67 = icmp eq i32 %66, %51
  br i1 %67, label %68, label %55

68:                                               ; preds = %65, %46
  %69 = phi i32 [ %48, %46 ], [ %63, %65 ]
  %70 = add nuw nsw i64 %47, 1
  %71 = icmp eq i64 %70, %22
  br i1 %71, label %44, label %46

72:                                               ; preds = %8, %17, %44
  store i32 %3, ptr %0, align 4
  %73 = zext nneg i32 %9 to i64
  br label %74

74:                                               ; preds = %72, %89
  %75 = phi i64 [ 0, %72 ], [ %100, %89 ]
  %76 = getelementptr inbounds [512 x i8], ptr %5, i64 0, i64 %75
  %77 = load i8, ptr %76, align 1
  %78 = zext i8 %77 to i64
  %79 = getelementptr inbounds [256 x i16], ptr %6, i64 0, i64 %78
  %80 = load i16, ptr %79, align 2
  %81 = add i16 %80, 1
  store i16 %81, ptr %79, align 2
  %82 = icmp ugt i16 %80, 1
  br i1 %82, label %83, label %89

83:                                               ; preds = %74, %83
  %84 = phi i16 [ %86, %83 ], [ %80, %74 ]
  %85 = phi i32 [ %87, %83 ], [ 0, %74 ]
  %86 = lshr i16 %84, 1
  %87 = add nuw nsw i32 %85, 1
  %88 = icmp ugt i16 %84, 3
  br i1 %88, label %83, label %89

89:                                               ; preds = %83, %74
  %90 = phi i32 [ 0, %74 ], [ %87, %83 ]
  %91 = sub nsw i32 %3, %90
  %92 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %0, i64 0, i32 1, i64 %75
  store i8 %77, ptr %92, align 4
  %93 = trunc i32 %91 to i8
  %94 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %0, i64 0, i32 1, i64 %75, i32 1
  store i8 %93, ptr %94, align 1
  %95 = zext i16 %80 to i32
  %96 = shl i32 %95, %91
  %97 = sub i32 %96, %9
  %98 = trunc i32 %97 to i16
  %99 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %0, i64 0, i32 1, i64 %75, i32 2
  store i16 %98, ptr %99, align 2
  %100 = add nuw nsw i64 %75, 1
  %101 = icmp eq i64 %100, %73
  br i1 %101, label %102, label %74

102:                                              ; preds = %89, %44
  %103 = phi i32 [ 0, %44 ], [ 1, %89 ]
  call void @llvm.lifetime.end.p0(i64 512, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 512, ptr nonnull %5)
  br label %104

104:                                              ; preds = %4, %102
  %105 = phi i32 [ %103, %102 ], [ 0, %4 ]
  ret i32 %105
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite)
define internal fastcc void @up_comp2_int_fse_enc_build(ptr nocapture noundef writeonly %0, ptr nocapture noundef readonly %1, i32 noundef %2) unnamed_addr {
  %4 = load i32, ptr %1, align 4
  store i32 %4, ptr %0, align 4
  %5 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %0, i64 0, i32 1
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(128) %5, i8 0, i64 128, i1 false)
  %6 = icmp slt i32 %2, 0
  br i1 %6, label %20, label %7

7:                                                ; preds = %3
  %8 = shl nuw i32 1, %4
  %9 = icmp eq i32 %4, 31
  %10 = tail call i32 @llvm.smax.i32(i32 %8, i32 1)
  %11 = sext i32 %8 to i64
  %12 = add nuw i32 %2, 1
  %13 = zext i32 %12 to i64
  %14 = zext nneg i32 %10 to i64
  %15 = zext nneg i32 %10 to i64
  br label %16

16:                                               ; preds = %7, %35
  %17 = phi i64 [ 0, %7 ], [ %36, %35 ]
  br i1 %9, label %35, label %18

18:                                               ; preds = %16
  %19 = trunc i64 %17 to i8
  br label %21

20:                                               ; preds = %35, %3
  ret void

21:                                               ; preds = %18, %29
  %22 = phi i64 [ 0, %18 ], [ %30, %29 ]
  %23 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %1, i64 0, i32 1, i64 %22
  %24 = load i8, ptr %23, align 4
  %25 = icmp eq i8 %24, %19
  br i1 %25, label %26, label %29

26:                                               ; preds = %21
  %27 = trunc i64 %22 to i16
  %28 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %0, i64 0, i32 1, i64 %17
  store i16 %27, ptr %28, align 2
  br label %32

29:                                               ; preds = %21
  %30 = add nuw nsw i64 %22, 1
  %31 = icmp eq i64 %30, %14
  br i1 %31, label %32, label %21

32:                                               ; preds = %29, %26
  br i1 %9, label %35, label %33

33:                                               ; preds = %32
  %34 = trunc i64 %17 to i8
  br label %38

35:                                               ; preds = %68, %16, %32
  %36 = add nuw nsw i64 %17, 1
  %37 = icmp eq i64 %36, %13
  br i1 %37, label %20, label %16

38:                                               ; preds = %33, %68
  %39 = phi i64 [ 0, %33 ], [ %69, %68 ]
  %40 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %1, i64 0, i32 1, i64 %39
  %41 = load i8, ptr %40, align 4
  %42 = icmp eq i8 %41, %34
  br i1 %42, label %43, label %68

43:                                               ; preds = %38
  %44 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %1, i64 0, i32 1, i64 %39, i32 1
  %45 = load i8, ptr %44, align 1
  %46 = icmp eq i8 %45, 31
  br i1 %46, label %68, label %47

47:                                               ; preds = %43
  %48 = zext nneg i8 %45 to i32
  %49 = shl nuw i32 1, %48
  %50 = getelementptr inbounds %comp2_UpComp2FseTable, ptr %1, i64 0, i32 1, i64 %39, i32 2
  %51 = load i16, ptr %50, align 2
  %52 = trunc i64 %39 to i16
  %53 = zext i16 %51 to i64
  %54 = tail call i32 @llvm.smax.i32(i32 %49, i32 1)
  %55 = zext nneg i32 %54 to i64
  br label %56

56:                                               ; preds = %47, %65
  %57 = phi i64 [ 0, %47 ], [ %66, %65 ]
  %58 = add nuw nsw i64 %57, %53
  %59 = icmp slt i64 %58, %11
  br i1 %59, label %60, label %65

60:                                               ; preds = %56
  %61 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %0, i64 0, i32 2, i64 %17, i64 %58
  store i16 %52, ptr %61, align 2
  %62 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %0, i64 0, i32 3, i64 %17, i64 %58
  store i8 %45, ptr %62, align 1
  %63 = trunc i64 %57 to i16
  %64 = getelementptr inbounds %comp2_UpComp2FseEnc, ptr %0, i64 0, i32 4, i64 %17, i64 %58
  store i16 %63, ptr %64, align 2
  br label %65

65:                                               ; preds = %60, %56
  %66 = add nuw nsw i64 %57, 1
  %67 = icmp eq i64 %66, %55
  br i1 %67, label %68, label %56

68:                                               ; preds = %65, %43, %38
  %69 = add nuw nsw i64 %39, 1
  %70 = icmp eq i64 %69, %15
  br i1 %70, label %35, label %38
}

; Function Attrs: mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_zbw_put(ptr nocapture noundef %0, i32 noundef %1, i32 noundef %2) unnamed_addr {
  %4 = icmp eq i32 %2, 0
  br i1 %4, label %38, label %5

5:                                                ; preds = %3
  %6 = icmp sgt i32 %2, 31
  %7 = shl nsw i32 -1, %2
  %8 = xor i32 %7, -1
  %9 = select i1 %6, i32 -1, i32 %8
  %10 = and i32 %9, %1
  %11 = zext i32 %10 to i64
  %12 = getelementptr inbounds %comp2_UpComp2ZBitW, ptr %0, i64 0, i32 2
  %13 = load i32, ptr %12, align 8
  %14 = zext nneg i32 %13 to i64
  %15 = shl i64 %11, %14
  %16 = getelementptr inbounds %comp2_UpComp2ZBitW, ptr %0, i64 0, i32 1
  %17 = load i64, ptr %16, align 8
  %18 = or i64 %15, %17
  store i64 %18, ptr %16, align 8
  %19 = add nsw i32 %13, %2
  store i32 %19, ptr %12, align 8
  %20 = icmp sgt i32 %19, 7
  br i1 %20, label %21, label %38

21:                                               ; preds = %5
  %22 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  br label %23

23:                                               ; preds = %21, %27
  %24 = phi i64 [ %18, %21 ], [ %34, %27 ]
  %25 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %0, i64 noundef 1)
  %26 = icmp eq i32 %25, 0
  br i1 %26, label %38, label %27

27:                                               ; preds = %23
  %28 = trunc i64 %24 to i8
  %29 = load ptr, ptr %0, align 8
  %30 = load i64, ptr %22, align 8
  %31 = add i64 %30, 1
  store i64 %31, ptr %22, align 8
  %32 = getelementptr inbounds i8, ptr %29, i64 %30
  store i8 %28, ptr %32, align 1
  %33 = load i64, ptr %16, align 8
  %34 = lshr i64 %33, 8
  store i64 %34, ptr %16, align 8
  %35 = load i32, ptr %12, align 8
  %36 = add nsw i32 %35, -8
  store i32 %36, ptr %12, align 8
  %37 = icmp sgt i32 %35, 15
  br i1 %37, label %23, label %38

38:                                               ; preds = %27, %23, %5, %3
  %39 = phi i32 [ 1, %3 ], [ 1, %5 ], [ 1, %27 ], [ 0, %23 ]
  ret i32 %39
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_db_reserve(ptr nocapture noundef %0, i64 noundef %1) unnamed_addr {
  %cap = load i64, ptr @up_comp2_tls_max_out, align 8
  %too_big_arg = icmp ugt i64 %1, %cap
  br i1 %too_big_arg, label %cap_fail, label %chk_sum

cap_fail:
  ret i32 0

chk_sum:
  %3 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %4 = load i64, ptr %3, align 8
  %5 = add i64 %4, %1
  %wrap_sum = icmp ult i64 %5, %4
  %over_cap = icmp ugt i64 %5, %cap
  %bad_sum = or i1 %wrap_sum, %over_cap
  br i1 %bad_sum, label %cap_fail, label %ok_sum

ok_sum:
  %6 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 2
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
  %over_alloc = icmp ugt i64 %14, %cap
  %alloc_sz = select i1 %over_alloc, i64 %5, i64 %14
  %18 = load ptr, ptr %0, align 8
  %19 = tail call ptr @realloc(ptr noundef %18, i64 noundef %alloc_sz)
  %20 = icmp eq ptr %19, null
  br i1 %20, label %22, label %21

21:                                               ; preds = %17
  store ptr %19, ptr %0, align 8
  store i64 %alloc_sz, ptr %6, align 8
  br label %22

22:                                               ; preds = %21, %17, %ok_sum
  %23 = phi i32 [ 1, %ok_sum ], [ 1, %21 ], [ 0, %17 ]
  ret i32 %23
}

; Function Attrs: optsize

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite)
define internal fastcc noundef i32 @up_comp2_int_fse_read_norm(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef writeonly %2, i32 noundef %3, i32 noundef %4, ptr nocapture noundef writeonly %5, ptr nocapture noundef writeonly %6) unnamed_addr {
  %8 = icmp eq i64 %1, 0
  br i1 %8, label %184, label %9

9:                                                ; preds = %7, %24
  %10 = phi i64 [ %26, %24 ], [ 0, %7 ]
  %11 = phi i32 [ %25, %24 ], [ 0, %7 ]
  %12 = lshr i64 %10, 3
  %13 = icmp ult i64 %12, %1
  br i1 %13, label %14, label %24

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %0, i64 %12
  %16 = load i8, ptr %15, align 1
  %17 = zext i8 %16 to i32
  %18 = trunc i64 %10 to i32
  %19 = and i32 %18, 7
  %20 = lshr i32 %17, %19
  %21 = and i32 %20, 1
  %22 = shl nuw i32 %21, %18
  %23 = or i32 %22, %11
  br label %24

24:                                               ; preds = %14, %9
  %25 = phi i32 [ %23, %14 ], [ %11, %9 ]
  %26 = add nuw nsw i64 %10, 1
  %27 = icmp eq i64 %26, 4
  br i1 %27, label %28, label %9

28:                                               ; preds = %24
  %29 = add nsw i32 %25, 5
  %30 = icmp sgt i32 %29, %4
  br i1 %30, label %184, label %31

31:                                               ; preds = %28
  store i32 %29, ptr %5, align 4
  %32 = add nuw nsw i32 %3, 1
  %33 = zext nneg i32 %32 to i64
  %34 = shl nuw nsw i64 %33, 1
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 2 dereferenceable(1) %2, i8 0, i64 %34, i1 false)
  %35 = icmp sgt i32 %3, -1
  br i1 %35, label %36, label %184

36:                                               ; preds = %31
  %37 = shl nuw nsw i32 1, %29
  %38 = add nuw nsw i32 %37, 1
  %39 = add nsw i32 %25, 6
  br label %46

40:                                               ; preds = %169, %152
  %41 = phi i32 [ %49, %152 ], [ %172, %169 ]
  %42 = phi i32 [ %48, %152 ], [ %173, %169 ]
  %43 = icmp sgt i32 %161, 1
  %44 = icmp slt i32 %90, %3
  %45 = select i1 %43, i1 %44, i1 false
  br i1 %45, label %46, label %175

46:                                               ; preds = %36, %40
  %47 = phi i32 [ %161, %40 ], [ %38, %36 ]
  %48 = phi i32 [ %42, %40 ], [ %37, %36 ]
  %49 = phi i32 [ %41, %40 ], [ %39, %36 ]
  %50 = phi i32 [ %167, %40 ], [ 0, %36 ]
  %51 = phi i32 [ %163, %40 ], [ 0, %36 ]
  %52 = phi i64 [ %156, %40 ], [ 4, %36 ]
  %53 = icmp eq i32 %50, 0
  br i1 %53, label %88, label %54

54:                                               ; preds = %46, %78
  %55 = phi i64 [ %79, %78 ], [ %52, %46 ]
  %56 = phi i32 [ %80, %78 ], [ 0, %46 ]
  br label %57

57:                                               ; preds = %74, %54
  %58 = phi i64 [ 0, %54 ], [ %76, %74 ]
  %59 = phi i32 [ 0, %54 ], [ %75, %74 ]
  %60 = add i64 %58, %55
  %61 = lshr i64 %60, 3
  %62 = icmp ult i64 %61, %1
  br i1 %62, label %63, label %74

63:                                               ; preds = %57
  %64 = getelementptr inbounds i8, ptr %0, i64 %61
  %65 = load i8, ptr %64, align 1
  %66 = zext i8 %65 to i32
  %67 = trunc i64 %60 to i32
  %68 = and i32 %67, 7
  %69 = lshr i32 %66, %68
  %70 = and i32 %69, 1
  %71 = trunc i64 %58 to i32
  %72 = shl nuw i32 %70, %71
  %73 = or i32 %72, %59
  br label %74

74:                                               ; preds = %63, %57
  %75 = phi i32 [ %73, %63 ], [ %59, %57 ]
  %76 = add nuw nsw i64 %58, 1
  %77 = icmp eq i64 %76, 2
  br i1 %77, label %78, label %57

78:                                               ; preds = %74
  %79 = add i64 %55, 2
  %80 = add nsw i32 %75, %56
  %81 = icmp slt i32 %75, 3
  br i1 %81, label %82, label %54

82:                                               ; preds = %78
  %83 = add nsw i32 %80, %51
  %84 = icmp sgt i32 %83, %32
  %85 = icmp sgt i32 %83, %3
  %86 = select i1 %85, i32 3, i32 0
  %87 = select i1 %84, i32 1, i32 %86
  switch i32 %87, label %184 [
    i32 0, label %88
    i32 3, label %175
  ]

88:                                               ; preds = %82, %46
  %89 = phi i64 [ %52, %46 ], [ %79, %82 ]
  %90 = phi i32 [ %51, %46 ], [ %83, %82 ]
  %91 = shl nsw i32 %48, 1
  %92 = xor i32 %47, -1
  %93 = add i32 %91, %92
  %94 = add nsw i32 %49, -1
  %95 = icmp sgt i32 %49, 1
  br i1 %95, label %96, label %119

96:                                               ; preds = %88
  %97 = zext nneg i32 %94 to i64
  br label %98

98:                                               ; preds = %115, %96
  %99 = phi i64 [ 0, %96 ], [ %117, %115 ]
  %100 = phi i32 [ 0, %96 ], [ %116, %115 ]
  %101 = add i64 %99, %89
  %102 = lshr i64 %101, 3
  %103 = icmp ult i64 %102, %1
  br i1 %103, label %104, label %115

104:                                              ; preds = %98
  %105 = getelementptr inbounds i8, ptr %0, i64 %102
  %106 = load i8, ptr %105, align 1
  %107 = zext i8 %106 to i32
  %108 = trunc i64 %101 to i32
  %109 = and i32 %108, 7
  %110 = lshr i32 %107, %109
  %111 = and i32 %110, 1
  %112 = trunc i64 %99 to i32
  %113 = shl nuw i32 %111, %112
  %114 = or i32 %113, %100
  br label %115

115:                                              ; preds = %104, %98
  %116 = phi i32 [ %114, %104 ], [ %100, %98 ]
  %117 = add nuw nsw i64 %99, 1
  %118 = icmp eq i64 %117, %97
  br i1 %118, label %119, label %98

119:                                              ; preds = %115, %88
  %120 = phi i32 [ 0, %88 ], [ %116, %115 ]
  %121 = icmp slt i32 %120, %93
  br i1 %121, label %152, label %122

122:                                              ; preds = %119
  %123 = icmp sgt i32 %49, 0
  br i1 %123, label %124, label %147

124:                                              ; preds = %122
  %125 = zext nneg i32 %49 to i64
  br label %126

126:                                              ; preds = %143, %124
  %127 = phi i64 [ 0, %124 ], [ %145, %143 ]
  %128 = phi i32 [ 0, %124 ], [ %144, %143 ]
  %129 = add i64 %127, %89
  %130 = lshr i64 %129, 3
  %131 = icmp ult i64 %130, %1
  br i1 %131, label %132, label %143

132:                                              ; preds = %126
  %133 = getelementptr inbounds i8, ptr %0, i64 %130
  %134 = load i8, ptr %133, align 1
  %135 = zext i8 %134 to i32
  %136 = trunc i64 %129 to i32
  %137 = and i32 %136, 7
  %138 = lshr i32 %135, %137
  %139 = and i32 %138, 1
  %140 = trunc i64 %127 to i32
  %141 = shl nuw i32 %139, %140
  %142 = or i32 %141, %128
  br label %143

143:                                              ; preds = %132, %126
  %144 = phi i32 [ %142, %132 ], [ %128, %126 ]
  %145 = add nuw nsw i64 %127, 1
  %146 = icmp eq i64 %145, %125
  br i1 %146, label %147, label %126

147:                                              ; preds = %143, %122
  %148 = phi i32 [ 0, %122 ], [ %144, %143 ]
  %149 = icmp slt i32 %148, %48
  %150 = select i1 %149, i32 0, i32 %93
  %151 = sub nsw i32 %148, %150
  br label %152

152:                                              ; preds = %119, %147
  %153 = phi i32 [ %49, %147 ], [ %94, %119 ]
  %154 = phi i32 [ %151, %147 ], [ %120, %119 ]
  %155 = sext i32 %153 to i64
  %156 = add i64 %89, %155
  %157 = add nsw i32 %154, -1
  %158 = icmp slt i32 %154, 1
  %159 = sub nsw i32 1, %154
  %160 = select i1 %158, i32 %159, i32 %157
  %161 = sub nsw i32 %47, %160
  %162 = trunc i32 %157 to i16
  %163 = add nsw i32 %90, 1
  %164 = sext i32 %90 to i64
  %165 = getelementptr inbounds i16, ptr %2, i64 %164
  store i16 %162, ptr %165, align 2
  %166 = icmp eq i32 %157, 0
  %167 = zext i1 %166 to i32
  %168 = icmp slt i32 %161, %48
  br i1 %168, label %169, label %40

169:                                              ; preds = %152, %169
  %170 = phi i32 [ %173, %169 ], [ %48, %152 ]
  %171 = phi i32 [ %172, %169 ], [ %49, %152 ]
  %172 = add nsw i32 %171, -1
  %173 = ashr i32 %170, 1
  %174 = icmp slt i32 %161, %173
  br i1 %174, label %169, label %40

175:                                              ; preds = %40, %82
  %176 = phi i32 [ %161, %40 ], [ %47, %82 ]
  %177 = phi i64 [ %156, %40 ], [ %79, %82 ]
  %178 = icmp ne i32 %176, 1
  %179 = add i64 %177, 7
  %180 = lshr i64 %179, 3
  %181 = icmp ugt i64 %180, %1
  %182 = select i1 %178, i1 true, i1 %181
  br i1 %182, label %184, label %183

183:                                              ; preds = %175
  store i64 %180, ptr %6, align 8
  br label %184

184:                                              ; preds = %82, %31, %28, %183, %175, %7
  %185 = phi i32 [ 0, %7 ], [ 0, %28 ], [ 0, %175 ], [ 1, %183 ], [ 0, %31 ], [ 0, %82 ]
  ret i32 %185
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite)
define internal fastcc i32 @up_comp2_int_huff_build(ptr nocapture noundef writeonly %0, ptr nocapture noundef readonly %1, i32 noundef %2) unnamed_addr {
  %4 = alloca [256 x i8], align 16
  %5 = alloca [16 x i32], align 16
  %6 = alloca [16 x i32], align 16
  %7 = icmp sgt i32 %2, 0
  br i1 %7, label %8, label %144

8:                                                ; preds = %3
  %9 = zext nneg i32 %2 to i64
  br label %10

10:                                               ; preds = %8, %16
  %11 = phi i64 [ 0, %8 ], [ %23, %16 ]
  %12 = phi i32 [ 0, %8 ], [ %22, %16 ]
  %13 = getelementptr inbounds i8, ptr %1, i64 %11
  %14 = load i8, ptr %13, align 1
  %15 = icmp ugt i8 %14, 11
  br i1 %15, label %144, label %16

16:                                               ; preds = %10
  %17 = zext nneg i8 %14 to i32
  %18 = icmp eq i8 %14, 0
  %19 = add nsw i32 %17, -1
  %20 = shl nuw nsw i32 1, %19
  %21 = select i1 %18, i32 0, i32 %20
  %22 = add i32 %21, %12
  %23 = add nuw nsw i64 %11, 1
  %24 = icmp eq i64 %23, %9
  br i1 %24, label %25, label %10

25:                                               ; preds = %16
  %26 = icmp eq i32 %22, 0
  br i1 %26, label %144, label %27

27:                                               ; preds = %25, %27
  %28 = phi i64 [ %34, %27 ], [ 1, %25 ]
  %29 = phi i32 [ %32, %27 ], [ 0, %25 ]
  %30 = phi i32 [ %31, %27 ], [ 1, %25 ]
  %31 = shl i32 %30, 1
  %32 = add nuw nsw i32 %29, 1
  %33 = icmp ugt i32 %31, %22
  %34 = add nuw i64 %28, 1
  br i1 %33, label %35, label %27

35:                                               ; preds = %27
  %36 = icmp ugt i32 %29, 10
  br i1 %36, label %144, label %37

37:                                               ; preds = %35
  %38 = shl nuw nsw i32 2, %29
  %39 = sub i32 %38, %22
  %40 = icmp ne i32 %38, %22
  %41 = tail call i32 @llvm.ctpop.i32(i32 %39)
  %42 = icmp ult i32 %41, 2
  %43 = select i1 %40, i1 %42, i1 false
  br i1 %43, label %44, label %144

44:                                               ; preds = %37, %44
  %45 = phi i32 [ %49, %44 ], [ 1, %37 ]
  %46 = add nsw i32 %45, -1
  %47 = shl nuw i32 1, %46
  %48 = icmp ult i32 %47, %39
  %49 = add nuw nsw i32 %45, 1
  br i1 %48, label %44, label %50

50:                                               ; preds = %44
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) %4, i8 0, i64 256, i1 false)
  br i1 %7, label %51, label %61

51:                                               ; preds = %50
  %52 = add nsw i32 %2, -1
  %53 = tail call i32 @llvm.umin.i32(i32 %52, i32 254)
  %54 = add nuw nsw i32 %53, 1
  %55 = zext nneg i32 %54 to i64
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(1) %4, ptr noundef nonnull align 1 dereferenceable(1) %1, i64 %55, i1 false)
  %56 = icmp ugt i32 %2, 255
  br i1 %56, label %142, label %57

57:                                               ; preds = %51
  %58 = trunc i32 %45 to i8
  %59 = zext nneg i32 %2 to i64
  %60 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %59
  store i8 %58, ptr %60, align 1
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %5)
  br label %65

61:                                               ; preds = %50
  %62 = trunc i32 %45 to i8
  %63 = zext nneg i32 %2 to i64
  %64 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %63
  store i8 %62, ptr %64, align 1
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %5)
  br label %65

65:                                               ; preds = %61, %57
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(64) %5, i8 0, i64 64, i1 false)
  %66 = add nuw nsw i32 %29, 2
  %67 = add nuw nsw i32 %2, 1
  %68 = zext nneg i32 %67 to i64
  br label %69

69:                                               ; preds = %65, %85
  %70 = phi i64 [ 0, %65 ], [ %86, %85 ]
  %71 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %70
  %72 = load i8, ptr %71, align 1
  %73 = icmp eq i8 %72, 0
  br i1 %73, label %85, label %74

74:                                               ; preds = %69
  %75 = zext i8 %72 to i32
  %76 = sub nsw i32 %66, %75
  %77 = icmp slt i32 %76, 1
  %78 = icmp sgt i32 %76, %32
  %79 = select i1 %77, i1 true, i1 %78
  br i1 %79, label %140, label %80

80:                                               ; preds = %74
  %81 = zext nneg i32 %76 to i64
  %82 = getelementptr inbounds [16 x i32], ptr %5, i64 0, i64 %81
  %83 = load i32, ptr %82, align 4
  %84 = add i32 %83, 1
  store i32 %84, ptr %82, align 4
  br label %85

85:                                               ; preds = %80, %69
  %86 = add nuw nsw i64 %70, 1
  %87 = icmp eq i64 %86, %68
  br i1 %87, label %88, label %69

88:                                               ; preds = %85
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %6)
  br label %91

89:                                               ; preds = %91
  %90 = icmp eq i32 %100, %38
  br i1 %90, label %104, label %138

91:                                               ; preds = %88, %91
  %92 = phi i64 [ %28, %88 ], [ %101, %91 ]
  %93 = phi i32 [ 0, %88 ], [ %100, %91 ]
  %94 = getelementptr inbounds [16 x i32], ptr %6, i64 0, i64 %92
  store i32 %93, ptr %94, align 4
  %95 = getelementptr inbounds [16 x i32], ptr %5, i64 0, i64 %92
  %96 = load i32, ptr %95, align 4
  %97 = trunc i64 %92 to i32
  %98 = sub i32 %32, %97
  %99 = shl i32 %96, %98
  %100 = add i32 %99, %93
  %101 = add i64 %92, -1
  %102 = trunc i64 %92 to i32
  %103 = icmp sgt i32 %102, 1
  br i1 %103, label %91, label %89

104:                                              ; preds = %89
  store i32 %32, ptr %0, align 4
  %105 = add nuw nsw i32 %29, 2
  %106 = add nuw i32 %2, 1
  %107 = zext i32 %106 to i64
  br label %108

108:                                              ; preds = %104, %135
  %109 = phi i64 [ 0, %104 ], [ %136, %135 ]
  %110 = getelementptr inbounds [256 x i8], ptr %4, i64 0, i64 %109
  %111 = load i8, ptr %110, align 1
  %112 = icmp eq i8 %111, 0
  br i1 %112, label %135, label %113

113:                                              ; preds = %108
  %114 = zext i8 %111 to i32
  %115 = sub nsw i32 %105, %114
  %116 = sub nsw i32 %32, %115
  %117 = shl nuw i32 1, %116
  %118 = sext i32 %115 to i64
  %119 = getelementptr inbounds [16 x i32], ptr %6, i64 0, i64 %118
  %120 = load i32, ptr %119, align 4
  %121 = trunc i64 %109 to i8
  %122 = trunc i32 %115 to i8
  %123 = zext i32 %117 to i64
  br label %126

124:                                              ; preds = %126
  %125 = add i32 %120, %117
  store i32 %125, ptr %119, align 4
  br label %135

126:                                              ; preds = %113, %126
  %127 = phi i64 [ 0, %113 ], [ %133, %126 ]
  %128 = trunc i64 %127 to i32
  %129 = add i32 %120, %128
  %130 = zext i32 %129 to i64
  %131 = getelementptr inbounds %comp2_UpComp2HuffTable, ptr %0, i64 0, i32 1, i64 %130
  store i8 %121, ptr %131, align 1
  %132 = getelementptr inbounds %comp2_UpComp2HuffTable, ptr %0, i64 0, i32 2, i64 %130
  store i8 %122, ptr %132, align 1
  %133 = add nuw nsw i64 %127, 1
  %134 = icmp eq i64 %133, %123
  br i1 %134, label %124, label %126

135:                                              ; preds = %108, %124
  %136 = add nuw nsw i64 %109, 1
  %137 = icmp eq i64 %136, %107
  br i1 %137, label %138, label %108

138:                                              ; preds = %135, %89
  %139 = phi i32 [ 0, %89 ], [ 1, %135 ]
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %6)
  br label %140

140:                                              ; preds = %74, %138
  %141 = phi i32 [ %139, %138 ], [ 0, %74 ]
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %5)
  br label %142

142:                                              ; preds = %51, %140
  %143 = phi i32 [ %141, %140 ], [ 0, %51 ]
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %4)
  br label %144

144:                                              ; preds = %10, %3, %35, %37, %142, %25
  %145 = phi i32 [ 0, %25 ], [ 0, %35 ], [ %143, %142 ], [ 0, %37 ], [ 0, %3 ], [ 0, %10 ]
  ret i32 %145
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: readwrite)
define internal fastcc noundef i32 @up_comp2_int_huff_decode_stream(ptr nocapture noundef readonly %0, ptr nocapture noundef readonly %1, i64 noundef %2, ptr nocapture noundef writeonly %3, i64 noundef %4) unnamed_addr {
  %6 = icmp eq i64 %2, 0
  br i1 %6, label %107, label %7

7:                                                ; preds = %5
  %8 = add i64 %2, -1
  %9 = getelementptr inbounds i8, ptr %1, i64 %8
  %10 = load i8, ptr %9, align 1
  %11 = zext i8 %10 to i32
  %12 = icmp eq i8 %10, 0
  br i1 %12, label %107, label %13

13:                                               ; preds = %7, %18
  %14 = phi i32 [ %19, %18 ], [ 7, %7 ]
  %15 = shl nuw i32 1, %14
  %16 = and i32 %15, %11
  %17 = icmp eq i32 %16, 0
  br i1 %17, label %18, label %21

18:                                               ; preds = %13
  %19 = add nsw i32 %14, -1
  %20 = icmp ugt i32 %14, 1
  br i1 %20, label %13, label %21

21:                                               ; preds = %18, %13
  %22 = phi i32 [ 0, %18 ], [ %14, %13 ]
  %23 = shl i64 %8, 3
  %24 = sext i32 %22 to i64
  %25 = add i64 %23, %24
  %26 = load i32, ptr %0, align 4
  %27 = shl nsw i32 -1, %26
  %28 = xor i32 %27, -1
  %29 = icmp sgt i32 %26, 0
  br i1 %29, label %30, label %56

30:                                               ; preds = %21, %50
  %31 = phi i64 [ %51, %50 ], [ %25, %21 ]
  %32 = phi i64 [ %52, %50 ], [ %25, %21 ]
  %33 = phi i32 [ %53, %50 ], [ 0, %21 ]
  %34 = phi i32 [ %54, %50 ], [ 0, %21 ]
  %35 = icmp eq i64 %32, 0
  br i1 %35, label %36, label %38

36:                                               ; preds = %30
  %37 = shl i32 %33, 1
  br label %50

38:                                               ; preds = %30
  %39 = add i64 %32, -1
  %40 = lshr i64 %39, 3
  %41 = getelementptr inbounds i8, ptr %1, i64 %40
  %42 = load i8, ptr %41, align 1
  %43 = zext i8 %42 to i32
  %44 = trunc i64 %39 to i32
  %45 = and i32 %44, 7
  %46 = lshr i32 %43, %45
  %47 = and i32 %46, 1
  %48 = shl i32 %33, 1
  %49 = or disjoint i32 %47, %48
  br label %50

50:                                               ; preds = %38, %36
  %51 = phi i64 [ %31, %36 ], [ %39, %38 ]
  %52 = phi i64 [ 0, %36 ], [ %39, %38 ]
  %53 = phi i32 [ %37, %36 ], [ %49, %38 ]
  %54 = add nuw nsw i32 %34, 1
  %55 = icmp eq i32 %54, %26
  br i1 %55, label %56, label %30

56:                                               ; preds = %50, %21
  %57 = phi i64 [ %25, %21 ], [ %51, %50 ]
  %58 = phi i32 [ 0, %21 ], [ %53, %50 ]
  %59 = icmp eq i64 %4, 0
  br i1 %59, label %107, label %60

60:                                               ; preds = %56, %99
  %61 = phi i32 [ %104, %99 ], [ %58, %56 ]
  %62 = phi i64 [ %105, %99 ], [ 0, %56 ]
  %63 = phi i64 [ %100, %99 ], [ %57, %56 ]
  %64 = and i32 %61, %28
  %65 = zext nneg i32 %64 to i64
  %66 = getelementptr inbounds %comp2_UpComp2HuffTable, ptr %0, i64 0, i32 1, i64 %65
  %67 = load i8, ptr %66, align 1
  %68 = getelementptr inbounds %comp2_UpComp2HuffTable, ptr %0, i64 0, i32 2, i64 %65
  %69 = load i8, ptr %68, align 1
  %70 = getelementptr inbounds i8, ptr %3, i64 %62
  store i8 %67, ptr %70, align 1
  %71 = zext i8 %69 to i32
  %72 = icmp eq i8 %69, 0
  br i1 %72, label %99, label %73

73:                                               ; preds = %60, %93
  %74 = phi i64 [ %94, %93 ], [ %63, %60 ]
  %75 = phi i64 [ %95, %93 ], [ %63, %60 ]
  %76 = phi i32 [ %96, %93 ], [ 0, %60 ]
  %77 = phi i32 [ %97, %93 ], [ 0, %60 ]
  %78 = icmp eq i64 %75, 0
  br i1 %78, label %79, label %81

79:                                               ; preds = %73
  %80 = shl i32 %76, 1
  br label %93

81:                                               ; preds = %73
  %82 = add i64 %75, -1
  %83 = lshr i64 %82, 3
  %84 = getelementptr inbounds i8, ptr %1, i64 %83
  %85 = load i8, ptr %84, align 1
  %86 = zext i8 %85 to i32
  %87 = trunc i64 %82 to i32
  %88 = and i32 %87, 7
  %89 = lshr i32 %86, %88
  %90 = and i32 %89, 1
  %91 = shl i32 %76, 1
  %92 = or disjoint i32 %90, %91
  br label %93

93:                                               ; preds = %81, %79
  %94 = phi i64 [ %74, %79 ], [ %82, %81 ]
  %95 = phi i64 [ 0, %79 ], [ %82, %81 ]
  %96 = phi i32 [ %80, %79 ], [ %92, %81 ]
  %97 = add nuw nsw i32 %77, 1
  %98 = icmp eq i32 %97, %71
  br i1 %98, label %99, label %73

99:                                               ; preds = %93, %60
  %100 = phi i64 [ %63, %60 ], [ %94, %93 ]
  %101 = phi i32 [ 0, %60 ], [ %96, %93 ]
  %102 = shl i32 %61, %71
  %103 = or i32 %101, %102
  %104 = and i32 %103, %28
  %105 = add nuw i64 %62, 1
  %106 = icmp eq i64 %105, %4
  br i1 %106, label %107, label %60

107:                                              ; preds = %99, %56, %7, %5
  %108 = phi i32 [ 0, %5 ], [ 0, %7 ], [ 1, %56 ], [ 1, %99 ]
  ret i32 %108
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, inaccessiblemem: none)
define internal fastcc i32 @up_comp2_int_xxh32(ptr noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = getelementptr inbounds i8, ptr %0, i64 %1
  %4 = icmp ugt i64 %1, 15
  br i1 %4, label %5, label %54

5:                                                ; preds = %2
  %6 = getelementptr inbounds i8, ptr %3, i64 -16
  br label %7

7:                                                ; preds = %7, %5
  %8 = phi ptr [ %0, %5 ], [ %36, %7 ]
  %9 = phi i32 [ 606290984, %5 ], [ %17, %7 ]
  %10 = phi i32 [ -2048144777, %5 ], [ %23, %7 ]
  %11 = phi i32 [ 0, %5 ], [ %29, %7 ]
  %12 = phi i32 [ 1640531535, %5 ], [ %35, %7 ]
  %13 = load i32, ptr %8, align 1
  %14 = mul i32 %13, -2048144777
  %15 = add i32 %14, %9
  %16 = tail call i32 @llvm.fshl.i32(i32 %15, i32 %15, i32 13)
  %17 = mul i32 %16, -1640531535
  %18 = getelementptr inbounds i8, ptr %8, i64 4
  %19 = load i32, ptr %18, align 1
  %20 = mul i32 %19, -2048144777
  %21 = add i32 %20, %10
  %22 = tail call i32 @llvm.fshl.i32(i32 %21, i32 %21, i32 13)
  %23 = mul i32 %22, -1640531535
  %24 = getelementptr inbounds i8, ptr %8, i64 8
  %25 = load i32, ptr %24, align 1
  %26 = mul i32 %25, -2048144777
  %27 = add i32 %26, %11
  %28 = tail call i32 @llvm.fshl.i32(i32 %27, i32 %27, i32 13)
  %29 = mul i32 %28, -1640531535
  %30 = getelementptr inbounds i8, ptr %8, i64 12
  %31 = load i32, ptr %30, align 1
  %32 = mul i32 %31, -2048144777
  %33 = add i32 %32, %12
  %34 = tail call i32 @llvm.fshl.i32(i32 %33, i32 %33, i32 13)
  %35 = mul i32 %34, -1640531535
  %36 = getelementptr inbounds i8, ptr %8, i64 16
  %37 = icmp ugt ptr %36, %6
  br i1 %37, label %38, label %7

38:                                               ; preds = %7
  %39 = mul i32 %16, 1013904226
  %40 = lshr i32 %17, 31
  %41 = mul i32 %22, 465361024
  %42 = lshr i32 %23, 25
  %43 = mul i32 %28, 2006650880
  %44 = lshr i32 %29, 20
  %45 = mul i32 %34, -423362560
  %46 = lshr i32 %35, 14
  %47 = or disjoint i32 %40, %39
  %48 = add i32 %47, %41
  %49 = add i32 %48, %42
  %50 = add i32 %49, %43
  %51 = add i32 %50, %44
  %52 = add i32 %51, %45
  %53 = add i32 %52, %46
  br label %54

54:                                               ; preds = %2, %38
  %55 = phi i32 [ %53, %38 ], [ 374761393, %2 ]
  %56 = phi ptr [ %36, %38 ], [ %0, %2 ]
  %57 = trunc i64 %1 to i32
  %58 = add i32 %55, %57
  %59 = getelementptr inbounds i8, ptr %56, i64 4
  %60 = icmp ugt ptr %59, %3
  br i1 %60, label %61, label %65

61:                                               ; preds = %65, %54
  %62 = phi i32 [ %58, %54 ], [ %73, %65 ]
  %63 = phi ptr [ %56, %54 ], [ %66, %65 ]
  %64 = icmp ult ptr %63, %3
  br i1 %64, label %76, label %87

65:                                               ; preds = %54, %65
  %66 = phi ptr [ %74, %65 ], [ %59, %54 ]
  %67 = phi ptr [ %66, %65 ], [ %56, %54 ]
  %68 = phi i32 [ %73, %65 ], [ %58, %54 ]
  %69 = load i32, ptr %67, align 1
  %70 = mul i32 %69, -1028477379
  %71 = add i32 %70, %68
  %72 = tail call i32 @llvm.fshl.i32(i32 %71, i32 %71, i32 17)
  %73 = mul i32 %72, 668265263
  %74 = getelementptr inbounds i8, ptr %66, i64 4
  %75 = icmp ugt ptr %74, %3
  br i1 %75, label %61, label %65

76:                                               ; preds = %61, %76
  %77 = phi ptr [ %85, %76 ], [ %63, %61 ]
  %78 = phi i32 [ %84, %76 ], [ %62, %61 ]
  %79 = load i8, ptr %77, align 1
  %80 = zext i8 %79 to i32
  %81 = mul i32 %80, 374761393
  %82 = add i32 %81, %78
  %83 = tail call i32 @llvm.fshl.i32(i32 %82, i32 %82, i32 11)
  %84 = mul i32 %83, -1640531535
  %85 = getelementptr inbounds i8, ptr %77, i64 1
  %86 = icmp ult ptr %85, %3
  br i1 %86, label %76, label %87

87:                                               ; preds = %76, %61
  %88 = phi i32 [ %62, %61 ], [ %84, %76 ]
  %89 = lshr i32 %88, 15
  %90 = xor i32 %89, %88
  %91 = mul i32 %90, -2048144777
  %92 = lshr i32 %91, 13
  %93 = xor i32 %92, %91
  %94 = mul i32 %93, -1028477379
  %95 = lshr i32 %94, 16
  %96 = xor i32 %95, %94
  ret i32 %96
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr nocapture writeonly, ptr nocapture readonly, i64, i1 immarg)

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_comp2_int_snappy_emit_lit(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %106, label %5

5:                                                ; preds = %3
  %6 = add i64 %2, -1
  %7 = icmp ult i64 %2, 61
  br i1 %7, label %8, label %19

8:                                                ; preds = %5
  %9 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef 1)
  %10 = icmp eq i32 %9, 0
  br i1 %10, label %106, label %11

11:                                               ; preds = %8
  %12 = trunc i64 %6 to i8
  %13 = shl nuw i8 %12, 2
  %14 = load ptr, ptr %0, align 8
  %15 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %16 = load i64, ptr %15, align 8
  %17 = add i64 %16, 1
  store i64 %17, ptr %15, align 8
  %18 = getelementptr inbounds i8, ptr %14, i64 %16
  store i8 %13, ptr %18, align 1
  br label %96

19:                                               ; preds = %5
  %20 = icmp ult i64 %2, 257
  br i1 %20, label %21, label %38

21:                                               ; preds = %19
  %22 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef 1)
  %23 = icmp eq i32 %22, 0
  br i1 %23, label %106, label %24

24:                                               ; preds = %21
  %25 = load ptr, ptr %0, align 8
  %26 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %27 = load i64, ptr %26, align 8
  %28 = add i64 %27, 1
  store i64 %28, ptr %26, align 8
  %29 = getelementptr inbounds i8, ptr %25, i64 %27
  store i8 -16, ptr %29, align 1
  %30 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %0, i64 noundef 1)
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %106, label %32

32:                                               ; preds = %24
  %33 = trunc i64 %6 to i8
  %34 = load ptr, ptr %0, align 8
  %35 = load i64, ptr %26, align 8
  %36 = add i64 %35, 1
  store i64 %36, ptr %26, align 8
  %37 = getelementptr inbounds i8, ptr %34, i64 %35
  store i8 %33, ptr %37, align 1
  br label %96

38:                                               ; preds = %19
  %39 = icmp ult i64 %2, 65537
  br i1 %39, label %40, label %55

40:                                               ; preds = %38
  %41 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef 3)
  %42 = icmp eq i32 %41, 0
  br i1 %42, label %106, label %43

43:                                               ; preds = %40
  %44 = lshr i64 %6, 8
  %45 = trunc i64 %44 to i8
  %46 = trunc i64 %6 to i8
  %47 = load ptr, ptr %0, align 8
  %48 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %49 = load i64, ptr %48, align 8
  %50 = getelementptr inbounds i8, ptr %47, i64 %49
  store i8 -12, ptr %50, align 1
  %51 = getelementptr inbounds i8, ptr %50, i64 1
  store i8 %46, ptr %51, align 1
  %52 = getelementptr inbounds i8, ptr %50, i64 2
  store i8 %45, ptr %52, align 1
  %53 = load i64, ptr %48, align 8
  %54 = add i64 %53, 3
  store i64 %54, ptr %48, align 8
  br label %96

55:                                               ; preds = %38
  %56 = icmp ult i64 %2, 16777217
  br i1 %56, label %57, label %75

57:                                               ; preds = %55
  %58 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef 4)
  %59 = icmp eq i32 %58, 0
  br i1 %59, label %106, label %60

60:                                               ; preds = %57
  %61 = lshr i64 %6, 16
  %62 = trunc i64 %61 to i8
  %63 = lshr i64 %6, 8
  %64 = trunc i64 %63 to i8
  %65 = trunc i64 %6 to i8
  %66 = load ptr, ptr %0, align 8
  %67 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %68 = load i64, ptr %67, align 8
  %69 = getelementptr inbounds i8, ptr %66, i64 %68
  store i8 -8, ptr %69, align 1
  %70 = getelementptr inbounds i8, ptr %69, i64 1
  store i8 %65, ptr %70, align 1
  %71 = getelementptr inbounds i8, ptr %69, i64 2
  store i8 %64, ptr %71, align 1
  %72 = getelementptr inbounds i8, ptr %69, i64 3
  store i8 %62, ptr %72, align 1
  %73 = load i64, ptr %67, align 8
  %74 = add i64 %73, 4
  store i64 %74, ptr %67, align 8
  br label %96

75:                                               ; preds = %55
  %76 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef %0, i64 noundef 5)
  %77 = icmp eq i32 %76, 0
  br i1 %77, label %106, label %78

78:                                               ; preds = %75
  %79 = lshr i64 %6, 24
  %80 = trunc i64 %79 to i8
  %81 = lshr i64 %6, 16
  %82 = trunc i64 %81 to i8
  %83 = lshr i64 %6, 8
  %84 = trunc i64 %83 to i8
  %85 = trunc i64 %6 to i8
  %86 = load ptr, ptr %0, align 8
  %87 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %88 = load i64, ptr %87, align 8
  %89 = getelementptr inbounds i8, ptr %86, i64 %88
  store i8 -4, ptr %89, align 1
  %90 = getelementptr inbounds i8, ptr %89, i64 1
  store i8 %85, ptr %90, align 1
  %91 = getelementptr inbounds i8, ptr %89, i64 2
  store i8 %84, ptr %91, align 1
  %92 = getelementptr inbounds i8, ptr %89, i64 3
  store i8 %82, ptr %92, align 1
  %93 = getelementptr inbounds i8, ptr %89, i64 4
  store i8 %80, ptr %93, align 1
  %94 = load i64, ptr %87, align 8
  %95 = add i64 %94, 5
  store i64 %95, ptr %87, align 8
  br label %96

96:                                               ; preds = %11, %32, %43, %60, %78
  %97 = tail call fastcc i32 @up_comp2_int_db_reserve(ptr noundef nonnull %0, i64 noundef %2)
  %98 = icmp eq i32 %97, 0
  br i1 %98, label %106, label %99

99:                                               ; preds = %96
  %100 = load ptr, ptr %0, align 8
  %101 = getelementptr inbounds %comp2_UpComp2DynBuf, ptr %0, i64 0, i32 1
  %102 = load i64, ptr %101, align 8
  %103 = getelementptr inbounds i8, ptr %100, i64 %102
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %103, ptr align 1 %1, i64 %2, i1 false)
  %104 = load i64, ptr %101, align 8
  %105 = add i64 %104, %2
  store i64 %105, ptr %101, align 8
  br label %106

106:                                              ; preds = %75, %57, %40, %24, %21, %8, %99, %96, %3
  %107 = phi i32 [ 1, %3 ], [ 1, %99 ], [ 0, %96 ], [ 0, %8 ], [ 0, %21 ], [ 0, %24 ], [ 0, %40 ], [ 0, %57 ], [ 0, %75 ]
  ret i32 %107
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32)



